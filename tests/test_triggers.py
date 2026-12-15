"""Triggers: automatic availability, lending rules, returns and fines."""
from __future__ import annotations

from conftest import expect_error, give_back, loan


def counters(db, book_id):
    row = db.query("SELECT total_copies, available_copies FROM books WHERE book_id = %s", (book_id,))[0]
    return row["total_copies"], row["available_copies"]


def test_copy_insert_update_delete_maintains_counters(lib):
    db = lib["db"]
    assert counters(db, lib["book_a"]) == (2, 2)
    db.execute("UPDATE book_copies SET status = 'maintenance' WHERE copy_id = %s", (lib["copy_a2"],))
    assert counters(db, lib["book_a"]) == (2, 1)
    db.execute("DELETE FROM book_copies WHERE copy_id = %s", (lib["copy_a2"],))
    assert counters(db, lib["book_a"]) == (1, 1)


def test_loan_defaults_and_availability(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"])
    row = db.query("SELECT DATEDIFF(due_date, loan_date) AS days, status FROM loans WHERE loan_id = %s",
                   (loan_id,))[0]
    assert row == {"days": 14, "status": "active"}
    assert db.scalar("SELECT status FROM book_copies WHERE copy_id = %s", (lib["copy_a1"],)) == "on_loan"
    assert counters(db, lib["book_a"]) == (2, 1)


def test_copy_on_loan_cannot_be_lent_again(lib):
    db = lib["db"]
    loan(db, lib["copy_a1"], lib["m1"])
    expect_error(loan, db, lib["copy_a1"], lib["m2"], match="not available")


def test_same_book_twice_rejected(lib):
    db = lib["db"]
    loan(db, lib["copy_a1"], lib["m1"])
    expect_error(loan, db, lib["copy_a2"], lib["m1"], match="already has a copy")


def test_loan_limit(lib):
    db = lib["db"]
    db.execute("UPDATE members SET max_loans = 1 WHERE member_id = %s", (lib["m1"],))
    loan(db, lib["copy_a1"], lib["m1"])
    expect_error(loan, db, lib["copy_b1"], lib["m1"], match=r"Loan limit reached \(1 book\)")


def test_suspended_member_blocked(lib):
    db = lib["db"]
    db.execute("UPDATE members SET status = 'suspended' WHERE member_id = %s", (lib["m1"],))
    expect_error(loan, db, lib["copy_a1"], lib["m1"], match="suspended")
    assert db.scalar("SELECT COUNT(*) FROM audit_log WHERE table_name = 'members' AND action = 'STATUS'") == 1


def test_future_loan_date_rejected(lib):
    expect_error(lib["db"].execute,
                 "INSERT INTO loans (copy_id, member_id, loan_date) VALUES (%s, %s, CURDATE() + INTERVAL 2 DAY)",
                 (lib["copy_a1"], lib["m1"]), match="future")


def test_on_time_return_frees_copy_without_fine(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=10)
    give_back(db, loan_id)
    assert db.scalar("SELECT status FROM loans WHERE loan_id = %s", (loan_id,)) == "returned"
    assert counters(db, lib["book_a"]) == (2, 2)
    assert db.scalar("SELECT COUNT(*) FROM fines") == 0


def test_late_return_creates_fine(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=24)   # due 10 days ago
    give_back(db, loan_id)
    fine = db.query("SELECT fine_type, days_overdue, amount, status FROM fines WHERE loan_id = %s", (loan_id,))[0]
    assert fine["fine_type"] == "overdue" and fine["days_overdue"] == 10
    assert float(fine["amount"]) == 50.0 and fine["status"] == "unpaid"


def test_fine_is_capped(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=400)
    give_back(db, loan_id)
    assert float(db.scalar("SELECT amount FROM fines WHERE loan_id = %s", (loan_id,))) == 500.0


def test_fine_rate_comes_from_settings(lib):
    db = lib["db"]
    db.execute("UPDATE library_settings SET setting_value = 10 WHERE setting_key = 'fine_per_day'")
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=17)   # 3 days late
    give_back(db, loan_id)
    assert float(db.scalar("SELECT amount FROM fines WHERE loan_id = %s", (loan_id,))) == 30.0


def test_damaged_and_lost_returns(lib):
    db = lib["db"]
    l1 = loan(db, lib["copy_a1"], lib["m1"])
    give_back(db, l1, "damaged")
    l2 = loan(db, lib["copy_b1"], lib["m2"])
    give_back(db, l2, "lost")
    assert db.scalar("SELECT status FROM book_copies WHERE copy_id = %s", (lib["copy_a1"],)) == "maintenance"
    assert db.scalar("SELECT status FROM book_copies WHERE copy_id = %s", (lib["copy_b1"],)) == "lost"
    fees = {r["fine_type"]: float(r["amount"]) for r in db.query("SELECT fine_type, amount FROM fines")}
    assert fees == {"damage": 150.0, "lost": 800.0}
    assert counters(db, lib["book_a"]) == (2, 1) and counters(db, lib["book_b"]) == (1, 0)


def test_unpaid_fines_block_borrowing(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=60)   # 46 days late -> Rs 230
    give_back(db, loan_id)
    expect_error(loan, db, lib["copy_b1"], lib["m1"], match="unpaid fines")


def test_return_validation(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=5)
    expect_error(give_back, db, loan_id, "good", 10, match="before the loan date")
    give_back(db, loan_id)
    expect_error(give_back, db, loan_id, match="already been returned")
    expect_error(db.execute, "DELETE FROM returns WHERE loan_id = %s", (loan_id,), match="cannot be deleted")
    db.execute("UPDATE returns SET remarks = 'ok' WHERE loan_id = %s", (loan_id,))   # remarks are editable


def test_copy_on_active_loan_cannot_be_freed(lib):
    db = lib["db"]
    loan(db, lib["copy_a1"], lib["m1"])
    expect_error(db.execute, "UPDATE book_copies SET status = 'available' WHERE copy_id = %s",
                 (lib["copy_a1"],), match="active loan")


def test_settled_fine_is_locked(lib):
    db = lib["db"]
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=20)
    give_back(db, loan_id)
    db.execute("UPDATE fines SET status = 'paid' WHERE loan_id = %s", (loan_id,))
    assert db.scalar("SELECT paid_date = CURDATE() FROM fines WHERE loan_id = %s", (loan_id,)) == 1
    expect_error(db.execute, "UPDATE fines SET amount = 1 WHERE loan_id = %s", (loan_id,), match="already settled")


def test_zero_fees_mean_no_fine_and_return_still_works(lib):
    db = lib["db"]
    db.execute("UPDATE library_settings SET setting_value = 0 WHERE setting_key IN ('fine_per_day', 'damage_fee')")
    loan_id = loan(db, lib["copy_a1"], lib["m1"], days_ago=20)   # late and damaged
    give_back(db, loan_id, "damaged")
    assert db.scalar("SELECT status FROM loans WHERE loan_id = %s", (loan_id,)) == "returned"
    assert db.scalar("SELECT COUNT(*) FROM fines") == 0
