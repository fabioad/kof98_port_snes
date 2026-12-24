#!/usr/bin/env python3
"""Summarise tools/neogeo/physics_probe.lua logs into arcade_physics.json.

    python3 tools/neogeo/physics_summary.py   # work/neogeo/physics/*_move.log
    python3 tools/neogeo/physics_summary.py --json   # + assets/arcade_physics.json
                                              #   (backdash from *_fall.log)
"""
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOGS = ROOT / "work/neogeo/physics"


def load(path):
    exps, cur = {}, None
    for line in open(path):
        if line.startswith("EXP"):
            name = line.split()[1]
            cur = exps[name] = []
        elif cur is not None and line[0].isdigit():
            v = line.split()
            cur.append(dict(t=int(v[0]), x1=int(v[1]) / 65536,
                            y1=int(v[2]) / 65536, a1=int(v[3], 16),
                            x2=int(v[5]) / 65536, y2=int(v[6]) / 65536,
                            a2=int(v[7], 16), stop=int(v[9]), life=int(v[10])))
    return exps


def mode(values):
    values = [round(v, 3) for v in values]
    return Counter(values).most_common(1)[0][0] if values else None


def ground(rows):
    d = [b["x1"] - a["x1"] for a, b in zip(rows, rows[1:])]
    return mode([v for v in d if abs(v) > 0.01])


def jump(rows, side="1"):
    y, x = "y" + side, "x" + side
    air = [i for i, r in enumerate(rows) if r[y] > 0]
    if not air:
        return None
    s = air[0]
    e = next((i for i in range(s, len(rows)) if rows[i][y] <= 0), len(rows))
    dy = [rows[i][y] - rows[i - 1][y] for i in range(s, e)]
    dx = [rows[i][x] - rows[i - 1][x] for i in range(s, e)]
    acts = [r["a" + side] for r in rows]
    pre = 0
    while s - 1 - pre >= 0 and acts[s - 1 - pre] == acts[s - 1]:
        pre += 1
    land = 0
    while e + land < len(rows) and acts[e + land] == acts[e]:
        land += 1
    return dict(pre=pre, v0=round(dy[0], 3),
                g=mode([a - b for a, b in zip(dy, dy[1:])]),
                apex=round(max(r[y] for r in rows[s:e]), 2), air=e - s,
                vx=mode(dx), dist=round(rows[e - 1][x] - rows[s - 1][x], 1),
                land=land if land < 20 else None,
                acts=[hex(a) for a in dict.fromkeys(acts[s:e])])


def backdash(rows):
    """bd of *_fall.log: far from the camera limit, unlike the *_move one."""
    air = [i for i, r in enumerate(rows) if r["a1"] == 0x31]
    dx = [abs(rows[i]["x1"] - rows[i - 1]["x1"]) for i in air]
    dy = [rows[i]["y1"] - rows[i - 1]["y1"] for i in air[:3]]
    return dict(bd_vx=round(dx[0], 3), bd_mul=round(dx[1] / dx[0], 4),
                bd_vy=round(dy[0], 3), bd_gravity=round(dy[0] - dy[1], 4))


def export(out):
    """The constants the port uses (tools/gen_arcade_physics.py)."""
    res = {}
    for k, c in out.items():
        res[k] = dict(walk=c["wf"], run=c["run"], jump=c["nj"]["v0"],
                      gravity=c["nj"]["g"], jump_vx=c["fj"]["vx"],
                      **backdash(load(LOGS / f"{k}_fall.log")["bd"]))
    (ROOT / "assets/arcade_physics.json").write_text(json.dumps(res, indent=1) + "\n")


def main():
    out = {}
    for p in sorted(LOGS.glob("*_move.log")):
        ex = load(p)
        c = {k: ground(ex[k]) for k in ("wf", "wb", "run") if k in ex}
        for k, rows in ex.items():
            if k not in ("wf", "wb", "run", "runs"):
                c[k] = jump(rows)
        c["bd_total"] = round(ex["bd"][-1]["x1"] - ex["bd"][0]["x1"], 1)
        out[p.name.split("_")[0]] = c
    (LOGS / "arcade_physics.json").write_text(json.dumps(out, indent=1))
    if "--json" in sys.argv:
        return export(out)
    print("%-9s wf    wb    run  | nj v0 g apex air | nh v0 apex air | fj vx dist | fh vx | bj vx | bh vx | sfj | sfh | rfj | rfh | bd v0 g vx apex air" % "")
    for k, c in out.items():
        J = lambda n, *f: " ".join(str((c.get(n) or {}).get(q)) for q in f)
        print("%-9s" % k, c["wf"], c["wb"], c["run"], "|", J("nj", "pre", "v0", "g", "apex", "air", "land"), "|", J("nh", "v0", "g", "apex", "air", "land"),
              "|", J("fj", "vx", "air"), "|", J("fh", "vx"), "|", J("bj", "vx"), "|", J("bh", "vx"), "|", J("sfj", "vx", "apex"), "|", J("sfh", "vx", "apex"),
              "|", J("rfj", "vx", "apex"), "|", J("rfh", "vx", "apex"), "|", J("bd", "v0", "g", "vx", "apex", "air", "land"), c["bd_total"])


if __name__ == "__main__":
    main()
