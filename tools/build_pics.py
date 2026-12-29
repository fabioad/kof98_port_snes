#!/usr/bin/env python3
"""Art of ORDER SELECT and of the WINNER screen, appended to the .msu.

The two screens stream everything from one block, which the Makefile glues to
the end of the fight's .msu (cat, so build_fight.py does not know about it):

  PIC_ORDER    ORDER SELECT: title, boxes, numbers (OBJ), panels and maps (BG3)
  PIC_WINNER   the wall with WINNER, the message panel, the white streaks
  PIC_CHARS    64 KiB a fighter, in roster order:
                 $0000  palette, 96x96 photo (ORDER SELECT), 144 tiles in rows,
                        then first and last+1 used tile of each row
                 $2000  palette, 144x120 photo (WINNER), 270 tiles in rows
                 $4200  20 messages of 30x5 tiles (2bpp): 5 languages x 4,
                        already drawn with the arcade's 8x16 letters

Photos: assets/select_characters/order_select_chars.  WINNER:
assets/winner_battle/winner.  Messages: assets/data/quotes/*.json.

    build_pics.py <fight .msu> <pics.bin> <pics.inc>
"""
import csv
import json
import os
import struct
import sys
import unicodedata
from collections import Counter
from pathlib import Path

from PIL import Image

import build_order_arcade as order
from build_order_arcade import snes, tiles

ROOT = Path(__file__).resolve().parents[1]
PHOTOS = ROOT / 'assets/select_characters/order_select_chars'
WIN = ROOT / 'assets/winner_battle/winner'
QUOTES = ROOT / 'assets/data/quotes'
KANA = ROOT / 'assets/winner_battle/kana_12x12.png'

# Fighter ids in order (CharSelTab), with the photo's name when it differs.
ROSTER = """kyo iori shingo rugal saisyu heidern takuma clark ralf leona mature
vice benimaru daimon omegarugal=omega terry andy joe ryo robert yuri athena
kensou chin king mai chizuru kim chang choi yashiro shermie chris yamazaki mary
billy lucky heavyd brian geese=exgeese krauser mrbig eiji vega=mbison ryu ken
chunli sakura kasumi duckking yuki drdoom kyonests=kyo_nests kyoash=kyo_ash
mrkarate jason john lucia cj linfen=lifen sakuraclassic=sakura_classic
orochichris=chris_orochi orochishermie=shermie_orochi
orochiyashiro=yashiro_orochi orochi""".split()

# ORDER SELECT shows 96 px of each photo, from this column on.  Those the
# arcade also has keep its own framing; the others show the face and keep a
# straight cut against the edge of the panel.
LEFT = dict(andy=16, athena=21, billy=10, chizuru=8, daimon=4, heavyd=13,
            heidern=11, joe=3, kim=4, mature=2, omega=4, terry=1, vice=3,
            benimaru=8, chang=20, choi=-8, chris=-2, king=16, mai=36, ryo=34,
            takuma=4, yamazaki=17, yashiro=-4, yuri=30, shermie=-1, cj=-6,
            drdoom=-3, eiji=4, exgeese=12, goenitz=26, jason=-9, john=-9,
            kasumi=-3, kyo_ash=-6, lifen=8, lucia=-14, mrbig=4, orochi=14,
            sakura_classic=4, yuki=-15)

LANGS = ('en', 'pt-BR', 'es', 'fr', 'ja')         # Q_LANG order
ALIAS = {'sakuraclassic': 'sakura'}
RECORD, WIN_AT, QUOTE_AT = 0x10000, 0x2000, 0x4200
QW, QH = 30, 5
QSIZE = QW * QH * 16


