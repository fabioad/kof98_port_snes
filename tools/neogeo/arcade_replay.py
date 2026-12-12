#!/usr/bin/env python3
"""Play the port's shortcut scripts on the arcade (MAME) and compare.

For each case of work/arcade_shortcuts/Axx.json the pad frames the port used
are turned into tools/neogeo/lab_combo.lua steps and played from the same
distance on the KOF '98 round-start state.  Timing variants shift one press
(and everything after it) by up to 4 frames, because the two games do not
share frame data.  The best arcade run (highest unbroken combo counter) is
written to work/arcade_shortcuts/arcade_replay.json and, with --record, also
recorded to work/videos/arcade_takes/<id>.avi for the side-by-side video.

    python3 tools/neogeo/arcade_replay.py [A01 ...] [--record]
"""
import argparse, json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from arcade_shortcuts import SHORTCUTS                       # noqa: E402
SC = ROOT / "work" / "arcade_shortcuts"
TAKES = ROOT / "work" / "videos" / "arcade_takes"
LAB = Path(os.environ.get("LAB_TMP", Path.home() / ".cache/kof98_lab/mame_tmp"))
STATES = {p.stem[3:] for p in (ROOT / "work/neogeo/states3/kof98").glob("2p_*.sta")}
DIRS = {frozenset(): "", frozenset({5}): "2", frozenset({5, 7}): "3",
        frozenset({7}): "6", frozenset({4, 7}): "9", frozenset({4}): "8",
        frozenset({4, 6}): "7", frozenset({6}): "4", frozenset({5, 6}): "1"}
BTN = {1: "A", 0: "B", 9: "C", 8: "D"}


def keys(f):
    d = DIRS.get(frozenset(x for x in f if x in (4, 5, 6, 7)), "")
    return d + "".join(BTN[b] for b in sorted(f) if b in BTN)


def steps(frames, start=2):
    """[(t, keys, hold)] from per-frame pad sets."""
    out, t = [], start
    for f in frames:
        k = keys(f)
        if k and out and out[-1][1] == k and out[-1][0] + out[-1][2] == t:
            out[-1][2] += 1
        elif k:
            out.append([t, k, 1])
        t += 1
    return out, t


def variants(st):
    """The script, then one press moved by -4..+4 with the rest following."""
    presses = [i for i, s in enumerate(st) if re.search("[ABCD]", s[1])]
    yield "v0", st
    for i in presses[1:]:
        for d in (-4, -3, -2, -1, 1, 2, 3, 4):
            yield f"p{i}{d:+d}", [[t + (d if j >= i else 0), k, h] for j, (t, k, h) in enumerate(st)]


def parse(log):
    exps, cur = {}, None
    for line in open(log):
        if line.startswith("EXP"):
            cur = line.split()[1]; exps[cur] = {"hp": [], "combo": []}
        elif line.startswith("C ") and cur:
            exps[cur]["combo"].append(int(line.split()[1]))
        elif cur and line[:1].isdigit() or line[:1] == "-":
            v = line.split()
            if len(v) == 9: exps[cur]["hp"].append(int(v[7]))
    res = {}
    for n, e in exps.items():
        hp, cb = e["hp"], e["combo"]
        hits, broke, last = 0, False, 0
        for i in range(1, min(len(hp), len(cb))):
            if hp[i] < hp[i - 1]:
                hits += 1
                if cb[i] <= last: broke = True
                last = cb[i]
            elif cb[i] < last and cb[i] == 0 and hits:
                last = 0
        res[n] = {"hits": hits, "combo": max(cb or [0]), "damage": (hp[0] - min(hp)) if hp else 0,
                  "continuous": not broke and hits > 0 and max(cb or [0]) >= hits}
    return res


def run(cid, record=False):
    char, seq, *opt = SHORTCUTS[cid]
    if char not in STATES:
        return cid, {"skip": f"no arcade state for {char}"}
    d = json.loads((SC / f"{cid}.json").read_text())
    frames = [set(f) for _, fr in d["sol"] for f in fr]
    st, end = steps(frames, 92 if "max" in opt else 2)
    pre = "2:ABC:4," if "max" in opt else ""
    script = LAB / f"{cid}.s"; LAB.mkdir(parents=True, exist_ok=True)
    vs, dists = [], {}
    for scale in (1.08, 1.4):
        dist = round(d["gap"] * scale)
        for name, v in variants(st):
            name = f"{name}@{dist}"
            vs.append((name, v)); dists[name] = dist
    with open(script, "w") as f:
        for name, v in vs:
            f.write(f"{name} {dists[name]} {pre}{','.join(f'{t}:{k}:{h}' for t, k, h in v)} len={end + 200}\n")
    log = LAB / f"{cid}.log"
    env = dict(os.environ, LAB_POW="1081E8=A0 1081EA=40 10821F=8" if "max" in opt or ":S" in seq else "1081E8=A0 1081EA=40 10821F=8")
    subprocess.run(["bash", str(ROOT / "tools/neogeo/lab_combo.sh"), char, str(script), str(log), cid], env=env)
    res = parse(log)
    if not res:
        return cid, {"error": "no log"}
    best = max(res, key=lambda n: (res[n]["continuous"], res[n]["combo"], res[n]["damage"]))
    dist = dists[best]
    out = {"variant": best, **res[best], "port_hits": d.get("hits"), "dist": dist,
           "script": next(v for n, v in vs if n == best), "tried": len(vs)}
    if record:
        TAKES.mkdir(parents=True, exist_ok=True)
        one = LAB / f"{cid}.rec.s"
        one.write_text(f"{best} {dist} {pre}{','.join(f'{t}:{k}:{h}' for t, k, h in out['script'])} len={end + 200}\n")
        env.update(LAB_REC=best, LAB_REC_FILE=str(TAKES / f"{cid}.avi"))
        subprocess.run(["bash", str(ROOT / "tools/neogeo/lab_combo.sh"), char, str(one),
                        str(LAB / f"{cid}.rec.log"), cid + "r"], env=env)
    return cid, out


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("ids", nargs="*"); ap.add_argument("--record", action="store_true")
    a = ap.parse_args()
    ids = a.ids or sorted(p.stem for p in SC.glob("A*.json"))
    path = SC / "arcade_replay.json"
    allres = json.loads(path.read_text()) if path.exists() else {}
    with ThreadPoolExecutor(int(os.environ.get("JOBS", "10"))) as ex:
        for cid, r in ex.map(lambda i: run(i, a.record), ids):
            allres[cid] = r
            print(cid, {k: r.get(k) for k in ("variant", "hits", "combo", "damage", "continuous", "port_hits", "skip", "error")}, flush=True)
    path.write_text(json.dumps(allres, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
