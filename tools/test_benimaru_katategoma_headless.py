#!/usr/bin/env python3
"""Verify Benimaru's Raiko Katategoma damage and hit count headlessly."""
import json
from pathlib import Path

from audit_specials_headless import attempt, character, settle
from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

ROOT = Path(__file__).resolve().parents[1]


def main():
    report = json.loads((ROOT / "work/super_takes_full_kyo/" /
                         "capture_report.json").read_text())
    row = next(r for r in report["benimaru"]["results"] if r["sid"] == 66)
    core = None
    for _ in range(8):
        candidate = Core(CORE, ROOT / "kof98-snes.sfc")
        try:
            select = boot_select(candidate)
            enter_fight(candidate, select, "benimaru", "kyo")
            core = candidate
            break
        except Exception:
            candidate.close()
    if core is None:
        raise RuntimeError("could not boot Benimaru")
    try:
        core.ram[0x1090] = core.ram[0x1091] = 0
        settle(core)
        base = core.save()
        info = character("benimaru", ROOT / "build/gen_fight")
        result = attempt(core, base, info, row["rule"],
                         **row["capture_setup"])
        hits = [h for h in result["impacts"] if h["after_entry"]]
        total = sum(h["hp_before"] - h["hp_after"] for h in hits)
        print(f"Raiko Katategoma: {len(hits)} hits, {total} HP, "
              f"states={[h['state'] for h in hits]}")
        assert len(hits) == 5, len(hits)
        assert 67 <= total <= 100, total
        assert result["clock_stall"] <= 360, result["clock_stall"]
    finally:
        core.close()


if __name__ == "__main__":
    main()
