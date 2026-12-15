"""Generate the *raw* (deliberately messy) sample dataset.

Data source
-----------
Every record is synthetic and was produced by this script with a fixed random
seed, so the dataset is fully reproducible. No real people or real books are
used: author and member names are drawn from common first/last name lists,
book titles are built from word lists, ISBN-13 numbers are random but carry a
valid check digit, and all e-mails use the reserved ``example.com`` domain.

To exercise the cleaning step, the script injects realistic data-quality
problems on purpose: duplicate rows, inconsistent letter case and spacing,
hyphenated ISBNs, missing values and out-of-range years. ``clean_data.py``
fixes or removes them and writes a report.

Usage:  python scripts/generate_raw_data.py
Output: data/raw/authors_raw.csv, books_raw.csv, members_raw.csv
"""
from __future__ import annotations

import csv
import random
import re
from pathlib import Path

SEED = 2026
ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"

FIRST_NAMES = [
    "Aarav", "Ananya", "Vihaan", "Diya", "Arjun", "Ishita", "Kabir", "Meera",
    "Rohan", "Saanvi", "Aditya", "Priya", "Nikhil", "Kavya", "Siddharth",
    "Tanvi", "Rahul", "Neha", "Karan", "Pooja", "Omar", "Leila", "Daniel",
    "Sofia", "Lucas", "Emma", "Mateo", "Hana", "Kenji", "Amara", "Noah",
    "Zara", "Elena", "Ravi", "Fatima", "Yusuf", "Chloe", "Ethan", "Maya",
    "Liam", "Aisha", "Dev", "Riya", "Samir", "Nora",
]
LAST_NAMES = [
    "Sharma", "Patel", "Iyer", "Nair", "Reddy", "Gupta", "Mehta", "Desai",
    "Kulkarni", "Joshi", "Rao", "Menon", "Bose", "Chopra", "Singh", "Khan",
    "Fernandes", "Das", "Pillai", "Verma", "Mishra", "Thomas", "Garcia",
    "Mueller", "Tanaka", "Okafor", "Rossi", "Novak", "Silva", "Haddad",
    "Kim", "Larsen", "Dubois", "Mendes", "Ali", "Banerjee",
]
NATIONALITIES = [
    "Indian", "Indian", "Indian", "British", "American", "Canadian",
    "Nigerian", "Japanese", "Italian", "Brazilian", "German", "French",
]
GENRES = [
    "Fiction", "Mystery", "Science Fiction", "Fantasy", "Biography",
    "History", "Science", "Technology", "Self-Help", "Poetry", "Romance",
    "Children",
]
PUBLISHERS = [
    "Lotus Press", "Northwind Books", "Blue Pine Publishing", "Meridian House",
    "Silverleaf Media", "Harbor Lane Press", "Crescent Publications",
    "Orchid & Oak", "Summit Academic", "Riverstone Books",
]
TITLE_ADJ = [
    "Silent", "Hidden", "Last", "Golden", "Broken", "Midnight", "Lost",
    "Crimson", "Quiet", "Endless", "Forgotten", "Electric", "Wandering",
    "Secret", "Burning", "Distant", "Paper", "Glass", "Iron", "Monsoon",
]
TITLE_NOUN = [
    "River", "Garden", "Kingdom", "Signal", "Library", "Voyage", "Compass",
    "Lantern", "Algorithm", "Empire", "Orchard", "Horizon", "Archive",
    "Harbour", "Circuit", "Mountain", "Letters", "Monsoon", "Theorem", "City",
]
TITLE_PATTERNS = [
    "The {adj} {noun}", "{adj} {noun}", "A {adj} {noun}",
    "The {noun} of {noun2}", "Beyond the {adj} {noun}",
    "Notes from the {noun}", "The {adj} {noun}: A Novel",
]
GENRE_TITLE_PATTERNS = {
    "Biography": ["The Life of {first} {last}", "{first} {last}: A Memoir"],
    "History": ["A History of the {noun}", "The {adj} Century"],
    "Science": ["Understanding the {noun}", "The Physics of {noun}s"],
    "Technology": ["Practical {noun} Design", "Building the {adj} {noun}"],
    "Self-Help": ["The {adj} Habit", "Finding Your {noun}"],
    "Children": ["Pip and the {adj} {noun}", "The Little {noun}"],
}


def isbn13(rng: random.Random) -> str:
    """Random ISBN-13 with a correct check digit."""
    body = rng.choice(["978", "979"]) + "".join(str(rng.randint(0, 9)) for _ in range(9))
    total = sum(int(d) * (1 if i % 2 == 0 else 3) for i, d in enumerate(body))
    return body + str((10 - total % 10) % 10)


def make_title(rng: random.Random, genre: str) -> str:
    patterns = GENRE_TITLE_PATTERNS.get(genre, []) + TITLE_PATTERNS
    title = rng.choice(patterns).format(
        adj=rng.choice(TITLE_ADJ),
        noun=rng.choice(TITLE_NOUN),
        noun2=rng.choice(TITLE_NOUN),
        first=rng.choice(FIRST_NAMES),
        last=rng.choice(LAST_NAMES),
    )
    return re.sub(r"\bA ([AEIOU])", r"An \1", title)  # "A Electric" -> "An Electric"


