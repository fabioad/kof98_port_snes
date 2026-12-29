"""Extrai as telas de vitória do KOF'98: a WINNER, que vem depois de cada batalha,
e a CONGRATULATIONS!, do fim dos modos de desafio. Tiles da ROM, animação quadro
a quadro, imagens prontas e código, um diretório por tela.

  win_extract.py extrai  <kof98.zip> <prog.bin> <capturas> <codigo.json> <saida>
  win_extract.py confere <capturas> <saida>

<capturas> tem uma pasta por roteiro, gravada por hud_probe.lua com HP_PNG=1
(out/ e snap/kof98/NNNN.png); <codigo.json> vem de "hud_code.py ... win_names".
O formato dos arquivos é o de hud_extract.py e a conferência é a de sel_extract.py.
"""
import json
import os
import shutil
import sys
from multiprocessing import Pool

import hud_extract as H
import sel_extract as S
from neovideo import Roms

W, C = "winner", "congratulations"
TELA = [(0, 0, 39, 27)]
FRASE = [(2, 22, 30, 25)]
BONUS = [(3, 5, 36, 19)]
RETRATO = [*range(0x10, 0x20)]

# pasta, clipe, captura, 1º quadro, fim (exclusivo), retângulos da fix, linhas de
# paleta das tiras do elemento (None = a tela inteira), grava os quadros em PNG?,
# descrição
CLIPES = [
    (W, "tela_p1", "p1", 1, 440, TELA, None, True, "a tela inteira do começo ao fim: vitória do P1 por nocaute"),
    (W, "tela_p2", "p2", 1, 440, TELA, None, False, "a tela inteira: vitória do P2, fundo vermelho"),
    (W, "tela_terry", "terry", 1, 440, TELA, None, False, "a tela inteira: outro time vencedor"),
    (W, "tela_japones", "japones", 1, 440, TELA, None, False, "a tela inteira com a frase em japonês"),
    (W, "tela_single", "single", 1, 422, TELA, None, False, "a tela inteira no modo SINGLE, sem companheiros"),
    (W, "tela_tempo_esgotado", "tempo", 1, 251, TELA, None, False, "a abertura curta, usada quando a luta acaba por tempo"),
    (W, "tela_pulada", "pula", 1, 382, TELA, None, False, "o botão A pula a abertura longa"),
    (W, "tela_1p", "cpu", 1, 831, TELA, None, False, "a tela inteira contra a máquina, com a contagem dos bônus"),
    (W, "tela_1p_pulada", "cpu_pula", 1, 617, TELA, None, False, "o botão A soma os bônus de uma vez"),
    (W, "clarao", "p1", 14, 93, [], [0x20, 0x21], True, "o risco e o clarão que abre a tela"),
    (W, "fundo_p1", "p1", 93, 440, [], [0x22], True, "WINNER na parede: sai do branco, verde, azul e escurece"),
    (W, "fundo_p2", "p2", 93, 440, [], [0x22], True, "o mesmo com a vitória do P2, em vermelho"),
    (W, "retrato_p1", "p1", 170, 440, [], RETRATO, True, "o retrato do vencedor desliza e freia até parar"),
    (W, "retrato_p2", "p2", 170, 440, [], RETRATO, True, "o retrato quando vence o P2"),
    (W, "retrato_terry", "terry", 170, 440, [], RETRATO, True, "o retrato de outro lutador"),
    (W, "companheiros_p1", "p1", 170, 440, [], [*range(0xF0, 0xF4)], True, "os dois companheiros entram, escurecidos"),
    (W, "companheiros_p2", "p2", 170, 440, [], [*range(0xF0, 0xF4)], True, "os companheiros quando vence o P2"),
    (W, "painel", "p1", 200, 416, [], [0x24], True, "o painel azul abre e some"),
    (W, "frase", "p1", 200, 416, FRASE, [], True, "a frase: aparece inteira num quadro só e some sozinha"),
    (W, "frase_japones", "japones", 200, 416, [], [0x0F], True, "a frase em japonês, feita de sprites"),
    (W, "bonus", "cpu", 203, 795, BONUS, [], True, "LIFE, TIME, PERFECT e STRAIGHT passam para o SCORE"),
    (W, "bonus_pulado", "cpu_pula", 203, 581, BONUS, [], True, "o mesmo com o botão A"),
    (C, "tela_com_frase", "desafio_1", 1, 1050, TELA, None, False, "a tela inteira: retrato, frase, tempo, VERY GOOD FIGHT!, pose e GAME OVER"),
    (C, "tela_sem_frase", "desafio_0", 1, 900, TELA, None, False, "a tela inteira: o lutador entra, tempo, ANOTHOR SURVIVOR, pose e GAME OVER"),
    (C, "tela_recorde", "desafio_recorde", 1, 620, TELA, None, False, "a tela inteira até IT'S A NEW RECORD! e a ficha do nome"),
    (C, "letreiro", "desafio_1", 30, 172, [], [0x48], True, "CONGRATULATIONS! entra, balança, pisca e some no branco"),
    (C, "degrade", "desafio_1", 170, 250, [], [0x4E], True, "o degradê azul sai do branco"),
    (C, "winners", "desafio_1", 170, 440, [], [0x4D], True, "a malha de WINNERs rola na diagonal"),
    (C, "retrato", "desafio_1", 246, 440, [], RETRATO, True, "o retrato entra e depois vai para o lado"),
    (C, "painel", "desafio_1", 246, 404, [], [0x24], True, "o painel da frase abre e fecha"),
    (C, "frase", "desafio_1", 246, 446, FRASE, [], True, "a frase do vencedor"),
    (C, "quadro", "desafio_1", 404, 510, [], [0x5A], True, "o quadro das mensagens desce e balança"),
    (C, "lutador", "desafio_0", 247, 300, [], [0xF0], True, "a figura do lutador entra, na versão sem frase"),
    (C, "tempo", "desafio_1", 500, 626, [(3, 4, 20, 21)], [], True, "TIME e o tempo total"),
    (C, "new_record", "desafio_recorde", 460, 620, [(3, 4, 20, 23)], [], True, "IT'S A NEW RECORD! e ENTER YOUR NAME"),
    (C, "another_survivor", "desafio_0", 550, 697, [(3, 4, 21, 21)], [], True, "ANOTHOR SURVIVOR (escrito assim na ROM)"),
    (C, "very_good", "desafio_1", 716, 887, [(3, 4, 21, 23)], [], True, "VERY GOOD FIGHT! YOU ARE A MARVELOUS PLAYER!"),
    (C, "pose", "desafio_1", 887, 1050, [], [0x10, 0x20], True, "a pose do vencedor em tamanho de luta"),
    (C, "game_over", "desafio_1", 970, 1050, [], [0x4B, 0x4C, 0xFD, 0xFE], True, "GAME OVER, letra por letra"),
]


