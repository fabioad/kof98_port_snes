#!/usr/bin/env python3
"""One combo and one death combo for every fighter in the port.

Fighters with an arcade shortcut (tools/arcade_shortcuts.py) or an arcade
death combo already have their scripts; the rest are found by
tools/death_combo_finder.py against Kyo, replayed and checked the same way
(counter always rising; the death combo must end in a real KO).
Writes tools/roster_combos.json, read by tools/make_combo_video.py.

    KOF_TREE=<tree> python3 tools/run_roster_combos.py [fighter ...]
"""
import json, multiprocessing as mp, os, sys, time
from pathlib import Path
HERE = Path(__file__).resolve().parent
OUT = HERE / "roster_combos.json"
SECONDS = int(os.environ.get("DEATH_SECONDS", "200"))
BEAM = int(os.environ.get("DEATH_BEAM", "6"))
DEPTH = int(os.environ.get("DEATH_DEPTH", "5"))


def rle(frames):
    out = []
    for f in frames:
        f = sorted(f)
        if out and out[-1][0] == f: out[-1][1] += 1
        else: out.append([f, 1])
    return out


def case(cid, a, v, f, log, kind, v_res):
    return dict(id=cid, a=a, v=v, seq=" ".join(x[0] for x in log),
                setup={k: f.setup[k] for k in ("gap", "power", "hp1", "counter", "lead", "x1")}
                | {"max_on": f.setup["max"]},
                frames=rle(fr for _, frs, _ in log for fr in frs), kind=kind,
                note=f"{v_res['hits']} hits" + (" KO" if v_res["ko"] else ""))


def work(q):
    null = os.open("/dev/null", os.O_WRONLY); os.dup2(null, 1); os.dup2(null, 2)
    import combo_solver as cs
    import death_combo_finder as dcf
    rig = cs.Rig(); out = []
    while True:
        try: a, need = q.get_nowait()
        except Exception: return out
        v = "kyo" if a != "kyo" else "iori"
        if "combo" in need:
            for start, gap in (("j9D", 96), ("C", 30), ("2B", 30)):
                try:
                    f = dcf.Finder(rig, a, v, gap=gap)
                    b = f.search(start, beam=4, depth=3, seconds=60)
                except Exception:
                    continue
                if b[1]:
                    r = f.verify(b[1], 3)
                    if r["pass"]:
                        out.append(case(f"R-{a}-combo", a, v, f, b[1], "combo", r)); break
        if "death" in need:
            for start, gap, mx, hp1 in (("j9D", 96, True, 40), ("j9D", 84, True, 40),
                                        ("", 40, True, 40), ("j9C", 96, True, 40)):
                try:
                    f = dcf.Finder(rig, a, v, gap=gap, max_on=mx, hp1=hp1)
                    b = f.search(start, beam=BEAM, depth=DEPTH, seconds=SECONDS)
                except Exception:
                    continue
                if len(b) > 2:
                    out.append(case(f"R-{a}-death", a, v, f, b[1], "death", b[2])); break


def main():
    import build_fight as bf
    import combo_solver as cs
    import death_combo_finder as dcf
    from arcade_shortcuts import SHORTCUTS
    cat = json.loads((HERE / "kof98_death_combos.json").read_text())["combos"]
    have_combo = {v[0] for v in SHORTCUTS.values()}
    have_death = set()
    scripted = [c for c in cat if c.get("inputs")]
    if scripted:
        rig = cs.Rig()
        for c in scripted:
            i = c["inputs"]; s = i["finder"]
            f = dcf.Finder(rig, i["attacker"], i["victim"],
                           gap=s["gap"], power=s["power"], max_on=s["max"],
                           hp1=s["hp1"], counter=s["counter"], lead=s["lead"],
                           x1=s["x1"])
            frames = [set(b) for b, n in i["frames"] for _ in range(n)]
            if f.verify([("script", frames, None)], minimum_hits=2, ko=True)["pass"]:
                have_death.add(i["attacker"])
        rig.core.close()
    names = sys.argv[1:] or sorted(bf.CHARS)
    jobs = []
    for n in names:
        need = set()
        if n not in have_combo: need.add("combo")
        if n not in have_death: need.add("death")
        if need: jobs.append((n, need))
    m = mp.Manager(); q = m.Queue()
    for j in jobs: q.put(j)
    k = min(11, len(jobs)) or 1
    with mp.get_context("fork").Pool(k) as p:
        rows = sum(p.map(work, [q] * k, chunksize=1), [])
    old = json.loads(OUT.read_text()) if OUT.exists() else []
    # A new ROM can invalidate an old pad timing.  Never retain a stale KO
    # row (or a stale ordinary combo) solely because it was found before.
    rig = cs.Rig() if old else None
    keep = {}
    for row in old:
        try:
            f = dcf.Finder(rig, row["a"], row["v"], **row["setup"])
            frames = [set(b) for b, n in row["frames"] for _ in range(n)]
            valid = f.verify([("script", frames, None)],
                             minimum_hits=2 if row["kind"] == "death" else 3,
                             ko=row["kind"] == "death")
            if valid["pass"]:
                keep[row["id"]] = row
        except Exception as e:
            print(f"dropping stale roster script {row['id']}: {e}", flush=True)
    if rig is not None:
        rig.core.close()
    keep.update({r["id"]: r for r in rows})
    OUT.write_text(json.dumps(sorted(keep.values(), key=lambda r: r["id"]), indent=1) + "\n")
    got = {r["id"] for r in rows}
    for n, need in jobs:
        print(n, {x: f"R-{n}-{x}" in got for x in sorted(need)})


if __name__ == "__main__":
    main()
