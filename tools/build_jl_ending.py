#!/usr/bin/env python3
"""Jason & Lucia's exclusive ending: full-screen stills timed to the song,
with subtitles.

Every PNG in assets/jason_lucia_ending (sorted by name) is one scene, except
the PRODUCED BY SNK card (a copy of assets/cj_ending/end21.png): the
campaign's own ending that follows shows it last, so it is skipped here.  Each
is cropped to the 4:3 picture the SNES shows (256x224 pixels at the 8:7
pixel aspect) around a per-image focus point, scaled to 256x224 and
converted by build_endings.build_frame (four 15-colour bands, same as the
other endings).  A still that is already 256x224 is used as is.

Subtitles (assets/jason_lucia_ending/quotes.md): the "jl_ending" block of
every quote pack (assets/data/quotes/*.json, one key per still, one entry per
subtitle card, the same cards in every language) drawn like CJ's ending --
the HUD typeface with its outline, rows 23-26, centred, no box -- on BG2 over
the still.  The font gets '(' and ')' drawn in the HUD style for the stage
directions.

Timing: the song (music/gta6op.mid -> assets/audio/jl/gta6op.it, real
SNESMOD length in assets/audio/jl/report.json) is shared by the stills in
proportion to the reading time of their cards (the longest Latin language,
CPS glyphs per second); a still without cards holds MIN_SCENE seconds.  Every
cut lands on a bar; jlending.asm fades in/out around each cut.  Inside a
still the cards share its visible time by reading time, except the ones in
END_CARDS (the phone ringing on Jason's still), which close the still.

Outputs (GEN_DIR defaults to build/gen_fight):
  jl_sN.chr/.map/.pal   scene N (N = 1..count)
  jl_font.chr           subtitle glyphs (4bpp, tile 0 blank; BG2 tiles $2000)
  jl_ending.inc         scene count, tile lengths, frame schedule, cue table
                        and the art address tables (in jlending.asm's code)
  jl_art.inc            one free-placed ROM section per scene + the text
"""
import json
import os
import re
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "jason_lucia_ending")
REPORT = os.path.join(ROOT, "assets", "audio", "jl", "report.json")
SNK_CARD = os.path.join(ROOT, "assets", "cj_ending", "end21.png")
QUOTES = os.path.join(ROOT, "assets", "data", "quotes")
GEN = os.path.join(ROOT, "build", "gen_fight")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import build_endings  # noqa: E402
import build_fight  # noqa: E402
from build_cj_ending import wrap  # noqa: E402

WIDTH, HEIGHT = 256, 224
DISPLAY_ASPECT = 4 / 3          # 256x224 shown with 8:7 pixels
FPS = 60.0988                   # NTSC frame rate: one ending tick per frame
# The S-DSP (and Snes9x) run at ~32040 Hz, not the nominal 32000, and
# SNESMOD's timer comes from the same clock: the song plays 0.125% faster
# than its nominal length (0.26 s over the 3:36 song, measured).
APU_SPEED = 32040 / 32000
FADE = 32                       # frames per fade (jlending.asm: level = n/2)
MAX_TILES = 896                 # VRAM $4000-$77FF (map at $7800)
# Crop focus (0..1 across the axis that gets cropped): keep faces in frame.
FOCUS = {"03.png": 0.42, "05.png": 0.30, "06.png": 0.0}

LANGS = tuple(tag for _fname, tag in build_fight.QUOTE_LANGS)
FILES = {tag: fname for fname, tag in build_fight.QUOTE_LANGS}
LATIN = tuple(t for t in LANGS if t != "ja")
CPS = 16.5                      # reading speed (glyphs/s) of the longest Latin card
MIN_CARD = 1.6                  # seconds on screen, however short
CARD_GAP = 0.2                  # blank between two cards, seconds
LEAD = 0.4                      # still visible before the first card / after the last
MIN_SCENE = 10.0                # a still with no (or only END_CARDS) text
END_CARDS = {"05.png": (1.8, 0.35)}   # card seconds, gap: the closing rings
MAX_GLYPHS = 255                # tile ids are bytes, tile 0 is the blank


