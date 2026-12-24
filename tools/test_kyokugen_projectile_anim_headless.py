#!/usr/bin/env python3
"""Headless regression: every Kyokugen fighter draws the arcade Ko'ou Ken.

Each one has his own clip (the same tiles in his own colours), so every
fireball must expose all of its frame indices and draw its OAM cells.

Run after a PVSnesLib build:

    python3 tools/test_kyokugen_projectile_anim_headless.py
"""
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
ROM = (Path(sys.argv[1]).resolve() if len(sys.argv) > 1
       else ROOT / "kof98-snes.sfc")
F_STATE = 0x4008
SPARKS = 0x4200
SPK_SIZE = 20
OAM = 0x1800
START, A, DOWN, LEFT, RIGHT, L = 3, 8, 5, 6, 7, 10
# SNES Y = MUGEN x (weak punch); SNES X = MUGEN y (strong punch);
# SNES L = MUGEN c (Andy's Hishou Ken command is QCF+c).
WEAK, STRONG = 1, 9

# Yuri's Ko'ou Ken uses the weak button; the other three expose the shared
# effect on the projectile rows reached by QCF+strong in this port.  Ryo and
# Robert keep the weak shot on their original sid and the strong one on the
# next free special slot (61 and 59); Takuma already had both wired (48/49).
CASES = (("yuri", 48, WEAK, ((DOWN,), (DOWN, RIGHT), (RIGHT,))),
         ("ryo", 61, STRONG, ((DOWN,), (DOWN, RIGHT), (RIGHT,))),
         ("robert", 59, STRONG, ((DOWN,), (DOWN, RIGHT), (RIGHT,))),
         ("takuma", 49, STRONG, ((DOWN,), (DOWN, RIGHT), (RIGHT,))),
         # Andy's Hishou Ken is QCB+P and lives on sid 52; the old test
         # used the retired sid 58 / QCF+c mapping.
         ("andy", 52, WEAK, ((DOWN,), (DOWN, LEFT), (LEFT,))))


def step_buttons(core, buttons, ticks=2):
    core.buttons[0] = set(buttons)
    core.step(ticks)
    core.buttons[0] = set()


def wait(core, pred, label, limit=8000):
    for _ in range(limit):
        if pred():
            return
        core.step()
    raise AssertionError(f"{label}: state={core.word(F_STATE)}")


def frame_count(anim):
    """Number of frames of a clip of the shared table (ProjFxGlobal)."""
    for line in ROM.with_suffix(".sym").read_text().splitlines():
        part = line.split()
        if len(part) == 2 and part[1] == "ProjFxGlobal":
            bank = int(part[0].replace(":", ""), 16) & 0xFF0000
            at = bank | anim
            return ROM.read_bytes()[at - 0xC00000 if at >= 0xC00000 else at]
    raise AssertionError("ProjFxGlobal is not in the .sym file")


def spark(core):
    raw = bytes(core.ram[SPARKS:SPARKS + SPK_SIZE])
    return {
        "anim": struct.unpack_from("<H", raw, 4)[0],
        "fidx": raw[6],
    }


def effect_cells(core):
    """DrawSparks OAM cells: palette 2 (sparks) and 4/6 (projectiles)."""
    oam = bytes(core.ram[OAM:OAM + 512])
    return sum(1 for i in range(128) if (oam[i * 4 + 3] & 0x0E) in (4, 8, 12)
               and oam[i * 4 + 1] < 0xF0)


def check_shot(core, button, sid, motion):
    if sid in (52, 59):
        # The Hishou Ken is an 80 px palm burst and Robert's strong Ryuu
        # Geki Ken (vx 6.0) reaches the close dummy before the six-frame
        # effect finishes; put the dummy across the screen so the whole
        # clip is visible before the shot connects.
        core.put(0x4000, 60 << 8)
        core.put(0x4040, 200 << 8)
        core.step(2)
    for direction in motion:
        step_buttons(core, direction)
    step_buttons(core, {button})

    expected = None
    seen_frames = set()
    drawn_frames = set()
    cell_counts = {}
    for _ in range(120):
        core.step()
        sp = spark(core)
        if sp["anim"] and core.ram[F_STATE] == sid:
            # The impact spark takes the slot over: keep the shot's count.
            expected = expected or set(range(frame_count(sp["anim"])))
            seen_frames.add(sp["fidx"])
            count = effect_cells(core)
            cell_counts[sp["fidx"]] = max(count,
                                          cell_counts.get(sp["fidx"], 0))
            if count >= 5:
                drawn_frames.add(sp["fidx"])
        if seen_frames and core.ram[F_STATE] == 0:
            break
    assert expected and seen_frames == expected, (sid, sorted(seen_frames),
                                            "cells", cell_counts)
    assert drawn_frames == expected, (sid, sorted(drawn_frames),
                                             "cells", cell_counts)
    print(f"OK sid {sid}: frames {sorted(seen_frames)}, "
          f"cells {cell_counts}")


def main():
    core = Core(CORE, ROM)
    try:
        select = boot_select(core)
        for name, sid, button, motion in CASES:
            enter_fight(core, select, name, "kyo")
            check_shot(core, button, sid, motion)
            wait(core, lambda: core.word(F_STATE) == 0, "recover")
            print(f"PASS {name}")
    finally:
        core.close()
    print("PASS: every Kyokugen/Andy projectile frame is drawn")


if __name__ == "__main__":
    main()
