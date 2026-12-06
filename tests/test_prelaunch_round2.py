"""Tests for pre-launch round 2 (PLAN.md "Before launch" item 5, 2026-11-06).

Purpose: submission alert switch (off by default), erase a submitter's email, light /api rate limit,
         review_submissions.py continuing past a failed machine, /embed/ crawlable (noindex visible),
         and accept -> publish end to end against a real local server.
Inputs:  app.py, nuclear_reactors.db, scripts/review_submissions.py (repo root, or NDB_APP_DIR).
         Every write goes to temporary files; the repo's data/contributions.json is never touched.
Run:     python -m pytest tests -q
last_run: 2026-11-06
"""
import importlib.util
import json
import os
import shutil
import socket
import sqlite3
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

import pytest

APP_DIR = Path(os.environ.get("NDB_APP_DIR", Path(__file__).resolve().parent.parent))
REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(APP_DIR))
os.environ.setdefault("DATABASE_PATH", str(REPO / "nuclear_reactors.db"))
import app as site  # noqa: E402

TOKEN = "test-admin-value"


@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.setattr(site, "SUBMISSIONS_DB_PATH", tmp_path / "submissions.db")
    monkeypatch.setenv("ADMIN_TOKEN", TOKEN)
    site.app.config["TESTING"] = True
    return site.app.test_client()


def post(c, ip="203.0.113.50", **fields):
    return c.post("/api/corrections", json={"what": "x", **fields}, headers={"Fly-Client-IP": ip})


AUTH = {"Authorization": f"Bearer {TOKEN}"}


# --- alert switch --------------------------------------------------------------------------------

def test_alert_is_off_by_default(client, capsys, monkeypatch):
    src = (APP_DIR / "app.py").read_text(encoding="utf-8")
    assert "SUBMISSION_ALERT = os.environ.get('SUBMISSION_ALERT', '')" in src     # off unless set
    monkeypatch.setattr(site, "SUBMISSION_ALERT", "")
    post(client, email="a@example.com", page_url="/reactor/1")
    assert "submission-alert" not in capsys.readouterr().err


def test_alert_log_line_has_no_personal_data(client, capsys, monkeypatch):
    monkeypatch.setattr(site, "SUBMISSION_ALERT", "log")
    post(client, email="secret@example.com", name="Jane Q", page_url="/reactor/1")
    err = capsys.readouterr().err
    assert "[submission-alert] new correction local:1 page=/reactor/1" in err
    assert "secret@example.com" not in err and "Jane" not in err


# --- erase a submitter's email -------------------------------------------------------------------

def test_erase_email_on_all_matching_rows(client):
    post(client, email="Erase.Me@example.com", name="Ann", credit_ok="1")
    post(client, email=" erase.me@example.com ", name="Ann")
    post(client, email="keep@example.com", name="Bob")
    r = client.post("/admin/api/erase", json={"email": "erase.me@EXAMPLE.com"}, headers=AUTH)
    assert r.status_code == 200 and r.get_json()["erased"] == 2
    rows = client.get("/admin/api/submissions?status=all", headers=AUTH).get_json()["submissions"]
    assert [(x["email"], x["name"]) for x in rows] == [(None, "Ann"), (None, "Ann"), ("keep@example.com", "Bob")]


def test_erase_with_name_clears_name_and_credit(client):
    post(client, email="a@example.com", name="Ann", credit_ok="1")
    r = client.post("/admin/api/erase", json={"email": "a@example.com", "name": True}, headers=AUTH)
    assert r.get_json()["erased"] == 1
    row = client.get("/admin/api/submissions?status=all", headers=AUTH).get_json()["submissions"][0]
    assert (row["email"], row["name"], row["credit_ok"]) == (None, None, 0)


def test_erased_email_is_gone_from_the_file(client):
    post(client, email="unique-marker-77@example.com")
    client.post("/admin/api/erase", json={"email": "unique-marker-77@example.com"}, headers=AUTH)
    raw = b"".join(p.read_bytes() for p in site.SUBMISSIONS_DB_PATH.parent.glob("submissions.db*"))
    assert b"unique-marker-77" not in raw


