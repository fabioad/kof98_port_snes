; KOF'98 (68000), rotinas de vs. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
vs_escreve_nome:   ; $02F948
  02F948  lea.l    $100(a5), a1
  02F94C  tst.b    $170(a4)                   ; o.cpu
  02F950  beq.b    $2f956
  02F952  lea.l    $300(a5), a1
loc_02F956:
  02F956  moveq    #$0, d0
  02F958  move.b   $71(a1), d0
  02F95C  move.b   d0, d1
  02F95E  lea.l    $b48ca.l, a0
  02F964  move.w   #$7078, d2
  02F968  move.b   #$2, $64fc(a5)
  02F96E  tst.b    $170(a4)                   ; o.cpu
  02F972  beq.b    $2f984
  02F974  lea.l    $b455c.l, a0
  02F97A  move.w   #$72b8, d2
  02F97E  move.b   #$3, $64fc(a5)
loc_02F984:
  02F984  add.w    d0, d0
  02F986  add.w    d0, d0
  02F988  movea.l  (a0, d0.w), a0
  02F98C  cmpi.b   #$9, d1
  02F990  beq.b    $2f9d2
  02F992  cmpi.b   #$a, d1
  02F996  beq.b    $2f9d2
  02F998  cmpi.b   #$b, d1
  02F99C  beq.b    $2f9d2
  02F99E  cmpi.b   #$11, d1
  02F9A2  beq.b    $2f9d2
  02F9A4  cmpi.b   #$16, d1
  02F9A8  beq.b    $2f9d2
  02F9AA  cmpi.b   #$17, d1
  02F9AE  beq.b    $2f9d2
  02F9B0  cmpi.b   #$1c, d1
  02F9B4  beq.b    $2f9d2
  02F9B6  cmpi.b   #$1d, d1
  02F9BA  beq.b    $2f9d2
  02F9BC  cmpi.b   #$1e, d1
  02F9C0  beq.b    $2f9d2
  02F9C2  cmpi.b   #$21, d1
  02F9C6  beq.b    $2f9d2
  02F9C8  cmpi.b   #$24, d1
  02F9CC  beq.b    $2f9d2
  02F9CE  bra.w    $2f9d4
loc_02F9D2:
  02F9D2  addq.w   #$1, d2
loc_02F9D4:
  02F9D4  addi.w   #$80, d2
  02F9D8  jsr      $75c4.w                    ; fix_texto_grande
  02F9DC  move.b   #$ff, $64fc(a5)
  02F9E2  jmp      $34a8.w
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
vs_oval_quadro_0:   ; $02F9E6
  02F9E6  movea.l  $84(a4), a0                ; o.pai
  02F9EA  cmpi.b   #$3, $d1(a0)
  02F9F0  bcc.w    $2fb26
  02F9F4  subq.w   #$1, $d2(a4)               ; o.acao_a
  02F9F8  bmi.b    $2f9fc
  02F9FA  rts      
loc_02F9FC:
  02F9FC  move.w   #$ff, $2e(a4)
  02FA02  move.w   #$70, d1
  02FA06  move.w   #$e, d2
  02FA0A  move.w   #$0, d3
  02FA0E  jsr      $4de0.l                    ; paletas_carrega_seguidas
  02FA14  move.l   #$2fa1a, (a4)              ; -> vs_oval_quadro_1
        ; ...
loc_02FB26:
  02FB26  jmp      $34a8.l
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
vs_oval_quadro_1:   ; $02FA1A
  02FA1A  movea.l  $84(a4), a0                ; o.pai
  02FA1E  cmpi.b   #$3, $d1(a0)
  02FA24  bcc.w    $2fb26
  02FA28  move.w   #$0, ccr
  02FA2C  addi.b   #$20, $2e(a4)
  02FA32  bcc.w    $31860
  02FA36  move.w   #$ffff, $2e(a4)
  02FA3C  move.w   #$2, $d2(a4)               ; o.acao_a
  02FA42  move.l   #$2fa48, (a4)              ; -> vs_oval_quadro_2
        ; ...
