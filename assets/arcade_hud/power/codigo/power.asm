; KOF'98 (68000), rotinas de power. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
hud_atualiza_p1_e_p2:   ; $033444
  033444  lea.l    $100(a5), a4
  033448  lea.l    $b4ff2.l, a0
  03344E  lea.l    $6cd1(a5), a1
  033452  bsr.w    $33464                     ; hud_atualiza_um_lado
  033456  lea.l    $300(a5), a4
  03345A  lea.l    $b4ffe.l, a0
  033460  lea.l    $6cd2(a5), a1

; ----------------------------------------------------------------------
hud_atualiza_um_lado:   ; $033464
  033464  tst.b    (a1)
  033466  bne.w    $33f3c                     ; pontuacao_atualiza
  03346A  cmpi.b   #$2, $1ec(a4)              ; o.est_1ec
  033470  beq.w    $334b6
loc_033474:
  033474  tst.b    $152(a4)
  033478  bmi.b    $3348c
  03347A  subq.b   #$1, $152(a4)
  03347E  bpl.b    $3348c
  033480  andi.b   #$ef, $153(a4)
  033486  moveq    #$10, d0
  033488  or.b     d0, $153(a4)
loc_03348C:
  03348C  move.b   $170(a4), d5               ; o.cpu
  033490  andi.w   #$1, d5
  033494  lea.l    $335f2(pc), a1
  033498  nop      
  03349A  tst.b    $1d5(a4)                   ; o.modo_extra
  03349E  bne.b    $334a6
  0334A0  lea.l    $3360e(pc), a1
  0334A4  nop      
loc_0334A6:
  0334A6  moveq    #$0, d0
  0334A8  move.b   $14d(a4), d0
  0334AC  add.w    d0, d0
  0334AE  add.w    d0, d0
  0334B0  movea.l  (a1, d0.w), a1
  0334B4  jmp      (a1)
loc_0334B6:
  0334B6  cmpi.b   #$6, $2849(a5)
  0334BC  beq.b    $33474
  0334BE  move.w   $e8(a4), d0                ; o.barra
  0334C2  cmp.w    $14e(a4), d0
  0334C6  beq.w    $33f3c                     ; pontuacao_atualiza
  0334CA  move.w   d0, $14e(a4)
  0334CE  bsr.w    $34a86                     ; power_painel_adv_ex
  0334D2  moveq    #$a, d3
  0334D4  btst.b   #$0, $170(a4)              ; o.cpu
  0334DA  bne.b    $33500
  0334DC  move.w   #$703b, d0
  0334E0  lea.l    $335c6(pc), a1
  0334E4  nop      
  0334E6  move.w   #$6c00, d4
  0334EA  tst.b    $1d5(a4)                   ; o.modo_extra
  0334EE  beq.w    $3351e
  0334F2  move.w   #$6e00, d4
  0334F6  lea.l    $335dc(pc), a1
  0334FA  nop      
  0334FC  bra.w    $3351e
loc_033500:
  033500  move.w   #$739b, d0
  033504  lea.l    $335d1(pc), a1
  033508  nop      
  03350A  move.w   #$8c00, d4
  03350E  tst.b    $1d5(a4)                   ; o.modo_extra
  033512  beq.b    $3351e
  033514  lea.l    $335e7(pc), a1
  033518  nop      
  03351A  move.w   #$8e00, d4
loc_03351E:
  03351E  swap     d0
  033520  move.w   d4, d0
loc_033522:
  033522  move.b   (a1)+, d0
  033524  move.l   d0, $3c0000.l
  03352A  addi.l   #$10010, d0
  033530  move.l   d0, $3c0000.l
  033536  addi.l   #$1f0000, d0
  03353C  dbra     d3, $33522
  033540  tst.b    $1d5(a4)                   ; o.modo_extra
  033544  bne.w    $33f3c                     ; pontuacao_atualiza
  033548  move.w   #$717b, d0
  03354C  move.w   #$58ac, d4
  033550  btst.b   #$0, $170(a4)              ; o.cpu
  033556  beq.b    $33560
  033558  move.w   #$739b, d0
  03355C  move.w   #$58ad, d4
loc_033560:
  033560  swap     d0
  033562  move.w   d4, d0
  033564  move.l   d0, $3c0000.l
  03356A  addi.l   #$10010, d0
  033570  move.l   d0, $3c0000.l
  033576  move.w   #$703b, d0
  03357A  move.w   #$5cca, d4
  03357E  btst.b   #$0, $170(a4)              ; o.cpu
  033584  beq.b    $3358e
  033586  move.w   #$74bb, d0
  03358A  move.w   #$5ce8, d4
loc_03358E:
  03358E  swap     d0
  033590  move.w   d4, d0
  033592  move.l   d0, $3c0000.l
  033598  addi.l   #$10010, d0
  03359E  move.l   d0, $3c0000.l
  0335A4  addi.l   #$1f0000, d0
  0335AA  subi.l   #$f, d0
  0335B0  move.l   d0, $3c0000.l
  0335B6  addi.l   #$10010, d0
  0335BC  move.l   d0, $3c0000.l
  0335C2  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_adv_0_carga:   ; $033622
  033622  moveq    #$0, d6
  033624  bsr.w    $33a14                     ; power_limpa_linha_de_cima
  033628  move.w   $e8(a4), d0                ; o.barra
  03362C  movea.l  $4(a0), a1
  033630  cmp.w    $14e(a4), d0
  033634  bne.b    $3363e
  033636  move.b   #$4, $14d(a4)
  03363C  bra.b    $33642
loc_03363E:
  03363E  move.w   d0, $14e(a4)
loc_033642:
  033642  bsr.w    $33b20                     ; power_barra_desenha
  033646  move.b   $1e3(a4), d0               ; o.estoque
  03364A  move.b   $15f(a4), d1
  03364E  andi.b   #$f, d1
  033652  cmp.b    d1, d0
  033654  bls.b    $33668
  033656  move.b   #$1, $14d(a4)
  03365C  andi.b   #$ef, $153(a4)
  033662  move.b   #$1, $152(a4)
loc_033668:
  033668  andi.b   #$f, d0
  03366C  andi.b   #$f0, $15f(a4)
  033672  or.b     d0, $15f(a4)
  033676  bra.w    $336dc
        ; ...
loc_0336DC:
  0336DC  moveq    #$0, d0
  0336DE  move.b   $11f(a4), d0
  0336E2  add.w    d0, d0
  0336E4  add.w    d0, d0
  0336E6  lea.l    $336f2(pc), a1
  0336EA  nop      
  0336EC  movea.l  (a1, d0.w), a1
  0336F0  jmp      (a1)

