; Ryu: Shinkuu Hadouken (236236+A/C, barra)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04C752, lido por ler_cabecalho_golpe
  04C752  dc.b     $01, $ff, $ff, $00, $30, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04C758  dc.w     $087a, $087b, $000c, $0073   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
shinkuu:   ; $04C760
  04C760  jsr      $2603c.l                   ; super_inicio
  04C766  bne.b    $4c76e
  04C768  jmp      $26e34.l                   ; super_negado
loc_04C76E:
  04C76E  jsr      $2597a.l                   ; especial_inicio
  04C774  lea.l    $4c752(pc), a0
  04C778  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04C77E  move.b   $81(a3), $1a4(a4)          ; botao_usado
  04C784  move.w   #$a0, $d2(a4)              ; acao_a
  04C78A  move.w   #$9a, $d4(a4)              ; acao_b
  04C790  move.w   #$a3, $d6(a4)              ; acao_c
  04C796  move.l   #$40000, $50(a4)           ; vel_x
  04C79E  btst.b   #$4, $1a4(a4)              ; botao_usado
  04C7A4  bne.w    $4c7b6
  04C7A8  move.b   #$31, $ef(a4)              ; id_acerto
  04C7AE  move.l   #$70000, $50(a4)           ; vel_x
loc_04C7B6:
  04C7B6  jsr      $19f1e.l                   ; carregar_dano
  04C7BC  btst.b   #$0, $31(a4)               ; lado
  04C7C2  bne.b    $4c7c8
  04C7C4  neg.l    $50(a4)                    ; vel_x
loc_04C7C8:
  04C7C8  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04C7CE  move.w   #$ffff, $78(a4)            ; acao_ant
  04C7D4  jsr      $7146.l                    ; anim_passo
  04C7DA  move.l   #$4c7e0, (a4)              ; -> shinkuu_espera_evento

; ----------------------------------------------------------------------
shinkuu_espera_evento:   ; $04C7E0
  04C7E0  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04C7E6  beq.w    $4c83e                     ; shinkuu_recuperacao
  04C7EA  move.w   #$895, d0
  04C7EE  jsr      $8476.l                    ; tocar_som
  04C7F4  lea.l    $4c84c(pc), a0             ; shin_proj_inicio
  04C7F8  nop
  04C7FA  move.w   $2c(a4), d1                ; camada
  04C7FE  addq.w   #$8, d1
  04C800  move.w   #$25, d2
  04C804  move.w   $d4(a4), d3                ; acao_b
  04C808  move.w   #$ffc8, d5
  04C80C  move.w   #$44, d6
  04C810  jsr      $25a78.l                   ; criar_projetil
  04C816  move.l   #$4c8ac, $19c(a1)          ; ao_conectar, -> shin_proj_acerto
  04C81E  move.l   #$4c91e, $1a0(a1)          ; rotina_vitima, -> shin_proj_choque
  04C826  move.w   $d6(a4), $d8(a1)           ; acao_c, acao_d
  04C82C  move.l   $50(a4), $50(a1)           ; vel_x, vel_x
  04C832  move.w   #$4, $138(a1)              ; vida
  04C838  move.l   #$4c83e, (a4)              ; -> shinkuu_recuperacao

; ----------------------------------------------------------------------
shinkuu_recuperacao:   ; $04C83E
  04C83E  tst.b    $7c(a4)                    ; quadro_flags
  04C842  bpl.w    $4c150                     ; r_animar_corpo
  04C846  jmp      $26c12.l                   ; fim_para_parado

; ----------------------------------------------------------------------
shin_proj_inicio:   ; $04C84C
  04C84C  move.b   #$1, $f5(a4)               ; est_f5
  04C852  move.w   $d2(a4), d0                ; acao_a
  04C856  add.w    d0, $18(a4)                ; x
  04C85A  move.w   $d4(a4), d0                ; acao_b
  04C85E  add.w    d0, $20(a4)                ; altura
  04C862  clr.w    $c2(a4)
  04C866  move.w   #$ffff, $78(a4)            ; acao_ant
  04C86C  jsr      $7146.l                    ; anim_passo
  04C872  move.l   #$4c87c, (a4)              ; -> shin_proj_voo
  04C878  bra.w    $4c168                     ; r_proj_animar

