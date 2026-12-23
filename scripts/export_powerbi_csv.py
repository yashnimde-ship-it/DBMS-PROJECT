"""Export the reporting views to CSV for Power BI (see docs/power_bi_guide.md).

    python scripts/export_powerbi_csv.py      # reads MRD_DB_* env vars

Writes data/powerbi/<view>.csv, plus recommendations_sample.csv: the top 10
genre-based recommendations for the first 50 users (a procedure result
cannot be loaded into Power BI directly).
"""
from __future__ import annotations

import csv
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import mysql.connector  # noqa: E402

from sql_runner import db_config  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "powerbi"
VIEWS = ["v_movie_stats", "v_top_rated", "v_genre_stats", "v_favorite_genre_counts",
         "v_popular_by_year", "v_monthly_activity", "v_rating_distribution",
         "v_user_summary", "v_device_stats"]
SAMPLE_USERS = 50


def write(path: Path, columns: list[str], rows: list[tuple]) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(columns)
        w.writerows(rows)


def export(database: str = "movie_db", out: Path = OUT) -> dict[str, int]:
    out.mkdir(parents=True, exist_ok=True)
    conn = mysql.connector.connect(**db_config(database))
    cur = conn.cursor()
    counts = {}
    for view in VIEWS:
        cur.execute(f"SELECT * FROM {view}")
        rows = cur.fetchall()
        write(out / f"{view}.csv", [d[0] for d in cur.description], rows)
        counts[view] = len(rows)

    cur.execute("SELECT user_id FROM users ORDER BY user_id LIMIT %s", (SAMPLE_USERS,))
    rec_rows, columns = [], None
    for (user_id,) in cur.fetchall():
        cur.callproc("sp_recommend_by_genre", (user_id, 10))
        for result in cur.stored_results():
            columns = ["user_id"] + [d[0] for d in result.description]
            rec_rows += [(user_id, *row) for row in result.fetchall()]
    write(out / "recommendations_sample.csv", columns or ["user_id"], rec_rows)
    counts["recommendations_sample"] = len(rec_rows)
    conn.close()
    return counts


if __name__ == "__main__":
    for name, rows in export().items():
        print(f"{name:26s} {rows:7,d} rows")
