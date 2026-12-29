"""Extrai o HUD e os letreiros de batalha do KOF'98: tiles da ROM, animação
quadro a quadro, imagens prontas e código, um diretório por assunto.

  hud_extract.py extrai  <kof98.zip> <prog.bin> <capturas> <codigo.json> <saida>
  hud_extract.py confere <capturas> <saida>

<capturas> tem uma pasta por roteiro, gravada por hud_probe.lua com HP_PNG=1
(out/ e snap/kof98/NNNN.png); <codigo.json> vem de hud_code.py.
'confere' monta cada quadro SÓ com os arquivos de <saida> e compara com o
snapshot do MAME em todo pixel em que o elemento não está coberto por outro.
"""
import json
import os
import shutil
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image

from neovideo import Roms, ZOOMX, lines, rgb, strips

CHAR = 0x28                                     # personagem 28 = letreiros
FPS = 6000000 / 384 / 264                       # 59,185606 Hz
RETRATOS = [*range(0x67, 0x91)]
LETRAS = [0xB2, 0xB3, 0xB4, 0xB5, 0xB6, 0x0D, 0x0C, 0xCB]
P1, P2 = (1, 17), (22, 38)                      # colunas da fix de cada lado
VIDA = [(1, 2, 17, 3), (22, 2, 38, 3)]
CIMA = [(1, 1, 17, 1), (22, 1, 38, 1)]
NOMES_HUD = [(1, 4, 17, 6), (22, 4, 38, 6)]
RELOGIO = [(18, 1, 21, 4)]
POWER = [(1, 22, 19, 26), (20, 22, 38, 26)]
MEIO_E, MEIO_D = [(1, 7, 19, 21)], [(20, 7, 38, 21)]
MEIO = MEIO_E + MEIO_D

# THE KING OF FIGHTERS: tiles das letras e do fundo; TUDO = a tela inteira
KOF_LETRAS, KOF_FUNDO = range(0x78AB, 0x794A), range(0x787E, 0x78AB)


class Tudo:
    def __contains__(self, t):
        return True


