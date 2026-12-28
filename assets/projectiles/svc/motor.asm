; Motor comum dos projéteis
; SNK vs. Capcom: SVC Chaos (Neo Geo), programa 68000 decifrado
; A4 = objeto, A1 = objeto recém-criado, A5 = variáveis globais ($108000)


; Criar objeto e projétil

; ----------------------------------------------------------------------
criar_objeto:   ; $000896
  000896  lea.l    $2b00(a5), a1
  00089A  move.w   $2b80(a5), d7
  00089E  move.l   d2, -(a7)
  0008A0  moveq    #$0, d2
  0008A2  move.w   (a1, d7.w), d2
  0008A6  lea.l    $100000.l, a1
  0008AC  adda.l   d2, a1
  0008AE  move.l   (a7)+, d2
  0008B0  addq.w   #$2, d7
  0008B2  cmpi.w   #$80, d7
  0008B6  bcs.w    $8bc
  0008BA  moveq    #$0, d7
loc_0008BC:
  0008BC  cmp.w    $2b82(a5), d7
  0008C0  beq.w    $916
  0008C4  move.w   d7, $2b80(a5)
  0008C8  move.l   a0, (a1)
  0008CA  move.w   d0, $8(a1)
  0008CE  lea.l    -$7f00(a5), a0
  0008D2  move.l   a0, d7
loc_0008D4:
  0008D4  move.w   $4(a0), d7
  0008D8  movea.l  d7, a0
  0008DA  cmp.w    $8(a0), d0
  0008DE  bcc.b    $8d4
  0008E0  move.w   a0, $4(a1)
  0008E4  move.w   $6(a0), $6(a1)
  0008EA  move.w   $6(a0), d7
  0008EE  move.w   a1, $6(a0)
  0008F2  movea.l  d7, a0
  0008F4  move.w   a1, $4(a0)
  0008F8  lea.l    $10(a1), a0
  0008FC  move.w   #$1e, d0
  000900  moveq    #$0, d7
loc_000902:
  000902  move.l   d7, (a0)+
  000904  move.l   d7, (a0)+
  000906  move.l   d7, (a0)+
  000908  move.l   d7, (a0)+
  00090A  dbra     d0, $902
  00090E  move.w   #$ffff, $78(a1)            ; acao_ant
  000914  rts

; ----------------------------------------------------------------------
ler_cabecalho_golpe:   ; $025A2E
  025A2E  move.b   #$1, $109(a4)              ; n_acertos
  025A34  move.b   (a0)+, $1ba(a4)
  025A38  move.b   (a0)+, d0
  025A3A  bmi.b    $25a48
  025A3C  lsl.w    #$8, d0
  025A3E  move.w   d0, $1de(a4)
  025A42  jsr      $2a234.l
loc_025A48:
  025A48  move.b   (a0)+, d0
  025A4A  bmi.b    $25a52
  025A4C  lsl.w    #$8, d0
  025A4E  move.w   d0, $1e0(a4)
loc_025A52:
  025A52  move.b   (a0)+, d0
  025A54  tst.b    $f5(a4)                    ; est_f5
  025A58  bne.b    $25a5e
  025A5A  move.b   d0, $108(a4)               ; idx_pontos
loc_025A5E:
  025A5E  move.b   (a0)+, $ef(a4)             ; id_acerto
  025A62  move.b   (a0)+, $1bb(a4)
  025A66  move.w   (a0)+, $1bc(a4)
  025A6A  move.w   (a0)+, $1be(a4)
  025A6E  move.w   (a0)+, $1c0(a4)
  025A72  move.w   (a0)+, $f6(a4)             ; esquema
  025A76  rts

