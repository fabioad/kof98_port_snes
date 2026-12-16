#!/usr/bin/env python3
"""Dr. Doom's exclusive campaign ending: three full-screen stills
(assets/dr_doom_ending/01..03.png) timed to his MSU-1 song
(assets/dr_doom_ending/doom_reed_trilha_musica.mp3, track 4 built by
tools/build_doom_msu.py), with subtitles.

Same engine look as Jason & Lucia's ending (jlending.asm): the stills are
256x224, so they fill the screen as is and are converted by
build_endings.build_frame (four 15-colour bands); subtitles are baked per
language from the "drdoom_ending" block of the quote packs, HUD typeface
with its outline, centred, no box -- but on three rows (24-26, y=192..215),
the clear band under the body pile, and with the fill colour flipped on the
dark portrait (scene 3).

Timing: the song is 65.43 s.  The two narrative stills -- the pile of the
fallen and Doom on his throne above them -- share the song in two equal
halves (0-29 s and 29-57 s); the portrait closes it (57 s -> song end).
Every cut fades out and back in over FADE frames (1.0 s, level = frames/4,
capped at 15); the song itself ends on its own 5 s fade.

Outputs (GEN_DIR defaults to build/gen_fight):
  dd_sN.chr/.map/.pal   scene N (N = 1..3)
  dd_font.chr           subtitle glyphs (4bpp, tile 0 blank; BG2 tiles $2000)
  dd_ending.inc         scene count, tile lengths, frame schedule, cue table,
                        text palettes and the art address tables
  dd_art.inc            one free-placed ROM section per scene + the text
"""
import json
import os
import re
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "dr_doom_ending")
MUSIC = os.path.join(ASSETS, "doom_reed_trilha_musica.mp3")
QUOTES = os.path.join(ROOT, "assets", "data", "quotes")
GEN = os.path.join(ROOT, "build", "gen_fight")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import build_endings  # noqa: E402
import build_fight  # noqa: E402
import build_jl_ending  # noqa: E402  (normalize: parens + quote folding)

WIDTH, HEIGHT = 256, 224
FPS = 60.0988                   # NTSC frame rate: one ending tick per frame
FADE = 60                       # frames each way (level = n/4, cap 15)
MAX_TILES = 896                 # VRAM $4000-$77FF (map at $7800)
ROWS, WRAP = 3, 30              # subtitle grid: screen rows 24..26
KEY = "drdoom_ending"
SONG_FALLBACK = 65.4338         # seconds; ffprobe is used when available
SPLIT = (29.0, 57.0)            # scene 1 / 2 / 3 boundaries in seconds
LEAD = 0.2                      # still visible before the first card / after the last
CARD_GAP = 0.2                  # blank between two cards, seconds
CPS = 16.5                      # reading speed (glyphs/s) of the longest Latin card
MIN_CARD = 1.6                  # seconds on screen, however short
MAX_GLYPHS = 255                # tile ids are bytes, tile 0 is the blank
# Text palettes (BG palette 7, CGRAM 112): index 1 = outline, index 3 = fill
# (the HUD glyphs draw with colours 1 and 3).  Scenes 1-2 are white stills
# (black fill); scene 3 is the dark portrait (white fill, black outline).
PAL_LIGHT = [0x0000, 0x7FFF, 0x0000, 0x0000]
PAL_DARK = [0x0000, 0x0000, 0x0000, 0x7FFF]

LANGS = tuple(tag for _fname, tag in build_fight.QUOTE_LANGS)
FILES = {tag: fname for fname, tag in build_fight.QUOTE_LANGS}
LATIN = tuple(t for t in LANGS if t != "ja")


def song_seconds():
    try:
        out = subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration",
             "-of", "csv=p=0", MUSIC], check=True, capture_output=True,
            text=True).stdout.strip()
        return float(out)
    except Exception:
        return SONG_FALLBACK


def frame(path):
    im = Image.open(path).convert("RGB")
    if im.size != (WIDTH, HEIGHT):
        raise SystemExit(f"doom ending: {path} is {im.size}, expected 256x224")
    return im


# ---- text -----------------------------------------------------------------
def normalize(text):
    return build_jl_ending.normalize(text)


