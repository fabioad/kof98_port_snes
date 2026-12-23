#!/usr/bin/env python3
"""Headless check of kof98-guitarra-soundtest.sfc (snes9x libretro core).

For the 20 songs: both versions sound from the guitar's entry (X), they are
not the same audio, and L swaps them without going back to the start.  Then B
stops, and the list wraps.  Screenshot: build/guitarra_screen.png.
"""
import array
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core                         # noqa: E402
from capture_clark_throws_headless import save_frame          # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
B, Y, START, UP, DOWN, A, X, L = 0, 1, 3, 4, 5, 8, 9, 10
NSONGS = 20
SYMS = dict((n, int(a, 16)) for a, n in re.findall(
    r"^007e([0-9a-f]{4}) tccs_jukebox\.asm_(\w+)$",
    (HERE / "soundtest_guitarra/guitarra.sym").read_text(), re.M | re.I))
SOLO = [int(v) for v in re.search(
    r"soloPos\[NSONGS\] = \{([^}]*)\}",
    (HERE / "soundtest_guitarra/songs.h").read_text()).group(1).split(",")]


def tap(core, button, after):
    core.buttons[0] = {button}
    core.step(3)
    core.buttons[0] = set()
    core.step(after)


def record(core, frames):
    core.audio_pcm = []
    core.step(frames)
    pcm = array.array("h")
    for b in core.audio_pcm:
        pcm.frombytes(b)
    return pcm


def db(pcm):
    r = math.sqrt(sum(v * v for v in pcm) / max(1, len(pcm))) / 32768
    return 20 * math.log10(r) if r else -99.0


def main(rom):
    core = Core(CORE, rom)
    core.capture_audio = core.capture_video = True
    word = lambda n: core.word(SYMS[n])
    fails = []
    try:
        core.step(150)
        assert word("guitar") == 1 and word("playing") == 0, "boot state"
        for song in range(NSONGS):
            if song:
                tap(core, DOWN, 5)
            assert word("sel") == song, (song, word("sel"))
            tap(core, X, 150)
            gtr = record(core, 480)
            core.step(300)
            tap(core, L, 150)                     # -> ATUAL
            swapped, now = word("pos"), word("guitar")
            tap(core, X, 150)
            old = record(core, 480)
            peak = max(map(abs, gtr)) / 32768
            same = gtr[:20000] == old[:20000]
            print(f"song {song:2d}: guitarra {db(gtr):6.1f} dBFS (peak {peak:.2f})  "
                  f"atual {db(old):6.1f} dBFS  entry {SOLO[song]:2d} swap at {swapped:2d}", flush=True)
            if db(gtr) < -50 or db(old) < -50 or same or now != 0 or swapped < SOLO[song]:
                fails.append(song)
            if peak > .995:
                fails.append((song, "clipping"))
            tap(core, L, 150)                     # back to GUITARRA
            assert word("guitar") == 1
        core.step(5)
        save_frame(core.last_frame, ROOT / "build/guitarra_screen.png")
        tap(core, B, 30)
        assert db(record(core, 60)) < -70, "B did not stop"
        tap(core, DOWN, 5)
        assert word("sel") == 0, "no wrap"
        tap(core, A, 200)
        assert db(record(core, 200)) > -50, "A silent"
        assert not fails, fails
        print(f"PASS: {NSONGS} songs, both versions, swap, stop and wrap")
    finally:
        core.close()


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "kof98-guitarra-soundtest.sfc")