; ----------------------------------------------------------------------
power_adv_1_estoque_subiu:   ; $03367A
  03367A  bsr.w    $33a14                     ; power_limpa_linha_de_cima
  03367E  btst.b   #$4, $153(a4)
  033684  beq.w    $336dc
  033688  addq.b   #$1, $14d(a4)
  03368C  ori.b    #$40, $153(a4)
  033692  andi.b   #$ef, $153(a4)
  033698  move.b   #$1, $152(a4)
  03369E  bra.w    $336dc
        ; ...
loc_0336DC:
  0336DC  moveq    #$0, d0
  0336DE  move.b   $11f(a4), d0
  0336E2  add.w    d0, d0
  0336E4  add.w    d0, d0
  0336E6  lea.l    $336f2(pc), a1
  0336EA  nop      
  0336EC  movea.l  (a1, d0.w), a1
  0336F0  jmp      (a1)

; ----------------------------------------------------------------------
power_adv_2_espera:   ; $0336A2
  0336A2  bsr.w    $33a14                     ; power_limpa_linha_de_cima
  0336A6  btst.b   #$4, $153(a4)
  0336AC  beq.w    $336dc
  0336B0  andi.b   #$af, $153(a4)
  0336B6  addq.b   #$1, $14d(a4)
  0336BA  clr.b    $154(a4)
  0336BE  move.w   #$ffff, $14e(a4)
  0336C4  bra.w    $336dc
        ; ...
loc_0336DC:
  0336DC  moveq    #$0, d0
  0336DE  move.b   $11f(a4), d0
  0336E2  add.w    d0, d0
  0336E4  add.w    d0, d0
  0336E6  lea.l    $336f2(pc), a1
  0336EA  nop      
  0336EC  movea.l  (a1, d0.w), a1
  0336F0  jmp      (a1)

; ----------------------------------------------------------------------
power_adv_4_parada:   ; $0336C8
  0336C8  move.w   $e8(a4), d0                ; o.barra
  0336CC  cmp.w    $14e(a4), d0
  0336D0  beq.w    $336dc
  0336D4  clr.b    $14d(a4)
  0336D8  bra.w    $33622                     ; power_adv_0_carga
loc_0336DC:
  0336DC  moveq    #$0, d0
  0336DE  move.b   $11f(a4), d0
  0336E2  add.w    d0, d0
  0336E4  add.w    d0, d0
  0336E6  lea.l    $336f2(pc), a1
  0336EA  nop      
  0336EC  movea.l  (a1, d0.w), a1
  0336F0  jmp      (a1)

; ----------------------------------------------------------------------
power_painel_0_desenha:   ; $03373A
  03373A  bsr.w    $34a86                     ; power_painel_adv_ex
  03373E  addq.b   #$1, $11f(a4)
  033742  clr.b    $154(a4)
  033746  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_painel_1_espera_max:   ; $03374A
  03374A  btst.b   #$4, $e0(a4)               ; o.est0
  033750  beq.w    $33f3c                     ; pontuacao_atualiza
  033754  addq.b   #$1, $11f(a4)
  033758  move.b   #$2, $11c(a4)
  03375E  clr.b    $154(a4)
  033762  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_moldura:   ; $033814
  033814  move.w   #$7059, d0
  033818  tst.b    d5
  03381A  beq.b    $33820
  03381C  move.w   #$7359, d0
loc_033820:
  033820  swap     d0
  033822  move.w   #$5800, d0
  033826  move.b   -$7f71(a5), d1
  03382A  andi.b   #$4, d1
  03382E  bne.b    $33834
  033830  move.w   #$f800, d0
loc_033834:
  033834  lea.l    $33852(pc), a1
  033838  nop      
loc_03383A:
  03383A  move.b   (a1)+, d0
  03383C  cmpi.b   #$ff, d0
  033840  bne.b    $33844
  033842  rts      
loc_033844:
  033844  move.l   d0, $3c0000.l
  03384A  addi.l   #$200000, d0
  033850  bra.b    $3383a

; ----------------------------------------------------------------------
power_extra_0_carga:   ; $03397C
  03397C  moveq    #$0, d6
  03397E  cmpi.w   #$42, $72(a4)              ; o.acao
  033984  beq.b    $3398e
  033986  cmpi.w   #$43, $72(a4)              ; o.acao
  03398C  bne.b    $33994
loc_03398E:
  03398E  clr.b    $11e(a4)
  033992  moveq    #$1, d6
loc_033994:
  033994  bsr.w    $33a14                     ; power_limpa_linha_de_cima
  033998  move.w   $e8(a4), d0                ; o.barra
  03399C  movea.l  $4(a0), a1
  0339A0  tst.w    d6
  0339A2  beq.b    $339c4
  0339A4  cmp.w    $14e(a4), d0
  0339A8  bne.b    $339d2
  0339AA  move.w   d0, d3
  0339AC  lsr.w    #$8, d3
  0339AE  lsr.w    #$1, d3
  0339B0  andi.w   #$7, d3
  0339B4  andi.b   #$f0, $153(a4)
  0339BA  or.b     d3, $153(a4)
  0339BE  clr.b    $154(a4)
  0339C2  bra.b    $339d6
loc_0339C4:
  0339C4  cmp.w    $14e(a4), d0
  0339C8  bne.b    $339d2
  0339CA  move.b   #$6, $14d(a4)
  0339D0  bra.b    $339d6
loc_0339D2:
  0339D2  move.w   d0, $14e(a4)
loc_0339D6:
  0339D6  bsr.w    $33b20                     ; power_barra_desenha
  0339DA  addq.b   #$1, $154(a4)
  0339DE  btst.b   #$4, $e0(a4)               ; o.est0
  0339E4  beq.b    $33a10
  0339E6  move.b   #$1, $14d(a4)
  0339EC  clr.b    $154(a4)
  0339F0  moveq    #$0, d7
  0339F2  cmpi.w   #$10, $138(a4)             ; o.vida
  0339F8  bgt.b    $339fc
  0339FA  moveq    #$1, d7
loc_0339FC:
  0339FC  andi.b   #$f0, $153(a4)
  033A02  or.b     d7, $153(a4)
  033A06  move.b   #$1, $11d(a4)
  033A0C  bra.w    $33cb0                     ; power_extra_1_abre_maximum
