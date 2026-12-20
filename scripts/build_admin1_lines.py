"""Build static/admin1/<country>.json: state/province boundary lines for each country with reactors.
The reactor and plant pages load only their own country's file.

Source: Natural Earth 1:10m Admin 1 - States, Provinces (boundary lines), public domain,
https://www.naturalearthdata.com/downloads/10m-cultural-vectors/ (ne_10m_admin_1_states_provinces_lines.zip).
Usage: python scripts/build_admin1_lines.py <path to ne_10m_admin_1_states_provinces_lines.shp>
"""
import json, sqlite3, sys
from pathlib import Path
import geopandas as gpd
from shapely.geometry import mapping

ROOT = Path(__file__).resolve().parents[1]
# Our country names -> Natural Earth ADM0_NAME, where they differ.
NE = {"UAE": "United Arab Emirates",
      "UK": "United Kingdom", "USA": "United States of America"}
names = [r[0] for r in sqlite3.connect(ROOT / "nuclear_reactors.db").execute(
    "SELECT DISTINCT c.name FROM reactors r JOIN countries c ON c.id = r.country_id")]
want = {NE.get(n, n) for n in names}
d = gpd.read_file(sys.argv[1])
missing = sorted(want - set(d["ADM0_NAME"]))
d = d[d["ADM0_NAME"].isin(want)]
d["geometry"] = d.geometry.simplify(0.02, preserve_topology=False)


def rnd(c):
    return [round(c[0], 2), round(c[1], 2)]


out_dir = ROOT / "static" / "admin1"
out_dir.mkdir(exist_ok=True)
total = 0
for ours in names:
    lines = []
    for geom in d[d["ADM0_NAME"] == NE.get(ours, ours)].geometry:
        if geom is None or geom.is_empty:
            continue
        parts = geom.geoms if geom.geom_type == "MultiLineString" else [geom]
        for p in parts:
            cs = [rnd(c) for c in p.coords]
            cs = [c for i, c in enumerate(cs) if i == 0 or c != cs[i - 1]]
            if len(cs) >= 2:
                lines.append(cs)
    f = out_dir / f"{ours}.json"
    f.write_text(json.dumps({"type": "MultiLineString", "coordinates": lines}, separators=(",", ":")))
    total += f.stat().st_size
print(f"{len(names)} files, {total/1024:.0f} KB in all; largest:",
      sorted(((f.stat().st_size // 1024, f.stem) for f in out_dir.glob("*.json")), reverse=True)[:5],
      "; not found in Natural Earth:", missing)