# pasta, clipe, captura, 1º quadro, fim (exclusivo), retângulos da fix
# (coluna, linha, coluna, linha em tiles), ações do char $28 (ou os próprios
# tiles), descrição
CLIPES = [
    ("vida", "perdendo", "vida", 15, 345, VIDA, [], "as duas barras de 103 a 0, um ponto a cada 3 quadros, e a volta a cheia"),
    ("vida", "round_1_entrada", "desafio", 233, 300, VIDA, [], "a barra aparece no começo do round"),
    ("nomes_e_retratos", "entrada", "desafio", 233, 300, NOMES_HUD, RETRATOS, "retratos e nomes entram no começo do round"),
    ("nomes_e_retratos", "saida_no_ko", "t2", 60, 90, NOMES_HUD, RETRATOS, "somem quando a luta acaba"),
    ("relogio", "60_a_15", "desafio", 235, 2519, RELOGIO, [], "contagem de uma luta"),
    ("relogio", "12_a_00", "empate", 6, 706, RELOGIO, [], "os últimos segundos: a cor alterna a partir de 10"),
    ("power", "advanced", "adv2", 0, 1900, POWER, [],
     "ADVANCED: a barra enche, estoque de 0 a 5, POWER UP! e o tempo do MAX até acabar"),
    ("power", "extra", "ext2", 955, 2900, POWER, [],
     "EXTRA: carga com A+B+C, MAXIMUM, o tempo até acabar e a vida baixa no fim"),
    ("pontuacao", "luta_1p", "desafio", 235, 2519, CIMA, [], "1P com pontos e INSERT COIN / PRESS START no outro lado"),
    ("pontuacao", "luta_2p", "t2", 0, 71, CIMA, [], "CHALLENGER! dos dois lados"),
    ("pontuacao", "creditos", "desafio", 1500, 2519, [(1, 27, 38, 27)], [], "linha de créditos, com fichas entrando"),
    ("round", "round_1", "round1", 466, 562, [], [0xC0, 0xCE], "ROUND 1"),
    ("round", "round_2", "t2", 559, 655, [], [0xC0, 0xCF], "ROUND 2"),
    ("round", "round_3", "round3", 466, 562, [], [0xC0, 0xD0], "ROUND 3"),
    ("round", "round_4", "round4", 466, 562, [], [0xC0, 0xD1], "ROUND 4"),
    ("round", "round_5", "round5", 466, 562, [], [0xC0, 0xD2], "ROUND 5"),
    ("round", "final", "final", 466, 562, [], [0xD7], "FINAL, no lugar do número no último round"),
    ("vs", "vs", "t2", 649, 806, [(1, 22, 38, 26)], [0xD8], "o oval do VS e os nomes dos dois lutadores"),
    ("ready_go", "ready", "tempo", 1108, 1200, [], [*range(0xAD, 0xB2)], "READY, letra por letra"),
    ("ready_go", "go", "tempo", 1180, 1222, [], [0xB7, 0xB8], "GO!"),
    ("ko", "ko", "t2", 70, 310, [], [0xBB, 0xBC, 0xBD, 0xBE, 0xBF], "clarão e K.O."),
    ("perfect", "perfect", "tempo", 665, 780, [], [0xCC], "PERFECT"),
    ("winner", "winner_p1", "t2", 306, 440, [], LETRAS, "vitória do P1"),
    ("winner", "winner_p2", "p2vence", 304, 438, [], LETRAS, "vitória do P2"),
    ("time_over", "time_over", "tempo", 390, 477, [], [0xC9, 0xCA], "TIME OVER"),
    ("draw_game", "draw_game", "empate", 848, 914, [], [0xC7, 0xC8], "DRAW GAME"),
    ("player_lost", "player_2_lost", "t2", 395, 519, MEIO_D, [], "P2 perdeu"),
    ("player_lost", "player_1_lost", "p2vence", 393, 557, MEIO_E, [], "P1 perdeu"),
    ("player_lost", "you_lost", "desafio", 2783, 2897, MEIO_E, [], "derrota para a máquina"),
    ("rush_hits", "2_a_99", "hits", 18, 332, [(1, 7, 13, 9)], [], "o contador de 2 a 21, depois 34, 56, 78, 90 e 99 (forçado)"),
    ("rush_hits", "2_a_99_lado_2", "hits", 18, 332, [(26, 7, 38, 9)], [], "o mesmo no lado do P2"),
    ("rush_hits", "luta", "desafio", 2239, 2336, [(26, 7, 38, 9)], [], "golpes de verdade, com a pisca do fim"),
    ("counter", "counter", "counter", 101, 166, MEIO_E, [], "COUNTER!!"),
    ("guard_crush", "guard_crush", "guarda", 195, 262, MEIO_E, [], "GUARD CRUSH!!"),
    ("critical_hit", "critical_hit", "critico", 101, 168, MEIO_E, [], "CRITICAL HIT!!"),
    ("counter_critical", "counter_critical", "critcount", 101, 168, MEIO_E, [], "COUNTER CRITICAL!!"),
    ("here_comes_challenger", "here_comes_challenger", "desafio", 2961, 3148, [],
     [0x149, 0x14A, 0x15C, 0x15D], "HERE COMES CHALLENGER!!"),
    ("the_king_of_fighters", "completa", "kof", 59, 149, [], Tudo(), "a tela inteira, do preto até a grade aparecer no clarão"),
    ("the_king_of_fighters", "logo", "kof", 82, 121, [], KOF_LETRAS, "só as letras: entram, param, encolhem e somem"),
    ("the_king_of_fighters", "fundo", "kof", 59, 145, [], KOF_FUNDO, "o fundo azul clareia e as faixas de luz passam"),
    ("the_king_of_fighters", "grade", "kof", 121, 149, [], [0xF4, 0xF5, 0xF6, 0xF7],
     "a silhueta da grade de lutadores cresce, escurece e fica branca"),
]
# grupo de rotinas (hud_names.GRUPOS) -> pasta, quando os nomes diferem
CODIGO = {"avisos": ("counter", "guard_crush", "critical_hit", "counter_critical"),
          "challenger": ("here_comes_challenger",), "creditos": ("pontuacao",), "comum": ("motor",),
          None: ("motor",)}


