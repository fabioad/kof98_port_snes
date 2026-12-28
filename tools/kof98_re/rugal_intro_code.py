"""Exporta o código da cena antes da luta contra o Omega Rugal: assembly comentado,
C do Ghidra, listas de paletas e a vida dos objetos. Usa ending_code.py, com a
faixa, os nomes e as listas desta cena.

  rugal_intro_code.py <prog.bin> <bios sp-j2> <captura/out> <quadro inicial> <quadros> <ghidra-headless> <saida>
"""
import json
import os
import sys

import ending_code as E
from dis68k import Prog
from report import Ctx, fields

LO, HI = 0x868E8, 0x87F18                       # diretor e objetos da cena
ENTRADA = {0x2B5AE: "entrada_espera_escurecer", 0x2B5E4: "entrada_decide", 0x2DA20: "conta_vencidos"}
CENA = {
    0x868E8: "diretor_inicio", 0x8697E: "diretor_liquido", 0x869E6: "diretor_espera_abrir",
    0x86A10: "diretor_solta_bolhas", 0x86ABA: "diretor_liquido_desce", 0x86B04: "diretor_espera_escurecer",
    0x86B74: "diretor_espera_luz", 0x86B90: "diretor_luz_parada", 0x86BA6: "diretor_caveiras_sobem",
    0x86BD2: "diretor_chiado", 0x86BEA: "diretor_espera_chiado", 0x86C02: "diretor_corta_para_trono",
    0x86C28: "diretor_espera_trono", 0x86C40: "diretor_volta_caveiras", 0x86C6A: "diretor_solta_sangue",
    0x86C8E: "diretor_espera_sangue", 0x86CCE: "diretor_sangue_cheio", 0x86CDA: "diretor_sangue_segura",
    0x86CFA: "diretor_chiado_vermelho", 0x86D2A: "diretor_chiado_vermelho_segura",
    0x86D42: "diretor_trono_vermelho", 0x86D6A: "diretor_trono_vermelho_segura",
    0x86D86: "diretor_volta_sangue", 0x86DD8: "diretor_sangue_parado", 0x86E22: "diretor_espera_penumbra",
    0x86E36: "diretor_espera_caveiras_descerem", 0x86EC8: "diretor_circuito", 0x86F06: "diretor_circuito_pausa",
    0x86F1E: "diretor_espera_circuito_acender", 0x86F44: "diretor_sobe_pelo_circuito",
    0x86F56: "diretor_nucleo", 0x86FA2: "diretor_nucleo_para_branco", 0x86FDA: "diretor_branco",
    0x87000: "diretor_mao", 0x87070: "diretor_mao_aparece", 0x87086: "diretor_espera_destrocos",
    0x870D2: "diretor_mao_apaga", 0x8712C: "diretor_escuro", 0x8716A: "diretor_silhueta",
    0x871B6: "diretor_silhueta_aparece", 0x87206: "diretor_silhueta_escurece",
    0x8721C: "diretor_espera_cortina", 0x87268: "diretor_corpo", 0x8728E: "diretor_sobe_pelo_corpo",
    0x872A6: "diretor_rosto", 0x872F4: "diretor_rosto_para_branco", 0x87314: "diretor_branco_final",
    0x8733A: "diretor_fim", 0x8745A: "diretor_testa_pular",
    0x8748E: "camera_corpo", 0x874AC: "olho", 0x87528: "cortina_preta_abre", 0x8759A: "silhueta",
    0x875D2: "mao", 0x8773C: "destroco_cai", 0x8776A: "circuito_linhas_brilham", 0x877C6: "circuito_acende",
    0x87818: "nucleo", 0x879AA: "camera_circuito", 0x879F6: "liquido", 0x87A3C: "bolha",
    0x87AD4: "luz_vermelha", 0x87B32: "caveiras_sobem", 0x87B9E: "chiado", 0x87BD4: "chiado_pisca",
    0x87C62: "chiado_com_trono", 0x87C8A: "chiado_com_trono_cores", 0x87D7E: "caveiras",
    0x87DA6: "sangue_enchendo", 0x87DEA: "caveiras_descem", 0x87E74: "sangue_desce", **ENTRADA}
