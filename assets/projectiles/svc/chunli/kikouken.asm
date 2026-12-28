; Chun-Li: Kikouken (41236+A fraco parado, +C forte com voo)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04E3B0, lido por ler_cabecalho_golpe
  04E3B0  dc.b     $01, $0c, $08, $00, $20, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04E3B6  dc.w     $0983, $09a0, $000c, $006a   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
kikouken:   ; $04E3BE
  04E3BE  jsr      $2597a.l                   ; especial_inicio
  04E3C4  lea.l    $4e3b0(pc), a0
  04E3C8  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04E3CE  move.b   $79(a3), $1a4(a4)          ; botao_usado
  04E3D4  move.w   #$8c, $d2(a4)              ; acao_a
  04E3DA  move.w   #$9c, $d4(a4)              ; acao_b
  04E3E0  clr.w    $d8(a4)                    ; acao_d
  04E3E4  btst.b   #$4, $1a4(a4)              ; botao_usado
  04E3EA  bne.b    $4e40a
  04E3EC  move.w   #$70, $f6(a4)              ; esquema
  04E3F2  move.b   #$21, $ef(a4)              ; id_acerto
  04E3F8  move.w   #$8d, $d2(a4)              ; acao_a
  04E3FE  move.w   #$a2, $d4(a4)              ; acao_b
  04E404  move.w   #$1, $d8(a4)               ; acao_d
loc_04E40A:
  04E40A  move.l   #$50000, $50(a4)           ; vel_x
  04E412  btst.b   #$0, $31(a4)               ; lado
  04E418  bne.w    $4e420
  04E41C  neg.l    $50(a4)                    ; vel_x
loc_04E420:
  04E420  jsr      $19f1e.l                   ; carregar_dano
  04E426  move.w   #$983, d0
  04E42A  jsr      $8476.l                    ; tocar_som
  04E430  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04E436  move.w   #$ffff, $78(a4)            ; acao_ant
  04E43C  jsr      $7146.l                    ; anim_passo
  04E442  move.l   #$4e448, (a4)              ; -> kikouken_espera_evento

; ----------------------------------------------------------------------
kikouken_espera_evento:   ; $04E448
  04E448  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04E44E  beq.w    $4e46c                     ; kikouken_recuperacao
  04E452  tst.w    $d8(a4)                    ; acao_d
  04E456  beq.w    $4e462
  04E45A  jsr      $4e528(pc)                 ; criar_forte
  04E45E  bra.w    $4e466
loc_04E462:
  04E462  jsr      $4e47a(pc)                 ; criar_fraco
loc_04E466:
  04E466  move.l   #$4e46c, (a4)              ; -> kikouken_recuperacao

; ----------------------------------------------------------------------
kikouken_recuperacao:   ; $04E46C
  04E46C  tst.b    $7c(a4)                    ; quadro_flags
  04E470  bpl.w    $4e384                     ; c_animar_corpo
  04E474  jmp      $26c12.l                   ; fim_para_parado

; ----------------------------------------------------------------------
criar_fraco:   ; $04E47A
  04E47A  move.w   #$9a0, d0
  04E47E  jsr      $8476.l                    ; tocar_som
  04E484  lea.l    $4e4b8(pc), a0             ; fraco_inicio
  04E488  nop
  04E48A  move.w   $2c(a4), d1                ; camada
  04E48E  addq.w   #$8, d1
  04E490  move.w   $70(a4), d2                ; char_id
  04E494  move.w   $d4(a4), d3                ; acao_b
  04E498  move.w   #$0, d5
  04E49C  move.w   #$0, d6
  04E4A0  jsr      $25a78.l                   ; criar_projetil
  04E4A6  move.l   #$4e512, $19c(a1)          ; ao_conectar, -> fraco_acerto
  04E4AE  move.l   #$4e51e, $1a0(a1)          ; rotina_vitima, -> fraco_choque
  04E4B6  rts

; ----------------------------------------------------------------------
fraco_inicio:   ; $04E4B8
  04E4B8  move.b   #$3, $f5(a4)               ; est_f5
  04E4BE  jsr      $25bf4.l                   ; pai_marca_f3
  04E4C4  move.w   $d2(a4), d0                ; acao_a
  04E4C8  add.w    d0, $18(a4)                ; x
  04E4CC  move.w   $d4(a4), d0                ; acao_b
  04E4D0  add.w    d0, $20(a4)                ; altura
  04E4D4  move.w   #$ffff, $78(a4)            ; acao_ant
  04E4DA  jsr      $7146.l                    ; anim_passo
  04E4E0  move.l   #$4e4ea, (a4)              ; -> fraco_passo
  04E4E6  bra.w    $4e396                     ; c_proj_animar_colidir

