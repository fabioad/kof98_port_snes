"""Desenhos grandes demais para uma pose: 96 tiles, 64 sprites, -128..127 px.

Usado pelos quadros da capa e da coluna de luz do Yamikari (Eiji).
"""
import copy


def shrink_cape(s, cape, body, k):
    """A capa (cores `cape`) aproxima-se do corpo por k; o corpo não muda.

    body = (x0, y0, x1, y1) no desenho: o que está ali fica no tamanho de
    origem, na frente da capa.  A capa perde as listras, para repetir tiles.
    """
    x0, y0, x1, y1 = body
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    at = lambda x, y: s.pix[y * s.w + x] if 0 <= x < s.w and 0 <= y < s.h else 0
    out = {}
    for y in range(int(cy - cy * k), int(cy + (s.h - cy) * k) + 1):
        for x in range(int(cx - cx * k), int(cx + (s.w - cx) * k) + 1):
            v = at(round(cx + (x - cx) / k), round(cy + (y - cy) / k))
            if v in cape:
                out[x, y] = cape[1]
    # Listras que entram no recorte do corpo vindas de fora são capa.
    inside = lambda x, y: x0 <= x < x1 and y0 <= y < y1
    todo = [(x, y) for y in range(s.h) for x in range(s.w)
            if at(x, y) in cape and not inside(x, y)]
    seen = set(todo)
    while todo:
        x, y = todo.pop()
        for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if q not in seen and inside(*q) and at(*q) == cape[0]:
                seen.add(q)
                todo.append(q)
    for y in range(y0, y1):
        for x in range(x0, x1):
            if at(x, y) and (x, y) not in seen:
                out[x, y] = at(x, y)
    return _pack(s, out)


def keep_bottom(s, rows, up):
    """Só as `rows` linhas de baixo, com o eixo subido `up` px."""
    out = {(x, y): s.pix[y * s.w + x] for y in range(max(0, s.h - rows), s.h)
           for x in range(s.w) if s.pix[y * s.w + x]}
    n = _pack(s, out)
    n.ay -= up
    return n


def _pack(s, out):
    left, top = min(x for x, _ in out), min(y for _, y in out)
    n = copy.copy(s)
    n.w = max(x for x, _ in out) - left + 1
    n.h = max(y for _, y in out) - top + 1
    n.ax, n.ay = s.ax - left, s.ay - top
    pix = bytearray(n.w * n.h)
    for (x, y), v in out.items():
        pix[(y - top) * n.w + x - left] = v
    n.pix = bytes(pix)
    return n


CAPE = (8, 9)                   # os dois roxos da capa
# (personagem) -> {(grupo, número): função}
FIT = {"eiji": {
    (3201, 3): lambda s: shrink_cape(s, CAPE, (14, 55, 82, 108), .65),
    (3201, 4): lambda s: shrink_cape(s, CAPE, (8, 42, 58, 146), .57),
    (3201, 5): lambda s: shrink_cape(s, CAPE, (44, 60, 96, 176), .5),
    (3201, 6): lambda s: shrink_cape(s, CAPE, (58, 66, 116, 183), .48),
    (3201, 7): lambda s: shrink_cape(s, CAPE, (58, 72, 122, 175), .5),
    (3201, 8): lambda s: shrink_cape(s, CAPE, (56, 76, 120, 175), .55),
    (3213, 1): lambda s: keep_bottom(s, 200, 100),
}}
