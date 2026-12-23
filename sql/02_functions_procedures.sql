-- =====================================================================
-- 02_functions_procedures.sql  -  stored functions and procedures
-- The procedures that change data run inside a transaction and roll back
-- completely if any step fails.
-- Procedures that read views (sp_top_rated, sp_recommend_by_genre, ...)
-- can be created before 04_views.sql; MySQL resolves names when they run.
-- =====================================================================

DROP FUNCTION  IF EXISTS fn_weighted_rating;
DROP FUNCTION  IF EXISTS fn_rating_band;
DROP FUNCTION  IF EXISTS fn_setting;
DROP FUNCTION  IF EXISTS fn_user_favorite_genre;
DROP PROCEDURE IF EXISTS sp_log_watch;
DROP PROCEDURE IF EXISTS sp_rate_movie;
DROP PROCEDURE IF EXISTS sp_add_movie;
DROP PROCEDURE IF EXISTS sp_top_rated;
DROP PROCEDURE IF EXISTS sp_popular_by_year;
DROP PROCEDURE IF EXISTS sp_recommend_by_genre;
DROP PROCEDURE IF EXISTS sp_user_profile;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Weighted (Bayesian) rating, the formula IMDb uses for its Top 250:
--   WR = v/(v+m) * R + m/(v+m) * C
--   R = movie average, v = its number of ratings,
--   C = average of all ratings, m = prior votes (app_settings)
-- A 5.0 from 2 people no longer beats a 4.3 from 300 people.
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_weighted_rating(p_avg DECIMAL(6,4), p_votes INT, p_global DECIMAL(6,4), p_prior DECIMAL(10,2))
RETURNS DECIMAL(6,4)
DETERMINISTIC NO SQL
BEGIN
    IF p_votes IS NULL OR p_votes = 0 THEN
        RETURN p_global;
    END IF;
    RETURN (p_votes / (p_votes + p_prior)) * p_avg + (p_prior / (p_votes + p_prior)) * p_global;
END$$

CREATE FUNCTION fn_rating_band(p_avg DECIMAL(6,4))
RETURNS VARCHAR(12)
DETERMINISTIC NO SQL
BEGIN
    RETURN CASE
        WHEN p_avg IS NULL THEN 'Unrated'
        WHEN p_avg >= 4.0  THEN 'Excellent'
        WHEN p_avg >= 3.5  THEN 'Good'
        WHEN p_avg >= 2.5  THEN 'Mixed'
        ELSE 'Poor'
    END;
END$$

CREATE FUNCTION fn_setting(p_key VARCHAR(40))
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v DECIMAL(10,2);
    SELECT setting_value INTO v FROM app_settings WHERE setting_key = p_key;
    IF v IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown setting';
    END IF;
    RETURN v;
END$$

