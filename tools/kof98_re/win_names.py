"""Nomes e grupos das rotinas das telas de vitória do KOF'98 (WINNER, depois de
cada batalha, e CONGRATULATIONS!, no fim dos modos de desafio), dados pelo que
cada uma faz (lido no código e conferido nas capturas).
Usado por hud_code.py (5º argumento: win_names)."""
from hud_names import NOMES as _HUD

FAIXA = [(0x8D330, 0x90DE0)]
ALEM = [0x4DE0, 0x4D7E, 0x4932, 0x495E, 0x4FF4, 0x518A, 0x471E, 0x2D914, 0x296D6, 0x76E0, 0x7726, 0x77D4, 0x7438, 0x7444, 0x74E8,
        0x72E4, 0x75B8, 0x75C4, 0x7026, 0x2CC8, 0x2D84, 0x7AF8, 0x7B20, 0x7E34, 0x8314, 0x2EFCA, 0x2E14A, 0x332B0, 0x33A8, 0x3924, 0x3918, 0x1C00, 0x1CAA,
        # camadas criadas por $7AF8
        0x8E510, 0x8E69E, 0x8E7CA, 0x8E81A, 0x8E86A, 0x8E906, 0x8EEF4, 0x8F11C, 0x8F206, 0x8F276,
        0x8F464, 0x8F50E, 0x8F678, 0x90A56, 0x90B24, 0x90C86, 0x90CD0,
        # na ROM, sem quem as chame
        0x8D7DC, 0x8D8AA, 0x8DA76, 0x8F3F4, 0x8F430, 0x8F7AA, 0x8FAC6, 0x907F0,
        # entradas guardadas em +$36 ou escritas por código de fora da faixa
        0x8D360, 0x8F862, 0x8D85E]
FORA = [0x9068C]                                # tabela de posições que o analisador toma por código
SALTOS = []
GRUPOS = [(0x8D330, 0x8F464, "winner"), (0x8F464, 0x8F724, "congratulations"), (0x8F724, 0x8F862, "winner"),
          (0x8F862, 0x90DE0, "congratulations"), (0x2E14A, 0x2E176, "winner"), (0x2EFCA, 0x2F078, "winner"),
          (0x332B0, 0x332C6, "winner"), (0x76E0, 0x78A6, "comum"), (0x4900, 0x5260, "comum"), (0x2CC8, 0x2E20, "comum")]
