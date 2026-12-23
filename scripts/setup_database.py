"""One-command database setup (alternative to running the scripts in Workbench).

Usage:
    python scripts/setup_database.py                    # movie_db with sample data
    python scripts/setup_database.py --no-sample        # empty schema only
    python scripts/setup_database.py --database movies  # different database name

Connection settings come from MRD_DB_HOST, MRD_DB_PORT, MRD_DB_USER and
MRD_DB_PASSWORD (defaults: localhost, 3306, root, empty password).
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
    parser.add_argument("--database", default="movie_db")
    parser.add_argument("--no-sample", action="store_true", help="skip 05_sample_data.sql")
    args = parser.parse_args()

    print(f"Creating database '{args.database}' ...")
    create_database(args.database, with_sample_data=not args.no_sample, verbose=True)

    conn = mysql.connector.connect(**db_config(args.database))
    cur = conn.cursor()
    print("\nRow counts:")
    for table in ["genres", "movies", "movie_genres", "users", "watch_history", "ratings"]:
        cur.execute(f"SELECT COUNT(*) FROM {table}")
        print(f"  {table:14s} {cur.fetchone()[0]:7,d}")
    conn.close()
    print("\nDone.")


if __name__ == "__main__":
    main()
