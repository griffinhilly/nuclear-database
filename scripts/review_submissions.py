"""Review reader correction submissions from every Fly machine.

purpose:  list new "Suggest a correction" submissions and mark them accepted or declined.
          Accepting also adds a public line to data/contributions.json (commit + deploy to
          publish it on /contributions). The data change itself still goes through a migration.
inputs:   the live site's /admin/api/submissions endpoints, one call per Fly machine
          (each machine keeps its own /data/submissions.db). Admin credential: env NDB_ADMIN_TOKEN,
          else the file ~/.config/nuclear-database/admin_token (never in the repo).
          Machine ids: --machines a,b,c, else `flyctl machines list --json`.
outputs:  status updates on the machine that holds each row; data/contributions.json on accept.
usage:
  python scripts/review_submissions.py list [--all]
  python scripts/review_submissions.py accept MACHINE:ID "Public one-line summary of the update"
  python scripts/review_submissions.py decline MACHINE:ID
  python scripts/review_submissions.py erase someone@example.com [--name]   # every machine
  python scripts/review_submissions.py check    # exit 3 if any new submissions (for a scheduled task)
  options: --site URL (default env NDB_SITE_URL or https://nuclear-database.fly.dev)
           --machines id1,id2    --local (talk to http://127.0.0.1:5001, no machine routing)
          list, check and erase go on past a machine that fails, report it, and exit 2 at the end.
          check exits 3 when it saw new submissions (even if a machine failed), 2 if a machine
          failed and none were seen, 0 if all machines answered with none. erase exits 1 when
          no row matched (typo guard).
last_run: 2026-11-06
"""
import http.client
import json
import os
import subprocess
import sys
import urllib.error
import urllib.request
from datetime import date
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
ROOT = Path(__file__).resolve().parent.parent
CONTRIB = ROOT / "data" / "contributions.json"
CRED_FILE = Path.home() / ".config" / "nuclear-database" / "admin_token"
FLYCTL = [Path.home() / ".fly" / "bin" / "flyctl.exe.old", Path.home() / ".fly" / "bin" / "flyctl.exe"]


def opt(argv, name, default=None):
    if name in argv:
        i = argv.index(name)
        val = argv[i + 1]
        del argv[i:i + 2]
        return val
    return default


def credential():
    v = os.environ.get("NDB_ADMIN_TOKEN", "").strip()
    if not v and CRED_FILE.exists():
        v = CRED_FILE.read_text(encoding="utf-8").strip()
    if not v:
        sys.exit(f"No admin credential: set NDB_ADMIN_TOKEN or write it to {CRED_FILE}")
    return v


def machine_ids():
    for exe in FLYCTL:
        if exe.exists():
            try:
                out = subprocess.run([str(exe), "machines", "list", "--json", "-a", "nuclear-database"],
                                     capture_output=True, text=True, timeout=60)
                if out.returncode == 0:
                    return [m["id"] for m in json.loads(out.stdout) if m.get("state") != "destroyed"]
            except (OSError, ValueError, subprocess.TimeoutExpired):
                continue
    sys.exit("Could not list Fly machines; pass --machines id1,id2,id3")


class MachineError(Exception):
    pass


def call(site, path, machine, cred, body=None):
    headers = {"Authorization": f"Bearer {cred}", "User-Agent": "review-submissions"}
    if machine != "local":
        headers["fly-force-instance-id"] = machine
    data = None
    if body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(site + path, data=data, headers=headers, method="POST" if data else "GET")
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        raise MachineError(f"{machine}: HTTP {e.code} on {path}") from e
    except (urllib.error.URLError, OSError, ValueError, http.client.HTTPException) as e:
        raise MachineError(f"{machine}: {type(e).__name__}: {e} on {path}") from e


def each_machine(machines, fn):
    """Run fn(machine) on every machine; a failure is reported and skipped, not fatal.
    Returns the list of failure messages."""
    failed = []
    for m in machines:
        try:
            fn(m)
        except MachineError as e:
            print(f"FAILED {e}  (skipped; other machines still checked)")
            failed.append(str(e))
        except (KeyError, TypeError) as e:
            print(f"FAILED {m}: unexpected response ({type(e).__name__}: {e})  (skipped)")
            failed.append(f"{m}: unexpected response")
    return failed


