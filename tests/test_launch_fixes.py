"""Tests for the pre-launch fixes (PLAN.md "Before launch — fixes found at wrap-up", items 1-4).

Purpose: (1) /contributions links only same-site paths, and submit drops any other page_url;
         (2) unknown detail-page subjects get the branded 404, not a 200 empty page;
         (3) request bodies over MAX_CONTENT_LENGTH get 413;
         (4) the submit rate limit holds per IP across worker processes, and its log is pruned.
Inputs:  app.py and nuclear_reactors.db in the repo root (or NDB_APP_DIR, to run against another copy).
         Submissions go to a temporary SQLite file, never to the real one.
Run:     python -m pytest tests -q
last_run: 2026-11-06
"""
import json
import os
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

import pytest

APP_DIR = Path(os.environ.get("NDB_APP_DIR", Path(__file__).resolve().parent.parent))
sys.path.insert(0, str(APP_DIR))
os.environ.setdefault("DATABASE_PATH", str(APP_DIR / "nuclear_reactors.db"))
import app as site  # noqa: E402


@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.setattr(site, "SUBMISSIONS_DB_PATH", tmp_path / "submissions.db")
    site.app.config["TESTING"] = True
    return site.app.test_client()


def post(c, ip="203.0.113.7", **fields):
    body = {"what": "Capacity is wrong", **fields}
    return c.post("/api/corrections", json=body, headers={"Fly-Client-IP": ip})


# --- (1) page_url is linked only when it is a same-site path ---------------------------------

BAD_URLS = ["javascript:alert(1)", "JaVaScRiPt:alert(1)", "https://evil.example/", "//evil.example/x",
            "/\\evil.example", "\\\\evil.example", "/\t/evil.example", " /reactor/1", "reactor/1",
            "data:text/html,<script>alert(1)</script>", "/reactor/1\nSet-Cookie: x"]
GOOD_URLS = ["/reactor/1", "/plant/APS1%20Obninsk", "/country/Argentina?tab=fleet", "/"]


@pytest.mark.parametrize("url", BAD_URLS)
def test_is_local_path_rejects(url):
    assert not site.is_local_path(url)


@pytest.mark.parametrize("url", GOOD_URLS)
def test_is_local_path_accepts(url):
    assert site.is_local_path(url)


def test_submit_drops_unsafe_page_url_and_keeps_safe_one(client):
    assert post(client, page_url="javascript:alert(1)").status_code == 200
    assert post(client, page_url="/reactor/1").status_code == 200
    conn = sqlite3.connect(site.SUBMISSIONS_DB_PATH)
    stored = [r[0] for r in conn.execute("SELECT page_url FROM submissions ORDER BY id")]
    conn.close()
    assert stored == ["", "/reactor/1"]


def test_contributions_page_links_only_local_paths(client, tmp_path, monkeypatch):
    rows = [{"date": f"2026-11-{i + 1:02d}", "summary": f"row {i}", "page_url": u, "page_title": f"Title {i}"}
            for i, u in enumerate(BAD_URLS + ["/reactor/1"])]
    path = tmp_path / "contributions.json"
    path.write_text(json.dumps(rows), encoding="utf-8")
    monkeypatch.setattr(site, "CONTRIBUTIONS_PATH", path)
    html = client.get("/contributions").get_data(as_text=True)
    assert 'href="/reactor/1"' in html
    for u in BAD_URLS:
        assert f'href="{u}"' not in html
    hrefs = [h.split('"')[0] for h in html.split('href="')[1:]]
    assert not [h for h in hrefs if "evil" in h or h.lower().startswith(("javascript", "data:"))]
    # the page title of an unlinked row is still shown as plain text
    assert "Title 0" in html


# --- (2) soft 404s ------------------------------------------------------------------------------

