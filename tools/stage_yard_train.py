#!/usr/bin/env python3
"""Patio ferroviario: fundo novo vazio + locomotiva do arcade como bloco de tiles.

A locomotiva do arcade (camada estatica BG 0) entra num bloco fixo de celulas
8x8 com tiles dedicados -- o mesmo truque de "chefe grande": o bloco consome
orçamento proprio e nao passa pelo alocador do fundo, entao mantem o detalhe
do arcade (rodas, grade, chapeu) em vez de virar mancha.

O fundo (sem trem) vem de uma prancha de IA; ele e' reduzido com o restante do
orcamento de 512 tiles, preservando a pose 0 dos clips que continuam valendo.

Uso:
    python3 tools/stage_yard_train.py PRANCHA --out DIR [--sigma 0.08]
"""
import argparse
import json
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(HERE, "stage_v2"),
                os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2")]
import stage_requant as sr          # noqa: E402
import style_metrics as sm         # noqa: E402
import mugen_bg as mb              # noqa: E402
import source as S                 # noqa: E402
import anim as A                   # noqa: E402
from source import bilateral_lab   # noqa: E402
from stage_ai_adapt import fit, stage_palettes  # noqa: E402

STAGE = "KOF98-USAYardStage"
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
# bloco da locomotiva (celulas 8x8) medido no render do arcade
BLOCK = (26, 3, 39, 22)          # tx0, ty0, tx1, ty1 (exclusivo)
# silhueta aproximada da locomotiva em 512x224: (x0, y0, x1, y1)
LOCO_RECTS = [(232, 38, 292, 100), (226, 96, 298, 120),
              (229, 118, 299, 146), (238, 146, 292, 165),
              (214, 52, 236, 80)]


def loco_mask(shape=(224, 512)):
    """mascara da locomotiva, com 2 px de folga."""
    m = np.zeros(shape, bool)
    for x0, y0, x1, y1 in LOCO_RECTS:
        m[y0:y1, x0:x1] = True
    for _ in range(2):
        m[1:] |= m[:-1]
        m[:-1] |= m[1:]
        m[:, 1:] |= m[:, :-1]
        m[:, :-1] |= m[:, 1:]
    return m


