-- =====================================================================
-- 06_crud_and_reports.sql  -  demonstration queries (run after 00-05)
--
-- Part A  CRUD walk-through: inside a transaction that is ROLLED BACK
--         at the end, so the sample data is left unchanged.
-- Part B  The required reports (available books, overdue loans, fines,
--         most borrowed, automatic availability).
-- Part C  Date-function showcase.
-- Execute statement by statement (Ctrl+Enter) in Workbench to see each
-- result, or run the whole file (Ctrl+Shift+Enter).
-- =====================================================================
USE library_db;

-- =====================================================================
-- PART A : CRUD
-- =====================================================================
START TRANSACTION;

-- ---------- CREATE -------------------------------------------------------
INSERT INTO authors (first_name, last_name, nationality, birth_year)
VALUES ('Lata', 'Bhide', 'Indian', 1978);
SET @author_id = LAST_INSERT_ID();

INSERT INTO books (isbn, title, author_id, genre, publisher, publish_year)
VALUES ('9789390000017', 'Databases Made Simple', @author_id, 'Technology', 'Lotus Press', 2024);
SET @book_id = LAST_INSERT_ID();

-- adding copies updates books.total_copies / available_copies (trigger)
INSERT INTO book_copies (book_id, barcode, shelf_location) VALUES
    (@book_id, 'LIB-DEMO-01', 'TEC-01'),
    (@book_id, 'LIB-DEMO-02', 'TEC-01');

CALL sp_register_member('Kiran', 'Patil', 'kiran.patil@example.com', '9123456780',
                        'member', 'secret123', @member_id);

-- ---------- READ ---------------------------------------------------------
SELECT book_id, title, total_copies, available_copies     -- 2 / 2
  FROM books WHERE book_id = @book_id;

SELECT member_id, first_name, last_name, email, role, status
  FROM members WHERE member_id = @member_id;

-- login check: password is verified with SHA2 inside MySQL
CALL sp_authenticate('kiran.patil@example.com', 'secret123');   -- 1 row
CALL sp_authenticate('kiran.patil@example.com', 'wrong-pass');  -- 0 rows

-- ---------- UPDATE -------------------------------------------------------
UPDATE books   SET publisher = 'Northwind Books' WHERE book_id = @book_id;
UPDATE members SET phone = '9988776655', max_loans = 5 WHERE member_id = @member_id;
UPDATE book_copies SET status = 'maintenance' WHERE barcode = 'LIB-DEMO-02';

SELECT title, publisher, total_copies, available_copies    -- available drops to 1
  FROM books WHERE book_id = @book_id;

-- ---------- DELETE -------------------------------------------------------
DELETE FROM book_copies WHERE barcode = 'LIB-DEMO-02';      -- total drops to 1
SELECT title, total_copies, available_copies FROM books WHERE book_id = @book_id;

DELETE FROM members WHERE member_id = @member_id;           -- no loans -> allowed
DELETE FROM books   WHERE book_id   = @book_id;             -- copies cascade, audit row written
SELECT * FROM audit_log ORDER BY log_id DESC LIMIT 1;
DELETE FROM authors WHERE author_id = @author_id;

ROLLBACK;   -- undo everything in Part A

-- =====================================================================
-- PART B : REQUIRED REPORTS
-- =====================================================================

-- B1. Available books (view uses the trigger-maintained counters)
SELECT * FROM v_available_books ORDER BY title LIMIT 20;

-- B1 (without the view) - available books per genre
SELECT b.genre,
       COUNT(*)                AS titles_available,
       SUM(b.available_copies) AS copies_on_shelf
  FROM books b
 WHERE b.available_copies > 0
 GROUP BY b.genre
 ORDER BY copies_on_shelf DESC;

-- B2. Overdue loans as of today, with the fine accrued so far
SELECT * FROM v_overdue_loans ORDER BY days_overdue DESC;

-- B2 (procedure) - overdue loans as of any date, e.g. one week ago
CALL sp_overdue_report(CURDATE() - INTERVAL 7 DAY);

-- B3. Fine calculation
--   rule: Rs. fine_per_day for each late day, capped at max_overdue_fine
SELECT setting_key, setting_value FROM library_settings
 WHERE setting_key IN ('fine_per_day', 'max_overdue_fine', 'damage_fee', 'lost_book_fee');

SELECT fn_overdue_fine('2026-01-10', '2026-01-10') AS on_time,       --   0.00
       fn_overdue_fine('2026-01-10', '2026-01-17') AS seven_days,    --  35.00
       fn_overdue_fine('2026-01-10', '2026-06-30') AS capped;        -- 500.00

-- fines raised automatically by trg_returns_after_insert
SELECT fine_type, status, COUNT(*) AS fines, SUM(amount) AS total_rs
  FROM fines GROUP BY fine_type, status ORDER BY fine_type, status;

