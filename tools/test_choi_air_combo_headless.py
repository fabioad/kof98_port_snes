#!/usr/bin/env python3
"""Choi's Senpuu Hien Shitotsu chain, played on the ROM.

Hold back, forward + kick; then direction + button up to three times while a
dart flies.  Checks both strengths, the eight directions, the limit of three,
the damage on a standing victim and that Choi always lands and stands again.

    python3 tools/test_choi_air_combo_headless.py [--rom kof98-snes.sfc]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import probe_pushback_headless as pp                            # noqa: E402
from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import (CORE, boot_select,      # noqa: E402
                                        enter_fight)

FP1, FP2 = pp.FP1, pp.FP2
UP, DOWN, LEFT, RIGHT = 4, 5, 6, 7
WEAK, STRONG = 54, 55
DART, FLIP = 109, 56
TURNS = {"6": ({RIGHT}, 109), "4": ({LEFT}, 109), "9": ({UP, RIGHT}, 66),
         "7": ({UP, LEFT}, 66), "8": ({UP}, 68), "3": ({DOWN, RIGHT}, 59),
         "1": ({DOWN, LEFT}, 59), "2": ({DOWN}, 98)}
DARTS = {109, 66, 68, 59, 98}


def chain(core, base, kick, turns, x2=230):
    """States of P1 in order, victim damage, frames until Choi stands."""
    core.load(base)
    core.put(FP1, 90 << 8)
    core.put(FP2, x2 << 8)
    core.put(FP2 + 16, 200)
    core.buttons = [{LEFT}, set()]
    core.step(70)
    core.put(FP1, 90 << 8)
    core.put(FP2, x2 << 8)
    core.buttons[0] = {RIGHT, pp.BTN[kick]}
    path, left, age, low = [], list(turns), 0, 200
    for t in range(420):
        core.step()
        state = core.ram[FP1 + 8]
        if not path or path[-1] != state:
            path.append(state)
            age = 0
        age += 1
        low = min(low, core.word(FP2 + 16))
        core.buttons[0] = set()
        if t < 3:
            core.buttons[0] = {RIGHT, pp.BTN[kick]}
        elif state in DARTS and 3 <= age < 6 and left:
            core.buttons[0] = TURNS[left[0]][0] | {pp.BTN["A"]}
            if age == 5:
                left.pop(0)
        if t > 30 and state == 0 and age > 10:
            return path, 200 - low, t
    return path, 200 - low, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()
    core = Core(CORE, args.rom)
    bad = []
    try:
        enter_fight(core, boot_select(core), "choi", "kyo")
        core.ram[0x1090] = core.ram[0x1091] = 0
        pp.settle(core)
        base = core.save()

        def check(label, ok, got):
            print(f"{'PASS' if ok else 'FAIL'} {label}: {got}", flush=True)
            if not ok:
                bad.append(label)

        for kick, wind in (("B", WEAK), ("D", STRONG)):
            path, dmg, end = got = chain(core, base, kick, "")
            check(f"first dart, {kick}",
                  wind in path and DART in path and end, got)
        path, dmg, end = got = chain(core, base, "B", "", x2=150)
        check("dart hits a standing victim", 0 < dmg <= 40 and end, got)
        for key, (_pad, sid) in TURNS.items():
            path, dmg, end = got = chain(core, base, "D", key)
            after = path[path.index(FLIP) + 1:] if FLIP in path else []
            check(f"turn {key}", after[:1] == [sid] and end, got)
        path, dmg, end = got = chain(core, base, "D", "8989")
        check("three turns at most", path.count(FLIP) == 3 and end, got)
    finally:
        core.close()
    print("choi air chain ok" if not bad else f"FAILED: {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