def wrap_rows(text):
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
        raise SystemExit(f"doom ending: line does not fit {ROWS}x{WRAP}: "
                         f"{text!r} -> {rows!r}")
    return rows


def load_cards(pngs):
    """{(tag, png): [rows per card]} -- every language, every still."""
    db = {}
    for tag in LANGS:
        with open(os.path.join(QUOTES, FILES[tag] + ".json"),
                  encoding="utf-8") as f:
            db[tag] = json.load(f)[KEY]
    keys = {os.path.splitext(p)[0] for p in pngs}
    cards = {}
    for tag in LANGS:
        extra = set(db[tag]) - keys
        if extra:
            raise SystemExit(f"doom ending: {tag} has text for unknown "
                             f"stills {sorted(extra)}")
        for png in pngs:
            key = os.path.splitext(png)[0]
            src = db[tag].get(key, [])
            want = len(db["en"].get(key, []))
            if len(src) != want:
                raise SystemExit(f"doom ending: {tag} {key} has {len(src)} "
                                 f"cards, en has {want}")
            cards[(tag, png)] = [wrap_rows(normalize(s)) for s in src]
    return cards


def build_font(cards, out_dir):
    """-> {glyph: tile id}.  Tile 0 is blank (empty BG2 cells)."""
    order = []
    for rows_list in cards.values():
        for rows in rows_list:
            for row in rows:
                for ch in row:
                    if ch != " " and ch not in order:
                        order.append(ch)
    if len(order) > MAX_GLYPHS:
        raise SystemExit(f"doom ending: {len(order)} glyphs > {MAX_GLYPHS}")
    hud = open(os.path.join(out_dir, "hud.chr"), "rb").read()
    kana = open(os.path.join(out_dir, "hudkana.chr"), "rb").read()
    data = bytearray(32)                          # tile 0: blank (and space)
    tile = {" ": 0}
    for i, ch in enumerate(order, 1):
        if ch in build_fight.KANA_INDEX:
            idx = build_fight.KANA_INDEX[ch]
            src = kana[idx * 16:(idx + 1) * 16]
        elif ch in build_fight.ASCII_CHARSET:
            idx = build_fight.ASCII_CHARSET.index(ch)
            src = hud[idx * 16:(idx + 1) * 16]
        else:
            src = b""
        if len(src) != 16:
            raise SystemExit(f"doom ending: no glyph for {ch!r}")
        tile[ch] = i
        data += src + b"\x00" * 16                # 4bpp: planes 2/3 empty
    open(os.path.join(out_dir, "dd_font.chr"), "wb").write(bytes(data))
    return tile


def reading(rows_by_lang):
    """seconds a card needs: the longest Latin translation at CPS"""
    n = max(sum(len(r) for r in rows_by_lang[t]) for t in LATIN)
    return max(MIN_CARD, n / CPS)