loc_033A10:
  033A10  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_limpa_linha_de_cima:   ; $033A14
  033A14  tst.b    $1d5(a4)                   ; o.modo_extra
  033A18  beq.b    $33a40
  033A1A  move.w   #$703a, d0
  033A1E  tst.b    d5
  033A20  beq.b    $33a26
  033A22  move.w   #$735a, d0
loc_033A26:
  033A26  swap     d0
  033A28  move.w   #$320, d0
  033A2C  move.l   d0, d1
  033A2E  moveq    #$c, d7
loc_033A30:
  033A30  move.l   d0, $3c0000.l
  033A36  addi.l   #$200000, d0
  033A3C  dbra     d7, $33a30
loc_033A40:
  033A40  tst.b    d5
  033A42  bne.b    $33a7a
  033A44  lea.l    $b51f7.l, a1
  033A4A  move.w   #$703b, d0
  033A4E  moveq    #$9, d3
  033A50  move.w   #$6c00, d4
  033A54  tst.b    $1d5(a4)                   ; o.modo_extra
  033A58  beq.w    $33aae
  033A5C  move.w   #$6e00, d4
  033A60  lea.l    $b51d2.l, a1
  033A66  moveq    #$0, d3
  033A68  move.b   $1e7(a4), d3
  033A6C  add.w    d3, d3
  033A6E  add.w    d3, d3
  033A70  movea.l  (a1, d3.w), a1
  033A74  moveq    #$c, d3
  033A76  bra.w    $33aae
loc_033A7A:
  033A7A  move.w   #$73bb, d0
  033A7E  moveq    #$9, d3
  033A80  lea.l    $b5221.l, a1
  033A86  move.w   #$8c00, d4
  033A8A  tst.b    $1d5(a4)                   ; o.modo_extra
  033A8E  beq.b    $33aae
  033A90  lea.l    $b51de.l, a1
  033A96  moveq    #$0, d3
  033A98  move.b   $1e7(a4), d3
  033A9C  add.w    d3, d3
  033A9E  add.w    d3, d3
  033AA0  movea.l  (a1, d3.w), a1
  033AA4  move.w   #$8e00, d4
  033AA8  move.w   #$735b, d0
  033AAC  moveq    #$c, d3
loc_033AAE:
  033AAE  swap     d0
  033AB0  move.w   d4, d0
  033AB2  btst.b   #$6, $153(a4)
  033AB8  beq.b    $33ac2
  033ABA  andi.w   #$fff, d0
  033ABE  ori.w    #$f000, d0
loc_033AC2:
  033AC2  tst.w    d6
  033AC4  beq.b    $33ad4
  033AC6  tst.b    d5
  033AC8  bne.b    $33ad0
  033ACA  addi.w   #$1000, d0
  033ACE  bra.b    $33ad4
loc_033AD0:
  033AD0  addi.w   #$1000, d0
loc_033AD4:
  033AD4  move.l   d0, d1
loc_033AD6:
  033AD6  move.w   d0, d1
  033AD8  move.b   (a1)+, d1
  033ADA  tst.b    $1d5(a4)                   ; o.modo_extra
  033ADE  bne.w    $33b02
  033AE2  cmpi.b   #$ca, d1
  033AE6  beq.b    $33afa
  033AE8  cmpi.b   #$cb, d1
  033AEC  beq.b    $33afa
  033AEE  cmpi.b   #$e8, d1
  033AF2  beq.b    $33afa
  033AF4  cmpi.b   #$e9, d1
  033AF8  bne.b    $33b02
loc_033AFA:
  033AFA  andi.w   #$fff, d1
  033AFE  ori.w    #$5000, d1
loc_033B02:
  033B02  move.l   d1, $3c0000.l
  033B08  addi.l   #$10010, d1
  033B0E  move.l   d1, $3c0000.l
  033B14  addi.l   #$1f0000, d1
  033B1A  dbra     d3, $33ad6
  033B1E  rts      

; ----------------------------------------------------------------------
power_barra_desenha:   ; $033B20
  033B20  lsr.w    #$8, d0
  033B22  lsr.w    #$1, d0
  033B24  mulu.w   #$b, d0
  033B28  adda.w   d0, a1
  033B2A  moveq    #$0, d0
  033B2C  moveq    #$0, d2
  033B2E  move.w   $a(a0), d2
  033B32  moveq    #$7, d1
  033B34  move.b   (a1)+, d0
  033B36  andi.b   #$f0, d0
  033B3A  tst.b    $1d5(a4)                   ; o.modo_extra
  033B3E  bne.b    $33b4e
  033B40  ori.b    #$c, d0
  033B44  tst.b    d5
  033B46  beq.b    $33b86
  033B48  lea.l    $2(a1), a1
  033B4C  bra.b    $33b86
loc_033B4E:
  033B4E  tst.b    d5
  033B50  beq.b    $33b56
  033B52  subi.w   #$40, d2
loc_033B56:
  033B56  moveq    #$9, d1
  033B58  tst.b    $1e7(a4)
  033B5C  beq.b    $33b82
  033B5E  moveq    #$7, d1
  033B60  tst.b    d5
  033B62  beq.b    $33b6c
  033B64  addi.w   #$40, d2
  033B68  lea.l    $2(a1), a1
loc_033B6C:
  033B6C  cmpi.b   #$2, $1e7(a4)
  033B72  bcs.b    $33b82
  033B74  moveq    #$5, d1
  033B76  tst.b    d5
  033B78  beq.b    $33b82
  033B7A  addi.w   #$40, d2
  033B7E  lea.l    $2(a1), a1
loc_033B82:
  033B82  ori.b    #$e, d0
loc_033B86:
  033B86  swap     d2
  033B88  or.l     d2, d0
  033B8A  lsl.w    #$8, d0
  033B8C  tst.w    d6
  033B8E  beq.b    $33b9e
  033B90  tst.b    d5
  033B92  bne.b    $33b9a
  033B94  addi.w   #$1000, d0
  033B98  bra.b    $33b9e
loc_033B9A:
  033B9A  addi.w   #$1000, d0
loc_033B9E:
  033B9E  move.b   (a1)+, d0
  033BA0  tst.w    d6
  033BA2  beq.b    $33bd4
  033BA4  cmpi.b   #$a7, d0
  033BA8  beq.b    $33bd4
  033BAA  cmpi.b   #$87, d0
  033BAE  bne.b    $33bd0
  033BB0  move.b   $153(a4), d3
  033BB4  add.b    $154(a4), d3
  033BB8  andi.b   #$7, d3
  033BBC  addi.b   #$88, d3
  033BC0  moveq    #$0, d4
  033BC2  tst.b    d5
  033BC4  beq.b    $33bca
  033BC6  move.b   #$20, d4
