#!/usr/bin/env python3
"""Write the two CJ-ending songs as MSU-1 PCM tracks.

The ending streams MSU-1 track 2 for the cemetery scene and track 3 for the
hero-outfit scene (see src/engine/cjending.asm).  MSU-1 PCM is headerless
signed 16-bit little-endian stereo at 44.1 kHz; both source WAVs are already
in that format, so this only strips the RIFF header.

    python3 tools/build_cj_msu.py [output_dir]
"""
import os
import sys
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "cj_ending")
TRACKS = {2: "sf2_chunli_ending_cemiterio_full.wav",
          3: "sf2_chunli_ending_roupa_full.wav"}


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else ROOT
    for track, name in TRACKS.items():
        with wave.open(os.path.join(SRC, name), "rb") as w:
            if (w.getnchannels(), w.getsampwidth(), w.getframerate()) != \
                    (2, 2, 44100):
                raise SystemExit(
                    f"{name}: need 44100 Hz stereo 16-bit, got "
                    f"{w.getframerate()} Hz {w.getnchannels()}ch "
                    f"{w.getsampwidth() * 8}bit")
            data = w.readframes(w.getnframes())
        path = os.path.join(out, f"kof98-snes-{track}.pcm")
        with open(path, "wb") as f:
            f.write(data)
        print(f"track {track}: {name} -> {path} ({len(data)} bytes)")


if __name__ == "__main__":
    main()