# ---- photos ---------------------------------------------------------------
def photo(name):
    """(indexed picture, 15 colours) of one photo."""
    im = Image.open(PHOTOS / f'{name}.png').convert('RGBA')
    a = im.getchannel('A').load()
    px = im.load()
    solid = [(x, y) for y in range(im.height) for x in range(im.width)
             if a[x, y] >= 128]
    count = Counter(tuple(c & ~7 for c in px[p][:3]) for p in solid)
    if len(count) <= 15:
        pal = sorted(count)
    else:
        strip = Image.new('RGB', (len(solid), 1))
        strip.putdata([px[p][:3] for p in solid])
        q = strip.quantize(15, Image.Quantize.MEDIANCUT, kmeans=8,
                           dither=Image.Dither.NONE)
        p = q.getpalette()[:45]
        pal = [tuple(p[i:i + 3]) for i in range(0, len(p), 3)]
    lut = order.nearest({i + 1: c for i, c in enumerate(pal)})
    rows = [[lut(px[x, y][:3]) if a[x, y] >= 128 else 0 for x in range(im.width)]
            for y in range(im.height)]
    return rows, struct.pack('<16H', 0, *map(snes, pal), *[0] * (15 - len(pal)))


def window(rows, left, w, h):
    """w x h of a picture from column `left`, resting on the bottom line."""
    top = h - len(rows)
    return [[rows[y - top][x + left]
             if y >= top and 0 <= x + left < len(rows[0]) else 0
             for x in range(w)] for y in range(h)]


