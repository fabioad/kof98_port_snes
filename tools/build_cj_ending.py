#!/usr/bin/env python3
"""Two-still character endings in the SF2 Chun-Li style: CJ's, and Chun-Li &
Li-Fen's (same engine, cjending.asm, same two SF2 Chun-Li songs).

The PRODUCED BY SNK card is not part of them: the campaign's own ending that
follows (credits or the special SURVIVOR ending) shows it last.

The 384x224 stills are letterboxed into the 256x224 ending pipeline
(build_endings.build_frame, four 15-colour bands) with a black bar at the
bottom for subtitles.  The subtitles are stored under "cj_ending" /
"cl_ending" in assets/data/quotes/*.json (the same five language packs the
victory quotes use); each language is baked into tile-id rows over a 4bpp
copy of the fight HUD font (ASCII from hud.chr, kana from hudkana.chr), so
the endings use the exact win-quote typeface without any runtime glyph
cache.  Both endings share one font: CJ's glyphs come first, so adding the
Chun-Li/Li-Fen lines never moves CJ's tile ids.

Outputs (GEN_DIR defaults to build/gen_fight):
  cj_s1.chr/.map/.pal    CJ scene 1 still (cemetery)
  cj_s2.chr/.map/.pal    CJ scene 2 still (hero outfit)
  cl_s1.chr/.map/.pal    Chun-Li/Li-Fen scene 1 (praying at the grave)
  cl_s2.chr/.map/.pal    Chun-Li/Li-Fen scene 2 (CJ at the other grave)
  cj_font.chr            4bpp glyphs (deduped, tile 0 = space), both endings
  cj_font_pal.bin        16-colour subtitle palette (BG palette 7)
  cj_quotes.inc          CJ cue tables + per-language line tables and data
                         (inside cjending.asm's bank-85 code section)
  cl_ending.inc          Chun-Li/Li-Fen constants + free-placed art and
                         text sections (banks 64-125)
"""
import json
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "cj_ending")
QUOTES = os.path.join(ROOT, "assets", "data", "quotes")
GEN = os.path.join(ROOT, "build", "gen_fight")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import build_endings  # noqa: E402
import build_fight  # noqa: E402
from kana_charset import KANA  # noqa: E402

WIDTH, HEIGHT = 256, 224
ART_TOP = 30                     # letterbox offset: 256x149 still, 46px bar
ART_H = 149
COLS, ROWS = 32, 4               # subtitle grid (rows 23..26)
WRAP = 30                        # glyphs per subtitle row
# VRAM (word addresses, BG1/BG2 tile base $0000): art tiles from $0000, text
# map $1400, art map $1800, font from $1C00.  The font used to sit at tile
# 192 ($0C00): the hero-outfit still needs 222 tiles, so its bottom rows
# (jeans, hand, gun) showed subtitle glyphs.
FONT_TILE_BASE = 448             # VRAM word $1C00, past both maps
MAX_ART_TILES = 320              # $0000-$13FF, up to the text map
FPS = 60

# Scene scripts: (start_s, end_s) per spoken line, from CJ_ending_quotes.md.
CUES = {
    1: [(8, 16), (16, 26), (26, 34), (34, 44), (52, 62), (62, 72),
        (72, 80), (80, 90), (90, 100), (100, 108), (108, 114)],
    2: [(0, 4), (4, 10), (10, 16), (16, 22), (22, 27), (27, 32)],
}
SCENE_FRAMES = {1: 6836, 2: 1938}           # 113.94 s, 32.3 s

# Chun-Li & Li-Fen (ChunLi_LiFen_ending_quotes.md).  Same songs as CJ, cut on
# their own loop points (assets/cj_ending/sf2_chunli_ending_music.json):
# scene 1 ends with the cemetery theme's intro (41.44 s), scene 2 after the
# hero theme's intro + 10 loops (10.53 + 10 x 6.90 = 79.56 s).
CL_ASSETS = os.path.join(ROOT, "assets", "lin-fei-prototype", "chuli_lifen_ending")
CL_CUES = {
    1: [(6, 14), (15, 23), (24, 32), (33, 40)],
    2: [(i * 6, i * 6 + 6) for i in range(12)] + [(72, 79.5)],
}
CL_SCENE_FRAMES = {1: 2487, 2: 4774}        # 41.44 s, 79.56 s

VARIANTS = (
    # key in the quote packs, label prefix, file prefix, art dir, stills,
    # cues, scene lengths (frames)
    ("cj_ending", "Cj", "cj", ASSETS,
     ("cj_end1_cemiterio.png", "cj_end2_heroi.png"), CUES, SCENE_FRAMES),
    ("cl_ending", "Cl", "cl", CL_ASSETS,
     ("cl_end1_cemiterio.png", "cl_end2_cj.png"), CL_CUES, CL_SCENE_FRAMES),
)
LANGS = tuple(tag for _fname, tag in build_fight.QUOTE_LANGS)
FILES = {tag: fname for fname, tag in build_fight.QUOTE_LANGS}


