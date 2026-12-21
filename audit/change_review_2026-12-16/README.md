# Release review: front-page redesign (PR #3), 2026-12-16

Before/after review required by Data Change Protocol rule 12, run against what is live now.

- Old: `app.py` and `nuclear_reactors.db` from `origin/main` (9235c5b, deployed).
- New: branch `front-page-redesign` (55c23a7 + this commit). The database file is byte-identical to main; only the code changed.
- Command: `python scripts/compare_site_versions.py --old-app old_app.py --old-db old.db --new-db nuclear_reactors.db`
- Result: 1,385 endpoints compared. 298,319 values differ, but 257,936 of those are new fields that did not exist before (plant `series`, `cf_by_year`, `fields`, extra unit columns). **40,383 values actually change**, all from the rule changes Madi made below. Full `changes.tsv` (47 MB) is not committed; rerun the command to regenerate it.

## What changes, and why

| Change | Values | Rule (Madi, 2026-12-15) |
|---|---|---|
| Capacity factor per reactor-year | ~19,500 | Net generation / (net capacity x hours in operation), counted from commercial operation as in IAEA PRIS (Madi, 2026-12-16; see below). Was gross capacity over the calendar year. |
| Capacity used for that (`effective_capacity_mw`) | 19,494 | Net capacity at that year (from `capacity_changes`, else `net_capacity_mw`). |
| Lifetime capacity factor (reactor and plant pages) | 638 + 638 | Same rule, capacity-weighted. Median change +6.0 points. |
| Average age (stats history, owners, countries, suppliers, technologies) | 144 | Capacity-weighted. World average today 33.1 -> 32.2 years. |

Largest lifetime moves are units with a big gross/net gap: Lingen 1 (268 gross / 183 net) 40.8 -> 69.4%, Aktau 1 (90/52) 33.6 -> 58.1%, Armenian 1, Hinkley Point B 1-2, Windscale AGR. See `lifetime_capacity_factor_changes.tsv`.

## Industry convention (independent methods review, 2026-12-16)
A fresh-context reviewer checked IAEA PRIS, EIA, NRC, WNA and WANO definitions (`methodology_report.md`, sources inside). Net generation over net capacity is the standard (PRIS "load factor", EIA capacity factor); gross appears only in some national statistics. Lifetime/fleet figures are ratios of totals (EIA, WNA), not averages of annual values. PRIS counts from commercial operation to leave out trial operation, so Madi chose to follow IAEA (`CF_START_SQL` in app.py). Generation is annual here, so the year that mixes trial and commercial operation is left out and counting starts on 1 January after commercial operation (or at grid connection when there is no separate commercial-operation date). Small values above 100% are accepted, as in PRIS and WNA; large ones point to a stale capacity.

## For Griffin to decide

1. **121 reactor-years above 105%** under the net rule (42 reactors), in `capacity_factor_over_105.tsv`. Worst: Wolsong 3-4 (lifetime 100.7% for Wolsong 4 with 569 MW net), Hunterston B, Hinkley Point B, Heysham A, Balakovo. These look like net capacities in the DB that are too low, or missing net uprate history in `capacity_changes`. The fix is a sourced migration (NRC > WNA > PRIS), not a formula change. Ship before or after?
2. **Kuosheng 1-2 (Taiwan) have no net capacity**, so their capacity factor goes blank (67 reactor-years). Needs a sourced net capacity.
3. Sources policy R18-R22 in `guides/data-rules.md`.
4. Country pages removed: `/country/<name>` now opens the front page with that country's panel.

## Independent data audit (2026-12-16)
A fresh-context reviewer checked 27 reactors (largest movers, most years above 105%, Kuosheng) against PRIS and WNA, with a URL for every value (`data_audit_report.md`). Findings:
- Net basis is right, but holding **today's** net capacity for every year is not: for derated units (UK AGRs, Wolsong 3-4, Lingen, Aktau, Windscale, Chinon A2) PRIS's rating was higher earlier. Recomputed with PRIS's year-by-year reference unit power, 9 of 10 lifetime values match PRIS within ~1 point (Lingen 1: old 40.8, new 69.4, with history 51.6, PRIS 51.2). Only 56 of 669 grid-connected reactors have any net history in `capacity_changes`.
- Fix: a sourced migration loading PRIS year-by-year ratings into `capacity_changes` (WNA pages carry the series). Bruce 2's 2012 row (734) overrides the correct 817; needs the 2015-2024 steps.
- **Zero-output years have no generation row**, so the ratio-of-totals leaves them out (Sendai 1 2012-14, Takahama 3 2013-15, Shika 2 2007, Heysham A1 2008, Hunterston B 1978-79/2019, Kuosheng 2 2017). PRIS counts them as 0. Fix: sourced zero rows. Hinkley Point B-2 1978 is missing (PRIS 1,396.5 GWh).
- Real output above rating, not errors: Balakovo 1/4, Sendai 1, Takahama 3 (PRIS also shows 105-108%).
- Kuosheng 1-2: net 985 MWe (PRIS, WNA); thermal 2894 not 3001; Kuosheng 1 shutdown 2021-07-01 here vs 2021-12-28 in PRIS/WNA.
- Other values: Calder Hall 1 net 50 not 49; gross Wolsong 1 683, Wolsong 3 624, Wolsong 4 589, Bruce 2 880. Fangchenggang 4 net (1000 PRIS vs 1105 WNA) and 2025 generation unresolved.
- The partial-year blow-ups (Wolsong 1 1982, Khmelnytskyi 1 1987) are gone since counting starts after commercial operation.

## Map locations (Madi/Griffin, 2026-12-16)

The new map uses the same coordinates as the current site: `reactors.latitude/longitude` (Wikipedia GeoData), unchanged in this release. The front page draws one dot per plant at the mean of its units; every unit is within 0.07 km of its dot (Indian Point is the largest gap). `site_consistency.py` now checks this (`map: every plant dot within 0.5 km`). The only visible difference from the Leaflet map: plants that share a coordinate (Qinshan 1-3, Kori/Saeul/Shin-Kori, Chinon A/B) were one marker there and are separate, overlapping dots here.

## Not yet done

- Fresh-context agent review of the largest changes (rule 12). The movers above are explained by the gross/net gap, but nobody independent has checked them.
- The headless-Chrome part of `site_consistency.py` (could not run in the sandbox). The deploy workflow runs it.
