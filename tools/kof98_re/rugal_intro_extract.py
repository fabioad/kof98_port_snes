"""Extrai a cena que o KOF'98 mostra antes da luta contra o Omega Rugal, com a
técnica da abertura e do ending1 (ending_extract.py): relê o que o jogo mandou
para o chip de vídeo e guarda só as peças (tiles, montagens, paletas) e o que
muda por quadro. Aqui há também sprites com zoom (as bolhas).

  rugal_intro_extract.py extrai  <kof98.zip> <prog.bin> <capturas> <saida>
  rugal_intro_extract.py confere <capturas> <saida>

<capturas> tem uma pasta por versão (us, jp, cor2), cada uma com out/ gravada
por ending_probe.lua e snap/kof98/NNNN.png (EP_PNG=1).
'confere' monta cada quadro SÓ com os arquivos de <saida> e compara com o
snapshot do MAME, pixel a pixel.
"""
import json
import os
import shutil
import sys

import numpy as np
from PIL import Image

from ending_extract import captura, grava_json, monta, salva
from hud_extract import altura, pinta_tiras
from neovideo import Roms, ZOOMX, rgb

X0, Y0, W, H = 80, 48, 160, 112                 # janela da cena na tela 320x224
# a camada fix só escreve INSERT COIN e CREDIT nestas linhas da tela
TEXTO = [(8, 16), (216, 224)]
INI, FIM = 18, 3379                             # quadros da captura (fim exclusivo)
VERSOES = [
    ("padrao", ("us", "jp"), "1ª cor do Omega Rugal; a versão japonesa é idêntica"),
    ("cor2", ("cor2",), "2ª cor do Omega Rugal"),
]
CHAR = 0x28                                     # personagem 28 = sprites de cena
FUNDO = 0xFFF                                   # cor de fundo do chip
ACOES = {0x1EE: "liquido", 0x13C: "bolha", 0x13D: "luz_vermelha", 0x13E: "caveiras", 0x0B9: "chiado",
         0x141: "sangue", 0x13F: "chiado_com_trono", 0x140: "sangue_enchendo", 0x142: "mao",
         0x143: "destroco_tubo", 0x144: "destroco_peca", 0x145: "destroco_chapa", 0x176: "destroco_cabo_1",
         0x177: "destroco_cabo_2", 0x178: "destroco_parafuso", 0x146: "silhueta", 0x147: "olho",
         0x148: "circuito_acende", 0x0CD: "nucleo"}
# planos de fundo e sprites de duas peças: (primeiro tile, paleta ou None) -> nome
SOLTAS = {(0x0EFAB, None): "liquido_cima", (0x0F00F, None): "liquido_baixo", (0x0F0B3, None): "moldura",
          (0x09128, 0xEE): "clarao", (0x09128, 0xFE): "cortina_preta", (0x0F0B4, None): "circuito_fundo",
          (0x0F126, None): "circuito_linhas", (0x0F0CB, None): "omega_rugal", (0x0E04D, None): "mao_cabos"}


def cadeias(v, auto, noauto, lo):
    """Sprites colados num só bloco: (x, y, linhas, zoom x, zoom y, colunas de (tile, paleta, flip))."""
    out = []
    for n in range(381):
        yc, zc = int(v[0x8200 + n]), int(v[0x8000 + n])
        if yc & 0x40:
            if out:
                out[-1][5].append((n, zc >> 8 & 15))
            continue
        out.append([int(v[0x8400 + n]) >> 7, 0x200 - (yc >> 7), yc & 0x3F, zc >> 8 & 15, zc & 255,
                    [(n, zc >> 8 & 15)]])
    res = []
    for x, y, rows, zx, zy, ns in out:
        if not rows:
            continue
        if rows > 31 or any(z != zx for _, z in ns):
            raise ValueError("tira que o formato não prevê")
        x = x - 512 if x >= 320 else x
        y = (y - 16) & 0x1FF
        y = y - 512 if y >= 256 else y
        if x >= 320 or x + (zx + 1) * len(ns) <= 0 or y >= 224 or y + 16 * rows <= 0:
            continue
        alto = rows if zy == 255 else altura(dict(rows=rows, zy=zy, y=16), lo)
        cols = []
        for n, _ in ns:
            col = []
            for k in range(alto):
                c, a = int(v[n * 64 + 2 * k]), int(v[n * 64 + 2 * k + 1])
                c |= a << 12 & 0xF0000
                if not noauto and a & 12:
                    c = c & ~7 | auto & 7 if a & 8 else c & ~3 | auto & 3
                col.append((c, a >> 8, a & 3))
            cols.append(col)
        so, z = ns[0][0] if len(ns) == 1 else -9, (zx, zy) != (15, 255)
        # tiras soltas lado a lado (planos, clarão, moldura) viram uma peça só
        if so >= 0 and not z and res and res[-1][6] + 1 == so and res[-1][1] == y and \
                res[-1][2] == rows and res[-1][0] + 16 * len(res[-1][5]) == x:
            res[-1][5].extend(cols)
            res[-1][6] = so
        else:
            res.append([x, y, rows, zx, zy, cols, so if not z else -9])
    return [r[:6] for r in res]