def escolhe(tiras, linhas, alvo, tem, lo, tela):
    """Tiras do elemento em cadeias coladas, achadas pela linha de paleta."""
    if linhas is None:
        return H.escolhe(tiras, H.Tudo(), tem, lo)
    linhas, r = {int(l, 16) for l in linhas}, []
    for s in tiras:
        ls = {t[1] for t in s["tiles"][:H.altura(s, lo)] if tem(t[0])}
        if ls & linhas:
            if not ls <= linhas:
                raise ValueError(f"o sprite {s['n']} tem tiles do elemento e de outro")
            r.append(s)
    return sorted(H.escolhe(r, H.Tudo(), tem, lo), key=lambda g: g[0]["n"])


# a conferência de sel_extract.py usa estes três nomes
S.CLIPES, S.INI, S.escolhe = CLIPES, 0, escolhe


class Alvo:
    """Um elemento; .linhas = linhas de paleta em hexadecimal, ou None = tudo."""


class Pasta(H.Pasta):
    def escolhe(self, tiras, alvo):
        return escolhe(tiras, alvo.linhas if isinstance(alvo, Alvo) else None, None, self.tem, self.R.lo, self.nome)

    def clipe(self, cap, nome, ini, fim, rets, linhas, desc, captura):
        a = H.Tudo() if linhas is None else [] if not linhas else Alvo()
        if linhas:
            a.linhas = ["%02X" % l for l in linhas]
        super().clipe(cap, nome, ini, fim, rets, a, desc, captura)
        f = f"{self.d}/animacao/{nome}.json"
        j = json.load(open(f))
        # aqui "sprites" traz as linhas de paleta das tiras do elemento, em hexadecimal
        j["sprites"] = "todos" if linhas is None else ["%02X" % l for l in linhas]
        H.grava_json(f, j)


def extrai(zipf, prog, base, cod, out):
    import win_rom
    R, A = Roms(zipf), H.Acoes(prog)
    os.makedirs(out, exist_ok=True)
    for p in (W, C, "motor"):
        shutil.rmtree(f"{out}/{p}", ignore_errors=True)
    os.makedirs(f"{out}/motor")
    R.lo.tofile(f"{out}/motor/000-lo.lo")
    caps = {c: H.Captura(base, c) for c in {c[2] for c in CLIPES}}
    pastas = {p: Pasta(out, p, R, A) for p in (W, C)}
    for pasta, nome, captura, ini, fim, rets, linhas, _, desc in CLIPES:
        pastas[pasta].clipe(caps[captura], nome, ini, fim, rets, linhas, desc, captura)
    win_rom.estaticos(out, pastas, R, A, caps)
    pastas[W].acoes.update({0xF8 + n: A.descreve(0xF8 + n) for n in range(42)})
    pastas[C].acoes.update({a: A.descreve(a) for a in win_rom.GAME_OVER})
    for p in pastas.values():
        p.fecha()
    H.CODIGO.clear()
    H.CODIGO.update({"comum": ("motor",), None: ("motor",)})
    print("código:", H.codigo(cod, out, pastas))
    with Pool() as pool:
        for r in pool.imap(S.grava, [(out, c[0], c[1], c[7]) for c in CLIPES]):
            print("%-15s %-22s %4d imagens %4d trocas  %dx%d" % r, flush=True)
    H.CLIPES = [c for c in CLIPES if c[7]]
    H.visao_geral(out, mais_tempo=True)


if __name__ == "__main__":
    if sys.argv[1] == "extrai":
        extrai(*sys.argv[2:7])
    else:
        sys.exit(not S.confere(*sys.argv[2:4]))
