-- =====================================================================
-- 07_test_cases.sql  -  self-checking SQL test suite
--
--   CALL sp_run_tests();      -> one row per test with PASS / FAIL
--
-- Most tests create their own fixture rows inside a transaction and roll
-- back afterwards. sp_rate_movie and sp_add_movie COMMIT on their own, so
-- their tests use committed fixture rows that sp_test_cleanup() deletes
-- again at the end (and at the start, in case an earlier run stopped).
-- The results table is a MEMORY temporary table, which is not
-- transactional, so results survive the rollbacks.
-- tests/ (pytest) covers the recommendation procedure and more.
-- =====================================================================

DROP PROCEDURE IF EXISTS sp_test_try;
DROP PROCEDURE IF EXISTS sp_test_check;
DROP PROCEDURE IF EXISTS sp_test_expect_error;
DROP PROCEDURE IF EXISTS sp_test_fixture;
DROP PROCEDURE IF EXISTS sp_test_cleanup;
DROP PROCEDURE IF EXISTS sp_run_tests;

DELIMITER $$

-- run one SQL statement; return the error message (NULL when it worked)
CREATE PROCEDURE sp_test_try(IN p_sql TEXT, OUT p_error VARCHAR(500))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION, SQLWARNING   -- an ENUM error is SQLSTATE 01000
    BEGIN
        GET DIAGNOSTICS CONDITION 1 p_error = MESSAGE_TEXT;
    END;
    SET p_error = NULL;
    SET @test_sql = p_sql;
    PREPARE test_stmt FROM @test_sql;
    EXECUTE test_stmt;
    DEALLOCATE PREPARE test_stmt;
END$$

CREATE PROCEDURE sp_test_check(IN p_name VARCHAR(120), IN p_expected VARCHAR(255), IN p_actual VARCHAR(255))
BEGIN
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, p_expected, COALESCE(p_actual, 'NULL'),
            IF(p_expected <=> p_actual, 'PASS', 'FAIL'));
END$$

-- PASS when p_sql fails with a message containing p_pattern
CREATE PROCEDURE sp_test_expect_error(IN p_name VARCHAR(120), IN p_sql TEXT, IN p_pattern VARCHAR(100))
BEGIN
    DECLARE v_error VARCHAR(500);
    CALL sp_test_try(p_sql, v_error);
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, CONCAT('error ~ "', p_pattern, '"'), COALESCE(v_error, 'no error'),
            IF(v_error LIKE CONCAT('%', p_pattern, '%'), 'PASS', 'FAIL'));
END$$

-- two users, two movies (A: Comedy+Drama, B: Comedy); user 1 watched A
CREATE PROCEDURE sp_test_fixture()
BEGIN
    INSERT INTO users (username, email, joined_on) VALUES ('test_one', 'test.one@example.com', '2020-01-01');
    SET @t_u1 = LAST_INSERT_ID();
    INSERT INTO users (username, email, joined_on) VALUES ('test_two', 'test.two@example.com', '2020-01-01');
    SET @t_u2 = LAST_INSERT_ID();
    INSERT INTO movies (title, release_year) VALUES ('Test Movie A', 2020);
    SET @t_ma = LAST_INSERT_ID();
    INSERT INTO movies (title, release_year) VALUES ('Test Movie B', 2021);
    SET @t_mb = LAST_INSERT_ID();
    INSERT INTO movie_genres (movie_id, genre_id)
    SELECT @t_ma, genre_id FROM genres WHERE genre_name IN ('Comedy', 'Drama')
    UNION ALL
    SELECT @t_mb, genre_id FROM genres WHERE genre_name = 'Comedy';
    INSERT INTO watch_history (user_id, movie_id, watched_at, progress_pct, device)
    VALUES (@t_u1, @t_ma, '2024-05-01 20:00:00', 100, 'tv');
END$$

CREATE PROCEDURE sp_test_cleanup()
BEGIN
    DELETE a FROM rating_audit a JOIN users u ON u.user_id = a.user_id WHERE u.username LIKE 'test\_%';
    DELETE FROM users  WHERE username LIKE 'test\_%';          -- cascades to ratings + watch_history
    DELETE FROM movies WHERE title LIKE 'Test Movie%';         -- cascades to movie_genres
END$$

