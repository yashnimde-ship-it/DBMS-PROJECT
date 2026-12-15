# Database Schema

Database `library_db`, MySQL 8.0.16+ (InnoDB, `utf8mb4`). The full DDL is in
[`sql/01_schema.sql`](../sql/01_schema.sql) and the diagram is in [er_diagram.md](er_diagram.md).

## Tables

| Table | Purpose | Rows in sample |
|---|---|---:|
| `authors` | People who wrote the books | 40 |
| `books` | One row per title (ISBN) | 120 |
| `book_copies` | Each physical copy, with its own barcode and status | 237 |
| `members` | Everyone who can log in: members, librarians, admins | 84 |
| `loans` | Each time a copy is issued | ~770 |
| `returns` | Closing record for a loan (at most one per loan) | ~700 |
| `fines` | Overdue, damage or lost fees, raised by trigger | ~210 |
| `library_settings` | Business rules as data (loan days, fine rate, …) | 8 |
| `audit_log` | Sensitive changes written by triggers | grows |

## Data dictionary

### authors
| Column | Type | Constraints |
|---|---|---|
| author_id | INT | **PK**, AUTO_INCREMENT |
| first_name, last_name | VARCHAR(50) | NOT NULL, **UNIQUE(first_name, last_name)**, CHECK not blank |
| nationality | VARCHAR(50) | NULL |
| birth_year | SMALLINT | NULL, CHECK 1000–2025 |

### books
| Column | Type | Constraints |
|---|---|---|
| book_id | INT | **PK** |
| isbn | CHAR(13) | NOT NULL, **UNIQUE**, CHECK `^97[89][0-9]{10}$` |
| title | VARCHAR(200) | NOT NULL, CHECK not blank, INDEX |
| author_id | INT | **FK → authors** (ON DELETE RESTRICT) |
| genre | VARCHAR(40) | NOT NULL DEFAULT 'General', INDEX |
| publisher | VARCHAR(100) | NULL |
| publish_year | SMALLINT | NULL, CHECK 1450–2100 |
| total_copies, available_copies | INT | maintained by triggers; CHECK `0 ≤ available ≤ total` |
| added_on | DATE | DEFAULT (CURRENT_DATE) |

### book_copies
| Column | Type | Constraints |
|---|---|---|
| copy_id | INT | **PK** |
| book_id | INT | **FK → books** (ON DELETE CASCADE) |
| barcode | VARCHAR(20) | NOT NULL, **UNIQUE**, CHECK `^[A-Z0-9-]{4,20}$` |
| copy_condition | ENUM | new / good / fair / damaged |
| status | ENUM | available / on_loan / maintenance / lost; INDEX(book_id, status) |
| shelf_location | VARCHAR(20) | NULL |
| acquired_date | DATE | DEFAULT (CURRENT_DATE) |

### members
| Column | Type | Constraints |
|---|---|---|
| member_id | INT | **PK** |
| first_name, last_name | VARCHAR(50) | NOT NULL |
| email | VARCHAR(100) | NOT NULL, **UNIQUE**, CHECK e-mail pattern |
| phone | CHAR(10) | NULL, CHECK 10 digits |
| role | ENUM | member / librarian / admin |
| status | ENUM | active / suspended / expired |
| max_loans | TINYINT | DEFAULT 3, CHECK 1–10 |
| membership_date | DATE | DEFAULT (CURRENT_DATE) |
| password_salt, password_hash | CHAR(16), CHAR(64) | SHA-256(salt + password); no plain-text passwords. Limitation: SHA-256 is a fast hash, so a stolen database can be brute-forced quickly. MySQL has no bcrypt/argon2; a real deployment should hash in Python with bcrypt instead. Acceptable for this lab project. |

### loans
| Column | Type | Constraints |
|---|---|---|
| loan_id | INT | **PK** |
| copy_id | INT | **FK → book_copies** (RESTRICT) |
| member_id | INT | **FK → members** (RESTRICT) |
| loan_date | DATE | DEFAULT (CURRENT_DATE); trigger rejects future dates |
| due_date | DATE | trigger default = loan_date + `loan_period_days`; **CHECK due_date > loan_date** |
| status | ENUM | active / returned; INDEX(member_id, status), INDEX(status, due_date) |
| renewal_count | TINYINT | CHECK 0–10, limit taken from settings |
| issued_by | INT | FK → members (staff), ON DELETE SET NULL |
| reminder_sent_on | DATE | set by `sp_mark_reminders_sent` |

### returns
| Column | Type | Constraints |
|---|---|---|
| return_id | INT | **PK** |
| loan_id | INT | **FK → loans**, **UNIQUE** (one return per loan) |
| return_date | DATE | trigger checks loan_date ≤ return_date ≤ today |
| condition_on_return | ENUM | good / fair / damaged / lost |
| received_by | INT | FK → members (staff), ON DELETE SET NULL |
| remarks | VARCHAR(255) | the only editable column (trigger) |

