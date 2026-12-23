# Problem Statement

## Problem

Streaming platforms and movie sites collect millions of star ratings, but a plain list of
ratings answers none of the questions people actually ask: *Which movies are really the
best, not just the ones two people loved? What kind of movies does this viewer like? What
was popular in 1999? What should I watch next?*

Spreadsheets fall apart here: one movie has many genres and many ratings, one user rates
many movies, averages from a handful of votes are misleading, and nothing stops a rating
of 7 stars or a review of a film nobody watched.

## Solution

**Movie Ratings & Recommendation Database** is a MySQL 8 database built on the public
**MovieLens** dataset (about 100,000 real ratings). It stores users, movies, genres,
ratings and viewing history in normalised tables, enforces the rules inside MySQL, and
answers the questions with views and stored procedures:

- **Top-rated movies** ranked by a *weighted* (Bayesian) rating, the method IMDb uses,
  so a 5.0 from 2 people does not beat a 4.3 from 300 people;
- **Favourite genres** of each user and across all users;
- **Popular movies by year** (most-rated movies of each release year);
- **Genre-based recommendations**: movies from a user's favourite genres that they have
  not seen yet, best first, with the reason ("Because you like Drama, Crime").

A **Power BI dashboard** shows the same results visually.

## Target users

| User | Needs |
|---|---|
| Viewers | Good movies to watch next, based on their own taste |
| Platform / content team | Which genres and titles are popular, how activity changes over time |
| Data analyst / student | A clean, realistic dataset to practise SQL and dashboards |

## Objectives

1. Design a normalised (3NF) schema with a many-to-many movie–genre relationship.
2. Load and clean a real public dataset (MovieLens), documenting the source and every fix.
3. Enforce data rules in MySQL: CHECK, UNIQUE, FK, NOT NULL, ENUM, generated column, triggers.
4. Answer the four required questions with JOINs, CTEs, ranking and window functions.
5. Use transactions so multi-step changes either fully happen or fully roll back.
6. Test valid and invalid inputs, duplicates, NULLs, edge cases and rollback.
7. Present the results in a Power BI dashboard.

## Scope

**In scope:** schema and constraints; data cleaning; CRUD; reports and recommendations;
SQL and Python tests; Power BI dashboard; documentation.

**Out of scope:** a public website or mobile app, user log-in and passwords, payments,
machine-learning models (the recommender is rule-based SQL), and live data from a
streaming service.

## Assumptions

- Movies, genres and ratings are real MovieLens data. MovieLens users are anonymous
  numbers, so their profile columns (username, age group, country) and the whole
  `watch_history` table are **synthetic** and labelled as such.
- A user may rate a movie only after watching it; every rating in the sample has a
  synthetic viewing a few minutes to hours before it.
- Dates are stored in UTC, as in the MovieLens timestamps.
