; Ryu: Shakunetsu Hadouken (41236+A/C)
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)

; ----------------------------------------------------------------------
cabecalho:   ; $04CA6C, lido por ler_cabecalho_golpe
  04CA6C  dc.b     $0b, $0c, $08, $00, $28, $02   ; voz_ba, ganho_erro, ganho_acerto, idx_pontos, id_acerto, $1BB
  04CA72  dc.w     $0861, $0894, $000c, $0070   ; vozes ($1BC, $1BE, $1C0), esquema


; ----------------------------------------------------------------------
shakunetsu:   ; $04CA7A
  04CA7A  jsr      $2597a.l                   ; especial_inicio
  04CA80  lea.l    $4ca6c(pc), a0
  04CA84  jsr      $25a2e.l                   ; ler_cabecalho_golpe
  04CA8A  move.b   $83(a3), $1a4(a4)          ; botao_usado
  04CA90  move.w   #$97, $d2(a4)              ; acao_a
  04CA96  move.w   #$93, $d4(a4)              ; acao_b
  04CA9C  move.l   #$40000, $50(a4)           ; vel_x
  04CAA4  move.b   #$29, $d8(a4)              ; acao_d
  04CAAA  btst.b   #$4, $1a4(a4)              ; botao_usado
  04CAB0  bne.b    $4cacc
  04CAB2  move.b   #$2a, $ef(a4)              ; id_acerto
  04CAB8  move.b   #$2b, $d8(a4)              ; acao_d
  04CABE  move.w   #$98, $d2(a4)              ; acao_a
  04CAC4  move.l   #$70000, $50(a4)           ; vel_x
loc_04CACC:
  04CACC  jsr      $19f1e.l                   ; carregar_dano
  04CAD2  btst.b   #$0, $31(a4)               ; lado
  04CAD8  bne.b    $4cade
  04CADA  neg.l    $50(a4)                    ; vel_x
loc_04CADE:
  04CADE  move.w   #$861, d0
  04CAE2  jsr      $8476.l                    ; tocar_som
  04CAE8  move.w   $d2(a4), $72(a4)           ; acao_a, acao
  04CAEE  move.w   #$ffff, $78(a4)            ; acao_ant
  04CAF4  jsr      $7146.l                    ; anim_passo
  04CAFA  move.l   #$4cb00, (a4)              ; -> shakunetsu_espera_evento

; ----------------------------------------------------------------------
shakunetsu_espera_evento:   ; $04CB00
  04CB00  bclr.b   #$7, $7d(a4)               ; quadro_evento
  04CB06  beq.w    $4cb58                     ; shakunetsu_recuperacao
  04CB0A  move.w   #$894, d0
  04CB0E  jsr      $8476.l                    ; tocar_som
  04CB14  lea.l    $4cb66(pc), a0             ; shaku_proj_inicio
  04CB18  nop
  04CB1A  move.w   $2c(a4), d1                ; camada
  04CB1E  addq.w   #$8, d1
  04CB20  move.w   #$25, d2
  04CB24  move.w   $d4(a4), d3                ; acao_b
  04CB28  move.w   #$ffc8, d5
  04CB2C  move.w   #$44, d6
  04CB30  jsr      $25a78.l                   ; criar_projetil
  04CB36  move.l   #$4cbee, $19c(a1)          ; ao_conectar, -> shaku_proj_acerto
  04CB3E  move.l   #$4cc1a, $1a0(a1)          ; rotina_vitima, -> shaku_proj_choque
  04CB46  move.l   $50(a4), $50(a1)           ; vel_x, vel_x
  04CB4C  move.b   $d8(a4), $d6(a1)           ; acao_d, acao_c
  04CB52  move.l   #$4cb58, (a4)              ; -> shakunetsu_recuperacao

; ----------------------------------------------------------------------
shakunetsu_recuperacao:   ; $04CB58
  04CB58  tst.b    $7c(a4)                    ; quadro_flags
  04CB5C  bpl.w    $4c150                     ; r_animar_corpo
  04CB60  jmp      $26c12.l                   ; fim_para_parado

; ----------------------------------------------------------------------
shaku_proj_inicio:   ; $04CB66
  04CB66  move.b   #$1, $f5(a4)               ; est_f5
  04CB6C  move.w   $d2(a4), d0                ; acao_a
  04CB70  add.w    d0, $18(a4)                ; x
  04CB74  move.w   $d4(a4), d0                ; acao_b
  04CB78  add.w    d0, $20(a4)                ; altura
  04CB7C  jsr      $25bdc.l                   ; pai_marca_projetil
  04CB82  move.w   #$f, $d8(a4)               ; acao_d
  04CB88  move.w   #$ffff, $78(a4)            ; acao_ant
  04CB8E  jsr      $7146.l                    ; anim_passo
  04CB94  move.l   #$4cb9e, (a4)              ; -> shaku_proj_voo_16q
  04CB9A  bra.w    $4c168                     ; r_proj_animar

; ----------------------------------------------------------------------
shaku_proj_voo_16q:   ; $04CB9E
  04CB9E  jsr      $25bdc.l                   ; pai_marca_projetil
  04CBA4  subq.w   #$1, $d8(a4)               ; acao_d
  04CBA8  bpl.w    $4cbca                     ; shaku_proj_voo
  04CBAC  move.b   $d6(a4), $ef(a4)           ; acao_c, id_acerto
  04CBB2  jsr      $19fb8.l                   ; carregar_dano_filho
  04CBB8  move.w   #$92, $72(a4)              ; acao
  04CBBE  jsr      $7146.l                    ; anim_passo
  04CBC4  move.l   #$4cbca, (a4)              ; -> shaku_proj_voo

; ----------------------------------------------------------------------
shaku_proj_voo:   ; $04CBCA
  04CBCA  jsr      $25bdc.l                   ; pai_marca_projetil
  04CBD0  move.l   $50(a4), d0                ; vel_x
  04CBD4  add.l    d0, $18(a4)                ; x
  04CBD8  jsr      $19810.l                   ; fora_da_tela
  04CBDE  bpl.w    $4c162                     ; r_proj_animar_colidir
  04CBE2  jsr      $25bca.l                   ; pai_libera_projetil
  04CBE8  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
shaku_proj_acerto:   ; $04CBEE
  04CBEE  move.w   #$a4, $72(a4)              ; acao
  04CBF4  move.w   #$ffff, $78(a4)            ; acao_ant
  04CBFA  jsr      $7146.l                    ; anim_passo
  04CC00  move.l   #$4cc06, (a4)              ; -> shaku_proj_impacto

; ----------------------------------------------------------------------
shaku_proj_impacto:   ; $04CC06
  04CC06  tst.b    $7c(a4)                    ; quadro_flags
  04CC0A  bpl.w    $4c168                     ; r_proj_animar
  04CC0E  jsr      $25bca.l                   ; pai_libera_projetil
  04CC14  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
shaku_proj_choque:   ; $04CC1A
  04CC1A  tst.b    $12f(a4)
  04CC1E  beq.b    $4cbee                     ; shaku_proj_acerto
  04CC20  bra.w    $4c174                     ; r_voltar_rotina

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