; ----------------------------------------------------------------------
fraco_passo:   ; $04E4EA
  04E4EA  jsr      $25bf4.l                   ; pai_marca_f3
  04E4F0  movea.l  $84(a4), a0                ; pai
  04E4F4  jsr      $26c00.l                   ; pai_foi_atingido
  04E4FA  bne.w    $4e506
  04E4FE  tst.b    $7c(a4)                    ; quadro_flags
  04E502  bpl.w    $4e396                     ; c_proj_animar_colidir
loc_04E506:
  04E506  jsr      $25bee.l                   ; pai_libera_f3
  04E50C  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
fraco_acerto:   ; $04E512
  04E512  jsr      $25bee.l                   ; pai_libera_f3
  04E518  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
fraco_choque:   ; $04E51E
  04E51E  tst.b    $12f(a4)
  04E522  beq.b    $4e512                     ; fraco_acerto
  04E524  bra.w    $4e3a8                     ; c_voltar_rotina

; ----------------------------------------------------------------------
criar_forte:   ; $04E528
  04E528  move.w   #$9a0, d0
  04E52C  jsr      $8476.l                    ; tocar_som
  04E532  lea.l    $4e56c(pc), a0             ; forte_inicio
  04E536  nop
  04E538  move.w   $2c(a4), d1                ; camada
  04E53C  addq.w   #$8, d1
  04E53E  move.w   $70(a4), d2                ; char_id
  04E542  move.w   $d4(a4), d3                ; acao_b
  04E546  move.w   #$ffd8, d5
  04E54A  move.w   #$44, d6
  04E54E  jsr      $25a78.l                   ; criar_projetil
  04E554  move.l   #$4e5c2, $19c(a1)          ; ao_conectar, -> forte_acerto
  04E55C  move.l   #$4e5f4, $1a0(a1)          ; rotina_vitima, -> forte_choque
  04E564  move.l   $50(a4), $50(a1)           ; vel_x, vel_x
  04E56A  rts

; ----------------------------------------------------------------------
forte_inicio:   ; $04E56C
  04E56C  move.b   #$1, $f5(a4)               ; est_f5
  04E572  jsr      $25bdc.l                   ; pai_marca_projetil
  04E578  move.w   $d2(a4), d0                ; acao_a
  04E57C  add.w    d0, $18(a4)                ; x
  04E580  move.w   $d4(a4), d0                ; acao_b
  04E584  add.w    d0, $20(a4)                ; altura
  04E588  move.w   #$ffff, $78(a4)            ; acao_ant
  04E58E  jsr      $7146.l                    ; anim_passo
  04E594  move.l   #$4e59e, (a4)              ; -> forte_voo
  04E59A  bra.w    $4e396                     ; c_proj_animar_colidir

; ----------------------------------------------------------------------
forte_voo:   ; $04E59E
  04E59E  jsr      $25bdc.l                   ; pai_marca_projetil
  04E5A4  move.l   $50(a4), d0                ; vel_x
  04E5A8  add.l    d0, $18(a4)                ; x
  04E5AC  jsr      $19810.l                   ; fora_da_tela
  04E5B2  bpl.w    $4e396                     ; c_proj_animar_colidir
  04E5B6  jsr      $25bca.l                   ; pai_libera_projetil
  04E5BC  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
forte_acerto:   ; $04E5C2
  04E5C2  jsr      $25bca.l                   ; pai_libera_projetil
  04E5C8  move.w   #$25, $70(a4)              ; char_id
  04E5CE  move.w   #$a2, $72(a4)              ; acao
  04E5D4  move.w   #$ffff, $78(a4)            ; acao_ant
  04E5DA  jsr      $7146.l                    ; anim_passo
  04E5E0  move.l   #$4e5e6, (a4)              ; -> forte_impacto

; ----------------------------------------------------------------------
forte_impacto:   ; $04E5E6
  04E5E6  tst.b    $7c(a4)                    ; quadro_flags
  04E5EA  bpl.w    $4e39c                     ; c_proj_animar
  04E5EE  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
forte_choque:   ; $04E5F4
  04E5F4  tst.b    $12f(a4)
  04E5F8  beq.b    $4e5c2                     ; forte_acerto
  04E5FA  bra.w    $4e3a8                     ; c_voltar_rotina

; Saltos curtos para o motor.

; ----------------------------------------------------------------------
c_animar_corpo:   ; $04E384
  04E384  jmp      $317f0.l
  04E38A  jmp      $317f6.l
  04E390  jmp      $3180e.l

; ----------------------------------------------------------------------
c_proj_animar_colidir:   ; $04E396
  04E396  jmp      $31878.l                   ; proj_animar_colidir

; ----------------------------------------------------------------------
c_proj_animar:   ; $04E39C
  04E39C  jmp      $31890.l                   ; proj_animar

; ----------------------------------------------------------------------
c_proj_desenhar:   ; $04E3A2
  04E3A2  jmp      $31896.l                   ; proj_desenhar

; ----------------------------------------------------------------------
c_voltar_rotina:   ; $04E3A8
  04E3A8  jmp      $317a6.l                   ; voltar_rotina
  04E3AE  rts
