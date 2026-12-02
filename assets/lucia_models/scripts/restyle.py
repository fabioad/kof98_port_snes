#!/usr/bin/env python3
"""KOF-style restyle of Lucia's sprites.

restyle.py <src_dir> <dst_dir>

Body sprites (palette ramps 1..14 / 185..199 + outline 232) are rebuilt on a
15-colour KOF-like palette with separate hair ramp, coloured interior lines,
belt, white sneaker soles and cluster cleanup.  Effect/portrait sprites are
copied unchanged.
"""
import glob
import os
import shutil
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from seg import (load, segment, box, orientation, components, SKIN, HAIR, TOP, DENIM, SOLE, OUT,
                 WHITE)

PAL = {
    # skin: warm tan (Lucia) on a KOF'98 hue-shifted ramp
    1: (248, 208, 152), 2: (232, 164, 108), 3: (200, 116, 76),
    4: (144, 72, 48), 5: (88, 40, 32),
    # hair sheen (dark brown hair = 6 / 5 / 7 / 8)
    6: (120, 74, 56),
    # black tank top (cool charcoal ramp) + darkest/outline
    7: (58, 38, 42), 8: (16, 8, 16), 9: (140, 140, 164), 10: (84, 82, 108),
    # faded denim
    11: (184, 216, 240), 12: (112, 160, 216), 13: (64, 104, 176),
    14: (32, 56, 112),
    # white: sneaker soles, eyes, glints
    15: (248, 248, 240),
}
DARKEST = {SKIN: 5, HAIR: 8, TOP: 8, DENIM: 14, SOLE: 14, WHITE: 10}
HAIR_MAP = {1: 6, 2: 6, 3: 6, 6: 5, 4: 5, 5: 7}
BODY = set(range(1, 15)) | set(range(185, 200))


def is_body(path):
    im = Image.open(path)
    u = set(np.unique(np.array(im)).tolist())
    return bool(u & BODY)


def restyle(a, fix=None):
    mat = segment(a, fix)
    out = np.zeros_like(a)
    h, w = a.shape
    solid = a > 0

    # base ramps
    m = mat == SKIN
    out[m] = a[m]
    out[m & (a == 6)] = 4
    m = mat == TOP
    out[m] = a[m]
    m = mat == DENIM
    out[m] = a[m]
    m = mat == WHITE
    out[m] = 15
    m = mat == SOLE
    out[m] = 15
    for s, d in HAIR_MAP.items():
        out[(mat == HAIR) & (a == s)] = d
    out[(mat == HAIR) & (a == 7)] = 7
    out[(mat == HAIR) & (a == 8)] = 8

    # outlines: exterior stays near-black, interior lines take the darkest
    # tone of the material they sit in (KOF keeps inner lines coloured)
    ext = box(~solid, 1) > 0
    ys, xs = np.nonzero(mat == OUT)
    for y, x in zip(ys, xs):
        if ext[y, x]:
            out[y, x] = 8
            continue
        cnt = {}
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w:
                    k = mat[ny, nx]
                    if k not in (0, OUT):
                        cnt[k] = cnt.get(k, 0) + 1
        k = max(cnt, key=cnt.get) if cnt else None
        out[y, x] = DARKEST.get(k, 8)
    # sole underside line
    sole_out = (mat == OUT) & (box(mat == SOLE, 1) > 0) & \
        (box(mat == DENIM, 1) == 0)
    out[sole_out & ~ext] = 10

    # belt: first two denim rows under the midriff / top
    belt = np.zeros_like(solid)
    for x in range(w):
        col = mat[:, x]
        for y in range(1, h):
            if col[y] == DENIM:
                if col[y - 1] in (SKIN, TOP):
                    belt[y, x] = True
                    if y + 1 < h and col[y + 1] == DENIM:
                        belt[y + 1, x] = True
                break
    # keep only belt runs at least 5 px wide (drop hand/arm crossings)
    keepb = np.zeros_like(belt)
    for y in range(h):
        x = 0
        while x < w:
            if belt[y, x]:
                x0 = x
                while x < w and belt[y, x]:
                    x += 1
                if x - x0 >= 5:
                    keepb[y, x0:x] = True
            else:
                x += 1
    top_row = keepb & ~np.roll(keepb, 1, axis=0)
    out[keepb] = 5
    out[top_row] = 4
    # buckle glint near the belt centre
    for y in range(h):
        xs_ = np.nonzero(top_row[y])[0]
        if len(xs_) >= 8:
            xc = int(xs_.mean())
            out[y, xc] = 15
            if keepb[min(y + 1, h - 1), xc]:
                out[min(y + 1, h - 1), xc] = 10

    # rolled-up denim cuffs (light band at the hem, as in the artwork) and
    # white sneaker soles
    upright, inverted = orientation(a)
    ys_, xs_ = np.nonzero(a)
    y0_, y1_ = ys_.min(), ys_.max()
    den = mat == DENIM
    shoe = np.zeros_like(den)
    if upright and not inverted:
        shoe[y1_ - 11:, :] = den[y1_ - 11:, :]
    elif inverted:
        shoe[:y0_ + 12, :] = den[:y0_ + 12, :]
    # shoes are small blue blobs; the big blob is the shorts
    lab_, sz_ = components(den & ~keepb)
    for k in range(1, len(sz_)):
        if sz_[k] > 45:
            shoe[lab_ == k] = False
    shorts = den & ~shoe & ~keepb
    step = -1 if inverted else 1          # direction from waist to legs
    for y in range(h):
        for x in range(w):
            if not shorts[y, x]:
                continue
            ny = y + step
            if 0 <= ny < h and mat[ny, x] == SKIN:
                for k, col in ((0, 11), (1, 11), (2, 14)):
                    yy = y - k * step
                    if 0 <= yy < h and shorts[yy, x] and not \
                            (k == 2 and out[yy, x] == 11):
                        out[yy, x] = col
    if upright:
        nsolid = box(a > 0, 1)
        for y in range(h):
            for x in range(w):
                if shoe[y, x] and nsolid[y, x] >= 5:
                    ny = y + (-1 if inverted else 1)
                    if not (0 <= ny < h) or a[ny, x] in (0, 232) or \
                            mat[ny, x] == OUT:
                        out[y, x] = 15

    # despeckle: lone pixels inside one material join their neighbours
    res = out.copy()
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            v = out[y, x]
            if v in (0, 8, 15) or mat[y, x] == OUT:
                continue
            nb = out[y - 1:y + 2, x - 1:x + 2].ravel().tolist()
            nb.pop(4)
            if v in nb:
                continue
            vals, cnts = np.unique([n for n in nb if n], return_counts=True)
            if len(vals) and cnts.max() >= 6:
                u = vals[cnts.argmax()]
                if u not in (8,) and abs(int(u) - int(v)) == 1:
                    res[y, x] = u
    return res


