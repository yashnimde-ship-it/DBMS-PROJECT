# Data Cleaning Report

_Generated automatically by `scripts/clean_data.py`. Do not edit by hand._

**Source:** synthetic records produced by `scripts/generate_raw_data.py` (fixed random seed `2026`, fully reproducible). The raw files deliberately contain duplicates, formatting noise and missing values so that this cleaning step has real work to do.

| Table | Raw rows | Clean rows | Removed |
|---|---:|---:|---:|
| authors | 45 | 40 | 5 |
| books | 128 | 120 | 8 |
| members | 87 | 80 | 7 |

## Authors

| Rule | Rows affected |
|---|---:|
| Dropped: missing first or last name | 1 |
| Dropped: duplicate author (same name after trimming/case fix) | 4 |
| Missing nationality kept as NULL | 3 |
| Missing birth year kept as NULL | 2 |

## Books

| Rule | Rows affected |
|---|---:|
| Fixed: ISBN written with hyphens/spaces | 6 |
| Dropped: ISBN missing or not 13 digits | 1 |
| Dropped: missing title | 1 |
| Dropped: duplicate ISBN | 6 |
| Filled: missing genre -> 'General' | 5 |
| Missing publisher kept as NULL | 4 |
| Fixed: publish year outside 1450-2025 -> NULL | 3 |
| Dropped: author not found in authors table | 0 |

## Members

| Rule | Rows affected |
|---|---:|
| Dropped: e-mail missing or invalid | 2 |
| Fixed: e-mail converted to lower case | 5 |
| Dropped: invalid membership date | 0 |
| Dropped: duplicate member (same e-mail) | 5 |
| Fixed: phone number reformatted to 10 digits | 8 |
| Missing phone kept as NULL | 6 |
