# 🎬 Movie Ratings & Recommendation Database

A MySQL 8 database built on the real **MovieLens** dataset (100,832 ratings of
9,737 movies by 610 users). It stores users, movies, genres, ratings and
viewing history in normalised tables, enforces the rules **inside MySQL**, and answers
four questions with views and stored procedures:

- **Top-rated movies**, ranked by a weighted (Bayesian) rating, the method IMDb uses;
- **Favourite genres** of every user and across all users;
- **Popular movies by year** of release;
- **Genre-based recommendations**: unseen movies from a user's favourite genres, with the reason.

A **Power BI** dashboard shows the results. SY B.Tech DBMS project 8 ("Movie Ratings &
Recommendation Database"); the Smart Library project is on the `main` branch.

![Dashboard preview](docs/screenshots/dashboard_preview.png)

> Preview drawn with Python from the same CSVs Power BI reads
> (`scripts/draw_dashboard_preview.py`). The Power BI build steps are in
> [docs/power_bi_guide.md](docs/power_bi_guide.md).

---

## Contents
1. [Features](#features)
2. [Tech stack](#tech-stack)
3. [Quick start](#quick-start)
4. [Database design](#database-design)
5. [Data](#data)
6. [SQL scripts](#sql-scripts)
7. [Testing](#testing)
8. [Project structure](#project-structure)
9. [Submission checklist](#submission-checklist)

## Features

| Requirement | How it is met |
|---|---|
| Top-rated movies | `v_top_rated`: weighted rating `v/(v+m)·R + m/(v+m)·C`, at least 25 ratings, `DENSE_RANK()`; `sp_top_rated(genre, n)` for one genre |
| Favourite genres | `v_user_favorite_genres` (`RANK() OVER (PARTITION BY user_id …)`), `fn_user_favorite_genre(user)`, `v_favorite_genre_counts` |
| Popular movies by year | `v_popular_by_year` (`ROW_NUMBER() OVER (PARTITION BY release_year …)`), `sp_popular_by_year(from, to, n)` |
| Genre-based recommendations | `sp_recommend_by_genre(user, n)`: top 3 liked genres → unseen movies → score = genre match × weighted rating; cold-start fallback to top-rated |
| Many-to-many relationship | `movies` ↔ `genres` through `movie_genres` (composite PK); `users` ↔ `movies` through `ratings` |
| CTEs | every reporting view and the recommender |
| Ranking & window functions | `DENSE_RANK`, `RANK`, `ROW_NUMBER`, `NTILE`, `LAG`, running `SUM() OVER`, `SUM() OVER ()` shares |
| Constraints | PK, FK (CASCADE / RESTRICT), UNIQUE, CHECK (ranges, half stars, regex), NOT NULL, DEFAULT, ENUM, generated column |
| Triggers | **9**: you can only rate what you watched, no future dates, no viewing before joining, audit of changed/deleted ratings, tidy usernames, e-mails and titles |
| Transactions | `sp_rate_movie` and `sp_add_movie` roll back fully on any error (tested) |
| CRUD, JOINs, subqueries | `sql/06_crud_and_reports.sql` |
| Data cleaning | `scripts/clean_data.py`: year/title split, duplicate movies merged, genres split, ids fixed ([report](docs/data_cleaning_report.md)) |
| Dashboard | Power BI guide + ready CSVs in `data/powerbi/` |

## Tech stack

- **MySQL 8.0** (tested on 8.0.46), designed for MySQL Workbench
- **Python 3.10+** with pandas (data cleaning, CSV export) and pytest
- **Power BI Desktop** for the dashboard; matplotlib only for the diagram and preview images

## Quick start

### 1. Create the database

**Option A: MySQL Workbench.** Open and run these files in order (lightning-bolt button).
Each script handles its own `DELIMITER`.

```
sql/00_create_database.sql      empty movie_db
sql/01_schema.sql               tables + constraints
sql/02_functions_procedures.sql
sql/03_triggers.sql
sql/04_views.sql
sql/05_sample_data.sql          MovieLens + synthetic data (~11 MB, runs in under a minute)
sql/06_crud_and_reports.sql     optional: CRUD demo + required reports
sql/07_test_cases.sql           optional: SQL self-test -> 55 x PASS
```

> `05_sample_data.sql` is large for the Workbench editor. Use **File → Run SQL Script…**
> instead of opening it, with `movie_db` as the default schema.

**Option B: one command.**

```bash
pip install -r requirements.txt
export MRD_DB_USER=root MRD_DB_PASSWORD=yourpassword   # Windows: set MRD_DB_PASSWORD=...
python scripts/setup_database.py
```

### 2. Try it

```sql
USE movie_db;

-- 1. top-rated movies
SELECT rank_no, title, release_year, num_ratings, weighted_rating
  FROM v_top_rated WHERE rank_no <= 10;

-- 2. favourite genre of each user, and overall
SELECT user_id, genre, liked_count FROM v_user_favorite_genres WHERE genre_rank = 1;
SELECT * FROM v_favorite_genre_counts ORDER BY users_with_it_as_favourite DESC;

-- 3. top 3 movies of each year
CALL sp_popular_by_year(1994, 1999, 3);

-- 4. recommendations for user 1
CALL sp_recommend_by_genre(1, 10);

-- rate a movie (only works after watching it; 1215 = Army of Darkness)
CALL sp_rate_movie(1, 1215, 4.5, @action);                      -- error: not watched yet
CALL sp_log_watch(1, 1215, 100, 'tv', @w);
CALL sp_rate_movie(1, 1215, 4.5, @action);  SELECT @action;     -- INSERTED
```

### 3. Dashboard

Follow [docs/power_bi_guide.md](docs/power_bi_guide.md). The CSVs in `data/powerbi/` load
straight into Power BI with no MySQL driver.

## Database design

- **Problem statement**: [docs/problem_statement.md](docs/problem_statement.md)
- **ER diagram**: [docs/er_diagram.md](docs/er_diagram.md) ([PNG](docs/er_diagram.png))
- **Schema, data dictionary and normalisation**: [docs/schema.md](docs/schema.md)
- **Data source, licence and cleaning**: [docs/data_source.md](docs/data_source.md) and the generated
  [cleaning report](docs/data_cleaning_report.md)

```mermaid
erDiagram
    USERS ||--o{ RATINGS : gives
    MOVIES ||--o{ RATINGS : receives
    USERS ||--o{ WATCH_HISTORY : watches
    MOVIES ||--o{ WATCH_HISTORY : "is watched in"
    MOVIES ||--o{ MOVIE_GENRES : "is tagged with"
    GENRES ||--o{ MOVIE_GENRES : tags
    RATINGS ||--o{ RATING_AUDIT : "changes logged in"
```

## Data

| Table | Rows | Source |
|---|---:|---|
| movies | 9,737 | MovieLens |
| genres | 19 | MovieLens |
| movie_genres | 22,040 | MovieLens |
| ratings | 100,832 | MovieLens |
| users | 610 | ids from MovieLens; username, e-mail, age group, country **synthetic** |
| watch_history | 107,305 | **synthetic** |

Movies, genres and ratings come from **MovieLens `ml-latest-small`** (GroupLens Research,
University of Minnesota; also on Kaggle), used under its research/education licence and
cited as: F. Maxwell Harper and Joseph A. Konstan. 2015. *The MovieLens Datasets: History
and Context.* ACM TiiS 5, 4: 19:1–19:19. MovieLens has no user profiles or viewing
history, so those are generated with a fixed seed and labelled synthetic.

```bash
python scripts/clean_data.py          # data/raw -> data/clean + docs/data_cleaning_report.md
python scripts/generate_synthetic.py  # data/clean/users.csv, watch_history.csv
python scripts/build_sample_sql.py    # sql/05_sample_data.sql
python scripts/export_powerbi_csv.py  # data/powerbi/*.csv (needs the database)
```

## SQL scripts

| File | Contents |
|---|---|
| [`00_create_database.sql`](sql/00_create_database.sql) | create `movie_db` |
| [`01_schema.sql`](sql/01_schema.sql) | 8 tables, keys, CHECKs, indexes, settings |
| [`02_functions_procedures.sql`](sql/02_functions_procedures.sql) | 4 functions, 7 procedures (transactions, CTEs, recommender) |
| [`03_triggers.sql`](sql/03_triggers.sql) | 9 triggers |
| [`04_views.sql`](sql/04_views.sql) | 10 reporting views (CTEs, window functions) |
| [`05_sample_data.sql`](sql/05_sample_data.sql) | generated data |
| [`06_crud_and_reports.sql`](sql/06_crud_and_reports.sql) | CRUD walk-through (rolled back), ALTER, required reports, JOIN/subquery/window examples |
| [`07_test_cases.sql`](sql/07_test_cases.sql) | `CALL sp_run_tests();`: 55 self-checking tests |

## Testing

| Suite | Command | Result |
|---|---|---|
| SQL self-test (Workbench) | run `sql/07_test_cases.sql` | **55 / 55 pass** |
| Python + MySQL integration | `pytest` | **20 / 20 pass** |

The tests cover every CHECK, UNIQUE, FK, NOT NULL and ENUM rule; all triggers; both
transactions, including rollback on failure; the weighted-rating maths; the
recommender (no already-seen movies, only favourite genres, cold start); the data
cleaning rules; and the consistency of the sample data. Full results:
[docs/test_report.md](docs/test_report.md) (`python scripts/generate_test_report.py`).

pytest builds a throw-away database (`movie_test_sample`); set `MRD_DB_USER` and
`MRD_DB_PASSWORD` to an account that can create databases.

## Project structure

```
├── sql/                         00–07 scripts (run in order)
├── scripts/
│   ├── clean_data.py            MovieLens cleaning + report
│   ├── generate_synthetic.py    users' profile columns + watch history (synthetic)
│   ├── build_sample_sql.py      clean CSVs -> 05_sample_data.sql
│   ├── setup_database.py        one-command database build
│   ├── sql_runner.py            runs .sql files (DELIMITER aware)
│   ├── export_powerbi_csv.py    views -> data/powerbi/*.csv
│   ├── generate_test_report.py
│   ├── draw_er_diagram.py
│   └── draw_dashboard_preview.py
├── data/
│   ├── raw/ml-latest-small/     MovieLens files + GroupLens README (licence)
│   ├── clean/                   cleaned + synthetic CSVs
│   └── powerbi/                 CSV copies of the views for Power BI
├── tests/                       pytest suite + a tiny MovieLens-shaped fixture
└── docs/                        problem statement, ER diagram, schema, data source,
                                 cleaning report, Power BI guide, test report
```

## Submission checklist

| Deliverable | Where |
|---|---|
| Problem statement, users, objectives, scope | [docs/problem_statement.md](docs/problem_statement.md) |
| ER diagram + relational schema, keys, normalisation | [docs/er_diagram.png](docs/er_diagram.png) · [docs/schema.md](docs/schema.md) · [sql/01_schema.sql](sql/01_schema.sql) |
| Dataset, source, cleaning | [data/](data/) · [docs/data_source.md](docs/data_source.md) · [docs/data_cleaning_report.md](docs/data_cleaning_report.md) |
| SQL: DDL, DML, SELECT, JOINs, aggregates, subqueries, advanced | [sql/](sql/) |
| Testing: valid/invalid, duplicates, NULLs, edge cases, rollback | [sql/07_test_cases.sql](sql/07_test_cases.sql) · [tests/](tests/) · [docs/test_report.md](docs/test_report.md) |
| Power BI dashboard | [docs/power_bi_guide.md](docs/power_bi_guide.md) · `powerbi/` (add your .pbix and PDF) |
| Screenshots | [docs/screenshots/](docs/screenshots/) (add your Power BI screenshot) |
| Short demo | record a 1–2 minute screen video of the dashboard and the queries above |
