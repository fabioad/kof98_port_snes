#!/usr/bin/env python3
"""Mr. Karate's CPU personality is always level 9 and counter-heavy.

The secret boss must keep his own AiTab (id 53) instead of falling back to
Kyo's table, advertise the top HUD level and answer a committed attack with
his own offense much more often than a normal opponent.

Run after a PVSnesLib build:

    python3 tools/test_mrkarate_ai_headless.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from capture_pair_headless import wait, tap              # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
ROM = ROOT / "kof98-snes.sfc"
GS, SEL1, SEL2 = 0x1020, 0x1085, 0x1086
LOCK1, LOCK2, CPU1, CPU2 = 0x108E, 0x108F, 0x1090, 0x1091
AI_LEVEL, AI_FLAGS = 0x10EB, 0x1105
AI_DBG_THREAT, AI_DBG_COUNTER = 0x4688, 0x468F
HUDMAP = 0x4700
MK, KYO = 54, 0
STRONG_PUNCH = 9


def enter_boss_fight(core):
    for _ in range(80):
        if core.ram[GS] == 6:
            break
        tap(core, 3)
    wait(core, lambda: core.ram[GS] == 6, "mode menu")
    core.ram[0xF070] = 1                    # SINGLE VS
    core.step(4)
    tap(core, 3)
    wait(core, lambda: core.ram[GS] == 5, "select")
    core.ram[SEL1] = KYO
    core.ram[SEL2] = MK
    core.ram[LOCK1] = core.ram[LOCK2] = 1
    core.ram[CPU1] = 0                      # human P1 keeps the boss
    core.ram[CPU2] = 1
    core.ram[AI_LEVEL] = 1                  # prove the boss overrides it
    core.step()
    wait(core, lambda: core.ram[GS] == 1, "fight", 6000)
    core.step(120)


def main():
    core = Core(CORE, ROM)
    try:
        enter_boss_fight(core)
        assert core.ram[SEL2] == MK, f"Mr. Karate not loaded: {core.ram[SEL2]}"
        assert core.ram[AI_FLAGS] & 0x10, (
            f"Mr. Karate used another AiTab (flags={core.ram[AI_FLAGS]:#x})")
        # Tiles 1010/1011 show the OPTIONS level, 1012/1013 the boss's 8.
        tile = core.word(HUDMAP + (25 * 32 + 18) * 2) & 0x3FF
        assert tile == 1012, f"HUD level digit tile {tile}, want LEVEL 8"

        # Independent trials: the boss stands at mid range while P1 commits a
        # strong punch.  In one long bout he is either comboing P1 or stuck in
        # hitstun and almost never gets to read anything; the old 1/77 here
        # was clip commit counters sharing the AI counters' bytes.
        core.ram[CPU2] = 0                      # let both settle to neutral
        for _ in range(900):
            core.step()
            if core.ram[0x4008] == 0 and core.ram[0x4048] == 0 \
                    and not core.word(0x4002):
                break
        else:
            raise AssertionError("the bout never settled to neutral")
        base = core.save()
        threat = counter = 0
        for trial in range(60):
            core.load(base)
            core.step(trial * 7 % 53)
            core.put(0x4000, 90 << 8)
            core.put(0x4040, 160 << 8)
            for address, value in ((0x4010, 200), (0x4050, 200),
                                   (0x4030, 0), (0x4070, 0)):
                core.put(address, value)
            core.ram[0x10EE] = core.ram[0x10EF] = 0
            t0, c0 = core.ram[AI_DBG_THREAT], core.ram[AI_DBG_COUNTER]
            core.buttons[0] = {STRONG_PUNCH}
            core.step(4)                        # P1 is swinging...
            core.buttons[0] = set()
            assert core.ram[0x4008] == 6, core.ram[0x4008]
            core.ram[CPU2] = 1                  # ...when the boss looks up
            core.step(6)
            threat += (core.ram[AI_DBG_THREAT] - t0) & 255
            counter += (core.ram[AI_DBG_COUNTER] - c0) & 255
        print(f"{counter}/{threat} reads")
        assert threat > 0, "Mr. Karate never reacted to the attack"
        assert counter * 4 >= threat, \
            f"Mr. Karate counters too little ({counter}/{threat})"
        print(f"PASS Mr. Karate CPU: own table, HUD LEVEL 8, "
              f"{counter}/{threat} threat reads countered")
    finally:
        core.close()


if __name__ == "__main__":
    main()
