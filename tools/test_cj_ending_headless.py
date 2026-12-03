#!/usr/bin/env python3
"""CJ campaign ending smoke test.

Boots SINGLE PLAY with CJ, jumps straight to the final Rugal fight, lets the
boss fall and then walks ending1 to its last beat so the CJ route takes over.
Checks the scene/track/subtitle state through gs 18 and saves one frame from
each beat (subtitle on/off, scene 2), then that the campaign's own ending
carries on (ending2's credits, screen 5) -- the SNK card belongs to it.
"""
import argparse
from pathlib import Path

from calibration.headless import Core
from capture_pair_headless import wait, tap, save_frame
from test_mrkarate_headless import frame_image  # noqa: E402
from test_boss_intro_headless import CORE, SEL1, SEL2  # noqa: E402


ROOT = Path(__file__).resolve().parents[1]
GS = 0x1020
C_IDX = 0x10C1
C_STAGE = 0x10C4
CJ = 57
OUT = ROOT / 'build/cj_ending_probe'
CJ_FRAME, CJ_SCENE, CJ_DIRTY, CJ_CUE = 0x5900, 0x5902, 0x5903, 0x5904
CJ_LATCHED, CJ_ISCJ = 0x5905, 0x5906
E_SCR, MK_END = 0xF078, 0xF1C8


CJ_CELL = 51


def single_cj(c):
    single_char(c, CJ, 'CharCj')


def single_char(c, sel, desc):
    """SINGLE PLAY as roster entry `sel`; checks P1's descriptor `desc`."""
    for _ in range(80):
        if c.ram[GS] == 6:
            break
        tap(c, 3)
    wait(c, lambda: c.ram[GS] == 6, 'mode menu')
    c.ram[0xF070] = 0                # SINGLE PLAY
    c.step(4)
    tap(c, 3)
    wait(c, lambda: c.ram[GS] == 5, 'select')
    c.ram[SEL1] = sel                # force the pick (CJ's hidden form too)
    c.ram[0x108E] = 1                # lock1
    c.ram[0x108F] = 1                # lock2
    c.ram[0x1090] = 0                # P1 human
    c.ram[0x1091] = 1                # P2 CPU
    c.step()
    tap(c, 3)
    wait(c, lambda: c.ram[GS] == 1, 'fight', 3600)
    want = symbol(c, desc) & 0xFFFF
    assert c.word(0x402C) == want, (hex(c.word(0x402C)), hex(want))


def symbol(c, name):
    """Address of `name` from the ROM's symbol file (e.g. CharCj, the
    descriptor in FP+F_CHAR): it moves whenever FightData grows, so never
    hard-code it."""
    rom = getattr(c, 'rom_path', ROOT / 'kof98-snes.sfc')
    for line in Path(rom).with_suffix('.symfull').read_text().splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[1] == name:
            return int(parts[0], 16)
    raise SystemExit(f'{name} not found in the .symfull')


def boss(c, final_ko=True):
    c.ram[C_IDX] = 6
    c.ram[C_STAGE] = 5
    c.ram[SEL2] = 3
    c.step(2)
    c.put(0x4050, 0)                 # Omega entrance
    wait(c, lambda: c.ram[GS] == 4, 'omega intro', 2000)
    wait(c, lambda: c.ram[GS] == 1, 'omega ready', 2000)
    if final_ko:
        c.put(0x4050, 0)             # final KO -> ending1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--frames')
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    c = Core(CORE, Path(a.rom))
    c.rom_path = Path(a.rom)
    c.capture_video = True
    try:
        single_cj(c)
        print('P1 char', c.ram[SEL1], 'CJ latch', c.ram[CJ_ISCJ])
        boss(c)
        wait(c, lambda: c.ram[GS] == 13, 'boss fade', 2000)
        wait(c, lambda: c.ram[GS] == 8, 'ending1', 2000)
        c.ram[0xF078] = 4                # E_SCR: skip to ship explosion
        c.put(0xF079, 6)                 # E_TICK: last frames of screen 4
        wait(c, lambda: c.ram[GS] == 18, 'CJ route', 200)
        print('CJ ending entered; is_cj', c.ram[CJ_ISCJ])
        assert c.ram[CJ_ISCJ] == 1
        assert c.ram[CJ_SCENE] == 0
        # scene 1: run to the first spoken line (8 s).  The scene's SNESMOD
        # song loads first (spcLoad, NMI off, ~30 frames), so wait on the
        # scene clock rather than a fixed number of emulated frames.
        wait(c, lambda: c.word(CJ_FRAME) >= 520, 'scene 1 at 8 s', 600)
        assert c.ram[GS] == 18 and c.ram[CJ_SCENE] == 0, (c.ram[GS], c.ram[CJ_SCENE])
        wait(c, lambda: c.ram[CJ_DIRTY] == 0, 'first subtitle flushed', 20)
        save_frame(c.last_frame, OUT / 's1_quote.png')
        assert c.ram[CJ_CUE] == 0, c.ram[CJ_CUE]
        # skip to scene 2
        c.buttons[0] = {3}
        for _ in range(6):
            c.step()
        c.buttons[0] = set()
        for _ in range(6):
            c.step()
        assert c.ram[CJ_SCENE] == 1, c.ram[CJ_SCENE]
        for i in range(20):
            c.step()
        wait(c, lambda: c.ram[CJ_DIRTY] == 0, 'scene2 subtitle', 20)
        save_frame(c.last_frame, OUT / 's2_quote.png')
        # skip scene 2: the campaign's own ending follows (ending2 credits)
        c.buttons[0] = {3}
        for _ in range(6):
            c.step()
        c.buttons[0] = set()
        wait(c, lambda: c.ram[GS] == 8 and c.ram[E_SCR] == 5, 'ending2 after CJ', 400)
        assert c.ram[CJ_ISCJ] == 0, c.ram[CJ_ISCJ]
        c.step(60)
        save_frame(c.last_frame, OUT / 'ending2.png')
        print('PASS CJ ending: route, quotes, scene 2, then the credits')
    finally:
        c.close()


if __name__ == '__main__':
    main()