; ----------------------------------------------------------------------
criar_projetil:   ; $025A78
  025A78  move.w   #$4f00, d0
  025A7C  jsr      $896.l                     ; criar_objeto
  025A82  move.l   a4, $84(a1)                ; pai
  025A86  ori.b    #$20, $3b(a1)
  025A8C  move.b   $171(a4), $171(a1)
  025A92  move.l   $e0(a4), $e0(a1)           ; est0, est0
  025A98  move.l   $e4(a4), $e4(a1)           ; est4, est4
  025A9E  move.w   $11c(a4), $11c(a1)
  025AA4  move.l   $1a6(a4), $1a6(a1)         ; param, param
  025AAA  move.w   $f6(a4), $f6(a1)           ; esquema, esquema
  025AB0  move.b   $ee(a4), $ee(a1)
  025AB6  move.b   $ef(a4), $ef(a1)           ; id_acerto, id_acerto
  025ABC  move.b   $108(a4), $108(a1)         ; idx_pontos, idx_pontos
  025AC2  move.b   $109(a4), $109(a1)         ; n_acertos, n_acertos
  025AC8  move.b   $1ba(a4), $1ba(a1)
  025ACE  move.b   $1e2(a4), $1e2(a1)
  025AD4  move.w   $1e0(a4), $1e0(a1)
  025ADA  move.b   $1a4(a4), $1a4(a1)         ; botao_usado, botao_usado
  025AE0  move.l   #$2b18e, $ae(a1)           ; -> despachar_contato
  025AE8  move.w   #$ffff, $2e(a1)
  025AEE  move.w   d1, $2c(a1)                ; camada
  025AF2  move.w   d2, $70(a1)                ; char_id
  025AF6  move.w   d3, $72(a1)                ; acao
  025AFA  move.b   $1ab(a4), $1ab(a1)         ; cor, cor
  025B00  move.b   $1ab(a4), $30(a1)          ; cor
  025B06  move.b   $31(a4), $31(a1)           ; lado, lado
  025B0C  move.l   $18(a4), $18(a1)           ; x, x
  025B12  move.l   $1c(a4), $1c(a1)
  025B18  move.l   $20(a4), $20(a1)           ; altura, altura
  025B1E  move.w   d5, $d2(a1)                ; acao_a
  025B22  move.w   d6, $d4(a1)                ; acao_b
  025B26  btst.b   #$0, $31(a1)               ; lado
  025B2C  beq.b    $25b32
  025B2E  neg.w    $d2(a1)                    ; acao_a
loc_025B32:
  025B32  andi.b   #$fd, $11c(a4)
  025B38  rts

; ----------------------------------------------------------------------
seguir_pai:   ; $025B42
  025B42  movea.l  $84(a4), a0                ; pai
  025B46  move.l   $18(a0), $18(a4)           ; x
  025B4C  move.l   $1c(a0), $1c(a4)
  025B52  move.l   $20(a0), $20(a4)           ; altura
  025B58  move.w   $d2(a4), d0                ; acao_a
  025B5C  add.w    d0, $18(a4)                ; x
  025B60  move.w   $d4(a4), d0                ; acao_b
  025B64  add.w    d0, $20(a4)                ; altura
  025B68  rts

; ----------------------------------------------------------------------
pai_libera_projetil:   ; $025BCA
  025BCA  movea.l  $84(a4), a0                ; pai
  025BCE  andi.b   #$df, $e1(a0)
loc_025BD4:
  025BD4  andi.b   #$fb, $e1(a0)
  025BDA  rts

; ----------------------------------------------------------------------
pai_marca_projetil:   ; $025BDC
  025BDC  movea.l  $84(a4), a0                ; pai
  025BE0  ori.b    #$20, $e1(a0)
loc_025BE6:
  025BE6  ori.b    #$4, $e1(a0)
  025BEC  rts

; ----------------------------------------------------------------------
pai_libera_f3:   ; $025BEE
  025BEE  movea.l  $84(a4), a0                ; pai
  025BF2  bra.b    $25bd4

; ----------------------------------------------------------------------
pai_marca_f3:   ; $025BF4
  025BF4  movea.l  $84(a4), a0                ; pai
  025BF8  bra.b    $25be6

