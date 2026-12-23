-- =====================================================================
-- 04_views.sql  -  reporting views (CTEs and window functions)
-- These are also the tables the Power BI dashboard reads.
-- =====================================================================

-- ---------------------------------------------------------------------
-- v_movie_stats : one row per movie with its rating statistics.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_movie_stats AS
WITH global_avg AS (
        SELECT AVG(rating) AS c,
               (SELECT setting_value FROM app_settings WHERE setting_key = 'prior_votes') AS m
          FROM ratings),
     per_movie AS (
        SELECT movie_id, COUNT(*) AS num_ratings, AVG(rating) AS avg_rating, MAX(rated_at) AS last_rated
          FROM ratings GROUP BY movie_id),
     genre_list AS (
        SELECT mg.movie_id, GROUP_CONCAT(g.genre_name ORDER BY g.genre_name SEPARATOR '|') AS genres
          FROM movie_genres mg JOIN genres g ON g.genre_id = mg.genre_id
         GROUP BY mg.movie_id)
SELECT m.movie_id,
       m.title,
       m.release_year,
       FLOOR(m.release_year / 10) * 10                   AS decade,
       COALESCE(gl.genres, '(no genres listed)')         AS genres,
       COALESCE(pm.num_ratings, 0)                       AS num_ratings,
       ROUND(pm.avg_rating, 3)                           AS avg_rating,
       ROUND(fn_weighted_rating(pm.avg_rating, pm.num_ratings, ga.c, ga.m), 3) AS weighted_rating,
       fn_rating_band(pm.avg_rating)                     AS rating_band,
       pm.last_rated
  FROM movies m
  CROSS JOIN global_avg ga
  LEFT JOIN per_movie  pm ON pm.movie_id = m.movie_id
  LEFT JOIN genre_list gl ON gl.movie_id = m.movie_id;

-- ---------------------------------------------------------------------
-- v_top_rated : required output 1. Weighted rating, enough votes only.
-- DENSE_RANK gives tied movies the same rank.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_top_rated AS
SELECT DENSE_RANK() OVER (ORDER BY weighted_rating DESC) AS rank_no,
       movie_id, title, release_year, genres, num_ratings, avg_rating, weighted_rating
  FROM v_movie_stats
 WHERE num_ratings >= (SELECT setting_value FROM app_settings WHERE setting_key = 'min_votes_top');

-- ---------------------------------------------------------------------
-- v_user_favorite_genres : required output 2. For every user and genre,
-- how often they liked it; genre_rank = 1 is the favourite.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_user_favorite_genres AS
WITH setting AS (
        SELECT setting_value AS like_threshold FROM app_settings WHERE setting_key = 'like_threshold'),
     per_genre AS (
        SELECT r.user_id, g.genre_name AS genre,
               COUNT(*)                                  AS ratings_count,
               SUM(r.rating >= s.like_threshold)         AS liked_count,
               ROUND(AVG(r.rating), 3)                   AS avg_rating
          FROM ratings r
          CROSS JOIN setting s
          JOIN movie_genres mg ON mg.movie_id = r.movie_id
          JOIN genres g        ON g.genre_id  = mg.genre_id
         GROUP BY r.user_id, g.genre_name)
SELECT user_id, genre, ratings_count, liked_count, avg_rating,
       RANK() OVER (PARTITION BY user_id ORDER BY liked_count DESC, avg_rating DESC) AS genre_rank
  FROM per_genre;

-- ---------------------------------------------------------------------
-- v_favorite_genre_counts : how many users have each genre as favourite
-- (ties count for every tied genre).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_favorite_genre_counts AS
SELECT genre, COUNT(*) AS users_with_it_as_favourite
  FROM v_user_favorite_genres
 WHERE genre_rank = 1 AND liked_count > 0
 GROUP BY genre;

-- ---------------------------------------------------------------------
-- v_popular_by_year : required output 3. Movies ranked by number of
-- ratings inside their release year (ROW_NUMBER = no ties).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_popular_by_year AS
SELECT release_year,
       ROW_NUMBER() OVER (PARTITION BY release_year ORDER BY num_ratings DESC, weighted_rating DESC) AS rank_in_year,
       movie_id, title, genres, num_ratings, avg_rating, weighted_rating
  FROM v_movie_stats
 WHERE release_year IS NOT NULL AND num_ratings > 0;