loc_033BCA:
  033BCA  add.b    d4, d3
  033BCC  move.b   d3, d0
  033BCE  bra.b    $33bd4
loc_033BD0:
  033BD0  addi.b   #$40, d0
loc_033BD4:
  033BD4  move.l   d0, $3c0000.l
  033BDA  addi.b   #$10, d0
  033BDE  move.w   d0, $3c0002.l
  033BE4  addi.l   #$200000, d0
  033BEA  dbra     d1, $33b9e
  033BEE  rts      

; ----------------------------------------------------------------------
power_maximum_pisca:   ; $033BF0
  033BF0  lea.l    $b5036.l, a2
  033BF6  move.w   #$703a, d0
  033BFA  move.w   #$7900, d4
  033BFE  btst.b   #$6, $153(a4)
  033C04  beq.b    $33c0a
  033C06  move.w   #$f900, d4
loc_033C0A:
  033C0A  tst.b    d5
  033C0C  beq.b    $33c28
  033C0E  lea.l    $b503e.l, a2
  033C14  move.w   #$735a, d0
  033C18  move.w   #$9a00, d4
  033C1C  btst.b   #$6, $153(a4)
  033C22  beq.b    $33c28
  033C24  move.w   #$fa00, d4
loc_033C28:
  033C28  moveq    #$0, d7
  033C2A  move.b   $153(a4), d7
  033C2E  andi.w   #$f, d7
  033C32  add.w    d7, d7
  033C34  add.w    d7, d7
  033C36  movea.l  (a2, d7.w), a1
  033C3A  swap     d0
  033C3C  move.w   d4, d0
  033C3E  move.l   d0, d1
  033C40  movea.l  a1, a2
  033C42  moveq    #$2, d7
loc_033C44:
  033C44  moveq    #$c, d3
loc_033C46:
  033C46  move.b   (a1)+, d0
  033C48  move.l   d0, $3c0000.l
  033C4E  addi.l   #$200000, d0
  033C54  dbra     d3, $33c46
  033C58  addi.l   #$10000, d1
  033C5E  move.l   d1, d0
  033C60  lea.l    $d(a2), a2
  033C64  movea.l  a2, a1
  033C66  dbra     d7, $33c44
  033C6A  rts      

; ----------------------------------------------------------------------
power_time_rotulo:   ; $033C6C
  033C6C  lea.l    $b5056.l, a2
  033C72  move.w   #$703a, d0
  033C76  move.w   #$5b00, d4
  033C7A  tst.b    d5
  033C7C  beq.b    $33c8c
  033C7E  lea.l    $b505a.l, a2
  033C84  move.w   #$735a, d0
  033C88  move.w   #$5c00, d4
loc_033C8C:
  033C8C  moveq    #$0, d7
  033C8E  movea.l  (a2, d7.w), a1
  033C92  swap     d0
  033C94  move.w   d4, d0
  033C96  move.l   d0, d1
  033C98  movea.l  a1, a2
  033C9A  moveq    #$c, d3
loc_033C9C:
  033C9C  move.b   (a1)+, d0
  033C9E  move.l   d0, $3c0000.l
  033CA4  addi.l   #$200000, d0
  033CAA  dbra     d3, $33c9c
  033CAE  rts      

; ----------------------------------------------------------------------
power_extra_1_abre_maximum:   ; $033CB0
  033CB0  cmpi.b   #$2, $11d(a4)
  033CB6  bcs.w    $33d5c
  033CBA  moveq    #$0, d1
  033CBC  moveq    #$0, d2
  033CBE  moveq    #$0, d3
  033CC0  move.b   $154(a4), d1
  033CC4  move.b   d1, d3
  033CC6  lea.l    $b5036.l, a2
  033CCC  move.w   #$703a, d0
  033CD0  lea.l    $b500a.l, a1
  033CD6  move.b   (a1, d1.w), d2
  033CDA  move.w   #$7900, d4
  033CDE  tst.b    d5
  033CE0  beq.b    $33cfa
  033CE2  lea.l    $b503e.l, a2
  033CE8  add.w    d1, d1
  033CEA  lea.l    $b501c.l, a1
  033CF0  move.w   (a1, d1.w), d0
  033CF4  moveq    #$0, d2
  033CF6  move.w   #$9a00, d4
loc_033CFA:
  033CFA  moveq    #$0, d7
  033CFC  move.b   $153(a4), d7
  033D00  andi.w   #$f, d7
  033D04  add.w    d7, d7
  033D06  add.w    d7, d7
  033D08  movea.l  (a2, d7.w), a1
  033D0C  lea.l    (a1, d2.w), a1
  033D10  swap     d0
  033D12  move.w   d4, d0
  033D14  move.l   d0, d1
  033D16  movea.l  a1, a2
  033D18  moveq    #$2, d7
loc_033D1A:
  033D1A  move.b   (a1)+, d0
  033D1C  move.l   d0, $3c0000.l
  033D22  addi.l   #$200000, d0
  033D28  dbra     d3, $33d1a
  033D2C  moveq    #$0, d3
  033D2E  move.b   $154(a4), d3
  033D32  addi.l   #$10000, d1
  033D38  move.l   d1, d0
  033D3A  lea.l    $d(a2), a2
  033D3E  movea.l  a2, a1
  033D40  dbra     d7, $33d1a
  033D44  addq.b   #$1, $154(a4)
  033D48  cmpi.b   #$d, $154(a4)
  033D4E  bcs.b    $33d5c
  033D50  move.b   #$2, $14d(a4)
  033D56  move.b   #$2, $154(a4)
loc_033D5C:
  033D5C  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_2_pisca:   ; $033D60
  033D60  bsr.w    $33bf0                     ; power_maximum_pisca
  033D64  subq.b   #$1, $154(a4)
  033D68  bpl.w    $33f3c                     ; pontuacao_atualiza
  033D6C  move.b   #$3, $14d(a4)
  033D72  ori.b    #$40, $153(a4)
  033D78  move.b   #$1, $154(a4)
  033D7E  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_3_pisca_fim:   ; $033D82
  033D82  bsr.w    $33bf0                     ; power_maximum_pisca
  033D86  moveq    #$0, d0
  033D88  move.b   $154(a4), d0
  033D8C  andi.b   #$f0, $154(a4)
  033D92  andi.b   #$f, d0
  033D96  subq.b   #$1, d0
  033D98  bpl.w    $33f3c                     ; pontuacao_atualiza
  033D9C  andi.b   #$bf, $153(a4)
  033DA2  move.b   #$4, $14d(a4)
  033DA8  clr.b    $154(a4)
  033DAC  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_4_tempo:   ; $033DB0
  033DB0  cmpi.b   #$0, $ea(a4)
  033DB6  bhi.w    $33dca
  033DBA  move.b   #$5, $14d(a4)
  033DC0  move.b   #$c, $154(a4)
  033DC6  bra.w    $33e5e                     ; power_extra_5_fecha_maximum
