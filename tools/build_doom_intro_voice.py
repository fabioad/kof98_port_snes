#!/usr/bin/env python3
"""Split Dr. Doom's intro speech into voice samples the MSU voice queue can
stream one after another.

Source: assets/dr_doom_ending/doom_reed_vozes_doom_compacto.mp3 (16 s).
The SNESMOD streamed-voice region is 4.5 KiB (spcAllocateSoundRegion(18),
18*256 bytes), so the PCM is resampled to 4 kHz mono and cut into 8 equal
chunks (~2.0 s, 4500 BRR bytes each) with a short fade at the edges.  Each
chunk becomes a 16-bit mono WAV consumed by build_fight.emit_voices
(voice_extra) at 4 kHz.

Output: assets/audio/doom_intro/doom_intro_0.wav .. _7.wav
"""
import os
import struct
import subprocess
import sys
import tempfile
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "dr_doom_ending",
                   "doom_reed_vozes_doom_compacto.mp3")
OUT = os.path.join(ROOT, "assets", "audio", "doom_intro")
RATE = 4000
CHUNKS = 8
MAX_BRR_BYTES = 512 * 9          # 4.5 KiB SNESMOD stream region (18*256)


def decode_mp3():
    with tempfile.TemporaryDirectory() as tmp:
        raw = os.path.join(tmp, "speech.raw")
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", SRC,
             "-ac", "1", "-ar", str(RATE), "-f", "s16le", raw], check=True)
        with open(raw, "rb") as f:
            data = f.read()
    return list(struct.unpack(f"<{len(data) // 2}h", data))


def quiet_cut(pcm, ideal, window=RATE * 3 // 50):
    """Quietest 20 ms-window midpoint within +/- window of ideal."""
    lo = max(1, ideal - window)
    hi = min(len(pcm) - 1, ideal + window)
    step = RATE // 100             # 10 ms energy windows
    best = ideal
    best_e = None
    for pos in range(lo, hi - step, step // 2):
        energy = sum(abs(v) for v in pcm[pos:pos + step])
        if best_e is None or energy < best_e:
            best_e = energy
            best = pos + step // 2
    return best


def fade(chunk, n=RATE // 250):   # ~4 ms
    n = min(n, len(chunk) // 4)
    if n <= 0:
        return chunk
    out = list(chunk)
    for i in range(n):
        g = i / n
        out[i] = int(out[i] * g)
        out[-1 - i] = int(out[-1 - i] * g)
    return out


def main():
    pcm = decode_mp3()
    n = len(pcm)
    ideal = [n * i // CHUNKS for i in range(1, CHUNKS)]
    # Equal chunks (7 x ~2.3 s) stay well under the 6 KiB voice cache; the
    # short fade in fade() hides the chunk boundaries.
    cuts = [0] + ideal + [n]
    max_samples = (MAX_BRR_BYTES // 9) * 16
    for i in range(1, CHUNKS):
        if cuts[i] - cuts[i - 1] > max_samples:
            raise SystemExit(f"chunk {i} exceeds the voice cache")
    os.makedirs(OUT, exist_ok=True)
    total_brr = 0
    for i in range(CHUNKS):
        piece = fade(pcm[cuts[i]:cuts[i + 1]])
        blocks = (len(piece) + 15) // 16
        brr = blocks * 9
        if brr > MAX_BRR_BYTES:
            raise SystemExit(
                f"chunk {i}: {brr} BRR bytes > {MAX_BRR_BYTES} voice cache")
        total_brr += brr
        path = os.path.join(OUT, f"doom_intro_{i}.wav")
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(struct.pack(f"<{len(piece)}h", *piece))
        print(f"chunk {i}: {len(piece)} samples ({len(piece) / RATE:.2f}s), "
              f"{brr} BRR bytes -> {path}")
    print(f"total {len(pcm) / RATE:.2f}s, {total_brr} BRR bytes")


if __name__ == "__main__":
    main()
