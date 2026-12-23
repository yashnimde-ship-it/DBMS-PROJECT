-- =====================================================================
-- 06_crud_and_reports.sql  -  CRUD walk-through + the required reports
-- Part A changes data inside a transaction and ROLLS BACK at the end,
-- so running this file leaves the sample data as it was.
-- =====================================================================

-- =====================================================================
-- PART A : CRUD (CREATE / ALTER / INSERT / UPDATE / DELETE)
-- =====================================================================
START TRANSACTION;

-- INSERT: a new user, a viewing, then a rating (trigger checks the viewing)
INSERT INTO users (username, email, age_group, country, joined_on)
VALUES ('demo_viewer', 'Demo.Viewer@Example.com', '18-24', 'India', '2024-01-01');
SET @u = LAST_INSERT_ID();
SELECT user_id, username, email FROM users WHERE user_id = @u;      -- e-mail lower-cased by trigger

SET @m = (SELECT movie_id FROM v_top_rated ORDER BY rank_no LIMIT 1);
CALL sp_log_watch(@u, @m, 100, 'mobile', @w);
INSERT INTO ratings (user_id, movie_id, rating) VALUES (@u, @m, 4.5);

-- UPDATE: change the rating (trigger writes rating_audit)
UPDATE ratings SET rating = 5.0 WHERE user_id = @u AND movie_id = @m;
SELECT action, old_rating, new_rating FROM rating_audit WHERE user_id = @u;

-- add a movie with genres in one transaction-safe procedure call
-- (sp_add_movie COMMITs itself, so it is shown here as a comment)
-- CALL sp_add_movie('My College Film', 2026, 'Drama,Comedy', @new_movie);

-- DELETE: remove the rating (audited), then the user (cascades)
DELETE FROM ratings WHERE user_id = @u AND movie_id = @m;
DELETE FROM users WHERE user_id = @u;

ROLLBACK;

-- ALTER: add, use and drop a column (DDL commits on its own in MySQL,
-- so the column is dropped again explicitly)
ALTER TABLE movies ADD COLUMN runtime_min SMALLINT NULL CHECK (runtime_min IS NULL OR runtime_min > 0);
UPDATE movies SET runtime_min = 81 WHERE title = 'Toy Story' AND release_year = 1995;
SELECT title, release_year, runtime_min FROM movies WHERE runtime_min IS NOT NULL;
ALTER TABLE movies DROP COLUMN runtime_min;

-- =====================================================================
-- PART B : REQUIRED OUTPUTS
-- =====================================================================

-- 1. Top-rated movies (weighted rating, at least min_votes_top ratings)
SELECT rank_no, title, release_year, num_ratings, avg_rating, weighted_rating
  FROM v_top_rated
 WHERE rank_no <= 10
 ORDER BY rank_no;

-- 1b. Top-rated inside one genre
CALL sp_top_rated('Sci-Fi', 10);

-- 2. Favourite genres: per user (first 10 users) ...
SELECT user_id, genre, liked_count, avg_rating
  FROM v_user_favorite_genres
 WHERE genre_rank = 1 AND user_id <= 10
 ORDER BY user_id;

-- 2b. ... and across all users
SELECT genre, users_with_it_as_favourite
  FROM v_favorite_genre_counts
 ORDER BY users_with_it_as_favourite DESC;

-- 3. Popular movies by year: top 3 per release year, 1995-2000
CALL sp_popular_by_year(1995, 2000, 3);

-- 4. Genre-based recommendations for user 1
CALL sp_recommend_by_genre(1, 10);

-- =====================================================================
-- PART C : JOINS, AGGREGATES, SUBQUERIES, CTEs, WINDOW FUNCTIONS
-- =====================================================================

-- INNER JOIN across the many-to-many link: genres of one movie
SELECT m.title, g.genre_name
  FROM movies m
  JOIN movie_genres mg ON mg.movie_id = m.movie_id
  JOIN genres g        ON g.genre_id  = mg.genre_id
 WHERE m.title = 'The Matrix';

