"""Stored procedures and functions, called through the app's service layer."""
from __future__ import annotations

from datetime import date, timedelta

import services as svc
from conftest import expect_error, give_back, loan


def test_register_and_authenticate(lib):
    db = lib["db"]
    user = svc.authenticate(db, "  M1@example.com ", "pass123")
    assert user and user["member_id"] == lib["m1"] and user["role"] == "member"
    assert svc.authenticate(db, "m1@example.com", "wrong") is None
    row = db.query("SELECT password_hash FROM members WHERE member_id = %s", (lib["m1"],))[0]
    assert len(row["password_hash"]) == 64 and "pass123" not in row["password_hash"]


def test_short_password_rejected(lib):
    expect_error(svc.register_member, lib["db"], "A", "B", "ab@example.com", "", "member", "123",
                 match="at least 6")


def test_issue_picks_available_copy_and_return(lib):
    db = lib["db"]
    loan_id = svc.issue_book(db, lib["m1"], lib["book_a"], lib["staff"])
    assert db.scalar("SELECT issued_by FROM loans WHERE loan_id = %s", (loan_id,)) == lib["staff"]
    assert svc.return_book(db, loan_id, "good", lib["staff"]) == 0.0
    assert db.scalar("SELECT available_copies FROM books WHERE book_id = %s", (lib["book_a"],)) == 2


def test_issue_when_no_copy_available(lib):
    db = lib["db"]
    svc.issue_book(db, lib["m1"], lib["book_b"], None)
    expect_error(svc.issue_book, db, lib["m2"], lib["book_b"], None, match="No copy of this book")


def test_issue_rolls_back_on_rule_violation(lib):
    db = lib["db"]
    db.execute("UPDATE members SET status = 'suspended' WHERE member_id = %s", (lib["m1"],))
    expect_error(svc.issue_book, db, lib["m1"], lib["book_a"], None, match="suspended")
    assert db.scalar("SELECT COUNT(*) FROM loans") == 0
    assert db.scalar("SELECT available_copies FROM books WHERE book_id = %s", (lib["book_a"],)) == 2


def test_return_book_reports_total_fine(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=21)     # 7 days late
    assert svc.return_book(db, loan_id, "damaged", None) == 35.0 + 150.0


def test_renewal_rules(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=3)
    first = svc.renew_loan(db, loan_id)
    assert first == date.today() - timedelta(days=3) + timedelta(days=28)
    svc.renew_loan(db, loan_id)
    expect_error(svc.renew_loan, db, loan_id, match="Renewal limit")
    late = loan(db, lib["copy_b1"], lib["m2"], days_ago=20)
    expect_error(svc.renew_loan, db, late, match="Overdue loans cannot")


def test_pay_and_waive_fine(lib):
    db = lib["db"]
    l1 = loan(db, lib["copy_a1"], lib["m1"], days_ago=20)
    give_back(db, l1)
    fine_id = db.scalar("SELECT fine_id FROM fines WHERE loan_id = %s", (l1,))
    assert svc.unpaid_total(db, lib["m1"]) == 30.0
    svc.settle_fine(db, fine_id, "paid")
    assert svc.unpaid_total(db, lib["m1"]) == 0.0
    expect_error(svc.settle_fine, db, fine_id, "paid", match="already settled")
    expect_error(svc.settle_fine, db, fine_id, "free", match="paid or waived")


def test_overdue_report_and_view_agree(lib):
    db = lib["db"]
    loan(db, lib["copy_a1"], lib["m1"], days_ago=19)    # 5 days overdue
    loan(db, lib["copy_b1"], lib["m2"], days_ago=2)     # not overdue
    view = svc.overdue_loans(db)
    assert len(view) == 1 and int(view.iloc[0].days_overdue) == 5 and float(view.iloc[0].fine_to_date) == 25
    _, rs = db.call("sp_overdue_report", (date.today() + timedelta(days=20),))
    assert len(rs[0]) == 2                               # both overdue 20 days from now


def test_reminders(lib):
    db = lib["db"]
    loan(db, lib["copy_a1"], lib["m1"], days_ago=12)    # due in 2 days
    loan(db, lib["copy_b1"], lib["m2"], days_ago=1)     # due in 13 days
    rem = svc.due_reminders(db, 3)
    assert len(rem) == 1 and "in 2 days" in rem.iloc[0].reminder_message
    assert svc.mark_reminders_sent(db, 3) == 1
    assert svc.mark_reminders_sent(db, 3) == 0          # not stamped twice on the same day


def test_recommendations_follow_history(lib):
    db = lib["db"]
    _, mystery2 = db.execute("INSERT INTO books (isbn, title, author_id, genre) "
                             "VALUES ('9780000000059', 'Mystery Two', %s, 'Mystery')", (lib["author"],))
    _, author2 = db.execute("INSERT INTO authors (first_name, last_name) VALUES ('Other', 'Person')")
    _, cooking = db.execute("INSERT INTO books (isbn, title, author_id, genre) "
                            "VALUES ('9780000000066', 'Cooking', %s, 'Cooking')", (author2,))
    for book in (mystery2, cooking):
        db.execute("INSERT INTO book_copies (book_id, barcode) VALUES (%s, %s)", (book, f"TX-{book:04d}"))
    give_back(db, loan(db, lib["copy_a1"], lib["m1"], days_ago=10))   # m1 read a Mystery
    recs = svc.recommendations(db, lib["m1"], 5)
    assert lib["book_a"] not in recs["book_id"].tolist()            # already read -> excluded
    assert recs.iloc[0]["title"] == "Mystery Two"                   # same genre + author ranks first
    cold = svc.recommendations(db, lib["m2"], 5)                    # no history -> still get suggestions
    assert len(cold) > 0 and set(cold["reason"]) == {"Popular in the library"}


def test_suspended_member_cannot_renew(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"])
    db.execute("UPDATE members SET status = 'suspended' WHERE member_id = %s", (lib["m1"],))
    expect_error(svc.renew_loan, db, loan_id, match="not active")


def test_add_copies_after_delete_gets_new_barcode(lib):
    db = lib["db"]
    db.execute("DELETE FROM book_copies WHERE copy_id = %s", (lib["copy_a1"],))   # leaves TA-0002 only
    svc.add_copies(db, lib["book_a"], 1)
    svc.add_copies(db, lib["book_a"], 1)
    barcodes = [r["barcode"] for r in db.query("SELECT barcode FROM book_copies WHERE book_id = %s ORDER BY copy_id",
                                               (lib["book_a"],))]
    assert barcodes == ["TA-0002", f"LIB-{lib['book_a']:04d}-03", f"LIB-{lib['book_a']:04d}-04"]
