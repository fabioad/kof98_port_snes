"""Retratos da barra de vida no formato do arcade (assets/arcade_hud).

O retrato do KOF'98 tem 47x32: moldura branca, fundo azul (P1) ou vermelho
(P2) e o canto de cima cortado na diagonal, onde comeca a barra de vida.  O
port usa as 40 colunas da direita, sem escala: a borda esquerda da tela faz o
papel da moldura que sai.

Quem nao existe no KOF'98 do arcade ganha um retrato montado do mesmo jeito,
com o rosto recortado da arte grande do proprio personagem (FACES).
"""
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "assets/arcade_hud/nomes_e_retratos/rom/retrato_p1")
W, H = 40, 32
CROP_X = 7                              # colunas do arcade fora da tela
BG_P1, BG_P2 = (0, 0, 255), (255, 0, 0)
WHITE, BLACK = (255, 255, 255), (0, 0, 0)

# indice em build_select.ROSTER -> retrato do arcade
ARCADE = dict(enumerate(
    "kyo iori shingo rugal saisyu heidern takuma clark ralf leona mature vice "
    "benimaru daimon omega_rugal terry andy joe ryo robert yuri athena kensou "
    "chin king mai chizuru kim chang choi yashiro shermie chris yamazaki mary "
    "billy lucky heavyd brian".split()))
ARCADE.update({61: "chris_orochi", 62: "shermie_orochi", 63: "yashiro_orochi"})

# indice -> (sprite do grupo 9000, x, y, largura) do recorte 40:32
FACES = {
    39: (1, 37, 0, 60), 40: (1, 44, 0, 60), 41: (1, 38, 6, 70),
    42: (1, 47, 16, 62), 43: (1, 0, 0, 150), 44: (1, 6, 6, 150),
    45: (1, 2, 4, 146), 46: (2, 22, 0, 130), 47: (1, 32, 4, 88),
    48: (1, 38, 0, 62), 49: (2, 26, 0, 124), 50: (1, 20, 10, 112),
    51: (1, 44, 2, 64), 52: (1, 10, 4, 78), 53: (1, 36, 0, 66),
    54: (1, 12, 0, 74), 55: (1, 8, 6, 158), 56: (1, 33, 0, 72),
    57: (1, 4, 12, 156), 58: (1, 40, 10, 86), 59: (2, 6, 4, 160),
    60: (1, 32, 4, 88), 64: (1, 26, 16, 124),
}


def _frame():
    """Mascara do retrato do arcade: fora / moldura / miolo, em W x H."""
    im = Image.open(os.path.join(ART, "kyo.png")).convert("RGBA")
    im = im.crop((CROP_X, 0, CROP_X + W, H))
    px = im.load()
    out = []
    for y in range(H):
        row = []
        edge = max((x for x in range(W) if px[x, y][3] >= 128), default=-1)
        for x in range(W):
            if px[x, y][3] < 128:
                row.append(None)
            elif y == H - 1 or px[x, y][:3] == BLACK and x >= edge - 1 and y > 27:
                row.append(BLACK)
            elif y in (0, H - 2) or (y > 0 and x >= edge - 1 and x > 18
                                     and px[x, y][:3] == WHITE):
                row.append(WHITE)
            else:
                row.append(BG_P1)
        out.append(row)
    return out


def portrait(index, sprite):
    """RGBA 40x32 do lutador; sprite(numero) devolve a arte 9000,numero."""
    name = ARCADE.get(index)
    if name:
        im = Image.open(os.path.join(ART, name + ".png")).convert("RGBA")
        return im.crop((CROP_X, 0, CROP_X + W, H))
    num, x, y, w = FACES[index]
    art = sprite(num).convert("RGBA")
    k = art.width / {1: 120, 2: 120}[num] if art.width > 200 else 1
    box = [round(v * k) for v in (x, y, x + w, y + w * (H - 3) / W)]
    if index == 50:                     # Yuki: a arte tem um disco rosa atras
        art.putdata([(0, 0, 0, 0) if p[0] > 90 and p[1] < 70 and p[2] > 45
                     else p for p in art.getdata()])
    face = Image.new("RGBA", (box[2] - box[0], box[3] - box[1]), (0, 0, 0, 0))
    face.paste(art, (-box[0], -box[1]))
    face = face.resize((W, H - 3), Image.LANCZOS)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dst, src = out.load(), face.load()
    for yy, row in enumerate(_frame()):
        for xx, c in enumerate(row):
            if c is None:
                continue
            if c == BG_P1 and 1 <= yy <= H - 3 and src[xx, yy - 1][3] >= 128:
                c = src[xx, yy - 1][:3]
            dst[xx, yy] = (*c, 255)
    return out


def encode(im):
    """RGBA -> (indices 1..15, paleta do P1, paleta do P2), 0 = transparente.

    Os dois lados usam os mesmos tiles: so a cor do fundo (indice 1) muda."""
    px = [im.getpixel((x, y)) for y in range(H) for x in range(W)]
    fixed = [BG_P1, WHITE, BLACK]
    rest = [p[:3] for p in px if p[3] >= 128 and p[:3] not in fixed]
    uniq = sorted(set(rest))
    if len(uniq) > 12:
        strip = Image.new("RGB", (len(rest), 1))
        strip.putdata(rest)
        q = strip.quantize(12, method=Image.MEDIANCUT, dither=Image.NONE)
        raw = q.getpalette()[:36]
        uniq = [tuple(raw[i:i + 3]) for i in range(0, len(raw), 3)]
    pal = fixed + uniq + [BLACK] * (12 - len(uniq))

    def near(c):
        return min(range(1, 15), key=lambda i: sum(
            w * (a - b) ** 2 for w, a, b in zip((3, 6, 1), c, pal[i])))
    memo = {BG_P1: 0}
    idx = bytes(0 if p[3] < 128 else
                memo.setdefault(p[:3], near(p[:3])) + 1 for p in px)
    return idx, pal, [BG_P2] + pal[1:]


if __name__ == "__main__":
    # folha de conferencia: python3 tools/arcade_portraits.py saida.png
    import sys
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    from build_fight import Sff, asset_path
    from build_select import ROSTER, sprite_rgb
    sheet = Image.new("RGBA", (11 * 126, 6 * 100), (60, 90, 60, 255))
    for i, entry in enumerate(ROSTER):
        sff = None if i in ARCADE else Sff(asset_path(
            os.path.join("assets", "characters", entry[0])))
        idx, p1, p2 = encode(portrait(i, lambda n: sprite_rgb(sff, 9000, n)[0]))
        im = Image.new("RGBA", (W, H))
        im.putdata([(0, 0, 0, 0) if not v else
                    (*(p2 if i % 2 else p1)[v - 1], 255) for v in idx])
        sheet.alpha_composite(im.resize((W * 3, H * 3), 0),
                              (i % 11 * 126, i // 11 * 100))
    sheet.save(sys.argv[1])
