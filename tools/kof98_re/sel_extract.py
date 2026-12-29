"""Extrai as telas de seleção de lutadores e ORDER SELECT do KOF'98: tiles da
ROM, animação quadro a quadro, imagens prontas e código, um diretório por tela.

  sel_extract.py extrai  <kof98.zip> <prog.bin> <capturas> <codigo.json> <saida>
  sel_extract.py confere <capturas> <saida>

<capturas> tem uma pasta por roteiro, gravada por hud_probe.lua com HP_PNG=1 e
HP_INI=2000 (out/ e snap/kof98/NNNN.png); <codigo.json> vem de
"hud_code.py ... sel_names". O formato dos arquivos é o de hud_extract.py.
'confere' monta cada quadro SÓ com os arquivos de <saida>; compara as peças com
a VRAM e a imagem com a foto do MAME onde nada cobre o elemento.
"""
import json
import os
import shutil
import subprocess
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image

import hud_extract as H
from neovideo import Roms, rgb

INI = 2001                                      # quadro do MAME que é o 1º de cada captura
CENARIO = range(251, 258)                       # título ORDER SELECT e, depois, o cenário
# sprites reservados às camadas de tiles; a grade larga os 41 a 98 e a ORDER SELECT os usa nos objetos
CAMADAS = {"select_players": {*range(1, 99), *CENARIO}, "order_select": {*range(1, 41), *CENARIO}}
TELA = [(0, 0, 39, 27)]
NOMES = [(4, 21, 14, 21), (28, 21, 38, 21)]
ETIQUETA = [(2, 19, 5, 20), (34, 19, 37, 20)]
TEMPO = [(18, 24, 21, 26)]
CARINHAS = [(4, 3, 5, 18), (34, 3, 35, 18)]
PEQUENOS, GRANDES = [*range(0x13, 0x3D)], [*range(0x3D, 0x67)]
S, O = "select_players", "order_select"

