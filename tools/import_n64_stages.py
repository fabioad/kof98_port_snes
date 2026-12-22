#!/usr/bin/env python3
"""Importa os cenarios do port N64->SNES (kof98_snes_port) para este projeto.

Le os descritores ``assets/anim/stages/*.json`` e os tiles/paletas extraidos
da ROM de N64 naquele projeto e grava aqui, sem perda:

  assets/stages/stages_n64/frames/KOF98-<nome>.png
        320 x (224*8), RGB: os 8 valores do contador de auto-animacao do LSPC,
        um embaixo do outro, nas cores RGB555 exatas do original
  assets/stages/stages_n64/json/<nome>.json   descritor original (proveniencia)
  assets/stages/stages_n64/stages.json        nome aqui -> nome la, periodo

Usamos os quadros renderizados, e nao os binarios ``game/data/stage_*`` de la:
aqueles ja passaram por uma reducao para 8 paletas/1024 tiles, e requantizar
em cima deles somaria duas perdas.  Depois de importar, rode
``tools/stage_n64_quant.py`` para gerar os pacotes SNES.  Nenhum dos dois faz
parte do make: o build so le o resultado, que fica versionado.

Uso: python3 tools/import_n64_stages.py /caminho/para/kof98_snes_port
"""
import json
import os
import shutil
import sys

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DST = os.path.join(ROOT, "assets/stages/stages_n64")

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


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    src = os.path.abspath(sys.argv[1])
    sys.dont_write_bytecode = True          # nao suja o projeto de origem
    sys.path.insert(0, os.path.join(src, "tools"))
    import build_assets as ba

    v5 = np.round(np.arange(32) * 255 / 31).astype(np.uint8)
    os.makedirs(os.path.join(DST, "frames"), exist_ok=True)
    os.makedirs(os.path.join(DST, "json"), exist_ok=True)
    meta = {}
    for here, there in NAMES.items():
        jdir = os.path.join(src, "assets/anim/stages")
        st = json.load(open(os.path.join(jdir, there + ".json")))
        shutil.copyfile(os.path.join(jdir, there + ".json"),
                        os.path.join(DST, "json", there + ".json"))
        if "variant_of" in st:              # mesma heranca do build_stage de la
            base = json.load(open(os.path.join(
                jdir, st["variant_of"] + ".json")))
            base["palettes"].update(st["palette_overrides"])
            base["display"] = st["display"]
            st = base
        frames, backdrop = ba.render_stage_frames(st)
        a = np.concatenate(frames)
        a = np.where(a < 0, backdrop, a)
        rgb = np.stack([v5[a & 31], v5[(a >> 5) & 31], v5[(a >> 10) & 31]], -1)
        assert rgb.shape == (224 * 8, 320, 3), (there, rgb.shape)
        Image.fromarray(rgb).save(
            os.path.join(DST, "frames", here + ".png"), optimize=True)
        meta[here] = {"n64": there, "display": st["display"],
                      "period": st["anim_period"]}
        print(f"{here} <- {there}: periodo {st['anim_period']}")
    with open(os.path.join(DST, "stages.json"), "w") as fh:
        json.dump(meta, fh, indent=2)
        fh.write("\n")


if __name__ == "__main__":
    main()
