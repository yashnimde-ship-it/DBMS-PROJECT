"""Pages for librarians (admins see them too)."""
from __future__ import annotations

import streamlit as st

import services as svc
from views.common import show_flash, bar_chart, db, money, recommendation_cards, table, try_action, user


def _member_options(active_only: bool = False) -> dict[str, int]:
    df = svc.members(db())
    df = df[df["role"] == "member"]
    if active_only:
        df = df[df["status"] == "active"]
    return {f"{r.member_name} · {r.email} (#{r.member_id})": int(r.member_id) for r in df.itertuples()}


def staff_dashboard() -> None:
    st.title("📊 Library dashboard")
    show_flash()
    k = svc.kpis(db())
    c = st.columns(4)
    c[0].metric("Titles", k["titles"], help="Distinct books in the catalogue")
    c[1].metric("Copies on shelf", f"{k['on_shelf']} / {k['copies']}")
    c[2].metric("Active loans", k["active_loans"], help=f"{k['issued_today']} issued today")
    c[3].metric("Overdue loans", k["overdue"])
    c = st.columns(4)
    c[0].metric("Active members", k["members"])
    c[1].metric("Unpaid fines", money(k["unpaid_fines"]))
    due_soon = db().scalar("SELECT COUNT(*) FROM v_due_soon")
    c[2].metric("Due in next 3 days", due_soon)
    c[3].metric("Issued today", k["issued_today"])

    left, right = st.columns(2)
    with left:
        top = svc.most_borrowed(db(), 10)
        bar_chart(top, "title", "times_borrowed", "Most borrowed books", "Times borrowed")
    with right:
        monthly = svc.monthly_activity(db())
        bar_chart(monthly, "month", "loans_issued", "Loans issued per month", "Loans", horizontal=False)

    left, right = st.columns(2)
    with left:
        bar_chart(svc.genre_stats(db()), "genre", "loans", "Loans by genre", "Loans")
    with right:
        st.markdown("**⚠️ Most overdue right now**")
        od = svc.overdue_loans(db()).head(8)
        table(od[["member_name", "title", "days_overdue", "fine_to_date"]] if not od.empty else od)


def circulation() -> None:
    me = user()
    st.title("🔄 Issue & return")
    show_flash()
    tab_issue, tab_return = st.tabs(["Issue a book", "Return a book"])

    with tab_issue:
        members = _member_options(active_only=True)
        member_label = st.selectbox("Member", list(members), index=None, placeholder="Search by name or e-mail")
        if member_label:
            mid = members[member_label]
            summary = svc.members(db()).set_index("member_id").loc[mid]
            st.caption(f"On loan: {summary['active_loans']} / {summary['max_loans']} · "
                       f"Overdue: {summary['overdue_loans']} · Unpaid fines: {money(summary['unpaid_fines'])}")
        books = svc.search_catalog(db(), available_only=True)
        book_map = {f"{r.title} — {r.author} ({r.available_copies} available)": int(r.book_id)
                    for r in books.itertuples()}
        book_label = st.selectbox("Book (only titles with a copy on the shelf)", list(book_map), index=None,
                                  placeholder="Search by title")
        if st.button("Issue book", type="primary", disabled=not (member_label and book_label)):
            loan_id = try_action(svc.issue_book, db(), members[member_label], book_map[book_label], me["member_id"])
            if loan_id:
                loan = db().query("SELECT due_date FROM loans WHERE loan_id = %s", (loan_id,))[0]
                st.success(f"Loan #{loan_id} created. Due back on **{loan['due_date']:%A, %d %b %Y}**.")
        st.caption("All checks — loan limit, unpaid fines, suspended accounts, duplicates — "
                   "are enforced by the `trg_loans_before_insert` trigger in MySQL.")

    with tab_return:
        loans = svc.active_loans(db())
        if loans.empty:
            st.info("No active loans.")
            return
        search = st.text_input("Filter by member, title or barcode")
        if search:
            s = search.lower()
            loans = loans[loans.apply(lambda r: s in f"{r.member_name} {r.title} {r.barcode}".lower(), axis=1)]
        options = {f"#{r.loan_id} · {r.title} · {r.member_name} · due {r.due_date:%d %b}"
                   + (f" (⚠ {-r.days_left} days late)" if r.days_left < 0 else ""): int(r.loan_id)
                   for r in loans.itertuples()}
        label = st.selectbox("Loan", list(options), index=None, placeholder="Choose the loan being returned")
        condition = st.radio("Condition", ["good", "fair", "damaged", "lost"], horizontal=True)
        if st.button("Record return", type="primary", disabled=not label):
            fine = try_action(svc.return_book, db(), options[label], condition, me["member_id"])
            if fine is not None and fine is not False:
                if fine:
                    st.warning(f"Return recorded. Fine raised automatically: **{money(fine)}**.")
                else:
                    st.success("Return recorded — on time, no fine. The copy is back on the shelf.")


