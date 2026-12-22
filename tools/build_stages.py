#!/usr/bin/env python3
"""Emit the SNES BG1 data of every stage.

The stages come ready from assets/stages/stages_n64 (tools/stage_n64_quant.py,
see the README there): tiles, 64x32 map, three palettes, animation pool and
clips, in one set per FIGHTER SCALE (arcade/ and snes/).  Nothing is
quantised here; the build only checks the budgets, places the blobs and
writes the tables:

  stages/stgNN.*      chr / map / pal / _anim.chr of the ARCADE set
  stages_snes/stgNN.* chr / map / pal of the SNES set
  stages_tab.inc      StageTab descriptor rows (chr/len/map/pal + 3 banks)
  stages.inc          FORCE .BANK/.SECTION blobs holding the stage data
  stage_anim.inc      StgAnimTab -> per-stage clip lists + clip descriptors
  stgmods.inc         ModTab: soundbank module index per stage

The SNES clips are placed by tools/build_stage_anim_snes.py.

Stage blobs sit in the banks listed in FREE_BANKS; each bank contributes
the CPU window $8000-$FFFF (32 KiB) so a stage takes one bank.

KOF_STATIC_STAGES=1 (test profile) still converts the 256x224 PNGs of
stages_bitmap_256 with emit_stage_256.  emit_stage, the lossless converter of
512x224 indexed PNGs, is kept for the v2 art tools (tools/stage_v2, ...).
"""
import glob
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sff import snes_pal, tiles4bpp

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
N64_DIR = os.path.join(ROOT, "assets/stages/stages_n64")
STATIC = os.environ.get("KOF_STATIC_STAGES") == "1"
# The PNG names define the stage order (sorted_stage_paths).
PNG_DIR = (os.path.join(ROOT, "assets/stages/stages_bitmap_256") if STATIC
           else os.path.join(N64_DIR, "arcade"))
OUT = os.path.join(ROOT, "build/gen_fight")

MAX_TILES = 512                     # BG1CHR $0000-$1FFF = 16 KiB
STAGE_BG_PALETTE = 2                # BG3 HUD uses CGRAM colours 12-31
STAGE_NPAL = 3                      # StagePick uploads BG palettes 2-4
STAGE_NCOL = 15                     # 15 art colours + transparent per group
# v2 art only (emit_stage/emit_stage_256); the N64 packs need no offset.
# Per-stage vertical placement inside the 64x32 BG1 map, in 8 px rows.  A
# positive value moves the stage art down (the fighters themselves are not
# moved).  The map is 32 rows tall and the art uses 28, so up to 4 rows fit;
# the duplicated top band sits behind the HUD.
# v2 already aligns the arcade floor to GROUND_Y.  China is the exception:
# the arcade draws BG 25 (the boat's front deck lip) on layerno 1, *in front*
# of the fighters.  The SNES port flattens every layer into BG1, which always
# renders behind the OBJ fighters, so the lip crossed behind their shins and
# they looked like they stood on the outer hull ("outside the boat").
# Two rows (16 px) put the lip just below GROUND_Y: the fighters now stand on
# the deck behind the front edge without reverting the v2 art.
STAGE_YOFS = {
    "KOF98-ChinaStage": 2,          # 16 px: front deck lip under the feet
}
# file banks >= 64 map into the CPU $00-$3D:$8000 windows under ExHiROM;
# 45-49 stay free for the SNESMOD soundbank (it wants banks < 64).
FREE_BANKS = [65, 66, 67, 68, 69, 90, 91, 92, 93, 94]

# JpnStreet stays stage 0 -- its crowd clips were tuned first.
ORDER_FIRST = ["KOF98-JpnStreetStage"]

