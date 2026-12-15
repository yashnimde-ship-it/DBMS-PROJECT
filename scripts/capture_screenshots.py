"""Visit every page as every role, fail on any Streamlit exception, and
save screenshots to docs/screenshots/ (used by the README).

Start the app first:   streamlit run app/streamlit_app.py
Then:                  python scripts/capture_screenshots.py [--scale 2] [--check-only]
"""
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

from playwright.sync_api import Page, sync_playwright

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "screenshots"
URL = "http://localhost:8501"

ROLES = {
    "member": ("demo.member@example.com", "member123",
               ["Home", "Catalogue", "History & fines"]),
    "librarian": ("librarian@library.example.com", "librarian123",
                  ["Dashboard", "Issue & return", "Overdue & reminders", "Fines",
                   "Catalogue", "Manage books", "Members", "Reports"]),
    "admin": ("admin@library.example.com", "admin123",
              ["Library rules", "Users & roles", "Database & audit"]),
}


def wait_idle(page: Page) -> None:
    page.wait_for_timeout(600)
    page.wait_for_function(
        "() => !document.querySelector('[data-testid=\"stStatusWidget\"]')", timeout=20000)
    page.wait_for_timeout(900)


def login(page: Page, email: str, password: str) -> None:
    page.goto(URL)
    page.get_by_label("E-mail").wait_for(timeout=20000)
    page.get_by_label("E-mail").fill(email)
    page.get_by_role("textbox", name="Password").fill(password)
    page.get_by_role("button", name="Log in").click()
    wait_idle(page)


def slug(text: str) -> str:
    return "".join(c if c.isalnum() else "_" for c in text.lower()).strip("_")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scale", type=float, default=2)
    parser.add_argument("--check-only", action="store_true")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    problems = []
    with sync_playwright() as p:
        exe = os.getenv("CHROMIUM_PATH")  # optional: use an already-installed Chromium
        browser = p.chromium.launch(executable_path=exe) if exe else p.chromium.launch()
        for role, (email, password, pages) in ROLES.items():
            ctx = browser.new_context(viewport={"width": 1440, "height": 900}, device_scale_factor=args.scale)
            page = ctx.new_page()
            if role == "member":
                page.goto(URL)
                page.get_by_label("E-mail").wait_for(timeout=20000)
                wait_idle(page)
                if not args.check_only:
                    page.screenshot(path=OUT / "00_login.png")
            login(page, email, password)
            for i, name in enumerate(pages, start=1):
                page.get_by_role("link", name=name, exact=True).first.click()
                wait_idle(page)
                errors = page.locator('[data-testid="stException"]').all_inner_texts()
                if errors:
                    problems.append((role, name, errors[0][:500]))
                if not args.check_only:
                    page.screenshot(path=OUT / f"{role}_{i:02d}_{slug(name)}.png", full_page=True)
                print(f"  {role:9s} {name:22s} {'ERROR' if errors else 'ok'}")
            ctx.close()
        browser.close()
    for role, name, err in problems:
        print(f"\n[{role} / {name}]\n{err}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
