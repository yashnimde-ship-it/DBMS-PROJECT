"""Clean the MovieLens "latest-small" files into the shape of our tables.

    python scripts/clean_data.py

Reads  data/raw/ml-latest-small/{movies,ratings,links}.csv
Writes data/clean/{movies,genres,movie_genres,ratings}.csv
       docs/data_cleaning_report.md

What it fixes (each step is counted in the report):
  * title and year are one field in MovieLens ("Matrix, The (1999)"): split them,
    and move a trailing article back to the front ("The Matrix");
  * titles with no year, or a year outside 1874-2100, get year = NULL;
  * "(no genres listed)" becomes no genre rows;
  * the same title + year stored under two movieIds is merged into one movie,
    its genres combined and its ratings moved to the kept id;
  * a user who rated both copies keeps only the later rating;
  * IMDb ids get the "tt" prefix; missing TMDB ids become NULL;
  * ratings that are missing, outside 0.5-5.0 or not in half stars are dropped.
"""
from __future__ import annotations

import re
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw" / "ml-latest-small"
CLEAN = ROOT / "data" / "clean"
REPORT = ROOT / "docs" / "data_cleaning_report.md"

YEAR_RE = re.compile(r"^(?P<title>.*?)\s*\((?P<year>\d{4})(?:[-–]\d{0,4})?\)\s*$")
ARTICLE_RE = re.compile(r"^(?P<main>.+?), (?P<art>The|A|An)(?P<rest> \(.*\))?$")
NO_GENRES = "(no genres listed)"


def split_title(raw: str) -> tuple[str, int | None]:
    """'Matrix, The (1999)' -> ('The Matrix', 1999); no year -> (title, None)."""
    raw = " ".join(str(raw).split())
    year = None
    m = YEAR_RE.match(raw)
    if m:
        raw, year = m.group("title"), int(m.group("year"))
        if not 1874 <= year <= 2100:
            year = None
    m = ARTICLE_RE.match(raw)
    if m:
        raw = f"{m.group('art')} {m.group('main')}{m.group('rest') or ''}"
    return raw.strip(), year


def imdb_id(value) -> str | None:
    if pd.isna(value):
        return None
    return f"tt{int(value):07d}"


def clean(raw_dir: Path = RAW) -> tuple[dict[str, pd.DataFrame], dict[str, int]]:
    stats: dict[str, int] = {}
    movies = pd.read_csv(raw_dir / "movies.csv", dtype={"movieId": "Int64"})
    ratings = pd.read_csv(raw_dir / "ratings.csv")
    links = pd.read_csv(raw_dir / "links.csv", dtype={"imdbId": "Int64", "tmdbId": "Int64"})
    stats["raw_movies"], stats["raw_ratings"], stats["raw_links"] = len(movies), len(ratings), len(links)

    # ---- movies: title / year ------------------------------------------
    parts = movies["title"].map(split_title)
    movies["clean_title"] = parts.map(lambda p: p[0])
    movies["release_year"] = parts.map(lambda p: p[1]).astype("Int64")
    stats["year_missing"] = int(movies["release_year"].isna().sum())
    no_year = movies["title"].map(lambda t: YEAR_RE.sub(r"\g<title>", " ".join(str(t).split())))
    stats["article_moved"] = int(no_year.map(lambda t: bool(ARTICLE_RE.match(t))).sum())
    stats["blank_title_dropped"] = int((movies["clean_title"] == "").sum())
    movies = movies[movies["clean_title"] != ""]

    # ---- duplicates: same title + year under several ids ----------------
    counts = ratings.groupby("movieId").size()
    movies["n_ratings"] = movies["movieId"].map(counts).fillna(0).astype(int)
    movies = movies.sort_values(["n_ratings", "movieId"], ascending=[False, True])
    key = movies["clean_title"].str.lower() + "|" + movies["release_year"].astype("string").fillna("")
    keep_id = movies.groupby(key)["movieId"].transform("first")
    remap = dict(zip(movies["movieId"], keep_id))
    dup_ids = [old for old, new in remap.items() if old != new]
    stats["duplicate_movies_merged"] = len(dup_ids)

    # genres of merged copies are combined
    movies["movieId"] = keep_id
    genre_rows = (movies.assign(genre=movies["genres"].str.split("|")).explode("genre")
                  [["movieId", "genre"]])
    genre_rows["genre"] = genre_rows["genre"].str.strip()
    stats["movies_without_genre"] = int(
        movies.groupby("movieId")["genres"].apply(lambda g: (g == NO_GENRES).all()).sum())
    genre_rows = genre_rows[(genre_rows["genre"] != NO_GENRES) & genre_rows["genre"].ne("")]
    genre_rows = genre_rows.drop_duplicates()

    movies = movies.drop_duplicates("movieId", keep="first")

    # ---- links ----------------------------------------------------------
    links["movieId"] = links["movieId"].map(remap)
    links = links.dropna(subset=["movieId"]).drop_duplicates("movieId")
    links["imdb_id"] = links["imdbId"].map(imdb_id)
    links.loc[links["imdb_id"].duplicated(keep="first") & links["imdb_id"].notna(), "imdb_id"] = None
    stats["tmdb_missing"] = int(links["tmdbId"].isna().sum())
    movies = movies.merge(links[["movieId", "imdb_id", "tmdbId"]], on="movieId", how="left")

    # ---- ratings --------------------------------------------------------
    before = len(ratings)
    ratings = ratings.dropna(subset=["userId", "movieId", "rating", "timestamp"])
    valid = ratings["rating"].between(0.5, 5.0) & ((ratings["rating"] * 2) % 1 == 0)
    ratings = ratings[valid]
    stats["invalid_ratings_dropped"] = before - len(ratings)
    ratings = ratings.assign(movieId=ratings["movieId"].map(remap))
    unknown = ratings["movieId"].isna()
    stats["ratings_unknown_movie_dropped"] = int(unknown.sum())
    ratings = ratings[~unknown]
    ratings = ratings.sort_values("timestamp")
    dup = ratings.duplicated(["userId", "movieId"], keep="last")
    stats["duplicate_ratings_dropped"] = int(dup.sum())
    ratings = ratings[~dup]

    out_movies = pd.DataFrame({
        "movie_id": movies["movieId"].astype(int),
        "title": movies["clean_title"],
        "release_year": movies["release_year"],
        "imdb_id": movies["imdb_id"],
        "tmdb_id": movies["tmdbId"],
    }).sort_values("movie_id")
    genres = sorted(genre_rows["genre"].unique())
    out_genres = pd.DataFrame({"genre_id": range(1, len(genres) + 1), "genre_name": genres})
    gid = dict(zip(out_genres["genre_name"], out_genres["genre_id"]))
    out_mg = pd.DataFrame({"movie_id": genre_rows["movieId"].astype(int),
                           "genre_id": genre_rows["genre"].map(gid)}).sort_values(["movie_id", "genre_id"])
    out_ratings = pd.DataFrame({
        "user_id": ratings["userId"].astype(int),
        "movie_id": ratings["movieId"].astype(int),
        "rating": ratings["rating"].round(1),
        "rated_at": pd.to_datetime(ratings["timestamp"], unit="s").dt.strftime("%Y-%m-%d %H:%M:%S"),
    }).sort_values(["rated_at", "user_id", "movie_id"])

    stats.update(clean_movies=len(out_movies), clean_genres=len(out_genres),
                 clean_movie_genres=len(out_mg), clean_ratings=len(out_ratings),
                 clean_users=out_ratings["user_id"].nunique())
    stats["dup_examples"] = dup_ids[:10]  # type: ignore[assignment]
    return {"movies": out_movies, "genres": out_genres, "movie_genres": out_mg,
            "ratings": out_ratings}, stats


