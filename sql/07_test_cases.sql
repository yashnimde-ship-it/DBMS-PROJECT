-- =====================================================================
-- 07_test_cases.sql  -  self-checking SQL test suite
--
--   CALL sp_run_tests();      -> one row per test with PASS / FAIL
--
-- Every test creates its own fixture rows inside a transaction and rolls
-- back afterwards, so the sample data is never changed. (Rolled-back
-- inserts still consume AUTO_INCREMENT values - that is normal InnoDB
-- behaviour.) The results table is a MEMORY temporary table, which is
-- not transactional, so results survive the rollbacks.
-- The automated Python tests in tests/ cover the same rules and more.
-- =====================================================================
USE library_db;

DROP PROCEDURE IF EXISTS sp_test_try;
DROP PROCEDURE IF EXISTS sp_test_check;
DROP PROCEDURE IF EXISTS sp_test_expect_error;
DROP PROCEDURE IF EXISTS sp_test_fixture;
DROP PROCEDURE IF EXISTS sp_run_tests;

DELIMITER $$

-- run one SQL statement; return the error message (NULL when it worked)
CREATE PROCEDURE sp_test_try(IN p_sql TEXT, OUT p_error VARCHAR(500))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 p_error = MESSAGE_TEXT;
    END;
    SET p_error = NULL;
    SET @test_sql = p_sql;
    PREPARE test_stmt FROM @test_sql;
    EXECUTE test_stmt;
    DEALLOCATE PREPARE test_stmt;
END$$

CREATE PROCEDURE sp_test_check(IN p_name VARCHAR(120), IN p_expected VARCHAR(255), IN p_actual VARCHAR(255))
BEGIN
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, p_expected, COALESCE(p_actual, 'NULL'),
            IF(p_expected <=> p_actual, 'PASS', 'FAIL'));
END$$

-- PASS when p_sql fails with a message containing p_pattern
CREATE PROCEDURE sp_test_expect_error(IN p_name VARCHAR(120), IN p_sql TEXT, IN p_pattern VARCHAR(100))
BEGIN
    DECLARE v_error VARCHAR(500);
    CALL sp_test_try(p_sql, v_error);
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, CONCAT('error ~ "', p_pattern, '"'), COALESCE(v_error, 'no error'),
            IF(v_error LIKE CONCAT('%', p_pattern, '%'), 'PASS', 'FAIL'));
END$$

-- two books (A: 2 copies, B: 1 copy) and two members
CREATE PROCEDURE sp_test_fixture()
BEGIN
    INSERT INTO authors (first_name, last_name) VALUES ('Test', 'Fixture-Author');
    SET @t_author = LAST_INSERT_ID();
    INSERT INTO books (isbn, title, author_id, genre) VALUES ('9780000000001', 'Test Book A', @t_author, 'Testing');
    SET @t_book_a = LAST_INSERT_ID();
    INSERT INTO books (isbn, title, author_id, genre) VALUES ('9780000000002', 'Test Book B', @t_author, 'Testing');
    SET @t_book_b = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_a, 'TST-A-01');
    SET @t_copy_a1 = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_a, 'TST-A-02');
    SET @t_copy_a2 = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_b, 'TST-B-01');
    SET @t_copy_b1 = LAST_INSERT_ID();
    INSERT INTO members (first_name, last_name, email, password_salt, password_hash)
    VALUES ('Test', 'One', 'test.one@example.com', 'aaaaaaaaaaaaaaaa', SHA2('aaaaaaaaaaaaaaaapass123', 256));
    SET @t_m1 = LAST_INSERT_ID();
    INSERT INTO members (first_name, last_name, email, password_salt, password_hash)
    VALUES ('Test', 'Two', 'test.two@example.com', 'bbbbbbbbbbbbbbbb', SHA2('bbbbbbbbbbbbbbbbpass123', 256));
    SET @t_m2 = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_run_tests()
