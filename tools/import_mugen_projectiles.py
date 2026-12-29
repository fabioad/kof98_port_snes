#!/usr/bin/env python3
"""Projéteis do Geese, Krauser, Mr. Big, Kasumi, M. Bison, Yuki, John e Eiji.

Eles não estão no KOF'98, então a arte vem do SFF dos personagens MUGEN.  Grava em
assets/projectiles/arcade no formato de tools/import_leona_slashes.py: virado
para a esquerda, x e y a partir do eixo do sprite.
"""
import json

import numpy as np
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


# {pasta/arquivo: (cores do lutador, {tira: [([(grupo, quadro, x, y, graus)...],
# ticks)...]})}: cada desenho junta um ou mais quadros, em volta do objeto.
# Os quadros sem paleta própria usam a do lutador.
BAG = [(2, -2), (7, -2), (7, -17), (2, -17)]            # os quatro objetos
PARTS = {
    "Yuki-CvSE/yuki_kushinada": ("yuki_kushinada04.act", {
        "yuki_1010": [([(19108, n, x, y, -90 * r) for (x, y), n in
                        zip(BAG, cel)], 4)
                      for r, cel in enumerate(((0, 1, 5, 6), (0, 3, 5, 8)))],
        "yuki_1110": [([(19110, 0, 0, 0, 0)], 4)],                  # "NO!"
        "yuki_3310": [([(8010, n, 0, 0, 0)], 6) for n in (1, 3)],   # Kyo
        "yuki_3355": [([(4001, 0, 0, 0, 0), (2001, 0, 0, 0, 0)], 4)],   # e a moto
        "yuki_3010": [([(19107, 0, 0, 0, -20)], 4)],                  # a viga
        "yuki_3060": [([(8012, 1, 0, 0, 0)], 4)]}),                 # o Chang
    "John-KOF98/John": ("act/act02.act", {
        "john_1020": [([(1001, n, 0, 0, 0)], 3) for n in (0, 1)],   # Mega Smash
        "john_3005": [([(3002, n, 0, 0, 0)], 3) for n in (0, 2)],   # Mega Smasher
        "john_3105": [([(3101, n, 0, 0, 0)], 2) for n in (0, 1)]}), # Atomic Smash
    # A meia-lua fica centrada no objeto; a explosão da palma sai a 57 px
    # dele, porque o objeto vai com o corpo.
    "Eiji-KOF98/Eiji": ("act/act01.act", {
        "eiji_3002": [([(3001, n, 0, 68, 0)], 3) for n in (0, 2)],  # Zantetsuha
        "eiji_3022": [([(3021, n, 0, 62, 0)], 3) for n in (1, 3)],  # ...2a do MAX
        "eiji_1002": [([(1002, n, 57, 0, 0)], t) for n, t in
                      ((0, 3), (1, 4), (3, 6), (4, 12))],           # Kikouhou
        "eiji_1601": [([(1601, 0, 1, 3, 0)], 4)]}),                 # a kunai
}
# Tiras simétricas: só a metade de cima (ARCADE_FX, ``vfold``).
FOLD = ("john_1020", "john_3005", "john_3105", "eiji_3002", "eiji_1002")


def compose(sff, act, cels, clips, name, fold):
    """Uma tira de ``PARTS``, reduzida às 15 cores que mais contam.  ``fold``:
    só o que está acima do eixo (ARCADE_FX, ``vfold``)."""
    raw = act.read_bytes()
    own = [tuple(raw[i * 3:i * 3 + 3]) for i in range(256)][::-1]
    done = []
    for parts, _t in cels:
        im = Image.new("RGBA", (512, 512))
        for group, n, x, y, turn in parts:
            s = sff.get(group, n)
            a = np.frombuffer(s.pix, np.uint8).reshape(s.h, s.w)
            pal = own if s.palidx <= 2 else sff.palettes[s.palidx]
            rgb = np.array([c[:3] for c in pal], np.uint8)[a]
            cel = Image.fromarray(np.dstack([rgb, (a > 0) * np.uint8(255)]))
            one = Image.new("RGBA", im.size)
            one.paste(cel, (256 - s.ax, 256 - s.ay))
            im.alpha_composite(one.rotate(turn, center=(256, 256),
                                          translate=(x, y)))
        done.append(im)
    wide = Image.new("RGBA", (512 * len(done), 512))
    for i, im in enumerate(done):
        wide.paste(im, (512 * i, 0))
    rgba = np.array(wide)
    solid = rgba[..., 3] > 0
    flat = rgba[solid][:, :3]
    if len(np.unique(flat, axis=0)) > 15:
        flat = np.array(Image.fromarray(flat[None]).quantize(
            15, Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB"))[0]
    colours, which = np.unique(flat, axis=0, return_inverse=True)
    index = np.zeros(solid.shape, np.uint8)
    index[solid] = which.ravel() + 1
    out, art, cursor = [], [], 0
    for i in range(len(done)):
        a = index[:256 if fold else None, 512 * i:512 * (i + 1)]
        ys, xs = np.nonzero(a)
        a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        h, w = a.shape
        out.append({"left": cursor, "w": w, "h": h,
                    "x": -(int(xs.min()) - 256 + w), "y": int(ys.min()) - 256})
        art.append(a[:, ::-1])
        cursor += w
    sheet = np.zeros((max(a.shape[0] for a in art), cursor), np.uint8)
    for c, a in zip(out, art):
        sheet[:c["h"], c["left"]:c["left"] + c["w"]] = a
    im = Image.fromarray(sheet, "P")
    im.putpalette([v for c in [(0, 0, 0), *colours.tolist()] for v in c])
    im.save(OUT / f"{name}.png", optimize=True, transparency=0)
    clips[name] = {"loop": True, "cels": out,
                   "sequence": [[i, t] for i, (_p, t) in enumerate(cels)]}
    print(name, sheet.shape, len(colours), "cores")


if __name__ == "__main__":
    clips = json.loads((OUT / "clips.json").read_text())
    for path, table in CLIPS.items():
        sff = Sff(str(ROOT / "assets/characters" / path))
        for name, (group, seq) in table.items():
            strip(sff, name, group, seq, clips, COOK.get(name))
    for path, (act, table) in PARTS.items():
        path = ROOT / "assets/characters" / path
        sff = Sff(f"{path}.sff")
        for name, cels in table.items():
            compose(sff, path.parent / act, cels, clips, name,
                    name in FOLD)
    (OUT / "clips.json").write_text(
        json.dumps(clips, indent=1, sort_keys=True) + "\n")
    art = Image.open(OUT / "vega_3001.png")             # a chama do Final, em azul
    art.putpalette([v for c in [(0, 0, 0), *BLUE] for v in c])
    art.save(OUT / "vega_3001.png", optimize=True, transparency=0)
