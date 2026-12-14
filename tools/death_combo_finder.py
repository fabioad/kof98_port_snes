#!/usr/bin/env python3
"""Find combos that take the victim's whole bar on the real ROM.

A beam search over savestates (tools/combo_solver.py does the single steps).
Memory is written only before the first hit: positions, meter, MAX and the
attacker's own life (red life = the arcade's EXTRA free supers).  A result
counts only when a replay from the round start, pad input alone, keeps the
counter rising to a real KO.

    KOF_TREE=<tree> python3 tools/death_combo_finder.py kyo mature [--start "j9D C"]
"""
import argparse, json, os, sys, time
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import combo_solver as cs                                   # noqa: E402
import audit_specials_headless as au                        # noqa: E402
P1, P2 = cs.P1, cs.P2
FULL = {"23624": "2363214", "21426": "2141236", "246": "2146",
        "624624": "6321463214", "426426": "4123641236", "6426": "641236",
        "624": "63214", "426": "41236", "2626": "236236", "2424": "214214",
        "264": "2363214", "26": "236", "24": "214", "6246": "632146",
        "626": "626", "236": "236", "214": "214"}
DIG = {1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 6: "3", 9: "7", 10: "1"}
BT = {1: "A", 2: "C", 4: "B", 8: "D", 16: "L", 32: "R"}


def vocabulary(char):
    """(normals, command normals, specials, supers) as solver steps."""
    info = au.character(char, cs.ROOT / "build/gen_fight")
    cost = cs.costs(char)
    cn, sp, su = [], [], []
    for r in info["rules"]:
        sid, el, row = r["sid"], r["elements"], r["row"]
        if sid < 48 or sid in (67, 69, 74, 94, 95, 96) or sid >= len(cost): continue
        if not row[3] & 3: continue
        d = "".join(DIG.get(x & 15, "") for x, _ in el)
        if any(x & 32 for x, _ in el): continue
        b = "".join(BT.get(k, "?") for _, x in el for k in (1, 2, 4, 8, 16, 32, 64) if x & k)
        if "?" in b or not b: continue
        if not d:
            h = DIG.get(row[1] & 15, "")
            if h in "63" and h and len(b) == 1: cn.append(f"{h}{b}:cn")
            continue
        d = FULL.get(d, d)
        (su if cost[sid] <= -1000 else sp).append((sid, f"{d}{b}:{'S' if cost[sid] < 0 else 's'}"))
    dmg = info["metadata"]
    def uniq(v, n):
        seen, out = set(), []
        for sid, t in sorted(v, key=lambda x: -dmg.get(x[0], {}).get("damage", 0)):
            key = (t.split(":")[0][:-1], len(t.split(":")[0]))
            if sid in seen or t in out: continue
            seen.add(sid); out.append(t)
        return out[:n]
    return list(dict.fromkeys(cn)), uniq(sp, 6), uniq(su, 8)


