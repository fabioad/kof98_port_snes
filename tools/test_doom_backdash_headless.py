#!/usr/bin/env python3
"""Headless regression for Dr. Doom's backdash, rolls and dodge.

  * BB (sid 46) must travel as far as Kyo's: both use the same arcade
    backdash values.  A misread landing VelSet used to stop Doom after 8 px;
  * L+back / L+forward (sids 94/95) are his own rolls (states 715/710).  They
    used to be wired to a standing clip that did not move at all;
  * strikes pass through him during the rolls and the standing dodge
    (L, sid 69; source: HitBy SCA,AT).  Kyo's punch hits him when he stands
    still and must miss when he dodges.

Distances are stage distances: the camera follows the fighters.

Run after a PVSnesLib build:

    python3 tools/test_doom_backdash_headless.py
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_boss_dash_frames_headless import (             # noqa: E402
    CORE, F_STATE, F_X, FP2, LEFT, RIGHT, double)
from test_counter_grab_headless import (                 # noqa: E402
    boot_select, enter_fight, HIDDEN)
from test_fighter_scale_headless import field            # noqa: E402

F_INVUL = F_X + 62
F_HP = F_X + field("F_HP")
CAMX = 0x1089
CPU_ON = (0x1090, 0x1091)
L = 10
PUNCH = 1
BACKDASH, DODGE, ROLL_BACK, ROLL_FWD = 46, 69, 94, 95


def signed(word):
    return word - 0x10000 if word & 0x8000 else word


def stage_x(core):
    return signed(core.word(F_X)) / 256 + signed(core.word(CAMX))


def evade(core, direction):
    core.buttons[0] = {L, direction}
    core.step(4)
    core.buttons[0] = set()


def travel(core, start, state, x1, x2):
    """-> (stage px travelled, True if invulnerable on every frame)."""
    core.put(F_X, x1 << 8)
    core.put(F_X + FP2, x2 << 8)
    core.step(30)
    origin = last = stage_x(core)
    start(core)
    seen, invul = False, True
    for _ in range(90):
        if core.ram[F_STATE] == state:
            seen = True
            last = stage_x(core)
            invul = invul and core.ram[F_INVUL] != 0
        elif seen:
            break
        core.step()
    if not seen:
        raise AssertionError(f"state {state} was not entered")
    core.step(30)
    return last - origin, invul


def punched(core, dodge, delay):
    """-> (HP lost to Kyo's punch, True if the dodge state was entered)."""
    seen = False
    hp = core.word(F_HP)
    for tick in range(45):
        core.buttons[0] = {L} if dodge and tick < 4 else set()
        core.buttons[1] = {PUNCH} if delay <= tick < delay + 3 else set()
        core.step()
        seen = seen or core.ram[F_STATE] == DODGE
    core.buttons[0] = set()
    core.buttons[1] = set()
    return hp - core.word(F_HP), seen


def check_dodge(core):
    core.put(F_X, 150 << 8)
    core.put(F_X + FP2, 195 << 8)
    core.step(30)
    start = core.save()
    for delay in (0, 3, 6, 9, 12):
        core.load(start)
        lost, _ = punched(core, False, delay)
        if not lost:
            raise AssertionError("Kyo's punch does not reach: bad setup")
        core.load(start)
        lost, seen = punched(core, True, delay)
        if not seen:
            raise AssertionError("L did not enter the dodge")
        if lost:
            raise AssertionError(f"dodge hit by a punch {delay} ticks later")


def measure(core, select, name):
    enter_fight(core, select, name, "kyo")
    for flag in CPU_ON:
        core.ram[flag] = 0
    core.step(30)
    return {
        BACKDASH: travel(core, lambda c: double(c, LEFT), BACKDASH, 150, 210),
        ROLL_BACK: travel(core, lambda c: evade(c, LEFT), ROLL_BACK, 150, 210),
        ROLL_FWD: travel(core, lambda c: evade(c, RIGHT), ROLL_FWD, 40, 230),
    }


def main(core_path, rom):
    HIDDEN["drdoom"] = {10, 11}
    core = Core(core_path, rom)
    try:
        select = boot_select(core)
        kyo = measure(core, select, "kyo")
        doom = measure(core, select, "drdoom")
        want, got = kyo[BACKDASH][0], doom[BACKDASH][0]
        if abs(got - want) > 6:
            raise AssertionError(
                f"backdash travels {got:.0f} px, Kyo's {want:.0f} px")
        print(f"PASS backdash: {got:.0f} px (Kyo {want:.0f})", flush=True)
        for sid, sign, label in ((ROLL_BACK, -1, "back"),
                                 (ROLL_FWD, 1, "forward")):
            px, invul = doom[sid]
            if px * sign < 60:
                raise AssertionError(f"roll {label} travels {px:.0f} px")
            if not invul:
                raise AssertionError(f"roll {label} can be hit")
            print(f"PASS roll {label}: {px:.0f} px, strikes pass", flush=True)
        check_dodge(core)
        print("PASS dodge: Kyo's punch passes", flush=True)
    finally:
        core.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--core", default=CORE)
    parser.add_argument("--rom", type=Path,
                        default=ROOT / "kof98-snes.sfc")
    args = parser.parse_args()
    main(args.core, args.rom)
