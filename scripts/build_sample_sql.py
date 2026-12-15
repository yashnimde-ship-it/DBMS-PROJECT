"""Build sql/05_sample_data.sql from the cleaned CSVs.

* Adds staff/demo accounts, generates physical copies for every book.
* Simulates ~150 days of library activity (loans, returns, late returns,
  damaged/lost copies, fine payments, repairs) obeying the same rules as
  the database triggers, so every statement succeeds when replayed.
* All transaction dates are written relative to CURDATE()
  (e.g. ``CURDATE() - INTERVAL 37 DAY``), so the overdue / due-soon
  reports always look realistic no matter when the script is loaded.
* Loans are inserted WITHOUT due_date, returns WITHOUT fines: the
  triggers compute due dates, update availability and raise fines.

Usage:  python scripts/build_sample_sql.py
Output: sql/05_sample_data.sql, data/clean/book_copies.csv,
        data/clean/accounts.csv, data/clean/loan_history.csv
"""
from __future__ import annotations

import csv
import hashlib
import random
from collections import defaultdict
from pathlib import Path

import pandas as pd

SEED = 7
ROOT = Path(__file__).resolve().parents[1]
CLEAN_DIR = ROOT / "data" / "clean"
OUT_SQL = ROOT / "sql" / "05_sample_data.sql"

SIM_DAYS = 150
LOAN_DAYS = 14
FINE_PER_DAY, MAX_FINE = 5, 500
DAMAGE_FEE, LOST_FEE = 150, 800
BLOCK_THRESHOLD = 200
MAX_LOANS = 3

STAFF = [
    # first, last, email, phone, role, password
    ("Anita", "Deshmukh", "admin@library.example.com", "9000000001", "admin", "admin123"),
    ("Rakesh", "Iyer", "librarian@library.example.com", "9000000002", "librarian", "librarian123"),
    ("Sunita", "Kale", "librarian2@library.example.com", "9000000003", "librarian", "librarian123"),
    ("Asha", "Kulkarni", "demo.member@example.com", "9000000004", "member", "member123"),
]
MEMBER_PASSWORD = "member123"
DEMO_MEMBER_ID = 4


def sql_str(value) -> str:
    if value is None or (isinstance(value, float) and pd.isna(value)) or value is pd.NA:
        return "NULL"
    if isinstance(value, (int,)):
        return str(value)
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def rel(days_ago: int) -> str:
    return "CURDATE()" if days_ago == 0 else f"CURDATE() - INTERVAL {days_ago} DAY"


def hash_password(rng: random.Random, password: str) -> tuple[str, str]:
    salt = "".join(rng.choice("0123456789abcdef") for _ in range(16))
    return salt, hashlib.sha256((salt + password).encode()).hexdigest()


