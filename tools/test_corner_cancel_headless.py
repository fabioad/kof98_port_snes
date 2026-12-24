#!/usr/bin/env python3
"""A cancel reaches the cornered victim as it does mid-stage.

In the arcade the wall hands the attacker, tick by tick, the slide it denies
the victim (WallPushFar, src/engine/super_lock.asm).  Kyo's strong punch into
the Oniyaki (623 + A / C) must combo in both corners, at the distance it has
mid-stage, and the recoil must not start before the hitstop ends.

    python3 tools/test_corner_cancel_headless.py [--rom kof98-snes.sfc]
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
DOWN, LEFT, RIGHT = 5, 6, 7
COMBO = 0x4FC0
SPOTS = {"mid": (150, -1), "right": (232, -1), "left": (24, 1)}
CASES = [(normal, punch, dist) for normal, dist in
         (("clA", 24), ("clC", 24), ("clC", 36), ("crC", 30))
         for punch in "AC"]


def scroll(core, base, spot):
    """Save state with the camera at that end of the stage."""
    core.load(base)
    if spot != "mid":
        x2, side = SPOTS[spot]
        for _ in range(400):
            core.put(FP2, x2 << 8)
            core.put(FP1, (x2 + side * 60) << 8)
            core.buttons = [set(), set()]
            core.step()
    return core.save()


def play(core, state, spot, normal, punch, dist):
    """(distance at each hit, combo count, distance moved in the hitstop)."""
    x2, side = SPOTS[spot]
    core.load(state)
    core.buttons = [set(), set()]
    for _ in range(4):
        core.put(FP2, x2 << 8)
        core.put(FP1, (x2 + side * dist) << 8)
        core.put(FP2 + 16, 200)
        core.step()
    fwd = LEFT if side > 0 else RIGHT
    keys = [set(pp.buttons_of(normal))] * 3 + [{fwd}] * 3 + [{DOWN}] * 3 \
        + [{DOWN, fwd}] * 3 + [{DOWN, fwd, pp.BTN[punch]}] * 3 + [set()] * 60
    hp, gaps, combo, early = 200, [], 0, None

    def gap():
        return abs(core.word(FP2) - core.word(FP1)) / 256

    for held in keys:
        core.buttons[0] = set(held)
        core.step()
        now = core.word(FP2 + 16)
        if now < hp:
            gaps.append(gap())
            hp, age = now, 0
        elif len(gaps) == 1:
            age += 1
            if age == 6:                         # still frozen
                early = gap() - gaps[0]
        combo = max(combo, core.ram[COMBO])
    return gaps, combo, early


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    core = Core(CORE, ap.parse_args().rom)
    bad = []
    try:
        enter_fight(core, boot_select(core), "kyo", "iori")
        core.ram[0x1090] = core.ram[0x1091] = 0
        pp.settle(core)
        base = core.save()
        states = {spot: scroll(core, base, spot) for spot in SPOTS}
        for case in CASES:
            got = {s: play(core, states[s], s, *case) for s in SPOTS}
            mid = got["mid"][0]
            for spot, (gaps, combo, early) in got.items():
                ok = (len(gaps) >= 2 and combo >= 2 and abs(early) < 2
                      and len(mid) >= 2 and abs(gaps[1] - mid[1]) <= 3)
                print(f"{'PASS' if ok else 'FAIL'} {case[0]} > 623{case[1]} "
                      f"at {case[2]} px, {spot}: hits at "
                      f"{[round(g) for g in gaps]} px, combo {combo}")
                if not ok:
                    bad.append((*case, spot))
    finally:
        core.close()
    assert not bad, bad


if __name__ == "__main__":
    main()
