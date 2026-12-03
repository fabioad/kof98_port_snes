#!/usr/bin/env python3
"""Record Krauser vs Mr. Karate: Rugal-stage boss intro + a short bout.

Boots SINGLE PLAY with Krauser (P1), qualifies for the secret Mr. Karate
boss, and pipes every frame from the Rugal still through the smoke
entrance and a few seconds of CPU-vs-CPU fighting into ffmpeg.

    python3 tools/capture_mrkarate_intro_video.py --out work/videos/krauser_vs_mrkarate.mp4
    python3 tools/capture_mrkarate_intro_video.py --png-dir /tmp/frames   # frame dump
"""
import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))

import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

from test_mrkarate_headless import new, qualify, GS, PHASE, SEL1  # noqa: E402
from test_boss_intro_headless import tap, wait, SEL2, LOCK1, LOCK2, CPU1, CPU2  # noqa: E402

KRAUSER = 40
SPK1 = 0x4200 + 20


def frame_image(core):
    """libretro frame -> RGB PIL image (XRGB8888, RGB565 or 0RGB1555)."""
    width, height, pitch, raw, fmt = core.last_frame
    if fmt == 1:
        return Image.frombytes('RGB', (width, height), raw, 'raw', 'BGRX', pitch)
    px = np.frombuffer(raw, dtype='<u2', count=pitch // 2 * height)
    px = px.reshape(height, pitch // 2)[:, :width].astype(np.uint32)
    if fmt == 2:
        r, g, b = px >> 11 & 31, px >> 5 & 63, px & 31
        rgb = np.dstack([r * 255 // 31, g * 255 // 63, b * 255 // 31])
    else:
        r, g, b = px >> 10 & 31, px >> 5 & 31, px & 31
        rgb = np.dstack([r * 255 // 31, g * 255 // 31, b * 255 // 31])
    return Image.fromarray(rgb.astype(np.uint8), 'RGB')


def start_krauser(core):
    for _ in range(80):
        if core.ram[GS] == 6:
            break
        tap(core, 3)
    wait(core, lambda: core.ram[GS] == 6, 'mode menu')
    core.ram[0xF070] = 0                 # SINGLE PLAY
    core.step(4)
    tap(core, 3)
    wait(core, lambda: core.ram[GS] == 5, 'select')
    core.ram[SEL1] = KRAUSER
    core.ram[SEL2] = 1
    core.ram[LOCK1] = 1
    core.ram[LOCK2] = 1
    core.ram[CPU1] = 0                   # human route qualifies the boss
    core.ram[CPU2] = 1
    core.step()
    wait(core, lambda: core.ram[GS] == 1, 'single fight', 3600)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--out', default=str(ROOT / 'work/videos/krauser_vs_mrkarate.mp4'))
    ap.add_argument('--png-dir')
    ap.add_argument('--fight-seconds', type=int, default=12)
    ap.add_argument('--skip-still', type=int, default=0,
                    help='frames of the Rugal still to skip before recording')
    args = ap.parse_args()

    c = new(Path(args.rom))
    start_krauser(c)
    qualify(c)
    for _ in range(600):
        if c.ram[GS] == 16:
            break
        c.step()
    c.step(args.skip_still)

    frames = []
    ff = None
    if not args.png_dir:
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        ff = subprocess.Popen(
            ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo',
             '-pix_fmt', 'rgb24', '-s', '256x224', '-r', '60', '-i', '-',
             '-vf', 'scale=768:672:flags=neighbor', '-c:v', 'libx264',
             '-pix_fmt', 'yuv420p', '-crf', '16', args.out],
            stdin=subprocess.PIPE)
    else:
        Path(args.png_dir).mkdir(parents=True, exist_ok=True)

    def emit(n):
        img = frame_image(c).convert('RGB').crop((0, 0, 256, 224))
        if ff:
            ff.stdin.write(img.tobytes())
        else:
            img.save(Path(args.png_dir) / f'f{n:05d}.png')
            frames.append((n, c.ram[GS], c.ram[PHASE], c.word(SPK1 + 4),
                           c.ram[SPK1 + 6], c.ram[SPK1 + 14],
                           c.word(SPK1), c.word(SPK1 + 2)))

    n = 0
    fight_left = None
    while n < 60 * 90:
        c.step()
        emit(n)
        n += 1
        if fight_left is None and c.ram[GS] == 1 and c.ram[PHASE] == 0:
            fight_left = 60 * args.fight_seconds
            c.ram[0x1090] = 1            # P1 Krauser -> CPU for the bout
        if fight_left is not None:
            fight_left -= 1
            if fight_left <= 0:
                break
    if ff:
        ff.stdin.close()
        ff.wait()
        print('wrote', args.out, n, 'frames')
    else:
        log = Path(args.png_dir) / 'log.txt'
        log.write_text('\n'.join(' '.join(map(str, f)) for f in frames))
        print('dumped', n, 'frames to', args.png_dir)
    c.close()


if __name__ == '__main__':
    main()
