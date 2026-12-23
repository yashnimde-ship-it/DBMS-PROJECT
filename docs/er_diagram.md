# ER Diagram

Rendered image (for the printed report): [er_diagram.png](er_diagram.png), drawn by
`scripts/draw_er_diagram.py`. Source: [er_diagram.mmd](er_diagram.mmd) (Mermaid; GitHub renders the block below).

![ER diagram](er_diagram.png)

```mermaid
erDiagram
    USERS ||--o{ RATINGS : gives
    MOVIES ||--o{ RATINGS : receives
    USERS ||--o{ WATCH_HISTORY : watches
    MOVIES ||--o{ WATCH_HISTORY : "is watched in"
    MOVIES ||--o{ MOVIE_GENRES : "is tagged with"
    GENRES ||--o{ MOVIE_GENRES : "tags"
    RATINGS ||--o{ RATING_AUDIT : "changes logged in"

    USERS {
        int user_id PK
        varchar username UK "CHECK ^[a-z0-9_]{3,30}$"
        varchar email UK "CHECK e-mail format"
        enum age_group "NULL"
        varchar country "NULL"
        date joined_on "NOT NULL"
    }
    MOVIES {
        int movie_id PK
        varchar title "NOT NULL, UNIQUE(title, release_year)"
        smallint release_year "NULL, CHECK 1874-2100"
        varchar imdb_id UK "CHECK ^tt[0-9]{7,8}$"
        int tmdb_id "NULL, CHECK > 0"
    }
    GENRES {
        smallint genre_id PK
        varchar genre_name UK
    }
    MOVIE_GENRES {
        int movie_id PK,FK "ON DELETE CASCADE"
        smallint genre_id PK,FK "ON DELETE RESTRICT"
    }
    RATINGS {
        int rating_id PK
        int user_id FK "UNIQUE(user_id, movie_id), CASCADE"
        int movie_id FK "RESTRICT"
        decimal rating "CHECK 0.5-5.0, half stars"
        datetime rated_at "NOT NULL"
    }
    WATCH_HISTORY {
        int watch_id PK
        int user_id FK "CASCADE"
        int movie_id FK "RESTRICT"
        datetime watched_at "NOT NULL"
        tinyint progress_pct "CHECK 1-100"
        enum device "mobile/tv/laptop/tablet"
        boolean completed "GENERATED: progress >= 90"
    }
    RATING_AUDIT {
        int audit_id PK
        int rating_id "no FK, history survives"
        int user_id
        int movie_id
        enum action "UPDATE/DELETE"
        decimal old_rating
        decimal new_rating
        datetime changed_at
    }
```

## Relationships

| Relationship | Type | How it is stored |
|---|---|---|
| users → ratings | 1 : N | `ratings.user_id` FK, ON DELETE CASCADE |
| movies → ratings | 1 : N | `ratings.movie_id` FK, ON DELETE RESTRICT |
| users ↔ movies (rating) | M : N | `ratings` is the associative entity, UNIQUE(user_id, movie_id) |
| users → watch_history | 1 : N | `watch_history.user_id` FK, ON DELETE CASCADE |
| movies → watch_history | 1 : N | `watch_history.movie_id` FK, ON DELETE RESTRICT |
| movies ↔ genres | **M : N** | junction table `movie_genres`, composite PK (movie_id, genre_id) |
| ratings → rating_audit | 1 : N | filled by triggers; no FK, so the history survives a delete |
