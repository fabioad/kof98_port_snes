#!/usr/bin/env python3
"""Down and an attack pressed on the same frame give the crouching normal.

The duck (S_CDOWN) starts on that frame and reads the press on the next one;
InputStateFar used to throw the waiting press away in between.

    python3 tools/test_crouch_press_headless.py [--rom kof98-snes.sfc]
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

WANT = {"A": 19, "C": 20, "B": 21, "D": 22}
AI_P2 = 0x1091


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()
    core = Core(CORE, args.rom)
    try:
        enter_fight(core, boot_select(core), "kyo", "kyo")
        core.ram[AI_P2] = 0
        for button, state in WANT.items():
            for early in (0, 1, 12):             # frames of down alone
                pp.settle(core)
                core.step(40)
                core.buttons[0] = {pp.DOWN}
                core.step(early)
                core.buttons[0] = {pp.DOWN, pp.BTN[button]}
                seen = set()
                for t in range(12):
                    if t == 3:
                        core.buttons[0] = set()
                    core.step()
                    seen.add(core.ram[pp.FP1 + pp.F_STATE])
                assert state in seen, (button, early, sorted(seen))
    finally:
        core.close()
    print("crouch press ok")


if __name__ == "__main__":
    main()
