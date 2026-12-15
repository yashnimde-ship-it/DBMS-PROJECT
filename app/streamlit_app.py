"""Smart Library Management System - Streamlit front end.

Run:  streamlit run app/streamlit_app.py
"""
from __future__ import annotations

import sys
from pathlib import Path

import streamlit as st

sys.path.insert(0, str(Path(__file__).resolve().parent))

import services as svc  # noqa: E402
from db import Database, LibraryError, default_config  # noqa: E402
from views import admin, librarian, member  # noqa: E402

st.set_page_config(page_title="Smart Library", page_icon="📚", layout="wide")


@st.cache_resource
def get_database() -> Database:
    cfg = default_config()
    try:  # optional .streamlit/secrets.toml  [mysql] host=... user=...
        cfg.update({k: v for k, v in st.secrets["mysql"].items()})
    except (KeyError, FileNotFoundError, AttributeError):
        pass
    except Exception:  # noqa: BLE001 - no secrets file at all
        pass
    return Database(cfg)


DEMO_ACCOUNTS = [
    ("Admin", "admin@library.example.com", "admin123"),
    ("Librarian", "librarian@library.example.com", "librarian123"),
    ("Member", "demo.member@example.com", "member123"),
]


def login_page() -> None:
    _, mid, _ = st.columns([1, 1.3, 1])
    with mid:
        st.title("📚 Smart Library")
        st.caption("Library management on MySQL · triggers, procedures & smart reminders")
        with st.form("login"):
            email = st.text_input("E-mail")
            password = st.text_input("Password", type="password")
            submitted = st.form_submit_button("Log in", type="primary", use_container_width=True)
        if submitted:
            try:
                account = svc.authenticate(st.session_state["db"], email, password)
            except LibraryError as err:
                st.error(f"Database error: {err}")
                return
            if account:
                st.session_state["user"] = account
                st.rerun()
            else:
                st.error("Wrong e-mail or password.")
        with st.expander("Demo accounts"):
            for role, email, pwd in DEMO_ACCOUNTS:
                st.code(f"{role:10s} {email} / {pwd}", language=None)
            st.caption("Every sample member also uses the password member123.")


def logout() -> None:
    st.session_state.pop("user", None)
    st.rerun()


def main() -> None:
    st.session_state["db"] = get_database()
    try:
        st.session_state["db"].scalar("SELECT 1")
    except LibraryError as err:
        st.error(f"Cannot connect to MySQL: {err}\n\nCheck the LMS_DB_* environment variables "
                 "or .streamlit/secrets.toml, and run scripts/setup_database.py.")
        st.stop()

    if "user" not in st.session_state:
        login_page()
        return

    u = st.session_state["user"]
    role = u["role"]
    page = st.Page
    sections: dict[str, list] = {}
    if role == "member":
        sections["My library"] = [
            page(member.member_home, title="Home", icon="🏠", url_path="home", default=True),
            page(member.catalogue, title="Catalogue", icon="🔎", url_path="catalogue"),
            page(member.my_history, title="History & fines", icon="🧾", url_path="history"),
        ]
    else:
        sections["Desk"] = [
            page(librarian.staff_dashboard, title="Dashboard", icon="📊", url_path="dashboard", default=True),
            page(librarian.circulation, title="Issue & return", icon="🔄", url_path="circulation"),
            page(librarian.overdue_and_reminders, title="Overdue & reminders", icon="⏰", url_path="overdue"),
            page(librarian.fines_desk, title="Fines", icon="💰", url_path="fines"),
        ]
        sections["Records"] = [
            page(member.catalogue, title="Catalogue", icon="🔎", url_path="catalogue"),
            page(librarian.manage_catalogue, title="Manage books", icon="📚", url_path="books"),
            page(librarian.manage_members, title="Members", icon="👥", url_path="members"),
            page(librarian.reports, title="Reports", icon="📈", url_path="reports"),
        ]
        if role == "admin":
            sections["Admin"] = [
                page(admin.settings_page, title="Library rules", icon="⚙️", url_path="settings"),
                page(admin.users_and_roles, title="Users & roles", icon="🛡️", url_path="users"),
                page(admin.database_page, title="Database & audit", icon="🗄️", url_path="database"),
            ]

    with st.sidebar:
        st.markdown(f"**{u['first_name']} {u['last_name']}**  \n{u['email']}")
        st.caption(f"Role: {role}")
        if st.button("Log out", use_container_width=True):
            logout()

    st.navigation(sections).run()


main()