def save(arr, path, base_palette):
    im = Image.fromarray(arr.astype(np.uint8), "P")
    pal = list(base_palette)
    for i, c in PAL.items():
        pal[3 * i:3 * i + 3] = c
    im.putpalette(pal)
    im.save(path, transparency=0)


def load_fixes(src, files):
    """fixes.json (next to this script) keyed by frame name; frames with
    identical pixels share the same fix."""
    import hashlib
    import json
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "fixes.json")
    if not os.path.exists(path):
        return {}
    fixes = json.load(open(path))
    fixes = {k: v for k, v in fixes.items() if not k.startswith("_")}

    def h(f):
        a = load(f)
        return hashlib.md5(a.astype(np.int16).tobytes() +
                           str(a.shape).encode()).hexdigest()
    byhash = {}
    for name, fx in fixes.items():
        f = os.path.join(src, name + ".png")
        if os.path.exists(f):
            byhash[h(f)] = fx
    out = {}
    for f in files:
        k = h(f)
        if k in byhash:
            out[os.path.basename(f)[:-4]] = byhash[k]
    return out


def main(src, dst):
    os.makedirs(dst, exist_ok=True)
    allf = sorted(glob.glob(os.path.join(src, "*.png")))
    fixes = load_fixes(src, [f for f in allf
                             if not os.path.basename(f).startswith("9000_")
                             and is_body(f)])
    n_body = n_copy = 0
    for f in sorted(glob.glob(os.path.join(src, "*.png"))):
        name = os.path.basename(f)
        if not name.startswith("9000_") and is_body(f):   # 9000 = portraits
            base = Image.open(f).getpalette()
            base += [0] * (768 - len(base))
            save(restyle(load(f), fixes.get(name[:-4])),
                 os.path.join(dst, name), base)
            n_body += 1
        else:
            shutil.copy2(f, os.path.join(dst, name))
            n_copy += 1
    meta = os.path.join(src, "meta.json")
    if os.path.exists(meta):
        shutil.copy2(meta, os.path.join(dst, "meta.json"))
    act = bytearray(768)
    for i, c in PAL.items():
        act[3 * i:3 * i + 3] = bytes(c)
    open(os.path.join(dst, "lucia_kof.act"), "wb").write(act)
    print(f"restyled {n_body}, copied {n_copy}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
