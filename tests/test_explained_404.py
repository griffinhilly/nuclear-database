"""Explained 404s for subjects the site links to but has no page for (2026-11-06).

Purpose: planned pages link their country and design; lineage trees link every series. When that
         subject has no page (planned-only countries like Poland, announced design names like "TBD",
         a series with no reactors), the 404 must say why and link onward, in neutral wording
         (REG takes no position on whether nuclear power is good or bad).
Inputs:  app.py and nuclear_reactors.db (repo root, or NDB_APP_DIR).
Run:     python -m pytest tests -q
last_run: 2026-11-06
"""
import os
import re
import sys
from pathlib import Path
from urllib.parse import quote

import pytest

APP_DIR = Path(os.environ.get("NDB_APP_DIR", Path(__file__).resolve().parent.parent))
sys.path.insert(0, str(APP_DIR))
os.environ.setdefault("DATABASE_PATH", str(Path(__file__).resolve().parent.parent / "nuclear_reactors.db"))
import app as site  # noqa: E402

c = site.app.test_client()
has = lambda kind, v: bool(site.query_db(site.PAGE_LOOKUPS[kind], (v,)))


def linked_subjects_without_pages():
    q = site.query_db
    countries = [f"/country/{quote(r['v'], safe='')}" for r in q(
        "SELECT DISTINCT c.name AS v FROM planned_reactors p JOIN countries c ON p.country_id = c.id")
        if not has("country", r["v"])]
    models = [f"/model/{quote(r['v'], safe='/')}" for r in q(
        "SELECT DISTINCT model AS v FROM planned_reactors WHERE model IS NOT NULL AND model != '' "
        "UNION SELECT design_series FROM design_series_info WHERE design_series IS NOT NULL")
        if not has("model", r["v"])]
    # planned_detail.html also links each project's technology; none lack a page (2026-11-09).
    techs = [f"/technology/{quote(r['v'], safe='')}" for r in q(
        "SELECT DISTINCT t.code AS v FROM planned_reactors p JOIN technologies t ON p.technology_id = t.id")
        if not has("technology", r["v"])]
    return countries + models + techs


DEAD = linked_subjects_without_pages()
# Words that would take a side on nuclear power, or promise what will happen.
NOT_NEUTRAL = re.compile(r"\b(hope|hopeful|hopefully|soon|unfortunately|sadly|fortunately|should|good|bad|"
                         r"exciting|promising|welcome|clean|safe|dangerous|finally|yet|yet to embrace)\b", re.I)


def test_there_are_such_links():
    assert len(DEAD) >= 5      # 26 on 2026-11-06; if this drops to 0 the test below proves nothing


@pytest.mark.parametrize("url", DEAD)
def test_each_gets_an_explained_404_with_working_links(url):
    r = c.get(url)
    html = r.get_data(as_text=True)
    assert r.status_code == 404
    assert "No dedicated page" in html and "Go to the homepage" in html
    related = re.findall(r'<li><a href="([^"]+)">', html)
    assert related, url
    for link in related:
        assert c.get(link).status_code == 200, (url, link)


@pytest.mark.parametrize("url", DEAD)
def test_wording_is_neutral(url):
    html = c.get(url).get_data(as_text=True)
    text = " ".join(re.findall(r"<h1>(.*?)</h1>", html) + re.findall(r'<main class="err">(.*?)</main>', html, re.S))
    text = re.sub(r"<[^>]+>", " ", text)
    assert not NOT_NEUTRAL.search(text), (url, NOT_NEUTRAL.search(text).group(0))


def test_country_page_names_the_country_and_its_projects():
    html = c.get("/country/Poland").get_data(as_text=True)
    assert "<h1>Nuclear power in Poland</h1>" in html
    assert "This database has no reactors in Poland" in html
    assert 'href="/planned/Lubiatowo-Kopalino"' in html


def test_design_page_does_not_claim_no_such_reactors_exist():
    # "Hualong One" reactors operate; the DB files them under other model names. Say only what is true.
    html = c.get("/model/Hualong%20One").get_data(as_text=True)
    assert "no design page under the name" in html
    assert "operating" not in re.search(r"<p>(.*?)</p>", html, re.S).group(1)


def test_cancelled_projects_are_not_called_planned(monkeypatch):
    # Cancelled builds live in planned_reactors (expected_online='Cancelled'); the note must say so.
    rows = [{"project_name": "X", "units": 2, "cancelled": 1, "country": "Poland"}]
    real = site.query_db
    monkeypatch.setattr(site, "query_db", lambda sql, *a, **k: rows if "AS cancelled" in sql else real(sql, *a, **k))
    with site.app.test_request_context():
        html = site.explain_missing("country", "Poland").get_data(as_text=True)
    assert "2 units listed, construction cancelled" in html and "units planned" not in html


def test_unknown_subjects_keep_the_plain_404():
    for url in ["/country/Atlantis", "/model/No-such-model", "/reactor/999999999"]:
        html = c.get(url).get_data(as_text=True)
        assert "Page not found" in html and "No dedicated page" not in html
