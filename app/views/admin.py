"""Admin-only pages."""
from __future__ import annotations

import streamlit as st

import services as svc
from views.common import show_flash, db, table, try_action, user


def settings_page() -> None:
    st.title("⚙️ Library rules")
    show_flash()
    st.caption("Stored in the `library_settings` table and read by the triggers and procedures, "
               "so changes apply immediately — no code change needed.")
    df = svc.settings(db())
    with st.form("settings"):
        values = {}
        for row in df.itertuples():
            values[row.setting_key] = st.number_input(
                f"{row.description}  (`{row.setting_key}`)", min_value=0.0,
                value=float(row.setting_value), step=1.0)
        if st.form_submit_button("Save rules", type="primary"):
            for key, value in values.items():
                try_action(svc.update_setting, db(), key, value)
            st.success("Rules saved.")


def users_and_roles() -> None:
    st.title("🛡️ Users & roles")
    show_flash()
    df = svc.members(db())
    c = st.columns(3)
    for col, role in zip(c, svc.ROLES):
        col.metric(role.title() + "s", int((df["role"] == role).sum()))
    table(df[df["role"] != "member"][["member_id", "member_name", "email", "role", "status"]])

    st.subheader("Change a role")
    options = {f"{r.member_name} · {r.email} · {r.role}": int(r.member_id) for r in df.itertuples()}
    label = st.selectbox("User", list(options), index=None)
    role = st.selectbox("New role", svc.ROLES)
    if st.button("Apply", type="primary", disabled=not label):
        if options[label] == user()["member_id"] and role != "admin":
            st.error("You cannot remove your own admin role.")
        else:
            try_action(svc.set_role, db(), options[label], role,
                       success="Role updated (logged in audit_log).", rerun=True)

    st.subheader("Create a staff account")
    with st.form("staff", clear_on_submit=True):
        c1, c2 = st.columns(2)
        first = c1.text_input("First name *")
        last = c2.text_input("Last name *")
        email = c1.text_input("E-mail *")
        phone = c2.text_input("Phone")
        role = c1.selectbox("Role", ["librarian", "admin"])
        password = c2.text_input("Password *", type="password")
        if st.form_submit_button("Create"):
            try_action(svc.register_member, db(), first, last, email, phone, role, password,
                       success="Account #{result} created.")


def database_page() -> None:
    st.title("🗄️ Database objects & audit log")
    show_flash()
    objects = svc.db_objects(db())
    c = st.columns(5)
    for col, (name, frame) in zip(c, objects.items()):
        col.metric(name, len(frame))
    tabs = st.tabs(["Audit log"] + list(objects))
    with tabs[0]:
        table(svc.audit_log(db()))
    for tab, frame in zip(tabs[1:], objects.values()):
        with tab:
            table(frame)
