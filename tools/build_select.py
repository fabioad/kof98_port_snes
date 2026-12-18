#!/usr/bin/env python3
"""build_select.py — KOF98 character-select assets for the SNES build.

Sources (assets/kof98data):
  Select.sff  bg anim frame 0,44 = original 39-cell geometry
  system.sff  160,0 P1 cursor / 170,0 P2 cursor / 161 done
  <Char>.sff  9000,0 = 25x25 cell icon

Emits (src/gen_menu):
  select.chr   4bpp tiles: art + occupied-cell patches
  select.map   32x32 word map for BG1 (word $1800): art + cell portraits
  select.pal   8 BG palettes x16: 0 art, 1-7 grouped icon palettes
  selobj.chr   OBJ tiles: ring cursor 8 + fill 1 (menufont stays separate)
  selobj.pal   OBJ pals: 0 white font, 1 yellow, 2 P1 blue, 3 P2 red
  seldata.inc  geometry + cell->char map + movement neighbor table
               (char ids kept in CharSelTab order)

Grid is data-driven: ROSTER below maps char -> cell index; adding fighters
later only needs a new entry (cells not in ROSTER render as empty boxes).
The big portrait windows were dropped for the 41-char roster: their area
became NEW_CELLS below, and BG pals 1-7 (freed by the faces) now hold one
shared palette per ~6-char group so icons keep decent color depth.
"""
import io
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from asset_paths import resolve as resolve_asset
from sff import Sff, tiles4bpp  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KOF = os.path.join(ROOT, "assets", "kof98data")
CHARS = os.path.join(ROOT, "assets", "characters")
DST = os.path.join(ROOT, "src", "gen_menu")

# char id order must match CharSelTab in fight.asm:
#   0-13 original visible roster, 14 hidden Omega Rugal (L+R on the rugal
#   cell -> mirrors cell 37, no icon of its own), 15+ the mass MSU
#   import in NEW_CHARS order.  Entry = (sff, cell[, hidden]).
from newroster import NEW_CHARS            # noqa: E402


def _nsff(key):
    return NEW_CHARS[key]["sff"].split("assets/characters/", 1)[1]


ROSTER = [
    ("Kyo-KOF98/Kyo.sff",            3),   # 0  KYO    mid row0 col0
    ("Iori-KOF98/Iori.sff",          6),   # 1  IORI   right row0 col0
    ("Shingo-KOF98/Shingo.sff",      36),  # 2  SHINGO bottom row left
    ("Rugal-KOF98/OmegaRugal.sff",   38),  # 3  RUGAL  bottom row right
    ("Saisyu-KOF98/Saisyu.sff",      12),  # 4  SAISYU mid row1 col0
    ("Heidern-KOF98/Heidern.sff",    13),  # 5  HEIDERN mid row1 col1
    ("Takuma-KOF98/Takuma.sff",      14),  # 6  TAKUMA mid row1 col2
    ("Clark-KOF98/Clark.sff",        15),  # 7  CLARK  right row1 col0
    ("Ralf-KOF98/ralf.sff",          16),  # 8  RALF   right row1 col1
    ("Leona-KOF98/98Leona.sff",      17),  # 9  LEONA  right row1 col2
    ("Mature-KOF98/Mature.sff",      7),   # 10 MATURE right row0 col1
    ("Vice-KOF98/Vice.sff",          8),   # 11 VICE   right row0 col2
    ("Benimaru-KOF98/Benimaru.sff",  4),   # 12 BENIMARU mid row0 col1
    ("Daimon-KOF98/Daimon.sff",      5),   # 13 DAIMON mid row0 col2
    ("Rugal-KOF98/OmegaRugal.sff",   38, True),  # 14 hidden O.RUGAL
    # --- mass MSU import (ids 15-42, NEW_CHARS order) ---
    (_nsff("terry"),                 0),   # 15 TERRY   left row0
    (_nsff("andy"),                  1),   # 16 ANDY
    (_nsff("joe"),                   2),   # 17 JOE
    (_nsff("ryo"),                   9),   # 18 RYO     left row1
    (_nsff("robert"),                10),  # 19 ROBERT
    (_nsff("yuri"),                  11),  # 20 YURI    right of ROBERT
    (_nsff("athena"),                18),  # 21 ATHENA  row2 left
    (_nsff("kensou"),                19),  # 22 KENSOU
    (_nsff("chin"),                  20),  # 23 CHIN
    (_nsff("king"),                  21),  # 24 KING    row2 mid
    (_nsff("mai"),                   22),  # 25 MAI
    (_nsff("chizuru"),               23),  # 26 CHIZURU
    (_nsff("kim"),                   24),  # 27 KIM     row2 right
    (_nsff("chang"),                 25),  # 28 CHANG
    (_nsff("choi"),                  26),  # 29 CHOI
    (_nsff("yashiro"),               27),  # 30 YASHIRO row3 left
    (_nsff("shermie"),               28),  # 31 SHERMIE
    (_nsff("chris"),                 29),  # 32 CHRIS
    (_nsff("yamazaki"),              30),  # 33 YAMAZAKI row3 mid
    (_nsff("mary"),                  31),  # 34 MARY
    (_nsff("billy"),                 32),  # 35 BILLY
    (_nsff("lucky"),                 33),  # 36 LUCKY   row3 right
    (_nsff("heavyd"),                34),  # 37 HEAVY-D
    (_nsff("brian"),                 35),  # 38 BRIAN
    (_nsff("geese"),                 39),  # 39 GEESE   boss window L
    (_nsff("krauser"),               40),  # 40 KRAUSER
    (_nsff("mrbig"),                 41),  # 41 MR.BIG
    (_nsff("eiji"),                  37),  # 42 EIJI    next to Shingo
    (_nsff("vega"),                  42),  # 43 VEGA    beside Mr. Big
    (_nsff("ryu"),                   43),  # 44 RYU     lower-right top-left
    (_nsff("ken"),                   44),  # 45 KEN
    (_nsff("chunli"),                45),  # 46 CHUN-LI
    (_nsff("sakura"),                46),  # 47 SAKURA  lower-right bottom-right
    (_nsff("kasumi"),                47),  # new row below Shingo/Rugal/Eiji
    (_nsff("duckking"),              48),
    (_nsff("yuki"),                  49),
    # Dr. Doom: hidden select on the M. Bison/Vega cell (L+R); no grid icon,
    # so the cursor keeps using Vega's cell.  This is the last entry generated
    # from ROSTER before the Kyo EX clones, matching newroster.py's order.
    (_nsff("drdoom"),                42, True),
    # hidden Kyo EX variants (ids 52/53): L/R on the Kyo cell; they borrow
    # Kyo's cell for SelChrCell so returning from a fight re-seeds there.
    (_nsff("kyonests"),               3, True),
    (_nsff("kyoash"),                 3, True),
    ("../robert_mrkarate/MrKarate-KOF98/MrKarate.sff", 10, True),
    # GTA tribute trio in CharSelTab/NEW_CHARS order (ids 54-56), on the
    # new row directly above Shingo/Rugal/Eiji.
    (_nsff("jason"),                 50),
    (_nsff("john"),                  51),
    (_nsff("lucia"),                 52),
    (_nsff("cj"),                    51, True),  # L+R on John; no grid icon
    # Li-Fen (id 58): hidden Chun-Li alternate.  L+R on the Chun-Li cell;
    # borrows cell 45 for the cursor and ships her own portrait art.
    (_nsff("linfen"),                45, True),
    # Sakura clássica (id 59): roupa original do KOF98.  L+R na célula da
    # Sakura (a padrão usa a roupa SFV); usa a célula 46 para o cursor.
    (_nsff("sakuraclassic"),         46, True),
    # Formas Orochi (KOF '97/'98/'2002UM): L na célula de Chris, Shermie e
    # Yashiro; L+R na célula do Chris seleciona o Orochi.  Sem ícone próprio,
    # todos usam a célula da forma base para o cursor.
    (_nsff("orochichris"),           29, True),
    (_nsff("orochishermie"),         28, True),
    (_nsff("orochiyashiro"),         27, True),
    (_nsff("orochi"),                29, True),
]

