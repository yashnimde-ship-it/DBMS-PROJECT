-- =====================================================================
-- 04_views.sql  -  reporting views used by the app and the report queries
-- =====================================================================

-- full catalogue with author name and how often each title was borrowed
CREATE OR REPLACE VIEW v_book_catalog AS
SELECT b.book_id,
       b.isbn,
       b.title,
       CONCAT(a.first_name, ' ', a.last_name) AS author,
       b.author_id,
       b.genre,
       b.publisher,
       b.publish_year,
       b.total_copies,
       b.available_copies,
       CASE WHEN b.available_copies > 0 THEN 'Available'
            WHEN b.total_copies = 0   THEN 'No copies'
            ELSE 'All on loan' END    AS availability,
       (SELECT COUNT(*) FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE c.book_id = b.book_id) AS times_borrowed
  FROM books b
  JOIN authors a ON a.author_id = b.author_id;

-- REQUIRED REPORT 1: books that can be borrowed right now
CREATE OR REPLACE VIEW v_available_books AS
SELECT book_id, isbn, title, author, genre, publish_year,
       available_copies, total_copies
  FROM v_book_catalog
 WHERE available_copies > 0;

-- every loan that is still out, with days left (negative = late)
CREATE OR REPLACE VIEW v_active_loans AS
SELECT l.loan_id,
       l.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email,
       c.copy_id,
       c.barcode,
       b.book_id,
       b.title,
       l.loan_date,
       l.due_date,
       l.renewal_count,
       DATEDIFF(l.due_date, CURDATE())         AS days_left,
       (l.due_date < CURDATE())                AS is_overdue,
       l.reminder_sent_on
  FROM loans l
  JOIN members m     ON m.member_id = l.member_id
  JOIN book_copies c ON c.copy_id   = l.copy_id
  JOIN books b       ON b.book_id   = c.book_id
 WHERE l.status = 'active';

-- REQUIRED REPORT 2 + 3: overdue loans with the fine owed if returned today
CREATE OR REPLACE VIEW v_overdue_loans AS
SELECT loan_id, member_id, member_name, email, barcode, title,
       loan_date, due_date,
       DATEDIFF(CURDATE(), due_date)            AS days_overdue,
       fn_overdue_fine(due_date, CURDATE())     AS fine_to_date
  FROM v_active_loans
 WHERE due_date < CURDATE();

-- loans due within the reminder window (today .. today + reminder_days)
CREATE OR REPLACE VIEW v_due_soon AS
SELECT loan_id, member_id, member_name, email, title, due_date, days_left,
       reminder_sent_on
  FROM v_active_loans
 WHERE days_left BETWEEN 0 AND fn_setting('reminder_days');

-- REQUIRED REPORT 4: most borrowed books (ranked with a window function)
CREATE OR REPLACE VIEW v_most_borrowed AS
SELECT b.book_id,
       b.title,
       CONCAT(a.first_name, ' ', a.last_name)        AS author,
       b.genre,
       COUNT(l.loan_id)                              AS times_borrowed,
       COUNT(DISTINCT l.member_id)                   AS unique_readers,
       MAX(l.loan_date)                              AS last_borrowed,
       DENSE_RANK() OVER (ORDER BY COUNT(l.loan_id) DESC) AS popularity_rank
  FROM books b
  JOIN authors a     ON a.author_id = b.author_id
  JOIN book_copies c ON c.book_id   = b.book_id
  JOIN loans l       ON l.copy_id   = c.copy_id
 GROUP BY b.book_id, b.title, a.first_name, a.last_name, b.genre;

-- all fines with member and book
CREATE OR REPLACE VIEW v_fine_details AS
SELECT f.fine_id,
       f.loan_id,
       f.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email,
       b.title,
       f.fine_type,
       f.days_overdue,
       f.amount,
       f.issued_date,
       f.status,
       f.paid_date
  FROM fines f
  JOIN members m     ON m.member_id = f.member_id
  JOIN loans l       ON l.loan_id   = f.loan_id
  JOIN book_copies c ON c.copy_id   = l.copy_id
  JOIN books b       ON b.book_id   = c.book_id;

-- one line per member: borrowing activity and money owed
CREATE OR REPLACE VIEW v_member_summary AS
SELECT m.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email,
       m.phone,
       m.role,
       m.status,
       m.membership_date,
       TIMESTAMPDIFF(MONTH, m.membership_date, CURDATE()) AS months_as_member,
       m.max_loans,
       COUNT(l.loan_id)                                   AS total_loans,
       COALESCE(SUM(l.status = 'active'), 0)              AS active_loans,
       COALESCE(SUM(l.status = 'active' AND l.due_date < CURDATE()), 0) AS overdue_loans,
       fn_member_unpaid_fines(m.member_id)                AS unpaid_fines
  FROM members m
  LEFT JOIN loans l ON l.member_id = m.member_id
 GROUP BY m.member_id;

-- loans per month (for the dashboard trend chart)
CREATE OR REPLACE VIEW v_monthly_activity AS
SELECT DATE_FORMAT(l.loan_date, '%Y-%m')        AS month,
       COUNT(*)                                 AS loans_issued,
       COUNT(r.return_id)                       AS returned,
       COALESCE(SUM(r.return_date > l.due_date), 0) AS returned_late
  FROM loans l
  LEFT JOIN returns r ON r.loan_id = l.loan_id
 GROUP BY DATE_FORMAT(l.loan_date, '%Y-%m');

-- popularity of each genre
CREATE OR REPLACE VIEW v_genre_stats AS
SELECT b.genre,
       COUNT(DISTINCT b.book_id) AS titles,
       COUNT(DISTINCT c.copy_id) AS copies,
       COUNT(l.loan_id)          AS loans
  FROM books b
  LEFT JOIN book_copies c ON c.book_id = b.book_id
  LEFT JOIN loans l       ON l.copy_id = c.copy_id
 GROUP BY b.genre;
