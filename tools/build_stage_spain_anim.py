#!/usr/bin/env python3
"""Espanha SSF2: gera o pacote v2 (PNG estatico + clip + pool) e valida.

Uso:
    python3 tools/build_stage_spain_anim.py [OUTDIR]

OUTDIR padrao: assets/stages/stages_png_snes/redesign_ssf2/integration
Grava KOF98-SpainStage.png, anim/KOF98-SpainStage.json e .pool.chr.
O clip anima apenas reflexos da agua e a coroa do jato: <= 8 celulas por
pose, para caber no orcamento de 8 tiles/pose do documento de redesenho.
"""
import json
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import build_stage_spain_ssf2 as art  # noqa: E402

STAGE = "KOF98-SpainStage"
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
    ROOT, "assets/stages/stages_png_snes/redesign_ssf2/integration")


def encode4bpp(idx64):
    """64 indices 0..14 (cor c -> valor c+1) -> 32 bytes SNES planar."""
    px = (np.asarray(idx64).reshape(8, 8) + 1).astype(np.uint8)
    out = bytearray()
    for planes in ((0, 1), (2, 3)):
        for r in range(8):
            lo = hi = 0
            for x in range(8):
                v = int(px[r, x])
                lo |= ((v >> planes[0]) & 1) << (7 - x)
                hi |= ((v >> planes[1]) & 1) << (7 - x)
            out += bytes((lo, hi))
    return bytes(out)


def palette_index(img, rgb, grp=None):
    """Indice da cor da paleta (de um grupo, se dado) mais proxima de rgb."""
    pal = img.getpalette()
    rng = range(15) if grp is not None else range(45)
    best = None
    for c in rng:
        i = grp * 15 + c if grp is not None else c
        col = np.array(pal[i * 3:i * 3 + 3], np.int64)
        d = int(((col - np.array(rgb, np.int64)) ** 2).sum())
        if best is None or d < best[0]:
            best = (d, i)
    return best[1]


