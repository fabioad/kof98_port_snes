#!/usr/bin/env python3
"""Yuki's Ai no Kusanagi: Kyo helper art, mirror-Kyo shot, recovery.

The native engine has no MUGEN helper bodies, so Yuki's Kusanagi super rides
the pooled projectile slot (sid 89) with Kyo's AIR 1903 cel as the alternate
ProjFx clip.  These checks cover the three port-side rules:

  * the Kyo sprite is drawn for ordinary opponents (OAM gains its cells);
  * against Kyo / Kyo Nests / Kyo Ash the alternate Kyo cel would duplicate
    the opponent, so the primary (flame) clip is drawn instead -- the shot
    stays visible exactly as it was before the Kyo art landed;
  * anim 3300's source 255-tick tail no longer freezes Yuki for four
    seconds; the move returns to stand shortly after the attack.

Run after a PVSnesLib build:

    python3 tools/test_yuki_kusanagi_headless.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
F_STATE = 0x4008
F_POWER = 0x4030
HP2 = 0x4050
OAM = 0x1800
SPARKS = 0x4200
SPK_ANIM = 4
SPK_ATTR = 15
SPK_GRD = 18
SPK_SIZE = 20

DOWN, LEFT, RIGHT = 5, 6, 7
Y, X = 1, 9


def word(core, address):
    return core.ram[address] | core.ram[address + 1] << 8


def effect_cells(core):
    """DrawSparks OAM cells: palette 2 (sparks) and 4 (projectiles)."""
    oam = bytes(core.ram[OAM:OAM + 512])
    return sum(1 for i in range(128)
               if (oam[i * 4 + 3] & 0x0E) in (4, 8) and oam[i * 4 + 1] < 0xF0)


def trigger_super(core):
    """D, B, D, F + Y+X (source SUP_AI_MAX, sid 89)."""
    core.put(F_POWER, 3000)
    core.step(4)
    for direction in ((DOWN,), (LEFT,), (DOWN,), (RIGHT,)):
        core.buttons[0] = set(direction)
        core.step(3)
    core.buttons[0] = {Y, X}
    core.step(4)
    core.buttons[0] = set()


def run_case(opponent):
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        select = boot_select(core)
        enter_fight(core, select, "yuki", opponent)
        core.ram[0x1090] = 0             # human P1: drive the command ourselves
        core.ram[0x1091] = 0
        core.step(40)
        hp_before = word(core, HP2)
        trigger_super(core)

        active_cells = 0
        projectile_seen = False
        anim = 0
        recovery = None
        for tick in range(1, 220):
            core.step()
            if 44 <= tick <= 76:
                active_cells = max(active_cells, effect_cells(core))
            if word(core, SPARKS + SPK_ANIM):
                projectile_seen = True
                if not anim:
                    anim = word(core, SPARKS + SPK_ANIM)
            if core.ram[F_STATE] != 89 and tick > 10 and recovery is None:
                recovery = tick

        hp_after = word(core, HP2)
        assert projectile_seen, f"{opponent}: Kusanagi projectile never spawned"
        # The super flash holds only the opponent now (arcade rule), so the
        # move no longer spends ~47 extra ticks frozen: 123 became 76.
        assert recovery is not None and 60 <= recovery <= 130, \
            f"{opponent}: recovery tick {recovery} (expected ~76)"
        assert hp_after < hp_before, \
            f"{opponent}: super did not connect ({hp_before}->{hp_after})"
        # Count the effect's own palette-2 OAM cells.  The old check read the
        # global OAM top and SPK_GRD bit1, but that bit now marks the super
        # tier and a busy opponent can saturate the 128-cell OAM list.
        assert active_cells >= 5, \
            (f"{opponent}: shot cells missing from OAM "
             f"({active_cells} effect cells)")
        print(f"PASS vs {opponent}: recovery={recovery}, "
              f"shot drawn ({active_cells} effect cells), "
              f"super hits {hp_before}->{hp_after}")
        return anim
    finally:
        core.close()


def main():
    # Ordinary opponents get the Kyo cel (alternate clip); the three Kyo
    # fighters get the primary clip so the shot stays visible without
    # duplicating the opponent.
    alt_anim = run_case("mai")
    for opponent in ("kyo", "kyonests", "kyoash"):
        assert run_case(opponent) != alt_anim, \
            f"{opponent}: duplicate Kyo cel drawn against Kyo"
    print("PASS: Yuki Kusanagi Kyo art, mirror-Kyo shot and recovery")


if __name__ == "__main__":
    main()