loc_02FB26:
  02FB26  jmp      $34a8.l
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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

; ----------------------------------------------------------------------
vs_oval_quadro_2:   ; $02FA48
  02FA48  movea.l  $84(a4), a0                ; o.pai
  02FA4C  cmpi.b   #$3, $d1(a0)
  02FA52  bcc.w    $2fb26
  02FA56  bsr.w    $2fb2c                     ; vs_oval_desenha_5x5
  02FA5A  subq.w   #$1, $d2(a4)               ; o.acao_a
  02FA5E  bmi.b    $2fa62
  02FA60  rts      
loc_02FA62:
  02FA62  lea.l    $2f948(pc), a0
  02FA66  move.w   #$3500, d0
  02FA6A  jsr      $3434.l                    ; spawn_object
  02FA70  move.l   a4, $84(a1)
  02FA74  clr.b    $170(a1)
  02FA78  lea.l    $2f948(pc), a0
  02FA7C  move.w   #$3500, d0
  02FA80  jsr      $3434.l                    ; spawn_object
  02FA86  move.l   a4, $84(a1)
  02FA8A  move.b   #$1, $170(a1)
  02FA90  lea.l    $2fbba(pc), a0
  02FA94  nop      
  02FA96  lea.l    $2fbda(pc), a1
  02FA9A  nop      
  02FA9C  jsr      $4d7e.l                    ; motor_004d7e
  02FAA2  move.w   #$2, $d2(a4)               ; o.acao_a
  02FAA8  move.l   #$2faae, (a4)              ; -> vs_oval_quadro_3
        ; ...
loc_02FB26:
  02FB26  jmp      $34a8.l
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
vs_oval_quadro_3:   ; $02FAAE
  02FAAE  movea.l  $84(a4), a0                ; o.pai
  02FAB2  cmpi.b   #$3, $d1(a0)
  02FAB8  bcc.w    $2fb26
  02FABC  subq.w   #$1, $d2(a4)               ; o.acao_a
  02FAC0  bpl.w    $31860
  02FAC4  lea.l    $2fbc2(pc), a0
  02FAC8  nop      
  02FACA  lea.l    $2fbda(pc), a1
  02FACE  nop      
  02FAD0  jsr      $4d7e.l                    ; motor_004d7e
  02FAD6  move.w   #$2, $d2(a4)               ; o.acao_a
  02FADC  move.l   #$2fae2, (a4)              ; -> vs_oval_quadro_4
        ; ...
loc_02FB26:
  02FB26  jmp      $34a8.l
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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

; ----------------------------------------------------------------------
vs_oval_quadro_4:   ; $02FAE2
  02FAE2  movea.l  $84(a4), a0                ; o.pai
  02FAE6  cmpi.b   #$3, $d1(a0)
  02FAEC  bcc.w    $2fb26
  02FAF0  subq.w   #$1, $d2(a4)               ; o.acao_a
  02FAF4  bpl.w    $31860
  02FAF8  lea.l    $2fbca(pc), a0
  02FAFC  nop      
  02FAFE  lea.l    $2fbda(pc), a1
  02FB02  nop      
  02FB04  jsr      $4d7e.l                    ; motor_004d7e
  02FB0A  movea.l  $84(a4), a0                ; o.pai
  02FB0E  addq.b   #$1, $d1(a0)
  02FB12  move.l   #$2fb18, (a4)              ; -> vs_oval_parado
        ; ...
loc_02FB26:
  02FB26  jmp      $34a8.l
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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

; ----------------------------------------------------------------------
vs_oval_parado:   ; $02FB18
  02FB18  movea.l  $84(a4), a0                ; o.pai
  02FB1C  cmpi.b   #$3, $d1(a0)
  02FB22  bcs.w    $31860
  02FB26  jmp      $34a8.l
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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

; ----------------------------------------------------------------------
vs_oval_desenha_5x5:   ; $02FB2C
  02FB2C  lea.l    $2fb88(pc), a0
  02FB30  nop      
  02FB32  moveq    #$9, d7
  02FB34  move.w   #$71f8, d0
  02FB38  swap     d0
  02FB3A  move.w   #$ea00, d0