; ----------------------------------------------------------------------
pai_foi_atingido:   ; $026C00
  026C00  btst.b   #$1, $11c(a0)
  026C06  bne.w    $26c0e
  026C0A  moveq    #$0, d0
  026C0C  rts
loc_026C0E:
  026C0E  moveq    #$ff, d0
  026C10  rts

; ----------------------------------------------------------------------
fora_da_tela:   ; $019810
  019810  move.l   $18(a4), d0                ; x
  019814  sub.l    $3486(a5), d0
  019818  swap     d0
  01981A  cmpi.w   #$ffc0, d0
  01981E  ble.b    $1982a
  019820  cmpi.w   #$180, d0
  019824  bge.b    $1982e
  019826  moveq    #$0, d0
  019828  rts
loc_01982A:
  01982A  moveq    #$ff, d0
  01982C  rts
loc_01982E:
  01982E  moveq    #$fe, d0
  019830  rts

; Projétil comum: usado sem mudança pelo Hadouken de Ryu e de Ken

; ----------------------------------------------------------------------
proj_inicio:   ; $0313CC
  0313CC  move.b   #$1, $f5(a4)               ; est_f5
  0313D2  move.w   $d2(a4), d0                ; acao_a
  0313D6  add.w    d0, $18(a4)                ; x
  0313DA  move.w   $d4(a4), d0                ; acao_b
  0313DE  add.w    d0, $20(a4)                ; altura
  0313E2  move.w   #$ffff, $78(a4)            ; acao_ant
  0313E8  jsr      $7146.l                    ; anim_passo
  0313EE  move.l   #$313f8, (a4)              ; -> proj_voo
  0313F4  bra.w    $31890                     ; proj_animar

; ----------------------------------------------------------------------
proj_voo:   ; $0313F8
  0313F8  jsr      $25bdc.l                   ; pai_marca_projetil
  0313FE  move.l   $50(a4), d0                ; vel_x
  031402  add.l    d0, $18(a4)                ; x
  031406  jsr      $19810.l                   ; fora_da_tela
  03140C  bpl.w    $31878                     ; proj_animar_colidir
  031410  jsr      $25bca.l                   ; pai_libera_projetil
  031416  jmp      $938.l                     ; apagar_objeto

; ----------------------------------------------------------------------
proj_acerto:   ; $03141C
  03141C  move.w   $d8(a4), $72(a4)           ; acao_d, acao
  031422  move.w   #$ffff, $78(a4)            ; acao_ant
  031428  jsr      $7146.l                    ; anim_passo
  03142E  move.l   #$31434, (a4)              ; -> proj_impacto

; ----------------------------------------------------------------------
proj_impacto:   ; $031434
  031434  tst.b    $7c(a4)                    ; quadro_flags
  031438  bpl.w    $31878                     ; proj_animar_colidir
  03143C  jmp      $938.w                     ; apagar_objeto

; ----------------------------------------------------------------------
proj_choque:   ; $031440
  031440  tst.b    $12f(a4)
  031444  beq.b    $3141c                     ; proj_acerto
  031446  bra.w    $317a6                     ; voltar_rotina

; ----------------------------------------------------------------------
voltar_rotina:   ; $0317A6
  0317A6  move.b   $1e8(a4), $3a(a4)
  0317AC  move.l   $120(a4), (a4)             ; salvo_120
  0317B0  clr.l    $120(a4)                   ; salvo_120
  0317B4  movea.l  (a4), a0
  0317B6  jmp      (a0)

; ----------------------------------------------------------------------
proj_animar_colidir:   ; $031878
  031878  jsr      $7146.l                    ; anim_passo
  03187E  jsr      $18582.l                   ; desligar_caixas
  031884  jsr      $22a6.l
  03188A  jmp      $76f6.l                    ; desenhar

; ----------------------------------------------------------------------
proj_animar:   ; $031890
  031890  jsr      $7146.l                    ; anim_passo