def frame(path):
    im = Image.open(path).convert("RGB")
    if im.size == (WIDTH, HEIGHT):
        return im
    w, h = im.size
    focus = FOCUS.get(os.path.basename(path), 0.5)
    if w / h > DISPLAY_ASPECT:                    # too wide: crop the sides
        cw = round(h * DISPLAY_ASPECT)
        x = round((w - cw) * focus)
        im = im.crop((x, 0, x + cw, h))
    else:                                         # too tall: crop top/bottom
        ch = round(w / DISPLAY_ASPECT)
        y = round((h - ch) * focus)
        im = im.crop((0, y, w, y + ch))
    return im.resize((WIDTH, HEIGHT), Image.LANCZOS)


# ---- text -----------------------------------------------------------------
def normalize(text):
    """build_fight.normalize_quote, keeping '(' and ')' (the HUD font has
    none; the subtitle font draws them)."""
    text = text.replace("（", "(").replace("）", ")")
    out = []
    for piece in re.split(r"([()])", text):
        if piece in "()" and piece:
            out.append(piece)
            continue
        norm = build_fight.normalize_quote(piece)
        if norm:
            lead = " " if piece[:1].isspace() else ""
            tail = " " if piece[-1:].isspace() else ""
            out.append(lead + norm + tail)
    return re.sub(r"\s+", " ", "".join(out)).strip()


def load_cards(pngs):
    """{(tag, png): [rows per card]} -- every language, every still."""
    db = {}
    for tag in LANGS:
        with open(os.path.join(QUOTES, FILES[tag] + ".json"), encoding="utf-8") as f:
            db[tag] = json.load(f)["jl_ending"]
    keys = {os.path.splitext(p)[0] for p in pngs}
    cards = {}
    for tag in LANGS:
        extra = set(db[tag]) - keys
        if extra:
            raise SystemExit(f"jl ending: {tag} has text for unknown stills {sorted(extra)}")
        for png in pngs:
            key = os.path.splitext(png)[0]
            src = db[tag].get(key, [])
            want = len(db["en"].get(key, []))
            if len(src) != want:
                raise SystemExit(f"jl ending: {tag} {key} has {len(src)} cards, en has {want}")
            cards[(tag, png)] = [wrap(normalize(s)) for s in src]
    return cards


# HUD glyph style: 2bpp, fill = 3, outline = 1 (left/right, plus the row
# under the stroke).  Fill masks for the two marks the HUD font lacks.
PAREN_FILL = {
    "(": ["...33...", "..33....", ".33.....", ".33.....",
          ".33.....", "..33....", "...33...", "........"],
}
PAREN_FILL[")"] = [row[::-1] for row in PAREN_FILL["("]]


def drawn_glyph(ch):
    fill = [[c == "3" for c in row] for row in PAREN_FILL[ch]]
    px = [[0] * 8 for _ in range(8)]
    for y in range(8):
        for x in range(8):
            if fill[y][x]:
                px[y][x] = 3
    for y in range(8):
        for x in range(8):
            if px[y][x]:
                continue
            near = any(0 <= y + dy < 8 and 0 <= x + dx < 8 and fill[y + dy][x + dx]
                       for dy, dx in ((0, -1), (0, 1), (-1, 0), (-1, -1), (-1, 1)))
            if near:
                px[y][x] = 1
    out = bytearray()
    for y in range(8):
        lo = hi = 0
        for x in range(8):
            lo |= (px[y][x] & 1) << (7 - x)
            hi |= (px[y][x] >> 1) << (7 - x)
        out += bytes((lo, hi))
    return bytes(out)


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
        raise SystemExit(f"jl ending: {len(order)} glyphs > {MAX_GLYPHS}")
    hud = open(os.path.join(out_dir, "hud.chr"), "rb").read()
    kana = open(os.path.join(out_dir, "hudkana.chr"), "rb").read()
    data = bytearray(32)                          # tile 0: blank (and space)
    tile = {" ": 0}
    for i, ch in enumerate(order, 1):
        if ch in PAREN_FILL:
            src = drawn_glyph(ch)
        elif ch in build_fight.KANA_INDEX:
            idx = build_fight.KANA_INDEX[ch]
            src = kana[idx * 16:(idx + 1) * 16]
        elif ch in build_fight.ASCII_CHARSET:
            idx = build_fight.ASCII_CHARSET.index(ch)
            src = hud[idx * 16:(idx + 1) * 16]
        else:
            src = b""
        if len(src) != 16:
            raise SystemExit(f"jl ending: no glyph for {ch!r}")
        tile[ch] = i
        data += src + b"\x00" * 16                # 4bpp: planes 2/3 empty
    open(os.path.join(out_dir, "jl_font.chr"), "wb").write(bytes(data))
    return tile


