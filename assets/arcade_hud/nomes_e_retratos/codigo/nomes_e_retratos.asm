; KOF'98 (68000), rotinas de nomes_e_retratos. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
nomes_troca:   ; $0333DC
  0333DC  move.w   $170(a5), d0
  0333E0  cmp.w    $256(a5), d0
  0333E4  beq.b    $33400
  0333E6  move.w   #$70e6, d2
  0333EA  move.b   #$2, $64fc(a5)
  0333F0  bsr.w    $33430                     ; nome_do_lutador
  0333F4  move.b   #$ff, $64fc(a5)
  0333FA  move.w   $170(a5), $256(a5)
loc_033400:
  033400  move.w   $370(a5), d0
  033404  cmp.w    $456(a5), d0
  033408  beq.b    $3342e
  03340A  lea.l    $b4e5e.l, a0
  033410  move.w   d0, d2
  033412  add.w    d2, d2
  033414  move.w   (a0, d2.w), d2
  033418  move.b   #$3, $64fc(a5)
  03341E  bsr.w    $33430                     ; nome_do_lutador
  033422  move.b   #$ff, $64fc(a5)
  033428  move.w   $370(a5), $456(a5)
loc_03342E:
  03342E  rts      

; ----------------------------------------------------------------------
nome_do_lutador:   ; $033430
  033430  lea.l    $b3e46.l, a0
  033436  add.w    d0, d0
  033438  add.w    d0, d0
  03343A  movea.l  (a0, d0.w), a0
  03343E  jsr      $72e4.w                    ; fix_texto_com_posicao
  033442  rts      

; ----------------------------------------------------------------------
retrato_some:   ; $035602
  035602  moveq    #$0, d0
  035604  addi.w   #$30, $c2(a4)              ; o.acao_e
  03560A  move.b   $c3(a4), $2e(a4)
  035610  cmpi.w   #$ff, $c2(a4)              ; o.acao_e
  035616  blt.w    $35628
  03561A  move.b   #$ff, $2e(a4)
  035620  move.w   #$ff, $c2(a4)              ; o.acao_e
  035626  moveq    #$ff, d0
loc_035628:
  035628  rts      

; ----------------------------------------------------------------------
retrato_acompanha_lutador:   ; $0356AE
  0356AE  movea.l  $84(a4), a0                ; o.pai
  0356B2  cmpi.w   #$3, $72(a0)
  0356B8  bne.b    $356bc
  0356BA  rts      
loc_0356BC:
  0356BC  tst.b    $d0(a0)
  0356C0  bne.w    $356da
  0356C4  move.w   $2e(a0), $2e(a4)
  0356CA  move.w   $24(a0), $24(a4)
  0356D0  move.w   $26(a0), $26(a4)
  0356D6  bra.w    $351de
loc_0356DA:
  0356DA  jmp      $34a8.w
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
loc_0351DE:
  0351DE  jsr      $5ba6.w                    ; anim_step
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
retrato_inicio:   ; $0356DE
  0356DE  tst.b    $6d12(a5)
  0356E2  bne.b    $356f0
  0356E4  btst.b   #$0, $2849(a5)
  0356EA  beq.b    $356f0
  0356EC  bsr.w    $35896                     ; nomes_da_equipe_carrega
loc_0356F0:
  0356F0  move.l   #$356f6, (a4)              ; -> retrato_escondido

; ----------------------------------------------------------------------
retrato_escondido:   ; $0356F6
  0356F6  tst.b    $283e(a5)
  0356FA  bpl.b    $356fe
  0356FC  rts      
loc_0356FE:
  0356FE  tst.b    $6d12(a5)
  035702  bne.b    $35720
  035704  btst.b   #$0, $2849(a5)
  03570A  beq.b    $35720
  03570C  cmpi.b   #$b, $2849(a5)
  035712  beq.b    $3571c
  035714  cmpi.b   #$5, $2849(a5)
  03571A  bcc.b    $35720
loc_03571C:
  03571C  bsr.w    $3590c                     ; nomes_da_equipe_desenha
loc_035720:
  035720  move.l   #$35726, (a4)              ; -> retrato_ativo

; ----------------------------------------------------------------------
retrato_ativo:   ; $035726
  035726  tst.b    $283e(a5)
  03572A  bpl.b    $35734
  03572C  move.l   #$356f6, (a4)              ; -> retrato_escondido
  035732  rts      
loc_035734:
  035734  moveq    #$0, d0
  035736  move.b   $cf(a4), d0
  03573A  lea.l    $3574c(pc), a0
  03573E  nop      
  035740  add.w    d0, d0
  035742  move.w   (a0, d0.w), d0
  035746  lea.l    (a0, d0.w), a0
  03574A  jmp      (a0)

; ----------------------------------------------------------------------
retrato_0_espera:   ; $035756
  035756  subq.w   #$1, $d2(a4)               ; o.acao_a
  03575A  bpl.w    $3585a
  03575E  move.b   #$1, $cf(a4)
  035764  bra.w    $35892
        ; ...
