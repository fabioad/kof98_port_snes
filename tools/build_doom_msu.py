#!/usr/bin/env python3
"""Build Dr. Doom's ending song as an MSU-1 audio track.

Track written next to the ROM (<rom-basename>-4.pcm):
  assets/dr_doom_ending/doom_reed_trilha_musica.mp3 (ending1's song).

The intro speech (doom_reed_vozes_doom_compacto.mp3) is NOT an MSU audio
track: tools/build_doom_intro_voice.py splits it into streamed voice chunks
that ship inside the game's .msu data file (voice_extra in build_fight.py).

The track is 44.1 kHz stereo signed-16 PCM prefixed with the MSU-1 audio
header ("MSU1" + uint32_le loop-start frame); no loop is enabled.

    python3 tools/build_doom_msu.py [output_dir] [--base kof98-snes]
"""
import argparse
import os
import struct
import subprocess
import tempfile
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "dr_doom_ending")
TRACKS = {
    4: "doom_reed_trilha_musica.mp3",
}
RATE = 44100


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out", nargs="?", default=ROOT,
                    help="directory for the .pcm tracks (default: repo root)")
    ap.add_argument("--base", default="kof98-snes",
                    help="ROM basename, e.g. kof98-snes-mid")
    args = ap.parse_args()
    for track, name in TRACKS.items():
        src = os.path.join(ASSETS, name)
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
        path = os.path.join(args.out, f"{args.base}-{track}.pcm")
        tmp = path + ".tmp"
        with open(tmp, "wb") as f:
            f.write(b"MSU1")
            f.write(struct.pack("<I", 0))      # loop frame (unused)
            f.write(pcm)
        os.replace(tmp, path)
        frames = len(pcm) // 4
        print(f"track {track}: {name} -> {path} "
              f"({len(pcm)} bytes, {frames / RATE:.2f}s)")


if __name__ == "__main__":
    main()