; ----------------------------------------------------------------------
proj_desenhar:   ; $031896
  031896  jsr      $18582.l                   ; desligar_caixas
  03189C  jmp      $76f6.l                    ; desenhar

; ----------------------------------------------------------------------
desligar_caixas:   ; $018582
  018582  btst.b   #$7, $e2(a4)               ; est2
  018588  beq.b    $18590
  01858A  andi.b   #$fc, $7c(a4)              ; quadro_flags
loc_018590:
  018590  rts

; Contato: guarda a rotina atual e salta conforme $F5 (tipo do objeto)

; ----------------------------------------------------------------------
despachar_contato:   ; $02B18E
  02B18E  move.l   $ae(a4), $120(a4)          ; salvo_120
  02B194  move.l   (a4), $ae(a4)
  02B198  bclr.b   #$6, $e0(a4)               ; est0
  02B19E  beq.b    $2b1a6
  02B1A0  jmp      $1cf78.l
loc_02B1A6:
  02B1A6  tst.w    $ac(a4)
  02B1AA  bne.w    $2b36c
  02B1AE  ori.b    #$80, $e1(a4)              ; est1
  02B1B4  moveq    #$0, d0
  02B1B6  move.b   $f5(a4), d0                ; est_f5
  02B1BA  add.w    d0, d0
  02B1BC  add.w    d0, d0
  02B1BE  movea.l  $2b1c4(pc, d0.w), a0
  02B1C2  jmp      (a0)
  02B1C4  dc.l     $02b1ec, $02b2fa, $02b2fa, $02b300, $02b32a, $02b2fa, $02b2fa, $02b2fa, $02b2fa, $02b342   ; tabela por $F5

; Leitor de animação

; ----------------------------------------------------------------------
anim_passo:   ; $007146
  007146  jsr      $834e(pc)
  00714A  move.w   $3484(a5), d0
  00714E  cmp.w    $20a(a4), d0
  007152  bne.w    $7172
  007156  move.w   $4c88(a5), d1
  00715A  cmp.w    $78(a4), d1                ; acao_ant
  00715E  bne.w    $7172
  007162  move.w   $4c86(a5), d1
  007166  cmp.w    $76(a4), d1
  00716A  bne.w    $7172
  00716E  moveq    #$0, d0
  007170  rts
loc_007172:
  007172  move.w   d0, $20a(a4)
  007176  btst.b   #$6, $2b89(a5)
  00717C  beq.b    $7180
  00717E  rts
loc_007180:
  007180  move.w   $4c86(a5), d0
  007184  move.w   $4c88(a5), d1
  007188  cmp.w    $76(a4), d0
  00718C  bne.b    $7194
  00718E  cmp.w    $78(a4), d1                ; acao_ant
  007192  beq.b    $71c2
loc_007194:
  007194  move.w   d0, $76(a4)
  007198  move.w   d1, $78(a4)                ; acao_ant
  00719C  clr.w    $74(a4)
  0071A0  clr.b    $7a(a4)
  0071A4  clr.b    $7c(a4)                    ; quadro_flags
  0071A8  clr.b    $7d(a4)                    ; quadro_evento
  0071AC  clr.b    $7e(a4)
  0071B0  clr.w    $80(a4)
  0071B4  clr.w    $208(a4)
  0071B8  clr.w    $260(a4)
  0071BC  bsr.w    $71e8
  0071C0  rts
loc_0071C2:
  0071C2  tst.b    $7c(a4)                    ; quadro_flags
  0071C6  bmi.b    $71e0
  0071C8  tst.b    $7a(a4)
  0071CC  beq.b    $71e4                      ; proximo_elemento
  0071CE  tst.b    $7b(a4)
  0071D2  beq.b    $71dc
  0071D4  subq.b   #$1, $7b(a4)
  0071D8  moveq    #$0, d0
  0071DA  rts
loc_0071DC:
  0071DC  subq.b   #$1, $7a(a4)