if os.environ.get("KOF_BASE4"):        # 8 MiB fallback: original roster
    ROSTER = ROSTER[:4]

BG_FRAME = (0, 44)          # final bg anim frame (cells + beams + bar)
CUR_P1 = (160, 0)           # active cursor sprites in system.sff
CUR_P2 = (170, 0)
CELL_BG = (150, 0)
ICON_SPR = (9000, 0)        # cell icon in each char sff

# extra cell rects (x0,y0,x1,y1) drawn where the two portrait windows
# used to live: 2x2 cells at the left and right window footprints.
NEW_CELLS = [(8, 143, 27, 165), (30, 143, 49, 165),
             (8, 168, 27, 190), (30, 168, 49, 190),
             (206, 143, 225, 165), (228, 143, 247, 165),
             (206, 168, 225, 190), (228, 168, 247, 190),
             # release 1.1.2: a new row directly below Shingo/Rugal/Eiji,
             # aligned with the top row cells (x=96/118/140) and with the
             # existing bottom-row cells (y=168-190).
             (96, 168, 115, 190), (118, 168, 137, 190),
             (140, 168, 159, 190),
             # GTA trio: a matching row directly ABOVE Shingo/Rugal/Eiji,
             # same three columns and the same 25 px row pitch (displayed
             # y=116, between the 9x4 block at y=90 and the bottom row).
             (96, 118, 115, 140), (118, 118, 137, 140),
             (140, 118, 159, 140)]

# name/CPU-tag anchors (8px tile coords), kept from the face windows so
# the OBJ name row still reads "left side = P1, right side = P2".
FACE_L = 1                  # left anchor col (x8)
FACE_R = 25                 # right anchor col (x200)
FACE_ROW = 17               # CPU tag row (y136)
NAME_Y = 200                # 8px glyphs centered in the y194..212 name plates
CUR_SIZE = 24               # cursor ring px (3x3 tiles minus center)


def sprite_rgb(sff, group, number):
    """v2 PNG payload (4-byte prefix) -> PIL RGBA, honoring sff palette
    for already-indexed sprites."""
    sp = sff.get(group, number)
    if sp is None:
        raise ValueError(f"sprite {group},{number} not in {sff}")
    # true links (size==0) may resolve to a PNG payload sprite: chase the
    # link so the PNG fallback below reads the source sprite's data
    while sp.pix is None and getattr(sp, "size", 1) == 0 \
            and sp.link < len(sff.sprites):
        sp = sff.sprites[sp.link]
    if sp.pix is not None:
        im = Image.new("P", (sp.w, sp.h))
        im.putdata(sp.pix)
        pal = sff.palettes[sp.palidx] if sp.palidx is not None else None
        if pal:
            im.putpalette([c for rgb in pal for c in rgb]
                          + [0] * (768 - len(pal) * 3))
        im = im.convert("RGBA")
        # index 0 is the transparent color in mugen sprites
        if pal:
            px = im.load()
            for y in range(im.height):
                for x in range(im.width):
                    r, g, b, a = px[x, y]
                    if a == 255 and sp.pix[y * sp.w + x] == 0:
                        px[x, y] = (r, g, b, 0)
        return im, (sp.ax, sp.ay)
    # truecolor png payload
    import struct as st
    d = sff.data
    spr_ofs, nspr, _pal_ofs, _npal, lofs, _d1, tofs = st.unpack_from(
        "<7I", d, 0x24)
    for i in range(nspr):
        o = spr_ofs + i * 28
        (g, n, w, h, ax, ay, _link, _fmt, _dep, ofs, siz, _pi, fl) = \
            st.unpack_from("<hhHHhhHBBIIHH", d, o)
        if (g, n) == (sp.group, sp.number):
            base = tofs if fl & 1 else lofs
            raw = d[base + ofs: base + ofs + siz]
            if raw[:4] != b"\x89PNG":
                raw = raw[4:]
            return Image.open(io.BytesIO(raw)).convert("RGBA"), (ax, ay)
    raise ValueError(f"sprite {group},{number} payload not found")


