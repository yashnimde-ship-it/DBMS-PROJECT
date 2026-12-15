-- =====================================================================
-- 02_functions_procedures.sql  -  stored functions and procedures
-- Uses DELIMITER so it runs as-is in MySQL Workbench or the mysql client.
-- =====================================================================

DROP FUNCTION  IF EXISTS fn_setting;
DROP FUNCTION  IF EXISTS fn_overdue_fine;
DROP FUNCTION  IF EXISTS fn_member_unpaid_fines;
DROP FUNCTION  IF EXISTS fn_member_active_loans;
DROP PROCEDURE IF EXISTS sp_register_member;
DROP PROCEDURE IF EXISTS sp_authenticate;
DROP PROCEDURE IF EXISTS sp_issue_book;
DROP PROCEDURE IF EXISTS sp_return_book;
DROP PROCEDURE IF EXISTS sp_renew_loan;
DROP PROCEDURE IF EXISTS sp_pay_fine;
DROP PROCEDURE IF EXISTS sp_overdue_report;
DROP PROCEDURE IF EXISTS sp_due_reminders;
DROP PROCEDURE IF EXISTS sp_mark_reminders_sent;
DROP PROCEDURE IF EXISTS sp_recommend_books;

DELIMITER $$

-- ---------------------------------------------------------------------
-- fn_setting : read one business rule from library_settings
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_setting(p_key VARCHAR(40))
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_value DECIMAL(10,2) DEFAULT NULL;
    SELECT setting_value INTO v_value
      FROM library_settings WHERE setting_key = p_key;
    IF v_value IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown library setting.';
    END IF;
    RETURN v_value;
END$$

-- ---------------------------------------------------------------------
-- fn_overdue_fine : fine for a copy due on p_due and returned on p_returned
--   = days late x fine_per_day, capped at max_overdue_fine, never negative
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_overdue_fine(p_due DATE, p_returned DATE)
RETURNS DECIMAL(8,2)
READS SQL DATA
BEGIN
    RETURN LEAST(
        GREATEST(DATEDIFF(p_returned, p_due), 0) * fn_setting('fine_per_day'),
        fn_setting('max_overdue_fine'));
END$$

CREATE FUNCTION fn_member_unpaid_fines(p_member_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);
    SELECT COALESCE(SUM(amount), 0) INTO v_total
      FROM fines WHERE member_id = p_member_id AND status = 'unpaid';
    RETURN v_total;
END$$