def write_report(stats: dict, path: Path = REPORT) -> None:
    rows = [
        ("Title and year split, year missing or invalid -> NULL", stats["year_missing"]),
        ('Trailing article moved to the front ("Matrix, The" -> "The Matrix")', stats["article_moved"]),
        ("Movies with a blank title dropped", stats["blank_title_dropped"]),
        ("Duplicate movies (same title + year) merged", stats["duplicate_movies_merged"]),
        ('Movies with "(no genres listed)" -> no genre rows', stats["movies_without_genre"]),
        ("Movies with no TMDB id -> NULL", stats["tmdb_missing"]),
        ("Ratings missing a value or not 0.5-5.0 in half stars, dropped", stats["invalid_ratings_dropped"]),
        ("Ratings for unknown movies dropped", stats["ratings_unknown_movie_dropped"]),
        ("Duplicate ratings after the merge (same user + movie), older one dropped", stats["duplicate_ratings_dropped"]),
    ]
    lines = [
        "# Data Cleaning Report",
        "",
        "Generated by `scripts/clean_data.py` from the MovieLens `ml-latest-small` files.",
        "",
        "| | Raw | Clean |",
        "|---|---:|---:|",
        f"| Movies | {stats['raw_movies']:,} | {stats['clean_movies']:,} |",
        f"| Ratings | {stats['raw_ratings']:,} | {stats['clean_ratings']:,} |",
        f"| Users (from ratings) | | {stats['clean_users']:,} |",
        f"| Genres | | {stats['clean_genres']} |",
        f"| Movie-genre links | | {stats['clean_movie_genres']:,} |",
        "",
        "## Fixes",
        "",
        "| Problem | Rows |",
        "|---|---:|",
        *[f"| {label} | {n:,} |" for label, n in rows],
        "",
        f"Merged duplicate movieIds (first 10): {', '.join(map(str, stats['dup_examples'])) or 'none'}.",
        "",
    ]
    path.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    tables, stats = clean()
    CLEAN.mkdir(parents=True, exist_ok=True)
    for name, df in tables.items():
        df.to_csv(CLEAN / f"{name}.csv", index=False)
        print(f"{name:14s} {len(df):7,d} rows")
    write_report(stats)
    print(f"report -> {REPORT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
