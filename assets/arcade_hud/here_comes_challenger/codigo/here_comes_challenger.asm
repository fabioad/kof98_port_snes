; KOF'98 (68000), rotinas de here_comes_challenger. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
challenger_cria:   ; $08CB8E
  08CB8E  tst.b    $7c(a4)                    ; o.quadro_flags
  08CB92  bpl.w    $8b78e
  08CB96  move.b   #$ff, $3176(a5)
  08CB9C  lea.l    $8ce36(pc), a0
  08CBA0  move.w   #$7500, d0
  08CBA4  jsr      $3434.l                    ; spawn_object
  08CBAA  move.l   a4, $84(a1)
  08CBAE  move.w   #$ff10, $2e(a1)
  08CBB4  move.w   #$200, $2c(a1)
  08CBBA  move.w   #$28, $70(a1)
  08CBC0  move.w   #$15c, $72(a1)
  08CBC6  move.w   #$a0, $18(a1)
  08CBCC  move.w   #$70, $1c(a1)
  08CBD2  move.w   #$a0, $c6(a1)
  08CBD8  move.w   #$4c, $c8(a1)
  08CBDE  move.b   #$48, $3a(a1)
  08CBE4  clr.b    $ce(a1)
  08CBE8  move.l   #$ffff8000, $54(a1)
  08CBF0  move.l   a1, $88(a4)
  08CBF4  lea.l    $8ce36(pc), a0
  08CBF8  move.w   #$7500, d0
  08CBFC  jsr      $3434.l                    ; spawn_object
  08CC02  move.l   a4, $84(a1)
  08CC06  move.w   #$ff10, $2e(a1)
  08CC0C  move.w   #$200, $2c(a1)
  08CC12  move.w   #$28, $70(a1)
  08CC18  move.w   #$15d, $72(a1)
  08CC1E  move.w   #$a0, $18(a1)
  08CC24  move.w   #$70, $1c(a1)
  08CC2A  move.w   #$a0, $c6(a1)
  08CC30  move.w   #$93, $c8(a1)
  08CC36  move.b   #$48, $3a(a1)
  08CC3C  move.b   #$1, $ce(a1)
  08CC42  move.l   #$8000, $54(a1)
  08CC4A  move.l   a1, $8c(a4)
  08CC4E  lea.l    $8cd8e(pc), a0
  08CC52  move.w   #$7500, d0
  08CC56  jsr      $3434.l                    ; spawn_object
  08CC5C  move.l   a4, $84(a1)
  08CC60  andi.b   #$7f, $7c(a4)              ; o.quadro_flags
  08CC66  move.w   #$14a, $72(a4)             ; o.acao
  08CC6C  move.l   #$8cc72, (a4)              ; -> challenger_espera_anim
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_espera_anim:   ; $08CC72
  08CC72  tst.b    $7c(a4)                    ; o.quadro_flags
  08CC76  bpl.w    $8b78e
  08CC7A  move.l   #$8cc80, (a4)              ; -> challenger_clareia_letras
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_clareia_letras:   ; $08CC80
  08CC80  cmpi.w   #$ffff, $30e2(a5)
  08CC86  beq.b    $8cc8a
  08CC88  rts      
loc_08CC8A:
  08CC8A  addq.b   #$1, $3185(a5)
  08CC8E  move.w   #$fe, d1
  08CC92  move.w   #$41, d2
  08CC96  move.w   #$0, d3
  08CC9A  jsr      $4de0.l                    ; paletas_carrega_seguidas
  08CCA0  lea.l    $8cde2(pc), a0
  08CCA4  move.w   #$7500, d0
  08CCA8  jsr      $3434.l                    ; spawn_object
  08CCAE  move.l   a4, $84(a1)
  08CCB2  move.l   #$8ccb8, (a4)              ; -> challenger_espera_linhas

; ----------------------------------------------------------------------
challenger_espera_linhas:   ; $08CCB8
  08CCB8  movea.l  $88(a4), a0
  08CCBC  tst.b    $cf(a0)
  08CCC0  bne.b    $8ccc4
  08CCC2  rts      
