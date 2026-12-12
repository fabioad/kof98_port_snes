#!/usr/bin/env python3
"""Find pad timings that make a written combo connect on the real ROM.

A combo is a list of steps.  Each step is ``<dirs><button>:<kind>``:

    2B:n        hold down, press B, expect a normal (or command normal)
    2362A:n     roll 2,3,6 then back to 2 and press A
    236A:S      super (a state whose PowTab cost is negative)
    236A:s      special
    j9D         jump up-forward and press D in the air
    66:run      run
    ABC:max     quick MAX
    2B_:n       keep the button held; ``!`` in a later step lets it go
    ``~`` suffix permits a whiffing setup (not a landed combo step)

The search is a depth-first walk over savestates: every step tries the wait
before the motion and the frames per direction, and keeps what makes the combo
counter go up.  Memory is only written before the first hit (positions, power).
"""
import json, os, re, sys
from pathlib import Path

ROOT = Path(os.environ.get("KOF_TREE", Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core                              # noqa: E402
import test_counter_grab_headless as tc                            # noqa: E402

BTN = {"A": 1, "B": 0, "C": 9, "D": 8, "L": 10, "R": 11}
P1, P2 = 0x4000, 0x4040
CLOSE = 0
NORMAL = {("A", 0): {5}, ("B", 0): {7}, ("C", 0): {6}, ("D", 0): {8},
          ("A", 1): {19}, ("B", 1): {21}, ("C", 1): {20}, ("D", 1): {22},
          ("A", 2): {23}, ("B", 2): {25}, ("C", 2): {24}, ("D", 2): {26}}
HITSTATES = {9, 10, 18, 70, 71, 72, 73, 76, 77, 100, 102}


def costs(char):
    t = (ROOT / f"build/gen_fight/{char}_spr.inc").read_text()
    m = re.search(rf"^{char}PowTab:\n((?:\s+\.dw.*\n)+)", t, re.M)
    v = [int(x) for x in re.findall(r"-?\d+", m.group(1).replace(".dw", ""))]
    return [x - 65536 if x > 32767 else x for x in v]


class Rig:
    def __init__(self, rom=None):
        self.core = Core(tc.CORE, str(rom or ROOT / "kof98-snes.sfc"))
        self.core.fast = True               # no frame/audio rendering
        self.select = tc.boot_select(self.core)
        self.bases = {}

    def base(self, p1, p2):
        if (p1, p2) not in self.bases:
            tc.enter_fight(self.core, self.select, p1, p2)
            c = self.core
            c.ram[0x1090] = c.ram[0x1091] = 0
            self.bases[p1, p2] = c.save()
        return self.bases[p1, p2]


def facing(c, side=0):
    a, b = c.word(P1), c.word(P2)
    right = a <= b
    return right if side == 0 else not right


def dirset(d, right):
    f, b = (7, 6) if right else (6, 7)
    s = set()
    d = int(d)
    if d in (1, 2, 3): s.add(5)
    if d in (7, 8, 9): s.add(4)
    if d in (3, 6, 9): s.add(f)
    if d in (1, 4, 7): s.add(b)
    return s


STEP = re.compile(r"^(!?)(j?)([0-9]*)([ABCDLR]*)(_?)(?::(\w+))?(~?)$")


class Step:
    pre = amot = ""
    jump = None

    def __init__(self, text):
        # J<motion>/<jump dirs>/<air motion><button>: a motion split around
        # the takeoff (Leona's V Slasher shortcuts)
        j = re.match(r"^J(\d*)/(\d+)/(\d*)([ABCD]+)$", text)
        if j:
            self.pre, self.jump, self.amot = j[1], j[2], j[3]
            text = f"j{j[2][0]}{j[4]}"
        m = STEP.match(text)
        if not m: raise ValueError(text)
        self.text = text
        self.release = bool(m[1]); self.air = bool(m[2]); self.dirs = m[3]
        self.btn = m[4]; self.hold = bool(m[5]); self.kind = m[6] or "n"
        self.whiff = bool(m[7])

    def frames(self, right, dt, gap, held, hold=3, grip=0):
        """Pad sets, one per frame, from the first direction to the release."""
        out = []
        ds = self.dirs or "5"
        for d in ds[:-1]:
            out += [dirset(d, right) | held] * dt
        last = dirset(ds[-1], right)
        out += [last | held] * gap
        bt = {BTN[b] for b in self.btn}
        out += [last | bt | held] * hold
        if grip:
            out += [last | bt | held] * grip
        return out


class Search:
    def __init__(self, rig, char1, char2, gap=40, power=3000, hp2=None,
                 max_on=False, x1=110, verbose=False, p2guard=False):
        self.rig, self.c = rig, rig.core
        self.cost = costs(char1)
        self.char1 = char1
        self.verbose = verbose
        c = self.c
        c.load(rig.base(char1, char2))
        c.buttons = [set(), set()]
        c.put(P1, x1 << 8); c.put(P2, (x1 + gap) << 8)
        c.put(P1 + 0x30, power); c.put(P2 + 0x30, 0)
        if hp2 is not None: c.put(P2 + 0x10, hp2)
        for a in range(0x4100, 0x4170): c.ram[a] = 0
        c.step(12)
        c.put(P1, x1 << 8); c.put(P2, (x1 + gap) << 8)
        if max_on:
            for i in range(6):
                c.buttons[0] = {1, 0, 9}; c.step()
            c.buttons[0] = set(); c.step(90)
            c.put(P1, x1 << 8); c.put(P2, (x1 + gap) << 8)
        self.max_on = max_on
        self.root = c.save()
        self.hp0 = c.word(P2 + 0x10)
        self.trials = 0

    # -- helpers
    def run(self, frames):
        for s in frames:
            self.c.buttons[0] = set(s); self.c.step()

    def hits(self): return self.c.ram[0x4FC0]
    def st(self): return self.c.ram[P1 + 8]

    def loose(self):
        """The victim has been out of every hit state for 3 looks."""
        if self.c.ram[P2 + 8] in HITSTATES:
            self._free = 0
        else:
            self._free += 1
        return self._free >= 3

    def expected(self, step):
        k = step.kind
        crouch = step.dirs[-1:] in ("1", "2", "3")
        pos = 2 if step.air else 1 if crouch else 0
        cost = self.cost
        if k == "S": return lambda s: s < len(cost) and s >= 48 and cost[s] < 0 and s != 96
        if k == "s": return lambda s: 48 <= s < len(cost) and s not in (67, 74, 96) and cost[s] >= 0
        if k == "cn": return lambda s: 48 <= s < len(cost) and s not in (67, 74, 96) and cost[s] >= 0
        if k == "t": return lambda s: s in (74, 75)
        if k == "cd": return lambda s: s == 67
        if k == "run": return lambda s: s == 45
        if k == "max": return lambda s: s == 96
        if k.isdigit(): return lambda s: s == int(k)
        want = set().union(*(NORMAL[b, pos] for b in step.btn)) if step.btn else set()
        if pos == 1: # df+X may stand up as a command normal
            return lambda s: s in want
        return lambda s: s in want or (step.dirs[-1:] in ("6", "4") and 48 <= s < len(cost) and
                                       s not in (74, 67, 96) and cost[s] >= 0)

    def attempt(self, step, w, dt, gap, held, nhits, reach):
        """From the loaded state: play, then look ahead.  Returns the pad
        frames and the post-press state, or None."""
        c = self.c
        self.trials += 1
        self._free = 0
        pre = [set(held)] * w
        self.run(pre)
        if step.release: held = set()
        right = facing(c)
        rel = [set()] if step.release else []
        fr = rel + step.frames(right, dt, gap, held)
        ok = self.expected(step)
        s0 = self.st()
        stock = c.word(P1 + 0x30)
        f0 = c.word(P1 + 60)
        entered = None
        target = None
        last_state = s0
        for i, s in enumerate(fr):
            c.buttons[0] = set(s); c.step()
            current = self.st()
            if ok(current) and (current != last_state or c.word(P1 + 60) < f0):
                entered = i
                target = current
            if (entered is None and step.kind == "S"
                    and c.word(P1 + 0x30) + 800 <= stock):
                entered = i          # a grab super leaves its own state at once
                target = current
            last_state = current
            f0 = c.word(P1 + 60)
        if step.hold: held = held | {BTN[b] for b in step.btn}
        used = pre + fr
        # look ahead: entered the state, then connects
        c.buttons[0] = set(held)
        good = False
        for i in range(reach):
            s = self.st()
            if entered is None and ok(s) and (s != last_state or c.word(P1 + 60) < f0):
                entered = i
                target = s
            if (entered is None and step.kind == "S"
                    and c.word(P1 + 0x30) + 800 <= stock):
                entered = i
                target = s
            last_state = s
            f0 = c.word(P1 + 60)
            if entered is None and i > 8: break
            if entered is not None and step.whiff: good = True; break
            h = self.hits()
            if h > nhits:
                if entered is not None: good = True
                break
            if nhits and (h < nhits or self.loose()): break
            c.step()
            used.append(set(held))
        if not good: return None
        n = self.hits()
        return used, c.save(), held, n, target

    def solve(self, steps, waits=None, width=4, budget=6000, accept=None):
        steps = [Step(s) if isinstance(s, str) else s for s in steps]
        self.best = (0, None)
        self.budget = self.trials + budget

        def rec(i, state, held, nhits, log):
            if i > self.best[0]: self.best = (i, log)
            if i == len(steps):
                return log if accept is None or accept(log) else None
            step = steps[i]
            found = 0
            lastw = -9
            if step.air: ws = (0, 3)        # the deepest hit, then the earliest
            elif i == 0: ws = (2, 6)
            else: ws = waits or [*range(0, 24), *range(24, 47, 2)]
            seen = set()
            for w in ws:
                if found and w - lastw < 3: continue
                neutral = step.dirs[:-1] and step.dirs[-1] == "5"
                for dt, gap in (((2, 6), (3, 7), (2, 9)) if neutral else
                                ((2, 1), (3, 1), (2, 0))):
                    if not step.dirs[:-1] and (dt, gap) not in ((2, 1), (2, 0)): continue
                    if self.trials > self.budget: return None
                    self.c.load(state)
                    if step.air:
                        r = self.air(step, held, nhits, early=w)
                    else:
                        reach = 150 if step.kind in ("S", "s") else 40
                        r = self.attempt(step, w, dt, gap, held, nhits, reach)
                    if not r: continue
                    used, post, h2, n, target = r
                    sol = rec(i + 1, post, h2, n,
                              log + [(step.text, used, target)])
                    if sol: return sol
                    found += 1; lastw = w
                    break
                if found >= width: break
            return None
        return rec(0, self.root, set(), 0, [])

    def air(self, step, held, nhits, early=0):
        """Jump forward and find the press that connects latest."""
        c = self.c
        start = c.save()
        right = facing(c)
        d = step.dirs or "9"
        jump = [dirset(d, right)] * 6
        if step.jump:
            jump = [dirset(x, right) for x in step.pre for _ in range(3)]
            n = max(3, 6 // len(step.jump))
            jump += [dirset(x, right) for x in step.jump for _ in range(n)]
        for t in (range(0, 34) if early else range(34, 6, -1)):
            c.load(start)
            self.trials += 1
            bt = {BTN[b] for b in step.btn}
            fr = jump + [set()] * t
            fr += [dirset(x, right) for x in step.amot for _ in range(2)]
            fr += [(dirset(step.amot[-1], right) if step.amot else set())
                   | bt] * 3
            self.run(fr)
            c.buttons[0] = set()
            for i in range(24):
                if self.hits() > nhits:
                    if not c.word(P1 + 2) or self.st() < 23:
                        break               # landed: that was a ground move
                    return fr, c.save(), set(), self.hits(), self.st()
                c.step()
                fr.append(set())
        return None

    def finish(self, log, n=420):
        """Replay `log` from the root; returns the totals."""
        c = self.c
        c.load(self.root)
        for _, fr, _ in log: self.run(fr)
        c.buttons[0] = set()
        mx, trace = 0, []
        h0 = self.hits()
        idle = 0
        for i in range(n):
            mx = max(mx, self.hits())
            c.step()
            if self.st() in (0, 3) and c.ram[P2 + 8] not in HITSTATES: idle += 1
            if idle > 30 or c.word(P2 + 0x10) == 0 and i > 60: break
        return {"hits": max(mx, h0), "damage": self.hp0 - c.word(P2 + 0x10),
                "ko": c.word(P2 + 0x10) == 0}

    def verify(self, log, minimum_hits=2, ko=False):
        """Replay the full script, checking contact continuity at every HP
        change. KO is judged at the *end*, never inferred from a super state.
        There are no WRAM writes after loading the pre-first-hit savestate.
        """
        c = self.c
        c.load(self.root)
        initial_hp = c.word(P2 + 0x10)
        hp = initial_hp
        max_combo = 0
        contacts = []
        tick = 0
        for _, frames, _ in log:
            for buttons in frames:
                c.buttons[0] = set(buttons)
                c.step()
                new_hp = c.word(P2 + 0x10)
                if new_hp < hp:
                    contacts.append({"tick": tick, "damage": hp - new_hp,
                                     "combo": c.ram[0x4FC0]})
                hp = new_hp
                max_combo = max(max_combo, c.ram[0x4FC0])
                tick += 1
        c.buttons[0] = set()
        for _ in range(240):
            c.step()
            new_hp = c.word(P2 + 0x10)
            if new_hp < hp:
                contacts.append({"tick": tick, "damage": hp - new_hp,
                                 "combo": c.ram[0x4FC0]})
            hp = new_hp
            max_combo = max(max_combo, c.ram[0x4FC0])
            tick += 1
            if c.ram[P1 + 8] == 0 and c.ram[P2 + 8] == 0 and tick > 80:
                break
        # Every contact must raise the counter (two hits of one move may land
        # on the same frame); a counter that restarts is a dropped combo.
        counts = [0] + [contact["combo"] for contact in contacts]
        continuous = all(b > a or b == 99 for a, b in zip(counts, counts[1:]))
        assert len(counts) == len(contacts) + 1
        result = {"hits": len(contacts), "max_combo": max_combo,
                  "damage": initial_hp - hp, "ko": hp == 0,
                  "continuous": continuous, "contacts": contacts}
        result["pass"] = (continuous and len(contacts) >= minimum_hits
                          and (not ko or result["ko"]))
        return result


def parse_seq(text):
    return text.split()
