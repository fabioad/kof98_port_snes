#!/usr/bin/env python3
"""Headless check of sountrack_konami.sfc.

Boots the ROM, walks the 12-track list, and checks that every track produces
audio, that B stops it, and that the list wraps from the last track to the
first.  Saves a screenshot to build/konami_soundtrack_screen.png.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core                         # noqa: E402
from capture_clark_throws_headless import save_frame          # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
B, START, UP, DOWN, A = 0, 3, 4, 5, 8
NSONGS = 12


def tap(core, button, hold=3, after=70):
    # spcLoad blocks the main loop while the module is uploaded, so pad
    # edges pressed inside it would be missed: hold and then wait it out.
    core.buttons[0] = {button}
    core.step(hold)
    core.buttons[0] = set()
    core.step(after)


def audible(core, frames):
    core.audio_nonzero_batches = 0
    core.audio_pcm = []
    core.step(frames)
    return core.audio_nonzero_batches


def levels(core):
    """RMS and peak (dBFS) of the audio captured since the last audible()."""
    import array
    import math
    pcm = array.array("h")
    for b in core.audio_pcm or []:
        pcm.frombytes(b)
    if not pcm:
        return None
    peak = max(abs(v) for v in pcm) / 32768.0
    rms = math.sqrt(sum(v * v for v in pcm) / len(pcm)) / 32768.0
    db = lambda x: 20 * math.log10(x) if x > 0 else -99.0
    return db(rms), db(peak), len(pcm) // 2


def main(rom):
    core = Core(CORE, rom)
    core.capture_audio = True
    core.capture_video = True
    try:
        core.step(120)                      # boots straight into track 0
        fails = []
        clipped = []
        for song in range(NSONGS):
            if song:
                tap(core, DOWN)
            tap(core, A, after=240)         # spcLoad + first ticks
            n = audible(core, 150)
            lv = levels(core)
            info = "rms %5.1f dBFS peak %5.1f dBFS" % lv[:2] if lv else "no audio"
            print(f"song {song:2d}: audible batches={n}  {info}", flush=True)
            if n < 40:
                fails.append((song, n))
            if lv and lv[1] > -0.2:
                clipped.append((song, lv[1]))
        tap(core, B, hold=8)
        core.step(10)
        silent = audible(core, 60)
        tap(core, DOWN)                     # wraps to 0
        tap(core, A, after=90)
        wrapped = audible(core, 60)
        core.step(5)
        save_frame(core.last_frame, ROOT / "build/konami_soundtrack_screen.png")
        assert not fails, f"silent tracks: {fails}"
        assert silent < 10, f"B did not stop the music ({silent} batches)"
        assert wrapped > 30, "list did not wrap to track 0"
        print(f"PASS konami soundtrack: {NSONGS} tracks audible, stop and wrap OK")
        if clipped:
            print(f"WARN near clipping: {clipped}")
    finally:
        core.close()


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "sountrack_konami.sfc")
