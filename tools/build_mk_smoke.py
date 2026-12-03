#!/usr/bin/env python3
"""Mr. Karate intro smoke -- streamed per-frame OBJ page (projectile format).

Extracts the centre mushroom cloud from fumaca_intro_stage_rugal.gif (the
dark backdrop is the transparency key), scales every cel with one fixed crop
to 64 px tall and emits one 2 KiB OBJ page per animation frame in the same layout the projectile
streamer uses: FxPrepareBoth uploads the frame's atlas over the spark slot
page, so the smoke never competes with the static hit/explod tile pool.

Usage: build_mk_smoke.py [OUT_DIR]   (default build/gen_fight)

Outputs in OUT_DIR:
  mk_smoke.chr   len(frames) * 2048 bytes of tile atlases
  mk_smoke.inc   MkSmokeAnim (count + .dw frame ptrs), frames as
                 .db ticks,ncells / .dw atlas ptr / .db bank / cells
                 {dx.b, dy.b, .dw tile}  -- identical to ProjFx frames
  mk_smoke_pal.bin  15-color bluish-white ramp for OBJ palette 7
  mk_smoke_preview.png  all cels side by side (2x, over the stage brown)
"""
import os
import sys

import numpy as np
from scipy import ndimage
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "build/gen_fight")
GIF = os.path.join(ROOT, "assets/robert_mrkarate/fumaca_intro_stage_rugal.gif")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sff import tiles4bpp, snes_pal  # noqa: E402

# The GIF is a 1920x1080 sheet holding THREE separate effects side by side
# (a side blast on the left, the mushroom cloud in the centre, a wind swirl
# on the right).  Only the centre cloud is the entrance smoke; squeezing the
# whole sheet into one 64 px cel left a few white specks on screen.  Every
# cel uses the same fixed crop and scale so the cloud keeps its size and
# ground line from frame to frame.
CROP = (560, 140, 1220, 946)  # x0, y0, x1, y1 -- y1 is the cloud's ground
# The left blast's tip pokes into the crop near the ground: drop every
# connected blob in the low-left corner (below y 650, left of this x).
BLAST_MAXX = 800

# Playback: 10/11 burst, 12/0 full cloud, 1-7 dissipating into dust.
# mrkarate.asm (MkSmokeTick) relies on these indices:
#   2..3  full-cloud cels looped while the fighter falls
#   3..10 played forward over the landing tail
ORDER = [10, 11, 12, 0, 1, 2, 3, 4, 5, 6, 7]
HEIGHT = 64                   # SNES px for the crop's full height
DROP = 10                     # the full cloud's base sits 10 px above the
                              #   canvas bottom: lower it onto the feet
TICKS = 4                     # SNES frames per cel (15 fps at 60 Hz)
CELL = 16
COLS = 4                      # 64 px canvas, 4x4 quads max
SPARK_SLOTS = ([192 + 2 * k for k in range(8)] +
               [224 + 2 * k for k in range(8)])
MAX_QUADS = len(SPARK_SLOTS)  # 16 quads = the whole 2 KiB page
BG = np.array([34, 28, 26])
OPAQUE = 0.40                 # coverage needed for a solid sprite pixel


# Lavender-to-white ramp sampled from the GIF's own shading
# (185,191,251) / (209,211,233) / (228,231,255) / (253,254,255).
# Index 0 is transparent, 1..15 dark -> bright.
def build_ramp():
    lo = np.array([118, 124, 196])
    mid = np.array([196, 200, 248])
    hi = np.array([255, 255, 255])
    ramp = []
    for i in range(15):
        t = i / 14.0
        c = lo + (mid - lo) * (t / 0.5) if t < 0.5 else mid + (hi - mid) * ((t - 0.5) / 0.5)
        ramp.append(tuple(int(round(v)) for v in c))
    return ramp


def extract(im, fi):
    """Soft-key one GIF frame inside CROP and area-downscale it.

    Returns (rgb, alpha) floats at the SNES size; rgb is un-premultiplied so
    the thin fringe keeps the smoke hue instead of fading into the dark key.
    """
    im.seek(fi)
    x0, y0, x1, y1 = CROP
    a = np.array(im.convert("RGB")).astype(np.float32)[y0:y1, x0:x1]
    diff = np.abs(a - BG).sum(axis=2)
    alpha = np.clip((diff - 18.0) / 120.0, 0.0, 1.0)
    lab, n = ndimage.label(diff > 30, structure=np.ones((3, 3)))
    for k, sl in enumerate(ndimage.find_objects(lab), 1):
        if sl[0].start + y0 >= 650 and sl[1].stop + x0 <= BLAST_MAXX:
            alpha[lab == k] = 0.0
    w = round((x1 - x0) * HEIGHT / (y1 - y0))
    size = (w, HEIGHT)

    def down(ch):
        return np.array(Image.fromarray(ch.astype(np.float32), "F")
                        .resize(size, Image.BOX))

    al = down(alpha)
    rgb = np.dstack([down(a[..., k] * alpha) for k in range(3)])
    rgb = rgb / np.maximum(al, 1e-4)[..., None]
    return rgb, al


