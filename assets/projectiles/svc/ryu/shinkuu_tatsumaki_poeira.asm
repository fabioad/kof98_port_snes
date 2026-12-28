; Ryu: Shinkuu Tatsumaki (214214+B, barra), criação da poeira
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04C57A, lido por ler_cabecalho_golpe
  04C57A  dc.b     $02, $ff, $ff, $00, $32, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04C580  dc.w     $0896, $087c, $000c, $006b   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
shinkuu_tatsu:   ; $04C588
  04C588  jsr      $2603c.l                   ; super_inicio
  04C58E  bne.b    $4c596
  04C590  jmp      $26e34.l                   ; super_negado
loc_04C596:
  04C596  jsr      $2597a.l                   ; especial_inicio
  04C59C  lea.l    $4c57a(pc), a0
  04C5A0  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04C5A6  move.b   $7f(a3), $1a4(a4)          ; botao_usado
  04C5AC  move.w   #$10, $d2(a4)              ; acao_a
  04C5B2  move.l   #$10000, $58(a4)           ; vel_y
  04C5BA  move.l   #$fffff000, $5c(a4)        ; gravidade
  04C5C2  move.l   #$0, $ca(a4)
  04C5CA  move.l   #$8000, $ce(a4)
  04C5D2  btst.b   #$5, $1a4(a4)              ; botao_usado
  04C5D8  bne.b    $4c5e0
  04C5DA  move.b   #$33, $ef(a4)              ; id_acerto
loc_04C5E0:
  04C5E0  jsr      $19f1e.l                   ; carregar_dano
  04C5E6  jsr      $1ae4e.l
  04C5EC  move.w   #$aa, $72(a4)              ; acao
  04C5F2  move.w   #$ffff, $78(a4)            ; acao_ant
  04C5F8  jsr      $7146.l                    ; anim_passo
  04C5FE  move.l   #$4c604, (a4)              ; -> tatsu_preparo

; ----------------------------------------------------------------------
tatsu_preparo:   ; $04C604
  04C604  tst.b    $7c(a4)                    ; quadro_flags
  04C608  bpl.w    $4c150                     ; r_animar_corpo
  04C60C  move.w   #$896, d0
  04C610  jsr      $8476.l                    ; tocar_som
  04C616  move.w   #$87c, d0
  04C61A  jsr      $8476.l                    ; tocar_som
  04C620  jsr      $4c6e6(pc)                 ; criar_poeira
  04C624  ori.b    #$80, $e0(a4)              ; est0
  04C62A  move.b   #$ff, $27a(a4)
  04C630  move.w   #$ab, $72(a4)              ; acao
  04C636  move.w   #$ffff, $78(a4)            ; acao_ant
  04C63C  jsr      $7146.l                    ; anim_passo
  04C642  move.l   #$4c648, (a4)              ; -> tatsu_sobe

; ----------------------------------------------------------------------
tatsu_sobe:   ; $04C648
  04C648  jsr      $26bc0.l
  04C64E  jsr      $cac.l                     ; gravidade_passo
  04C654  subq.w   #$1, $d2(a4)               ; acao_a
  04C658  bpl.w    $4c150                     ; r_animar_corpo
  04C65C  move.l   #$4c662, (a4)              ; -> tatsu_gira

; ----------------------------------------------------------------------
tatsu_gira:   ; $04C662
  04C662  jsr      $26bc0.l
  04C668  tst.b    $7c(a4)                    ; quadro_flags
  04C66C  bpl.w    $4c150                     ; r_animar_corpo
  04C670  ori.b    #$80, $95(a4)
  04C676  move.b   #$1, $27a(a4)
  04C67C  andi.b   #$7f, $e0(a4)              ; est0
  04C682  move.w   #$7b, $f6(a4)              ; esquema
  04C688  move.l   $ca(a4), d0
  04C68C  move.l   d0, $58(a4)                ; vel_y
  04C690  move.l   $ce(a4), d0
  04C694  move.l   d0, $5c(a4)                ; gravidade
  04C698  move.w   #$ac, $72(a4)              ; acao
  04C69E  move.w   #$ffff, $78(a4)            ; acao_ant
  04C6A4  jsr      $7146.l                    ; anim_passo
  04C6AA  move.l   #$4c6b0, (a4)              ; -> tatsu_desce

; ----------------------------------------------------------------------
tatsu_desce:   ; $04C6B0
  04C6B0  jsr      $cac.l                     ; gravidade_passo
  04C6B6  bne.w    $4c150                     ; r_animar_corpo
  04C6BA  ori.b    #$2, $e2(a4)               ; est2
  04C6C0  jsr      $2abd0.l
  04C6C6  move.w   #$ad, $72(a4)              ; acao
  04C6CC  jsr      $7146.l                    ; anim_passo
  04C6D2  move.l   #$4c6d8, (a4)              ; -> tatsu_pouso

; ----------------------------------------------------------------------
tatsu_pouso:   ; $04C6D8
  04C6D8  tst.b    $7c(a4)                    ; quadro_flags
  04C6DC  bpl.w    $4c150                     ; r_animar_corpo
  04C6E0  jmp      $26c12.l                   ; fim_para_parado

; ----------------------------------------------------------------------
criar_poeira:   ; $04C6E6
  04C6E6  clr.b    $95(a4)
  04C6EA  lea.l    $4c70e(pc), a0             ; poeira_inicio
  04C6EE  nop
  04C6F0  move.w   $2c(a4), d1                ; camada
  04C6F4  addq.w   #$8, d1
  04C6F6  move.w   #$25, d2
  04C6FA  move.w   #$3d, d3
  04C6FE  move.w   #$0, d5
  04C702  move.w   #$0, d6
  04C706  jsr      $25a78.l                   ; criar_projetil
  04C70C  rts

; ----------------------------------------------------------------------
poeira_inicio:   ; $04C70E
  04C70E  move.b   #$3, $f5(a4)               ; est_f5
  04C714  jsr      $25b42.l                   ; seguir_pai
  04C71A  move.w   #$ffff, $78(a4)            ; acao_ant
  04C720  jsr      $7146.l                    ; anim_passo
  04C726  move.l   #$4c72c, (a4)              ; -> poeira_passo

; ----------------------------------------------------------------------
poeira_passo:   ; $04C72C
  04C72C  movea.l  $84(a4), a0                ; pai
  04C730  btst.b   #$2, $e2(a0)
  04C736  bne.w    $4c74c
  04C73A  jsr      $26c00.l                   ; pai_foi_atingido
  04C740  bne.w    $4c74c
  04C744  tst.b    $95(a0)
  04C748  bpl.w    $4c168                     ; r_proj_animar
loc_04C74C:
  04C74C  jmp      $938.l                     ; apagar_objeto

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