def main() -> None:
    rng = random.Random(SEED)
    authors = pd.read_csv(CLEAN_DIR / "authors.csv", dtype={"birth_year": "Int64"})
    books = pd.read_csv(CLEAN_DIR / "books.csv", dtype={"publish_year": "Int64"})
    members_csv = pd.read_csv(CLEAN_DIR / "members.csv", dtype={"phone": str})

    # ------------------------------------------------------------ members
    members = []  # dicts with member_id
    for i, (first, last, email, phone, role, pwd) in enumerate(STAFF, start=1):
        salt, digest = hash_password(rng, pwd)
        members.append(dict(member_id=i, first_name=first, last_name=last, email=email,
                            phone=phone, role=role, status="active",
                            membership_date="2023-01-02", salt=salt, hash=digest))
    for row in members_csv.itertuples():
        salt, digest = hash_password(rng, MEMBER_PASSWORD)
        members.append(dict(member_id=len(members) + 1, first_name=row.first_name,
                            last_name=row.last_name, email=row.email,
                            phone=None if pd.isna(row.phone) else row.phone,
                            role="member", status=row.status,
                            membership_date=row.membership_date, salt=salt, hash=digest))

    # ------------------------------------------------------------- copies
    copies = []
    for book in books.itertuples():
        n = rng.choices([1, 2, 3, 4], weights=[25, 40, 25, 10])[0]
        rack = book.genre[:3].upper()
        for k in range(1, n + 1):
            year = rng.choice([2023, 2024])
            copies.append(dict(copy_id=len(copies) + 1, book_id=book.book_id,
                               barcode=f"LIB-{book.book_id:04d}-{k:02d}",
                               condition=rng.choice(["new", "new", "good"]),
                               status="available",
                               shelf=f"{rack}-{rng.randint(1, 12):02d}",
                               acquired=f"{year}-{rng.randint(1, 12):02d}-{rng.randint(1, 28):02d}"))
    for c in rng.sample(copies, 2):
        c["status"] = "maintenance"
    for c in copies:  # snapshot of the state that is INSERTed
        c["condition0"], c["status0"] = c["condition"], c["status"]
    initial_copies = copies

    copies_by_book = defaultdict(list)
    for c in copies:
        copies_by_book[c["book_id"]].append(c)

    # ------------------------------------------------- reader preferences
    genres = sorted(books["genre"].unique())
    book_ids = list(books["book_id"])
    ranks = book_ids[:]
    rng.shuffle(ranks)
    popularity = {b: 1 / ((i + 1) ** 0.8) for i, b in enumerate(ranks)}
    genre_of = dict(zip(books["book_id"], books["genre"]))

    borrowers = [m for m in members if m["role"] == "member"]
    favourite = {m["member_id"]: rng.sample(genres, rng.choice([1, 2])) for m in borrowers}
    favourite[DEMO_MEMBER_ID] = ["Mystery", "Science Fiction"]
    activity = {m["member_id"]: rng.lognormvariate(0, 0.8) for m in borrowers}
    activity[DEMO_MEMBER_ID] = 2.5
    for m in rng.sample(borrowers[4:], 8):  # a few members never borrow
        activity[m["member_id"]] = 0.0

    # ---------------------------------------------------------- simulate
    events: list[str] = []
    history: list[dict] = []
    active = defaultdict(set)          # member -> {loan_id}
    holding = defaultdict(set)         # member -> {book_id}
    unpaid = defaultdict(float)        # member -> amount
    loans: dict[int, dict] = {}
    returns_on = defaultdict(list)     # days_ago -> [loan_id]
    payments_on = defaultdict(list)    # days_ago -> [(loan_id, member, amount)]
    repairs_on = defaultdict(list)     # days_ago -> [copy]
    librarians = [2, 3]
    next_loan_id = 1

    def eligible(m, day=None):
        mid = m["member_id"]
        if mid == DEMO_MEMBER_ID and day is not None and day <= 30:
            return False  # demo account: only the scripted loans below in the last 30 days
        return (m["status"] == "active" and activity[mid] > 0 and len(active[mid]) < MAX_LOANS
                and unpaid[mid] < BLOCK_THRESHOLD)

    def pick_book(mid):
        candidates = [b for b in book_ids
                      if b not in holding[mid]
                      and any(c["status"] == "available" for c in copies_by_book[b])]
        if not candidates:
            return None
        fav = [b for b in candidates if genre_of[b] in favourite[mid]]
        pool = fav if fav and rng.random() < 0.7 else candidates
        return rng.choices(pool, weights=[popularity[b] for b in pool])[0]

    def lend(mid, day, keep, outcome):
        nonlocal next_loan_id
        book = pick_book(mid)
        if book is None:
            return
        copy = next(c for c in sorted(copies_by_book[book],
                                      key=lambda c: (["new", "good", "fair", "damaged"].index(c["condition"]), c["copy_id"]))
                    if c["status"] == "available")
        loan_id = next_loan_id
        next_loan_id += 1
        copy["status"] = "on_loan"
        active[mid].add(loan_id)
        holding[mid].add(book)
        loans[loan_id] = dict(member=mid, copy=copy, book=book, loan_ago=day, outcome=outcome)
        events.append(
            f"INSERT INTO loans (loan_id, copy_id, member_id, loan_date, issued_by) "
            f"VALUES ({loan_id}, {copy['copy_id']}, {mid}, {rel(day)}, {rng.choice(librarians)});")
        ret_ago = day - keep
        history.append(dict(loan_id=loan_id, member_id=mid, copy_id=copy["copy_id"], book_id=book,
                            loan_days_ago=day, return_days_ago=ret_ago if ret_ago >= 0 else "",
                            outcome=outcome if ret_ago >= 0 else "still on loan"))
        if ret_ago >= 0:
            returns_on[ret_ago].append(loan_id)

    for day in range(SIM_DAYS, -1, -1):
        # 1) returns
        for loan_id in returns_on.pop(day, []):
            loan = loans[loan_id]
            mid, copy = loan["member"], loan["copy"]
            condition = {"damaged": "damaged", "lost": "lost"}.get(loan["outcome"], rng.choice(["good"] * 5 + ["fair"]))
            events.append(
                f"INSERT INTO returns (loan_id, return_date, condition_on_return, received_by) "
                f"VALUES ({loan_id}, {rel(day)}, '{condition}', {rng.choice(librarians)});")
            active[mid].discard(loan_id)
            holding[mid].discard(loan["book"])
            copy["status"] = {"damaged": "maintenance", "lost": "lost"}.get(condition, "available")
            if condition in ("good", "fair", "damaged"):
                copy["condition"] = condition
            late_days = (loan["loan_ago"] - LOAN_DAYS) - day
            owed = 0.0
            if late_days > 0:
                owed += min(late_days * FINE_PER_DAY, MAX_FINE)
            owed += DAMAGE_FEE if condition == "damaged" else LOST_FEE if condition == "lost" else 0
            if owed:
                unpaid[mid] += owed
                if rng.random() < 0.75:
                    pay_day = day - rng.randint(0, 20)
                    if pay_day >= 0:
                        payments_on[pay_day].append((loan_id, mid, owed))
            if condition == "damaged":
                fix_day = day - rng.randint(4, 10)
                if fix_day >= 0:
                    repairs_on[fix_day].append(copy)
        # 2) fine payments
        for loan_id, mid, owed in payments_on.pop(day, []):
            events.append(
                f"UPDATE fines SET status = 'paid', paid_date = {rel(day)} "
                f"WHERE loan_id = {loan_id} AND status = 'unpaid';")
            unpaid[mid] -= owed
        # 3) repaired copies go back on the shelf
        for copy in repairs_on.pop(day, []):
            if copy["status"] == "maintenance":
                events.append(f"UPDATE book_copies SET status = 'available', copy_condition = 'fair' "
                              f"WHERE copy_id = {copy['copy_id']};")
                copy["status"] = "available"
                copy["condition"] = "fair"
        # 4) new loans
        if day in (25, 12):  # guarantee the demo account has one overdue + one due-soon loan
            demo = next(m for m in borrowers if m["member_id"] == DEMO_MEMBER_ID)
            if eligible(demo):
                lend(DEMO_MEMBER_ID, day, 999, "normal")
        for _ in range(rng.randint(3, 7)):
            pool = [m for m in borrowers if eligible(m, day)]
            if not pool:
                break
            m = rng.choices(pool, weights=[activity[x["member_id"]] for x in pool])[0]
            r = rng.random()
            if r < 0.70:
                keep, outcome = rng.randint(3, 14), "on time"
            elif r < 0.90:
                keep, outcome = rng.randint(15, 30), "late"
            elif r < 0.955:
                keep, outcome = rng.randint(31, 60), "very late"
            elif r < 0.985:
                keep, outcome = rng.randint(5, 14), "damaged"
            else:
                keep, outcome = rng.randint(15, 40), "lost"
            lend(m["member_id"], day, keep, outcome)

    # ------------------------------------------------------------ write SQL
    out: list[str] = [
        "-- =====================================================================",
        "-- 05_sample_data.sql  -  GENERATED by scripts/build_sample_sql.py",
        "-- Source: synthetic data (see docs/data_source.md). Do not edit by hand.",
        "--",
        "-- Transaction dates are relative to CURDATE() so overdue / due-soon",
        "-- reports stay realistic whenever this file is loaded. Loans are inserted",
        "-- without due_date and returns without fines: the triggers fill those in.",
        "-- =====================================================================",
        "",
        "START TRANSACTION;",
        "",
        "-- ---------------------------------------------------------- authors",
        "INSERT INTO authors (author_id, first_name, last_name, nationality, birth_year) VALUES",
    ]
    out.append(",\n".join(
        f"    ({a.author_id}, {sql_str(a.first_name)}, {sql_str(a.last_name)}, "
        f"{sql_str(None if pd.isna(a.nationality) else a.nationality)}, "
        f"{'NULL' if pd.isna(a.birth_year) else int(a.birth_year)})"
        for a in authors.itertuples()) + ";")
    out += ["", "-- ------------------------------------------------------------ books",
            "INSERT INTO books (book_id, isbn, title, author_id, genre, publisher, publish_year, added_on) VALUES"]
    out.append(",\n".join(
        f"    ({b.book_id}, '{b.isbn}', {sql_str(b.title)}, {b.author_id}, {sql_str(b.genre)}, "
        f"{sql_str(None if pd.isna(b.publisher) else b.publisher)}, "
        f"{'NULL' if pd.isna(b.publish_year) else int(b.publish_year)}, '2023-01-01')"
        for b in books.itertuples()) + ";")
    out += ["", "-- ------------- book_copies (triggers set books.total/available_copies)",
            "INSERT INTO book_copies (copy_id, book_id, barcode, copy_condition, status, shelf_location, acquired_date) VALUES"]
    out.append(",\n".join(
        f"    ({c['copy_id']}, {c['book_id']}, '{c['barcode']}', '{c['condition0']}', "
        f"'{c['status0']}', '{c['shelf']}', '{c['acquired']}')"
        for c in initial_copies) + ";")
    out += ["", "-- ---------------------------------------------------------- members",
            "-- staff: admin123 / librarian123; every member (incl. demo): member123",
            "INSERT INTO members (member_id, first_name, last_name, email, phone, role, status, "
            "membership_date, password_salt, password_hash) VALUES"]
    out.append(",\n".join(
        f"    ({m['member_id']}, {sql_str(m['first_name'])}, {sql_str(m['last_name'])}, "
        f"{sql_str(m['email'])}, {sql_str(m['phone'])}, '{m['role']}', '{m['status']}', "
        f"'{m['membership_date']}', '{m['salt']}', '{m['hash']}')"
        for m in members) + ";")
    out += ["", f"-- ------------------- {SIM_DAYS} days of simulated activity ({len(events)} statements)"]
    out += events
    out += ["", "COMMIT;", ""]
    OUT_SQL.write_text("\n".join(out), encoding="utf-8")

    # ------------------------------------------------------------ CSV copies
    with (CLEAN_DIR / "book_copies.csv").open("w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["copy_id", "book_id", "barcode", "copy_condition", "status", "shelf_location", "acquired_date"])
        for c in initial_copies:
            w.writerow([c["copy_id"], c["book_id"], c["barcode"], c["condition0"], c["status0"], c["shelf"], c["acquired"]])
    with (CLEAN_DIR / "accounts.csv").open("w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["member_id", "first_name", "last_name", "email", "phone", "role", "status", "membership_date"])
        for m in members:
            w.writerow([m[k] for k in ("member_id", "first_name", "last_name", "email", "phone", "role", "status", "membership_date")])
    with (CLEAN_DIR / "loan_history.csv").open("w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(history[0].keys()))
        w.writeheader()
        w.writerows(history)

    n_ret = sum(e.startswith("INSERT INTO returns") for e in events)
    print(f"members={len(members)} copies={len(copies)} loans={next_loan_id - 1} "
          f"returns={n_ret} still_active={next_loan_id - 1 - n_ret} -> {OUT_SQL}")


if __name__ == "__main__":
    main()
