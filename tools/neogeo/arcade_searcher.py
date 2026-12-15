#!/usr/bin/env python3
"""Arcade move-level search: find inputs that really execute a combo in MAME.

The port's vocabulary supplies the moves (`236B:s`, `214AC:S`, `j9D`, `2C`,
`66:run30`...); this tool lays them out as lab_combo steps, plays a batch of
candidates in one MAME session and beams on (continuous, combo, damage).

    python3 tools/neogeo/arcade_searcher.py chris --seed "214AC:S" --iters 3
    JOBS=8 python3 tools/neogeo/arcade_searcher.py chris rugal --seed "214AC:S"

Unlike arcade_replay.py (which only re-times the port's frames), the unit here
is a *move*: the search may replace or extend the sequence.
"""
import argparse, json, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))
import arcade_replay as ar                                     # noqa: E402
import death_combo_finder as dcf                               # noqa: E402

LAB = ar.LAB


def tok_steps(tok):
    """Port token -> [(offset, keys, hold)] on the lab notation."""
    t = tok.replace(":S", "").replace(":s", "").replace(":cn", "")
    if t.startswith("66"):
        return [(0, "6", 2), (2, "5", 1), (3, "6", 30)]
    jump = t.startswith("j")
    if jump:
        t = t[1:]
    digits, letters = "", ""
    for ch in t:
        if ch.isdigit():
            digits += ch
        else:
            letters += ch.upper()
    out, f = [], 0
    for d in digits:
        out.append((f, d, 3))
        f += 3
    if letters:
        d = digits[-1] if digits else "5"
        out.append((f, d + letters, 3))
    return out


def layout(seq, start=2):
    """[(tok, wait)] -> (steps, end_tick)."""
    t, out = start, []
    for tok, wait in seq:
        t += wait
        for off, keys, hold in tok_steps(tok):
            out.append((t + off, keys, hold))
        spans = tok_steps(tok)
        if spans:
            last = spans[-1]
            t = t + last[0] + last[2]
    return out, t


def parse(path):
    cur, exps = None, {}
    for line in open(path):
        if line.startswith("EXP"):
            cur = line.split()[1]
            exps[cur] = {"hp": [], "cb": []}
        elif cur:
            if line.startswith("C "):
                exps[cur]["cb"].append(int(line.split()[1]))
            elif line[:1].isdigit():
                v = line.split()
                if len(v) == 9:
                    exps[cur]["hp"].append(int(v[7]))
    out = {}
    for n, e in exps.items():
        hp, cb = e["hp"], e["cb"]
        if not hp:
            continue
        drops = [(i, a - b) for i, (a, b) in enumerate(zip(hp, hp[1:])) if b < a]
        cont, last = True, 0
        for _, c in [(i, cb[i]) for i in range(len(cb))]:
            if c < last and last:
                cont = False
            last = max(last, c)
        out[n] = {"hits": len(drops), "combo": max(cb or [0]),
                  "damage": hp[0] - min(hp), "continuous": cont and bool(drops)}
    return out


def run_batch(char, cid, cands, dist, pre):
    script = LAB / f"{cid}.mv.s"
    lines = []
    for n, seq in enumerate(cands):
        steps, end = layout(seq)
        body = ",".join(f"{t}:{k}:{h}" for t, k, h in steps)
        lines.append(f"m{n} {dist} {pre}{body} len={end + 120}\n")
    script.write_text("".join(lines))
    log = LAB / f"{cid}.mv.log"
    env = dict(os.environ, LAB_POW="1081E8=A0 1081EA=40 10821F=8")
    subprocess.run(["bash", str(ROOT / "tools/neogeo/lab_combo.sh"), char,
                    str(script), str(log), cid], env=env, cwd=str(ROOT))
    return parse(log)


def vocabulary(char):
    su, sp, cn = dcf.vocabulary(char)
    toks = list(cn) + list(su) + ["5A", "5B", "5C", "5D", "2A", "2B", "2C", "2D"]
    seen, out = set(), []
    for t in toks:
        if t not in seen:
            seen.add(t)
            out.append(t)
    return out


def search(char, seed, iters, beam, dist, top):
    if char not in ar.STATES:
        return char, {"skip": f"no arcade state for {char}"}
    pre = ""
    vocab = vocabulary(char)
    init = [(t, 8) for t in seed.split()]
    frontier = [init]
    best = None
    for it in range(iters):
        cands = []
        for seq in frontier:
            for tok in vocab:
                for wait in (0, 6, 14, 24, 36):
                    cands.append(seq + [(tok, wait)])
        cands = cands[:top]
        res = run_batch(char, char, cands, dist, pre)
        scored = []
        for n, seq in enumerate(cands):
            r = res.get(f"m{n}")
            if r:
                # prioritize a long combo; continuity only breaks ties
                scored.append(((r["combo"], r["damage"], r["continuous"]), seq, r))
        if not scored:
            break
        scored.sort(key=lambda x: x[0], reverse=True)
        print(f"{char} it{it}: {scored[0][0]} {scored[0][2]}", flush=True)
        if best is None or scored[0][0] > best[0]:
            best = (scored[0][0], scored[0][1], scored[0][2])
        frontier = [s for _, s, _ in scored[:beam]]
    return char, best


def _work(a):
    return search(*a)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("chars", nargs="+")
    ap.add_argument("--seed", default="")
    ap.add_argument("--iters", type=int, default=3)
    ap.add_argument("--beam", type=int, default=6)
    ap.add_argument("--top", type=int, default=120)
    ap.add_argument("--dist", type=int, default=40)
    a = ap.parse_args()
    jobs = int(os.environ.get("JOBS", "1"))
    args = [(c, a.seed, a.iters, a.beam, a.dist, a.top) for c in a.chars]
    if jobs <= 1:
        for x in args:
            print(search(*x), flush=True)
    else:
        with ProcessPoolExecutor(jobs) as ex:
            for c, out in ex.map(_work, args):
                print(c, out, flush=True)


if __name__ == "__main__":
    main()