loc_033DCA:
  033DCA  bsr.w    $33bf0                     ; power_maximum_pisca
  033DCE  moveq    #$0, d7
  033DD0  move.b   $153(a4), d7
  033DD4  andi.w   #$f, d7
  033DD8  move.l   d7, d4
  033DDA  lea.l    $b5018.l, a2
  033DE0  move.w   d7, d0
  033DE2  add.w    d0, d0
  033DE4  move.w   (a2, d0.w), d1
  033DE8  tst.b    d7
  033DEA  beq.b    $33dee
  033DEC  addq.w   #$1, d4
loc_033DEE:
  033DEE  move.w   d4, d6
  033DF0  lea.l    $b56e2.l, a1
  033DF6  tst.b    d5
  033DF8  beq.b    $33e0c
  033DFA  lea.l    $b56ea.l, a1
  033E00  move.w   #$737b, d1
  033E04  tst.b    d7
  033E06  beq.b    $33e0c
  033E08  move.w   #$737a, d1
loc_033E0C:
  033E0C  move.w   d7, d2
  033E0E  add.w    d2, d2
  033E10  add.w    d2, d2
  033E12  movea.l  (a1, d2.w), a1
  033E16  moveq    #$0, d0
  033E18  move.b   $ea(a4), d0
  033E1C  move.l   d0, d3
  033E1E  addi.w   #$9, d4
  033E22  mulu.w   d4, d0
  033E24  adda.w   d0, a1
  033E26  move.w   d1, d0
  033E28  swap     d0
  033E2A  move.b   (a1)+, d0
  033E2C  lsl.w    #$8, d0
  033E2E  addq.w   #$7, d6
loc_033E30:
  033E30  move.b   (a1)+, d0
  033E32  move.l   d0, $3c0000.l
  033E38  tst.w    d7
  033E3A  beq.b    $33e50
  033E3C  addi.l   #$10010, d0
  033E42  move.l   d0, $3c0000.l
  033E48  addi.l   #$1f0000, d0
  033E4E  bra.b    $33e56
loc_033E50:
  033E50  addi.l   #$200000, d0
loc_033E56:
  033E56  dbra     d6, $33e30
  033E5A  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_5_fecha_maximum:   ; $033E5E
  033E5E  bsr.w    $33a14                     ; power_limpa_linha_de_cima
  033E62  tst.b    $154(a4)
  033E66  bmi.w    $33f00
  033E6A  moveq    #$0, d1
  033E6C  moveq    #$0, d2
  033E6E  moveq    #$0, d3
  033E70  move.b   $154(a4), d1
  033E74  move.b   d1, d3
  033E76  lea.l    $b5046.l, a2
  033E7C  move.w   #$703a, d0
  033E80  lea.l    $b500a.l, a1
  033E86  move.b   (a1, d1.w), d2
  033E8A  move.w   #$7900, d4
  033E8E  tst.b    d5
  033E90  beq.b    $33eaa
  033E92  lea.l    $b504e.l, a2
  033E98  add.w    d1, d1
  033E9A  lea.l    $b501c.l, a1
  033EA0  move.w   (a1, d1.w), d0
  033EA4  moveq    #$0, d2
  033EA6  move.w   #$9a00, d4
loc_033EAA:
  033EAA  moveq    #$0, d7
  033EAC  move.b   $153(a4), d7
  033EB0  andi.w   #$f, d7
  033EB4  add.w    d7, d7
  033EB6  add.w    d7, d7
  033EB8  movea.l  (a2, d7.w), a1
  033EBC  lea.l    (a1, d2.w), a1
  033EC0  swap     d0
  033EC2  move.w   d4, d0
  033EC4  move.l   d0, d1
  033EC6  movea.l  a1, a2
  033EC8  moveq    #$2, d7
loc_033ECA:
  033ECA  move.b   (a1)+, d0
  033ECC  move.l   d0, $3c0000.l
  033ED2  addi.l   #$200000, d0
  033ED8  dbra     d3, $33eca
  033EDC  moveq    #$0, d3
  033EDE  move.b   $154(a4), d3
  033EE2  addi.l   #$10000, d1
  033EE8  move.l   d1, d0
  033EEA  lea.l    $d(a2), a2
  033EEE  movea.l  a2, a1
  033EF0  dbra     d7, $33eca
  033EF4  subq.b   #$1, $154(a4)
  033EF8  tst.b    $154(a4)
  033EFC  bpl.w    $33f1a
loc_033F00:
  033F00  btst.b   #$4, $e0(a4)               ; o.est0
  033F06  bne.w    $33f3c                     ; pontuacao_atualiza
  033F0A  moveq    #$0, d6
  033F0C  clr.b    $14d(a4)
  033F10  move.b   #$4, $11d(a4)
  033F16  bra.w    $3397c                     ; power_extra_0_carga
loc_033F1A:
  033F1A  bra.w    $33f3c                     ; pontuacao_atualiza

; ----------------------------------------------------------------------
power_extra_6_parada:   ; $033F1E
  033F1E  move.w   $e8(a4), d0                ; o.barra
  033F22  cmp.w    $14e(a4), d0
  033F26  beq.w    $33f3c                     ; pontuacao_atualiza
  033F2A  clr.b    $14d(a4)
  033F2E  bra.w    $3397c                     ; power_extra_0_carga

; ----------------------------------------------------------------------
power_estoque:   ; $034526
  034526  lea.l    $6cd1(a5), a1
  03452A  move.b   $170(a4), d0               ; o.cpu
  03452E  andi.w   #$7f, d0
  034532  tst.b    (a1, d0.w)
  034536  bne.w    $3480c                     ; power_painel
  03453A  cmpi.b   #$6, $2849(a5)
  034540  beq.w    $3454e
  034544  cmpi.b   #$2, $1ec(a4)              ; o.est_1ec
  03454A  beq.w    $3480c                     ; power_painel