CREATE FUNCTION fn_member_active_loans(p_member_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
      FROM loans WHERE member_id = p_member_id AND status = 'active';
    RETURN v_count;
END$$

-- ---------------------------------------------------------------------
-- sp_register_member : create a user with a salted SHA-256 password
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_register_member(
    IN  p_first_name VARCHAR(50),
    IN  p_last_name  VARCHAR(50),
    IN  p_email      VARCHAR(100),
    IN  p_phone      CHAR(10),
    IN  p_role       VARCHAR(10),
    IN  p_password   VARCHAR(100),
    OUT p_member_id  INT)
BEGIN
    DECLARE v_salt CHAR(16);
    IF CHAR_LENGTH(p_password) < 6 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password must be at least 6 characters.';
    END IF;
    SET v_salt = LEFT(SHA2(UUID(), 256), 16);
    INSERT INTO members (first_name, last_name, email, phone, role,
                         password_salt, password_hash)
    VALUES (TRIM(p_first_name), TRIM(p_last_name), LOWER(TRIM(p_email)),
            NULLIF(TRIM(p_phone), ''), COALESCE(NULLIF(p_role, ''), 'member'),
            v_salt, SHA2(CONCAT(v_salt, p_password), 256));
    SET p_member_id = LAST_INSERT_ID();
END$$

-- ---------------------------------------------------------------------
-- sp_authenticate : returns the user row when e-mail + password match
-- (empty result = wrong credentials)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_authenticate(IN p_email VARCHAR(100), IN p_password VARCHAR(100))
BEGIN
    SELECT member_id, first_name, last_name, email, role, status
      FROM members
     WHERE email = LOWER(TRIM(p_email))
       AND password_hash = SHA2(CONCAT(password_salt, p_password), 256);
END$$

-- ---------------------------------------------------------------------
-- sp_issue_book : lend the best available copy of a title to a member.
-- All business checks (member active, loan limit, unpaid fines ...)
-- run in trg_loans_before_insert, so they also protect direct INSERTs.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_issue_book(
    IN  p_member_id INT,
    IN  p_book_id   INT,
    IN  p_issued_by INT,
    OUT p_loan_id   INT)
BEGIN
    DECLARE v_copy_id INT DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        SELECT copy_id INTO v_copy_id
          FROM book_copies
         WHERE book_id = p_book_id AND status = 'available'
         ORDER BY FIELD(copy_condition, 'new', 'good', 'fair', 'damaged'), copy_id
         LIMIT 1
         FOR UPDATE;

        IF v_copy_id IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No copy of this book is available right now.';
        END IF;

        INSERT INTO loans (copy_id, member_id, issued_by)
        VALUES (v_copy_id, p_member_id, p_issued_by);
        SET p_loan_id = LAST_INSERT_ID();
    COMMIT;
END$$

-- ---------------------------------------------------------------------
-- sp_return_book : close a loan today; triggers update the copy and
-- create any fine. Returns the total fine raised for this loan.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_return_book(
    IN  p_loan_id     INT,
    IN  p_condition   VARCHAR(10),
    IN  p_received_by INT,
    OUT p_total_fine  DECIMAL(8,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO returns (loan_id, return_date, condition_on_return, received_by)
        VALUES (p_loan_id, CURDATE(), COALESCE(NULLIF(p_condition, ''), 'good'), p_received_by);

        SELECT COALESCE(SUM(amount), 0) INTO p_total_fine
          FROM fines WHERE loan_id = p_loan_id;
    COMMIT;
END$$

-- ---------------------------------------------------------------------
-- sp_renew_loan : extend the due date by one loan period
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_renew_loan(IN p_loan_id INT, OUT p_new_due_date DATE)
BEGIN
    DECLARE v_status   VARCHAR(10);
    DECLARE v_due      DATE;
    DECLARE v_renewals INT;
    DECLARE v_member   INT;

    SELECT status, due_date, renewal_count, member_id
      INTO v_status, v_due, v_renewals, v_member
      FROM loans WHERE loan_id = p_loan_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found.';
    ELSEIF v_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only active loans can be renewed.';
    ELSEIF v_due < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overdue loans cannot be renewed. Please return the book.';
    ELSEIF (SELECT status FROM members WHERE member_id = v_member) <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal blocked: this account is not active.';
    ELSEIF v_renewals >= fn_setting('max_renewals') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal limit reached for this loan.';
    ELSEIF fn_member_unpaid_fines(v_member) >= fn_setting('fine_block_threshold') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal blocked: please clear unpaid fines first.';
    END IF;

    SET p_new_due_date = DATE_ADD(v_due, INTERVAL fn_setting('loan_period_days') DAY);
    UPDATE loans
       SET due_date = p_new_due_date,
           renewal_count = renewal_count + 1,
           reminder_sent_on = NULL
     WHERE loan_id = p_loan_id;
END$$

-- ---------------------------------------------------------------------
-- sp_pay_fine : mark an unpaid fine as paid or waived (today)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_pay_fine(IN p_fine_id INT, IN p_new_status VARCHAR(10))
BEGIN
    IF p_new_status NOT IN ('paid', 'waived') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status must be paid or waived.';
    END IF;
    UPDATE fines
       SET status = p_new_status, paid_date = CURDATE()
     WHERE fine_id = p_fine_id AND status = 'unpaid';
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found or already settled.';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- sp_overdue_report : overdue loans as of any date (default today)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_overdue_report(IN p_as_of DATE)
BEGIN
    DECLARE v_as_of DATE DEFAULT COALESCE(p_as_of, CURDATE());
    SELECT l.loan_id,
           CONCAT(m.first_name, ' ', m.last_name)  AS member_name,
           m.email,
           b.title,
           c.barcode,
           l.loan_date,
           l.due_date,
           DATEDIFF(v_as_of, l.due_date)           AS days_overdue,
           fn_overdue_fine(l.due_date, v_as_of)    AS fine_if_returned
      FROM loans l
      JOIN members m     ON m.member_id = l.member_id
      JOIN book_copies c ON c.copy_id   = l.copy_id
      JOIN books b       ON b.book_id   = c.book_id
     WHERE l.status = 'active' AND l.due_date < v_as_of
     ORDER BY days_overdue DESC, l.loan_id;
END$$

-- ---------------------------------------------------------------------
-- sp_due_reminders : reminder text for loans due within p_days days
-- (overdue loans are included and flagged)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_due_reminders(IN p_days INT)
BEGIN
    DECLARE v_days INT DEFAULT COALESCE(p_days, fn_setting('reminder_days'));
    SELECT l.loan_id,
           m.member_id,
           CONCAT(m.first_name, ' ', m.last_name) AS member_name,
           m.email,
           b.title,
           l.due_date,
           DATEDIFF(l.due_date, CURDATE())        AS days_left,
           l.reminder_sent_on,
           CASE
             WHEN l.due_date < CURDATE() THEN
               CONCAT('Dear ', m.first_name, ', "', b.title, '" was due on ',
                      DATE_FORMAT(l.due_date, '%d %b %Y'), ' (',
                      DATEDIFF(CURDATE(), l.due_date),
                      IF(DATEDIFF(CURDATE(), l.due_date) = 1, ' day', ' days'), ' ago). Fine so far: Rs. ',
                      fn_overdue_fine(l.due_date, CURDATE()), '. Please return it soon.')
             WHEN l.due_date = CURDATE() THEN
               CONCAT('Dear ', m.first_name, ', "', b.title, '" is due TODAY (',
                      DAYNAME(l.due_date), '). Please return or renew it.')
             ELSE
               CONCAT('Dear ', m.first_name, ', "', b.title, '" is due on ',
                      DAYNAME(l.due_date), ', ', DATE_FORMAT(l.due_date, '%d %b %Y'),
                      ' (in ', DATEDIFF(l.due_date, CURDATE()),
                      IF(DATEDIFF(l.due_date, CURDATE()) = 1, ' day).', ' days).'))
           END AS reminder_message
      FROM loans l
      JOIN members m     ON m.member_id = l.member_id
      JOIN book_copies c ON c.copy_id   = l.copy_id
      JOIN books b       ON b.book_id   = c.book_id
     WHERE l.status = 'active'
       AND l.due_date <= DATE_ADD(CURDATE(), INTERVAL v_days DAY)
     ORDER BY l.due_date, member_name;
END$$

-- ---------------------------------------------------------------------
-- sp_mark_reminders_sent : stamp today's date on reminded loans
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_mark_reminders_sent(IN p_days INT, OUT p_count INT)
BEGIN
    DECLARE v_days INT DEFAULT COALESCE(p_days, fn_setting('reminder_days'));
    UPDATE loans
       SET reminder_sent_on = CURDATE()
     WHERE status = 'active'
       AND due_date <= DATE_ADD(CURDATE(), INTERVAL v_days DAY)
       AND (reminder_sent_on IS NULL OR reminder_sent_on < CURDATE());
    SET p_count = ROW_COUNT();
END$$

-- ---------------------------------------------------------------------
-- sp_recommend_books : loan-history recommendations.
-- score = 3 x (loans in the same genre)
--       + 2 x (loans by the same author)
--       + 1.5 x (similar readers who borrowed it)
--       + log(1 + overall popularity)
-- Books the member already borrowed are excluded. A member with no
-- history simply gets the most popular titles.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_recommend_books(IN p_member_id INT, IN p_limit INT)
BEGIN
    WITH history AS (
        SELECT DISTINCT c.book_id
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE l.member_id = p_member_id
    ),
    genre_pref AS (
        SELECT b.genre, COUNT(*) AS n
          FROM loans l
          JOIN book_copies c ON c.copy_id = l.copy_id
          JOIN books b       ON b.book_id = c.book_id
         WHERE l.member_id = p_member_id
         GROUP BY b.genre
    ),
    author_pref AS (
        SELECT b.author_id, COUNT(*) AS n
          FROM loans l
          JOIN book_copies c ON c.copy_id = l.copy_id
          JOIN books b       ON b.book_id = c.book_id
         WHERE l.member_id = p_member_id
         GROUP BY b.author_id
    ),
    similar_readers AS (
        SELECT DISTINCT l.member_id
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE c.book_id IN (SELECT book_id FROM history)
           AND l.member_id <> p_member_id
    ),
    co_borrowed AS (
        SELECT c.book_id, COUNT(DISTINCT l.member_id) AS readers
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE l.member_id IN (SELECT member_id FROM similar_readers)
         GROUP BY c.book_id
    ),
    popularity AS (
        SELECT c.book_id, COUNT(*) AS times_borrowed
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         GROUP BY c.book_id
    )
    SELECT b.book_id,
           b.title,
           CONCAT(a.first_name, ' ', a.last_name) AS author,
           b.genre,
           b.available_copies,
           COALESCE(p.times_borrowed, 0)          AS times_borrowed,
           ROUND(3 * COALESCE(gp.n, 0) + 2 * COALESCE(ap.n, 0)
                 + 1.5 * COALESCE(cb.readers, 0)
                 + LN(1 + COALESCE(p.times_borrowed, 0)), 2) AS score,
           CASE
             WHEN ap.n IS NOT NULL THEN CONCAT('You have borrowed books by ', a.first_name, ' ', a.last_name)
             WHEN gp.n IS NOT NULL AND cb.readers IS NOT NULL
                  THEN CONCAT('You enjoy ', b.genre, ' and similar readers borrowed it')
             WHEN gp.n IS NOT NULL THEN CONCAT('Because you read ', b.genre)
             WHEN cb.readers IS NOT NULL THEN 'Readers with similar taste borrowed this'
             ELSE 'Popular in the library'
           END AS reason
      FROM books b
      JOIN authors a          ON a.author_id = b.author_id
      LEFT JOIN genre_pref gp ON gp.genre = b.genre
      LEFT JOIN author_pref ap ON ap.author_id = b.author_id
      LEFT JOIN co_borrowed cb ON cb.book_id = b.book_id
      LEFT JOIN popularity p   ON p.book_id = b.book_id
     WHERE b.book_id NOT IN (SELECT book_id FROM history)
     ORDER BY score DESC, b.available_copies > 0 DESC, times_borrowed DESC, b.title
     LIMIT p_limit;
END$$

DELIMITER ;
