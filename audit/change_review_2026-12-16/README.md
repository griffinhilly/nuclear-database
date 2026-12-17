# Release review: front-page redesign (PR #3), 2026-12-16

Before/after review required by Data Change Protocol rule 12, run against what is live now.

- Old: `app.py` and `nuclear_reactors.db` from `origin/main` (9235c5b, deployed).
- New: branch `front-page-redesign` (55c23a7 + this commit). The database file is byte-identical to main; only the code changed.
- Command: `python scripts/compare_site_versions.py --old-app old_app.py --old-db old.db --new-db nuclear_reactors.db`
- Result: 1,385 endpoints compared. 298,652 values differ, but 258,274 of those are new fields that did not exist before (plant `series`, `cf_by_year`, `fields`, extra unit columns). **40,378 values actually change**, all from the two rule changes Madi made below. Full `changes.tsv` (47 MB) is not committed; rerun the command to regenerate it.

## What changes, and why

| Change | Values | Rule (Madi, 2026-12-15) |
|---|---|---|
| Capacity factor per reactor-year | 19,464 | Net generation / (net capacity x hours in operation). Was gross capacity over the calendar year. |
| Capacity used for that (`effective_capacity_mw`) | 19,494 | Net capacity at that year (from `capacity_changes`, else `net_capacity_mw`). |
| Lifetime capacity factor (reactor and plant pages) | 638 + 638 | Same rule, capacity-weighted. Median change +5.4 points. |
| Average age (stats history, owners, countries, suppliers, technologies) | 144 | Capacity-weighted. World average today 33.1 -> 32.2 years. |

Largest lifetime moves are units with a big gross/net gap: Lingen 1 (268 gross / 183 net) 40.8 -> 69.4%, Aktau 1 (90/52) 33.6 -> 58.1%, Armenian 1, Hinkley Point B 1-2, Windscale AGR. See `lifetime_capacity_factor_changes.tsv`.

## For Griffin to decide

1. **124 reactor-years above 105%** under the net rule (45 reactors), in `capacity_factor_over_105.tsv`. Worst: Wolsong 3-4 (lifetime 100.7% for Wolsong 4 with 569 MW net), Hunterston B, Hinkley Point B, Heysham A, Balakovo. These look like net capacities in the DB that are too low, or missing net uprate history in `capacity_changes`. The fix is a sourced migration (NRC > WNA > PRIS), not a formula change. Ship before or after?
2. **Kuosheng 1-2 (Taiwan) have no net capacity**, so their capacity factor goes blank (67 reactor-years). Needs a sourced net capacity.
3. Sources policy R18-R22 in `guides/data-rules.md`.
4. Country pages removed: `/country/<name>` now opens the front page with that country's panel.

## Map locations (Madi/Griffin, 2026-12-16)

The new map uses the same coordinates as the current site: `reactors.latitude/longitude` (Wikipedia GeoData), unchanged in this release. The front page draws one dot per plant at the mean of its units; every unit is within 0.07 km of its dot (Indian Point is the largest gap). `site_consistency.py` now checks this (`map: every plant dot within 0.5 km`). The only visible difference from the Leaflet map: plants that share a coordinate (Qinshan 1-3, Kori/Saeul/Shin-Kori, Chinon A/B) were one marker there and are separate, overlapping dots here.

## Not yet done

- Fresh-context agent review of the largest changes (rule 12). The movers above are explained by the gross/net gap, but nobody independent has checked them.
- The headless-Chrome part of `site_consistency.py` (could not run in the sandbox). The deploy workflow runs it.