UNKNOWN = {
    "reactor": "/reactor/999999999", "plant": "/plant/Nowhere-xyz", "country": "/country/Atlantis",
    "owner": "/owner/No Such Owner xyz", "technology": "/technology/XYZ", "status": "/status/Nope",
    "supplier": "/supplier/No-such-supplier", "model": "/model/No-such-model", "lineage": "/lineage/nope",
    "planned": "/planned/No-such-project",
}
# The /api/ call each page makes; the page must 404 exactly when this does.
API_FOR = {
    "reactor": "/api/reactors/{}", "plant": "/api/plants/{}", "country": "/api/countries/{}/detail",
    "owner": "/api/owners/{}/detail", "technology": "/api/technologies/{}/detail",
    "status": "/api/statuses/{}/detail", "supplier": "/api/suppliers/{}/detail",
    "model": "/api/models/{}/detail", "lineage": "/api/lineages/{}/detail", "planned": "/api/planned/{}",
}


@pytest.mark.parametrize("kind", sorted(UNKNOWN))
def test_unknown_subject_gets_branded_404(client, kind):
    r = client.get(UNKNOWN[kind])
    assert r.status_code == 404
    assert b"Go to the homepage" in r.data


def known_values():
    q = lambda sql: [next(iter(r.values())) for r in site.query_db(sql)]
    return {
        "reactor": q("SELECT id FROM reactors ORDER BY id LIMIT 3"),
        "plant": q("SELECT DISTINCT plant_name FROM reactors ORDER BY 1 LIMIT 3"),
        "country": q("SELECT DISTINCT c.name FROM reactors r JOIN countries c ON r.country_id = c.id ORDER BY 1 LIMIT 3"),
        "owner": q("SELECT DISTINCT owner FROM reactors WHERE owner != '' ORDER BY 1 LIMIT 3"),
        "technology": q("SELECT code FROM technologies ORDER BY 1 LIMIT 3"),
        "status": q("SELECT DISTINCT status FROM reactors ORDER BY 1"),
        "supplier": q("SELECT name FROM suppliers ORDER BY 1 LIMIT 3"),
        "model": q("SELECT DISTINCT design_series FROM reactors WHERE design_series != '' ORDER BY 1 LIMIT 3")
                 + q("SELECT name FROM models ORDER BY 1 LIMIT 3"),
        "lineage": q("SELECT slug FROM design_lineages ORDER BY 1 LIMIT 3"),
        "planned": q("SELECT DISTINCT project_name FROM planned_reactors ORDER BY 1 LIMIT 3"),
    }


@pytest.mark.parametrize("kind", sorted(UNKNOWN))
def test_page_status_matches_its_api(client, kind):
    """Known subjects (and case variants the APIs accept) render; the page 404s iff its API does."""
    from urllib.parse import quote
    prefix = UNKNOWN[kind].rsplit("/", 1)[0] + "/"
    values = known_values()[kind]
    assert values, kind
    if kind in ("country", "owner", "technology", "supplier", "model"):
        values = values + [str(values[0]).lower(), str(values[0]).upper()]
    for v in values:              # subjects taken from the DB must render
        assert client.get(prefix + quote(str(v), safe="")).status_code == 200, (kind, v)
    values = values + [UNKNOWN[kind].rsplit("/", 1)[1]]
    for v in values:
        page = client.get(prefix + quote(str(v), safe="")).status_code
        api = client.get(API_FOR[kind].format(quote(str(v), safe=""))).status_code
        assert (page == 404) == (api == 404), (kind, v, page, api)
        assert page in (200, 404), (kind, v, page)


def test_every_sitemap_page_returns_200(client):
    import re
    locs = re.findall(r"<loc>([^<]+)</loc>", client.get("/sitemap.xml").get_data(as_text=True))
    bad = [(p, s) for p in (re.sub(r"^https?://[^/]+", "", l) for l in locs)
           if (s := client.get(p).status_code) != 200]
    assert len(locs) > 1000
    assert not bad, bad[:10]


# --- (3) request-size cap -----------------------------------------------------------------------

def test_max_content_length_is_set():
    assert site.app.config.get("MAX_CONTENT_LENGTH") == 64 * 1024


