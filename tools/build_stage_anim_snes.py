#!/usr/bin/env python3
"""FIGHTER SCALE = SNES stage animations.

The arcade set (tools/build_stages.py:build_anims) overlays per-stage tile
clips authored on the 512x224 stage grid.  The SNES set shows the same art
resampled to 450x197 (tools/build_stage_snes450.py), so the clips must be
rebuilt on the SNES grid.

Pipeline (per stage):

  * rebuild every animation frame of the ARCADE stage at full 512x224:
    static art + each clip pose's pool tiles drawn over it (pool tile pixel
    v -> arcade palette index group*15+v-1, colour 0 = art shows through);
  * resize the whole frame with the same BOX filter the SNES static art
    used, so the animated pixels align exactly with the static background;
  * quantise every 8x8 tile inside the clip's bounding box in OKLab against
    the SNES stage's shipped palette, choosing the best palette group per
    tile -- the same colour space and palette the static art quantiser
    (tools/stage_requant.py) used, so pose 0 reproduces the background;
  * emit a cell only where a pose's tile differs from the static art tile,
    so unchanged tiles cost nothing;
  * merge near-duplicate tiles until the stage fits the pool window and
    split wide clips into column bands like the arcade pipeline.

Output (build/gen_fight):
  stage_anim_snes.inc   tables + pool table + .INCBIN of the pools
  stgN_anim_snes.chr    one <=96-tile pool per stage

Usage: python3 tools/build_stage_anim_snes.py [--preview DIR]
"""
import json
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "tools"))
from build_stages import STAGE_YOFS_SNES            # noqa: E402
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
ANIM = os.path.join(V2, "anim")
SNES = os.path.join(ROOT, "assets/stages/stages_snes450")
OUT = os.path.join(ROOT, "build/gen_fight")

W2, H2 = 450, 197
CW, CH = 456, 200                    # tile-aligned working canvas of the art
SRC_W, SRC_H = 512, 224
DYN_BASE = 704
POOL_MAX = 128         # balances quality vs ROM: the Wharf water alone would
                       # fill a 160-tile pool, and the fixed windows only hold
                       # ~62 KiB of pool+descriptor across all ten stages
CELL_ERR_CAP = 0.06    # per-pixel RMS OKLab: worse cells stay on static art
SLOT_CAP = 8
BAND_CELLS = 64
# Free $8000-$FFFF windows in the current stage layout.  Fixed placement keeps
# the existing stage data where it is: adding 80 KiB of SEMISUPERFREE data
# re-packed the banks and broke the attract demo.
# 0x200 bytes at the start of the first window hold the small tables, so the
# pool table also lives in an upper-half bank ($8000-$FFFF): a SEMISUPERFREE
# lower-half slot makes `:label` banks point at a mirror that does not carry
# the data.
TAB_BANK, TAB_ADDR, TAB_LEN = 44, 0x83EB, 0x200
WINDOWS = [(44, 0x83EB + TAB_LEN, 0x7C15 - TAB_LEN),
           (23, 0xB6E0, 0x4920),
           (20, 0xA300, 0x10000 - 0xA300)]
STAGE_NAMES = [
    "KOF98-JpnStreetStage", "KOF98-ChinaStage", "KOF98-JpnTempleStage",
    "KOF98-KoreaStage", "KOF98-Mid.EastStage", "KOF98-RugalStage",
    "KOF98-SpainStage", "KOF98-USAWharfStage-B", "KOF98-USAWharfStage",
    "KOF98-USAYardStage",
]

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stage_requant as rq                                   # noqa: E402


def decode_pool(data):
    n = len(data) // 32
    out = np.zeros((n, 8, 8), np.uint8)
    for t in range(n):
        for y in range(8):
            b0 = data[t * 32 + y * 2]
            b1 = data[t * 32 + y * 2 + 1]
            b2 = data[t * 32 + 16 + y * 2]
            b3 = data[t * 32 + 16 + y * 2 + 1]
            for x in range(8):
                bit = 7 - x
                out[t, y, x] = ((b0 >> bit) & 1) | (((b1 >> bit) & 1) << 1) \
                    | (((b2 >> bit) & 1) << 2) | (((b3 >> bit) & 1) << 3)
    return out


def encode_tile(cell):
    out = bytearray(32)
    for y in range(8):
        planes = [0, 0, 0, 0]
        for x in range(8):
            v = int(cell[y, x])
            for b in range(4):
                planes[b] |= ((v >> b) & 1) << (7 - x)
        out[y * 2] = planes[0]
        out[y * 2 + 1] = planes[1]
        out[16 + y * 2] = planes[2]
        out[16 + y * 2 + 1] = planes[3]
    return bytes(out)


