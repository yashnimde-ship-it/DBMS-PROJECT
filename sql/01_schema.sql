-- =====================================================================
-- 01_schema.sql  -  tables, keys and constraints
-- Requires MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16).
-- Run inside the target database (USE movie_db; is done by script 00).
--
--   users ──< ratings >── movies ──< movie_genres >── genres
--   users ──< watch_history >── movies
--   ratings ──< rating_audit          (filled by triggers)
-- =====================================================================

-- ---------------------------------------------------------------------
-- app_settings : tuning values kept as data, so the ranking rules can be
-- changed without editing any view or procedure.
-- ---------------------------------------------------------------------
CREATE TABLE app_settings (
    setting_key    VARCHAR(40)   NOT NULL,
    setting_value  DECIMAL(10,2) NOT NULL,
    description    VARCHAR(255)  NOT NULL,
    CONSTRAINT pk_app_settings PRIMARY KEY (setting_key),
    CONSTRAINT chk_setting_non_negative CHECK (setting_value >= 0)
) ENGINE = InnoDB;

INSERT INTO app_settings (setting_key, setting_value, description) VALUES
    ('prior_votes',     10,  'm in the weighted (Bayesian) rating: how many "average" votes every movie starts with'),
    ('min_votes_top',   25,  'a movie needs at least this many ratings to appear in the top-rated list'),
    ('like_threshold',  4.0, 'a rating at or above this counts as "liked" when finding favourite genres');

