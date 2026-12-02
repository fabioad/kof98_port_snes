#!/usr/bin/env python3
"""Exercise Kasumi's forward and backward double tap on both pads."""
import argparse
from pathlib import Path

from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--rom', type=Path, default=ROOT / 'kof98-snes.sfc')
    args = parser.parse_args()
    core = Core(CORE, args.rom.resolve())
    try:
        enter_fight(core, boot_select(core), 'kasumi', 'kasumi')
        core.ram[0x1090] = core.ram[0x1091] = 0
        base = core.save()
        for side in (0, 1):
            fp, other = 0x4000 + side * 0x40, 0x4040 - side * 0x40
            for facing in (1, -1):
                for sid, direction in ((45, facing), (46, -facing)):
                    core.load(base)
                    core.buttons = [set(), set()]
                    core.put(fp, (100 if facing == 1 else 190) << 8)
                    core.put(other, (190 if facing == 1 else 100) << 8)
                    core.step(12)
                    assert core.word(fp + 14) == facing & 0xffff
                    key = 7 if direction == 1 else 6
                    active = []
                    for frame in range(120):
                        core.buttons[side] = {key} if frame < 4 or 7 <= frame < 15 else set()
                        core.step()
                        if core.ram[fp + 8] == sid:
                            active.append((core.word(fp), core.word(fp + 2), core.ram[fp + 10]))
                    label = f'P{side + 1}, facing={facing:+}, sid={sid}'
                    assert len(active) >= 2, f'{label}: double tap never reached the dash'
                    assert (active[-1][0] - active[0][0]) * direction >= 10 * 256, label
                    assert len({elem for _, _, elem in active}) >= 2, label
                    assert any(y > 0 for _, y, _ in active) == (sid == 46), label
                    assert core.ram[fp + 8] == core.word(fp + 2) == 0, label
                    print(f'PASS {label}: movimento, animação e recuperação')
    finally:
        core.close()


if __name__ == '__main__':
    main()
