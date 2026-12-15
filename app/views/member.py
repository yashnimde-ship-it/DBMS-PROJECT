"""Pages for members (everyone who can log in can use these)."""
from __future__ import annotations

import streamlit as st

import services as svc
from views.common import db, due_badge, show_flash, money, recommendation_cards, table, try_action, user


def member_home() -> None:
    me = user()
    st.title(f"👋 Hello, {me['first_name']}")
    show_flash()
    loans = svc.active_loans(db(), me["member_id"])
    unpaid = svc.unpaid_total(db(), me["member_id"])

    # --- smart due-date reminders -------------------------------------
    if not loans.empty:
        overdue = loans[loans["days_left"] < 0]
        soon = loans[(loans["days_left"] >= 0) & (loans["days_left"] <= 3)]
        for row in overdue.itertuples():
            st.error(f"**{row.title}** is overdue by {-row.days_left} day(s) — "
                     f"return it to stop the fine growing.", icon="🔴")
        for row in soon.itertuples():
            st.warning(f"Reminder: **{row.title}** is due on {row.due_date:%A, %d %b} "
                       f"({due_badge(row.days_left)[2:].lower()}).", icon="⏰")
    if me["status"] != "active":
        st.error(f"Your account is **{me['status']}**. Please contact the library.")

    c1, c2, c3 = st.columns(3)
    c1.metric("Books on loan", len(loans))
    c2.metric("Overdue", int((loans["days_left"] < 0).sum()) if not loans.empty else 0)
    c3.metric("Unpaid fines", money(unpaid))

    st.subheader("📖 My current loans")
    if loans.empty:
        st.info("You have no books on loan. Browse the catalogue to find one!")
    else:
        for row in loans.itertuples():
            with st.container(border=True):
                left, mid, right = st.columns([4, 3, 2])
                left.markdown(f"**{row.title}**  \n`{row.barcode}` · borrowed {row.loan_date:%d %b %Y}")
                mid.markdown(f"Due **{row.due_date:%d %b %Y}**  \n{due_badge(row.days_left)}")
                if right.button("Renew", key=f"renew_{row.loan_id}", use_container_width=True,
                                help="Extend by one loan period (max 2 renewals, not when overdue)"):
                    new_due = try_action(svc.renew_loan, db(), int(row.loan_id))
                    if new_due:
                        st.session_state["flash"] = f"Renewed “{row.title}” — new due date {new_due:%A, %d %b %Y}."
                        st.rerun()

    st.subheader("✨ Recommended for you")
    st.caption("Based on the genres and authors you borrow and what readers with similar taste enjoyed.")
    recommendation_cards(svc.recommendations(db(), me["member_id"], 6))


def catalogue() -> None:
    st.title("🔎 Catalogue")
    c1, c2, c3 = st.columns([3, 2, 1])
    text = c1.text_input("Search title, author or ISBN", placeholder="e.g. Monsoon")
    genre = c2.selectbox("Genre", ["All"] + svc.genres(db()))
    c3.write("")
    available = c3.toggle("Available only", value=False)
    df = svc.search_catalog(db(), text, genre, available)
    st.caption(f"{len(df)} title(s)")
    table(df, column_config={
        "book_id": None,
        "available_copies": "Available",
        "total_copies": "Copies",
        "times_borrowed": "Times borrowed",
        "publish_year": st.column_config.NumberColumn("Year", format="%d"),
    })


def my_history() -> None:
    me = user()
    st.title("🧾 My history & fines")
    tab1, tab2 = st.tabs(["Loan history", "Fines"])
    with tab1:
        table(svc.loan_history(db(), me["member_id"]))
    with tab2:
        f = svc.fines(db(), me["member_id"])
        if not f.empty:
            st.metric("Unpaid total", money(f.loc[f["status"] == "unpaid", "amount"].sum()))
        table(f.drop(columns=["member_id", "member_name", "email"], errors="ignore"))
        st.caption("Fines: ₹5 per late day (max ₹500 per loan), ₹150 damage fee, ₹800 for a lost book. "
                   "Pay at the desk; unpaid fines of ₹200 or more block new loans.")
