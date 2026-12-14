#!/usr/bin/env python3
"""Previa dos cenarios finais com os clips reais aplicados.

Le o PNG + anim/*.json + anim/*.pool.chr de um diretorio (padrao
assets/stages/stages_v2), reconstroi cada estado como o PPU faria e grava:

  <out>/<stage>.gif     um frame por estado, 2x, com o cenario inteiro
  <out>/<stage>.png     tira com 4 estados lado a lado (2x)

Uso:
  python3 tools/stage_preview_gif.py DEST [STAGE ...] [--scale 2] [--crop x0,y0,x1,y1]
"""
import argparse
import glob
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(HERE, "stage_v2"))
from verify_v2 import decode_tile  # noqa: E402

SRC = os.path.join(ROOT, "assets/stages/stages_v2")


def palette(png):
    """CGRAM como o PPU ve: entrada 0 = transparencia, 1..15 = cores da arte.
    PNG index = p*15 + c  ->  entrada c+1 da paleta p."""
    col = np.array(png.getpalette()[:45 * 3]).reshape(3, 15, 3)
    pal = np.zeros((3, 16, 3), np.int64)
    pal[:, 1:16] = col
    return pal


def states_of(clip):
    return clip["state_tilemap_words"]


def frame(arr, pal, clips, state_of_clip, pool):
    out = arr.copy()
    for clip, s in zip(clips, state_of_clip):
        words = clip["state_tilemap_words"][s % len(clip["state_tilemap_words"])]
        for (ty, tx), w in zip(clip["cells_ty_tx"], words):
            px = decode_tile(pool, w & 0x3FF).astype(np.int64)
            if (w >> 14) & 1:
                px = px[:, ::-1]
            if (w >> 15) & 1:
                px = px[::-1]
            p = ((w >> 10) & 7) - 2
            out[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = pal[p][px]
            # px==0 e' a cor 0 do grupo (o PPU nao tem transparencia no BG)
    return Image.fromarray(out.astype(np.uint8), "RGB")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("names", nargs="*")
    ap.add_argument("--scale", type=int, default=2)
    ap.add_argument("--crop", default="")
    ap.add_argument("--strip", type=int, default=4, help="estados na tira")
    ap.add_argument("--src", default="", help="pasta com PNG + anim/")
    a = ap.parse_args()

    src = a.src or SRC
    names = a.names or sorted(os.path.basename(p)[:-4] for p in
                              glob.glob(os.path.join(src, "KOF98-*.png")))
    os.makedirs(a.out, exist_ok=True)
    crop = tuple(int(v) for v in a.crop.split(",")) if a.crop else None
    z = a.scale
    for name in names:
        png = Image.open(os.path.join(src, name + ".png"))
        arr = np.asarray(png.convert("RGB")).astype(np.int64)
        pal = palette(png)
        man = json.load(open(os.path.join(src, "anim", name + ".json")))
        pool = open(os.path.join(src, "anim", name + ".pool.chr"), "rb").read()
        clips = [c for c in man["clips"] if c["cells_ty_tx"]]
        # numero de frames = maior ciclo entre os clips (limitado)
        n = max([len(c["state_tilemap_words"]) for c in clips] + [1])
        frames = [frame(arr, pal, clips, [i] * len(clips), pool) for i in range(n)]
        if crop:
            frames = [f.crop(crop) for f in frames]
        big = [f.resize((f.width * z, f.height * z), Image.NEAREST) for f in frames]
        big[0].save(os.path.join(a.out, name + ".gif"), save_all=True,
                    append_images=big[1:], duration=170, loop=0, optimize=False)
        strip = min(a.strip, len(big))
        sheet = Image.new("RGB", (big[0].width * strip, big[0].height + 24), (14, 14, 18))
        d = ImageDraw.Draw(sheet)
        for i in range(strip):
            sheet.paste(big[i], (i * big[0].width, 24))
            d.text((i * big[0].width + 6, 6), f"{name}  estado {i}",
                   fill=(230, 220, 200))
        sheet.save(os.path.join(a.out, name + ".png"))
        print(f"{name}: {n} estados, {len(clips)} clips -> {a.out}/{name}.gif")
    return 0


if __name__ == "__main__":
    sys.exit(main())
