#!/usr/bin/env python3
"""Corner push of the ground normals: attacker recoil, on hit and on guard.

The victim stands against a stage bound, so its pushback is denied and the
engine moves the attacker back instead (HO_cp_recoil -> CornerRecoilFar on
hit, HO_gcp -> GuardCornerRecoilFar on guard).  MAME (22/12/2026,
tools/neogeo/umfe_probe.lua with UMFE_X1=690, Kyo): the arcade recoils the
attacker by the slide the victim was denied, the same on hit and on guard:
28-29 px light, 63 px heavy, 72 px for a guarded CD (85 minus the CD's own
advance).  --snes runs the SNES fighter-scale layout (FSC_ON poked), where
every push is 27/32 of ARCADE.  Both corners are tested: the left one
exercises the negative push velocities.

    python3 tools/probe_corner_push_headless.py [--char kyo] [--snes]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import probe_pushback_headless as pp                            # noqa: E402
from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

FSC_OPT, FSC_ON = 0x58C8, 0x58C9
STAGE_L, STAGE_R = 24, 232
CASES = (("crB", 50), ("farB", 56), ("farC", 56), ("crC", 50), ("CD", 52))
ARCADE = {"crB": 28, "farB": 28, "farC": 63, "crC": 63, "CD": 72}


def corner(core, key, dist, mode, side):
    """side 'right': victim at STAGE_R; 'left': victim at STAGE_L."""
    pp.settle(core)
    if side == "right":
        x2, x1 = STAGE_R, STAGE_R - dist
        back = {pp.DOWN, pp.RIGHT}
    else:
        x2, x1 = STAGE_L, STAGE_L + dist
        back = {pp.DOWN, pp.LEFT}
    core.put(pp.FP2 + pp.F_X, x2 << 8)
    core.put(pp.FP1 + pp.F_X, x1 << 8)
    core.put(pp.FP1 + pp.F_HP, 200)
    core.put(pp.FP2 + pp.F_HP, 200)
    core.buttons = [set(), set()]
    core.step(30)                            # facing follows the new sides
    core.buttons = [set(), set(back) if mode == "block" else set()]
    core.step(10)
    hp = core.word(pp.FP2 + pp.F_HP)
    press = pp.buttons_of(key)
    before = None
    for t in range(1, 160):
        core.buttons[0] = set(press) if t <= 2 else set()
        x1p, x2p = core.word(pp.FP1 + pp.F_X), core.word(pp.FP2 + pp.F_X)
        core.step()
        st = core.ram[pp.FP2 + pp.F_STATE]
        if before is None and (st in pp.REACT or
                               core.word(pp.FP2 + pp.F_HP) < hp):
            before = (x1p, x2p)
            core.buttons[1] = set()
        if before is None and t > 90:
            break
    x1 = core.word(pp.FP1 + pp.F_X)
    air = core.word(pp.FP2 + pp.F_Y)
    core.buttons = [set(), set()]
    core.step(90)
    if before is None:
        return None
    return abs(before[0] - x1) / 256, bool(air)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("--char", default="kyo")
    ap.add_argument("--snes", action="store_true")
    args = ap.parse_args()
    core = Core(pp.CORE, args.rom)
    try:
        sel = boot_select(core)
        enter_fight(core, sel, args.char, "kyo")
        core.ram[0x1091] = 0
        if args.snes:
            core.ram[FSC_OPT] = 1
            core.ram[FSC_ON] = 1
        scale = 27 / 32 if args.snes else 1
        for side in ("right", "left"):
            for key, dist in CASES:
                for mode in ("hit", "block"):
                    r = corner(core, key, dist, mode, side)
                    if r is None:
                        print(f"{side:5} {key:5} {mode:5} no contact")
                        continue
                    recoil, air = r
                    want = "" if key == "CD" and mode == "hit" else \
                        f"  (arcade {ARCADE[key] * scale:.0f})"
                    print(f"{side:5} {key:5} {mode:5} attacker recoil "
                          f"{recoil:6.1f} px{want}"
                          f"{'  (launched)' if air else ''}")
    finally:
        core.close()


if __name__ == "__main__":
    sys.exit(main())
