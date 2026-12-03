#!/usr/bin/env python3
"""Record CJ's campaign ending: boss KO, ship explosion and both CJ scenes.

Boots SINGLE PLAY with CJ, jumps to the final Rugal fight, records the last
seconds of the fight, the KO/fade, ending1's ship explosion and the whole CJ
ending (cemetery + hero outfit + PRODUCED BY SNK card) with MSU audio.

    python3 tools/capture_cj_ending_video.py
    python3 tools/capture_cj_ending_video.py --no-audio --out /tmp/x.mp4
"""
import argparse
import ctypes as C
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))

from capture_pair_headless import wait, save_frame  # noqa: E402
from test_cj_ending_headless import single_cj, boss, GS  # noqa: E402
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402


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
from calibration.headless import Core  # noqa: E402
from test_boss_intro_headless import CORE  # noqa: E402

FRAME_W, FRAME_H = 256, 224


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=str(ROOT / 'work/videos/cj_ending.mp4'))
    ap.add_argument('--rom', default=str(ROOT / 'kof98-snes.sfc'))
    ap.add_argument('--no-audio', action='store_true')
    ap.add_argument('--pre-fight', type=float, default=3.0)
    ap.add_argument('--png-dir')
    args = ap.parse_args()

    c = Core(CORE, Path(args.rom))
    c.capture_video = True
    chunks = []
    sample_rate = 44100
    fps = 60.098811862348406
    if not args.no_audio:
        def audio_batch(data, n):
            if data and n:
                chunks.append(C.string_at(data, n * 4))
            return n
        cb = C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)(audio_batch)
        c.callbacks.append(cb)
        c.lib.retro_set_audio_sample_batch(cb)
        c.capture_audio = True

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    wav_path = None
    ff = None
    if args.png_dir:
        Path(args.png_dir).mkdir(parents=True, exist_ok=True)
    else:
        ff = subprocess.Popen(
            ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo',
             '-pix_fmt', 'rgb24', '-s', f'{FRAME_W}x{FRAME_H}', '-r', '60',
             '-i', '-', '-vf', 'scale=768:672:flags=neighbor', '-c:v',
             'libx264', '-pix_fmt', 'yuv420p', '-crf', '16', str(out)],
            stdin=subprocess.PIPE)
    frames = 0

    def emit():
        nonlocal frames
        img = frame_image(c).crop((0, 0, FRAME_W, FRAME_H))
        if ff:
            ff.stdin.write(img.tobytes())
        else:
            img.save(Path(args.png_dir) / f'f{frames:05d}.png')
        frames += 1

    single_cj(c)
    from test_cj_ending_headless import boss as boss_setup
    boss_setup(c)                          # first KO + Omega entrance
    for _ in range(int(60 * args.pre_fight)):
        c.step(); emit()
    c.put(0x4050, 0)                       # final KO
    for _ in range(3000):
        c.step(); emit()
        if c.ram[GS] == 8:
            break
    assert c.ram[GS] == 8, c.ram[GS]
    c.ram[0xF078] = 3                      # shorten the Rugal portraits
    c.put(0xF079, 90)
    while c.ram[GS] == 8 and c.ram[0xF078] < 5:
        c.step(); emit()
    wait(c, lambda: c.ram[GS] == 18, 'CJ ending', 400)
    while c.ram[GS] == 18:
        c.step(); emit()
    for _ in range(120):
        c.step(); emit()

    if ff:
        ff.stdin.close()
        ff.wait()
        if not args.no_audio:
            with tempfile.NamedTemporaryFile(suffix='.wav', dir='/tmp/opencode',
                                             delete=False) as f:
                wav_path = Path(f.name)
            got = sum(len(x) // 4 for x in chunks)
            rate = round(got / (frames / fps)) if frames else sample_rate
            with wave.open(str(wav_path), 'wb') as w:
                w.setnchannels(2)
                w.setsampwidth(2)
                w.setframerate(rate)
                w.writeframes(b''.join(chunks))
            tmp = out.with_suffix('.audio.mp4')
            subprocess.run(
                ['ffmpeg', '-y', '-loglevel', 'error', '-i', str(out), '-i',
                 str(wav_path), '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k',
                 str(tmp)], check=True)
            tmp.replace(out)
            wav_path.unlink(missing_ok=True)
        print('wrote', out, frames, 'frames')
    else:
        print('dumped', frames, 'frames to', args.png_dir)
    c.close()


if __name__ == '__main__':
    main()