def test_erase_needs_auth_and_an_email(client):
    assert client.post("/admin/api/erase", json={"email": "a@example.com"}).status_code == 404
    assert client.post("/admin/api/erase", json={"email": ""}, headers=AUTH).status_code == 400
    assert client.post("/admin/api/erase", json={}, headers=AUTH).status_code == 400


# --- light /api rate limit -----------------------------------------------------------------------

@pytest.fixture
def limited(client, monkeypatch):
    monkeypatch.setattr(site, "API_RATE_LIMIT_PER_MIN", 5)
    monkeypatch.setattr(site, "_api_window", {"minute": None, "counts": {}})
    return client


def api(c, ip, path="/api/stats"):
    return c.get(path, headers={"Fly-Client-IP": ip} if ip else {})


def test_api_limit_blocks_after_n_per_minute(limited):
    codes = [api(limited, "198.51.100.5").status_code for _ in range(7)]
    assert codes == [200] * 5 + [429] * 2
    r = api(limited, "198.51.100.5")
    assert r.get_json()["code"] == 429 and 1 <= int(r.headers["Retry-After"]) <= 60
    assert api(limited, "198.51.100.6").status_code == 200          # other IPs unaffected


def test_api_limit_resets_each_minute_and_drops_old_counts(limited, monkeypatch):
    t = [1_000_020.0]
    monkeypatch.setattr(time, "time", lambda: t[0])
    for i in range(6):
        api(limited, f"192.0.2.{i}")
    assert [api(limited, "198.51.100.5").status_code for _ in range(6)][-1] == 429
    t[0] += 60
    assert api(limited, "198.51.100.5").status_code == 200
    assert set(site._api_window["counts"]) == {"198.51.100.5"}      # memory does not grow


def test_api_limit_skips_loopback_pages_and_can_be_switched_off(limited, monkeypatch):
    assert all(api(limited, None).status_code == 200 for _ in range(8))          # 127.0.0.1
    assert all(limited.get("/sources", headers={"Fly-Client-IP": "198.51.100.9"}).status_code == 200
               for _ in range(8))
    monkeypatch.setattr(site, "API_RATE_LIMIT_PER_MIN", 0)
    assert all(api(limited, "198.51.100.7").status_code == 200 for _ in range(8))


def test_default_limit_fits_a_homepage_load():
    calls = (APP_DIR / "templates" / "index.html").read_text(encoding="utf-8").count("/api/")
    assert site.API_RATE_LIMIT_PER_MIN >= 10 * calls


# --- robots.txt ----------------------------------------------------------------------------------

def test_robots_lets_crawlers_see_embed_noindex(client):
    robots = client.get("/robots.txt").get_data(as_text=True)
    assert "Disallow: /embed" not in robots
    assert "Disallow: /api/" in robots and "Disallow: /admin/" in robots
    assert b'name="robots" content="noindex"' in client.get("/embed/map").data


# --- review_submissions.py: one failed machine does not stop the rest -----------------------------

