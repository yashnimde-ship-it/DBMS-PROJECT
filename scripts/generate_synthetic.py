"""Make the parts MovieLens does not have: user profiles and watch history.

    python scripts/generate_synthetic.py      (after clean_data.py)

Reads  data/clean/{ratings,movies}.csv
Writes data/clean/{users,watch_history}.csv

Everything written here is SYNTHETIC (fixed seed, so it is reproducible):
  * users: username, example.com e-mail, age group, country, join date.
    MovieLens users are anonymous numbers, so these are made up.
  * watch_history: every rating gets a viewing a few minutes to hours
    before it (the database only lets you rate what you watched); a few
    favourites are watched again; and some movies are started and
    abandoned without a rating.
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
CLEAN = ROOT / "data" / "clean"
SEED = 2026

AGE_GROUPS = ["18-24", "25-34", "35-44", "45-54", "55+"]
AGE_P = [0.28, 0.34, 0.18, 0.12, 0.08]
COUNTRIES = ["India", "United States", "United Kingdom", "Canada", "Germany",
             "Australia", "Brazil", "France", "Japan", "Singapore"]
COUNTRY_P = [0.35, 0.22, 0.09, 0.07, 0.06, 0.05, 0.05, 0.04, 0.04, 0.03]
DEVICES = ["tv", "laptop", "mobile", "tablet"]
DEVICE_P = [0.40, 0.27, 0.25, 0.08]


def make_users(ratings: pd.DataFrame, rng: np.random.Generator) -> pd.DataFrame:
    first = pd.to_datetime(ratings.groupby("user_id")["rated_at"].min())
    ids = first.index.to_numpy()
    n = len(ids)
    # joined 1-30 days before the first rating, so every viewing is after joining
    joined = (first - pd.to_timedelta(rng.integers(1, 31, n), unit="D")).dt.date
    return pd.DataFrame({
        "user_id": ids,
        "username": [f"user_{i:03d}" for i in ids],
        "email": [f"user{i:03d}@example.com" for i in ids],
        "age_group": rng.choice(AGE_GROUPS, n, p=AGE_P),
        "country": rng.choice(COUNTRIES, n, p=COUNTRY_P),
        "joined_on": joined.to_numpy(),
    })


def make_watch_history(ratings: pd.DataFrame, rng: np.random.Generator) -> pd.DataFrame:
    rated_at = pd.to_datetime(ratings["rated_at"])
    n = len(ratings)

    # 1. the viewing behind each rating: 5 min to 10 h before it.
    #    Low ratings are more often not finished.
    progress = np.full(n, 100)
    low = ratings["rating"].to_numpy() <= 2.0
    quit_early = low & (rng.random(n) < 0.35)
    progress[quit_early] = rng.integers(30, 90, quit_early.sum())
    rated_watch = pd.DataFrame({
        "user_id": ratings["user_id"].to_numpy(),
        "movie_id": ratings["movie_id"].to_numpy(),
        "watched_at": rated_at - pd.to_timedelta(rng.integers(5, 600, n), unit="m"),
        "progress_pct": progress,
    })

    # 2. rewatches of about 4% of the 4.5 and 5 star movies, 1-365 days later
    fav = ratings[(ratings["rating"] >= 4.5).to_numpy() & (rng.random(n) < 0.04)]
    rewatch = pd.DataFrame({
        "user_id": fav["user_id"].to_numpy(),
        "movie_id": fav["movie_id"].to_numpy(),
        "watched_at": pd.to_datetime(fav["rated_at"]) + pd.to_timedelta(rng.integers(1, 366, len(fav)), unit="D"),
        "progress_pct": rng.integers(60, 101, len(fav)),
    })

    # 3. abandoned viewings: popular movies the user never rated
    popular = ratings["movie_id"].value_counts().index[:1500].to_numpy()
    rated_pairs = set(zip(ratings["user_id"], ratings["movie_id"]))
    span = ratings.assign(t=rated_at).groupby("user_id")["t"].agg(["min", "max", "size"])
    rows = []
    for user_id, (t_min, t_max, size) in span.iterrows():
        k = max(1, int(size * 0.06))
        picks = [m for m in rng.choice(popular, k * 2, replace=False) if (user_id, m) not in rated_pairs][:k]
        seconds = max(int((t_max - t_min).total_seconds()), 1)
        for m in picks:
            rows.append((user_id, m, t_min + pd.Timedelta(seconds=int(rng.integers(0, seconds))),
                         int(rng.integers(3, 60))))
    abandoned = pd.DataFrame(rows, columns=["user_id", "movie_id", "watched_at", "progress_pct"])

    wh = pd.concat([rated_watch, rewatch, abandoned], ignore_index=True)
    wh["device"] = rng.choice(DEVICES, len(wh), p=DEVICE_P)
    wh = wh.sort_values(["watched_at", "user_id", "movie_id"]).reset_index(drop=True)
    wh.insert(0, "watch_id", range(1, len(wh) + 1))
    wh["watched_at"] = wh["watched_at"].dt.strftime("%Y-%m-%d %H:%M:%S")
    return wh


def main() -> None:
    rng = np.random.default_rng(SEED)
    ratings = pd.read_csv(CLEAN / "ratings.csv")
    users = make_users(ratings, rng)
    watch = make_watch_history(ratings, rng)
    # every viewing must be on/after the join date (the trigger checks this too)
    joined = pd.to_datetime(watch["user_id"].map(users.set_index("user_id")["joined_on"]))
    assert (pd.to_datetime(watch["watched_at"]) >= joined).all()
    users.to_csv(CLEAN / "users.csv", index=False)
    watch.to_csv(CLEAN / "watch_history.csv", index=False)
    print(f"users          {len(users):7,d} rows (synthetic)")
    print(f"watch_history  {len(watch):7,d} rows (synthetic)")


if __name__ == "__main__":
    main()
