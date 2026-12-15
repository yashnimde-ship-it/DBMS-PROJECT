"""Clean the raw CSVs: remove duplicates, fix formats, handle missing values.

Usage:  python scripts/clean_data.py
Input:  data/raw/*.csv           (from generate_raw_data.py)
Output: data/clean/authors.csv, books.csv, members.csv
        docs/data_cleaning_report.md

Cleaning rules (each one is counted in the report):

Authors
  * trim spaces and convert names to Title Case
  * drop rows with a missing first or last name (required columns)
  * drop duplicates on (first_name, last_name) after normalising
  * missing nationality -> NULL (optional column), blank birth year -> NULL

Books
  * strip hyphens/spaces from ISBN; drop rows whose ISBN is not 13 digits
  * trim titles; drop rows with an empty title
  * drop duplicate ISBNs (keep first occurrence)
  * missing genre -> 'General' (the column is NOT NULL in the schema)
  * missing publisher -> NULL
  * publish_year outside 1450..2025 -> NULL
  * author_name mapped to author_id; rows with an unknown author are dropped

Members
  * trim names, lower-case e-mails; drop rows with an invalid/missing e-mail
  * drop duplicate e-mails (keep first occurrence)
  * phone: keep the last 10 digits; missing or malformed -> NULL
  * invalid membership dates -> dropped row
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
CLEAN_DIR = ROOT / "data" / "clean"
REPORT_PATH = ROOT / "docs" / "data_cleaning_report.md"

EMAIL_RE = re.compile(r"^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$")
MAX_YEAR = 2025


@dataclass
class CleaningLog:
    table: str
    rows_in: int = 0
    rows_out: int = 0
    actions: list[tuple[str, int]] = field(default_factory=list)

    def add(self, action: str, count: int) -> None:
        self.actions.append((action, int(count)))


# --------------------------------------------------------------------------
# small, pure helpers (unit tested in tests/test_data_cleaning.py)
# --------------------------------------------------------------------------
def normalize_text(value) -> str | None:
    """Trim and collapse inner whitespace; empty -> None."""
    if value is None or (isinstance(value, float) and pd.isna(value)):
        return None
    text = re.sub(r"\s+", " ", str(value)).strip()
    return text or None


def normalize_name(value) -> str | None:
    text = normalize_text(value)
    return text.title() if text else None


def normalize_isbn(value) -> str | None:
    """Remove separators; return the ISBN only if it is exactly 13 digits."""
    text = normalize_text(value)
    if not text:
        return None
    digits = re.sub(r"[\s-]", "", text)
    return digits if re.fullmatch(r"\d{13}", digits) else None


def normalize_email(value) -> str | None:
    text = normalize_text(value)
    if not text:
        return None
    text = text.lower()
    return text if EMAIL_RE.match(text) else None


def normalize_phone(value) -> str | None:
    """Keep the last 10 digits (drops +91 country code); else None."""
    text = normalize_text(value)
    if not text:
        return None
    digits = re.sub(r"\D", "", text)
    if len(digits) == 12 and digits.startswith("91"):
        digits = digits[2:]
    return digits if len(digits) == 10 else None


def normalize_year(value, low: int = 1450, high: int = MAX_YEAR) -> int | None:
    try:
        year = int(float(value))
    except (TypeError, ValueError):
        return None
    return year if low <= year <= high else None


def valid_date(value) -> str | None:
    text = normalize_text(value)
    if not text:
        return None
    try:
        return date.fromisoformat(text).isoformat()
    except ValueError:
        return None


# --------------------------------------------------------------------------
# table cleaners
# --------------------------------------------------------------------------
def clean_authors(raw: pd.DataFrame) -> tuple[pd.DataFrame, CleaningLog]:
    log = CleaningLog("authors", rows_in=len(raw))
    df = raw.copy()
    df["first_name"] = df["first_name"].map(normalize_name)
    df["last_name"] = df["last_name"].map(normalize_name)
    df["nationality"] = df["nationality"].map(normalize_text)
    df["birth_year"] = df["birth_year"].map(lambda v: normalize_year(v, 1000, MAX_YEAR))

    missing = df["first_name"].isna() | df["last_name"].isna()
    log.add("Dropped: missing first or last name", missing.sum())
    df = df[~missing]

    dupes = df.duplicated(subset=["first_name", "last_name"], keep="first")
    log.add("Dropped: duplicate author (same name after trimming/case fix)", dupes.sum())
    df = df[~dupes]

    log.add("Missing nationality kept as NULL", df["nationality"].isna().sum())
    log.add("Missing birth year kept as NULL", df["birth_year"].isna().sum())

    df = df.sort_values(["last_name", "first_name"]).reset_index(drop=True)
    df.insert(0, "author_id", range(1, len(df) + 1))
    df["birth_year"] = df["birth_year"].astype("Int64")
    log.rows_out = len(df)
    return df, log


def clean_books(raw: pd.DataFrame, authors: pd.DataFrame) -> tuple[pd.DataFrame, CleaningLog]:
    log = CleaningLog("books", rows_in=len(raw))
    df = raw.copy()
    hyphenated = df["isbn"].astype(str).str.contains("-", na=False).sum()
    df["isbn"] = df["isbn"].map(normalize_isbn)
    log.add("Fixed: ISBN written with hyphens/spaces", hyphenated)

    bad_isbn = df["isbn"].isna()
    log.add("Dropped: ISBN missing or not 13 digits", bad_isbn.sum())
    df = df[~bad_isbn]

    df["title"] = df["title"].map(normalize_text)
    no_title = df["title"].isna()
    log.add("Dropped: missing title", no_title.sum())
    df = df[~no_title]

    dupes = df.duplicated(subset=["isbn"], keep="first")
    log.add("Dropped: duplicate ISBN", dupes.sum())
    df = df[~dupes]

    df["genre"] = df["genre"].map(normalize_text)
    log.add("Filled: missing genre -> 'General'", df["genre"].isna().sum())
    df["genre"] = df["genre"].fillna("General")

    df["publisher"] = df["publisher"].map(normalize_text)
    log.add("Missing publisher kept as NULL", df["publisher"].isna().sum())

    years = df["publish_year"].map(normalize_year)
    bad_years = years.isna() & df["publish_year"].notna() & (df["publish_year"].astype(str) != "")
    log.add(f"Fixed: publish year outside 1450-{MAX_YEAR} -> NULL", bad_years.sum())
    df["publish_year"] = years.astype("Int64")

    name_to_id = {f"{r.first_name} {r.last_name}": r.author_id for r in authors.itertuples()}
    df["author_name"] = df["author_name"].map(normalize_name)
    df["author_id"] = df["author_name"].map(name_to_id)
    unknown = df["author_id"].isna()
    log.add("Dropped: author not found in authors table", unknown.sum())
    df = df[~unknown]

    df = df.reset_index(drop=True)
    df.insert(0, "book_id", range(1, len(df) + 1))
    df["author_id"] = df["author_id"].astype(int)
    df = df[["book_id", "isbn", "title", "author_id", "genre", "publisher", "publish_year"]]
    log.rows_out = len(df)
    return df, log


def clean_members(raw: pd.DataFrame) -> tuple[pd.DataFrame, CleaningLog]:
    log = CleaningLog("members", rows_in=len(raw))
    df = raw.copy()
    df["first_name"] = df["first_name"].map(normalize_name)
    df["last_name"] = df["last_name"].map(normalize_name)

    raw_email = df["email"].map(normalize_text)
    df["email"] = df["email"].map(normalize_email)
    bad_email = df["email"].isna()
    log.add("Dropped: e-mail missing or invalid", bad_email.sum())
    df, raw_email = df[~bad_email], raw_email[~bad_email]
    log.add("Fixed: e-mail converted to lower case", (raw_email != df["email"]).sum())

    df["membership_date"] = df["membership_date"].map(valid_date)
    bad_date = df["membership_date"].isna()
    log.add("Dropped: invalid membership date", bad_date.sum())
    df = df[~bad_date]

    dupes = df.duplicated(subset=["email"], keep="first")
    log.add("Dropped: duplicate member (same e-mail)", dupes.sum())
    df = df[~dupes]

    raw_phone = df["phone"].map(normalize_text)
    df["phone"] = df["phone"].map(normalize_phone)
    reformatted = (raw_phone.notna() & df["phone"].notna() & (raw_phone != df["phone"])).sum()
    log.add("Fixed: phone number reformatted to 10 digits", reformatted)
    log.add("Missing phone kept as NULL", df["phone"].isna().sum())

    df["status"] = df["status"].map(normalize_text).str.lower().fillna("active")
    df = df.reset_index(drop=True)
    log.rows_out = len(df)
    return df[["first_name", "last_name", "email", "phone", "membership_date", "status"]], log


def write_report(logs: list[CleaningLog]) -> None:
    lines = [
        "# Data Cleaning Report",
        "",
        "_Generated automatically by `scripts/clean_data.py`. Do not edit by hand._",
        "",
        "**Source:** synthetic records produced by `scripts/generate_raw_data.py` "
        "(fixed random seed `2026`, fully reproducible). The raw files deliberately "
        "contain duplicates, formatting noise and missing values so that this "
        "cleaning step has real work to do.",
        "",
        "| Table | Raw rows | Clean rows | Removed |",
        "|---|---:|---:|---:|",
    ]
    for log in logs:
        lines.append(f"| {log.table} | {log.rows_in} | {log.rows_out} | {log.rows_in - log.rows_out} |")
    for log in logs:
        lines += ["", f"## {log.table.title()}", "", "| Rule | Rows affected |", "|---|---:|"]
        lines += [f"| {action} | {count} |" for action, count in log.actions]
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    CLEAN_DIR.mkdir(parents=True, exist_ok=True)
    read = lambda name: pd.read_csv(RAW_DIR / name, dtype=str, keep_default_na=False)  # noqa: E731
    authors, a_log = clean_authors(read("authors_raw.csv"))
    books, b_log = clean_books(read("books_raw.csv"), authors)
    members, m_log = clean_members(read("members_raw.csv"))
    authors.to_csv(CLEAN_DIR / "authors.csv", index=False)
    books.to_csv(CLEAN_DIR / "books.csv", index=False)
    members.to_csv(CLEAN_DIR / "members.csv", index=False)
    write_report([a_log, b_log, m_log])
    for log in (a_log, b_log, m_log):
        print(f"{log.table:8s} {log.rows_in:4d} -> {log.rows_out:4d}")


if __name__ == "__main__":
    main()
