#!/usr/bin/env python3
"""MAX mode window: the port must match the arcade's 4 s.

The arcade measurement (docs/MELHORIAS_JOGABILIDADE_ARCADE_2026-12-10.md,
D12/K12) gives 4 seconds for the MAX window.  The engine arms F_MAX with the
frame count when the fighter enters the burst state (sid 96) and decrements it
once per frame, so the whole window is that many frames.

Run after a PVSnesLib build:

    python3 tools/test_max_window_headless.py
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight   # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
FP1, FP2OFS = 0x4000, 0x40
F_STATE, F_MAX, F_POWER = 8, 59, 0x30
MAX_FRAMES = 240                      # 4 s at 60 Hz
CHORD = {1, 0, 9}                     # MAX activation (B+Y+X), as combo_solver


def window(core, select_state, char):
    enter_fight(core, select_state, char, "iori")
    core.buttons = [set(), set()]
    core.step(20)
    core.put(FP1 + F_POWER, 3000)
    core.step(2)
    armed = None
    for _ in range(30):               # press the chord frame by frame
        core.buttons[0] = CHORD
        core.step()
        if core.ram[FP1 + F_MAX] >= 200:
            armed = core.ram[FP1 + F_MAX]
            break
    core.buttons[0] = set()
    if armed is None:
        raise AssertionError(f"{char}: MAX did not arm (power "
                             f"{core.word(FP1 + F_POWER)})")
    # The arm frame already counts as the first frame of the window; every
    # later step is one decrement, so the number of steps to zero is the
    # window length.
    ticks = 0
    while core.ram[FP1 + F_MAX] > 0 and ticks < 400:
        core.step()
        ticks += 1
    return ticks


def main(core_path, rom):
    core = Core(core_path, rom)
    try:
        select_state = boot_select(core)
        for char in ("kyo", "ralf", "mai"):
            total = window(core, select_state, char)
            assert abs(total - MAX_FRAMES) <= 1, (
                f"{char}: MAX window {total} frames, want {MAX_FRAMES}")
            print(f"PASS MAX window {char}: {total} frames")
    finally:
        core.close()
    print("PASS MAX window (4 s)")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    main(args.core, args.rom)
