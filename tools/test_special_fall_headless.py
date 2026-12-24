#!/usr/bin/env python3
"""A special that ends in the air falls without control and lands.

Ryo's Koho and the rising moves of some thirty other fighters dropped into the
standing state in mid-air, so a normal came out on the way down.  Mashing a
button through the fall must give nothing before the feet touch the floor
(SpecialFallFar, src/engine/super_lock.asm).

    python3 tools/test_special_fall_headless.py [--rom ROM] [fighter ...]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import audit_specials_headless as audit                         # noqa: E402
import probe_pushback_headless as pp                            # noqa: E402
from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import (CORE, boot_select,      # noqa: E402
                                        enter_fight)

FP1, FP2 = pp.FP1, pp.FP2
STAND_CROUCH = (0, 3)
AIR_NORMALS = range(23, 27)


def play(core, base, seq, button):
    """(state the special reached, state that acted in the air or None)."""
    core.load(base)
    core.buttons = [set(), set()]
    for _ in range(4):
        core.put(FP1, 60 << 8)
        core.put(FP2, 170 << 8)
        core.put(FP2 + 16, 200)
        core.put(FP1 + 48, 3000)
        core.step()
    special, high, last = None, 0, 0
    for t in range(230):
        if t < 3 * len(seq):
            held = seq[t // 3]
        else:                                    # mash only on the way down
            held = {button} if 0 < last < high and t % 6 < 3 else set()
        core.buttons[0] = set(held)
        core.step()
        state, height = core.ram[FP1 + 8], core.word(FP1 + 2)
        if state >= 48:
            special = special or state
        if special:
            high = max(high, height)
            if height and (state in STAND_CROUCH or state in AIR_NORMALS):
                return special, state
            if high and not height and state in STAND_CROUCH:
                break
        last = height
    return special, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("fighters", nargs="*",
                    default=["ryo", "kyo", "iori", "joe", "terry", "brian"])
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
            info = audit.character(name, audit.ROOT / "build/gen_fight")
            seen = set()
            for rule in info["rules"]:
                if not rule["row"][3] & 3 or rule["sid"] in seen:
                    continue
                seen.add(rule["sid"])
                seq = [audit.dirs(d & 15, 1)
                       | {b for k, b in audit.BUTTONS.items() if bt & k}
                       for d, bt in rule["elements"]]
                for key in "CD":
                    _sid, acted = play(core, base, seq, pp.BTN[key])
                    if acted is not None:
                        bad.append((name, rule["sid"], key, acted))
            print(f"{'FAIL' if any(b[0] == name for b in bad) else 'PASS'} "
                  f"{name}: {len(seen)} moves")
        finally:
            core.close()
    assert not bad, bad


if __name__ == "__main__":
    main()