loc_0071E0:
  0071E0  moveq    #$0, d0
  0071E2  rts

; ----------------------------------------------------------------------
proximo_elemento:   ; $0071E4
  0071E4  addq.w   #$6, $74(a4)
loc_0071E8:
  0071E8  jsr      $7464(pc)                  ; elemento_atual
  0071EC  nop
  0071EE  clr.w    d0
  0071F0  move.b   (a0), d0
  0071F2  bpl.b    $7220                      ; cmd_quadro
  0071F4  neg.b    d0
  0071F6  subq.w   #$1, d0
  0071F8  add.w    d0, d0
  0071FA  add.w    d0, d0
  0071FC  movea.l  $7204(pc, d0.w), a2
  007200  jsr      (a2)
  007202  bra.b    $71c2
  007204  dc.l     $007304, $00736e, $007434, $00737a, $0073b0, $0073c6, $007304   ; comandos FF, FE, FD, FC, FB, FA, F9

; ----------------------------------------------------------------------
cmd_quadro:   ; $007220
  007220  move.b   d0, $7a(a4)
  007224  move.b   $1(a0), $7e(a4)
  00722A  move.b   $4(a0), d0
  00722E  move.b   d0, $261(a4)
  007232  move.b   $260(a4), d1
  007236  ori.b    #$f0, d1
  00723A  and.b    d1, d0
  00723C  move.b   d0, $7c(a4)                ; quadro_flags
  007240  move.b   $5(a0), $7d(a4)            ; quadro_evento
  007246  addq.b   #$1, $81(a4)
  00724A  move.w   $2(a0), d1
  00724E  move.w   $4c86(a5), d2
  007252  movem.w  d0/d7, -(a7)
  007256  move.w   #$3, d0
  00725A  addq.w   #$1, d0
  00725C  ror.w    #$4, d0
  00725E  andi.w   #$7000, d0
  007262  move.w   #$fff, d7
loc_007266:
  007266  move.w   d0, $2ffff2.l
  00726C  cmp.w    $2ffff2.l, d0
  007272  beq.w    $727a
  007276  dbra     d7, $7266
loc_00727A:
  00727A  move.w   #$fff, d7
  00727E  move.b   #$0, $2ffff0.l
  007286  cmpi.b   #$0, $2ffff0.l
  00728E  beq.w    $7296
  007292  dbne     d7, $727e
loc_007296:
  007296  movem.w  (a7)+, d0/d7
  00729A  lea.l    $200002.l, a0
  0072A0  add.w    d2, d2
  0072A2  add.w    d2, d2
  0072A4  movea.l  (a0, d2.w), a0
  0072A8  mulu.w   #$6, d1
  0072AC  adda.w   d1, a0
  0072AE  move.l   a0, $28(a4)
  0072B2  movem.w  d0/d7, -(a7)
  0072B6  move.w   #$2, d0
  0072BA  addq.w   #$1, d0
  0072BC  ror.w    #$4, d0
  0072BE  andi.w   #$7000, d0
  0072C2  move.w   #$fff, d7
loc_0072C6:
  0072C6  move.w   d0, $2ffff2.l
  0072CC  cmp.w    $2ffff2.l, d0
  0072D2  beq.w    $72da
  0072D6  dbra     d7, $72c6
loc_0072DA:
  0072DA  move.w   #$fff, d7
  0072DE  move.b   #$0, $2ffff0.l
  0072E6  cmpi.b   #$0, $2ffff0.l
  0072EE  beq.w    $72f6
  0072F2  dbne     d7, $72de
loc_0072F6:
  0072F6  movem.w  (a7)+, d0/d7
  0072FA  moveq    #$ff, d0
  0072FC  rts
  0072FE  addq.w   #$6, $74(a4)
  007302  rts

; ----------------------------------------------------------------------
cmd_FF_repete:   ; $007304
  007304  clr.b    $81(a4)
  007308  addq.b   #$1, $80(a4)
  00730C  clr.w    $74(a4)
