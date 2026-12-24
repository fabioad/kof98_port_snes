#!/usr/bin/env python3
"""One video with the exclusive character endings, straight from the ROM.

Each ending is recorded whole, picture and sound, from its first frame to its
last, behind a short title card.  Chun-Li and Li-Fen share one ending.

    python3 tools/capture_endings_video.py --lang pt

Jason's last still shows Lucia topless: in the video (not in the ROM) a black
band covers the picture below her shoulders and the subtitles stay on it.
"""
import argparse
import subprocess
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from calibration.headless import Core
from capture_bout_video import av_info
from capture_cj_ending_video import (CHARS, FRAME_H, FRAME_W, LANGS, Q_LANG,
                                     ROOT, frame_image)
from capture_pair_headless import wait
from test_boss_intro_headless import CORE
from test_cj_ending_headless import CJ_SCENE, GS, boss, single_char

ENDINGS = [('chunli', 'CHUN-LI & LI-FEN'), ('cj', 'CJ'), ('jason', 'JASON & LUCIA'),
           ('drdoom', 'DR. DOOM')]
SCALE = 4
SIZE = (FRAME_W * SCALE, FRAME_H * SCALE)
CARD_SECONDS = 2
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
BAND_SCENE, BAND_TOP = 4, 138            # Jason's scene 5, first covered line


def card(title):
    im = Image.new('RGB', (FRAME_W, FRAME_H))
    ImageDraw.Draw(im).text((FRAME_W // 2, FRAME_H // 2), title, 'white',
                            ImageFont.truetype(FONT, 18), 'mm')
    return im


def band(img):
    """Black below BAND_TOP, except the subtitles (the only neutral whites)."""
    px = np.asarray(img).copy()
    low = px[BAND_TOP:].astype(int)
    top, bottom = low.max(axis=2), low.min(axis=2)
    text = (top - bottom <= 12) & (top >= max(60, 0.85 * top.max()))
    low[~text] = 0
    px[BAND_TOP:] = low
    return Image.fromarray(px)


def segment(job):
    char, title, rom, lang, tmp = job
    core = Core(CORE, rom)
    try:
        timing = av_info(core).timing
        fps, rate = timing.fps, round(timing.sample_rate)
        single_char(core, *CHARS[char])
        boss(core)
        wait(core, lambda: core.ram[GS] == 8, 'ending1', 4000)
        core.ram[Q_LANG] = LANGS[lang]
        core.ram[0xF078] = 4             # skip to the end of ending1
        core.put(0xF079, 6)
        wait(core, lambda: core.ram[GS] == 18, f'{char} ending', 200)
        core.capture_video = core.capture_audio = True
        core.audio_pcm = []
        cards = round(CARD_SECONDS * fps)
        frames, banded = 0, 0
        cmd = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt',
               'rgb24', '-s', f'{FRAME_W}x{FRAME_H}', '-framerate', f'{fps:.9f}',
               '-i', '-', '-vf', f'scale={SIZE[0]}:{SIZE[1]}:flags=neighbor',
               '-c:v', 'libx264', '-preset', 'medium', '-pix_fmt', 'yuv420p',
               '-crf', '17', '-video_track_timescale', '90000', str(tmp / f'{char}.mp4')]
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as ff:
            for _ in range(cards):
                ff.stdin.write(card(title).tobytes())
            hide = False
            while core.ram[GS] == 18:
                hide = hide or (char == 'jason' and core.ram[CJ_SCENE] >= BAND_SCENE)
                core.step()
                hide = hide or (char == 'jason' and core.ram[CJ_SCENE] >= BAND_SCENE)
                img = frame_image(core).crop((0, 0, FRAME_W, FRAME_H))
                if hide:
                    img, banded = band(img), banded + 1
                ff.stdin.write(img.tobytes())
                frames += 1
                if frames > 20000:
                    raise RuntimeError(f'{char}: the ending did not finish')
            ff.stdin.close()
            if ff.wait():
                raise RuntimeError('ffmpeg failed')
        if char == 'jason' and not banded:
            raise RuntimeError('jason: scene 5 went by without the band')
        pcm = b''.join(core.audio_pcm)
        drift = len(pcm) / 4 / rate - frames / fps
        if abs(drift) > 0.1:
            raise RuntimeError(f'{char}: audio/video drift {drift:.3f} s')
    finally:
        core.close()
    # The sound track is cut to the exact picture length, so the segments
    # join without accumulating drift.
    total = round((cards + frames) / fps * rate) * 4
    pcm = (bytes(round(cards / fps * rate) * 4) + pcm).ljust(total, b'\0')[:total]
    with wave.open(str(tmp / f'{char}.wav'), 'wb') as wav:
        wav.setparams((2, 2, rate, 0, 'NONE', ''))
        wav.writeframes(pcm)
    peak = int(np.abs(np.frombuffer(pcm, '<i2').astype(int)).max())
    return f'{char}: {frames / fps:.1f} s, drift {drift:+.3f} s, peak {peak}, band {banded}'


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--rom', type=Path, default=ROOT / 'kof98-snes.sfc')
    ap.add_argument('--lang', choices=sorted(LANGS), default='en')
    ap.add_argument('--out', type=Path)
    args = ap.parse_args()
    out = args.out or ROOT / f'work/videos/finais_{args.lang}.mp4'
    tmp = out.parent / f'.{out.stem}'
    tmp.mkdir(parents=True, exist_ok=True)
    jobs = [(c, t, args.rom.resolve(), args.lang, tmp) for c, t in ENDINGS]
    with ProcessPoolExecutor(len(jobs)) as pool:
        for line in pool.map(segment, jobs):
            print(line, flush=True)
    # Picture and sound are joined apart: mp4 keeps exact frame times (mkv
    # rounds them to 1 ms, which judders at 60.1 fps) but holds no raw PCM.
    for ext in ('mp4', 'wav'):
        (tmp / f'{ext}.txt').write_text(''.join(f"file '{c}.{ext}'\n" for c, _ in ENDINGS))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-i',
                    tmp / 'mp4.txt', '-f', 'concat', '-i', tmp / 'wav.txt',
                    '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-c:a', 'aac',
                    '-ar', '48000', '-b:a', '192k', '-movflags', '+faststart', out],
                   check=True)
    print('wrote', out)


if __name__ == '__main__':
    main()