loc_03585A:
  03585A  move.w   #$67, d1
  03585E  movea.l  $84(a4), a0                ; o.pai
  035862  move.w   $70(a0), d0
  035866  tst.b    $1d6(a4)                   ; o.ex
  03586A  beq.b    $35888
  03586C  cmpi.w   #$24, d0
  035870  beq.b    $35884
  035872  move.w   d0, d2
  035874  subi.w   #$15, d2
  035878  cmpi.w   #$3, d2
  03587C  bcc.b    $35888
  03587E  addi.w   #$11, d0
  035882  bra.b    $35888
loc_035884:
  035884  addi.w   #$5, d0
loc_035888:
  035888  add.w    d1, d0
  03588A  move.w   d0, $72(a4)                ; o.acao
  03588E  bra.w    $351de
loc_035892:
  035892  bra.w    $351e2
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
loc_0351DE:
  0351DE  jsr      $5ba6.w                    ; anim_step
loc_0351E2:
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
retrato_1_desliza:   ; $035768
  035768  move.l   $88(a4), d0
  03576C  add.l    d0, $50(a4)                ; o.vel_x
  035770  move.w   $50(a4), d0                ; o.vel_x
  035774  add.w    d0, $24(a4)
  035778  move.w   $d4(a4), d0                ; o.acao_b
  03577C  tst.b    $ce(a4)
  035780  bne.b    $3578c
  035782  cmp.w    $24(a4), d0
  035786  bgt.w    $35892
  03578A  bra.b    $35794
loc_03578C:
  03578C  cmp.w    $24(a4), d0
  035790  blt.w    $35892
loc_035794:
  035794  clr.b    $d1(a4)                    ; o.cont_flags
  035798  move.b   #$2, $cf(a4)
  03579E  bra.w    $35892
        ; ...
loc_035892:
  035892  bra.w    $351e2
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
loc_0351E2:
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
retrato_2_balanca:   ; $0357A2
  0357A2  moveq    #$0, d0
  0357A4  move.b   $d1(a4), d0                ; o.cont_flags
  0357A8  lea.l    $357ee(pc), a0
  0357AC  nop      
  0357AE  tst.b    $ce(a4)
  0357B2  beq.b    $357ba
  0357B4  lea.l    $357f6(pc), a0
  0357B8  nop      
loc_0357BA:
  0357BA  add.w    d0, d0
  0357BC  move.w   (a0, d0.w), d0
  0357C0  bmi.b    $357ce
  0357C2  addq.b   #$1, $d1(a4)               ; o.cont_flags
  0357C6  move.w   d0, $24(a4)
  0357CA  bra.w    $35892
loc_0357CE:
  0357CE  move.w   $d4(a4), $24(a4)           ; o.acao_b
  0357D4  move.b   $3a(a4), $d0(a4)
  0357DA  move.w   #$1, $d2(a4)               ; o.acao_a
  0357E0  move.b   #$3, $cf(a4)
  0357E6  clr.b    $d1(a4)                    ; o.cont_flags
  0357EA  bra.w    $35892
        ; ...
loc_035892:
  035892  bra.w    $351e2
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
loc_0351E2:
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
retrato_3_pisca:   ; $0357FE
  0357FE  subq.w   #$1, $d2(a4)               ; o.acao_a
  035802  bpl.w    $35892
  035806  move.w   #$1, $d2(a4)               ; o.acao_a
  03580C  lea.l    $3583e(pc), a0
  035810  nop      
  035812  moveq    #$0, d0
  035814  move.b   $d1(a4), d0                ; o.cont_flags
  035818  move.b   (a0, d0.w), d0
  03581C  cmpi.b   #$ff, d0
  035820  beq.b    $3582e
  035822  addq.b   #$1, $d1(a4)               ; o.cont_flags
  035826  move.b   d0, $3a(a4)
  03582A  bra.w    $35892
loc_03582E:
  03582E  move.b   $d0(a4), $3a(a4)
  035834  move.b   #$4, $cf(a4)
  03583A  bra.w    $35892
        ; ...
loc_035892:
  035892  bra.w    $351e2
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
loc_0351E2:
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
retrato_4_parado:   ; $035842
  035842  tst.b    $283e(a5)
  035846  bpl.b    $3584a
  035848  rts      
loc_03584A:
  03584A  tst.b    $6cd6(a5)
  03584E  bpl.b    $35854
  035850  bra.w    $35892
loc_035854:
  035854  move.b   #$ff, $6cd6(a5)
  03585A  move.w   #$67, d1
  03585E  movea.l  $84(a4), a0                ; o.pai
  035862  move.w   $70(a0), d0
  035866  tst.b    $1d6(a4)                   ; o.ex
  03586A  beq.b    $35888
  03586C  cmpi.w   #$24, d0
  035870  beq.b    $35884
  035872  move.w   d0, d2
  035874  subi.w   #$15, d2
  035878  cmpi.w   #$3, d2
  03587C  bcc.b    $35888
  03587E  addi.w   #$11, d0
  035882  bra.b    $35888
