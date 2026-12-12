#!/usr/bin/env python3
"""Ground Hou'ou no Mai, air-only Toki Tsubute, and Billy's two supers.

This checks command routing and contact on the built ROM, not equivalence of
all animation frames or damage to the arcade. The latter remains a release
gate in docs/MELHORIAS_JOGABILIDADE_ARCADE_2026-12-10.md.
"""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

DOWN, RIGHT, LEFT, UP = 5, 7, 6, 4
PUNCH_A, PUNCH_C, KICK_B = 1, 9, 0
QCB2 = ({DOWN}, {DOWN, LEFT}, {LEFT}, {DOWN}, {DOWN, LEFT}, {LEFT})
QCF2 = ({DOWN}, {DOWN, RIGHT}, {RIGHT}, {DOWN}, {DOWN, RIGHT}, {RIGHT})
QCFHCB = ({DOWN}, {DOWN, RIGHT}, {RIGHT}, {DOWN, RIGHT},
          {DOWN}, {DOWN, LEFT}, {LEFT})


def case(core, select, fighter, motion, button, expected, *, air=False,
         require_contact=True):
    enter_fight(core, select, fighter, "kyo")
    core.ram[0x1090] = core.ram[0x1091] = 0
    core.put(0x4000, 110 << 8)
    core.put(0x4040, 145 << 8)
    core.put(0x4030, 3000)
    core.step(12)
    core.put(0x4000, 110 << 8)
    core.put(0x4040, 145 << 8)
    if air:
        core.buttons[0] = {UP}
        core.step(6)
        core.buttons[0] = set()
        core.step(6)
    for direction in motion[:-1]:
        core.buttons[0] = set(direction)
        core.step(3)
    core.buttons[0] = set(motion[-1]) | {button}
    core.step(4)
    core.buttons[0] = set()
    seen = set()
    hp0 = core.word(0x4050)
    min_hp = hp0
    for _ in range(220):
        seen.add(core.ram[0x4008])
        min_hp = min(min_hp, core.word(0x4050))
        core.step()
    assert expected in seen, (fighter, expected, sorted(seen))
    if require_contact:
        assert min_hp < hp0, (fighter, expected, "no contact")
    print(f"PASS {fighter} sid {expected}: {hp0 - min_hp} damage")


def main():
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        select = boot_select(core)
        case(core, select, "mai", QCB2, PUNCH_A, 50)
        case(core, select, "mai", QCB2, PUNCH_C, 108, air=True,
             require_contact=False)
        for button, sid in ((PUNCH_A, 64), (PUNCH_C, 66)):
            case(core, select, "billy", QCFHCB, button, sid)
        case(core, select, "billy", QCF2, PUNCH_A, 108)
    finally:
        core.close()


if __name__ == "__main__":
    main()