def spans(rows):
    """First and last+1 tile in use in each row of tiles."""
    out = b''
    for y in range(0, len(rows), 8):
        used = [x // 8 for r in rows[y:y + 8] for x, v in enumerate(r) if v]
        out += bytes((min(used), max(used) + 1)) if used else b'\0\0'
    return out


# ---- messages -------------------------------------------------------------
class Font:
    """The arcade's 8x16 letters; levels 1 white, 2 light, 3 half."""
    ACCENT = dict(zip('ÁÀÃÂÉÊÈÍÑÓÕÔÚÜ¡Ç¿',
                      (0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x69, 0x6E,
                       0x6F, 0x70, 0x71, 0x75, 0x76, 0x78, 0x7A, 0x5C)))
    # French needs four the arcade lacks: letter below, accent above.
    MIX = {'Î': 'ÍÊ', 'Ï': 'ÍÜ', 'Ù': 'ÚÈ', 'Û': 'ÚÊ'}

    def __init__(self):
        self.im = Image.open(WIN / 'rom/frases/letra_8x16.png').convert('RGBA')

    def code(self, n):
        n -= 0x20
        cell = self.im.crop((n % 32 * 8, n // 32 * 16, n % 32 * 8 + 8, n // 32 * 16 + 16))
        px = cell.load()
        return [[0 if not px[x, y][3] else 1 if px[x, y][0] > 200 else
                 2 if px[x, y][0] > 150 else 3 for x in range(8)] for y in range(16)]

    def glyph(self, c):
        if c in self.MIX:
            low, high = map(self.glyph, self.MIX[c])
            return high[:4] + low[4:]
        if c in self.ACCENT:
            return self.code(self.ACCENT[c])
        if c == ' ':
            return [[0] * 8] * 16
        assert 0x20 < ord(c) < 0x60, c
        return self.code(ord(c))


def latin(font, text):
    for a, b in (('\u2019', "'"), ('\u2018', "'"), ('\u2026', '...'), ('œ', 'oe'),
                 ('Œ', 'OE'), ('\u2014', '-'), ('\u2013', '-')):
        text = text.replace(a, b)
    lines = ['']
    for word in unicodedata.normalize('NFC', text).upper().split():
        if lines[-1] and len(lines[-1]) + 1 + len(word) > QW:
            lines.append('')
        lines[-1] = (lines[-1] + ' ' + word).strip()
    if len(lines) > 2 or max(map(len, lines)) > QW:
        return None
    out = [[0] * QW * 8 for _ in range(QH * 8)]
    for i, line in enumerate(lines):
        for k, c in enumerate(line):
            for y, row in enumerate(font.glyph(c)):
                out[4 + i * 16 + y][k * 8:k * 8 + 8] = row
    return out


def kana_sheet(chars):
    """12x12 kana, drawn once from Noto Sans CJK and kept as an asset."""
    from PIL import ImageDraw, ImageFont
    face = ImageFont.truetype('/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc', 12)
    im = Image.new('L', (len(chars) * 13, 14), 0)
    d = ImageDraw.Draw(im)
    for i, c in enumerate(chars):
        d.text((i * 13, -3), c, fill=255, font=face)
    im.save(KANA)
    KANA.with_suffix('.txt').write_text(chars + '\n')


def japanese(text, sheet={}):
    if not sheet:
        chars = KANA.with_suffix('.txt').read_text().strip('\n')
        im = Image.open(KANA).load()
        for i, c in enumerate(chars):
            sheet[c] = [[(0, 3, 2, 1)[(im[i * 13 + x, y] + 32) // 80 if
                                      im[i * 13 + x, y] < 208 else 3]
                         for x in range(13)] for y in range(14)]
    lines, x = [[]], 0
    for word in text.replace('\u3000', ' ').split():
        if x and x + 4 + 12 * len(word) > QW * 8:
            lines.append([])
            x = 0
        elif x:
            x += 4
        for c in word:
            if x + 12 > QW * 8:
                lines.append([])
                x = 0
            lines[-1].append((x, c))
            x += 12
    if len(lines) > 3:
        return None
    out = [[0] * (QW * 8 + 1) for _ in range(QH * 8 + 2)]
    step, top = (13, 0) if len(lines) == 3 else (16, 4)
    for i, line in enumerate(lines):
        for x, c in line:
            for y, row in enumerate(sheet[c]):
                for k, v in enumerate(row):
                    if v:
                        out[top + i * step + y][x + k] = v
    return [r[:QW * 8] for r in out[:QH * 8]]


def quotes():
    db = [json.loads((QUOTES / f'{lang}.json').read_text()) for lang in LANGS]
    chars = sorted({c for v in db[4].values() if isinstance(v, list)
                    for x in v for c in x} - {' ', '\u3000'})
    if not KANA.exists() or KANA.with_suffix('.txt').read_text().strip('\n') != ''.join(chars):
        kana_sheet(''.join(chars))
    font = Font()

    def of(name):
        out = b''
        for lang, d in zip(LANGS, db):
            texts = d.get(ALIAS.get(name, name)) or db[0].get(ALIAS.get(name, name)) or []
            pics = []
            for t in texts[:4]:
                ja = any('\u3040' <= c <= '\u30ff' for c in t)
                p = japanese(t) if ja else latin(font, t)
                if p is None:
                    print(f'  {name} {lang}: does not fit: {t}')
                else:
                    pics.append(tiles(p, QW, QH, 2))
            assert pics, (name, lang)
            out += b''.join(pics[i % len(pics)] for i in range(4))
        return out
    return of


# ---- WINNER ---------------------------------------------------------------
def wall():
    """The wall, 320 -> 256 px: one picture and its green, blue, red palettes."""
    names = ('fundo_verde', 'fundo_p1', 'fundo_p2')
    ims = [Image.open(WIN / f'rom/{n}.png').convert('RGB').resize(
        (256, 224), Image.Resampling.LANCZOS) for n in names]
    # The three share their pixels: choose the 15 colours of all at once.
    src = [Image.open(WIN / f'rom/{n}.png').convert('RGB').load() for n in names]
    first = Image.open(WIN / 'rom/fundo_verde.png')
    where = {}
    raw = first.load()
    for y in range(224):
        for x in range(320):
            where.setdefault(raw[x, y], (x, y))
    pal = [tuple(p[where[i]] for p in src) for i in sorted(where)]
    assert len(pal) == 15
    cache = {}
    px = [im.load() for im in ims]

    def near(c):
        if c not in cache:
            cache[c] = 1 + min(range(15), key=lambda i: sum(
                order.dist(a, b) for a, b in zip(pal[i], c)))
        return cache[c]
    rows = [[near(tuple(p[x, y] for p in px)) for x in range(256)] for y in range(224)]
    pals = b''.join(struct.pack('<16H', 0, *(snes(c[k]) for c in pal)) for k in range(3))
    return tiles(rows, 32, 28), pals


def board():
    """The blue panel, 304 -> 248 px (the middle columns are all equal), as
    8 32x32 and 16 16x16 sprites; the last of each overlaps its neighbour."""
    im = Image.open(WIN / 'rom/painel.png').convert('RGBA')
    new = Image.new('RGBA', (248, 48))
    new.paste(im.crop((0, 0, 124, 48)), (0, 0))
    new.paste(im.crop((180, 0, 304, 48)), (124, 0))
    pal = sorted({p[:3] for p in new.getdata() if p[3]}, key=sum)
    lut = {c: i + 1 for i, c in enumerate(pal)}
    rows = order.index(new, lut.get)
    sheet = [[0] * 128 for _ in range(96)]
    spr = []
    for i in range(8):
        x, at = min(i * 32, 216), (i % 4 * 32, i // 4 * 32)
        for y in range(32):
            sheet[at[1] + y][at[0]:at[0] + 32] = rows[y][x:x + 32]
        spr.append((x + 4, 0, at[1] * 2 + at[0] // 8, 2))
    for i in range(16):
        x, at = min(i * 16, 232), (i % 8 * 16, 64 + i // 8 * 16)
        for y in range(16):
            sheet[at[1] + y][at[0]:at[0] + 16] = rows[32 + y][x:x + 16]
        spr.append((x + 4, 32, at[1] * 2 + at[0] // 8, 0))
    return (tiles(sheet, 16, 12),
            struct.pack('<16H', 0, *map(snes, pal), *[0] * (15 - len(pal))), spr)


STREAK = 528                              # bytes a picture


def streaks():
    """The two streaks: for each picture an HDMA table of window edges (WH0,
    WH1) at +0 and one of backdrop colours (CGADD twice, CGDATA) at +452."""
    out = b''
    base = WIN / 'quadros'
    for n in range(4, 31):
        im = Image.open(base / f'clarao/{n:04d}.png').convert('RGBA')
        px = im.load()
        lines, cols = [], []
        for y in range(224):
            xs = [x for x in range(320) if px[x, y][3] and sum(px[x, y][:3]) > 40]
            lines.append((xs[0] * 4 // 5, xs[-1] * 4 // 5) if xs else (1, 0))
            cols.append(px[(xs[0] + xs[-1]) // 2, y][:3] if xs else (0, 0, 0))
        tab = b''
        for part in (lines[:112], lines[112:]):
            tab += bytes([0x80 | 112]) + b''.join(bytes(p) for p in part)
        tab += b'\0'
        assert len(tab) == 451
        tab = tab.ljust(452, b'\0')
        for y in range(0, 224, 16):
            seg = [c for c in cols[y:y + 16] if sum(c)]
            tab += struct.pack('<BHH', 16, 0, snes(seg[len(seg) // 2]) if seg else 0)
        out += (tab + b'\0').ljust(STREAK, b'\0')
    show, at = [0] * 92, 14                # picture of each frame, 0 = black
    for q, i, d in list(csv.reader(open(base / 'clarao.csv')))[1:]:
        for t in range(int(q), int(q) + int(d)):
            if 4 <= int(i) <= 30 and at + t < 92:
                show[at + t] = int(i) - 3
            elif int(i) == 31 and at + t < 92:
                show[at + t] = 255         # all white
    show[91] = 255
    return out, show


def main(msu, binary, inc):
    size = os.path.getsize(msu)
    assert size % 512 == 0
    base = -(-size // 32768)              # the Makefile pads to this slice
    out, defs = bytearray(), [
        '; Generated by tools/build_pics.py', f'.DEFINE PIC_SLICE {base}']

    def put(name, data):
        defs.append(f'.DEFINE {name} ${len(out):06X}')
        out.extend(data)

    pieces, chr3, maps = order.main()
    put('PIC_ORDER_OBJ', pieces)
    put('PIC_ORDER_CHR', chr3)
    put('PIC_ORDER_MAPS', maps)
    chars, pals = wall()
    put('PIC_WALL', chars)
    put('PIC_WALLPAL', pals)
    chars, pal, spr = board()
    put('PIC_BOARDPAL', pal)
    put('PIC_BOARD', chars)
    anim, show = streaks()
    put('PIC_STREAKS', anim)
    defs.append(f'.DEFINE WIN_STREAKS_LEN {len(anim)}')
    out.extend(b'\0' * (-len(out) % 0x10000))
    put('PIC_CHARS', b'')
    say = quotes()
    for n in ROSTER:
        name, _, pic = n.partition('=')
        pic = pic or name
        if not (PHOTOS / f'{pic}.png').exists():
            sys.exit(f'{pic}.png is missing')
        rows, pal = photo(pic)
        card = window(rows, LEFT.get(pic, 0), 96, 96)
        rec = (pal + tiles(card, 12, 12) + spans(card)).ljust(WIN_AT, b'\0')
        rec += pal + tiles(window(rows, -((144 - len(rows[0])) // 2), 144, 120), 18, 15)
        assert len(rec) <= QUOTE_AT
        rec = rec.ljust(QUOTE_AT, b'\0') + say(name)
        assert len(rec) <= RECORD
        out.extend(rec.ljust(RECORD, b'\0'))
    out.extend(b'\0' * (-len(out) % 512))
    defs += [f'.DEFINE PIC_COUNT {len(ROSTER)}', f'.DEFINE PIC_WINPIC ${WIN_AT:04X}',
             f'.DEFINE PIC_QUOTES ${QUOTE_AT:04X}', f'.DEFINE PIC_QUOTE_LEN {QSIZE}',
             f'.DEFINE WIN_STREAK {STREAK}']
    tab = ['; Generated by tools/build_pics.py', 'WinShow:']
    tab += [' .db ' + ','.join(map(str, show[i:i + 16])) for i in range(0, 92, 16)]
    # The panel opens from the middle: its ends slide out over the others.
    ends = [i for k in range(4) for i in (k, 7 - k)]
    spr = [spr[i] for i in ends] + [spr[8 + i] for k in range(8) for i in (k, 15 - k)]
    tab.append('WinBoard:                                 ; y, tile')
    tab += [f' .db {y},{t}' for _, y, t, _ in spr]
    tab.append('WinBoardX:                                ; x in each of the 16 steps')
    for k in range(1, 17):
        lo = 128 - 124 * k // 16 - (124 * k % 16 > 0)
        hi = 128 + 124 * k // 16
        xs = []
        for i, (x, _, _, big) in enumerate(spr):
            w = 32 if big else 16
            if i in (0, 8):
                xs.append(lo)
            elif k < 3 and i == 9:       # too narrow for the right end:
                xs.append(200)           #   outside the window
            elif k < 3:
                xs.append(lo + 16)
            elif i in (1, 9):
                xs.append(hi - w)
            else:                        # not under the ends' clear edges
                xs.append(min(max(128 + (x + w // 2 - 128) * k // 16 - w // 2,
                                  lo + 4), hi - 4 - w))
        tab.append(' .db ' + ','.join(map(str, xs)))
    d = json.loads((WIN / 'animacao/retrato_p1.json').read_text())
    xs = [t['pecas'][0][1] for t in d['trechos'] if t.get('pecas')]
    tab.append('WinSlide:                                 ; photo, px from its place')
    tab.append(' .db ' + ','.join(str((x - xs[-1]) * 4 // 5) for x in xs))
    Path(binary).parent.mkdir(parents=True, exist_ok=True)
    Path(binary).write_bytes(out)
    Path(inc).write_text('\n'.join(defs) + '\n')
    (order.DST / 'win_tab.inc').write_text('\n'.join(tab) + '\n')
    print(f'pics: {len(ROSTER)} fighters, {len(out)} bytes at slice {base}')


if __name__ == '__main__':
    main(*sys.argv[1:])
