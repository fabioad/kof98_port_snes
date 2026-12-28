#!/usr/bin/env python3
"""A blocked multi-hit super must not leave its guard spark on the stage.

The spark takes the slot the shot has just left, and used to inherit its
RT_PROJHITS/RT_PROJHIT counters: TickSpark held the spark's last frame as if
it were the shot waiting for its next contact.  A spark has no lifetime
(TTL 0), so it stayed on screen until the next round.  Seen with Geese's blue
Raging Storm; the impact spark of a super that killed early did the same.

Run after a PVSnesLib build:

    python3 tools/test_guard_spark_stuck_headless.py
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import (                 # noqa: E402
    boot_select, enter_fight, DOWN, RIGHT, X)

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
F_X, F_HP, F_POWER, FP2 = 0x4000, 0x4010, 0x4030, 0x40
SPARKS, SPK_SIZE = 0x4200, 20
SPK_ANIM, SPK_ATTR = 4, 15
SPARK_LIMIT = 60                          # the longest spark lasts far less
QCF2 = ((DOWN,), (DOWN, RIGHT), (RIGHT,)) * 2


def slots(core):
    """[(anim, is a projectile)] of both effect slots."""
    return [(core.word(b + SPK_ANIM), bool(core.ram[b + SPK_ATTR] & 0x80))
            for b in (SPARKS, SPARKS + SPK_SIZE)]


def fire_super(core, held, hp):
    """P1's QCFx2 + strong punch against P2, who holds `held`.  Returns
    (contacts, longest life of a spark after the first, in frames)."""
    core.put(F_X, 70 << 8)
    core.put(F_X + FP2, 150 << 8)
    core.put(F_HP + FP2, hp)
    core.put(F_POWER, 3000)
    core.step(5)
    for direction in QCF2:
        core.buttons[0] = set(direction)
        core.step(2)
    core.buttons[0] = {X}
    core.buttons[1] = set(held)
    core.step(3)
    core.buttons[0] = set()
    contacts, life, worst, last = 0, [0, 0], 0, hp
    for _ in range(420):
        core.step()
        now = core.word(F_HP + FP2)
        contacts += now < last
        last = now
        for i, (anim, proj) in enumerate(slots(core)):
            life[i] = life[i] + 1 if contacts and anim and not proj else 0
            worst = max(worst, life[i])
    core.buttons[1] = set()
    return contacts, worst


def main(core_path, rom):
    core = Core(core_path, rom)
    failed = []
    try:
        select_state = boot_select(core)
        for label, char, held, hp, want in (
                ("blocked standing", "geese", {RIGHT}, 200, 1),
                ("blocked crouching", "geese", {RIGHT, DOWN}, 200, 1),
                ("connects", "geese", set(), 200, 5),
                ("kills early", "ryu", set(), 3, 1),
                ("connects", "ryu", set(), 200, 5)):
            enter_fight(core, select_state, char, "kyo")
            contacts, worst = fire_super(core, held, hp)
            line = (f"{char} super {label}: {contacts} contacts, "
                    f"spark alive {worst} frames")
            ok = worst <= SPARK_LIMIT and contacts == want
            print(("PASS " if ok else "FAIL ") + line, flush=True)
            if not ok:
                failed.append(line)
    finally:
        core.close()
    if failed:
        raise AssertionError("; ".join(failed))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--core", default=CORE)
    parser.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = parser.parse_args()
    main(args.core, args.rom)