-- LEFT JOIN: movies nobody has rated
SELECT COUNT(*) AS movies_without_ratings
  FROM movies m LEFT JOIN ratings r ON r.movie_id = m.movie_id
 WHERE r.rating_id IS NULL;

-- GROUP BY + HAVING: genres with more than 500 movies
SELECT g.genre_name, COUNT(*) AS movies
  FROM genres g JOIN movie_genres mg ON mg.genre_id = g.genre_id
 GROUP BY g.genre_name
HAVING COUNT(*) > 500
 ORDER BY movies DESC;

-- Scalar subquery: movies rated above the overall average by 100+ people
SELECT title, num_ratings, avg_rating
  FROM v_movie_stats
 WHERE num_ratings >= 100
   AND avg_rating > (SELECT AVG(rating) FROM ratings)
 ORDER BY avg_rating DESC
 LIMIT 10;

-- Correlated subquery: each user's highest-rated movie (ties: latest)
SELECT r.user_id, m.title, r.rating
  FROM ratings r JOIN movies m ON m.movie_id = r.movie_id
 WHERE r.user_id <= 5
   AND r.rated_at = (SELECT MAX(r2.rated_at) FROM ratings r2
                      WHERE r2.user_id = r.user_id
                        AND r2.rating = (SELECT MAX(rating) FROM ratings r3 WHERE r3.user_id = r.user_id))
 ORDER BY r.user_id;

-- EXISTS / NOT EXISTS: started but never rated (abandoned viewings)
SELECT u.username, COUNT(*) AS abandoned
  FROM watch_history w JOIN users u ON u.user_id = w.user_id
 WHERE w.completed = 0
   AND NOT EXISTS (SELECT 1 FROM ratings r WHERE r.user_id = w.user_id AND r.movie_id = w.movie_id)
 GROUP BY u.username
 ORDER BY abandoned DESC
 LIMIT 5;

-- CTE + window: how each user's rating compares with the movie average
WITH movie_avg AS (
    SELECT movie_id, AVG(rating) AS avg_rating FROM ratings GROUP BY movie_id)
SELECT r.user_id,
       ROUND(AVG(r.rating - ma.avg_rating), 3) AS harshness,   -- below 0 = harsher than average
       RANK() OVER (ORDER BY AVG(r.rating - ma.avg_rating))    AS harshest_rank
  FROM ratings r JOIN movie_avg ma ON ma.movie_id = r.movie_id
 GROUP BY r.user_id
 ORDER BY harshest_rank
 LIMIT 10;

-- Window: running total and month-on-month change (LAG)
SELECT month_start, ratings, change_vs_prev_month, running_total
  FROM v_monthly_activity
 WHERE year = 2016;

-- Window: share of each star value (SUM() OVER ())
SELECT * FROM v_rating_distribution ORDER BY rating;

-- Window: NTILE activity quartiles
SELECT activity_quartile, COUNT(*) AS users, MIN(ratings_count) AS min_ratings, MAX(ratings_count) AS max_ratings
  FROM v_user_summary
 GROUP BY activity_quartile
 ORDER BY activity_quartile;

-- Date functions: ratings by weekday and by decade of release
SELECT DAYNAME(rated_at) AS weekday, COUNT(*) AS ratings
  FROM ratings GROUP BY DAYNAME(rated_at), DAYOFWEEK(rated_at)
 ORDER BY DAYOFWEEK(rated_at);
SELECT decade, COUNT(*) AS movies, ROUND(AVG(avg_rating), 2) AS avg_rating
  FROM v_movie_stats WHERE decade IS NOT NULL
 GROUP BY decade ORDER BY decade;

-- Devices and completion
SELECT * FROM v_device_stats ORDER BY watches DESC;

-- One user's full profile
CALL sp_user_profile(1);
