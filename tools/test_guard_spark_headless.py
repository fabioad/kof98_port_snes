#!/usr/bin/env python3
"""Guard sparks must actually reach OAM.

A blocked normal hit spawns SparkGuard in HitCheck immediately before
TickSpark runs.  The old guard clip had one frame with duration 1, so
TickSpark freed the slot in the same tick and BuildOam never saw it.
The guard clip now holds three expanding frames for two ticks each.

Run after a PVSnesLib build:

    python3 tools/test_guard_spark_headless.py
"""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
SPARKS, SPK_SIZE, SPK_ANIM, SPK_FIDX = 0x4200, 20, 4, 6
F_HP1, F_HP2 = 0x4010, 0x4050
LEFT, WEAK_PUNCH = 6, 1


def guard_anim_address():
    for name in ("kof98-snes.symfull", "kof98-snes.sym"):
        p = ROOT / name
        if not p.exists():
            continue
        for line in p.read_text().splitlines():
            fields = line.split()
            if len(fields) == 2 and fields[1] == "SparkGuard":
                return int(fields[0], 16) & 0xFFFF
    raise SystemExit("SparkGuard missing from symbol file")


def main():
    guard = guard_anim_address()
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        sel = boot_select(core)
        enter_fight(core, sel, "kyo", "kyo")
        core.ram[0x1090] = core.ram[0x1091] = 0
        core.put(0x4000, 90 << 8)
        core.put(0x4040, 122 << 8)
        core.put(F_HP1, 200)
        core.put(F_HP2, 200)
        core.buttons[0] = {LEFT}          # hold back and block
        core.step(10)
        core.buttons[1] = {WEAK_PUNCH}
        core.step(2)
        core.buttons[1] = set()

        ticks = 0
        frames = set()
        for _ in range(40):
            core.step()
            for slot in range(2):
                base = SPARKS + slot * SPK_SIZE
                if core.word(base + SPK_ANIM) == guard:
                    ticks += 1
                    frames.add(core.ram[base + SPK_FIDX])
            if ticks >= 8 and len(frames) >= 2:
                break
        assert ticks >= 3, f"guard spark visible for only {ticks} ticks"
        assert len(frames) >= 2, f"guard spark never animated ({frames})"
        assert core.word(F_HP1) == 200, "blocked hit still damaged P1"
        print(f"PASS guard spark visible {ticks} ticks, frames {sorted(frames)}",
              flush=True)
    finally:
        core.close()


if __name__ == "__main__":
    main()
