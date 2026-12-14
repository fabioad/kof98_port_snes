#!/usr/bin/env python3
"""Script D01-D50 (tools/kof98_death_combos.json) on the built ROM.

Each entry starts the way the arcade video does (jump-in, counter hit, MAX,
red life) and tools/death_combo_finder.py completes it to a KO.  Only a
replay that keeps the counter rising to a real KO is written back, as
run-length pad frames under "inputs".  Entries that fail keep inputs = null.

    KOF_TREE=<tree> python3 tools/run_death_combos.py [D01 D02 ...]
"""
import json, multiprocessing as mp, os, sys, time
from pathlib import Path
HERE = Path(__file__).resolve().parent
CATALOG = HERE / "kof98_death_combos.json"
PROGRESS = os.environ.get("DEATH_PROGRESS")      # optional progress file
# Search budget per setup attempt (seconds, beam width, depth).
SECONDS = int(os.environ.get("DEATH_SECONDS", "150"))
BEAM = int(os.environ.get("DEATH_BEAM", "6"))
DEPTH = int(os.environ.get("DEATH_DEPTH", "5"))

# id: (attacker, victim, opening, flags)  ct = victim attacks first (counter
# hit), ex = attacker on red life (free supers), max = MAX mode before.
PLAN = {
    "D01": ("kyo", "mature", "", "ct ex max"),
    "D02": ("daimon", "billy", "j9D", "ct"),
    "D03": ("benimaru", "billy", "j9D", "ct"),
    "D04": ("andy", "billy", "j9D", "ct"),
    "D05": ("terry", "chizuru", "", "ct ex"),
    "D06": ("joe", "yamazaki", "", "ct ex"),
    "D07": ("ryo", "chris", "j9D", "ct ex"),
    "D08": ("robert", "chris", "j9D", "ct ex"),
    "D09": ("yuri", "chris", "j9D", "ct ex"),
    "D10": ("leona", "chin", "j9D", "ct"),
    "D11": ("ralf", "billy", "j9C", "ct"),
    "D12": ("clark", "ralf", "j9D", ""),
    "D13": ("athena", "billy", "j9D", ""),
    "D14": ("kensou", "billy", "j9D", "ct"),
    "D15": ("chin", "billy", "j9D", ""),
    "D16": ("chizuru", "billy", "j9D", "ct"),
    "D17": ("king", "billy", "", "ct ex"),
    "D18": ("mai", "choi", "", "ct max"),
    "D19": ("kim", "terry", "", ""),
    "D20": ("chang", "saisyu", "j9D", ""),
    "D21": ("choi", "chin", "", "ct"),
    "D22": ("yashiro", "athena", "", "ct"),
    "D23": ("shermie", "chin", "j9D", "ct"),
    "D24": ("chris", "billy", "j9D", ""),
    "D25": ("yamazaki", "brian", "", ""),
    "D26": ("mary", "terry", "j9D", "ct"),
    "D27": ("billy", "robert", "", "ct"),
    "D28": ("iori", "billy", "j9D", "ct ex"),
    "D29": ("mature", "terry", "j9D", "ct"),
    "D30": ("vice", "daimon", "", "ct ex"),
    "D31": ("heidern", "athena", "", "ct"),
    "D32": ("takuma", "brian", "j9D", "ct max"),
    "D33": ("saisyu", "billy", "j9D", "ct ex"),
    "D34": ("heavyd", "terry", "", ""),
    "D35": ("lucky", "mature", "", "ct ex"),
    "D36": ("brian", "chang", "", "ct ex"),
    "D37": ("kyo", "athena", "j9D", ""),
    "D38": ("shingo", "billy", "", "ct"),
    "D39": ("rugal", "billy", "j9D", "ct"),
    "D40": ("terry", "choi", "j9D", "ct"),
    "D41": ("andy", "choi", "", "ct"),
    "D42": ("joe", "billy", "j9D", ""),
    "D43": ("robert", "choi", "j9D", "ct"),
    "D44": ("yuri", "choi", "j9D", "ct"),
    "D45": ("mai", "andy", "", "ct ex"),
    "D46": ("billy", "mary", "", ""),
    "D47": ("yashiro", "mature", "", "ct ex"),
    "D48": ("shermie", "billy", "j9D", "ct"),
    "D49": ("chris", "yashiro", "j9D", "ct"),
    "D50": ("omegarugal", "brian", "j9D", ""),
}


# PJ (run with the projectile) opening: "236A:mv" fires the special without
# requiring a hit, "66:run40" double-taps forward and runs 40 ticks.  Only the
# combos whose arcade video actually runs behind a shot are listed.
PJ_OPEN = {
    "D07": "236A:mv 66:run40",      # Ryo Reppuken
    "D09": "236A:mv 66:run40",      # Yuri Ko'ou Ken
    "D14": "236A:mv 66:run40",      # Kensou Choukyuudan
    "D31": "236B:mv 66:run40",      # Heidern Cross Cutter
    "D39": "236A:mv 66:run40",      # Rugal Reppuken
}


