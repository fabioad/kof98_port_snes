#!/usr/bin/env python3
"""Check the DM/MAX paint Joe's cyclone (cosmetic stream, no hitbox)."""
import json
from pathlib import Path

from audit_specials_headless import attempt, character, settle
from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

ROOT = Path(__file__).resolve().parents[1]
SPARKS = 0x4200
SPK_SIZE = 20
SPK_ANIM = 4
SPK_TTL = 14
SPK_ATTR = 15
SPK_GRD = 18


def probe(core, base, info, row):
    seen = {"cosmetic": 0, "hitbox": 0}

    def step(*args, **kwargs):
        value = original_step(*args, **kwargs)
        for slot in (0, SPK_SIZE):
            a = SPARKS + slot
            if not core.word(a + SPK_ANIM):
                continue
            if core.ram[a + SPK_ATTR] & 0x80:
                seen["hitbox"] += 1
            elif core.word(a + SPK_GRD) == 0x13FF:
                seen["cosmetic"] += 1
        return value

    original_step = core.step
    core.step = step
    try:
        result = attempt(core, base, info, row["rule"],
                         **row["capture_setup"])
    finally:
        core.step = original_step
    return result, seen


def main():
    report = json.loads((ROOT / "work/super_takes_full_kyo/"
                         "capture_report.json").read_text())
    core = None
    for _ in range(8):
        candidate = Core(CORE, ROOT / "kof98-snes.sfc")
        try:
            select = boot_select(candidate)
            enter_fight(candidate, select, "joe", "kyo")
            core = candidate
            break
        except Exception:
            candidate.close()
    if core is None:
        raise RuntimeError("could not boot Joe")
    try:
        core.ram[0x1090] = core.ram[0x1091] = 0
        settle(core)
        base = core.save()
        info = character("joe", ROOT / "build/gen_fight")
        for sid, spawns in ((108, 2), (87, 4)):
            row = next(r for r in report["joe"]["results"]
                       if r["sid"] == sid)
            # The command itself is the arcade's now (QCF HCB + punch), so it
            # comes from the built matcher, not from the recorded report.
            row = dict(row, rule=next(r for r in info["rules"]
                                      if r["sid"] == sid))
            result, seen = probe(core, base, info, row)
            assert result["entered"], sid
            assert seen["cosmetic"] >= 16 * spawns, (sid, seen)
            print(f"joe {sid}: cyclone cosmetic {seen['cosmetic']} ticks "
                  f"(>= {16 * spawns}), shots seen {seen['hitbox']}, "
                  f"hits={len(result['impacts'])}")
    finally:
        core.close()


if __name__ == "__main__":
    main()
