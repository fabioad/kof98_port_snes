#!/usr/bin/env python3
"""Select screen with no MSU-1 data file.

Every fighter's CHR now streams from the .msu data file, so without it the
port cannot draw a match.  The select screen stays a viewer:

  * the cursor still walks the roster (no dead cell from the old ROM-only
    filter);
  * A is refused on every cell, including the Rugal cell's L+R path that
    used to pick the ROM-resident Omega form.

Run after a PVSnesLib build:

    python3 tools/test_select_nomsu_headless.py
"""
import argparse
import shutil
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select       # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
GS = 0x1020
MSUOK = 0x107A
SEL1 = 0x1085
LOCK1 = 0x108E
SCUR1 = 0xF052

A, L, R = 8, 10, 11
LEFT, RIGHT = 6, 7
SHINGO_CELL = 36
RUGAL_CELL = 37


def tap(core, buttons, ticks=3, settle=4):
    core.buttons[0] = set(buttons)
    core.step(ticks)
    core.buttons[0] = set()
    core.step(settle)


def select_state(core, state):
    core.load(state)
    core.buttons = [set(), set()]
    core.step(10)

def main(core_path, rom):
    with tempfile.TemporaryDirectory(prefix="kof98-nomsu-") as tmp:
        nomsu = Path(tmp) / "kof98-snes.sfc"
        shutil.copyfile(rom, nomsu)      # deliberately no matching .msu
        core = Core(core_path, nomsu)
        try:
            state = boot_select(core)
            if core.ram[MSUOK] != 0:
                raise AssertionError("expected msuok=0 without the .msu file")
            if core.word(GS) != 5:
                raise AssertionError(f"select screen not live: gs={core.word(GS)}")

            # The cursor must still walk the roster: Shingo -> RIGHT -> Rugal.
            select_state(core, state)
            core.ram[SCUR1] = SHINGO_CELL
            core.step(4)
            tap(core, {RIGHT})
            if core.ram[SCUR1] != RUGAL_CELL:
                raise AssertionError(
                    f"Shingo RIGHT landed on cell {core.ram[SCUR1]}, "
                    f"expected Rugal ({RUGAL_CELL})")
            print("PASS cursor walks without .msu", flush=True)

            # A on a normal cell is refused.
            tap(core, {A})
            if core.ram[LOCK1]:
                raise AssertionError("a pick locked without the .msu file")
            print("PASS plain A denied", flush=True)

            # L+R+A on the Rugal cell no longer reaches Omega: his CHR
            # streams too.
            select_state(core, state)
            core.ram[SCUR1] = RUGAL_CELL
            core.step(4)
            core.buttons[0] = {L, R}
            core.step(4)
            tap(core, {L, R, A})
            core.buttons[0] = set()
            core.step(4)
            if core.ram[LOCK1]:
                raise AssertionError("L+R locked Omega Rugal without the .msu")
            print("PASS L+R on Rugal cell denied", flush=True)

            # Movement still works after a refused press (no stuck state).
            tap(core, {LEFT})
            if core.ram[SCUR1] == RUGAL_CELL:
                raise AssertionError("cursor stuck after a denied pick")
            print("PASS cursor moves after a denied pick", flush=True)
        finally:
            core.close()
    print("PASS: no-MSU select is a viewer, every pick denied")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    main(args.core, args.rom)