loc_08CCC4:
  08CCC4  move.b   #$1, $d1(a0)
  08CCCA  movea.l  $8c(a4), a0
  08CCCE  move.b   #$1, $d1(a0)
  08CCD4  move.l   #$8ccda, (a4)              ; -> challenger_paleta_0

; ----------------------------------------------------------------------
challenger_paleta_0:   ; $08CCDA
  08CCDA  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  08CCE0  bcc.b    $8cce4
  08CCE2  rts      
loc_08CCE4:
  08CCE4  move.w   #$fe, d1
  08CCE8  move.w   #$48, d2
  08CCEC  move.w   #$0, d3
  08CCF0  jsr      $4de0.l                    ; paletas_carrega_seguidas
  08CCF6  move.w   #$2, $d2(a4)               ; o.acao_a
  08CCFC  move.l   #$8cd02, (a4)              ; -> challenger_paleta_1

; ----------------------------------------------------------------------
challenger_paleta_1:   ; $08CD02
  08CD02  subq.w   #$1, $d2(a4)               ; o.acao_a
  08CD06  bmi.b    $8cd0a
  08CD08  rts      
loc_08CD0A:
  08CD0A  move.w   #$fd, d1
  08CD0E  move.w   #$48, d2
  08CD12  move.w   #$0, d3
  08CD16  jsr      $4de0.l                    ; paletas_carrega_seguidas
  08CD1C  move.w   #$2, $d2(a4)               ; o.acao_a
  08CD22  move.l   #$8cd28, (a4)              ; -> challenger_paleta_2

; ----------------------------------------------------------------------
challenger_paleta_2:   ; $08CD28
  08CD28  subq.w   #$1, $d2(a4)               ; o.acao_a
  08CD2C  bmi.b    $8cd30
  08CD2E  rts      
loc_08CD30:
  08CD30  move.w   #$49, d1
  08CD34  move.w   #$48, d2
  08CD38  move.w   #$0, d3
  08CD3C  jsr      $4de0.l                    ; paletas_carrega_seguidas
  08CD42  move.l   #$8cd48, (a4)              ; -> challenger_espera_linhas_2

; ----------------------------------------------------------------------
challenger_espera_linhas_2:   ; $08CD48
  08CD48  cmpi.b   #$4, $d1(a4)               ; o.cont_flags
  08CD4E  bcc.b    $8cd52
  08CD50  rts      
loc_08CD52:
  08CD52  move.w   #$28, $d2(a4)              ; o.acao_a
  08CD58  move.l   #$8cd5e, (a4)              ; -> challenger_segura

; ----------------------------------------------------------------------
challenger_segura:   ; $08CD5E
  08CD5E  subq.w   #$1, $d2(a4)               ; o.acao_a
  08CD62  bmi.b    $8cd66
  08CD64  rts      
loc_08CD66:
  08CD66  movea.l  $84(a4), a0                ; o.pai
  08CD6A  addq.b   #$1, $d1(a0)
  08CD6E  move.l   #$8cd74, (a4)              ; -> challenger_solta

; ----------------------------------------------------------------------
challenger_solta:   ; $08CD74
  08CD74  movea.l  $84(a4), a0                ; o.pai
  08CD78  cmpi.b   #$2, $d1(a0)
  08CD7E  bcc.b    $8cd82
  08CD80  rts      
loc_08CD82:
  08CD82  addq.b   #$1, $d1(a4)               ; o.cont_flags
  08CD86  move.l   #$8cd8c, (a4)              ; -> challenger_parado

; ----------------------------------------------------------------------
challenger_parado:   ; $08CD8C
  08CD8C  rts      

; ----------------------------------------------------------------------
challenger_fundo_escuro_inicio:   ; $08CD8E
  08CD8E  move.w   #$ffc0, $c6(a4)
  08CD94  move.w   $c6(a4), $592e(a5)
  08CD9A  lea.l    $8d00a(pc), a0
  08CD9E  nop      
  08CDA0  jsr      $4ff4.w                    ; paletas_soma_brilho
  08CDA4  move.l   #$8cdac, (a4)              ; -> challenger_fundo_volta
  08CDAA  rts      

