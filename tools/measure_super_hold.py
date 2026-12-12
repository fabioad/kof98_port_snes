#!/usr/bin/env python3
"""Ticks every super takes to connect point blank -> tools/super_hold.json.

The build uses them (arcade_combat.SUPER_HOLD) to keep a victim in hitstun
through the super it was cancelled into, as the arcade's super flash does.
"""
import json, multiprocessing as mp, os, re, sys
from pathlib import Path
ROOT = Path(os.environ.get("KOF_TREE", Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import combo_solver as cs                                        # noqa: E402
GEN = ROOT / "build/gen_fight"
DIR = {1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 6: "3", 9: "7", 10: "1"}
BT = {1: "A", 2: "C", 4: "B", 8: "D", 16: "L", 32: "R"}


def rules(n):
    """(dirs, buttons, posture, sid) of every CmdTab row."""
    t = (GEN / f"{n}_spr.inc").read_text().splitlines()
    mots = {}
    for i, l in enumerate(t):
        m = re.match(n + r"Mot(\d+): \.db (\d+),(\d+)", l)
        if m:
            mots[int(m[1])] = [tuple(map(int, t[i + 1 + j].split(".db ")[1].split(",")))
                               for j in range(int(m[2]))]
    i = t.index(n + "CmdTab:") + 1
    while "$FF" not in t[i]:
        v = list(map(int, t[i].split(".db ")[1].split(",")))
        d = "".join(DIR.get(a & 15, "") for a, _ in mots[v[0]])
        b = "".join(BT[k] for _, x in mots[v[0]] for k in BT if x & k)
        yield d, b, v[3], v[6]
        i += 1


def measure(char):
    null = os.open("/dev/null", os.O_WRONLY); os.dup2(null, 1); os.dup2(null, 2)
    rig = cs.Rig(); c = rig.core; cost = cs.costs(char); out = {}
    for d, b, post, sid in rules(char):
        if sid in out or sid < 48 or sid == 96 or sid >= len(cost) or cost[sid] >= 0: continue
        if not sid or post == 4 or not d or not b: continue
        best = None
        for gap in (45, 34, 22):
            for dt in (2, 3):
                s = cs.Search(rig, char, "kyo", gap=gap); c.load(s.root)
                c.ram[cs.P1 + 59] = 255 if cost[sid] <= -2000 else 0
                pw = c.word(cs.P1 + 48)
                st = cs.Step(d + b + ":S")
                for f in st.frames(True, dt, 1, set()):
                    c.buttons[0] = set(f); c.step()
                c.buttons[0] = set(); n = 0; seen = False
                for i in range(260):
                    if not seen and c.word(cs.P1 + 48) + 800 < pw: seen = True
                    if seen:
                        if c.ram[cs.P2 + 8] in cs.HITSTATES or c.word(cs.P2 + 16) < 200:
                            if best is None or n < best: best = n
                            break
                        if c.ram[0x1073] == 0: n += 1
                    elif i > 14: break
                    c.step()
                if best is not None: break
            if best is not None: break
        out[sid] = best
    return char, {str(k): min(v + 5, 110) for k, v in out.items() if v is not None and v <= 105}, \
        {str(k): v for k, v in out.items() if v is None or v > 105}


if __name__ == "__main__":
    chars = sorted(p.name[:-8] for p in GEN.glob("*_spr.inc"))
    chars = [c for c in chars if "CmdTab:" in (GEN / f"{c}_spr.inc").read_text()]
    if sys.argv[1:]: chars = sys.argv[1:]
    res, bad = {}, {}
    with mp.get_context("fork").Pool(11, maxtasksperchild=1) as p:
        for job in [p.apply_async(measure, (c,)) for c in chars]:
            try:
                c, r, b = job.get(900); res[c] = r
                if b: bad[c] = b
            except Exception as e: print("ERR", e)
    f = Path(__file__).resolve().parent / "super_hold.json"
    f.write_text(json.dumps(res, indent=0, sort_keys=True).replace("\n\"", " \"") + "\n")
    print(json.dumps(res)); print("no contact:", bad)
