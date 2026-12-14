#!/usr/bin/env python3
"""Experimental arcade-person overlay on a rich stage, with real SNES clips.

Keeps other clips unchanged, rebuilds the selected person clip from the SFF
frames, and checks the resulting separate candidate with verify_v2.py.
Does not modify the active stages_v2 or the earlier rich candidates.
"""
import argparse
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(HERE, "stage_v2")]
import stage_requant as sr  # noqa: E402
import build_stages as bs  # noqa: E402
import mugen_bg as mb  # noqa: E402
import source as source  # noqa: E402
import anim as A  # noqa: E402
from stage_v2.verify_v2 import decode_tile  # noqa: E402

STAGES = {
    "jpn": {
        "name": "KOF98-JpnStreetStage", "clip": 4,
        # arcade layer and x-limits for people only, excluding cars/shops
        "people": [(5, 335, 404, 72, 158), (6, 418, 443, 72, 158),
                   (9, 364, 418, 65, 158)],
    },
    "bazar": {
        "name": "KOF98-Mid.EastStage", "clip": 2,
        "people": [(5, 112, 136, 72, 165),
                   (5, 152, 188, 82, 165),
                   (6, 192, 273, 82, 165),
                   (6, 280, 320, 90, 166)],
    },
}
BASE = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai/ready")


def rgba_layer(stage, name, layer, t, x0, x1, y0=0, y1=224):
    """Arcade layer rendered independently, downscaled in premultiplied RGB."""
    raw = source.crop_rows(name, stage.render(t, width=752, world=True, only=[layer]))
    a = raw.astype(np.float32)
    a[..., :3] *= a[..., 3:4] / 255
    a = np.asarray(Image.fromarray(a.astype(np.uint8), "RGBA").resize(
        (512, 224), Image.Resampling.BOX)).copy()
    alpha = a[..., 3].copy()
    rgb = np.divide(a[..., :3].astype(np.float32), alpha[..., None] / 255,
                    out=np.zeros((224, 512, 3), np.float32),
                    where=alpha[..., None] > 0).clip(0, 255).astype(np.uint8)
    alpha[:, :x0] = 0
    alpha[:, x1:] = 0
    alpha[:y0, :] = 0
    alpha[y1:, :] = 0
    # Nearest-neighbour alpha after downscale: no grey matte on outline.
    return rgb, alpha > 118


def pasted_people(st, name, source_rgb, entries, tick):
    rgb = source_rgb.copy()
    union = np.zeros(rgb.shape[:2], bool)
    for layer, x0, x1, y0, y1 in entries:
        color, mask = rgba_layer(st, name, layer, tick, x0, x1, y0, y1)
        rgb[mask] = color[mask]
        union |= mask
    return rgb, union


def clip_ticks(c):
    seen = {}
    tick = 0
    for state, duration in c["sequence_state_ticks"]:
        seen.setdefault(state, tick)
        tick += duration
    return [seen.get(i, 0) for i in range(len(c["state_tilemap_words"]))]


def old_clip_frame(base_idx, spec, old_pool, ci):
    idx = base_idx.copy()
    for (ty, tx), w in zip(spec["cells_ty_tx"], spec["state_tilemap_words"][ci]):
        px = decode_tile(old_pool, w & 0x3ff)
        if (w >> 14) & 1:
            px = px[:, ::-1]
        if (w >> 15) & 1:
            px = px[::-1]
        idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = \
            (((w >> 10) & 7) - 2) * 15 + px - 1
    return idx


def encode4bpp(idx):
    px = np.asarray(idx, np.uint8).reshape(8, 8) + 1
    b = bytearray()
    for lo, hi in ((0, 1), (2, 3)):
        for row in px:
            b.append(sum(((int(x) >> lo) & 1) << (7 - i) for i, x in enumerate(row)))
            b.append(sum(((int(x) >> hi) & 1) << (7 - i) for i, x in enumerate(row)))
    return bytes(b)


