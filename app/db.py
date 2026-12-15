"""Thin MySQL access layer (no Streamlit imports, so it is unit-testable)."""
from __future__ import annotations

import os
import warnings
from dataclasses import dataclass

import mysql.connector
import pandas as pd
from mysql.connector import errorcode


class LibraryError(Exception):
    """A user-facing error raised by the database (trigger, constraint, ...)."""


def default_config() -> dict:
    return {
        "host": os.getenv("LMS_DB_HOST", "localhost"),
        "port": int(os.getenv("LMS_DB_PORT", "3306")),
        "user": os.getenv("LMS_DB_USER", "root"),
        "password": os.getenv("LMS_DB_PASSWORD", ""),
        "database": os.getenv("LMS_DB_NAME", "library_db"),
    }


def friendly_message(err: mysql.connector.Error) -> str:
    """Turn MySQL error codes into short messages for the UI."""
    msg = err.msg or str(err)
    if err.errno == 1644:  # SIGNAL SQLSTATE '45000' from a trigger/procedure
        return msg
    if err.errno == errorcode.ER_DUP_ENTRY:
        value = msg.split("'")[1] if "'" in msg else "value"
        return f"'{value}' already exists (must be unique)."
    if err.errno == 3819:  # ER_CHECK_CONSTRAINT_VIOLATED
        name = msg.split("'")[1] if "'" in msg else "a rule"
        hints = {
            "chk_books_isbn": "ISBN must be 13 digits starting with 978 or 979.",
            "chk_members_email": "Please enter a valid e-mail address.",
            "chk_members_phone": "Phone number must be exactly 10 digits.",
            "chk_books_publish_year": "Publish year looks wrong.",
            "chk_copies_barcode": "Barcode may only use A-Z, 0-9 and '-', 4-20 characters.",
            "chk_members_max_loans": "Max loans must be between 1 and 10.",
            "chk_setting_loan_period": "The loan period must be at least 1 day.",
        }
        return hints.get(name, f"Invalid value (constraint {name}).")
    if err.errno == errorcode.ER_ROW_IS_REFERENCED_2:
        return "This record is still used elsewhere (e.g. it has loan history) and cannot be deleted."
    if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
        return "A referenced record does not exist."
    if err.errno == errorcode.ER_BAD_NULL_ERROR:
        return msg.replace("Column", "Field")
    return msg


@dataclass
class Database:
    config: dict

    def connect(self):
        return mysql.connector.connect(**self.config, autocommit=True)

    def query(self, sql: str, params: tuple | dict = ()) -> list[dict]:
        conn = self.connect()
        try:
            cur = conn.cursor(dictionary=True)
            cur.execute(sql, params)
            return cur.fetchall()
        except mysql.connector.Error as err:
            raise LibraryError(friendly_message(err)) from err
        finally:
            conn.close()

    def query_df(self, sql: str, params: tuple | dict = ()) -> pd.DataFrame:
        rows = self.query(sql, params)
        return pd.DataFrame(rows)

    def scalar(self, sql: str, params: tuple | dict = ()):
        rows = self.query(sql, params)
        return next(iter(rows[0].values())) if rows else None

    def execute(self, sql: str, params: tuple | dict = ()) -> tuple[int, int]:
        """Run INSERT/UPDATE/DELETE; return (rowcount, lastrowid)."""
        conn = self.connect()
        try:
            cur = conn.cursor()
            cur.execute(sql, params)
            return cur.rowcount, cur.lastrowid
        except mysql.connector.Error as err:
            raise LibraryError(friendly_message(err)) from err
        finally:
            conn.close()

    def call(self, procedure: str, args: tuple = ()) -> tuple[tuple, list[list[dict]]]:
        """Call a stored procedure; return (args incl. OUT values, result sets)."""
        conn = self.connect()
        try:
            cur = conn.cursor(dictionary=True)
            out = cur.callproc(procedure, args)
            out_values = tuple(out.values()) if isinstance(out, dict) else tuple(out)
            with warnings.catch_warnings():
                warnings.simplefilter("ignore", DeprecationWarning)
                results = [rs.fetchall() for rs in cur.stored_results()]
            return out_values, results
        except mysql.connector.Error as err:
            raise LibraryError(friendly_message(err)) from err
        finally:
            conn.close()