# stage name -> music module .mid source under music/  (module idx = stage+1)
# Canonical KOF'98 stage themes.  Esaka is stage 0 (reused verbatim); the
# other nine follow the arcade team themes, keeping one song per stage.
STAGE_SONGS = {
    "KOF98-JpnStreetStage":  "EsakaVer3.mid",      # Hero Team   -- Esaka?
    "KOF98-ChinaStage":      "kof98_dora.mid",     # Psycho      -- Shin! Senritsu no Dora
    "KOF98-JpnTempleStage":  "KOF98Arashi2.mid",   # Yagami      -- Arashi no Saxophone 2
    "KOF98-KoreaStage":      "kof98_stown.mid",    # Kim         -- Soul Town
    "KOF98-Mid.EastStage":   "Rumbling.mid",       # Ikari       -- Rumbling on the City
    "KOF98-RugalStage":      "rugalomega98.mid",   # Rugal       -- The R.D.
    "KOF98-SpainStage":      "Fairy98.mid",        # Women       -- Fairy
    "KOF98-USAWharfStage":   "Ryu-ko_Final.mid",   # Art of Fight
    "KOF98-USAWharfStage-B": "KOF98Slum.mid",      # American Sports -- Slum No. 5
    "KOF98-USAYardStage":    "Kurikinton_Gomame_Guitar_Ver_.mid",  # Fatal Fury
}

# CRYSTAL is the secret SURVIVOR-ending theme (SvEndEnter -> SONG_CRYSTAL),
# so it must never be part of the stage rotation.  If a stage is ever mapped
# to it, use Art of Fight instead.
SECRET_STAGE_SONGS = {"kof00_crystal.mid"}
ART_OF_FIGHT_MIDI = "Ryu-ko_Final.mid"


def stage_song(name):
    """MIDI used by a stage, excluding the secret ending theme."""
    midi = STAGE_SONGS.get(name)
    return ART_OF_FIGHT_MIDI if midi in SECRET_STAGE_SONGS else midi


BG1MAP = 0x4800                     # VRAM word of the 64x32 stage map
DYN_BASE = 704                      # first dynamic BG1 tile ($2C00 word)
DYN_MAX = 704 + 160                 # $2C00..$3FFF words -> 160 tiles
SNES_TILES = 321                    # reserved blank tile + 320 art tiles
MAX_POSES = 8                       # LSPC auto-animation counter
MAX_CLIPS = 8                       # per stage, as the quantiser emits them


def _flip(tile, h, v):
    """64 raw indices (8x8 row major) -> flipped tile."""
    rows = [tile[r * 8:(r + 1) * 8] for r in range(8)]
    if h:
        rows = [r[::-1] for r in rows]
    if v:
        rows = rows[::-1]
    return b"".join(rows)


# flip bit values of a BG tilemap word (bit 15 / priority stays 0)
FLIPS = [("noflip", lambda t: t), ("h", lambda t: _flip(t, True, False)),
         ("v", lambda t: _flip(t, False, True)),
         ("hv", lambda t: _flip(t, True, True))]
FLIPBITS = [0, 0x4000, 0x8000, 0xC000]


