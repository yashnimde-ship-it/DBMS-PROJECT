"""Export the reporting views to CSV for Power BI (see docs/power_bi_guide.md).

    python scripts/export_powerbi_csv.py          # reads LMS_DB_* env vars, like the app

Writes data/powerbi/<view>.csv. Rerun whenever the data changes: views that use
CURDATE() (overdue, days left) are a snapshot of the day you export.
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "app"))

from db import Database, default_config  # noqa: E402

VIEWS = ["v_book_catalog", "v_most_borrowed", "v_monthly_activity", "v_genre_stats",
         "v_overdue_loans", "v_fine_details", "v_member_summary"]
OUT = ROOT / "data" / "powerbi"


def export(db: Database, out: Path = OUT) -> dict[str, int]:
    out.mkdir(parents=True, exist_ok=True)
    counts = {}
    for view in VIEWS:
        df = db.query_df(f"SELECT * FROM {view}")
        df.to_csv(out / f"{view}.csv", index=False)
        counts[view] = len(df)
    return counts


if __name__ == "__main__":
    for view, rows in export(Database(default_config())).items():
        print(f"{view:22s} {rows:5d} rows")
