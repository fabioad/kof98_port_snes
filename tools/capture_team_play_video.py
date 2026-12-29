#!/usr/bin/env python3
"""Video with sound: title, TEAM PLAY, picking Kyo, Benimaru and Daimon from
the ARCADE roster, ORDER SELECT and the whole first team fight, up to WINNER.

Menus are driven with the pad only.  In the fight the CPU plays P1; nobody's
life is touched.  A dry run per --seed (idle frames before the last choice)
finds one that the team wins, and the same inputs are then recorded.

    python3 tools/capture_team_play_video.py --out work/videos/team_play.mp4
"""
import argparse
import subprocess
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

from calibration.headless import Core
from capture_bout_video import av_info
from capture_cj_ending_video import FRAME_H, FRAME_W, ROOT, frame_image
from test_boss_intro_headless import CORE, CPU1, GS

A, START, UP, DOWN, RIGHT = 8, 3, 4, 5, 7
FIGHT, RESULT, SELECT, MENU, OPENING, ORDER, TITLE = 1, 2, 5, 6, 14, 15, 0
STAGE, ORDER_ACTIVE, ORDER_COUNT = 0x10C1, 0xF180, 0xF184
HP1, HP2, CHAR1, CHAR2, S_MODE, CURSOR = 0x4010, 0x4050, 0x1085, 0x1086, 0xF070, 0xF052
SCALE = 4


class Run:
    def __init__(self, rom, seed, sink=None):
        self.c, self.seed, self.sink = Core(CORE, rom, None), seed, sink
        self.frames, self.log, self.on = 0, [], False

    def step(self, n=1):
        for _ in range(n):
            self.c.step()
            if self.on:
                self.frames += 1
                if self.sink:
                    self.sink(self.c)

    def press(self, button, hold=5, after=22):
        self.c.buttons[0] = {button}
        self.step(hold)
        self.c.buttons[0] = set()
        self.step(after)

    def wait(self, test, label, limit=9000):
        for _ in range(limit):
            if test():
                return
            self.step()
        raise AssertionError(f"{label}: gs={self.c.ram[GS]}")

    def play(self):
        ram, gs = self.c.ram, lambda: self.c.ram[GS]
        self.wait(lambda: gs() == OPENING, "opening")
        self.step(120)
        self.c.buttons[0] = {START}
        self.step(5)
        self.c.buttons[0] = set()
        self.wait(lambda: gs() == TITLE, "title")
        self.on = True
        if self.sink:
            self.c.capture_video = self.c.capture_audio = True
            self.c.audio_pcm = []
            self.step(0)
        self.step(240)
        self.press(START, after=50)
        self.press(UP, after=50)             # ARCADE: the classic roster
        self.press(START)
        self.wait(lambda: gs() == MENU, "menu")
        self.step(70)
        self.press(DOWN)
        self.press(DOWN, after=45)
        assert ram[S_MODE] == 2, "not on TEAM PLAY"
        self.press(START)
        self.wait(lambda: gs() == SELECT, "select")
        self.step(110)
        assert ram[CURSOR] == 3
        for cell in (3, 4, 5):
            if ram[CURSOR] != cell:
                self.press(RIGHT, after=30)
            assert ram[CURSOR] == cell, ram[CURSOR]
            self.press(A, after=40)
        self.wait(lambda: gs() == ORDER and ram[ORDER_ACTIVE] == 1, "order")
        self.team = list(ram[0x10CB:0x10D1])
        self.step(100)
        for i in range(3):
            if i:
                self.press(DOWN, after=25)
            if i == 2:
                self.step(self.seed * 7)
            if gs() == ORDER:
                self.press(A, after=25)
        self.wait(lambda: gs() != ORDER, "order confirmed")
        last = None
        while True:
            state = gs()
            ram[CPU1] = int(state == FIGHT)
            self.step()
            now = gs(), ram[CHAR1], ram[CHAR2]
            if now != last:
                self.log.append((self.frames, *now, self.c.word(HP1), self.c.word(HP2)))
                last = now
            if gs() == ORDER:                # WINNER shares this state
                won = self.c.word(HP2) == 0
                ram[CPU1] = 0
                self.wait(lambda: ram[STAGE] == 1 or gs() != ORDER, "WINNER", 1200)
                return won and ram[STAGE] == 1
            if self.frames > 60 * 60 * 9 or gs() in (MENU, SELECT, 13):
                return False


def dry(job):
    run = Run(*job)
    try:
        won = run.play()
        return job[1], won, run.frames, run.team, run.log
    except AssertionError as error:
        return job[1], False, run.frames, str(error), run.log
    finally:
        run.c.close()


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--out", type=Path, default=ROOT / "work/videos/team_play.mp4")
    ap.add_argument("--seeds", type=int, default=12)
    ap.add_argument("--seed", type=int, help="record this one right away")
    args = ap.parse_args()
    rom = args.rom.resolve()
    if args.seed is None:
        with ProcessPoolExecutor(6) as pool:
            tries = list(pool.map(dry, [(rom, s) for s in range(args.seeds)]))
        for seed, won, frames, team, log in tries:
            print(seed, won, round(frames / 60.1), team, log[-1:], flush=True)
        good = [(t[2], t[0]) for t in tries if t[1]]
        assert good, "the team lost every try"
        args.seed = min(good)[1]
    args.out.parent.mkdir(parents=True, exist_ok=True)
    picture, sound = args.out.with_suffix(".v.mp4"), args.out.with_suffix(".wav")
    run = Run(rom, args.seed)
    timing = av_info(run.c).timing
    fps, rate = timing.fps, round(timing.sample_rate)
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt",
           "rgb24", "-s", f"{FRAME_W}x{FRAME_H}", "-framerate", f"{fps:.9f}",
           "-i", "-", "-vf", f"scale=iw*{SCALE}:ih*{SCALE}:flags=neighbor",
           "-c:v", "libx264", "-preset", "medium", "-pix_fmt", "yuv420p",
           "-crf", "18", "-video_track_timescale", "90000", str(picture)]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as ff:
        run.sink = lambda c: ff.stdin.write(
            frame_image(c).crop((0, 0, FRAME_W, FRAME_H)).tobytes())
        won = run.play()
        ff.stdin.close()
        assert not ff.wait(), "ffmpeg failed"
    pcm = b"".join(run.c.audio_pcm)
    run.c.close()
    assert won, "the recorded run differs from the dry run"
    drift = len(pcm) / 4 / rate - run.frames / fps
    assert abs(drift) < 0.1, f"audio/video drift {drift:.3f} s"
    with wave.open(str(sound), "wb") as wav:
        wav.setparams((2, 2, rate, 0, "NONE", ""))
        wav.writeframes(pcm)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", picture, "-i", sound,
                    "-c:v", "copy", "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
                    "-movflags", "+faststart", args.out], check=True)
    picture.unlink(), sound.unlink()
    for frame, *rest in run.log:
        print(round(frame / fps, 1), rest)
    peak = int(np.abs(np.frombuffer(pcm, "<i2").astype(int)).max())
    print(f"wrote {args.out}: seed {args.seed}, {run.frames / fps:.1f} s, "
          f"drift {drift:+.3f} s, peak {peak}")


if __name__ == "__main__":
    main()