def load_script():
    spec = importlib.util.spec_from_file_location("review_submissions", APP_DIR / "scripts" / "review_submissions.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def fake_call(mod, bad):
    def call(site_url, path, machine, cred, body=None):
        if machine == bad:
            raise mod.MachineError(f"{machine}: HTTP 503 on {path}")
        if path.startswith("/admin/api/erase"):
            return {"machine": machine, "erased": 1}
        return {"machine": machine, "submissions": [
            {"id": 1, "status": "new", "created_at": "2026-11-06", "page_title": "T", "page_url": "/",
             "what": "w", "proposed": "p", "source": "s", "name": "", "email": "", "credit_ok": 0}]}
    return call


@pytest.mark.parametrize("cmd,expect_rc", [(["list"], 2), (["check"], 3), (["erase", "a@example.com"], 2)])
def test_script_continues_past_failed_machine(cmd, expect_rc, monkeypatch, capsys):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    monkeypatch.setattr(mod, "call", fake_call(mod, "m2"))
    rc = mod.main(["--site", "http://example.invalid", "--machines", "m1,m2,m3", *cmd])
    out = capsys.readouterr().out
    assert rc == expect_rc
    assert "FAILED m2" in out
    assert "m3" in out                     # the machine after the failure was still reached
    assert "2 of 3 machine(s)" in out


def test_script_check_exit_codes(monkeypatch, capsys):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    monkeypatch.setattr(mod, "call", fake_call(mod, None))
    assert mod.main(["--site", "http://x", "--machines", "m1", "check"]) == 3     # new submissions
    empty = lambda *a, **k: {"machine": "m1", "submissions": []}
    monkeypatch.setattr(mod, "call", empty)
    assert mod.main(["--site", "http://x", "--machines", "m1", "check"]) == 0


def test_script_accept_on_failed_machine_exits_cleanly(monkeypatch):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    monkeypatch.setattr(mod, "call", fake_call(mod, "m2"))
    with pytest.raises(SystemExit) as e:
        mod.main(["--site", "http://x", "--machines", "m2", "accept", "m2:1", "summary"])
    assert "m2: HTTP 503" in str(e.value)


# --- accept -> publish, end to end, against a real local server ------------------------------------

def free_port():
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def http(url, body=None, headers=None):
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body else None,
                                 headers={"Content-Type": "application/json", **(headers or {})})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode()


