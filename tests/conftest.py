"""Shared fixtures. The database tests build a throw-away database
(movie_test_sample) from sql/01-05 once per run, so movie_db is never touched.
Connection: MRD_DB_HOST / MRD_DB_PORT / MRD_DB_USER / MRD_DB_PASSWORD."""
from __future__ import annotations

import sys
from pathlib import Path

import mysql.connector
import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from sql_runner import SQL_DIR, create_database, db_config, run_file  # noqa: E402

TEST_DB = "movie_test_sample"


@pytest.fixture(scope="session")
def sample_db():
    create_database(TEST_DB, with_sample_data=True)
    yield TEST_DB
    conn = mysql.connector.connect(**db_config(), autocommit=True)
    conn.cursor().execute(f"DROP DATABASE IF EXISTS {TEST_DB}")
    conn.close()


@pytest.fixture()
def conn(sample_db):
    c = mysql.connector.connect(**db_config(sample_db), autocommit=True)
    yield c
    c.close()


def query(conn, sql: str, params: tuple = ()) -> list[tuple]:
    cur = conn.cursor()
    cur.execute(sql, params)
    rows = cur.fetchall()
    cur.close()
    return rows


def call(conn, proc: str, args: tuple) -> list[tuple]:
    cur = conn.cursor()
    cur.callproc(proc, args)
    rows = [row for result in cur.stored_results() for row in result.fetchall()]
    cur.close()
    return rows


@pytest.fixture()
def sql_tests(conn):
    """Install 07_test_cases.sql and return its result rows."""
    return run_file(conn, SQL_DIR / "07_test_cases.sql")