loc_02FB3E:
  02FB3E  moveq    #$4, d6
loc_02FB40:
  02FB40  move.b   (a0)+, d0
  02FB42  move.l   d0, $3c0000.l
  02FB48  addi.l   #$10000, d0
  02FB4E  dbra     d6, $2fb40
  02FB52  addi.l   #$1b0000, d0
  02FB58  dbra     d7, $2fb3e
  02FB5C  rts      

; ----------------------------------------------------------------------
vs_oval_apaga:   ; $02FB5E
  02FB5E  moveq    #$9, d7
  02FB60  move.w   #$71f8, d0
  02FB64  swap     d0
  02FB66  move.w   #$eaff, d0
loc_02FB6A:
  02FB6A  moveq    #$4, d6
loc_02FB6C:
  02FB6C  move.l   d0, $3c0000.l
  02FB72  addi.l   #$10000, d0
  02FB78  dbra     d6, $2fb6c
  02FB7C  addi.l   #$1b0000, d0
  02FB82  dbra     d7, $2fb6a
  02FB86  rts      

; ----------------------------------------------------------------------
vs_locutor_nome_p1:   ; $030960
  030960  tst.b    $5d6(a5)
  030964  bne.w    $309d8
  030968  subq.w   #$1, $d2(a4)               ; o.acao_a
  03096C  bmi.b    $30970
  03096E  rts      
loc_030970:
  030970  lea.l    $309dc(pc), a0
  030974  nop      
  030976  move.w   $170(a5), d0
  03097A  add.w    d0, d0
  03097C  move.w   (a0, d0.w), d0
  030980  jsr      $7a98.w                    ; play_sound
  030984  move.w   #$3c, $d2(a4)              ; o.acao_a
  03098A  move.l   #$30990, (a4)              ; -> vs_locutor_versus
        ; ...
loc_0309D8:
  0309D8  jmp      $34a8.w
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
vs_locutor_versus:   ; $030990
  030990  tst.b    $5d6(a5)
  030994  bne.w    $309d8
  030998  subq.w   #$1, $d2(a4)               ; o.acao_a
  03099C  bmi.b    $309a0
  03099E  rts      
loc_0309A0:
  0309A0  move.w   #$49d, d0
  0309A4  jsr      $7a98.w                    ; play_sound
  0309A8  move.w   #$28, $d2(a4)              ; o.acao_a
  0309AE  move.l   #$309b4, (a4)              ; -> vs_locutor_nome_p2
        ; ...
loc_0309D8:
  0309D8  jmp      $34a8.w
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
vs_locutor_nome_p2:   ; $0309B4
  0309B4  tst.b    $5d6(a5)
  0309B8  bne.w    $309d8
  0309BC  subq.w   #$1, $d2(a4)               ; o.acao_a
  0309C0  bmi.b    $309c4
  0309C2  rts      
loc_0309C4:
  0309C4  lea.l    $309dc(pc), a0
  0309C8  nop      
  0309CA  move.w   $370(a5), d0
  0309CE  add.w    d0, d0
  0309D0  move.w   (a0, d0.w), d0
  0309D4  jsr      $7a98.w                    ; play_sound
loc_0309D8:
  0309D8  jmp      $34a8.w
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
vs_locutor_nome_atrasado:   ; $032E4C
  032E4C  btst.b   #$2, $2840(a5)
  032E52  bne.w    $32e76
  032E56  subq.w   #$1, $d2(a4)               ; o.acao_a
  032E5A  bmi.b    $32e5e
  032E5C  rts      
loc_032E5E:
  032E5E  bsr.w    $2f078                     ; acha_lutador_do_lado
  032E62  movea.l  a0, a3
  032E64  lea.l    $309dc(pc), a0
  032E68  move.w   $70(a3), d0
  032E6C  add.w    d0, d0
  032E6E  move.w   (a0, d0.w), d0
  032E72  jsr      $7a98.w                    ; play_sound
loc_032E76:
  032E76  jmp      $34a8.w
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