def decode_tile(raw):
    """32-byte 4bpp tile -> 8x8 pixel values (inverse of encode_tile)."""
    out = np.zeros((8, 8), np.uint8)
    for y in range(8):
        b0, b1 = raw[y * 2], raw[y * 2 + 1]
        b2, b3 = raw[16 + y * 2], raw[16 + y * 2 + 1]
        for x in range(8):
            bit = 7 - x
            out[y, x] = ((b0 >> bit) & 1) | (((b1 >> bit) & 1) << 1) \
                | (((b2 >> bit) & 1) << 2) | (((b3 >> bit) & 1) << 3)
    return out


def tile_oklab(raw, group, pal_lab):
    """32-byte tile + its palette group -> the 64 OKLab colours it shows."""
    pat = decode_tile(raw).reshape(-1).astype(np.int32)
    out = np.zeros((64, 3), np.float32)
    nz = pat != 0
    out[nz] = pal_lab[group][pat[nz] - 1]
    return out


def merge_oklab(raw_tiles, raw_groups, weights, pal_lab, limit, iters=8):
    """Weighted k-medoids over *rendered* OKLab colours.

    Tiles are compared by what they actually show: each tile's 4bpp values are
    resolved through the stage palette group it was quantised against.  The
    old metric compared raw index bytes, so two tiles from different groups
    looked similar while displaying unrelated colours -- that is what turned
    the busy stages into red/cyan noise once the pool was squeezed.

    Returns (rep, err): rep[i] = index of the representative tile for tile i,
    err[i] = per-pixel RMS OKLab error after the merge.
    """
    n = len(raw_tiles)
    if n <= limit:
        return list(range(n)), np.zeros(n, np.float32)
    X = np.stack([tile_oklab(raw_tiles[i], raw_groups[i], pal_lab)
                  for i in range(n)]).astype(np.float32)
    w = np.asarray(weights, np.float64) + 1e-6
    # Seed with the most-used tiles: deterministic and keeps the important
    # patterns even when several clips share the stage pool.
    med = list(np.argsort(-w)[:limit])
    med = [int(m) for m in med]

    def nearest(med_arr):
        out = np.empty(n, np.int32)
        for s0 in range(0, n, 256):
            e0 = min(n, s0 + 256)
            d = ((X[s0:e0, None, :, :] - X[med_arr][None, :, :, :]) ** 2) \
                .sum(-1).sum(-1)
            out[s0:e0] = d.argmin(1)
        return out

    for _ in range(iters):
        assign = nearest(np.array(med))
        new = list(med)
        for k in range(limit):
            m = np.where(assign == k)[0]
            if not len(m):
                continue
            c = (X[m] * w[m, None, None]).sum(0) / w[m].sum()
            new[k] = int(m[((X[m] - c) ** 2).sum(-1).sum(-1).argmin()])
        if new == med:
            break
        med = new
    assign = nearest(np.array(med))
    rep = [int(med[a]) for a in assign]
    err = np.sqrt(((X - X[np.array(rep)]) ** 2).sum(-1).mean(-1))
    return rep, err.astype(np.float32)