loc_007310:
  007310  move.b   $81(a4), d0
  007314  cmp.b    $209(a4), d0
  007318  bcc.w    $734c
  00731C  jsr      $7464(pc)                  ; elemento_atual
  007320  nop
  007322  moveq    #$0, d0
  007324  move.b   (a0), d0
  007326  bpl.w    $7342
  00732A  not.b    d0
  00732C  add.w    d0, d0
  00732E  add.w    d0, d0
  007330  movea.l  $7352(pc, d0.w), a2
  007334  jsr      (a2)
  007336  tst.b    $7c(a4)                    ; quadro_flags
  00733A  bmi.b    $7350
  00733C  addq.w   #$6, $74(a4)
  007340  bra.b    $7310
loc_007342:
  007342  addq.b   #$1, $81(a4)
  007346  addq.w   #$6, $74(a4)
  00734A  bra.b    $7310
loc_00734C:
  00734C  subq.w   #$6, $74(a4)
loc_007350:
  007350  rts
  007352  dc.l     $00736e, $00736e, $007434, $007350, $007350, $007350, $00736e   ; os mesmos comandos ao pular para o elemento $209

; ----------------------------------------------------------------------
cmd_FE_fim:   ; $00736E
  00736E  subq.w   #$6, $74(a4)
  007372  ori.b    #$80, $7c(a4)              ; quadro_flags
  007378  rts

; ----------------------------------------------------------------------
cmd_FC_som:   ; $00737A
  00737A  btst.b   #$6, $3b(a4)
  007380  bne.w    $73aa
  007384  move.w   $2(a0), d0
  007388  beq.w    $73aa
  00738C  bpl.w    $739c
  007390  tst.b    $80(a4)
  007394  bne.w    $73aa
  007398  andi.w   #$7fff, d0
loc_00739C:
  00739C  movem.l  d1-d2/a0-a1, -(a7)
  0073A0  jsr      $8476.l                    ; tocar_som
  0073A6  movem.l  (a7)+, d1-d2/a0-a1
loc_0073AA:
  0073AA  lea.l    $6(a0), a0
  0073AE  rts

; ----------------------------------------------------------------------
cmd_FB_desloca_x:   ; $0073B0
  0073B0  move.w   $2(a0), d0
  0073B4  btst.b   #$0, $31(a4)               ; lado
  0073BA  beq.b    $73be
  0073BC  neg.w    d0
loc_0073BE:
  0073BE  add.w    d0, $18(a4)                ; x
  0073C2  addq.l   #$6, a0
  0073C4  rts

; ----------------------------------------------------------------------
cmd_FA_cria_objeto:   ; $0073C6
  0073C6  btst.b   #$1, $3b(a4)
  0073CC  bne.b    $7430
  0073CE  movem.l  d1/a1, -(a7)
  0073D2  move.l   a0, -(a7)
  0073D4  move.w   (a0), d0
  0073D6  andi.w   #$ff, d0
  0073DA  add.w    d0, d0
  0073DC  lea.l    $12ae2.l, a0
  0073E2  move.w   (a0, d0.w), d1
  0073E6  adda.w   d1, a0
  0073E8  jsr      (a0)
  0073EA  lea.l    $128e2.l, a0
  0073F0  move.w   (a0, d0.w), d1
  0073F4  adda.w   d1, a0
  0073F6  move.w   $4c7e(a5), d0
  0073FA  btst.b   #$0, $e4(a4)               ; est4
  007400  beq.w    $7406
  007404  addq.w   #$1, d0
loc_007406:
  007406  jsr      $896.l                     ; criar_objeto
  00740C  move.l   a4, $84(a1)                ; pai
  007410  move.b   $4c80(a5), d0
  007414  or.b     d0, $3b(a1)
  007418  movea.l  (a7)+, a0
  00741A  move.b   $1(a0), $c3(a1)
  007420  move.w   $2(a0), $18(a1)            ; x
  007426  move.w   $4(a0), $20(a1)            ; altura
  00742C  movem.l  (a7)+, d1/a1
