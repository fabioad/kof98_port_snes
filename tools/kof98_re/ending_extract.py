"""Extrai a cena do ending do KOF'98 (derrota do Omega Rugal) com a técnica da
abertura: em vez de filmar a tela, relê o que o jogo mandou para o chip de
vídeo e guarda só as peças (tiles, montagens, paletas) e o que muda por quadro.

  ending_extract.py extrai   <kof98.zip> <prog.bin> <capturas> <saida>
  ending_extract.py confere  <capturas> <saida>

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

from neovideo import Roms, rgb

X0, Y0, W, H = 80, 32, 160, 112                 # janela da cena na tela 320x224
FPS = 6000000 / 384 / 264                       # 59,185606 Hz
# nome, pasta da captura, 1º quadro, quadro final (exclusivo), descrição
VERSOES = [
    ("americana", "us", 217, 3812, "sem sangue, roupa azul (a das referências em vídeo)"),
    ("japonesa", "jp", 217, 3810, "com sangue, roupa azul"),
    ("japonesa_cor2", "cor2", 217, 3810, "com sangue, 2ª cor do Rugal (roupa verde)"),
]
CHAR = 0x28                                     # personagem 28 = sprites de cena
FUNDO = 0xFFF                                   # cor de fundo do chip
NOMES = {0x2B6: "rugal_corpo", 0x2B7: "rugal_corpo_sangue", 0x2B8: "rugal_close",
         0x2B9: "rugal_close_sangue", 0x2BA: "rugal_rosto_grito", 0x2BB: "rugal_rosto_grito_sangue",
         0x2BC: "detonador", 0x2BD: "detonador_apertado", 0x2DC: "rugal_longe",
         0x2DD: "rugal_longe_sangue", 0x2DE: "cenario_vermelho", 0x2D7: "navio", 0x2FA: "nuvens",
         0x2D2: "helicoptero_4", 0x2D3: "helicoptero_1", 0x2D4: "helicoptero_2",
         0x2D5: "helicoptero_3", 0x2D6: "helicoptero_parado", 0x15A: "riscos_1", 0x157: "riscos_2",
         0x158: "riscos_3", 0x159: "riscos_4", 0x258: "destroco_tubo_1", 0x259: "destroco_tubo_2",
         0x25A: "destroco_peca", 0x25B: "destroco_cabo_1", 0x25E: "destroco_cabo_2",
         0x25C: "destroco_chapa_2", 0x25D: "destroco_chapa_1", 0x25F: "destroco_parafuso_1",
         0x260: "destroco_parafuso_2", 0x099: "destroco_mangueira",
         0x2BE: "cronometro_0m59", 0x2BF: "cronometro_0m58", 0x2C0: "cronometro_0m57",
         0x2C1: "cronometro_0m02", 0x2C2: "cronometro_0m01", 0x2C3: "cronometro_0m00",
         **{0x2C4 + i: f"digito_{9 - i}" for i in range(10)},
         **{0x2CE + i: f"digito_girando_{i + 1}" for i in range(4)}}
# peças que não são sprites de animação: 1º tile -> nome
SOLTAS = {0x09128: "clarao_cheio", 0x0F0B3: "moldura"}


def captura(base, pasta):
    d = f"{base}/{pasta}/out/"
    v = np.memmap(d + "vram.bin", "<u2", "r").reshape(-1, 0x8800)
    p = np.memmap(d + "pal.bin", ">u2", "r").reshape(-1, 4096)
    r = np.memmap(d + "ram.bin", np.uint8, "r").reshape(-1, 65536)
    g = np.loadtxt(d + "regs.txt", int)
    return v, p, r, g


def cadeias(v, auto, noauto):
    """Sprites colados num só bloco: [x, y, [colunas de (tile, paleta, flip)]]."""
    out = []
    for n in range(381):
        yc, zc = int(v[0x8200 + n]), int(v[0x8000 + n])
        if yc & 0x40:
            if out:
                out[-1][2].append(n)
            continue
        out.append([int(v[0x8400 + n]) >> 7, 0x200 - (yc >> 7), [n], yc & 0x3F])
    res = []
    for x, y, ns, rows in out:
        if not rows:
            continue
        x = x - 512 if x >= 320 else x
        y = (y - 16) & 0x1FF
        y = y - 512 if y >= 256 else y
        if x >= X0 + W or x + 16 * len(ns) <= X0 or y >= Y0 + H or y + 16 * rows <= Y0:
            continue
        cols = []
        for n in ns:
            if int(v[0x8000 + n]) & 0xFFF != 0xFFF:
                raise ValueError("sprite com zoom")
            col = []
            for k in range(rows):
                c, a = int(v[n * 64 + 2 * k]), int(v[n * 64 + 2 * k + 1])
                c |= a << 12 & 0xF0000
                if not noauto and a & 12:
                    c = c & ~7 | auto & 7 if a & 8 else c & ~3 | auto & 3
                col.append((c, a >> 8, a & 3))
            cols.append(col)
        # tiras soltas lado a lado (fundo, clarão, moldura) viram uma peça só
        if len(ns) == 1 and res and res[-1][3] + 1 == ns[0] and res[-1][1] == y and \
                len(res[-1][2][0]) == rows and res[-1][0] + 16 * len(res[-1][2]) == x:
            res[-1][2].extend(cols)
            res[-1][3] = ns[0]
        else:
            res.append([x, y, cols, ns[0] if len(ns) == 1 else -9])
    return [r[:3] for r in res]


def monta(tiles, cols):
    """Montagem -> índices de paleta 0-4095 (0 na cor 0 = transparente)."""
    im = np.zeros((16 * len(cols[0]), 16 * len(cols)), np.uint16)
    for c, col in enumerate(cols):
        for r, t in enumerate(col):
            if t is None:
                continue
            p = tiles[t[0]]
            p = p[:, ::-1] if t[2] & 1 else p
            p = p[::-1] if t[2] & 2 else p
            im[r * 16:r * 16 + 16, c * 16:c * 16 + 16] = np.where(p, t[1] * 16 + p.astype(np.uint16), 0)
    return im


def compoe(lista, montagens):
    im = np.full((H, W), FUNDO, np.uint16)
    for m, x, y in lista:
        s = montagens[m]
        x, y = x - X0, y - Y0
        a, b = max(0, x), min(W, x + s.shape[1])
        c, d = max(0, y), min(H, y + s.shape[0])
        if a < b and c < d:
            q = s[c - y:d - y, a - x:b - x]
            im[c:d, a:b] = np.where(q, q, im[c:d, a:b])
    return im


def salva(im, cores, caminho, transparente=False):
    """PNG indexado com as cores realmente usadas."""
    u, inv = np.unique(im, return_inverse=True)
    pal = rgb(cores[u]).astype(np.uint8)
    p = Image.fromarray(inv.reshape(im.shape).astype(np.uint8), "P")
    p.putpalette(pal.tobytes())
    k = {"transparency": 0} if transparente and u[0] == 0 else {}
    p.save(caminho, optimize=True, **k)


def nomes_rom(prog):
    """tile -> sprites da ROM que o usam, para batizar as montagens."""
    from anim import Anims
    from dis68k import Prog
    from sprites import Sprites
    s = Sprites.__new__(Sprites)
    s.p = Prog(prog)
    A, por, info = Anims(s.p), {}, {}
    for act in [0xBA, 0xBB, *range(0x143, 0x146), *range(0x163, 0x173), *range(0x176, 0x179),
                0x1B7, 0x1C8, 0x1EE]:
        a = A.get(CHAR, act)
        if not a:
            continue
        info[act] = dict(endereco="%06X" % a["addr"], fim=a["end"],
                         quadros=[dict(dura=f["dur"], sprite="%03X" % f["sprite"], evento=f["s7d"] >> 7)
                                  for f in a["frames"]])
        for f in a["frames"]:
            ts = {t for _, _, _, pa in s.pieces(CHAR, f["sprite"])
                  for col in s.tiles(pa)[3] for t in col if t is not None}
            por.setdefault(f["sprite"], (act, ts))
    return por, info


def grava_json(caminho, o):
    with open(caminho, "w") as f:
        json.dump(o, f, ensure_ascii=False, separators=(",", ":"))


def extrai(zipf, prog, base, out):
    R = Roms(zipf)
    por, acoes = nomes_rom(prog)
    for d in ("tiles", "sprites", "cena", "quadros"):
        shutil.rmtree(f"{out}/{d}", ignore_errors=True)
        os.makedirs(f"{out}/{d}", exist_ok=True)
    vazio, mont, chave, tempo, usados = {}, [], {}, [], set()

    def tem(t):
        if t not in vazio:
            vazio[t] = bool(R.tile(t).any())
        return vazio[t]

    versoes = {}
    for nome, pasta, ini, fim, desc in VERSOES:
        V, P, _, G = captura(base, pasta)
        quadros, ultimo, pal_ant = [], None, {}
        os.makedirs(f"{out}/quadros/{nome}", exist_ok=True)
        for f in range(ini, fim):
            lista = []
            for x, y, cols in cadeias(V[f], G[f, 1], bool(G[f, 2])):
                cols = [[t if tem(t[0]) else None for t in c] for c in cols]
                # corta bordas vazias, para a mesma peça ter sempre a mesma forma
                while cols and not any(cols[0]):
                    cols, x = cols[1:], x + 16
                while cols and not any(cols[-1]):
                    cols = cols[:-1]
                if not cols:
                    continue
                while not any(c[0] for c in cols):
                    cols, y = [c[1:] for c in cols], y + 16
                while not any(c[-1] for c in cols):
                    cols = [c[:-1] for c in cols]
                if x >= X0 + W or x + 16 * len(cols) <= X0 or y >= Y0 + H or y + 16 * len(cols[0]) <= Y0:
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
                lista.append([m, x, y])
            linhas = sorted({t[1] for m, _, _ in lista for c in mont[m] for t in c if t})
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
            q = dict(t=f - ini, dura=1)
            if lista != ultimo:
                q["pecas"] = ultimo = lista
            if muda:
                q["paletas"] = muda
            quadros.append(q)
        versoes[nome] = dict(descricao=desc, inicio=ini, quadros=fim - ini, trechos=quadros)

    # tiles: 128 bytes por tile na ordem dos chips C-ROM
    ordem = sorted(usados)
    with open(f"{out}/tiles/tiles.crom", "wb") as f:
        f.write(b"".join(R.raw(t) for t in ordem))
    grava_json(f"{out}/tiles/tiles.json", ["%05X" % t for t in ordem])
    n = 32
    folha = np.zeros((16 * -(-len(ordem) // n), 16 * n), np.uint8)
    for i, t in enumerate(ordem):
        folha[i // n * 16:i // n * 16 + 16, i % n * 16:i % n * 16 + 16] = R.tile(t)
    im = Image.fromarray(folha, "P")
    im.putpalette([v for i in range(16) for v in (i * 17,) * 3])
    im.save(f"{out}/tiles/tiles.png", optimize=True)

    # montagens
    tl, desc = {t: R.tile(t) for t in ordem}, []
    for i, cols in enumerate(mont):
        ts = {t[0] for c in cols for t in c if t}
        spr = max(por, key=lambda s: (len(ts & por[s][1]), -len(por[s][1])))
        n = len(ts & por[spr][1])
        linhas = sorted({t[1] for c in cols for t in c if t})
        if n * 2 > len(ts):
            nome = NOMES[spr]
            if spr == 0x2D7 and len(cols) > 4:
                nome = "navio_fumaca_e_mar"
        else:
            spr, nome = None, SOLTAS.get(min(ts), "plataforma")
        nome = "%03d_%s" % (i, nome)
        # cores: as mais variadas entre as que duraram 5% ou mais do tempo da peça
        cores = np.zeros(4096, np.uint16)
        c = np.frombuffer(max(tempo[i], key=lambda c: (
            tempo[i][c] * 20 >= sum(tempo[i].values()), len(set(np.frombuffer(c, ">u2").tolist())),
            tempo[i][c])), ">u2").reshape(-1, 16)
        for n, l in zip(linhas, c):
            cores[n * 16:n * 16 + 16] = l
        salva(monta(tl, cols), cores, f"{out}/sprites/{nome}.png", True)
        desc.append(dict(nome=nome, sprite_rom=spr and "28:%03X" % spr, colunas=[["%05X:%02X:%d" % t if t else None for t in c] for c in cols]))
    grava_json(f"{out}/sprites/montagens.json", desc)
    grava_json(f"{out}/sprites/acoes.json", {"%03X" % k: v for k, v in acoes.items()})
    for nome, v in versoes.items():
        grava_json(f"{out}/cena/{nome}.json", v)
    print("tiles", len(ordem), "montagens", len(mont),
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
        self.mont = []
        for m in json.load(open(f"{out}/sprites/montagens.json")):
            cols = [[t and (int(t[:5], 16), int(t[6:8], 16), int(t[9])) for t in c] for c in m["colunas"]]
            self.mont.append(monta(self.tiles, cols))
        self.out = out

    def cena(self, nome):
        """Gera (t, dura, índices 112x160, paleta de 4096 palavras)."""
        cores, lista = np.zeros(4096, np.uint16), []
        for q in json.load(open(f"{self.out}/cena/{nome}.json"))["trechos"]:
            lista = q.get("pecas", lista)
            for k, v in q.get("paletas", {}).items():
                w = [int(v[i:i + 4], 16) for i in range(0, len(v), 4)]
                if k == "fundo":
                    cores[FUNDO] = w[0]
                else:
                    a = int(k, 16) * 16 + 1
                    cores[a:a + 15] = w
            yield q["t"], q["dura"], compoe(lista, self.mont), cores


def grava_quadros(out):
    """Quadros prontos: um PNG por imagem diferente e a ordem de exibição."""
    pk = Pacote(out)
    for nome, *_ in VERSOES:
        vistos, ordem = {}, []
        for t, dura, im, cores in pk.cena(nome):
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
    for nome, pasta, ini, fim, _ in VERSOES:
        n = ruins = 0
        ordem = [list(map(int, l.split(","))) for l in open(f"{out}/quadros/{nome}.csv").readlines()[1:]]
        png = {}
        for t, i, d in ordem:
            for k in range(d):
                png[t + k] = i
        for t, dura, im, cores in pk.cena(nome):
            c = rgb(cores[im])
            for k in range(t, t + dura):
                s = np.array(Image.open(f"{base}/{pasta}/snap/kof98/{ini + k:04}.png").convert("RGB"))
                s = s[Y0:Y0 + H, X0:X0 + W]
                q = np.array(Image.open(f"{out}/quadros/{nome}/{png[k]:04}.png").convert("RGB"))
                n += 1
                ruins += bool((s != c).any() or (s != q).any())
        ok &= not ruins and n == fim - ini
        print(f"{nome}: {n} quadros comparados com o MAME, {ruins} diferentes")
    return ok


if __name__ == "__main__":
    if sys.argv[1] == "extrai":
        extrai(*sys.argv[2:6])
    else:
        sys.exit(not confere(*sys.argv[2:4]))
