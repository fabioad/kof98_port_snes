#!/usr/bin/env python3
"""Adapta uma prancha gerada por IA ao pipeline SNES do port.

  IA (2048x896, RGB pintado)
    -> recorte/redimensionamento para 512x224
    -> alinhamento opcional da linha do chao
    -> alocador real do projeto (3 paletas x 15 cores, 512 tiles, flips)
    -> PNG indexado + previa 2x + comparacao com o v2 + metricas

O desenho da IA e tratado como "hires": o alocador de stage_requant.py faz
o resto, entao o resultado respeita o mesmo orcamento dos outros cenarios.

Uso:
    python3 tools/build_stage_ai.py STAGE AI_PNG [--shift N] [--out DIR]

STAGE e o nome curto (jpn, korea, bazar, yard).
"""
import argparse
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2"))
import stage_requant as sr          # noqa: E402
import style_metrics as sm         # noqa: E402

W, H = 512, 224
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
AI = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai")
FULL = {"jpn": "KOF98-JpnStreetStage", "korea": "KOF98-KoreaStage",
        "bazar": "KOF98-Mid.EastStage", "yard": "KOF98-USAYardStage"}


def fit(img, shift=0):
    """RGB qualquer -> 512x224 RGB, deslocando o eixo Y se pedido."""
    im = img.convert("RGB")
    if im.width != W or im.height != H:
        # reduz em duas etapas para nao serrilhar: metade, depois BOX
        while im.width > W * 2 and im.height > H * 2:
            im = im.resize((im.width // 2, im.height // 2), Image.BOX)
        im = im.resize((W, H), Image.LANCZOS)
    a = np.asarray(im).astype(np.int64)
    if shift:
        a = np.roll(a, shift, axis=0)
        a[:shift] = a[shift]          # borda superior: repete a primeira linha
    return a


def quantize(rgb):
    """512x224 RGB -> PNG indexado 45 cores, <=512 tiles (alocador real)."""
    lab = sr.srgb_to_oklab(rgb)
    lab_t = sr.tiles_of(lab)
    pal_lab, pal_rgb, _ = sr.design_palettes(lab_t)
    med, arg, _ = sr.reduce_tiles(lab_t, pal_lab)
    img = sr.compose(med, arg, pal_rgb)
    return img, sr.count_tiles(img)


def contact(stage, raw, final, out):
    """v2 | IA quantizada, mesma camera, 2x."""
    ref = Image.open(os.path.join(V2, FULL[stage] + ".png")).convert("RGB")
    sheet = Image.new("RGB", (W * 2 + 12, H * 2 + 34), (14, 14, 18))
    d = ImageDraw.Draw(sheet)
    d.text((6, 6), "v2 (atual)", fill=(230, 220, 200))
    d.text((W + 18, 6), "IA + alocador 512", fill=(230, 220, 200))
    sheet.paste(ref.resize((W * 2, H * 2), Image.NEAREST), (0, 30))
    sheet.paste(final.convert("RGB").resize((W * 2, H * 2), Image.NEAREST),
                (W + 12, 30))
    sheet.save(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stage", choices=sorted(FULL))
    ap.add_argument("ai_png")
    ap.add_argument("--shift", type=int, default=0,
                    help="desloca a arte na vertical (+ para baixo)")
    ap.add_argument("--out", default=None)
    a = ap.parse_args()

    outdir = a.out or os.path.join(AI, "ready")
    os.makedirs(outdir, exist_ok=True)

    src = Image.open(a.ai_png)
    rgb = fit(src, a.shift)
    img, ntiles = quantize(rgb)

    png = os.path.join(outdir, a.stage + "_ssf2.png")
    img.save(png, optimize=True)
    img.convert("RGB").resize((W * 2, H * 2), Image.NEAREST).save(
        os.path.join(outdir, a.stage + "_preview.png"))
    contact(a.stage, src, img, os.path.join(outdir, a.stage + "_compare.png"))

    m = sm.metrics(png)
    ref = sm.metrics(os.path.join(V2, FULL[a.stage] + ".png"))
    print(f"{a.stage}: {ntiles} tiles, {m['colors']} cores, "
          f"{m['colors_per_tile']:.2f} cores/tile, HF {m['hf']:.2f}, "
          f"HF chao {m['hf_floor']:.2f}, bordas {m['floor_edges_pct']:.1f}%")
    print(f"   v2: {ref['tiles']} tiles, {ref['colors']} cores, "
          f"{ref['colors_per_tile']:.2f} cores/tile, HF {ref['hf']:.2f}, "
          f"HF chao {ref['hf_floor']:.2f}, bordas {ref['floor_edges_pct']:.1f}%")
    print(f"   -> {png}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
