#!/usr/bin/env python3
"""Build the FIGHTER SCALE = SNES stage set: 450x197 art at 0.878.

The arcade stages are 512x224 (tools/build_stages.py reads them and animates
their crowds).  The SNES layout shows 450x197 of stage behind a 197-line
picture window (T=15, B=12), so this tool downsamples every v2 stage to
450x197, requantises it to the same 3x15-colour / <=512-tile SNES format and
pads it into a 512x224 indexed canvas (art at 0,0; the rest is the black
background colour).  tools/build_stages.py then emits StageTabSnes.

The vertical scale is the same 0.878 as the fighters: source row 190 (the
arcade floor) lands on art row 167, and with BG1VOFS = -15 it shows at screen
182, exactly where the fighters' feet are raised to.

China's front deck lip is handled by STAGE_YOFS_SNES in build_stages.py, not
here: the boat is the one stage whose v2 art relies on a map-row offset.

Usage: python3 tools/build_stage_snes450.py [STAGE ...]
"""
import os
import sys
import time

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SRC = os.path.join(ROOT, "assets/stages/stages_v2")
OUT = os.path.join(ROOT, "assets/stages/stages_snes450")

W, H = 450, 197                     # visible art
CW, CH = 456, 200                   # tile-aligned working canvas (57x25 tiles)
# 320 art tiles + the reserved transparent tile = 321.  Ten stages fit the
# free ROM tails: 321*32 + 4096 map + 96 pal = 14464 B each (144,640 B).
MAX_ART_TILES = int(os.environ.get("KOF_SNES450_TILES", "320"))
K_ITERS = 10

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stage_requant as q                                    # noqa: E402


def build_one(path, outdir):
    img = Image.open(path)
    assert img.mode == "P" and img.size == (512, 224), path
    rgb = img.convert("RGB")
    # China is the only stage whose v2 art is vertically offset; its deck is
    # aligned by the map yofs in build_stages.py, so the art itself is a
    # plain 0.878 resize here.
    small = rgb.resize((W, H), Image.BOX)
    a = np.asarray(small)
    a = np.pad(a, ((0, CH - H), (0, CW - W), (0, 0)), mode="edge")
    # stage_requant works on module globals; point them at this canvas.
    q.W, q.H, q.TW, q.TH, q.NT = CW, CH, CW // 8, CH // 8, (CW // 8) * (CH // 8)
    lab = q.srgb_to_oklab(a)
    lab_t = q.tiles_of(lab)
    pal_lab, pal_rgb, _ = q.design_palettes(lab_t)
    med, arg, _total = q.reduce_tiles(lab_t, pal_lab, k=MAX_ART_TILES,
                                      iters=K_ITERS)
    art = q.compose(med, arg, pal_rgb)
    n = q.count_tiles(art)
    assert n <= MAX_ART_TILES, f"{path}: {n} tiles"
    # The canvas outside the 456x200 working area is never shown:
    # build_stages.py maps those cells to the transparent reserved tile 0
    # (the black backdrop).  Index 0 is a real art colour -- group 0's first
    # quantised colour -- so it must keep its value.  Forcing it to black
    # used to blacken every art pixel of that colour (the black stains on
    # the bazaar awning, the China trees and the temple roof).
    pal = art.getpalette()
    canvas = Image.new("P", (512, 224), 0)
    canvas.putpalette(pal)
    canvas.paste(art, (0, 0))
    out = os.path.join(outdir, os.path.splitext(os.path.basename(path))[0] + ".png")
    canvas.save(out, optimize=True)
    print(f"{os.path.basename(out)}: {n} art tiles (+1 blank) -> {n + 1}",
          flush=True)
    return n


def main():
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:]
    if not names:
        names = sorted(os.path.splitext(f)[0]
                       for f in os.listdir(SRC) if f.endswith(".png"))
    t0 = time.time()
    for name in names:
        build_one(os.path.join(SRC, name + ".png"), OUT)
    print(f"{len(names)} stages in {time.time() - t0:.1f}s")


if __name__ == "__main__":
    main()
