"""Desenha os sprites dos lutadores do KOF'98 direto da ROM.

  sprites.py <prog.bin> <pasta com 242-c1..c8> <char id> <sprite> [saida.png]

Formato lido das rotinas 0x5BA6 (elemento -> lista de peças) e 0x60E0-0x67AE
(peça -> tiles):

  banco 1, 0x200002[char]  lista de peças, 6 bytes por sprite:
        [dx.w][dy.w][índice|flags.w]   0x8000 espelha, 0x4000 inverte,
                                       0x2000 há outra peça a seguir
  banco 1, 0x240000[char]  ponteiros das peças:
        [paleta][tipo][largura][altura] em tiles, e os tiles por coluna
  tipos: 0/1/4 máscara de colunas + tiles seguidos; 2 tile e banco por tile;
         3 tiles de 16 bits; 5-10 máscara + lista de tiles.
"""
import sys

import numpy as np

from dis68k import Prog

BANK = 1


class CRom:
    """242-c1..c8: pares ímpar/par; tile de 16x16 com 64 bytes em cada chip."""

    def __init__(self, folder):
        self.c = [np.fromfile(f"{folder}/242-c{i}.c{i}", np.uint8) for i in range(1, 9)]
        self.cache = {}

    def tile(self, n):
        t = self.cache.get(n)
        if t is None:
            per = len(self.c[0]) // 64
            pair, k = divmod(n % (4 * per), per)
            a = self.c[2 * pair][k * 64:k * 64 + 64].reshape(32, 2)
            b = self.c[2 * pair + 1][k * 64:k * 64 + 64].reshape(32, 2)
            planes = np.stack([a[:, 0], a[:, 1], b[:, 0], b[:, 1]])
            bits = np.unpackbits(planes[:, :, None], axis=2, bitorder="little")
            half = sum(bits[i].astype(np.uint8) << i for i in range(4))
            t = np.concatenate([half[16:], half[:16]], axis=1)
            self.cache[n] = t
        return t


class Sprites:
    def __init__(self, prog, crom):
        self.p, self.c = Prog(prog), CRom(crom)

    def pieces(self, char, spr):
        p = self.p
        a = p.l(0x200002 + 4 * char, BANK) + 6 * spr
        tab = p.l(0x240000 + 4 * char, BANK)
        out = []
        for _ in range(12):
            dx, dy, w = p.sw(a, BANK), p.sw(a + 2, BANK), p.w(a + 4, BANK)
            out.append((dx, dy, w, p.l(tab + 4 * (w & 0x3FF), BANK)))
            if not w & 0x2000:
                break
            a += 6
        return out

    def tiles(self, a):
        """(paleta, largura, altura, matriz [coluna][linha] de tiles ou None)"""
        p = self.p
        b, w = (lambda x: p.b(x, BANK)), (lambda x: p.w(x, BANK))
        pal, typ, W, H = (b(a + i) for i in range(4))
        a += 4
        if not W or not H:
            return pal, 0, 0, []
        wide = typ in (0, 4, 5, 7, 9)               # máscara de 16 bits

        def masks(a):
            if wide:
                return [[w(a + 2 * c) >> (15 - r) & 1 for r in range(H)]
                        for c in range(W)], a + 2 * W
            return [[b(a + c) >> (7 - r) & 1 for r in range(H)]
                    for c in range(W)], a + W

        def packed(a, flat):                        # W B B W: 2 tiles em 6 bytes
            out = []
            for i in range(sum(flat)):
                if i & 1:
                    out.append(
                               (b(a) & 0xF0) << 12 | w(a + 1))
                    a += 3
                else:
                    out.append((b(a + 2) & 0xF0) << 12 | w(a))
                    a += 3
            return out
        if typ in (0, 1, 4):
            n = (w(a) & 0xF) << 16 | w(a + 2)
            m, _ = masks(a + 4)
            seq = iter(range(n, n + W * H))
        elif typ == 2:
            m = [[1] * H for _ in range(W)]
            seq = iter(packed(a, [1] * (W * H)))
        elif typ == 3:
            hi = (w(a) & 0xF0) << 12
            m = [[1] * H for _ in range(W)]
            seq = iter([hi | w(a + 2 + 2 * i) for i in range(W * H)])
        elif typ in (5, 6):
            m, e = masks(a)
            e += e & 1
            seq = iter(packed(e, [x for c in m for x in c]))
        elif typ in (7, 8):
            hi = (w(a) & 0xF0) << 12
            m, e = masks(a + 2)
            e += e & 1
            seq = iter([hi | w(e + 2 * i) for i in range(W * H)])
        elif typ in (9, 10):
            v = w(a)
            m, e = masks(a + 2)
            seq = iter([(v & 0xF0) << 12 | (v & 0xFF00) | b(e + i) for i in range(W * H)])
        else:
            raise ValueError(typ)
        return pal, W, H, [[next(seq) if x else None for x in c] for c in m]

    def render(self, char, spr):
        """(imagem de índices, x, y): canto da imagem relativo ao pé, virado
        para a esquerda, como o jogo guarda. None se vazio."""
        parts = []
        for dx, dy, fl, a in self.pieces(char, spr):
            pal, W, H, m = self.tiles(a)
            if not W:
                continue
            im = np.zeros((H * 16, W * 16), np.uint8)
            for c, col in enumerate(m):
                for r, n in enumerate(col):
                    if n is not None:
                        im[r * 16:r * 16 + 16, c * 16:c * 16 + 16] = self.c.tile(n)
            if fl & 0x8000:
                im, dx = im[:, ::-1], -dx - W * 16
            if fl & 0x4000:
                im, dy = im[::-1], -dy - H * 16
            im = np.where(im > 0, im | pal << 4 & 0xF0, 0).astype(np.uint8)
            parts.append((im, dx, dy))
        if not parts:
            return None
        x0 = min(x for _, x, _ in parts)
        y0 = min(y for _, _, y in parts)
        x1 = max(x + i.shape[1] for i, x, _ in parts)
        y1 = max(y + i.shape[0] for i, _, y in parts)
        out = np.zeros((y1 - y0, x1 - x0), np.uint8)
        for im, x, y in reversed(parts):
            v = out[y - y0:y - y0 + im.shape[0], x - x0:x - x0 + im.shape[1]]
            v[im > 0] = im[im > 0]
        ys, xs = np.nonzero(out)
        if not len(ys):
            return None
        out = out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        return out, x0 + int(xs.min()), y0 + int(ys.min())


if __name__ == "__main__":
    from PIL import Image
    s = Sprites(sys.argv[1], sys.argv[2])
    c = int(sys.argv[3], 0)
    ims = [s.render(c, int(n, 0)) for n in sys.argv[4].split(",")]
    ims = [i for i in ims if i]
    W, H = sum(i[0].shape[1] + 4 for i in ims), max(i[0].shape[0] for i in ims)
    sheet = np.zeros((H, W), np.uint8)
    x = 0
    for im, ox, oy in ims:
        print(im.shape, ox, oy)
        sheet[H - im.shape[0]:, x:x + im.shape[1]] = (im & 15) * 17
        x += im.shape[1] + 4
    Image.fromarray(sheet).save(sys.argv[5] if len(sys.argv) > 5 else "/tmp/opencode/spr/out.png")
