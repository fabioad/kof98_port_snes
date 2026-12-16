#!/usr/bin/env python3
"""Dr. Doom campaign ending smoke test (src/engine/ddending.asm).

Boots SINGLE PLAY as Dr. Doom (roster 51), jumps straight to the final fight,
lets the boss fall and walks ending1 to its last beat: the Doom route must
take over with CJ_ISCJ = 4, gs 18, scene 1 first, play every still on its
DdStarts frame, fade out/in around each cut (brightness = frames/4), show the
subtitles, and hand back to the campaign's own ending (ending2, screen 5) when
the song ends.  One frame per scene is saved in build/doom_ending_probe/.

START must skip straight to the next ending as well.
"""
import argparse
import re
from pathlib import Path

import numpy as np

from calibration.headless import Core
from capture_cj_ending_video import frame_image
from capture_pair_headless import wait
from test_boss_intro_headless import CORE
from test_cj_ending_headless import (CJ_CUE, CJ_DIRTY, CJ_FRAME, CJ_ISCJ,
                                     CJ_SCENE, E_SCR, GS, ROOT, boss,
                                     single_char)

DOOM = 51
OUT = ROOT / 'build/doom_ending_probe'
GEN = ROOT / 'build/gen_fight/dd_ending.inc'


def schedule():
    text = GEN.read_text()
    count = int(re.search(r'DdSceneCount = (\d+)', text).group(1))
    starts = [int(v) for v in re.findall(r'^\s*\.dw (\d+)$', text, re.M)]
    assert len(starts) == count + 1, starts
    return count, starts


def luma(c):
    return float(np.asarray(frame_image(c).convert('L'), dtype=float).mean())


def to_ending(c):
    single_char(c, DOOM, 'CharDrdoom')
    boss(c)
    wait(c, lambda: c.ram[GS] == 13, 'boss fade', 2000)
    assert c.ram[CJ_ISCJ] == 4, f'latch {c.ram[CJ_ISCJ]} (want 4: Dr. Doom)'
    wait(c, lambda: c.ram[GS] == 8, 'ending1', 2000)
    c.ram[0xF078] = 4                    # E_SCR: skip to the ship explosion
    c.put(0xF079, 6)                     # E_TICK: its last frames
    wait(c, lambda: c.ram[GS] == 18, 'Doom route', 200)
    assert c.ram[CJ_SCENE] == 0, c.ram[CJ_SCENE]


def full_run(rom):
    count, starts = schedule()
    assert count == 3, count
    c = Core(CORE, rom)
    c.rom_path = rom
    c.capture_video = True
    try:
        to_ending(c)
        # The MSU-1 track starts first (bounded wait for busy); the clock
        # starts with it.  CJ_FRAME may hold stale RAM until DdEndStartFar
        # zeroes it.
        wait(c, lambda: c.word(CJ_FRAME) < 4, 'Doom clock reset', 200)
        seen, steps, bright, dark, cues = [], 0, {}, {}, {}
        while c.ram[GS] == 18 and steps < starts[-1] + 600:
            t, scene = c.word(CJ_FRAME), c.ram[CJ_SCENE]
            if not seen or seen[-1][1] != scene:
                seen.append((t, scene))
                print(f'  scene {scene + 1}: clock {t}, song frame {steps}, '
                      f'late {steps - t} frames', flush=True)
            if scene < count:
                mid = (starts[scene] + starts[scene + 1]) // 2
                if t == mid:
                    bright[scene] = luma(c)
                    cues[scene] = c.ram[CJ_CUE]
                    assert c.ram[CJ_DIRTY] == 0, (scene, 'text not flushed')
                    frame_image(c).save(OUT / f'scene{scene + 1}.png')
                if t == starts[scene + 1] - 1:
                    dark[scene] = luma(c)
            c.step()
            steps += 1
        print('scene cuts (clock frame, scene):', seen)
        print('mid-scene luma:', {k + 1: round(v, 1) for k, v in bright.items()})
        print('last-frame luma:', {k + 1: round(v, 1) for k, v in dark.items()})
        print('card at mid-scene:', {k + 1: v for k, v in cues.items()})
        assert [s for _, s in seen] == list(range(count)), seen
        for (t, scene) in seen[1:]:
            assert abs(t - starts[scene]) <= 2, (scene, t, starts[scene])
        for k in range(count):
            assert bright.get(k, 0) > 3 * max(dark.get(k, 0), 1), \
                (k + 1, bright.get(k), dark.get(k))
            assert cues.get(k, 0xFF) != 0xFF, (k + 1, cues.get(k))
        wait(c, lambda: c.ram[GS] == 8 and c.ram[E_SCR] == 5,
             'ending2 after Doom', 200)
        assert c.ram[CJ_ISCJ] == 0, c.ram[CJ_ISCJ]
        print(f'ending length: {steps} emulated frames for {starts[-1]} clock '
              f'frames (song + scene loads)')
    finally:
        c.close()


def skip_run(rom):
    c = Core(CORE, rom)
    c.rom_path = rom
    try:
        to_ending(c)
        c.step(200)
        assert c.ram[GS] == 18
        c.ram[0xF1C8] = 1               # MK_END: special SURVIVOR ending
        c.buttons[0] = {3}               # START
        c.step(6)
        c.buttons[0] = set()
        wait(c, lambda: c.ram[GS] == 10, 'START -> special ending', 400)
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--skip-only', action='store_true')
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    rom = Path(a.rom)
    if not a.skip_only:
        full_run(rom)
    skip_run(rom)
    print('PASS Doom ending: latch, three scenes on the song schedule, '
          'fades, subtitles, handoff; START -> next ending')


if __name__ == '__main__':
    main()