loc_03454E:
  03454E  tst.b    $1d5(a4)                   ; o.modo_extra
  034552  bne.w    $3480c                     ; power_painel
  034556  moveq    #$0, d0
  034558  move.b   $1e3(a4), d0               ; o.estoque
  03455C  tst.b    $15d(a4)
  034560  bmi.b    $34574
  034562  bsr.w    $347ae                     ; power_estoque_vazio
  034566  ori.b    #$80, $15d(a4)
  03456C  tst.b    d0
  03456E  bne.b    $34574
  034570  move.b   d0, $15e(a4)
loc_034574:
  034574  btst.b   #$5, $15d(a4)
  03457A  bne.b    $345a6
  03457C  move.b   $15e(a4), d1
  034580  cmp.b    d0, d1
  034582  beq.w    $3480c                     ; power_painel
  034586  cmp.b    d0, d1
  034588  bcs.b    $34596
  03458A  subq.b   #$1, $15e(a4)
  03458E  ori.b    #$40, $15d(a4)
  034594  bra.b    $3459c
loc_034596:
  034596  andi.b   #$bf, $15d(a4)
loc_03459C:
  03459C  clr.b    $15c(a4)
  0345A0  ori.b    #$20, $15d(a4)
loc_0345A6:
  0345A6  btst.b   #$5, $15d(a4)
  0345AC  beq.w    $345d4
  0345B0  moveq    #$0, d1
  0345B2  move.b   $15c(a4), d1
  0345B6  lea.l    $345d8(pc), a0
  0345BA  nop      
  0345BC  btst.b   #$6, $15d(a4)
  0345C2  beq.b    $345ca
  0345C4  lea.l    $34600(pc), a0
  0345C8  nop      
loc_0345CA:
  0345CA  add.w    d1, d1
  0345CC  add.w    d1, d1
  0345CE  movea.l  (a0, d1.w), a0
  0345D2  jsr      (a0)
loc_0345D4:
  0345D4  bra.w    $3480c                     ; power_painel

; ----------------------------------------------------------------------
power_estoque_passo_0:   ; $034624
  034624  addq.b   #$1, $15c(a4)
  034628  andi.b   #$f0, $15d(a4)
  03462E  moveq    #$2, d0
  034630  or.b     d0, $15d(a4)
  034634  rts      

; ----------------------------------------------------------------------
power_estoque_passo_1:   ; $034636
  034636  bsr.w    $34722                     ; power_estoque_atraso
  03463A  tst.w    d1
  03463C  bpl.b    $34640
  03463E  rts      
loc_034640:
  034640  move.w   #$58a9, d3
  034644  bsr.w    $346ea                     ; power_estoque_bolinha
  034648  andi.b   #$f0, $15d(a4)
  03464E  moveq    #$2, d0
  034650  or.b     d0, $15d(a4)
  034654  addq.b   #$1, $15c(a4)
  034658  rts      

; ----------------------------------------------------------------------
power_estoque_passo_2:   ; $03465A
  03465A  bsr.w    $34722                     ; power_estoque_atraso
  03465E  tst.w    d1
  034660  bpl.b    $34664
  034662  rts      
loc_034664:
  034664  move.w   #$58aa, d3
  034668  bsr.w    $346ea                     ; power_estoque_bolinha
  03466C  andi.b   #$f0, $15d(a4)
  034672  moveq    #$2, d0
  034674  or.b     d0, $15d(a4)
  034678  addq.b   #$1, $15c(a4)
  03467C  rts      

; ----------------------------------------------------------------------
power_estoque_passo_3:   ; $03467E
  03467E  bsr.w    $34722                     ; power_estoque_atraso
  034682  tst.w    d1
  034684  bpl.b    $34688
  034686  rts      
loc_034688:
  034688  move.w   #$58ac, d3
  03468C  bsr.w    $346ea                     ; power_estoque_bolinha
  034690  andi.b   #$f0, $15d(a4)
  034696  moveq    #$2, d0
  034698  or.b     d0, $15d(a4)
  03469C  addq.b   #$1, $15c(a4)
  0346A0  rts      

; ----------------------------------------------------------------------
power_estoque_passo_4:   ; $0346A2
  0346A2  bsr.w    $34722                     ; power_estoque_atraso
  0346A6  tst.w    d1
  0346A8  bpl.b    $346ac
  0346AA  rts      
loc_0346AC:
  0346AC  andi.b   #$f0, $15d(a4)
  0346B2  moveq    #$2, d0
  0346B4  or.b     d0, $15d(a4)
  0346B8  addq.b   #$1, $15c(a4)
  0346BC  move.w   #$5888, d3
  0346C0  bsr.w    $346ea                     ; power_estoque_bolinha
  0346C4  rts      

; ----------------------------------------------------------------------
power_estoque_passo_5:   ; $0346C6
  0346C6  bsr.w    $34722                     ; power_estoque_atraso
  0346CA  tst.w    d1
  0346CC  bpl.b    $346d0
  0346CE  rts      
loc_0346D0:
  0346D0  move.w   #$f888, d3
  0346D4  bsr.w    $346ea                     ; power_estoque_bolinha
  0346D8  andi.b   #$f0, $15d(a4)
  0346DE  moveq    #$2, d0
  0346E0  or.b     d0, $15d(a4)
  0346E4  addq.b   #$1, $15c(a4)
  0346E8  rts      

; ----------------------------------------------------------------------
power_estoque_bolinha:   ; $0346EA
  0346EA  lea.l    $34792(pc), a1
  0346EE  nop      
  0346F0  btst.b   #$0, $170(a4)              ; o.cpu
  0346F6  beq.b    $346fe
  0346F8  lea.l    $3479c(pc), a1
  0346FC  nop      
loc_0346FE:
  0346FE  moveq    #$0, d1
  034700  move.b   $15e(a4), d1
  034704  add.w    d1, d1
  034706  move.w   (a1, d1.w), d2
  03470A  swap     d2
  03470C  move.w   d3, d2
  03470E  move.l   d2, $3c0000.l
  034714  addi.l   #$10010, d2
  03471A  move.l   d2, $3c0000.l
  034720  rts      

; ----------------------------------------------------------------------
power_estoque_atraso:   ; $034722
  034722  moveq    #$0, d1
  034724  move.b   $15d(a4), d0
  034728  andi.b   #$f, d0
  03472C  subq.b   #$1, d0
  03472E  bmi.b    $3473c
  034730  andi.b   #$f0, $15d(a4)
  034736  or.b     d0, $15d(a4)
  03473A  moveq    #$ff, d1
loc_03473C:
  03473C  rts      

; ----------------------------------------------------------------------
power_estoque_sobe_fim:   ; $03473E
  03473E  andi.b   #$df, $15d(a4)
  034744  addq.b   #$1, $15e(a4)
  034748  rts      

