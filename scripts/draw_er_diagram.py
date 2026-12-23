"""Draw docs/er_diagram.png (the same model as docs/er_diagram.mmd).

    python scripts/draw_er_diagram.py        (needs matplotlib)
"""
from __future__ import annotations

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.patches import FancyBboxPatch  # noqa: E402

OUT = Path(__file__).resolve().parents[1] / "docs" / "er_diagram.png"

# name: (x, y, columns)  - PK/FK markers in the column text
TABLES = {
    "users": (0.5, 8.0, ["PK user_id", "UK username", "UK email", "age_group", "country", "joined_on"]),
    "ratings": (5.0, 8.0, ["PK rating_id", "FK user_id", "FK movie_id", "rating 0.5-5.0", "rated_at",
                           "UK (user_id, movie_id)"]),
    "movies": (5.0, 4.0, ["PK movie_id", "title", "release_year", "UK imdb_id", "tmdb_id",
                          "UK (title, release_year)"]),
    "watch_history": (0.5, 4.0, ["PK watch_id", "FK user_id", "FK movie_id", "watched_at", "progress_pct",
                                 "device", "completed (generated)"]),
    "movie_genres": (9.5, 4.0, ["PK,FK movie_id", "PK,FK genre_id"]),
    "genres": (13.6, 4.0, ["PK genre_id", "UK genre_name"]),
    "rating_audit": (9.5, 8.0, ["PK audit_id", "rating_id", "user_id", "movie_id", "action", "old_rating",
                                "new_rating", "changed_at"]),
}
W, ROW, HEAD = 3.4, 0.36, 0.5
# (from, to, label) : "from" is the one side, "to" the many side
LINKS = [("users", "ratings", "gives"), ("movies", "ratings", "receives"),
         ("users", "watch_history", "watches"), ("movies", "watch_history", "is watched in"),
         ("movies", "movie_genres", "has"), ("genres", "movie_genres", "tags"),
         ("ratings", "rating_audit", "trigger log")]


def box(name):
    x, y, cols = TABLES[name]
    return x, y - HEAD - ROW * len(cols), W, HEAD + ROW * len(cols)


def anchor(a, b):
    ax, ay, aw, ah = box(a)
    bx, by, bw, bh = box(b)
    acx, acy, bcx, bcy = ax + aw / 2, ay + ah / 2, bx + bw / 2, by + bh / 2
    if abs(acx - bcx) > abs(acy - bcy):          # side by side
        return ((ax + aw, acy), (bx, bcy)) if acx < bcx else ((ax, acy), (bx + bw, bcy))
    return ((acx, ay), (bcx, by + bh)) if acy > bcy else ((acx, ay + ah), (bcx, by))


def main() -> None:
    fig, ax = plt.subplots(figsize=(18, 9))
    for name, (x, y, cols) in TABLES.items():
        bx, by, bw, bh = box(name)
        ax.add_patch(FancyBboxPatch((bx, by), bw, bh, boxstyle="round,pad=0.02", fc="#ffffff", ec="#334155", lw=1.4))
        ax.add_patch(FancyBboxPatch((bx, y - HEAD), bw, HEAD, boxstyle="round,pad=0.02", fc="#1e3a5f", ec="#334155", lw=1.4))
        ax.text(bx + bw / 2, y - HEAD / 2, name, ha="center", va="center", color="white", fontsize=12, weight="bold")
        for i, col in enumerate(cols):
            weight = "bold" if col.startswith(("PK", "FK")) else "normal"
            ax.text(bx + 0.12, y - HEAD - ROW * (i + 0.5), col, va="center", fontsize=9.5, weight=weight, color="#0f172a")
    for a, b, label in LINKS:
        (x1, y1), (x2, y2) = anchor(a, b)
        ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                    arrowprops=dict(arrowstyle="-|>", color="#64748b", lw=1.3, shrinkA=2, shrinkB=2))
        ax.text((x1 + x2) / 2, (y1 + y2) / 2 + 0.12, f"{label}  1 : N", ha="center", fontsize=8.5,
                color="#475569", bbox=dict(fc="white", ec="none", pad=1))
    ax.text(0.5, 8.6, "Movie Ratings & Recommendation Database (movie_db) - ER diagram", fontsize=15, weight="bold")
    ax.text(0.5, 0.45, "Arrows point from the 1 side to the many side. movies <-> genres is many-to-many through "
            "movie_genres.", fontsize=9.5, color="#475569")
    ax.set_xlim(0, 17.5)
    ax.set_ylim(0.2, 9.0)
    ax.axis("off")
    fig.savefig(OUT, dpi=130, bbox_inches="tight", facecolor="white")
    print(f"-> {OUT}")


if __name__ == "__main__":
    main()
