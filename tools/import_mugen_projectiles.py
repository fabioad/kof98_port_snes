#!/usr/bin/env python3
"""Projéteis do Geese, Krauser, Mr. Big, Kasumi e M. Bison, tirados do SFF.

Eles não estão no KOF'98, então a arte vem dos personagens MUGEN.  Grava em
assets/projectiles/arcade no formato de tools/import_leona_slashes.py: virado
para a esquerda, x e y a partir do eixo do sprite.
"""
import json

from PIL import Image

from import_joe_tornado import OUT, ROOT
from import_leona_slashes import strip
from sff import Sff

# SFF: {tira: (grupo, [(quadro, ticks)...])}
def upper(axis):
    """Só o que está acima do eixo: ARCADE_FX (``vfold``) espelha o resto."""
    def cook(a, x, y):
        a = a[:axis - y]
        ys, xs = a.any(1).nonzero()[0], a.any(0).nonzero()[0]
        return (a[ys[0]:, xs[0]:xs[-1] + 1], x + int(xs[0]), y + int(ys[0]))
    return cook


# As duas chamas têm a mesma rampa de 15 cores; só a cor muda.
BLUE = [(232, 240, 248), (216, 216, 248), (192, 200, 248), (176, 184, 248),
        (160, 168, 248), (144, 152, 248), (128, 136, 248), (112, 120, 248),
        (96, 96, 248), (64, 64, 240), (48, 48, 224), (32, 32, 192),
        (16, 16, 160), (0, 0, 112), (0, 0, 64)]
COOK = {"vega_1001": upper(-55), "vega_3001": upper(-92), "vega_3052": upper(-92)}
CLIPS = {
    "Krauser-KOF98/Krauser.sff": {
        "krauser_1010": (1010, [(0, 4), (1, 4), (2, 4)]),       # Blitz Ball
        "krauser_3055": (3055, [(0, 4), (1, 3), (3, 3)]),       # Kaiser Wave
        "krauser_3057": (3057, [(0, 4), (1, 3), (3, 3)])},      # ...no MAX
    "Geese-KOF98/Geese.sff": {
        "geese_1052": (1052, [(0, 6), (2, 3)]),                 # Reppuken
        "geese_1063": (1063, [(0, 4), (2, 4)]),                 # Double
        "geese_1101": (1101, [(0, 4)]),                         # Shippuu Ken
        "geese_3005": (3005, [(0, 2), (1, 2), (2, 2), (3, 2), (4, 2),
                              (5, 2)])},                        # Raging Storm
    "MrBig-KOF98/Big.sff": {
        "mrbig_1002": (1002, [(n, 2) for n in range(9)]),       # Ground Blaster
        "mrbig_3001": (3001, [(0, 4)]),                         # Blaster Wave
        "mrbig_3002": (3002, [(0, 4)])},                        # ...no MAX
    "Kasumi-KOF98/Kasumi.sff": {
        "kasumi_1010": (1010, [(n, 2) for n in range(9)]),      # Kasane Ate
        "kasumi_1510": (1510, [(n, 2) for n in range(8)]),
        "kasumi_3010": (3010, [(n, 2) for n in range(12)]),     # Chou Kasane
        "kasumi_3060": (3060, [(n, 2) for n in range(12)])},    # ...no MAX
    "Vega-KOF98/Vega.sff": {
        "vega_1001": (1001, [(n, 2) for n in range(8)]),        # Psycho Crusher
        "vega_3001": (3052, [(n, 2) for n in range(4)]),        # Mega
        "vega_3052": (3052, [(n, 2) for n in range(4)])},       # Final
}

if __name__ == "__main__":
    clips = json.loads((OUT / "clips.json").read_text())
    for path, table in CLIPS.items():
        sff = Sff(str(ROOT / "assets/characters" / path))
        for name, (group, seq) in table.items():
            strip(sff, name, group, seq, clips, COOK.get(name))
    (OUT / "clips.json").write_text(
        json.dumps(clips, indent=1, sort_keys=True) + "\n")
    art = Image.open(OUT / "vega_3001.png")             # a chama do Final, em azul
    art.putpalette([v for c in [(0, 0, 0), *BLUE] for v in c])
    art.save(OUT / "vega_3001.png", optimize=True, transparency=0)
