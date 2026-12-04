#!/usr/bin/env python3
"""CJ's exclusive ending: two Chun-Li-style scenes.

The PRODUCED BY SNK card is not part of it: the campaign's own ending that
follows (credits or the special SURVIVOR ending) shows it last.

The two 384x224 stills are letterboxed into the 256x224 ending pipeline
(build_endings.build_frame, four 15-colour bands) with a black bar at the
bottom for subtitles.  The subtitles are the CJ lines stored under
"cj_ending" in assets/data/quotes/*.json (the same five language packs the
victory quotes use); each language is baked into tile-id rows over a 4bpp
copy of the fight HUD font (ASCII from hud.chr, kana from hudkana.chr), so
the ending uses the exact win-quote typeface without any runtime glyph
cache.

Outputs (GEN_DIR defaults to build/gen_fight):
  cj_s1.chr/.map/.pal    scene 1 still (cemetery)
  cj_s2.chr/.map/.pal    scene 2 still (hero outfit)
  cj_font.chr            4bpp glyphs (deduped, tile 0 = space)
  cj_font_pal.bin        16-colour subtitle palette (BG palette 7)
  cj_quotes.inc          cue tables + per-language line tables and data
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
LANGS = tuple(tag for _fname, tag in build_fight.QUOTE_LANGS)
FILES = {tag: fname for fname, tag in build_fight.QUOTE_LANGS}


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


def load_lines():
    db = {}
    for tag in LANGS:
        with open(os.path.join(QUOTES, FILES[tag] + ".json"), encoding="utf-8") as f:
            db[tag] = json.load(f)["cj_ending"]
    out = {}
    for scene in (1, 2):
        key = f"scene{scene}"
        count = len(CUES[scene])
        for tag in LANGS:
            src = db[tag][key]
            if len(src) != count:
                raise SystemExit(f"cj ending: {tag} {key} has {len(src)} "
                                 f"lines, expected {count}")
            out[(tag, scene)] = [wrap(build_fight.normalize_quote(s))
                                 for s in src]
    return out


def build_font(lines, out_dir):
    order, seen = [], set()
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


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else GEN
    os.makedirs(out_dir, exist_ok=True)
    lines = load_lines()
    tile, nglyphs = build_font(lines, out_dir)

    for name, png in (("s1", "cj_end1_cemiterio.png"),
                      ("s2", "cj_end2_heroi.png")):
        img = letterbox(os.path.join(ASSETS, png))
        n = build_endings.build_frame(None, os.path.join(out_dir, "cj_" + name),
                                      img=img)
        if n // 32 > MAX_ART_TILES:
            raise SystemExit(f"cj ending: {png} needs {n // 32} tiles > {MAX_ART_TILES}")
        print(f"  cj_{name}: {png} -> {n}B chr")

    sizes = {}
    for name in ("s1", "s2"):
        sizes[name] = os.path.getsize(os.path.join(out_dir, f"cj_{name}.chr"))
    inc = ["; generated by build_cj_ending.py -- do not edit\n",
           f"CjS1ChrLen = {sizes['s1']}\n",
           f"CjS2ChrLen = {sizes['s2']}\n",
           f"CjScene1Len = {SCENE_FRAMES[1]}\n",
           f"CjScene2Len = {SCENE_FRAMES[2]}\n",
           f"CjCue1Count = {len(CUES[1])}\n",
           f"CjCue2Count = {len(CUES[2])}\n"]
    for scene in (1, 2):
        inc.append(f"CjCues{scene}:\n")
        for i, (a, b) in enumerate(CUES[scene]):
            start = a * FPS
            end = min(b * FPS, SCENE_FRAMES[scene])
            inc.append(f"    .dw {start},{end}\n    .db {i}\n")
    for scene in (1, 2):
        inc.append(f"CjLines{scene}:\n")
        for tag in LANGS:
            for i in range(len(CUES[scene])):
                inc.append(f"    .dl CjL{scene}_{tag}_{i}\n")
    for scene in (1, 2):
        for tag in LANGS:
            for i, rows in enumerate(lines[(tag, scene)]):
                inc.append(f"CjL{scene}_{tag}_{i}:\n    .db {len(rows)}\n")
                for row in rows:
                    ids = ",".join(str(FONT_TILE_BASE + tile[ch]) for ch in row)
                    inc.append(f"    .db {len(row)}\n    .dw {ids}\n")
    open(os.path.join(out_dir, "cj_quotes.inc"), "w").write("".join(inc))
    print(f"cj ending: {nglyphs} glyphs, {sum(len(v) for v in lines.values())} "
          f"lines -> {out_dir}")


if __name__ == "__main__":
    main()
