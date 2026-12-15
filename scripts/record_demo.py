"""Record a short click-through demo of the app (video + GIF).

It CHANGES data (issues/returns books), so point the app at a throw-away
copy of the database:

    python scripts/setup_database.py --database library_demo
    LMS_DB_NAME=library_demo streamlit run app/streamlit_app.py --server.port 8502
    python scripts/record_demo.py --url http://localhost:8502 --database library_demo

Output: docs/demo/demo.gif and docs/demo/demo.mp4 (mp4 needs `pip install imageio-ffmpeg`)
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

import mysql.connector
from PIL import Image
from playwright.sync_api import Page, sync_playwright

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from sql_runner import db_config  # noqa: E402

OUT = ROOT / "docs" / "demo"
FRAMES: list[tuple[Path, int]] = []   # (png, milliseconds)


def caption(page: Page, text: str) -> None:
    page.evaluate("""(text) => {
        let el = document.getElementById('demo-caption');
        if (!el) {
            el = document.createElement('div');
            el.id = 'demo-caption';
            el.style.cssText = 'position:fixed;left:50%;bottom:24px;transform:translateX(-50%);z-index:99999;' +
              'background:rgba(25,25,25,.88);color:#fff;font:600 18px/1.4 system-ui,sans-serif;' +
              'padding:12px 22px;border-radius:10px;max-width:80%;text-align:center;box-shadow:0 4px 18px rgba(0,0,0,.25)';
            document.body.appendChild(el);
        }
        el.textContent = text;
    }""", text)


def settle(page: Page, ms: int = 900) -> None:
    page.wait_for_timeout(400)
    page.wait_for_function("() => !document.querySelector('[data-testid=\"stStatusWidget\"]')", timeout=20000)
    page.wait_for_timeout(ms)


def snap(page: Page, hold_ms: int = 2200) -> None:
    path = OUT / "frames" / f"{len(FRAMES):03d}.png"
    page.screenshot(path=path)
    FRAMES.append((path, hold_ms))


def choose(page: Page, label: str, text: str) -> None:
    """Type into a Streamlit selectbox (found by its label) and pick the first match."""
    box = page.get_by_role("combobox", name=label)
    box.click()
    box.fill("")
    box.type(text, delay=35)
    page.get_by_role("option").first.wait_for(timeout=10000)
    page.wait_for_timeout(400)
    page.get_by_role("option").first.click()
    settle(page, 500)


def login(page: Page, url: str, email: str, password: str) -> None:
    page.goto(url)
    page.get_by_label("E-mail").wait_for(timeout=20000)
    settle(page, 300)
    page.get_by_label("E-mail").type(email, delay=25)
    page.get_by_role("textbox", name="Password").type(password, delay=25)


def pick_people(database: str) -> dict:
    conn = mysql.connector.connect(**db_config(database))
    cur = conn.cursor(dictionary=True)
    q = lambda sql: (cur.execute(sql), cur.fetchone())[1]  # noqa: E731
    people = {
        "ok": q("SELECT member_name, email FROM v_member_summary WHERE role = 'member' AND status = 'active' "
                "AND active_loans = 0 AND unpaid_fines = 0 AND total_loans > 3 ORDER BY member_id LIMIT 1"),
        "blocked": q("SELECT member_name, email, unpaid_fines FROM v_member_summary WHERE role = 'member' "
                     "AND status = 'active' AND unpaid_fines >= 200 AND active_loans < max_loans "
                     "ORDER BY unpaid_fines LIMIT 1"),
        "book": q("SELECT title FROM v_available_books WHERE available_copies >= 2 ORDER BY title LIMIT 1"),
        "late": q("SELECT loan_id, title, member_name, days_overdue FROM v_overdue_loans WHERE member_id <> 4 "
                  "ORDER BY days_overdue DESC LIMIT 1"),
    }
    conn.close()
    return people


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", default="http://localhost:8502")
    parser.add_argument("--database", default="library_demo")
    args = parser.parse_args()
    people = pick_people(args.database)
    shutil.rmtree(OUT, ignore_errors=True)
    (OUT / "frames").mkdir(parents=True)

    with sync_playwright() as p:
        exe = os.getenv("CHROMIUM_PATH")
        browser = p.chromium.launch(executable_path=exe) if exe else p.chromium.launch()
        ctx = browser.new_context(viewport={"width": 1280, "height": 800}, device_scale_factor=1.5)
        page = ctx.new_page()

        # 1. librarian logs in
        login(page, args.url, "librarian@library.example.com", "librarian123")
        caption(page, "Log in — passwords are checked with SHA-256 inside MySQL (sp_authenticate)")
        snap(page)
        page.get_by_role("button", name="Log in").click()
        settle(page, 1500)
        caption(page, "Librarian dashboard — every number comes from MySQL views")
        snap(page, 3000)

        # 2. issue a book
        page.get_by_role("link", name="Issue & return", exact=True).click()
        settle(page)
        caption(page, f"Issue “{people['book']['title']}” to {people['ok']['member_name']}")
        choose(page, "Member", people["ok"]["email"])
        choose(page, "Book (only titles with a copy on the shelf)", people["book"]["title"])
        snap(page)
        page.get_by_role("button", name="Issue book").click()
        settle(page)
        caption(page, "sp_issue_book picks a free copy; triggers set the due date and update availability")
        snap(page, 3000)

        # 3. a blocked member — the trigger refuses
        page.get_by_role("link", name="Dashboard", exact=True).click()
        settle(page, 400)
        page.get_by_role("link", name="Issue & return", exact=True).click()
        settle(page)
        blocked = people["blocked"]
        caption(page, f"{blocked['member_name']} owes ₹{blocked['unpaid_fines']} — try to issue anyway…")
        choose(page, "Member", blocked["email"])
        choose(page, "Book (only titles with a copy on the shelf)", people["book"]["title"])
        page.get_by_role("button", name="Issue book").click()
        settle(page)
        caption(page, "trg_loans_before_insert blocks the loan with SIGNAL — rule enforced in the database")
        snap(page, 3200)

        # 4. late return -> automatic fine
        page.get_by_role("tab", name="Return a book").click()
        settle(page, 500)
        late = people["late"]
        page.get_by_label("Filter by member, title or barcode").fill(late["title"])
        page.keyboard.press("Enter")
        settle(page, 500)
        choose(page, "Loan", f"#{late['loan_id']}")
        caption(page, f"Return a loan that is {late['days_overdue']} days late")
        snap(page)
        page.get_by_role("button", name="Record return").click()
        settle(page)
        caption(page, "trg_returns_after_insert frees the copy and raises the fine automatically (₹5/day)")
        snap(page, 3200)

        # 5. overdue + reminders
        page.get_by_role("link", name="Overdue & reminders", exact=True).click()
        settle(page)
        caption(page, "Overdue loans with the fine accrued so far (v_overdue_loans)")
        snap(page, 2600)
        page.mouse.wheel(0, 700)
        settle(page, 600)
        caption(page, "Smart due-date reminders written by sp_due_reminders using MySQL date functions")
        snap(page, 3000)

        # 6. member view
        page.get_by_role("button", name="Log out").click()
        settle(page)
        login(page, args.url, "demo.member@example.com", "member123")
        page.get_by_role("button", name="Log in").click()
        settle(page, 1500)
        caption(page, "Member home: overdue alert, due-soon reminder and current loans")
        snap(page, 3000)
        renew = page.get_by_role("button", name="Renew")
        renew.nth(renew.count() - 1).click()
        settle(page, 1200)
        caption(page, "Renew a loan (sp_renew_loan: max 2 renewals, not when overdue)")
        snap(page, 2600)
        page.mouse.wheel(0, 900)
        settle(page, 700)
        caption(page, "Recommendations from loan history: genre, author and similar readers (sp_recommend_books)")
        snap(page, 3500)

        ctx.close()
        browser.close()

    # ---- GIF slideshow (960 px wide) ---------------------------------------
    images = []
    for path, _ in FRAMES:
        img = Image.open(path).convert("RGB")
        img = img.resize((960, int(img.height * 960 / img.width)), Image.LANCZOS)
        images.append(img.convert("P", palette=Image.ADAPTIVE, colors=128))
    images[0].save(OUT / "demo.gif", save_all=True, append_images=images[1:],
                   duration=[ms for _, ms in FRAMES], loop=0, optimize=True)

    # ---- MP4 slideshow (same frames, 1280 px) -------------------------------
    try:
        import imageio_ffmpeg
    except ImportError:
        print("pip install imageio-ffmpeg to also produce demo.mp4")
    else:
        listing = OUT / "frames" / "list.txt"
        lines = []
        for path, ms in FRAMES:
            lines += [f"file '{path.name}'", f"duration {ms / 1000:.2f}"]
        lines.append(f"file '{FRAMES[-1][0].name}'")
        listing.write_text("\n".join(lines) + "\n")
        subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-y", "-loglevel", "error", "-f", "concat", "-safe", "0",
                        "-i", str(listing), "-vf", "scale=1280:-2,fps=25", "-c:v", "libx264",
                        "-pix_fmt", "yuv420p", "-crf", "26", "-movflags", "+faststart", str(OUT / "demo.mp4")],
                       check=True)
    shutil.rmtree(OUT / "frames")
    print(f"frames={len(FRAMES)} -> {OUT}")


if __name__ == "__main__":
    main()
