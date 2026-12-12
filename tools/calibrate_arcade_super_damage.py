#!/usr/bin/env python3
"""Make every super take from the port's bar what it takes in the arcade.

Targets: tools/arcade_super_damage.json, measured in MAME (life = 103) with
tools/neogeo/measure_super_damage.py.  A super the arcade run did not reach,
or of a fighter KOF '98 does not have, aims at the arcade average instead and
is only ever raised.  Each super is played on the built ROM; the damage it
deals is split by attacker state and a factor per state is written to
tools/calibration/arcade_super_damage.json, which build_fight.py applies.
Factors chain: rebuild and run again until the report settles.

    KOF_TREE=<tree with ROM and build/> python3 tools/calibrate_arcade_super_damage.py
"""
import json, multiprocessing as mp, os, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
TREE = Path(os.environ.get("KOF_TREE", HERE.parent))
sys.path.insert(0, str(HERE))
OUT = HERE / "calibration" / "arcade_super_damage.json"
BAR = 200 / 103
MEAN = {"DM": 31, "SDM": 50}
PAD = {1: 1, 2: 9, 4: 0, 8: 8, 16: 10, 32: 11, 64: 2}
DIG = {1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 6: "3", 9: "7", 10: "1"}
NORM = {"23624": "2363214", "21426": "2141236", "246": "21416",
        "2426": "21416", "624624": "6321463214", "426426": "4123641236",
        "6426": "641236", "46426": "641236", "2626": "236236",
        "2424": "214214", "264": "2363214"}


def numpad(elems):
    s = "".join(DIG.get(d & 15, "") for d, _b in elems)
    return NORM.get(s, s)


def play(c, base, elems, dist, air):
    import combo_solver as cs
    c.load(base); c.buttons = [set(), set()]
    P1, P2 = cs.P1, cs.P2
    def place():
        c.put(P1, 100 << 8); c.put(P2, (100 + dist) << 8)
    place(); c.put(P1 + 0x10, 200); c.put(P2 + 0x10, 200); c.put(P1 + 0x30, 3000)
    c.step(10); place()
    if air:
        c.buttons[0] = {4}; c.step(5); c.buttons[0] = set(); c.step(4)
    last = set()
    for d, b in elems:
        if b: place()                       # a half circle walks away
        if d & 15 and not d & 64:
            last = cs.dirset(DIG[d & 15], True)
            c.buttons[0] = set(last); c.step(45 if d & 32 else 3)
        elif d & 15:
            last = cs.dirset(DIG[d & 15], True)
            c.buttons[0] = set(last); c.step(4)
        if b:
            press = {PAD[k] for k in PAD if b & k}
            c.buttons[0] = last | press; c.step(3)
    c.buttons[0] = set()
    hp = c.word(P2 + 0x10); dealt = {}; path = []; idle = 0
    for _ in range(560):
        st = c.ram[P1 + 8]
        if not path or path[-1] != st: path.append(st)
        c.step()
        now = c.word(P2 + 0x10)
        if now < hp: dealt[st] = dealt.get(st, 0) + hp - now
        hp = now
        idle = idle + 1 if st == 0 and c.ram[P2 + 8] == 0 else 0
        if idle > 60: break
    return dealt, path, c.word(P1 + 0x30)


def work(q):
    null = os.open("/dev/null", os.O_WRONLY); os.dup2(null, 1); os.dup2(null, 2)
    os.environ["KOF_TREE"] = str(TREE); os.chdir(TREE)
    import combo_solver as cs
    import audit_specials_headless as au
    rig = cs.Rig(); out = []
    while True:
        try: ch = q.get_nowait()
        except Exception: return out
        try:
            info = au.character(ch, TREE / "build/gen_fight"); cost = cs.costs(ch)
            base = rig.base(ch, "kyo"); c = rig.core; seen = {}
            plain = {r["sid"] for r in info["rules"]
                     if r["sid"] < len(cost) and cost[r["sid"]] > -1000}
            for r in info["rules"]:
                sid = r["sid"]
                if sid >= len(cost) or cost[sid] > -1000: continue
                b = 0
                for _d, x in r["elements"]: b |= x
                kind = "SDM" if bin(b).count("1") > 1 or cost[sid] <= -2000 or b & 0x30 else "DM"
                key = (numpad(r["elements"]), kind, sid)
                air = not r["row"][3] & 3
                if key in seen: continue
                best = None
                for dist in (18, 28, 45, 70):
                    dealt, path, left = play(c, base, r["elements"], dist, air)
                    if sid not in path and left > 2400: continue
                    t = sum(dealt.values())
                    if best is None or t > sum(best[0].values()): best = (dealt, path[:14], dist)
                seen[key] = best
                out.append((ch, key[0], kind, sid, best, b, plain))
        except Exception as e:
            out.append((ch, "ERR", repr(e), 0, None, 0, set()))


def main():
    raw = json.loads((HERE / "arcade_super_damage.json").read_text())
    import build_fight as bf
    chars = sys.argv[1:] or sorted(bf.CHARS)
    m = mp.Manager(); q = m.Queue()
    for ch in chars: q.put(ch)
    n = min(11, len(chars))
    with mp.get_context("spawn").Pool(n) as p:
        rows = sum(p.map(work, [q] * n, chunksize=1), [])
    prev = json.loads(OUT.read_text()) if OUT.exists() else {}
    fac = {k: dict(v) for k, v in prev.items()}
    alias = {"kyonests": "kyo", "kyoash": "kyo", "omegarugal": None}
    by = {}
    for ch, mot, kind, sid, best, b, plain in rows:
        if mot == "ERR": print("ERR", ch, kind); continue
        if best is None or not best[0]:
            print(f"{ch:12} {mot:11} {kind:3} sid {sid:3}: no damage"); continue
        by.setdefault(ch, []).append((mot, kind, sid, best[0], best[2], b, plain))
    for ch, items in sorted(by.items()):
        arc = raw.get(alias.get(ch, ch) or "", {})
        done = set(); items.sort(key=lambda x: (x[1] == "SDM", f"{x[0]}{'P' if x[5] & 3 else 'K'}" not in arc, x[2]))
        for mot, kind, sid, dealt, dist, b, plain in items:
            btn = "P" if b & 3 else "K"
            hit = arc.get(f"{mot}{btn}", {})
            exact = kind in hit
            goal = (hit[kind] if exact else MEAN[kind]) * BAR
            # a multi-hit total carries the combo decay the arcade has too
            own = {s: v for s, v in dealt.items() if s not in done and s >= 48 and s not in plain}
            shot = dealt.get(0, 0) if 0 in dealt and sid not in done else 0
            fixed = sum(dealt.values()) - sum(own.values()) - shot
            room = sum(own.values()) + shot
            total = sum(dealt.values())
            note = "" if exact else " (average)"
            if room and (total < goal * 0.95 or (exact and total > goal * 1.06)):
                k = max(0.35, min(6.0, (goal - fixed) / room)) if goal > fixed else 1
                names = set(own) | ({sid} if shot else set())
                # A super whose damage comes from another state does not
                # respond: clamp, so repeated runs cannot compound the factor.
                hi = 2.5 if exact else 1.6
                for s in names:
                    old = fac.setdefault(ch, {}).get(str(s), 1.0)
                    fac[ch][str(s)] = round(min(hi, max(0.4, old * k)), 4)
                note += f" x{k:.2f} {sorted(names)}"
            done |= set(own) | {sid}
            print(f"{ch:12} {mot:11}{btn} {kind:3} sid {sid:3} d{dist:2}: {total:3} goal {goal:5.1f}{note}")
    OUT.write_text(json.dumps(fac, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
