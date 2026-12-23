"""Draw docs/screenshots/dashboard_preview.png from data/powerbi/*.csv.

    python scripts/draw_dashboard_preview.py      (needs matplotlib)

A preview of the Power BI page described in docs/power_bi_guide.md, made with
Python from the same CSV files. Replace it with a real Power BI screenshot.
"""
from __future__ import annotations

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import pandas as pd  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
CSV = ROOT / "data" / "powerbi"
OUT = ROOT / "docs" / "screenshots" / "dashboard_preview.png"
BLUE = "#2563eb"


def main() -> None:
    movies = pd.read_csv(CSV / "v_movie_stats.csv")
    top = pd.read_csv(CSV / "v_top_rated.csv").sort_values("rank_no").head(10)
    fav = pd.read_csv(CSV / "v_favorite_genre_counts.csv").sort_values("users_with_it_as_favourite")
    genre = pd.read_csv(CSV / "v_genre_stats.csv").sort_values("ratings", ascending=False)
    monthly = pd.read_csv(CSV / "v_monthly_activity.csv")
    dist = pd.read_csv(CSV / "v_rating_distribution.csv").sort_values("rating")
    users = pd.read_csv(CSV / "v_user_summary.csv")
    devices = pd.read_csv(CSV / "v_device_stats.csv")

    total = movies["num_ratings"].sum()
    cards = [("Movies", f"{len(movies):,}"), ("Total ratings", f"{total:,}"), ("Users", f"{len(users):,}"),
             ("Average rating", f"{(movies['avg_rating'] * movies['num_ratings']).sum() / total:.2f}"),
             ("Completion", f"{devices['completed_watches'].sum() / devices['watches'].sum():.0%}")]

    fig = plt.figure(figsize=(16, 10.5), facecolor="#f8fafc")
    fig.suptitle("Movie Ratings Dashboard  (preview drawn from data/powerbi CSVs)", x=0.02, ha="left",
                 fontsize=16, weight="bold")
    grid = fig.add_gridspec(3, 6, height_ratios=[0.35, 1, 1], hspace=0.45, wspace=0.9)
    for i, (label, value) in enumerate(cards):
        ax = fig.add_subplot(grid[0, i if i < 5 else 5])
        ax.axis("off")
        ax.text(0.5, 0.62, value, ha="center", fontsize=20, weight="bold", color="#0f172a")
        ax.text(0.5, 0.15, label, ha="center", fontsize=11, color="#475569")

    ax = fig.add_subplot(grid[1, 0:3])
    ax.axis("off")
    ax.set_title("Top 10 rated movies (weighted rating)", loc="left", weight="bold")
    table = ax.table(cellText=[[r.rank_no, r.title[:42], r.release_year if pd.notna(r.release_year) else "",
                                f"{r.num_ratings:,}", f"{r.weighted_rating:.2f}"] for r in top.itertuples()],
                     colLabels=["#", "Title", "Year", "Ratings", "Weighted"], loc="upper left",
                     colWidths=[0.06, 0.6, 0.1, 0.12, 0.12], cellLoc="left")
    table.auto_set_font_size(False)
    table.set_fontsize(9)
    table.scale(1, 1.25)

    ax = fig.add_subplot(grid[1, 3:6])
    ax.barh(fav["genre"], fav["users_with_it_as_favourite"], color=BLUE)
    ax.set_title("Favourite genre of users", loc="left", weight="bold")
    ax.tick_params(labelsize=8)

    ax = fig.add_subplot(grid[2, 0:2])
    ax.bar(genre["genre"], genre["ratings"], color=BLUE)
    ax.set_title("Ratings by genre", loc="left", weight="bold")
    ax.tick_params(axis="x", rotation=70, labelsize=7)

    ax = fig.add_subplot(grid[2, 2:4])
    yearly = monthly.groupby("year")["ratings"].sum()
    ax.plot(yearly.index, yearly.values, color=BLUE, marker="o", ms=3)
    ax.set_title("Ratings per year", loc="left", weight="bold")
    ax.tick_params(labelsize=8)

    ax = fig.add_subplot(grid[2, 4:6])
    ax.bar(dist["rating"].astype(str), dist["ratings"], color=BLUE)
    ax.set_title("Star distribution", loc="left", weight="bold")
    ax.tick_params(labelsize=8)

    for a in fig.axes:
        for side in ("top", "right"):
            a.spines[side].set_visible(False)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT, dpi=110, bbox_inches="tight", facecolor=fig.get_facecolor())
    print(f"-> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