; ----------------------------------------------------------------------
challenger_fundo_volta:   ; $08CDAC
  08CDAC  addq.w   #$2, $c6(a4)
  08CDB0  bpl.b    $8cdc4
  08CDB2  move.w   $c6(a4), $592e(a5)
  08CDB8  lea.l    $8d00a(pc), a0
  08CDBC  nop      
  08CDBE  jmp      $4ff4.l                    ; paletas_soma_brilho
loc_08CDC4:
  08CDC4  movea.l  $84(a4), a0                ; o.pai
  08CDC8  addq.b   #$1, $d1(a0)
  08CDCC  clr.w    $592e(a5)
  08CDD0  lea.l    $8d00a(pc), a0
  08CDD4  nop      
  08CDD6  jsr      $4ff4.l                    ; paletas_soma_brilho
  08CDDC  jmp      $34a8.l
        ; ...
  0034A8  lea.l    $2700(a5), a0
  0034AC  addq.w   #$2, $2780(a5)
  0034B0  moveq    #$0, d0
  0034B2  move.w   $2780(a5), d0
  0034B6  move.w   a4, (a0, d0.w)
  0034BA  move.l   #$100000, d0
  0034C0  move.w   $6(a4), d0
  0034C4  movea.l  d0, a0
  0034C6  move.w   $4(a4), $4(a0)             ; o.prox
  0034CC  move.w   $4(a4), d0                 ; o.prox
  0034D0  movea.l  d0, a0
  0034D2  move.w   $6(a4), $6(a0)
  0034D8  move.w   #$ffff, $6(a4)
  0034DE  rts      

; ----------------------------------------------------------------------
challenger_clarao_inicio:   ; $08CDE2
  08CDE2  move.w   #$40, $c6(a4)
  08CDE8  move.w   $c6(a4), $592e(a5)
  08CDEE  lea.l    $8d010(pc), a0
  08CDF2  nop      
  08CDF4  jsr      $4ff4.w                    ; paletas_soma_brilho
  08CDF8  move.l   #$8ce00, (a4)              ; -> challenger_clarao_baixa
  08CDFE  rts      

; ----------------------------------------------------------------------
challenger_clarao_baixa:   ; $08CE00
  08CE00  subq.w   #$2, $c6(a4)
  08CE04  bmi.b    $8ce18
  08CE06  move.w   $c6(a4), $592e(a5)
  08CE0C  lea.l    $8d010(pc), a0
  08CE10  nop      
  08CE12  jmp      $4ff4.l                    ; paletas_soma_brilho
loc_08CE18:
  08CE18  movea.l  $84(a4), a0                ; o.pai
  08CE1C  addq.b   #$1, $d1(a0)
  08CE20  clr.w    $592e(a5)
  08CE24  lea.l    $8d010(pc), a0
  08CE28  nop      
  08CE2A  jsr      $4ff4.l                    ; paletas_soma_brilho
  08CE30  jmp      $34a8.l
        ; ...
  0034A8  lea.l    $2700(a5), a0
  0034AC  addq.w   #$2, $2780(a5)
  0034B0  moveq    #$0, d0
  0034B2  move.w   $2780(a5), d0
  0034B6  move.w   a4, (a0, d0.w)
  0034BA  move.l   #$100000, d0
  0034C0  move.w   $6(a4), d0
  0034C4  movea.l  d0, a0
  0034C6  move.w   $4(a4), $4(a0)             ; o.prox
  0034CC  move.w   $4(a4), d0                 ; o.prox
  0034D0  movea.l  d0, a0
  0034D2  move.w   $6(a4), $6(a0)
  0034D8  move.w   #$ffff, $6(a4)
  0034DE  rts      

