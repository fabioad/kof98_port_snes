#!/usr/bin/env python3
"""Video with sound: the K.O. of the last regular fight after a lost round,
the arcade's scene with ending1's song, and the start of Rugal's first round.

Both sides are played by the CPU; the rival starts low on life and P1 is kept
alive, so the match ends with a real hit.

    python3 tools/capture_rugal_intro_video.py --out work/videos/rugal_intro.mp4
"""
import argparse
import subprocess
import wave
from pathlib import Path

import numpy as np

from calibration.headless import Core
from capture_bout_video import av_info
from capture_cj_ending_video import FRAME_H, FRAME_W, ROOT, frame_image
from test_boss_intro_headless import (C_IDX, CORE, CPU1, F_STATE2, GS, HP1, HP2,
                                      SEL2, S_INTRO, WINS1, start_single)
from test_mrkarate_headless import LOST

SCALE = 4
MV_DEST = 0x8640


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--rom', type=Path, default=ROOT / 'kof98-snes.sfc')
    ap.add_argument('--out', type=Path, default=ROOT / 'work/videos/rugal_intro.mp4')
    ap.add_argument('--life', type=int, default=8, help="the rival's life")
    ap.add_argument('--tail', type=int, default=480,
                    help="frames to keep once Rugal's own pose is over")
    args = ap.parse_args()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    picture, sound = args.out.with_suffix('.v.mp4'), args.out.with_suffix('.wav')
    core = Core(CORE, args.rom.resolve())
    try:
        timing = av_info(core).timing
        fps, rate = timing.fps, round(timing.sample_rate)
        start_single(core)
        core.ram[LOST], core.ram[C_IDX], core.ram[WINS1] = 1, 5, 1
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
        scene = posed = False
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as ff:
            while tail <= args.tail:
                state = core.ram[GS]
                if state == 1 and not scene:
                    core.put(HP1, hp)
                elif state == 2:
                    core.ram[CPU1] = 0
                core.step()
                ff.stdin.write(frame_image(core).crop((0, 0, FRAME_W, FRAME_H)).tobytes())
                frames += 1
                now = core.ram[GS], core.ram[F_STATE2]
                scene |= now[0] == 14 and core.word(MV_DEST) == 3
                if not seen or seen[-1][1] != now:
                    seen.append((round(frames / fps, 1), now))
                posed |= scene and now == (4, S_INTRO)
                if posed and now[1] != S_INTRO:
                    core.ram[CPU1] = 1    # the round is on: both sides fight
                    tail += 1
                assert frames < 12000, seen
            ff.stdin.close()
            assert not ff.wait(), 'ffmpeg failed'
        assert core.ram[SEL2] == 3 and core.ram[C_IDX] == 6, "this is not Rugal's fight"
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
