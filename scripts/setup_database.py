"""One-command database setup (alternative to running the scripts in Workbench).

Usage:
    python scripts/setup_database.py                 # library_db with sample data
    python scripts/setup_database.py --no-sample     # empty schema only
    python scripts/setup_database.py --database lms  # different database name

Connection settings come from LMS_DB_HOST, LMS_DB_PORT, LMS_DB_USER and
LMS_DB_PASSWORD (defaults: localhost, 3306, root, empty password).
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import mysql.connector  # noqa: E402

from sql_runner import create_database, db_config  # noqa: E402


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--database", default="library_db")
    parser.add_argument("--no-sample", action="store_true", help="skip 05_sample_data.sql")
    args = parser.parse_args()

    print(f"Creating database '{args.database}' ...")
    create_database(args.database, with_sample_data=not args.no_sample, verbose=True)

    conn = mysql.connector.connect(**db_config(args.database))
    cur = conn.cursor()
    print("\nRow counts:")
    for table in ["authors", "books", "book_copies", "members", "loans", "returns", "fines"]:
        cur.execute(f"SELECT COUNT(*) FROM {table}")
        print(f"  {table:12s} {cur.fetchone()[0]:5d}")
    conn.close()
    print("\nDone.")


if __name__ == "__main__":
    main()