# ------------------------------------------------------------- leitura
class Captura:
    def __init__(self, base, nome):
        d = f"{base}/{nome}/out/"
        self.v = np.memmap(d + "vram.bin", "<u2", "r").reshape(-1, 0x8800)
        self.p = np.memmap(d + "pal.bin", ">u2", "r").reshape(-1, 4096)
        self.g = np.loadtxt(d + "regs.txt", int, ndmin=2)
        self.snap = f"{base}/{nome}/snap/kof98"

    def tiras(self, f):
        return strips(self.v[f], int(self.g[f, 1]), bool(self.g[f, 2]))


class Acoes:
    """Tiles e quadros das ações do char $28, lidos da ROM."""

    def __init__(self, prog):
        from anim import Anims
        from dis68k import Prog
        from sprites import Sprites
        self.s = Sprites.__new__(Sprites)
        self.s.p = Prog(prog)
        self.a = Anims(self.s.p)

    def sprite(self, spr):
        """[(dx, dy, espelho, paleta, matriz de tiles)]"""
        r = []
        for dx, dy, w, a in self.s.pieces(CHAR, spr):
            pal, W, H, m = self.s.tiles(a)
            if W:
                r.append((dx, dy, w >> 14 & 3, pal, m))
        return r

    def tiles(self, act):
        return {t for f in self.a.get(CHAR, act)["frames"] for p in self.sprite(f["sprite"])
                for c in p[4] for t in c if t is not None}

    def descreve(self, act):
        a = self.a.get(CHAR, act)
        return dict(endereco="%06X" % a["addr"], fim=a["end"],
                    quadros=[dict(sprite="%03X" % f["sprite"], dura=f["dur"]) for f in a["frames"]])


def altura(st, lo):
    """Quantos tiles da tira aparecem: com zoom são mais que os da janela."""
    n = min(st["rows"], 32) * 16
    return int(lines(dict(st, y=16), lo)[:n].max() >> 4) + 1 if n <= 224 else 32


def escolhe(tiras, alvo, tem, lo):
    """Tiras do elemento, agrupadas em cadeias coladas: [[tira, ...], ...]."""
    out, ch = [], {}
    for s in tiras:
        ts = [t[0] for t in s["tiles"][:altura(s, lo)] if tem(t[0])]
        ch.setdefault(s["chain"], []).append((s, ts))
    for ss in ch.values():
        ts = [t for _, x in ss for t in x]
        if not ts or not all(t in alvo for t in ts):
            continue
        a = [i for i, (_, x) in enumerate(ss) if x]
        g = []
        for s, _ in ss[a[0]:a[-1] + 1]:
            if g and s["n"] != g[-1]["n"] + 1:
                out.append(g)
                g = []
            g.append(s)
        out.append(g)
    return out


# ------------------------------------------------------------- montagem
def pinta_tiras(im, lista, tile, lo, dono=None):
    """Desenha tiras em im (índices de paleta; 0 = vazio), como o LSPC."""
    for st in lista:
        ln, cols = lines(st, lo), np.nonzero(ZOOMX[st["zx"]])[0]
        xs = (st["x"] + np.arange(len(cols))) & 0x1FF
        ok = xs < 320
        cols, xs = cols[ok], xs[ok]
        for k in np.unique(ln[ln >= 0] >> 4):
            if k >= len(st["tiles"]) or st["tiles"][k] is None:
                continue
            c, pal, fl = st["tiles"][k]
            ys = np.nonzero((ln >= 0) & (ln >> 4 == k))[0]
            t = tile(c)
            t = t[:, ::-1] if fl & 1 else t
            t = t[::-1] if fl & 2 else t
            p = t[np.ix_(ln[ys] & 15, cols)]
            ix = np.ix_(ys, xs)
            im[ix] = np.where(p > 0, pal * 16 + p.astype(np.uint16), im[ix])


def pinta_mapa(im, m, fix):
    for r, l in enumerate(m["linhas"]):
        for c, w in enumerate(l.split()):
            if w != "....":
                w = int(w, 16)
                t = fix[w & 0xFFF]
                y, x = (m["y"] + r) * 8, (m["x"] + c) * 8
                im[y:y + 8, x:x + 8] = np.where(t, (w >> 12) * 16 + t, im[y:y + 8, x:x + 8])