def quant(img, colors):
    """img RGB -> (palette list[(r,g,b)] <=colors, index list row-major)."""
    q = img.quantize(colors=colors, method=Image.MEDIANCUT,
                     dither=Image.NONE)
    pal = [tuple(q.getpalette()[i * 3:i * 3 + 3])
           for i in range(colors)]
    return pal, list(q.getdata())


def find_cells(bg):
    """orange boxes -> [(x0,y0,x1,y1)] sorted row-major."""
    px = bg.load()
    seen = set()
    boxes = []
    for y in range(bg.height):
        for x in range(bg.width):
            if (x, y) in seen:
                continue
            p = px[x, y]
            if not (p[0] > 200 and 100 < p[1] < 200 and p[2] < 80):
                continue
            stack, xs, ys = [(x, y)], [], []
            seen.add((x, y))
            while stack:
                a, b = stack.pop()
                xs.append(a)
                ys.append(b)
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = a + dx, b + dy
                    if (0 <= nx < bg.width and 0 <= ny < bg.height
                            and (nx, ny) not in seen):
                        q = px[nx, ny]
                        if q[0] > 200 and 100 < q[1] < 200 and q[2] < 80:
                            seen.add((nx, ny))
                            stack.append((nx, ny))
            if len(xs) > 40:
                boxes.append((min(xs), min(ys), max(xs), max(ys)))
    boxes.sort(key=lambda b: (b[1] // 16, b[0]))
    return boxes


def enc4(tile_pix):
    return tiles4bpp(tile_pix, 8, 8)[0]


def _fnt_glyphs(path):
    """Minimal MUGEN FNT v1 reader for the static select-screen labels."""
    d = open(path, 'rb').read()
    pcxstart, pcxsize, txtstart, txtsize = struct.unpack_from("<4I", d, 16)
    pimg = Image.open(io.BytesIO(d[pcxstart:pcxstart + pcxsize]))
    bgidx = pimg.getpixel((0, 0))
    bgcol = tuple(pimg.getpalette()[bgidx * 3:bgidx * 3 + 3])
    strip = pimg.convert('RGBA')
    sect = d[txtstart:txtstart + txtsize].decode('ascii', errors='replace')
    glyphs = {}
    for line in sect.splitlines():
        parts = line.split()
        if len(parts) == 3 and len(parts[0]) == 1 and \
                parts[1].isdigit() and parts[2].isdigit():
            ch, x, w = parts[0], int(parts[1]), int(parts[2])
            g = strip.crop((x, 0, x + w, strip.height))
            px = g.load()
            for yy in range(g.height):
                for xx in range(g.width):
                    if px[xx, yy][:3] == bgcol:
                        px[xx, yy] = (0, 0, 0, 0)
            glyphs[ch] = g
    return glyphs


def draw_centered(img, glyphs, text, cx, y, color, outline=(2, 6, 20)):
    """Bake a one-line label into the select background art."""
    widths = [glyphs[c].width if c in glyphs else 8 for c in text]
    x = cx - (sum(widths) - 1) // 2
    for ch, w in zip(text, widths):
        g = glyphs.get(ch)
        if g is not None:
            mask = g.split()[3]
            if outline is not None:
                for oy, ox in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    img.paste(outline, (x + ox, y + oy), mask)
            img.paste(color, (x, y), mask)
        x += w



class TileSet:
    """dedup pool of 4bpp tiles; append() -> tile index."""
    def __init__(self):
        self.lut = {}
        self.tiles = []

    def append(self, pix8x8):
        enc = enc4(pix8x8)
        if enc not in self.lut:
            self.lut[enc] = len(self.tiles)
            self.tiles.append(enc)
        return self.lut[enc]

    def blob(self):
        return b"".join(self.tiles)


def clean_icon(icon):
    """Drop the solid near-black backdrop of large (50x50) kofa icons.

    Those portraits are stored as an opaque black square; pasted straight
    into a select cell they read as a black box around the face.  Flood-fill
    only the near-black region connected to the border (so dark hair or
    outlines inside the portrait survive), then crop to the remaining
    content so the face fills the cell like the hand-cropped 25x25 icons.
    """
    if icon.width <= 32 and icon.height <= 32:
        return icon
    from collections import deque
    icon = icon.convert("RGBA")
    w, h = icon.size
    px = icon.load()

    def backdrop(c):
        return c[3] > 0 and c[0] + c[1] + c[2] <= 42

    queue = deque()
    for x in range(w):
        for y in (0, h - 1):
            if backdrop(px[x, y]):
                queue.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if backdrop(px[x, y]):
                queue.append((x, y))
    seen = set()
    while queue:
        x, y = queue.popleft()
        if (x, y) in seen:
            continue
        seen.add((x, y))
        c = px[x, y]
        if not backdrop(c):
            continue
        px[x, y] = (c[0], c[1], c[2], 0)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen:
                queue.append((nx, ny))
    bbox = icon.getbbox()
    return icon.crop(bbox) if bbox else icon


def icon_rgba(sff, key=ICON_SPR):
    """Select/HUD cell icon with the black-square backdrop removed."""
    icon, _ = sprite_rgb(sff, *key)
    return clean_icon(icon)


def region_tiles(img, tileset, base_tile=0):
    """img WxH (multiple of 8) -> (mapwords list row-major via tileset)."""
    w, h = img.size
    out = []
    for ty in range(h // 8):
        for tx in range(w // 8):
            px = [img.getpixel((tx * 8 + x, ty * 8 + y))
                  for y in range(8) for x in range(8)]
            out.append(tileset.append(px))
    return out


# Every icon palette shares these colors. A SNES palette applies to the
# entire 8x8 tile, including the background beside a portrait.
CELL_COLORS = [(255, 255, 255), (245, 150, 10),
               (16, 40, 136), (120, 16, 24), (112, 112, 176)]
ICON_FIRST = 1 + len(CELL_COLORS)
ICON_COLORS = 15 - len(CELL_COLORS)


# BG1 is transparent wherever the art shows this key; BG2 scrolls beneath.
BG_KEY = (255, 0, 255)
# pal0 idx 1-5 for the static BG1 art: cell frame/fill + label colors.
ART_COLORS = CELL_COLORS[:2] + [(255, 238, 170), (2, 6, 20), (230, 180, 40)]
# pal0 idx 6-15 (and CGRAM 0, the backdrop) hold the scrolling pattern.
SELBG_SRC = os.path.join(KOF, "select_bg_arcade.png")
SELBG_FIRST = 1 + len(ART_COLORS)
SELBG_GRAD = 8                # gradient shades, incl. the black at idx 0
SELBG_LETTER = 16 - SELBG_FIRST - (SELBG_GRAD - 1)


def scroll_background():
    """Arcade select backdrop (MAME capture, one 320x128 vertical period).

    Returns (colors, idx): colors[0] is the backdrop/CGRAM 0 black, the rest
    go to pal0 from SELBG_FIRST; idx is a 128x256 list of pal0 indices.
    The centre 256 columns are kept 1:1 so the outlines stay crisp. The
    arcade gradient is a two-row dither of ~29 shades; it is re-dithered
    here with eight anchors (Bayer 4x4) and the letter outlines are reduced
    to three colors.
    """
    src = Image.open(SELBG_SRC).convert("RGB")
    sw, sh = src.size
    x0 = (sw - 256) // 2
    px = src.load()
    rows = [[px[x0 + x, y] for x in range(256)] for y in range(sh)]
    # rows 30/31 are letter-free; the gradient repeats every two rows
    g2 = (rows[30], rows[31])
    grad = [tuple((a[c] + b[c]) / 2 for c in range(3))
            for a, b in zip(*g2)]
    letter = [[rows[y][x] != g2[y % 2][x] for x in range(256)]
              for y in range(sh)]

    def dist(a, b):
        return sum((a[c] - b[c]) ** 2 for c in range(3)) ** 0.5

    # arc length along the gradient; anchors spaced evenly on both sides
    # of the darkest column so the black centre survives exactly
    arc = [0.0]
    for x in range(1, 256):
        arc.append(arc[-1] + dist(grad[x - 1], grad[x]))
    xdark = min(range(256), key=lambda x: sum(grad[x]))
    nb = SELBG_GRAD // 2                      # blue side anchors (excl. black)
    nr = SELBG_GRAD - 1 - nb
    pos = ([arc[xdark] * i / nb for i in range(nb)] + [arc[xdark]]
           + [arc[xdark] + (arc[-1] - arc[xdark]) * i / nr
              for i in range(1, nr + 1)])
    anchors = [grad[min(range(256), key=lambda x: abs(arc[x] - p))]
               for p in pos]
    bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

    # letters: plain k-means over the outline pixels
    lp = [rows[y][x] for y in range(sh) for x in range(256) if letter[y][x]]
    cent = [lp[i * len(lp) // SELBG_LETTER] for i in range(SELBG_LETTER)]
    for _ in range(40):
        acc = [[0, 0, 0, 0] for _ in cent]
        for p in lp:
            k = min(range(len(cent)), key=lambda i: dist(p, cent[i]))
            for c in range(3):
                acc[k][c] += p[c]
            acc[k][3] += 1
        cent = [tuple(a[c] / a[3] for c in range(3)) if a[3] else cent[i]
                for i, a in enumerate(acc)]

    # palette slots: anchor `xdark` -> 0, other anchors, then letters
    order = [nb] + [i for i in range(SELBG_GRAD) if i != nb]
    slot = {a: (0 if j == 0 else SELBG_FIRST + j - 1)
            for j, a in enumerate(order)}
    colors = [tuple(round(v) for v in anchors[a]) for a in order]
    colors += [tuple(round(v) for v in c) for c in cent]
    idx = []
    for y in range(sh):
        out = []
        for x in range(256):
            if letter[y][x]:
                k = min(range(len(cent)),
                        key=lambda i: dist(rows[y][x], cent[i]))
                out.append(SELBG_FIRST + SELBG_GRAD - 1 + k)
                continue
            p = arc[x]
            k = max(i for i in range(SELBG_GRAD - 1) if pos[i] <= p) \
                if p < pos[-1] else SELBG_GRAD - 2
            t = (p - pos[k]) / (pos[k + 1] - pos[k])
            hi = t * 16 > bayer[y % 4][x % 4] + 0.5
            out.append(slot[k + 1 if hi else k])
        idx.append(out)
    return colors, idx


def main():
    os.makedirs(DST, exist_ok=True)
    sel_sff = Sff(os.path.join(KOF, "Select.sff"))
    sys_sff = Sff(os.path.join(KOF, "system.sff"))

    # ---- background: final anim frame, downscaled to the SNES screen ----
    bg640, _ = sprite_rgb(sel_sff, *BG_FRAME)
    bg = bg640.convert("RGB").resize((256, 224), Image.LANCZOS)

    # cells detected on the bare frame, plus the rects freed by removing
    # the portrait windows (NEW_CELLS) appended as cells 39+
    cells = find_cells(bg) + NEW_CELLS
    assert len(cells) == 39 + len(NEW_CELLS), \
        f"expected 39+{len(NEW_CELLS)} cells, got {len(cells)}"

    # ROSTER entries may carry a 3rd "hidden" element (Omega Rugal): it
    # owns no icon and simply borrows its mirror cell for SelChrCell.
    vis = [(cid, e[1]) for cid, e in enumerate(ROSTER) if len(e) == 2]

    # ---- occupied-cell faces: char icon composited inside the box ----
    faces_px = {}   # charid -> RGBA icon sized to the detected box
    for cid, cell in vis:
        sff_rel = ROSTER[cid][0]
        csff = Sff(resolve_asset(ROOT, os.path.join("assets", "characters", sff_rel)))
        icon = icon_rgba(csff)
        box = cells[cell]
        iw, ih = box[2] - box[0] - 1, box[3] - box[1] - 1
        # Preserve the portrait's aspect ratio and center it in the cell's
        # usable area. The newly added portraits have different source
        # bounds (Mr. Big is one pixel narrower), so stretching each sprite
        # to fill the box makes their faces appear uneven.
        scale = min(iw / icon.width, ih / icon.height)
        fw = max(1, min(iw, round(icon.width * scale)))
        fh = max(1, min(ih, round(icon.height * scale)))
        face = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))
        face.alpha_composite(icon.resize((fw, fh), Image.Resampling.NEAREST),
                             ((iw - fw) // 2, (ih - fh) // 2))
        faces_px[cid] = face

    # Draw native one-pixel frames; rescaling the cell sprite blurred borders.
    bgi = Image.new("RGB", (256, 224), BG_KEY)
    dr = ImageDraw.Draw(bgi)
    for box in cells:
        dr.rectangle(box, fill=CELL_COLORS[1], outline=CELL_COLORS[0], width=1)
    for cid, cell in vis:
        box = cells[cell]
        bgi.paste(faces_px[cid], (box[0] + 1, box[1] + 1), faces_px[cid])

    # ---- static arcade-style labels ------------------------------------
    # The title is baked into the BG1 art so the fight bank does not grow
    # for text that never changes.
    glyphs = _fnt_glyphs(os.path.join(KOF, "Custom_Font", "Stage.fnt"))
    glyphs = {ch: g.resize((max(1, round(g.width * 0.5)),
                             max(1, round(g.height * 0.5))),
                            Image.Resampling.NEAREST)
              for ch, g in glyphs.items()}
    draw_centered(bgi, glyphs, "PLAYER SELECT", 128, 199,
                  (255, 238, 170), (2, 6, 20))
    # Thin gold frames around the two bottom name plates.  Static art only;
    # the runtime names are drawn as OBJ text inside these frames.
    dr = ImageDraw.Draw(bgi)
    for x0, x1 in ((4, 76), (180, 252)):
        dr.rectangle([x0, 194, x1, 212], outline=(230, 180, 40))

    # ---- palettes ------------------------------------------------------
    # pal0: static art colors at idx 1-5, the scrolling BG2 pattern after.
    sbg_colors, sbg_idx = scroll_background()
    art_pal = ART_COLORS + sbg_colors[1:]
    assert len(art_pal) == 15, len(art_pal)

    # icon pals: pals 1-7 (all free now that the face windows are gone)
    # groups are about six chars. Keep the final five portraits together so
    # Geese, Krauser, Mr. Big and Eiji share enough colors to remain legible.
    # Border colors stay pinned at idx
    # 1-5 so boundary tiles read the same no matter the pal bits.
    group_of = {}                    # charid -> palette index 1..7
    pals = [art_pal]
    cell_palidx = {}
    GRP = 6
    if len(vis) == 53:
        # GTA trio roster: seven balanced icon palettes; the three new
        # portraits join the front groups so no palette carries an
        # oversized sheet.
        sizes = [8, 8, 8, 7, 7, 8, 7]
        palette_chunks, start = [], 0
        for size in sizes:
            palette_chunks.append(vis[start:start + size])
            start += size
    elif len(vis) == 50:
        # 1.1.2 roster: keep the first five groups unchanged and let the
        # newcomers share the final two palettes.
        sizes = [7, 7, 7, 7, 7, 8, 7]
        palette_chunks, start = [], 0
        for size in sizes:
            palette_chunks.append(vis[start:start + size])
            start += size
    elif len(vis) == 47:
        # Balance the seven SNES icon palettes. The lower-right fighters
        # share one palette group without overloading it with the old final
        # ten portraits.
        sizes = [7, 7, 7, 7, 7, 5, 7]
        palette_chunks, start = [], 0
        for size in sizes:
            palette_chunks.append(vis[start:start + size])
            start += size
    elif len(vis) > 36:
        # The last thirteen imported faces include the portraits with
        # distinctive palettes. Give the final group six faces, moving Heavy-D
        # into the preceding group instead of quantizing all six together.
        palette_chunks = ([vis[i:i + GRP] for i in range(0, 30, GRP)]
                          + [vis[30:37], vis[37:]])
    else:
        palette_chunks = [vis[i:i + GRP]
                          for i in range(0, len(vis), GRP)]
    for pidx, chunk in enumerate(palette_chunks, start=1):
        mw = max(faces_px[cid].width for cid, _cell in chunk)
        sheet = Image.new("RGB", (mw, sum(faces_px[cid].height
                                          for cid, _cell in chunk)))
        yoff, spans = 0, []
        for cid, _cell in chunk:
            im = faces_px[cid].convert("RGB")
            sheet.paste(im, (0, yoff))
            spans.append((cid, yoff, im.width, im.height))
            yoff += im.height
        spal, sidx = quant(sheet, ICON_COLORS)
        pals.append(CELL_COLORS + spal)
        for cid, oy, iw, ih in spans:
            group_of[cid] = pidx
            cell_palidx[cid] = [sidx[(oy + r) * mw + c] + ICON_FIRST
                                for r in range(ih) for c in range(iw)]
    while len(pals) < 8:
        pals.append([(0, 0, 0)] * 15)

    # ---- ARCADE select variant: hide everything not in the KOF98 arcade ----
    # Char ids >= ARCADE_GUEST_ID (Geese, Krauser, Mr. Big, Eiji and every
    # guest/extra) and empty cells keep their boxes transparent in ARCADE
    # mode so the scrolling BG2 backdrop shows through.  Must match
    # ARCADE_GUEST_ID in src/engine/menucore.asm.
    ARCADE_GUEST_ID = 39
    cell_chr = {cell: cid for cid, cell in vis}
    bga = Image.new("RGB", (256, 224), BG_KEY)
    dra = ImageDraw.Draw(bga)
    # Eiji's cell (between Shingo and Rugal) becomes the arcade "?" random
    # select box.  Must match ARCADE_RANDOM_CHR in src/engine/menucore.asm.
    ARCADE_RANDOM_CHR = 42
    random_cell = ROSTER[ARCADE_RANDOM_CHR][1]
    assert cell_chr.get(random_cell) == ARCADE_RANDOM_CHR
    for idx, box in enumerate(cells):
        if cell_chr.get(idx, 255) < ARCADE_GUEST_ID or idx == random_cell:
            dra.rectangle(box, fill=CELL_COLORS[1],
                          outline=CELL_COLORS[0], width=1)
    vis_arcade = [(cid, cell) for cid, cell in vis if cid < ARCADE_GUEST_ID]
    # Pixel-art "?" in the PLAYER SELECT colors (both are pinned art colors).
    # It must stay inside the 8px tiles no neighbor portrait shares, so the
    # glyph is kept within x 120..135 / y 144..159 for the current layout.
    QMARK = [".######.",
             "########",
             "##....##",
             "......##",
             ".....###",
             "....###.",
             "...###..",
             "...##...",
             "...##...",
             "........",
             "...##...",
             "...##..."]
    rbox = cells[random_cell]
    qx = (rbox[0] + rbox[2] + 1) // 2 - len(QMARK[0]) // 2
    qy = 147
    qpx = bga.load()
    on = {(qx + x, qy + y) for y, row in enumerate(QMARK)
          for x, ch in enumerate(row) if ch == "#"}
    for (x, y) in on:
        for ox, oy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            if (x + ox, y + oy) not in on:
                qpx[x + ox, y + oy] = (2, 6, 20)
    for (x, y) in on:
        qpx[x, y] = (255, 238, 170)
    qxs = [p[0] for p in on]
    qys = [p[1] for p in on]
    assert min(qxs) - 1 >= 120 and max(qxs) + 1 <= 135, (min(qxs), max(qxs))
    assert min(qys) - 1 >= 144 and max(qys) + 1 <= 159, (min(qys), max(qys))
    for cid, cell in vis_arcade:
        box = cells[cell]
        bga.paste(faces_px[cid], (box[0] + 1, box[1] + 1), faces_px[cid])
    draw_centered(bga, glyphs, "PLAYER SELECT", 128, 199,
                  (255, 238, 170), (2, 6, 20))
    dra = ImageDraw.Draw(bga)
    for x0, x1 in ((4, 76), (180, 252)):
        dra.rectangle([x0, 194, x1, 212], outline=(230, 180, 40))

    # ---- tile pool -------------------------------------------------------
    ts = TileSet()

    # art: whole composed frame quantized once to 15 colors -> pal0
    bpx = bgi.load()
    bpx_arc = bga.load()
    art_lookup = {color: 1 + min(range(len(ART_COLORS)), key=lambda i:
                                sum((color[c] - ART_COLORS[i][c]) ** 2
                                    for c in range(3)))
                  for color in set(bgi.getdata()) | set(bga.getdata())}
    art_lookup[BG_KEY] = 0                  # transparent: BG2 shows through

    def base_map(px):
        mp = [0] * (32 * 32)
        # pixels of cell interiors that belong to a char pal get written later
        for ty in range(28):
            for tx in range(32):
                cell_px = [art_lookup[px[tx * 8 + x, ty * 8 + y]]
                           for y in range(8) for x in range(8)]
                mp[ty * 32 + tx] = ts.append(cell_px)
        return mp

    # Cells do not line up to the 8px SNES tile grid. Adjacent portraits can
    # therefore share a tile; compose each tile once so processing a later
    # cell cannot erase pixels from the previous one.
    def patch_cells(mp, vis_list, px):
        owners = {}             # (x,y) -> (charid, local_x, local_y)
        tile_candidates = {}    # (tx,ty) -> {charid: opaque pixel count}
        for cid, cell in vis_list:
            box = cells[cell]
            iw, ih = box[2] - box[0] - 1, box[3] - box[1] - 1
            for iy in range(ih):
                for ix in range(iw):
                    gx, gy = box[0] + 1 + ix, box[1] + 1 + iy
                    owners[(gx, gy)] = (cid, ix, iy)
                    if faces_px[cid].getpixel((ix, iy))[3] >= 128:
                        key = (gx // 8, gy // 8)
                        by_char = tile_candidates.setdefault(key, {})
                        by_char[cid] = by_char.get(cid, 0) + 1
        for cid, cell in vis_list:
            box = cells[cell]
            x0 = max(0, box[0] - 1) // 8
            y0 = max(0, box[1] - 1) // 8
            x1 = min(255, box[2] + 1) // 8
            y1 = min(223, box[3] + 1) // 8
            for ty in range(y0, y1 + 1):
                for tx in range(x0, x1 + 1):
                    tile_candidates.setdefault((tx, ty), {}).setdefault(cid, 0)

        for (tx, ty), candidates in tile_candidates.items():
            # A shared tile gets the palette used by the most visible pixels.
            # Colors from another portrait are mapped to the nearest available
            # icon color in this tile's palette, preserving its silhouette.
            cid = max(candidates, key=candidates.get)
            pidx = group_of[cid]
            icon_colors = pals[pidx][len(CELL_COLORS):15]
            outpx = []
            for y in range(8):
                for x in range(8):
                    gx, gy = tx * 8 + x, ty * 8 + y
                    owner = owners.get((gx, gy))
                    if owner:
                        owner_cid, ix, iy = owner
                        ic = faces_px[owner_cid].getpixel((ix, iy))
                        if ic[3] < 128:
                            outpx.append(2)      # transparent -> orange
                        elif group_of[owner_cid] == pidx:
                            iw = faces_px[owner_cid].width
                            outpx.append(cell_palidx[owner_cid][iy * iw + ix])
                        else:
                            nearest = min(range(len(icon_colors)),
                                          key=lambda i:
                                          sum((ic[c] - icon_colors[i][c]) ** 2
                                              for c in range(3)))
                            outpx.append(nearest + ICON_FIRST)
                    else:
                        p = px[gx, gy]
                        if p == BG_KEY:
                            outpx.append(0)      # scrolling backdrop
                            continue
                        # Keep the actual one-pixel border; replacing the tile
                        # margin with a solid color made thick frames.
                        nearest = min(range(15), key=lambda i:
                                      sum((p[c] - pals[pidx][i][c]) ** 2
                                          for c in range(3)))
                        outpx.append(nearest + 1)
            t = ts.append(outpx)
            mp[ty * 32 + tx] = (t, pidx)

    mapw = base_map(bpx)
    patch_cells(mapw, vis, bpx)
    mapw_arc = base_map(bpx_arc)
    patch_cells(mapw_arc, vis_arcade, bpx_arc)

    # Discard art tiles replaced by portrait patches. Without compaction
    # the 50-cell screen exceeded the 10-bit tile index and corrupted the
    # palette bits of the final portraits.
    # Keep full indices until this remap: patched indices may exceed 1023.
    # (Palette bits are attached only after compacting below.)
    remap = {}
    compact = []
    maps = [mapw, mapw_arc]
    for mp in maps:
        for i, word in enumerate(mp):
            tile, palette = word if isinstance(word, tuple) else (word, 0)
            if tile not in remap:
                remap[tile] = len(compact)
                compact.append(ts.tiles[tile])
            mp[i] = remap[tile] | (palette << 10)
    ts.tiles = compact
    assert len(ts.tiles) <= 1024, "select screen exceeds SNES 10-bit tile indices"

    chr_b = ts.blob()
    map_b = b"".join(struct.pack("<H", w) for w in mapw)
    map_arc_b = b"".join(struct.pack("<H", w) for w in mapw_arc)

    # BG palette file: pal0 art + pals 1-7 grouped icon pals (built above)
    # CGRAM 0 (backdrop, i.e. BG2 color 0) is the gradient's black centre.
    pal_b = bytearray()
    for n, p in enumerate(pals):
        pal_b += struct.pack("<H", snes_c(sbg_colors[0]) if n == 0 else 0)
        pal_b += b"".join(struct.pack("<H", snes_c(c)) for c in p[:15])

    # ---- BG2: scrolling backdrop, 32x16 tiles repeated to a 32x32 map ---
    bts = TileSet()
    bg2_rows = []
    for ty in range(len(sbg_idx) // 8):
        bg2_rows.append([bts.append([sbg_idx[ty * 8 + y][tx * 8 + x]
                                     for y in range(8) for x in range(8)])
                         for tx in range(32)])
    assert 32 % len(bg2_rows) == 0
    bg2_map = b"".join(struct.pack("<H", t)
                       for r in range(32)
                       for t in bg2_rows[r % len(bg2_rows)])
    bg2_chr = bts.blob()

    inc = []
    inc.append("; generated by tools/build_select.py -- do not edit")
    inc.append(f"SEL_NTILES = {len(ts.tiles)}")
    inc.append(f"SEL_FACEL = {FACE_L}")
    inc.append(f"SEL_FACER = {FACE_R}")
    inc.append(f"SEL_FACEROW = {FACE_ROW}")
    inc.append(f"SEL_NAMEY = {NAME_Y}")
    inc.append("")

    # cell geometry for the engine: x,y (pixel), charid per cell
    inc.append(f"SEL_NCELLS = {len(cells)}")
    xs = "SelCellX: .db " + ",".join(str(b[0] - 2) for b in cells)
    ys = "SelCellY: .db " + ",".join(str(b[1] - 2) for b in cells)
    inc += [xs, ys]
    char_of = {cell: cid for cid, cell in vis}
    inc.append("SelCellChr: .db " + ",".join(str(char_of.get(i, 255))
               for i in range(len(cells))))
    chrcell = [ROSTER[cid][1] for cid in range(len(ROSTER))]
    inc.append("SelChrCell: .db " + ",".join(str(c) for c in chrcell))

    # movement neighbors: cell*4+dir -> nearest occupied cell (full table so
    # the runtime can index by the cursor's cell directly; empty cells point
    # at themselves and are unreachable)
    occ = sorted(char_of)
    def center(b):
        return ((b[0] + b[2]) // 2, (b[1] + b[3]) // 2)
    move = []
    for cell in range(len(cells)):
        cx, cy = center(cells[cell])
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            best, bd = cell, 1 << 30
            for o in occ:
                if o == cell:
                    continue
                ox, oy = center(cells[o])
                vx, vy = ox - cx, oy - cy
                if dx and (vx * dx <= 8 or abs(vy) > abs(vx) * 2):
                    continue
                if dy and (vy * dy <= 8 or abs(vx) > abs(vy) * 2):
                    continue
                dd = vx * vx + vy * vy
                if dd < bd:
                    bd, best = dd, o
            move.append(best)
    inc.append("SelMoveTab: .db " + ",".join(str(v) for v in move))

    # ---- OBJ: cursor ring from system.sff 160,0 (neutral gray ramp in the
    # tile data; blue/red come from OBJ pals 2/3) ---------------------------
    cur1, _ = sprite_rgb(sys_sff, *CUR_P1)
    cur = cur1.resize((CUR_SIZE, CUR_SIZE), Image.LANCZOS)
    # grayscale indices by luminance of the bracket (alpha<128 -> 0)
    curpx = cur.load()
    ring = []
    for ty in range(3):
        for tx in range(3):
            if tx == 1 and ty == 1:
                continue                      # center stays transparent
            t = []
            for y in range(8):
                for x in range(8):
                    r, g, b, a = curpx[tx * 8 + x, ty * 8 + y]
                    if a < 128:
                        # One-pixel outer glow: brighten pixels touching the
                        # bracket so the cursor reads as a lit ring.
                        near = False
                        for dy in (-1, 0, 1):
                            for dx in (-1, 0, 1):
                                xx, yy = tx * 8 + x + dx, ty * 8 + y + dy
                                if 0 <= xx < 24 and 0 <= yy < 24 and \
                                        curpx[xx, yy][3] >= 128:
                                    near = True
                        t.append(7 if near else 0)
                    else:
                        lum = (r + g + b) // 3
                        t.append(1 + min(14, lum * 15 // 220))
            ring.append(t)
    ots = TileSet()
    ring_idx = [ots.append(t) for t in ring]
    # locked-fill tile: checkerboard dither (dims the portrait under the ring)
    fill = [((x + y) & 1) * 8 + 1 for y in range(8) for x in range(8)]
    fill_idx = ots.append(fill)
    obj_chr = ots.blob()

    # OBJ pals: 2 cursor ramps + slot for a dim ring (unused font pals live
    # in MnObjPal which SelLoad still uploads first)
    def ramp(cr, cg, cb):
        return [(0, 0, 0)] + [(int(cr * i / 15), int(cg * i / 15),
                               int(cb * i / 15)) for i in range(15)]
    opal = ramp(90, 140, 255) + ramp(255, 80, 60)   # pals 2,3
    opal_b = b"".join(struct.pack("<H", snes_c(c)) for c in opal)

    inc.append(f"SEL_CUR_TILE = 48")
    inc.append("SelRingMap: .db "
               + ",".join(str(48 + i) for i in ring_idx))
    inc.append("SelRingX: .db 0,8,16,0,16,0,8,16")
    inc.append("SelRingY: .db 0,0,0,8,8,16,16,16")
    inc.append(f"SEL_FILL_TILE = {48 + fill_idx}")
    inc.append("")

    open(os.path.join(DST, "select.chr"), "wb").write(chr_b)
    open(os.path.join(DST, "select.map"), "wb").write(map_b)
    open(os.path.join(DST, "select_arcade.map"), "wb").write(map_arc_b)
    open(os.path.join(DST, "select.pal"), "wb").write(bytes(pal_b))
    open(os.path.join(DST, "selbg.chr"), "wb").write(bg2_chr)
    open(os.path.join(DST, "selbg.map"), "wb").write(bg2_map)
    open(os.path.join(DST, "selobj.chr"), "wb").write(obj_chr)
    open(os.path.join(DST, "selobj.pal"), "wb").write(opal_b)
    open(os.path.join(DST, "seldata.inc"), "w").write("\n".join(inc) + "\n")
    print(f"  select: {len(ts.tiles)} tiles ({len(chr_b)}B chr), "
          f"{len(cells)} cells, {len(ROSTER)} chars; "
          f"bg2 {len(bts.tiles)} tiles ({len(bg2_chr)}B chr)")


def snes_c(c):
    r, g, b = c
    return (r * 31 // 255) | ((g * 31 // 255) << 5) | ((b * 31 // 255) << 10)


if __name__ == "__main__":
    main()
