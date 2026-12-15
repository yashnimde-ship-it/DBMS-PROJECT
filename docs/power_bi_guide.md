# Power BI Dashboard Guide

Power BI Desktop is Microsoft's free tool for interactive dashboards. Here it is
the **reporting layer**: it reads the reporting views in `library_db` and shows the
library's state on one page, without anyone writing SQL.

> Power BI Desktop runs on **Windows only**. Install it free from the Microsoft Store
> ("Power BI Desktop").

## 1. Get the data in (pick one)

### Option A — live from MySQL (best)

1. Install **MySQL Connector/NET** (Power BI needs it to talk to MySQL):
   <https://dev.mysql.com/downloads/connector/net/>. Restart Power BI afterwards.
2. Power BI → **Home → Get data → More… → Database → MySQL database → Connect**.
3. Server: `localhost`, Database: `library_db` → OK. Log in with **Database** tab,
   your MySQL user and password.
4. In the Navigator tick these **views** (not the tables) → **Load**:
   `v_book_catalog`, `v_most_borrowed`, `v_monthly_activity`, `v_genre_stats`,
   `v_overdue_loans`, `v_fine_details`, `v_member_summary`.

Click **Refresh** later to pull the latest data.

### Option B — CSV files (no driver needed)

If Option A fails (common on college laptops), use the CSV copies of the same views:

```bash
python scripts/export_powerbi_csv.py     # writes data/powerbi/*.csv
```

Power BI → **Get data → Text/CSV** → pick each file in `data/powerbi/` → **Load**.
The committed CSVs are a snapshot; rerun the script to refresh them.

## 2. Build the dashboard

Each view is a ready-made report table, so **no relationships are needed**. If Power BI
creates any automatically, delete them in **Model view** (they can mix up the numbers).

Create these measures (**Modeling → New measure**), one per line:

```DAX
Total Titles   = COUNTROWS(v_book_catalog)
Copies on Shelf = SUM(v_book_catalog[available_copies])
Overdue Loans  = COUNTROWS(v_overdue_loans)
Unpaid Fines   = CALCULATE(SUM(v_fine_details[amount]), v_fine_details[status] = "unpaid")
Fines Collected = CALCULATE(SUM(v_fine_details[amount]), v_fine_details[status] = "paid")
```

Then add these visuals (drag from **Visualizations**, then fields into the slots):

| # | Visual | Fields |
|---|---|---|
| 1 | **Card** ×5 (top row) | one measure each: Total Titles, Copies on Shelf, Overdue Loans, Unpaid Fines, Fines Collected |
| 2 | **Clustered bar chart** — Most borrowed books | Y-axis `v_most_borrowed[title]`, X-axis `times_borrowed`. Filters pane → `popularity_rank` ≤ 10 |
| 3 | **Line chart** — Loans per month | X-axis `v_monthly_activity[month]`, Y-axis `loans_issued` (add `returned_late` as a 2nd line) |
| 4 | **Clustered column chart** — Loans by genre | X-axis `v_genre_stats[genre]`, Y-axis `loans` |
| 5 | **Donut chart** — Fines by status | Legend `v_fine_details[status]`, Values `amount` |
| 6 | **Table** — Overdue loans | `v_overdue_loans`: member_name, title, due_date, days_overdue, fine_to_date (sort by days_overdue) |
| 7 | **Slicer** — Genre filter | `v_book_catalog[genre]` (filters visuals built on `v_book_catalog`) |

Tips: give every visual a title (Format → Title), use one colour for single-series
charts, and keep cards on one row at the top.

## 3. Save and submit

1. **File → Save as** → `powerbi/library_dashboard.pbix` inside this repo.
2. **File → Export → Export to PDF** → `powerbi/library_dashboard.pdf` (so the
   teacher can see it without Power BI).
3. Take a screenshot to `docs/screenshots/powerbi_dashboard.png` and commit all three.

## What it shows (for the viva)

- **Most borrowed books** → what the library should buy more copies of.
- **Loans per month / late returns** → busy periods and whether reminders reduce lateness.
- **Overdue table + unpaid fines** → who to follow up with today.
- **Genre chart** → which sections of the library are used.

All numbers come from the same MySQL views the app uses, so the app and the
dashboard always agree.
