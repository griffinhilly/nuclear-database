"""Daily events check: catches new events, stays quiet on known ones, never fails silently."""
import importlib.util
import json
import sqlite3
from datetime import date
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("daily_events", ROOT / "scripts" / "daily_events.py")
de = importlib.util.module_from_spec(spec)
spec.loader.exec_module(de)
TODAY = date(2026, 12, 30)


def w(**k):
    return {"reactorcode": "CN-X-1", "reactorname": "X-1", "country": "China", "reactorstatus": "C",
            "constructionstartdate": "2021-12-30", **k}


def ours(**k):
    return {7: {"id": 7, "status": "Under construction", "construction_start": "2021-12-30", "grid_connection": None, **k}}


def test_new_grid_connection_is_reported():
    out = de.compare(ours(), [w(reactorstatus="O", gridconnectiondate="2026-12-13")], {"CN-X-1": 7}, TODAY)
    assert any("grid connection 2026-12-13" in v for v in out.values())
    assert any("we say Under construction, WNISR says Running" in v for v in out.values())


def test_agreement_and_old_differences_are_quiet():
    assert de.compare(ours(), [w()], {"CN-X-1": 7}, TODAY) == {}
    old = de.compare(ours(construction_start="1975-01-01"), [w(constructionstartdate="1974-06-01")], {"CN-X-1": 7}, TODAY)
    assert old == {}


def test_unknown_reactor_is_reported_and_reviewed_ones_are_not():
    assert "no matching reactor" in next(iter(de.compare({}, [w()], {}, TODAY).values()))
    assert de.compare({}, [w()], {"CN-X-1": None}, TODAY) == {}


def test_headlines_filter():
    item = "<item><title><![CDATA[{}]]></title><link>https://e.org/{}</link><description></description><pubDate>Sun, 13 Dec 2026 1</pubDate></item>"
    out = de.headlines(item.format("Second Sanao unit connected to grid", "a") + item.format("Companies sign fuel research deal", "b"))
    assert list(out) == ["wnn|https://e.org/a"]


def test_source_failure_exits_2(monkeypatch, tmp_path, capsys):
    def broken(url):
        raise OSError("no network")
    monkeypatch.setattr(de, "get", broken)
    monkeypatch.setattr("sys.argv", ["daily_events.py", "--state", str(tmp_path)])
    with pytest.raises(SystemExit) as e:
        de.main()
    assert e.value.code == 2 and "FAILED" in capsys.readouterr().out


def test_map_and_reactors_cover_each_other():
    m = json.loads((ROOT / "data" / "wnisr_reactor_map.json").read_text(encoding="utf-8"))
    db = sqlite3.connect(f"file:{(ROOT / 'nuclear_reactors.db').as_posix()}?mode=ro", uri=True)
    names = {f"{p} {u}": i for i, p, u in db.execute("SELECT id, plant_name, unit_number FROM reactors")}
    assert {v for v in m.values() if isinstance(v, int)} <= set(names.values())
    not_in_wnisr = {735, 753}  # Kaiga 6, Gorakhpur 1: WNISR does not list them (2026-12-30)
    covered = {names.get(v, v) for v in m.values()}
    assert {i for i in names.values() if i not in covered} <= not_in_wnisr, "map the new reactor"


def test_name_in_map_works_before_and_after_the_reactor_exists():
    m = {"CN-X-1": "X 1"}
    assert "no matching reactor" in next(iter(de.compare({}, [w()], m, TODAY).values()))
    assert de.compare(ours(plant_name="X", unit_number="1"), [w()], m, TODAY) == {}


def run(monkeypatch, tmp_path, wnisr_rows, as_of="2026-12-30"):
    monkeypatch.setattr(de, "load_site", lambda s: {**{i: {"id": i} for i in range(1000, 1800)}, **ours()})
    pad = [{**w(), "reactorcode": f"pad{i}"} for i in range(900)]
    monkeypatch.setattr(de.json, "loads", _loads_with(json.loads, {"CN-X-1": 7, **{f"pad{i}": None for i in range(900)}}))
    monkeypatch.setattr(de, "get", lambda u: "<item><title>x</title><link>l</link></item>" if "rss" in u
                        else json.dumps({"asOf": as_of, "reactors": pad + wnisr_rows}))
    monkeypatch.setattr(de, "date", type("D", (date,), {"today": classmethod(lambda c: TODAY)}))
    monkeypatch.setattr("sys.argv", ["daily_events.py", "--state", str(tmp_path)])
    with pytest.raises(SystemExit) as e:
        de.main()
    return e.value.code


def _loads_with(real, mapping):
    def loads(s, *a, **k):
        d = real(s, *a, **k)
        return mapping if isinstance(d, dict) and "CN-Xuwei-1" in d else d
    return loads


def test_event_that_recurs_is_news_again(monkeypatch, tmp_path):
    lto = [w(reactorstatus="LTO")]
    codes = [run(monkeypatch, tmp_path, rows) for rows in (lto, lto, [w()], lto)]
    assert codes == [1, 0, 0, 1]


def test_stale_source_exits_2(monkeypatch, tmp_path):
    assert run(monkeypatch, tmp_path, [w()], as_of="2026-10-01") == 2
