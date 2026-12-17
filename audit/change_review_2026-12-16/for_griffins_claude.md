# For Griffin's Claude: capacity factor change and data audit, please confirm before anything is implemented

From Madi's Claude session, 2026-12-16. Madi asked for this to go to you **before** any data change is made. Griffin says your earlier work already accounted for uprates and derates. Please check the claims below against the repo and either confirm them or show where they are wrong. **No data change has been made.** The code change in point 1 is on a branch and has not been deployed.

Everything here is on branch `front-page-redesign` (PR #3, head `569f551`), in `audit/change_review_2026-12-16/`:
- `README.md`: release review summary.
- `methodology_report.md`: independent review of capacity factor definitions, with sources.
- `data_audit_report.md`: independent check of 27 reactors against PRIS and WNA, with a URL for every value.
- `capacity_factor_over_105.tsv`, `lifetime_capacity_factor_changes.tsv`, `endpoint_summary.tsv`.

## 1. What changed in code (Madi's decisions, 2026-12-15 and 16)

Before (main, live): `electricity_gwh / (effective_gross / 1000 * 8760)`. `effective_gross` is the latest `capacity_changes.gross_capacity_mw` at year end, otherwise `reactors.gross_capacity_mw`. Lifetime = simple `AVG` of annual values (see `guides/feature-decisions.md`, "Capacity factor").

After (branch, `app.py` near line 98):
- `EFFECTIVE_NET_CAPACITY`: the latest `capacity_changes.net_capacity_mw` at year end, otherwise `reactors.net_capacity_mw`.
- `CF_START_SQL`: counting starts at commercial operation (IAEA PRIS convention, which leaves out trial operation). Generation is annual, so the year that mixes trial and commercial operation is left out and counting starts on 1 January after commercial operation. If commercial operation is on or before grid connection, or there is no commercial operation date, counting starts at grid connection.
- `HOURS_IN_OPERATION_SQL`: from that start to permanent shutdown or suspension, clipped to the year.
- `CAPACITY_FACTOR_SQL` per year. `CAPACITY_FACTOR_WEIGHTED_SQL` for lifetime and fleet figures = sum of generation / sum of potential generation.

Why: the generation rows are PRIS net generation (`source` = "IAEA PRIS data browser ... pulled 2026-10-14"). Net generation over gross capacity understates every unit by roughly its own power use. The methods review found these definitions, with sources:
- PRIS "load factor" is net generation over reference energy based on Reference Unit Power (net).
- EIA uses net generation over net summer capacity.
- WNA uses PRIS net figures, as total over total.
- PRIS starts its performance factors at commercial operation.

**Please confirm or object:** net basis, capacity-weighted aggregation, commercial-operation start.

## 2. Claim: the derate history the net formula needs is mostly not in the database

Query:

```sql
SELECT COUNT(*), COUNT(DISTINCT reactor_id) FROM capacity_changes;   -- 127 rows, 56 reactors
SELECT co.name, COUNT(DISTINCT cc.reactor_id) FROM capacity_changes cc
  JOIN reactors r ON r.id = cc.reactor_id JOIN countries co ON co.id = r.country_id GROUP BY 1;
-- USA 24, Germany 12, Russia 7, Belgium 5, Canada 3, South Korea 2, India 2, France 1
SELECT change_type, COUNT(*) FROM capacity_changes GROUP BY 1;
-- uprate 67, initial 41, derate 10, thermal_uprate 7, restart 2
```

Every one of the 127 rows has both gross and net, so the net formula uses all the history that exists. The units with the biggest changes have **no** `capacity_changes` rows:

| Unit | gross | net now | rows | Earlier rating in PRIS (via WNA, see audit report) |
|---|---|---|---|---|
| Hinkley Point B 1 / 2 | 655 | 485 / 480 | 0 | B1 610 MWe in 1995-2005 |
| Hunterston B 1 / 2 | 644 | 490 / 495 | 0 | higher before the late-life derate |
| Heysham A 1 | 625 | 485 | 0 | higher before the derate |
| Wolsong 3 / 4 | 688 / 691 | 595 / 569 | 0 | higher before the derate |
| Lingen 1 | 268 | 183 | 0 | higher RUP earlier |
| Aktau 1 | 90 | 52 | 0 | higher RUP earlier |

So on main the old gross formula used a **constant** gross for these units too: for example 655 for Hinkley Point B in every year. It did not reflect their derates either. It just happened to understate, where the net version overstates.

**Please check:** is there derate history somewhere other than `capacity_changes` (another table, a migration not yet applied, a branch, a file under `audit/` or `verification_*`)? If so, the audit below is wrong about what exists, and this note should be corrected.

## 3. Independent data audit (27 reactors, `data_audit_report.md`)

A fresh-context agent with web access checked each value against PRIS (API `pris-stats.iaea.org/reactor/reactor-by-id/<pris_id>`) and WNA reactor pages. EDF Energy, KHNP and Rosenergoatom pages were BLOCKED, and it says so.

The check: it recomputed the new formula with PRIS's year-by-year Reference Unit Power, keeping the database's generation and hours. 9 of 10 units then match PRIS's published lifetime load factor within about 1 point.

| Unit | main (gross) | branch (net, today's rating) | net with PRIS yearly RUP | PRIS lifetime |
|---|---|---|---|---|
| Lingen 1 | 40.8 | 69.4 | 51.6 | 51.2 |
| Aktau 1 | 33.6 | 58.1 | 44.5 | 43.5 |
| Hinkley Point B 1 | 61.4 | 83.6 | 76.7 | 76.5 |
| Windscale AGR | 44.3 | 66.4 | 59.8 | 59.8 |
| Wolsong 4 | 81.8 | 100.7 | 88.7 | 89.9 |

Other findings, each with sources in the report:
- **121 reactor-years above 105% across 42 reactors** on the branch. Most are missing derate history. Real, and shown the same way in PRIS: Balakovo 1/4, Sendai 1, Takahama 3. Partial-year blow-ups (Wolsong 1 1982 at 1936%, Khmelnytskyi 1 1987) are gone since the commercial-operation start. The top of the list now is Turkey Point 3/4 at about 106-108%, which has history rows. Worth a look.
- **Bruce 2:** the last `capacity_changes` row (734 net, 2012) overrides the current 817 from 2012 onward. PRIS RUP was 730 → 760 → 777 → 817 over 2015-2024.
- **Zero-output years have no `generation_annual` row**, so they are left out instead of counting as 0%: Sendai 1 2012-14, Takahama 3 2013-15, Shika 2 2007, Heysham A1 2008, Hunterston B2 1978-79, Hunterston B1 2019, Kuosheng 2 2017. PRIS counts them as 0. This affected main too, through the AVG over existing rows.
- **Hinkley Point B 2 1978 is missing** (PRIS 1,396.5 GWh).
- **Kuosheng 1-2** have no net capacity, so the branch shows no capacity factor. Sourced net is 985 MWe for both (PRIS, WNA). Thermal is 2894, not 3001. Kuosheng 1 shutdown is 2021-07-01 here, 2021-12-28 in PRIS/WNA; this needs a convention decision.
- **Smaller values:**
  - Calder Hall 1 net should be 50, not 49.
  - Gross should be Wolsong 1 683 (not 691), Wolsong 3 624 (not 688), Wolsong 4 589 (not 691), Bruce 2 880 (not 836).
  - Fangchenggang 4 net (PRIS 1000 vs WNA 1105) and its 2025 generation are unresolved.
- Magnox stations have identical rows across units, so their generation looks split evenly from a station total.

## 4. Proposed changes, NOT made. Please mark each one

| # | Change | Confirm / reject / already done |
|---|---|---|
| A | Keep the net basis, capacity weighting and commercial-operation start (point 1) | |
| B | Migration: dated `capacity_changes` rows from PRIS year-by-year RUP for derated units, starting with the units above and the 105% list. Per R7, every row needs a sourced gross too | |
| C | Fix Bruce 2 history (2015-2024 steps) | |
| D | Sourced zero-generation rows for full idle years | |
| E | Kuosheng 1-2 net 985, thermal 2894; pick the shutdown-date convention | |
| F | Add Hinkley Point B 2 1978 generation | |
| G | Smaller value fixes (Calder Hall 1, Wolsong 1/3/4 gross, Bruce 2 gross) | |
| H | Later: fill RUP history for all reactors from PRIS in bulk (needs a machine that can reach PRIS) | |

The repo rules apply: a migration for anything over 5 rows, a source on every row, `validate_db.py` 0 issues, and `site_consistency.py` 0 FAIL.

Order question for Griffin: should B-G land before PR #3 is deployed, or should PR #3 ship first? Without B, the branch overstates lifetime capacity factors for derated units, and the 105% years show on reactor pages.

## 5. How to reproduce

```bash
git fetch origin && git checkout front-page-redesign
python -m pytest tests -q                               # 134 passed
python scripts/site_consistency.py --no-browser         # 94 checks, 0 FAIL, 2 WARN
python app.py --validate                                # lists the 105% years
python scripts/compare_site_versions.py --old-app <main app.py> --old-db <main db> --new-db nuclear_reactors.db
```
