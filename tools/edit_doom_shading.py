#!/usr/bin/env python3
"""Harden the outline and shadows of the extracted Dr. Doom body cels.

Edits the existing pixels only: size, pose, axis and transparency are kept.
  * every colour ramp is posterised into flat bands with darker shadows;
  * the side away from the light (lower left) drops one band;
  * the silhouette border becomes near-black.

Usage:
    python3 tools/edit_doom_shading.py --groups 0,20,200,240,1000,3000
    python3 tools/edit_doom_shading.py --all
"""
import argparse
import json
import os

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "work", "sprites_extraidos", "dr-doom")
OUT = os.path.join(ROOT, "work", "sprites_editados", "dr-doom")
MAIN_PAL = 1
BANDS = np.array([0.10, 0.30, 0.52, 0.76, 1.00])   # output brightness
EDGES = np.array([0.16, 0.36, 0.56, 0.78])         # input thresholds
OUTLINE = (8, 8, 12)
SHADE_PX = 3


def shift(mask, dx, dy):
    out = np.zeros_like(mask)
    h, w = mask.shape
    out[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = \
        mask[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return out


def edit(rgba):
    a = np.array(rgba)
    solid = a[..., 3] > 0
    rgb = a[..., :3].astype(float)
    value = rgb.max(axis=2) / 255.0
    band = np.digitize(value, EDGES)
    # Pixels whose lower-left neighbour is outside the body face away from
    # the light.
    lit = shift(solid, SHADE_PX, -SHADE_PX)
    band = np.where(solid & ~lit, np.maximum(band - 1, 0), band)
    # Bands only darken: deep shadows keep their value, highlights stop
    # short of pure white.
    target = np.minimum(BANDS[band], value)
    gain = target / np.maximum(value, 1 / 255.0)
    rgb = np.clip(rgb * gain[..., None], 0, 255)
    inner = solid.copy()
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        inner &= shift(solid, dx, dy)
    rgb[solid & ~inner] = OUTLINE
    out = np.zeros_like(a)
    out[..., :3] = rgb
    out[..., 3] = np.where(solid, 255, 0)
    out[~solid] = 0
    return Image.fromarray(out, "RGBA")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--groups", default="0,20,200,240,1000,3000")
    ap.add_argument("--all", action="store_true")
    args = ap.parse_args()
    groups = {int(g) for g in args.groups.split(",")}
    for sub in ("indexed", "rgba"):
        os.makedirs(os.path.join(OUT, sub), exist_ok=True)
    meta = [m for m in json.load(open(os.path.join(SRC, "meta.json")))
            if m["file"] and m["pal"] == MAIN_PAL
            and (args.all or m["group"] in groups)]
    # One palette for every cel: index 0 transparent, exact colours.
    index = {}
    cels = []
    for m in meta:
        img = Image.open(os.path.join(SRC, "rgba", m["file"])).convert("RGBA")
        res = edit(img)
        res.save(os.path.join(OUT, "rgba", m["file"]))
        a = np.array(res)
        solid = a[..., 3] > 0
        key = (a[..., 0].astype(int) << 16) | (a[..., 1].astype(int) << 8) \
            | a[..., 2]
        for c in np.unique(key[solid]):
            index.setdefault(int(c), len(index) + 1)
        cels.append((m["file"], key, solid))
    if len(index) > 255:
        raise SystemExit(f"{len(index)} cores: nao cabe em 8 bits")
    pal = [255, 0, 255]
    for c in index:
        pal += [c >> 16, (c >> 8) & 255, c & 255]
    pal += [0] * (768 - len(pal))
    for name, key, solid in cels:
        pix = np.zeros(key.shape, np.uint8)
        for c in np.unique(key[solid]):
            pix[solid & (key == c)] = index[int(c)]
        img = Image.fromarray(pix, "P")
        img.putpalette(pal)
        img.save(os.path.join(OUT, "indexed", name), transparency=0)
    print(f"{len(meta)} quadros editados, {len(index)} cores -> {OUT}")


if __name__ == "__main__":
    main()