def test_oversized_submission_gets_413_and_is_not_stored(client):
    r = post(client, proposed="x" * (200 * 1024))
    assert r.status_code == 413
    assert r.get_json()["code"] == 413
    conn = sqlite3.connect(site.SUBMISSIONS_DB_PATH)
    try:
        n = conn.execute("SELECT COUNT(*) FROM submissions").fetchone()[0]
    except sqlite3.OperationalError:   # table never created: nothing was stored
        n = 0
    conn.close()
    assert n == 0


def test_largest_legitimate_submission_fits(client):
    # every field at its clip length, plus slack for JSON overhead
    r = post(client, what="w" * 4000, proposed="p" * 2000, source="s" * 2000, name="n" * 200,
             email="e" * 200, page_url="/reactor/1", page_title="t" * 300)
    assert r.status_code == 200


# --- (4) rate limit across workers, with pruning --------------------------------------------------

def test_rate_limit_in_one_process(client):
    codes = [post(client).status_code for _ in range(12)]
    assert codes == [200] * 10 + [429] * 2
    assert post(client, ip="198.51.100.1").status_code == 200   # other IPs unaffected


WORKER = r"""
import os, sys, time
from pathlib import Path
sys.path.insert(0, sys.argv[1])
import app as site
c = site.app.test_client()
gate = Path(sys.argv[3])
(gate / f"ready-{os.getpid()}").touch()          # imported and ready
while not (gate / "go").exists():                # wait until every worker is ready
    time.sleep(0.002)
ok, t0 = 0, time.time()
for _ in range(int(sys.argv[2])):
    r = c.post('/api/corrections', json={'what': 'x'}, headers={'Fly-Client-IP': '203.0.113.9'})
    ok += r.status_code == 200
print(ok, t0, time.time())
"""


def run_workers(tmp_path, per_worker, n_workers):
    """Start n worker processes, release them together, return [(accepted, start, end), ...]."""
    env = {**os.environ, "SUBMISSIONS_DB_PATH": str(tmp_path / "shared.db"),
           "DATABASE_PATH": os.environ["DATABASE_PATH"]}
    gate = tmp_path / f"gate-{time.time_ns()}"
    gate.mkdir()
    procs = [subprocess.Popen([sys.executable, "-c", WORKER, str(APP_DIR), str(per_worker), str(gate)],
                              env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
             for _ in range(n_workers)]
    deadline = time.time() + 120
    while len(list(gate.glob("ready-*"))) < n_workers and time.time() < deadline:
        time.sleep(0.01)
    (gate / "go").touch()
    out = []
    for p in procs:
        so, se = p.communicate(timeout=120)
        assert p.returncode == 0, se
        ok, t0, t1 = so.strip().splitlines()[-1].split()
        out.append((int(ok), float(t0), float(t1)))
    return out


def test_rate_limit_holds_across_sequential_workers(tmp_path):
    # Two separate processes (like gunicorn's 2 workers) sharing one machine's submissions.db.
    first = run_workers(tmp_path, per_worker=6, n_workers=1)
    second = run_workers(tmp_path, per_worker=6, n_workers=1)
    assert [first[0][0], second[0][0]] == [6, 4]


def test_rate_limit_holds_across_concurrent_workers(tmp_path):
    res = run_workers(tmp_path, per_worker=10, n_workers=3)
    assert sum(r[0] for r in res) == 10, res
    assert max(r[1] for r in res) < min(r[2] for r in res), "workers did not overlap"


def test_rate_limit_log_is_pruned(client):
    conn = site.submissions_db()
    old = time.time() - site.SUBMIT_WINDOW_S - 60
    conn.executemany("INSERT INTO submit_log (ip, ts) VALUES (?, ?)",
                     [(f"192.0.2.{i}", old) for i in range(50)] + [("203.0.113.7", old)] * 20)
    conn.commit()
    conn.close()
    assert post(client).status_code == 200     # 20 old entries for this IP no longer count
    conn = sqlite3.connect(site.SUBMISSIONS_DB_PATH)
    rows = conn.execute("SELECT ip FROM submit_log").fetchall()
    conn.close()
    assert rows == [("203.0.113.7",)]
