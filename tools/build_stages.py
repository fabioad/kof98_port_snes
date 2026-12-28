#!/usr/bin/env python3
"""Emit the SNES BG1 data of every stage.

The stages come ready from assets/stages/stages_n64/wide: 768 px of art as 96
columns of tiles, loaded column by column around the camera
(tools/stage_n64_quant.py describes the packs, src/engine/stage_stream.asm
reads what is written here).  Nothing is quantised by the build; it checks the
packs, cuts the tiles into ROM sections and writes the tables:

  stages/*.bin     tiles, 16 KiB at most per section
  stages.inc       those sections and one table section per stage
  stages_tab.inc   StageTab, one 16-byte row per stage, then the rows of the
                   Wharf without Mr. Big and/or Duck King in the crowd
  stgmods.inc      ModTab: soundbank module index per stage

Both FIGHTER SCALE options share the art.  KOF_STATIC_STAGES=1 (test profile)
keeps every animation on its first pose.

emit_stage, the lossless converter of 512x224 indexed PNGs, is kept for the
v2 art tools (tools/stage_v2, ...).
"""
import glob
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sff import snes_pal, tiles4bpp
import stage_n64_quant as sq

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
STATIC = os.environ.get("KOF_STATIC_STAGES") == "1"
# The PNG names define the stage order (sorted_stage_paths).
PNG_DIR = sq.OUT
OUT = os.path.join(ROOT, "build/gen_fight")

# v2 art only (emit_stage).
MAX_TILES = 512                     # BG1CHR $0000-$1FFF = 16 KiB
STAGE_BG_PALETTE = 2                # BG3 HUD uses CGRAM colours 12-31
STAGE_NPAL = 3
STAGE_NCOL = 15                     # 15 art colours + transparent per group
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
BG1MAP = 0x4800                     # VRAM word of the 64x32 stage map
MAX_CLIPS = 20                      # SW_POSES in stage_stream.asm
MAX_COL = 1700                      # SW_ROOM: DMA bytes of one column
# wlalink places these before the FREE code sections of banks 64, 85 and 119.
SECTION = "SEMISUPERFREE BANKS 65-84/86-118/120-125"
# The arcade move timelines need the high banks for metasprites, so the tile
# blobs that fit go to the holes of the low ones ($C0+): the tails of banks 1,
# 25, 56 and 60 and what the arcade scripts leave of bank 0.  Their sizes are
# only known once the fighters are built: low_banks() runs after that.
BLOBS = []

# JpnStreet stays stage 0.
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


def low_banks(room):
    """Move to the low banks ({bank: free bytes}) the largest tile blob each
    hole still holds."""
    path = os.path.join(OUT, "stages.inc")
    text = open(path).read()
    for size, label in sorted(BLOBS, reverse=True):
        fit = [i for i, r in room.items() if size + 32 <= r]
        if not fit:
            continue
        bank = min(fit, key=lambda i: room[i])
        room[bank] -= size + 32
        head = f'.SECTION "{label}" '
        a = text.index(head)
        b = text.index(".ENDS\n", a) + 6
        text = (text[:a] + ".BASE $C0\n"
                + text[a:b].replace(SECTION, f"SEMISUPERFREE BANKS {bank}")
                + ".BASE $00\n" + text[b:])
    with open(path, "w") as fh:
        fh.write(text)


def table_sizes():
    """{section: bytes} of the map tables, one bank each."""
    size = {"db": 1, "dw": 2, "dl": 3}
    out = {}
    for lab, body in re.findall(r'\.SECTION "(\w+Tables)" [^\n]*\n(.*?)\.ENDS\n',
                                open(os.path.join(OUT, "stages.inc")).read(),
                                re.S):
        n = 0
        for line in body.split("\n"):
            line = re.sub(r"^\w+:", "", line.split(";")[0]).strip()
            if line:
                op, args = line.split(None, 1)
                n += size[op[1:].lower()] * (args.count(",") + 1)
        out[lab] = n
    return out


def place(where):
    """Fix the sections of ``where`` ({label: (bank, org)}) in the ROM."""
    path = os.path.join(OUT, "stages.inc")
    text = open(path).read()
    for label, (bank, org) in where.items():
        a = text.index(f'.SECTION "{label}" ')
        b = text.index(".ENDS\n", a) + 6
        text = (text[:a] + f".BASE ${0 if bank >= 64 else 0xC0:02X}\n"
                f".BANK {bank} SLOT 0\n.ORGA ${org:04X}\n"
                + text[a:b].replace(SECTION, "FORCE") + ".BASE $00\n" + text[b:])
    with open(path, "w") as fh:
        fh.write(text)