def check_own_art():
    """Chun-Li & Li-Fen's stills once got overwritten by copies of CJ's (they
    sat in an ignored directory) and their ending showed him alone."""
    seen = {}
    for key, _p, _f, art_dir, pngs, _cues, _frames in VARIANTS:
        for png in pngs:
            pixels = Image.open(os.path.join(art_dir, png)).convert("RGB").tobytes()
            if pixels in seen:
                raise SystemExit(f"{key}: {png} is the same picture as "
                                 f"{seen[pixels]}")
            seen[pixels] = f"{key}'s {png}"


def letterbox(path):
    im = Image.open(path).convert("RGB")
    w = WIDTH
    h = max(1, round(im.height * w / im.width))
    im = im.resize((w, h), Image.LANCZOS)
    canvas = Image.new("RGB", (WIDTH, HEIGHT), (0, 0, 0))
    canvas.paste(im, (0, ART_TOP))
    return canvas


def is_kana(ch):
    return ch in build_fight.KANA_INDEX


def wrap(text):
    """Break a normalized line into <= ROWS rows of <= WRAP glyphs."""
    if build_fight._has_kana(text):
        rows, rest = [], text
        while rest:
            if len(rest) <= WRAP:
                rows.append(rest)
                break
            cut = WRAP
            for i in range(WRAP, max(WRAP - 8, 0), -1):
                if rest[i - 1] in " 。、！？」":
                    cut = i
                    break
            rows.append(rest[:cut].strip())
            rest = rest[cut:].strip()
    else:
        rows, cur = [], ""
        for word in text.split():
            trial = word if not cur else cur + " " + word
            if len(trial) <= WRAP:
                cur = trial
            else:
                if cur:
                    rows.append(cur)
                cur = word
        if cur:
            rows.append(cur)
    if len(rows) > ROWS or any(len(r) > WRAP for r in rows):
        raise SystemExit(f"cj ending: line does not fit {ROWS}x{WRAP}: "
                         f"{text!r} -> {rows!r}")
    return rows


def load_lines(quote_key="cj_ending", cues=CUES):
    db = {}
    for tag in LANGS:
        with open(os.path.join(QUOTES, FILES[tag] + ".json"), encoding="utf-8") as f:
            db[tag] = json.load(f)[quote_key]
    out = {}
    for scene in (1, 2):
        key = f"scene{scene}"
        count = len(cues[scene])
        for tag in LANGS:
            src = db[tag][key]
            if len(src) != count:
                raise SystemExit(f"{quote_key}: {tag} {key} has {len(src)} "
                                 f"lines, expected {count}")
            out[(tag, scene)] = [wrap(build_fight.normalize_quote(s))
                                 for s in src]
    return out