def pj_attempts(cid, flags):
    """Projectile openings, from the most faithful to the permissive."""
    start = PJ_OPEN.get(cid)
    if not start:
        return []
    f = set(flags.split())
    out = []
    for relax in (0, 1):
        for gap in (84, 96, 120):
            out.append(dict(start=start, gap=gap,
                            max_on="max" in f or relax >= 1,
                            hp1=40 if ("ex" in f or relax >= 1) else None,
                            counter=None, relax=relax))
    return out


def attempts(start, flags):
    """Setups from the most faithful to the most permissive."""
    f = set(flags.split())
    gaps = (96, 84) if start.startswith("j") else (40, 60)
    out = []
    for relax in (0, 1, 2):
        ct = "ct" in f
        ex = "ex" in f or relax >= 1
        mx = "max" in f or relax >= 1
        st = start if relax < 2 else ("j9D" if not start else "")
        for gap in gaps if relax < 2 else (96, 40):
            out.append(dict(start=st, gap=gap, max_on=mx, hp1=40 if ex else None,
                            counter="C" if ct and not st else None, relax=relax))
    return out


def rle(frames):
    out = []
    for f in frames:
        f = sorted(f)
        if out and out[-1][0] == f: out[-1][1] += 1
        else: out.append([f, 1])
    return out


def work(q):
    null = os.open("/dev/null", os.O_WRONLY); os.dup2(null, 1); os.dup2(null, 2)
    import combo_solver as cs
    import death_combo_finder as dcf
    rig = cs.Rig(); res = {}
    while True:
        try: cid = q.get_nowait()
        except Exception: return res
        a, v, start, flags = PLAN[cid]; t0 = time.time(); best = None
        for att in attempts(start, flags) + pj_attempts(cid, flags):
            kw = {k: att[k] for k in ("gap", "max_on", "hp1", "counter")}
            try:
                f = dcf.Finder(rig, a, v, **kw)
                b = f.search(att["start"], beam=BEAM, depth=DEPTH, seconds=SECONDS)
            except Exception as e:
                best = best or {"error": repr(e)}; continue
            if len(b) > 2:
                log = b[1]
                res[cid] = {"setup": f.setup, "relaxed": att["relax"],
                            "opening": att["start"],
                            "steps": [x[0] for x in log],
                            "frames": rle(fr for _, frs, _ in log for fr in frs),
                            "hits": b[2]["hits"], "damage": b[2]["damage"],
                            "ko": True, "seconds": round(time.time() - t0)}
                break
            if not best or (b[0] or 0) > best.get("damage", 0):
                best = {"damage": b[0], "steps": [x[0] for x in b[1] or ()],
                        "setup": f.setup}
        else:
            res[cid] = {"ko": False, "best": best, "seconds": round(time.time() - t0)}
        if PROGRESS:                         # one line per finished combo
            with open(PROGRESS, "a") as f:
                f.write(f"{cid} {'KO' if res[cid].get('ko') else '--'} {res[cid]['seconds']}s\n")


def main():
    ids = sys.argv[1:] or sorted(PLAN)
    if PROGRESS:
        open(PROGRESS, "w").close()
    m = mp.Manager(); q = m.Queue()
    for i in ids: q.put(i)
    n = min(11, len(ids))
    with mp.get_context("fork").Pool(n) as p:
        parts = p.map(work, [q] * n, chunksize=1)
    found = {k: v for part in parts for k, v in part.items()}
    cat = json.loads(CATALOG.read_text())
    for c in cat["combos"]:
        r = found.get(c["id"])
        if not r: continue
        if r.get("ko"):
            a, v = PLAN[c["id"]][:2]
            c["inputs"] = {"attacker": a, "victim": v,
                           "finder": r["setup"], "frames": r["frames"],
                           "ko": True, "relaxed": r["relaxed"],
                           "steps": r["steps"], "hits": r["hits"]}
            c["status"] = "scripted" if not r["relaxed"] else "scripted_relaxed"
        else:
            c["inputs"] = None; c["status"] = "no_ko_found"; c["port_best"] = r["best"]
    CATALOG.write_text(json.dumps(cat, indent=1, ensure_ascii=False) + "\n")
    for i in ids:
        r = found.get(i, {})
        print(i, PLAN[i][:2], "KO" if r.get("ko") else "--", r.get("relaxed"),
              r.get("steps") or (r.get("best") or {}).get("steps"),
              r.get("hits"), r.get("seconds"))


if __name__ == "__main__":
    main()
