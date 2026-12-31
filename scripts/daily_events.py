"""Daily events check: tell us within a day when a reactor starts, connects, pauses or closes.

Purpose: the monthly PRIS check (freshness_check.py) lags; IAEA records events weeks late. This compares the LIVE site
  with two faster public sources and lists only what is new since the last run.
Sources: (1) WNISR DataViz data file (reactor dates and status); (2) World Nuclear News RSS (last ~2 weeks of headlines).
  Both are alerts only, never the source of a value: every change still needs a fetched document and a migration.
Inputs:  the live site's /api/explore (or --site URL); data/wnisr_reactor_map.json (WNISR code -> reactors.id).
Outputs: <state dir>/<date>.txt report; <state dir>/state.json (what was already reported).
Usage:   python scripts/daily_events.py [--state DIR] [--all]     --all repeats items already reported
Exit:    0 nothing new, 1 new items, 2 a source or the site could not be read (never silent).
last_run: 2026-12-30
"""
import argparse
import html
import json
import os
import re
import sys
import urllib.request
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = "https://database.radiantenergygroup.com"
WNISR = "https://dv.worldnuclearreport.org/data.json"
WNN = "https://www.world-nuclear-news.org/rss"
STATUS = {"O": "Running", "LTO": "Suspended", "PS": "Closed", "C": "Under construction", "ABAN": "Abandoned"}
DATES = [("constructionstartdate", "construction_start", "construction start"),
         ("gridconnectiondate", "grid_connection", "grid connection"),
         ("commercialoperationdate", "commercial_operation", "commercial operation"),
         ("closuredate", "permanent_shutdown", "closure")]
STALE_DAYS = 45  # WNISR's file normally carries today's date
LOOKBACK_DAYS = 400  # older date differences are definitions or history, not news
HEADLINE = re.compile(r"grid|critical|first concrete|under construction|construction (?:start|begin|of)|under way|"
                      r"commercial operation|enters? (?:operation|service)|fuel load|restart|shut ?down|closure|closes|"
                      r"retire|suspend|cancel|uprate|returns? to|resum|(?:nuclear|safety.related) concrete|permanently shut|ceases? operat|offline|reconnect|"
                      r"licen[cs]e (?:renew|exten)", re.I)


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (daily reactor events check)"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8")


def load_site(site):
    d = json.loads(get(site + "/api/explore"))
    return {r["id"]: r for r in (dict(zip(d["cols"], row)) for row in d["rows"])}


def resolve(target, ours):
    """Map value -> our id. A name ("Xuwei 2") stands for a reactor whose id is not fixed until its migration runs."""
    if isinstance(target, str):
        return next((i for i, r in ours.items() if f"{r['plant_name']} {r['unit_number']}".strip() == target), None)
    return target


def compare(ours, wnisr, mapping, today):
    """Differences as {stable key: sentence}. A key changes when either side's value changes, so a new value is news."""
    since, out = (today - timedelta(days=LOOKBACK_DAYS)).isoformat(), {}
    for w in wnisr:
        code, name, theirs = w["reactorcode"], f"{w['reactorname']} ({w['country']})", STATUS.get(w["reactorstatus"], w["reactorstatus"])
        named = isinstance(mapping.get(code), str)
        target = resolve(mapping.get(code), ours)
        if code not in mapping or (named and target is None):
            start = w.get("constructionstartdate") or ""
            out[f"unmapped|{code}|{theirs}"] = f"{name}: WNISR lists it ({theirs}, construction start {start or 'unknown'}); we have no matching reactor"
            continue
        if target is None:  # reviewed: deliberately not in our reactors table
            continue
        r = ours.get(target)
        if r is None:
            out[f"gone|{code}"] = f"{name}: mapped to our id {target}, which the site no longer shows"
            continue
        if theirs != r["status"]:
            out[f"status|{code}|{theirs}|{r['status']}"] = f"{name}: we say {r['status']}, WNISR says {theirs}"
        for a, b, label in DATES:
            t, o = w.get(a) or "", str(r.get(b) or "")
            if t >= since and t[:7] != o[:7]:
                out[f"{b}|{code}|{t}|{o}"] = f"{name}: {label} {t} in WNISR, {o or 'blank'} on our site"
    return out


def headlines(rss):
    out = {}
    for item in re.findall(r"<item>(.*?)</item>", rss, re.S):
        field = lambda t: html.unescape(re.sub(r"<!\[CDATA\[|\]\]>|<[^>]+>", "", (re.search(rf"<{t}>(.*?)</{t}>", item, re.S) or ["", ""])[1])).strip()
        title, link = field("title"), field("link")
        if link and HEADLINE.search(title + " " + field("description")):
            out["wnn|" + link] = f"{title} | {field('pubDate')[5:16]} | {link}"
    return out


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser()
    ap.add_argument("--site", default=SITE)
    ap.add_argument("--state", default=str(ROOT / "audit" / "freshness" / "daily"))
    ap.add_argument("--all", action="store_true")
    a = ap.parse_args()
    state_dir = Path(a.state)
    state_dir.mkdir(parents=True, exist_ok=True)
    state_file = state_dir / "state.json"
    seen = json.loads(state_file.read_text(encoding="utf-8")) if state_file.exists() else {}
    today, failed, sections = date.today(), [], []
    try:
        ours, mapping = load_site(a.site), json.loads((ROOT / "data" / "wnisr_reactor_map.json").read_text(encoding="utf-8"))
        w = json.loads(get(WNISR))
        if len(ours) < 700 or len(w["reactors"]) < 800:
            raise ValueError(f"too few rows (site {len(ours)}, WNISR {len(w['reactors'])})")
        if (today - date.fromisoformat(w["asOf"][:10])).days > STALE_DAYS:
            raise ValueError(f"WNISR file is stale (as of {w['asOf']})")
        sections.append((f"Differences from WNISR (as of {w['asOf']})", compare(ours, w["reactors"], mapping, today)))
        # a difference that has gone away is forgotten, so the same event is news if it happens again
        seen = {k: v for k, v in seen.items() if k.startswith("wnn|") or k in sections[-1][1]}
    except Exception as e:
        failed.append(f"WNISR comparison: {type(e).__name__}: {e}")
    try:
        found = get(WNN)
        if "<item>" not in found:
            raise ValueError("feed has no items")
        sections.append(("World Nuclear News headlines to read", headlines(found)))
    except Exception as e:
        failed.append(f"World Nuclear News feed: {type(e).__name__}: {e}")

    lines, n_new = [f"Daily events check {today}"], 0
    for title, items in sections:
        new = {k: v for k, v in items.items() if a.all or k not in seen}
        n_new += len(new)
        lines.append(f"\n{title}: {len(new)} new, {len(items) - len(new)} already reported")
        lines += [f"  - {v}" for v in new.values()]
        seen.update({k: seen.get(k, today.isoformat()) for k in items})
    lines += [f"\nFAILED {f}" for f in failed]
    text = "\n".join(lines) + "\n"
    print(text)
    with open(state_dir / f"{today}.txt", "a", encoding="utf-8") as f:
        f.write(text + "\n")
    tmp = state_file.with_suffix(".tmp")
    tmp.write_text(json.dumps(seen, indent=0, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, state_file)
    sys.exit(2 if failed else 1 if n_new else 0)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # exit 1 means "new items", so a crash must not use it
        print(f"FAILED {type(e).__name__}: {e}")
        sys.exit(2)
