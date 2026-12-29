"""Black outline layer for the title-screen texts (BG3).

The credit and the version keep the fight HUD font exactly as it is
(menufont.chr, 8x8 glyphs drawn by MtStr); the PRESS prompt uses the arcade's
chrome 8x8 letters, the ones of its own INSERT COIN / PRESS START
(titlepress.chr, colours 4-11 of the same OBJ palette).  The glyphs fill 7x7 of their
cell, so their own outline is only on the right/bottom edge; a full ring
does not fit an 8x8 sprite.

This emits the ring as a *background* layer instead: for each line, the
glyphs' bodies are dilated by one pixel, cut into 8x8 2bpp tiles plus a
32x32 BG3 map, so the black ring sits behind the gold sprites.  The title
turns BG3 on with priority (BGMODE $09) only for this screen.

Lines: the PRESS prompt, the programming credit (bottom left) and the
project version (top right), read from the root VERSION file -- the one
place the version is kept; the title shows whatever it holds.

Outputs src/gen_menu/menufont.chr (the HUD font as 4bpp),
src/gen_menu/titlering.chr (ring tiles), src/gen_menu/titlepress.chr (prompt
glyphs) and src/gen_menu/titlering.inc (tile bases, the map placement, the
prompt's tiles and colours, the TitleVersion string and its position).

usage: python3 tools/build_title_text.py [gen_dir]
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MENUS = os.path.join(ROOT, "src/engine/menus.asm")
VERSION = os.path.join(ROOT, "VERSION")
GEN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "build/gen_fight")
HUD_INC = os.path.join(GEN, "hud.inc")
HUD_CHR = os.path.join(GEN, "hud.chr")
DST = os.path.join(ROOT, "src/gen_menu")

# the fight HUD font order (build_fight.ASCII_CHARSET), up to what we use
CHARSET = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.:!?'-/+>,"
PITCH, ROWS = 8, 9                   # 1 px ring + 7 px glyph + 1 px ring
RING = 1                             # BG3 palette colour 1 = black
BG2_MAP = 0x1400                     # word address of the 32x32 BG2 map
                                     # ($1C00 is the opening video's)
BG2_PAL = 4                          # CGRAM 64..79: unused by the title art
PRIO = 0x2000 | (BG2_PAL << 10)       # BG2 tile: priority + its own palette

# MtStr positions (x, y) of the glyphs; each ring sits 1 px up/left.
PRESS_XY = (48, 152)
PRESS_TILE = 64                      # OBJ tiles 64..: past the menu brackets
# The fix palette 1 of INSERT COIN, top to bottom: font value -> RGB.  They
# go to colours 4.. of the prompt's OBJ palette; 14 is the shadow (colour 1).
PRESS_PAL = {7: (247, 65, 0), 6: (255, 103, 0), 5: (255, 152, 0),
             4: (255, 182, 14), 3: (255, 217, 95), 2: (255, 233, 160),
             1: (255, 241, 203), 13: (255, 255, 255)}
PRESS_COLOR = {0: 0, 14: 1, **{v: 4 + i for i, v in enumerate(PRESS_PAL)}}
CREDIT_XY = (16, 206)
# version: top right, mirroring the credit's margins (16 px from the
# screen edge, its glyphs' last row 11 lines from the border).
VERSION_Y = 10
VERSION_RIGHT = 256 - 16


def write_menufont():
    """menufont.chr: a fonte do HUD em 4bpp que o MtStr desenha."""
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    from build_hud_arcade import menu_font
    with open(os.path.join(DST, "menufont.chr"), "wb") as f:
        f.write(menu_font(CHARSET))


def glyphs():
    """charset index -> 8x8 body mask from the fight HUD font."""
    data = open(HUD_CHR, "rb").read()
    out = []
    for n in range(len(CHARSET)):
        raw = data[n * 16:(n + 1) * 16]
        out.append([[(raw[y * 2] >> (7 - x) & 1) |
                     ((raw[y * 2 + 1] >> (7 - x) & 1) << 1) == 3
                     for x in range(8)] for y in range(8)])
    return out


def press_glyph(idx):
    """8x8 OBJ colours of a charset letter in the arcade's chrome font."""
    from PIL import Image
    font = Image.open(os.path.join(
        ROOT, "assets/arcade_hud/fontes/cromada_8x8.png")).load()
    n = ord(CHARSET[idx]) - 0x20
    return [[PRESS_COLOR[font[n % 16 * 8 + x, n // 16 * 8 + y]]
             for x in range(8)] for y in range(8)]


def read_strings():
    """(press, credit) as charset indices, read from the engine data."""
    inc = open(HUD_INC).read()
    m = re.search(r"StrStart:\s*\.db ([^\n]+)", inc)
    press = [int(v) for v in m.group(1).split(",")]
    menus = open(MENUS).read()
    m = re.search(r"TitleCredit2:\s*\.db ([^\n]+)", menus)
    credit = [int(v) for v in m.group(1).split(",")]
    assert press[0] == len(press) - 1 and credit[0] == len(credit) - 1
    return press[1:], credit[1:]


def read_version():
    """VERSION -> (text, charset indices)."""
    text = open(VERSION).read().strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", text):
        raise SystemExit(f"VERSION: {text!r} is not MAJOR.MINOR.PATCH")
    return text, [CHARSET.index(ch) for ch in text]


def dilated(idxs, g):
    """Ring bitmap: the glyph bodies grown by one pixel."""
    width = len(idxs) * PITCH + 2
    body = [[0] * width for _ in range(ROWS)]
    for i, ch in enumerate(idxs):
        ox = 1 + i * PITCH
        for y in range(8):
            for x in range(8):
                if g[ch][y][x]:
                    body[1 + y][ox + x] = 1
    out = [[0] * width for _ in range(ROWS)]
    for y in range(ROWS):
        for x in range(width):
            if body[y][x]:
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < ROWS and 0 <= xx < width:
                            out[yy][xx] = 1
    return out


def enc4(cell):
    """8x8 -> 4bpp tile, colour index 1 (black in BG palette 4)."""
    out = bytearray()
    for plane in range(4):
        for y in range(8):
            bits = 0
            for x in range(8):
                if cell[y][x] and plane == 0:
                    bits |= 1 << (7 - x)
            out.append(bits)
    return bytes(out)


def enc_obj(cell):
    """8x8 colour indices -> SNES 4bpp tile."""
    return bytes(sum((cell[y][x] >> p & 1) << (7 - x) for x in range(8))
                 for lo in (0, 2) for y in range(8) for p in (lo, lo + 1))


def main():
    write_menufont()
    g = glyphs()
    press_ids, credit_ids = read_strings()
    version, version_ids = read_version()
    version_xy = (VERSION_RIGHT - len(version_ids) * PITCH, VERSION_Y)
    lines = [(PRESS_XY, press_ids), (CREDIT_XY, credit_ids),
             (version_xy, version_ids)]
    letters = sorted(set(press_ids))             # the space is a blank tile
    chrome = {i: press_glyph(i) for i in letters}
    bodies = {i: [[v > 1 for v in row] for row in c]
              for i, c in chrome.items()}
    imgs = [dilated(ids, bodies if ids is press_ids else g)
            for _, ids in lines]
    with open(os.path.join(DST, "titlepress.chr"), "wb") as f:
        f.write(b"".join(enc_obj(chrome[i]) for i in letters))

    tiles = bytearray()
    table = [[0] * 32 for _ in range(32)]        # 32x32 BG3 map words
    placed = []
    for ((gx, gy), _), img in zip(lines, imgs):
        rx, ry = gx - 1, gy - 1
        cx, px = divmod(rx, 8)
        cy, py = divmod(ry, 8)
        cols = (px + len(img[0]) + 7) // 8
        base = len(tiles) // 16
        grid = [[0] * (cols * 8) for _ in range(16)]
        for y in range(ROWS):
            for x in range(len(img[0])):
                grid[py + y][px + x] = img[y][x]
        for trow in range(2):
            for tcol in range(cols):
                cell = [grid[trow * 8 + y][tcol * 8:tcol * 8 + 8]
                        for y in range(8)]
                if any(any(r) for r in cell):
                    table[cy + trow][cx + tcol] = PRIO | (base + trow * cols
                                                           + tcol)
                tiles += enc4(cell)
        placed.append((cx, cy, cols))

    open(os.path.join(DST, "titlering.chr"), "wb").write(bytes(tiles))
    inc = ["; generated by tools/build_title_text.py -- do not edit",
           f".DEFINE TITLE_RING_TILES {len(tiles) // 32}",
           f"; project version, from VERSION: {version}",
           # plain assignments: menucore.asm (in fight.asm) uses them before
           # menus.asm includes this file, and WLA resolves these late
           f"TITLE_VERSION_X = {version_xy[0]}",
           f"TITLE_VERSION_Y = {version_xy[1]}",
           "TitleVersion: .db " + ",".join(str(v) for v in
                                           [len(version_ids)] + version_ids),
           "; PRESS prompt: OBJ tiles and colours 4-11 (RGB555)",
           f".DEFINE TITLE_PRESS_TILE {PRESS_TILE}",
           "TitlePress: .db " + ",".join(str(v) for v in [len(press_ids)] + [
               PRESS_TILE + letters.index(i) for i in press_ids]),
           "TitlePressPal: .dw " + ",".join(
               f"${r >> 3 | g_ >> 3 << 5 | b >> 3 << 10:04X}"
               for r, g_, b in PRESS_PAL.values()),
           "TitlePressPal_End:",
           "TitleRingMap:"]
    for row in table:
        inc.append("    .dw " + ",".join(f"${w:04X}" for w in row))
    open(os.path.join(DST, "titlering.inc"), "w").write("\n".join(inc) + "\n")
    print(f"title ring: {len(tiles) // 32} tiles, press at {placed[0]}, "
          f"credit at {placed[1]}, version {version} at {placed[2]}")


if __name__ == "__main__":
    main()