-- ---------------------------------------------------------------------
-- v_genre_stats : popularity and quality of each genre.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_genre_stats AS
WITH per_genre AS (
        SELECT g.genre_name AS genre,
               COUNT(DISTINCT mg.movie_id) AS movies,
               COUNT(r.rating_id)          AS ratings,
               ROUND(AVG(r.rating), 3)     AS avg_rating
          FROM genres g
          JOIN movie_genres mg ON mg.genre_id = g.genre_id
          LEFT JOIN ratings r  ON r.movie_id  = mg.movie_id
         GROUP BY g.genre_name)
SELECT genre, movies, ratings, avg_rating,
       ROUND(100 * ratings / SUM(ratings) OVER (), 2)        AS pct_of_ratings,
       RANK() OVER (ORDER BY ratings DESC)                   AS popularity_rank,
       RANK() OVER (ORDER BY avg_rating DESC)                AS quality_rank
  FROM per_genre;

-- ---------------------------------------------------------------------
-- v_monthly_activity : ratings per month with running total and change
-- from the month before (LAG).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_monthly_activity AS
WITH per_month AS (
        SELECT DATE_FORMAT(rated_at, '%Y-%m-01') AS month_start,
               COUNT(*)                          AS ratings,
               COUNT(DISTINCT user_id)           AS active_users,
               ROUND(AVG(rating), 3)             AS avg_rating
          FROM ratings
         GROUP BY DATE_FORMAT(rated_at, '%Y-%m-01'))
SELECT CAST(month_start AS DATE)                               AS month_start,
       YEAR(month_start)                                       AS year,
       ratings, active_users, avg_rating,
       ratings - LAG(ratings) OVER (ORDER BY month_start)      AS change_vs_prev_month,
       SUM(ratings) OVER (ORDER BY month_start)                AS running_total
  FROM per_month;

-- ---------------------------------------------------------------------
-- v_rating_distribution : how many ratings of each star value.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_rating_distribution AS
SELECT rating, COUNT(*) AS ratings,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
  FROM ratings
 GROUP BY rating;

-- ---------------------------------------------------------------------
-- v_user_summary : one row per user. NTILE(4) puts users into activity
-- quartiles (4 = most active).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_user_summary AS
WITH r AS (
        SELECT user_id, COUNT(*) AS ratings_count, ROUND(AVG(rating), 3) AS avg_rating,
               MIN(rated_at) AS first_rating, MAX(rated_at) AS last_rating
          FROM ratings GROUP BY user_id),
     w AS (
        SELECT user_id, COUNT(*) AS watches, ROUND(100 * AVG(completed), 1) AS completion_pct
          FROM watch_history GROUP BY user_id),
     fav AS (
        SELECT user_id, MIN(genre) AS favorite_genre
          FROM v_user_favorite_genres
         WHERE genre_rank = 1 AND liked_count > 0
         GROUP BY user_id)
SELECT u.user_id, u.username, u.age_group, u.country, u.joined_on,
       COALESCE(r.ratings_count, 0) AS ratings_count,
       r.avg_rating,
       COALESCE(w.watches, 0)       AS watches,
       w.completion_pct,
       fav.favorite_genre,
       r.first_rating, r.last_rating,
       NTILE(4) OVER (ORDER BY COALESCE(r.ratings_count, 0)) AS activity_quartile
  FROM users u
  LEFT JOIN r   ON r.user_id   = u.user_id
  LEFT JOIN w   ON w.user_id   = u.user_id
  LEFT JOIN fav ON fav.user_id = u.user_id;

-- ---------------------------------------------------------------------
-- v_device_stats : where people watch and how often they finish.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_device_stats AS
SELECT device,
       COUNT(*)                                  AS watches,
       SUM(completed)                            AS completed_watches,
       ROUND(100 * AVG(completed), 1)            AS completion_pct,
       ROUND(AVG(progress_pct), 1)               AS avg_progress_pct
  FROM watch_history
 GROUP BY device;