def main(argv):
    local = "--local" in argv
    if local:
        argv.remove("--local")
    site = opt(argv, "--site", os.environ.get("NDB_SITE_URL", "https://nuclear-database.fly.dev")).rstrip("/")
    machines = opt(argv, "--machines")
    if local:
        site, machines = "http://127.0.0.1:5001", ["local"]
    else:
        machines = machines.split(",") if machines else machine_ids()
    cred = credential()
    cmd = argv[0] if argv else "list"

    if cmd in ("list", "check"):
        q = "?status=all" if "--all" in argv else ""
        total = 0

        def one(m):
            nonlocal total
            res = call(site, "/admin/api/submissions" + q, m, cred)
            if res.get("machine") not in (m, "local"):
                print(f"WARNING: asked for machine {m}, answered by {res.get('machine')}")
            total += len(res["submissions"])
            if cmd == "check":
                print(f"{m}: {len(res['submissions'])} new")
                return
            for r in res["submissions"]:
                print(f"{m}:{r['id']} [{r['status']}] {r['created_at']}  {r['page_title']} ({r['page_url']})")
                print(f"   what:     {r['what']}")
                print(f"   proposed: {r['proposed']}")
                print(f"   source:   {r['source']}")
                print(f"   from:     {r['name'] or '-'} <{r['email'] or '-'}>  credit_ok={r['credit_ok']}")

        failed = each_machine(machines, one)
        print(f"{total} submission(s) across {len(machines) - len(failed)} of {len(machines)} machine(s)")
        if cmd == "check" and total:
            return 3
        return 2 if failed else 0

    if cmd == "erase" and len(argv) >= 2 and "@" in argv[1]:
        body = {"email": argv[1], "name": "--name" in argv}
        erased = 0

        def one(m):
            nonlocal erased
            res = call(site, "/admin/api/erase", m, cred, body)
            if res.get("machine") not in (m, "local"):
                print(f"WARNING: asked for machine {m}, answered by {res.get('machine')}")
            print(f"{m}: erased from {res['erased']} row(s)")
            erased += res["erased"]

        failed = each_machine(machines, one)
        print(f"{erased} row(s) erased across {len(machines) - len(failed)} of {len(machines)} machine(s)")
        if any(e.get("credit") for e in (json.loads(CONTRIB.read_text(encoding="utf-8")) if CONTRIB.exists() else [])):
            print(f"Note: {CONTRIB.relative_to(ROOT)} holds public credit names; erase does not touch it.")
        if failed:
            return 2
        if not erased:
            print("No row matched that email on any machine that answered. Check the spelling.")
            return 1
        return 0

    if cmd in ("accept", "decline") and len(argv) >= 2 and ":" in argv[1]:
        try:
            return resolve(site, cred, cmd, argv)
        except MachineError as e:
            sys.exit(str(e))

    print(__doc__)
    return 1


def resolve(site, cred, cmd, argv):
    """accept / decline one submission on one machine."""
    m, sid = argv[1].rsplit(":", 1)
    status = "accepted" if cmd == "accept" else "declined"
    summary = argv[2] if len(argv) > 2 else None
    if status == "accepted" and not summary:
        print("accept needs a public one-line summary")
        return 1
    rows = {str(r["id"]): r for r in call(site, "/admin/api/submissions?status=all", m, cred)["submissions"]}
    if sid not in rows:
        sys.exit(f"No submission {sid} on machine {m}")
    res = call(site, f"/admin/api/submissions/{sid}", m, cred, {"status": status, "public_summary": summary})
    print(f"{res['updated']} row(s) marked {status} on {res['machine']}")
    if status == "accepted" and res["updated"]:
        r = rows[sid]
        entries = json.loads(CONTRIB.read_text(encoding="utf-8")) if CONTRIB.exists() else []
        entries.append({"date": date.today().isoformat(), "summary": summary,
                        "page_url": r["page_url"], "page_title": r["page_title"],
                        "credit": r["name"] if r["credit_ok"] and (r["name"] or "").strip() else None,
                        "ref": f"{m}:{sid}"})
        CONTRIB.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Added to {CONTRIB.relative_to(ROOT)}; commit and deploy to publish.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
