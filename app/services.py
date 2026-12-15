"""Library operations used by the Streamlit pages.

Every business rule lives in MySQL (triggers, procedures, constraints);
this module only sends SQL and shapes the results.
"""
from __future__ import annotations

from datetime import date

import pandas as pd

from db import Database, LibraryError

ROLES = ("member", "librarian", "admin")


# ----------------------------------------------------------------- accounts
def authenticate(db: Database, email: str, password: str) -> dict | None:
    _, results = db.call("sp_authenticate", (email, password))
    rows = results[0] if results else []
    return rows[0] if rows else None


def register_member(db: Database, first: str, last: str, email: str, phone: str,
                    role: str, password: str) -> int:
    out, _ = db.call("sp_register_member", (first, last, email, phone or None, role, password, 0))
    return int(out[-1])


def members(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT * FROM v_member_summary ORDER BY member_name")


def update_member(db: Database, member_id: int, phone: str | None, status: str, max_loans: int) -> None:
    db.execute("UPDATE members SET phone = %s, status = %s, max_loans = %s WHERE member_id = %s",
               (phone or None, status, max_loans, member_id))


def set_role(db: Database, member_id: int, role: str) -> None:
    if role not in ROLES:
        raise LibraryError("Unknown role.")
    db.execute("UPDATE members SET role = %s WHERE member_id = %s", (role, member_id))


def delete_member(db: Database, member_id: int) -> None:
    db.execute("DELETE FROM members WHERE member_id = %s", (member_id,))


# ---------------------------------------------------------------- catalogue
def search_catalog(db: Database, text: str = "", genre: str = "All", available_only: bool = False) -> pd.DataFrame:
    sql = ("SELECT book_id, title, author, genre, publish_year, available_copies, total_copies, "
           "availability, times_borrowed, isbn FROM v_book_catalog WHERE 1 = 1")
    params: list = []
    if text:
        sql += " AND (title LIKE %s OR author LIKE %s OR isbn LIKE %s)"
        like = f"%{text.strip()}%"
        params += [like, like, like]
    if genre and genre != "All":
        sql += " AND genre = %s"
        params.append(genre)
    if available_only:
        sql += " AND available_copies > 0"
    sql += " ORDER BY title"
    return db.query_df(sql, tuple(params))


def genres(db: Database) -> list[str]:
    return [r["genre"] for r in db.query("SELECT DISTINCT genre FROM books ORDER BY genre")]


def authors(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT author_id, CONCAT(first_name, ' ', last_name) AS name, nationality, birth_year "
                       "FROM authors ORDER BY first_name, last_name")


def add_author(db: Database, first: str, last: str, nationality: str | None, birth_year: int | None) -> int:
    _, author_id = db.execute(
        "INSERT INTO authors (first_name, last_name, nationality, birth_year) VALUES (%s, %s, %s, %s)",
        (first.strip(), last.strip(), nationality or None, birth_year or None))
    return author_id


def add_book(db: Database, isbn: str, title: str, author_id: int, genre: str, publisher: str | None,
             publish_year: int | None, copies: int, shelf: str | None = None) -> int:
    isbn = isbn.replace("-", "").replace(" ", "")
    _, book_id = db.execute(
        "INSERT INTO books (isbn, title, author_id, genre, publisher, publish_year) VALUES (%s, %s, %s, %s, %s, %s)",
        (isbn, title.strip(), author_id, genre.strip() or "General", publisher or None, publish_year or None))
    if copies:
        add_copies(db, book_id, copies, shelf)
    return book_id


def add_copies(db: Database, book_id: int, count: int, shelf: str | None = None) -> None:
    existing = int(db.scalar("SELECT COALESCE(MAX(CAST(SUBSTRING_INDEX(barcode, '-', -1) AS UNSIGNED)), 0) "
                             "FROM book_copies WHERE book_id = %s", (book_id,)))
    for k in range(existing + 1, existing + count + 1):
        db.execute("INSERT INTO book_copies (book_id, barcode, shelf_location) VALUES (%s, %s, %s)",
                   (book_id, f"LIB-{book_id:04d}-{k:02d}", shelf or None))


def update_book(db: Database, book_id: int, title: str, genre: str, publisher: str | None,
                publish_year: int | None) -> None:
    db.execute("UPDATE books SET title = %s, genre = %s, publisher = %s, publish_year = %s WHERE book_id = %s",
               (title.strip(), genre.strip(), publisher or None, publish_year or None, book_id))


def delete_book(db: Database, book_id: int) -> None:
    db.execute("DELETE FROM books WHERE book_id = %s", (book_id,))


def copies_of(db: Database, book_id: int) -> pd.DataFrame:
    return db.query_df("SELECT copy_id, barcode, copy_condition, status, shelf_location, acquired_date "
                       "FROM book_copies WHERE book_id = %s ORDER BY copy_id", (book_id,))


def set_copy_status(db: Database, copy_id: int, status: str) -> None:
    db.execute("UPDATE book_copies SET status = %s WHERE copy_id = %s", (status, copy_id))


# -------------------------------------------------------------- circulation
def issue_book(db: Database, member_id: int, book_id: int, issued_by: int | None) -> int:
    out, _ = db.call("sp_issue_book", (member_id, book_id, issued_by, 0))
    return int(out[-1])


def return_book(db: Database, loan_id: int, condition: str, received_by: int | None) -> float:
    out, _ = db.call("sp_return_book", (loan_id, condition, received_by, 0))
    return float(out[-1] or 0)


def renew_loan(db: Database, loan_id: int):
    out, _ = db.call("sp_renew_loan", (loan_id, None))
    new_due = out[-1]
    return date.fromisoformat(new_due) if isinstance(new_due, str) else new_due


def active_loans(db: Database, member_id: int | None = None) -> pd.DataFrame:
    sql = "SELECT * FROM v_active_loans"
    params: tuple = ()
    if member_id is not None:
        sql += " WHERE member_id = %s"
        params = (member_id,)
    return db.query_df(sql + " ORDER BY due_date", params)


def loan_history(db: Database, member_id: int) -> pd.DataFrame:
    return db.query_df(
        """SELECT l.loan_id, b.title, l.loan_date, l.due_date, r.return_date,
                  r.condition_on_return AS returned_as,
                  CASE WHEN r.return_date IS NULL THEN 'on loan'
                       WHEN r.return_date > l.due_date THEN CONCAT(DATEDIFF(r.return_date, l.due_date), ' days late')
                       ELSE 'on time' END AS result
             FROM loans l
             JOIN book_copies c ON c.copy_id = l.copy_id
             JOIN books b ON b.book_id = c.book_id
             LEFT JOIN returns r ON r.loan_id = l.loan_id
            WHERE l.member_id = %s
            ORDER BY l.loan_date DESC, l.loan_id DESC""", (member_id,))


def overdue_loans(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT * FROM v_overdue_loans ORDER BY days_overdue DESC")


def due_reminders(db: Database, days: int | None = None) -> pd.DataFrame:
    _, results = db.call("sp_due_reminders", (days,))
    return pd.DataFrame(results[0] if results else [])


def mark_reminders_sent(db: Database, days: int | None = None) -> int:
    out, _ = db.call("sp_mark_reminders_sent", (days, 0))
    return int(out[-1] or 0)


def recommendations(db: Database, member_id: int, limit: int = 6) -> pd.DataFrame:
    _, results = db.call("sp_recommend_books", (member_id, limit))
    return pd.DataFrame(results[0] if results else [])


# -------------------------------------------------------------------- fines
def fines(db: Database, member_id: int | None = None, status: str | None = None) -> pd.DataFrame:
    sql, params = "SELECT * FROM v_fine_details WHERE 1 = 1", []
    if member_id is not None:
        sql += " AND member_id = %s"
        params.append(member_id)
    if status:
        sql += " AND status = %s"
        params.append(status)
    return db.query_df(sql + " ORDER BY issued_date DESC, fine_id DESC", tuple(params))


def settle_fine(db: Database, fine_id: int, new_status: str = "paid") -> None:
    db.call("sp_pay_fine", (fine_id, new_status))


def unpaid_total(db: Database, member_id: int) -> float:
    return float(db.scalar("SELECT fn_member_unpaid_fines(%s)", (member_id,)) or 0)


# ------------------------------------------------------------------ reports
def kpis(db: Database) -> dict:
    return db.query(
        """SELECT (SELECT COUNT(*) FROM books)                                  AS titles,
                  (SELECT COUNT(*) FROM book_copies)                            AS copies,
                  (SELECT COUNT(*) FROM book_copies WHERE status = 'available') AS on_shelf,
                  (SELECT COUNT(*) FROM loans WHERE status = 'active')          AS active_loans,
                  (SELECT COUNT(*) FROM v_overdue_loans)                        AS overdue,
                  (SELECT COUNT(*) FROM members WHERE role = 'member' AND status = 'active') AS members,
                  (SELECT COALESCE(SUM(amount), 0) FROM fines WHERE status = 'unpaid') AS unpaid_fines,
                  (SELECT COUNT(*) FROM loans WHERE loan_date = CURDATE())      AS issued_today""")[0]


def most_borrowed(db: Database, top: int = 10) -> pd.DataFrame:
    return db.query_df("SELECT * FROM v_most_borrowed ORDER BY times_borrowed DESC, title LIMIT %s", (top,))


def monthly_activity(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT * FROM v_monthly_activity ORDER BY month")


def genre_stats(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT * FROM v_genre_stats ORDER BY loans DESC")


# ------------------------------------------------------------------- admin
def settings(db: Database) -> pd.DataFrame:
    return db.query_df("SELECT setting_key, setting_value, description FROM library_settings ORDER BY setting_key")


def update_setting(db: Database, key: str, value: float) -> None:
    db.execute("UPDATE library_settings SET setting_value = %s WHERE setting_key = %s", (value, key))


def audit_log(db: Database, limit: int = 200) -> pd.DataFrame:
    return db.query_df("SELECT * FROM audit_log ORDER BY log_id DESC LIMIT %s", (limit,))


def db_objects(db: Database) -> dict[str, pd.DataFrame]:
    schema = db.config.get("database", "library_db")
    return {
        "Tables": db.query_df(
            "SELECT table_name AS name, table_rows AS approx_rows FROM information_schema.tables "
            "WHERE table_schema = %s AND table_type = 'BASE TABLE' ORDER BY table_name", (schema,)),
        "Views": db.query_df(
            "SELECT table_name AS name FROM information_schema.views WHERE table_schema = %s ORDER BY table_name",
            (schema,)),
        "Triggers": db.query_df(
            "SELECT trigger_name AS name, action_timing AS timing, event_manipulation AS event, "
            "event_object_table AS on_table FROM information_schema.triggers WHERE trigger_schema = %s "
            "ORDER BY event_object_table, trigger_name", (schema,)),
        "Routines": db.query_df(
            "SELECT routine_name AS name, routine_type AS type FROM information_schema.routines "
            "WHERE routine_schema = %s AND routine_name NOT LIKE 'sp_test%%' AND routine_name <> 'sp_run_tests' "
            "ORDER BY routine_type, routine_name", (schema,)),
        "Constraints": db.query_df(
            "SELECT table_name, constraint_name, constraint_type FROM information_schema.table_constraints "
            "WHERE constraint_schema = %s ORDER BY table_name, constraint_type", (schema,)),
    }
