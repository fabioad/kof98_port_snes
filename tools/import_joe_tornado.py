#!/usr/bin/env python3
"""Screw Upper: o furacão que cresce e vira tornado, tirado do SFF do Joe.

Grava em assets/projectiles/arcade as tiras joe_0b8 (DM, lilás) e joe_0c0 (MAX,
laranja), no mesmo formato de tools/import_arcade_projectiles.py: virado para a
esquerda, x e y a partir do ponto do objeto no chão.  Quadros 0-3 = furacão
pequeno, 4-7 = tornado.
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image

from sff import Sff

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/projectiles/arcade"


def main():
    sff = Sff(str(ROOT / "assets/characters/Joe-KOF98/Joe.sff"))
    clips = json.loads((OUT / "clips.json").read_text())
    for name, small, big in (("joe_0b8", 3002, 3003), ("joe_0c0", 3052, 3053)):
        cels, art, cursor = [], [], 0
        for key in [(small, n) for n in (0, 2, 4, 6)] + [(big, n) for n in (0, 2, 4, 6)]:
            s = sff.get(*key)
            a = np.frombuffer(s.pix, np.uint8).reshape(s.h, s.w)
            ys, xs = np.nonzero(a)
            crop = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            h, w = crop.shape
            cels.append({"left": cursor, "w": w, "h": h,
                         "x": -(int(xs.min()) - s.ax + w), "y": int(ys.min()) - s.ay})
            art.append(crop[:, ::-1])
            cursor += w
            pal = sff.palettes[s.palidx]
        used = sorted({int(v) for a in art for v in np.unique(a)} - {0})
        assert len(used) <= 15, used
        rank = np.zeros(256, np.uint8)
        rank[used] = range(1, len(used) + 1)
        strip = np.zeros((max(a.shape[0] for a in art), cursor), np.uint8)
        for c, a in zip(cels, art):
            strip[:c["h"], c["left"]:c["left"] + c["w"]] = rank[a]
        im = Image.fromarray(strip, "P")
        im.putpalette([v for c in [(0, 0, 0)] + [tuple(pal[i]) for i in used] for v in c])
        im.save(OUT / f"{name}.png", optimize=True, transparency=0)
        clips[name] = {"loop": True, "cels": cels,
                       "sequence": [[i, 3] for i in range(8)]}
        print(name, strip.shape, len(used), "cores")
    (OUT / "clips.json").write_text(json.dumps(clips, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