; ----------------------------------------------------------------------
power_estoque_desce_fim:   ; $03474A
  03474A  bsr.b    $34722                     ; power_estoque_atraso
  03474C  tst.w    d1
  03474E  bpl.b    $34752
  034750  rts      
loc_034752:
  034752  lea.l    $34792(pc), a1
  034756  nop      
  034758  btst.b   #$0, $170(a4)              ; o.cpu
  03475E  beq.b    $34766
  034760  lea.l    $3479c(pc), a1
  034764  nop      
loc_034766:
  034766  moveq    #$0, d1
  034768  move.b   $15e(a4), d1
  03476C  add.w    d1, d1
  03476E  move.w   (a1, d1.w), d2
  034772  swap     d2
  034774  move.w   #$58a8, d2
  034778  move.l   d2, $3c0000.l
  03477E  addi.l   #$10010, d2
  034784  move.l   d2, $3c0000.l
  03478A  andi.b   #$df, $15d(a4)
  034790  rts      

; ----------------------------------------------------------------------
power_estoque_vazio:   ; $0347AE
  0347AE  moveq    #$0, d2
  0347B0  tst.b    $6cc6(a5)
  0347B4  beq.b    $347bc
  0347B6  move.b   $1e7(a4), d2
  0347BA  addq.b   #$1, d2
loc_0347BC:
  0347BC  add.w    d2, d2
  0347BE  lea.l    $b75ba.l, a0
  0347C4  move.l   #$717b, d1
  0347CA  btst.b   #$0, $170(a4)              ; o.cpu
  0347D0  beq.b    $347e0
  0347D2  lea.l    $347a6(pc), a0
  0347D6  move.w   (a0, d2.w), d1
  0347DA  lea.l    $b75ca.l, a0
loc_0347E0:
  0347E0  add.w    d2, d2
  0347E2  movea.l  (a0, d2.w), a0
  0347E6  swap     d1
loc_0347E8:
  0347E8  move.w   (a0)+, d1
  0347EA  cmpi.w   #$ffff, d1
  0347EE  bne.b    $347f2
  0347F0  rts      
loc_0347F2:
  0347F2  move.l   d1, $3c0000.l
  0347F8  addi.l   #$10010, d1
  0347FE  move.l   d1, $3c0000.l
  034804  addi.l   #$1f0000, d1
  03480A  bra.b    $347e8

; ----------------------------------------------------------------------
power_painel:   ; $03480C
  03480C  tst.b    $1d5(a4)                   ; o.modo_extra
  034810  bne.b    $34814
  034812  rts      
loc_034814:
  034814  cmpi.b   #$2, $1ec(a4)              ; o.est_1ec
  03481A  bne.b    $3481e
  03481C  rts      
loc_03481E:
  03481E  lea.l    $6cd1(a5), a0
  034822  btst.b   #$0, $170(a4)              ; o.cpu
  034828  beq.b    $3482e
  03482A  lea.l    $6cd2(a5), a0
loc_03482E:
  03482E  tst.b    (a0)
  034830  beq.b    $34834
  034832  rts      
loc_034834:
  034834  moveq    #$0, d0
  034836  move.b   $11f(a4), d0
  03483A  add.w    d0, d0
  03483C  add.w    d0, d0
  03483E  lea.l    $3484a(pc), a0
  034842  nop      
  034844  movea.l  (a0, d0.w), a0
  034848  jmp      (a0)

; ----------------------------------------------------------------------
power_painel_fora:   ; $03488A
  03488A  move.b   #$ff, $11e(a4)
  034890  bsr.w    $34a86                     ; power_painel_adv_ex
  034894  tst.b    $11d(a4)
  034898  bne.b    $3489c
  03489A  rts      
loc_03489C:
  03489C  addq.b   #$1, $11f(a4)
  0348A0  move.b   #$2, $11c(a4)
  0348A6  rts      

; ----------------------------------------------------------------------
power_painel_vira_1:   ; $0348CE
  0348CE  subq.b   #$1, $11c(a4)
  0348D2  bpl.b    $348de
  0348D4  addq.b   #$1, $11f(a4)
  0348D8  move.b   #$2, $11c(a4)
loc_0348DE:
  0348DE  moveq    #$0, d5
  0348E0  move.b   $170(a4), d5               ; o.cpu
  0348E4  andi.b   #$3, d5
  0348E8  moveq    #$0, d0
  0348EA  move.b   $1e7(a4), d0
  0348EE  addq.b   #$1, d0
  0348F0  tst.b    $6cc6(a5)
  0348F4  bne.b    $348f8
  0348F6  moveq    #$0, d0
loc_0348F8:
  0348F8  add.w    d0, d0
  0348FA  add.w    d0, d0
  0348FC  lea.l    $34b74(pc), a0
  034900  nop      
  034902  tst.b    d5
  034904  beq.b    $3490c
  034906  lea.l    $34ba4(pc), a0
  03490A  nop      
loc_03490C:
  03490C  bra.w    $34ab4
        ; ...
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_vira_2:   ; $034910
  034910  subq.b   #$1, $11c(a4)
  034914  bpl.b    $34920
  034916  addq.b   #$1, $11f(a4)
  03491A  move.b   #$2, $11c(a4)
loc_034920:
  034920  moveq    #$0, d5
  034922  move.b   $170(a4), d5               ; o.cpu
  034926  andi.b   #$3, d5
  03492A  moveq    #$0, d0
  03492C  move.b   $1e7(a4), d0
  034930  addq.b   #$1, d0
  034932  tst.b    $6cc6(a5)
  034936  bne.b    $3493a
  034938  moveq    #$0, d0
loc_03493A:
  03493A  add.w    d0, d0
  03493C  add.w    d0, d0
  03493E  lea.l    $34b7c(pc), a0
  034942  nop      
  034944  tst.b    d5
  034946  beq.b    $3494e
  034948  lea.l    $34bac(pc), a0
  03494C  nop      
loc_03494E:
  03494E  move.b   $1d5(a4), d1               ; o.modo_extra
  034952  andi.w   #$1, d1
  034956  add.w    d1, d1
  034958  add.w    d1, d1
  03495A  movea.l  (a0, d1.w), a0
  03495E  movea.l  (a0, d0.w), a0
  034962  move.l   #$7038, d1
  034968  move.w   #$f400, d0
  03496C  tst.b    d5
  03496E  beq.b    $3497a
  034970  move.l   #$73f8, d1
  034976  move.w   #$f500, d0
