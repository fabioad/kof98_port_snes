#!/usr/bin/env python3
"""Render waveform + spectrogram contact sheets for the extracted samples.

Used to classify the Dracula X timbres by eye (pitched vs noise, pulse/saw/
choir/organ...) before building the instrument bank.

usage: plot_samples.py [--ids 0,1,2] [--out name] [--page-size 6]
"""
from __future__ import annotations

import argparse
import json
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
SMP = HERE / "samples"
OUT = ROOT / "build/kof98_dx_samples"

W, H = 440, 132
WAVE_H = 34
SPEC_H = 78


def read(p: Path) -> np.ndarray:
    w = wave.open(str(p))
    return np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64)


def spectrogram(pcm: np.ndarray, w: int, h: int, rate: float = 32000.0) -> Image.Image:
    n = len(pcm)
    win = min(512, max(64, n // 8))
    hop = max(1, (n - win) // w)
    cols = []
    for i in range(w):
        a = i * hop
        seg = pcm[a:a + win]
        if len(seg) < win:
            seg = np.pad(seg, (0, win - len(seg)))
        spec = np.abs(np.fft.rfft(seg * np.hanning(win), 512))
        cols.append(spec[:256])          # 0 .. 16 kHz
    a = np.array(cols).T
    a = 20 * np.log10(a + 1e-6)
    a -= a.max()
    a = np.clip((a + 60) / 60, 0, 1)
    img = (a[::-1] * 255).astype(np.uint8)
    img = np.array(Image.fromarray(img).resize((w, h), Image.BILINEAR))
    rgb = np.stack([np.clip(img * 1.35, 0, 255), img,
                    np.clip(255 - img * 1.25, 0, 255)], -1)
    return Image.fromarray(rgb.astype(np.uint8))


def cell(pcm: np.ndarray, label: str) -> Image.Image:
    img = Image.new("RGB", (W, H), (8, 8, 12))
    d = ImageDraw.Draw(img)
    d.text((4, 2), label, fill=(225, 225, 140))
    n = len(pcm)
    peak = max(1.0, np.abs(pcm).max())
    w = W - 8
    base = 10 + WAVE_H
    # min/max envelope per pixel column
    for x in range(w):
        a = int(x * n / w)
        b = max(a + 1, int((x + 1) * n / w))
        seg = pcm[a:b]
        lo = seg.min() / peak
        hi = seg.max() / peak
        d.line([(4 + x, base - hi * WAVE_H / 2),
                (4 + x, base - lo * WAVE_H / 2)], fill=(110, 220, 150))
    img.paste(spectrogram(pcm, w, SPEC_H), (4, H - SPEC_H - 2))
    return img


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ids", default=None, help="comma separated sample ids")
    ap.add_argument("--out", default="page")
    ap.add_argument("--page-size", type=int, default=6)
    ap.add_argument("--max", type=int, default=None, help="first N of the list")
    args = ap.parse_args()

    OUT.mkdir(parents=True, exist_ok=True)
    cat = json.load(open(SMP / "catalog.json"))
    samples = cat["samples"]
    if args.ids:
        want = [int(x) for x in args.ids.split(",")]
        samples = [samples[i] for i in want]
    if args.max:
        samples = samples[:args.max]

    per = args.page_size
    for page in range(0, len(samples), per):
        chunk = samples[page:page + per]
        rows = (len(chunk) + 1) // 2
        sheet = Image.new("RGB", (W * 2, H * rows), (0, 0, 0))
        for k, e in enumerate(chunk):
            pcm = read(SMP / "wav" / f"s{e['id']:02d}.wav")
            label = (f"s{e['id']:02d} slot{e['slot']:02d} {e['length'] / 32:.1f}ms "
                     f"loop={e['loopSample']} {'loop' if e['loops'] else 'one-shot'}")
            sheet.paste(cell(pcm, label), ((k % 2) * W, (k // 2) * H))
        name = f"{args.out}{page // per:02d}.png"
        sheet.save(OUT / name)
        print(OUT / name, [e["id"] for e in chunk])


if __name__ == "__main__":
    main()