# pasta, clipe, captura, 1º quadro, fim (exclusivo), retângulos da fix, sprites
# (range de camadas, lista de ações do char $28 ou None = a tela inteira),
# grava os quadros em PNG?, descrição
CLIPES = [
    (S, "tela_abertura", "duplas", 2012, 2160, TELA, None, True, "a tela inteira com 2 jogadores: monta, MODE SELECT, ADVANCED/EXTRA, PLAYER SELECT"),
    (S, "tela_saida", "duplas", 2405, 2475, TELA, None, True, "a tela inteira: última escolha, a grade pisca e encolhe, o fundo escurece"),
    (S, "tela_1p", "lutadores", 2099, 2921, TELA, None, False, "a tela inteira do começo ao fim: 1 jogador, EXTRA, o cursor passa por todos os lutadores"),
    (S, "tela_2p", "duplas", 2012, 2475, TELA, None, False, "a tela inteira do começo ao fim: 2 jogadores, versões Orochi com START"),
    (S, "tela_sorteio", "sorteio", 2012, 2390, TELA, None, False, "a tela inteira: os dois lados escolhem o '?'"),
    (S, "tela_tempo_esgotado", "tempo", 3960, 4100, TELA, None, False, "a tela inteira: o tempo zera e o jogo escolhe"),
    (S, "fundo", "duplas", 2012, 2475, [], range(1, 21), True, "o degradê azul e vermelho, e o escurecimento da saída"),
    (S, "letras_kof", "tempo", 2200, 2712, [], range(21, 61), True, "as letras K.O.F. sobem 1 pixel a cada 2 quadros; ciclo completo"),
    (S, "grade_entrada", "lutadores", 2073, 2110, [], [range(61, 99), 0xF4, 0xF5, 0xF6, 0xF7], True, "a grade vinda de THE KING OF FIGHTERS: silhueta, clarão e retratos"),
    (S, "grade_saida", "duplas", 2430, 2460, [], [range(61, 99), 0xF4, 0xF5, 0xF6, 0xF7], True, "a grade fica branca, preta e encolhe"),
    (S, "mode_select_player_select", "duplas", 2012, 2156, [], [4, 5], True, "os letreiros MODE SELECT e PLAYER SELECT dos dois lados"),
    (S, "advanced_extra", "duplas", 2028, 2160, ETIQUETA, [0x0F, 0x10], True, "a escolha entra, P2 troca para EXTRA, os dois confirmam e fica a etiqueta"),
    (S, "advanced_extra_1p", "lutadores", 2120, 2254, ETIQUETA, [0x0F, 0x10], True, "1 jogador: ADVANCED, EXTRA, ADVANCED, EXTRA"),
    (S, "cursor_p1", "lutadores", 2250, 2860, [], [0], True, "o cursor do P1 em cada um dos lutadores, e a pisca das escolhas"),
    (S, "cursor_p2", "duplas", 2150, 2412, [], [1, 2, 3], True, "o cursor do P2"),
    (S, "retratos_todos", "lutadores", 2250, 2912, [], PEQUENOS, True, "o retrato pequeno de cada lutador sob o cursor, o sorteio e as três escolhas"),
    (S, "retratos_2p", "duplas", 2150, 2456, [], PEQUENOS, True, "os retratos dos dois lados, com as versões Orochi; pisca e escurece ao escolher"),
    (S, "retratos_sorteio", "sorteio", 2210, 2375, [], PEQUENOS, True, "a roleta do '?' nos dois lados"),
    (S, "nomes", "lutadores", 2250, 2912, NOMES, [], True, "o nome do lutador sob o cursor"),
    (S, "tempo", "tempo", 2104, 4096, TEMPO, [], True, "TIME de 30 a 00"),
    (O, "tela_2p", "duplas", 2475, 3064, TELA, None, True, "a tela inteira do começo ao fim: 2 jogadores, carinhas de afinidade com START, BATTLE IN"),
    (O, "tela_1p", "lutadores", 3105, 3548, TELA, None, False, "a tela inteira do começo ao fim: 1 jogador contra a máquina"),
    (O, "tela_roleta", "sorteio_de_novo", 2390, 2850, TELA, None, False, "a tela inteira quando o time veio do '?': ROULETTE START! e a roleta"),
    (O, "tela_tempo_esgotado", "tempo", 5560, 5810, TELA, None, False, "a tela inteira: o tempo zera e o jogo confirma a ordem"),
    (O, "tela_single", "single", 2224, 2532, TELA, None, False, "a tela no modo SINGLE, que no arcade não é oferecido"),
    (O, "tela_cenario", "cenario", 2700, 3066, TELA, None, False, "STAGE SELECT, a escolha de cenário da versão de console"),
    (O, "fundo", "duplas", 2475, 3064, [], range(1, 21), True, "o degradê escuro do meio"),
    (O, "paineis", "duplas", 2475, 3064, [], range(21, 41), True, "os painéis azul e vermelho entram, abrem para o cenário e voltam"),
    (O, "titulo", "duplas", 2530, 2950, [], CENARIO, True, "ORDER SELECT: clarão, parado, clarão e achata"),
    (O, "vs", "duplas", 2495, 2950, [], [0x0E], True, "o VS entra crescendo e sai achatando"),
    (O, "retratos_2p", "duplas", 2515, 3030, [], GRANDES, True, "os retratos caem na fila, giram, sobem para a ordem e saem"),
    (O, "retratos_1p", "lutadores", 3148, 3516, [], GRANDES, True, "os retratos de 1 jogador e da máquina"),
    (O, "retratos_roleta", "sorteio_de_novo", 2430, 2832, [], GRANDES, True, "a roleta dos seis retratos até parar"),
    (O, "painel_1st_2nd", "duplas", 2535, 2912, [], [6, 7], True, "1ST PLAYER SELECT vira 2ND PLAYER SELECT, nos dois lados"),
    (O, "roulette_start", "sorteio_de_novo", 2434, 2530, [], [0x1F3], True, "ROULETTE START! nos dois lados"),
    (O, "numeros", "duplas", 2805, 2942, [], [0x1B9, 0x1BA, 0x1BB], True, "os números 1, 2 e 3 da ordem"),
    (O, "afinidade", "duplas", 2688, 2900, CARINHAS, [], True, "as carinhas que aparecem com START segurado"),
    (O, "tempo", "tempo", 4350, 5700, TEMPO, [], True, "TIME de 20 a 00"),
    (O, "battle_in", "duplas", 2950, 3046, [], [CENARIO, 0x1C5, *range(0x122, 0x12B)], True, "BATTLE IN: a janela abre, o cenário clareia e entram os textos"),
    (O, "stage_select", "cenario", 2742, 3054, [(0, 0, 39, 25)], [CENARIO, 0x1C5], True, "STAGE SELECT: os nove cenários e RANDOM"),
]