-- ---------------------------------------------------------------------
-- users : MovieLens users are anonymous ids; the profile columns are
-- synthetic (see docs/data_source.md).
-- ---------------------------------------------------------------------
CREATE TABLE users (
    user_id    INT          NOT NULL AUTO_INCREMENT,
    username   VARCHAR(30)  NOT NULL,
    email      VARCHAR(100) NOT NULL,
    age_group  ENUM('18-24','25-34','35-44','45-54','55+') NULL,
    country    VARCHAR(40)  NULL,
    joined_on  DATE         NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT chk_users_username CHECK (REGEXP_LIKE(username, '^[a-z0-9_]{3,30}$', 'c')),
    CONSTRAINT chk_users_email CHECK (REGEXP_LIKE(email, '^[^@[:space:]]+@[^@[:space:]]+\\.[a-z]{2,}$'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- movies : one row per film. Ids are the MovieLens movieId.
-- ---------------------------------------------------------------------
CREATE TABLE movies (
    movie_id      INT           NOT NULL AUTO_INCREMENT,
    title         VARCHAR(255)  NOT NULL,
    release_year  SMALLINT      NULL,
    imdb_id       VARCHAR(12)   NULL,
    tmdb_id       INT           NULL,
    CONSTRAINT pk_movies PRIMARY KEY (movie_id),
    CONSTRAINT uq_movies_title_year UNIQUE (title, release_year),
    CONSTRAINT uq_movies_imdb UNIQUE (imdb_id),
    CONSTRAINT chk_movies_title CHECK (TRIM(title) <> ''),
    CONSTRAINT chk_movies_year CHECK (release_year IS NULL OR release_year BETWEEN 1874 AND 2100),
    CONSTRAINT chk_movies_imdb CHECK (imdb_id IS NULL OR REGEXP_LIKE(imdb_id, '^tt[0-9]{7,8}$', 'c')),
    CONSTRAINT chk_movies_tmdb CHECK (tmdb_id IS NULL OR tmdb_id > 0)
) ENGINE = InnoDB;

CREATE INDEX idx_movies_year ON movies (release_year);

-- ---------------------------------------------------------------------
-- genres + movie_genres : a movie has many genres and a genre has many
-- movies, so the many-to-many link lives in its own table.
-- ---------------------------------------------------------------------
CREATE TABLE genres (
    genre_id    SMALLINT     NOT NULL AUTO_INCREMENT,
    genre_name  VARCHAR(30)  NOT NULL,
    CONSTRAINT pk_genres PRIMARY KEY (genre_id),
    CONSTRAINT uq_genres_name UNIQUE (genre_name),
    CONSTRAINT chk_genres_name CHECK (TRIM(genre_name) <> '')
) ENGINE = InnoDB;

CREATE TABLE movie_genres (
    movie_id  INT       NOT NULL,
    genre_id  SMALLINT  NOT NULL,
    CONSTRAINT pk_movie_genres PRIMARY KEY (movie_id, genre_id),
    CONSTRAINT fk_mg_movie FOREIGN KEY (movie_id)
        REFERENCES movies (movie_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mg_genre FOREIGN KEY (genre_id)
        REFERENCES genres (genre_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE INDEX idx_mg_genre ON movie_genres (genre_id, movie_id);

-- ---------------------------------------------------------------------
-- watch_history : every viewing (synthetic, see docs/data_source.md).
-- completed is computed by MySQL, so it can never disagree with progress.
-- ---------------------------------------------------------------------
CREATE TABLE watch_history (
    watch_id      INT               NOT NULL AUTO_INCREMENT,
    user_id       INT               NOT NULL,
    movie_id      INT               NOT NULL,
    watched_at    DATETIME          NOT NULL,
    progress_pct  TINYINT UNSIGNED  NOT NULL DEFAULT 100,
    device        ENUM('mobile','tv','laptop','tablet') NOT NULL DEFAULT 'tv',
    completed     BOOLEAN AS (progress_pct >= 90) STORED,
    CONSTRAINT pk_watch_history PRIMARY KEY (watch_id),
    CONSTRAINT fk_watch_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_watch_movie FOREIGN KEY (movie_id)
        REFERENCES movies (movie_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_watch_progress CHECK (progress_pct BETWEEN 1 AND 100)
) ENGINE = InnoDB;

CREATE INDEX idx_watch_user_movie ON watch_history (user_id, movie_id, watched_at);
CREATE INDEX idx_watch_movie ON watch_history (movie_id);

-- ---------------------------------------------------------------------
-- ratings : one rating per user per movie, 0.5 to 5.0 in half stars.
-- Deleting a user deletes their ratings (right to erasure); a movie with
-- ratings cannot be deleted by accident.
-- ---------------------------------------------------------------------
CREATE TABLE ratings (
    rating_id  INT           NOT NULL AUTO_INCREMENT,
    user_id    INT           NOT NULL,
    movie_id   INT           NOT NULL,
    rating     DECIMAL(2,1)  NOT NULL,
    rated_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_ratings PRIMARY KEY (rating_id),
    CONSTRAINT uq_ratings_user_movie UNIQUE (user_id, movie_id),
    CONSTRAINT fk_ratings_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ratings_movie FOREIGN KEY (movie_id)
        REFERENCES movies (movie_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_ratings_value CHECK (rating BETWEEN 0.5 AND 5.0 AND rating * 2 = FLOOR(rating * 2))
) ENGINE = InnoDB;

CREATE INDEX idx_ratings_movie ON ratings (movie_id, rating);
CREATE INDEX idx_ratings_rated_at ON ratings (rated_at);

-- ---------------------------------------------------------------------
-- rating_audit : old and new value of every changed or deleted rating,
-- written by the triggers in 03_triggers.sql. No FKs on purpose: the
-- history must survive when the rating or user is deleted.
-- ---------------------------------------------------------------------
CREATE TABLE rating_audit (
    audit_id    INT           NOT NULL AUTO_INCREMENT,
    rating_id   INT           NOT NULL,
    user_id     INT           NOT NULL,
    movie_id    INT           NOT NULL,
    action      ENUM('UPDATE','DELETE') NOT NULL,
    old_rating  DECIMAL(2,1)  NOT NULL,
    new_rating  DECIMAL(2,1)  NULL,
    changed_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_rating_audit PRIMARY KEY (audit_id)
) ENGINE = InnoDB;
