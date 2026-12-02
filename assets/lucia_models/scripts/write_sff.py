#!/usr/bin/env python3
"""Rebuild Lucia.sff (SFF v1) with the restyled sprites.

write_sff.py <orig.sff> <sprites_dir> <out.sff> [--act-dir pal/]

Keeps the original file layout: same 512-byte header, same subfile order,
axes, groups/numbers, links and samepal flags.  Each sprite whose PNG in
<sprites_dir> differs from the original pixels is re-encoded as PCX (RLE,
8 bpp, palette tail); untouched sprites (effects, portraits) are copied byte
for byte.  The shared palette (first subfile) gets slots 1..15 from the
restyled PNGs.

With --act-dir, the MUGEN ACT palettes (stored reversed: act[255-i] is SFF
index i) are updated too: slots 1..8 and 15 (skin, hair, top, outline,
white) in every ACT, and 9..14 only in lucia01.act so the alternate
costumes keep their own top/denim colours.
"""
import glob
import os
import struct
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "tools"))
from sff import _pcx_decode  # noqa: E402


def rle_encode(pix, w, h, bpl):
    out = bytearray()
    for y in range(h):
        row = bytes(pix[y * w:(y + 1) * w]) + b"\x00" * (bpl - w)
        x = 0
        while x < bpl:
            v = row[x]
            n = 1
            while x + n < bpl and row[x + n] == v and n < 63:
                n += 1
            if n > 1 or v >= 0xC0:
                out += bytes((0xC0 | n, v))
            else:
                out.append(v)
            x += n
    return bytes(out)


def main():
    args = sys.argv[1:]
    act_dir = None
    if "--act-dir" in args:
        i = args.index("--act-dir")
        act_dir = args[i + 1]
        del args[i:i + 2]
    src, sprdir, dst = args
    d = open(src, "rb").read()
    assert d[:12] == b"ElecbyteSpr\x00" and d[15] == 1, "SFF v1 expected"
    count, first, subsize = struct.unpack_from("<III", d, 0x14)
    assert subsize == 32

    # palette from the restyled PNGs (slots 1..15), rest kept from the SFF
    o = first
    nx, size = struct.unpack_from("<II", d, o)
    _, _, _, pal0 = _pcx_decode(d[o + 32:o + 32 + size])
    newpal = list(pal0)
    ref = Image.open(os.path.join(sprdir, "0_0.png")).getpalette()
    for i in range(1, 16):
        newpal[i] = tuple(ref[3 * i:3 * i + 3])
    paltail = b"\x0c" + b"".join(bytes(c) for c in newpal)

    out = bytearray(d[:first])
    o = first
    changed = copied = 0
    for idx in range(count):
        nx, size, ax, ay, g, n, link, samepal = \
            struct.unpack_from("<IIhhHHHB", d, o)
        sub = bytearray(d[o:o + 32])
        pcx = d[o + 32:o + 32 + size]
        png = os.path.join(sprdir, f"{g}_{n}.png")
        new = pcx
        if size and os.path.exists(png):
            w, h, pix, _ = _pcx_decode(pcx)
            arr = np.array(Image.open(png))
            assert arr.shape == (h, w), (g, n, arr.shape, (h, w))
            npix = arr.astype(np.uint8).tobytes()
            if npix != pix or idx == 0:
                hdr = pcx[:128]
                bpl = struct.unpack_from("<H", hdr, 66)[0]
                new = hdr + rle_encode(npix, w, h, bpl) + paltail
                changed += 1
            else:
                copied += 1
        else:
            copied += 1
        start = len(out)
        nxt = start + 32 + len(new) if idx < count - 1 else 0
        struct.pack_into("<II", sub, 0, nxt, len(new))
        out += sub + new
        o = nx
    open(dst, "wb").write(out)
    print(f"{dst}: {count} sprites, {changed} re-encoded, {copied} copied")

    if act_dir:
        for f in sorted(glob.glob(os.path.join(act_dir, "*.act"))):
            a = bytearray(open(f, "rb").read())
            base = os.path.basename(f).lower().endswith("01.act")
            slots = list(range(1, 16)) if base else \
                list(range(1, 9)) + [15]
            for i in slots:
                a[3 * (255 - i):3 * (255 - i) + 3] = bytes(newpal[i])
            open(f, "wb").write(a)
            print(f"{f}: slots {'1..15' if base else '1..8,15'} updated")


if __name__ == "__main__":
    main()
