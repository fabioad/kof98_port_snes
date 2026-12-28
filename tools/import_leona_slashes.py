#!/usr/bin/env python3
"""Lâminas e faíscas da Leona, tiradas do SFF dela (iguais às da ROM).

Grava em assets/projectiles/arcade as tiras leona_*, no formato de
tools/import_joe_tornado.py: virado para a esquerda, x e y a partir do ponto do
objeto no chão.  Só os quadros que cabem no espaço da ROM.
"""
import json

import numpy as np
from PIL import Image

from import_joe_tornado import OUT, ROOT
from sff import Sff

# tira: (grupo, [(quadro, ticks)...])
CLIPS = {
    "leona_0ff": (1010, [(4, 5), (6, 5), (8, 6)]),          # Moon Slasher
    "leona_089": (1110, [(1, 4), (3, 6), (5, 6)]),          # Ground Saber
    "leona_0fe": (1120, [(6, 7), (8, 8)]),                  # segunda lâmina
    "leona_097": (1210, [(1, 8), (4, 6)]),                  # X-Calibur
    "leona_0dc": (1450, [(0, 2), (2, 2), (4, 2)]),          # I-Slasher
    "leona_0fa": (3050, [(4, 7), (10, 12), (14, 12), (16, 14)]),        # V-Slasher
    "leona_0f7": (3110, [(1, 3), (3, 3)]),                  # Rebel Spark
}


def strip(sff, name, group, seq, clips, cook=None):
    """Uma tira.  ``cook`` recorta ou refaz cada desenho antes: recebe
    (pixels, x e y do canto a partir do objeto) e devolve o mesmo."""
    cels, art, cursor = [], [], 0
    for n, _t in seq:
        s = sff.get(group, n)
        a = np.frombuffer(s.pix, np.uint8).reshape(s.h, s.w)
        ys, xs = np.nonzero(a)
        crop = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        x, y = int(xs.min()) - s.ax, int(ys.min()) - s.ay
        if cook:
            crop, x, y = cook(crop, x, y)
        h, w = crop.shape
        cels.append({"left": cursor, "w": w, "h": h, "x": -(x + w), "y": y})
        art.append(crop[:, ::-1])
        cursor += w
        pal = sff.palettes[s.palidx]
    used = sorted({int(v) for a in art for v in np.unique(a)} - {0})
    assert len(used) <= 15, used
    rank = np.zeros(256, np.uint8)
    rank[used] = range(1, len(used) + 1)
    out = np.zeros((max(a.shape[0] for a in art), cursor), np.uint8)
    for c, a in zip(cels, art):
        out[:c["h"], c["left"]:c["left"] + c["w"]] = rank[a]
    im = Image.fromarray(out, "P")
    im.putpalette([v for c in [(0, 0, 0)] + [tuple(pal[i]) for i in used] for v in c])
    im.save(OUT / f"{name}.png", optimize=True, transparency=0)
    clips[name] = {"loop": True, "cels": cels,
                   "sequence": [[i, t] for i, (_n, t) in enumerate(seq)]}
    print(name, out.shape, len(used), "cores")


def run(path, table, cook={}):
    sff = Sff(str(ROOT / path))
    clips = json.loads((OUT / "clips.json").read_text())
    for name, (group, seq) in table.items():
        strip(sff, name, group, seq, clips, cook.get(name))
    (OUT / "clips.json").write_text(json.dumps(clips, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    run("assets/characters/Leona-KOF98/98Leona.sff", CLIPS)