def arcade_block(st, block, tick=0, dy=0):
    """RGB 512x224 do arcade com alpha; devolve so o bloco."""
    w = st.render(tick, width=752, world=True)
    a = S.crop_rows(STAGE, w).astype(np.float32)
    a[..., :3] *= a[..., 3:4] / 255
    im = Image.fromarray(a.astype(np.uint8), "RGBA").resize(
        (512, 224), Image.Resampling.LANCZOS)
    a = np.asarray(im).astype(np.float32)
    alpha = a[..., 3]
    rgb = np.divide(a[..., :3], alpha[..., None] / 255,
                    out=np.zeros((224, 512, 3), np.float32),
                    where=alpha[..., None] > 0).clip(0, 255)
    tx0, ty0, tx1, ty1 = block
    ys = slice(ty0 * 8 + dy, ty1 * 8 + dy)
    xs = slice(tx0 * 8, tx1 * 8)
    return rgb[ys, xs], alpha[ys, xs] > 110


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("board")
    ap.add_argument("--out", default=os.path.join(
        ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai/ready/yard_train"))
    ap.add_argument("--sigma", type=float, default=0.08)
    ap.add_argument("--clean", type=int, default=1)
    ap.add_argument("--dy", type=int, default=0, help="ajuste vertical do bloco")
    ap.add_argument("--dx", type=int, default=0)
    ap.add_argument("--right-from", default="",
                    help="prancha da qual copiar a area dos trens removidos")
    ap.add_argument("--right-x", type=int, default=0,
                    help="coluna inicial (em 512) da area copiada")
    ap.add_argument("--loco-tiles", type=int, default=0,
                    help="funde padroes da locomotiva ate N tiles (0 = nao)")
    ap.add_argument("--floor-flat", type=int, default=0,
                    help="linhas do chao com peso reduzido (cascalho chapado)")
    a = ap.parse_args()

    os.makedirs(os.path.join(a.out, "anim"), exist_ok=True)
    pal, plab = stage_palettes(STAGE)
    st = mb.Stage(os.path.join(ROOT, "assets/stages", STAGE))

    # ---------------------------------------------------------- fundo IA --
    rgb = fit(Image.open(a.board)).astype(np.int64)
    if a.right_from and a.right_x:
        alt = fit(Image.open(a.right_from)).astype(np.int64)
        rgb[:, a.right_x:] = alt[:, a.right_x:]
        print(f"   base + area dos trens a partir de x={a.right_x}")
    lab = bilateral_lab(sr.srgb_to_oklab(rgb), sigma_s=1.6, sigma_r=a.sigma, iters=2)
    flat = plab.reshape(-1, 3)
    d = ((lab.reshape(-1, 1, 3) - flat[None]) ** 2).sum(-1)
    q = d.argmin(1).reshape(lab.shape[:2])
    print(f"   fundo: erro de lock {np.sqrt(d.min(1).mean()):.4f} OKLab")
    for _ in range(a.clean):
        one = np.zeros((45,) + q.shape, np.float32)
        one[q, np.arange(q.shape[0])[:, None], np.arange(q.shape[1])] = 1
        acc = np.zeros_like(one)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                acc += np.roll(np.roll(one, dy, 1), dx, 2)
        q = acc.argmax(0)
    lab = flat[q].reshape(lab.shape)

    # ------------------------------------------------- locomotiva arcade --
    tx0, ty0, tx1, ty1 = BLOCK
    brgb, bmask = arcade_block(st, BLOCK, dy=a.dy)
    blab = bilateral_lab(sr.srgb_to_oklab(brgb), sigma_s=1.6, sigma_r=0.05, iters=1)
    silhouette = loco_mask()[(ty0 * 8 + a.dy):(ty1 * 8 + a.dy),
                             (tx0 * 8):(tx1 * 8)]
    block_idx = np.zeros((ty1 - ty0, tx1 - tx0, 8, 8), np.int64)
    for ty in range(ty1 - ty0):
        for tx in range(tx1 - tx0):
            cell = blab[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
            px = cell.reshape(-1, 3)
            best = None
            for p in range(3):
                dist = ((px[:, None] - plab[p][None]) ** 2).sum(-1)
                cost = dist.min(1).sum()
                if best is None or cost < best[0]:
                    best = (cost, p, dist.argmin(1))
            tile = best[2].reshape(8, 8) + best[1] * 15
            # fora da silhueta: usa o fundo novo (mesmo grupo), sem costura
            out = ~silhouette[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
            if out.any():
                p = best[1]
                bgcell = q[ty0 * 8 + ty * 8:ty0 * 8 + ty * 8 + 8,
                            tx0 * 8 + tx * 8:tx0 * 8 + tx * 8 + 8]
                bgcell = bgcell % 15
                tile = np.where(out, bgcell + p * 15, tile)
            block_idx[ty, tx] = tile

    if a.loco_tiles:
        cells = [(ty, tx) for ty in range(ty1 - ty0) for tx in range(tx1 - tx0)
                 if silhouette[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8].any()]
        if len(cells) > a.loco_tiles:
            X = np.stack([blab[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8].reshape(-1)
                          for ty, tx in cells])
            rep = A.agglomerate(X, np.ones(len(cells)), a.loco_tiles)
            for i, (ty, tx) in enumerate(cells):
                ry, rx = cells[int(rep[i])]
                block_idx[ty, tx] = block_idx[ry, rx]
            print(f"   locomotiva fundida: {len(cells)} -> "
                  f"{len({int(r) for r in rep})} padroes alvo")

    forced = {}
    block_cells = set()
    for ty in range(ty1 - ty0):
        for tx in range(tx1 - tx0):
            m = silhouette[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
            if not m.any():
                continue
            yy, xx = (ty0 + ty) * 8 + a.dy, (tx0 + tx) * 8 + a.dx
            if 0 <= yy <= 216 and 0 <= xx <= 504:
                forced[(ty0 + ty, tx0 + tx)] = block_idx[ty, tx]
                block_cells.add((ty0 + ty, tx0 + tx))
    print(f"   locomotiva: {len(forced)} celulas no bloco")
    # A pose 0 de cada clip mantido tambem e' obrigatoria: entra no orcamento
    # reservado antes de reduzir o fundo.
    from stage_ai_adapt import decode_tile
    src_man = json.load(open(os.path.join(V2, "anim", STAGE + ".json")))
    pool_old = open(os.path.join(V2, "anim", STAGE + ".pool.chr"), "rb").read()
    kept = list(src_man["clips"])
    for c in kept:
        for (ty, tx), w in zip(c["cells_ty_tx"], c["state_tilemap_words"][0]):
            if (ty, tx) in forced:
                continue
            px = decode_tile(pool_old, w & 0x3FF)
            if (w >> 14) & 1:
                px = px[:, ::-1]
            if (w >> 15) & 1:
                px = px[::-1]
            p = ((w >> 10) & 7) - 2
            tile = np.full((8, 8), p * 15, np.int64)
            tile[px > 0] = p * 15 + (px[px > 0] - 1)
            forced[(ty, tx)] = tile
    keys = {A.canon_key((t.reshape(-1) % 15)) for t in forced.values()}
    print(f"   locomotiva + poses 0: {len(forced)} celulas, "
          f"{len(keys)} padroes dedicados")

    # ------------------------------------------------------ arte final ----
    weights = np.ones(sr.NT, np.float32)
    if a.floor_flat:
        rows = a.floor_flat // 8
        for ty in range(sr.TH - rows, sr.TH):
            weights[ty * sr.TW:(ty + 1) * sr.TW] = 0.22
        print(f"   chao chapado: {a.floor_flat} linhas com peso 0.22")
    keep = 512 - len(keys)
    idx = None
    for _ in range(6):
        med, arg, _ = sr.reduce_tiles(sr.tiles_of(lab), plab, k=max(keep, 64),
                                      weights=weights)
        cand = np.array(sr.compose(med, arg, pal))
        for (ty, tx), tile in forced.items():
            cand[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = tile
        n = sr.count_tiles(Image.fromarray(cand.astype(np.uint8), "P"))
        if n <= 512:
            idx = cand
            break
        keep -= n - 512 + 2
    if idx is None:
        print("FAIL: orcamento estatico")
        return 1
    # Pose 0 ja entrou em `forced`; nada a refazer aqui.
    png = Image.fromarray(idx.astype(np.uint8), "P")
    png.putpalette([int(v) for v in pal.reshape(-1)] + [0] * (768 - 135))
    png.save(os.path.join(a.out, STAGE + ".png"), optimize=True)

    # ------------------------------------------------------------ clips ---
    src_man = json.load(open(os.path.join(V2, "anim", STAGE + ".json")))
    man = dict(src_man)
    man["clips"] = []
    for c in src_man["clips"]:
        keep_idx = [i for i, cell in enumerate(c["cells_ty_tx"])
                    if tuple(cell) not in block_cells]
        if len(keep_idx) == len(c["cells_ty_tx"]):
            man["clips"].append(c)
            continue
        nc = dict(c)
        nc["cells_ty_tx"] = [c["cells_ty_tx"][i] for i in keep_idx]
        nc["state_tilemap_words"] = [[w[i] for i in keep_idx]
                                     for w in c["state_tilemap_words"]]
        nc["note"] = (c.get("note", "") +
                      " | celulas sobre a locomotiva agora sao arte estatica")
        if nc["cells_ty_tx"]:
            man["clips"].append(nc)
    shutil.copy(os.path.join(V2, "anim", STAGE + ".pool.chr"),
                os.path.join(a.out, "anim", STAGE + ".pool.chr"))
    with open(os.path.join(a.out, "anim", STAGE + ".json"), "w") as f:
        json.dump(man, f, indent=1, ensure_ascii=False)

    m = sm.metrics(os.path.join(a.out, STAGE + ".png"))
    t = sr.count_tiles(png)
    print(f"{STAGE}: {t}/512 tiles | {m['colors']} cores | "
          f"{m['colors_per_tile']:.2f} c/tile | HF {m['hf']:.2f} | "
          f"HF chao {m['hf_floor']:.2f} | bordas {m['floor_edges_pct']:.1f}%")
    png.convert("RGB").resize((1024, 448), Image.Resampling.NEAREST).save(
        os.path.join(a.out, "preview.png"))
    ref = Image.open(os.path.join(V2, STAGE + ".png")).convert("RGB")
    sheet = Image.new("RGB", (1024 * 2 + 12, 448 + 26), (14, 14, 18))
    d2 = ImageDraw.Draw(sheet)
    d2.text((6, 6), "v2 (arcade atual)", fill=(230, 220, 200))
    d2.text((1024 + 18, 6), f"fundo IA + locomotiva do arcade ({t} tiles)",
            fill=(230, 220, 200))
    sheet.paste(ref.resize((1024, 448), Image.NEAREST), (0, 26))
    sheet.paste(png.convert("RGB").resize((1024, 448), Image.NEAREST),
                (1024 + 12, 26))
    sheet.save(os.path.join(a.out, "compare.png"))

    r = subprocess.run([sys.executable, "-I",
                        os.path.join(HERE, "stage_v2/verify_v2.py"), a.out],
                       capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip())
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
