#!/usr/bin/env python3
"""Build the two CJ-ending songs as looping MSU-1 tracks.

The ending selects track 2 (cemetery) and track 3 (hero outfit).  Both are
made from the 32.04 kHz *_loop.wav extractions (intro + exactly one loop):
the file is resampled to MSU-1's fixed 44.1 kHz and prefixed with the MSU-1
audio header, which carries the loop point in 44.1 kHz frames:

    "MSU1" + uint32_le(loop_start_frame) + signed16 stereo PCM

With MSU-1 repeat enabled ($2007 bit 1) the MSU-1 jumps back to that
frame at end of file, so the intro plays once and the song loops seamlessly --
the same behaviour as the SF2 sound driver.

    python3 tools/build_cj_msu.py [output_dir] [--base kof98-snes]

The output basename must match the ROM: MSU-1 emulators look for
<rom-basename>-<track>.pcm next to the .sfc/.msu pair.
"""
import argparse
import json
import os
import struct
import subprocess
import tempfile
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "cj_ending")
META = os.path.join(SRC, "sf2_chunli_ending_music.json")
TRACKS = {2: "cemiterio", 3: "roupa"}
RATE = 44100


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out", nargs="?", default=ROOT,
                    help="directory for the .pcm tracks (default: repo root)")
    ap.add_argument("--base", default="kof98-snes",
                    help="ROM basename, e.g. kof98-snes-mid")
    args = ap.parse_args()
    out = args.out
    meta = json.load(open(META))["tracks"]
    for track, name in TRACKS.items():
        info = meta[name]
        loop_s = info["loop_start_s"]
        src = os.path.join(SRC, info["loop_file"])
        with tempfile.TemporaryDirectory() as tmp:
            dst = os.path.join(tmp, "resampled.wav")
            subprocess.run(
                ["ffmpeg", "-y", "-loglevel", "error", "-i", src,
                 "-af", "aresample=44100:resampler=soxr", "-c:a", "pcm_s16le",
                 dst], check=True)
            with wave.open(dst, "rb") as w:
                if (w.getnchannels(), w.getsampwidth(), w.getframerate()) != \
                        (2, 2, RATE):
                    raise SystemExit(f"{src}: resample failed")
                pcm = w.readframes(w.getnframes())
        loop_frame = int(round(loop_s * RATE))
        path = os.path.join(out, f"{args.base}-{track}.pcm")
        # Install through a temp file + rename like the .msu: an emulator may
        # keep the old track open while the build runs.
        tmp = path + ".tmp"
        with open(tmp, "wb") as f:
            f.write(b"MSU1")
            f.write(struct.pack("<I", loop_frame))
            f.write(pcm)
        os.replace(tmp, path)
        print(f"track {track}: {name} -> {path} "
              f"({len(pcm)} bytes, loop at {loop_s:.3f}s = {loop_frame})")


if __name__ == "__main__":
    main()
