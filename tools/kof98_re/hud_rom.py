"""Partes do HUD que a ROM guarda prontas e a captura não mostra por inteiro:
nomes e retratos de todos os lutadores, dígitos, avisos, painéis e tabelas das
barras. Usado por hud_extract.py; cada assunto ganha uma pasta rom/.
"""
import os

import numpy as np

from dispatch import CHARS

# cor de referência dos sprites: pasta -> [(ações, captura, quadro)]
REF = {
    "the_king_of_fighters": [(range(0xF4, 0xF8), "kof", 140)],
    "round": [(range(0xC0, 0xC1), "round1", 500), (range(0xCE, 0xD7), "round1", 500), ([0xD7], "final", 500)],
    "ready_go": [(range(0xAD, 0xB2), "tempo", 1150), ([0xB7, 0xB8], "tempo", 1200)],
    "ko": [([0xBC, 0xBD], "t2", 240), ([0xBE, 0xBF], "t2", 296)],
    "perfect": [([0xCC], "tempo", 720)],
    "winner": [([0xB2, 0xB3, 0xB4, 0xB5, 0xB6, 0x0D], "t2", 322), ([0x0C], "t2", 360), ([0xCB], "t2", 402)],
    "time_over": [([0xC9, 0xCA], "tempo", 440)],
    "draw_game": [([0xC7, 0xC8], "empate", 880)],
    "here_comes_challenger": [([0x15C, 0x15D], "desafio", 3070)],
}
EXTRAS = ("yashiro_orochi", "shermie_orochi", "chris_orochi", "omega_rugal")
AVISOS = {"guard_crush": 0x1AA7C, "counter": 0x1AAC0, "critical_hit": 0x1AB04, "counter_critical": 0x1AB48}
PAL, BANCO = 0x2D77F0, 2                        # paletas dos lutadores, 32 bytes cada, banco 2


BASE = (("p1", 0xB6970), ("p2", 0xB6F2E))


def barra_de_vida(p, lado, vida, dano, extra):
    """O que vida_barra ($034294) escreve na linha 4 da fix: 14 palavras.

    vida = +$138 (0-103), dano = +$13A (a parte que ainda vai sumir), extra = +$1D5.
    A linha 5 leva os mesmos tiles + $10.
    """
    def cor(a):
        return a & 15 | (0x70, 0x90)[lado] if extra and vida <= 16 else a
    t = 104 if vida + dano < 0 else min(vida + dano, 103)
    a = BASE[lado][1] + 14 * t
    corpo = [cor(p.b(a)) << 8 | p.b(a + 1 + k) for k in range(13)]
    if vida > 0:
        d = vida - 1 >> 3
        x, a = (0, 0xB7588) if lado else (p.b(0x344E8 + d), p.l(0xB74EC + 4 * d))
        for k in range(d + 1):
            corpo[x + k] = cor(p.b(a)) << 8 | p.b(a + 1 + k)
        r = vida + 1 & 7
        if vida != 103 and r:
            x = p.b((0x344E8, 0x344F5)[lado] + (vida + 1 >> 3))
            corpo[x] = cor((0x6B, 0x8C)[lado]) << 8 | p.b(
                p.l(0x3450A + 4 * (r - 1)) + min(dano, p.b(0x34502 + r - 1)))
    ponta = cor((0x6B, 0x8C)[lado]) << 8 | 0x4D
    return corpo + [ponta] if lado else [ponta] + corpo


