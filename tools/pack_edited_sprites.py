#!/usr/bin/env python3
"""Write the edited Li-Fen and Dr. Doom cels back into their SFF files.

  Li-Fen    SFF v1: only the pixel stream of the edited cels changes; the
            effects, group-9000 portraits, axes, order and palettes stay.
  Dr. Doom  SFF v2: the edited cels own palette 1, which is replaced by the
            palette of the edited art.  Everything else is copied verbatim.
            The original package is kept; the result is Drdoom_SNES.sff.

Every output is read back and compared before it replaces the destination.

Usage: python3 tools/pack_edited_sprites.py [linfen] [drdoom]
"""
import os
import struct
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from make_linfen import pcx_rle, pcx_split  # noqa: E402
from sff import Sff  # noqa: E402

EDITED = os.path.join(ROOT, "work", "sprites_editados")
LINFEN = os.path.join(ROOT, "assets/characters/Chunli/xi_linfen.sff")
DOOM_SRC = os.path.join(ROOT, "assets/characters/Drdoom/Dr.Doom.sff")
DOOM_DST = os.path.join(ROOT, "assets/characters/Drdoom/Drdoom_SNES.sff")
DOOM_PAL = 1


def load(char):
    """{(group, number): (w, h, pixels)} and the palette of the edited art."""
    folder = os.path.join(EDITED, char, "indexed")
    cels, pal = {}, None
    for name in sorted(os.listdir(folder)):
        img = Image.open(os.path.join(folder, name))
        group, number = map(int, name[:-4].split("_"))
        cels[group, number] = (img.width, img.height, img.tobytes())
        this = (list(img.getpalette()) + [0] * 768)[:768]
        if pal not in (None, this):
            raise SystemExit(f"{char}/{name}: paleta diferente dos demais")
        pal = this
    return cels, pal


def check(src, dst, cels, own_pal=None):
    """Edited cels hold the new pixels, everything else is unchanged."""
    a, b = Sff(src), Sff(dst)
    assert len(a.sprites) == len(b.sprites)
    done = 0
    for x, y in zip(a.sprites, b.sprites):
        key = (x.group, x.number)
        assert key == (y.group, y.number)
        assert (x.w, x.h, x.ax, x.ay, x.palidx) == \
            (y.w, y.h, y.ax, y.ay, y.palidx), key
        new = cels.get(key)
        assert y.pix == (new[2] if new else x.pix), key
        done += new is not None
    for i, (p, q) in enumerate(zip(a.palettes, b.palettes)):
        assert p == q or i == own_pal, f"paleta {i}"
    assert done == len(cels), (done, len(cels))
    return done


def replace(data, src, dst, cels, own_pal=None):
    tmp = dst + ".tmp"
    with open(tmp, "wb") as f:
        f.write(data)
    done = check(src, tmp, cels, own_pal)
    os.replace(tmp, dst)
    print(f"{os.path.relpath(dst, ROOT)}: {done} quadros, "
          f"{len(data)} bytes, conferido")


def pack_linfen():
    cels, _ = load("li-fen")
    data = open(LINFEN, "rb").read()
    count, first = struct.unpack_from("<II", data, 0x14)
    out, ofs = bytearray(data[:first]), first
    for i in range(count):
        nxt, size = struct.unpack_from("<II", data, ofs)
        sub = bytearray(data[ofs:ofs + 32])
        blob = data[ofs + 32:ofs + 32 + size]
        new = cels.get(struct.unpack_from("<HH", sub, 12))
        if size and new:
            prefix, hdr, _n, tail = pcx_split(blob)
            bpl = struct.unpack_from("<H", hdr, 66)[0]
            blob = prefix + hdr + pcx_rle(new[2], new[0], new[1], bpl) + tail
        end = len(out) + 32 + len(blob)
        struct.pack_into("<II", sub, 0, end if i < count - 1 else 0,
                         len(blob))
        out += sub + blob
        ofs = nxt
    replace(out, LINFEN, LINFEN, cels)


def rle8(pix):
    """SFF v2 format 2: 0x40|run + value, or a bare byte."""
    out, i, n = bytearray(struct.pack("<I", len(pix))), 0, len(pix)
    while i < n:
        v, run = pix[i], 1
        while run < 63 and i + run < n and pix[i + run] == v:
            run += 1
        if run > 1 or v & 0xC0 == 0x40:
            out += bytes((0x40 | run, v))
        else:
            out.append(v)
        i += run
    return bytes(out)


def pack_doom():
    cels, pal = load("dr-doom")
    d = open(DOOM_SRC, "rb").read()
    spr_ofs, nspr, pal_ofs, npal, lofs, _llen, tofs, _tlen = \
        struct.unpack_from("<8I", d, 0x24)
    head = bytearray(d[:lofs])
    ldata = bytearray()

    for i in range(npal):
        o = pal_ofs + i * 16
        ofs, size = struct.unpack_from("<II", d, o + 8)
        if not size:
            continue
        raw = d[lofs + ofs:lofs + ofs + size]
        if i == DOOM_PAL:
            assert size == 1024
            raw = b"".join(bytes(pal[k:k + 3]) + raw[k // 3 * 4 + 3:][:1]
                           for k in range(0, 768, 3))
        struct.pack_into("<I", head, o + 8, len(ldata))
        ldata += raw
    for i in range(nspr):
        o = spr_ofs + i * 28
        key = struct.unpack_from("<hh", d, o)
        ofs, size, palidx, flags = struct.unpack_from("<IIHH", d, o + 16)
        if not size:
            continue
        base = tofs if flags & 1 else lofs
        raw = d[base + ofs:base + ofs + size]
        if key in cels:
            assert palidx == DOOM_PAL, key
            raw = rle8(cels[key][2])
            head[o + 14:o + 16] = bytes((2, 8))
        struct.pack_into("<IIHH", head, o + 16, len(ldata), len(raw),
                         palidx, flags & ~1)
        ldata += raw
    struct.pack_into("<4I", head, 0x34, lofs, len(ldata),
                     lofs + len(ldata), 0)
    replace(bytes(head) + bytes(ldata), DOOM_SRC, DOOM_DST, cels, DOOM_PAL)


if __name__ == "__main__":
    todo = sys.argv[1:] or ["linfen", "drdoom"]
    if "linfen" in todo:
        pack_linfen()
    if "drdoom" in todo:
        pack_doom()