def nomes_rom(prog):
    """sprite da ROM -> (nome, tiles), e as ações com seus quadros."""
    from anim import Anims
    from dis68k import Prog
    from sprites import Sprites
    s = Sprites.__new__(Sprites)
    s.p = Prog(prog)
    A, por, info = Anims(s.p), {}, {}
    for act, nome in ACOES.items():
        a, ordem = A.get(CHAR, act), []
        info[act] = dict(nome=nome, endereco="%06X" % a["addr"], fim=a["end"],
                         quadros=[dict(dura=f["dur"], sprite="%03X" % f["sprite"]) for f in a["frames"]])
        for f in a["frames"]:
            if f["sprite"] not in ordem and f["sprite"] not in por:
                ordem.append(f["sprite"])
        for i, spr in enumerate(sorted(ordem)):
            ts = {t for _, _, _, pa in s.pieces(CHAR, spr) for col in s.tiles(pa)[3] for t in col if t is not None}
            por.setdefault(spr, (nome + (f"_{i + 1:02}" if len(ordem) > 9 else f"_{i + 1}" if len(ordem) > 1 else ""),
                                 ts))
    return por, info


def tinta(im, m, x, y):
    a, b = max(0, x), min(320, x + m.shape[1])
    c, d = max(0, y), min(224, y + m.shape[0])
    if a < b and c < d:
        q = m[c - y:d - y, a - x:b - x]
        im[c:d, a:b] = np.where(q, q, im[c:d, a:b])