CREATE PROCEDURE sp_run_tests()
BEGIN
    DECLARE v_error VARCHAR(500);
    DECLARE v_text  VARCHAR(255);

    DROP TEMPORARY TABLE IF EXISTS test_results;
    CREATE TEMPORARY TABLE test_results (
        test_no   INT AUTO_INCREMENT PRIMARY KEY,
        test_name VARCHAR(120),
        expected  VARCHAR(255),
        actual    VARCHAR(500),
        result    CHAR(4)
    ) ENGINE = MEMORY;
    CALL sp_test_cleanup();

    -- --------------------------------------------------- constraints
    START TRANSACTION;
        CALL sp_test_fixture();
        CALL sp_test_expect_error('CHECK: rating above 5.0 rejected',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 6.0, ''2024-05-02'')', 'chk_ratings_value');
        CALL sp_test_expect_error('CHECK: rating must be in half stars (3.3)',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 3.3, ''2024-05-02'')', 'chk_ratings_value');
        CALL sp_test_expect_error('CHECK: rating 0 rejected (lowest is 0.5)',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 0, ''2024-05-02'')', 'chk_ratings_value');
        CALL sp_test_expect_error('NOT NULL: rating value is required',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, NULL, ''2024-05-02'')', 'cannot be null');
        INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 4.0, '2024-05-02');
        CALL sp_test_expect_error('UNIQUE: one rating per user per movie',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 3.0, ''2024-05-03'')', 'Duplicate entry');
        CALL sp_test_expect_error('FOREIGN KEY: viewing needs an existing user',
            'INSERT INTO watch_history (user_id, movie_id, watched_at) VALUES (99999999, @t_ma, ''2024-01-01'')', 'foreign key constraint fails');
        CALL sp_test_expect_error('FOREIGN KEY: viewing needs an existing movie',
            'INSERT INTO watch_history (user_id, movie_id, watched_at) VALUES (@t_u1, 99999999, ''2024-01-01'')', 'foreign key constraint fails');
        CALL sp_test_expect_error('FOREIGN KEY: movie with ratings cannot be deleted',
            'DELETE FROM movies WHERE movie_id = @t_ma', 'foreign key constraint fails');
        CALL sp_test_expect_error('FOREIGN KEY: genre used by movies cannot be deleted',
            'DELETE FROM genres WHERE genre_name = ''Comedy''', 'foreign key constraint fails');
        CALL sp_test_expect_error('CHECK: invalid e-mail rejected',
            'UPDATE users SET email = ''not-an-email'' WHERE user_id = @t_u1', 'chk_users_email');
        CALL sp_test_expect_error('UNIQUE: username is unique ignoring case',
            'INSERT INTO users (username, email) VALUES (''TEST_ONE'', ''x@example.com'')', 'Duplicate entry');
        CALL sp_test_expect_error('CHECK: username cannot contain spaces',
            'INSERT INTO users (username, email) VALUES (''bad name'', ''y@example.com'')', 'chk_users_username');
        CALL sp_test_expect_error('CHECK: release year 1800 rejected',
            'INSERT INTO movies (title, release_year) VALUES (''Old'', 1800)', 'chk_movies_year');
        CALL sp_test_expect_error('CHECK: blank title rejected',
            'INSERT INTO movies (title, release_year) VALUES (''   '', 2000)', 'chk_movies_title');
        CALL sp_test_expect_error('UNIQUE: same title + year rejected',
            'INSERT INTO movies (title, release_year) VALUES (''Test Movie A'', 2020)', 'Duplicate entry');
        CALL sp_test_expect_error('CHECK: IMDb id must look like tt0000000',
            'UPDATE movies SET imdb_id = ''12345'' WHERE movie_id = @t_ma', 'chk_movies_imdb');
        CALL sp_test_expect_error('CHECK: watch progress 0% rejected',
            'INSERT INTO watch_history (user_id, movie_id, watched_at, progress_pct) VALUES (@t_u2, @t_mb, ''2024-01-01'', 0)', 'chk_watch_progress');
        CALL sp_test_expect_error('ENUM: unknown device rejected',
            'INSERT INTO watch_history (user_id, movie_id, watched_at, device) VALUES (@t_u2, @t_mb, ''2024-01-01'', ''fridge'')', 'device');
        CALL sp_test_expect_error('PRIMARY KEY: a genre is linked to a movie once',
            'INSERT INTO movie_genres (movie_id, genre_id) SELECT @t_mb, genre_id FROM genres WHERE genre_name = ''Comedy''', 'Duplicate entry');
        CALL sp_test_expect_error('UNIQUE: duplicate genre name rejected',
            'INSERT INTO genres (genre_name) VALUES (''comedy'')', 'Duplicate entry');

        INSERT INTO watch_history (user_id, movie_id, watched_at, progress_pct) VALUES (@t_u2, @t_mb, '2024-01-01', 95);
        INSERT INTO watch_history (user_id, movie_id, watched_at, progress_pct) VALUES (@t_u2, @t_mb, '2024-01-02', 50);
        SELECT GROUP_CONCAT(completed ORDER BY progress_pct DESC) INTO v_text
          FROM watch_history WHERE user_id = @t_u2;
        CALL sp_test_check('Generated column: completed = progress >= 90', '1,0', v_text);
    ROLLBACK;

    -- ------------------------------------------------------ triggers
    START TRANSACTION;
        CALL sp_test_fixture();
        CALL sp_test_expect_error('Trigger: cannot rate a movie you have not watched',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_mb, 4.0, ''2024-05-02'')', 'only rate a movie you have watched');
        CALL sp_test_expect_error('Trigger: cannot rate before the viewing',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 4.0, ''2024-04-30'')', 'only rate a movie you have watched');
        CALL sp_test_expect_error('Trigger: rating date cannot be in the future',
            'INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 4.0, NOW() + INTERVAL 7 DAY)', 'future');
        CALL sp_test_expect_error('Trigger: viewing cannot be in the future',
            'INSERT INTO watch_history (user_id, movie_id, watched_at) VALUES (@t_u1, @t_mb, NOW() + INTERVAL 7 DAY)', 'future');
        CALL sp_test_expect_error('Trigger: viewing cannot be before the user joined',
            'INSERT INTO watch_history (user_id, movie_id, watched_at) VALUES (@t_u1, @t_mb, ''2019-12-31'')', 'before the user joined');

        INSERT INTO ratings (user_id, movie_id, rating, rated_at) VALUES (@t_u1, @t_ma, 3.5, '2024-05-02');
        SET @t_r = LAST_INSERT_ID();
        UPDATE ratings SET rating = 4.5 WHERE rating_id = @t_r;
        SELECT CONCAT(action, '/', old_rating, '/', new_rating) INTO v_text FROM rating_audit WHERE rating_id = @t_r;
        CALL sp_test_check('Trigger: changed rating is audited (old/new)', 'UPDATE/3.5/4.5', v_text);
        CALL sp_test_expect_error('Trigger: a rating cannot move to another user',
            'UPDATE ratings SET user_id = @t_u2 WHERE rating_id = @t_r', 'cannot be moved');
        DELETE FROM ratings WHERE rating_id = @t_r;
        SELECT CONCAT(action, '/', old_rating, '/', COALESCE(new_rating, 'NULL')) INTO v_text
          FROM rating_audit WHERE rating_id = @t_r AND action = 'DELETE';
        CALL sp_test_check('Trigger: deleted rating is audited', 'DELETE/4.5/NULL', v_text);

        INSERT INTO users (username, email, joined_on) VALUES ('  Test_Case ', ' Test.Case@Example.COM ', '2020-01-01');
        SELECT CONCAT(username, '|', email) INTO v_text FROM users WHERE user_id = LAST_INSERT_ID();
        CALL sp_test_check('Trigger: username/e-mail trimmed and lower-cased', 'test_case|test.case@example.com', v_text);
        INSERT INTO movies (title, release_year) VALUES ('  Test Movie Spaces  ', 2022);
        SELECT CONCAT('[', title, ']') INTO v_text FROM movies WHERE movie_id = LAST_INSERT_ID();
        CALL sp_test_check('Trigger: movie title trimmed', '[Test Movie Spaces]', v_text);

        DELETE FROM users WHERE user_id = @t_u1;
        SELECT COUNT(*) INTO v_text FROM watch_history WHERE user_id = @t_u1;
        CALL sp_test_check('CASCADE: deleting a user deletes their history', '0', v_text);
    ROLLBACK;

    -- --------------------------------------------------- procedures
    -- (these procedures COMMIT themselves; fixture removed by cleanup)
    CALL sp_test_fixture();
    CALL sp_rate_movie(@t_u1, @t_ma, 4.0, @t_action);
    CALL sp_test_check('sp_rate_movie: first rating is inserted', 'INSERTED', @t_action);
    CALL sp_rate_movie(@t_u1, @t_ma, 4.0, @t_action);
    CALL sp_test_check('sp_rate_movie: same value changes nothing', 'UNCHANGED', @t_action);
    CALL sp_rate_movie(@t_u1, @t_ma, 2.5, @t_action);
    SELECT CONCAT(@t_action, '/', rating) INTO v_text FROM ratings WHERE user_id = @t_u1 AND movie_id = @t_ma;
    CALL sp_test_check('sp_rate_movie: new value updates the rating', 'UPDATED/2.5', v_text);
    CALL sp_test_expect_error('sp_rate_movie: invalid rating fails',
        'CALL sp_rate_movie(@t_u1, @t_ma, 7.0, @t_action)', 'chk_ratings_value');
    SELECT CAST(rating AS CHAR) INTO v_text FROM ratings WHERE user_id = @t_u1 AND movie_id = @t_ma;
    CALL sp_test_check('sp_rate_movie: failed call rolled back (still 2.5)', '2.5', v_text);
    CALL sp_test_expect_error('sp_rate_movie: unwatched movie fails',
        'CALL sp_rate_movie(@t_u1, @t_mb, 4.0, @t_action)', 'only rate a movie you have watched');

    CALL sp_add_movie('Test Movie New', 2023, 'Action, Sci-Fi', @t_new);
    SELECT GROUP_CONCAT(g.genre_name ORDER BY g.genre_name) INTO v_text
      FROM movie_genres mg JOIN genres g ON g.genre_id = mg.genre_id WHERE mg.movie_id = @t_new;
    CALL sp_test_check('sp_add_movie: movie saved with both genres', 'Action,Sci-Fi', v_text);
    CALL sp_test_expect_error('sp_add_movie: unknown genre fails',
        'CALL sp_add_movie(''Test Movie Bad'', 2023, ''Action,Telenovela'', @t_new)', 'Unknown genre');
    SELECT COUNT(*) INTO v_text FROM movies WHERE title = 'Test Movie Bad';
    CALL sp_test_check('TRANSACTION: movie rolled back when a genre fails', '0', v_text);
    CALL sp_test_expect_error('sp_add_movie: a genre is required',
        'CALL sp_add_movie(''Test Movie Empty'', 2023, '''', @t_new)', 'at least one genre');

    CALL sp_log_watch(@t_u2, @t_mb, 40, 'mobile', @t_watch);
    SELECT CONCAT(progress_pct, '/', device, '/', completed) INTO v_text FROM watch_history WHERE watch_id = @t_watch;
    CALL sp_test_check('sp_log_watch: viewing recorded (not completed)', '40/mobile/0', v_text);
    SELECT COALESCE(fn_user_favorite_genre(@t_u2), 'NULL') INTO v_text;
    CALL sp_test_check('fn_user_favorite_genre: no likes yet -> NULL', 'NULL', v_text);
    CALL sp_rate_movie(@t_u1, @t_ma, 5.0, @t_action);
    SELECT fn_user_favorite_genre(@t_u1) INTO v_text;
    CALL sp_test_check('fn_user_favorite_genre: liked Comedy+Drama -> Comedy (A-Z tie)', 'Comedy', v_text);
    CALL sp_test_expect_error('sp_recommend_by_genre: unknown user fails',
        'CALL sp_recommend_by_genre(99999999, 5)', 'User not found');
    CALL sp_test_cleanup();
    SELECT COUNT(*) INTO v_text FROM users WHERE username LIKE 'test\_%';
    CALL sp_test_check('Cleanup removed the committed fixture', '0', v_text);

    -- --------------------------------------------------- functions
    CALL sp_test_check('fn_weighted_rating: 5.0 from 2 votes pulled to 3.75',
        '3.7500', CAST(fn_weighted_rating(5.0, 2, 3.5, 10) AS CHAR));
    CALL sp_test_check('fn_weighted_rating: 0 votes = global mean',
        '3.5000', CAST(fn_weighted_rating(NULL, 0, 3.5, 10) AS CHAR));
    CALL sp_test_check('fn_rating_band: 4.2 = Excellent', 'Excellent', fn_rating_band(4.2));
    CALL sp_test_check('fn_rating_band: NULL = Unrated', 'Unrated', fn_rating_band(NULL));

    -- ----------------------------------------- sample data integrity
    SELECT COUNT(*) INTO v_text FROM ratings r
     WHERE NOT EXISTS (SELECT 1 FROM watch_history w WHERE w.user_id = r.user_id
                          AND w.movie_id = r.movie_id AND w.watched_at <= r.rated_at);
    CALL sp_test_check('Data: every rating has a viewing before it', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM v_top_rated
     WHERE num_ratings < fn_setting('min_votes_top');
    CALL sp_test_check('Data: top-rated list only has movies with enough votes', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM (
        SELECT release_year FROM v_popular_by_year WHERE rank_in_year = 1
         GROUP BY release_year HAVING COUNT(*) > 1) x;
    CALL sp_test_check('Data: one #1 movie per release year', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM v_movie_stats s
     WHERE s.genres <> '(no genres listed)'
       AND NOT EXISTS (SELECT 1 FROM movie_genres mg WHERE mg.movie_id = s.movie_id);
    CALL sp_test_check('Data: movies without genres show as "(no genres listed)"', '0', v_text);

    SELECT * FROM test_results ORDER BY test_no;
    SELECT SUM(result = 'PASS') AS passed, SUM(result = 'FAIL') AS failed, COUNT(*) AS total
      FROM test_results;
END$$

DELIMITER ;

CALL sp_run_tests();
