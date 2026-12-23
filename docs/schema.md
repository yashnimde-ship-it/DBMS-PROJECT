# Database Schema

Database `movie_db`, MySQL 8.0.16+ (InnoDB, `utf8mb4`). The full DDL is in
[`sql/01_schema.sql`](../sql/01_schema.sql) and the diagram is in [er_diagram.md](er_diagram.md).

## Tables

| Table | Purpose | Rows in sample | Source |
|---|---|---:|---|
| `movies` | One row per film | @movies@ | MovieLens |
| `genres` | The genre list | @genres@ | MovieLens |
| `movie_genres` | Which genres each movie has (many-to-many) | @movie_genres@ | MovieLens |
| `users` | Viewers | @users@ | ids from MovieLens, profile synthetic |
| `ratings` | One rating per user per movie | @ratings@ | MovieLens |
| `watch_history` | Every viewing, with progress and device | @watch_history@ | synthetic |
| `rating_audit` | Old/new value of changed or deleted ratings | grows | triggers |
| `app_settings` | Ranking rules as data | 3 | fixed |

## Data dictionary

### users
| Column | Type | Constraints |
|---|---|---|
| user_id | INT | **PK**, AUTO_INCREMENT (MovieLens userId) |
| username | VARCHAR(30) | NOT NULL, **UNIQUE**, CHECK `^[a-z0-9_]{3,30}$`; lower-cased by trigger |
| email | VARCHAR(100) | NOT NULL, **UNIQUE**, CHECK e-mail format; lower-cased by trigger |
| age_group | ENUM('18-24','25-34','35-44','45-54','55+') | NULL |
| country | VARCHAR(40) | NULL |
| joined_on | DATE | NOT NULL, DEFAULT today |

### movies
| Column | Type | Constraints |
|---|---|---|
| movie_id | INT | **PK**, AUTO_INCREMENT (MovieLens movieId) |
| title | VARCHAR(255) | NOT NULL, CHECK not blank, trimmed by trigger |
| release_year | SMALLINT | NULL, CHECK 1874–2100, INDEX; **UNIQUE(title, release_year)** |
| imdb_id | VARCHAR(12) | NULL, **UNIQUE**, CHECK `^tt[0-9]{7,8}$` |
| tmdb_id | INT | NULL, CHECK > 0 |

### genres
| Column | Type | Constraints |
|---|---|---|
| genre_id | SMALLINT | **PK** |
| genre_name | VARCHAR(30) | NOT NULL, **UNIQUE**, CHECK not blank |

### movie_genres (junction table)
| Column | Type | Constraints |
|---|---|---|
| movie_id | INT | **PK** (part 1), **FK → movies** ON DELETE CASCADE |
| genre_id | SMALLINT | **PK** (part 2), **FK → genres** ON DELETE RESTRICT, INDEX |

### ratings
| Column | Type | Constraints |
|---|---|---|
| rating_id | INT | **PK** |
| user_id | INT | **FK → users** ON DELETE CASCADE; **UNIQUE(user_id, movie_id)** |
| movie_id | INT | **FK → movies** ON DELETE RESTRICT, INDEX |
| rating | DECIMAL(2,1) | NOT NULL, CHECK 0.5–5.0 **and** whole or half star (`rating*2 = FLOOR(rating*2)`) |
| rated_at | DATETIME | NOT NULL, DEFAULT now, INDEX; trigger: not in the future, after a viewing |

### watch_history
| Column | Type | Constraints |
|---|---|---|
| watch_id | INT | **PK** |
| user_id | INT | **FK → users** ON DELETE CASCADE |
| movie_id | INT | **FK → movies** ON DELETE RESTRICT |
| watched_at | DATETIME | NOT NULL; trigger: not in the future, not before the user joined |
| progress_pct | TINYINT UNSIGNED | NOT NULL DEFAULT 100, CHECK 1–100 |
| device | ENUM('mobile','tv','laptop','tablet') | NOT NULL DEFAULT 'tv' |
| completed | BOOLEAN | **generated** `progress_pct >= 90` (STORED) |

### rating_audit
| Column | Type | Constraints |
|---|---|---|
| audit_id | INT | **PK** |
| rating_id, user_id, movie_id | INT | NOT NULL (no FK on purpose: history outlives the rating) |
| action | ENUM('UPDATE','DELETE') | NOT NULL |
| old_rating / new_rating | DECIMAL(2,1) | new_rating NULL for deletes |
| changed_at | DATETIME | DEFAULT now |

### app_settings
| Key | Value | Used by |
|---|---:|---|
| prior_votes | 10 | `m` in the weighted rating (`v_movie_stats`) |
| min_votes_top | 25 | minimum ratings for the top-rated list and recommendations |
| like_threshold | 4.0 | rating that counts as "liked" for favourite genres |

## Normalisation

- **1NF**: every column holds one value. MovieLens keeps genres as one text field
  (`Adventure|Animation|Comedy`) and the year inside the title (`Toy Story (1995)`);
  both were split during cleaning: genres into `movie_genres` rows, the year into
  `release_year`.
- **2NF**: the only composite key is `movie_genres(movie_id, genre_id)`, which has no
  other columns, so no partial dependency is possible. Every other table has a single
  surrogate key.
- **3NF**: no non-key column depends on another non-key column. Genre names live only
  in `genres`; movie titles only in `movies`; averages and counts are **not stored** but
  computed by views (`v_movie_stats`), so they can never go out of date. `completed` is
  a generated column, so it cannot disagree with `progress_pct`.

## Other database objects

| Object | Count | Where |
|---|---:|---|
| Functions | 4 | `fn_weighted_rating`, `fn_rating_band`, `fn_setting`, `fn_user_favorite_genre` |
| Procedures | 7 | `sp_log_watch`, `sp_rate_movie`, `sp_add_movie` (transactions); `sp_top_rated`, `sp_popular_by_year`, `sp_recommend_by_genre`, `sp_user_profile` |
| Triggers | 9 | data tidying, watch-before-rating rule, date checks, audit trail |
| Views | 10 | `v_movie_stats`, `v_top_rated`, `v_user_favorite_genres`, `v_favorite_genre_counts`, `v_popular_by_year`, `v_genre_stats`, `v_monthly_activity`, `v_rating_distribution`, `v_user_summary`, `v_device_stats` |
| Indexes | 7 + keys | year, genre lookup, ratings by movie and date, watch history by user/movie |
