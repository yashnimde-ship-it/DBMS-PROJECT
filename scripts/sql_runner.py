"""Run MySQL script files from Python, understanding the DELIMITER command
exactly like MySQL Workbench / the mysql client do."""
from __future__ import annotations

import os
import re
from pathlib import Path

import mysql.connector

ROOT = Path(__file__).resolve().parents[1]
SQL_DIR = ROOT / "sql"

# order in which the scripts must run (00 is handled by create_database)
CORE_SCRIPTS = [
    "01_schema.sql",
    "02_functions_procedures.sql",
    "03_triggers.sql",
    "04_views.sql",
]
SAMPLE_SCRIPT = "05_sample_data.sql"


def db_config(database: str | None = None) -> dict:
    """Connection settings from environment variables (with local defaults)."""
    cfg = {
        "host": os.getenv("LMS_DB_HOST", "localhost"),
        "port": int(os.getenv("LMS_DB_PORT", "3306")),
        "user": os.getenv("LMS_DB_USER", "root"),
        "password": os.getenv("LMS_DB_PASSWORD", ""),
    }
    if database:
        cfg["database"] = database
    return cfg


def split_statements(sql_text: str) -> list[str]:
    """Split a script into statements, honouring DELIMITER changes."""
    statements: list[str] = []
    delimiter = ";"
    buffer: list[str] = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        match = re.match(r"(?i)^DELIMITER\s+(\S+)\s*$", stripped)
        if match:
            delimiter = match.group(1)
            continue
        if not buffer and (not stripped or stripped.startswith("--")):
            continue  # skip comment / blank lines between statements
        buffer.append(line)
        if stripped.endswith(delimiter):
            statement = "\n".join(buffer).rstrip()
            statement = statement[: -len(delimiter)].strip()
            if statement:
                statements.append(statement)
            buffer = []
    tail = "\n".join(buffer).strip()
    if tail:
        statements.append(tail)
    return statements


def run_statements(conn, statements: list[str]) -> list[list[tuple]]:
    """Execute statements; return the rows of every result set produced."""
    results: list[list[tuple]] = []
    cur = conn.cursor()
    try:
        for stmt in statements:
            cur.execute(stmt)
            while True:
                if cur.with_rows:
                    results.append(cur.fetchall())
                if not cur.nextset():
                    break
    finally:
        cur.close()
    return results


def run_file(conn, path: Path) -> list[list[tuple]]:
    return run_statements(conn, split_statements(Path(path).read_text(encoding="utf-8")))


def create_database(database: str, with_sample_data: bool = True, verbose: bool = False) -> None:
    """Drop + recreate `database` and run the core scripts (and sample data)."""
    if not re.fullmatch(r"[A-Za-z0-9_]+", database):
        raise ValueError("database name may only contain letters, digits and _")
    conn = mysql.connector.connect(**db_config(), autocommit=True)
    try:
        cur = conn.cursor()
        cur.execute(f"DROP DATABASE IF EXISTS `{database}`")
        cur.execute(f"CREATE DATABASE `{database}` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci")
        cur.execute(f"USE `{database}`")
        cur.close()
        scripts = CORE_SCRIPTS + ([SAMPLE_SCRIPT] if with_sample_data else [])
        for name in scripts:
            if verbose:
                print(f"  running {name} ...")
            run_file(conn, SQL_DIR / name)
    finally:
        conn.close()