NOMES = dict(_HUD)
NOMES.update({
    # ---- comuns
    0x4932: "paleta_do_lutador", 0x495E: "paleta_do_lutador_2", 0x4D7E: "paletas_carrega_lista", 0x4DE0: "paletas_carrega",
    0x4FF4: "paletas_soma_brilho", 0x518A: "paletas_carrega_com_desconto", 0x51B6: "paleta_desconta_rgb",
    0x471E: "camada_carrega_paletas", 0x2D914: "camada_envia_tiles", 0x296D6: "camada_apaga_tiles",
    0x7AF8: "camada_cria", 0x7B20: "camada_reserva_sprites", 0x7E34: "camada_posiciona", 0x8314: "camada_zoom",
    0x7438: "texto_grande", 0x7444: "texto_grande_em", 0x74E8: "texto_grande_letra", 0x75B8: "texto_8x16", 0x75C4: "texto_8x16_em",
    0x76E0: "frase_escreve", 0x7726: "frase_escreve_japones", 0x77D4: "frase_escreve_letras",
    0x2CC8: "cortina_fecha", 0x2D84: "cortina_abre", 0x7026: "limpa_fix", 0x33D0: "limpa_objetos", 0x33A8: "sorteia",
    # ---- como o jogo chega à tela e sai dela
    0x2EFCA: "luta_fim_vai_para_winner", 0x2E14A: "winner_fim_proxima_tela", 0x332B0: "conta_times_vencidos",
    # ---- WINNER: controle da tela
    0x8D330: "obj_desenha", 0x8D354: "camada_desenha",
    0x8D360: "winner_entrada", 0x8D3F0: "winner_paletas", 0x8D40C: "winner_escolhe_a_abertura",
    0x8D488: "winner_espera_abertura_longa", 0x8D4B2: "winner_pula_inicio", 0x8D4D8: "winner_pula_fecha_cortina",
    0x8D4FE: "winner_pula_cria_curta", 0x8D518: "winner_espera_fim", 0x8D548: "winner_espera_fim_60",
    0x8D61C: "winner_fim", 0x8E494: "winner_zera_variaveis", 0x8F724: "winner_perdeu_o_chefe",
    # abertura longa (vitória por nocaute)
    0x8D638: "longa_inicio", 0x8D664: "longa_limpa_fix", 0x8D676: "longa_som", 0x8D69A: "longa_cria_clarao",
    0x8D6B0: "longa_espera_clarao", 0x8D6C2: "longa_cria_fundo", 0x8D6DE: "longa_espera_fundo",
    0x8D76E: "longa_espera_retratos", 0x8D7BE: "longa_abre_painel", 0x8D7CA: "longa_espera_frase",
    0x8F764: "longa_pular_com_botao_a",
    # abertura curta (tempo esgotado, ou pulando a longa)
    0x8DBF8: "curta_inicio", 0x8DC26: "curta_cria_tudo", 0x8DCD2: "curta_abre_cortina", 0x8DD1C: "curta_espera_frase",
    # depois da frase
    0x8DD2C: "bonus_escolhe", 0x8DDD0: "bonus_espera_30", 0x8DDFA: "bonus_conta", 0x8DE24: "bonus_espera_60",
    0x8DE58: "winner_tempo_de_leitura", 0x8DE64: "winner_espera_120", 0x8DE78: "winner_pausa", 0x8DE84: "winner_espera_60",
    0x8DE98: "winner_avisa_o_controle",
    0x8DEA8: "bonus_de_time_sem_perder", 0x8DED8: "bonus_enderecos", 0x8DF32: "bonus_desenha", 0x8DF8E: "bonus_desenha_numero",
    0x8E048: "bonus_passa_para_o_total", 0x8E130: "bonus_soma_100", 0x8E15C: "bonus_soma_o_resto",
    0x8F786: "bonus_pular_com_botao_a", 0x8F7AA: "bonus_pular_com_botao_a_b", 0x8F7C0: "bonus_soma_tudo",
    0x8E194: "bonus_sem_tela", 0x8E1BC: "bonus_sem_tela_espera_30", 0x8E1CA: "bonus_sem_tela_soma",
    # clarão e fundo
    0x8E510: "clarao_inicio", 0x8E58E: "clarao_espera_12", 0x8E5D2: "clarao_risco", 0x8E5EC: "clarao_espera_6",
    0x8E628: "clarao_espera_3", 0x8E66C: "clarao_abre", 0x8E694: "clarao_fim",
    0x8DA2E: "ciclo_de_paletas", 0x8DA3A: "ciclo_de_paletas_2",
    0x8E69E: "fundo_inicio", 0x8E6E2: "fundo_monta", 0x8E718: "fundo_espera_clarear", 0x8E73A: "fundo_espera_45",
    0x8E750: "fundo_parado", 0x8E754: "fundo_sai_do_branco", 0x8E782: "fundo_sai_do_branco_2",
    0x8E7CA: "fundo_pronto_inicio", 0x8E7F6: "fundo_pronto_monta", 0x8E816: "fundo_pronto_parado",
    # retrato do vencedor
    0x8EEF4: "retrato_inicio", 0x8EF5A: "retrato_acha_posicao", 0x8EFCE: "retrato_entra", 0x8EFF6: "retrato_chega_devagar",
    0x8F01C: "retrato_parado", 0x8F11C: "retrato_pronto_inicio", 0x8F182: "retrato_pronto_acha_posicao",
    0x8F1CE: "retrato_pronto_parado", 0x8F1D2: "retrato_paletas", 0x8F2E8: "retrato_monta",
    # companheiros
    0x8E32E: "companheiro_inicio", 0x8E460: "companheiro_entra", 0x8E486: "companheiro_parado",
    0x8E20C: "companheiro_pronto_inicio", 0x8E320: "companheiro_pronto_parado",
    # painel e frase
    0x8E86A: "painel_inicio", 0x8E8CC: "painel_espera", 0x8E8DA: "painel_abre",
    0x8E906: "frase_inicio", 0x8E94E: "frase_prepara", 0x8E9DC: "frase_espera_painel", 0x8E9EA: "frase_escreve_inteira",
    0x8EA28: "frase_pronta", 0x8EA2E: "frase_acha_texto", 0x8EA52: "frase_escolhe",
    # sobras: ninguém chama
    0x8D7DC: "sobra_escurece_entrada", 0x8D832: "sobra_escurece_entrada_2", 0x8D8AA: "sobra_escurece_saida",
    0x8D85E: "sobra_escurece_saida_2", 0x8D87C: "sobra_escurece_saida_3", 0x8D8F4: "sobra_paleta_do_vencedor",
    0x8D980: "sobra_paleta_do_companheiro", 0x8DA76: "sobra_texto_com_cursor", 0x8DAB6: "sobra_texto_com_cursor_2",
    0x8DAD8: "sobra_texto_com_cursor_3", 0x8DAFE: "sobra_texto_com_cursor_4", 0x8DB88: "sobra_texto_com_cursor_fim",
    0x8DB9E: "sobra_cursor_posicao", 0x8DBB8: "sobra_texto_letra", 0x8E81A: "sobra_camada", 0x8E84E: "sobra_camada_monta",
    0x8E866: "sobra_camada_parada", 0x8F206: "sobra_companheiro_1", 0x8F276: "sobra_companheiro_2",
    0x8F264: "sobra_companheiro_1_monta", 0x8F272: "sobra_companheiro_1_parado", 0x8F2D4: "sobra_companheiro_2_monta",
    0x8F2E4: "sobra_companheiro_2_parado", 0x8F3F2: "sobra_companheiro_vazio", 0x8F3F4: "sobra_paleta_do_retrato",
    0x8F430: "sobra_numero_do_vencedor", 0x8FAC6: "sobra_bonus_enderecos",
    # ---- fim de luta nos modos de desafio: o tempo somado
    0x8D34E: "desafio_volta", 0x8F862: "desafio_luta_espera", 0x8F872: "desafio_luta_inicio", 0x8F89E: "desafio_luta_fecha_cortina",
    0x8F8E8: "desafio_luta_espera_32", 0x8F8F8: "desafio_luta_abre_cortina", 0x8F920: "desafio_luta_espera_60",
    0x8F9A4: "desafio_tempo_mostra", 0x8F9E8: "desafio_tempo_desenha", 0x8FA66: "desafio_tempo_dois_digitos",
    0x8FAA2: "desafio_bonus",
    # ---- CONGRATULATIONS!: controle da tela
    0x8FB20: "congra_entrada", 0x8FB5C: "congra_cria_letreiro", 0x8FB7E: "congra_espera_letreiro", 0x8FB94: "congra_pisca_1",
    0x8FBBC: "congra_pisca_2", 0x8FBE4: "congra_pisca_3", 0x8FC0C: "congra_pisca_4", 0x8FC2A: "congra_espera_30",
    0x8FC58: "congra_clareia", 0x8FC88: "congra_apaga_letreiro", 0x8FC98: "congra_apaga_letreiro_2", 0x8FCA8: "congra_cria_fundo",
    0x8FCD2: "congra_espera_fundo", 0x8FCDC: "congra_espera_fundo_2", 0x8FCF2: "congra_escolhe_vencedor",
    0x8FE72: "congra_espera_frase", 0x8FE8A: "congra_espera_120", 0x8FEB2: "congra_painel_branco", 0x8FEDC: "congra_painel_preto",
    0x8FEFA: "congra_painel_fecha", 0x8FF26: "congra_painel_apaga", 0x8FF3C: "congra_retrato_para_o_lado",
    0x8FF48: "congra_espera_retrato", 0x8FF58: "congra_cria_quadro", 0x8FF76: "congra_espera_quadro", 0x8FF92: "congra_espera_60",
    0x8FFF8: "congra_mostra_tempo_120", 0x9003E: "recorde_limpa", 0x9004E: "recorde_escreve", 0x90084: "recorde_abre_nome",
    0x900BA: "recorde_espera_nome", 0x900CC: "recorde_fim", 0x900DE: "recorde_pisca_enter_your_name",
    0x90122: "recorde_grava", 0x9015A: "congra_texto_final", 0x90168: "congra_texto_final_espera_90",
    0x9019A: "another_survivor_espera_15", 0x901C6: "another_survivor_espera_120", 0x901F4: "very_good_fight",
    0x90216: "very_good_you_are", 0x90238: "very_good_a", 0x9025A: "very_good_marvelous", 0x9027C: "very_good_player",
    0x9029E: "very_good_espera_120", 0x902A6: "pose_inicio", 0x902CC: "pose_fecha_cortina", 0x90328: "pose_abre_cortina",
    0x90350: "pose_espera_game_over", 0x90362: "pose_espera", 0x90372: "pose_fim", 0x903C0: "recorde_ficha", 0x9044A: "recorde_ficha_parada",
    0x9044C: "recorde_ficha_modo", 0x9047C: "recorde_ficha_tempo", 0x904E2: "recorde_ficha_dois_digitos",
    0x9051E: "recorde_ficha_lutador", 0x90572: "recorde_ficha_nome",
    # objetos e camadas
    0x8F50E: "letreiro_inicio", 0x8F502: "camada_desenha_2", 0x8F5EA: "letreiro_espera_30", 0x8F5F8: "letreiro_entra",
    0x8F622: "letreiro_balanca", 0x8F656: "letreiro_parado", 0x8F66A: "letreiro_fim",
    0x8F5A4: "cor_de_fundo_clareia", 0x8F5B4: "cor_de_fundo_clareia_2",
    0x8F464: "degrade_inicio", 0x8F4B6: "degrade_monta", 0x8F4D6: "degrade_sai_do_branco",
    0x8F678: "winners_inicio", 0x8F706: "winners_rolam",
    0x8FD20: "lutador_inicio", 0x8FDDA: "lutador_entra", 0x8FDFC: "lutador_balanca", 0x8FE34: "lutador_parado",
    0x90A56: "quadro_inicio", 0x90AB8: "quadro_desce", 0x90AE2: "quadro_balanca", 0x909D8: "congra_tempo_desenha",
    0x90B24: "retrato_congra_inicio", 0x90B84: "retrato_congra_acha_posicao", 0x90BF6: "retrato_congra_entra",
    0x90C1E: "retrato_congra_chega_devagar", 0x90C42: "retrato_congra_espera", 0x90C60: "retrato_congra_vai_para_o_lado",
    0x90C82: "retrato_congra_parado", 0x90C86: "sobra_fundo", 0x90CD0: "sobra_fundo_rola", 0x90D54: "sobra_fundo_rola_2",
    0x90D68: "congra_zera_variaveis",
    0x905E6: "game_over_inicio", 0x905F4: "game_over_cria_letra", 0x9069C: "game_over_espera_letras", 0x906B4: "game_over_parado",
    0x906D6: "game_over_letra_inicio", 0x9071A: "game_over_letra_espera", 0x90728: "game_over_letra_vira",
    0x90764: "game_over_letra_balanca", 0x907AC: "game_over_letra_branca", 0x907C6: "game_over_letra_preta",
    0x907E2: "game_over_letra_parada", 0x908B6: "pose_lutador_inicio", 0x90924: "pose_lutador_espera", 0x9097E: "pose_lutador", 0x9099A: "pose_lutador_som",
    # letra que gira e some; ninguém chama
    0x907F0: "sobra_letra_inicio", 0x907FC: "sobra_letra_espera", 0x9080A: "sobra_letra_entra", 0x90836: "sobra_letra_estica",
    0x9085C: "sobra_letra_volta", 0x90882: "sobra_letra_branca", 0x9089C: "sobra_letra_preta", 0x908B2: "sobra_letra_parada",
})


def GRUPO(a):
    return next((g for lo, hi, g in GRUPOS if lo <= a < hi), None)
