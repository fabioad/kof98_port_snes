#!/usr/bin/env python3
"""A jump normal pushes a grounded victim 28 px, light or heavy.

Arcade (MAME, 24/12/2026, Ryo/Kyo/Terry/Iori, contacts from 10 to 51 px up):
28 px on hit and on guard for all four buttons.  The port had no brake after a
jump normal and pushed 62 px (light) and 170 px (heavy, to the stage edge).

    python3 tools/test_air_normal_push_headless.py [--rom ROM] [fighter ...]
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
UP, RIGHT = 4, 7
CAMERA = 0x1089
AIR_NORMALS = range(23, 27)
REACTIONS = (9, 27, 28, 30)


def jump_in(core, base, button, guard):
    """Pixels the victim slides after a jump normal, None if none connects."""
    for press in range(14, 40, 2):
        core.load(base)
        core.buttons = [set(), set()]
        for _ in range(3):
            core.put(FP1, 110 << 8)
            core.put(FP2, 144 << 8)
            core.put(FP2 + 16, 200)
            core.step()
        start, pushed = None, 0
        for t in range(150):
            core.buttons[0] = ({UP} if t < 4 else
                               {button} if press <= t < press + 3 else set())
            core.buttons[1] = {RIGHT} if guard and start is None else set()
            core.step()
            x = core.word(CAMERA) + core.word(FP2) / 256
            state = core.ram[FP2 + 8]
            if start is None:
                if state in (9, 30):
                    if core.ram[FP1 + 8] not in AIR_NORMALS:
                        break                     # landed first: not a jump-in
                    start = x
            else:
                pushed = max(pushed, abs(x - start))
                if state not in REACTIONS:
                    return pushed
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("fighters", nargs="*",
                    default=["ryo", "sakura", "kyo", "terry"])
    args = ap.parse_args()
    bad = []
    for name in args.fighters:
        core = Core(CORE, args.rom)
        try:
            enter_fight(core, boot_select(core), name,
                        "iori" if name == "kyo" else "kyo")
            core.ram[0x1090] = core.ram[0x1091] = 0
            pp.settle(core)
            base = core.save()
            for key in "ABCD":
                for guard in (False, True):
                    px = jump_in(core, base, pp.BTN[key], guard)
                    label = f"{name} j{key} {'guard' if guard else 'hit'}"
                    if px is None and guard:
                        print(f"SKIP {label}: no contact")
                        continue
                    ok = px is not None and 25 <= px <= 32
                    print(f"{'PASS' if ok else 'FAIL'} {label}: {px} px")
                    if not ok:
                        bad.append(label)
        finally:
            core.close()
    assert not bad, bad


if __name__ == "__main__":
    main()
