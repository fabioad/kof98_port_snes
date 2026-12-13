#!/usr/bin/env python3
"""Build the Castlevania: Dracula X instrument bank for mid2it_ffg.

The FFG/KOF projects convert MIDIs with the Capcom (Final Fight Guy) BRR
bank.  This soundtrack instead uses the timbres of Dracula X itself, which
tools/extract_samples.py decoded from the game's 20 SPC dumps:

  * melodic instruments are one cycle of a real instrument loop from the
    game's per-song sample bank (slots 22-63): 46-72 sample periods, i.e.
    23-36 harmonics, chosen with tools/analyse_cycles.py for periodicity and
    brightness.  The 16-sample pulse/triangle/saw waves the driver keeps in
    the shared bank were the first choice but only carry 8 harmonics and
    sound thin next to the Capcom bank, so they are not used;
  * percussion uses the game's own kick, snare, tom, closed/open hat, ride
    and crash samples as one-shots.

Every melodic instrument is exactly one cycle long and is resampled to a
multiple of 16 samples, so mid2it_ffg's `c5 = 261.626 * period` sets the
S-DSP rate to the cycle's own pitch: the tracker loop is always in tune
whatever the cycle length.  The cycle is the average of two periods (to
clean the BRR decoder noise), DC-corrected and peak-normalised to 26000, the
level the Capcom bank peaks at.

Output layout matches what mid2it_ffg reads:

  dx_bank/base/sNN.wav     16-bit mono, one cycle (melodic) or one-shot
  dx_bank/samples.json     {"base": {"samples": {id: meta}}}

The ids are the ones mid2it_ffg's MELODIC/KIT tables index, so the shared
converter needs no change.
"""
from __future__ import annotations

import argparse
import json
import os
import struct
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parents[1]
SRC = HERE / "samples"
OUT = HERE / "dx_bank"
RATE = 32000

# converter id -> (kind, source sample id, cycle period, role)
#
# The melodic timbres are the rich multi-harmonic loops from the game's
# per-song sample bank (slots 22-63): 46-72 sample cycles, i.e. 23-36
# harmonics, which is what gives the Dracula X instruments their bite.
# The 16-sample driver waves are deliberately not used: with 8 harmonics
# they sound thin next to the Capcom bank.  Periods come from the
# autocorrelation pass in tools/analyse_cycles.py (corr 0.88-0.99).
PALETTE = {
    # mid2it_ffg MELODIC ids
    0:  ("cycle", 102, 72, "guitar  bright 72-sample wave"),
    1:  ("cycle", 155, 46, "epiano  mellow 46-sample wave"),
    2:  ("cycle", 147, 46, "brass   46-sample wave"),
    3:  ("cycle", 153, 46, "bass    dark 46-sample wave"),
    9:  ("cycle", 142, 46, "organ   46-sample wave"),
    10: ("cycle", 8,   32, "fx      noise loop"),
    11: ("cycle", 101, 72, "strings 72-sample wave"),
    12: ("cycle", 130, 46, "piano   bright 46-sample wave"),
    13: ("cycle", 126, 56, "chrom   56-sample wave"),
    # mid2it_ffg KIT ids
    6:  ("oneshot", 330, 0, "snare"),
    7:  ("oneshot", 208, 0, "kick"),
    8:  ("oneshot", 42,  0, "tom"),
    15: ("oneshot", 347, 0, "hat / open hat"),
    17: ("oneshot", 221, 0, "ride"),
    19: ("oneshot", 338, 0, "crash"),
}

# Brightness shelf for the melodic cycles.  Measured against music/esaka.mp3
# (the reference the port asked for): its energy sits in the midrange, while
# the raw Dracula X cycles carry far too much 4-16 kHz (centroid ~2.7 kHz vs
# ~0.5 kHz).  A two-pole shelf at SHELF_HZ rolls the top off without touching
# the drums or the noise loop.
SHELF_HZ = float(os.environ.get("DX_SHELF_HZ", 2200))
SHELF_POLES = float(os.environ.get("DX_SHELF_POLES", 2))  # 0 = off

MAX_C5 = 127000
TARGET_PEAK = 26000       # the Capcom bank peaks at 28602; keep a little headroom
ONE_SHOT_CAP = 8192       # 256 ms: keeps the crash small in ARAM
# The crash is the largest sample and the port packs it into 14 of its 17
# modules; 192 ms still reads as a crash and frees ~16 KB of the game
# soundbank, which must end below RalfData in bank 56.
# The port's soundbank has a hard ROM budget (it must end below RalfData in
# bank 56), so the three long drums are 128 ms in the port build: the crash
# alone is packed into 14 of the 17 modules.  They still read as drums.
ONE_SHOT_CAP_BY_SOURCE = {338: 4096, 221: 4096, 42: 4096}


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


def shelf(pcm: list[float]) -> list[float]:
    """Attenuate the harmonics above SHELF_HZ (f = k * 261.6 Hz at note 60)."""
    n = len(pcm)
    if n < 8:
        return pcm
    spec = np.fft.rfft(pcm)
    k = np.arange(len(spec))
    f = k * 261.626
    gain = 1.0 / (1.0 + (f / SHELF_HZ) ** 2) ** (SHELF_POLES / 2)
    return np.fft.irfft(spec * gain, n).tolist()


def normalise(pcm: list[float], peak: float) -> list[int]:
    """Scale the cycle so its largest excursion is `peak`."""
    top = max(abs(x) for x in pcm)
    if top <= 0:
        return [0] * len(pcm)
    g = peak / top
    return [int(round(x * g)) for x in pcm]


def one_cycle(pcm: list[int], period: int, loop_start: int,
              peak: float, cycles: int = 2, sid: int = -1) -> list[int]:
    """Cut `cycles` periods from the middle of the loop and average them.

    Averaging two cycles cancels the noise the BRR decoder leaves on top of
    the waveform without touching the harmonics, so the instrument keeps the
    spectrum of the real sample but a cleaner loop join.
    """
    loop_end = min(len(pcm), loop_start + period * 64)
    region = loop_end - loop_start
    if region < period:
        raise SystemExit("cycle does not fit in the loop")
    take = max(1, min(cycles, region // period))
    first = loop_start + (region - take * period) // 2
    acc = [0.0] * period
    for k in range(take):
        base = first + k * period
        for i in range(period):
            acc[i] += pcm[base + i]
    seg = [v / take for v in acc]
    n = max(16, min(480, int(round(period / 16)) * 16))
    cyc = dc_free(resample(seg, n))
    if SHELF_POLES and sid != 8:      # keep the noise FX loop bright
        cyc = shelf(cyc)
    return normalise(cyc, peak)


def one_shot(pcm: list[int], cap: int = ONE_SHOT_CAP,
             fade: int = 192) -> list[int]:
    pcm = list(pcm[:cap])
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
            pcm = one_cycle(src, period, loop_start, TARGET_PEAK, sid=sid)
            c5 = int(round(261.626 * len(pcm)))
            if c5 > MAX_C5:                   # keep the S-DSP in range
                raise SystemExit(f"id {cid}: c5 {c5} above the DSP limit")
            meta = {"start": 0, "loop": 0, "loops": True, "loop_sample": 0,
                    "length": len(pcm),
                    "peak": max(abs(x) for x in pcm), "zcr": 0.0}
        else:
            pcm = one_shot(src, ONE_SHOT_CAP_BY_SOURCE.get(sid, ONE_SHOT_CAP))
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