# ---- schedule -----------------------------------------------------------------
def schedule(pngs, cards):
    """Scene start frames (+ the end frame) and the cue list
    [(start, end, card id)] in frames from the song start."""
    song_s = song_seconds()
    song_frames = round(song_s * FPS)
    starts = [0] + [round(s * FPS) for s in SPLIT] + [song_frames]
    cues, card_id = [], 0
    lead = round(LEAD * FPS)
    gap = round(CARD_GAP * FPS)
    for i, png in enumerate(pngs):
        a, b = starts[i], starts[i + 1]
        n = len(cards[("en", png)])
        if not n:
            continue
        t = [reading({tag: cards[(tag, png)][k] for tag in LANGS})
             for k in range(n)]
        lo = a + FADE + lead
        hi = b - FADE - lead
        room = hi - lo - gap * (n - 1)
        need = sum(t) * FPS
        if need > room:
            raise SystemExit(f"doom ending: {png} text needs {need / FPS:.1f} s, "
                             f"room is {room / FPS:.1f} s")
        scale = room / need
        pos = lo
        for k, sec in enumerate(t):
            length = round(sec * FPS * scale) if k < n - 1 else hi - pos
            cues.append((pos, pos + length - 1, card_id))
            card_id += 1
            pos += length + gap
    return starts, song_s, cues


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else GEN
    os.makedirs(out_dir, exist_ok=True)
    pngs = sorted(f for f in os.listdir(ASSETS) if f.lower().endswith(".png"))
    if not pngs:
        raise SystemExit(f"doom ending: no PNG in {ASSETS}")
    cards = load_cards(pngs)
    tile = build_font(cards, out_dir)
    inc = ["; generated by build_doom_ending.py -- do not edit\n",
           f"DdSceneCount = {len(pngs)}\n",
           f"DdFade = {FADE}\n",
           f"DdFontLen = {os.path.getsize(os.path.join(out_dir, 'dd_font.chr'))}\n"]
    for i, png in enumerate(pngs, 1):
        n = build_endings.build_frame(None, os.path.join(out_dir, f"dd_s{i}"),
                                      img=frame(os.path.join(ASSETS, png)))
        if n // 32 > MAX_TILES:
            raise SystemExit(f"doom ending: {png} needs {n // 32} tiles "
                             f"> {MAX_TILES}")
        inc.append(f"DdS{i}ChrLen = {n}\n")
        print(f"  dd_s{i}: {png} -> {n // 32} tiles")
    starts, song_s, cues = schedule(pngs, cards)
    count = len(pngs)
    inc.append("DdStarts:\n")
    inc.extend(f"    .dw {f}\n" for f in starts)
    inc.append(f"DdCueCount = {len(cues)}\nDdCues:\n")
    inc.extend(f"    .dw {s},{e}\n    .db {c}\n" for s, e, c in cues)
    for table, kind in (("DdArtChr", "Chr"), ("DdArtMap", "Map"),
                        ("DdArtPal", "Pal")):
        inc.append(f"{table}:\n    .dl " +
                   ", ".join(f"DdS{i}{kind}" for i in range(1, count + 1)) + "\n")
    inc.append("DdArtLen:\n    .dw " +
               ", ".join(f"DdS{i}ChrLen" for i in range(1, count + 1)) + "\n")
    for name, pal in (("DdPalLight", PAL_LIGHT), ("DdPalDark", PAL_DARK)):
        words = pal + [0] * (16 - len(pal))
        inc.append(f"{name}:\n    .dw " +
                   ", ".join(f"${w:04X}" for w in words) + "\n")
    open(os.path.join(out_dir, "dd_ending.inc"), "w").write("".join(inc))
    art = ["; generated by build_doom_ending.py -- do not edit\n", ".BASE $00\n"]
    for i in range(1, count + 1):
        art += [f'.SECTION "DdArt{i}" SEMISUPERFREE BANKS 64-125\n',
                f'DdS{i}Chr: .INCBIN "gen_fight/dd_s{i}.chr"\n',
                f'DdS{i}Map: .INCBIN "gen_fight/dd_s{i}.map"\n',
                f'DdS{i}Pal: .INCBIN "gen_fight/dd_s{i}.pal"\n',
                ".ENDS\n"]
    ordered = [(tag, png, k) for tag in LANGS for png in pngs
               for k in range(len(cards[(tag, png)]))]
    art += ['.SECTION "DdText" SEMISUPERFREE BANKS 64-125\n',
            'DdFont: .INCBIN "gen_fight/dd_font.chr"\n', "DdLines:\n"]
    art += [f"    .dl DdT_{tag}_{i}\n" for i, (tag, _png, _k) in enumerate(ordered)]
    for i, (tag, png, k) in enumerate(ordered):
        rows = cards[(tag, png)][k]
        art.append(f"DdT_{tag}_{i}:\n    .db {len(rows)}\n")
        for row in rows:
            art.append(f"    .db {len(row)}, " +
                       ",".join(str(tile[c]) for c in row) + "\n")
    art.append(".ENDS\n")
    if len(ordered) != len(LANGS) * len(cues):
        raise SystemExit("doom ending: card count differs between languages")
    open(os.path.join(out_dir, "dd_art.inc"), "w").write("".join(art))
    secs = [round((b - a) / FPS, 1) for a, b in zip(starts, starts[1:])]
    print(f"doom ending: {len(pngs)} scenes over {song_s:.1f} s -> {secs} s, "
          f"{len(cues)} cards x {len(LANGS)} languages, {len(tile) - 1} glyphs")


if __name__ == "__main__":
    main()