; ----------------------------------------------------------------------
challenger_linha_desliza:   ; $08CE36
  08CE36  move.l   $54(a4), d5                ; o.freio_x
  08CE3A  add.l    d5, $1c(a4)
  08CE3E  move.w   $c8(a4), d0
  08CE42  tst.b    $ce(a4)
  08CE46  bne.b    $8ce52
  08CE48  cmp.w    $1c(a4), d0
  08CE4C  blt.w    $8ce6c
  08CE50  bra.b    $8ce5a
loc_08CE52:
  08CE52  cmp.w    $1c(a4), d0
  08CE56  bgt.w    $8ce6c
loc_08CE5A:
  08CE5A  move.w   d0, $1c(a4)
  08CE5E  move.l   #$8ce64, (a4)              ; -> challenger_linha_chegou
        ; ...
loc_08CE6C:
  08CE6C  btst.b   #$0, $d0(a4)
  08CE72  bne.b    $8ce8c
  08CE74  clr.b    $cf(a4)
  08CE78  move.w   #$20, d0
  08CE7C  jsr      $30e24.l                   ; zoom_y_soma
  08CE82  tst.w    d1
  08CE84  beq.w    $8b78e
  08CE88  bra.w    $8ceb2
loc_08CE8C:
  08CE8C  clr.b    $cf(a4)
  08CE90  move.w   #$20, d0
  08CE94  jsr      $30e52.l                   ; zoom_y_subtrai
  08CE9A  tst.w    d1
  08CE9C  beq.w    $8b78e
  08CEA0  eori.b   #$2, $31(a4)               ; o.lado
  08CEA6  btst.b   #$1, $31(a4)               ; o.lado
  08CEAC  bne.b    $8ceb2
  08CEAE  addq.b   #$1, $cf(a4)
loc_08CEB2:
  08CEB2  move.b   $d0(a4), d0
  08CEB6  andi.b   #$1, d0
  08CEBA  eori.b   #$1, d0
  08CEBE  move.b   d0, $d0(a4)
  08CEC2  bra.w    $8b78e
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_linha_chegou:   ; $08CE64
  08CE64  tst.b    $d1(a4)                    ; o.cont_flags
  08CE68  bne.w    $8cec6
  08CE6C  btst.b   #$0, $d0(a4)
  08CE72  bne.b    $8ce8c
  08CE74  clr.b    $cf(a4)
  08CE78  move.w   #$20, d0
  08CE7C  jsr      $30e24.l                   ; zoom_y_soma
  08CE82  tst.w    d1
  08CE84  beq.w    $8b78e
  08CE88  bra.w    $8ceb2
loc_08CE8C:
  08CE8C  clr.b    $cf(a4)
  08CE90  move.w   #$20, d0
  08CE94  jsr      $30e52.l                   ; zoom_y_subtrai
  08CE9A  tst.w    d1
  08CE9C  beq.w    $8b78e
  08CEA0  eori.b   #$2, $31(a4)               ; o.lado
  08CEA6  btst.b   #$1, $31(a4)               ; o.lado
  08CEAC  bne.b    $8ceb2
  08CEAE  addq.b   #$1, $cf(a4)
loc_08CEB2:
  08CEB2  move.b   $d0(a4), d0
  08CEB6  andi.b   #$1, d0
  08CEBA  eori.b   #$1, d0
  08CEBE  move.b   d0, $d0(a4)
  08CEC2  bra.w    $8b78e
loc_08CEC6:
  08CEC6  move.w   #$20, d0
  08CECA  jsr      $30e24.l                   ; zoom_y_soma
  08CED0  tst.w    d1
  08CED2  beq.w    $8b78e
  08CED6  movea.l  $84(a4), a0                ; o.pai
  08CEDA  addq.b   #$1, $d1(a0)
  08CEDE  move.l   #$8cee8, (a4)              ; -> challenger_espera_sinal
  08CEE4  bra.w    $8b78e
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_espera_sinal:   ; $08CEE8
  08CEE8  movea.l  $84(a4), a0                ; o.pai
  08CEEC  cmpi.b   #$5, $d1(a0)
  08CEF2  bcs.w    $8b78e
  08CEF6  move.l   #$10000, $50(a4)           ; o.vel_x
  08CEFE  tst.b    $ce(a4)
  08CF02  bne.b    $8cf0c
  08CF04  move.l   #$ffff0000, $50(a4)        ; o.vel_x