class Finder(cs.Search):
    def __init__(self, rig, c1, c2, gap=90, power=3000, max_on=False, hp1=None,
                 counter=None, lead=4, x1=110):
        super().__init__(rig, c1, c2, gap=gap, power=power, max_on=max_on, x1=x1)
        c = self.c
        if hp1: c.put(P1 + 0x10, hp1)
        c.put(P1 + 0x30, power)
        if counter:
            c.buttons[1] = {cs.BTN[b] for b in counter}; c.step(3)
            c.buttons[1] = set(); c.step(lead)
        self.setup = dict(gap=gap, power=power, max=max_on, hp1=hp1,
                          counter=counter, lead=lead, x1=x1)
        self.root = c.save(); self.hp0 = c.word(P2 + 0x10)

    def tail(self, limit=420):
        """Let the current state play out: (KO, total damage, unbroken)."""
        c = self.c; c.buttons[0] = set()
        hp = c.word(P2 + 0x10); last = self.hits(); ok = True; idle = 0
        for _ in range(limit):
            c.step(); h = self.hits(); now = c.word(P2 + 0x10)
            if now < hp and h < last: ok = False; break
            if now < hp: last = h
            elif h < last and h: ok = False; break
            hp = now
            if now == 0: return True, self.hp0, ok
            if c.ram[P1 + 8] == 0 and c.ram[P2 + 8] not in cs.HITSTATES:
                idle += 1
                if idle > 6: break
        return False, self.hp0 - hp, ok

    def move(self, state, step, w, held, frames):
        """Approach action: wait until the fighter can act, then run forward.

        The engine only enters S_RUNF (45) on a 6, neutral, 6 tap; holding
        forward just walks, which is too slow to follow a projectile.  Returns
        (used pad frames, post state, hits) or None while still recovering.
        """
        c = self.c
        c.load(state)
        pre = [set(held)] * w
        self.run(pre)
        if self.st() not in (0, 5):
            return None
        right = cs.facing(c)
        d = cs.dirset(step.dirs[-1] or "6", right) | held
        body = [set(d)] * 2 + [set(held)] * 2 + [set(d)] * frames
        self.run(body)
        return pre + body, c.save(), self.hits()

    def tries(self, node, text, waits):
        state, log, held, n = node[:4]
        step = cs.Step(text); out = []
        if step.kind.startswith("run"):
            # "66:run40": double-tap forward and run 40 ticks (no hit needed).
            frames = int(step.kind[3:] or 30)
            for w in waits:
                r = self.move(state, step, w, held, frames)
                if r:
                    used, post, hits = r
                    out.append((post, log + [(text, used, None)], held, hits))
                    break
            return out
        if step.kind == "mv":
            # "236A:mv": play the step without requiring a hit (the projectile
            # is still travelling); the next step is the approach.
            for w in waits:
                self.c.load(state)
                pre = [set(held)] * w
                self.run(pre)
                right = cs.facing(self.c)
                fr = step.frames(right, 2, 2, held)
                self.run(fr)
                out.append((self.c.save(),
                            log + [(text, pre + fr, None)], held, self.hits()))
                break
            return out
        for w in waits:
            for dt, gap in (((2, 1),) if not step.dirs[:-1] else ((2, 1), (3, 1))):
                self.c.load(state)
                if step.air: r = self.air(step, held, n, early=w)
                else:
                    r = self.attempt(step, w, dt, gap, held, n,
                                     150 if step.kind in "Ss" else 40)
                if r:
                    used, post, h2, n2, target = r
                    out.append((post, log + [(text, used, target)], h2, n2)); break
            if out: break
        return out

    def search(self, start, beam=6, depth=5, seconds=240, verbose=False):
        cn, sp, su = vocabulary(self.char1)
        end = time.time() + seconds
        best = (0, None)
        node = (self.root, [], set(), 0)
        for t in start.split():
            got = []
            for w in ([0] if t[0] in "jJ" else range(0, 60, 2)):
                got = self.tries(node, t, [w])
                if got: break
            if not got: return best
            node = got[0]
        level = [node]
        for d in range(depth):
            nxt = []
            for nd in level:
                after = nd[1][-1][0] if nd[1] else ""
                was_super = after.endswith(":S")
                if not was_super:
                    toks = su + cn + sp + ["C", "2C", "D", "2A", "2B",
                                           "66:run30"]
                else: toks = su + sp[:3] + ["C", "2C", "B", "D", "2A", "2B"]
                for t in toks:
                    if time.time() > end: break
                    if t == after and t.endswith(":cn"): continue
                    waits = (range(14, 150, 10) if was_super else
                             (0, 3, 6, 10) if t[-2:] in (":S", ":s", "cn") else (0, 4, 8, 12, 16, 22, 28))
                    for post in self.tries(nd, t, waits):
                        self.c.load(post[0])
                        now = self.hp0 - self.c.word(P2 + 0x10)
                        if t.endswith(":S") or d == depth - 1:
                            ko, dmg, ok = self.tail()
                            if not ok: continue
                        else:
                            ko, dmg = False, now
                        nxt.append((dmg, now, post))
                        if dmg > best[0] or ko:
                            best = (dmg, post[1])
                            if verbose: print(dmg, ko, [x[0] for x in post[1]], flush=True)
                        if ko:
                            v = self.verify(post[1], 2, True)
                            if v["pass"]: return (v["damage"], post[1], v)
                if time.time() > end: break
            if not nxt or time.time() > end: break
            # keep the hardest hitting lines, but not ten copies of one move
            nxt.sort(key=lambda x: (-x[0]))
            level, seen = [], {}
            for dmg, now, post in nxt:
                k = post[1][-1][0]
                if seen.get(k, 0) >= 3: continue
                seen[k] = seen.get(k, 0) + 1; level.append(post)
                if len(level) >= beam: break
        return best


def cs_word(state, finder):
    finder.c.load(state)
    return finder.c.word(P2 + 0x10)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("c1"); ap.add_argument("c2")
    ap.add_argument("--start", default=""); ap.add_argument("--gap", type=int, default=96)
    ap.add_argument("--max", action="store_true"); ap.add_argument("--hp1", type=int)
    ap.add_argument("--counter"); ap.add_argument("--seconds", type=int, default=120)
    ap.add_argument("--lead", type=int, default=4)
    a = ap.parse_args()
    rig = cs.Rig()
    print("\nRES", vocabulary(a.c1))
    f = Finder(rig, a.c1, a.c2, gap=a.gap, max_on=a.max, hp1=a.hp1, counter=a.counter, lead=a.lead)
    t = time.time()
    b = f.search(a.start, seconds=a.seconds, verbose=True)
    print("\nRES", b[0], [(x[0], x[2]) for x in b[1] or ()], b[2:] and {k: b[2][k] for k in ("hits", "damage", "ko", "pass")}, f.trials, round(time.time() - t))
