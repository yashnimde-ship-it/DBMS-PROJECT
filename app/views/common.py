"""Shared Streamlit helpers."""
from __future__ import annotations

import altair as alt
import pandas as pd
import streamlit as st

from db import LibraryError

BLUE = "#257de0"        # single-series colour (categorical slot 1)
TEXT_SECONDARY = "#666666"


def db():
    return st.session_state["db"]


def user() -> dict:
    return st.session_state["user"]


def try_action(func, *args, success: str | None = None, rerun: bool = False, **kwargs):
    """Run a database action; show the trigger/constraint message on failure.

    With rerun=True the page reloads after success and the message is shown
    as a "flash" on the next run (otherwise it would vanish with the rerun).
    """
    try:
        result = func(*args, **kwargs)
    except LibraryError as err:
        st.error(f"⛔ {err}")
        return None
    message = None
    if success:
        message = success.format(result=result) if "{result}" in success else success
    if rerun:
        if message:
            st.session_state["flash"] = message
        st.rerun()
    if message:
        st.success(message)
    return result if result is not None else True


def show_flash() -> None:
    message = st.session_state.pop("flash", None)
    if message:
        st.success(message, icon="✅")


def money(value) -> str:
    return f"₹{float(value or 0):,.2f}"


def table(df: pd.DataFrame, **kwargs) -> None:
    if df is None or df.empty:
        st.info("Nothing to show.")
        return
    st.dataframe(df, hide_index=True, use_container_width=True, **kwargs)


def bar_chart(df: pd.DataFrame, category: str, value: str, title: str,
              value_title: str, horizontal: bool = True, height: int = 320) -> None:
    """Single-series bar chart with a hover tooltip and a table view."""
    st.markdown(f"**{title}**")
    if df.empty:
        st.info("No data yet.")
        return
    base = alt.Chart(df)
    if horizontal:
        chart = base.mark_bar(color=BLUE, cornerRadiusEnd=4, height={"band": 0.7}).encode(
            y=alt.Y(f"{category}:N", sort="-x", title=None, axis=alt.Axis(labelLimit=220)),
            x=alt.X(f"{value}:Q", title=value_title, axis=alt.Axis(grid=True, tickMinStep=1)),
            tooltip=[alt.Tooltip(f"{category}:N"), alt.Tooltip(f"{value}:Q", title=value_title)],
        )
    else:
        chart = base.mark_bar(color=BLUE, cornerRadiusEnd=4, width={"band": 0.7}).encode(
            x=alt.X(f"{category}:O", title=None, axis=alt.Axis(labelAngle=0)),
            y=alt.Y(f"{value}:Q", title=value_title, axis=alt.Axis(grid=True, tickMinStep=1)),
            tooltip=[alt.Tooltip(f"{category}:O"), alt.Tooltip(f"{value}:Q", title=value_title)],
        )
    chart = chart.properties(height=height).configure_axis(
        labelColor=TEXT_SECONDARY, titleColor=TEXT_SECONDARY, gridOpacity=0.35, domain=False
    ).configure_view(strokeWidth=0)
    st.altair_chart(chart, use_container_width=True)
    with st.expander("Show as table"):
        table(df[[category, value]])


def due_badge(days_left: int) -> str:
    if days_left < 0:
        return f"🔴 Overdue by {-days_left} day{'s' if days_left != -1 else ''}"
    if days_left == 0:
        return "🟠 Due today"
    if days_left <= 3:
        return f"🟡 Due in {days_left} day{'s' if days_left != 1 else ''}"
    return f"🟢 {days_left} days left"


def recommendation_cards(recs: pd.DataFrame, columns: int = 3) -> None:
    if recs.empty:
        st.info("Borrow a few books and recommendations will appear here.")
        return
    cols = st.columns(columns)
    for i, rec in enumerate(recs.itertuples()):
        with cols[i % columns].container(border=True):
            st.markdown(f"**{rec.title}**")
            st.caption(f"{rec.author} · {rec.genre}")
            st.write(f"💡 {rec.reason}")
            if rec.available_copies > 0:
                st.write(f"✅ {rec.available_copies} on the shelf")
            else:
                st.write("⏳ All copies on loan")
