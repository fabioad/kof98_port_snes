; Ken: Hadouken (236+A/C)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04D3A2, lido por ler_cabecalho_golpe
  04D3A2  dc.b     $01, $0c, $08, $00, $20, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04D3A8  dc.w     $08cb, $08f0, $000c, $0070   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
hadouken:   ; $04D3B0
  04D3B0  jsr      $2597a.l                   ; especial_inicio
  04D3B6  lea.l    $4d3a2(pc), a0
  04D3BA  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04D3C0  move.b   $7b(a3), $1a4(a4)          ; botao_usado
  04D3C6  move.w   #$87, $d2(a4)              ; acao_a
  04D3CC  move.w   #$90, $d4(a4)              ; acao_b
  04D3D2  move.w   #$a2, $d6(a4)              ; acao_c
  04D3D8  move.l   #$40000, $50(a4)           ; vel_x
  04D3E0  btst.b   #$4, $1a4(a4)              ; botao_usado
  04D3E6  bne.b    $4d408
  04D3E8  move.b   #$21, $ef(a4)              ; id_acerto
  04D3EE  move.w   #$88, $d2(a4)              ; acao_a
  04D3F4  move.w   #$90, $d4(a4)              ; acao_b
  04D3FA  move.w   #$a2, $d6(a4)              ; acao_c
  04D400  move.l   #$70000, $50(a4)           ; vel_x
loc_04D408:
  04D408  jsr      $19f1e.l                   ; carregar_dano
  04D40E  btst.b   #$0, $31(a4)               ; lado
  04D414  bne.b    $4d41a
  04D416  neg.l    $50(a4)                    ; vel_x
loc_04D41A:
  04D41A  move.w   #$8cb, d0
  04D41E  jsr      $8476.l                    ; tocar_som
  04D424  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04D42A  move.w   #$ffff, $78(a4)            ; acao_ant
  04D430  jsr      $7146.l                    ; anim_passo
  04D436  move.l   #$4d43c, (a4)              ; -> hadouken_espera_evento

; ----------------------------------------------------------------------
hadouken_espera_evento:   ; $04D43C
  04D43C  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04D442  beq.w    $4d494                     ; hadouken_recuperacao
  04D446  move.w   #$8f0, d0
  04D44A  jsr      $8476.l                    ; tocar_som
  04D450  lea.l    $313cc.l, a0               ; proj_inicio
  04D456  move.w   $2c(a4), d1                ; camada
  04D45A  addq.w   #$8, d1
  04D45C  move.w   #$25, d2
  04D460  move.w   $d4(a4), d3                ; acao_b
  04D464  move.w   #$ffc8, d5
  04D468  move.w   #$44, d6
  04D46C  jsr      $25a78.l                   ; criar_projetil
  04D472  move.l   #$3141c, $19c(a1)          ; ao_conectar, -> proj_acerto
  04D47A  move.l   #$31440, $1a0(a1)          ; rotina_vitima, -> proj_choque
  04D482  move.w   $d6(a4), $d8(a1)           ; acao_c, acao_d
  04D488  move.l   $50(a4), $50(a1)           ; vel_x, vel_x
  04D48E  move.l   #$4d494, (a4)              ; -> hadouken_recuperacao

; ----------------------------------------------------------------------
hadouken_recuperacao:   ; $04D494
  04D494  tst.b    $7c(a4)                    ; quadro_flags
  04D498  bpl.w    $4d1cc                     ; k_animar_corpo
  04D49C  jmp      $26c12.l                   ; fim_para_parado

; Saltos curtos para o motor.

; ----------------------------------------------------------------------
k_animar_corpo:   ; $04D1CC
  04D1CC  jmp      $317f0.l
  04D1D2  jmp      $317f6.l
  04D1D8  jmp      $3180e.l

; ----------------------------------------------------------------------
k_proj_animar_colidir:   ; $04D1DE
  04D1DE  jmp      $31878.l                   ; proj_animar_colidir

; ----------------------------------------------------------------------
k_proj_animar:   ; $04D1E4
  04D1E4  jmp      $31890.l                   ; proj_animar
  04D1EA  jmp      $31896.l                   ; proj_desenhar

; ----------------------------------------------------------------------
k_voltar_rotina:   ; $04D1F0
  04D1F0  jmp      $317a6.l                   ; voltar_rotina
  04D1F6  rts
