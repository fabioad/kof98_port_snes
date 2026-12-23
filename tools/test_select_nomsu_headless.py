#!/usr/bin/env python3
"""Select screen with no MSU-1 data file.

Every fighter's CHR now streams from the .msu data file, so without it the
port cannot draw a match.  The select screen stays a viewer:

  * the cursor still walks the roster (no dead cell from the old ROM-only
    filter);
  * A is refused on every cell, including the Rugal cell's L+R path that
    used to pick the ROM-resident Omega form;
  * the BG3 notice reads exactly as written.  v3.7.0 lost the length byte of
    its last line, so the copy ran past the table and filled VRAM with noise.

Run after a PVSnesLib build:

    python3 tools/test_select_nomsu_headless.py
"""
import argparse
import ctypes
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
NOTICE_MAPW = 0x1400                     # SNM_MAPW in sel_nomsu.asm
NOTICE = {10: "NO MSU FILE MATCHING ROM CRC", 11: "OR NAME FOUND.",
          13: "TIP: UNZIP OR PLACE BOTH FILES", 14: "IN THE SAME FOLDER.",
          16: "THE GAME NEEDS THIS FILE TO RUN."}


def tap(core, buttons, ticks=3, settle=4):
    core.buttons[0] = set(buttons)
    core.step(ticks)
    core.buttons[0] = set()
    core.step(settle)


def check_notice(core):
    size = core.lib.retro_get_memory_size(3)
    vram = bytes((ctypes.c_ubyte * size).from_address(
        core.lib.retro_get_memory_data(3)))
    clear = vram[NOTICE_MAPW * 2] | vram[NOTICE_MAPW * 2 + 1] << 8
    chr_at = (0x1000 + (clear & 0x3FF) * 8) * 2
    if any(vram[chr_at:chr_at + 16]):
        raise AssertionError(f"notice background tile ${clear:04X} is not empty")
    glyphs = " ABCDEFGHIJKLMNOPQRSTUVWXYZ" + "?" * 10 + ".:"
    for row in range(32):
        base = (NOTICE_MAPW + row * 32) * 2
        text = ""
        for col in range(32):
            word = vram[base + col * 2] | vram[base + col * 2 + 1] << 8
            tile = word - 0x2030
            if word == clear:           # transparent cell
                text += " "
            elif 0 <= tile < len(glyphs):
                text += glyphs[tile]
            else:
                raise AssertionError(f"notice row {row}: bad cell ${word:04X}")
        if text.strip() != NOTICE.get(row, ""):
            raise AssertionError(f"notice row {row} reads {text!r}")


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

            check_notice(core)
            print("PASS notice text intact in VRAM", flush=True)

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
