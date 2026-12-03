#!/usr/bin/env python3
"""Jason & Lucia campaign ending smoke test (src/engine/jlending.asm).

Run 1 (Jason): SINGLE PLAY -> final Rugal fight -> KO -> ending1's last beat,
then the JL route must take over and play every scene to the end of the song:

  * CJ_ISCJ = 2 (Jason/Lucia latch), gs 18, scene 1 first;
  * each scene starts exactly on its JlStarts frame (build/gen_fight/
    jl_ending.inc) and the stills alternate in order;
  * the screen fades: dark right at each cut, bright mid-scene;
  * after the last scene (the song end) the campaign's own ending carries on
    (ending2's credits, screen 5), which shows the SNK card.

Run 2 (Lucia): the latch also picks the ending for Lucia; with MK_END set
(perfect run against Mr. Karate) START hands over to the special SURVIVOR
ending (gs 10).

Run 3 (latch): Kyo vs Jason in a VS fight, starting from the old
once-per-power-on latch state.  The latch must follow each KO's winner:
Jason's round -> 2, Kyo's round -> 0 (Team Play uses the same rule: the
active member that lands the boss KO).

One frame per scene is saved in build/jl_ending_probe/.
"""
import argparse
import re
from pathlib import Path

import numpy as np

from calibration.headless import Core
from capture_pair_headless import tap, wait
from test_counter_grab_headless import boot_select, enter_fight
from capture_cj_ending_video import frame_image
from test_boss_intro_headless import CORE
from test_cj_ending_headless import (CJ_FRAME, CJ_ISCJ, CJ_LATCHED, CJ_SCENE,
                                     E_SCR, GS, MK_END, ROOT, boss, single_char)

JASON, LUCIA = 54, 56
OUT = ROOT / 'build/jl_ending_probe'
GEN = ROOT / 'build/gen_fight/jl_ending.inc'


def schedule():
    text = GEN.read_text()
    count = int(re.search(r'JlSceneCount = (\d+)', text).group(1))
    starts = [int(v) for v in re.findall(r'^\s*\.dw (\d+)$', text, re.M)]
    assert len(starts) == count + 1, starts
    return count, starts


def luma(c):
    return float(np.asarray(frame_image(c).convert('L'), dtype=float).mean())


def to_ending(c, sel, desc):
    single_char(c, sel, desc)
    c.ram[CJ_ISCJ] = 0                   # the old bug's state: latched once
    c.ram[CJ_LATCHED] = 0xA5             #   (attract demo), never again
    boss(c)
    wait(c, lambda: c.ram[GS] == 13, 'boss fade', 2000)
    assert c.ram[CJ_ISCJ] == 2, f'latch {c.ram[CJ_ISCJ]} (want 2: Jason/Lucia)'
    wait(c, lambda: c.ram[GS] == 8, 'ending1', 2000)
    c.ram[0xF078] = 4                    # E_SCR: skip to the ship explosion
    c.put(0xF079, 6)                     # E_TICK: its last frames
    wait(c, lambda: c.ram[GS] == 18, 'JL route', 200)
    assert c.ram[CJ_SCENE] == 0, c.ram[CJ_SCENE]


def full_run(rom):
    count, starts = schedule()
    c = Core(CORE, rom)
    c.rom_path = rom
    c.capture_video = True
    try:
        to_ending(c, JASON, 'CharJason')
        # The song loads first (spcLoad, NMI off); the clock starts with it.
        # CJ_FRAME may hold stale RAM until JlEndStartFar zeroes it.
        wait(c, lambda: c.word(CJ_FRAME) < 4, 'JL clock reset', 200)
        seen, steps, bright, dark = [], 0, {}, {}
        while c.ram[GS] == 18 and steps < starts[-1] + 600:
            t, scene = c.word(CJ_FRAME), c.ram[CJ_SCENE]
            if not seen or seen[-1][1] != scene:
                seen.append((t, scene))
                # drift: emulated frames (= song time) vs the scene clock
                print(f'  scene {scene + 1}: clock {t}, song frame {steps}, '
                      f'late {steps - t} frames', flush=True)
            if scene < count:
                mid = (starts[scene] + starts[scene + 1]) // 2
                if t == mid:
                    bright[scene] = luma(c)
                    frame_image(c).save(OUT / f'scene{scene + 1}.png')
                if t == starts[scene + 1] - 1:
                    dark[scene] = luma(c)
            c.step()
            steps += 1
        print('scene cuts (clock frame, scene):', seen)
        print('mid-scene luma:', {k + 1: round(v, 1) for k, v in bright.items()})
        print('last-frame luma:', {k + 1: round(v, 1) for k, v in dark.items()})
        assert [s for _, s in seen] == list(range(count)), seen
        for (t, scene) in seen[1:]:
            assert abs(t - starts[scene]) <= 1, (scene, t, starts[scene])
        for k in range(count):
            assert bright.get(k, 0) > 3 * max(dark.get(k, 0), 1), \
                (k + 1, bright.get(k), dark.get(k))
        wait(c, lambda: c.ram[GS] == 8 and c.ram[E_SCR] == 5, 'ending2 after JL', 120)
        assert c.ram[CJ_ISCJ] == 0, c.ram[CJ_ISCJ]
        print(f'ending length: {steps} emulated frames for {starts[-1]} clock frames '
              f'(song + scene loads)')
    finally:
        c.close()


def skip_run(rom):
    c = Core(CORE, rom)
    c.rom_path = rom
    try:
        to_ending(c, LUCIA, 'CharLucia')
        c.step(200)
        assert c.ram[GS] == 18
        c.ram[MK_END] = 1                # perfect run that met Mr. Karate
        c.buttons[0] = {3}               # START
        c.step(6)
        c.buttons[0] = set()
        wait(c, lambda: c.ram[GS] == 10, 'START -> special ending', 400)
    finally:
        c.close()


def latch_run(rom):
    P1_HP, P2_HP = 0x4010, 0x4050
    probe = Core(CORE, rom)
    try:
        select = boot_select(probe)
    finally:
        probe.close()
    c = Core(CORE, rom)
    try:
        enter_fight(c, select, 'kyo', 'jason')
        c.ram[CJ_ISCJ] = 0
        c.ram[CJ_LATCHED] = 0xA5
        c.put(P1_HP, 0)                  # Jason (P2) wins the round
        wait(c, lambda: c.ram[GS] == 2, 'KO 1', 300)
        c.step(4)
        assert c.ram[CJ_ISCJ] == 2, f'Jason KO: latch {c.ram[CJ_ISCJ]}'
        wait(c, lambda: c.ram[GS] == 1, 'round 2', 3000)
        c.step(30)
        c.put(P2_HP, 0)                  # Kyo (P1) wins the next one
        wait(c, lambda: c.ram[GS] == 2, 'KO 2', 300)
        c.step(4)
        assert c.ram[CJ_ISCJ] == 0, f'Kyo KO: latch {c.ram[CJ_ISCJ]}'
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--skip-only', action='store_true')
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    rom = Path(a.rom)
    latch_run(rom)
    if not a.skip_only:
        full_run(rom)
    skip_run(rom)
    print('PASS JL ending: KO-winner latch, scenes on the song schedule, fades, '
          'credits after; Lucia + START -> special ending')


if __name__ == '__main__':
    main()