loc_035884:
  035884  addi.w   #$5, d0
loc_035888:
  035888  add.w    d1, d0
  03588A  move.w   d0, $72(a4)                ; o.acao
  03588E  bra.w    $351de
loc_035892:
  035892  bra.w    $351e2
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
loc_0351DE:
  0351DE  jsr      $5ba6.w                    ; anim_step
loc_0351E2:
  0351E2  jmp      $600e.l

; ----------------------------------------------------------------------
nomes_da_equipe_carrega:   ; $035896
  035896  movem.l  a4, -(a7)
  03589A  lea.l    $ca(a4), a1
  03589E  lea.l    $c6(a4), a6
  0358A2  movea.l  $c2(a4), a0                ; o.acao_e
  0358A6  lea.l    $4(a0), a2
  0358AA  lea.l    $a(a0), a3
  0358AE  lea.l    $7(a0), a4
  0358B2  moveq    #$0, d0
  0358B4  moveq    #$2, d7
loc_0358B6:
  0358B6  move.b   (a3)+, d0
  0358B8  move.b   (a2, d0.w), (a1)+
  0358BC  move.b   (a4, d0.w), (a6)+
  0358C0  dbra     d7, $358b6
  0358C4  movem.l  (a7)+, a4
  0358C8  movea.l  $c2(a4), a0                ; o.acao_e
  0358CC  tst.b    $3(a0)
  0358D0  beq.b    $3590a
  0358D2  bsr.w    $358de                     ; nomes_da_equipe_gira
  0358D6  cmpi.b   #$1, $3(a0)
  0358DC  beq.b    $3590a
        ; ...
loc_03590A:
  03590A  rts      

; ----------------------------------------------------------------------
nomes_da_equipe_gira:   ; $0358DE
  0358DE  move.b   $ca(a4), d0
  0358E2  move.b   $c6(a4), d1
  0358E6  ori.b    #$80, d0
  0358EA  move.b   $cb(a4), $ca(a4)
  0358F0  move.b   $c7(a4), $c6(a4)
  0358F6  move.b   $cc(a4), $cb(a4)
  0358FC  move.b   $c8(a4), $c7(a4)
  035902  move.b   d0, $cc(a4)
  035906  move.b   d1, $c8(a4)
  03590A  rts      

; ----------------------------------------------------------------------
nomes_da_equipe_desenha:   ; $03590C
  03590C  moveq    #$0, d2
  03590E  lea.l    $cb(a4), a2
  035912  move.w   #$1, d7
loc_035916:
  035916  tst.b    $ce(a4)
  03591A  bne.b    $35944
  03591C  cmpi.b   #$c, $284b(a5)
  035922  beq.b    $35944
  035924  cmpi.b   #$d, $284b(a5)
  03592A  beq.b    $35944
  03592C  lea.l    $b7c84.l, a1
  035932  move.w   d2, d3
  035934  add.w    d3, d3
  035936  move.w   (a1, d3.w), d0
  03593A  swap     d0
  03593C  lea.l    $b7c8c.l, a3
  035942  bra.b    $3596e
loc_035944:
  035944  cmpi.b   #$c, $285c(a5)
  03594A  beq.w    $359b2
  03594E  cmpi.b   #$d, $285c(a5)
  035954  beq.w    $359b2
  035958  lea.l    $b7c88.l, a1
  03595E  move.w   d2, d3
  035960  add.w    d3, d3
  035962  move.w   (a1, d3.w), d0
  035966  swap     d0
  035968  lea.l    $b7cd8.l, a3
loc_03596E:
  03596E  moveq    #$0, d3
  035970  moveq    #$0, d4
  035972  move.b   (a2)+, d3
  035974  bpl.b    $3597c
  035976  moveq    #$1, d4
  035978  bclr.b   #$7, d3
loc_03597C:
  03597C  add.w    d3, d3
  03597E  move.w   (a3, d3.w), d3
  035982  lea.l    (a3, d3.w), a3
  035986  move.b   (a3)+, d0
  035988  lsl.w    #$8, d0
  03598A  tst.w    d4
  03598C  beq.b    $35996
  03598E  andi.w   #$fff, d0
  035992  ori.w    #$b000, d0
loc_035996:
  035996  move.b   (a3)+, d0
  035998  cmpi.b   #$ff, d0
  03599C  beq.b    $359ac
  03599E  move.l   d0, $3c0000.l
  0359A4  addi.l   #$200000, d0
  0359AA  bra.b    $35996
loc_0359AC:
  0359AC  addq.w   #$1, d2
  0359AE  dbra     d7, $35916
loc_0359B2:
  0359B2  rts      
