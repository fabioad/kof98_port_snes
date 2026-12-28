"""Redesenha quadros do Neo Geo a partir da VRAM, da paleta e das ROMs.

Segue o chip de vídeo (LSPC): 381 sprites de até 32 tiles de 16x16 em coluna,
colados em grupos (bit "sticky"), zoom horizontal por tabela e vertical pela
000-lo.lo, autoanimação, e a camada fix de 8x8 da S-ROM por cima.
Usado por ending_extract.py.
"""
import zipfile

import numpy as np

ZOOMX = ("0000000010000000 0000100010000000 0000100010001000 0010100010001000 "
         "0010100010001010 0010101010001010 0010101010101010 1010101010101010 "
         "1010101011101010 1011101011101010 1011101011101011 1011101111101011 "
         "1011101111101111 1111101111101111 1111101111111111 1111111111111111").split()
ZOOMX = [np.array([int(c) for c in r], bool) for r in ZOOMX]


def _weights(pull):
    """Rede de resistores das cores: peso de cada bit (0 = menos significativo)."""
    g = [1 / r for r in (3900, 2200, 1000, 470, 220)]
    t = sum(g) + (1 / pull if pull else 0)
    w = [x / t for x in g]
    return [x * 255 / sum(w) for x in w]


_LUT = [[int(sum(w for b, w in enumerate(_weights(p)) if v >> b & 1) + .5) for v in range(32)]
        for p in (0, 8200)]


def rgb(words):
    """Palavras de paleta do Neo Geo -> uint8 (..., 3), como no MAME."""
    w = np.asarray(words).astype(np.int32)
    lut = np.array(_LUT, np.uint8)
    d = w >> 15 & 1
    r = (w >> 7 & 0x1E) | (w >> 14 & 1)
    g = (w >> 3 & 0x1E) | (w >> 13 & 1)
    b = (w << 1 & 0x1E) | (w >> 12 & 1)
    return np.stack([lut[d, r], lut[d, g], lut[d, b]], -1)


class Roms:
    def __init__(self, path):
        z = zipfile.ZipFile(path)
        self.c = [np.frombuffer(z.read(f"242-c{i}.c{i}"), np.uint8) for i in range(1, 9)]
        self.lo = np.frombuffer(z.read("000-lo.lo"), np.uint8)[:0x10000].reshape(256, 256)
        s = np.frombuffer(z.read("242-s1.s1"), np.uint8).reshape(-1, 32)
        self.s1 = s.reshape(-1)
        f = np.zeros((len(s), 8, 8), np.uint8)
        for c, o in enumerate((16, 24, 0, 8)):
            f[:, :, 2 * c] = s[:, o:o + 8] & 15
            f[:, :, 2 * c + 1] = s[:, o:o + 8] >> 4
        self.fix, self.cache = f, {}

    def raw(self, n):
        """Os 128 bytes do tile, na ordem dos chips (64 do ímpar, 64 do par)."""
        per = len(self.c[0]) // 64
        pair, k = divmod(n % (4 * per), per)
        return b"".join(self.c[2 * pair + i][k * 64:k * 64 + 64].tobytes() for i in (0, 1))

    def tile(self, n):
        t = self.cache.get(n)
        if t is None:
            q = np.frombuffer(self.raw(n), np.uint8).reshape(2, 32, 2)
            p = np.stack([q[0, :, 0], q[0, :, 1], q[1, :, 0], q[1, :, 1]])
            bits = np.unpackbits(p[:, :, None], axis=2, bitorder="little")
            h = sum(bits[i].astype(np.uint8) << i for i in range(4))
            t = self.cache[n] = np.concatenate([h[16:], h[:16]], axis=1)
        return t


def strips(v, auto=0, noauto=False):
    """Tiras visíveis: dict(n, chain, x, y, rows, zx, zy, tiles=[(código, paleta, flip)])."""
    out, x, y, rows, zx, zy, chain = [], 0, 0, 0, 0, 0, 0
    for n in range(381):
        yc, zc = int(v[0x8200 + n]), int(v[0x8000 + n])
        if yc & 0x40:
            x = (x + zx + 1) & 0x1FF
            zx = zc >> 8 & 15
        else:
            y, x, chain = 0x200 - (yc >> 7), int(v[0x8400 + n]) >> 7, n
            zx, zy, rows = zc >> 8 & 15, zc & 255, yc & 0x3F
        if not rows or 0x140 <= x <= 0x1F0:
            continue
        t = []
        for k in range(32):
            c, a = int(v[n * 64 + 2 * k]), int(v[n * 64 + 2 * k + 1])
            c |= a << 12 & 0xF0000
            if not noauto:
                if a & 8:
                    c = c & ~7 | auto & 7
                elif a & 4:
                    c = c & ~3 | auto & 3
            t.append((c, a >> 8, a & 3))
        out.append(dict(n=n, chain=chain, x=x, y=y, rows=rows, zx=zx, zy=zy, tiles=t))
    return out


def lines(st, lo):
    """Para cada linha da tela (0-223): linha 0-511 da tira desenhada nela, ou -1."""
    s = (np.arange(16, 240) - st["y"]) & 0x1FF
    on = s < st["rows"] * 16 if st["rows"] < 0x20 else np.ones(224, bool)
    zy, z, inv = st["zy"], s & 0xFF, s >= 0x100
    z = np.where(inv, z ^ 0xFF, z)
    if st["rows"] > 0x20:
        z = z % ((zy + 1) << 1)
        far = z > zy
        z = np.where(far, ((zy + 1) << 1) - 1 - z, z)
        inv = inv ^ far
    e = lo[zy][z].astype(int)
    e = np.where(inv, e ^ 0x1FF, e)
    return np.where(on, e, -1)


def draw(v, roms, auto=0, noauto=False, fix=True, only=None):
    """Imagem 224x320 de índices de paleta (0-4095); 0xFFF é o fundo."""
    im = np.full((224, 320), 0xFFF, np.uint16)
    for st in strips(v, auto, noauto):
        if only is not None and not only(st):
            continue
        ln, cols = lines(st, roms.lo), np.nonzero(ZOOMX[st["zx"]])[0]
        xs = (st["x"] + np.arange(len(cols))) & 0x1FF
        ok = xs < 320
        cols, xs = cols[ok], xs[ok]
        for k in np.unique(ln[ln >= 0] >> 4):
            c, pal, fl = st["tiles"][k]
            ys = np.nonzero((ln >= 0) & (ln >> 4 == k))[0]
            t = roms.tile(c)
            if fl & 1:
                t = t[:, ::-1]
            if fl & 2:
                t = t[::-1]
            p = t[np.ix_(ln[ys] & 15, cols)]
            a = im[np.ix_(ys, xs)]
            im[np.ix_(ys, xs)] = np.where(p > 0, pal * 16 + p.astype(np.uint16), a)
    if fix:
        w = v[0x7000:0x7000 + 40 * 32].reshape(40, 32)[:, 2:30].T.astype(int)
        p = roms.fix[w & 0xFFF].transpose(0, 2, 1, 3).reshape(224, 320)
        q = np.repeat(np.repeat(w >> 12, 8, 0), 8, 1)
        im = np.where(p > 0, q * 16 + p, im).astype(np.uint16)
    return im