# ------------------------------------------------------------- escolha das peças
def separa(alvo):
    """(sprites das camadas, ações) de um item de CLIPES; None = tudo."""
    if alvo is None:
        return None, []
    alvo = [alvo] if isinstance(alvo, range) else alvo
    return sorted({n for a in alvo if isinstance(a, range) for n in a}), [a for a in alvo if not isinstance(a, range)]


def escolhe(tiras, camadas, alvo, tem, lo, tela):
    """Tiras do elemento em cadeias coladas: pelo número do sprite, nas camadas,
    ou pelos tiles, nos objetos."""
    if camadas is None:
        return H.escolhe(tiras, H.Tudo(), tem, lo)
    r = H.escolhe([s for s in tiras if s["n"] in camadas], H.Tudo(), tem, lo)
    if alvo:
        r += H.escolhe([s for s in tiras if s["n"] not in CAMADAS[tela]], alvo, tem, lo)
        # nada do elemento pode ficar de fora
        usados = {s["n"] for g in r for s in g}
        for s in tiras:
            ts = {t[0] for t in s["tiles"][:H.altura(s, lo)] if tem(t[0])}
            if ts and ts <= alvo and s["n"] not in usados:
                raise ValueError(f"sprite {s['n']} é do elemento e ficou de fora")
    return sorted(r, key=lambda g: g[0]["n"])


class Alvo:
    """Um elemento: .de = (sprites das camadas, tiles dos objetos)."""


class Pasta(H.Pasta):
    def escolhe(self, tiras, alvo):
        return escolhe(tiras, *alvo.de, self.tem, self.R.lo, self.nome)

    def clipe(self, cap, nome, ini, fim, rets, alvo, desc, captura):
        camadas, acts = separa(alvo)
        a = [] if camadas == acts == [] else H.Tudo() if camadas is None else Alvo()
        if a:
            a.de = camadas, set().union(*(self.A.tiles(x) for x in acts))
        super().clipe(cap, nome, ini - INI, fim - INI, rets, a, desc, captura)
        self.acoes.update({x: self.A.descreve(x) for x in acts})
        f = f"{self.d}/animacao/{nome}.json"
        j = json.load(open(f))
        j["acoes"] = ["%03X" % x for x in acts]
        j["sprites"] = "todos" if camadas is None else camadas
        H.grava_json(f, j)


# ------------------------------------------------------------- extração
def grava(arg):
    """Quadros em PNG com prévia em GIF ou, nas telas longas, só um vídeo."""
    out, pasta, nome, png = arg
    if png:
        return H.grava_quadros((out, pasta, nome))
    pk, f = H.Pacote(out, pasta), f"{out}/{pasta}/animacao/{nome}.json"
    v = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "320x224",
                          "-r", "6000000/101376", "-i", "-", "-vf", "scale=640:448:flags=neighbor", "-c:v", "libx264",
                          "-crf", "16", "-preset", "slow", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
                          f"{out}/{pasta}/previa_{nome}.mp4"], stdin=subprocess.PIPE)
    n = trocas = 0
    for _, dura, im, cores in pk.clipe(nome):
        v.stdin.write(rgb(cores[im]).astype(np.uint8).tobytes() * dura)
        n, trocas = n + dura, trocas + 1
    v.stdin.close()
    if v.wait():
        raise RuntimeError("ffmpeg falhou em " + nome)
    j = json.load(open(f))
    j["janela"] = [0, 0, 320, 224]
    H.grava_json(f, j)
    return pasta, nome, 0, trocas, 320, 224