def stage_song(name):
    """MIDI used by a stage, excluding the secret ending theme."""
    midi = STAGE_SONGS.get(name)
    return ART_OF_FIGHT_MIDI if midi in SECRET_STAGE_SONGS else midi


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



def words(vals, tag="    .DW "):
    vals = [v if isinstance(v, str) else str(int(v)) for v in vals]
    return "".join(tag + ", ".join(vals[i:i + 16]) + "\n"
                   for i in range(0, len(vals), 16))


def check_pack(name, meta, chr_b, anim_b, pal_b):
    """The engine trusts the pack: catch a bad one here, not on screen."""
    assert len(pal_b) == 32 * len(sq.BG_PALS), name
    assert len(meta["clips"]) <= MAX_CLIPS, f"{name}: {len(meta['clips'])}"
    slots = set(sq.SLOTS)
    for lists, end in ((meta["right"], 0), (meta["left"], 1)):
        assert len(lists) == sq.COLS, name
        for c, runs in enumerate(lists):
            size = 64
            for v, m, n in runs:
                assert slots.issuperset(range(v, v + n)), f"{name}: slot {v}"
                assert 0 < n and (m + n) * 32 <= len(chr_b), name
                assert m // sq.CHUNK == (m + n - 1) // sq.CHUNK, name
                size += n * 32
            for k in meta["clips"]:
                size += k["tiles"] * 32 * (k["cols"][end] == c)
            assert size <= MAX_COL, f"{name}: column {c} is {size} B"
    for k in meta["clips"]:
        s, n = k["slot"], k["tiles"]
        assert slots.issuperset(range(s, s + n)), f"{name}: clip at {s}"
        assert len(k["poses"]) == sq.NF, name
        assert all((p + n) * 32 <= len(anim_b) for p in k["poses"]), name
    assert len(meta["map"]) == sq.COLS, name
    for col in meta["map"]:
        assert len(col) == sq.ROWS and all(w & 1023 in slots for w in col), \
            name


def anim_chunks(clips, anim_b):
    """Pack the poses into sections, a clip never crossing from one to the
    next -> (chunks, per clip (chunk, offsets))."""
    out, where = [], []
    for k in clips:
        n = k["tiles"] * 32
        poses = sorted(set(k["poses"]))
        if not out or len(out[-1]) + n * len(poses) > sq.CHUNK * 32:
            out.append(b"")
        off = {}
        for p in poses:
            off[p] = len(out[-1])
            out[-1] += anim_b[p * 32:p * 32 + n]
        where.append((len(out) - 1, [off[p] for p in k["poses"]]))
    return out, where


def stage_asm(lab, meta, where, art=None):
    """The tables of one art, in one section (one bank for the engine).

    art: label of the tiles, when they belong to another set of tables."""
    art = art or lab
    clips = meta["clips"]
    out = [f"{lab}Clips:\n"]
    for i, (k, (chunk, off)) in enumerate(zip(clips, where)):
        blob = f"{art}Anim{chunk}"
        out.append(words([k["slot"] * 16, k["tiles"] * 32, *k["cols"],
                          f":{blob}"] + [f"{blob}+{o}" for o in off]
                         + [f"SW_POSES+{2 * i}"]))
    out.append(f"{lab}ClipsEnd:\n")
    # Map columns: the bars hide rows 0-3 and 26-31, but EnvShake can bring
    # a neighbour row in, so they repeat the first and the last art row.
    out.append(f"{lab}Map:\n")
    for col in meta["map"]:
        out.append(words([col[0]] * 4 + col + [col[-1]] * 6))
    for side, end in (("right", 0), ("left", 1)):
        ptrs, body, at = [], [], 0
        for c, runs in enumerate(meta[side]):
            ptrs.append(f"{lab}_{side}+{at}")
            for v, m, n in runs:
                blob = f"{art}Chr{m // sq.CHUNK}"
                body.append(words([v * 16, f"{blob}+{m % sq.CHUNK * 32}",
                                   f":{blob}", n * 32]))
                at += 8
            for i, k in enumerate(clips):
                if k["cols"][end] == c:
                    body.append(words(
                        ["$8000", f"{lab}Clips+{i * 28}", 0, 0]))
                    at += 8
        ptrs.append(f"{lab}_{side}+{at}")
        out += [f"{lab}{side.title()}:\n", words(ptrs), f"{lab}_{side}:\n"]
        out += body
    return "".join(out)


def sorted_stage_paths():
    """Stage PNGs in build order: JpnStreet first, then filename order."""
    return sorted(glob.glob(os.path.join(PNG_DIR, "*.png")),
                  key=lambda p: (ORDER_FIRST.index(os.path.splitext(
                      os.path.basename(p))[0])
                      if os.path.splitext(os.path.basename(p))[0]
                      in ORDER_FIRST else len(ORDER_FIRST),
                      os.path.basename(p)))