loc_007430:
  007430  addq.l   #$6, a0
  007432  rts

; ----------------------------------------------------------------------
cmd_FD_caixa:   ; $007434
  007434  move.w   (a0), d0
  007436  andi.w   #$3, d0
  00743A  bset.b   d0, $260(a4)
  00743E  mulu.w   #$6, d0
  007442  move.l   a1, -(a7)
  007444  lea.l    $262(a4), a1
  007448  adda.w   d0, a1
  00744A  move.w   (a0)+, d0
  00744C  andi.w   #$fc, d0
  007450  lsr.w    #$2, d0
  007452  move.b   d0, (a1)+
  007454  move.b   (a0)+, (a1)+
  007456  move.b   (a0)+, (a1)+
  007458  move.b   (a0)+, (a1)+
  00745A  move.b   (a0)+, (a1)+
  00745C  move.b   #$ff, (a1)+
  007460  movea.l  (a7)+, a1
  007462  rts

; ----------------------------------------------------------------------
elemento_atual:   ; $007464
  007464  move.w   $4c86(a5), d1
  007468  move.w   $4c88(a5), d2
  00746C  lea.l    $a17e4.l, a0
  007472  add.w    d1, d1
  007474  add.w    d1, d1
  007476  movea.l  (a0, d1.w), a0
  00747A  add.w    d2, d2
  00747C  move.w   (a0, d2.w), d2
  007480  lea.l    $a172c.l, a0
  007486  move.l   (a0, d1.w), $3c(a4)
  00748C  movem.w  d0/d7, -(a7)
  007490  move.w   #$2, d0
  007494  addq.w   #$1, d0
  007496  ror.w    #$4, d0
  007498  andi.w   #$7000, d0
  00749C  move.w   #$fff, d7
loc_0074A0:
  0074A0  move.w   d0, $2ffff2.l
  0074A6  cmp.w    $2ffff2.l, d0
  0074AC  beq.w    $74b4
  0074B0  dbra     d7, $74a0
loc_0074B4:
  0074B4  move.w   #$fff, d7
  0074B8  move.b   #$0, $2ffff0.l
  0074C0  cmpi.b   #$0, $2ffff0.l
  0074C8  beq.w    $74d0
  0074CC  dbne     d7, $74b8
loc_0074D0:
  0074D0  movem.w  (a7)+, d0/d7
  0074D4  lea.l    $a24d2.l, a0
  0074DA  movea.l  (a0, d1.w), a0
  0074DE  add.w    d2, d2
  0074E0  add.w    d2, d2
  0074E2  movea.l  (a0, d2.w), a0
  0074E6  move.l   a0, $2fe000.l
  0074EC  cmpa.l   #$200000, a0
  0074F2  bcs.w    $7540
  0074F6  movem.l  d0-d1/d7, -(a7)
  0074FA  move.l   a0, d0
  0074FC  moveq    #$1, d1
  0074FE  and.w    d0, d1
  007500  bclr.b   #$0, d0
  007504  move.w   #$fff, d7
loc_007508:
  007508  move.b   d0, $2ffff0.l
  00750E  cmp.b    $2ffff0.l, d0
  007514  beq.w    $751c
  007518  dbra     d7, $7508
loc_00751C:
  00751C  ror.w    #$8, d0
  00751E  move.w   #$fff, d7
loc_007522:
  007522  move.b   d0, $2ffff3.l
  007528  cmp.b    $2ffff3.l, d0
  00752E  beq.w    $7536
  007532  dbra     d7, $7522
loc_007536:
  007536  clr.w    d0
  007538  or.w     d1, d0
  00753A  movea.l  d0, a0
  00753C  movem.l  (a7)+, d0-d1/d7
loc_007540:
  007540  adda.w   $74(a4), a0
  007544  rts