def extrai(zipf, prog, base, cod, out):
    import sel_rom
    R, A = Roms(zipf), H.Acoes(prog)
    os.makedirs(out, exist_ok=True)
    for p in (S, O, "motor"):
        shutil.rmtree(f"{out}/{p}", ignore_errors=True)
    os.makedirs(f"{out}/motor")
    R.lo.tofile(f"{out}/motor/000-lo.lo")
    caps = {c: H.Captura(base, c) for c in {c[2] for c in CLIPES}}
    pastas = {p: Pasta(out, p, R, A) for p in (S, O)}
    for pasta, nome, captura, ini, fim, rets, alvo, _, desc in CLIPES:
        pastas[pasta].clipe(caps[captura], nome, ini, fim, rets, alvo, desc, captura)
    sel_rom.estaticos(out, pastas, R, A, caps)
    for p in pastas.values():
        p.fecha()
    d = {k: v for k, v in json.load(open(cod)).items() if v["grupo"] != "the_king_of_fighters"}
    tmp = f"{out}/motor/codigo.json"
    H.grava_json(tmp, d)
    H.CODIGO.clear()
    H.CODIGO.update({"comum": ("motor",), None: ("motor",)})
    print("código:", H.codigo(tmp, out, pastas))
    os.remove(tmp)
    with Pool() as pool:
        for r in pool.imap(grava, [(out, c[0], c[1], c[7]) for c in CLIPES]):
            print("%-15s %-26s %4d imagens %4d trocas  %dx%d" % r, flush=True)
    H.CLIPES = [c for c in CLIPES if c[7]]
    H.visao_geral(out, mais_tempo=True)


# ------------------------------------------------------------- conferência
def a_meio(cap, f, s, R):
    """Pixels da foto com a cor de alguma camada (tira ou fix) deste quadro ou do
    anterior: o feixe passou com a VRAM ou a paleta escrita pela metade."""
    ok = np.zeros((224, 320), bool)
    for a in (max(f - 1, 0), f):
        v = cap.v[a]
        ww = v[0x7000:0x7500].reshape(40, 32)[:, 2:30].T.astype(int)
        fx = R.fix[ww & 0xFFF].transpose(0, 2, 1, 3).reshape(224, 320)
        zs = [np.where(fx > 0, np.repeat(np.repeat(ww >> 12, 8, 0), 8, 1) * 16 + fx, 0)]
        for x in cap.tiras(a):
            zs.append(np.zeros((224, 320), np.uint16))
            H.pinta_tiras(zs[-1], [x], R.tile, R.lo)
        for b in (max(f - 1, 0), f):
            p = rgb(cap.p[b])
            ok |= (s == p[4095]).all(-1)
            for z in zs:
                ok |= (z > 0) & (p[z] == s).all(-1)
    return ok


