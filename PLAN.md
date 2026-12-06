# Nuclear Database — Plan

## Current State

Dec 5, 2026 (session 8337dc49: pre-Noah check, 042 live, 043 built, source map, year-in-review research). Before that: Nov 27 (second-check push, ~750 agents), Nov 20, Nov 15. Swept bullets: `PLAN_current_state_archive_2026-12.md` (Nov 13-29 audit pushes, 040-041 release, Dec 5 detail), `PLAN_current_state_archive_2026-11.md`, `..._2026-10.md`, `..._2026-07.md`. Launch plumbing (live Oct 17, 3819799): CLAUDE.md "Launch plumbing".

- **RELEASE: launch fixes + 043 LIVE since 2026-12-06 (commit e762bd0, pushed; deployed by Griffin from his MacBook Pro, fresh clone).** Live checks: 24/24 requests serve the new release (/api/reactors/496 has decommissioning_company, operator BNFL; /model/Natrium = 404 explained page listing Kemmerer); Chrome render of /reactor/496 shows the Decommissioning company line; /api/stats 749/421/407.5 GW/80/26. Live sweep: 1,551/1,551 sitemap pages 200 (`audit/launch_2026-12/sweep_live_after_e762bd0.txt`). Per-machine check not done (machine ids need flyctl). History of the day: Griffin approved "ship launch fixes and 043" + "log 040-041, park 040b" and confirmed. Done: backup `nuclear_reactors.db.bak-pre043-20261206`; 043 applied (74 stmts, 73 rows, 0 mismatches; live DB = tested copy); 040/041/043 logged in `_migrations`; 040b parked as `migrations/040b_vendor_fixes_model_adjudicated.sql.parked`; 043 rollback moved to `migrations/rollback/`. Checks on the candidate: 134 tests, gate 82/0/3 with Chrome, validator 19 (= live), compare 841 values all from 043. **Deploy BLOCKED**: Smart App Control now blocks `flyctl.exe.old` (since 10:34). Live site still = 6b2eb22 (042). Griffin deployed from the Mac instead (Homebrew no longer supports Intel Macs; Fly's own installer works: `curl -L https://fly.io/install.sh | sh`, then `~/.fly/bin/flyctl`; Fly login = his personal Gmail, not the REG account). After deploy: check 3 machines /api/stats, /reactor/496 decommissioning line, /model/Natrium explained 404, re-run the 1,548-page sweep; then commit docs. Griffin (Dec 6): deploy this release ONCE from his MacBook Pro (fresh clone + `fly deploy --remote-only`); the desktop has no SSH key on the Mac.
- **Next, after this release (Griffin, Dec 6)**: (1) **GitHub Actions deploy** (manual trigger, Fly deploy credential as a repo secret) so deploys stop depending on this PC and **Madi can deploy from her own Mac and Claude**; she wants to run the site herself after launch. (2) **Madi managing the REG website from her computer** (her Claude; separate from this repo; no REG-website project exists under ~/Projects/reg yet). Handoff docs for Madi's Claude are part of (1).
- **RELEASE: 042 LIVE since 2026-12-05 (commit 6b2eb22, pushed; deployed from a clean worktree; all 3 machines /api/stats = 749 reactors, 421 operating, 407.5 GW gross, 80 UC, 26 suspended; data date reads December 2026).** 38 one-row statements from the 2026 events census (`audit/launch_2026-12/`: events_2026.*, 042_report.md, 042_rows.psv, 042_verify.*). Applied statement by statement (38/38 hit 1 row), logged in `_migrations` (040-041 still NOT logged; run.py would re-run them and apply draft 040b). Backup `nuclear_reactors.db.bak-pre042-20261205`. Checks: validator 19 (unchanged), consistency 84/0/3 (--no-browser; 2.5 GB free), tests 134 pass, browser spot-check of homepage and /plant/Kori. Held: Saeul 3 -> Operational (no sourced grid date), Tianwan 7 criticality day, Kursk II-3 start, Linglong HOT_TESTS, Jizzakh (planned). Kemmerer = planned row (likelihood High: the builder agent's judgment; Griffin approved 042 without ruling on it).
- **WAITING ON GRIFFIN (Dec 5 asks; review page `review/2026-12-05-pre-noah-check.html` = artifact 7Uf7nVG23Wnk2edE2M1hjF, "What I need from you")**: (1) **apply and deploy 043** — `migrations/043_rule_settled_fixes.sql.draft` (74 stmts: ALTER adds reactors.decommissioning_company + 67 verified seeds; Chapelcross 1-4 operator BNFL; Aktau 1 supplier OKBM; Saxton 1 FC 1962-04-13), rollback `migrations/043_rollback_by_rule.sql.draft` (blocks R2/R3/R9/R2-schema, tested), code `audit/launch_2026-12/043/043_code.patch` (worktree ../ndb-043); report `audit/launch_2026-12/043/043_report.md`. Only 35 of 118 confirmed fixes were waiting (83 live), not 53; 26 held. If "ship launch fixes" too: ship those first, 043 patch on top. (2) **gaps as recommended** (043 report section 10 + Taiwan country rule). (3) Year-in-review card "Closure dates pushed back in 2026", lead "about 1 in 5 homes" (`audit/launch_2026-12/reversals.md` section 8). (4) **sources as recommended**: 6 decisions to reach "a source behind every served value" (`audit/provenance_2026-12/coverage.md`; 41,840 values, 86.4% sourced, plan ~6,800 agent-min with prose cut). Incl. the full quote re-fetch (permission classifier BLOCKED my request; do not re-route) and fixing internal audit notes shown as spec-card source on 654 reactor pages. (5) premortem? (6) usage: "go to 50%" = 50 points or meter stops at 50%? (7) log 040-041 + park 040b (run.py would re-run 040/041 and apply 040b). (8) Noah note sent? Griffin chose mid-December for the year in review; cut "long and short" and "your country".
- **Next session, first (wrap review, Dec 5)**: (a) build the audit-note fix: 654 reactor pages show internal notes such as "nulled 2026-07 spec pass (unverifiable)" as the spec-card source line (`design_series_specs.source`, 104 series; plan row P20 in `audit/provenance_2026-12/coverage.md`); (b) build the questions list for Noah and Dirk that the drafted note promises ("I'll send those separately"): Saeul 3 grid date, 040b's 24 supply-chain values and 4 turbine suppliers needing attestation (rule 8), BN-600/800 supplier (R3), which operator when several ran a unit, Cernavoda 1 first-criticality year; (c) after any release, re-run the 1,548-page sweep on the live site; run the consistency gate in a HEAD worktree, not the main working tree (the Nov 6 code there is not live: /model/Natrium is a 200 "Model not found" soft 404 on live). Re-check on HEAD code after 042: 78 PASS / 0 FAIL / 3 WARN (`audit/launch_2026-12/042_consistency_HEAD_code.txt`).
- **Data fixes queued for 044 (draft after 043)**: Borssele planned_retirement 2033 is stale (cap removed 22 Sep 2026; projection retires it in 2033) · 20 capacities 1 MW off PRIS (census accepted as rounding; R5 says PRIS) · Heysham 1/Hartlepool commercial_operation all 1989-04-01 (placeholder?) · Kuosheng 1-2 net MW NULL · Haiyang 3 expected 2026 stale · Saeul 3 -> Operational once a grid date is sourced (Noah may know) · 4 turbine-supplier fixes need whitelist entries · R7 first capacity rows for 8 units · operating-era owners for 41 shut-down units (R2, list `push_2026-11-27/rules/r2_needs_operating_era.psv`) · 8 decommissioning-company seeds held on failed page loads (Sogin x4, Chooz-A, Novovoronezh 1-1/1-2, Agesta). Also re-check the Nov 14 normalizer list ("Open data issues" in `PLAN_current_state_archive_2026-12.md`; some fixed by 041/042, e.g. Kursk II-3 held, Linglong held). Before the year in review launches: re-check Sizewell B contract status and the Belgian takeover (deadline 12 Dec), and second-check every card number.
- **Pre-launch fixes — ALL DONE + TESTED locally Nov 6, NOT committed or deployed.** Review page `review/2026-11-06-launch-fixes.html` (rounds 1-2; round 3 = explained 404s, not yet on the page). **To ship:** `git apply --cached review/2026-11-06-launch-fixes-app.patch` (all Nov 6 app.py changes vs HEAD 3819799, without the chart prototype; checked Nov 9: 132 tests pass on HEAD + patch), then stage `templates/error.html`, `templates/contributions.html`, `scripts/site_consistency.py`, `scripts/review_submissions.py`, `tests/`. What changed: safe `/contributions` links; branded 404 for unknown subjects on all 10 detail page types; explained 404 ("No page yet", neutral wording) for the 26 in-site links to subjects with no page; 64 KB request cap; submit limit 10/hour per IP shared across workers (still per machine); API limit 600/min per IP; `SUBMISSION_ALERT=log` switch (off); `review_submissions.py erase|check`; robots allows `/embed/`. Tests 132 pass; site check 83 PASS / 0 FAIL / 4 WARN. Nov 9 wrap review: removed "yet" from the explained 404s (it implied reactors will come; label now "No dedicated page", "yet" is a banned word in the test), cancelled projects say "construction cancelled" not "planned"; Griffin has not yet seen the round-3 wording (screenshots `review/404-poland.png`, `review/404-hualong.png`, re-shot Nov 9). Accept → publish ran end to end locally, never live. Details: archive_2026-11.
- **Before launch — waiting on Griffin**: (1) **REG address**: which subdomain + who manages REG DNS → `flyctl.exe.old certs add <domain>`, DNS record by the owner, set `SITE_URL`, redirect fly.dev. (2) **Madi's Explore feedback** (page she saw: `review/2026-10-15-explore-for-madi.html`) — Griffin has it, not pasted. (3) **Neutrality scope**: REG-FACTS now says published REG products take no position on nuclear (Madi, via Griffin, Nov 6), but MEMORY.md Decisions records REG arguing some German/Belgian units should restart — confirm what the rule covers. (4) **Brand font**: Madi's web-font files; until then the homepage chart source line renders squeezed in the fallback font.
- **Next up** (unranked, Griffin picks; research is usage-heavy): "data batch 1" from the source survey (`review/2026-10-15-data-sources.html`: PRIS unused columns, GEM tracker cross-check, 4 status feeds, EIA-860) · alternatives "SMR page" / "cost page" / "browser pass" (8 unverified sources) · median forecast line (vendor slip record, `audit/projection/slip_track_record_*`) · Noah/Dirk Route A/B + the 593-item vendor consult package (`verification_2026-07/noah_dirk_consult_2026-07.md`, re-check NSSS-vs-fabricator false positives first) · Nucleopedia export when Dirk sends it · viz prototype (`/charts/nuclear-by-country`) → Madi · 648 unverified spec residue rows · backlog in the archive.
- **Working rules**: repo is PUBLIC — `review/`, `audit/`, `docs/` are git-excluded; Madi's views of Noah/Dirk stay out of public files. Uncommitted by design: chart prototype in app.py (`country_year_series()` + `/charts/nuclear-by-country`) and `templates/chart_country.html` — stage app.py without it. Deploy from a HEAD worktree with `~/.fly/bin/flyctl.exe.old` (CLAUDE.md).

## Completed

### Core App
- Flask app with SQLite backend (739 reactors, 39 countries)
- Dashboard with stat cards, charts, Leaflet map, data tables
- 9 detail pages: reactor, plant, country, technology, status, model, supplier, owner, containment
- Sources & Methodology page (`/sources`) with coded references
- All links flow through plant pages (map markers -> plant -> reactor)
- Generation data backfill (94% coverage for 2024)
- Visual design refresh (light theme, modern cards/typography)

### Data Audit (Mar 2026)
- Country-by-country IAEA PRIS alignment — all 31 nuclear countries verified
- Added "Suspended" status (22 reactors, mostly post-Fukushima Japan)
- Added 41 missing under-construction reactors (28 -> 66)
- Cleaned planned_reactors table (removed UC duplicates, 122 entries)
- Added coordinates for all 733 reactors (zero missing)
- Fixed Germany, Belgium, Japan, Russia, Canada, USA, France, Pakistan, India, China status errors

### Coordinate & Name Verification (Mar 12, 2026)
- 19 plant name corrections (46 reactors): umlauts, transliterations, misspellings, official names, diacritics
- Chinese data overhaul: Shidaowan rebuilt, 37 reactors fixed, 4 new reactors added (733 total)
- Multi-phase coordinate verification: 137 auto-fixes + 28 manual + 8 user-verified + 10 unmatched + 74 Wikidata-adopted + 100 Wikipedia GeoData scraped
- Wikipedia GeoData established as gold standard for all coordinates
- EL-4 renamed to Brennilis

### Map & Charts
- Map status filter toggles (All/Operational/UC/Suspended/Shutdown)
- Map shows plant names with all reactors per plant in popup
- Marker color reflects best status at plant
- Generation chart: annual nuclear share of global electricity (1970-2024)
- Source annotations on all charts

### Deployment
- Fly.io deployment (3 VMs, ord region, persistent volumes)
- Auto DB sync on deploy via start.sh
- GitHub remote at griffinhilly/nuclear-database

### Design Lineages (Mar 11-12, 2026)
- All 739 reactors have `design_series` (100% coverage)
- `design_lineages` table: 24 families with slug, description, origin country, designer, technology type
- `design_series_info` table: 123 series with lineage FK, generation order/label, capacity, year, predecessor, description
- Lineage listing page (`/lineages`) — overview of all 24 families with filter tabs
- Lineage detail page (`/lineage/<slug>`) — D3.js family tree, Leaflet map, Chart.js country breakdown
- Lineage tree embedded in model detail pages with highlighted current series
- Model pages resolve both exact model names and design_series names (for lineage tree navigation)

### Entity Descriptions (Mar 14-16, 2026)
- 708 descriptions across 7 entity types in `entity_descriptions` table
- Enriched 12 technology and 24 lineage descriptions in their native tables
- Entity types: plant (315), model (154), owner (154), country (39), supplier (33), containment (9), status (4)
- **All 315 plant descriptions are manual** (0 templates) — completed Mar 16
- **All 154 owner descriptions are manual** (0 templates) — completed Mar 16
- Models, countries, suppliers, containment, status: 100% manual

### Containment Consolidation (Mar 14, 2026)
- Replaced 9 per-type containment pages with single `/containment` overview page
- Type cards, filterable map (color-coded by type), filterable reactor table
- Old `/containment/<type>` URLs redirect to `/containment?type=<type>`
- De-emphasized containment in 29 model descriptions (now a data field, not a bio topic)

### Data Quality Cleanup (Mar 14, 2026)
- Fixed 169+ generation entries with impossible capacity factors from broken PRIS scraper
- Updated 11 reference_power_mw values from PRIS (uprated reactors + UK AGR corrections)
- Deleted 124 bad generation entries (post-shutdown, pre-operation, station-level duplicates, impossible data)
- Replaced 104 generation values with correct PRIS unit-level data
- Fixed Rajasthan-7 status (UC → Operational)
- 19 remaining CF > 110% entries are known limitations (historical ref power changes) — Uprates task will fix

### Cooling System Audit (Apr 3-4, 2026)
- Root cause: `populate_reactor_details.py` assigned cooling type per plant name, not per unit
- Fixed 9 plants where newer/larger units have cooling towers but older units don't:
  - Doel 3/4 (Belgium): once-through → natural draft tower
  - Nine Mile Point 2 (USA): once-through lake → natural draft tower
  - Hope Creek (USA): once-through seawater → natural draft tower
  - Leningrad 2 (Russia): once-through seawater → natural draft tower
  - Kursk 2 (Russia): cooling pond → natural draft tower
  - Novovoronezh 2 (Russia): cooling pond → natural draft tower
  - St. Laurent B (France): once-through river → natural draft tower
  - Dampierre (France): once-through river → natural draft tower
  - Chinon B (France): once-through river → mechanical draft tower (UNESCO landscape)
- Verified correct: Blayais, Tricastin, Bugey 2/3 vs 4/5, Tihange, Tarapur, Kakrapar, all coastal plants

## Remaining

### 1. Coordinate & Planned Reactor Cleanup
- [x] Multi-site consolidation: **keep as separate plants** (Madi decision, Mar 16). No changes needed — coordinates already distinct per generation.
- ~15 plants unmatched by Wikipedia scraper — most already verified manually

### 2. Data Quality (Mar 15, 2026)
- [x] Fixed: 4 operational reactors got PRIS IDs (Taipingling 1084, Shidaowan 957, KK-6 383, Madras 304)
- [x] Fixed: Taishan 2 commercial_operation = 2019-09-07, Shidaowan 1 = 2023-12-06
- [x] Noted: Flamanville 3 + Taipingling 1 still in commissioning (commercial_operation TBD)
- [x] Noted: 15 Ukrainian reactors no data after 2021 (war-related, not fixable)
- [x] Data freshness: 2025 PRIS backfill DONE Jul 6 (migrations 013+015; 93.3% operational-fleet coverage)
- [x] WNA audit for non-Chinese reactor specs (capacity, dates, status) — DONE Mar 16

### 6. WNA Audit (Mar 16, 2026) — MOSTLY COMPLETE
- [x] Scraped 640 reactors from 38 countries, matched 640/640
- [x] Added 6 missing UC reactors (Kaiga 5/6, Cape Nagloynyn 1/2, Leningrad 2-4, Shin-Hanul 3)
- [x] Updated 156 operational/UC net capacities from WNA (>20 MWe threshold)
- [x] Filled 13 missing dates (grid_connection, permanent_shutdown)
- [x] Fixed Belgium life extensions (Doel 1/2, Tihange 1)
- [x] Fixed Wylfa 2 + Kuosheng 2 shutdown dates
- [x] Status fixes: Kursk 1-2 (PS), Kursk 2-1 (Operational), Khmelnytskyi 3/4 (Suspended)
- [ ] ~11 shutdown date diffs >30 days need PRIS spot-check (Greifswald 1/4, Onagawa 1, Hunterston B 1/2, Shoreham, HDR Großwelzheim, Hamaoka 4 grid, Hinkley Point B 1, CAREM25 construction start)
- [ ] 121 shutdown reactor capacity diffs left as-is (PRIS authoritative for shutdown reactors)
- Note: Korean "Saeul" renaming (Shin-Kori 3-6) not applied — keeping PRIS naming for consistency

### 3. Template Description Improvements (Mar 15, 2026) — COMPLETE
- [x] 315/315 plant descriptions are now manual (0 templates remaining)
- [x] 154/154 owner descriptions are now manual (0 templates remaining)
- Written in batches: 91 directly + 121 from agents + 25 name-fix pass = all 213 former templates replaced

### 4. Ownership Audit (Mar 15, 2026) — COMPLETE
- [x] Researched all US transfers since 2020 via NRC records
- [x] Palisades: Holtec → Palisades Energy, LLC (restart entity)
- [x] Susquehanna: Talen Energy → Susquehanna Nuclear, LLC
- [x] Confirmed correct: Vistra (Beaver Valley, Davis-Besse, Perry), Holtec (Indian Point), ADP (Crystal River), EnergySolutions (Kewaunee)
- Remaining cosmetic: some parent-vs-subsidiary naming (Duke Energy vs Duke Energy Carolinas, etc.) — low priority

### 5. Uprates / Capacity Additions
- [x] Schema: `capacity_changes` table with reactor_id, effective_date, gross/net capacity, change_type, source, notes
- [x] 105 capacity change records for 46 reactors (original 23 + Belgium 7 + Germany 12 + AP1000 corrections)
- [x] CF calculation in app.py uses historical capacity via COALESCE subquery (3 locations updated)
- [x] CF > 102%: 0 (was 15 at >110%). 41 bad generation entries deleted. Gross capacity corrected for 23 reactors.
- [x] Display: Capacity History card on reactor + plant detail pages, Reference Capacity column in generation table
- [x] Validation report includes CF anomaly check. Sources page updated with effective capacity methodology.
- [x] PRIS-verified: Cook 2 (1231), Turkey Point 3&4 (879 est.), Russian VVERs (1040/1067), Wolsong 2 derate (593)
- [x] Phase 3: Aggregate capacity history charts — `/api/capacity/history` endpoint + charts on dashboard, country, and technology pages
- [ ] 11 entries at CF 100-102% remain — confirmed plausible by industry contact

### 7. Net Capacity Alignment Audit (Mar 26-29, 2026) — COMPLETE
Convention: `net_capacity_mw` = `reference_power_mw` = PRIS Reference Unit Power (current/final operating capacity).
Original design values preserved in `capacity_changes` initial records. 229/229 discrepancies resolved.

- [x] Belgium (7): Doel 1-4, Tihange 1-3. SG replacement + uprate history documented.
- [x] Chinese AP1000 (4): Haiyang 1/2, Sanmen 1/2. Corrected from 1000 MWe placeholder.
- [x] German PWR (12): Multi-step thermal stretch + MUR (VDI 2048) uprate timelines from PRIS.
- [x] UK GCR+PWR (36): Magnox degradation + AGR degradation. Both net AND ref corrected from PRIS-verified values.
- [x] South Korea (24): APR1400 mixed-source fixes. PWR + Wolsong CANDU aligned.
- [x] USA (50): Three-pattern fix (shutdown uprates, WNA-updated operational, NRC-verified). Browns Ferry 1/2/3 set to NRC-confirmed 1256 MWe (PRIS was stale). Indian Point 2/3 set to WNA-confirmed 998/1030 MWe. Harris missing 2018 uprate record added (928→964 MWe). Turkey Point 3 corrected to 802 MWe.
- [x] Remaining 30 countries (96): Mechanical alignment of shutdown + operational reactors.
- [x] Model detail page: design_series promotion fix (app.py)
- [x] Whitespace validation added to `run_validation()`. "CE (2-loop) " orphan model merged.
- [x] 106 capacity_changes records (was 55)

**Key lesson**: PRIS Reference Unit Power can be stale for recently-uprated US reactors (Browns Ferry EPU completed 2019, PRIS still showed pre-EPU values in 2026). NRC and WNA are more current for US operational reactors. For future capacity verification, check NRC first for US reactors, WNA for international.

### 8. Cooling System Audit Follow-up — COMPLETE (Jul 6, migration 012)
- [x] Fermi 2 → natural draft (also caught unsuspected: Perry, Davis-Besse, ANO-2, Duane Arnold, Farley)
- [x] Tarapur 3/4: tower hypothesis REFUTED by 3 primary sources — stays Once-through (seawater)
- [x] Full US fleet audited per-unit (40 changes, ~95 units confirmed); Byron was genuinely natural draft; Braidwood/Clinton/South Texas/Wolf Creek/Comanche Peak → cooling pond; Catawba → mechanical
- [x] validate_db.py checks 9-11 added (NULL advisory, enum hard check, uniform-cooling advisory)
- [ ] China fallthrough fragility in populate_reactor_details.py — noted, unfixed (one-shot script; revisit if inland UC sites appear)
