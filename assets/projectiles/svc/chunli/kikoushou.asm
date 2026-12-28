; Chun-Li: Kikoushou (236236+A, barra)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04EA48, lido por ler_cabecalho_golpe
  04EA48  dc.b     $03, $ff, $ff, $00, $30, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04EA4E  dc.w     $0987, $0996, $000c, $006a   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
kikoushou:   ; $04EA56
  04EA56  jsr      $2603c.l                   ; super_inicio
  04EA5C  bne.b    $4ea64
  04EA5E  jmp      $26e34.l                   ; super_negado
loc_04EA64:
  04EA64  jsr      $2597a.l                   ; especial_inicio
  04EA6A  lea.l    $4ea48(pc), a0
  04EA6E  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04EA74  move.b   $81(a3), $1a4(a4)          ; botao_usado
  04EA7A  move.w   #$a0, $d2(a4)              ; acao_a
  04EA80  move.w   #$a1, $d4(a4)              ; acao_b
  04EA86  jsr      $19f1e.l                   ; carregar_dano
  04EA8C  move.w   #$987, d0
  04EA90  jsr      $8476.l                    ; tocar_som
  04EA96  jsr      $1ae10.l
  04EA9C  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04EAA2  move.w   #$ffff, $78(a4)            ; acao_ant
  04EAA8  jsr      $7146.l                    ; anim_passo
  04EAAE  move.l   #$4eab4, (a4)              ; -> kikoushou_espera_evento

; ----------------------------------------------------------------------
kikoushou_espera_evento:   ; $04EAB4
  04EAB4  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04EABA  beq.w    $4eade                     ; kikoushou_recuperacao
  04EABE  move.w   #$9a5, d0
  04EAC2  jsr      $8476.l                    ; tocar_som
  04EAC8  ori.b    #$2, $e2(a4)               ; est2
  04EACE  andi.b   #$fb, $e4(a4)              ; est4
  04EAD4  jsr      $4eaec(pc)                 ; criar_esfera
  04EAD8  move.l   #$4eade, (a4)              ; -> kikoushou_recuperacao

; ----------------------------------------------------------------------
kikoushou_recuperacao:   ; $04EADE
  04EADE  tst.b    $7c(a4)                    ; quadro_flags
  04EAE2  bpl.w    $4e384                     ; c_animar_corpo
  04EAE6  jmp      $26c12.l                   ; fim_para_parado

; ----------------------------------------------------------------------
criar_esfera:   ; $04EAEC
  04EAEC  lea.l    $4eb20(pc), a0             ; esfera_inicio
  04EAF0  nop
  04EAF2  move.w   $2c(a4), d1                ; camada
  04EAF6  addq.w   #$8, d1
  04EAF8  move.w   $70(a4), d2                ; char_id
  04EAFC  move.w   $d4(a4), d3                ; acao_b
  04EB00  move.w   #$ffd8, d5
  04EB04  move.w   #$4b, d6
  04EB08  jsr      $25a78.l                   ; criar_projetil
  04EB0E  move.l   #$4eb8e, $19c(a1)          ; ao_conectar, -> esfera_acerto
  04EB16  move.l   #$4eb8e, $1a0(a1)          ; rotina_vitima, -> esfera_acerto
  04EB1E  rts

; ----------------------------------------------------------------------
esfera_inicio:   ; $04EB20
  04EB20  move.b   #$3, $f5(a4)               ; est_f5
  04EB26  jsr      $25bf4.l                   ; pai_marca_f3
  04EB2C  move.w   $d2(a4), d0                ; acao_a
  04EB30  add.w    d0, $18(a4)                ; x
  04EB34  move.w   $d4(a4), d0                ; acao_b
  04EB38  add.w    d0, $20(a4)                ; altura
  04EB3C  move.w   #$ffff, $78(a4)            ; acao_ant
  04EB42  jsr      $7146.l                    ; anim_passo
  04EB48  move.l   #$4eb52, (a4)              ; -> esfera_passo
  04EB4E  bra.w    $4e396                     ; c_proj_animar_colidir

; ----------------------------------------------------------------------
esfera_passo:   ; $04EB52
  04EB52  jsr      $25b42.l                   ; seguir_pai
  04EB58  jsr      $25bf4.l                   ; pai_marca_f3
  04EB5E  movea.l  $84(a4), a0                ; pai
  04EB62  btst.b   #$2, $e4(a0)
  04EB68  bne.w    $4eb82
  04EB6C  movea.l  $84(a4), a0                ; pai
  04EB70  jsr      $26c00.l                   ; pai_foi_atingido
  04EB76  bne.w    $4eb82
  04EB7A  tst.b    $7c(a4)                    ; quadro_flags
  04EB7E  bpl.w    $4e396                     ; c_proj_animar_colidir
loc_04EB82:
  04EB82  jsr      $25bee.l                   ; pai_libera_f3
  04EB88  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
esfera_acerto:   ; $04EB8E
  04EB8E  bra.w    $4e3a8                     ; c_voltar_rotina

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
