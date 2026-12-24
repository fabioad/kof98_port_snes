#!/usr/bin/env python3
"""Measure the port's movement and knockdown arcs, frame by frame.

    python3 tools/measure_physics_headless.py [char ...] [--snes] [--raw EXP]

Same experiments and log fields as tools/neogeo/physics_probe.lua, run on the
built ROM.  Movement is checked against assets/arcade_physics.json (x7/8 with
--snes); knockdowns are printed for comparison with the arcade's figures in
docs/FISICA_ARCADE_2026-12-23.md.  Exit status 1 when a movement value is off.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/neogeo")]
import test_ai_headless as t                                   # noqa: E402
from physics_summary import ground, jump, mode                 # noqa: E402

FSC_OPT, FSC_ON = 0x58C8, 0x58C9
CAMX = 0x1000 + 0x89                # stage camera; F_X is a screen position
P1, P2 = 0x4000, 0x4040
DIRS = {"1": (5, 6), "2": (5,), "3": (5, 7), "4": (6,), "5": (), "6": (7,),
        "7": (4, 6), "8": (4,), "9": (4, 7)}
BTN = {"A": (1,), "B": (0,), "C": (9,), "D": (8,), "R": (11,)}   # R = CD

# name: x1, x2, frames, pad 1, pad 2
EXPS = {
    "wf": (40, 230, 30, "6*24", ""), "wb": (150, 230, 30, "4*24", ""),
    "run": (30, 230, 50, "6*3,5*3,6*22", ""),
    "bd": (150, 200, 50, "4*3,5*3,4*3", ""),
    "nj": (60, 220, 70, "8*20", ""), "nh": (60, 220, 60, "8*2", ""),
    "fj": (40, 220, 70, "9*20", ""), "fh": (40, 220, 60, "9*2", ""),
    "bj": (180, 60, 70, "7*20", ""),
    "sfj": (30, 230, 70, "2*3,9*20", ""), "sfh": (30, 230, 60, "2*3,9*2", ""),
    "sweep": (60, 96, 130, "2*8,2D*4,2*12", ""),
    "sweepc": (190, 222, 130, "2*8,2D*4,2*12", ""),
    "cd": (60, 96, 130, "5R*4", ""), "cdc": (190, 222, 130, "5R*4", ""),
    "airC": (60, 105, 130, "5*24,5C*4", "8*20"),
    "thc": (100, 122, 200, "6C*4", ""), "thd": (100, 122, 200, "6D*4", ""),
    "thcc": (205, 229, 200, "6C*4", ""),
    "ko": (60, 96, 200, "5R*4", ""), "koA": (60, 90, 200, "5A*4", ""),
}
FALLS = [e for e in EXPS if e[:2] in ("sw", "cd", "ai", "th", "ko")]


def roster():
    """Select-screen ids, in the order of the generated CharSelTab."""
    out, on = [], False
    for line in (ROOT / "build/gen_fight/newchars_tabs.inc").open():
        on = (on or line.startswith("CharSelTab")) and "BankSelTab" not in line
        if on and ".dw" in line:
            out += [w.strip()[4:].lower()
                    for w in line.split(".dw")[1].split(";")[0].split(",")]
    return out


def pad(script):
    out = []
    for part in filter(None, script.split(",")):
        k, n = part.split("*")
        s = set(DIRS[k[0]])
        for b in k[1:]:
            s |= set(BTN[b])
        out += [s] * int(n)
    return out


def start(p1, p2, snes):
    c = t.boot()
    c.ram[t.MSUOK] = 1
    c.ram[FSC_OPT] = c.ram[FSC_ON] = snes
    c.ram[t.M_ITEM] = 1
    t.tap(c, 3)
    t.wait(c, lambda: c.ram[t.GS] == 5, "versus select")
    c.ram[t.SEL1], c.ram[t.SEL2] = p1, p2
    c.ram[FSC_OPT] = c.ram[FSC_ON] = snes
    c.ram[t.LOCK1] = c.ram[t.LOCK2] = 1
    c.ram[t.CPU1] = c.ram[t.CPU2] = 0
    t.wait(c, lambda: c.ram[t.GS] in (1, 4), "fight load")
    if c.ram[t.GS] == 4:
        t.tap(c, 3)
    t.wait(c, lambda: c.ram[t.GS] == 1, "fight")
    for _ in range(300):
        c.step()
    assert c.ram[FSC_ON] == snes, "FIGHTER SCALE not applied"
    return c


def run(c, name):
    x1, x2, n, a, b = EXPS[name]
    c.buttons[0], c.buttons[1] = set(), set()
    for _ in range(400):
        c.put(t.HP1, 200)
        c.put(t.HP2, 200)
        c.step()
        if not (c.ram[P1 + 8] or c.ram[P2 + 8] or c.word(P1 + 2)
                or c.word(P2 + 2)):
            break
    c.put(P1, x1 << 8)
    c.put(P2, x2 << 8)
    for _ in range(40):                     # outlive the command buffer
        c.step()
    if name.startswith("ko"):
        c.put(t.HP2, 1)
    pa, pb, rows = pad(a), pad(b), []
    for i in range(n):
        cam = c.word(CAMX)
        rows.append(dict(t=i, x1=cam + c.word(P1) / 256, y1=c.word(P1 + 2) / 256,
                         a1=c.ram[P1 + 8], x2=cam + c.word(P2) / 256,
                         y2=c.word(P2 + 2) / 256, a2=c.ram[P2 + 8],
                         stop=0, life=c.word(t.HP2)))
        c.buttons[0] = pa[i] if i < len(pa) else set()
        c.buttons[1] = pb[i] if i < len(pb) else set()
        c.step()
    c.buttons[0], c.buttons[1] = set(), set()
    return rows


def arcs(rows, s="2"):
    """Every airborne stretch of a fighter, one line each."""
    out, i, y, x = [], 1, "y" + s, "x" + s
    while i < len(rows):
        if rows[i][y] > 0 and rows[i - 1][y] <= 0:
            a = i
            while i < len(rows) and rows[i][y] > 0:
                i += 1
            dy = [rows[k][y] - rows[k - 1][y] for k in range(a, i)]
            dx = [rows[k][x] - rows[k - 1][x]
                  for k in range(a, min(i + 1, len(rows)))]
            nz = [v for v in dy if abs(v) > .001] or [0]
            g = mode([p - q for p, q in zip(nz, nz[1:])])
            out.append("t%d s%d>%d v%.2f g%s vx%.2f>%.2f top%.0f n%d x%.0f>%.0f"
                       % (rows[a]["t"], rows[a]["a" + s],
                          rows[min(i, len(rows) - 1)]["a" + s], nz[0], g,
                          dx[0], dx[-1], max(r[y] for r in rows[a:i]), i - a,
                          rows[a - 1][x], rows[min(i, len(rows) - 1)][x]))
        i += 1
    return out


def main():
    args = sys.argv[1:]
    snes = int("--snes" in args)
    raw = args[args.index("--raw") + 1] if "--raw" in args else None
    names = [a for a in args if a[0] != "-" and a != raw] or ["kyo"]
    order = roster()
    ref = json.loads((ROOT / "assets/arcade_physics.json").read_text())
    k, bad = (.875 if snes else 1), 0
    for n in names:
        c = start(order.index(n), 0, snes)
        try:
            if raw:
                r = run(c, raw)
                for p, q in zip(r, r[1:]):
                    print("%3d  s%-3d %+7.3f %+7.3f y%6.2f | s%-3d %+7.3f "
                          "%+7.3f y%6.2f x%6.2f" % (
                              q["t"], q["a1"], q["x1"] - p["x1"],
                              q["y1"] - p["y1"], q["y1"], q["a2"],
                              q["x2"] - p["x2"], q["y2"] - p["y2"], q["y2"],
                              q["x2"]))
                continue
            a, got = ref.get(n), {}
            for e in EXPS:
                if e.startswith("ko"):      # each one ends the round
                    c.close()
                    c = start(order.index(n), 0, snes)
                r = run(c, e)
                if e in FALLS:
                    print(n, e, " | ".join(arcs(r)) or "stayed down")
                elif e in ("wf", "wb", "run"):
                    v = abs(ground(r) or 0)
                    if e == "run":
                        v = max(abs(q["x1"] - p["x1"]) for p, q in zip(r, r[1:]))
                    got[e] = (v, a and a["run" if e == "run" else "walk"])
                elif e == "bd":
                    print(n, e, " | ".join(arcs(r, "1")))
                else:
                    j = jump(r)
                    if not j:
                        got[e] = (0, 1)
                        continue
                    hop = .75 if e[-1] == "h" else 1
                    sup = 1.5 if e[0] == "s" else 1
                    got[e + ".v0"] = (j["v0"], a and a["jump"] * hop)
                    if e[0] != "n":
                        got[e + ".vx"] = (abs(j["vx"]), a and a["jump_vx"] * sup)
                    print(n, e, j)
            for key, (v, want) in got.items():
                ok = want is None or abs(v - want * k) < .02
                bad += not ok
                print("%s %-7s %7.3f %s" % (n, key, v, "" if want is None else
                      "arcade %.3f %s" % (want * k, "ok" if ok else "DIFF")))
        finally:
            c.close()
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
