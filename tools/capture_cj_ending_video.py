#!/usr/bin/env python3
"""Record a character's campaign ending: boss KO, ship explosion and the
exclusive ending (CJ: cemetery + hero outfit; Jason/Lucia: the GTA stills).

Boots SINGLE PLAY with CJ, jumps to the final Rugal fight, records the last
seconds of the fight, the KO/fade, ending1's ship explosion and the whole CJ
ending (cemetery + hero outfit + PRODUCED BY SNK card) with MSU audio.

    python3 tools/capture_cj_ending_video.py
    python3 tools/capture_cj_ending_video.py --no-audio --out /tmp/x.mp4
    python3 tools/capture_cj_ending_video.py --char jason
    python3 tools/capture_cj_ending_video.py --char jason --lang pt
"""
import argparse
import ctypes as C
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np
from PIL import Image

from calibration.headless import Core
from capture_bout_video import av_info
from test_boss_intro_headless import CORE
from test_cj_ending_headless import CJ_SCENE, GS, boss, single_char
from test_roster import parse_tables

ROOT = Path(__file__).resolve().parents[1]
FRAME_W, FRAME_H = 256, 224
# --char -> (roster entry, fighter descriptor)
ROSTER = {row['name']: i for i, row in parse_tables().items()}
CHARS = {name: (ROSTER[name], 'Char' + name.capitalize())
         for name in ('cj', 'jason', 'lucia', 'chunli', 'linfen', 'drdoom')}
# OPTIONS > LANGUAGE (Q_LANG, $F07F): the subtitles' language
LANGS = {'en': 0, 'pt': 1, 'es': 2, 'fr': 3, 'ja': 4}
Q_LANG = 0xF07F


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


def record(c, output_frame, fps, pre_fight):
    frames = 0

    def tick():
        nonlocal frames
        c.step()
        output_frame(frame_image(c).crop((0, 0, FRAME_W, FRAME_H)), frames)
        frames += 1

    for _ in range(round(fps * pre_fight)):
        tick()
    c.put(0x4050, 0)                       # final KO
    for _ in range(3000):
        tick()
        if c.ram[GS] == 8:
            break
    else:
        raise RuntimeError('Rugal ending did not start')
    c.ram[0xF078] = 3                      # shorten the Rugal portraits
    c.put(0xF079, 90)
    for _ in range(3000):
        tick()
        if c.ram[GS] == 18:
            break
    else:
        raise RuntimeError('character ending did not start')
    previous_scene = None
    for _ in range(20000):                 # JL: the whole 3:36 song
        if c.ram[GS] != 18:
            break
        scene = c.ram[CJ_SCENE]
        if scene != previous_scene:
            print(f'scene {scene + 1}: {(frames - 1) / fps:.3f}s', flush=True)
            previous_scene = scene
        tick()
    else:
        raise RuntimeError('character ending did not finish')
    for _ in range(120):
        tick()
    return frames


def capture_mp4(core, out, fps, sample_rate, args):
    with tempfile.TemporaryDirectory(prefix='.cj-capture-', dir=out.parent) as tmp:
        video = Path(tmp) / 'video.mp4'
        cmd = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo',
               '-pix_fmt', 'rgb24', '-s', f'{FRAME_W}x{FRAME_H}', '-framerate',
               f'{fps:.9f}', '-i', '-', '-vf', 'scale=768:672:flags=neighbor',
               '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '16',
               '-movflags', '+faststart', str(video)]
        chunks = []

        @C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)
        def audio_batch(data, count):
            if data and count:
                chunks.append(C.string_at(data, count * 4))
            return count

        # Neither the boot nor the first KO was recorded. Install the audio
        # callback now, so every audio batch belongs to a frame we write.
        if not args.no_audio:
            core.callbacks.append(audio_batch)
            core.lib.retro_set_audio_sample_batch(audio_batch)
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as ff:
            frames = record(core, lambda img, _: ff.stdin.write(img.tobytes()),
                            fps, args.pre_fight)
            ff.stdin.close()
            if ff.wait():
                raise RuntimeError('ffmpeg video encoding failed')
        if args.no_audio:
            video.replace(out)
            return frames

        # Snes9x outputs 32040 Hz, not the source MSU-1 rate. Never infer
        # this rate from capture duration: extra samples would change pitch.
        sample_frames = sum(len(chunk) for chunk in chunks) // 4
        audio_seconds = sample_frames / sample_rate
        video_seconds = frames / fps
        if not chunks or abs(audio_seconds - video_seconds) > 0.1:
            raise RuntimeError(f'audio/video out of sync: {audio_seconds:.3f}s '
                               f'vs {video_seconds:.3f}s')
        wav_path = Path(tmp) / 'audio.wav'
        with wave.open(str(wav_path), 'wb') as wav:
            wav.setnchannels(2)
            wav.setsampwidth(2)
            wav.setframerate(sample_rate)
            wav.writeframes(b''.join(chunks))
        muxed = Path(tmp) / 'muxed.mp4'
        subprocess.run(
            ['ffmpeg', '-y', '-loglevel', 'error', '-i', str(video), '-i',
             str(wav_path), '-map', '0:v:0', '-map', '1:a:0', '-c:v', 'copy',
             '-c:a', 'aac', '-ar', '48000', '-b:a', '192k', '-movflags',
             '+faststart', str(muxed)], check=True)
        muxed.replace(out)
        return frames


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--char', choices=sorted(CHARS), default='cj')
    ap.add_argument('--out', type=Path)
    ap.add_argument('--rom', type=Path, default=ROOT / 'kof98-snes.sfc')
    ap.add_argument('--no-audio', action='store_true')
    ap.add_argument('--pre-fight', type=float, default=3.0)
    ap.add_argument('--png-dir', type=Path)
    ap.add_argument('--lang', choices=sorted(LANGS), default='en',
                    help='subtitle language (OPTIONS > LANGUAGE)')
    args = ap.parse_args()
    suffix = '' if args.lang == 'en' else f'_{args.lang}'
    args.out = args.out or ROOT / f'work/videos/{args.char}_ending{suffix}.mp4'

    core = Core(CORE, args.rom.resolve())
    try:
        timing = av_info(core).timing
        single_char(core, *CHARS[args.char])
        boss(core, final_ko=False)
        core.ram[Q_LANG] = LANGS[args.lang]
        core.capture_video = True
        if args.png_dir:
            args.png_dir.mkdir(parents=True, exist_ok=True)
            frames = record(core, lambda img, i: img.save(args.png_dir / f'f{i:05d}.png'),
                            timing.fps, args.pre_fight)
            print('dumped', frames, 'frames to', args.png_dir)
        else:
            args.out.parent.mkdir(parents=True, exist_ok=True)
            frames = capture_mp4(core, args.out, timing.fps, round(timing.sample_rate), args)
            print('wrote', args.out, frames, 'frames')
    finally:
        core.close()


if __name__ == '__main__':
    main()