def emit_stage(path, seed_blank=False, yofs_override=None, art_tiles=None):
    """512x224 indexed PNG -> (chr, map64x32, pal96B, pixel indices).

    Pixel value = palette group * 15 + colour; every 8x8 tile belongs to one
    group.  The group selects BG palette 2+group, so the three stage
    palettes that StagePick uploads each hold up to 15 colours.  Tiles are
    reused across H/V flips and across palette groups (same pattern, other
    palette bits), which saves room inside the 512-tile budget."""
    from PIL import Image
    img = Image.open(path)
    assert img.mode == "P" and img.size == (512, 224), \
        f"{path}: needs a 512x224 indexed PNG"
    cols = img.getcolors(1 << 24)
    assert len(cols) <= STAGE_NCOL * STAGE_NPAL, \
        f"{path}: {len(cols)} colours > {STAGE_NCOL * STAGE_NPAL}"
    sp = img.getpalette()
    rgb = [tuple(sp[i * 3:i * 3 + 3]) for i in range(STAGE_NCOL * STAGE_NPAL)]
    pal = b""
    for p in range(STAGE_NPAL):                  # BG palettes 2, 3 and 4
        # BG colour 0 is transparent, so colour c of the group sits at CGRAM
        # entry c+1 (16 entries: spare + 15 art colours)
        group = [(0, 0, 0)] + rgb[p * STAGE_NCOL:(p + 1) * STAGE_NCOL]
        group += [(0, 0, 0)] * (16 - len(group))
        pal += snes_pal(group, 16)
    raw = img.tobytes()
    pix = raw                                    # 0 = transparent, as-is

    tileset, order = {}, []
    flipset = {}                     # stored tile bytes -> tile number
    if seed_blank:
        # Reserve tile 0 as a fully transparent tile: the map cells outside
        # the art (and rows 28-31) use word 0 and show the backdrop, which is
        # black during a fight.  It used to be a solid tile of colour 1, i.e.
        # group 0's first art colour; with BG palette 0 (word 0) that is the
        # HUD's white, the white line between the top bar and the HUD.  Art
        # pixels are stored +1, so no art tile can fold onto this one.
        t4 = tiles4bpp(bytes(64), 8, 8)[0]
        tileset[t4] = 0
        order.append(t4)
    tiles = [0] * (28 * 64)
    for ty in range(28):
        for tx in range(64):
            if art_tiles and (tx >= art_tiles[0] or ty >= art_tiles[1]):
                continue                          # outside the art: tile 0
            rows = [raw[(ty * 8 + r) * 512 + tx * 8:
                        (ty * 8 + r) * 512 + tx * 8 + 8] for r in range(8)]
            grp = rows[0][0] // STAGE_NCOL
            assert all(v // STAGE_NCOL == grp for r in rows for v in r), \
                f"{path}: tile {tx},{ty} spans palette groups"
            tile = bytes(v - grp * STAGE_NCOL for r in rows for v in r)
            hit = None
            for f in range(4):    # stored tile flipped by f == this tile?
                k = FLIPS[f][1](tile)
                if k in flipset:
                    hit = (flipset[k], f)
                    break
            if hit is None:
                t4 = tiles4bpp(bytes(v + 1 for v in tile), 8, 8)[0]
                if t4 not in tileset:
                    tileset[t4] = len(order)
                    order.append(t4)
                hit = (tileset[t4], 0)
                flipset[tile] = hit[0]   # stored orientation, unflipped
            tiles[ty * 64 + tx] = (hit[0] | ((STAGE_BG_PALETTE + grp) << 10) |
                                   FLIPBITS[hit[1]])
    # Per-stage vertical placement.  The art is 28 rows; the BG1 map is 32.
    # Shift the whole image down by `yofs` rows so the deck/floor meets the
    # engine's fixed GROUND_Y, extending the first/last art rows into the
    # spare rows (the top band sits behind the HUD).
    name = os.path.splitext(os.path.basename(path))[0]
    yofs = STAGE_YOFS.get(name, 0) if yofs_override is None else yofs_override
    if yofs:
        assert 0 <= yofs <= 32 - 28, f"{path}: yofs {yofs} exceeds map"
        shifted = []
        for ty in range(32):
            src = min(27, max(0, ty - yofs))
            shifted.extend(tiles[src * 64:(src + 1) * 64])
        tiles = shifted
    else:
        tiles += [0] * (32 * 64 - len(tiles))    # rows 28-31: tile 0
        if seed_blank:
            # SNES layout: BG1VOFS = -15 puts art line 0 on screen line 15, and
            # the lines above it read map rows 30-31 (the scroll wraps).  Those
            # rows were blank, so the top of the picture was black behind the
            # CHALLENGER banner.  Repeat the art's first tile row there; the
            # top bar is shorter now, so the stage shows behind the banner.
            for ty in (30, 31):
                tiles[ty * 64:(ty + 1) * 64] = tiles[0:64]
    tilemap = struct.pack("<%dH" % len(tiles), *tiles)
    assert len(order) <= MAX_TILES, \
        f"{path}: {len(order)} tiles > BG1 budget {MAX_TILES}"
    wide = bytearray()
    for plane in (0, 1):
        for ty in range(32):
            for tx in range(32):
                wide += tilemap[(ty * 64 + plane * 32 + tx) * 2:
                                (ty * 64 + plane * 32 + tx) * 2 + 2]
    return b"".join(order), bytes(wide), pal, pix




def emit_stage_256(path):
    """256x224 indexed PNG -> (chr, map64x32, pal96B, pixel indices).

    BITMAP MODE: SNES-native resolution with maximum unique tiles.
    Reads a pre-quantized 256x224 PNG (each 8x8 tile in one palette group)
    and emits the SNES CHR/MAP/PAL format."""
    from PIL import Image
    import numpy as np

    img = Image.open(path)
    assert img.mode == "P" and img.size == (256, 224), \
        f"{path}: needs a 256x224 indexed PNG"
    cols = img.getcolors(1 << 24)
    assert len(cols) <= STAGE_NCOL * STAGE_NPAL, \
        f"{path}: {len(cols)} colours > {STAGE_NCOL * STAGE_NPAL}"
    sp = img.getpalette()
    rgb = [tuple(sp[i * 3:i * 3 + 3]) for i in range(STAGE_NCOL * STAGE_NPAL)]
    pal = b""
    for p in range(STAGE_NPAL):
        group = [(0, 0, 0)] + rgb[p * STAGE_NCOL:(p + 1) * STAGE_NCOL]
        group += [(0, 0, 0)] * (16 - len(group))
        pal += snes_pal(group, 16)
    raw = img.tobytes()
    pix = raw

    # Extract tiles (32 wide x 28 high = 896 tiles)
    tileset = {}   # 4bpp tile bytes -> tile number
    order = []     # list of (tile_bytes, grp)
    flipset = {}   # raw tile bytes (0..14) -> tile number (stored unflipped)

    tiles = [0] * (28 * 64)  # fill full 64x32 map (right half mirrored)

    for ty in range(28):
        for tx in range(32):  # process left 32 columns (our 256px content)
            rows = [raw[(ty * 8 + r) * 256 + tx * 8:
                        (ty * 8 + r) * 256 + tx * 8 + 8] for r in range(8)]
            grp = rows[0][0] // STAGE_NCOL
            assert all(v // STAGE_NCOL == grp for r in rows for v in r), \
                f"{path}: tile {tx},{ty} spans palette groups"
            tile = bytes(v - grp * STAGE_NCOL for r in rows for v in r)  # 0..14

            # Check flips against stored tiles
            hit = None
            for f in range(4):
                k = _flip(tile, f & 1, f & 2)
                if k in flipset:
                    hit = (flipset[k], f)
                    break

            if hit is None:
                t4 = tiles4bpp(bytes(v + 1 for v in tile), 8, 8)[0]
                if t4 not in tileset:
                    tileset[t4] = len(order)
                    order.append((t4, grp))
                hit = (tileset[t4], 0)
                flipset[tile] = hit[0]

            tile_val = (hit[0] | ((STAGE_BG_PALETTE + grp) << 10) |
                        FLIPBITS[hit[1]])
            tiles[ty * 64 + tx] = tile_val           # left half
            tiles[ty * 64 + tx + 32] = tile_val      # right half (mirror)

    # Vertical placement
    name = os.path.splitext(os.path.basename(path))[0]
    yofs = STAGE_YOFS.get(name, 0)
    if yofs:
        assert 0 <= yofs <= 32 - 28, f"{path}: yofs {yofs} exceeds map"
        shifted = []
        for ty in range(32):
            src = min(27, max(0, ty - yofs))
            shifted.extend(tiles[src * 64:(src + 1) * 64])
        tiles = shifted
    else:
        tiles += [0] * (32 * 64 - len(tiles))

    assert len(order) <= MAX_TILES, \
        f"{path}: {len(order)} tiles > BG1 budget {MAX_TILES}"

    tilemap = struct.pack("<%dH" % len(tiles), *tiles)

    # Interleave planes for 64x32 map (two 32x32 planes)
    wide = bytearray()
    for plane in (0, 1):
        for ty in range(32):
            for tx in range(32):
                wide += tilemap[(ty * 64 + plane * 32 + tx) * 2:
                                (ty * 64 + plane * 32 + tx) * 2 + 2]

    chr_data = b"".join(t4 for t4, _ in order)
    return chr_data, bytes(wide), pal, pix

def load_pack(name, kind):
    """One stage of stages_n64/<kind> -> (chr, map, pal, pool, clips)."""
    base = os.path.join(N64_DIR, kind, name)
    chr_b, map_b, pal_b, pool = (open(base + ext, "rb").read() for ext in
                                 (".chr", ".map", ".pal", ".pool.chr"))
    clips = json.load(open(base + ".json"))["clips"]
    nchr = SNES_TILES if kind == "snes" else MAX_TILES
    assert len(chr_b) <= nchr * 32, f"{name}/{kind}: chr {len(chr_b)} B"
    assert len(map_b) == 4096 and len(pal_b) == STAGE_NPAL * 32, name
    assert 0 < len(pool) <= (DYN_MAX - DYN_BASE) * 32, name
    # A word outside the resident tiles would show the HUD font as stage art.
    tiles = (set(range(len(chr_b) // 32))
             | set(range(DYN_BASE, DYN_BASE + len(pool) // 32)))
    words = list(struct.unpack("<2048H", map_b))
    assert len(clips) <= MAX_CLIPS, f"{name}/{kind}: {len(clips)} clips"
    for c in clips:
        n = len(c["ticks"])
        assert 1 < n <= MAX_POSES and 0 < len(c["cells"]) <= 255, name
        for row in c["cells"]:
            assert len(row) == n + 1 and 0 <= row[0] < 2048, name
            # the map upload already shows pose 0: the tick relies on it
            assert words[row[0]] == row[1], f"{name}/{kind}: cell {row[0]}"
            words += row[1:]
    assert all(w & 0x3FF in tiles for w in words), f"{name}/{kind}: tile"
    return chr_b, map_b, pal_b, pool, clips


def anim_asm(label, clips):
    """Stage descriptor read by StageAnimTickFar -> (asm, size in bytes).

    One clock drives the whole stage: 8 poses, and for each pose the list of
    {VRAM word address, tile word} that differs from the pose before it.
    """
    ticks = {t for c in clips for t in c["ticks"]}
    assert len(ticks) == 1, f"{label}: the clips need one common period"
    assert all(8 % len(c["ticks"]) == 0 for c in clips), label
    cells = [row for c in clips for row in c["cells"]]
    lists = []
    for p in range(8):
        lists.append([])
        for idx, *words in sorted(cells):
            word = words[p % len(words)]
            if word != words[(p - 1) % len(words)]:
                lists[p].append(f"${BG1MAP + idx:04X},${word:04X}")
        # the copy loop is unrolled in groups of four: repeat the last cell
        lists[p] += lists[p][-1:] * (-len(lists[p]) % 4)
    asm = (f"{label}:\n    .DW {ticks.pop()}\n    .DW "
           + ", ".join(f"{label}_{p}" for p in range(9)) + "\n")
    for p, items in enumerate(lists):
        asm += f"{label}_{p}:\n"
        for i in range(0, len(items), 8):
            asm += "    .DW " + ", ".join(items[i:i + 8]) + "\n"
    return asm + f"{label}_8:\n", 20 + 4 * sum(map(len, lists))


def build_anims(stage_clips):
    """Emit StgAnimTab and the ARCADE descriptors (all in ROM bank 31)."""
    out = ["; generated by build_stages.py -- per-stage BG1 animations\n",
           "STGACHR = $2C00                 ; VRAM word of dynamic tile 704\n"]
    count, size = 0, 2 * len(stage_clips)
    for si, clips in enumerate(stage_clips):
        if clips:
            asm, n = anim_asm(f"StgAnimS{si}", clips)
            out.append(asm)
            count += len(clips)
            size += n
    assert size <= 0x8000, f"arcade clips: {size} B > 32 KiB bank"
    out.append("StgAnimTab: .DW " + ", ".join(
        f"StgAnimS{i}" if c else "0" for i, c in enumerate(stage_clips))
        + "\n")
    open(os.path.join(OUT, "stage_anim.inc"), "w").write("".join(out))
    print(f"arcade clips: {count} clips, {size} B")
    return count


def sorted_stage_paths():
    """Stage PNGs in build order: JpnStreet first, then filename order."""
    return sorted(glob.glob(os.path.join(PNG_DIR, "*.png")),
                  key=lambda p: (ORDER_FIRST.index(os.path.splitext(
                      os.path.basename(p))[0])
                      if os.path.splitext(os.path.basename(p))[0]
                      in ORDER_FIRST else len(ORDER_FIRST),
                      os.path.basename(p)))


def build():
    from PIL import Image
    out_dir = os.path.join(OUT, "stages")
    snes_out = os.path.join(OUT, "stages_snes")
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(snes_out, exist_ok=True)
    paths = sorted_stage_paths()
    if not paths:
        raise SystemExit(f"{PNG_DIR}: no stages")
    stages, stage_clips = [], []
    for path in paths:
        name = os.path.splitext(os.path.basename(path))[0]
        if STATIC:
            try:
                chr_b, map_b, pal_b, _pix = emit_stage_256(path)
            except AssertionError as exc:
                print(f"{name}: skipped ({exc})")
                continue
            # The pool is uploaded even without clips: resident intro/effect
            # tiles share that VRAM window.
            pool = open(os.path.join(PNG_DIR, "anim", name + ".pool.chr"),
                        "rb").read()
            clips = []
        else:
            chr_b, map_b, pal_b, pool, clips = load_pack(name, "arcade")
        idx = len(stages)
        sc, sm, sp, _pool, _clips = load_pack(name, "snes")
        for folder, ext, data in (
                (out_dir, ".chr", chr_b), (out_dir, ".map", map_b),
                (out_dir, ".pal", pal_b), (out_dir, "_anim.chr", pool),
                (snes_out, ".chr", sc), (snes_out, ".map", sm),
                (snes_out, ".pal", sp)):
            open(os.path.join(folder, f"stg{idx}{ext}"), "wb").write(data)
        Image.open(path).save(os.path.join(out_dir, f"stg{idx}_preview.png"))
        stages.append((name, len(chr_b) + len(map_b) + len(pal_b) + len(pool)))
        stage_clips.append(clips)
        print(f"stg{idx} {name}: {len(chr_b)//32}+{len(pool)//32} tiles, "
              f"{len(clips)} clips; snes {len(sc)//32} tiles")

    nclips = build_anims(stage_clips)

    tab = ["; generated by build_stages.py -- do not edit\n",
           f".DEFINE NSTAGES {len(stages)}\n", "StageTab:\n"]
    pooltab = ["StgAnimPoolTab:\n"]
    for i in range(len(stages)):
        tab.append(f"    .dw Stg{i}Chr, Stg{i}Chr_End-Stg{i}Chr, "
                   f"Stg{i}Map, Stg{i}Pal\n"
                   f"    .db :Stg{i}Chr, :Stg{i}Map, :Stg{i}Pal, 0\n")
        pooltab.append(f"    .dw Stg{i}AnimChr, Stg{i}AnimChr_End-Stg{i}AnimChr\n"
                       f"    .db :Stg{i}AnimChr, 0\n")
    open(os.path.join(OUT, "stages_tab.inc"), "w").write(
        "".join(tab + pooltab))

    # music module index per stage (module 0 = sfx.it)
    mods = ["; generated by build_stages.py -- do not edit\n", "StageModTab:\n"]
    for i, (name, _s) in enumerate(stages):
        mods.append(f"    .db {i + 1}   ; {name} -> {stage_song(name)}\n")
    open(os.path.join(OUT, "stgmods.inc"), "w").write("".join(mods))

    # greedy bin-pack the blobs into 32 KiB ($8000-$FFFF) bank windows
    banks = []
    free = iter(FREE_BANKS)
    cur_bank, cur_size, cur_items = next(free), 0, []
    for i, (_n, size) in enumerate(stages):
        if cur_size + size > 0x8000:
            banks.append((cur_bank, cur_items))
            cur_bank, cur_size, cur_items = next(free), 0, []
        cur_items.append(i)
        cur_size += size
    banks.append((cur_bank, cur_items))
    inc = ["; generated by build_stages.py -- do not edit\n"]
    for bank, items in banks:
        inc.append(f".BANK {bank} SLOT 0\n.ORGA $8000\n"
                   f".SECTION \"StageData{bank}\" FORCE\n")
        for i in items:
            inc.append(f"Stg{i}Chr: .INCBIN \"gen_fight/stages/stg{i}.chr\"\n"
                       f"Stg{i}Chr_End:\n"
                       f"Stg{i}Map: .INCBIN \"gen_fight/stages/stg{i}.map\"\n"
                       f"Stg{i}Pal: .INCBIN \"gen_fight/stages/stg{i}.pal\"\n"
                       f"Stg{i}AnimChr: .INCBIN \"gen_fight/stages/stg{i}_anim.chr\"\n"
                       f"Stg{i}AnimChr_End:\n")
        inc.append(".ENDS\n\n")
    open(os.path.join(OUT, "stages.inc"), "w").write("".join(inc))

    # FIGHTER SCALE = SNES set.  Sections are SEMISUPERFREE so wlalink packs the
    # 14.5 KiB blobs into any free bank 64-125.  China (index 1) must be the
    # FIRST SNES section: its map/palette reads fail when the blob lands in a
    # lower-half $0000-$7FFF slot, but work from the upper-half $8000+ slot
    # that the first section gets (the other stages work in either half).
    st = ["; generated by build_stages.py -- do not edit\n",
          f".DEFINE NSTAGES_SNES {len(stages)}\n", "StageTabSnes:\n"]
    sn = ["; generated by build_stages.py -- do not edit\n"]
    for i in range(len(stages)):
        st.append(f"    .dw Stg{i}SnesChr, Stg{i}SnesChr_End-Stg{i}SnesChr, "
                  f"Stg{i}SnesMap, Stg{i}SnesPal\n"
                  f"    .db :Stg{i}SnesChr, :Stg{i}SnesMap, :Stg{i}SnesPal, 0\n")
    order = [1] + [i for i in range(len(stages)) if i != 1]
    for i in order:
        sn.append(f".SECTION \"StageDataSnes{i}\" SEMISUPERFREE BANKS 64-125\n"
                  f"Stg{i}SnesChr: .INCBIN \"gen_fight/stages_snes/stg{i}.chr\"\n"
                  f"Stg{i}SnesChr_End:\n"
                  f"Stg{i}SnesMap: .INCBIN \"gen_fight/stages_snes/stg{i}.map\"\n"
                  f"Stg{i}SnesPal: .INCBIN \"gen_fight/stages_snes/stg{i}.pal\"\n"
                  f".ENDS\n\n")
    open(os.path.join(OUT, "stages_snes_tab.inc"), "w").write("".join(st))
    open(os.path.join(OUT, "stages_snes.inc"), "w").write("".join(sn))
    print(f"SNES stage set: {len(stages)} sections (China first)")

    print(f"{len(stages)} stages, {nclips} anim clips, "
          f"{len(banks)} bank(s): {[b for b, _ in banks]}")
    return [n for n, _ in stages]


if __name__ == "__main__":
    build()
