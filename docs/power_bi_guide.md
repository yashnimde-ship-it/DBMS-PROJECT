# Power BI Dashboard Guide

Power BI Desktop is Microsoft's free dashboard tool. Here it is the **reporting layer**:
it reads the reporting views of `movie_db` and shows the four required outputs on one
page, without anyone writing SQL.

> Power BI Desktop runs on **Windows only**. Install it free from the Microsoft Store
> ("Power BI Desktop").

## 1. Get the data in (pick one)

### Option A — CSV files (easiest, no driver needed)

The repo already contains CSV copies of the views in [`data/powerbi/`](../data/powerbi/).
Power BI → **Home → Get data → Text/CSV** → pick each file → **Load**:

| File | Used for |
|---|---|
| `v_movie_stats.csv` | KPI cards, decade chart, rating band |
| `v_top_rated.csv` | Top-rated table |
| `v_genre_stats.csv` | Ratings by genre |
| `v_favorite_genre_counts.csv` | Favourite genres |
| `v_popular_by_year.csv` | Popular movies by year |
| `v_monthly_activity.csv` | Ratings over time |
| `v_rating_distribution.csv` | Star distribution |
| `v_user_summary.csv` | Users by country / age group |
| `v_device_stats.csv` | Completion by device |
| `recommendations_sample.csv` | Recommendations for users 1–50 |

To refresh them after changing the data: `python scripts/export_powerbi_csv.py`.

### Option B — live from MySQL

1. Install **MySQL Connector/NET** (Power BI needs it to talk to MySQL), then restart Power BI.
2. **Home → Get data → More… → Database → MySQL database → Connect**.
3. Server: `localhost` (if that fails, `127.0.0.1:3306`), Database: `movie_db` → OK.
   Log in on the **Database** tab with your MySQL user and password.
4. In the Navigator tick the **views** listed above (not the tables) → **Load**.
   `recommendations_sample` comes from the CSV, because a stored procedure result
   cannot be loaded as a table.

## 2. Model

Each view is a ready-made report table, so **no relationships are needed**. If Power BI
creates any automatically, delete them in **Model view** (they can mix up the numbers).

Change these column types in **Power Query** (Transform data) if Power BI guessed wrong:
`month_start` → Date; `release_year`, `decade` → Whole number (and in the Column tools
ribbon set **Summarization: Don't summarize**); `avg_rating`, `weighted_rating` → Decimal number.

## 3. Measures

**Modeling → New measure**, one per line:

```DAX
Movies          = COUNTROWS(v_movie_stats)
Total Ratings   = SUM(v_movie_stats[num_ratings])
Users           = COUNTROWS(v_user_summary)
Average Rating  = DIVIDE(SUMX(v_movie_stats, v_movie_stats[avg_rating] * v_movie_stats[num_ratings]), [Total Ratings])
Completion %    = DIVIDE(SUM(v_device_stats[completed_watches]), SUM(v_device_stats[watches]))
```

`Average Rating` is weighted by the number of ratings, so it equals the true average of
all ratings (a plain average of movie averages would not). Format **Completion %** as a percentage.

## 4. Build the page "Movie Ratings Dashboard"

| # | Visual | Fields |
|---|---|---|
| 1 | **Card** ×5 (top row) | Movies, Total Ratings, Users, Average Rating, Completion % |
| 2 | **Table** — Top 10 rated movies | `v_top_rated`: rank_no, title, release_year, num_ratings, weighted_rating. Filters pane → `rank_no` ≤ 10; sort by rank_no |
| 3 | **Clustered bar chart** — Favourite genres | Y-axis `v_favorite_genre_counts[genre]`, X-axis `users_with_it_as_favourite` |
| 4 | **Clustered column chart** — Ratings by genre | X-axis `v_genre_stats[genre]`, Y-axis `ratings`; tooltip `avg_rating` |
| 5 | **Table** — Popular movies by year | `v_popular_by_year`: release_year, rank_in_year, title, num_ratings. Filter `rank_in_year` ≤ 3 |
| 6 | **Slicer** — Release year | `v_popular_by_year[release_year]` (style: Between, or Dropdown) — filters visual 5 |
| 7 | **Line chart** — Ratings per year | X-axis `v_monthly_activity[year]`, Y-axis `ratings` (Sum) |
| 8 | **Column chart** — Star distribution | X-axis `v_rating_distribution[rating]`, Y-axis `ratings`; sort axis by rating, ascending |
| 9 | **Table** — Recommendations | `recommendations_sample`: rec_rank, title, because_you_like, weighted_rating. Filter `rec_rank` ≤ 10 |
| 10 | **Slicer** — User | `recommendations_sample[user_id]` (single select) — filters visual 9 |

Optional second page "Audience": donut of users by `v_user_summary[country]`,
column chart of users by `age_group`, and a bar chart of `v_device_stats[completion_pct]` by `device`.

Tips: give every visual a title (Format → General → Title), keep one colour for
single-series charts, and keep the cards on one row at the top. The slicers only
filter visuals built on the same view, which is what we want here.

## 5. Save and submit

1. **File → Save as** → `powerbi/movie_dashboard.pbix` inside this repo.
2. **File → Export → Export to PDF** → `powerbi/movie_dashboard.pdf`, so the teacher
   can see it without Power BI.
3. Take a screenshot to `docs/screenshots/powerbi_dashboard.png` and commit all three.

## What it shows (for the viva)

- **Top-rated table** → the weighted rating keeps rarely rated movies out of the top.
- **Favourite genres vs ratings by genre** → the most-watched genre is not always the most-loved one.
- **Popular by year** → what everyone watched in a given year (pick 1994 or 1999).
- **Recommendations** → pick a user; the "because you like" column explains each suggestion.
- **Ratings per year** → when the MovieLens community was most active.
