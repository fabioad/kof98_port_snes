#!/usr/bin/env python3
"""Rank the Dracula X loop samples as one-cycle instrument candidates.

The bank needs waveforms with lots of harmonics: with a cycle of N samples
the S-DSP can reproduce N/2 harmonics, so the 16-sample waves the driver
keeps sound thin (8 harmonics) next to a real instrument.  This script finds
the long, periodic loops in the decoded SPC sample bank and reports the
period, how periodic it is, and how bright the extracted cycle is.

For each looping sample it takes the middle of the loop, computes the
normalised autocorrelation with an FFT, picks the smallest strong period and
refines it parabolically, then measures the cycle it would produce.

usage: analyse_cycles.py [--min-region 96] [--out build/dx_cycles.json]
"""
from __future__ import annotations

import argparse
import json
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
SMP = HERE / "samples"


def read(p: Path) -> np.ndarray:
    w = wave.open(str(p))
    return np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(float)


def best_period(seg: np.ndarray, lo: int = 24, hi: int = 1600):
    """Smallest strong autocorrelation lag (period), refined to sub-sample."""
    x = seg - seg.mean()
    n = len(x)
    if n < 2 * lo + 32:
        return None
    m = 1 << int(np.ceil(np.log2(2 * n)))
    X = np.fft.rfft(x, m)
    ac = np.fft.irfft(X * np.conj(X), m)[:n]
    if ac[0] <= 0:
        return None
    # unbiased: divide by the overlap length
    r = ac / ac[0] * n / np.maximum(1, n - np.arange(n))
    hi = min(hi, n // 2)
    cand = r[lo:hi]
    if len(cand) < 4:
        return None
    peaks = [(i + lo, cand[i]) for i in range(1, len(cand) - 1)
             if cand[i] >= cand[i - 1] and cand[i] >= cand[i + 1]]
    if not peaks:
        return None
    top = max(p[1] for p in peaks)
    strong = [p for p in peaks if p[1] >= 0.90 * top and p[1] > 0.45]
    if not strong:
        return None
    lag, val = min(strong, key=lambda p: p[0])
    if 0 < lag < len(r) - 1:
        a, b, c = r[lag - 1], r[lag], r[lag + 1]
        den = a - 2 * b + c
        if abs(den) > 1e-12:
            lag = lag + 0.5 * (a - c) / den
    return lag, val


def spectrum(cyc: np.ndarray):
    x = cyc - cyc.mean()
    if len(x) < 8 or (x * x).sum() <= 1e-9:
        return None
    X = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1024))
    f = np.fft.rfftfreq(1024, 1 / 32000)
    tot = X.sum() or 1
    return (float((f * X).sum() / tot),          # centroid, Hz at 32 kHz
            float(X[f > 2000].sum() / tot),      # share above 2 kHz
            int((X > 0.1 * X.max()).sum()))      # spectral peaks


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--min-region", type=int, default=96)
    ap.add_argument("--out", default=str(ROOT / "build/dx_cycles.json"))
    args = ap.parse_args()

    cat = json.load(open(SMP / "catalog.json"))
    rows = []
    for e in cat["samples"]:
        if not e["loops"] or e["loopSample"] is None:
            continue
        region = e["length"] - e["loopSample"]
        if region < args.min_region:
            continue
        pcm = read(SMP / "wav" / f"s{e['id']:02d}.wav")
        seg = pcm[e["loopSample"]:e["length"]]
        mid = seg[len(seg) // 4:
                  len(seg) // 4 + min(4096, max(96, len(seg) // 2))]
        bp = best_period(mid)
        if not bp:
            continue
        tau, corr = bp
        tau_i = max(16, int(round(tau)))
        start = e["loopSample"] + len(seg) // 2
        cyc = pcm[start:start + tau_i]
        if len(cyc) < tau_i:
            continue
        ft = spectrum(cyc)
        if not ft:
            continue
        cent, hf, peaks = ft
        rows.append(dict(id=e["id"], slot=e["slot"], tau=tau_i,
                         corr=round(corr, 3), cent=round(cent),
                         hf=round(hf, 3), peaks=peaks, region=region,
                         peak=e["peak"]))

    rows.sort(key=lambda r: -(r["corr"] * min(r["peaks"], 300)))
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(rows, indent=1) + "\n")
    print(f"{'id':>4s}{'slot':>5s}{'tau':>5s}{'corr':>6s}{'cent':>7s}"
          f"{'hf':>6s}{'pk':>5s}{'region':>8s}")
    for r in rows[:30]:
        print(f"{r['id']:4d}{r['slot']:5d}{r['tau']:5d}{r['corr']:6.2f}"
              f"{r['cent']:7d}{r['hf']:6.2f}{r['peaks']:5d}{r['region']:8d}")
    print(f"{len(rows)} candidates -> {args.out}")


if __name__ == "__main__":
    main()
