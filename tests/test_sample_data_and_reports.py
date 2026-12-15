"""Reports and views on the full sample dataset, plus the SQL test script."""
from __future__ import annotations

from pathlib import Path

import mysql.connector

import services as svc
from sql_runner import db_config, run_file

ROOT = Path(__file__).resolve().parents[1]


def test_sample_data_loaded(sample_db):
    counts = {t: sample_db.scalar(f"SELECT COUNT(*) FROM {t}")
              for t in ["authors", "books", "book_copies", "members", "loans", "returns", "fines"]}
    assert counts["authors"] == 40 and counts["books"] == 120 and counts["members"] == 84
    assert counts["loans"] > 500 and counts["fines"] > 50
    assert counts["returns"] < counts["loans"]          # some loans are still out


def test_counters_and_statuses_consistent(sample_db):
    assert sample_db.scalar("""
        SELECT COUNT(*) FROM books b
         WHERE total_copies <> (SELECT COUNT(*) FROM book_copies c WHERE c.book_id = b.book_id)
            OR available_copies <> (SELECT COUNT(*) FROM book_copies c
                                     WHERE c.book_id = b.book_id AND c.status = 'available')""") == 0
    assert sample_db.scalar("""
        SELECT COUNT(*) FROM book_copies c
         WHERE (c.status = 'on_loan') <> EXISTS (SELECT 1 FROM loans l
                                                 WHERE l.copy_id = c.copy_id AND l.status = 'active')""") == 0


def test_fines_match_rule(sample_db):
    bad = sample_db.scalar("""
        SELECT COUNT(*) FROM fines f JOIN loans l ON l.loan_id = f.loan_id JOIN returns r ON r.loan_id = l.loan_id
         WHERE f.fine_type = 'overdue'
           AND f.amount <> LEAST(DATEDIFF(r.return_date, l.due_date) * 5, 500)""")
    assert bad == 0
    late_without_fine = sample_db.scalar("""
        SELECT COUNT(*) FROM loans l JOIN returns r ON r.loan_id = l.loan_id
         WHERE r.return_date > l.due_date
           AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.loan_id = l.loan_id AND f.fine_type = 'overdue')""")
    assert late_without_fine == 0


def test_required_reports(sample_db):
    available = sample_db.query_df("SELECT * FROM v_available_books")
    assert len(available) > 0 and (available["available_copies"] > 0).all()
    overdue = svc.overdue_loans(sample_db)
    assert len(overdue) > 0 and (overdue["days_overdue"] > 0).all()
    top = svc.most_borrowed(sample_db, 10)
    assert top["times_borrowed"].is_monotonic_decreasing
    assert top.iloc[0]["popularity_rank"] == 1


def test_demo_member_has_reminders(sample_db):
    loans = svc.active_loans(sample_db, 4)
    assert (loans["days_left"] < 0).any() and ((loans["days_left"] >= 0) & (loans["days_left"] <= 3)).any()
    assert len(svc.recommendations(sample_db, 4, 6)) == 6


def test_services_on_sample(sample_db):
    assert svc.authenticate(sample_db, "admin@library.example.com", "admin123")["role"] == "admin"
    assert svc.authenticate(sample_db, "librarian@library.example.com", "librarian123")["role"] == "librarian"
    assert len(svc.search_catalog(sample_db, "Monsoon")) > 0
    k = svc.kpis(sample_db)
    assert k["titles"] == 120 and k["on_shelf"] <= k["copies"]
    objects = svc.db_objects(sample_db)
    assert len(objects["Triggers"]) == 14 and len(objects["Views"]) == 10


def _run_script(name: str):
    conn = mysql.connector.connect(**db_config("lms_test_sample"), autocommit=True)
    try:
        text = (ROOT / "sql" / name).read_text().replace("USE library_db;", "")
        tmp = ROOT / "tests" / f".tmp_{name}"
        tmp.write_text(text)
        try:
            return run_file(conn, tmp)
        finally:
            tmp.unlink()
    finally:
        conn.close()


def test_crud_and_reports_script_leaves_data_unchanged(sample_db):
    before = sample_db.scalar("SELECT COUNT(*) FROM loans") , sample_db.scalar("SELECT COUNT(*) FROM books")
    results = _run_script("06_crud_and_reports.sql")
    assert len(results) > 20
    after = sample_db.scalar("SELECT COUNT(*) FROM loans"), sample_db.scalar("SELECT COUNT(*) FROM books")
    assert before == after


def test_sql_self_test_suite_passes(sample_db):
    results = _run_script("07_test_cases.sql")
    detail, summary = results[-2], results[-1]
    failed = [row for row in detail if row[-1] != "PASS"]
    assert not failed, failed
    assert int(summary[0][1]) == 0 and int(summary[0][2]) >= 40


def test_powerbi_export(sample_db, tmp_path):
    from export_powerbi_csv import VIEWS, export
    counts = export(sample_db, tmp_path)
    assert set(counts) == set(VIEWS) and all(counts.values())
    assert "password_hash" not in (tmp_path / "v_member_summary.csv").read_text()
