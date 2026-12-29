"""Fontes do HUD do KOF'98 (S-ROM) -> assets/arcade_hud/fontes/*.png.

Cada PNG e indexado: o valor do pixel e a cor (0-15) da paleta da fix, e a
celula n (16 por linha) e o caractere ASCII 0x20 + n.

  contorno_8x8   tiles $F20-$F7F   letra (1) com contorno (2), maiusc./minusc.
  cromada_8x8    tiles $320-$37F   $341 reta, $361 italica (nomes)
  cromada_8x16   topo $920 / base $A20, idem
  marcas_8x8     tiles $380-$3BF   WIN e quadrados de vitoria
  creditos_8x8   tiles $3E0-$3FF   linha de baixo: CREDITS, CREDIT, LEVEL- e
                 os digitos ($3F0-$3F9); letra (1) com contorno (2)

Uso: python3 tools/kof98_re/extrai_fontes.py [kof98.zip]
"""
import os
import sys
import zipfile

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/arcade_hud/fontes")


def srom(path):
    raw = np.frombuffer(zipfile.ZipFile(path).read("242-s1.s1"), np.uint8)
    raw = raw.reshape(-1, 4, 8)
    tiles = np.zeros((len(raw), 8, 8), np.uint8)
    for col, k in enumerate((2, 3, 0, 1)):
        tiles[:, :, 2 * col] = raw[:, k] & 15
        tiles[:, :, 2 * col + 1] = raw[:, k] >> 4
    return tiles


def sheet(cells):
    h = cells[0].shape[0]
    im = np.zeros((h * ((len(cells) + 15) // 16), 128), np.uint8)
    for i, c in enumerate(cells):
        im[i // 16 * h:(i // 16 + 1) * h, i % 16 * 8:i % 16 * 8 + 8] = c
    return im


def save(name, im):
    out = Image.fromarray(im, "P")
    out.putpalette([v for i in range(16) for v in (i * 17,) * 3])
    out.save(os.path.join(OUT, name + ".png"))


def main():
    t = srom(sys.argv[1] if len(sys.argv) > 1
             else os.path.join(ROOT, "kof98.zip"))
    os.makedirs(OUT, exist_ok=True)
    save("contorno_8x8", sheet(t[0xF20:0xFC0]))
    save("cromada_8x8", sheet(t[0x320:0x380]))
    save("cromada_8x16", sheet([np.vstack((t[0x900 + c], t[0xA00 + c]))
                                for c in range(0x20, 0x80)]))
    save("marcas_8x8", sheet(t[0x380:0x3C0]))
    save("creditos_8x8", sheet(t[0x3E0:0x400]))


if __name__ == "__main__":
    main()
