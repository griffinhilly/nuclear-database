# Handover: running the site from another machine

For a maintainer's Claude Code session on a new machine (written 2026-12-10). Read CLAUDE.md first; this file covers only what differs when you are not on the original desktop.

## First-time setup

```bash
git clone https://github.com/griffinhilly/nuclear-database.git
cd nuclear-database
python3 -m pip install -r requirements.txt pytest
python3 -m pytest tests -q                  # expect all pass
python3 scripts/site_consistency.py         # expect 0 FAIL
python3 app.py                              # site at http://127.0.0.1:5001
```

Your GitHub account needs write access to the repo (granted by the owner).

## Deploying

Deploys run on GitHub Actions, not on your machine. No Fly login is needed.

1. Commit and push to `main`.
2. Start the deploy: GitHub > Actions > "Deploy to Fly" > Run workflow. Or: `gh workflow run deploy.yml`, then `gh run watch`.
3. The workflow runs the tests and the consistency gate first. If either fails, nothing deploys.
4. It deploys the committed `main` and then checks `https://nuclear-database.fly.dev/api/stats`.

The "skip checks" box is for emergencies only, such as rolling back after a bad release.

To roll back: `git revert` the bad commit, push, and run the deploy again.

## Changing data

Follow CLAUDE.md "Data Change Protocol". The short form:

- Every data change is a numbered SQL migration in `migrations/`. Test it on a copy of the database first.
- Run `python3 scripts/site_consistency.py` before and after. It must show 0 FAIL.
- `scripts/validate_db.py` currently reports known warnings (capacity-change rows for Bruce 1-2 and Quad Cities 2, a few NULL capacities and coordinates). Do not add new ones.
- Every factual value needs a source someone retrieved, never model memory (Protocol rule 7). Field rules live in `guides/data-rules.md`.

## One editor at a time

`nuclear_reactors.db` is one binary file in git. Git cannot merge two people's edits to it.

- Pull before you start: `git pull`.
- Only one person changes the database at a time. Say so before you start.
- Push as soon as a change is done.
- On a conflict anyway: take the remote database, re-run your migration on it, validate (Protocol rule 5).

## What is not in this repo

The repo is public. Some working files stay on the original desktop only:

- `review/`, `audit/`, `docs/`: review pages, audit workspaces and the per-migration apply scripts.
- `*.db.bak*`: database backups taken before each migration.
- The admin credential for reader corrections (`scripts/review_submissions.py`). It lives outside the repo in `~/.config/nuclear-database/admin_token`. Get a copy from the owner in person. Never commit it or paste it into chat. The script also needs the Fly machine ids: pass `--machines id1,id2,id3`, or install flyctl with Fly access to the app so it can list them.

Never commit personal email addresses, private notes about named reviewers, or anything from those folders.

## Wording rule

Reader-facing text takes no position on whether nuclear power is good or bad. `tests/test_explained_404.py` enforces a banned-word list.