def extrai(zipf, prog, base, out):
    R = Roms(zipf)
    por, acoes = nomes_rom(prog)
    for d in ("tiles", "sprites", "cena", "quadros"):
        shutil.rmtree(f"{out}/{d}", ignore_errors=True)
        os.makedirs(f"{out}/{d}")
    vazio, mont, chave, tempo, usados, zys = {}, [], {}, [], set(), set()

    def tem(t):
        if t not in vazio:
            vazio[t] = bool(R.tile(t).any())
        return vazio[t]

    versoes = {}
    for nome, (pasta, *_), desc in VERSOES:
        V, P, _, G = captura(base, pasta)
        quadros, ultimo, pal_ant = [], None, {}
        for f in range(INI, FIM):
            lista = []
            for x, y, rows, zx, zy, cols in cadeias(V[f], G[f, 1], bool(G[f, 2]), R.lo):
                zoom = (zx, zy) != (15, 255)
                cols = [[t if tem(t[0]) else None for t in c] for c in cols]
                # corta bordas vazias, para a mesma peça ter sempre a mesma forma
                while cols and not any(cols[0]):
                    cols, x = cols[1:], x + zx + 1
                while cols and not any(cols[-1]):
                    cols = cols[:-1]
                if not cols:
                    continue
                while not zoom and not any(c[0] for c in cols):
                    cols, y = [c[1:] for c in cols], y + 16
                while not any(c[-1] for c in cols):
                    cols = [c[:-1] for c in cols]
                alto = 16 * (rows if zoom else len(cols[0]))
                if x >= 320 or x + (zx + 1) * len(cols) <= 0 or y >= 224 or y + alto <= 0:
                    continue
                k = json.dumps(cols)
                if k not in chave:
                    chave[k] = len(mont)
                    mont.append(cols)
                    tempo.append({})
                m = chave[k]
                ls = sorted({t[1] for c in cols for t in c if t})
                c = b"".join(P[f][n * 16:n * 16 + 16].tobytes() for n in ls)
                tempo[m][c] = tempo[m].get(c, 0) + 1
                usados.update(t[0] for c in cols for t in c if t)
                if zoom:
                    zys.add(zy)
                lista.append([m, x, y, zx, zy, rows] if zoom else [m, x, y])
            linhas = sorted({t[1] for q in lista for c in mont[q[0]] for t in c if t})
            muda = {}
            for n in linhas:
                c = [int(v) for v in P[f][n * 16:n * 16 + 16]]
                if pal_ant.get(n) != c[1:]:
                    pal_ant[n], muda["%02X" % n] = c[1:], "".join("%04X" % v for v in c[1:])
            fundo = "%04X" % int(P[f][FUNDO])
            if pal_ant.get("fundo") != fundo:
                pal_ant["fundo"] = muda["fundo"] = fundo
            if lista == ultimo and not muda:
                quadros[-1]["dura"] += 1
                continue
            q = dict(t=f - INI, dura=1)
            if lista != ultimo:
                q["pecas"] = ultimo = lista
            if muda:
                q["paletas"] = muda
            quadros.append(q)
        versoes[nome] = dict(descricao=desc, quadros=FIM - INI, trechos=quadros)

    # tiles: 128 bytes por tile na ordem dos chips C-ROM
    ordem = sorted(usados)
    with open(f"{out}/tiles/tiles.crom", "wb") as f:
        f.write(b"".join(R.raw(t) for t in ordem))
    grava_json(f"{out}/tiles/tiles.json", ["%05X" % t for t in ordem])
    grava_json(f"{out}/tiles/zoom.json", dict(
        horizontal=["".join("01"[int(b)] for b in z) for z in ZOOMX],
        vertical={"%02X" % z: R.lo[z].tobytes().hex().upper() for z in sorted(zys)}))
    n = 32
    folha = np.zeros((16 * -(-len(ordem) // n), 16 * n), np.uint8)
    for i, t in enumerate(ordem):
        folha[i // n * 16:i // n * 16 + 16, i % n * 16:i % n * 16 + 16] = R.tile(t)
    im = Image.fromarray(folha, "P")
    im.putpalette([v for i in range(16) for v in (i * 17,) * 3])
    im.save(f"{out}/tiles/tiles.png", optimize=True)

    # montagens
    tl, desc, nomes = {t: R.tile(t) for t in ordem}, [], set()
    for i, cols in enumerate(mont):
        ts = {t[0] for c in cols for t in c if t}
        spr = max(por, key=lambda s: (len(ts & por[s][1]), -len(por[s][1])))
        linhas = sorted({t[1] for c in cols for t in c if t})
        if len(ts & por[spr][1]) * 2 <= len(ts):
            spr = None
        nome = SOLTAS.get((min(ts), None)) or SOLTAS.get((min(ts), linhas[0])) or por[spr][0]
        if nome in nomes:                       # mesma arte, outra paleta
            nome += "_pal%02X" % linhas[0] if nome + "_pal%02X" % linhas[0] not in nomes else "_estreito"
        nomes.add(nome)
        nome = "%03d_%s" % (i, nome)
        # cores: as mais variadas entre as que duraram 5% ou mais do tempo da peça
        cores = np.zeros(4096, np.uint16)
        c = np.frombuffer(max(tempo[i], key=lambda c: (
            tempo[i][c] * 20 >= sum(tempo[i].values()), len(set(np.frombuffer(c, ">u2").tolist())),
            rgb(np.frombuffer(c, ">u2")).std(0).sum())), ">u2").reshape(-1, 16)
        for l, q in zip(linhas, c):
            cores[l * 16:l * 16 + 16] = q
        salva(monta(tl, cols), cores, f"{out}/sprites/{nome}.png", True)
        desc.append(dict(nome=nome, sprite_rom=spr and "28:%03X" % spr,
                         colunas=[["%05X:%02X:%d" % t if t else None for t in c] for c in cols]))
    grava_json(f"{out}/sprites/montagens.json", desc)
    grava_json(f"{out}/sprites/acoes.json", {"%03X" % k: v for k, v in acoes.items()})
    for nome, v in versoes.items():
        grava_json(f"{out}/cena/{nome}.json", v)
    print("tiles", len(ordem), "montagens", len(mont), "zooms verticais", len(zys),
          {k: len(v["trechos"]) for k, v in versoes.items()})
    grava_quadros(out)


class Pacote:
    """Lê a cena só com os arquivos extraídos (sem a ROM)."""

    def __init__(self, out):
        cod = [int(t, 16) for t in json.load(open(f"{out}/tiles/tiles.json"))]
        d = np.fromfile(f"{out}/tiles/tiles.crom", np.uint8).reshape(-1, 2, 32, 2)
        self.tiles = {}
        for c, q in zip(cod, d):
            p = np.stack([q[0, :, 0], q[0, :, 1], q[1, :, 0], q[1, :, 1]])
            b = np.unpackbits(p[:, :, None], axis=2, bitorder="little")
            h = sum(b[i].astype(np.uint8) << i for i in range(4))
            self.tiles[c] = np.concatenate([h[16:], h[:16]], axis=1)
        z = json.load(open(f"{out}/tiles/zoom.json"))
        assert z["horizontal"] == ["".join("01"[int(b)] for b in l) for l in ZOOMX]
        self.lo = {int(k, 16): np.frombuffer(bytes.fromhex(v), np.uint8) for k, v in z["vertical"].items()}
        self.cols = [[[t and (int(t[:5], 16), int(t[6:8], 16), int(t[9])) for t in c] for c in m["colunas"]]
                     for m in json.load(open(f"{out}/sprites/montagens.json"))]
        self.mont = [monta(self.tiles, c) for c in self.cols]
        self.out = out

    def compoe(self, lista):
        """Tela 224x320 de índices de paleta."""
        im = np.full((224, 320), FUNDO, np.uint16)
        for m, x, y, *z in lista:
            if not z:
                tinta(im, self.mont[m], x, y)
                continue
            zx, zy, rows = z
            pinta_tiras(im, [dict(x=x + i * (zx + 1) & 0x1FF, y=y + 16, rows=rows, zx=zx, zy=zy, tiles=c)
                             for i, c in enumerate(self.cols[m])], self.tiles.__getitem__, self.lo)
        return im

    def cena(self, nome):
        """Gera (t, dura, índices 224x320, paleta de 4096 palavras)."""
        cores, im = np.zeros(4096, np.uint16), None
        for q in json.load(open(f"{self.out}/cena/{nome}.json"))["trechos"]:
            if "pecas" in q:
                im = self.compoe(q["pecas"])
            for k, v in q.get("paletas", {}).items():
                w = [int(v[i:i + 4], 16) for i in range(0, len(v), 4)]
                if k == "fundo":
                    cores[FUNDO] = w[0]
                else:
                    a = int(k, 16) * 16 + 1
                    cores[a:a + 15] = w
            yield q["t"], q["dura"], im, cores


def grava_quadros(out):
    """Quadros prontos: um PNG por imagem diferente e a ordem de exibição."""
    pk = Pacote(out)
    for nome, *_ in VERSOES:
        os.makedirs(f"{out}/quadros/{nome}", exist_ok=True)
        vistos, ordem = {}, []
        for t, dura, im, cores in pk.cena(nome):
            im = im[Y0:Y0 + H, X0:X0 + W]
            k = rgb(cores[im]).tobytes()
            if k not in vistos:
                vistos[k] = len(vistos)
                salva(im, cores, f"{out}/quadros/{nome}/{vistos[k]:04}.png")
            if ordem and ordem[-1][1] == vistos[k]:
                ordem[-1][2] += dura
            else:
                ordem.append([t, vistos[k], dura])
        with open(f"{out}/quadros/{nome}.csv", "w") as f:
            f.write("quadro,imagem,dura\n" + "".join("%d,%04d,%d\n" % tuple(o) for o in ordem))
        print(nome, "imagens", len(vistos), "trocas", len(ordem))


def confere(base, out):
    pk, ok = Pacote(out), True
    fora = np.ones(224, bool)
    for a, b in TEXTO:
        fora[a:b] = False
    lados = slice(8, 312)                       # nas bordas a fix tem uma coluna preta
    for nome, pastas, _ in VERSOES:
        png = {}
        for l in open(f"{out}/quadros/{nome}.csv").readlines()[1:]:
            t, i, d = map(int, l.split(","))
            png.update((t + k, i) for k in range(d))
        for pasta in pastas:
            n = janela = pronto = tela = 0
            for t, dura, im, cores in pk.cena(nome):
                c = rgb(cores[im])
                for k in range(t, t + dura):
                    s = np.array(Image.open(f"{base}/{pasta}/snap/kof98/{INI + k:04}.png").convert("RGB"))
                    q = np.array(Image.open(f"{out}/quadros/{nome}/{png[k]:04}.png").convert("RGB"))
                    d = (s != c).any(-1)
                    n += 1
                    janela += bool(d[Y0:Y0 + H, X0:X0 + W].any())
                    pronto += bool((s[Y0:Y0 + H, X0:X0 + W] != q).any())
                    tela += bool(d[fora][:, lados].any())
            ok &= n == FIM - INI and not janela + pronto + tela
            print(f"{nome} x {pasta}: {n} quadros; diferentes: {janela} na janela, {pronto} nos PNG prontos, "
                  f"{tela} na tela inteira (sem o texto da fix e as colunas da borda)")
    return ok


if __name__ == "__main__":
    if sys.argv[1] == "extrai":
        extrai(*sys.argv[2:6])
    else:
        sys.exit(not confere(*sys.argv[2:4]))