def estaticos(out, pastas, R, A, caps):
    from hud_extract import grava_json, pinta_mapa, salva
    p = A.s.p
    cores = np.array(caps["t2"].p[20]).copy()   # linhas 0-15 da fix numa luta

    def fixo(pasta, nome, palavras, end, **mais):
        """Grava um mapa da fix (linhas de palavras ou None) em PNG e devolve o JSON."""
        P = pastas[pasta]
        linhas = [" ".join("...." if w is None else "%04X" % w for w in l) for l in palavras]
        P.fix.update(w & 0xFFF for l in palavras for w in l if w is not None and R.fix[w & 0xFFF].any())
        im = np.zeros((8 * len(palavras), 8 * max(map(len, palavras))), np.uint16)
        pinta_mapa(im, dict(x=0, y=0, linhas=linhas), R.fix)
        f = f"{out}/{pasta}/rom/{nome}.png"
        os.makedirs(os.path.dirname(f), exist_ok=True)
        salva(im, cores, f)
        return dict(endereco="%06X" % end, linhas=linhas, **mais)

    def texto(a, base=None, grande=False):
        """Registro [posição][atributo][letras, 0D 0A = nova linha, FF = fim]."""
        at = p.b(a + 2)
        at = at << 8 if base is None else base << 12 | (at & 15) << 8
        ls, s, k = [[]], "", a + 3
        while p.b(k) != 0xFF:
            c = p.b(k)
            k += 1
            if c == 13 and p.b(k) == 10:
                k += 1
                ls.append([])
                s += "\n"
                continue
            ls[-1].append(at | c)
            s += chr(c)
        if grande:
            ls = [x for l in ls for x in (l, [w + 0x100 for w in l])]
        n = max(map(len, ls))
        return [l + [None] * (n - len(l)) for l in ls], s, k + 1

    # ---- nomes e retratos
    N, j = "nomes_e_retratos", {}
    for c, nome in enumerate(CHARS):
        d = j[nome] = {}
        for lado, tab, vs, eq, pal in (("p1", 0xB3E46, 0xB48CA, 0xB7C8C, 2), ("p2", 0xB3E46, 0xB455C, 0xB7CD8, 3)):
            a = p.l(tab + 4 * c)
            m, s, _ = texto(a, pal)
            d[f"nome_{lado}"] = fixo(N, f"nome_{lado}/{nome}", m, a, texto=s)
            a = p.l(vs + 4 * c)
            m, s, _ = texto(a, pal, True)
            d[f"vs_{lado}"] = fixo("vs", f"nome_{lado}/{nome}", m, a, texto=s)
            a = eq + p.w(eq + 2 * c)
            at, l, k = p.b(a) << 8, [], a + 1
            while p.b(k) != 0xFF:
                l.append(at | p.b(k))
                k += 1
            d[f"equipe_{lado}"] = fixo(N, f"equipe_{lado}/{nome}", [l], a)
            fixo(N, f"equipe_{lado}_derrotado/{nome}", [[w & 0xFFF | 0xB000 for w in l]], a)
    grava_json(f"{out}/{N}/rom/nomes.json", {c: {k: v for k, v in d.items() if k[:2] != "vs"} for c, d in j.items()})
    grava_json(f"{out}/vs/rom/nomes.json", {c: {k: v for k, v in d.items() if k[:2] == "vs"} for c, d in j.items()})

    def sprite(spr, linha):
        """Desenha um sprite da ROM; linha(paleta da peça) -> linha de cor."""
        ps = [(dx, dy, fl, linha(pal), m) for dx, dy, fl, pal, m in A.sprite(spr)]
        x0, y0 = min(q[0] for q in ps), min(q[1] for q in ps)
        x1 = max(q[0] + 16 * len(q[4]) for q in ps)
        y1 = max(q[1] + 16 * len(q[4][0]) for q in ps)
        im, ts = np.zeros((y1 - y0, x1 - x0), np.uint16), set()
        for dx, dy, fl, l, m in reversed(ps):
            if fl:
                raise ValueError("sprite espelhado")
            for x, col in enumerate(m):
                for y, t in enumerate(col):
                    if t is not None and R.tile(t).any():
                        ts.add(t)
                        q = R.tile(t).astype(np.uint16)
                        v = im[dy - y0 + 16 * y:dy - y0 + 16 * y + 16, dx - x0 + 16 * x:dx - x0 + 16 * x + 16]
                        v[:] = np.where(q, l * 16 + q, v)
        ys, xs = np.nonzero(im.any(1))[0], np.nonzero(im.any(0))[0]
        return im[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], ts

    j = {}
    for i in range(42):
        spr = A.a.get(0x28, 0x67 + i)["frames"][0]["sprite"]
        nome = CHARS[i] if i < len(CHARS) else EXTRAS[i - len(CHARS)]
        idp = 0x107 + 0x40 * i
        im, ts = sprite(spr, lambda pal: 1)
        pastas[N].crom.update(ts)
        c = np.zeros(4096, np.uint16)
        c[16:32] = [p.w(PAL + 32 * idp + 2 * k, BANCO) for k in range(16)]
        for lado, fundo in (("p1", 0x100F), ("p2", 0x4F00)):
            c[16 + 13] = fundo
            os.makedirs(f"{out}/{N}/rom/retrato_{lado}", exist_ok=True)
            salva(im if lado == "p1" else im[:, ::-1], c, f"{out}/{N}/rom/retrato_{lado}/{nome}.png")
        j[nome] = dict(acao="%03X" % (0x67 + i), sprite="%03X" % spr, paleta_rom="%d:%03X" % (BANCO, idp),
                       cores=["%04X" % v for v in c[16:32]])
    grava_json(f"{out}/{N}/rom/retratos.json", j)

    # ---- sprites dos letreiros, com a cor da luta
    for pasta, refs in REF.items():
        P = pastas[pasta]
        for acts, cap, q in refs:
            linha = {t[0]: t[1] for s in caps[cap].tiras(q) for t in s["tiles"]}
            por = {}
            for a in acts:
                for f in A.a.get(0x28, a)["frames"]:
                    for *_, pal, m in A.sprite(f["sprite"]):
                        por.update({pal: linha[t] for c in m for t in c if t in linha})
            for a in acts:
                fr = A.a.get(0x28, a)["frames"]
                for spr in dict.fromkeys(f["sprite"] for f in fr):
                    im, ts = sprite(spr, lambda pal: por.get(pal, next(iter(por.values()))))
                    P.crom.update(ts)
                    os.makedirs(f"{out}/{pasta}/rom", exist_ok=True)
                    salva(im, np.array(caps[cap].p[q]), f"{out}/{pasta}/rom/acao_{a:03X}_sprite_{spr:03X}.png")

    # ---- relógio
    j = {}
    for q, t in (("dezena", 0x307BC), ("unidade", 0x307C6)):
        for n in range(10):
            b = p.b(t + n)
            for cor, at in (("normal", 0xE800), ("alerta", 0x0800)):
                m = [[at | b + 16 * y + x for x in (0, 1)] for y in range(4)]
                j[f"{q}_{n}_{cor}"] = fixo("relogio", f"{q}_{cor}/{n}", m, t + n)
    m, _, _ = texto(0x307D0)
    j["infinito"] = fixo("relogio", "infinito", m, 0x307D0)
    grava_json(f"{out}/relogio/rom/mapas.json", j)

    # ---- RUSH xx HITS
    j = dict(texto=fixo("rush_hits", "rush_hits", [
        [None if not p.b(a + k) else 0x1600 | p.b(a + k) for k in range(11)] for a in (0x1A76A, 0x1A776)], 0x1A76A))
    for n in range(10):
        a = 0x1A782 + 6 * n
        j[f"digito_{n}"] = fixo("rush_hits", f"digito_{n}",
                                [[0x1600 | p.b(a + 2 * y + x) for x in (0, 1)] for y in range(3)], a)
    grava_json(f"{out}/rush_hits/rom/mapas.json", j)

    # ---- avisos laterais e textos que não aparecem em luta comum
    for pasta, a in AVISOS.items():
        w, h = p.b(a) + 1, p.b(a + 1) + 1
        m = [[p.w(a + 2 + 2 * (y * w + x)) for x in range(w)] for y in range(h)]
        grava_json(f"{out}/{pasta}/rom/mapa.json", fixo(pasta, pasta, m, a))
    for pasta, a, s, x1, x2, y, dura in (("good", 0x1A84A, "GOOD!", 3, 32, 8, 32),
                                         ("special_rush", 0x1A91A, "SPECIAL RUSH!!", 23, 3, 14, 48)):
        assert bytes(p.b(a + k) for k in range(len(s))) == s.encode()
        m = fixo(pasta, pasta, [[0x0F00 | ord(c) for c in s]], a, coluna_p1=x1, coluna_p2=x2,
                 linha=y, dura=dura)
        grava_json(f"{out}/{pasta}/rom/mapa.json", m)

    # ---- painel do power (número do lutador da equipe + ADV ou EX)
    j = {}
    for lado, t, at in (("p1", 0x34B64, 0xD400), ("p2", 0x34B6C, 0xD500)):
        for modo in range(2):
            for n in range(4):
                a = p.l(p.l(t + 4 * modo) + 4 * n)
                if not 0x34C00 <= a < 0x35000:
                    continue
                m = [[at | p.b(a + 9 * y + 1 + x) for x in range(8)] for y in range(3)]
                k = "painel_%s_%s_%s" % (lado, ("adv", "ex")[modo], n or "sem_numero")
                j[k] = fixo("power", k, m, a)
    grava_json(f"{out}/power/rom/paineis.json", j)

    # ---- tabelas das barras, como estão na ROM
    grava_json(f"{out}/power/rom/tabelas_barra.json", dict(
        inicio="0B500A", fim="0B6970", bytes="".join("%02X" % p.b(a) for a in range(0xB500A, 0xB6970))))
    hx = lambda a, n: " ".join("%02X" % p.b(a + k) for k in range(n))
    j = dict(
        # base: [atributo][13 tiles] para cada vida + dano recente (0-103) e, no índice 104, vazia
        base={l: dict(endereco="%06X" % t, valores=[hx(t + 14 * v, 14) for v in range(105)]) for l, t in BASE},
        # parte cheia por (vida - 1) >> 3: [atributo][tiles]
        cheia=dict(p1=dict(endereco="0B74EC", valores=[hx(p.l(0xB74EC + 4 * k), k + 2) for k in range(13)]),
                   p2=dict(endereco="0B7588", valores=[hx(0xB7588, k + 2) for k in range(13)])),
        coluna=dict(p1=hx(0x344E8, 13), p2=hx(0x344F5, 13)),
        # tile da ponta por (vida + 1) & 7 (1-7) e por dano recente
        ponta=dict(endereco="03450A", valores=[hx(p.l(0x3450A + 4 * k), 8 - k) for k in range(7)]))
    for n, lado in enumerate(("p1", "p2")):
        for nome, dano in (("vida", 0), ("dano", 24)):
            for v in range(103, -1, -1):
                l = barra_de_vida(p, n, v, min(dano, 103 - v), 0)
                fixo("vida", f"{lado}_{nome}/{v:03}", [l, [w + 0x10 for w in l]], BASE[n][1])
    grava_json(f"{out}/vida/rom/barra.json", j)

    # ---- THE KING OF FIGHTERS: mapas por coluna, 2 palavras por tile, e a luz
    K, j, c = "the_king_of_fighters", {}, np.array(caps["kof"].p[98])
    os.makedirs(f"{out}/{K}/rom", exist_ok=True)
    tela = np.zeros((224, 320), np.uint16)
    for nome, a, W, H, x, y in (("fundo", 0xE1602, 20, 14, 0, 0),
                                ("the_king_of_1", 0xE12E2, 9, 7, 16, 16), ("the_king_of_2", 0xE13E2, 9, 7, 160, 16),
                                ("fighters_1", 0xE14E2, 9, 4, 16, 128), ("fighters_2", 0xE1572, 9, 4, 160, 128)):
        im, cols = np.zeros((16 * H, 16 * W), np.uint16), []
        for k in range(W):
            cols.append([])
            for r in range(H):
                t, at = p.w(a), p.w(a + 2)
                a += 4
                t |= (at & 0xF0) << 12
                lin = 0x80 if nome == "fundo" else at >> 8           # o jogo soma $F0 à paleta do fundo
                q = R.tile(t).astype(np.uint16)
                cols[-1].append("%05X:%02X:%d" % (t, lin, at & 3) if q.any() else None)
                if q.any():
                    pastas[K].crom.add(t)
                    q = q[:, ::-1] if at & 1 else q
                    q = q[::-1] if at & 2 else q
                    im[16 * r:16 * r + 16, 16 * k:16 * k + 16] = np.where(q, lin * 16 + q, 0)
        j[nome] = dict(endereco="%06X" % (a - 4 * W * H), x=x, y=y, colunas=cols)
        salva(im, c, f"{out}/{K}/rom/{nome}.png")
        if nome != "fundo":
            v = tela[y:y + 16 * H, x:x + 16 * W]
            v[:] = np.where(im, im, v)
    salva(tela, c, f"{out}/{K}/rom/logo.png")
    grava_json(f"{out}/{K}/rom/mapas.json", j)
    grava_json(f"{out}/{K}/rom/paletas_da_luz.json", dict(
        endereco="%06X" % (PAL + 32 * 0xE30), linha="80",
        paletas=[["%04X" % p.w(PAL + 32 * (0xE30 + n) + 2 * k, BANCO) for k in range(16)] for n in range(15)]))

    # ---- textos da linha de cima
    j = {}
    for a, n in ((0x34150, "challenger"), (0x34161, "beat_by")):
        m, s, _ = texto(a, 2)
        j[n] = fixo("pontuacao", n, m, a, texto=s)
    a = 0xB4DFA
    for i in range(5):
        m, s, b = texto(a, 2)
        if s.strip():
            n = s.strip().lower().replace("-", "_").replace(" ", "_")
            j[n] = fixo("pontuacao", n, m, a, texto=s)
        a = b
    grava_json(f"{out}/pontuacao/rom/textos.json", j)
