-- =====================================================================
-- 03_triggers.sql  -  automatic availability, business rules, fines, audit
--
--  book_copies  AFTER INSERT/UPDATE/DELETE -> keep books.total_copies and
--                                             books.available_copies in sync
--  book_copies  BEFORE UPDATE  -> a copy on an active loan can't be freed
--  loans        BEFORE INSERT  -> defaults + lending rules (SIGNAL on error)
--  loans        AFTER INSERT   -> copy becomes 'on_loan'
--  returns      BEFORE INSERT  -> validate the return
--  returns      AFTER INSERT   -> close loan, free copy, create fines
--  returns      BEFORE UPDATE/DELETE -> returns are permanent
--  fines        BEFORE UPDATE  -> settled fines cannot be edited
--  fines / members / books     -> audit_log entries
-- =====================================================================

DROP TRIGGER IF EXISTS trg_copies_after_insert;
DROP TRIGGER IF EXISTS trg_copies_before_update;
DROP TRIGGER IF EXISTS trg_copies_after_update;
DROP TRIGGER IF EXISTS trg_copies_after_delete;
DROP TRIGGER IF EXISTS trg_loans_before_insert;
DROP TRIGGER IF EXISTS trg_loans_after_insert;
DROP TRIGGER IF EXISTS trg_returns_before_insert;
DROP TRIGGER IF EXISTS trg_returns_after_insert;
DROP TRIGGER IF EXISTS trg_returns_before_update;
DROP TRIGGER IF EXISTS trg_returns_before_delete;
DROP TRIGGER IF EXISTS trg_fines_before_update;
DROP TRIGGER IF EXISTS trg_fines_after_update;
DROP TRIGGER IF EXISTS trg_members_after_update;
DROP TRIGGER IF EXISTS trg_books_after_delete;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Automatic availability: books counters follow book_copies
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_copies_after_insert
AFTER INSERT ON book_copies
FOR EACH ROW
BEGIN
    UPDATE books
       SET total_copies     = total_copies + 1,
           available_copies = available_copies + (NEW.status = 'available')
     WHERE book_id = NEW.book_id;
END$$

CREATE TRIGGER trg_copies_before_update
BEFORE UPDATE ON book_copies
FOR EACH ROW
BEGIN
    IF OLD.status = 'on_loan' AND NEW.status <> 'on_loan'
       AND EXISTS (SELECT 1 FROM loans WHERE copy_id = OLD.copy_id AND status = 'active') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This copy is on an active loan. Record a return instead.';
    END IF;
    IF NEW.book_id <> OLD.book_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A copy cannot be moved to a different book.';
    END IF;
END$$

CREATE TRIGGER trg_copies_after_update
AFTER UPDATE ON book_copies
FOR EACH ROW
BEGIN
    IF (NEW.status = 'available') <> (OLD.status = 'available') THEN
        UPDATE books
           SET available_copies = available_copies
                                  + (NEW.status = 'available') - (OLD.status = 'available')
         WHERE book_id = NEW.book_id;
    END IF;
END$$

CREATE TRIGGER trg_copies_after_delete
AFTER DELETE ON book_copies
FOR EACH ROW
BEGIN
    UPDATE books
       SET total_copies     = total_copies - 1,
           available_copies = available_copies - (OLD.status = 'available')
     WHERE book_id = OLD.book_id;
END$$