def tile_palette(lab, palette):
    choices = [(((lab.reshape(-1, 1, 3) - palette[p][None]) ** 2)
                .sum(-1).min(-1).sum(), p) for p in range(3)]
    return min(choices)[1]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stage", choices=STAGES)
    ap.add_argument("--max-cells", type=int, default=16,
                    help="max dynamic person cells added to the existing clip")
    ap.add_argument("--states", type=int, default=4,
                    help="keep this many distinct source poses in person clip")
    ap.add_argument("--prune-cells", action="store_true",
                    help="trim low-motion cells to fit more poses in the reserved pool")
    args = ap.parse_args()
    conf = STAGES[args.stage]
    name = conf["name"]
    src = os.path.join(BASE, args.stage + "_rich")
    dest = os.path.join(BASE, args.stage + "_people")
    os.makedirs(os.path.join(dest, "anim"), exist_ok=True)
    original = Image.open(os.path.join(src, name + ".png"))
    pal = np.asarray(original.getpalette()[:135], np.int64).reshape(3, 15, 3)
    plab = sr.srgb_to_oklab(pal)
    base_idx = np.asarray(original).copy()
    manifest = json.load(open(os.path.join(src, "anim", name + ".json")))
    clip = manifest["clips"][conf["clip"]]
    pool = bytearray(open(os.path.join(src, "anim", name + ".pool.chr"), "rb").read())
    st = mb.Stage(os.path.join(ROOT, "assets/stages", name))
    ticks = clip_ticks(clip)
    n_states = len(ticks)
    picks = sorted({0} | {round(i * (n_states - 1) / (args.states - 1))
                          for i in range(args.states)})
    remap = {s: picks.index(min(picks, key=lambda p: (abs(p - s), p)))
             for s in range(n_states)}
    ticks = [ticks[i] for i in picks]
    seq = []
    for s, duration in clip["sequence_state_ticks"]:
        v = remap[s]
        if seq and seq[-1][0] == v:
            seq[-1][1] += duration
        else:
            seq.append([v, duration])

    # A full-resolution arcade silhouette is pasted on top of the new stage,
    # but the original background is retained through its transparent pixels.
    raw_states = []
    masks = []
    for i, t in enumerate(ticks):
        old = old_clip_frame(base_idx, clip, pool, picks[i])
        rgb, mask = pasted_people(st, name, pal.reshape(-1, 3)[old].astype(np.uint8),
                                  conf["people"], t)
        raw_states.append(rgb)
        masks.append(mask)
    old_cells = {tuple(c) for c in clip["cells_ty_tx"]}
    person_cells = sorted({(int(y) // 8, int(x) // 8)
                           for mask in masks for y, x in zip(*np.where(mask))})
    # Quantize the COMPLETE arcade silhouettes, not only the sparse old
    # animation cells. Preserve person pixels and every other clip's pose 0;
    # reduce only the background with the remaining static tile budget.
    target_lab = sr.srgb_to_oklab(raw_states[0])
    person_idx = {}
    for ty, tx in person_cells:
        ys, xs = slice(ty * 8, ty * 8 + 8), slice(tx * 8, tx * 8 + 8)
        lab = target_lab[ys, xs]
        p = tile_palette(lab, plab)
        dist = ((lab.reshape(-1, 1, 3) - plab[p][None]) ** 2).sum(-1)
        person_idx[ty, tx] = p * 15 + dist.argmin(-1).reshape(8, 8)
    other_cells = {tuple(c) for j, other in enumerate(manifest["clips"])
                   if j != conf["clip"] for c in other["cells_ty_tx"]}
    forced = dict(person_idx)
    for ty, tx in other_cells:
        forced[ty, tx] = base_idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
    keys = {A.canon_key((tile % 15).reshape(-1)) for tile in forced.values()}
    # Many medoids coincide with the reserved person tiles. Recover this
    # overlap as background detail instead of leaving unused VRAM capacity.
    keep = min(512, 512 - len(keys) + 60)
    print(f"person cells {len(person_cells)}, reserved patterns {len(keys)}, "
          f"background budget {keep}")
    if keep < 96:
        print("FAIL: preserving all arcade people leaves too few background tiles")
        return 1
    final_idx = None
    for _ in range(5):
        med, arg, _ = sr.reduce_tiles(sr.tiles_of(target_lab), plab, k=keep)
        idx = np.array(sr.compose(med, arg, pal))
        for (ty, tx), tile in forced.items():
            idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = tile
        trial = Image.fromarray(idx.astype(np.uint8), "P")
        count = sr.count_tiles(trial)
        if count <= 512:
            final_idx = idx
            break
        keep -= count - 512 + 2
    if final_idx is None:
        print("FAIL: static budget with full silhouettes")
        return 1
    stage_png = Image.fromarray(final_idx.astype(np.uint8), "P")
    stage_png.putpalette(original.getpalette())
    static_count = len(bs.emit_stage_image(stage_png)[0]) // 32 if hasattr(bs, "emit_stage_image") else sr.count_tiles(stage_png)
    print(f"{name}: arcade people in {len(person_cells)} cells, static {static_count}/512")
    stage_png.convert("RGB").resize((1024, 448), Image.Resampling.NEAREST).save(
        os.path.join(dest, "preview_static.png"))
    if static_count > 512:
        print("FAIL: static budget exceeded; not writing candidate")
        return 1

    # For any cell not explicitly selected for the new clip, leave the
    # complete person static; for selected cells draw each source pose with a
    # palette group fixed to the static cell, so the first state is exact.
    candidates = old_cells | set(person_cells)
    score = {}
    for c in candidates:
        ty, tx = c
        ys, xs = slice(ty * 8, ty * 8 + 8), slice(tx * 8, tx * 8 + 8)
        activity = sum(int(m[ys, xs].sum()) for m in masks)
        score[c] = (activity, c in old_cells)
    def movement(c):
        ty, tx = c
        ys, xs = slice(ty * 8, ty * 8 + 8), slice(tx * 8, tx * 8 + 8)
        return sum(int((masks[i][ys, xs] != masks[0][ys, xs]).sum())
                   for i in range(1, len(masks)))
    selected = set(old_cells) | set(sorted(set(person_cells) - old_cells,
                                           key=lambda c: (movement(c), score[c]),
                                           reverse=True)[:args.max_cells])
    # Keep other clips untouched.
    selected -= other_cells
    states = []
    for i, rgb in enumerate(raw_states):
        arr = final_idx.copy()
        for ty, tx in selected:
            ys, xs = slice(ty * 8, ty * 8 + 8), slice(tx * 8, tx * 8 + 8)
            if i == 0:
                continue
            # Grupo de paleta escolhido pelo conteudo da celula naquele
            # estado (antes era o pixel do canto do tile estatico, o que
            # jogava a pessoa num grupo sem as cores dela).
            lab = sr.srgb_to_oklab(rgb[ys, xs])
            best = None
            for p in range(3):
                dist = ((lab.reshape(-1, 1, 3) - plab[p][None]) ** 2).sum(-1)
                cost = dist.min(1).sum()
                if best is None or cost < best[0]:
                    best = (cost, p, dist.argmin(1))
            arr[ys, xs] = best[1] * 15 + best[2].reshape(8, 8)
        states.append(arr)

    # Preserve the other clips byte for byte. Rebuild this clip in its own
    # reserved pool segment: dedup actual 4bpp patterns across palette groups.
    base = clip["pool_tile_base"]
    capacity = clip["pool_tiles"]
    cells = sorted(selected)
    def pack(cells):
        patterns = {}
        words = []
        for frame in states:
            ws = []
            for ty, tx in cells:
                tile = frame[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
                p = int(tile[0, 0]) // 15
                if not np.all(tile // 15 == p):
                    raise ValueError("mixed palette group")
                pat = (tile - p * 15).astype(np.uint8)
                key = A.canon_key(pat.reshape(-1))
                if key not in patterns:
                    patterns[key] = len(patterns)
                canonical = np.frombuffer(key, np.uint8)
                f = next(f for f in range(4)
                         if np.array_equal(canonical[sr.PERM[f]], pat.reshape(-1)))
                ws.append(base + patterns[key] | ((p + 2) << 10) | (f << 14))
            words.append(ws)
        return patterns, words

    patterns, words = pack(cells)
    if args.prune_cells and len(patterns) > capacity:
        # Prefer cells with more person coverage and visible movement between
        # poses. Low priority cells freeze in their already painted state 0.
        def rank(c):
            ty, tx = c
            ys, xs = slice(ty * 8, ty * 8 + 8), slice(tx * 8, tx * 8 + 8)
            moving = sum(int((state[ys, xs] != states[0][ys, xs]).sum())
                         for state in states[1:])
            return (moving + 0.2 * score[c][0] + 3 * movement(c),
                    movement(c), score[c][0], c)
        removal = sorted(cells, key=rank)
        while len(patterns) > capacity and removal:
            cells.remove(removal.pop(0))
            patterns, words = pack(cells)
    print(f"clip: {len(cells)} cells, {len(patterns)}/{capacity} reserved tiles")
    if len(patterns) > capacity:
        print("FAIL: pool budget exceeded; not writing candidate")
        return 1
    for key, k in patterns.items():
        pool[(base + k) * 32:(base + k + 1) * 32] = encode4bpp(np.frombuffer(key, np.uint8))
    clip["cells_ty_tx"] = [[y, x] for y, x in cells]
    clip["state_tilemap_words"] = words
    clip["sequence_state_ticks"] = seq
    stage_png.save(os.path.join(dest, name + ".png"))
    with open(os.path.join(dest, "anim", name + ".json"), "w") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=1)
    with open(os.path.join(dest, "anim", name + ".pool.chr"), "wb") as f:
        f.write(pool)
    r = subprocess.run([sys.executable, "-I", os.path.join(HERE, "stage_v2/verify_v2.py"), dest],
                       text=True, capture_output=True)
    print(r.stdout or r.stderr)
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
