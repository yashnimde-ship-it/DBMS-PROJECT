"""Shared pytest fixtures.

Tests need a running MySQL 8 server. Connection settings come from
LMS_DB_HOST / LMS_DB_PORT / LMS_DB_USER / LMS_DB_PASSWORD. Two throw-away
databases are created: lms_test_sample (full sample data, read-mostly)
and lms_test_fresh (empty schema, rebuilt for every test that uses it).
"""
from __future__ import annotations

import sys
from pathlib import Path

import mysql.connector
import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "app"))

from sql_runner import create_database, db_config  # noqa: E402

from db import Database, LibraryError  # noqa: E402

SAMPLE_DB = "lms_test_sample"
FRESH_DB = "lms_test_fresh"


def _mysql_available() -> bool:
    try:
        mysql.connector.connect(**db_config(), connection_timeout=3).close()
        return True
    except mysql.connector.Error:
        return False


requires_mysql = pytest.mark.skipif(not _mysql_available(), reason="MySQL server not reachable")


@pytest.fixture(scope="session")
def sample_db() -> Database:
    if not _mysql_available():
        pytest.skip("MySQL server not reachable")
    create_database(SAMPLE_DB, with_sample_data=True)
    return Database(db_config(SAMPLE_DB))


@pytest.fixture
def fresh_db() -> Database:
    if not _mysql_available():
        pytest.skip("MySQL server not reachable")
    create_database(FRESH_DB, with_sample_data=False)
    return Database(db_config(FRESH_DB))


@pytest.fixture
def lib(fresh_db: Database) -> dict:
    """Small known library: 2 books (A: 2 copies, B: 1 copy), 2 members, 1 librarian."""
    db = fresh_db
    _, author = db.execute("INSERT INTO authors (first_name, last_name) VALUES ('Ada', 'Writer')")
    _, book_a = db.execute("INSERT INTO books (isbn, title, author_id, genre) "
                           "VALUES ('9780000000011', 'Book A', %s, 'Mystery')", (author,))
    _, book_b = db.execute("INSERT INTO books (isbn, title, author_id, genre) "
                           "VALUES ('9780000000028', 'Book B', %s, 'History')", (author,))
    _, copy_a1 = db.execute("INSERT INTO book_copies (book_id, barcode) VALUES (%s, 'TA-0001')", (book_a,))
    _, copy_a2 = db.execute("INSERT INTO book_copies (book_id, barcode) VALUES (%s, 'TA-0002')", (book_a,))
    _, copy_b1 = db.execute("INSERT INTO book_copies (book_id, barcode) VALUES (%s, 'TB-0001')", (book_b,))
    ids = {}
    for key, email, role in [("m1", "m1@example.com", "member"), ("m2", "m2@example.com", "member"),
                             ("staff", "staff@example.com", "librarian")]:
        out, _ = db.call("sp_register_member", (key.upper(), "Test", email, None, role, "pass123", 0))
        ids[key] = int(out[-1])
    return dict(db=db, author=author, book_a=book_a, book_b=book_b,
                copy_a1=copy_a1, copy_a2=copy_a2, copy_b1=copy_b1, **ids)


def loan(db: Database, copy_id: int, member_id: int, days_ago: int = 0) -> int:
    _, loan_id = db.execute(
        "INSERT INTO loans (copy_id, member_id, loan_date) VALUES (%s, %s, CURDATE() - INTERVAL %s DAY)",
        (copy_id, member_id, days_ago))
    return loan_id


def give_back(db: Database, loan_id: int, condition: str = "good", days_ago: int = 0) -> None:
    db.execute("INSERT INTO returns (loan_id, return_date, condition_on_return) "
               "VALUES (%s, CURDATE() - INTERVAL %s DAY, %s)", (loan_id, days_ago, condition))


def expect_error(func, *args, match: str):
    with pytest.raises(LibraryError, match=match):
        func(*args)
