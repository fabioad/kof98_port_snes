"""MODE SELECT -> src/gen_menu/modes.tiles / modes.map / modes.pal.

The stone backdrop (assets/ui/modes_bg.png, 256x224, no lettering) with the
menu written in the arcade 8x16 font (assets/arcade_hud/fontes), 1:1.  4bpp
tiles, 32x28 map, four 7-row bands of 15 colours, like the title screen.
The cursor columns that hug each line are in menus.asm (MenuCurXl/Xr).
"""
import os
import struct

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DST = os.path.join(ROOT, "src/gen_menu")
BACK = os.path.join(ROOT, "assets/ui/modes_bg.png")
FONT = os.path.join(ROOT, "assets/arcade_hud/fontes/cromada_8x16.png")

LINES = [("MODE SELECT", 22)] + [(t, 50 + 20 * i) for i, t in enumerate((
    "SINGLE PLAY", "SINGLE VS", "TEAM PLAY", "TEAM VS", "SURVIVOR",
    "PRACTICE", "OPTIONS", "EXIT"))]
BLACK, LIGHT, DEEP = (0, 0, 0), (255, 241, 152), (255, 140, 14)
SHADES = 5                       # gold steps kept from the font's gradient
OUTLINE = 14                     # font indices from here up are the outline


def gold(v):
    """Font index 1 (light, bottom) .. 13 (deep, top) -> colour."""
    k = round((v - 1) / 12 * (SHADES - 1)) / (SHADES - 1)
    return tuple(round(a + (b - a) * k) for a, b in zip(LIGHT, DEEP))


GOLDS = sorted({gold(v) for v in range(1, OUTLINE)})


def letters():
    """{(x, y): colour} of every lettering pixel, outline included."""
    sheet = Image.open(FONT)
    px, out = sheet.load(), {}
    for text, y0 in LINES:
        x0 = 128 - 4 * len(text)
        for i, ch in enumerate(text):
            n = ord(ch) - 0x20
            for y in range(16):
                for x in range(8):
                    v = px[n % 16 * 8 + x, n // 16 * 16 + y]
                    if v:
                        out[x0 + i * 8 + x, y0 + y] = \
                            BLACK if v >= OUTLINE else gold(v)
    return out


def bgr(c):
    return c[0] >> 3 | c[1] >> 3 << 5 | c[2] >> 3 << 10


def tile4(cell):
    out = bytearray()
    for lo in (0, 2):
        for row in cell:
            for p in (lo, lo + 1):
                out.append(sum((v >> p & 1) << (7 - x)
                               for x, v in enumerate(row)))
    return bytes(out)


def main():
    back = Image.open(BACK).convert("RGB")
    text = letters()
    tiles, seen, words, pals = bytearray(32), {bytes(32): 0}, [], b""
    fixed = [BLACK] + GOLDS
    for band in range(4):
        crop = back.crop((0, band * 56, 256, band * 56 + 56))
        q = crop.quantize(colors=15 - len(fixed), method=Image.MEDIANCUT,
                          dither=Image.NONE)
        raw = q.getpalette()
        stone = [tuple(raw[i * 3:i * 3 + 3])
                 for i in range(15 - len(fixed)) if i * 3 + 2 < len(raw)]
        pal = fixed + stone + [BLACK] * (15 - len(fixed) - len(stone))
        pals += b"".join(struct.pack("<H", bgr(c)) for c in pal)
        px, cp = q.load(), crop.load()
        for ty in range(7):
            for tx in range(32):
                cell = []
                for y in range(ty * 8, ty * 8 + 8):
                    row = []
                    for x in range(tx * 8, tx * 8 + 8):
                        c = text.get((x, band * 56 + y))
                        row.append(1 + pal.index(c) if c else
                                   0 if cp[x, y] == BLACK else
                                   1 + len(fixed) + px[x, y])
                    cell.append(row)
                raw_tile = tile4(cell)
                if raw_tile not in seen:
                    seen[raw_tile] = len(tiles) // 32
                    tiles += raw_tile
                words.append(band << 10 | seen[raw_tile])
    if len(tiles) // 32 > 1024:
        raise SystemExit(f"modes: {len(tiles) // 32} tiles, max 1024")
    for ext, data in (("tiles", bytes(tiles)), ("pal", pals),
                      ("map", struct.pack(f"<{len(words)}H", *words))):
        with open(os.path.join(DST, "modes." + ext), "wb") as f:
            f.write(data)
    print(f"modes: {len(tiles) // 32} tiles")


if __name__ == "__main__":
    main()
