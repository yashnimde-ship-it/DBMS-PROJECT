-- =====================================================================
-- 03_triggers.sql  -  business rules enforced inside MySQL
--
--   trg_users_before_insert / _update     tidy username and e-mail
--   trg_movies_before_insert / _update    tidy title
--   trg_watch_before_insert               no viewings in the future or before joining
--   trg_ratings_before_insert             you can only rate what you have watched
--   trg_ratings_before_update             a rating cannot move to another user/movie
--   trg_ratings_after_update              audit changed ratings
--   trg_ratings_after_delete              audit deleted ratings
--
-- Note: MySQL does not fire triggers for rows removed by ON DELETE CASCADE,
-- so ratings deleted together with their user are not audited.
-- =====================================================================

DROP TRIGGER IF EXISTS trg_users_before_insert;
DROP TRIGGER IF EXISTS trg_users_before_update;
DROP TRIGGER IF EXISTS trg_movies_before_insert;
DROP TRIGGER IF EXISTS trg_movies_before_update;
DROP TRIGGER IF EXISTS trg_watch_before_insert;
DROP TRIGGER IF EXISTS trg_ratings_before_insert;
DROP TRIGGER IF EXISTS trg_ratings_before_update;
DROP TRIGGER IF EXISTS trg_ratings_after_update;
DROP TRIGGER IF EXISTS trg_ratings_after_delete;

DELIMITER $$

CREATE TRIGGER trg_users_before_insert BEFORE INSERT ON users FOR EACH ROW
BEGIN
    SET NEW.username = LOWER(TRIM(NEW.username)),
        NEW.email    = LOWER(TRIM(NEW.email));
END$$

CREATE TRIGGER trg_users_before_update BEFORE UPDATE ON users FOR EACH ROW
BEGIN
    SET NEW.username = LOWER(TRIM(NEW.username)),
        NEW.email    = LOWER(TRIM(NEW.email));
END$$

CREATE TRIGGER trg_movies_before_insert BEFORE INSERT ON movies FOR EACH ROW
BEGIN
    SET NEW.title = TRIM(NEW.title);
END$$

CREATE TRIGGER trg_movies_before_update BEFORE UPDATE ON movies FOR EACH ROW
BEGIN
    SET NEW.title = TRIM(NEW.title);
END$$

CREATE TRIGGER trg_watch_before_insert BEFORE INSERT ON watch_history FOR EACH ROW
BEGIN
    IF NEW.watched_at > NOW() + INTERVAL 1 DAY THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A viewing cannot be in the future';
    END IF;
    IF NEW.watched_at < (SELECT joined_on FROM users WHERE user_id = NEW.user_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A viewing cannot be before the user joined';
    END IF;
END$$

CREATE TRIGGER trg_ratings_before_insert BEFORE INSERT ON ratings FOR EACH ROW
BEGIN
    IF NEW.rated_at IS NULL THEN
        SET NEW.rated_at = NOW();
    END IF;
    IF NEW.rated_at > NOW() + INTERVAL 1 DAY THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A rating cannot be in the future';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM watch_history
                    WHERE user_id = NEW.user_id
                      AND movie_id = NEW.movie_id
                      AND watched_at <= NEW.rated_at) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'You can only rate a movie you have watched';
    END IF;
END$$

CREATE TRIGGER trg_ratings_before_update BEFORE UPDATE ON ratings FOR EACH ROW
BEGIN
    IF NEW.user_id <> OLD.user_id OR NEW.movie_id <> OLD.movie_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A rating cannot be moved to another user or movie';
    END IF;
END$$

CREATE TRIGGER trg_ratings_after_update AFTER UPDATE ON ratings FOR EACH ROW
BEGIN
    IF NEW.rating <> OLD.rating THEN
        INSERT INTO rating_audit (rating_id, user_id, movie_id, action, old_rating, new_rating)
        VALUES (OLD.rating_id, OLD.user_id, OLD.movie_id, 'UPDATE', OLD.rating, NEW.rating);
    END IF;
END$$

CREATE TRIGGER trg_ratings_after_delete AFTER DELETE ON ratings FOR EACH ROW
BEGIN
    INSERT INTO rating_audit (rating_id, user_id, movie_id, action, old_rating, new_rating)
    VALUES (OLD.rating_id, OLD.user_id, OLD.movie_id, 'DELETE', OLD.rating, NULL);
END$$

DELIMITER ;
