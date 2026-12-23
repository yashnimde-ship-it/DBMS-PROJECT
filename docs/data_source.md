# Data Source & Cleaning

## Source

| Data | Source | Real or synthetic |
|---|---|---|
| Movies, genres, ratings, IMDb/TMDB ids | **MovieLens `ml-latest-small`** by GroupLens Research, University of Minnesota (also published on Kaggle) | **Real** (anonymous) |
| User profile columns: username, e-mail, age group, country, join date | `scripts/generate_synthetic.py`, seed 2026 | **Synthetic** |
| `watch_history` (all rows) | `scripts/generate_synthetic.py`, seed 2026 | **Synthetic** |

The raw files are kept unchanged in [`data/raw/ml-latest-small/`](../data/raw/ml-latest-small/),
together with GroupLens's own `README.txt`, which contains the licence.

### Licence and citation

GroupLens allows the data set to be used "for any research purposes" and to be
redistributed, including transformations, under the same conditions, as long as:

- it is **not used commercially** without permission from GroupLens;
- you **do not claim endorsement** by the University of Minnesota or GroupLens;
- you **acknowledge the data set** by citing:

> F. Maxwell Harper and Joseph A. Konstan. 2015. The MovieLens Datasets: History and
> Context. *ACM Transactions on Interactive Intelligent Systems (TiiS)* 5, 4: 19:1–19:19.
> https://doi.org/10.1145/2827872

The full terms are in `data/raw/ml-latest-small/README.txt`. This project is a
non-commercial college assignment. `tags.csv` (3,683 free-text tags) is kept with the
raw files but not loaded, because the project's tables do not include tags.

### Why the synthetic parts

MovieLens users are numbers only (no names, ages or countries), and MovieLens has no
viewing history. The project asks for a `Users` table and a `Watch_History` table, so
those columns are generated with a fixed seed and **labelled synthetic** everywhere.
`example.com` e-mails are reserved for documentation, so none belong to a real person.

How watch history is generated:

| Rows | Rule |
|---|---|
| One viewing per rating | 5 minutes to 10 hours **before** the rating (the database only allows rating what you watched). 35% of ratings ≤ 2.0 were stopped early (30–89%). |
| Rewatches | About 4% of 4.5 and 5 star movies are watched again 1–365 days later. |
| Abandoned viewings | About 6% extra per user: popular movies they never rated, stopped at 3–59%. |
| Device | tv 40%, laptop 27%, mobile 25%, tablet 8% |

## Pipeline

```
data/raw/ml-latest-small/*.csv           (MovieLens, unchanged)
   │  scripts/clean_data.py         ->  data/clean/{movies,genres,movie_genres,ratings}.csv
   │                                    + docs/data_cleaning_report.md
   │  scripts/generate_synthetic.py ->  data/clean/{users,watch_history}.csv
   │  scripts/build_sample_sql.py   ->  sql/05_sample_data.sql
   ▼
MySQL movie_db  ->  scripts/export_powerbi_csv.py  ->  data/powerbi/*.csv  ->  Power BI
```

Run all three in order to rebuild everything from the raw files.

## What the cleaning fixes

MovieLens is tidy compared with most real data, but it still breaks the rules of a
relational schema. The counts for each fix are in the generated
[cleaning report](data_cleaning_report.md).

| Problem in the raw data | Fix |
|---|---|
| Year inside the title: `Toy Story (1995)` (breaks 1NF) | split into `title` + `release_year` |
| Title with no year, or a year range like `(2016–)` | year = NULL, or the first year |
| Trailing article: `Matrix, The` | moved to the front: `The Matrix` |
| Several genres in one field: `Action\|Sci-Fi` (breaks 1NF) | one `movie_genres` row per genre |
| `(no genres listed)` | no genre rows (shown as "(no genres listed)" in `v_movie_stats`) |
| **Duplicate movies**: the same title + year under two movieIds | merged into the id with more ratings; genres combined; ratings moved |
| A user who rated both copies of a duplicate | only the later rating kept |
| IMDb id stored as a number (`114709`) | `tt0114709` |
| Missing TMDB id | NULL |
| Rating missing or not 0.5–5.0 in half stars | row dropped (none in this release, but checked) |
| Unix timestamps | `DATETIME` in UTC |
