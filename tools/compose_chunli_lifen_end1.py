#!/usr/bin/env python3
"""Chun-Li + Li-Fen ending, scene 1: fix Li-Fen's size in the cemetery art.

The image model never got the relative size right (gen_v1/gen_v3: Li-Fen at
~81-84% of Chun-Li, gen_v2: ~121%), so the final picture is composed:

  base     cl_end1_gen_v3.jpg  (background, grave, flowers, Chun-Li)
  Li-Fen   cl_end1_gen_v2.jpg  (upright kneel, best look), cut with GrabCut

v3's small Li-Fen is removed and v2's is pasted at LIFEN_RATIO of Chun-Li's
kneeling height (head-top to knees), knees on the same ground line, then the
bouquet is put back in front of her.  v2 and v3 came from the same edit
chain, so their backgrounds match; only thin slivers need inpainting.

Output: cl_end1_cemiterio_hires.png (input of make_chunli_lifen_stills.py).
"""
import os

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "lin-fei-prototype", "chuli_lifen_ending")
BASE = "cl_end1_gen_v3.jpg"
LIFEN_SRC = "cl_end1_gen_v2.jpg"
OUT = "cl_end1_cemiterio_hires.png"

LIFEN_RATIO = 0.90               # same as the fighter scale (make_linfen.py)
# GrabCut rectangles (x, y, w, h) in the 1414x707 generated images.
RECT_CHUNLI = (455, 95, 290, 450)
RECT_LIFEN_BASE = (795, 175, 200, 370)
RECT_LIFEN_SRC = (735, 5, 275, 545)
LIFEN_CENTRE_X = 880             # covers the removed small Li-Fen
BOUQUET_BOX = (815, 500, 1060, 645)   # x0, y0, x1, y1
GROUND_CUT = 532                 # Li-Fen source rows below this are flowers


def load(name):
    rgb = np.array(Image.open(os.path.join(ASSETS, name)).convert("RGB"))
    return cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)


def grabcut(img, rect):
    mask = np.zeros(img.shape[:2], np.uint8)
    bgd = np.zeros((1, 65), np.float64)
    fgd = np.zeros((1, 65), np.float64)
    cv2.grabCut(img, mask, rect, bgd, fgd, 8, cv2.GC_INIT_WITH_RECT)
    return np.where((mask == 1) | (mask == 3), 255, 0).astype(np.uint8)


def largest_component(mask):
    n, lab, stats, _ = cv2.connectedComponentsWithStats(mask)
    if n <= 1:
        return mask
    keep = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
    return np.where(lab == keep, 255, 0).astype(np.uint8)


def fill_holes(mask):
    """GrabCut can drop interior bits (lips, eyes); the figure is solid."""
    return (ndimage.binary_fill_holes(mask > 0) * 255).astype(np.uint8)


def bbox(mask):
    ys, xs = np.where(mask > 0)
    return xs.min(), ys.min(), xs.max(), ys.max()


def bouquet_mask(img):
    """Saturated warm petals + their leaves inside the bouquet box."""
    x0, y0, x1, y1 = BOUQUET_BOX
    hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    warm = ((h < 25) | (h > 150)) & (s > 90) & (v > 120)
    box = np.zeros(img.shape[:2], bool)
    box[y0:y1, x0:x1] = True
    m = (warm & box).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8))
    return cv2.bitwise_and(m, box.astype(np.uint8) * 255)


def main():
    base = load(BASE)
    src = load(LIFEN_SRC)

    chunli = largest_component(grabcut(base, RECT_CHUNLI))
    cx0, cy0, cx1, cy1 = bbox(chunli)
    ground = cy1
    target_h = round((cy1 - cy0) * LIFEN_RATIO)

    small = grabcut(base, RECT_LIFEN_BASE)
    lifen = grabcut(src, RECT_LIFEN_SRC)
    lifen[GROUND_CUT:] = 0
    lifen = fill_holes(largest_component(lifen))
    lx0, ly0, lx1, ly1 = bbox(lifen)
    scale = target_h / (ly1 - ly0)

    # Remove the small Li-Fen: inpaint her (dilated) silhouette.
    hole = cv2.dilate(small, np.ones((9, 9), np.uint8))
    out = cv2.inpaint(base, hole, 9, cv2.INPAINT_TELEA)

    # Paste the scaled Li-Fen, bottom-centre anchored on Chun-Li's ground line.
    crop = src[ly0:ly1 + 1, lx0:lx1 + 1]
    cmask = lifen[ly0:ly1 + 1, lx0:lx1 + 1]
    nw = round(crop.shape[1] * scale)
    nh = round(crop.shape[0] * scale)
    crop = cv2.resize(crop, (nw, nh), interpolation=cv2.INTER_AREA)
    cmask = cv2.resize(cmask, (nw, nh), interpolation=cv2.INTER_AREA)
    cmask = (cmask > 127).astype(np.uint8)
    x = LIFEN_CENTRE_X - nw // 2
    y = ground - nh + 1
    region = out[y:y + nh, x:x + nw]
    region[cmask > 0] = crop[cmask > 0]

    # Bouquet stays in front of her knees.
    bq = bouquet_mask(base) > 0
    out[bq] = base[bq]

    path = os.path.join(ASSETS, OUT)
    cv2.imwrite(path, out)
    print(f"Chun-Li {cy1 - cy0}px, Li-Fen {nh}px "
          f"({nh / (cy1 - cy0):.0%}), scale {scale:.3f}, at x={x} y={y}")
    print(path)


if __name__ == "__main__":
    main()