loc_08CF0C:
  08CF0C  move.w   #$a, $d2(a4)               ; o.acao_a
  08CF12  move.l   #$8cf18, (a4)              ; -> challenger_pausa
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_pausa:   ; $08CF18
  08CF18  subq.w   #$1, $d2(a4)               ; o.acao_a
  08CF1C  bpl.w    $8b78e
  08CF20  move.l   #$8cf26, (a4)              ; -> challenger_linha_sai
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l

; ----------------------------------------------------------------------
challenger_linha_sai:   ; $08CF26
  08CF26  move.l   $50(a4), d0                ; o.vel_x
  08CF2A  add.l    d0, $ca(a4)
  08CF2E  move.l   $ca(a4), d0
  08CF32  add.l    d0, $18(a4)                ; o.x
  08CF36  move.b   #$20, d0
  08CF3A  jsr      $30e3c.l                   ; zoom_x_subtrai
  08CF40  tst.w    d1
  08CF42  beq.w    $8b78e
  08CF46  jmp      $34a8.l
        ; ...
  0034A8  lea.l    $2700(a5), a0
  0034AC  addq.w   #$2, $2780(a5)
  0034B0  moveq    #$0, d0
  0034B2  move.w   $2780(a5), d0
  0034B6  move.w   a4, (a0, d0.w)
  0034BA  move.l   #$100000, d0
  0034C0  move.w   $6(a4), d0
  0034C4  movea.l  d0, a0
  0034C6  move.w   $4(a4), $4(a0)             ; o.prox
  0034CC  move.w   $4(a4), d0                 ; o.prox
  0034D0  movea.l  d0, a0
  0034D2  move.w   $6(a4), $6(a0)
  0034D8  move.w   #$ffff, $6(a4)
  0034DE  rts      
        ; ...
  00600E  btst.b   #$6, $2787(a5)
  006014  beq.b    $6018
  006016  rts      
loc_006018:
  006018  movea.l  a4, a3
  00601A  move.w   $2c(a4), d5                ; o.camada
  00601E  bra.b    $608a
        ; ...
loc_00608A:
  00608A  move.w   a3, d1
  00608C  lea.l    $286c(a5), a0
  006090  move.w   d5, d0
  006092  andi.w   #$ff8, d0
  006096  lsr.w    #$2, d0
loc_006098:
  006098  moveq    #$0, d2
  00609A  move.w   (a0, d0.w), d2
  00609E  beq.b    $60c6
  0060A0  movea.l  #$100000, a1
  0060A6  adda.l   d2, a1
  0060A8  move.w   $2c(a1), d3
  0060AC  cmp.w    d3, d5
  0060AE  bhi.b    $60c2
  0060B0  cmp.w    $64d6(a5), d0
  0060B4  bhi.b    $60ba
  0060B6  move.w   d0, $64d6(a5)
loc_0060BA:
  0060BA  move.w   d1, (a0, d0.w)
  0060BE  move.w   d2, d1
  0060C0  move.w   d3, d4
loc_0060C2:
  0060C2  addq.w   #$2, d0
  0060C4  bra.b    $6098
loc_0060C6:
  0060C6  cmp.w    $64d6(a5), d0
  0060CA  bhi.b    $60d0
  0060CC  move.w   d0, $64d6(a5)
loc_0060D0:
  0060D0  move.w   d1, (a0, d0.w)
  0060D4  addq.w   #$1, $2e6e(a5)
  0060D8  addq.w   #$1, $64d2(a5)
  0060DC  clr.w    d6
  0060DE  rts      
        ; ...
loc_08B78E:
  08B78E  jsr      $5ba6.l                    ; anim_step
  08B794  jmp      $600e.l