# listas (id na tabela $2D77F0, linha de paleta), terminadas em FFFF
LISTAS = {
    0x87372: "caveiras_sangue_e_clarao", 0x873F0: "circuito_e_nucleo", 0x8740C: "circuito", 0x87416: "mao",
    0x87430: "mao_cabos", 0x87436: "silhueta_e_cortina", 0x87440: "silhueta_e_omega", 0x87448: "omega_rugal",
    0x879D0: "liquido", 0x879E0: "liquido_e_bolhas", 0x879E6: "moldura_e_clarao", 0x87ACA: "luz_e_caveiras",
    0x87C50: "chiado_claro", 0x87C56: "chiado_escuro", 0x87C5C: "chiado_vermelho", 0x87D6C: "trono_1",
    0x87D72: "trono_2", 0x87D78: "trono_vermelho"}
# paletas_carrega_faixa(id, linha, quantas): as duas do início e as 6 do brilho das linhas
FAIXAS = [(0xF70, 0x50, 0x20), (0xFB0, 0x70, 0x20)] + [(0xFC0 + i, 0x80, 1) for i in range(6)]


def main(prog, bios, cap, ini, n, gh, out):
    bios, gh = os.path.abspath(bios), os.path.abspath(gh)
    os.makedirs(out, exist_ok=True)
    E.LO, E.HI, E.CENA, E.LISTAS, E.ALVOS, E.FAIXAS = LO, HI, CENA, LISTAS, {}, FAIXAS
    p = Prog(prog)
    j = E.analisa(p)
    c = E.ghidra(prog, bios, gh, j)
    cx = Ctx.__new__(Ctx)
    cx.p, cx.fld = p, fields()
    cx.f = {int(k, 16): v for k, v in j["funcs"].items()}
    cx.c = {int(k, 16): v for k, v in c.items()}
    cena = sorted(a for a in cx.f if LO <= a < HI)
    motor = sorted(a for a in cx.f if a in E.MOTOR and a not in cena)
    outras = sorted(a for a in cx.f if a not in cena and a not in motor and a not in ENTRADA)
    cab = ("; Cena antes da luta contra o Omega Rugal (KOF'98)\n"
           "; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor\n\n")
    ccab = ("/* Cena antes da luta contra o Omega Rugal (KOF'98): saída do Ghidra, só para leitura.\n"
            "   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */\n\n")

    def asm(a):
        t = cx.asm(a)
        for k in cx.f:
            t = t.replace(f"#${k:x}, $500(a5)", f"#${k:x}, $500(a5)  ; -> {cx.name(k)}")
        return t
    for nome, l in (("entrada", sorted(ENTRADA)), ("cena", cena), ("motor", motor)):
        open(f"{out}/{nome}.asm", "w").write(cab + "\n".join(asm(a) for a in l))
        open(f"{out}/{nome}.c", "w").write(ccab + "\n".join(cx.csrc(a) for a in l))
    pal = E.paletas(p)
    del pal["alvos"]
    json.dump(pal, open(f"{out}/paletas_rom.json", "w"), indent=1)
    linhas = [l for l in E.objetos(cap, int(ini), j["funcs"]).splitlines() if int(l.split()[0]) <= int(n)]
    open(f"{out}/objetos.txt", "w").write(
        "; quadro (0 = 1º da cena), objeto, rotina que passou a rodar\n" + "\n".join(linhas) + "\n")
    print(len(cena), "rotinas da cena,", len(motor), "do motor,", len(outras), "do motor sem nome (não exportadas):",
          " ".join("%06X" % a for a in outras))
    print("sem C:", [cx.name(a) for a in [*ENTRADA, *cena, *motor] if a not in cx.c])
    print("sem nome:", [cx.name(a) for a in cena if a not in CENA])
    for k, v in pal["listas"].items():
        print(k, v["endereco"], v["itens"])


if __name__ == "__main__":
    main(*sys.argv[1:8])