-- the genre the user has liked most often (ties: higher average wins)
CREATE FUNCTION fn_user_favorite_genre(p_user_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_genre VARCHAR(30);
    SELECT g.genre_name INTO v_genre
      FROM ratings r
      JOIN movie_genres mg ON mg.movie_id = r.movie_id
      JOIN genres g        ON g.genre_id  = mg.genre_id
     WHERE r.user_id = p_user_id
       AND r.rating >= fn_setting('like_threshold')
     GROUP BY g.genre_id, g.genre_name
     ORDER BY COUNT(*) DESC, AVG(r.rating) DESC, g.genre_name
     LIMIT 1;
    RETURN v_genre;      -- NULL when the user has liked nothing yet
END$$

-- ---------------------------------------------------------------------
-- sp_log_watch : record a viewing.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_log_watch(
    IN  p_user_id   INT,
    IN  p_movie_id  INT,
    IN  p_progress  TINYINT UNSIGNED,
    IN  p_device    VARCHAR(10),
    OUT p_watch_id  INT)
BEGIN
    INSERT INTO watch_history (user_id, movie_id, watched_at, progress_pct, device)
    VALUES (p_user_id, p_movie_id, NOW(), p_progress, COALESCE(p_device, 'tv'));
    SET p_watch_id = LAST_INSERT_ID();
END$$

-- ---------------------------------------------------------------------
-- sp_rate_movie : add or change a rating in one transaction.
-- p_action returns 'INSERTED', 'UPDATED' or 'UNCHANGED'.
-- The watch-before-rating rule and the audit trail are in the triggers.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_rate_movie(
    IN  p_user_id   INT,
    IN  p_movie_id  INT,
    IN  p_rating    DECIMAL(2,1),
    OUT p_action    VARCHAR(10))
BEGIN
    DECLARE v_old DECIMAL(2,1);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT rating INTO v_old FROM ratings
     WHERE user_id = p_user_id AND movie_id = p_movie_id
       FOR UPDATE;

    IF v_old IS NULL THEN
        INSERT INTO ratings (user_id, movie_id, rating, rated_at)
        VALUES (p_user_id, p_movie_id, p_rating, NOW());
        SET p_action = 'INSERTED';
    ELSEIF v_old <> p_rating THEN
        UPDATE ratings SET rating = p_rating, rated_at = NOW()
         WHERE user_id = p_user_id AND movie_id = p_movie_id;
        SET p_action = 'UPDATED';
    ELSE
        SET p_action = 'UNCHANGED';
    END IF;
    COMMIT;
END$$

-- ---------------------------------------------------------------------
-- sp_add_movie : add a movie with its genres, all or nothing.
-- p_genres is a comma-separated list such as 'Action,Sci-Fi'.
-- An unknown genre rolls back the movie too.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_add_movie(
    IN  p_title     VARCHAR(255),
    IN  p_year      SMALLINT,
    IN  p_genres    VARCHAR(500),
    OUT p_movie_id  INT)
BEGIN
    DECLARE v_rest  VARCHAR(500);
    DECLARE v_genre VARCHAR(30);
    DECLARE v_gid   SMALLINT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_movie_id = NULL;
        RESIGNAL;
    END;

    IF p_genres IS NULL OR TRIM(p_genres) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A movie needs at least one genre';
    END IF;

    START TRANSACTION;
    INSERT INTO movies (title, release_year) VALUES (p_title, p_year);
    SET p_movie_id = LAST_INSERT_ID();

    SET v_rest = CONCAT(p_genres, ',');
    WHILE LOCATE(',', v_rest) > 0 DO
        SET v_genre = TRIM(SUBSTRING_INDEX(v_rest, ',', 1));
        SET v_rest  = SUBSTRING(v_rest, LOCATE(',', v_rest) + 1);
        IF v_genre <> '' THEN
            SET v_gid = NULL;
            SELECT genre_id INTO v_gid FROM genres WHERE genre_name = v_genre;
            IF v_gid IS NULL THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown genre in genre list';
            END IF;
            INSERT IGNORE INTO movie_genres (movie_id, genre_id) VALUES (p_movie_id, v_gid);
        END IF;
    END WHILE;
    COMMIT;
END$$

-- ---------------------------------------------------------------------
-- sp_top_rated : top-rated movies overall or inside one genre.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_top_rated(IN p_genre VARCHAR(30), IN p_limit INT)
BEGIN
    SELECT DENSE_RANK() OVER (ORDER BY s.weighted_rating DESC) AS rank_no,
           s.title, s.release_year, s.genres, s.num_ratings, s.avg_rating, s.weighted_rating
      FROM v_movie_stats s
     WHERE s.num_ratings >= fn_setting('min_votes_top')
       AND (p_genre IS NULL OR EXISTS (
                SELECT 1 FROM movie_genres mg JOIN genres g ON g.genre_id = mg.genre_id
                 WHERE mg.movie_id = s.movie_id AND g.genre_name = p_genre))
     ORDER BY s.weighted_rating DESC, s.num_ratings DESC
     LIMIT p_limit;
END$$

-- ---------------------------------------------------------------------
-- sp_popular_by_year : the p_top most-rated movies of each release year.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_popular_by_year(IN p_from SMALLINT, IN p_to SMALLINT, IN p_top INT)
BEGIN
    SELECT release_year, rank_in_year, title, num_ratings, avg_rating
      FROM v_popular_by_year
     WHERE release_year BETWEEN p_from AND p_to
       AND rank_in_year <= p_top
     ORDER BY release_year, rank_in_year;
END$$

-- ---------------------------------------------------------------------
-- sp_recommend_by_genre : genre-based recommendations.
--   1. take the user's top 3 genres from v_user_favorite_genres (most
--      "liked" ratings), each weighted by its share of those likes;
--   2. take movies in those genres the user has not rated or watched;
--   3. score = genre match x weighted rating; best first.
-- A user who has liked nothing yet (cold start) gets the top-rated list.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_recommend_by_genre(IN p_user_id INT, IN p_limit INT)
BEGIN
    DECLARE v_like DECIMAL(10,2) DEFAULT fn_setting('like_threshold');
    DECLARE v_min  DECIMAL(10,2) DEFAULT fn_setting('min_votes_top');

    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User not found';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM ratings WHERE user_id = p_user_id AND rating >= v_like) THEN
        SELECT ROW_NUMBER() OVER (ORDER BY s.weighted_rating DESC) AS rec_rank,
               s.movie_id, s.title, s.release_year, s.genres, s.num_ratings, s.weighted_rating,
               'Popular with everyone (no likes yet)' AS because_you_like,
               s.weighted_rating AS score
          FROM v_movie_stats s
         WHERE s.num_ratings >= v_min
           AND s.movie_id NOT IN (SELECT movie_id FROM ratings WHERE user_id = p_user_id)
         ORDER BY s.weighted_rating DESC
         LIMIT p_limit;
    ELSE
        WITH favourite AS (       -- same ranking as v_user_favorite_genres
                SELECT g.genre_id, f.liked_count,
                       f.liked_count / SUM(f.liked_count) OVER () AS weight
                  FROM v_user_favorite_genres f
                  JOIN genres g ON g.genre_name = f.genre
                 WHERE f.user_id = p_user_id AND f.genre_rank <= 3 AND f.liked_count > 0),
             seen AS (
                SELECT movie_id FROM ratings       WHERE user_id = p_user_id
                UNION
                SELECT movie_id FROM watch_history WHERE user_id = p_user_id),
             candidates AS (
                SELECT mg.movie_id,
                       SUM(f.weight) AS genre_match,
                       GROUP_CONCAT(g.genre_name ORDER BY f.liked_count DESC SEPARATOR ', ') AS matched
                  FROM movie_genres mg
                  JOIN favourite f ON f.genre_id = mg.genre_id
                  JOIN genres g    ON g.genre_id = mg.genre_id
                 WHERE mg.movie_id NOT IN (SELECT movie_id FROM seen)
                 GROUP BY mg.movie_id)
        SELECT ROW_NUMBER() OVER (ORDER BY c.genre_match * s.weighted_rating DESC, s.num_ratings DESC) AS rec_rank,
               s.movie_id, s.title, s.release_year, s.genres, s.num_ratings, s.weighted_rating,
               c.matched AS because_you_like,
               ROUND(c.genre_match * s.weighted_rating, 4) AS score
          FROM candidates c
          JOIN v_movie_stats s ON s.movie_id = c.movie_id
         WHERE s.num_ratings >= v_min
         ORDER BY rec_rank
         LIMIT p_limit;
    END IF;
END$$

-- ---------------------------------------------------------------------
-- sp_user_profile : one user's summary and favourite genres.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_user_profile(IN p_user_id INT)
BEGIN
    SELECT * FROM v_user_summary WHERE user_id = p_user_id;
    SELECT genre, liked_count, ratings_count, avg_rating, genre_rank
      FROM v_user_favorite_genres
     WHERE user_id = p_user_id AND genre_rank <= 5
     ORDER BY genre_rank, genre;
END$$

DELIMITER ;