def reading(rows_by_lang):
    """seconds a card needs: the longest Latin translation at CPS"""
    n = max(sum(len(r) for r in rows_by_lang[t]) for t in LATIN)
    return max(MIN_CARD, n / CPS)


# ---- schedule -----------------------------------------------------------------
def schedule(pngs, cards):
    """Scene start frames (+ the end frame) and the cue list
    [(start, end, card id)] in frames from the song start."""
    song = json.load(open(REPORT))
    beat, beats = song["beatSeconds"] / APU_SPEED, song["musicBeats"]
    song_s = beats * beat
    fade_s = FADE / FPS
    need, timed = [], []
    for png in pngs:
        n = len(cards[("en", png)])
        if n == 0 or png in END_CARDS:
            need.append(MIN_SCENE)
            timed.append([])
            continue
        t = [reading({tag: cards[(tag, png)][i] for tag in LANGS}) for i in range(n)]
        timed.append(t)
        need.append(sum(t) + CARD_GAP * (n - 1) + 2 * (fade_s + LEAD))
    if sum(need) > song_s:
        raise SystemExit(f"jl ending: the text needs {sum(need):.1f} s, the song "
                         f"is {song_s:.1f} s")
    # The spare time goes to the stills with text, in proportion.
    spare = song_s - sum(need)
    texty = sum(n for n, t in zip(need, timed) if t)
    want = [n + (spare * n / texty if t else 0) for n, t in zip(need, timed)]
    bar_s = 4 * beat
    starts, acc = [0], 0.0
    for w in want[:-1]:
        acc += w
        starts.append(round(round(acc / bar_s) * bar_s * FPS))
    starts.append(round(song_s * FPS))            # song end: next ending
    for i, (a, b) in enumerate(zip(starts, starts[1:])):
        if (b - a) / FPS < need[i] - bar_s / 2 - 0.05:
            raise SystemExit(f"jl ending: {pngs[i]} got {(b - a) / FPS:.1f} s, "
                             f"needs {need[i]:.1f} s")
    cues, card_id = [], 0
    for i, png in enumerate(pngs):
        a, b = starts[i], starts[i + 1]
        n = len(cards[("en", png)])
        if png in END_CARDS:
            dur, gap = END_CARDS[png]
            end = b - FADE - round(LEAD * FPS)
            spans = []
            for _ in range(n):
                spans.append((end - round(dur * FPS), end))
                end -= round((dur + gap) * FPS)
            for s, e in reversed(spans):
                cues.append((s, e, card_id))
                card_id += 1
            continue
        if not n:
            continue
        t = timed[i]
        lo = a + FADE + round(LEAD * FPS)
        hi = b - FADE - round(LEAD * FPS)
        gap = round(CARD_GAP * FPS)
        room = hi - lo - gap * (n - 1)
        scale = room / sum(t)
        pos = lo
        for k, sec in enumerate(t):
            length = round(sec * scale) if k < n - 1 else hi - pos
            cues.append((pos, pos + length - 1, card_id))
            card_id += 1
            pos += length + gap
    return starts, song_s, cues


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else GEN
    os.makedirs(out_dir, exist_ok=True)
    card = open(SNK_CARD, "rb").read()
    pngs = sorted(f for f in os.listdir(ASSETS) if f.lower().endswith(".png")
                  and open(os.path.join(ASSETS, f), "rb").read() != card)
    if not pngs:
        raise SystemExit(f"jl ending: no PNG in {ASSETS}")
    cards = load_cards(pngs)
    tile = build_font(cards, out_dir)
    inc = ["; generated by build_jl_ending.py -- do not edit\n",
           f"JlSceneCount = {len(pngs)}\n",
           f"JlFade = {FADE}\n",
           f"JlFontLen = {os.path.getsize(os.path.join(out_dir, 'jl_font.chr'))}\n"]
    for i, png in enumerate(pngs, 1):
        n = build_endings.build_frame(None, os.path.join(out_dir, f"jl_s{i}"),
                                      img=frame(os.path.join(ASSETS, png)))
        if n // 32 > MAX_TILES:
            raise SystemExit(f"jl ending: {png} needs {n // 32} tiles > {MAX_TILES}")
        inc.append(f"JlS{i}ChrLen = {n}\n")
        print(f"  jl_s{i}: {png} -> {n // 32} tiles")
    starts, song_s, cues = schedule(pngs, cards)
    count = len(pngs)
    # Frame schedule: scene N starts at JlStarts[N]; the last entry is the
    # song end (back to the title).
    inc.append("JlStarts:\n")
    inc.extend(f"    .dw {f}\n" for f in starts)
    # Cues, sorted: first frame, last frame (inclusive), card id.
    inc.append(f"JlCueCount = {len(cues)}\nJlCues:\n")
    inc.extend(f"    .dw {s},{e}\n    .db {c}\n" for s, e, c in cues)
    for table, kind in (("JlArtChr", "Chr"), ("JlArtMap", "Map"), ("JlArtPal", "Pal")):
        inc.append(f"{table}:\n    .dl " +
                   ", ".join(f"JlS{i}{kind}" for i in range(1, count + 1)) + "\n")
    inc.append("JlArtLen:\n    .dw " +
               ", ".join(f"JlS{i}ChrLen" for i in range(1, count + 1)) + "\n")
    open(os.path.join(out_dir, "jl_ending.inc"), "w").write("".join(inc))
    # One section per scene (<= 30 KiB each); the linker places them in any
    # free space of banks 64-125 (CPU $40-$7D), after the fixed sections.
    art = ["; generated by build_jl_ending.py -- do not edit\n", ".BASE $00\n"]
    for i in range(1, count + 1):
        art += [f'.SECTION "JlArt{i}" SEMISUPERFREE BANKS 64-125\n',
                f'JlS{i}Chr: .INCBIN "gen_fight/jl_s{i}.chr"\n',
                f'JlS{i}Map: .INCBIN "gen_fight/jl_s{i}.map"\n',
                f'JlS{i}Pal: .INCBIN "gen_fight/jl_s{i}.pal"\n',
                ".ENDS\n"]
    # Text: JlLines[lang * JlCueCount + card] -> rows (.db count, then per
    # row .db glyphs, .db tile ids); the font, in the same section.
    ordered = [(tag, png, k) for tag in LANGS for png in pngs
               for k in range(len(cards[(tag, png)]))]
    art += ['.SECTION "JlText" SEMISUPERFREE BANKS 64-125\n',
            'JlFont: .INCBIN "gen_fight/jl_font.chr"\n', "JlLines:\n"]
    art += [f"    .dl JlT_{tag}_{i % len(cues)}\n"
            for i, (tag, _png, _k) in enumerate(ordered)]
    for i, (tag, png, k) in enumerate(ordered):
        rows = cards[(tag, png)][k]
        art.append(f"JlT_{tag}_{i % len(cues)}:\n    .db {len(rows)}\n")
        for row in rows:
            art.append(f"    .db {len(row)}, " + ",".join(str(tile[c]) for c in row) + "\n")
    art.append(".ENDS\n")
    if len(ordered) != len(LANGS) * len(cues):
        raise SystemExit("jl ending: card count differs between languages")
    open(os.path.join(out_dir, "jl_art.inc"), "w").write("".join(art).replace("JlT_pt-BR", "JlT_pt"))
    secs = [round((b - a) / FPS, 1) for a, b in zip(starts, starts[1:])]
    print(f"jl ending: {len(pngs)} scenes over {song_s:.1f} s -> {secs} s, "
          f"{len(cues)} cards x {len(LANGS)} languages, {len(tile) - 1} glyphs")


if __name__ == "__main__":
    main()