BEGIN
    DECLARE v_error VARCHAR(500);
    DECLARE v_text  VARCHAR(255);

    DROP TEMPORARY TABLE IF EXISTS test_results;
    CREATE TEMPORARY TABLE test_results (
        test_no   INT AUTO_INCREMENT PRIMARY KEY,
        test_name VARCHAR(120),
        expected  VARCHAR(255),
        actual    VARCHAR(500),
        result    CHAR(4)
    ) ENGINE = MEMORY;

    -- ---------------------------------------------------------- triggers
    START TRANSACTION;
        CALL sp_test_fixture();
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Adding copies updates total/available counters', '2/2', v_text);

        UPDATE book_copies SET status = 'maintenance' WHERE copy_id = @t_copy_a2;
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Copy sent to maintenance -> available count drops', '2/1', v_text);

        DELETE FROM book_copies WHERE copy_id = @t_copy_a2;
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Deleting a copy updates counters', '1/1', v_text);
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        SET @t_loan = LAST_INSERT_ID();
        SELECT CONCAT(DATEDIFF(l.due_date, l.loan_date), ' days/', c.status, '/', b.available_copies)
          INTO v_text
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id JOIN books b ON b.book_id = c.book_id
         WHERE l.loan_id = @t_loan;
        CALL sp_test_check('Issue: due date = +14 days, copy on_loan, available 1', '14 days/on_loan/1', v_text);

        CALL sp_test_expect_error('Cannot borrow a copy that is already on loan',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m2)', 'is not available');
        CALL sp_test_expect_error('Member cannot hold two copies of the same book',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a2, @t_m1)', 'already has a copy');
        CALL sp_test_expect_error('Cannot free a copy that is on an active loan',
            'UPDATE book_copies SET status = ''available'' WHERE copy_id = @t_copy_a1', 'active loan');

        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CONCAT(l.status, '/', c.status, '/', b.available_copies, '/', COUNT(f.fine_id))
          INTO v_text
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id JOIN books b ON b.book_id = c.book_id
          LEFT JOIN fines f ON f.loan_id = l.loan_id
         WHERE l.loan_id = @t_loan
         GROUP BY l.status, c.status, b.available_copies;
        CALL sp_test_check('On-time return: loan closed, copy back, no fine', 'returned/available/2/0', v_text);

        CALL sp_test_expect_error('A loan cannot be returned twice',
            'INSERT INTO returns (loan_id) VALUES (@t_loan)', 'already been returned');
        CALL sp_test_expect_error('Returns cannot be deleted',
            'DELETE FROM returns WHERE loan_id = @t_loan', 'cannot be deleted');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        UPDATE members SET max_loans = 1 WHERE member_id = @t_m1;
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        CALL sp_test_expect_error('Loan limit (max_loans) is enforced',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m1)', 'Loan limit reached');
        UPDATE members SET status = 'suspended' WHERE member_id = @t_m2;
        CALL sp_test_expect_error('Suspended member cannot borrow',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m2)', 'suspended');
        CALL sp_test_expect_error('Loan date cannot be in the future',
            'INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a2, @t_m1, CURDATE() + INTERVAL 1 DAY)',
            'future');
    ROLLBACK;

    -- ----------------------------------------------------------- fines
    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 20 DAY);
        SET @t_loan = LAST_INSERT_ID();
        SELECT CAST(fine_to_date AS CHAR) INTO v_text FROM v_overdue_loans WHERE loan_id = @t_loan;
        CALL sp_test_check('v_overdue_loans shows 6 days late = Rs. 30', '30.00', v_text);

        CALL sp_test_expect_error('Return date cannot be before loan date',
            'INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE() - INTERVAL 30 DAY)', 'before the loan date');

        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CONCAT(fine_type, '/', days_overdue, '/', amount, '/', status) INTO v_text
          FROM fines WHERE loan_id = @t_loan;
        CALL sp_test_check('Late return raises overdue fine automatically', 'overdue/6/30.00/unpaid', v_text);

        SELECT fine_id INTO @t_fine FROM fines WHERE loan_id = @t_loan;
        CALL sp_pay_fine(@t_fine, 'paid');
        SELECT CONCAT(status, '/', paid_date = CURDATE()) INTO v_text FROM fines WHERE fine_id = @t_fine;
        CALL sp_test_check('sp_pay_fine marks fine paid today', 'paid/1', v_text);
        SELECT COUNT(*) INTO v_text FROM audit_log WHERE table_name = 'fines' AND record_id = @t_fine;
        CALL sp_test_check('Fine payment is written to audit_log', '1', v_text);
        CALL sp_test_expect_error('A settled fine cannot be changed',
            'UPDATE fines SET amount = 1 WHERE fine_id = @t_fine', 'already settled');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 150 DAY);
        SET @t_loan = LAST_INSERT_ID();
        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CAST(amount AS CHAR) INTO v_text FROM fines WHERE loan_id = @t_loan;
        CALL sp_test_check('Overdue fine is capped at max_overdue_fine', '500.00', v_text);
        CALL sp_test_expect_error('Unpaid fines >= Rs. 200 block new loans',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m1)', 'Borrowing blocked');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        INSERT INTO returns (loan_id, condition_on_return) VALUES (LAST_INSERT_ID(), 'damaged');
        SELECT CONCAT(c.status, '/', f.fine_type, '/', f.amount, '/', b.available_copies) INTO v_text
          FROM book_copies c JOIN books b ON b.book_id = c.book_id
          JOIN loans l ON l.copy_id = c.copy_id JOIN fines f ON f.loan_id = l.loan_id
         WHERE c.copy_id = @t_copy_a1;
        CALL sp_test_check('Damaged return: copy to maintenance + damage fee', 'maintenance/damage/150.00/1', v_text);

        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m2);
        INSERT INTO returns (loan_id, condition_on_return) VALUES (LAST_INSERT_ID(), 'lost');
        SELECT CONCAT(c.status, '/', f.amount, '/', b.total_copies, '/', b.available_copies) INTO v_text
          FROM book_copies c JOIN books b ON b.book_id = c.book_id
          JOIN loans l ON l.copy_id = c.copy_id JOIN fines f ON f.loan_id = l.loan_id
         WHERE c.copy_id = @t_copy_b1;
        CALL sp_test_check('Lost copy: status lost + replacement fee', 'lost/800.00/1/0', v_text);
    ROLLBACK;

    -- ----------------------------------------------------- renewals
    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 5 DAY);
        SET @t_loan = LAST_INSERT_ID();
        CALL sp_renew_loan(@t_loan, @t_new_due);
        SELECT CONCAT(DATEDIFF(due_date, loan_date), '/', renewal_count) INTO v_text FROM loans WHERE loan_id = @t_loan;
        CALL sp_test_check('Renewal extends due date by 14 days', '28/1', v_text);
        CALL sp_renew_loan(@t_loan, @t_new_due);
        CALL sp_test_expect_error('Renewal limit (2) is enforced',
            'CALL sp_renew_loan(@t_loan, @t_new_due)', 'Renewal limit');

        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_b1, @t_m2, CURDATE() - INTERVAL 30 DAY);
        SET @t_loan2 = LAST_INSERT_ID();
        CALL sp_test_expect_error('Overdue loans cannot be renewed',
            'CALL sp_renew_loan(@t_loan2, @t_new_due)', 'Overdue loans cannot');
    ROLLBACK;

    -- --------------------------------------------------- constraints
    START TRANSACTION;
        CALL sp_test_fixture();
        CALL sp_test_expect_error('CHECK: ISBN must be 13 digits starting 978/979',
            'INSERT INTO books (isbn, title, author_id) VALUES (''12345'', ''Bad'', @t_author)', 'chk_books_isbn');
        CALL sp_test_expect_error('UNIQUE: duplicate ISBN rejected',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000001'', ''Copy'', @t_author)', 'Duplicate entry');
        CALL sp_test_expect_error('FOREIGN KEY: book needs an existing author',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000003'', ''Orphan'', 999999)', 'foreign key constraint fails');
        CALL sp_test_expect_error('FOREIGN KEY: author with books cannot be deleted',
            'DELETE FROM authors WHERE author_id = @t_author', 'foreign key constraint fails');
        CALL sp_test_expect_error('UNIQUE: duplicate member e-mail rejected',
            'INSERT INTO members (first_name, last_name, email, password_salt, password_hash) VALUES (''X'', ''Y'', ''test.one@example.com'', ''s'', ''h'')',
            'Duplicate entry');
        CALL sp_test_expect_error('CHECK: invalid e-mail rejected',
            'UPDATE members SET email = ''not-an-email'' WHERE member_id = @t_m1', 'chk_members_email');
        CALL sp_test_expect_error('CHECK: phone must be 10 digits',
            'UPDATE members SET phone = ''12AB'' WHERE member_id = @t_m1', 'chk_members_phone');
        CALL sp_test_expect_error('CHECK: due date must be after loan date',
            'INSERT INTO loans (copy_id, member_id, loan_date, due_date) VALUES (@t_copy_a1, @t_m1, CURDATE(), CURDATE() - INTERVAL 1 DAY)',
            'chk_loans_due_after_loan');
        CALL sp_test_expect_error('NOT NULL: book title is required',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000004'', NULL, @t_author)', 'cannot be null');
    ROLLBACK;

    -- --------------------------------------------------- functions
    CALL sp_test_check('fn_overdue_fine: returned on time = 0',
        '0.00', CAST(fn_overdue_fine('2026-01-10', '2026-01-08') AS CHAR));
    CALL sp_test_check('fn_overdue_fine: 7 days late = 35',
        '35.00', CAST(fn_overdue_fine('2026-01-10', '2026-01-17') AS CHAR));
    CALL sp_test_check('fn_overdue_fine: capped at 500',
        '500.00', CAST(fn_overdue_fine('2026-01-10', '2026-12-31') AS CHAR));

    -- ----------------------------------------- sample data integrity
    SELECT COUNT(*) INTO v_text FROM books b
     WHERE total_copies <> (SELECT COUNT(*) FROM book_copies c WHERE c.book_id = b.book_id)
        OR available_copies <> (SELECT COUNT(*) FROM book_copies c WHERE c.book_id = b.book_id AND c.status = 'available');
    CALL sp_test_check('Data: book counters match copies table', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM book_copies c
     WHERE (c.status = 'on_loan') <> EXISTS (SELECT 1 FROM loans l WHERE l.copy_id = c.copy_id AND l.status = 'active');
    CALL sp_test_check('Data: on_loan copies = copies with an active loan', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM loans l LEFT JOIN returns r ON r.loan_id = l.loan_id
     WHERE (l.status = 'returned') <> (r.return_id IS NOT NULL);
    CALL sp_test_check('Data: every returned loan has exactly one return row', '0', v_text);

    SELECT * FROM test_results ORDER BY test_no;
    SELECT SUM(result = 'PASS') AS passed, SUM(result = 'FAIL') AS failed, COUNT(*) AS total
      FROM test_results;
END$$

DELIMITER ;

CALL sp_run_tests();