def salva(im, cores, caminho):
    """PNG indexado com transparência; im tem índices 0-4095, 0 = vazio."""
    u, inv = np.unique(np.append(im.ravel(), 0), return_inverse=True)
    if len(u) > 256:                            # cores demais para PNG indexado
        Image.fromarray(np.dstack([rgb(cores[im]).astype(np.uint8), np.uint8(im > 0) * 255]), "RGBA").save(
            caminho, optimize=True)
        return
    p = Image.fromarray(inv[:-1].reshape(im.shape).astype(np.uint8), "P")
    p.putpalette(rgb(cores[u]).astype(np.uint8).tobytes())
    p.save(caminho, optimize=True, transparency=0)


def grava_json(caminho, o):
    with open(caminho, "w") as f:
        json.dump(o, f, ensure_ascii=False, separators=(",", ":"))


def hexpal(c):
    return "".join("%04X" % v for v in c)


class Pacote:
    """Lê um assunto só com os arquivos extraídos (sem a ROM)."""

    def __init__(self, out, pasta):
        self.d = f"{out}/{pasta}"
        self.lo = np.fromfile(f"{out}/motor/000-lo.lo", np.uint8).reshape(256, 256)
        self.fix, self.crom = {}, {}
        if os.path.exists(f"{self.d}/tiles/fix.json"):
            q = np.fromfile(f"{self.d}/tiles/tiles.fix", np.uint8).reshape(-1, 32)
            for c, s in zip(json.load(open(f"{self.d}/tiles/fix.json")), q):
                f = np.zeros((8, 8), np.uint8)
                for k, o in enumerate((16, 24, 0, 8)):
                    f[:, 2 * k], f[:, 2 * k + 1] = s[o:o + 8] & 15, s[o:o + 8] >> 4
                self.fix[int(c, 16)] = f
        if os.path.exists(f"{self.d}/tiles/crom.json"):
            q = np.fromfile(f"{self.d}/tiles/tiles.crom", np.uint8).reshape(-1, 2, 32, 2)
            for c, s in zip(json.load(open(f"{self.d}/tiles/crom.json")), q):
                p = np.stack([s[0, :, 0], s[0, :, 1], s[1, :, 0], s[1, :, 1]])
                b = np.unpackbits(p[:, :, None], axis=2, bitorder="little")
                h = sum(b[i].astype(np.uint8) << i for i in range(4))
                self.crom[int(c, 16)] = np.concatenate([h[16:], h[:16]], axis=1)
        self.mont = []
        if os.path.exists(f"{self.d}/animacao/montagens.json"):
            for m in json.load(open(f"{self.d}/animacao/montagens.json")):
                self.mont.append([[t and (int(t[:5], 16), int(t[6:8], 16), int(t[9])) for t in c] for c in m])

    def tiras(self, pecas):
        for m, x, y, rows, zy, zx in pecas:
            for c, z in zip(self.mont[m], zx):
                z = int(z, 16)
                yield dict(x=x & 0x1FF, y=y, rows=rows, zx=z, zy=zy, tiles=c)
                x += z + 1

    def clipe(self, nome):
        """Gera (t, dura, índices 224x320, paleta de 4096 palavras)."""
        j = json.load(open(f"{self.d}/animacao/{nome}.json"))
        cores, mapa, pecas, tela = np.zeros(4096, np.uint16), None, [], False
        for q in j["trechos"]:
            mapa, pecas = q.get("mapa", mapa), q.get("pecas", pecas)
            for k, v in q.get("paletas", {}).items():
                a = int(k, 16) * 16 + 1
                cores[a:a + 15] = [int(v[i:i + 4], 16) for i in range(0, 60, 4)]
            im = np.zeros((224, 320), np.uint16)
            pinta_tiras(im, self.tiras(pecas), self.crom.__getitem__, self.lo)
            if mapa is not None:
                pinta_mapa(im, j["mapas"][mapa], self.fix)
            if "cor_de_fundo" in q:
                tela, cores[4095] = True, int(q["cor_de_fundo"], 16)
            if tela:
                im[im == 0] = 4095
            yield q["t"], q["dura"], im, cores