def cell_group(idx, ty, tx):
    blk = idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8].reshape(-1)
    nz = blk[blk != 0]
    if not len(nz):
        return 0
    return int(np.bincount(nz // 15).argmax())


def lizard():
    """Poses do lagarto (SFF grupo 20) como RGBA, recortadas."""
    sys.path.insert(0, HERE)
    from sff import Sff
    sff = Sff(os.path.join(ROOT, "assets/stages", STAGE + ".sff"))
    pal = []
    if sff.palettes and sff.palettes[0]:
        pal = [c for rgb in sff.palettes[0] for c in rgb]
    pal += [0] * (768 - len(pal))
    out = []
    for sp in sff.sprites:
        if sp.group != 20 or sp.number > 8 or sp.pix is None:
            continue
        im = Image.frombytes("P", (sp.w, sp.h), sp.pix)
        im.putpalette(pal)
        pix = np.array(im)
        rgba = np.array(im.convert("RGBA"))
        rgba[:, :, 3] = np.where(pix == 0, 0, 255)   # indice 0 = transparencia
        im = Image.fromarray(rgba, "RGBA")
        im = im.crop(im.getbbox())
        out.append(im)
    return out


# sparkles: (x, y) 2x2 clusters + crown dots painted over the base, per pose
SPARKLES = {
    0: [],
    1: [(228, 177), (252, 179), (280, 177), (298, 179),
        (254, 94, "white"), (258, 94, "white"), (256, 92, "light")],
    2: [(220, 179), (244, 177), (288, 179), (304, 177),
        (255, 95, "white"), (259, 95, "white"), (257, 93, "light")],
}
SEQUENCE = [(0, 26), (1, 18), (2, 18), (1, 16)]


def build_poses(base):
    idx = np.array(base)
    targets = {"white": art.WHITE, "light": art.TEAL_XL}
    poses = []
    for pose, dots in SPARKLES.items():
        px = idx.copy()
        for dot in dots:
            x, y = dot[0], dot[1]
            kind = dot[2] if len(dot) > 2 else "sparkle"
            grp = cell_group(idx, y // 8, x // 8)
            if kind == "sparkle":
                px[y, x] = palette_index(base, art.WHITE, grp)
                px[y, x + 1] = palette_index(base, art.WHITE, grp)
                px[y + 1, x] = palette_index(base, art.TEAL_XL, grp)
                px[y + 1, x + 1] = palette_index(base, art.TEAL_XL, grp)
            else:
                px[y, x] = palette_index(
                    base, art.WHITE if kind == "white" else art.TEAL_XL, grp)
        poses.append(px)
    return poses


def main():
    os.makedirs(os.path.join(OUT, "anim"), exist_ok=True)
    raw = art.draw()
    img, ntiles, rmse = art.quantize(raw)
    png = os.path.join(OUT, STAGE + ".png")
    img.save(png, optimize=True)

    idx = np.array(img)
    poses = build_poses(img)
    cells = set()
    for px in poses:
        ys, xs = np.nonzero(px != idx)
        cells |= {(int(y) // 8, int(x) // 8) for y, x in zip(ys, xs)}
    cells = sorted(cells)
    groups = {c: cell_group(idx, *c) for c in cells}
    changed = [int((poses[p] != idx).sum()) for p in range(len(poses))]

    pool = bytearray()
    tile_of = {}
    words = []
    for px in poses:
        ws = []
        for ty, tx in cells:
            pat = (px[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] % 15).astype(np.uint8)
            key = (pat.tobytes(), groups[(ty, tx)])
            if key not in tile_of:
                tile_of[key] = len(pool) // 32
                pool += encode4bpp(pat)
            ws.append(tile_of[key] | ((2 + groups[(ty, tx)]) << 10))
        words.append(ws)

    spec = {
        "stage": STAGE,
        "tick_rate": 60,
        "static_tiles": int(ntiles),
        "pool_tiles": len(pool) // 32,
        "pool_budget": 160,
        "dropped_layers": [],
        "clips": [{
            "id": STAGE + "_agua",
            "arcade_layers": [{"bg_index": 2, "name": "BG 10", "action": 10}],
            "cells_ty_tx": [[int(y), int(x)] for y, x in cells],
            "pool_tiles": len(pool) // 32,
            "pool_tile_base": 0,
            "cycle_ticks": sum(t for _, t in SEQUENCE),
            "sequence_state_ticks": [[a, b] for a, b in SEQUENCE],
            "state_tilemap_words": words,
            "note": "words = pool tile | (2+pal)<<10; pose 0 = arte estatica",
        }],
        "movers_not_in_tiles": [{
            "id": "lagarto",
            "source": "KOF98-SpainStage.sff grupo 20",
            "mode": "obj_resident (mesmo mecanismo da gaivota da Coreia)",
            "poses": 9,
            "sprite_size": [24, 16],
            "path": "atravessa o chao da esquerda para a direita",
        }],
    }
    with open(os.path.join(OUT, "anim", STAGE + ".json"), "w") as f:
        json.dump(spec, f, indent=1, ensure_ascii=False)
    with open(os.path.join(OUT, "anim", STAGE + ".pool.chr"), "wb") as f:
        f.write(bytes(pool))

    print(f"{STAGE}: {ntiles} tiles estaticos, rmse {rmse:.4f}")
    print(f"clip: {len(cells)} celulas, {len(pool)//32} tiles de pool, "
          f"pixels alterados por pose {changed}")

    # preview: 3 estados da agua lado a lado, recorte da fonte
    crop = (196, 84, 320, 196)
    sheet = Image.new("RGB", ((crop[2] - crop[0]) * 4 * 3 + 24, (crop[3] - crop[1]) * 4 + 40),
                      (18, 18, 22))
    prev = ImageDraw.Draw(sheet)
    for i, px in enumerate(poses):
        im = Image.fromarray(px, "P")
        im.putpalette(img.getpalette())
        im = im.convert("RGB").crop(crop).resize(
            ((crop[2] - crop[0]) * 4, (crop[3] - crop[1]) * 4), Image.NEAREST)
        prev.text((i * (im.width + 12) + 4, 6), f"pose {i}", fill=(240, 230, 200))
        sheet.paste(im, (i * (im.width + 12), 24))
    sheet.save(os.path.join(OUT, "spain_anim_states.png"))

    # GIF: agua + lagarto do SFF atravessando o chao
    frames = []
    for frame_no, pose in enumerate([0, 1, 2, 1, 0, 1, 2, 1]):
        im = Image.fromarray(poses[pose], "P")
        im.putpalette(img.getpalette())
        im = im.convert("RGB")
        liz = lizard()[frame_no % len(lizard())]
        im.paste(liz, (352 + frame_no * 12, 202), liz)
        frames.append(im)
    frames[0].save(os.path.join(OUT, "spain_anim.gif"), save_all=True,
                   append_images=frames[1:], duration=130, loop=0)

    print("verificando com verify_v2...")
    r = subprocess.run([sys.executable, "-I",
                        os.path.join(HERE, "stage_v2/verify_v2.py"), OUT],
                       capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip())
    return 0 if r.returncode == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
