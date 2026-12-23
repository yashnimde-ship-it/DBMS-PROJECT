"""Integration tests on a throw-away copy of the full sample database."""
from __future__ import annotations

from conftest import call, query


def test_sql_self_test_all_pass(sql_tests):
    passed, failed, total = sql_tests[-1][0]
    assert failed == 0, [row for row in sql_tests[-2] if row[4] != "PASS"]
    assert passed == total > 40


def test_row_counts_match_clean_csv(conn):
    import pandas as pd
    from conftest import ROOT
    for table in ["movies", "genres", "movie_genres", "users", "watch_history", "ratings"]:
        expected = len(pd.read_csv(ROOT / "data" / "clean" / f"{table}.csv"))
        assert query(conn, f"SELECT COUNT(*) FROM {table}")[0][0] == expected, table


def test_top_rated_is_ranked_and_has_enough_votes(conn):
    rows = query(conn, "SELECT rank_no, num_ratings, weighted_rating FROM v_top_rated ORDER BY rank_no")
    min_votes = query(conn, "SELECT fn_setting('min_votes_top')")[0][0]
    assert rows and all(r[1] >= min_votes for r in rows)
    scores = [r[2] for r in rows]
    assert scores == sorted(scores, reverse=True)


def test_every_user_with_likes_has_a_favourite_genre(conn):
    missing = query(conn, """
        SELECT COUNT(*) FROM users u
         WHERE EXISTS (SELECT 1 FROM ratings r WHERE r.user_id = u.user_id AND r.rating >= 4)
           AND NOT EXISTS (SELECT 1 FROM v_user_favorite_genres f
                            WHERE f.user_id = u.user_id AND f.genre_rank = 1)""")[0][0]
    assert missing == 0


def test_popular_by_year_is_sorted_by_ratings(conn):
    rows = query(conn, "SELECT rank_in_year, num_ratings FROM v_popular_by_year WHERE release_year = 1995 ORDER BY rank_in_year")
    counts = [r[1] for r in rows]
    assert [r[0] for r in rows] == list(range(1, len(rows) + 1))
    assert counts == sorted(counts, reverse=True)


def test_recommendations_skip_seen_movies_and_match_favourite_genres(conn):
    user = query(conn, "SELECT user_id FROM v_user_summary ORDER BY ratings_count DESC LIMIT 1")[0][0]
    recs = call(conn, "sp_recommend_by_genre", (user, 20))
    assert len(recs) == 20
    seen = {r[0] for r in query(conn, "SELECT movie_id FROM ratings WHERE user_id = %s UNION "
                                      "SELECT movie_id FROM watch_history WHERE user_id = %s", (user, user))}
    assert not seen & {r[1] for r in recs}
    favourites = {r[0] for r in query(conn, "SELECT genre FROM v_user_favorite_genres "
                                            "WHERE user_id = %s AND genre_rank <= 3", (user,))}
    for rec in recs:
        assert set(rec[4].split("|")) & favourites
    assert [r[0] for r in recs] == list(range(1, 21))


def test_cold_start_user_gets_popular_movies(conn):
    cur = conn.cursor()
    cur.execute("INSERT INTO users (username, email, joined_on) VALUES ('test_cold', 'cold@example.com', '2020-01-01')")
    user = cur.lastrowid
    try:
        recs = call(conn, "sp_recommend_by_genre", (user, 5))
        assert len(recs) == 5
        assert all(r[7].startswith("Popular") for r in recs)
    finally:
        cur.execute("DELETE FROM users WHERE user_id = %s", (user,))
        cur.close()


def test_genre_stats_percentages_add_up(conn):
    total = query(conn, "SELECT SUM(pct_of_ratings) FROM v_genre_stats")[0][0]
    assert abs(float(total) - 100) < 0.2
