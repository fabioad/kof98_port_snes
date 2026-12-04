#!/usr/bin/env python3
"""Headless check of gta6op_soundtest.sfc on snes9x (not the libgme render
the build measures): every version plays from the start (A), the last
chorus (X) and the breakdown (Y); R switches version, B stops.

From the PCM snes9x outputs it also checks the point of 3.0.1: in the last
chorus and in the breakdown (no drums at all in 3.0.0) the kick band
(40-120 Hz) carries far more of the mix in every 3.0.1 version than in
3.0.0.  Saves a screenshot to build/gta6op_soundtest_screen.png.

    python3 music/ffg_hq/tools/test_gta6op_soundtest_headless.py
"""
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tools'))
from calibration.headless import Core                         # noqa: E402
from capture_clark_throws_headless import save_frame          # noqa: E402

CORE = '/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so'
B, Y, SELECT, START, UP, DOWN, LEFT, RIGHT, A, X, L, R = range(12)
NAMES = ['3.0.0 ATUAL', '3.0.1 FORTE+ENV', '3.0.1 ONDAS MEDIAS']
DEFAULT_SONG = 2
RATE = 32040
SECONDS = 8


def tap(core, button, hold=3, after=70):
    core.buttons[0] = {button}
    core.step(hold)
    core.buttons[0] = set()
    core.step(after)


def audible(core, frames):
    core.audio_nonzero_batches = 0
    core.step(frames)
    return core.audio_nonzero_batches


def record(core, seconds):
    core.audio_pcm = []
    core.step(int(seconds * 60))
    pcm = np.frombuffer(b''.join(core.audio_pcm), '<i2').astype(float).reshape(-1, 2).mean(1)
    core.audio_pcm = None
    return pcm


def kick_share(x):
    X = np.abs(np.fft.rfft(x)) ** 2
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return float(X[(f >= 40) & (f < 120)].sum() / max(X.sum(), 1e-9))


def main(rom):
    core = Core(CORE, rom)
    core.capture_audio = True
    core.capture_video = True
    try:
        core.step(90)
        for _ in range(DEFAULT_SONG):        # the cursor starts on ONDAS MEDIAS
            tap(core, UP)
        fails, share = [], {}
        for v, name in enumerate(NAMES):
            if v:
                tap(core, DOWN)
            tap(core, A)
            core.step(40)
            a = audible(core, 150)
            tap(core, X, after=20)
            chorus = record(core, SECONDS)
            tap(core, Y, after=20)
            brk = record(core, SECONDS)
            share[v] = (kick_share(chorus), kick_share(brk))
            rms = (np.sqrt(np.mean(chorus ** 2)), np.sqrt(np.mean(brk ** 2)))
            print(f'{name}: start={a} batches; chorus rms {rms[0]:.0f} kick {share[v][0]:.1%}; '
                  f'breakdown rms {rms[1]:.0f} kick {share[v][1]:.1%}', flush=True)
            if a < 40 or min(rms) < 200:
                fails.append((name, a, rms))
        tap(core, R)                         # wraps to version 0, keeps the breakdown
        core.step(40)
        r = audible(core, 120)
        core.step(5)
        save_frame(core.last_frame, ROOT / 'build/gta6op_soundtest_screen.png')
        tap(core, B, hold=8)
        core.step(10)
        silent = audible(core, 60)
        assert not fails, f'silent versions: {fails}'
        for v in range(1, len(NAMES)):
            for k, part in enumerate(('chorus', 'breakdown')):
                assert share[v][k] > 3 * share[0][k], \
                    f'{NAMES[v]} {part}: kick band {share[v][k]:.1%} vs 3.0.0 {share[0][k]:.1%}'
        assert r > 30, 'R did not start the next version'
        assert silent < 10, f'B did not stop ({silent})'
        print(f'PASS gta6op soundtest: {len(NAMES)} versions audible (start, chorus, '
              f'breakdown), 3.0.1 kick band >3x 3.0.0, R and B OK')
    finally:
        core.close()


if __name__ == '__main__':
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'gta6op_soundtest.sfc')
