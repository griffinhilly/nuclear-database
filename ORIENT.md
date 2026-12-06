# Nuclear Database — Orientation

A Flask web app tracking the world's nuclear reactor fleet: 749 reactors across 39 countries with specs, generation history (1954-2025), geographic coordinates, design lineages, and 115 planned projects. Structured fields re-aligned to the IAEA PRIS API in the Oct 2026 audit (`docs/audit-plan-2026-10.md`, local); cross-checked with WNA. Live at [nuclear-database.fly.dev](https://nuclear-database.fly.dev/).

## Codebase Shape

- **`app.py`** — Monolith Flask app. All routes, API endpoints, validation logic.
- **`nuclear_reactors.db`** — SQLite database. Core tables: `reactors`, `generation_annual`, `capacity_changes`, `planned_reactors`, `design_lineages`, `design_series_info`, `entity_descriptions`.
- **`templates/`** — Jinja2 templates: dashboard, detail pages, lineages, sources, contributions, error page, embed map, plus shared partials (`_meta.html` page tags, `_reg_footer.html` footer + "Suggest a correction" dialog). Client-side JS with Chart.js and Leaflet.
- **`*.py` scripts** — ~30 one-shot data scripts (backfills, audits, coordinate verification, description insertion). Most are run-once artifacts, not part of the running app.
- **`guides/`** — Feature decisions, data quality notes, session log.
- **Audit ledgers** (repo root) — `noah_review.md`, `cooling_audit_2026-07.md`, `pris_id_repair_2026-07.md`; `pris_id_map_2026-07.json` is the ground-truth PRIS id→name map (validate any pris_id against it before keying a backfill on it).

## Common Operations

```bash
pip install -r requirements.txt
python app.py                          # Local server on port 5001
python scripts/validate_db.py          # Data validation (run after any bulk change)
python scripts/site_consistency.py     # Pre-deploy gate: must show 0 FAIL

# Reader corrections (reads all 3 Fly machines)
python scripts/review_submissions.py list
python scripts/review_submissions.py accept MACHINE:ID "public summary"   # then commit data/contributions.json + deploy
python scripts/review_submissions.py erase someone@example.com [--name]  # privacy request (after Nov 6 fixes ship)
python -m pytest tests -q                                                 # app tests (132 on Nov 9)

# Residual error-rate audit (Nov 2026; outputs in git-excluded audit/residual_2026-11/)
python audit/residual_2026-11/score.py [--owner | --census NAME] <journal.jsonl>...   # rate + Clopper-Pearson bounds
python audit/residual_2026-11/build_040.py    # rebuild draft migration 040 + test it on a DB copy
python audit/residual_2026-11/build_page.py   # rebuild review/2026-11-13-residual-error-rate.html

# Deploy only what is committed
git worktree add ../ndb-deploy HEAD
~/.fly/bin/flyctl.exe.old deploy ../ndb-deploy --remote-only
git worktree remove ../ndb-deploy
git push origin main
```

## Known Weirdness

- `fly ssh` does not work from Git Bash — use PowerShell or cmd.
- Deploy route: Windows Smart App Control blocks both `flyctl.exe` and (since 2026-12-06) `flyctl.exe.old`; `fly.exe` is a 0-byte link. Deploys now run from Griffin's MacBook (CLAUDE.md "Git / Deployment").
- The repo is public. `review/`, `audit/` and `docs/` stay local (git-excluded).
- PRIS blocks Python `requests` via TLS fingerprinting — data scripts use `curl` subprocess.
- Ghost process can linger on port 5001 after restarts — use 5002 or `taskkill`.
- Global electricity data (for nuclear share chart) is a hardcoded dict in `app.py`, not from the DB.

## Key Links

- **Live site:** https://nuclear-database.fly.dev/
- **Repo:** github.com/griffinhilly/nuclear-database
- **Data sources:** IAEA PRIS, World Nuclear Association, Energy Institute Statistical Review
- **Brand:** REG color palette (teal/yellow/emerald/orange) — see `~/Projects/reg/STYLE/style-guide.md`
