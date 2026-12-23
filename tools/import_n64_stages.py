#!/usr/bin/env python3
"""Importa os cenarios largos (768 px) do port N64->SNES (kof98_snes_port).

Le ``assets/anim/stages/<nome>_wide.npz`` daquele projeto, a largura inteira
do arcade, e grava aqui, sem perda:

  assets/stages/stages_n64/frames/KOF98-<nome>.png
        768 x (224*8), RGB: os 8 valores do contador de auto-animacao do LSPC,
        um embaixo do outro, nas cores RGB555 exatas do original
  assets/stages/stages_n64/stages.json        nome aqui -> nome la, periodo

La o cenario usa BG1 (perto), BG2 (fundo com paralaxe) e BG3 (frente).  Aqui o
BG2 e dos retratos e o BG3 do HUD, entao o fundo e colado atras do plano
proximo: cada vao mostra o pedaco do fundo que o arcade mostra quando o vao
esta no meio da tela (FAR).  O plano da frente nao e importado.

Depois de importar, rode ``tools/stage_n64_quant.py`` para gerar os pacotes
SNES.  Nenhum dos dois faz parte do make: o build so le o resultado, que fica
versionado.

Uso: python3 tools/import_n64_stages.py /caminho/para/kof98_snes_port
"""
import json
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DST = os.path.join(ROOT, "assets/stages/stages_n64")
W, H, NONE = 768, 224, 4095

# nome do cenario neste projeto -> nome no port N64.  Os nomes daqui definem a
# ordem (stageidx), a musica e as regras de campanha; nao podem mudar.
NAMES = {
    "KOF98-JpnStreetStage": "jpn_street",
    "KOF98-ChinaStage": "china",
    "KOF98-JpnTempleStage": "jpn_temple",
    "KOF98-KoreaStage": "korea",
    "KOF98-Mid.EastStage": "mid_east",
    "KOF98-RugalStage": "rugal",
    "KOF98-SpainStage": "spain",
    "KOF98-USAWharfStage-B": "usa_wharf_b",
    "KOF98-USAWharfStage": "usa_wharf",
    "KOF98-USAYardStage": "usa_yard",
}


# x do fundo = x do cenario + deslocamento.  "vaos": um deslocamento por vao do
# plano proximo.  Fora da arte o fundo e espelhado na borda.
FAR = {"china": 0, "korea": 0, "usa_wharf": -224, "jpn_temple": -112,
       "mid_east": "vaos", "spain": "vaos", "rugal": "vaos", "usa_yard": -74}


def far_columns(name, near, far, far_x):
    """Coluna do fundo mostrada em cada uma das 768 colunas do cenario."""
    how, x = FAR[name], np.arange(W)
    art = np.nonzero((far != NONE).any(0))[0]
    lo, hi = int(art[0]), int(art[-1])
    if how == "vaos":
        off = np.zeros(W, int)
        op = (near == NONE).any(0)
        edge = np.flatnonzero(np.diff(np.r_[False, op, False]))
        for a, b in zip(edge[::2], edge[1::2]):
            cam = int(np.clip((a + b) // 2 - 128, 0, 512))
            off[a:b] = int(far_x[cam]) - cam
    else:
        off = how
    x = (x + off - lo) % (2 * (hi - lo + 1))
    return lo + np.where(x > hi - lo, 2 * (hi - lo) + 1 - x, x)


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    src = os.path.abspath(sys.argv[1])
    sys.dont_write_bytecode = True          # nao suja o projeto de origem
    sys.path.insert(0, os.path.join(src, "tools"))
    import build_assets as ba
    import build_stage_wide as wide

    v5 = np.round(np.arange(32) * 255 / 31).astype(np.uint8)
    os.makedirs(os.path.join(DST, "frames"), exist_ok=True)
    meta = {}
    for here, there in NAMES.items():
        base = there.removesuffix("_b")
        d = dict(np.load(os.path.join(
            src, "assets/anim/stages", base + "_wide.npz")))
        lut = np.array([ba.neo_bgr555(int(w)) for w in d["palette"]], np.int64)
        if base != there:                   # mesma arte, outra iluminacao
            for p, colors in ba.wide_variant(base).items():
                lut[p * 16:p * 16 + 16] = colors
        planes = wide.layers(base, d)
        near = planes["near"][0]
        if "far" in planes:
            far = planes["far"][0]
            hole = np.where((np.stack(near) == NONE).any(0), NONE, 0)
            cols = far_columns(base, hole, far[0], d.get("far_x"))
            near = [np.where(n == NONE, f[:, cols], n)
                    for n, f in zip(near, far)]
        a = np.concatenate(near)
        rgb = lut[a]
        rgb = np.stack([v5[rgb & 31], v5[rgb >> 5 & 31], v5[rgb >> 10 & 31]],
                       -1)
        rgb[a == NONE] = 0
        assert rgb.shape == (H * 8, W, 3), (there, rgb.shape)
        Image.fromarray(rgb).save(
            os.path.join(DST, "frames", here + ".png"), optimize=True)
        meta[here] = {"n64": there, "period": wide.PERIOD[base]}
        print(f"{here} <- {there}: periodo {wide.PERIOD[base]}, "
              f"{int((a[:H][24:216] == NONE).sum())} px sem arte", flush=True)
    with open(os.path.join(DST, "stages.json"), "w") as fh:
        json.dump(meta, fh, indent=2)
        fh.write("\n")


if __name__ == "__main__":
    main()