def write_csv(path: Path, header: list[str], rows: list[list]) -> None:
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(header)
        writer.writerows(rows)


def generate_authors(rng: random.Random) -> list[list]:
    seen: set[tuple[str, str]] = set()
    rows: list[list] = []
    while len(rows) < 40:
        first, last = rng.choice(FIRST_NAMES), rng.choice(LAST_NAMES)
        if (first, last) in seen:
            continue
        seen.add((first, last))
        rows.append([first, last, rng.choice(NATIONALITIES), rng.randint(1940, 1995)])

    # --- injected problems -------------------------------------------------
    for i in rng.sample(range(40), 3):          # missing nationality
        rows[i][2] = ""
    for i in rng.sample(range(40), 2):          # missing birth year
        rows[i][3] = ""
    for i in rng.sample(range(40), 4):          # duplicates with case/space noise
        first, last, nat, year = rows[i]
        rows.append([f"  {first.upper()} ", last.lower(), nat, year])
    rows.append(["", "Unknown", "", ""])        # unusable: no first name
    rng.shuffle(rows)
    return rows


def generate_books(rng: random.Random, authors: list[list]) -> list[list]:
    clean_authors = [a for a in authors if a[0].strip() and a[0].strip() == a[0].strip().title()]
    used_isbn: set[str] = set()
    used_titles: set[str] = set()
    rows: list[list] = []
    while len(rows) < 120:
        genre = rng.choice(GENRES)
        title = make_title(rng, genre)
        if title in used_titles:
            continue
        isbn = isbn13(rng)
        if isbn in used_isbn:
            continue
        used_titles.add(title)
        used_isbn.add(isbn)
        first, last = rng.choice(clean_authors)[:2]
        rows.append([
            isbn, title, f"{first} {last}", genre, rng.choice(PUBLISHERS),
            rng.randint(1985, 2025),
        ])

    # --- injected problems -------------------------------------------------
    for i in rng.sample(range(120), 5):         # missing genre
        rows[i][3] = ""
    for i in rng.sample(range(120), 4):         # missing publisher
        rows[i][4] = ""
    for i in rng.sample(range(120), 3):         # impossible publish years
        rows[i][5] = rng.choice([0, 2099, 1203])
    for i in rng.sample(range(120), 6):         # duplicates: hyphenated ISBN, spacing
        isbn, title, author, genre, pub, year = rows[i]
        hyphenated = f"{isbn[:3]}-{isbn[3]}-{isbn[4:8]}-{isbn[8:12]}-{isbn[12]}"
        rows.append([hyphenated, f" {title}  ", author, genre, pub, year])
    rows.append([isbn13(rng), "", "Nobody Known", "Fiction", "", 2001])  # no title
    rows.append(["12345", "Draft Manuscript", "Nobody Known", "", "", ""])  # bad ISBN
    rng.shuffle(rows)
    return rows


def generate_members(rng: random.Random) -> list[list]:
    seen: set[str] = set()
    rows: list[list] = []
    while len(rows) < 80:
        first, last = rng.choice(FIRST_NAMES), rng.choice(LAST_NAMES)
        email = f"{first}.{last}@example.com".lower()
        if email in seen:
            continue
        seen.add(email)
        phone = "9" + "".join(str(rng.randint(0, 9)) for _ in range(9))
        year = rng.choice([2023, 2024, 2025])
        joined = f"{year}-{rng.randint(1, 12):02d}-{rng.randint(1, 28):02d}"
        status = "suspended" if rng.random() < 0.04 else "active"
        rows.append([first, last, email, phone, joined, status])

    # --- injected problems -------------------------------------------------
    for i in rng.sample(range(80), 6):          # missing phone
        rows[i][3] = ""
    for i in rng.sample(range(80), 8):          # phone formatting noise
        if rows[i][3]:
            p = rows[i][3]
            rows[i][3] = rng.choice([f"+91 {p[:5]} {p[5:]}", f"{p[:3]}-{p[3:6]}-{p[6:]}"])
    for i in rng.sample(range(80), 5):          # duplicate members, e-mail in caps
        first, last, email, phone, joined, status = rows[i]
        rows.append([first, f" {last}", email.upper(), phone, joined, status])
    rows.append(["Ghost", "User", "not-an-email", "", "2024-02-30", "active"])
    rows.append(["Blank", "Email", "", "9876543210", "2024-05-05", "active"])
    rng.shuffle(rows)
    return rows


def main() -> None:
    rng = random.Random(SEED)
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    authors = generate_authors(rng)
    books = generate_books(rng, authors)
    members = generate_members(rng)
    write_csv(RAW_DIR / "authors_raw.csv",
              ["first_name", "last_name", "nationality", "birth_year"], authors)
    write_csv(RAW_DIR / "books_raw.csv",
              ["isbn", "title", "author_name", "genre", "publisher", "publish_year"], books)
    write_csv(RAW_DIR / "members_raw.csv",
              ["first_name", "last_name", "email", "phone", "membership_date", "status"], members)
    print(f"raw authors={len(authors)} books={len(books)} members={len(members)} -> {RAW_DIR}")


if __name__ == "__main__":
    main()