def overdue_and_reminders() -> None:
    st.title("⏰ Overdue loans & reminders")
    show_flash()
    od = svc.overdue_loans(db())
    c1, c2 = st.columns(2)
    c1.metric("Overdue loans", len(od))
    c2.metric("Fines accruing", money(od["fine_to_date"].sum() if not od.empty else 0))
    st.subheader("Overdue")
    table(od.drop(columns=["member_id"], errors="ignore"))
    if not od.empty:
        st.download_button("Download overdue list (CSV)", od.to_csv(index=False), "overdue_loans.csv", "text/csv")

    st.subheader("Due-date reminders")
    days = st.slider("Include loans due within (days)", 0, 14, 3)
    rem = svc.due_reminders(db(), days)
    st.caption(f"{len(rem)} reminder(s). Messages are generated by the `sp_due_reminders` procedure.")
    if not rem.empty:
        table(rem[["member_name", "email", "title", "due_date", "days_left", "reminder_sent_on", "reminder_message"]],
              column_config={"reminder_message": st.column_config.TextColumn("Message", width="large")})
        if st.button("Mark these reminders as sent today", type="primary"):
            n = try_action(svc.mark_reminders_sent, db(), days)
            if n is not None:
                st.session_state["flash"] = f"{0 if n is True else n} loan(s) stamped with today's reminder date."
                st.rerun()


def fines_desk() -> None:
    st.title("💰 Fines")
    show_flash()
    status = st.segmented_control("Show", ["unpaid", "paid", "waived"], default="unpaid")
    f = svc.fines(db(), status=status)
    st.metric(f"Total {status or ''}", money(f["amount"].sum() if not f.empty else 0))
    table(f)
    if status == "unpaid" and not f.empty:
        options = {f"#{r.fine_id} · {r.member_name} · {r.fine_type} · {money(r.amount)}": int(r.fine_id)
                   for r in f.itertuples()}
        label = st.selectbox("Settle a fine", list(options), index=None)
        c1, c2 = st.columns(2)
        if c1.button("Mark paid", type="primary", disabled=not label):
            try_action(svc.settle_fine, db(), options[label], "paid", success="Fine marked as paid.", rerun=True)
        if c2.button("Waive", disabled=not label):
            try_action(svc.settle_fine, db(), options[label], "waived", success="Fine waived.", rerun=True)


def manage_catalogue() -> None:
    st.title("📚 Manage catalogue")
    show_flash()
    tab_add, tab_edit, tab_copies, tab_author = st.tabs(["Add book", "Edit / delete book", "Copies", "Authors"])
    authors = svc.authors(db())
    author_map = {f"{r.name} (#{r.author_id})": int(r.author_id) for r in authors.itertuples()}

    with tab_add:
        with st.form("add_book", clear_on_submit=True):
            isbn = st.text_input("ISBN-13 *", placeholder="978-...")
            title = st.text_input("Title *")
            author = st.selectbox("Author *", list(author_map), index=None)
            c1, c2, c3 = st.columns(3)
            genre = c1.text_input("Genre", value="General")
            publisher = c2.text_input("Publisher")
            year = c3.number_input("Publish year", min_value=0, max_value=2100, value=2024, step=1)
            c1, c2 = st.columns(2)
            copies = c1.number_input("Copies to add", 0, 20, 1)
            shelf = c2.text_input("Shelf location", placeholder="e.g. FIC-03")
            if st.form_submit_button("Add book", type="primary"):
                if not (isbn and title and author):
                    st.error("ISBN, title and author are required.")
                else:
                    try_action(svc.add_book, db(), isbn, title, author_map[author], genre, publisher,
                               int(year) or None, int(copies), shelf,
                               success="Book #{result} added. Availability was set automatically by triggers.")

    catalog = svc.search_catalog(db())
    book_map = {f"{r.title} — {r.author} (#{r.book_id})": int(r.book_id) for r in catalog.itertuples()}

    with tab_edit:
        label = st.selectbox("Book", list(book_map), index=None, key="edit_book")
        if label:
            book = db().query("SELECT * FROM books WHERE book_id = %s", (book_map[label],))[0]
            with st.form("edit_book_form"):
                title = st.text_input("Title", book["title"])
                c1, c2, c3 = st.columns(3)
                genre = c1.text_input("Genre", book["genre"])
                publisher = c2.text_input("Publisher", book["publisher"] or "")
                year = c3.number_input("Publish year", 0, 2100, int(book["publish_year"] or 0))
                if st.form_submit_button("Save changes", type="primary"):
                    try_action(svc.update_book, db(), book["book_id"], title, genre, publisher, int(year) or None,
                               success="Saved.")
            with st.expander("Danger zone"):
                st.write("Books with loan history cannot be deleted (foreign key protection).")
                if st.button("Delete this book", type="secondary"):
                    try_action(svc.delete_book, db(), book["book_id"], success="Book deleted.", rerun=True)

    with tab_copies:
        label = st.selectbox("Book", list(book_map), index=None, key="copies_book")
        if label:
            bid = book_map[label]
            table(svc.copies_of(db(), bid))
            c1, c2 = st.columns(2)
            with c1.form("add_copies"):
                n = st.number_input("Add copies", 1, 20, 1)
                if st.form_submit_button("Add"):
                    try_action(svc.add_copies, db(), bid, int(n), success=f"{n} copy/copies added.", rerun=True)
            with c2.form("copy_status"):
                copies = svc.copies_of(db(), bid)
                copy_map = {f"{r.barcode} ({r.status})": int(r.copy_id) for r in copies.itertuples()}
                copy_label = st.selectbox("Copy", list(copy_map))
                status = st.selectbox("New status", ["available", "maintenance", "lost"])
                if st.form_submit_button("Update status"):
                    try_action(svc.set_copy_status, db(), copy_map[copy_label], status, success="Updated.", rerun=True)

    with tab_author:
        table(authors)
        with st.form("add_author", clear_on_submit=True):
            c1, c2, c3, c4 = st.columns(4)
            first = c1.text_input("First name *")
            last = c2.text_input("Last name *")
            nat = c3.text_input("Nationality")
            born = c4.number_input("Birth year", 0, 2025, 0)
            if st.form_submit_button("Add author"):
                try_action(svc.add_author, db(), first, last, nat, int(born) or None,
                           success="Author #{result} added.")


