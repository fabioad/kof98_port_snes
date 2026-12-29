"""Nomes e grupos das rotinas da seleção de lutadores e da ORDER SELECT do
KOF'98, dados pelo que cada uma faz (lido no código e conferido nas capturas).
Usado por hud_code.py (5º argumento: sel_names)."""
from hud_names import KOF, NOMES as _HUD

# a tela THE NEXT COMPETITOR ($29FD0-$2AA2A, $2AB30-$2AFFC), que fica entre as duas, está fora; THE KING OF
# FIGHTERS entra só como referência: o código dela já está em assets/arcade_hud
FAIXA = [(0x27476, 0x27A98), (0x27CC8, 0x29702), (0x29F9E, 0x29FCA), (0x2AA2A, 0x2AB30), (0x2AFFC, 0x2DB90)]
KOF_SO = [a for a in KOF if 0x27CC8 <= a <= 0x280C4 or 0x28116 <= a < 0x281EC or 0x28292 <= a < 0x28304]
ALEM = [0x4D50, 0x4DE0, 0x4FF4, 0x5A74, 0x5ADC, 0x5964, 0x72D8, 0x7438, 0x75B8, 0x7AF8, 0x11988, 0x119CE, 0x2732E,
        0x826AE, 0x96286, 0x96298, 0x963B0, 0x964DE, 0x27A56,
        0x2BF10, 0x2C39A, 0x2C7C6, 0x2CCE8, 0x2CEF6,             # guardados em +$36: para onde ir depois da roleta
        0x281EC, 0x28242, 0x2825C, 0x28276, 0x280DA, 0x28CB0, 0x28CE6, 0x28D1E, 0x28FDA, 0x290BE,
        0x2BAF0, 0x2B7BC, 0x2B814, 0x2BA32, 0x2BA40, 0x2BD2E, 0x2BD72, 0x2BE06, 0x2C2BE, 0x2C6E0, 0x2CBF8,
        0x2AA2A, 0x2AAC4, 0x2AAA0, 0x2D264, 0x2D2A4, 0x2D2E4, 0x2D324, 0x2D3C6, 0x2D452, 0x292F6, 0x28A24, 0x28B2C,
        0x2C0AC, 0x2C1F8, 0x2D190, 0x27476, 0x274E0, 0x29F9E, 0x2D984, 0x2DA38,
        0x27CC8, 0x28092, 0x28116, 0x28178, 0x2819E, 0x281C4, 0x28292, 0x282DE]
