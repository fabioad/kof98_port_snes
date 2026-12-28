#!/usr/bin/env python3
"""Projéteis do Geese, Krauser, Mr. Big e Kasumi, tirados do SFF de cada um.

Eles não estão no KOF'98, então a arte vem dos personagens MUGEN.  Grava em
assets/projectiles/arcade no formato de tools/import_leona_slashes.py: virado
para a esquerda, x e y a partir do eixo do sprite.
"""
import json

from import_joe_tornado import OUT, ROOT
from import_leona_slashes import strip
from sff import Sff

# SFF: {tira: (grupo, [(quadro, ticks)...])}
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
}

if __name__ == "__main__":
    clips = json.loads((OUT / "clips.json").read_text())
    for path, table in CLIPS.items():
        sff = Sff(str(ROOT / "assets/characters" / path))
        for name, (group, seq) in table.items():
            strip(sff, name, group, seq, clips)
    (OUT / "clips.json").write_text(
        json.dumps(clips, indent=1, sort_keys=True) + "\n")
