# Data Source & Cleaning

## Source

All sample data is **synthetic** and was generated for this project. No real people,
books or contact details are used.

| What | How it was made |
|---|---|
| Authors (40) and members (80) | Random combinations of common first and last names |
| E-mail addresses | `first.last@example.com` (`example.com` is reserved for documentation) |
| Phone numbers | Random 10-digit numbers starting with 9 |
| Book titles (120) | Built from word lists, e.g. "The Silent River" |
| ISBN-13 | Random digits with a **valid check digit**, prefix 978 or 979 |
| Genres and publishers | Fixed lists of 12 genres and 10 fictional publishers |
| Copies (237) | 1–4 per title, barcode `LIB-<book>-<n>` |
| Staff and demo accounts | 1 admin, 2 librarians, 1 demo member (fixed) |
| Loans, returns, fines | 150-day simulation (see below) |

The generators use fixed random seeds (`2026` and `7`), so running them again gives
exactly the same data.

## Pipeline

```
scripts/generate_raw_data.py  ->  data/raw/*.csv           (messy on purpose)
scripts/clean_data.py         ->  data/clean/*.csv         + docs/data_cleaning_report.md
scripts/build_sample_sql.py   ->  sql/05_sample_data.sql   + data/clean/{book_copies,accounts,loan_history}.csv
```

### 1. Raw data with deliberate problems

To give the cleaning step real work, the raw files contain:

- **duplicates**: the same author or member with different letter case and extra
  spaces, and the same ISBN written with hyphens;
- **missing values**: no nationality, birth year, genre, publisher or phone, and one
  row each with no title or no e-mail;
- **invalid values**: an ISBN with 5 digits, e-mail `not-an-email`, publish years 0, 1203 and 2099;
- **formatting noise**: phones written as `+91 98765 43210` or `987-654-3210`, and
  e-mails in capitals.

### 2. Cleaning rules

| Problem | Rule | Why |
|---|---|---|
| Extra spaces or odd case in names | trim, collapse spaces, Title Case | so duplicate detection works |
| Duplicate author (same name) | keep first | `UNIQUE(first_name, last_name)` |
| Duplicate ISBN | strip `-` and spaces, keep first | `UNIQUE(isbn)` |
| Duplicate member (same e-mail) | lower-case e-mail, keep first | `UNIQUE(email)` |
| Missing title, ISBN, e-mail or name | **drop the row** | required (`NOT NULL`) columns cannot be guessed |
| Invalid ISBN or e-mail | drop the row | would violate `CHECK` constraints |
| Missing genre | fill with `'General'` | column is `NOT NULL DEFAULT 'General'` |
| Missing publisher, nationality, birth year or phone | keep as `NULL` | optional columns; inventing values would be wrong |
| Impossible publish year | set to `NULL` | the value is clearly wrong but the book is valid |
| Phone formats | keep the last 10 digits, else `NULL` | `CHECK (phone REGEXP '^[0-9]{10}$')` |

Each rule's row count is in **[data_cleaning_report.md](data_cleaning_report.md)**.
Summary: authors 45 → 40, books 128 → 120, members 87 → 80.

### 3. Transaction history (simulation)

`build_sample_sql.py` simulates 150 days of lending under the **same rules as the
triggers**: a 3-book limit, blocking at ₹200 of unpaid fines, and one copy of a title
per member. Each member has 1–2 favourite genres and an activity level, so the most
borrowed books and the recommendations look realistic. Outcomes: 70% returned on
time, 20% late, ~5% very late, ~3% damaged, ~1.5% lost. About 75% of fines are paid
later.

- Loans are inserted **without** `due_date` and returns **without** fines. The
  triggers fill those in, so loading the data also tests the triggers.
- All transaction dates are written as `CURDATE() - INTERVAL n DAY`, so whenever the
  file is loaded there are overdue loans, loans due soon and a believable monthly trend.
- The demo member (`demo.member@example.com`) is always given one overdue loan and
  one loan due in 2 days, so the reminder feature can be shown.
