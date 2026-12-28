"""Exporta o código da cena do ending (derrota do Omega Rugal): assembly
comentado, C do Ghidra, listas de paletas, textos do elenco e a vida dos objetos.

  ending_code.py <prog.bin> <bios sp-j2> <captura/out> <quadro inicial> <pasta ghidra-headless> <saida>

O diretor é o objeto fixo $108500 ($500(a5), A5 = $108000): a cada fase ele
grava a rotina seguinte em si mesmo e cria os objetos com $89568.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

import numpy as np

from dis68k import COND, Prog
from funcs import FREE, Funcs, split, target, width
from report import Ctx, fields
from symex import NAMES

LO, HI = 0x87F18, 0x89568                       # diretor e objetos da cena
CRIA = 0x89568
MOTOR = {
    0x33D0: "limpa_objetos", 0x3998: "limpa_sprites", 0x7026: "limpa_fix", 0x7C58: "desliga_planos",
    0x4D50: "paletas_carrega_lista", 0x4DE0: "paletas_carrega_faixa", 0x4FF4: "paletas_soma_brilho",
    0x5068: "cor_para_rgb", 0x5964: "paletas_transicao", 0x599C: "paletas_transicao_passo",
    0x5714: "paletas_transicao_prepara", 0x5934: "paletas_transicao_soma",
    0x5A74: "brilho_desce", 0x5AD6: "brilho_desce_fim", 0x5ADC: "brilho_sobe", 0x5B3E: "brilho_sobe_fim",
    0x59D4: "paletas_transicao_fim",
    0x72D8: "texto_8x8", 0x7438: "texto_8x16", 0x7AF8: "plano_cria", 0x7B20: "plano_aloca",
    0x11988: "plano_cenario", 0x119CE: "plano_cenario_monta", 0x119F8: "plano_cenario_anda",
    0x826AE: "texto_apaga", 0x868E0: "anima_e_desenha", 0x89568: "cria_objeto_da_cena",
    0x89F70: "cria_plano_da_cena", 0x8A350: "cria_transicao_de_paletas", 0x8A1C2: "prepara_cena",
    0x296A4: "sorteia_ate", 0x3434: "spawn_object", 0x34A8: "destroy", 0x5BA6: "anim_step",
    0x600E: "draw", 0x7A98: "play_sound", 0x7A6E: "play_music", 0x33A8: "random",
    0x8958A: "staff_inicio"}
CENA = {
    0x87F18: "diretor_inicio", 0x8801A: "diretor_abre_do_branco", 0x880BC: "diretor_espera_rugal_aparecer",
    0x880D4: "diretor_pausa_1", 0x880F2: "diretor_destrocos_1", 0x88160: "diretor_espera_rugal_subir",
    0x88178: "diretor_destrocos_2", 0x881DC: "diretor_troca_para_close", 0x88246: "diretor_close",
    0x88262: "diretor_mostra_detonador", 0x8827C: "diretor_espera_detonador", 0x882AE: "diretor_grito",
    0x882CC: "diretor_aperta", 0x8830C: "diretor_pisca_som", 0x8834E: "diretor_pisca_vai",
    0x88368: "diretor_pisca_segura", 0x883A0: "diretor_pisca_volta", 0x883BA: "diretor_pisca_repete",
    0x883D6: "diretor_espera_aperto", 0x88408: "diretor_riscos_1", 0x8843E: "diretor_cronometro_1",
    0x88476: "diretor_corta_para_rugal_longe", 0x88510: "diretor_som_alarme",
    0x8852A: "diretor_espera_camera", 0x88540: "diretor_fim_camera", 0x88558: "diretor_espera_sumir",
    0x88570: "diretor_apaga", 0x88592: "diretor_escuro", 0x885AC: "diretor_riscos_2",
    0x885FE: "diretor_espera_zerar", 0x88616: "diretor_zerou", 0x88660: "diretor_branco",
    0x886A6: "diretor_branco_segura", 0x886F0: "diretor_preto", 0x88724: "diretor_som_explosao",
    0x88744: "diretor_nuvens", 0x8879E: "diretor_nuvens_musica", 0x887C2: "diretor_nuvens_para_branco",
    0x8880C: "diretor_navio", 0x888AA: "diretor_navio_aberto", 0x888DA: "diretor_navio_desliza",
    0x888FA: "diretor_helicoptero", 0x88912: "diretor_sepia", 0x8893E: "diretor_sepia_segura",
    0x88958: "diretor_fim", 0x88C0E: "diretor_testa_pular",
    0x88A0C: "destroco_mangueira", 0x88A54: "alarme_pisca", 0x88A9C: "elenco_escreve",
    0x88B0C: "navio", 0x88B58: "helicoptero", 0x88BC8: "nuvens", 0x88C56: "rugal_corpo",
    0x88F1C: "rugal_corpo_sangue", 0x88F46: "destroco_a", 0x88F66: "destroco_cai", 0x88F8C: "destroco_b",
    0x88FAE: "destroco_c", 0x88FD0: "destroco_d", 0x88FF4: "destroco_e", 0x89018: "destroco_f",
    0x8903C: "rugal_close", 0x8907A: "rugal_close_sangue", 0x890B8: "detonador", 0x89166: "rugal_grito",
    0x8918E: "rugal_grito_sangue", 0x891B0: "riscos_fundo", 0x891E6: "riscos_frente",
    0x89236: "cronometro_desenha", 0x89246: "cronometro_1_minutos", 0x89276: "cronometro_1_decimos",
    0x892CA: "cronometro_1_centesimos", 0x892E6: "cronometro_2_minutos", 0x89324: "cronometro_2_decimos",
    0x89382: "cronometro_2_centesimos", 0x893DE: "rugal_longe", 0x89438: "camera_treme_e_sobe",
    0x89494: "rugal_longe_sangue", 0x894E0: "cenario_vermelho_treme"}
# listas (id na tabela $2D77F0, linha de paleta), terminadas em FFFF
LISTAS = {
    0x88F38: "rugal_corpo", 0x889A8: "rugal_close", 0x8738A: "close_normal", 0x8739C: "close_normal_cor2",
    0x873AE: "close_pisca_origem", 0x873C0: "close_pisca_origem_cor2", 0x8899A: "alarme",
    0x889B6: "cronometro_para_branco", 0x889C8: "clarao", 0x88A06: "clarao_close", 0x889CE: "nuvens_escuras",
    0x879EC: "nuvens", 0x889EC: "navio_clarao", 0x889F0: "navio_e_helicoptero", 0x889DA: "sem_uso_1",
    0x889E0: "sem_uso_2"}
ALVOS = {0x87380: "close_vermelho", 0x873D2: "close_volta", 0x873DC: "close_volta_cor2",
         0x889A4: "alarme_vermelho", 0x889FE: "sepia"}
FAIXAS = [(0xEF0, 0x50, 0x20), (0xFB0, 0x70, 0x20), (0xFE0, 0x00, 0xF)]


def raizes(p):
    """Fases ($500(a5) ou (a4)) e objetos (lea rotina, a0 + bsr $89568)."""
    r, a = {LO}, LO
    pend = None
    while a < HI:
        i = p.ins(a)
        if not i:
            a += 2
            continue
        mn, op, sz = i
        m = re.match(r"^#\$([0-9a-f]+), (\(a4\)|\$500\(a5\))$", op)
        if mn == "move.l" and m and LO <= int(m[1], 16) < HI:
            r.add(int(m[1], 16))
        if mn == "lea.l" and op.endswith(", a0"):
            pend = target(split(op)[0])
        if mn[:3] in ("bsr", "jsr"):
            if target(op) == CRIA and pend:
                r.add(pend)
            pend = None
        a += sz
    return r


def analisa(p):
    F = Funcs(p)
    rs = raizes(p)
    F.phase = set(rs)
    F.close(rs | {k for k in MOTOR if p.is_code(k, 1)} | {k for k in CENA})
    ents = {e for e in F.f if e in MOTOR or LO <= e < HI or e in (0x8A350, 0x89F70, 0x8A1C2, 0x868E0)}
    ents |= {e for e in F.f if e not in ents}
    F.solve(ents)
    F.phase |= {e for e in ents if LO <= e < HI}
    nome = {}
    ult = "cena"
    for e in sorted(ents):
        if e in CENA:
            nome[e] = ult = CENA[e]
        elif e in MOTOR:
            nome[e] = MOTOR[e]
        elif e in NAMES:
            nome[e] = NAMES[e]
        elif LO <= e < HI:
            nome[e] = f"{ult}_{e:06x}"
        else:
            nome[e] = f"motor_{e:06x}"
    patch, ovr, res = [], [], {}
    for e, b in F.body2.items():
        for a, (mn, op, sz, nx) in b.items():
            m = re.match(r"^#\$([0-9a-f]+), (\(a4\)|\$500\(a5\))$", op)
            if mn == "move.l" and m and int(m[1], 16) == a + sz and a + sz in ents:
                patch.append(a + sz - 6)
            base = mn.split(".")[0]
            if (base in ("bra", "jmp") or base in COND) and target(op) in ents and target(op) != e:
                ovr.append(a)
        inp = {0x3434: {"a0", "d0"}, 0x7A98: {"d0"}, 0x7A6E: {"d0"}, 0x5BA6: set(), 0x868E0: set(), 0x89568: {"a0"},
               0x89F70: {"d0", "d1", "d2", "d3", "d4", "d5", "a2"}, 0x72D8: {"a0"}, 0x7438: {"a0"},
               0x8A350: {"d1", "a2"}, 0x33A8: set()}.get(e, set() if LO <= e < HI else F.inp[e])
        ret = {0x3434: "a1", CRIA: "a1", 0x89F70: "a1", 0x8A350: "a1", 0x33A8: "d0", 0x296A4: "d0",
               0x7AF8: "a1"}.get(e, "")
        res[f"{e:06X}"] = dict(
            name=nome[e], owner=None, ret=ret,
            inp=[r + ("w" if r[0] == "d" and width(F, e, r) == "w" else "") for r in sorted(inp & FREE)],
            pcs=sorted(a for a, i in b.items() if i[0] != "->"))
    return dict(funcs=res, patch=[f"{a:06X}" for a in sorted(set(patch))],
                ovr=[f"{a:06X}" for a in sorted(set(ovr))])


def ghidra(prog, bios, gh, j):
    d = tempfile.mkdtemp(dir="/tmp/opencode")
    b = bytearray(open(prog, "rb").read()[:0x100000])
    # move.l #X,$500(a5) -> nop + move.l #X,(a4): aqui A4 é o próprio diretor
    for a in range(LO, HI, 2):
        if b[a:a + 2] == b"\x2b\x7c" and b[a + 6:a + 8] == b"\x05\x00":
            b[a:a + 8] = b"\x4e\x71\x28\xbc" + b[a + 2:a + 6]
    open(d + "/fixed.bin", "wb").write(b)
    json.dump(j, open(d + "/funcs.json", "w"))
    os.mkdir(d + "/gp")
    aqui = os.path.dirname(os.path.abspath(__file__))
    r = subprocess.run([gh, d + "/gp", "k98", "-import", d + "/fixed.bin", "-processor", "68000:BE:32:default",
                        "-loader", "BinaryLoader", "-noanalysis", "-scriptPath", aqui + "/../ghidra",
                        "-postScript", "kof98_moves.java", d + "/funcs.json", d + "/c.json", bios],
                       capture_output=True, text=True)
    for l in (r.stdout + r.stderr).splitlines():
        if "kof98_moves" in l and ">" in l or "rror" in l:
            print(l[:200])
    if not os.path.exists(d + "/c.json"):
        sys.exit((r.stdout + r.stderr)[-6000:])
    c = json.load(open(d + "/c.json"))
    shutil.rmtree(d)
    return c


def lista(p, a):
    out = []
    while p.w(a) != 0xFFFF:
        out.append((p.w(a), p.w(a + 2)))
        a += 4
    return out


def cor(p, i):
    return ["%04X" % p.w(0x2D77F0 + i * 32 + 2 * k, 0) for k in range(16)]


def paletas(p):
    ids, r = {}, dict(listas={}, alvos={}, faixas=[])
    for a, n in LISTAS.items():
        l = lista(p, a)
        r["listas"][n] = dict(endereco="%06X" % a, itens=[["%03X" % i, "%02X" % s] for i, s in l])
        ids.update((i, None) for i, _ in l)
    for a, n in ALVOS.items():
        l = []
        while p.w(a) != 0xFFFF and a not in (0x8738A,):
            l.append(p.w(a))
            a += 2
        r["alvos"][n] = ["%03X" % i for i in l]
        ids.update((i, None) for i in l)
    for i, s, n in FAIXAS:
        r["faixas"].append(dict(id="%03X" % i, linha="%02X" % s, quantas=n))
        ids.update((i + k, None) for k in range(n))
    r["paletas"] = {"%03X" % i: cor(p, i) for i in sorted(ids)}
    return r


def elenco(p):
    out = []
    for n in range(10):
        a, blocos = p.l(0xB9DFC + 4 * n), []
        while True:
            pos, at = p.w(a), p.b(a + 2)
            a += 3
            t = bytearray()
            while p.b(a) not in (0xFE, 0xFF):
                t.append(p.b(a))
                a += 1
            blocos.append(dict(coluna=(pos - 0x7000) >> 5, linha=pos & 31, atributo="%02X" % at,
                               texto=t.decode("latin1").replace("\r\n", "\n")))
            a += 1
            if p.b(a - 1) == 0xFF:
                break
        out.append(dict(grande=not p.b(0xB9E24 + n), blocos=blocos))
    return out


def objetos(cap, ini, f):
    """Quem existe em cada quadro: rotina, ação e posição ao entrar em cada fase."""
    M = np.memmap(cap + "/ram.bin", np.uint8, "r").reshape(-1, 65536)
    nome = {int(k, 16): v["name"] for k, v in f.items()}
    out, ant = [], {}
    L = lambda r, a: int.from_bytes(r[a:a + 4], "big")
    S = lambda r, a: int.from_bytes(r[a:a + 2], "big", signed=True)
    for q in range(ini, min(len(M), ini + 3700)):
        r = bytes(M[q])
        ag = {}
        for a in [0x8500, *range(0x100, 0x7F00, 0x200)]:
            h = L(r, a)
            if a == 0x8500 or L(r, a + 0x84) == 0x108500:
                if h in nome and nome[h] != "destroy":
                    ag[a] = h
        for a, h in ag.items():
            if ant.get(a) != h:
                e = "" if a == 0x8500 or L(r, a + 0x70) >> 16 != 0x28 else \
                    " ação %03X  x=%d y=%d" % (L(r, a + 0x70) & 0xFFFF, S(r, a + 0x18), S(r, a + 0x1C))
                out.append("%5d  $%06X  %-34s%s" % (q - ini, 0x100000 + a, nome[h], e))
        for a in ant:
            if a not in ag:
                out.append("%5d  $%06X  (fim de %s)" % (q - ini, 0x100000 + a, nome[ant[a]]))
        ant = ag
        if L(r, 0x8500) == 0x8958A:
            break
    return "\n".join(out) + "\n"


def main(prog, bios, cap, ini, gh, out):
    bios, gh = os.path.abspath(bios), os.path.abspath(gh)
    os.makedirs(out, exist_ok=True)
    p = Prog(prog)
    j = analisa(p)
    c = ghidra(prog, bios, gh, j)
    cx = Ctx.__new__(Ctx)
    cx.p, cx.fld = p, fields()
    cx.f = {int(k, 16): v for k, v in j["funcs"].items()}
    cx.c = {int(k, 16): v for k, v in c.items()}
    cena = sorted(a for a in cx.f if LO <= a < HI)
    motor = sorted(a for a in cx.f if a in MOTOR)
    outras = [a for a in cx.f if a not in cena and a not in motor]
    cab = "; Cena do ending após o Omega Rugal (KOF'98)\n; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor\n\n"
    ccab = ('/* Cena do ending após o Omega Rugal (KOF\'98): saída do Ghidra, só para leitura.\n'
            '   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */\n\n')

    def asm(a):
        t = cx.asm(a)
        for k in cx.f:
            t = t.replace(f"#${k:x}, $500(a5)", f"#${k:x}, $500(a5)  ; -> {cx.name(k)}")
        return t
    for n, l in (("cena", cena), ("motor", motor)):
        open(f"{out}/{n}.asm", "w").write(cab + "\n".join(asm(a) for a in l))
        open(f"{out}/{n}.c", "w").write(ccab + "\n".join(cx.csrc(a) for a in l))
    json.dump(paletas(p), open(f"{out}/paletas_rom.json", "w"), indent=1)
    json.dump(elenco(p), open(f"{out}/elenco.json", "w"), indent=1, ensure_ascii=False)
    open(f"{out}/objetos.txt", "w").write(
        "; quadro (0 = 1º da cena), objeto, rotina que passou a rodar\n" + objetos(cap, int(ini), j["funcs"]))
    falta = [cx.name(a) for a in cena + motor if a not in cx.c]
    print(len(cena), "rotinas da cena,", len(motor), "do motor,", len(outras), "do motor sem nome (não exportadas)")
    print("sem C:", falta)


if __name__ == "__main__":
    main(*sys.argv[1:7])
