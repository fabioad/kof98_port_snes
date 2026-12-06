#!/usr/bin/env python3
"""Check the DM/MAX tornado reaches the cosmetic streamed effect slot."""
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
    seen = []

    def step(*args, **kwargs):
        value = original_step(*args, **kwargs)
        for slot in (0, SPK_SIZE):
            a = SPARKS + slot
            if core.word(a + SPK_ANIM):
                if core.word(a + SPK_GRD) == 0x13FF:
                    seen.append((core.word(a + SPK_ANIM),
                                 core.ram[a + SPK_ATTR],
                                 core.ram[a + SPK_TTL]))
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
        for sid in (108, 87):
            row = next(r for r in report["joe"]["results"]
                       if r["sid"] == sid)
            result, seen = probe(core, base, info, row)
            assert result["entered"], sid
            assert seen, (sid, "tornado cosmetic slot never spawned")
            attrs = {attr for _anim, attr, _ttl in seen}
            anims = {anim for anim, _attr, _ttl in seen}
            assert all(not attr & 0x80 for attr in attrs), (sid, attrs)
            print(f"joe {sid}: tornado slots anim={sorted(anims)} "
                  f"attrs={sorted(attrs)} ticks={len(seen)} "
                  f"hits={len(result['impacts'])}")
    finally:
        core.close()


if __name__ == "__main__":
    main()