-- members who owe the most
SELECT member_id, member_name, email, unpaid_fines, overdue_loans
  FROM v_member_summary
 WHERE unpaid_fines > 0
 ORDER BY unpaid_fines DESC
 LIMIT 10;

-- B4. Most borrowed books (DENSE_RANK window function)
SELECT * FROM v_most_borrowed WHERE popularity_rank <= 10 ORDER BY popularity_rank, title;

-- B4 - most borrowed title in each genre (CTE + ROW_NUMBER)
WITH ranked AS (
    SELECT genre, title, times_borrowed,
           ROW_NUMBER() OVER (PARTITION BY genre ORDER BY times_borrowed DESC, title) AS rn
      FROM v_most_borrowed
)
SELECT genre, title, times_borrowed FROM ranked WHERE rn = 1 ORDER BY times_borrowed DESC;

-- B5. Automatic availability: issue and return a copy, watch the counters.
--     Plain INSERTs fire exactly the same triggers that sp_issue_book /
--     sp_return_book use; wrapping them in a transaction lets us ROLLBACK.
START TRANSACTION;
SET @demo_book = (SELECT book_id FROM v_available_books ORDER BY available_copies DESC, book_id LIMIT 1);
SET @demo_copy = (SELECT MIN(copy_id) FROM book_copies WHERE book_id = @demo_book AND status = 'available');
SET @demo_member = (SELECT member_id FROM v_member_summary
                     WHERE role = 'member' AND status = 'active'
                       AND active_loans = 0 AND unpaid_fines = 0
                     ORDER BY member_id LIMIT 1);

SELECT title, total_copies, available_copies FROM books WHERE book_id = @demo_book;   -- before

-- issued 20 days ago, so it is 6 days late today
INSERT INTO loans (copy_id, member_id, loan_date, issued_by)
VALUES (@demo_copy, @demo_member, CURDATE() - INTERVAL 20 DAY, 2);
SET @loan_id = LAST_INSERT_ID();
SELECT loan_id, loan_date, due_date, status FROM loans WHERE loan_id = @loan_id;     -- due = loan + 14
SELECT title, total_copies, available_copies FROM books WHERE book_id = @demo_book;   -- one less
SELECT status FROM book_copies WHERE copy_id = @demo_copy;                            -- on_loan

INSERT INTO returns (loan_id, return_date, condition_on_return) VALUES (@loan_id, CURDATE(), 'good');
SELECT title, total_copies, available_copies FROM books WHERE book_id = @demo_book;   -- back again
SELECT fine_type, days_overdue, amount FROM fines WHERE loan_id = @loan_id;           -- overdue, 6, 30.00

ROLLBACK;

-- =====================================================================
-- PART C : DATE FUNCTIONS
-- =====================================================================
SELECT CURDATE()                                    AS today,
       DAYNAME(CURDATE())                           AS weekday,
       DATE_ADD(CURDATE(), INTERVAL fn_setting('loan_period_days') DAY) AS due_if_issued_today,
       LAST_DAY(CURDATE())                          AS end_of_month,
       DATE_FORMAT(CURDATE(), '%d %M %Y')           AS formatted,
       WEEK(CURDATE())                              AS week_no,
       QUARTER(CURDATE())                           AS quarter_no;

-- loans per weekday (which days are busiest?)
SELECT DAYNAME(loan_date) AS weekday, COUNT(*) AS loans
  FROM loans
 GROUP BY DAYNAME(loan_date), DAYOFWEEK(loan_date)
 ORDER BY DAYOFWEEK(loan_date);

-- average days a book is kept, per genre
SELECT b.genre,
       ROUND(AVG(DATEDIFF(r.return_date, l.loan_date)), 1) AS avg_days_kept,
       SUM(r.return_date > l.due_date)                     AS late_returns,
       ROUND(100 * AVG(r.return_date > l.due_date), 1)     AS late_pct
  FROM loans l
  JOIN returns r     ON r.loan_id = l.loan_id
  JOIN book_copies c ON c.copy_id = l.copy_id
  JOIN books b       ON b.book_id = c.book_id
 GROUP BY b.genre
 ORDER BY late_pct DESC;

-- membership age in years and months
SELECT member_name, membership_date,
       TIMESTAMPDIFF(YEAR,  membership_date, CURDATE()) AS years,
       TIMESTAMPDIFF(MONTH, membership_date, CURDATE()) % 12 AS months
  FROM v_member_summary
 WHERE role = 'member'
 ORDER BY membership_date
 LIMIT 10;

-- monthly trend
SELECT * FROM v_monthly_activity ORDER BY month;

-- due-date reminders (smart feature) and recommendations for the demo member
CALL sp_due_reminders(NULL);
CALL sp_recommend_books(4, 5);
