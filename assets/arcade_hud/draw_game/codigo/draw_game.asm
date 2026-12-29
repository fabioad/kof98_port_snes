; KOF'98 (68000), rotinas de draw_game. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
draw_sincronismo_0:   ; $031932
  031932  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  031938  bcc.b    $3193c
  03193A  rts      
loc_03193C:
  03193C  move.b   #$fe, $3a(a4)
  031942  move.w   #$2, $d2(a4)               ; o.acao_a
  031948  move.l   #$3194e, (a4)              ; -> draw_sincronismo_1

; ----------------------------------------------------------------------
draw_sincronismo_1:   ; $03194E
  03194E  subq.w   #$1, $d2(a4)               ; o.acao_a
  031952  bmi.b    $31956
  031954  rts      
loc_031956:
  031956  move.b   #$fd, $3a(a4)
  03195C  move.w   #$2, $d2(a4)               ; o.acao_a
  031962  move.l   #$31968, (a4)              ; -> draw_sincronismo_2

; ----------------------------------------------------------------------
draw_sincronismo_2:   ; $031968
  031968  subq.w   #$1, $d2(a4)               ; o.acao_a
  03196C  bmi.b    $31970
  03196E  rts      
loc_031970:
  031970  move.b   #$ff, $3a(a4)
  031976  move.l   #$3197c, (a4)              ; -> draw_clarao

; ----------------------------------------------------------------------
draw_clarao:   ; $03197C
  03197C  cmpi.b   #$4, $d1(a4)               ; o.cont_flags
  031982  bcc.b    $31986
  031984  rts      
loc_031986:
  031986  lea.l    $8da2e.l, a0
  03198C  move.w   #$3500, d0
  031990  jsr      $3434.l                    ; spawn_object
  031996  move.l   a4, $84(a1)
  03199A  move.w   #$1, $d4(a1)
  0319A0  move.w   #$e98, $c2(a1)
  0319A6  move.w   #$76, $c4(a1)
  0319AC  move.w   #$0, $c6(a1)
  0319B2  move.w   #$ea0, $c8(a1)
  0319B8  move.l   #$319be, (a4)              ; -> draw_locutor

; ----------------------------------------------------------------------
draw_locutor:   ; $0319BE
  0319BE  cmpi.b   #$5, $d1(a4)               ; o.cont_flags
  0319C4  bcc.b    $319c8
  0319C6  rts      
loc_0319C8:
  0319C8  move.w   #$14, $d2(a4)              ; o.acao_a
  0319CE  move.l   #$319d4, (a4)              ; -> draw_espera

; ----------------------------------------------------------------------
draw_espera:   ; $0319D4
  0319D4  subq.w   #$1, $d2(a4)               ; o.acao_a
  0319D8  bmi.b    $319dc
  0319DA  rts      
loc_0319DC:
  0319DC  addq.b   #$1, $d1(a4)               ; o.cont_flags
  0319E0  move.l   #$319e6, (a4)              ; -> draw_fim

; ----------------------------------------------------------------------
draw_fim:   ; $0319E6
  0319E6  cmpi.b   #$a, $d1(a4)               ; o.cont_flags
  0319EC  bcc.b    $319f0
  0319EE  rts      
loc_0319F0:
  0319F0  movea.l  $84(a4), a0                ; o.pai
  0319F4  move.b   #$1, $cf(a0)
  0319FA  jmp      $34a8.w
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
draw_peca_entra:   ; $0319FE
  0319FE  move.b   #$14, d0
  031A02  bsr.w    $30e0c                     ; zoom_x_soma
  031A06  tst.w    d1
  031A08  beq.w    $31860
  031A0C  movea.l  $84(a4), a0                ; o.pai
  031A10  addq.b   #$1, $d1(a0)
  031A14  move.l   #$31a1e, (a4)              ; -> draw_peca_abre
  031A1A  bra.w    $31860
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
draw_peca_abre:   ; $031A1E
  031A1E  movea.l  $84(a4), a0                ; o.pai
  031A22  tst.b    $3a(a0)
  031A26  beq.w    $31860
  031A2A  cmpi.b   #$ff, $3a(a0)
  031A30  beq.b    $31a3c
  031A32  move.b   $3a(a0), $3a(a4)
  031A38  bra.w    $31860
loc_031A3C:
  031A3C  move.b   #$76, $3a(a4)
  031A42  movea.l  $84(a4), a0                ; o.pai
  031A46  addq.b   #$1, $d1(a0)
  031A4A  move.l   #$31a88, (a4)              ; -> draw_peca_parada
  031A50  bra.w    $31860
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
draw_peca_parada:   ; $031A88
  031A88  movea.l  $84(a4), a0                ; o.pai
  031A8C  cmpi.b   #$6, $d1(a0)
  031A92  bcs.w    $31860
  031A96  clr.b    $ce(a4)
  031A9A  move.l   #$31aa0, (a4)              ; -> draw_peca_fecha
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
draw_peca_fecha:   ; $031AA0
  031AA0  move.w   #$2, d0
  031AA4  bsr.w    $30e52                     ; zoom_y_subtrai
  031AA8  lea.l    $31a54(pc), a0
  031AAC  tst.b    $d1(a4)                    ; o.cont_flags
  031AB0  beq.b    $31ab6
  031AB2  lea.l    $31a6e(pc), a0
loc_031AB6:
  031AB6  moveq    #$0, d0
  031AB8  move.b   $ce(a4), d0
  031ABC  add.w    d0, d0
  031ABE  move.w   (a0, d0.w), d0
  031AC2  addq.b   #$1, $ce(a4)
  031AC6  tst.w    d0
  031AC8  bmi.b    $31ad2
  031ACA  move.w   d0, $26(a4)
  031ACE  bra.w    $31860
loc_031AD2:
  031AD2  movea.l  $84(a4), a0                ; o.pai
  031AD6  addq.b   #$1, $d1(a0)
  031ADA  move.l   #$31ae4, (a4)              ; -> draw_peca_fechada
  031AE0  bra.w    $31860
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
draw_peca_fechada:   ; $031AE4
  031AE4  movea.l  $84(a4), a0                ; o.pai
  031AE8  cmpi.b   #$8, $d1(a0)
  031AEE  bcs.w    $31860
  031AF2  move.l   #$31af8, (a4)              ; -> draw_peca_some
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
draw_peca_some:   ; $031AF8
  031AF8  move.w   #$1, d0
  031AFC  bsr.w    $30e52                     ; zoom_y_subtrai
  031B00  move.l   $c6(a4), d0
  031B04  add.l    d0, $54(a4)                ; o.freio_x
  031B08  move.w   $54(a4), d0                ; o.freio_x
  031B0C  add.w    d0, $26(a4)
  031B10  move.w   $c2(a4), d0                ; o.acao_e
  031B14  tst.b    $d1(a4)                    ; o.cont_flags
  031B18  bne.b    $31b24
  031B1A  cmp.w    $26(a4), d0
  031B1E  blt.w    $31860
  031B22  bra.b    $31b2c
loc_031B24:
  031B24  cmp.w    $26(a4), d0
  031B28  bgt.w    $31860
loc_031B2C:
  031B2C  movea.l  $84(a4), a0                ; o.pai
  031B30  addq.b   #$1, $d1(a0)
  031B34  jmp      $34a8.l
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
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
