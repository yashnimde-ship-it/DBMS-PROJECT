"""Unit tests for the data-cleaning step (no database needed)."""
from __future__ import annotations

import sys
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import clean_data as cd  # noqa: E402


@pytest.mark.parametrize("raw, expected", [
    ("978-0-1234-5678-9", "9780123456789"),
    (" 9780123456789 ", "9780123456789"),
    ("12345", None),
    ("", None),
    (None, None),
])
def test_normalize_isbn(raw, expected):
    assert cd.normalize_isbn(raw) == expected


@pytest.mark.parametrize("raw, expected", [
    ("+91 98765 43210", "9876543210"),
    ("987-654-3210", "9876543210"),
    ("12345", None),
    ("", None),
])
def test_normalize_phone(raw, expected):
    assert cd.normalize_phone(raw) == expected


@pytest.mark.parametrize("raw, expected", [
    ("  ASHA.K@Example.COM ", "asha.k@example.com"),
    ("not-an-email", None),
    ("", None),
])
def test_normalize_email(raw, expected):
    assert cd.normalize_email(raw) == expected


def test_normalize_year_and_name():
    assert cd.normalize_year("2020") == 2020
    assert cd.normalize_year("2099") is None
    assert cd.normalize_year("") is None
    assert cd.normalize_name("  aARAV   sharma ") == "Aarav Sharma"


def test_clean_authors_removes_duplicates_and_blanks():
    raw = pd.DataFrame({
        "first_name": ["Meera", "  MEERA ", "", "Kabir"],
        "last_name": ["Iyer", "iyer", "Ghost", "Bose"],
        "nationality": ["Indian", "Indian", "", ""],
        "birth_year": ["1980", "1980", "", "abc"],
    })
    df, log = cd.clean_authors(raw)
    assert list(df["first_name"]) == ["Kabir", "Meera"]
    assert df["author_id"].tolist() == [1, 2]
    assert df.loc[df.first_name == "Kabir", "nationality"].isna().all()
    assert dict(log.actions)["Dropped: duplicate author (same name after trimming/case fix)"] == 1


def test_clean_books_rules():
    authors = pd.DataFrame({"author_id": [1], "first_name": ["Meera"], "last_name": ["Iyer"]})
    raw = pd.DataFrame({
        "isbn": ["9780123456789", "978-0-1234-5678-9", "9790000000001", "123", "9781111111111"],
        "title": ["Good Book", " Good Book ", "", "Bad Isbn", "Lonely"],
        "author_name": ["Meera Iyer", "Meera Iyer", "Meera Iyer", "Meera Iyer", "Unknown Person"],
        "genre": ["", "Mystery", "Fiction", "Fiction", "Fiction"],
        "publisher": ["", "X", "X", "X", "X"],
        "publish_year": ["2099", "2001", "2001", "2001", "2001"],
    })
    df, _ = cd.clean_books(raw, authors)
    assert len(df) == 1                       # duplicate, no title, bad ISBN, unknown author removed
    row = df.iloc[0]
    assert row.isbn == "9780123456789"
    assert row.genre == "General"             # missing genre filled
    assert pd.isna(row.publisher)             # missing publisher -> NULL
    assert pd.isna(row.publish_year)          # impossible year -> NULL


def test_clean_members_rules():
    raw = pd.DataFrame({
        "first_name": ["Asha", "Asha", "Bad", "Ravi"],
        "last_name": ["Rao", " Rao", "Mail", "Das"],
        "email": ["asha@example.com", "ASHA@EXAMPLE.COM", "nope", "ravi@example.com"],
        "phone": ["+91 98765 43210", "", "", ""],
        "membership_date": ["2024-01-01", "2024-01-01", "2024-01-01", "2024-02-30"],
        "status": ["active", "active", "active", "active"],
    })
    df, _ = cd.clean_members(raw)
    assert df["email"].tolist() == ["asha@example.com"]   # dup, bad e-mail, bad date removed
    assert df.iloc[0].phone == "9876543210"


def test_generated_clean_files_have_no_duplicates():
    clean = ROOT / "data" / "clean"
    books = pd.read_csv(clean / "books.csv", dtype=str)
    members = pd.read_csv(clean / "members.csv", dtype=str)
    authors = pd.read_csv(clean / "authors.csv", dtype=str)
    assert books["isbn"].is_unique and books["isbn"].str.fullmatch(r"97[89]\d{10}").all()
    assert members["email"].is_unique
    assert not authors.duplicated(["first_name", "last_name"]).any()
    assert books["title"].notna().all() and books["genre"].notna().all()