; ----------------------------------------------------------------------
shin_proj_voo:   ; $04C87C
  04C87C  jsr      $25bdc.l                   ; pai_marca_projetil
  04C882  tst.w    $c2(a4)
  04C886  bne.w    $4c892
  04C88A  move.l   $50(a4), d0                ; vel_x
  04C88E  add.l    d0, $18(a4)                ; x
loc_04C892:
  04C892  clr.w    $c2(a4)
  04C896  jsr      $19810.l                   ; fora_da_tela
  04C89C  bpl.w    $4c162                     ; r_proj_animar_colidir
  04C8A0  jsr      $25bca.l                   ; pai_libera_projetil
  04C8A6  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
shin_proj_acerto:   ; $04C8AC
  04C8AC  subq.w   #$1, $138(a4)              ; vida
  04C8B0  bmi.w    $4c8ec                     ; shin_proj_fim
  04C8B4  tst.w    $138(a4)                   ; vida
  04C8B8  bne.w    $4c8ce
  04C8BC  move.w   #$9b, $72(a4)              ; acao
  04C8C2  move.w   #$ffff, $78(a4)            ; acao_ant
  04C8C8  jsr      $7146.l                    ; anim_passo
loc_04C8CE:
  04C8CE  move.l   #$4c8d4, (a4)              ; -> shin_proj_entre_acertos

; ----------------------------------------------------------------------
shin_proj_entre_acertos:   ; $04C8D4
  04C8D4  jsr      $25bdc.l                   ; pai_marca_projetil
  04C8DA  subq.b   #$1, $124(a4)              ; timer_124
  04C8DE  bpl.w    $4c16e                     ; r_proj_desenhar
  04C8E2  move.w   #$1, $c2(a4)
  04C8E8  bra.w    $4c174                     ; r_voltar_rotina

; ----------------------------------------------------------------------
shin_proj_fim:   ; $04C8EC
  04C8EC  move.w   $d8(a4), $72(a4)           ; acao_d, acao
  04C8F2  move.w   #$ffff, $78(a4)            ; acao_ant
  04C8F8  jsr      $7146.l                    ; anim_passo
  04C8FE  move.l   #$4c904, (a4)              ; -> shin_proj_impacto

; ----------------------------------------------------------------------
shin_proj_impacto:   ; $04C904
  04C904  jsr      $25bdc.l                   ; pai_marca_projetil
  04C90A  tst.b    $7c(a4)                    ; quadro_flags
  04C90E  bpl.w    $4c168                     ; r_proj_animar
  04C912  jsr      $25bca.l                   ; pai_libera_projetil
  04C918  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
shin_proj_choque:   ; $04C91E
  04C91E  tst.b    $12f(a4)
  04C922  beq.w    $4c92a
  04C926  bra.w    $4c174                     ; r_voltar_rotina
loc_04C92A:
  04C92A  subq.w   #$1, $138(a4)              ; vida
  04C92E  bmi.b    $4c8ec                     ; shin_proj_fim
  04C930  bra.w    $4c174                     ; r_voltar_rotina

; Saltos curtos para o motor, usados pelos bra/bpl acima.

; ----------------------------------------------------------------------
r_animar_corpo:   ; $04C150
  04C150  jmp      $317f0.l
  04C156  jmp      $317f6.l
  04C15C  jmp      $3180e.l

; ----------------------------------------------------------------------
r_proj_animar_colidir:   ; $04C162
  04C162  jmp      $31878.l                   ; proj_animar_colidir

; ----------------------------------------------------------------------
r_proj_animar:   ; $04C168
  04C168  jmp      $31890.l                   ; proj_animar

; ----------------------------------------------------------------------
r_proj_desenhar:   ; $04C16E
  04C16E  jmp      $31896.l                   ; proj_desenhar

; ----------------------------------------------------------------------
r_voltar_rotina:   ; $04C174
  04C174  jmp      $317a6.l                   ; voltar_rotina
  04C17A  rts
