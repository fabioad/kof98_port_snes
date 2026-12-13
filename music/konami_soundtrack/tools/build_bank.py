#!/usr/bin/env python3
"""Build the Castlevania: Dracula X instrument bank for mid2it_ffg.

The FFG/KOF projects convert MIDIs with the Capcom (Final Fight Guy) BRR
bank.  This soundtrack instead uses the timbres of Dracula X itself, which
tools/extract_samples.py decoded from the game's 20 SPC dumps:

  * melodic instruments are built from the waveforms the Konami driver
    keeps in its shared sample bank -- the pulse 50 / 31 / 12.5 % waves,
    triangle, soft triangle and saw (slots 2-7), plus the bright 56-sample
    wave (s00), the 24-sample composite wave (s10) and the noise loop
    (s08);
  * percussion uses the game's own kick, snare, tom, closed/open hat, ride
    and crash samples as one-shots.

Every melodic instrument is exactly one cycle long and is resampled to a
multiple of 16 samples, so mid2it_ffg's `c5 = 261.626 * period` sets the
S-DSP rate to the cycle's own pitch: the tracker loop is always in tune
whatever the cycle length.  The cycle is DC-corrected and RMS-normalised so
the six families sit at the same loudness as the Capcom bank they replace.

Output layout matches what mid2it_ffg reads:

  dx_bank/base/sNN.wav     16-bit mono, one cycle (melodic) or one-shot
  dx_bank/samples.json     {"base": {"samples": {id: meta}}}

The ids are the ones mid2it_ffg's MELODIC/KIT tables index, so the shared
converter needs no change.
"""
from __future__ import annotations

import argparse
import json
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "music/konami_soundtrack/samples"
OUT = ROOT / "music/konami_soundtrack/dx_bank"
RATE = 32000

# converter id -> (kind, source sample id, cycle period, role)
#
# period is the waveform's true period in samples, measured from the SPC
# bank: 16 for the driver's single-cycle waves, 24 for s10, 56 for s00 (the
# loop there holds two cycles), 32 for the noise loop (s08).
PALETTE = {
    # mid2it_ffg MELODIC ids
    0:  ("cycle", 0,  56, "guitar  bright wave s00"),
    1:  ("cycle", 6,  16, "epiano  soft triangle"),
    2:  ("cycle", 3,  16, "brass   pulse 31%"),
    3:  ("cycle", 5,  16, "bass    triangle"),
    9:  ("cycle", 2,  16, "organ   pulse 50%"),
    10: ("cycle", 8,  32, "fx      noise loop"),
    11: ("cycle", 7,  16, "strings saw"),
    12: ("cycle", 10, 24, "piano   composite s10"),
    13: ("cycle", 4,  16, "chrom   pulse 12.5%"),
    # mid2it_ffg KIT ids
    6:  ("oneshot", 330, 0, "snare"),
    7:  ("oneshot", 208, 0, "kick"),
    8:  ("oneshot", 42,  0, "tom"),
    15: ("oneshot", 347, 0, "hat / open hat"),
    17: ("oneshot", 221, 0, "ride"),
    19: ("oneshot", 338, 0, "crash"),
}

MAX_C5 = 127000
TARGET_RMS = 9000
MAX_PEAK = 30000
ONE_SHOT_CAP = 8192       # 256 ms: keeps the crash small in ARAM


def read_wav(path: Path) -> list[int]:
    w = wave.open(str(path))
    n = w.getnframes()
    return list(struct.unpack("<%dh" % n, w.readframes(n)))


def write_wav(path: Path, pcm: list[int]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", max(-32768, min(32767, s)))
                               for s in pcm))


def resample(pcm: list[int], n: int) -> list[int]:
    """Linear resample to exactly n samples (one cycle stays one cycle)."""
    if len(pcm) == n:
        return list(pcm)
    out = []
    step = len(pcm) / n
    for i in range(n):
        p = i * step
        a = int(p)
        b = min(a + 1, len(pcm) - 1)
        t = p - a
        out.append(pcm[a] * (1 - t) + pcm[b] * t)
    return out


def dc_free(pcm: list[float]) -> list[float]:
    m = sum(pcm) / len(pcm)
    return [x - m for x in pcm]


def normalise(pcm: list[float], rms: float, peak: float) -> list[int]:
    """Scale to a target RMS, backing off if that would clip."""
    cur = (sum(x * x for x in pcm) / len(pcm)) ** 0.5
    if cur <= 0:
        return [0] * len(pcm)
    g = rms / cur
    top = max(abs(x) for x in pcm) * g
    if top > peak:
        g *= peak / top
    return [int(round(x * g)) for x in pcm]


def one_cycle(pcm: list[int], period: int, loop_start: int,
              rms: float, peak: float) -> list[int]:
    seg = pcm[loop_start:loop_start + period]
    if len(seg) < period:                     # wrap for odd loop lengths
        seg = (seg + pcm[loop_start:])[:period]
    n = max(16, min(480, int(round(period / 16)) * 16))
    out = normalise(dc_free(resample(seg, n)), rms, peak)
    return out


def one_shot(pcm: list[int], fade: int = 192) -> list[int]:
    pcm = list(pcm[:ONE_SHOT_CAP])
    fade = min(fade, len(pcm))
    for i in range(fade):
        pcm[-fade + i] = pcm[-fade + i] * (fade - i) // fade
    return pcm


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(OUT))
    args = ap.parse_args()
    out = Path(args.out)

    cat = json.load(open(SRC / "catalog.json"))
    by_id = {e["id"]: e for e in cat["samples"]}
    bank = {"samples": {}}

    for cid, (kind, sid, period, role) in sorted(PALETTE.items()):
        e = by_id[sid]
        src = read_wav(SRC / "wav" / f"s{sid:02d}.wav")
        if kind == "cycle":
            loop_start = e["loopSample"] or 0
            pcm = one_cycle(src, period, loop_start, TARGET_RMS, MAX_PEAK)
            c5 = int(round(261.626 * len(pcm)))
            if c5 > MAX_C5:                   # keep the S-DSP in range
                raise SystemExit(f"id {cid}: c5 {c5} above the DSP limit")
            meta = {"start": 0, "loop": 0, "loops": True, "loop_sample": 0,
                    "length": len(pcm),
                    "peak": max(abs(x) for x in pcm), "zcr": 0.0}
        else:
            pcm = one_shot(src)
            c5 = RATE
            meta = {"start": 0, "loop": 0, "loops": False, "loop_sample": None,
                    "length": len(pcm),
                    "peak": max(abs(x) for x in pcm), "zcr": 0.0}
        write_wav(out / "base" / f"s{cid:02d}.wav", pcm)
        bank["samples"][str(cid)] = meta
        print(f"id {cid:2d} {kind:7s} s{sid:03d} -> {len(pcm):5d} samples "
              f"({len(pcm) / RATE * 1000:6.1f} ms) c5 {c5:6d}  {role}")

    (out / "samples.json").write_text(json.dumps({"base": bank}, indent=1) + "\n")
    print("->", out)


if __name__ == "__main__":
    main()
