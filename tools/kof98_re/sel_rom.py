"""O que a ROM guarda pronto para a seleção de lutadores e a ORDER SELECT:
retratos de todos os lutadores em todas as cores, nomes, grade, camadas de
tiles, letreiros, dígitos e cenários. Usado por sel_extract.py; cada tela
ganha uma pasta rom/.
"""
import os

import numpy as np

from dispatch import CHARS

S, O = "select_players", "order_select"
EXTRAS = ("yashiro_orochi", "shermie_orochi", "chris_orochi", "omega_rugal")
LUTADORES = [*CHARS, *EXTRAS]
PAL, BANCO = 0x2D77F0, 2                        # paletas de 32 bytes, banco 2
CORES = ("cor_1", "cor_2", "cor_3", "cor_4")    # valor de +$7 da escolha: botões A, B, C e D
# paletas que o jogo carrega para as telas: (lista na ROM, tela)
LISTAS = ((0x29FCA, S), (0xB3C2A, S), (0xB3C30, S), (0x2AFE8, O), (0xB3C42, O), (0x2B79C, O), (0x2B7A2, O),
          (0xB3C7E, O))
# camada: (tela, nome, mapa, colunas, linhas, 1º sprite, captura, quadro para a cor), como em camada_cria
CAMADA = ((S, "fundo", 0xE1F62, 20, 14, 1, "duplas", 2200), (S, "letras_kof", 0xE1A62, 20, 16, 21, "duplas", 2200),
          (S, "grade_esquerda", 0xE2742, 16, 12, 61, "duplas", 2200), (S, "grade_direita", 0xE2A42, 18, 12, 81, "duplas", 2200),
          (O, "fundo", 0xE1F62, 20, 14, 1, "duplas", 2650), (O, "painel_azul", 0xE23C2, 8, 14, 21, "duplas", 2650),
          (O, "painel_vermelho", 0xE2582, 8, 14, 31, "duplas", 2650), (O, "titulo", 0xE3682, 8, 6, 251, "duplas", 2650))
CENARIOS = ("jpn_street", "china", "korea", "mid_east", "spain", "usa_yard", "jpn_temple", "usa_wharf", "rugal")
# letreiros: tela, ação, nome, captura, quadro
LETREIROS = (
    (S, 0x00, "cursor_1p", "duplas", 2200), (S, 0x01, "cursor_2p", "duplas", 2200), (S, 0x02, "cursor_2p_b", "duplas", 2200),
    (S, 0x03, "cursor_2p_c", "duplas", 2203), (S, 0x04, "mode_select", "duplas", 2022), (S, 0x05, "player_select", "duplas", 2146),
    (S, 0x0F, "advanced", "duplas", 2060), (S, 0x10, "extra", "duplas", 2110), (S, 0xF4, "grade_f4", "duplas", 2443),
    (S, 0xF5, "grade_f5", "duplas", 2443), (S, 0xF6, "grade_f6", "duplas", 2443), (S, 0xF7, "grade_f7", "duplas", 2443),
    (O, 0x0E, "vs", "duplas", 2650), (O, 0x06, "1st_player_select", "duplas", 2650), (O, 0x07, "2nd_player_select", "duplas", 2895),
    (O, 0x1F3, "roulette_start", "sorteio_de_novo", 2480), (O, 0x1B9, "numero_1", "duplas", 2930),
    (O, 0x1BA, "numero_2", "duplas", 2930), (O, 0x1BB, "numero_3", "duplas", 2930), (O, 0x1C5, "moldura", "duplas", 3010),
    (O, 0x122, "battle_in", "duplas", 3010), *((O, 0x123 + i, "pais_" + n, "duplas", 3010) for i, n in enumerate(CENARIOS[:8])))


