#!/usr/bin/env python3
"""Importa os cenarios largos (768 px) do port N64->SNES (kof98_snes_port).

Le ``assets/anim/stages/<nome>_wide.npz`` daquele projeto, a largura inteira
do arcade, e grava aqui, sem perda:

  assets/stages/stages_n64/frames/KOF98-<nome>.png
        768 x (224*8), RGB: os 8 valores do contador de auto-animacao do LSPC,
        um embaixo do outro, nas cores RGB555 exatas do original
  assets/stages/stages_n64/frames/KOF98-USAWharfStage*.npc.png
        os mesmos quadros sem Mr. Big (e as duas mocas) nem Duck King na
        plateia: o jogo os esconde quando o personagem esta na luta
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


# Plateia do Wharf, pela paleta do Neo Geo.  Mr. Big e as mocas sao sprites por
# cima do cenario: basta tira-los.  Duck King faz parte da tira do Fusca; o
# teto atras dele vem do cenario MUGEN (sprite 15,0), que e a mesma arte 8 px a
# esquerda e 32 px abaixo.
TRIO, DUCK, CAR = 239, 174, 157
CLEAN_SFF = os.path.join(ROOT, "assets/stages/KOF98-USAWharfStage.sff")
CLEAN_DX, CLEAN_DY = -8, 32


def wharf_clean(d, wide):
    """Plano proximo do Wharf (8 fases de indices) sem Mr. Big e Duck King."""
    from sff import Sff
    vram = d["near_vram"].copy()
    for page in vram:
        for n in range(381):
            cell, attr = page[n * 64:n * 64 + 64:2], page[n * 64 + 1:
                                                          n * 64 + 64:2]
            off = attr >> 8 == TRIO
            cell[off] = 0
            attr[off] = 0
    near = np.stack([wide.paste(vram, d["near_pages"], k, W)
                     for k in range(8)])
    s = Sff(CLEAN_SFF).get(15, 0)
    art = np.full((H, W), 0, np.uint8)
    pix = np.frombuffer(bytes(s.pix), np.uint8).reshape(s.h, s.w)
    art[:, -CLEAN_DX:s.w - CLEAN_DX] = pix[CLEAN_DY:CLEAN_DY + H]
    # indice do MUGEN -> cor da paleta do carro, pelos pixels em comum
    duck = (near >> 4 == DUCK).any(0)
    votes = np.zeros((256, 16), int)
    both = (near[0] >> 4 == CAR) & (art > 0) & ~duck
    np.add.at(votes, (art[both], near[0][both] & 15), 1)
    used = np.unique(art[duck & (art > 0)])
    sure = votes[used].max(1) / np.maximum(votes[used].sum(1), 1)
    assert votes[used].sum(1).min() > 0 and sure.min() > .9, (used, sure)
    roof = np.where(art > 0, CAR * 16 + votes.argmax(1)[art], NONE)
    return [np.where(n >> 4 == DUCK, roof, n) for n in near]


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
        todo = {here: planes["near"][0]}
        if base == "usa_wharf":
            todo[here + ".npc"] = wharf_clean(d, wide)
        for out, near in todo.items():
            if "far" in planes:
                far = planes["far"][0]
                hole = np.where((np.stack(near) == NONE).any(0), NONE, 0)
                cols = far_columns(base, hole, far[0], d.get("far_x"))
                near = [np.where(n == NONE, f[:, cols], n)
                        for n, f in zip(near, far)]
            a = np.concatenate(near)
            rgb = lut[a]
            rgb = np.stack([v5[rgb & 31], v5[rgb >> 5 & 31],
                            v5[rgb >> 10 & 31]], -1)
            rgb[a == NONE] = 0
            assert rgb.shape == (H * 8, W, 3), (there, rgb.shape)
            Image.fromarray(rgb).save(
                os.path.join(DST, "frames", out + ".png"), optimize=True)
            if out == here:
                whole = a
        a = whole
        meta[here] = {"n64": there, "period": wide.PERIOD[base]}
        print(f"{here} <- {there}: periodo {wide.PERIOD[base]}, "
              f"{int((a[:H][24:216] == NONE).sum())} px sem arte", flush=True)
    with open(os.path.join(DST, "stages.json"), "w") as fh:
        json.dump(meta, fh, indent=2)
        fh.write("\n")


if __name__ == "__main__":
    main()
