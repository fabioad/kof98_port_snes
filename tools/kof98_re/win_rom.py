"""O que a ROM guarda pronto para as telas de vitória: retratos e companheiros de
todos os lutadores em todas as cores, camadas de tiles, frases nos quatro
idiomas, textos e paletas. Usado por win_extract.py; cada tela ganha uma pasta
rom/.
"""
import os

import numpy as np

from dispatch import CHARS

W, C = "winner", "congratulations"
LUTADORES = [*CHARS, "yashiro_orochi", "shermie_orochi", "chris_orochi", "omega_rugal"]
PAL, BANCO = 0x2D77F0, 2                        # paletas de 32 bytes, banco 2
CORES = ("cor_1", "cor_2", "cor_3", "cor_4")    # valor de +$DA: botões A, B, C e D
FRASES = 0x29D690                               # um ponteiro por idioma ($1000CE), banco 0
IDIOMAS = ("japones", "ingles", None, "espanhol", "portugues")      # o 2 aponta para o mesmo inglês
# camada: tela, nome, mapa, colunas, linhas, linha de cor -> paleta da ROM (None = cor da captura), captura, quadro
CAMADAS = ((W, "clarao_1", 0xE7792, 20, 14, None, "p1", 25), (W, "clarao_2", 0xE7BF2, 20, 14, None, "p1", 80),
           (W, "fundo_verde", 0xE8052, 20, 14, {0x22: 0x22}, None, 0), (W, "fundo_p1", 0xE8052, 20, 14, {0x22: 0x1E}, None, 0),
           (W, "fundo_p2", 0xE8052, 20, 14, {0x22: 0x1F}, None, 0), (W, "painel", 0xE84B2, 19, 3, {0x24: 0x24}, None, 0),
           (C, "letreiro", 0xE6FD2, 19, 4, {0x48: 0x1C}, None, 0), (C, "degrade", 0xE6B72, 20, 14, None, "desafio_1", 300),
           (C, "winners", 0xE6772, 16, 16, None, "desafio_1", 300), (C, "quadro", 0xE7102, 10, 14, None, "desafio_1", 500))
# textos: tela, nome, endereço, tipo (letra de 16x16 ou de 8x16) e, se houver, a paleta que o código
# põe em $64FC(a5) no lugar da que vem no texto
TEXTOS = ((W, "bonus_p1", 0xBAF98, 16), (W, "bonus_p2", 0xBAFC8, 16),
          (C, "new_record", 0xBB00C, 16), (C, "time_p1", 0xBB046, 16, 2), (C, "time_p2", 0xBB046, 16, 3), (C, "your_time", 0xBB076, 8, 0xA),
          (C, "character", 0xBB086, 8, 0xA), (C, "your_name", 0xBB096, 8, 0xA), (C, "enter_your_name", 0xBB0A6, 8),
          (C, "another_survivor", 0xBB0CC, 16), (C, "another_start", 0xBB123, 16), (C, "another_colchetes", 0xBB142, 8), (C, "very_good", 0xBB0E4, 16), (C, "fight", 0xBB0F1, 16),
          (C, "you_are", 0xBB0FB, 16), (C, "a", 0xBB106, 16), (C, "marvelous", 0xBB10B, 16), (C, "player", 0xBB118, 16))
NUMEROS = "0123456789'\""
GAME_OVER = range(0x1BE, 0x1C5)                 # G A M E O V R, ações do char $28


