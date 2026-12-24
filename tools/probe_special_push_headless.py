#!/usr/bin/env python3
"""How far the specials and supers push their victim, on hit and on guard.

Types every command of a fighter from three distances and follows the victim
in stage coordinates (camera included) from the contact until it is idle
again.  MAME (work/neogeo/umfe/*_sp.log): a guarded contact pushes 63 px, a
light one 29 px; a launch lands 125-143 px away, 160-184 with the bounce.

    python3 tools/probe_special_push_headless.py terry kyo
    python3 tools/probe_special_push_headless.py --all --json /tmp/push
    python3 tools/probe_special_push_headless.py --check      # regression

`own` is the ground the attacker covers in the same time: a rush carries its
victim along, so `push` counts as excess only beyond it.
"""
import argparse
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import audit_specials_headless as au                     # noqa: E402
from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import (CORE, boot_select,  # noqa: E402
                                        enter_fight)

P1, P2 = 0x4000, 0x4040
X, Y, VX, STATE, HP, SLIDE = 0, 2, 4, 8, 16, 42
CAMX = 0x1089
AI_LEVELS = (0x1090, 0x1091)
S_HIT, S_DOWN = 9, 10
GUARD_HIT = (29, 30)
REACT = (S_HIT, S_DOWN, 18, *GUARD_HIT)
DOWN, RIGHT = 5, 7
LAUNCHES = {"brian": (50, 51, 52), "chin": (58,), "chizuru": (52, 56),
            "krauser": (48, 49)}
CHECK = ("terry", "kyo", "ryo", "yashiro", "kim", "heidern", "athena",
         "ryu", "ken", "geese", "eiji", "mrkarate", "kasumi", *LAUNCHES)
GUARD_MAX, LAUNCH_MAX = 72, 190


def roster():
    """Everyone but Orochi, a boss whose moves the audit cannot type."""
    from build_fight import CHARS
    return sorted(set(CHARS) - {"orochi"})


class Recorder(Core):
    """Core that logs both fighters on every frame while `log` is a list."""
    log = None
    guard = False

    def step(self, n=1):
        for _ in range(n):
            if self.log is not None and self.guard:
                self.buttons[1] = {DOWN, RIGHT}
            super().step(1)
            if self.log is not None:
                cam = self.word(CAMX) * 256
                self.log.append(dict(
                    x1=cam + self.word(P1 + X), x2=cam + self.word(P2 + X),
                    y2=self.word(P2 + Y), vx=self.word(P2 + VX),
                    st=self.ram[P2 + STATE], hp=self.word(P2 + HP),
                    slide=self.ram[P2 + SLIDE]))


def measure(log):
    """Victim travel from the contact until 12 idle frames, None if none."""
    first = next((i for i, r in enumerate(log)
                  if r["st"] in REACT or r["hp"] < log[0]["hp"]), None)
    if first is None:
        return None
    base, idle, end = log[max(first - 1, 0)], 0, len(log)
    for i in range(first, len(log)):
        idle = idle + 1 if log[i]["st"] in (0, 3) else 0
        if idle >= 12:
            end = i
            break
    rows = log[first:end]
    sign = 1 if base["x2"] >= base["x1"] else -1
    speed = max(abs((r["vx"] + 0x8000) % 0x10000 - 0x8000) for r in rows)
    # Guarded contacts: every one reloads the slide window.
    contacts = 1 + sum(b["slide"] > a["slide"] for a, b in zip(rows, rows[1:])
                       if b["st"] in GUARD_HIT)
    return dict(push=round(max(r["x2"] - base["x2"] if sign > 0 else
                               base["x2"] - r["x2"] for r in rows) / 256, 1),
                own=round((rows[-1]["x1"] - base["x1"]) / 256 * sign, 1),
                vx=round(speed / 256, 2), contacts=contacts,
                states=sorted({r["st"] for r in rows}),
                damage=base["hp"] - min(r["hp"] for r in rows))


def probe(name, rom):
    core = Recorder(CORE, rom)
    core.fast = True
    out = []
    try:
        sel = boot_select(core)
        enter_fight(core, sel, name, "kyo" if name != "kyo" else "iori")
        for flag in AI_LEVELS:
            core.ram[flag] = 0
        au.settle(core)
        base = core.save()
        info = au.character(name, ROOT / "build/gen_fight")
        seen = set()
        for rule in info["rules"]:
            sid = rule["sid"]
            if sid in seen:
                continue
            entered = False
            for guard in (False, True):
                for dist in (24, 48, 80):
                    for kw in (dict(hold=2),
                               dict(hold=3, keep_direction=False)):
                        core.log, core.guard = [], guard
                        try:
                            got = au.attempt(core, base, info, rule,
                                             distance=dist, limit=260, **kw)
                        except AssertionError:
                            got = {"entered": False}
                        log, core.log = core.log, None
                        if got["entered"]:
                            break
                    if not got["entered"]:
                        continue
                    entered = True
                    m = measure(log[16:])
                    if m:
                        meta = info["metadata"][sid]
                        out.append(dict(char=name, sid=sid, guard=guard,
                                        dist=dist, state=meta["state"],
                                        shot=bool(meta["projectile"]), **m))
            if entered:
                seen.add(sid)
    finally:
        core.close()
    return out


def worst(rows):
    """Longest push of each (fighter, sid, guard)."""
    best = {}
    for r in rows:
        key = r["char"], r["sid"], r["guard"]
        if key not in best or r["push"] > best[key]["push"]:
            best[key] = r
    return best


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("chars", nargs="*")
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--json", type=Path)
    ap.add_argument("--jobs", type=int, default=min(10, os.cpu_count()))
    args = ap.parse_args()
    names = args.chars or (roster() if args.all else CHECK)
    with ProcessPoolExecutor(args.jobs) as pool:
        rows = [r for got in pool.map(probe, names, [args.rom] * len(names))
                for r in got]
    if args.json:
        args.json.write_text(json.dumps(rows))
    best = worst(rows)
    if not args.check:
        for (name, sid, guard), r in sorted(best.items()):
            print(f"{name:10} {sid:3} {'guard' if guard else 'hit  '} "
                  f"push {r['push']:6.1f}  own {r['own']:6.1f}  "
                  f"vx {r['vx']:5.2f}  contacts {r['contacts']}")
        return 0
    guards = launches = 0
    bad = []
    for (name, sid, guard), r in sorted(best.items()):
        # A throw or an unblocked overhead leaves the guard states.
        if guard and not r["shot"] and r["contacts"] == 1 and \
                set(r["states"]) & set(GUARD_HIT) and \
                not set(r["states"]) & {S_HIT, S_DOWN, 18, 76, 77}:
            guards += 1
            if r["push"] - max(0, r["own"]) > GUARD_MAX:
                bad.append(f"{name} {sid}: guarded push {r['push']} px")
        if not guard and sid in LAUNCHES.get(name, ()):
            launches += 1
            if r["push"] > LAUNCH_MAX:
                bad.append(f"{name} {sid}: launched {r['push']} px")
    assert guards >= 20 and launches >= 5, (guards, launches)
    assert not bad, "\n".join(bad)
    print(f"special push ok: {guards} guarded moves, {launches} launches")
    return 0


if __name__ == "__main__":
    sys.exit(main())
