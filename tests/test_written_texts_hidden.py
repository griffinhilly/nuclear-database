"""Unchecked written texts (designs, families, types, owners, suppliers...) stay off the pages and the API."""
import sqlite3
from urllib.parse import quote

import app as app_mod


def test_no_written_text_is_served():
    client = app_mod.app.test_client()
    con = sqlite3.connect(app_mod.DB_PATH)

    def col(sql):
        return [r[0] for r in con.execute(sql) if r[0]]

    texts = [t for table in ("entity_descriptions", "design_lineages", "design_series_info", "technologies")
             for t in col(f"SELECT description FROM {table}")]
    openings = {t.split("\n")[0][:60] for t in texts if len(t) >= 40}
    assert len(openings) > 500

    urls = ["/lineages", "/api/lineages", "/api/containment/overview", "/api/technologies", "/api/countries"]
    for slug in col("SELECT slug FROM design_lineages"):
        urls += [f"/lineage/{slug}", f"/api/lineages/{slug}/detail"]
    for page, api, sql in (
            ("technology", "technologies", "SELECT code FROM technologies"),
            ("status", "statuses", "SELECT DISTINCT status FROM reactors"),
            ("model", "models", "SELECT DISTINCT design_series FROM reactors"),
            ("model", "models", "SELECT name FROM models"),
            ("owner", "owners", "SELECT entity_name FROM entity_descriptions WHERE entity_type = 'owner'"),
            ("supplier", "suppliers", "SELECT entity_name FROM entity_descriptions WHERE entity_type = 'supplier'"),
            ("country", "countries", "SELECT name FROM countries")):
        for name in col(sql):
            urls += [f"/{page}/{quote(name)}", f"/api/{api}/{quote(name)}/detail"]
    for name in col("SELECT DISTINCT plant_name FROM reactors"):
        urls.append(f"/api/plants/{quote(name)}")

    served = 0
    for url in urls:
        resp = client.get(url)
        served += resp.status_code == 200
        body = str(resp.get_json()) if resp.is_json else resp.get_data(as_text=True)
        hits = [o for o in openings if o in body]
        assert not hits, (url, hits[0])
    assert served > 700
