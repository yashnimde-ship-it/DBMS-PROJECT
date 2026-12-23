"""The cleaning rules, on a tiny MovieLens-shaped fixture (tests/fixtures/ml-mini)."""
from __future__ import annotations

from pathlib import Path

import pytest

from clean_data import clean, split_title

FIXTURE = Path(__file__).parent / "fixtures" / "ml-mini"


@pytest.mark.parametrize("raw, expected", [
    ("Toy Story (1995)", ("Toy Story", 1995)),
    ("Matrix, The (1999)", ("The Matrix", 1999)),
    ("City of Lost Children, The (Cité des enfants perdus, La) (1995)",
     ("The City of Lost Children (Cité des enfants perdus, La)", 1995)),
    ("Babylon 5", ("Babylon 5", None)),
    ("Stranger Things (2016–)", ("Stranger Things", 2016)),
    ("  Heat   (1995) ", ("Heat", 1995)),
    ("Old Film (1066)", ("Old Film", None)),
])
def test_split_title(raw, expected):
    assert split_title(raw) == expected


@pytest.fixture(scope="module")
def cleaned():
    return clean(FIXTURE)


def test_duplicate_movie_merged(cleaned):
    tables, stats = cleaned
    movies = tables["movies"]
    assert stats["duplicate_movies_merged"] == 1
    assert (movies["title"] == "Emma").sum() == 1
    emma = movies.loc[movies["title"] == "Emma", "movie_id"].item()
    genres = tables["genres"].set_index("genre_id")["genre_name"]
    emma_genres = set(tables["movie_genres"].query("movie_id == @emma")["genre_id"].map(genres))
    assert emma_genres == {"Comedy", "Drama", "Romance"}


def test_user_who_rated_both_copies_keeps_latest(cleaned):
    tables, stats = cleaned
    r = tables["ratings"].query("user_id == 1 and movie_id == 4")
    assert len(r) == 1 and r["rating"].item() == 4.5
    assert stats["duplicate_ratings_dropped"] == 1


def test_invalid_and_orphan_ratings_dropped(cleaned):
    tables, stats = cleaned
    ratings = tables["ratings"]
    assert stats["invalid_ratings_dropped"] == 3          # 6.0, 2.3 and a blank rating
    assert stats["ratings_unknown_movie_dropped"] == 1     # movieId 99
    assert ratings["rating"].between(0.5, 5).all()
    assert ((ratings["rating"] * 2) % 1 == 0).all()


def test_no_genres_listed_becomes_no_rows(cleaned):
    tables, _ = cleaned
    doc_id = tables["movies"].query("title == 'Some Doc'")["movie_id"].item()
    assert doc_id not in set(tables["movie_genres"]["movie_id"])
    assert "(no genres listed)" not in set(tables["genres"]["genre_name"])


def test_links_cleaned(cleaned):
    movies = cleaned[0]["movies"].set_index("title")
    assert movies.loc["The Matrix", "imdb_id"] == "tt0133093"
    assert movies["imdb_id"].is_unique
    assert movies["tmdb_id"].isna().sum() == 1             # Babylon 5
