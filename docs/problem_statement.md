# Problem Statement — Smart Library Management System

## Background

A college library lends a few hundred physical books to students and staff. The
work is done on paper registers and a spreadsheet. As a result:

- staff cannot tell quickly whether a copy of a title is **on the shelf**;
- **overdue books** are noticed late, and fines are worked out by hand, so they are
  inconsistent and often missed;
- nobody knows which books are **most borrowed**, which makes buying decisions guesswork;
- the availability count goes wrong whenever someone forgets to update the register;
- members get **no reminders** before a due date, and no help finding their next book.

## Objective

Design and build a relational database in **MySQL 8.0** (with an optional Python
interface) that records books, authors, physical copies, members, loans, returns and
fines, and that **enforces the library's rules inside the database itself**:

1. List **available books** at any moment.
2. Track **overdue loans** and the fine accruing on each.
3. **Calculate fines automatically**: ₹5 per late day, capped at ₹500 per loan, plus
   damage (₹150) and lost-book (₹800) fees. All rates are configurable.
4. Report the **most-borrowed books**.
5. **Update availability automatically** whenever a copy is added, issued, returned,
   repaired, lost or removed.

### "Smart" features (own scope)

- **Due-date reminders**: loans due within N days (default 3) and overdue loans get a
  ready-to-send message built with MySQL date functions. Members see the alerts on login.
- **Loan-history recommendations**: titles are suggested from the genres and authors a
  member borrows, plus what readers with similar taste borrowed. Members with no
  history see popular titles instead.

## Scope

| In scope | Out of scope |
|---|---|
| 7 core tables + settings and audit tables, with keys and constraints | Online payments |
| CRUD for books, authors, copies, members | Actually sending e-mail or SMS (messages are generated and marked as sent) |
| 14 triggers, 4 functions, 10 stored procedures, 10 views | Reservations and holds queue |
| Roles: **admin**, **librarian**, **member** | Multi-branch libraries |
| Streamlit web interface | Barcode-scanner hardware |
| Synthetic sample data with a documented cleaning step | Real personal data |

## Users and what they can do

| Role | Can do |
|---|---|
| Member | Log in, see loans, due dates, reminders, fines and recommendations; search the catalogue; renew a loan |
| Librarian | Everything a member can, plus: issue and return books, settle fines, manage books, copies and members, view reports and reminders |
| Admin | Everything a librarian can, plus: change library rules, manage roles and staff accounts, view the audit log and database objects |

## Success criteria

- Every rule above is enforced by **triggers, procedures or constraints**, so a direct
  `INSERT` in Workbench is protected just as well as the app.
- The required reports are available as **views** and run in Workbench.
- An automated test suite (SQL and Python) passes against a fresh database.
