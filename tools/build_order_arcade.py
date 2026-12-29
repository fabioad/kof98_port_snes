#!/usr/bin/env python3
"""ORDER SELECT art and timing tables, from assets/select_characters/order_select.

The arcade is 320 px wide; the SNES shows x 32..287, which is exactly blue
panel (96) + middle (64) + red panel (96).

  BG3  the two panels and the dark middle, 2bpp: three palettes a panel (the
       gradient is vertical and each tile has 4-5 neighbouring shades).  The
       red panel uses the blue tiles, H-flipped, as in the arcade.
  OBJ  title, VS, PLAYER SELECT boxes, 1/2/3 numbers and TIME.
  BG1, BG2  the photos of the six fighters (tools/build_pics.py).

"3RD PLAYER SELECT" is composed: the arcade picks the third fighter by itself.
The tables go to src/gen_menu/ord/order_tab.inc; the art goes to the .msu,
through tools/build_pics.py.
"""
import json
import struct
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'assets/select_characters/order_select'
DST = ROOT / 'src/gen_menu/ord'



def load(name):
    return Image.open(SRC / 'rom' / f'{name}.png').convert('RGBA')


def snes(c):
    return (c[0] >> 3) | (c[1] >> 3) << 5 | (c[2] >> 3) << 10


def dist(a, b):
    return 3 * (a[0] - b[0]) ** 2 + 6 * (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2


def index(im, lut):
    """RGBA -> rows of palette indices; lut maps an opaque RGB to its index."""
    px = im.load()
    return [[lut(px[x, y][:3]) if px[x, y][3] else 0 for x in range(im.width)]
            for y in range(im.height)]


def tiles(rows, w, h, bpp=4):
    """w x h tiles, left to right then down, padded with transparent pixels."""
    out = bytearray()
    for ty in range(h):
        for tx in range(w):
            t = [[rows[ty * 8 + y][tx * 8 + x]
                  if ty * 8 + y < len(rows) and tx * 8 + x < len(rows[0]) else 0
                  for x in range(8)] for y in range(8)]
            for lo in range(0, bpp, 2):
                for r in t:
                    for p in (lo, lo + 1):
                        out.append(sum((v >> p & 1) << (7 - i)
                                       for i, v in enumerate(r)))
    return bytes(out)


def nearest(pal):
    """pal: {index: rgb}."""
    cache = {}

    def lut(c):
        if c not in cache:
            cache[c] = min(pal, key=lambda i: dist(pal[i], c))
        return cache[c]
    return lut


def palette(pal, n=16):
    return struct.pack(f'<{n}H', *(snes(pal[i]) if i in pal else 0
                                   for i in range(n)))


def kmeans(count, k):
    cols = sorted(count, key=lambda c: sum(c))
    cent = [cols[(2 * i + 1) * len(cols) // (2 * k)] for i in range(k)]
    for _ in range(60):
        grp = [[] for _ in cent]
        for c in cols:
            grp[min(range(k), key=lambda i: dist(cent[i], c))].append(c)
        new = [tuple(round(sum(c[j] * count[c] for c in g) / sum(count[c] for c in g))
                     for j in range(3)) if g else cent[i]
               for i, g in enumerate(grp)]
        if new == cent:
            break
        cent = new
    return cent


# ---- art ----------------------------------------------------------------------
def three(cells, pals):
    """Split cells (Counters of colours) over `pals` 3-colour palettes."""
    from itertools import combinations
    shades = sorted({c for h in cells for c in h}, key=sum)
    trios = list(combinations(shades, min(3, len(shades))))
    cost = [{c: min(dist(c, k) for k in t) for c in shades} for t in trios]
    err = lambda h, i: sum(n * cost[i][c] for c, n in h.items())
    who = [i * pals // len(cells) for i in range(len(cells))]
    while True:
        best = []
        for p in range(pals):
            tot = {}
            for h, w in zip(cells, who):
                if w == p:
                    for c, n in h.items():
                        tot[c] = tot.get(c, 0) + n
            best.append(min(range(len(trios)), key=lambda i: err(tot, i)))
        new = [min(range(pals), key=lambda p: err(h, best[p])) for h in cells]
        if new == who:
            return who, [trios[i] for i in best]
        who = new


def cut(im):
    """Image -> 8x8 cells in reading order, as rows of RGB."""
    px = im.convert('RGB').load()
    return [[[px[x + i, y + j] for i in range(8)] for j in range(8)]
            for y in range(0, im.height, 8) for x in range(0, im.width, 8)]


def bg3():
    """Tiles, the 18 maps of the panels opening, 8 palettes."""
    from collections import Counter
    store, pal, maps = [bytes(16)], [], []

    def put(im, npal, base):
        cells = cut(im)
        who, trios = three([Counter(c for r in t for c in r) for t in cells], npal)
        words = []
        for t, w in zip(cells, who):
            lut = nearest({i + 1: c for i, c in enumerate(trios[w])})
            data = tiles([[lut(c) for c in r] for r in t], 1, 1, 2)
            if data not in store:
                store.append(data)
            words.append(BG3_TILE + store.index(data) | base + w << 10)
        return words, trios
    dark, trios = put(load('fundo').crop((32, 0, 288, 8)), 2, 0)
    pal += trios
    blue, trios = put(load('painel_azul').crop((16, 0, 112, 224)), 3, 2)
    pal += trios
    # Same shades in the same order: each blue one becomes its red equal.
    order = [sorted({p[:3] for p in load(n).crop((16, 0, 112, 224)).getdata()},
                    key=lambda c: 3 * c[0] + 6 * c[1] + c[2])
             for n in ('painel_azul', 'painel_vermelho')]
    red = dict(zip(*order))
    pal += [[red[c] for c in t] for t in trios]
    left, right = [], []                  # 12 columns and the black edge
    for y in range(28):
        row = blue[y * 12:y * 12 + 12]
        left += row + [BG3_TILE]
        right += [BG3_TILE] + [(w | 0x4000) + 0xC00 for w in reversed(row)]
    # One whole map for each place of the panels, column -13 to 4.
    for at in range(-13, 5):
        for y in range(28):
            row = list(dark)
            for x in range(13):
                if at + x >= 0:
                    row[at + x] = left[y * 13 + x]
                    row[31 - at - x] = right[y * 13 + 12 - x]
            maps.append(struct.pack('<32H', *row))
    maps = b''.join(maps)
    cg = b''.join(struct.pack('<4H', 0, *map(snes, t)) for t in pal)
    return b''.join(store), maps, cg


BG3_TILE = 0x80                           # first tile, from word $4000


THREE = ["011111111111110",               # the big "3" missing from the arcade,
         "012222222222211",               # same outline, width and shading rows
         "012222222222221",               # as its "2"
         "014444444444441",
         "014441111444441",
         "011111111555551",
         "000001555555511",
         "000001666666110",
         "000001666666611",
         "011111117777771",
         "017771111777771",
         "018888888888881",
         "018888888888881",
         "011888888888811",
         "001111111111110"]


def boxes():
    """1ST, 2ND and 3RD PLAYER SELECT, blue."""
    first, second = load('1st_player_select_p1'), load('2nd_player_select_p1')
    ranks = sorted({p for p in second.getdata() if p[3]}, key=sum)
    third = second.copy()
    black = (0, 0, 0, 255)
    for y in range(2, 21):                # clear "2ND"
        for x in range(3, 39):
            third.putpixel((x, y), black)
    for y, row in enumerate(THREE):
        for x, v in enumerate(row):
            third.putpixel((3 + x, 3 + y), ranks[int(v)])
    # R: the last letter of PLAYER; D: the last letter of 2ND.
    third.paste(second.crop((89, 9, 102, 20)), (16, 9))
    third.paste(second.crop((27, 9, 38, 20)), (28, 9))
    return first, second, third


def build():
    gold = {}
    parts = {'title': load('titulo'), 'vs': load('vs_4')}
    parts['title'] = parts['title'].crop(parts['title'].getbbox())
    digits = [load(f'tempo/{i}') for i in range(10)]
    label = load('tempo/time')
    count = {}
    for im in [*parts.values(), *digits, label]:
        for p in im.getdata():
            if p[3] and p[:3] not in ((0, 0, 0), (255, 255, 255)):
                count[p[:3]] = count.get(p[:3], 0) + 1
    gold = {1: (0, 0, 0), 15: (255, 255, 255)}
    gold.update({i + 2: c for i, c in enumerate(kmeans(count, 13))})
    glut = nearest(gold)

    # Boxes and numbers of both sides share OBJ palette 7: red = blue | 8.
    # 8 itself is the grey of the box border, equal on both sides.
    blue = {1: (0, 0, 0), 2: (0, 0, 117), 3: (10, 62, 228), 4: (52, 117, 211),
            5: (134, 183, 237), 6: (200, 222, 250), 7: (255, 255, 255),
            8: (190, 190, 182)}
    red = {9: (0, 0, 0), 10: (169, 14, 0), 11: (235, 95, 24), 12: (233, 65, 14),
           13: (244, 134, 94), 14: (253, 216, 188), 15: (255, 255, 255)}
    blut = nearest(blue)

    vs1, vs2 = load('vs_1').load(), load('vs_2').load()
    wire = [[0 if not vs1[x, y][3] and not vs2[x, y][3] else 1 if vs1[x, y][3] else 2
             for x in range(92)] for y in range(69)]

    seq = [(f'BOX{i + 1}', tiles(index(b, blut), 13, 5)) for i, b in enumerate(boxes())]
    seq += [('TITLE', tiles(index(parts['title'], glut), 12, 5)),
            ('VS', tiles(index(parts['vs'], glut), 9, 7)),
            ('DIGIT', b''.join(tiles(index(d, glut), 2, 2) for d in digits)),
            ('LABEL', tiles(index(label, glut), 4, 1)),
            ('NUM', b''.join(tiles(index(load(f'numero_{i}_p1'), blut), 3, 4)
                             for i in (1, 2, 3))),
            ('WIRE', tiles(wire, 12, 9))]
    return seq, palette(gold) + palette({**blue, **red})


# ---- sprite lists: 8x8 and 32x32 OBJ ------------------------------------------
def sprites(w, h, tile):
    """Cover w x h tiles stored at `tile` (row*16+col, +256 = second page)."""
    out = []
    for y in range(0, h // 4 * 4, 4):
        for x in range(0, w // 4 * 4, 4):
            out.append((x * 8, y * 8, tile + y * 16 + x, 1))
    for y in range(h):
        for x in range(w):
            if y >= h // 4 * 4 or x >= w // 4 * 4:
                out.append((x * 8, y * 8, tile + y * 16 + x, 0))
    return out


T_BOX = (0x000, 0x050)
T_TITLE = 0x0A0
T_TIME = 0x0AC
T_VS = 0x180
T_WIRE = 0x000
# Numbers 2 and 3 of both sides sit in 4x4 holes; "1" is only two tiles wide.
T_NUM = ((0x1ED - 0x60, 0x148, 0x14C), (0x1CD, 0x189, 0x1C9))


def panel_path():
    """Panel offset from rest, per frame: entrance and exit."""
    data = json.loads((SRC / 'animacao/paineis.json').read_text())
    path = {}
    for t in data['trechos']:
        xs = [p[1] for p in t['pecas']]
        n = next((i for i in range(1, len(xs)) if xs[i] != xs[i - 1] + 16), len(xs))
        if not xs:
            continue
        for k in range(t['dura']):
            path[t['t'] + k] = xs[n - 1] - 128     # last column = right edge
    intro = [-104] + [path[t] for t in range(14, 26)] + [0]
    # The arcade parks the panels for BATTLE IN (476-544); here they go on.
    out = [path[t] for t in range(466, 476)]
    while out[-1] > -104:
        out.append(max(-104, out[-1] - 16))
    out += [-104] * (14 - len(out))
    # In columns; closing in, the panels stop where they meet.
    return [[min(4, round(v / 8)) for v in p] for p in (intro, out)]


def main():
    """Write the tables; return the art of the screen for the .msu."""
    DST.mkdir(parents=True, exist_ok=True)
    seq, objpal = build()
    chr3, maps, cg = bg3()
    pieces = b''.join(d for _, d in seq)
    (DST / 'order_obj.pal').write_bytes(objpal)
    (DST / 'order_bg3.pal').write_bytes(cg)

    inc = ['; Generated by tools/build_order_arcade.py']
    at = 0
    for name, data in seq:
        inc.append(f'.DEFINE ORA_{name} {at}')
        inc.append(f'.DEFINE ORA_{name}_LEN {len(data)}')
        at += len(data)
    inc.append(f'.DEFINE ORA_PIECES_LEN {len(pieces)}')
    inc.append(f'.DEFINE ORA_BG3_LEN {len(chr3)}')
    inc.append(f'.DEFINE ORA_MAPS_LEN {len(maps)}')
    (DST / 'order_def.inc').write_text('\n'.join(inc) + '\n')

    tab = ['; Generated by tools/build_order_arcade.py']

    def words(label, vals):
        tab.append(f'{label}:')
        vals = [v & 0xFFFF for v in vals]
        for i in range(0, len(vals), 12):
            tab.append(' .dw ' + ','.join(f'${v:04X}' for v in vals[i:i + 12]))

    def byts(label, vals):
        tab.append(f'{label}:')
        vals = [v & 0xFF for v in vals]
        for i in range(0, len(vals), 16):
            tab.append(' .db ' + ','.join(f'${v:02X}' for v in vals[i:i + 16]))

    # count, then dx, dy, tile, flags (bit 0 = tile page, bit 7 = 32x32)
    def sprlist(label, items):
        byts(label, [len(items)] + [v for x, y, t, big in items
                                    for v in (x, y, t & 255, t >> 8 | big << 7)])
    sprlist('OrSprBox1', sprites(13, 5, T_BOX[0]))
    sprlist('OrSprBox2', sprites(13, 5, T_BOX[1]))
    sprlist('OrSprTitle', sprites(12, 5, T_TITLE))
    sprlist('OrSprVs', sprites(9, 7, T_VS))
    sprlist('OrSprWire', sprites(12, 9, T_WIRE))
    sprlist('OrSprTime', [(0, 0, T_TIME, 1)])
    for s in (0, 1):
        for n in range(3):
            t = T_NUM[s][n]
            sprlist(f'OrSprNum{s}{n}', [(0, 0, t, 1)] if n else sprites(2, 4, t))

    # Row y of a picture w tiles wide -> byte offset of its first tile's row.
    for label, w, h in (('OrRowBox', 13, 40), ('OrRowTitle', 12, 40), ('OrRowVs', 9, 56)):
        words(label, [(y >> 3) * w * 32 + (y & 7) * 2 for y in range(h)])
    pieces_at = {n: sum(len(d) for _, d in seq[:i]) for i, (n, _) in enumerate(seq)}
    ow, red = 0x8800, 0xB600                  # OW_PIECES, OW_RED
    words('OrObjSrc', [ow + pieces_at['BOX1'], red,
                       ow + pieces_at['TITLE'], ow + pieces_at['VS']])
    words('OrObjVram', [0x6000 + t * 16 for t in (*T_BOX, T_TITLE, T_VS)])
    words('OrObjWidth', [13, 13, 12, 9])
    words('OrObjLines', [40, 40, 40, 56])
    words('OrObjTiles', [65, 65, 60, 63])
    words('OrObjHeight', [37, 37, 39, 52])
    words('OrObjRowTab', [0, 0, 80, 160])
    words('OrNumVram', [0x6000 + t * 16 for s in T_NUM for t in s])
    tab.append('OrNumLists: .dw ' + ','.join(f'OrSprNum{s}{n}'
                                             for s in (0, 1) for n in range(3)))

    # ---- timing, from animacao/*.json ----
    intro_bx, exit_bx = panel_path()
    byts('OrIntroBx', intro_bx)
    byts('OrExitBx', exit_bx)
    byts('OrIntroBoxX', [-104, -80, -64, -48, -32, -16, 0, 16, 0])
    zoom = [223, 191, 159, 127, 95, 63, 31, 0]    # Neo Geo vertical zoom
    byts('OrExitTitle', [round(39 * (z + 1) / 256) if z else 0 for z in zoom])
    byts('OrExitVs', [round(52 * (z + 1) / 256) if z else 0 for z in zoom])
    flat = [33, 28, 24, 19, 15, 10, 5]
    byts('OrBoxStep', [64, *flat, 0, 0, 0, 0, 0, *flat[::-1], 65, 65, 66, 66])
    words('OrWirePal', [0x0000, 0x0421, 0x7FFF, 0x0000, 0x011E, 0x7FFF])
    # Photos, in rows of 8 px: how each change of slot moves (the arcade's
    # steps, rounded).  The front one drops out and comes back from the top.
    slot = [0, 6, 14]
    move = {(0, 1): [1, 2, 3, 4], (1, 2): [8, 10, 13, 15],
            (2, 0): [18, -10, -8, -4], (1, 0): [5, 4, 3, 2],
            (2, 1): [12, 10, 7, 5], (0, 2): [-4, -8, -10, 18]}
    byts('OrCardRow', [v for a in range(3) for b in range(3)
                       for v in move.get((a, b), [slot[b]] * 4)] + slot)
    words('OrSlotY', [s * 8 for s in slot])
    words('OrCardStart', [42, 36, 30])
    (DST / 'order_tab.inc').write_text('\n'.join(tab) + '\n')

    print('ORDER SELECT: pieces', len(pieces), 'BG3', len(chr3) // 16, 'tiles')
    return pieces, chr3, maps


if __name__ == '__main__':
    main()
