# 📚 Smart Library Management System

A MySQL 8 database for a college library, with a small Python/Streamlit web app on top.
Every library rule is enforced **inside MySQL** with constraints, triggers and stored
procedures:
- availability updates itself;
- overdue fines are calculated automatically;
- borrowing limits are enforced.

The app adds role-based screens, due-date reminders and loan-history recommendations.

![Demo](docs/demo/demo.gif)

> Short demo, also as video: [`docs/demo/demo.mp4`](docs/demo/demo.mp4). The librarian issues a book, a trigger
> blocks a member with unpaid fines, a late return raises a fine automatically, then the reminders,
> and finally the member's alerts, renewal and recommendations.

---

## Contents
1. [Features](#features)
2. [Tech stack](#tech-stack)
3. [Quick start](#quick-start)
4. [Screenshots](#screenshots)
5. [Database design](#database-design)
6. [SQL scripts](#sql-scripts)
7. [Testing](#testing)
8. [Project structure](#project-structure)
9. [Submission checklist](#submission-checklist)

## Features

| Requirement | How it is met |
|---|---|
| Available books | `v_available_books` view; catalogue search with an *Available only* filter |
| Overdue loans | `v_overdue_loans` view (days late + fine so far); `sp_overdue_report(date)` for any date |
| Fine calculation | `fn_overdue_fine`: ₹5/day, capped at ₹500. Raised automatically on return by `trg_returns_after_insert`, plus damage (₹150) and lost (₹800) fees |
| Most borrowed books | `v_most_borrowed` with `DENSE_RANK()`; dashboard chart |
| Automatic availability | Triggers on `book_copies`, `loans` and `returns` keep `books.available_copies` correct |
| CRUD | Books, authors, copies, members, through the app and in `sql/06_crud_and_reports.sql` |
| Date functions | `DATEDIFF`, `DATE_ADD`, `CURDATE`, `DATE_FORMAT`, `DAYNAME`, `TIMESTAMPDIFF`, `LAST_DAY`, `WEEK`, `QUARTER` |
| Constraints | PK, FK (RESTRICT, CASCADE, SET NULL), UNIQUE, CHECK (regex, ranges, cross-column), NOT NULL, DEFAULT |
| Triggers / procedures | **14 triggers, 4 functions, 10 procedures, 10 views** (plus 5 test-helper procedures installed by `07_test_cases.sql`) |
| ✨ Due-date reminders | `sp_due_reminders` writes the message text; members see alerts when they log in; librarians mark reminders sent |
| ✨ Recommendations | `sp_recommend_books` scores titles by genre, author and "similar readers", and falls back to popular titles |
| Roles | **Admin** (rules, roles, audit), **Librarian** (desk work), **Member** (own loans) |
| Security | Salted SHA-256 passwords checked inside MySQL; parameterised queries throughout |
| Audit | Fine payments, role and status changes, and book deletions go to `audit_log` |

## Tech stack

- **MySQL 8.0** (tested on 8.0.46), designed in MySQL Workbench
- **Python 3.10+**, Streamlit, mysql-connector-python, pandas, Altair
- pytest and Playwright for testing and screenshots

## Quick start

### 1. Create the database

**Option A: MySQL Workbench.** Open and run these files in order (lightning-bolt
button). Each script handles its own `DELIMITER`.

```
sql/00_create_database.sql      empty library_db
sql/01_schema.sql               tables + constraints
sql/02_functions_procedures.sql
sql/03_triggers.sql
sql/04_views.sql
sql/05_sample_data.sql          sample data (loads through the triggers)
sql/06_crud_and_reports.sql     optional: CRUD demo + required reports
sql/07_test_cases.sql           optional: SQL self-test -> 41 x PASS
```

**Option B: one command.**

```bash
pip install -r requirements.txt
export LMS_DB_USER=root LMS_DB_PASSWORD=yourpassword   # Windows: set LMS_DB_USER=root
python scripts/setup_database.py
```

### 2. Run the app

```bash
cp .streamlit/secrets.toml.example .streamlit/secrets.toml   # put your MySQL password in it
streamlit run app/streamlit_app.py
```

Open http://localhost:8501 and log in with a demo account:

| Role | E-mail | Password |
|---|---|---|
| Admin | `admin@library.example.com` | `admin123` |
| Librarian | `librarian@library.example.com` | `librarian123` |
| Member (demo) | `demo.member@example.com` | `member123` |

Every other sample member also uses `member123`.

> Sample transaction dates are relative to the day you load them (`CURDATE() - INTERVAL n DAY`),
> so the overdue list and reminders always look realistic.

## Screenshots

| | |
|---|---|
| **Login** ![](docs/screenshots/00_login.png) | **Member home**: reminders, loans, recommendations ![](docs/screenshots/member_01_home.png) |
| **Librarian dashboard** ![](docs/screenshots/librarian_01_dashboard.png) | **Issue & return** ![](docs/screenshots/librarian_02_issue___return.png) |
| **Overdue & reminders** ![](docs/screenshots/librarian_03_overdue___reminders.png) | **Fines** ![](docs/screenshots/librarian_04_fines.png) |
| **Catalogue** ![](docs/screenshots/librarian_05_catalogue.png) | **Manage books** ![](docs/screenshots/librarian_06_manage_books.png) |
| **Admin: library rules** ![](docs/screenshots/admin_01_library_rules.png) | **Admin: database objects & audit log** ![](docs/screenshots/admin_03_database___audit.png) |

All 14 screens are in [`docs/screenshots/`](docs/screenshots/).

## Database design

- **Problem statement**: [docs/problem_statement.md](docs/problem_statement.md)
- **ER diagram**: [docs/er_diagram.md](docs/er_diagram.md) ([PNG](docs/er_diagram.png))
- **Schema, data dictionary and normalisation**: [docs/schema.md](docs/schema.md)
- **Power BI dashboard**: [docs/power_bi_guide.md](docs/power_bi_guide.md) (live MySQL connection or the CSVs in `data/powerbi/`)
- **Data source and cleaning**: [docs/data_source.md](docs/data_source.md) and the generated
  [cleaning report](docs/data_cleaning_report.md)

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : writes
    BOOKS ||--o{ BOOK_COPIES : "has copies"
    BOOK_COPIES ||--o{ LOANS : "is lent in"
    MEMBERS ||--o{ LOANS : borrows
    LOANS ||--o| RETURNS : "is closed by"
    LOANS ||--o{ FINES : "may incur"
    MEMBERS ||--o{ FINES : owes
```

### Sample data

Synthetic and reproducible (fixed seeds). The raw CSVs contain deliberate duplicates,
missing values and bad formats, which `scripts/clean_data.py` fixes:

| Table | Raw | Clean |
|---|---:|---:|
| authors | 45 | 40 |
| books | 128 | 120 |
| members | 87 | 80 |

Then 150 days of lending are simulated: **~770 loans, ~700 returns, ~210 fines, 237 copies**.

```bash
python scripts/generate_raw_data.py   # data/raw/*.csv
python scripts/clean_data.py          # data/clean/*.csv + docs/data_cleaning_report.md
python scripts/build_sample_sql.py    # sql/05_sample_data.sql
```

## SQL scripts

| File | Contents |
|---|---|
| [`00_create_database.sql`](sql/00_create_database.sql) | create `library_db` |
| [`01_schema.sql`](sql/01_schema.sql) | 9 tables, 41 constraints, indexes, default settings |
| [`02_functions_procedures.sql`](sql/02_functions_procedures.sql) | 4 functions, 10 procedures (transactions, CTEs) |
| [`03_triggers.sql`](sql/03_triggers.sql) | 14 triggers: availability, lending rules, fines, audit |
| [`04_views.sql`](sql/04_views.sql) | 10 reporting views (window functions) |
| [`05_sample_data.sql`](sql/05_sample_data.sql) | generated sample data |
| [`06_crud_and_reports.sql`](sql/06_crud_and_reports.sql) | CRUD walk-through (rolled back), required reports, date-function examples |
| [`07_test_cases.sql`](sql/07_test_cases.sql) | `CALL sp_run_tests();`: 41 self-checking tests |

Examples:

```sql
-- available books
SELECT * FROM v_available_books ORDER BY title;

-- overdue loans with the fine so far
SELECT member_name, title, due_date, days_overdue, fine_to_date
  FROM v_overdue_loans ORDER BY days_overdue DESC;

-- most borrowed
SELECT * FROM v_most_borrowed WHERE popularity_rank <= 10;

-- issue / return (availability and fines update automatically)
CALL sp_issue_book(17, 98, 2, @loan);  SELECT @loan;
CALL sp_return_book(@loan, 'good', 2, @fine);  SELECT @fine;

-- smart features
CALL sp_due_reminders(3);
CALL sp_recommend_books(4, 5);
```

## Testing

| Suite | Command | Result |
|---|---|---|
| SQL self-test (Workbench) | run `sql/07_test_cases.sql` | **41 / 41 pass** |
| Python + MySQL integration | `pytest` | **69 / 69 pass** |
| UI smoke test (all 14 pages, 3 roles) | `python scripts/capture_screenshots.py --check-only` | no exceptions |

The tests cover:
- every CHECK, UNIQUE, FK and NOT NULL constraint;
- every lending rule;
- fine maths, including the cap and configurable rates;
- damaged and lost returns;
- renewals, reminders and recommendations;
- consistency of the sample data;
- the cleaning functions.

Full results: [docs/test_report.md](docs/test_report.md). Regenerate it with
`python scripts/generate_test_report.py`.

pytest creates throw-away databases (`lms_test_sample`, `lms_test_fresh`). Set
`LMS_DB_USER` and `LMS_DB_PASSWORD` to an account that can create databases.

## Project structure

```
├── app/
│   ├── streamlit_app.py      login + role-based navigation
│   ├── db.py                 MySQL access, friendly error messages
│   ├── services.py           library operations (calls procedures and views)
│   └── views/                member.py, librarian.py, admin.py, common.py
├── sql/                      00–07 scripts (run in order)
├── scripts/
│   ├── generate_raw_data.py  synthetic raw data (with problems)
│   ├── clean_data.py         cleaning + report
│   ├── build_sample_sql.py   simulation -> 05_sample_data.sql
│   ├── setup_database.py     one-command database build
│   ├── sql_runner.py         runs .sql files (DELIMITER aware)
│   ├── generate_test_report.py
│   ├── capture_screenshots.py
│   └── record_demo.py
├── data/raw, data/clean      CSV files
├── tests/                    pytest suite
└── docs/                     problem statement, ER diagram, schema, data source,
                              cleaning report, test report, screenshots, demo
```

## Submission checklist

| Deliverable | Where |
|---|---|
| Problem statement | [docs/problem_statement.md](docs/problem_statement.md) |
| ER diagram | [docs/er_diagram.png](docs/er_diagram.png) · [docs/er_diagram.md](docs/er_diagram.md) |
| Schema | [sql/01_schema.sql](sql/01_schema.sql) · [docs/schema.md](docs/schema.md) |
| Sample data (+ source, cleaning) | [sql/05_sample_data.sql](sql/05_sample_data.sql) · [data/](data/) · [docs/data_source.md](docs/data_source.md) · [docs/data_cleaning_report.md](docs/data_cleaning_report.md) |
| SQL scripts (CRUD, date functions, constraints, triggers, procedures) | [sql/](sql/) |
| Tests | [sql/07_test_cases.sql](sql/07_test_cases.sql) · [tests/](tests/) · [docs/test_report.md](docs/test_report.md) |
| README with screenshots | this file · [docs/screenshots/](docs/screenshots/) |
| Short demo | [docs/demo/demo.gif](docs/demo/demo.gif) · [docs/demo/demo.mp4](docs/demo/demo.mp4) |

### Regenerating the screenshots and demo

```bash
streamlit run app/streamlit_app.py &                    # port 8501, library_db
python scripts/capture_screenshots.py

python scripts/setup_database.py --database library_demo
LMS_DB_NAME=library_demo streamlit run app/streamlit_app.py --server.port 8502 &
python scripts/record_demo.py                           # changes library_demo only
```