SALTOS = [0x27A96, 0x2B826, 0x2CEFA]                             # jmp/jsr (a0) por tabela ou por +$36
GRUPOS = [
    (0x27CC8, 0x280DA, "the_king_of_fighters"), (0x28116, 0x281EC, "the_king_of_fighters"),
    (0x28292, 0x28304, "the_king_of_fighters"),
    (0x27476, 0x27A98, "select_players"), (0x280C4, 0x2968C, "select_players"), (0x2968C, 0x296A4, "select_players"),
    (0x296A4, 0x296B2, "comum"), (0x296B2, 0x29702, "comum"), (0x29F9E, 0x29FCA, "comum"),
    (0x2AA2A, 0x2AB30, "order_select"), (0x2AFFC, 0x2D808, "order_select"), (0x96286, 0x96600, "order_select"),
    (0x2D808, 0x2DB90, "comum"),
]
NOMES = {k: v for k, v in _HUD.items() if k < 0x27CC8 or k >= 0x2F000 or k in KOF_SO}
NOMES.update({
    0x2732E: "obj_mostra_sprite", 0x27338: "camada_cria", 0x27366: "obj_cria", 0x2736A: "obj_cria_com_prioridade",
    0x4FF4: "paletas_soma_brilho", 0x72D8: "texto_8x8", 0x7438: "texto_8x16", 0x75B8: "texto_8x16_so_cor",
    # ---- seleção de lutadores: controle da tela
    0x27476: "sel_entrada", 0x274A6: "sel_entrada_2", 0x274E0: "sel_continua", 0x27558: "sel_limpa_e_prepara",
    0x27596: "sel_prepara", 0x27676: "sel_monta", 0x277A2: "sel_comeca_a_contar", 0x277B2: "sel_conta_tempo",
    0x277F0: "sel_espera_os_dois_lados", 0x27806: "sel_saida_pausa_30", 0x27868: "sel_saida_grade_branca",
    0x278A4: "sel_saida_grade_preta", 0x278D2: "sel_saida_grade_encolhe", 0x27940: "sel_saida_escurece",
    0x27984: "sel_fim", 0x27A56: "sel_fim_modo_7",
    0x280DA: "letras_kof_inicio", 0x280EC: "letras_kof_rolam", 0x280F8: "letras_kof_espera_2",
    0x281EC: "grade_sai_parte_f5", 0x28242: "grade_sai_parte_f4", 0x2825C: "grade_sai_parte_f6",
    0x28276: "grade_sai_parte_f7", 0x28204: "grade_sai_espera", 0x28216: "grade_sai_encolhe", 0x2823C: "grade_sai_fim",
    0x28304: "paleta_transicao_cria",
    # ---- objeto do jogador: cursor e escolhas
    0x2833C: "cursor_inicio", 0x2843A: "cursor_cria_modo", 0x28460: "cursor_cria_retratos",
    0x284C0: "cursor_le_controle", 0x286E4: "grade_lutador_sob_o_cursor", 0x28878: "cursor_pisca",
    0x2892A: "cor_evita_repetida", 0x289AE: "sorteio_espera_30", 0x289B8: "sorteio_escolhe_um",
    0x28A12: "sorteio_espera_20", 0x28A24: "cursor_ja_escolhido", 0x28B2A: "cursor_parado", 0x28B2C: "cursor_terminou",
    0x28B80: "cursor_parado_2", 0x28B82: "time_reconhece", 0x28BE6: "time_conta_se_pertence",
    0x28CB0: "retrato_3_inicio", 0x28CE6: "retrato_2_inicio", 0x28D1E: "retrato_1_inicio", 0x28D4C: "retrato_segue_o_cursor",
    0x28DFE: "retrato_troca_lutador", 0x28F38: "retrato_pisca", 0x28F6E: "retrato_escurece", 0x28F84: "retrato_espera_saida",
    0x28FA2: "retrato_sai_espera", 0x28FB8: "retrato_sai_desliza",
    0x28FDA: "letreiro_mode_select_inicio", 0x28FE6: "letreiro_espera", 0x2904E: "letreiro_mode_select_mostra",
    0x29068: "letreiro_espera_modo", 0x290A4: "letreiro_player_select_mostra",
    0x290BE: "modo_inicio", 0x29158: "modo_entra", 0x2919C: "modo_espera_escolha", 0x291B6: "modo_sai",
    0x29272: "modo_vira_extra", 0x292C6: "modo_vira_advanced",
    0x292F6: "cpu_inicio", 0x29320: "cpu_inicio_2", 0x2935E: "cpu_escolhe_time", 0x294D0: "cpu_parado",
    0x2968C: "treino_le_controle_do_outro", 0x296A4: "sorteia_ate", 0x296D6: "planos_apaga_tiles", 0x2D914: "cenario_envia_tiles", 0x29F9E: "paleta_do_lutador",
    # ---- ORDER SELECT: controle da tela
    0x2AFFC: "ordem_prepara", 0x2B07E: "ordem_monta_fundo", 0x2B162: "ordem_espera_clarear", 0x2B180: "ordem_espera_paineis",
    0x2B1A2: "ordem_espera_5", 0x2B1B4: "ordem_espera_vs_e_cria_lutadores", 0x2B2C0: "ordem_cria_titulo",
    0x2B320: "ordem_titulo_branco", 0x2B348: "ordem_titulo_preto", 0x2B3A0: "ordem_conta_tempo",
    0x2B41E: "ordem_espera_os_dois_lados", 0x2B434: "ordem_saida_pausa_30", 0x2B45C: "ordem_saida_branco",
    0x2B484: "ordem_saida_preto", 0x2B4BE: "ordem_saida_paineis_abrem", 0x2B4DE: "ordem_cria_cenario",
    0x2B51E: "ordem_espera_cenario", 0x2B536: "ordem_espera_5_b", 0x2B5AE: "ordem_clarao", 0x2B5E4: "ordem_decide_proxima_tela",
    0x2B616: "ordem_fim", 0x2B63C: "ordem_fim_espera_cortina", 0x2B76C: "ordem_fim_espera_som",
    0x2AA2A: "paineis_entram", 0x2AA6E: "paineis_entram_voltam", 0x2AA8C: "paineis_entram_param", 0x2AAA0: "paineis_no_lugar",
    0x2AAC4: "paineis_abrem", 0x2AAD0: "paineis_abrem_recuo", 0x2AAEE: "paineis_abrem_2", 0x2AAFA: "paineis_abrem_avanco",
    0x2AB18: "paineis_abertos",
    0x2B7BC: "titulo_sai", 0x2B7C8: "titulo_achata", 0x2B7E6: "titulo_achata_2", 0x2B7FA: "titulo_apaga",
    0x2B808: "titulo_sai_fim",
    0x2B814: "battle_in_inicio", 0x2B8A8: "cenario_abre", 0x2B8C2: "cenario_abre_cresce", 0x2B946: "battle_in_espera_clarear",
    0x2B998: "battle_in_mostra_45", 0x2B9FA: "battle_in_paineis_fecham", 0x2BA0E: "battle_in_paineis_abrem",
    0x2BA30: "battle_in_parado", 0x2BA32: "letreiro_battle_in", 0x2BA40: "letreiro_pais", 0x2BA6A: "letreiro_branco",
    0x2BA86: "letreiro_preto", 0x2BA98: "tempo_apaga",
    0x2BAF0: "cenario_escolha_inicio", 0x2BB2A: "cenario_escolha_monta", 0x2BB78: "cenario_escolha_le_controle",
    0x2BCB4: "cenario_escolhido_pisca", 0x2BCCC: "cenario_escolhido_pisca_2", 0x2BD1C: "cenario_sorteia",
    0x2BD2E: "moldura_inicio", 0x2BD46: "moldura_mostra", 0x2BD50: "cenario_lista_de_paletas",
    0x2BD72: "vs_inicio", 0x2BD90: "vs_entra", 0x2BDAC: "vs_branco", 0x2BDC8: "vs_parado", 0x2BDD8: "vs_achata",
    0x2BDF2: "vs_achata_2", 0x2BE02: "vs_fim",
    0x96286: "cenario_da_luta_0", 0x96298: "cenario_da_luta_1p", 0x963B0: "cenario_da_luta_2p", 0x964DE: "cenario_grava",
    # ---- ORDER SELECT: a fila de lutadores (frente, meio, fundo) e a ordem
    0x2BE06: "fila_frente_inicio", 0x2BE9A: "fila_frente_cai", 0x2BF10: "fila_frente_pronto", 0x2BF2A: "fila_frente_espera",
    0x2BF4A: "fila_frente", 0x2BF7E: "frente_vai_para_o_fundo", 0x2BF9A: "frente_vai_para_o_fundo_2",
    0x2BFAA: "frente_vai_para_o_fundo_3", 0x2BFBA: "frente_vai_para_o_fundo_4", 0x2BFD8: "frente_vai_para_o_meio",
    0x2C02C: "ordem_1_branco", 0x2C04A: "ordem_1_preto", 0x2C066: "ordem_1_sobe", 0x2C0AC: "ordem_1_no_lugar",
    0x2C0B2: "ordem_1_espera", 0x2C0CE: "ordem_1_saida_branco", 0x2C0EA: "ordem_1_saida_preto", 0x2C100: "ordem_1_sai",
    0x2C10C: "ordem_1_recua", 0x2C138: "ordem_1_escurece", 0x2C144: "ordem_1_avanca", 0x2C16A: "ordem_1_na_borda",
    0x2C19E: "ordem_1_espera_cenario", 0x2C1CA: "ordem_1_sai_da_tela",
    0x2C1F8: "single_inicio", 0x2C222: "single_espera_60", 0x2C250: "single_branco", 0x2C26E: "single_preto",
    0x2C28C: "single_branco_2", 0x2C2AA: "single_preto_2",
    0x2C2BE: "fila_meio_inicio", 0x2C342: "fila_meio_espera_6", 0x2C39A: "fila_meio_pronto", 0x2C3A8: "fila_meio_espera",
    0x2C3C8: "fila_meio", 0x2C3F2: "meio_vai_para_a_frente", 0x2C42C: "meio_vai_para_o_fundo",
    0x2C466: "meio_vira_frente_de_2", 0x2C4A2: "fila_de_2_frente", 0x2C4C4: "frente_de_2_vai_para_tras",
    0x2C518: "ordem_2_branco", 0x2C536: "ordem_2_preto", 0x2C552: "ordem_2_sobe", 0x2C598: "ordem_2_espera",
    0x2C5B4: "ordem_2_saida_branco", 0x2C5D0: "ordem_2_saida_preto", 0x2C5E6: "ordem_2_sai", 0x2C5F2: "ordem_2_recua",
    0x2C61E: "ordem_2_escurece", 0x2C62A: "ordem_2_avanca", 0x2C650: "ordem_2_na_borda", 0x2C684: "ordem_2_espera_cenario",
    0x2C6B0: "ordem_2_sai_da_tela",
    0x2C6E0: "fila_fundo_inicio", 0x2C75A: "fila_fundo_espera_12", 0x2C76A: "fila_fundo_cai", 0x2C7C6: "fila_fundo_pronto",
    0x2C7E6: "fila_fundo_espera", 0x2C80A: "fila_fundo", 0x2C834: "fundo_vai_para_o_meio", 0x2C878: "fundo_vai_para_a_frente",
    0x2C888: "fundo_vai_para_a_frente_2", 0x2C898: "fundo_vai_para_a_frente_3", 0x2C8AE: "fundo_vai_para_a_frente_4",
    0x2C8D2: "fundo_vira_tras_de_2", 0x2C906: "fila_de_2_tras", 0x2C928: "tras_de_2_vai_para_a_frente",
    0x2C976: "ordem_3_espera_4", 0x2C98C: "ordem_3_desce", 0x2C9D8: "ordem_3_espera", 0x2C9F4: "ordem_3_saida_branco",
    0x2CA10: "ordem_3_saida_preto", 0x2CA26: "ordem_3_sai", 0x2CA32: "ordem_3_recua", 0x2CA5E: "ordem_3_escurece",
    0x2CA6A: "ordem_3_avanca", 0x2CA90: "ordem_3_na_borda", 0x2CAC4: "ordem_3_espera_cenario", 0x2CAF0: "ordem_3_sai_da_tela",
    0x2CB1E: "retrato_grande_carrega", 0x2CB5E: "retrato_grande_brilho", 0x2CB8E: "time_acha_posicao",
    0x2CBBE: "lutador_versao_orochi", 0x2CEFC: "lutador_versao_normal",
    0x2CBF8: "roulette_start_inicio", 0x2CC42: "roulette_start_entra", 0x2CC86: "roulette_start_branco",
    0x2CCA2: "roulette_start_preto", 0x2CCC2: "roulette_start_mostra_50", 0x2CCD2: "roulette_start_achata",
    0x2CCE8: "roleta_inicio", 0x2CD00: "roleta_espera_15", 0x2CD2A: "roleta_gira", 0x2CE38: "roleta_para_branco",
    0x2CE56: "roleta_para_normal", 0x2CE74: "roleta_para_branco_2", 0x2CEEC: "roleta_espera_10", 0x2CEF6: "roleta_fim",
    # ---- ORDER SELECT: o jogador e os painéis
    0x2CF2C: "ordem_jogador_inicio", 0x2CF6E: "ordem_jogador_espera_fila", 0x2CFAA: "ordem_jogador_espera_painel",
    0x2CFC0: "ordem_jogador_le_controle", 0x2D190: "ordem_jogador_confirma", 0x2D1C0: "ordem_jogador_confirma_2",
    0x2D1C8: "ordem_jogador_proximo", 0x2D1DC: "ordem_jogador_espera_6", 0x2D22A: "ordem_jogador_parado",
    0x2D22C: "afinidade_monta_carinha", 0x2D264: "numero_1", 0x2D294: "numero_1_mostra", 0x2D2A4: "numero_2",
    0x2D2D4: "numero_2_mostra", 0x2D2E4: "numero_3", 0x2D314: "numero_3_mostra", 0x2D324: "ordem_jogador_single",
    0x2D342: "ordem_jogador_single_espera", 0x2D3C6: "ordem_cpu_decide",
    0x2D452: "painel_1st_inicio", 0x2D494: "painel_1st_entra", 0x2D4D6: "painel_1st_branco", 0x2D4E8: "painel_1st_branco_2",
    0x2D504: "painel_1st_preto", 0x2D526: "painel_1st_mostra", 0x2D538: "painel_1st_achata", 0x2D552: "painel_1st_achata_2",
    0x2D560: "painel_vira_2nd", 0x2D572: "painel_vira_2nd_espera", 0x2D582: "painel_2nd_abre", 0x2D59C: "painel_2nd_branco",
    0x2D5BE: "painel_2nd_branco_2", 0x2D5DA: "painel_2nd_preto", 0x2D5FC: "painel_2nd_mostra", 0x2D610: "painel_2nd_achata",
    0x2D62A: "painel_2nd_achata_2", 0x2D638: "painel_fim",
    0x2D67A: "retrato_pequeno_pisca", 0x2D6B0: "retrato_pequeno_escurece", 0x2D6C6: "retrato_pequeno_espera",
    0x2D6D6: "retrato_pequeno_sai", 0x2D6F0: "retrato_pequeno_desliza",
    # ---- comuns às duas
    0x2D808: "tempo_desenha", 0x2D880: "tempo_ajuste_do_6", 0x2D88E: "tempo_ajuste_do_7", 0x2D89C: "tempo_desenha_digito",
    0x2D948: "cenario_troca_tiles", 0x2D984: "tela_zera_1", 0x2D9AA: "tela_zera_2", 0x2DA20: "times_vencidos_conta",
    0x2DA38: "lados_escolha_zera", 0x2DA96: "cor_do_outro_lado",
    0x27A98: "estatistica_modo_7", 0x33D0: "limpa_objetos", 0x3998: "limpa_sprites", 0x7026: "limpa_fix",
    0x826AE: "texto_apaga",
})


def GRUPO(a):
    return next((g for lo, hi, g in GRUPOS if lo <= a < hi), None)