def estaticos(out, pastas, R, A, caps):
    from hud_extract import grava_json, pinta_mapa, salva
    p = A.s.p
    for t in (W, C):
        os.makedirs(f"{out}/{t}/rom")

    def cor(idp):
        return [p.w(PAL + 32 * idp + 2 * k, BANCO) for k in range(16)]

    def paletas(d):
        c = np.zeros(4096, np.uint16)
        for l, idp in d.items():
            c[l * 16:l * 16 + 16] = cor(idp)
        return c

    def hexa(c):
        return ["%04X" % v for v in c]

    def pasta(f):
        os.makedirs(os.path.dirname(f), exist_ok=True)
        return f

    def fixo(tela, nome, palavras, cores, **mais):
        """Mapa da fix (linhas de palavras ou None) em PNG; devolve o JSON."""
        n = max(map(len, palavras))
        palavras = [list(l) + [None] * (n - len(l)) for l in palavras]
        linhas = [" ".join("...." if w is None else "%04X" % w for w in l) for l in palavras]
        pastas[tela].fix.update(w & 0xFFF for l in palavras for w in l if w is not None and R.fix[w & 0xFFF].any())
        im = np.zeros((8 * len(palavras), 8 * n), np.uint16)
        pinta_mapa(im, dict(x=0, y=0, linhas=linhas), R.fix)
        salva(im, cores, pasta(f"{out}/{tela}/rom/{nome}.png"))
        return dict(linhas=linhas, **mais)

    def camada(tela, nome, a, w, h, c):
        """Mapa por coluna, 2 palavras por tile, como camada_envia_tiles."""
        im, cols, ini = np.zeros((16 * h, 16 * w), np.uint16), [], a
        for k in range(w):
            cols.append([])
            for r in range(h):
                t, at = p.w(a), p.w(a + 2)
                a += 4
                t |= (at & 0xF0) << 12
                q = R.tile(t).astype(np.uint16)
                cols[-1].append("%05X:%02X:%d" % (t, at >> 8, at & 3) if q.any() else None)
                if q.any():
                    pastas[tela].crom.add(t)
                    q = q[:, ::-1] if at & 1 else q
                    q = q[::-1] if at & 2 else q
                    im[16 * r:16 * r + 16, 16 * k:16 * k + 16] = np.where(q, (at >> 8) * 16 + q, 0)
        if c is not None:
            salva(im, c, pasta(f"{out}/{tela}/rom/{nome}.png"))
        return im, dict(endereco="%06X" % ini, colunas=cols)

    def sprite(tela, spr, linha=lambda pal: 1):
        """Desenha um sprite; linha(paleta da peça) -> linha de cor. Devolve (imagem, x, y)."""
        ps = A.sprite(spr)
        x0, y0 = min(q[0] for q in ps), min(q[1] for q in ps)
        x1, y1 = max(q[0] + 16 * len(q[4]) for q in ps), max(q[1] + 16 * len(q[4][0]) for q in ps)
        im = np.zeros((y1 - y0, x1 - x0), np.uint16)
        for dx, dy, fl, pal, m in reversed(ps):
            if fl:
                raise ValueError("sprite espelhado")
            for x, col in enumerate(m):
                for y, t in enumerate(col):
                    if t is not None and R.tile(t).any():
                        pastas[tela].crom.add(t)
                        q = R.tile(t).astype(np.uint16)
                        v = im[dy - y0 + 16 * y:dy - y0 + 16 * y + 16, dx - x0 + 16 * x:dx - x0 + 16 * x + 16]
                        v[:] = np.where(q, linha(pal) * 16 + q, v)
        ys, xs = np.nonzero(im.any(1))[0], np.nonzero(im.any(0))[0]
        return im[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], x0 + int(xs[0]), y0 + int(ys[0])

    # ---- retratos do vencedor (camada, 16 paletas a partir da linha $10) e companheiros (ação $F8 + n)
    ret, com = {}, {}
    for n, nome in enumerate(LUTADORES):
        a, larg, dx = p.l(0xE85A2 + 4 * n), p.w(0x8F39E + 2 * n) + 1, p.sw(0x8F34A + 2 * n)
        ids = [p.w(0x4A1A + 8 * n + 2 * k) for k in range(4)]
        im, j = camada(W, "", a, larg, 14, None)
        usa = sorted({int(v) >> 4 for v in np.unique(im) if v})
        for cn, i in zip(CORES, ids):
            salva(im, paletas({l: i + l - 0x10 for l in usa}), pasta(f"{out}/{W}/rom/retratos/{cn}/{nome}.png"))
        ret[nome] = dict(numero="%02X" % n, largura=16 * larg, x_parado=-dx, **j,
                         cores={cn: {"%02X" % l: dict(paleta_rom="%d:%03X" % (BANCO, i + l - 0x10), cores=hexa(cor(i + l - 0x10)))
                                     for l in usa} for cn, i in zip(CORES, ids)})
        spr = A.a.get(0x28, 0xF8 + n)["frames"][0]["sprite"]
        im, x, y = sprite(W, spr, lambda pal: pal)      # peças nas linhas $F0 e $F1
        usa = sorted({int(v) >> 4 for v in np.unique(im) if v})
        if not set(usa) <= {0xF0, 0xF1}:
            raise ValueError("companheiro com paleta inesperada")
        com[nome] = dict(numero="%02X" % n, acao="%03X" % (0xF8 + n), sprite="%03X" % spr, x=x, y=y, cores={})
        for cn, i in zip(CORES, ids):
            c, com[nome]["cores"][cn] = np.zeros(4096, np.uint16), {}
            for l in usa:
                c[l * 16 + 1:l * 16 + 16] = [escurece(v, 6) for v in cor(i + l - 0xF0)[1:]]
                com[nome]["cores"][cn]["%02X" % l] = dict(paleta_rom="%d:%03X" % (BANCO, i + l - 0xF0), cores=hexa(cor(i + l - 0xF0)),
                                                          na_tela=hexa(c[l * 16:l * 16 + 16]))
            salva(im, c, pasta(f"{out}/{W}/rom/companheiros/{cn}/{nome}.png"))
    grava_json(f"{out}/{W}/rom/retratos.json", ret)
    grava_json(f"{out}/{W}/rom/companheiros.json", com)

    # ---- camadas
    js = {W: {}, C: {}}
    for tela, nome, a, w, h, ids, cap, q in CAMADAS:
        _, j = camada(tela, nome, a, w, h, paletas(ids) if ids else np.array(caps[cap].p[q]))
        j["cor"] = {"%02X" % l: "%d:%03X" % (BANCO, i) for l, i in ids.items()} if ids else f"captura {cap}, quadro {q}"
        js[tela][nome] = j
    for t in js:
        grava_json(f"{out}/{t}/rom/camadas.json", js[t])

    # ---- textos: letras de 16x16 (2x2 tiles, passo $100 para baixo e $200 para o lado) e de 8x16
    def texto(a):
        """[(endereço na VRAM, atributo, letras)]; FE = outro registro, FF = fim."""
        r = []
        while True:
            pos, at, a, s = p.w(a), p.b(a + 2), a + 3, []
            while p.b(a) not in (0xFE, 0xFF):
                s.append(p.b(a))
                a += 1
            r.append((pos, at, s))
            a += 1
            if p.b(a - 1) == 0xFF:
                return r

    def letra(c, at, tipo):
        if tipo == 16:
            b = (at & 0xF0) << 8 | 0x400 | c
            return [[b, b + 0x200], [b + 0x100, b + 0x300]]
        b = at << 8 | c
        return [[b], [b + 0x100]]

    def escreve(s, at, tipo):
        g = [letra(c, at, tipo) for c in s]
        return [[w for x in g for w in x[l]] for l in (0, 1)]

    cor_fix = {W: np.array(caps["cpu"].p[400]), C: np.array(caps["desafio_1"].p[600])}
    js = {W: {}, C: {}}
    for tela, nome, a, tipo, *troca in TEXTOS:
        rs = texto(a)
        for i, (pos, at, s) in enumerate(rs):
            k = nome + (f"_{i + 1}" if len(rs) > 1 else "")
            at = troca[0] << 4 | at & 15 if troca else at
            js[tela][k] = fixo(tela, f"textos/{k}", escreve(s, at, tipo), cor_fix[tela], endereco="%06X" % a,
                               texto="".join(map(chr, s)), coluna=(pos - 0x7002) // 32, linha=(pos - 0x7002) % 32)
    for tela, at, nome in ((W, 0xA0, "numeros"), (W, 0x20, "numeros_score_p1"), (W, 0x30, "numeros_score_p2"), (C, 0xA0, "numeros")):
        js[tela][nome] = fixo(tela, f"textos/{nome}", escreve(map(ord, NUMEROS), at, 16), cor_fix[tela], texto=NUMEROS)
    for t in js:
        grava_json(f"{out}/{t}/rom/textos.json", js[t])

    # ---- GAME OVER, letra por letra, na cor em que para
    c, j, pal = np.zeros(4096, np.uint16), {}, caps["desafio_1"].p[1040]
    c[16:32] = pal[0x4C * 16:0x4C * 16 + 16]
    for ac, l in zip(GAME_OVER, "gameovr"):
        spr = A.a.get(0x28, ac)["frames"][0]["sprite"]
        im, x, y = sprite(C, spr)
        salva(im, c, pasta(f"{out}/{C}/rom/game_over/{l}.png"))
        j[l] = dict(acao="%03X" % ac, sprite="%03X" % spr, x=x, y=y)
    grava_json(f"{out}/{C}/rom/game_over.json", j)

    # ---- frases
    c = np.zeros(4096, np.uint16)
    c[0xF0:0x100] = cor(0x0F)
    os.makedirs(f"{out}/{W}/rom/frases")
    for i, idioma in enumerate(IDIOMAS):
        if not idioma:
            continue
        t, j = p.l(FRASES + 4 * i, 0), {}
        for n in range(209 if i == 0 else 39):
            a = ini = t + p.w(t + 2 * n, 0)
            nome = "%03d" % n if i == 0 else LUTADORES[n] if n < 38 else "38"
            ls = [[]]
            while True:
                v = p.w(a, 0) if i == 0 else p.b(a, 0)
                a += 2 if i == 0 else 1
                if v == (0xFFFF if i == 0 else 0xFF):
                    break
                if v == (0xFFFE if i == 0 else 0xFE):
                    raise ValueError("frase com mais de uma página")
                if v == 13:
                    ls.append([])
                else:
                    ls[-1].append(v)
            if i:                               # letra de 8x16 na fix
                f = [l for s in ls for l in ([0xFD00 | x for x in s], [0xFE00 | x for x in s])]
                m = fixo(W, f"frases/{idioma}/{nome}", f, c)
                j[nome] = dict(endereco="%06X" % ini, texto=["".join(map(chr, s)) for s in ls], linhas=m["linhas"])
                continue
            im = np.zeros((16 * len(ls), 16 * max(map(len, ls))), np.uint16)
            for r, s in enumerate(ls):          # um sprite de 16x16 por letra
                for k, x in enumerate(s):
                    q = R.tile(x).astype(np.uint16)
                    if q.any():
                        pastas[W].crom.add(x)
                    im[16 * r:16 * r + 16, 16 * k:16 * k + 16] = np.where(q, 0xF0 + q, 0)
            salva(im, c, pasta(f"{out}/{W}/rom/frases/{idioma}/{nome}.png"))
            j[nome] = dict(endereco="%06X" % ini, tiles=[" ".join("%05X" % x for x in s) for s in ls])
        grava_json(f"{out}/{W}/rom/frases/{idioma}.json", j)
    # quem fala o quê em japonês: frase própria contra um time rival, ou uma das quatro ao acaso
    esc = {}
    for n in range(38):
        a = 0x8EB8A + p.w(0x8EB8A + 2 * n)
        esc[LUTADORES[n]] = dict(ao_acaso=["%03d" % p.b(0x8EE5C + 4 * n + k) for k in range(4)],
                                 contra_o_time={"%02X" % t: "%03d" % p.b(a + t) for t in range(17) if p.b(a + t) != 0xFF})
    times = {}
    for t in range(17):
        ns = [p.b(0x28BF8 + 3 * t + k) for k in range(3)]
        times["%02X" % t] = [LUTADORES[n] if n < 38 else None for n in ns]
    grava_json(f"{out}/{W}/rom/frases/japones_quem_fala.json", dict(times=times, lutadores=esc))
    # as duas faces da letra de 8x16, na ordem dos códigos $20 a $7F
    fixo(W, "frases/letra_8x16", [[b | x for x in range(l, l + 32)] for l in (0x20, 0x40, 0x60) for b in (0xFD00, 0xFE00)], c)

    # ---- paletas soltas
    grava_json(f"{out}/{W}/rom/paletas.json", {
        nome: dict(linha="%02X" % l, paleta_rom="%d:%03X" % (BANCO, i), cores=hexa(cor(i)))
        for nome, l, i in (("fundo_verde", 0x22, 0x22), ("fundo_p1", 0x22, 0x1E), ("fundo_p2", 0x22, 0x1F),
                           ("painel", 0x24, 0x24), ("frase", 0x0F, 0x0F), ("clarao_1", 0x20, 0xFE), ("clarao_2", 0x21, 0xFE))})


def escurece(v, n):
    """Tira n (0 a 31) de cada componente, como paleta_desconta_rgb.
    Palavra: 4 bits altos de R, G e B em 11-0; os bits baixos em 14, 13 e 12."""
    r = 0
    for alto, baixo in ((8, 14), (4, 13), (0, 12)):
        x = max(((v >> alto & 15) << 1 | v >> baixo & 1) - n, 0)
        r |= x >> 1 << alto | (x & 1) << baixo
    return r | v & 0x8000
