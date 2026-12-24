#!/usr/bin/env python3
"""Chun-Li & Li-Fen campaign ending smoke test.

Same route as CJ's (test_cj_ending_headless.py): SINGLE PLAY, straight to the
final boss, ending1's last beat -> the character ending (CJ_ISCJ = 3, the
cjending.asm engine on slots 2/3).  Runs once as Chun-Li and once as Li-Fen:

  chunli  English: scene 1's first line, START to scene 2, START to the
          campaign's credits (ending2, screen 5).
  linfen  Japanese (Q_LANG = 4): scene 1's first line and the Vega line,
          scene 2 played to its last line and its natural end, then the
          credits.

Frames go to build/cl_ending_probe/<char>_*.png.
"""
import argparse
from pathlib import Path

from calibration.headless import Core
from capture_pair_headless import wait, save_frame
from test_boss_intro_headless import CORE, SEL1  # noqa: E402
from test_cj_ending_headless import (CJ_CUE, CJ_DIRTY, CJ_FRAME, CJ_ISCJ,  # noqa: E402
                                     CJ_SCENE, E_SCR, GS, ROOT, boss, single_char)
from test_roster import parse_tables  # noqa: E402

OUT = ROOT / 'build/cl_ending_probe'
Q_LANG = 0xF07F
ROSTER = {row['name']: i for i, row in parse_tables().items()}
CHARS = {'chunli': (ROSTER['chunli'], 'CharChunli', 0),
         'linfen': (ROSTER['linfen'], 'CharLinfen', 4)}
FPS = 60
S1_CUES = [6, 15, 24, 33]               # build_cj_ending.CL_CUES[1] starts (s)
S2_LAST = 72                            # last line of scene 2 (s)
S2_LEN = 4774                           # CL_SCENE_FRAMES[2]


def press_start(c):
    c.buttons[0] = {3}
    for _ in range(6):
        c.step()
    c.buttons[0] = set()
    for _ in range(6):
        c.step()


def at_cue(c, scene, cue, t, name, out):
    wait(c, lambda: c.word(CJ_FRAME) >= t * FPS + 20, f'{name} at {t} s', t * FPS + 600)
    assert c.ram[GS] == 18 and c.ram[CJ_SCENE] == scene, (c.ram[GS], c.ram[CJ_SCENE])
    wait(c, lambda: c.ram[CJ_DIRTY] == 0, f'{name} subtitle flushed', 20)
    assert c.ram[CJ_CUE] == cue, (name, c.ram[CJ_CUE], cue)
    save_frame(c.last_frame, out)


def run(rom, char):
    sel, desc, lang = CHARS[char]
    c = Core(CORE, Path(rom))
    c.rom_path = Path(rom)
    c.capture_video = True
    try:
        single_char(c, sel, desc)
        print(char, 'P1 char', c.ram[SEL1], 'latch', c.ram[CJ_ISCJ])
        boss(c)
        wait(c, lambda: c.ram[GS] == 13, 'boss fade', 2000)
        wait(c, lambda: c.ram[GS] == 8, 'ending1', 2000)
        c.ram[0xF078] = 4                # E_SCR: skip to ship explosion
        c.put(0xF079, 6)                 # E_TICK: last frames of screen 4
        wait(c, lambda: c.ram[GS] == 18, 'character ending route', 200)
        assert c.ram[CJ_ISCJ] == 3, c.ram[CJ_ISCJ]
        assert c.ram[CJ_SCENE] == 0
        c.ram[Q_LANG] = lang
        at_cue(c, 0, 0, S1_CUES[0], 's1 line 1', OUT / f'{char}_s1_line1.png')
        if char == 'linfen':
            at_cue(c, 0, 1, S1_CUES[1], 's1 Vega line', OUT / f'{char}_s1_vega.png')
        press_start(c)
        assert c.ram[CJ_SCENE] == 1, c.ram[CJ_SCENE]
        at_cue(c, 1, 0, 0, 's2 line 1', OUT / f'{char}_s2_line1.png')
        if char == 'linfen':
            at_cue(c, 1, 12, S2_LAST, 's2 last line', OUT / f'{char}_s2_last.png')
            # no START: the scene ends on its own at S2_LEN
            wait(c, lambda: c.ram[GS] == 8 and c.ram[E_SCR] == 5,
                 'ending2 after scene 2', S2_LEN - S2_LAST * FPS + 400)
        else:
            press_start(c)
            wait(c, lambda: c.ram[GS] == 8 and c.ram[E_SCR] == 5, 'ending2', 400)
        assert c.ram[CJ_ISCJ] == 0, c.ram[CJ_ISCJ]
        c.step(60)
        save_frame(c.last_frame, OUT / f'{char}_ending2.png')
        print(f'PASS {char}: route, quotes, scene 2, then the credits')
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--char', choices=sorted(CHARS), action='append')
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    for char in a.char or ('chunli', 'linfen'):
        run(a.rom, char)


if __name__ == '__main__':
    main()