def estaticos(out, pastas, R, A, caps):
    from hud_extract import grava_json, pinta_mapa, salva
    from sel_extract import INI
    p = A.s.p
    for t in (S, O):
        os.makedirs(f"{out}/{t}/rom")

    def cor(idp):
        return [p.w(PAL + 32 * idp + 2 * k, BANCO) for k in range(16)]

    def quadro(cap, q):
        return np.array(caps[cap].p[q - INI])

    def fixo(tela, nome, palavras, end, cores, **mais):
        """Mapa da fix (linhas de palavras ou None) em PNG; devolve o JSON."""
        n = max(map(len, palavras))
        palavras = [list(l) + [None] * (n - len(l)) for l in palavras]
        linhas = [" ".join("...." if w is None else "%04X" % w for w in l) for l in palavras]
        pastas[tela].fix.update(w & 0xFFF for l in palavras for w in l if w is not None and R.fix[w & 0xFFF].any())
        im = np.zeros((8 * len(palavras), 8 * n), np.uint16)
        pinta_mapa(im, dict(x=0, y=0, linhas=linhas), R.fix)
        f = f"{out}/{tela}/rom/{nome}.png"
        os.makedirs(os.path.dirname(f), exist_ok=True)
        salva(im, cores, f)
        return dict(endereco="%06X" % end, linhas=linhas, **mais)

    def texto(a, com_posicao=True):
        """[posição][atributo][letras, 0D 0A = nova linha, FE = outro registro, FF = fim]."""
        r = []
        while True:
            pos = p.w(a) if com_posicao else None
            a += 2 if com_posicao else 0
            at, a, ls = p.b(a) << 8, a + 1, [[]]
            while p.b(a) not in (0xFE, 0xFF):
                if p.b(a) == 13:
                    ls.append([])
                    a += 2
                    continue
                ls[-1].append(at | p.b(a))
                a += 1
            r.append((pos, ls))
            a += 1
            if p.b(a - 1) == 0xFF:
                return r

    def sprite(tela, spr, linha):
        """Desenha um sprite da ROM; linha(paleta da peça) -> linha de cor. Devolve (imagem, x, y)."""
        ps = [(dx, dy, fl, linha(pal), m) for dx, dy, fl, pal, m in A.sprite(spr)]
        x0, y0 = min(q[0] for q in ps), min(q[1] for q in ps)
        x1, y1 = max(q[0] + 16 * len(q[4]) for q in ps), max(q[1] + 16 * len(q[4][0]) for q in ps)
        im = np.zeros((y1 - y0, x1 - x0), np.uint16)
        for dx, dy, fl, l, m in reversed(ps):
            if fl:
                raise ValueError("sprite espelhado")
            for x, col in enumerate(m):
                for y, t in enumerate(col):
                    if t is not None and R.tile(t).any():
                        pastas[tela].crom.add(t)
                        q = R.tile(t).astype(np.uint16)
                        v = im[dy - y0 + 16 * y:dy - y0 + 16 * y + 16, dx - x0 + 16 * x:dx - x0 + 16 * x + 16]
                        v[:] = np.where(q, l * 16 + q, v)
        ys, xs = np.nonzero(im.any(1))[0], np.nonzero(im.any(0))[0]
        return im[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], x0 + int(xs[0]), y0 + int(ys[0])

    # ---- retratos: ação $13 + n (pequeno, paleta $DFA + n) e $3D + n (grande, quatro cores)
    peq, gra = {}, {}
    for n, nome in enumerate(LUTADORES):
        idp = {0x26: 0xDF1, 0x27: 0xDF2, 0x28: 0xDF3, 0x29: 0xDF6}.get(n, 0xDFA + n)
        spr = A.a.get(0x28, 0x13 + n)["frames"][0]["sprite"]
        im, x, y = sprite(S, spr, lambda pal: 1)
        c = np.zeros(4096, np.uint16)
        c[16:32] = cor(idp)
        os.makedirs(f"{out}/{S}/rom/retratos", exist_ok=True)
        salva(im, c, f"{out}/{S}/rom/retratos/{nome}.png")
        peq[nome] = dict(numero="%02X" % n, acao="%03X" % (0x13 + n), sprite="%03X" % spr, x=x, y=y,
                         paleta_rom="%d:%03X" % (BANCO, idp), cores=["%04X" % v for v in c[16:32]])
        spr = A.a.get(0x28, 0x3D + n)["frames"][0]["sprite"]
        im, x, y = sprite(O, spr, lambda pal: 1)
        gra[nome] = dict(numero="%02X" % n, acao="%03X" % (0x3D + n), sprite="%03X" % spr, x=x, y=y, cores={})
        for k, cn in enumerate(CORES):
            idp = p.w(0x4A1A + 8 * n) + 16 * k + 6
            c[16:32] = cor(idp)
            os.makedirs(f"{out}/{O}/rom/retratos/{cn}", exist_ok=True)
            salva(im, c, f"{out}/{O}/rom/retratos/{cn}/{nome}.png")
            gra[nome]["cores"][cn] = dict(paleta_rom="%d:%03X" % (BANCO, idp), cores=["%04X" % v for v in c[16:32]])
    grava_json(f"{out}/{S}/rom/retratos.json", peq)
    grava_json(f"{out}/{O}/rom/retratos.json", gra)

    # ---- grade: lutador em cada casa e posição do cursor
    casas = []
    for r in range(5):
        a = p.l(0xB4452 + 4 * r)
        for c in range(9):
            n = p.w(a + 2 * c)
            if n != 0xFF:
                casas.append(dict(linha=r, coluna=c, numero="%02X" % n, lutador=LUTADORES[n] if n < 0x26 else "?",
                                  x=p.sw(0xB44C0 + 2 * n), y=p.sw(0xB450E + 2 * n)))
    times = []
    for i in range(14):
        a = 0xB4C5E + p.w(0xB4C5E + 2 * i)
        times.append([LUTADORES[p.b(a + k)] for k in range(3)])
    grava_json(f"{out}/{S}/rom/grade.json", dict(endereco="0B4452", casas=casas, times_da_maquina=dict(endereco="0B4C5E", times=times)))

    # ---- nomes sob a grade, etiquetas ADV/EX e tempo
    c, j = quadro("duplas", 2200), {}
    for lado, tab in (("p1", 0xB404E), ("p2", 0xB424A)):
        for n in range(39):
            a = tab + p.w(tab + 2 * n)
            ls = [p.b(a) << 8 | p.b(a + 1 + k) for k in range(9)]
            nome = LUTADORES[n] if n < 38 else "sorteio"
            j[f"{lado}_{nome}"] = fixo(S, f"nomes_{lado}/{nome}", [ls], a, c, texto="".join(chr(w & 255) for w in ls).strip())
    grava_json(f"{out}/{S}/rom/nomes.json", j)
    j = {}
    for nome, a in (("etiqueta_adv", 0xB4D50), ("etiqueta_ex", 0xB4D5E)):
        j[nome] = fixo(S, nome, texto(a)[0][1], a, c)
    grava_json(f"{out}/{S}/rom/etiquetas.json", j)
    for tela, cap, q in ((S, "duplas", 2200), (O, "duplas", 2650)):
        c, j = quadro(cap, q), {}
        j["time"] = fixo(tela, "tempo/time", texto(0xB3CEC)[0][1], 0xB3CEC, c)
        for n in range(10):                     # tempo_desenha_digito: 2 x 2 tiles
            b = 0xA600 | p.b(0x2D876 + n)
            # um canto de baixo do 6 e do 7 vem de outro tile (tempo_ajuste_do_6 e _do_7)
            j[str(n)] = fixo(tela, f"tempo/{n}", [[b, b + 1], [0xA699 if n == 7 else b + 16, 0xA698 if n == 6 else b + 17]],
                             0x2D876 + n, c)
        grava_json(f"{out}/{tela}/rom/tempo.json", j)

    # ---- camadas: mapas por coluna, 2 palavras por tile
    js = {S: {}, O: {}}

    def camada(tela, nome, a, W, H, c, linha=None):
        im, cols, ini = np.zeros((16 * H, 16 * W), np.uint16), [], a
        for k in range(W):
            cols.append([])
            for r in range(H):
                t, at = p.w(a), p.w(a + 2)
                a += 4
                t |= (at & 0xF0) << 12
                l, q = at >> 8 if linha is None else linha(at >> 8), R.tile(t).astype(np.uint16)
                cols[-1].append("%05X:%02X:%d" % (t, l, at & 3) if q.any() else None)
                if q.any():
                    pastas[tela].crom.add(t)
                    q = q[:, ::-1] if at & 1 else q
                    q = q[::-1] if at & 2 else q
                    im[16 * r:16 * r + 16, 16 * k:16 * k + 16] = np.where(q, l * 16 + q, 0)
        f = f"{out}/{tela}/rom/{nome}.png"
        os.makedirs(os.path.dirname(f), exist_ok=True)
        salva(im, c, f)
        js[tela][nome] = dict(endereco="%06X" % ini, colunas=cols)

    for tela, nome, a, W, H, n, cap, q in CAMADA:
        # o tile da ROM leva uma paleta relativa; a linha em uso vem da VRAM
        c, usa = quadro(cap, q), {}
        for s in caps[cap].tiras(q - INI):
            for t in s["tiles"] if n <= s["n"] < n + W else ():
                usa.setdefault(t[0], set()).add(t[1])
        t0, at0 = next((p.w(a + 4 * k), p.w(a + 4 * k + 2)) for k in range(W * H)
                       if R.tile(p.w(a + 4 * k) | (p.w(a + 4 * k + 2) & 0xF0) << 12).any())
        dif = min((v - (at0 >> 8)) & 255 for v in usa[t0 | (at0 & 0xF0) << 12])
        camada(tela, nome, a, W, H, c, lambda l, dif=dif: l + dif & 255)
    for i in range(9):
        a = p.l(0xB4D24 + 4 * i)
        c = np.zeros(4096, np.uint16)
        for k in range(8):
            c[(0x28 + k) * 16:(0x28 + k) * 16 + 16] = cor(0xF10 + 8 * i + k)
        nome = "cenarios/" + CENARIOS[i]
        camada(O, nome, a, 7, 5, c)
        js[O][nome]["paletas_rom"] = ["%d:%03X" % (BANCO, 0xF10 + 8 * i + k) for k in range(8)]
    for t in js:
        grava_json(f"{out}/{t}/rom/camadas.json", js[t])

    # ---- letreiros e objetos, com a cor de um quadro
    j = {S: {}, O: {}}
    for tela, ac, nome, cap, q in LETREIROS:
        usa = ({}, {})                          # tile -> linha de cor, à esquerda e à direita da tela
        for s in caps[cap].tiras(q - INI):
            for t in s["tiles"]:
                usa[(s["x"] + 8 & 511) < 320 and s["x"] >= 152].setdefault(t[0], t[1])
        ts = {t for t in A.tiles(ac) if R.tile(t).any()}
        vistas = [{t: u[t] for t in ts if t in u} for u in usa]
        lados = {"": {}} if not any(vistas) else {"": vistas[0] or vistas[1]}
        if all(vistas) and set(vistas[0].values()) != set(vistas[1].values()):
            lados = {"_p1": vistas[0], "_p2": vistas[1]}
        sprs = list(dict.fromkeys(f["sprite"] for f in A.a.get(0x28, ac)["frames"]))
        for sufixo, u in lados.items():
            for i, spr in enumerate(sprs):
                pega = lambda pal, spr=spr, u=u: next(
                    (u[t] for *_, p2, m in A.sprite(spr) if p2 == pal for col in m for t in col if t in u),
                    next(iter(u.values()), pal))
                im, x, y = sprite(tela, spr, pega)
                n = nome + (f"_{i + 1}" if len(sprs) > 1 else "") + sufixo
                salva(im, quadro(cap, q), f"{out}/{tela}/rom/{n}.png")
                j[tela][n] = dict(acao="%03X" % ac, sprite="%03X" % spr, x=x, y=y, visto_na_captura=bool(u))
    for t in j:
        grava_json(f"{out}/{t}/rom/letreiros.json", j[t])

    # ---- carinhas de afinidade
    c, j = quadro("duplas", 2740), {}
    for i in range(3):
        a = 0xB4CA4 + p.w(0xB4CA4 + 2 * i)
        j[str(i)] = fixo(O, f"afinidade_{i}", texto(a - 2 if p.w(a) != 0x7002 else a)[0][1], a, c)
    grava_json(f"{out}/{O}/rom/afinidade.json", j)

    # ---- paletas das listas
    for t in (S, O):
        j = {}
        for a, tela in LISTAS:
            if tela == t:
                k = a
                while p.w(k) != 0xFFFF:
                    j["%06X:%02X" % (a, p.w(k + 2))] = dict(paleta_rom="%d:%03X" % (BANCO, p.w(k)), cores=["%04X" % v for v in cor(p.w(k))])
                    k += 4
        grava_json(f"{out}/{t}/rom/paletas.json", j)