def quantize(rgb, alpha, ramp):
    """Binary transparency + nearest colour on the smoke ramp."""
    flat = rgb.reshape(-1, 3)
    p = np.array(ramp, dtype=np.float32)
    d = ((flat[:, None, :] - p[None, :, :]) ** 2).sum(axis=2)
    idx = d.argmin(axis=1) + 1
    out = np.where(alpha.flatten() >= OPAQUE, idx, 0).astype(np.uint8)
    return out.reshape(alpha.shape)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else OUT
    os.makedirs(out_dir, exist_ok=True)
    ramp = build_ramp()
    im = Image.open(GIF)
    frames = [(fi, extract(im, fi)) for fi in ORDER]

    rows = (HEIGHT + 15) // 16
    cols = COLS
    grid_h = rows * 16

    chrbuf = bytearray()
    inc = ["; generated by build_mk_smoke.py -- Mr. Karate intro smoke\n",
           "; Streamed one 2 KiB OBJ page per frame (projectile layout).\n",
           "; Included once at MkSmokeAnim by src/engine/mrkarate.asm.\n",
           f"    .db {len(frames)}\n"]
    for i in range(len(frames)):
        inc.append(f"    .dw MkSmokeF{i}\n")

    total_cells = 0
    max_cells = 0
    preview = Image.new("RGB", (len(frames) * (cols * 16 + 4), grid_h), (60, 40, 30))
    lut = np.array([(60, 40, 30)] + ramp, dtype=np.uint8)
    for i, (fi, (rgb, alpha)) in enumerate(frames):
        q = quantize(rgb, alpha, ramp)
        h, w = q.shape
        # canvas: bottom-aligned, horizontally centred on the descent axis
        canvas = np.zeros((grid_h, cols * 16), dtype=np.uint8)
        oy = grid_h - h
        ox = (cols * 16 - w) // 2
        canvas[oy:oy + h, ox:ox + w] = q
        preview.paste(Image.fromarray(lut[canvas], "RGB"), (i * (cols * 16 + 4), 0))

        # collect occupied 16x16 cells, dedupe identical quads in-frame
        pool = {}          # quad tile bytes -> slot index (this frame)
        cells = []
        for cy in range(rows):
            for cx in range(cols):
                blk = canvas[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16]
                if not blk.any():
                    continue
                quad = tiles4bpp(bytes(blk.flatten()), CELL, CELL)[0]
                if quad not in pool:
                    if len(pool) >= MAX_QUADS:
                        raise SystemExit(
                            f"mk smoke: frame {fi} exceeds {MAX_QUADS} quads")
                    pool[quad] = len(pool)
                # dx/dy relative to the anchor: horizontal centre, ground
                dx = cx * CELL - cols * 8
                dy = cy * CELL - grid_h + DROP
                cells.append((dx, dy, SPARK_SLOTS[pool[quad]]))

        max_cells = max(max_cells, len(cells))
        total_cells += len(cells)

        # pack this frame's page: quad slot k occupies tile SPARK_SLOTS[k]
        page = bytearray(2048)
        for quad, slot in pool.items():
            ti = SPARK_SLOTS[slot]
            base = ti - 192
            page[base * 32:(base + 2) * 32] = quad[:64]
            page[(base + 16) * 32:(base + 18) * 32] = quad[64:]
        chrbuf += page

        inc.append(f"MkSmokeF{i}:\n    .db {TICKS},{len(cells)}\n")
        inc.append(f"    .dw MkSmokeChr+{i * 2048}\n"
                   f"    .db :MkSmokeChr\n")
        for dx, dy, ti in cells:
            inc.append(f"    .db {dx & 0xFF},{dy & 0xFF}\n"
                       f"    .dw ${ti:04X}\n")

    open(os.path.join(out_dir, "mk_smoke.chr"), "wb").write(bytes(chrbuf))
    open(os.path.join(out_dir, "mk_smoke.inc"), "w").write("".join(inc))
    open(os.path.join(out_dir, "mk_smoke_pal.bin"), "wb").write(
        snes_pal([(0, 0, 0)] + ramp, 16))
    preview.resize((preview.width * 2, preview.height * 2), Image.NEAREST).save(
        os.path.join(out_dir, "mk_smoke_preview.png"))
    print(f"mk smoke: {len(frames)} frames x 2 KiB = {len(chrbuf)} bytes, "
          f"max {max_cells} cells/frame, {total_cells} cells total")


if __name__ == "__main__":
    main()