def manage_members() -> None:
    st.title("👥 Members")
    show_flash()
    df = svc.members(db())
    show_staff = user()["role"] == "admin"
    view = df if show_staff else df[df["role"] == "member"]
    search = st.text_input("Search")
    if search:
        view = view[view.apply(lambda r: search.lower() in f"{r.member_name} {r.email}".lower(), axis=1)]
    table(view)

    tab_add, tab_edit = st.tabs(["Register member", "Edit / delete"])
    with tab_add:
        with st.form("register", clear_on_submit=True):
            c1, c2 = st.columns(2)
            first = c1.text_input("First name *")
            last = c2.text_input("Last name *")
            email = c1.text_input("E-mail *")
            phone = c2.text_input("Phone (10 digits)")
            password = c1.text_input("Initial password *", type="password", help="At least 6 characters")
            if st.form_submit_button("Register", type="primary"):
                try_action(svc.register_member, db(), first, last, email, phone, "member", password,
                           success="Member #{result} registered.")
    with tab_edit:
        options = {f"{r.member_name} · {r.email} (#{r.member_id})": int(r.member_id) for r in view.itertuples()}
        label = st.selectbox("Member", list(options), index=None)
        if label:
            m = df.set_index("member_id").loc[options[label]]
            with st.form("edit_member"):
                c1, c2, c3 = st.columns(3)
                phone = c1.text_input("Phone", m["phone"] or "")
                status = c2.selectbox("Status", ["active", "suspended", "expired"],
                                      index=["active", "suspended", "expired"].index(m["status"]))
                max_loans = c3.number_input("Max loans", 1, 10, int(m["max_loans"]))
                if st.form_submit_button("Save", type="primary"):
                    try_action(svc.update_member, db(), options[label], phone, status, int(max_loans),
                               success="Saved.", rerun=True)
            with st.expander("Danger zone"):
                st.write("Members with loan history cannot be deleted — suspend them instead.")
                if st.button("Delete member"):
                    try_action(svc.delete_member, db(), options[label], success="Member deleted.", rerun=True)


def reports() -> None:
    st.title("📈 Reports")
    show_flash()
    tabs = st.tabs(["Most borrowed", "Available books", "Member activity", "Monthly", "Recommendations"])
    with tabs[0]:
        table(svc.most_borrowed(db(), 25))
    with tabs[1]:
        table(db().query_df("SELECT * FROM v_available_books ORDER BY title"))
    with tabs[2]:
        table(svc.members(db()).query("role == 'member'").sort_values("total_loans", ascending=False))
    with tabs[3]:
        table(svc.monthly_activity(db()))
    with tabs[4]:
        members = _member_options()
        label = st.selectbox("Recommendations for", list(members), index=None)
        if label:
            recs = svc.recommendations(db(), members[label], 9)
            recommendation_cards(recs)
            with st.expander("Scores"):
                table(recs)