-- ---------------------------------------------------------------------
-- Lending rules
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
    DECLARE v_copy_status   VARCHAR(20) DEFAULT NULL;
    DECLARE v_book_id       INT;
    DECLARE v_member_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_max_loans     INT;
    DECLARE v_msg           VARCHAR(255);

    -- defaults ---------------------------------------------------------
    IF NEW.loan_date IS NULL THEN
        SET NEW.loan_date = CURDATE();
    END IF;
    IF NEW.due_date IS NULL THEN
        SET NEW.due_date = DATE_ADD(NEW.loan_date, INTERVAL fn_setting('loan_period_days') DAY);
    END IF;
    SET NEW.status = 'active', NEW.renewal_count = 0;

    IF NEW.loan_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan date cannot be in the future.';
    END IF;

    -- the copy must exist and be on the shelf --------------------------
    SELECT status, book_id INTO v_copy_status, v_book_id
      FROM book_copies WHERE copy_id = NEW.copy_id;
    IF v_copy_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book copy does not exist.';
    END IF;
    IF v_copy_status <> 'available' THEN
        SET v_msg = CONCAT('Copy ', NEW.copy_id, ' is not available (status: ', v_copy_status, ').');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- the member must be allowed to borrow -----------------------------
    SELECT status, max_loans INTO v_member_status, v_max_loans
      FROM members WHERE member_id = NEW.member_id;
    IF v_member_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member does not exist.';
    END IF;
    IF v_member_status <> 'active' THEN
        SET v_msg = CONCAT('Member account is ', v_member_status, '; borrowing is not allowed.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF fn_member_active_loans(NEW.member_id) >= v_max_loans THEN
        SET v_msg = CONCAT('Loan limit reached (', v_max_loans,
                           IF(v_max_loans = 1, ' book', ' books'), '). Return a book first.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF fn_member_unpaid_fines(NEW.member_id) >= fn_setting('fine_block_threshold') THEN
        SET v_msg = CONCAT('Borrowing blocked: unpaid fines of Rs. ',
                           fn_member_unpaid_fines(NEW.member_id), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF EXISTS (SELECT 1
                 FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
                WHERE l.member_id = NEW.member_id AND l.status = 'active'
                  AND c.book_id = v_book_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member already has a copy of this book.';
    END IF;
END$$

CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    UPDATE book_copies SET status = 'on_loan' WHERE copy_id = NEW.copy_id;
END$$

-- ---------------------------------------------------------------------
-- Returns and automatic fines
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_returns_before_insert
BEFORE INSERT ON returns
FOR EACH ROW
BEGIN
    DECLARE v_status    VARCHAR(10) DEFAULT NULL;
    DECLARE v_loan_date DATE;

    IF NEW.return_date IS NULL THEN
        SET NEW.return_date = CURDATE();
    END IF;

    SELECT status, loan_date INTO v_status, v_loan_date
      FROM loans WHERE loan_id = NEW.loan_id;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan does not exist.';
    END IF;
    IF v_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This loan has already been returned.';
    END IF;
    IF NEW.return_date < v_loan_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be before the loan date.';
    END IF;
    IF NEW.return_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be in the future.';
    END IF;
END$$

CREATE TRIGGER trg_returns_after_insert
AFTER INSERT ON returns
FOR EACH ROW
BEGIN
    DECLARE v_copy_id   INT;
    DECLARE v_member_id INT;
    DECLARE v_due_date  DATE;

    SELECT copy_id, member_id, due_date
      INTO v_copy_id, v_member_id, v_due_date
      FROM loans WHERE loan_id = NEW.loan_id;

    -- 1. close the loan (must happen before the copy is freed)
    UPDATE loans SET status = 'returned' WHERE loan_id = NEW.loan_id;

    -- 2. put the copy back (or into maintenance / lost)
    UPDATE book_copies
       SET status = CASE NEW.condition_on_return
                      WHEN 'damaged' THEN 'maintenance'
                      WHEN 'lost'    THEN 'lost'
                      ELSE 'available'
                    END,
           copy_condition = CASE
                      WHEN NEW.condition_on_return = 'lost' THEN copy_condition
                      ELSE NEW.condition_on_return
                    END
     WHERE copy_id = v_copy_id;

    -- 3. fines
    -- fees set to 0 by an admin mean "no fine" (amount must stay > 0)
    IF NEW.return_date > v_due_date AND fn_overdue_fine(v_due_date, NEW.return_date) > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, days_overdue, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'overdue',
                DATEDIFF(NEW.return_date, v_due_date),
                fn_overdue_fine(v_due_date, NEW.return_date),
                NEW.return_date);
    END IF;
    IF NEW.condition_on_return = 'damaged' AND fn_setting('damage_fee') > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'damage', fn_setting('damage_fee'), NEW.return_date);
    ELSEIF NEW.condition_on_return = 'lost' AND fn_setting('lost_book_fee') > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'lost', fn_setting('lost_book_fee'), NEW.return_date);
    END IF;
END$$

CREATE TRIGGER trg_returns_before_update
BEFORE UPDATE ON returns
FOR EACH ROW
BEGIN
    IF NEW.loan_id <> OLD.loan_id OR NEW.return_date <> OLD.return_date
       OR NEW.condition_on_return <> OLD.condition_on_return THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Returns are permanent; only remarks can be edited.';
    END IF;
END$$

CREATE TRIGGER trg_returns_before_delete
BEFORE DELETE ON returns
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Returns cannot be deleted.';
END$$

-- ---------------------------------------------------------------------
-- Fines: protect settled fines, default the payment date, audit
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_fines_before_update
BEFORE UPDATE ON fines
FOR EACH ROW
BEGIN
    IF OLD.status <> 'unpaid' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This fine is already settled and cannot be changed.';
    END IF;
    IF NEW.status <> 'unpaid' AND NEW.paid_date IS NULL THEN
        SET NEW.paid_date = CURDATE();
    END IF;
END$$

CREATE TRIGGER trg_fines_after_update
AFTER UPDATE ON fines
FOR EACH ROW
BEGIN
    IF NEW.status <> OLD.status THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('fines', UPPER(NEW.status), NEW.fine_id,
                CONCAT('Rs. ', NEW.amount, ' for loan ', NEW.loan_id, ' marked ', NEW.status,
                       ' on ', DATE_FORMAT(NEW.paid_date, '%Y-%m-%d')));
    END IF;
END$$

CREATE TRIGGER trg_members_after_update
AFTER UPDATE ON members
FOR EACH ROW
BEGIN
    IF NEW.role <> OLD.role THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('members', 'ROLE', NEW.member_id,
                CONCAT(NEW.email, ': role ', OLD.role, ' -> ', NEW.role));
    END IF;
    IF NEW.status <> OLD.status THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('members', 'STATUS', NEW.member_id,
                CONCAT(NEW.email, ': status ', OLD.status, ' -> ', NEW.status));
    END IF;
END$$

CREATE TRIGGER trg_books_after_delete
AFTER DELETE ON books
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('books', 'DELETE', OLD.book_id, CONCAT(OLD.isbn, ' - ', OLD.title));
END$$

DELIMITER ;