def confere_um(arg):
    base, out, pasta, nome, png = arg
    R, pk = confere_um.R, H.Pacote(out, pasta)
    j = json.load(open(f"{pk.d}/animacao/{nome}.json"))
    cap, ini = H.Captura(base, j["captura"]), j["inicio"]
    x0, y0, w, h = j["janela"]
    if png:
        ordem = [list(map(int, l.split(","))) for l in open(f"{pk.d}/quadros/{nome}.csv").readlines()[1:]]
        img = {t + k: i for t, i, n in ordem for k in range(n)}
    camadas = None if j["sprites"] == "todos" else j["sprites"]
    alvo = set().union(*(confere_um.A.tiles(int(a, 16)) for a in j["acoes"]))
    tem = lambda t: bool(R.tile(t).any())
    rets = next(c[5] for c in CLIPES if c[:2] == (pasta, nome))
    n = ruins = feixe = vistos = cobertos = 0
    ant = foto = None
    for t, dura, im, cores in pk.clipe(nome):
        c, m = rgb(cores[im]), im > 0
        for k in range(t, t + dura):
            f, ok = ini + k, True
            n += 1
            if png:
                P = np.array(Image.open(f"{pk.d}/quadros/{nome}/{img[k]:04}.png").convert("RGBA"))
                mj = m[y0:y0 + h, x0:x0 + w]
                ok &= bool(((P[..., 3] > 0) == mj).all() and m.sum() == mj.sum() and
                           (P[..., :3] == c[y0:y0 + h, x0:x0 + w])[mj].all())
            # o que a VRAM manda desenhar: o elemento sozinho e a tela toda, com o dono de cada pixel
            ts = cap.tiras(f)
            meus = {s["n"] for g in escolhe(ts, camadas, alvo, tem, R.lo, pasta) for s in g}
            so, dono = np.zeros((224, 320), np.uint16), np.zeros((224, 320), bool)
            H.pinta_tiras(so, [s for s in ts if s["n"] in meus], R.tile, R.lo)
            for s in ts if camadas is not None else ():
                z = np.zeros((224, 320), np.uint16)
                H.pinta_tiras(z, [s], R.tile, R.lo)
                dono[z > 0] = s["n"] in meus
            ww = cap.v[f][0x7000:0x7500].reshape(40, 32)[:, 2:30].T.astype(int)
            fx = R.fix[ww & 0xFFF].transpose(0, 2, 1, 3).reshape(224, 320)
            cel = np.zeros((28, 40), bool)
            for a, b, c1, d in rets:
                cel[b:d + 1, a:c1 + 1] = True
            cel = np.repeat(np.repeat(cel, 8, 0), 8, 1)
            pal = np.repeat(np.repeat(ww >> 12, 8, 0), 8, 1) * 16
            so = np.where((fx > 0) & cel, pal + fx, so)
            dono = np.where(fx > 0, cel, dono)
            if camadas is None:
                so[so == 0], dono = 4095, np.ones((224, 320), bool)
            ok &= bool((so == im).all())
            v = m & dono
            s = np.array(Image.open(f"{cap.snap}/{f:04}.png").convert("RGB"))
            d = (s != c).any(-1) & v
            if d.any():
                # a VRAM mudou com o feixe passando: ali a foto ainda tem o quadro anterior
                q = np.zeros_like(d) if ant is None else (s == ant).all(-1)
                q |= False if foto is None else (s == foto).all(-1)
                d &= ~q
                if d.any():
                    d &= ~a_meio(cap, f, s, R)
                if d.any():
                    ok = False
                else:
                    feixe += 1
            ruins += not ok
            if not ok and confere_um.V:
                print("  !", nome, k, "quadro", f + INI, int((so != im).sum()), int(d.sum()), flush=True)
            foto = s
            # imagem inteira do quadro, para o próximo comparar
            ant = c.copy()
            vistos += int(v.sum())
            cobertos += int((m & ~v).sum())
    return pasta, nome, n, ruins, feixe, vistos, cobertos


def prepara(zipf, prog, v):
    confere_um.R, confere_um.A, confere_um.V = Roms(zipf), H.Acoes(prog), v


def confere(base, out, zipf="kof98.zip", prog="work/kof98_re/re/prog.bin"):
    ruim = total = feixe = 0
    with Pool(8, prepara, (zipf, prog, "-v" in sys.argv)) as pool:
        for r in pool.imap(confere_um, [(base, out, c[0], c[1], c[7]) for c in CLIPES]):
            print("%-15s %-26s %4d quadros, %d diferentes, %d trocados a meio da varredura; %d pixels comparados, %d cobertos" % r, flush=True)
            total, ruim, feixe = total + r[2], ruim + r[3], feixe + r[4]
    print(total, "quadros comparados,", ruim, "diferentes,", feixe, "trocados a meio da varredura")
    return not ruim


if __name__ == "__main__":
    if sys.argv[1] == "extrai":
        extrai(*sys.argv[2:7])
    else:
        sys.exit(not confere(*sys.argv[2:4]))
