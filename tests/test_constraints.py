"""Schema constraints: PRIMARY/FOREIGN KEY, UNIQUE, CHECK, NOT NULL."""
from __future__ import annotations

from conftest import expect_error, loan


def test_check_isbn_format(lib):
    db = lib["db"]
    expect_error(db.execute, "INSERT INTO books (isbn, title, author_id) VALUES ('12345', 'X', %s)",
                 (lib["author"],), match="ISBN must be 13 digits")


def test_unique_isbn(lib):
    db = lib["db"]
    expect_error(db.execute, "INSERT INTO books (isbn, title, author_id) VALUES ('9780000000011', 'X', %s)",
                 (lib["author"],), match="already exists")


def test_unique_barcode(lib):
    db = lib["db"]
    expect_error(db.execute, "INSERT INTO book_copies (book_id, barcode) VALUES (%s, 'TA-0001')",
                 (lib["book_a"],), match="already exists")


def test_foreign_key_author_required(lib):
    expect_error(lib["db"].execute,
                 "INSERT INTO books (isbn, title, author_id) VALUES ('9780000000035', 'X', 99999)",
                 match="referenced record does not exist")


def test_foreign_key_blocks_deleting_author_with_books(lib):
    expect_error(lib["db"].execute, "DELETE FROM authors WHERE author_id = %s", (lib["author"],),
                 match="still used")


def test_member_with_history_cannot_be_deleted(lib):
    loan(lib["db"], lib["copy_a1"], lib["m1"])
    expect_error(lib["db"].execute, "DELETE FROM members WHERE member_id = %s", (lib["m1"],),
                 match="still used")


def test_deleting_book_without_history_cascades_copies(lib):
    db = lib["db"]
    db.execute("DELETE FROM books WHERE book_id = %s", (lib["book_b"],))
    assert db.scalar("SELECT COUNT(*) FROM book_copies WHERE book_id = %s", (lib["book_b"],)) == 0
    assert db.scalar("SELECT COUNT(*) FROM audit_log WHERE table_name = 'books' AND action = 'DELETE'") == 1


def test_check_email_and_phone(lib):
    db = lib["db"]
    expect_error(db.execute, "UPDATE members SET email = 'bad' WHERE member_id = %s", (lib["m1"],),
                 match="valid e-mail")
    expect_error(db.execute, "UPDATE members SET phone = '12' WHERE member_id = %s", (lib["m1"],),
                 match="10 digits")


def test_unique_member_email(lib):
    from db import LibraryError
    import pytest
    with pytest.raises(LibraryError, match="already exists"):
        lib["db"].call("sp_register_member", ("X", "Y", "M1@example.com", None, "member", "pass123", 0))


def test_check_due_after_loan(lib):
    expect_error(lib["db"].execute,
                 "INSERT INTO loans (copy_id, member_id, loan_date, due_date) "
                 "VALUES (%s, %s, CURDATE(), CURDATE() - INTERVAL 1 DAY)",
                 (lib["copy_a1"], lib["m1"]), match="chk_loans_due_after_loan")


def test_check_fine_amount_positive(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"])
    expect_error(db.execute,
                 "INSERT INTO fines (loan_id, member_id, amount) VALUES (%s, %s, -5)",
                 (loan_id, lib["m1"]), match="chk_fines_amount")


def test_not_null_title(lib):
    expect_error(lib["db"].execute,
                 "INSERT INTO books (isbn, title, author_id) VALUES ('9780000000042', NULL, %s)",
                 (lib["author"],), match="cannot be null")


def test_copies_counter_check_cannot_be_broken_by_hand(lib):
    expect_error(lib["db"].execute, "UPDATE books SET available_copies = 99 WHERE book_id = %s",
                 (lib["book_a"],), match="chk_books_copies")


def test_loan_period_must_be_at_least_one_day(lib):
    expect_error(lib["db"].execute,
                 "UPDATE library_settings SET setting_value = 0 WHERE setting_key = 'loan_period_days'",
                 match="at least 1 day")
