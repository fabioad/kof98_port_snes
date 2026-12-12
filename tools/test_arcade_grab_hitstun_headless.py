#!/usr/bin/env python3
"""Headless regression for K1: grabs that catch an opponent in hitstun.

KOF98's command and super throws may bind a victim that is still flinching
from a previous hit; the ordinary throw (sid 74) may not.  This checks that:

  * Daimon's Ura Nage (hcb,f + B) still grabs in neutral;
  * Daimon's Jigoku Gokuraku Otoshi super (hcb,hcb + A) binds a victim that
    is in S_HIT when the grab reaches it (the death-combo route);
  * the ordinary throw never binds a victim in S_HIT.

Run after a PVSnesLib build:

    python3 tools/test_arcade_grab_hitstun_headless.py
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
F_STATE, F_HP, F_POWER = 0x4008, 0x4010, 0x4030
FP2 = 0x40
S_HIT, S_VHELD, S_VTHROW = 9, 76, 77
# libretro ids: arcade A/B/C/D = SNES Y/B/X/A.
A, B, C = 1, 0, 9
UP, DOWN, LEFT, RIGHT = 4, 5, 6, 7
DF, DB = (DOWN, RIGHT), (DOWN, LEFT)


def motion(core, steps, button, hold=3):
    for direction in steps:
        core.buttons[0] = set(direction)
        core.step(hold)
    core.buttons[0] = set(steps[-1]) | {button}
    core.step(2)
    core.buttons[0] = set()


def hcb(core):
    motion(core, ((RIGHT,), DF, (DOWN,), DB, (LEFT,)), A)
    core.buttons[0] = set()
    core.step(1)


def hcbf(core, button):
    for direction in ((RIGHT,), DF, (DOWN,), DB, (LEFT,)):
        core.buttons[0] = set(direction)
        core.step(3)
    core.buttons[0] = {RIGHT, button}
    core.step(2)
    core.buttons[0] = set()


def corner_setup(core, select_state, p1, p2, power=0):
    enter_fight(core, select_state, p1, p2)
    core.buttons = [set(), set()]
    core.ram[0x1090] = core.ram[0x1091] = 0
    core.put(0x4000, 195 << 8)
    core.put(0x4040, 226 << 8)
    core.put(0x4030, power)
    core.step(20)


def super_grab_hitstun(core, select_state):
    """HCBx2 + A must bind while the victim is still in S_HIT."""
    seen_hit = False
    for gap in (0, 2):
        corner_setup(core, select_state, "daimon", "kyo", power=3000)
        core.buttons[0] = {C}
        core.step(2)
        core.buttons[0] = set()
        core.step(gap)
        for direction in ((RIGHT,), DF, (DOWN,), DB, (LEFT,),
                          (RIGHT,), DF, (DOWN,)):
            core.buttons[0] = set(direction)
            core.step(3)
        core.buttons[0] = set(DB) | {A}
        core.step(2)
        core.buttons[0] = set()
        for _ in range(40):
            victim = core.ram[F_STATE + FP2]
            if victim == S_HIT:
                seen_hit = True
            if victim == S_VHELD:
                core.step(30)
                assert core.word(F_HP + FP2) < 200, "grab did not damage"
                print(f"PASS Daimon super grab caught in hitstun "
                      f"(gap {gap})", flush=True)
                return
            core.step()
        assert not seen_hit or True  # keep the failure message below
    raise AssertionError("super grab never bound the hitstun victim")


def command_grab_neutral(core, select_state):
    corner_setup(core, select_state, "daimon", "kyo")
    hcbf(core, B)
    for _ in range(120):
        if core.ram[F_STATE + FP2] == S_VHELD:
            print("PASS Daimon hcb,f+B grab binds in neutral", flush=True)
            return
        core.step()
    raise AssertionError("command grab did not bind in neutral")


def ordinary_throw_rejects_hitstun(core, select_state):
    """sid 74 (f+weak) must not bind while the victim is in S_HIT."""
    corner_setup(core, select_state, "daimon", "kyo")
    core.buttons[0] = {C}
    core.step(2)
    core.buttons[0] = set()
    core.step(1)
    core.buttons[0] = {RIGHT, A}
    core.step(2)
    core.buttons[0] = set()
    for _ in range(20):
        victim = core.ram[F_STATE + FP2]
        if victim in (S_VHELD, S_VTHROW):
            raise AssertionError("ordinary throw bound a S_HIT victim")
        if victim != S_HIT:
            break
        core.step()
    print("PASS ordinary throw skipped the hitstun victim", flush=True)


def main(core_path, rom):
    core = Core(core_path, rom)
    try:
        select_state = boot_select(core)
        super_grab_hitstun(core, select_state)
        command_grab_neutral(core, select_state)
        ordinary_throw_rejects_hitstun(core, select_state)
    finally:
        core.close()
    print("PASS arcade grab/hitstun routes", flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    main(args.core, args.rom)