# ------------------------------------------------------------- extração
class Pasta:
    """Acumula tiles e montagens de um assunto."""

    def __init__(self, out, nome, R, A):
        self.d, self.nome, self.R, self.A = f"{out}/{nome}", nome, R, A
        self.fix, self.crom, self.mont, self.chave, self.vazio = set(), set(), [], {}, {}
        self.acoes, self.clipes = {}, []
        os.makedirs(self.d)

    def tem(self, t):
        if t not in self.vazio:
            self.vazio[t] = bool(self.R.tile(t).any())
        return self.vazio[t]

    def mapa(self, v, rets):
        cel = {}
        for x0, y0, x1, y1 in rets:
            for x in range(x0, x1 + 1):
                for y in range(y0, y1 + 1):
                    w = int(v[0x7000 + 32 * x + y + 2])
                    if self.R.fix[w & 0xFFF].any():
                        cel[x, y] = w
                        self.fix.add(w & 0xFFF)
        if not cel:
            return None
        xs, ys = [x for x, _ in cel], [y for _, y in cel]
        x0, y0 = min(xs), min(ys)
        return dict(x=x0, y=y0, linhas=[" ".join("%04X" % cel[x, y] if (x, y) in cel else "...."
                                                 for x in range(x0, max(xs) + 1))
                                        for y in range(y0, max(ys) + 1)])

    def escolhe(self, tiras, alvo):
        return escolhe(tiras, alvo, self.tem, self.R.lo)

    def peca(self, g):
        n = max(altura(s, self.R.lo) for s in g)
        cols = [[t if self.tem(t[0]) else None for t in s["tiles"][:n]] for s in g]
        while not any(c[-1] for c in cols):
            cols = [c[:-1] for c in cols]
        k = json.dumps(cols)
        if k not in self.chave:
            self.chave[k] = len(self.mont)
            self.mont.append([["%05X:%02X:%d" % t if t else None for t in c] for c in cols])
            self.crom.update(t[0] for c in cols for t in c if t)
        x = g[0]["x"]
        return [self.chave[k], x - 512 if x >= 320 else x, g[0]["y"], g[0]["rows"], g[0]["zy"],
                "".join("%X" % s["zx"] for s in g)], {t[1] for c in cols for t in c if t}

    def clipe(self, cap, nome, ini, fim, rets, acts, desc, captura):
        os.makedirs(f"{self.d}/animacao", exist_ok=True)
        if not isinstance(acts, list):              # tiles dados à mão
            alvo, acts, usa = acts, [], True
        else:
            alvo, usa = set().union(*(self.A.tiles(a) for a in acts)), bool(acts)
        tela, cor = isinstance(alvo, Tudo), None    # tela inteira: guarda a cor de fundo
        self.acoes.update({a: self.A.descreve(a) for a in acts})
        mapas, chave, trechos, ultimo, pal = [], {}, [], None, {}
        for f in range(ini, fim):
            m = self.mapa(cap.v[f], rets) if rets else None
            linhas = {int(w[0], 16) for l in m["linhas"] for w in l.split() if w != "...."} if m else set()
            if m is None:
                i = None
            else:
                i = chave.setdefault(json.dumps(m), len(mapas))
                if i == len(mapas):
                    mapas.append(m)
            pecas = []
            for g in self.escolhe(cap.tiras(f), alvo) if usa else ():
                p, l = self.peca(g)
                pecas.append(p)
                linhas |= l
            muda = {}
            for n in sorted(linhas):
                c = [int(v) for v in cap.p[f][n * 16 + 1:n * 16 + 16]]
                if pal.get(n) != c:
                    pal[n], muda["%02X" % n] = c, hexpal(c)
            nova = int(cap.p[f][4095]) if tela else None
            if ultimo == (i, pecas) and not muda and nova == cor:
                trechos[-1]["dura"] += 1
                continue
            q = dict(t=f - ini, dura=1)
            if ultimo is None or ultimo[0] != i:
                q["mapa"] = i
            if ultimo is None or ultimo[1] != pecas:
                q["pecas"] = pecas
            if muda:
                q["paletas"] = muda
            if nova != cor:
                q["cor_de_fundo"] = "%04X" % nova
                cor = nova
            ultimo = i, pecas
            trechos.append(q)
        grava_json(f"{self.d}/animacao/{nome}.json",
                   dict(descricao=desc, captura=captura, inicio=ini, quadros=fim - ini,
                        acoes=["%03X" % a for a in acts], mapas=mapas, trechos=trechos))
        self.clipes.append(nome)

    def fecha(self):
        os.makedirs(f"{self.d}/tiles", exist_ok=True)
        if self.mont:
            grava_json(f"{self.d}/animacao/montagens.json", self.mont)
        if self.acoes:
            grava_json(f"{self.d}/animacao/acoes_rom.json", {"%03X" % k: v for k, v in sorted(self.acoes.items())})
        for nome, usados, raw, desenha, lado, n in (
                ("fix", self.fix, lambda t: self.R.s1[t * 32:t * 32 + 32].tobytes(), self.R.fix.__getitem__, 8, 32),
                ("crom", self.crom, self.R.raw, self.R.tile, 16, 16)):
            if not usados:
                continue
            ordem = sorted(usados)
            with open(f"{self.d}/tiles/tiles.{nome}", "wb") as f:
                f.write(b"".join(raw(t) for t in ordem))
            grava_json(f"{self.d}/tiles/{nome}.json", ["%0*X" % (3 if lado == 8 else 5, t) for t in ordem])
            folha = np.zeros((lado * -(-len(ordem) // n), lado * n), np.uint8)
            for i, t in enumerate(ordem):
                folha[i // n * lado:i // n * lado + lado, i % n * lado:i % n * lado + lado] = desenha(t)
            im = Image.fromarray(folha, "P")
            im.putpalette([v for i in range(16) for v in (i * 17,) * 3])
            im.save(f"{self.d}/tiles/tiles_{nome}.png", optimize=True)


def grava_quadros(arg):
    """PNGs sem repetição, a ordem com as durações e uma prévia em GIF."""
    out, pasta, nome = arg
    pk = Pacote(out, pasta)
    d = f"{out}/{pasta}/quadros/{nome}"
    os.makedirs(d)
    cenas = [(t, n, im, c.copy()) for t, n, im, c in pk.clipe(nome)]
    cheio = np.any([im > 0 for _, _, im, _ in cenas], axis=0)
    ys, xs = np.nonzero(cheio.any(1))[0], np.nonzero(cheio.any(0))[0]
    x0, y0, x1, y1 = int(xs[0]), int(ys[0]), int(xs[-1]) + 1, int(ys[-1]) + 1
    vistos, ordem, prontos = {}, [], []
    for t, dura, im, cores in cenas:
        im = im[y0:y1, x0:x1]
        c = rgb(cores[im]) * (im > 0)[..., None]
        k = c.tobytes() + (im > 0).tobytes()
        if k not in vistos:
            vistos[k] = len(vistos)
            salva(im, cores, f"{d}/{vistos[k]:04}.png")
            prontos.append(np.where((im > 0)[..., None], c, np.uint8((56, 60, 72))))
        if ordem and ordem[-1][1] == vistos[k]:
            ordem[-1][2] += dura
        else:
            ordem.append([t, vistos[k], dura])
    with open(f"{d}.csv", "w") as f:
        f.write("quadro,imagem,dura\n" + "".join("%d,%04d,%d\n" % tuple(o) for o in ordem))
    # prévia a 1/30 s: o GIF não chega a 59 Hz
    z = 1 if x1 - x0 > 160 else 2
    seq = np.repeat([o[1] for o in ordem], [o[2] for o in ordem])[::2]
    qs, ds, ant = [], [], 0.0
    for i, s in enumerate(seq):
        fim = round((i + 1) * 200 / FPS)
        if i and s == seq[i - 1]:
            ds[-1] += (fim - ant) * 10
        else:
            qs.append(Image.fromarray(prontos[s].astype(np.uint8)).resize(((x1 - x0) * z, (y1 - y0) * z), 0))
            ds.append((fim - ant) * 10)
        ant = fim
    qs[0].save(f"{out}/{pasta}/previa_{nome}.gif", save_all=True, append_images=qs[1:], duration=ds, loop=0)
    j = json.load(open(f"{out}/{pasta}/animacao/{nome}.json"))
    j["janela"] = [x0, y0, x1 - x0, y1 - y0]
    grava_json(f"{out}/{pasta}/animacao/{nome}.json", j)
    return pasta, nome, len(vistos), len(ordem), x1 - x0, y1 - y0


def visao_geral(out, mais_tempo=False):
    """Uma imagem por clipe (a de mais pixels opacos ou a que fica mais tempo), para achar as coisas."""
    from PIL import ImageDraw
    ims, W, x, y, h = [], 1000, 4, 4, 0
    for pasta, nome, *_ in CLIPES:
        fs = sorted(os.listdir(f"{out}/{pasta}/quadros/{nome}"))
        g = [Image.open(f"{out}/{pasta}/quadros/{nome}/{f}").convert("RGBA") for f in fs]
        if mais_tempo:
            n = [0] * len(g)
            for l in open(f"{out}/{pasta}/quadros/{nome}.csv").read().split()[1:]:
                _, i, d = map(int, l.split(","))
                n[i] += d
            # sem os quadros vazios, os clarões e os quase vazios: contam as que têm mais cores
            rico = [len(i.getcolors(1 << 16)) for i in g]
            ims.append((f"{pasta}/{nome}", g[max(range(len(g)), key=lambda i: (rico[i] >= max(rico) * .7, n[i]))]))
            continue
        if nome in ("completa", "fundo"):       # a tela inteira: o quadro 40, com o letreiro parado
            i = [l.split(",") for l in open(f"{out}/{pasta}/quadros/{nome}.csv").read().split()[1:]]
            ims.append((f"{pasta}/{nome}", g[int([x[1] for x in i if int(x[0]) <= 40][-1])]))
            continue
        ims.append((f"{pasta}/{nome}", max(g, key=lambda i: (np.array(i)[..., 3] > 0).sum() * 1000 +
                                           len(i.getcolors(1 << 16)))))
    pos = []
    for t, i in ims:
        w = max(i.width, 6 * len(t)) + 8
        if x + w > W:
            x, y, h = 4, y + h + 18, 0
        pos.append((x, y))
        x, h = x + w, max(h, i.height)
    o = Image.new("RGB", (W, y + h + 20), (56, 60, 72))
    d = ImageDraw.Draw(o)
    for (t, i), (x, y) in zip(ims, pos):
        d.text((x, y), t, fill=(255, 230, 120), font_size=10)
        o.paste(i, (x, y + 13), i)
    o.save(f"{out}/visao_geral.png", optimize=True)


def codigo(caminho, out, pastas):
    d = json.load(open(caminho))
    por = {}
    for a, v in d.items():
        for p in CODIGO.get(v["grupo"], (v["grupo"],)):
            por.setdefault(p, []).append((a, v))
    for p, rs in por.items():
        os.makedirs(f"{out}/{p}/codigo", exist_ok=True)
        txt = lambda x: x if isinstance(x, str) else "\n".join(x)
        with open(f"{out}/{p}/codigo/{p}.asm", "w") as f:
            f.write("; KOF'98 (68000), rotinas de %s. A5 = $108000, A4 = objeto.\n" % p)
            f.write("\n\n".join(txt(v["asm"]).strip("\n") for _, v in rs) + "\n")
        with open(f"{out}/{p}/codigo/{p}.c", "w") as f:
            f.write("/* C do Ghidra para as rotinas de %s; na dúvida, vale o .asm. */\n" % p)
            f.write("\n\n".join(txt(v["c"]).strip("\n") for _, v in rs if v["c"]) + "\n")
    return {p: len(rs) for p, rs in por.items()}


def extrai(zipf, prog, base, cod, out):
    import hud_rom
    R, A = Roms(zipf), Acoes(prog)
    os.makedirs(out, exist_ok=True)
    for p in {c[0] for c in CLIPES} | {"motor", "good", "special_rush"}:
        shutil.rmtree(f"{out}/{p}", ignore_errors=True)
    os.makedirs(f"{out}/motor")
    R.lo.tofile(f"{out}/motor/000-lo.lo")
    caps, pastas = {}, {}
    for pasta, nome, captura, ini, fim, rets, acts, desc in CLIPES:
        if captura not in caps:
            caps[captura] = Captura(base, captura)
        if pasta not in pastas:
            pastas[pasta] = Pasta(out, pasta, R, A)
        pastas[pasta].clipe(caps[captura], nome, ini, fim, rets, acts, desc, captura)
    for p in ("good", "special_rush"):
        pastas[p] = Pasta(out, p, R, A)
    hud_rom.estaticos(out, pastas, R, A, caps)
    for p in pastas.values():
        p.fecha()
    print("código:", codigo(cod, out, pastas))
    with Pool() as pool:
        for r in pool.imap(grava_quadros, [(out, c[0], c[1]) for c in CLIPES]):
            print("%-22s %-22s %4d imagens %4d trocas  %dx%d" % r, flush=True)
    visao_geral(out)


# ------------------------------------------------------------- conferência
def confere_um(arg):
    base, out, pasta, nome = arg
    pk = Pacote(out, pasta)
    j = json.load(open(f"{pk.d}/animacao/{nome}.json"))
    cap, ini = Captura(base, j["captura"]), j["inicio"]
    x0, y0, w, h = j["janela"]
    ordem = [list(map(int, l.split(","))) for l in open(f"{pk.d}/quadros/{nome}.csv").readlines()[1:]]
    png = {t + k: i for t, i, n in ordem for k in range(n)}
    R = confere_um.R
    alvo = {c for c in pk.crom}
    tem = lambda t: bool(R.tile(t).any())
    n = ruins = feixe = vistos = cobertos = 0
    ant, foto, bom = None, None, False          # quadro anterior: modelo, foto, conferiu?
    for t, dura, im, cores in pk.clipe(nome):
        c = rgb(cores[im])
        for k in range(t, t + dura):
            f = ini + k
            n += 1
            P = np.array(Image.open(f"{pk.d}/quadros/{nome}/{png[k]:04}.png").convert("RGBA"))
            m = im > 0
            ok = (P[..., 3] > 0).sum() == m.sum() and ((P[..., 3] > 0) == m[y0:y0 + h, x0:x0 + w]).all()
            if not m.any():
                ruins += not ok
                ant, foto, bom = (c, m), None, True
                continue
            # o que o chip desenha depois do elemento cobre o elemento
            cobre = np.zeros((224, 320), np.uint16)
            if pk.crom:
                ts = cap.tiras(f)
                g = escolhe(ts, alvo, tem, R.lo)
                meus = {s["n"] for x in g for s in x}
                pinta_tiras(cobre, [s for s in ts if s["n"] > min(meus, default=999)], R.tile, R.lo)
                if any("cor_de_fundo" in q for q in j["trechos"]):
                    cobre[cobre == 0] = 4095
                m2 = cobre == im
                ww = cap.v[f][0x7000:0x7500].reshape(40, 32)[:, 2:30].T.astype(int)
                fx = R.fix[ww & 0xFFF].transpose(0, 2, 1, 3).reshape(224, 320) > 0
                fe = np.zeros((224, 320), bool)          # fix do próprio elemento
                meu = np.repeat(np.repeat((ww >> 12) * 16, 8, 0), 8, 1) + \
                    R.fix[ww & 0xFFF].transpose(0, 2, 1, 3).reshape(224, 320)
                fe = fx & (meu == im) & (im < 256)
                v = m & ((m2 & ~fx) | fe)
            else:
                v = m
            s = np.array(Image.open(f"{cap.snap}/{f:04}.png").convert("RGB"))
            ok &= not (P[..., :3] != c[y0:y0 + h, x0:x0 + w])[m[y0:y0 + h, x0:x0 + w]].any()
            d = (s != c).any(-1) & v
            if d.any():
                # escrita na VRAM com o feixe passando: ali a foto ainda tem o quadro anterior
                if ant and not ((s != ant[0]).any(-1) & ant[1] & d).any() or \
                        bom and foto is not None and not (s != foto)[d].any():
                    feixe += 1
                else:
                    ok = False
            ruins += not ok
            ant, foto, bom = (c, m), s, not d.any()
            vistos += int(v.sum())
            cobertos += int((m & ~v).sum())
    return pasta, nome, n, ruins, feixe, vistos, cobertos


def prepara(zipf):
    confere_um.R = Roms(zipf)


def confere(base, out, zipf="kof98.zip"):
    ruim = total = 0
    with Pool(8, prepara, (zipf,)) as pool:
        for r in pool.imap(confere_um, [(base, out, c[0], c[1]) for c in CLIPES]):
            total += r[2]
            print("%-22s %-22s %4d quadros, %d diferentes, %d trocados a meio da varredura; %d pixels comparados, %d cobertos" % r, flush=True)
            ruim += r[3]
    print(total, "quadros comparados,", ruim, "diferentes")
    return not ruim


if __name__ == "__main__":
    if sys.argv[1] == "extrai":
        extrai(*sys.argv[2:7])
    else:
        sys.exit(not confere(*sys.argv[2:5]))