loc_03497A:
  03497A  bra.w    $34ae0
        ; ...
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_vira_3:   ; $03497E
  03497E  subq.b   #$1, $11c(a4)
  034982  bpl.b    $3498e
  034984  addq.b   #$1, $11f(a4)
  034988  move.b   #$2, $11c(a4)
loc_03498E:
  03498E  moveq    #$0, d5
  034990  move.b   $170(a4), d5               ; o.cpu
  034994  andi.b   #$3, d5
  034998  moveq    #$0, d0
  03499A  move.b   $1e7(a4), d0
  03499E  addq.b   #$1, d0
  0349A0  tst.b    $6cc6(a5)
  0349A4  bne.b    $349a8
  0349A6  moveq    #$0, d0
loc_0349A8:
  0349A8  add.w    d0, d0
  0349AA  add.w    d0, d0
  0349AC  lea.l    $34b84(pc), a0
  0349B0  nop      
  0349B2  tst.b    d5
  0349B4  beq.b    $349bc
  0349B6  lea.l    $34bb4(pc), a0
  0349BA  nop      
loc_0349BC:
  0349BC  bra.w    $34ab4
        ; ...
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_vira_4:   ; $0349C0
  0349C0  subq.b   #$1, $11c(a4)
  0349C4  bpl.b    $349d0
  0349C6  addq.b   #$1, $11f(a4)
  0349CA  move.b   #$2, $11c(a4)
loc_0349D0:
  0349D0  moveq    #$0, d5
  0349D2  move.b   $170(a4), d5               ; o.cpu
  0349D6  andi.b   #$3, d5
  0349DA  moveq    #$0, d0
  0349DC  move.b   $1e7(a4), d0
  0349E0  addq.b   #$1, d0
  0349E2  tst.b    $6cc6(a5)
  0349E6  bne.b    $349ea
  0349E8  moveq    #$0, d0
loc_0349EA:
  0349EA  add.w    d0, d0
  0349EC  add.w    d0, d0
  0349EE  lea.l    $34b8c(pc), a0
  0349F2  nop      
  0349F4  tst.b    d5
  0349F6  beq.b    $349fe
  0349F8  lea.l    $34bbc(pc), a0
  0349FC  nop      
loc_0349FE:
  0349FE  bra.w    $34ab4
        ; ...
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_vira_5:   ; $034A02
  034A02  subq.b   #$1, $11c(a4)
  034A06  bpl.b    $34a12
  034A08  addq.b   #$1, $11f(a4)
  034A0C  move.b   #$2, $11c(a4)
loc_034A12:
  034A12  moveq    #$0, d5
  034A14  move.b   $170(a4), d5               ; o.cpu
  034A18  andi.b   #$3, d5
  034A1C  moveq    #$0, d0
  034A1E  move.b   $1e7(a4), d0
  034A22  addq.b   #$1, d0
  034A24  tst.b    $6cc6(a5)
  034A28  bne.b    $34a2c
  034A2A  moveq    #$0, d0
loc_034A2C:
  034A2C  add.w    d0, d0
  034A2E  add.w    d0, d0
  034A30  lea.l    $34b94(pc), a0
  034A34  nop      
  034A36  tst.b    d5
  034A38  beq.b    $34a40
  034A3A  lea.l    $34bc4(pc), a0
  034A3E  nop      
loc_034A40:
  034A40  bra.w    $34ab4
        ; ...
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_vira_6:   ; $034A44
  034A44  subq.b   #$1, $11c(a4)
  034A48  bpl.b    $34a54
  034A4A  addq.b   #$1, $11f(a4)
  034A4E  move.b   #$2, $11c(a4)
loc_034A54:
  034A54  moveq    #$0, d5
  034A56  move.b   $170(a4), d5               ; o.cpu
  034A5A  andi.b   #$3, d5
  034A5E  moveq    #$0, d0
  034A60  move.b   $1e7(a4), d0
  034A64  addq.b   #$1, d0
  034A66  tst.b    $6cc6(a5)
  034A6A  bne.b    $34a6e
  034A6C  moveq    #$0, d0
loc_034A6E:
  034A6E  add.w    d0, d0
  034A70  add.w    d0, d0
  034A72  lea.l    $34b9c(pc), a0
  034A76  nop      
  034A78  tst.b    d5
  034A7A  beq.b    $34a82
  034A7C  lea.l    $34bcc(pc), a0
  034A80  nop      
loc_034A82:
  034A82  bra.w    $34ab4
        ; ...
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      

; ----------------------------------------------------------------------
power_painel_adv_ex:   ; $034A86
  034A86  moveq    #$0, d5
  034A88  move.b   $170(a4), d5               ; o.cpu
  034A8C  andi.b   #$3, d5
  034A90  moveq    #$0, d0
  034A92  move.b   $1e7(a4), d0
  034A96  addq.b   #$1, d0
  034A98  tst.b    $6cc6(a5)
  034A9C  bne.b    $34aa0
  034A9E  moveq    #$0, d0
loc_034AA0:
  034AA0  add.w    d0, d0
  034AA2  add.w    d0, d0
  034AA4  lea.l    $34b64(pc), a0
  034AA8  nop      
  034AAA  tst.b    d5
  034AAC  beq.b    $34ab4
  034AAE  lea.l    $34b6c(pc), a0
  034AB2  nop      
loc_034AB4:
  034AB4  move.b   $1d5(a4), d1               ; o.modo_extra
  034AB8  andi.w   #$1, d1
  034ABC  add.w    d1, d1
  034ABE  add.w    d1, d1
  034AC0  movea.l  (a0, d1.w), a0
  034AC4  movea.l  (a0, d0.w), a0
  034AC8  move.l   #$7038, d1
  034ACE  move.w   #$d400, d0
  034AD2  tst.b    d5
  034AD4  beq.b    $34ae0
  034AD6  move.l   #$73f8, d1
  034ADC  move.w   #$d500, d0
loc_034AE0:
  034AE0  swap     d1
  034AE2  move.w   d0, d1
  034AE4  moveq    #$2, d4
  034AE6  moveq    #$7, d3
loc_034AE8:
  034AE8  move.w   d3, d6
  034AEA  lea.l    $1(a0), a0
loc_034AEE:
  034AEE  move.b   (a0)+, d1
  034AF0  move.l   d1, $3c0000.l
  034AF6  addi.l   #$200000, d1
  034AFC  dbra     d6, $34aee
  034B00  subi.l   #$df0000, d1
  034B06  subi.l   #$200000, d1
  034B0C  dbra     d4, $34ae8
  034B10  rts      
