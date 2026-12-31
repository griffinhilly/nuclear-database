"""Never-operated reactors: own table, own page, and nothing else on the site counts them."""
import re
import shutil
import sqlite3
from pathlib import Path

import pytest

import app as site

ROOT = Path(__file__).resolve().parent.parent


@pytest.fixture
def db(tmp_path, monkeypatch):
    path = tmp_path / 'c.db'
    shutil.copy(ROOT / 'nuclear_reactors.db', path)
    monkeypatch.setattr(site, 'DB_PATH', path)
    site._front_cache.clear()
    yield path
    site._front_cache.clear()


def migrate(path):
    c = sqlite3.connect(path)
    c.executescript((ROOT / 'migrations/051_never_operated.sql').read_text(encoding='utf-8'))
    c.commit()
    c.close()
    site._front_cache.clear()


def test_page_is_safe_before_the_migration(db):
    c = sqlite3.connect(db)
    if c.execute("SELECT 1 FROM sqlite_master WHERE name = 'never_operated'").fetchone():
        pytest.skip('migration 051 is already in the database')
    client = site.app.test_client()
    assert client.get('/never-operated').status_code == 200
    assert client.get('/api/never-operated').get_json()['count'] == 0
    assert '/never-operated' not in client.get('/sitemap.xml').get_data(as_text=True)


def test_other_numbers_do_not_move(db):
    client = site.app.test_client()
    before = client.get('/api/front').get_json()
    migrate(db)
    after = client.get('/api/front').get_json()
    assert after.pop('never_operated') == 93
    before.pop('never_operated')
    assert after == before


def test_rows_are_complete_and_ordered(db):
    migrate(db)
    rows = site.app.test_client().get('/api/never-operated').get_json()['reactors']
    assert len({(r['country'], r['plant_name'], r['unit_number']) for r in rows}) == 93
    for r in rows:
        assert r['fate'] and re.search(r'https?://', r['sources']), r['plant_name']
        assert (r['ended'] is None) == (r['outcome'] == 'Suspended'), r['plant_name']
        dates = [d for d in (r['construction_start'], r['construction_stopped'], r['ended']) if d]
        assert [d[:4] for d in dates] == sorted(d[:4] for d in dates), r['plant_name']


def test_old_planned_links_point_to_the_new_page(db):
    migrate(db)
    r = site.app.test_client().get('/planned/Lungmen (Fourth)')
    assert r.status_code == 404 and '/never-operated' in r.get_data(as_text=True)
