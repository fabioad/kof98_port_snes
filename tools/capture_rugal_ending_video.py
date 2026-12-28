#!/usr/bin/env python3
"""Video with sound: the last seconds against Omega Rugal, ending1, ending2.

Both sides are played by the CPU; Omega starts low on life and P1 is kept
alive, so the match ends with a real hit.

    python3 tools/capture_rugal_ending_video.py --out work/videos/ending1.mp4
"""
import argparse
import subprocess
import wave
from pathlib import Path

import numpy as np

from calibration.headless import Core
from capture_bout_video import av_info
from capture_cj_ending_video import FRAME_H, FRAME_W, ROOT, frame_image
from capture_pair_headless import wait
from test_boss_intro_headless import (C_IDX, C_STAGE, CORE, CPU1, E_SCR, GS, HP1,
                                      HP2, SEL2, start_single)

SCALE = 4


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--rom', type=Path, default=ROOT / 'kof98-snes.sfc')
    ap.add_argument('--out', type=Path, default=ROOT / 'work/videos/rugal_ending.mp4')
    ap.add_argument('--life', type=int, default=20, help="Omega's life")
    args = ap.parse_args()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    picture, sound = args.out.with_suffix('.v.mp4'), args.out.with_suffix('.wav')
    core = Core(CORE, args.rom.resolve())
    try:
        timing = av_info(core).timing
        fps, rate = timing.fps, round(timing.sample_rate)
        start_single(core)
        core.ram[C_IDX], core.ram[C_STAGE], core.ram[SEL2] = 6, 5, 3
        core.step(2)
        core.put(HP2, 0)                 # Rugal falls, Omega comes in
        wait(core, lambda: core.ram[GS] == 4, 'Omega entrance', 2000)
        wait(core, lambda: core.ram[GS] == 1, 'fight', 2000)
        core.put(HP2, args.life)
        core.ram[CPU1] = 1
        core.capture_video = core.capture_audio = True
        core.audio_pcm = []
        cmd = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt',
               'rgb24', '-s', f'{FRAME_W}x{FRAME_H}', '-framerate', f'{fps:.9f}',
               '-i', '-', '-vf', f'scale=iw*{SCALE}:ih*{SCALE}:flags=neighbor',
               '-c:v', 'libx264', '-preset', 'medium', '-pix_fmt', 'yuv420p',
               '-crf', '17', '-video_track_timescale', '90000', str(picture)]
        frames, seen, tail, hp = 0, [], 0, core.word(HP1)
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as ff:
            while tail < 120:
                state = core.ram[GS]
                if state == 1:
                    core.put(HP1, hp)
                elif state == 2:
                    core.ram[CPU1] = 0
                core.step()
                ff.stdin.write(frame_image(core).crop((0, 0, FRAME_W, FRAME_H)).tobytes())
                frames += 1
                now = core.ram[GS], core.ram[E_SCR] if core.ram[GS] == 8 else None
                if not seen or seen[-1][1] != now:
                    seen.append((round(frames / fps, 1), now))
                tail += state == 0 and any(g == 8 for _, (g, _) in seen)
                assert frames < 20000, seen
            ff.stdin.close()
            assert not ff.wait(), 'ffmpeg failed'
        pcm = b''.join(core.audio_pcm)
    finally:
        core.close()
    drift = len(pcm) / 4 / rate - frames / fps
    assert abs(drift) < 0.1, f'audio/video drift {drift:.3f} s'
    with wave.open(str(sound), 'wb') as wav:
        wav.setparams((2, 2, rate, 0, 'NONE', ''))
        wav.writeframes(pcm)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', picture, '-i', sound,
                    '-c:v', 'copy', '-c:a', 'aac', '-ar', '48000', '-b:a', '192k',
                    '-movflags', '+faststart', args.out], check=True)
    picture.unlink(), sound.unlink()
    peak = int(np.abs(np.frombuffer(pcm, '<i2').astype(int)).max())
    print(*seen, sep='\n')
    print(f'wrote {args.out}: {frames / fps:.1f} s, drift {drift:+.3f} s, peak {peak}')


if __name__ == '__main__':
    main()
