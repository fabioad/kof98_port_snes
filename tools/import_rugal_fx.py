#!/usr/bin/env python3
"""Efeitos do Rugal que faltavam: a barreira, a esfera do Gravity Smash e o
raio do Eye Beam, tirados do SFF dele no formato de import_leona_slashes.py."""
import numpy as np

from import_leona_slashes import run

BEAM = 224                                  # o raio inteiro

CLIPS = {
    "rugal_09c": (1301, [(8, 2), (4, 2)]),              # Dark Barrier
    "rugal_1f0": (1501, [(3, 3), (2, 3)]),              # a esfera se formando
    "rugal_1f2": (1503, [(4, 3), (2, 3)]),              # a esfera solta
    "rugal_1704": (1701, [(3, 4)]),                     # Eye Beam
}


def beam(pix, x, y):
    """A ponta e o corpo repetido de 16 em 16: poucas células na página."""
    body = pix[:, 96:112]
    head = pix[:, :48]
    n = (BEAM - head.shape[1]) // 16
    return np.hstack([head] + [np.repeat(body[:, 8:9], 16, 1)] * n), -BEAM // 2, y + 14


def up(h):
    """Desenhos com eixo no meio: o clipe conta a altura a partir do chão, e
    o objeto sem altura própria anda a 46 px."""
    return lambda pix, x, y: (pix, x, y - h)


if __name__ == "__main__":
    run("assets/characters/Rugal-KOF98/Rugal.sff", CLIPS, {"rugal_1704": beam, "rugal_09c": up(56),
         "rugal_1f0": up(46), "rugal_1f2": up(66)})