def build_stage(name, preview=None):
    jpath = os.path.join(ANIM, name + ".json")
    ppath = os.path.join(ANIM, name + ".pool.chr")
    spath = os.path.join(SNES, name + ".png")
    apath = os.path.join(V2, name + ".png")
    if not all(os.path.exists(p) for p in (jpath, ppath, spath, apath)):
        return None
    spec = json.load(open(jpath))
    clips = spec.get("clips", [])
    if not clips:
        return None
    pool = decode_pool(open(ppath, "rb").read())

    # --- static arcade art: indices + a rgb lookup of its palette ----------
    arc_img = Image.open(apath)
    arc_idx = np.array(arc_img)                       # (224,512) palette idx
    ap = arc_img.getpalette()
    pal_flat = np.array([tuple(ap[i * 3:i * 3 + 3]) for i in range(256)],
                        np.uint8)

    # --- static SNES art: indices + palette groups in rgb and OKLab --------
    snes_img = Image.open(spath)
    snes_idx = np.array(snes_img)                     # (224,512) palette idx
    sp = snes_img.getpalette()
    pal_rgb = np.array([tuple(sp[i * 3:i * 3 + 3]) for i in range(45)],
                       np.int64).reshape(3, 15, 3)
    pal_lab = np.stack([rq.srgb_to_oklab(pal_rgb[g].astype(np.float64))
                        for g in range(3)])
    snes_rgb = pal_rgb.reshape(45, 3).astype(np.uint8)

    def frame_rgb(clip_states):
        """Full 512x224 arcade frame with the given pose per clip applied."""
        idx = arc_idx.copy()
        for ci, st in clip_states.items():
            c = clips[ci]
            words = c["state_tilemap_words"][st]
            for (ty, tx), word in zip(c["cells_ty_tx"], words):
                tile = int(word) & 0x03FF
                grp = ((int(word) >> 10) & 0x7) - 2
                if not (0 <= grp < 3) or tile >= len(pool):
                    continue
                if not (0 <= ty < 28 and 0 <= tx < 64):
                    continue
                pat = pool[tile].astype(np.int32)
                if int(word) & 0x4000:
                    pat = pat[:, ::-1]
                if int(word) & 0x8000:
                    pat = pat[::-1, :]
                blk = idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
                nz = pat != 0
                # pool tile pixel v (1..15) -> arcade palette colour v-1 of
                # the group (encode4bpp stored the 0..14 colours +1)
                blk[nz] = grp * 15 + pat[nz] - 1
        return pal_flat[idx]

    def quantise_oklab(tilelab):
        """One 8x8 tile in OKLab -> (colour indices 1..15, best group)."""
        flat = tilelab.reshape(64, 3)
        best = None
        for g in range(3):
            d = ((flat[:, None] - pal_lab[g][None]) ** 2).sum(-1)
            e = float(d.min(1).sum())
            if best is None or e < best[0]:
                best = (e, g, d.argmin(1))
        return (best[2] + 1).reshape(8, 8).astype(np.uint8), best[1]

    # static SNES art tiles as 4bpp colour indices per position, so unchanged
    # animated tiles can drop out.  snes index = group*15+colour, colour 0..14
    static_pat = {}
    for gy in range(28):
        for gx in range(64):
            blk = snes_idx[gy * 8:gy * 8 + 8, gx * 8:gx * 8 + 8]
            if not blk.any():
                continue
            grp = int(blk.reshape(-1)[np.argmax(blk.reshape(-1) != 0)]) // 15
            static_pat[(gy, gx)] = (blk % 15) + 1, grp

    plans = []
    raw_tiles = []
    raw_groups = []
    use = []
    tile_ix = {}

    for ci, c in enumerate(clips):
        states = []
        for st, _t in c["sequence_state_ticks"]:
            if st not in states:
                states.append(st)
        if not (0 < len(states) <= 6):
            return None
        acc = {}
        for st, ticks in c["sequence_state_ticks"]:
            a = acc.setdefault(st, [0, 0])
            a[0] += int(ticks)
            a[1] += 1
        ticks = [max(1, round(acc[st][0] / acc[st][1])) for st in states]

        # bounding box of the clip in SNES tile units
        tys = [cc[0] for cc in c["cells_ty_tx"]]
        txs = [cc[1] for cc in c["cells_ty_tx"]]
        ty0, tx0 = min(tys), min(txs)
        ty1, tx1 = max(tys) + 1, max(txs) + 1
        gx0 = tx0 * 8 * W2 // SRC_W // 8
        gy0 = ty0 * 8 * H2 // SRC_H // 8
        gx1 = min((tx1 * 8 * W2 + SRC_W - 1) // SRC_W // 8 + 1, 64)
        gy1 = min((ty1 * 8 * H2 + SRC_H - 1) // SRC_H // 8 + 1, 28)

        # Resize every pose once, then keep only the SNES tiles whose
        # content actually changes across poses.  Tiles identical in every
        # pose are also identical to the static art (pose 0 reproduces it),
        # so they need no dynamic tile at all.
        smalls = []
        for st in states:
            rgb = frame_rgb({ci: st})
            small = np.array(Image.fromarray(rgb).resize((W2, H2),
                                                         Image.BOX))
            canvas = np.zeros((CH, CW, 3), np.uint8)
            canvas[:H2, :W2] = small
            smalls.append(canvas)
        # tiles that change across poses
        moving = set()
        for gy in range(gy0, gy1):
            for gx in range(gx0, gx1):
                t0 = smalls[0][gy * 8:gy * 8 + 8, gx * 8:gx * 8 + 8]
                if any((t0 != sm[gy * 8:gy * 8 + 8, gx * 8:gx * 8 + 8]).any()
                       for sm in smalls[1:]):
                    moving.add((gy, gx))
        if not moving:
            continue
        pose_tiles = []
        cells_union = set()
        for canvas in smalls:
            lab = rq.srgb_to_oklab(canvas)
            tiles_pos = {}
            for (gy, gx) in moving:
                tilelab = lab[gy * 8:gy * 8 + 8, gx * 8:gx * 8 + 8]
                pat, group = quantise_oklab(tilelab)
                raw = encode_tile(pat)
                tiles_pos[(gy, gx)] = (raw, group)
                cells_union.add((gy, gx))
            pose_tiles.append(tiles_pos)
        if not cells_union:
            continue

        gys = sorted(set(g for g, _x in cells_union))
        gxs = sorted(set(x for _g, x in cells_union))
        gy0u, gx0u = gys[0], gxs[0]
        gh = gys[-1] - gy0u + 1
        gw = gxs[-1] - gx0u + 1
        poses = []
        for tiles_pos in pose_tiles:
            cells = []
            for gy in range(gy0u, gy0u + gh):
                for gx in range(gx0u, gx0u + gw):
                    if (gy, gx) in tiles_pos:
                        raw, group = tiles_pos[(gy, gx)]
                        key = (raw, group)      # group travels with the tile
                        if key not in tile_ix:
                            tile_ix[key] = len(raw_tiles)
                            raw_tiles.append(raw)
                            raw_groups.append(group)
                            use.append(0)
                        idx = tile_ix[key]
                        use[idx] += 1
                        cells.append(idx)
                    else:
                        cells.append(None)
            poses.append(cells)
        plans.append((ticks, len(states), gy0u, gx0u, gw, gh, poses))
        if preview is not None:
            preview.append((name, ci, len(cells_union)))

    if not plans:
        return None

    rep, err = merge_oklab(raw_tiles, raw_groups, use, pal_lab, POOL_MAX)
    root_of = [rep[i] for i in range(len(raw_tiles))]
    uniq, uniq_grp, remap = [], [], {}
    for i in range(len(raw_tiles)):
        r = root_of[i]
        if r not in remap:
            remap[r] = len(uniq)
            uniq.append(raw_tiles[r])
            uniq_grp.append(raw_groups[r])
    final = [remap[root_of[i]] for i in range(len(raw_tiles))]
    assert len(uniq) <= POOL_MAX, f"{name}: {len(uniq)} tiles"

    # Per-cell error cap: a cell whose worst pose lands too far from the
    # representative tile would be drawn in visibly wrong colours, so leave
    # that cell on the static art instead (it simply does not animate).
    dropped = 0
    for (ticks, nposes, row0, col0, gw, gh, poses) in plans:
        for ci in range(gw * gh):
            worst = 0.0
            for p in poses:
                t = p[ci]
                if t is not None:
                    worst = max(worst, float(err[t]))
            if worst > CELL_ERR_CAP:
                dropped += 1
                for p in poses:
                    p[ci] = None
    if preview is not None and dropped:
        preview.append((name, "drop", dropped))
    return uniq, uniq_grp, plans, final


def emit(preview_dir=None):
    pools, plans_all = [], []
    for name in STAGE_NAMES:
        pv = [] if preview_dir else None
        res = build_stage(name, pv)
        if res is None:
            pools.append(b"")
            plans_all.append(None)
            print(f"{name}: no SNES animation")
            continue
        tiles, groups, plans, final = res
        pools.append(b"".join(tiles))
        plans_all.append((plans, final, groups))
        print(f"{name}: {len(tiles)} anim tiles, {len(plans)} clips")

    # Per-stage sections: pool + clip list + descriptors must share a ROM
    # bank, because the engine reads the clip list and the descriptor with
    # one bank byte (StgAnimBankSnes).  A section per stage keeps each blob
    # inside a $8000-$FFFF window; the small tables live on their own.
    pooltab = ["StgAnimPoolTabSnes:\n"]
    tables = ["StgAnimTabSnes: .DW " + ", ".join(
        f"StgAnimSnesS{i}" if plans_all[i] else "0"
        for i in range(len(STAGE_NAMES))) + "\n",
        "StgAnimBankSnes: .DB " + ", ".join(
            f":StgAnimSnesS{i}" if plans_all[i] else "0"
            for i in range(len(STAGE_NAMES))) + "\n"]
    clip_id = 0
    for i, entry in enumerate(plans_all):
        pool = pools[i]
        pooltab.append(f"    .dw Stg{i}SnesAnimChr, {len(pool)}\n"
                       f"    .db :Stg{i}SnesAnimChr, 0\n")
        open(os.path.join(OUT, f"stg{i}_anim_snes.chr"), "wb").write(pool)
        if entry is None:
            tables.insert(0, f"StgAnimSnesS{i}: .DB 0\n    .DW 0\n")
            continue
        plans, final, groups = entry
        slots = [max(1, min(SLOT_CAP, -(-p[4] * p[5] // BAND_CELLS)))
                 for p in plans]
        while sum(slots) > SLOT_CAP:
            k = int(np.argmax(slots))
            slots[k] -= 1
            if slots[k] < 1:
                break
        body = [f"StgAnimSnesS{i}: .DB 0\n    .DW 0\n"]
        ptrs = []
        desc_bytes = 3 + 2 * len(body)
        # Clip cells live in map coordinates, so they must follow the static
        # art shift (China's deck lip) or the animation lands rows above it.
        yofs = STAGE_YOFS_SNES.get(name, 0)
        for ci_plan, (ticks, nposes, row0, col0, gw, gh, poses) in \
                enumerate(plans):
            col_bands = min(slots[ci_plan], gw)
            for b in range(col_bands):
                c0 = b * gw // col_bands
                c1 = (b + 1) * gw // col_bands
                if c1 <= c0:
                    continue
                flat, used = [], 0
                for gy in range(gh):
                    for gx in range(c0, c1):
                        ci = gy * gw + gx
                        if all(p[ci] is None for p in poses):
                            continue
                        col, row = col0 + gx, row0 + gy + yofs
                        # The stage map is 64x32 words at BG1MAP; a cell past
                        # column 63 would index into BG3MAP (the HUD) and paint
                        # HUD tiles over the stage.
                        if not (0 <= col < 64 and 0 <= row < 32):
                            continue
                        flat.append((col // 32) * 1024 + row * 32 + col % 32)
                        used += 1
                        for p in poses:
                            cell = p[ci]
                            if cell is None:
                                flat.append(0x0000)
                            else:
                                tile = cell
                                grp = groups[final[tile]]
                                flat.append(((2 + grp) << 10)
                                            | (DYN_BASE + final[tile]))
                if not used:
                    continue
                label = f"StgAnimSnesC{clip_id}"
                body.append(f"{label}:\n    .DB {used}, {nposes}, 0\n"
                            "    .DW " + ", ".join(str(t) for t in ticks)
                            + "\n    .DW "
                            + ", ".join(f"${v:04X}" for v in flat) + "\n")
                ptrs.append(label)
                desc_bytes += 3 + len(ticks) * 2 + len(flat) * 2
                clip_id += 1
        body[0] = (f"StgAnimSnesS{i}: .DB {len(ptrs)}\n"
                   f"    .DW " + ", ".join(ptrs) + "\n")
        # Fixed placement: best-fit window (smallest that still fits) keeps
        # the big windows free for the big Wharf descriptors.
        size = len(pool) + desc_bytes + 16 + 2 * len(ptrs)
        fits = [w for w in WINDOWS if w[2] >= size]
        if not fits:
            raise SystemExit(f"{STAGE_NAMES[i]}: no ROM window fits {size} B")
        bank, addr, left = min(fits, key=lambda w: w[2])
        WINDOWS[WINDOWS.index((bank, addr, left))] = (bank, addr + size,
                                                      left - size)
        out = [f".BANK {bank} SLOT 0\n.ORGA ${addr:04X}\n"
               f".SECTION \"StgAnimSnesI{i}\" FORCE\n"]
        out.extend(body)
        out.append(f"Stg{i}SnesAnimChr: .INCBIN \"gen_fight/"
                   f"stg{i}_anim_snes.chr\"\n.ENDS\n\n")
        with open(os.path.join(OUT, f"stg{i}_anim_snes.inc"), "w") as fh:
            fh.write("".join(out))

    inc = ["; generated by tools/build_stage_anim_snes.py -- do not edit\n",
           f".BANK {TAB_BANK} SLOT 0\n.ORGA ${TAB_ADDR:04X}\n"
           ".SECTION \"StgAnimSnesTabs\" FORCE\n"]
    inc.extend(tables)
    inc.extend(pooltab)
    inc.append(".ENDS\n")
    for i in range(len(STAGE_NAMES)):
        inc.append(f'.INCLUDE "gen_fight/stg{i}_anim_snes.inc"\n')
    open(os.path.join(OUT, "stage_anim_snes.inc"), "w").write("".join(inc))
    print(f"SNES animations: {clip_id} clips, "
          f"{sum(len(p) for p in pools)} pool bytes")


if __name__ == "__main__":
    pv = None
    if "--preview" in sys.argv:
        pv = sys.argv[sys.argv.index("--preview") + 1]
    emit(pv)