def test_accept_then_publish_end_to_end(tmp_path):
    work = tmp_path / "site"
    for d in ("templates", "static"):
        shutil.copytree(APP_DIR / d, work / d)
    (work / "data").mkdir(parents=True)
    (work / "data" / "contributions.json").write_text("[]\n", encoding="utf-8")
    (work / "scripts").mkdir()
    shutil.copy(APP_DIR / "app.py", work / "app.py")
    shutil.copy(APP_DIR / "scripts" / "review_submissions.py", work / "scripts" / "review_submissions.py")
    port = free_port()
    env = {**os.environ, "PORT": str(port), "ADMIN_TOKEN": TOKEN, "NDB_ADMIN_TOKEN": TOKEN,
           "SUBMISSIONS_DB_PATH": str(tmp_path / "submissions.db"), "DATABASE_PATH": os.environ["DATABASE_PATH"]}
    server = subprocess.Popen([sys.executable, str(work / "app.py")], env=env, cwd=work,
                              stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    base = f"http://127.0.0.1:{port}"
    try:
        for _ in range(100):
            try:
                http(base + "/robots.txt")
                break
            except OSError:
                time.sleep(0.2)
        http(base + "/api/corrections", {"what": "Unit 1 net capacity is 1,000 MW, not 990",
                                         "proposed": "1000", "source": "IAEA PRIS",
                                         "name": "Test Reader", "email": "tester@example.com", "credit_ok": True,
                                         "page_url": "/reactor/1", "page_title": "Atucha 1"})
        script = [sys.executable, str(work / "scripts" / "review_submissions.py"), "--site", base, "--machines", "local"]
        run = lambda *a: subprocess.run([*script, *a], env=env, capture_output=True, text=True, timeout=60)
        listed = run("list")
        assert listed.returncode == 0 and "local:1 [new]" in listed.stdout and "tester@example.com" in listed.stdout
        acc = run("accept", "local:1", "Atucha 1 net capacity corrected (test line)")
        assert acc.returncode == 0, acc.stdout + acc.stderr
        published = json.loads((work / "data" / "contributions.json").read_text(encoding="utf-8"))
        assert published == [{"date": time.strftime("%Y-%m-%d"), "summary": "Atucha 1 net capacity corrected (test line)",
                              "page_url": "/reactor/1", "page_title": "Atucha 1", "credit": "Test Reader",
                              "ref": "local:1"}]
        assert "tester@example.com" not in json.dumps(published)
        page = http(base + "/contributions")
        assert "Atucha 1 net capacity corrected (test line)" in page
        assert '<a href="/reactor/1">Atucha 1</a>' in page and "contributed by Test Reader" in page
        assert run("check").returncode == 0                          # nothing new left
        er = run("erase", "tester@example.com")
        assert er.returncode == 0 and "erased from 1 row(s)" in er.stdout
        assert "tester@example.com" not in run("list", "--all").stdout
    finally:
        server.terminate()
        server.wait(timeout=30)


# --- fixes from the 2026-11-06 spec-blind review ---------------------------------------------------

def test_huge_reactor_id_is_404_not_500(client):
    r = client.get("/reactor/99999999999999999999")
    assert r.status_code == 404 and b"Go to the homepage" in r.data


def test_ipv6_clients_are_counted_per_64(limited):
    codes = [api(limited, f"2001:db8:1:2::{i:x}").status_code for i in range(1, 8)]
    assert codes == [200] * 5 + [429] * 2                         # 7 addresses, one /64
    assert api(limited, "2001:db8:1:3::1").status_code == 200       # next /64 is separate


def test_submit_limit_also_counts_ipv6_per_64(client):
    codes = [post(client, ip=f"2001:db8:9:9::{i:x}").status_code for i in range(1, 13)]
    assert codes == [200] * 10 + [429] * 2


@pytest.mark.parametrize("body", ['"x"', "[1, 2]", "42"])
def test_non_object_json_is_400_not_500(client, body):
    r = client.post("/api/corrections", data=body, content_type="application/json")
    assert r.status_code == 400
    r = client.post("/admin/api/erase", data=body, content_type="application/json", headers=AUTH)
    assert r.status_code == 400


def test_erase_name_flag_must_be_true_not_truthy(client):
    post(client, email="a@example.com", name="Ann")
    client.post("/admin/api/erase", json={"email": "a@example.com", "name": "false"}, headers=AUTH)
    row = client.get("/admin/api/submissions?status=all", headers=AUTH).get_json()["submissions"][0]
    assert (row["email"], row["name"]) == (None, "Ann")


def test_erase_matches_an_email_clipped_at_submit(client):
    long_email = "x" * 195 + "@example.com"                       # 207 chars; stored as 200
    post(client, email=long_email)
    assert client.post("/admin/api/erase", json={"email": long_email}, headers=AUTH).get_json()["erased"] == 1


def test_admin_list_prunes_old_submit_log_rows(client):
    conn = site.submissions_db()
    conn.execute("INSERT INTO submit_log (ip, ts) VALUES ('192.0.2.1', ?)", (time.time() - 7200,))
    conn.commit()
    conn.close()
    client.get("/admin/api/submissions", headers=AUTH)
    conn = sqlite3.connect(site.SUBMISSIONS_DB_PATH)
    assert conn.execute("SELECT COUNT(*) FROM submit_log").fetchone()[0] == 0
    conn.close()


def test_secure_delete_is_on_for_every_connection(client):
    conn = site.submissions_db()
    assert conn.execute("PRAGMA secure_delete").fetchone()[0] == 1
    conn.close()


def test_check_reports_new_even_when_a_machine_failed(monkeypatch, capsys):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    monkeypatch.setattr(mod, "call", fake_call(mod, "m2"))
    assert mod.main(["--site", "http://x", "--machines", "m1,m2,m3", "check"]) == 3
    assert "FAILED m2" in capsys.readouterr().out


def test_erase_with_no_match_exits_1(monkeypatch, capsys):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    monkeypatch.setattr(mod, "call", lambda *a, **k: {"machine": a[2], "erased": 0})
    assert mod.main(["--site", "http://x", "--machines", "m1,m2", "erase", "typo@example.com"]) == 1
    assert "No row matched" in capsys.readouterr().out


def test_script_survives_a_malformed_response(monkeypatch, capsys):
    mod = load_script()
    monkeypatch.setenv("NDB_ADMIN_TOKEN", TOKEN)
    good = fake_call(mod, None)
    monkeypatch.setattr(mod, "call", lambda s, p, m, c, b=None: {"oops": 1} if m == "m1" else good(s, p, m, c, b))
    assert mod.main(["--site", "http://x", "--machines", "m1,m2", "list"]) == 2
    out = capsys.readouterr().out
    assert "FAILED m1: unexpected response" in out and "m2:1 [new]" in out
