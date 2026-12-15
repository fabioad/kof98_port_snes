#!/usr/bin/env python3
"""Search arcade inputs with MAME (beam over the timing of each press).

The port's solved frames give the move order; this tool re-times that order
against the real game.  A candidate is a list of (tick, keys, hold) steps; each
iteration shifts single presses by +-2..8 frames (and grows holds), writes all
candidates as EXP lines of one lab_combo script, runs MAME once and keeps the
best `beam` by (continuous, combo, damage).

    python3 tools/neogeo/arcade_search.py A10 [A06 ...]
    JOBS=8 python3 tools/neogeo/arcade_search.py A10 A06     # one MAME each
"""
import argparse, json, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))
import arcade_replay as ar                                    # noqa: E402
from arcade_shortcuts import SHORTCUTS                        # noqa: E402

LAB = ar.LAB
SC = ar.SC


def score(r):
    return (bool(r["continuous"]), r["combo"], r["damage"])


def neighbours(steps):
    out = []
    for i in range(len(steps)):
        for d in (-8, -6, -4, -2, 2, 4, 6, 8):
            cand = []
            for j, (t, k, h) in enumerate(steps):
                nt = t + (d if j >= i else 0)
                if nt < 1:
                    nt = 1
                cand.append([nt, k, h])
            out.append(Cand(cand))
    # longer holds (the arcade often wants the button down longer)
    for i in range(len(steps)):
        cand = [list(s) for s in steps]
        cand[i][2] += 6
        out.append(Cand(cand))
    return out


def run_script(char, cid, cands, pre, end, tag):
    script = LAB / f"{cid}.{tag}.s"
    lines = []
    for n, steps in enumerate(cands):
        body = ",".join(f"{t}:{k}:{h}" for t, k, h in steps)
        lines.append(f"{tag}{n} {cands[n].dist} {pre}{body} len={end + 200}\n")
    script.write_text("".join(lines))
    log = LAB / f"{cid}.{tag}.log"
    env = dict(os.environ, LAB_POW="1081E8=A0 1081EA=40 10821F=8")
    subprocess.run(["bash", str(ROOT / "tools/neogeo/lab_combo.sh"), char,
                    str(script), str(log), cid], env=env, cwd=str(ROOT))
    return ar.parse(log)


class Cand(list):
    dist = 28


def search(cid, iters=5, beam=6, top=90):
    char, seq, *opt = SHORTCUTS[cid]
    d = json.loads((SC / f"{cid}.json").read_text())
    frames = [set(f) for _, fr in d["sol"] for f in fr]
    st, end = ar.steps(frames, 92 if "max" in opt else 2)
    pre = "2:ABC:4," if "max" in opt else ""
    LAB.mkdir(parents=True, exist_ok=True)
    base = Cand([[t, k, h] for t, k, h in st])
    base.dist = round(d["gap"] * 1.08)
    best = None
    frontier = [base]
    for it in range(iters):
        cands = []
        for c in frontier:
            neigh = neighbours(c)
            # keep the batch bounded per iteration
            step = max(1, top // max(1, len(frontier)))
            cands.extend(neigh[:step])
        if not cands:
            break
        for n, c in enumerate(cands):
            c.dist = frontier[min(n * len(frontier) // len(cands), len(frontier) - 1)].dist
        res = run_script(char, cid, cands, pre, end, f"i{it}")
        scored = []
        for n, c in enumerate(cands):
            r = res.get(f"i{it}{n}")
            if r:
                scored.append((score(r), c, r))
        if not scored:
            break
        scored.sort(key=lambda x: x[0], reverse=True)
        topk = scored[:beam]
        print(f"{cid} iter{it}: best {topk[0][0]} {topk[0][2]}", flush=True)
        if best is None or topk[0][0] > best[0]:
            best = (topk[0][0], topk[0][1], topk[0][2])
        frontier = [c for _, c, _ in topk]
        if topk[0][2]["combo"] >= d.get("hits", 999):
            break
    if not best:
        return cid, None
    if best[2]["combo"] > 0:
        cur = json.loads((SC / "arcade_replay.json").read_text())
        old = cur.get(cid, {})
        if best[2]["continuous"] and best[2]["combo"] > old.get("combo", 0):
            cur[cid] = {"variant": "search", **best[2], "port_hits": d.get("hits"),
                        "dist": best[1].dist, "script": list(best[1]),
                        "tried": iters * top}
            (SC / "arcade_replay.json").write_text(
                json.dumps(cur, indent=1, sort_keys=True) + "\n")
            return cid, {"grabbed": best[2], "was": old.get("combo")}
    return cid, {"no_gain": best[2], "was": json.loads(
        (SC / "arcade_replay.json").read_text()).get(cid, {}).get("combo")}


def _work(args):
    cid, iters, beam = args
    return cid, search(cid, iters, beam)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ids", nargs="+")
    ap.add_argument("--iters", type=int, default=5)
    ap.add_argument("--beam", type=int, default=6)
    a = ap.parse_args()
    jobs = int(os.environ.get("JOBS", "1"))
    if jobs <= 1:
        for cid in a.ids:
            print(cid, search(cid, a.iters, a.beam), flush=True)
    else:
        with ProcessPoolExecutor(jobs) as ex:
            for cid, out in ex.map(_work, [(c, a.iters, a.beam) for c in a.ids]):
                print(cid, out, flush=True)


if __name__ == "__main__":
    main()