def build():
    out_dir = os.path.join(OUT, "stages")
    os.makedirs(out_dir, exist_ok=True)
    paths = sorted_stage_paths()
    if not paths:
        raise SystemExit(f"{PNG_DIR}: no stages")
    names = [os.path.splitext(os.path.basename(p))[0] for p in paths]
    tab = ["; generated by build_stages.py -- do not edit\n",
           f".DEFINE NSTAGES {len(names)}\n", "StageTab:\n"]
    inc = ["; generated by build_stages.py -- do not edit\n"]
    arts, pals = {}, {}                 # art name -> label, palettes
    total = 0
    blobs = []

    def blob(label, data):
        nonlocal total
        total += len(data)
        blobs.append((len(data), label))
        with open(os.path.join(out_dir, label + ".bin"), "wb") as fh:
            fh.write(data)
        inc.append(f".SECTION \"{label}\" {SECTION}\n"
                   f"{label}: .INCBIN \"gen_fight/stages/{label}.bin\"\n"
                   ".ENDS\n\n")

    metas, npc_rows = {}, []
    for i, name in enumerate(names):
        meta, chr_b, anim_b, pal_b = sq.load(name)
        check_pack(name, meta, chr_b, anim_b, pal_b)
        art = sq.stage_art(name)
        variants = {}
        if art in sq.NPC:               # tiles of every variant, once
            for v in sq.VARIANTS:
                variants[v], chr_b, anim_b, _ = sq.load(name, v)
                check_pack(f"{name} {v}", variants[v], chr_b, anim_b, pal_b)
        if art not in arts:
            lab = arts[art] = f"Stg{len(arts)}"
            size = sq.CHUNK * 32
            for n in range(0, len(chr_b), size):
                blob(f"{lab}Chr{n // size}", chr_b[n:n + size])
            clips = {}                  # the variants keep most clips
            for m in [meta, *variants.values()]:
                for k in m["clips"]:
                    clips.setdefault((k["tiles"], *k["poses"]), k)
            chunks, where = anim_chunks(clips.values(), anim_b)
            for n, data in enumerate(chunks):
                blob(f"{lab}Anim{n}", data)
            at = dict(zip(clips, where))
            for v, m in {"": meta, **variants}.items():
                metas[art, v] = m, [at[k["tiles"], *k["poses"]]
                                    for k in m["clips"]]
        lab = arts[art]
        pals.setdefault(art, []).append((f"Stg{i}Pal", pal_b))

        def row(tl):
            return (f"    .DW {tl}Right, {tl}Left, {tl}Map, {tl}Clips, "
                    f"{tl}ClipsEnd, {0 if STATIC else meta['period']}, "
                    f"Stg{i}Pal{tl[len(lab):]}, :{tl}Map\n")
        tab.append(row(lab))
        if variants:
            npc_rows.append((i, [row(lab + v) for v in variants]))
        print(f"stg{i} {name}: {len(chr_b) // 32} tiles, "
              f"{len(anim_b) // 32} animated in {len(meta['clips'])} clips")
    for (art, v), (meta, where) in metas.items():
        lab = arts[art]
        inc.append(f".SECTION \"{lab}{v}Tables\" {SECTION}\n")
        for label, pal_b in pals[art]:  # same bank as the tables
            inc.append(f"{label}{v}:\n" + words(
                struct.unpack(f"<{len(pal_b) // 2}H", pal_b)))
        inc.append(stage_asm(lab + v, meta, where, lab) + ".ENDS\n\n")
    # StageLoadFar: row NSTAGES + 3 * (stage - STG_NPC0) + flags - 1
    first = npc_rows[0][0]
    assert [i for i, _r in npc_rows] == \
        list(range(first, first + len(npc_rows)))
    tab[1] += (f".DEFINE STG_NPC0 {first}\n"
               f".DEFINE STG_NPC1 {first + len(npc_rows)}\n")
    for _i, rows in npc_rows:
        tab += rows
    with open(os.path.join(OUT, "stages.inc"), "w") as fh:
        fh.write("".join(inc))
    BLOBS[:] = blobs
    with open(os.path.join(OUT, "stages_tab.inc"), "w") as fh:
        fh.write("".join(tab))

    # music module index per stage (module 0 = sfx.it)
    mods = ["; generated by build_stages.py -- do not edit\n", "StageModTab:\n"]
    for i, name in enumerate(names):
        mods.append(f"    .db {i + 1}   ; {name} -> {stage_song(name)}\n")
    with open(os.path.join(OUT, "stgmods.inc"), "w") as fh:
        fh.write("".join(mods))
    print(f"{len(names)} stages, {len(arts)} arts, {total // 1024} KiB of "
          "tiles")
    return names


if __name__ == "__main__":
    build()