### fines
| Column | Type | Constraints |
|---|---|---|
| fine_id | INT | **PK** |
| loan_id | INT | **FK → loans**, **UNIQUE(loan_id, fine_type)** |
| member_id | INT | **FK → members** |
| fine_type | ENUM | overdue / damage / lost |
| days_overdue | INT | CHECK ≥ 0 |
| amount | DECIMAL(8,2) | CHECK > 0 |
| issued_date | DATE | |
| status | ENUM | unpaid / paid / waived |
| paid_date | DATE | CHECK: NULL if unpaid, otherwise ≥ issued_date |

## Relationships

| Parent | Child | Cardinality | On delete |
|---|---|---|---|
| authors | books | 1 : N | RESTRICT (an author with books can't be deleted) |
| books | book_copies | 1 : N | CASCADE, but copies with loans are protected by the next row |
| book_copies | loans | 1 : N | RESTRICT |
| members | loans (borrower) | 1 : N | RESTRICT (members with history are suspended, not deleted) |
| loans | returns | 1 : 0..1 | RESTRICT |
| loans | fines | 1 : 0..3 (one per type) | RESTRICT |
| members | fines | 1 : N | RESTRICT |

## Normalisation

- **1NF**: every column is atomic (author first and last names are split; one row per copy).
- **2NF**: every table has a single-column surrogate key, so there are no partial dependencies.
- **3NF**: non-key columns depend only on the key. Author details live in `authors`,
  not `books`, and title details live in `books`, not `book_copies`.
- **Deliberate denormalisation**: `books.total_copies` and `books.available_copies` can
  be derived from `book_copies`. They are stored to make availability queries fast, and
  four triggers keep them correct, which is the "automatic availability updates"
  requirement. A CHECK constraint and a test confirm they never drift.
- `fines.member_id` is also derivable through `loans`. It is kept so fine totals per
  member need no join (used by the borrowing-block rule).

## Other database objects

| Kind | Name | Job |
|---|---|---|
| Function | `fn_setting(key)` | read a business rule |
| Function | `fn_overdue_fine(due, returned)` | `LEAST(GREATEST(DATEDIFF(..),0) × rate, cap)` |
| Function | `fn_member_unpaid_fines(id)`, `fn_member_active_loans(id)` | helpers for the rules |
| Procedure | `sp_issue_book` | transaction: pick the best available copy, insert the loan |
| Procedure | `sp_return_book` | transaction: insert the return, report the total fine |
| Procedure | `sp_renew_loan` | +1 loan period; blocked when overdue, at the limit, or with fines |
| Procedure | `sp_pay_fine` | mark a fine paid or waived |
| Procedure | `sp_register_member`, `sp_authenticate` | salted SHA-256 accounts and login |
| Procedure | `sp_overdue_report(date)` | overdue loans as of any date |
| Procedure | `sp_due_reminders(days)`, `sp_mark_reminders_sent(days)` | smart reminders |
| Procedure | `sp_recommend_books(member, n)` | loan-history recommendations (CTEs) |
| Trigger | `trg_copies_after_insert/update/delete` | keep availability counters in sync |
| Trigger | `trg_copies_before_update` | a copy on an active loan can't be freed or moved |
| Trigger | `trg_loans_before_insert` | defaults + lending rules (SIGNAL) |
| Trigger | `trg_loans_after_insert` | copy → on_loan |
| Trigger | `trg_returns_before_insert` | validate the return |
| Trigger | `trg_returns_after_insert` | close the loan, free the copy, **create fines** |
| Trigger | `trg_returns_before_update/delete` | returns are permanent |
| Trigger | `trg_fines_before_update` / `after_update` | lock settled fines / audit payments |
| Trigger | `trg_members_after_update`, `trg_books_after_delete` | audit role, status and deletions |
| View | `v_book_catalog`, `v_available_books` | catalogue / **available books** |
| View | `v_active_loans`, `v_overdue_loans`, `v_due_soon` | **overdue loans** with fine to date |
| View | `v_most_borrowed` | **most borrowed** (DENSE_RANK) |
| View | `v_fine_details`, `v_member_summary`, `v_monthly_activity`, `v_genre_stats` | reports |

## Lending rules (all enforced in MySQL)

| Rule | Where |
|---|---|
| Due date = loan date + 14 days | `trg_loans_before_insert` (`loan_period_days`) |
| Copy must be `available` | `trg_loans_before_insert` |
| Member must be `active` | `trg_loans_before_insert` |
| At most `max_loans` (default 3) books at a time | `trg_loans_before_insert` |
| Unpaid fines ≥ ₹200 block new loans and renewals | `trg_loans_before_insert`, `sp_renew_loan` |
| One copy of a title per member | `trg_loans_before_insert` |
| ₹5 per late day, max ₹500 per loan | `fn_overdue_fine`, `trg_returns_after_insert` |
| Damaged ₹150 (copy → maintenance), lost ₹800 (copy → lost) | `trg_returns_after_insert` |
| Max 2 renewals; none when overdue | `sp_renew_loan` |
