#!/usr/bin/env python3
"""Chun-Li + Li-Fen ending: hires art -> 384x224 ending stills.

Same layout as assets/cj_ending/cj_end*.png (the input format of the
ending pipeline): a 224x112 picture at (80, 48) on a (34, 34, 34) canvas,
quantized to 96 colours.  The hires sources are 2:1; anything else is
centre-cropped to 2:1 first.

  python3 tools/make_chunli_lifen_stills.py            # both scenes
  python3 tools/make_chunli_lifen_stills.py --preview  # also writes x3 previews
"""
import argparse
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "lin-fei-prototype", "chuli_lifen_ending")
CANVAS = (384, 224)
BG = (34, 34, 34)
ART_POS = (80, 48)
ART_SIZE = (224, 112)
COLOURS = 96

SCENES = {
    "cl_end1_cemiterio": "cl_end1_cemiterio_hires",
    "cl_end2_cj": "cl_end2_cj_hires",
}


def find_source(stem):
    for ext in (".png", ".jpg", ".webp"):
        path = os.path.join(ASSETS, stem + ext)
        if os.path.exists(path):
            return path
    raise SystemExit(f"missing hires source: {stem}.(png|jpg|webp) in {ASSETS}")


def crop_2to1(im):
    w, h = im.size
    if w > 2 * h:
        nw = 2 * h
        x = (w - nw) // 2
        return im.crop((x, 0, x + nw, h))
    nh = w // 2
    y = (h - nh) // 2
    return im.crop((0, y, w, y + nh))


def build(stem, src_stem, preview):
    src = Image.open(find_source(src_stem)).convert("RGB")
    art = crop_2to1(src).resize(ART_SIZE, Image.LANCZOS)
    # Octree keeps small saturated areas (Li-Fen's blue headphones/glasses);
    # median cut folds them into grey.
    art = art.quantize(COLOURS, method=Image.Quantize.FASTOCTREE,
                       dither=Image.Dither.NONE).convert("RGB")
    canvas = Image.new("RGB", CANVAS, BG)
    canvas.paste(art, ART_POS)
    out = os.path.join(ASSETS, stem + ".png")
    canvas.save(out)
    print(out)
    if preview:
        prev = os.path.join(ASSETS, stem + "_preview_x3.png")
        art.resize((ART_SIZE[0] * 3, ART_SIZE[1] * 3), Image.NEAREST).save(prev)
        print(prev)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args()
    for stem, src in SCENES.items():
        build(stem, src, args.preview)


if __name__ == "__main__":
    main()
