"""Regression tests for migration 046 (Net capacity everywhere, reference_power_annual,
sourced PRIS 0-GWh idle years, and cf_active toggle data)."""
import sqlite3
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
import app as app_mod


def test_no_null_net_capacity_and_aligned():
    conn = sqlite3.connect(ROOT / "nuclear_reactors.db")
    null_net = conn.execute("SELECT COUNT(*) FROM reactors WHERE net_capacity_mw IS NULL").fetchone()[0]
    misaligned = conn.execute(
        "SELECT COUNT(*) FROM reactors WHERE net_capacity_mw IS NOT NULL "
        "AND reference_power_mw IS NOT NULL AND ABS(net_capacity_mw - reference_power_mw) > 0.1"
    ).fetchone()[0]
    rpa_rows = conn.execute("SELECT COUNT(*) FROM reference_power_annual").fetchone()[0]
    conn.close()
    assert null_net == 0, f"{null_net} reactors still have NULL net_capacity_mw"
    assert misaligned == 0, f"{misaligned} reactors still have net_capacity_mw != reference_power_mw"
    assert rpa_rows >= 20000, f"expected >=20,000 reference_power_annual rows, got {rpa_rows}"


def test_net_everywhere_and_cf_active_toggle():
    app_mod._front_cache.clear()
    client = app_mod.app.test_client()

    stats = client.get("/api/stats").get_json()
    op = stats["global_statistics"]["operational"]
    # World operational net GW (~384.3), not gross (~407.5)
    assert op["capacity_basis"] == "net", f"expected capacity_basis='net', got {op['capacity_basis']}"
    assert 375.0 <= op["capacity_gw"] <= 395.0, f"unexpected operational capacity_gw: {op['capacity_gw']}"

    front = client.get("/api/front").get_json()
    jp_cf = front["perf"]["Japan"]["cf"]
    jp_active = front["perf"]["Japan"]["cf_active"]
    # Japan 2013: headline PRIS includes 0-GWh idle years (~6.0%); active-only is much higher (~70.6%)
    assert jp_cf["2013"] < 15.0, f"Japan 2013 headline CF too high (missing 0-GWh rows?): {jp_cf['2013']}"
    assert jp_active["2013"] > 50.0, f"Japan 2013 active-only CF unexpectedly low: {jp_active['2013']}"


def test_derated_reactors_match_pris_and_return_net_history():
    client = app_mod.app.test_client()

    # Hinkley Point B 1 (id 512): PRIS lifetime ~76.5-78.4%, NOT 83.6%
    hb1 = client.get("/api/reactors/512").get_json()
    assert len(hb1.get("net_capacity_history") or []) >= 30
    hb1_cf = hb1["lifetime_stats"]["avg_capacity_factor"]
    assert 74.0 <= hb1_cf <= 80.0, f"Hinkley Point B 1 lifetime CF out of PRIS range: {hb1_cf}"

    # Lingen 1 (id 231): PRIS lifetime ~51.2%, NOT 37.0% (post-shutdown rows) and NOT 69.4% (flat 183 MW)
    lingen = client.get("/api/reactors/231").get_json()
    lingen_cf = lingen["lifetime_stats"]["avg_capacity_factor"]
    assert 48.0 <= lingen_cf <= 54.0, f"Lingen 1 lifetime CF out of PRIS range: {lingen_cf}"


def test_suspended_units_count_idle_zero_years():
    """Option 1 (IAEA PRIS convention): suspended units count sourced 0-GWh idle years at 0%
    just like restarted units, so lifetime CF does not jump on restart."""
    client = app_mod.app.test_client()
    # Kashiwazaki Kariwa 1 (currently Suspended) should have 0.0% CF in 2013, not NULL
    conn = sqlite3.connect(ROOT / "nuclear_reactors.db")
    kk1_id = conn.execute(
        "SELECT id FROM reactors WHERE plant_name LIKE 'Kashiwazaki%' AND unit_number = '1'"
    ).fetchone()[0]
    conn.close()
    kk1 = client.get(f"/api/reactors/{kk1_id}").get_json()
    by_year = {g["year"]: g["capacity_factor"] for g in kk1["generation_history"]}
    assert by_year.get(2013) == 0.0, f"expected 0.0% for suspended KK-1 in 2013, got {by_year.get(2013)}"

