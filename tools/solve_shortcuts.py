#!/usr/bin/env python3
"""Find pad timings for every arcade shortcut.

Writes ``work/arcade_shortcuts/<id>.json`` in the shape
``tools/make_combo_video.py`` and ``tools/compare_contacts.py`` read:
``{ok, gap, opp, hits, damage, sol: [[step, frames], ...]}`` where ``frames``
is one pad set per frame (``sol`` is replayed verbatim).

The distance is searched, not assumed: the catalog has jump-in cases and
close-range ones, so each case tries a few gaps and keeps the first that
replays as a continuous combo with at least one contact per step.

    python3 tools/solve_shortcuts.py                 # every shortcut
    python3 tools/solve_shortcuts.py A01 A64         # a subset
    SHORTCUT_JOBS=10 python3 tools/solve_shortcuts.py

Each worker boots its own MAME-free headless core (Snes9x libretro); the ROM
must already be built.  Progress goes to work/arcade_shortcuts/solve.log.
"""
import json
import multiprocessing as mp
import os
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = ROOT / "work" / "arcade_shortcuts"
GAPS = (26, 40, 60, 96)
BUDGET = int(os.environ.get("SHORTCUT_BUDGET", "6000"))


def quiet():
    null = os.open("/dev/null", os.O_WRONLY)
    os.dup2(null, 1)
    os.dup2(null, 2)


def solve_one(cid):
    quiet()
    import combo_solver as cs
    from arcade_shortcuts import SHORTCUTS

    char, seq, *opt = SHORTCUTS[cid]
    steps = cs.parse_seq(seq)
    opp = "iori" if char == "kyo" else "kyo"
    rig = cs.Rig()
    try:
        for gap in GAPS:
            f = cs.Search(rig, char, opp, gap=gap, power=3000,
                          max_on="max" in opt)
            log = f.solve(steps, budget=BUDGET)
            if not log:
                continue
            res = f.verify(log, minimum_hits=len(steps))
            if not res["pass"]:
                continue
            return cid, {
                "ok": 1, "gap": gap, "opp": opp,
                "hits": res["hits"], "damage": res["damage"],
                "ko": res["ko"], "continuous": res["continuous"],
                "sol": [[text, [sorted(b) for b in frames]]
                        for text, frames, _ in log],
            }
    finally:
        rig.core.close()
    return cid, None


def work(q, log_path):
    done = failed = 0
    while True:
        try:
            cid = q.get_nowait()
        except Exception:
            return
        t0 = time.time()
        try:
            cid, res = solve_one(cid)
        except Exception as exc:                      # noqa: BLE001
            cid, res = cid, {"error": repr(exc)}
        dt = time.time() - t0
        if res and res.get("ok"):
            (OUT / f"{cid}.json").write_text(json.dumps(res))
            line = f"OK   {cid} gap={res['gap']} hits={res['hits']} dmg={res['damage']} {dt:.0f}s"
            done += 1
        else:
            line = f"FAIL {cid} {res} {dt:.0f}s"
            failed += 1
        with open(log_path, "a") as fh:
            fh.write(line + "\n")


def main():
    import build_fight  # noqa: F401  (keeps the import graph warm)
    from arcade_shortcuts import SHORTCUTS

    cids = sys.argv[1:] or sorted(SHORTCUTS)
    OUT.mkdir(parents=True, exist_ok=True)
    jobs = int(os.environ.get("SHORTCUT_JOBS", "10"))
    log_path = OUT / "solve.log"
    q = mp.Queue()
    for cid in cids:
        q.put(cid)
    procs = [mp.Process(target=work, args=(q, log_path)) for _ in range(jobs)]
    for p in procs:
        p.start()
    for p in procs:
        p.join()
    ok = sum(1 for c in cids if (OUT / f"{c}.json").exists())
    print(f"resolvidos {ok}/{len(cids)}; log em {log_path.relative_to(ROOT)}")
    if ok < len(cids):
        sys.exit(1)


if __name__ == "__main__":
    main()
