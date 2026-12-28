; Ryu: Hadouken (236+A/C)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04C2F6, lido por ler_cabecalho_golpe
  04C2F6  dc.b     $01, $0c, $08, $00, $20, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04C2FC  dc.w     $0875, $0890, $000c, $0070   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
hadouken:   ; $04C304
  04C304  jsr      $2597a.l                   ; especial_inicio
  04C30A  lea.l    $4c2f6(pc), a0
  04C30E  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04C314  move.b   $7b(a3), $1a4(a4)          ; botao_usado
  04C31A  move.w   #$87, $d2(a4)              ; acao_a
  04C320  move.w   #$90, $d4(a4)              ; acao_b
  04C326  move.w   #$a2, $d6(a4)              ; acao_c
  04C32C  move.l   #$40000, $50(a4)           ; vel_x
  04C334  btst.b   #$4, $1a4(a4)              ; botao_usado
  04C33A  bne.b    $4c35c
  04C33C  move.b   #$21, $ef(a4)              ; id_acerto
  04C342  move.w   #$88, $d2(a4)              ; acao_a
  04C348  move.w   #$90, $d4(a4)              ; acao_b
  04C34E  move.w   #$a2, $d6(a4)              ; acao_c
  04C354  move.l   #$70000, $50(a4)           ; vel_x
loc_04C35C:
  04C35C  jsr      $19f1e.l                   ; carregar_dano
  04C362  btst.b   #$0, $31(a4)               ; lado
  04C368  bne.b    $4c36e
  04C36A  neg.l    $50(a4)                    ; vel_x
loc_04C36E:
  04C36E  move.w   #$875, d0
  04C372  jsr      $8476.l                    ; tocar_som
  04C378  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04C37E  move.w   #$ffff, $78(a4)            ; acao_ant
  04C384  jsr      $7146.l                    ; anim_passo
  04C38A  move.l   #$4c390, (a4)              ; -> hadouken_espera_evento

; ----------------------------------------------------------------------
hadouken_espera_evento:   ; $04C390
  04C390  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04C396  beq.w    $4c3e8                     ; hadouken_recuperacao
  04C39A  move.w   #$890, d0
  04C39E  jsr      $8476.l                    ; tocar_som
  04C3A4  lea.l    $313cc.l, a0               ; proj_inicio
  04C3AA  move.w   $2c(a4), d1                ; camada
  04C3AE  addq.w   #$8, d1
  04C3B0  move.w   #$25, d2
  04C3B4  move.w   $d4(a4), d3                ; acao_b
  04C3B8  move.w   #$ffc8, d5
  04C3BC  move.w   #$44, d6
  04C3C0  jsr      $25a78.l                   ; criar_projetil
  04C3C6  move.l   #$3141c, $19c(a1)          ; ao_conectar, -> proj_acerto
  04C3CE  move.l   #$31440, $1a0(a1)          ; rotina_vitima, -> proj_choque
  04C3D6  move.w   $d6(a4), $d8(a1)           ; acao_c, acao_d
  04C3DC  move.l   $50(a4), $50(a1)           ; vel_x, vel_x
  04C3E2  move.l   #$4c3e8, (a4)              ; -> hadouken_recuperacao

; ----------------------------------------------------------------------
hadouken_recuperacao:   ; $04C3E8
  04C3E8  tst.b    $7c(a4)                    ; quadro_flags
  04C3EC  bpl.w    $4c150                     ; r_animar_corpo
  04C3F0  jmp      $26c12.l                   ; fim_para_parado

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
