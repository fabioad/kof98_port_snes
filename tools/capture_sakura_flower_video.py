#!/usr/bin/env python3
"""Record Sakura's standing-strong-kick -> Flower Kick combo.

For each opponent (Ryu, Kyo, Iori, Li-Fen, Ken) the script boots a SINGLE VS
bout with Sakura on P1 and an idle P2, then scripts the combo:

    standing strong kick (SNES A)       -> state 8
    ... 10 frames after contact ...     hit-cancel
    hold forward + light kick (SNES B)  -> state 64, Flower Kick

Three repetitions per opponent.  Only the fight windows are recorded, so the
select-screen reloads between segments never reach the output file.  Frames
are piped as raw RGB to ffmpeg (upscaled 4x, nearest neighbour); the MSU audio
stream recorded during the same ticks is muxed in at the end.

    python3 tools/capture_sakura_flower_video.py
    # -> work/videos/sakura_flower_combo.mp4
"""
import argparse
import ctypes as C
import shutil
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                       # noqa: E402
from capture_bout_video import CORE, av_info, frame_rgb      # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

FP1, FP2 = 0x4000, 0x4040
F_HP2 = FP2 + 0x10
RIGHT, A, B = 7, 8, 0
OPPONENTS = ("ryu", "kyo", "iori", "linfen", "ken")
OUT_W, OUT_H = 1024, 768          # 4:3, nearest-neighbour from 256x224


class Recorder:
    """Streams recorded frames to ffmpeg and keeps the matching audio."""

    def __init__(self, output, fps, sample_rate):
        self.fps = fps
        self.sample_rate = sample_rate
        self.chunks = []
        self.frames = 0
        self.recording = False
        self.proc = subprocess.Popen(
            ["ffmpeg", "-y", "-loglevel", "error",
             "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "256x224",
             "-r", f"{fps:.4f}", "-i", "pipe:0",
             "-vf", f"scale={OUT_W}:{OUT_H}:flags=neighbor,setsar=1",
             "-c:v", "libx264", "-preset", "medium", "-crf", "18",
             "-pix_fmt", "yuv420p", "-movflags", "+faststart",
             str(output)],
            stdin=subprocess.PIPE)

    def attach(self, core):
        @C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)
        def audio_batch(data, count):
            if self.recording and data and count:
                self.chunks.append(C.string_at(data, count * 4))
            return count
        self._audio_cb = audio_batch
        core.lib.retro_set_audio_sample_batch(audio_batch)
        core.capture_video = True

    def pump(self, core, n=1):
        for _ in range(n):
            core.step()
            if self.recording and core.last_frame is not None:
                raw, w, h = frame_rgb(core.last_frame)
                if (w, h) != (256, 224):
                    raise ValueError(f"unexpected frame size {w}x{h}")
                self.proc.stdin.write(raw)
                self.frames += 1

    def finish(self, output, audio=True):
        self.proc.stdin.close()
        if self.proc.wait() != 0:
            raise SystemExit("ffmpeg failed")
        if not audio or not self.chunks:
            return
        with tempfile.TemporaryDirectory(dir="/tmp/opencode") as tmp:
            wav = Path(tmp) / "a.wav"
            with wave.open(str(wav), "wb") as w:
                w.setnchannels(2)
                w.setsampwidth(2)
                w.setframerate(self.sample_rate)
                w.writeframes(b"".join(self.chunks))
            final = Path(tmp) / "final.mp4"
            subprocess.run(
                ["ffmpeg", "-y", "-loglevel", "error", "-i", str(output),
                 "-i", str(wav), "-c:v", "copy", "-c:a", "aac", "-b:a",
                 "192k", "-shortest", "-movflags", "+faststart",
                 str(final)], check=True)
            shutil.move(str(final), str(output))


def combo(rec, core):
    """One standing strong kick cancelled into the Flower Kick."""
    hp0 = core.word(F_HP2)
    core.buttons[0] = {A}                 # SNES A = strong kick
    rec.pump(core, 2)
    core.buttons[0] = set()
    for _ in range(50):                   # wait for the kick to connect
        if core.word(F_HP2) != hp0:
            break
        rec.pump(core, 1)
    rec.pump(core, 10)                    # hitstop + cancel window opens
    core.buttons[0] = {RIGHT}             # hold forward ...
    rec.pump(core, 1)
    core.buttons[0] = {RIGHT, B}          # ... + light kick = Flower Kick
    rec.pump(core, 2)
    core.buttons[0] = set()
    rec.pump(core, 44)                    # let the kick finish


def segment(rec, core, opp, gap, reps):
    enter_fight(core, rec._sel, "sakura", opp)
    core.put(FP1, 100 << 8)
    core.put(FP2, (100 + gap) << 8)
    rec.pump(core, 10)                    # positions settle, not recorded
    rec.recording = True
    rec.pump(core, 24)                    # show the two fighters
    for _ in range(reps):
        combo(rec, core)
        rec.pump(core, 8)
    rec.pump(core, 26)
    rec.recording = False


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--core", type=Path, default=CORE)
    ap.add_argument("--gap", type=int, default=50,
                    help="initial centre-to-centre distance in pixels")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--opponents", default=",".join(OPPONENTS))
    ap.add_argument("--no-audio", action="store_true")
    ap.add_argument("--output", type=Path,
                    default=ROOT / "work" / "videos" / "sakura_flower_combo.mp4")
    args = ap.parse_args()

    output = args.output
    output.parent.mkdir(parents=True, exist_ok=True)

    core = Core(args.core, args.rom)
    try:
        sel = boot_select(core)
        info = av_info(core)
        fps = info.timing.fps or 60.0988
        sample_rate = int(round(info.timing.sample_rate or 32040))
        rec = Recorder(output, fps, sample_rate)
        rec.attach(core)
        rec._sel = sel
        for opp in [o.strip() for o in args.opponents.split(",") if o.strip()]:
            before = rec.frames
            segment(rec, core, opp, args.gap, args.reps)
            print(f"  {opp}: {rec.frames - before} frames", flush=True)
    finally:
        core.close()
    rec.finish(output, audio=not args.no_audio)
    print(f"wrote {output} ({rec.frames} frames, "
          f"{rec.frames / fps:.1f} s, {OUT_W}x{OUT_H})")


if __name__ == "__main__":
    main()