def build_font(all_lines, out_dir):
    """all_lines: one load_lines() result per ending, CJ's first."""
    order, seen = [], set()
    for lines in all_lines:
        for scene in (1, 2):
            for tag in LANGS:
                for text in lines[(tag, scene)]:
                    for row in text:
                        for ch in row:
                            if ch not in seen:
                                seen.add(ch)
                                order.append(ch)
    hud = open(os.path.join(out_dir, "hud.chr"), "rb").read()
    kana = open(os.path.join(out_dir, "hudkana.chr"), "rb").read()
    tile = {}
    data = bytearray()
    for i, ch in enumerate(order):
        if ch == " ":
            src = b"\x00" * 16
        elif is_kana(ch):
            idx = build_fight.KANA_INDEX[ch]
            src = kana[idx * 16:(idx + 1) * 16]
        else:
            idx = build_fight.ASCII_CHARSET.index(ch)
            src = hud[idx * 16:(idx + 1) * 16]
        if len(src) != 16:
            raise SystemExit(f"cj ending: no glyph for {ch!r}")
        tile[ch] = i
        data += src + b"\x00" * 16        # 4bpp: planes 2/3 are empty
    if len(order) > 256:
        raise SystemExit(f"cj ending: {len(order)} glyphs, BG1 holds 256")
    open(os.path.join(out_dir, "cj_font.chr"), "wb").write(bytes(data))
    # BG palette 7 (CGRAM 112): 0 unused, 1 outline, 3 fill.
    def snes(c):
        return c[0] * 31 // 255 | (c[1] * 31 // 255) << 5 | \
            (c[2] * 31 // 255) << 10
    pal = [0, snes((0, 0, 0)), snes((0, 0, 0)), snes((255, 255, 255))] + [0] * 12
    open(os.path.join(out_dir, "cj_font_pal.bin"), "wb").write(
        b"".join(v.to_bytes(2, "little") for v in pal))
    return tile, len(order)


def build_stills(fprefix, art_dir, pngs, out_dir):
    """Both stills of one ending -> <fprefix>_s1/_s2 .chr/.map/.pal; sizes.

    CJ keeps the median-cut bands it shipped with; the Chun-Li/Li-Fen art has
    more hues per band (yellow tops, red sash, skin, plaid, blue headphones,
    green lawn), which median cut folds into beige and grey, so it uses
    libimagequant."""
    method = None if fprefix == "cj" else Image.Quantize.LIBIMAGEQUANT
    sizes = {}
    for name, png in zip(("s1", "s2"), pngs):
        img = letterbox(os.path.join(art_dir, png))
        n = build_endings.build_frame(None, os.path.join(out_dir, f"{fprefix}_{name}"),
                                      img=img, method=method)
        if n // 32 > MAX_ART_TILES:
            raise SystemExit(f"{fprefix} ending: {png} needs {n // 32} tiles "
                             f"> {MAX_ART_TILES}")
        print(f"  {fprefix}_{name}: {png} -> {n}B chr")
        sizes[name] = os.path.getsize(os.path.join(out_dir, f"{fprefix}_{name}.chr"))
    return sizes


def text_tables(prefix, cues, frames, lines, tile, sizes):
    """Constants, cue tables and per-language line tables/data (asm lines)."""
    inc = [f"{prefix}S1ChrLen = {sizes['s1']}\n",
           f"{prefix}S2ChrLen = {sizes['s2']}\n",
           f"{prefix}Scene1Len = {frames[1]}\n",
           f"{prefix}Scene2Len = {frames[2]}\n",
           f"{prefix}Cue1Count = {len(cues[1])}\n",
           f"{prefix}Cue2Count = {len(cues[2])}\n"]
    body = []
    for scene in (1, 2):
        body.append(f"{prefix}Cues{scene}:\n")
        for i, (a, b) in enumerate(cues[scene]):
            start = round(a * FPS)
            end = min(round(b * FPS), frames[scene])
            body.append(f"    .dw {start},{end}\n    .db {i}\n")
    for scene in (1, 2):
        body.append(f"{prefix}Lines{scene}:\n")
        for tag in LANGS:
            for i in range(len(cues[scene])):
                body.append(f"    .dl {prefix}L{scene}_{tag}_{i}\n")
    for scene in (1, 2):
        for tag in LANGS:
            for i, rows in enumerate(lines[(tag, scene)]):
                body.append(f"{prefix}L{scene}_{tag}_{i}:\n    .db {len(rows)}\n")
                for row in rows:
                    ids = ",".join(str(FONT_TILE_BASE + tile[ch]) for ch in row)
                    body.append(f"    .db {len(row)}\n    .dw {ids}\n")
    return inc, body


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else GEN
    os.makedirs(out_dir, exist_ok=True)
    check_own_art()
    all_lines = [load_lines(key, cues) for key, _p, _f, _d, _png, cues, _fr in VARIANTS]
    tile, nglyphs = build_font(all_lines, out_dir)

    for (key, prefix, fprefix, art_dir, pngs, cues, frames), lines in zip(VARIANTS, all_lines):
        sizes = build_stills(fprefix, art_dir, pngs, out_dir)
        consts, body = text_tables(prefix, cues, frames, lines, tile, sizes)
        head = ["; generated by build_cj_ending.py -- do not edit\n"]
        if prefix == "Cj":
            # Included inside cjending.asm's bank-85 code section.
            out = head + consts + body
            name = "cj_quotes.inc"
        else:
            # Included after the code section: free-placed like jl_art.inc.
            out = head + consts + [".BASE $00\n"]
            for n in (1, 2):
                out += [f'.SECTION "{prefix}EndArt{n}" SEMISUPERFREE BANKS 64-125\n',
                        f'{prefix}S{n}Chr: .INCBIN "gen_fight/{fprefix}_s{n}.chr"\n',
                        f'{prefix}S{n}Map: .INCBIN "gen_fight/{fprefix}_s{n}.map"\n',
                        f'{prefix}S{n}Pal: .INCBIN "gen_fight/{fprefix}_s{n}.pal"\n',
                        ".ENDS\n"]
            out += [f'.SECTION "{prefix}EndText" SEMISUPERFREE BANKS 64-125\n']
            out += body + [".ENDS\n"]
            name = f"{fprefix}_ending.inc"
        open(os.path.join(out_dir, name), "w").write("".join(out))
        print(f"{key}: {sum(len(v) for v in lines.values())} lines -> {name}")
    print(f"cj/cl endings: {nglyphs} shared glyphs -> {out_dir}")


if __name__ == "__main__":
    main()
