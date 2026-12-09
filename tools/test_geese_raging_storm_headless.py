#!/usr/bin/env python3
"""Regression: Geese's Raging Storm survives through its five contacts.

The blue tiled pillar is now a stationary five-contact super projectile
instead of the old one-frame body shield: the storm stays alive for the
whole sequence, keeps the tall anti-air column and ends in a knockdown.
It is still blockable and costs 1000 meter.

Run after a PVSnesLib build:

    python3 tools/test_geese_raging_storm_headless.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import enter_fight, tap, wait  # noqa: E402
from test_geese_projectiles_headless import (             # noqa: E402
    CORE, F_POWER, FP2, HP1, F_STATE, S_RAGING_STRONG,
    STRONG_P, DOWN, RIGHT, UP, qcfx2, wait_state,
)

GS = 0x1020
START = 3
DOWN_STATE = 10
GUARD_STATES = {27, 28, 30, 31, 79, 81}


def boot_select(core):
    """Skip the MSU opening (gs14) and stop on the character select."""
    wait(core, lambda: core.word(GS) == 14, "msu opening", 4000)
    tap(core, START)
    wait(core, lambda: core.word(GS) == 0, "title")
    core.step(60)
    tap(core, START)
    wait(core, lambda: core.word(GS) == 6, "mode menu")
    core.ram[0xF070] = 1                       # SINGLE VS
    tap(core, START)
    wait(core, lambda: core.word(GS) == 5, "select")
    core.ram[0x1091] = 0
    core.step(10)
    return core.save()


def start(core, select_state, p2x=140):
    enter_fight(core, select_state, "geese", "kyo")
    core.ram[0x1090] = 0
    core.ram[0x1091] = 0
    core.put(0x4000, 60 << 8)
    core.put(0x4040, p2x << 8)
    core.put(0x4010, 336)
    core.put(0x4050, 336)
    core.put(F_POWER, 3000)
    core.step(20)
    hp0 = core.word(HP1 + FP2)
    qcfx2(core, STRONG_P)
    wait_state(core, S_RAGING_STRONG, "Raging Storm state", limit=300)
    return hp0


def collect(core, frames=120, hold=None, start_jump=False):
    if start_jump:
        core.buttons[1] = {UP}
        core.step(2)
        core.buttons[1] = set()
    hp0 = core.word(HP1 + FP2)
    drops = []
    last = hp0
    down = guard = air = False
    for _ in range(frames):
        if hold:
            core.buttons[1] = set(hold)
        core.step()
        hp = core.word(HP1 + FP2)
        if hp < last:
            drops.append(last - hp)
            last = hp
        state = core.ram[F_STATE + FP2]
        down |= state == DOWN_STATE
        guard |= state in GUARD_STATES
        air |= core.word(HP1 + FP2 - 0x10) != 0
    core.buttons[1] = set()
    return hp0 - last, drops, down, guard, air


def main():
    core = Core(CORE, str(ROOT / "kof98-snes.sfc"))
    try:
        select = boot_select(core)
        fails = []

        # Ground: five equal contacts, untechable knockdown.  The super
        # damage floor (calibration/super_floor_damage.json) scales the
        # storm to at least a quarter of the bar (50).
        start(core, select)
        loss, drops, down, guard, _ = collect(core)
        if (len(drops) != 5 or len(set(drops)) != 1 or loss < 50
                or not down or guard):
            fails.append(f"ground: drops={drops} down={down} guard={guard}")

        # Block: guard stance, no knockdown.  The native projectile carries
        # no chip damage yet, so accept 0..4.  Crouch-guard (down-back):
        # standing back would walk out of range during the 54-tick startup,
        # since guarding needs a live attack in guard distance (MUGEN
        # InGuardDist); the storm's M mask is stopped by a crouch block.
        start(core, select, p2x=100)
        loss, drops, down, guard, _ = collect(core, hold=(DOWN, RIGHT))
        if not guard or down or not (0 <= loss <= 4):
            fails.append(
                f"block: guard={guard} down={down} loss={loss}")

        # Air: the tall pillar must catch a jump (KOF98 anti-air).
        start(core, select)
        loss, drops, down, guard, air = collect(core, start_jump=True)
        if not air or loss < 50 or not down:
            fails.append(
                f"air: airborne={air} loss={loss} down={down}")

        if fails:
            for failure in fails:
                print("FAIL:", failure)
            return 1
        print(f"Geese Raging Storm: 5 hits / {sum(drops)} dmg / knockdown, "
              "blockable, anti-air OK")
        return 0
    finally:
        core.close()


if __name__ == "__main__":
    raise SystemExit(main())
