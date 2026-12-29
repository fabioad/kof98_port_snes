; KOF'98 (68000), rotinas de motor. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
random:   ; $0033A8
  0033A8  add.w    $3c0006.l, d0
  0033AE  lsr.w    #$3, d0
  0033B0  add.w    -$7f70(a5), d0
  0033B4  add.w    -$7f72(a5), d0
  0033B8  addq.w   #$1, -$7f70(a5)
  0033BC  lea.l    $c04200.l, a0
  0033C2  andi.l   #$ff, d0
  0033C8  move.b   (a0, d0.w), d0
  0033CC  rts      

; ----------------------------------------------------------------------
limpa_objetos:   ; $0033D0
  0033D0  lea.l    $100100.l, a0
  0033D6  move.l   #$33ce, (a0)
  0033DC  move.l   #$100300, d0
  0033E2  move.w   d0, $4(a0)
  0033E6  move.w   #$ffff, $6(a0)
  0033EC  move.l   #$33ce, $200(a0)
  0033F4  move.w   #$ffff, $204(a0)
  0033FA  move.l   #$100100, d0
  003400  move.w   d0, $206(a0)
  003404  move.w   #$ffff, $208(a0)
  00340A  lea.l    $2700(a5), a0
  00340E  move.l   #$107f00, d0
  003414  move.w   #$3d, d1
loc_003418:
  003418  move.w   d0, (a0)+
  00341A  subi.w   #$200, d0
  00341E  dbra     d1, $3418
  003422  move.w   #$7a, $2780(a5)
  003428  andi.b   #$80, $278c(a5)
  00342E  clr.b    $278d(a5)
  003432  rts      

; ----------------------------------------------------------------------
spawn_object:   ; $003434
  003434  move.w   $2780(a5), d7
  003438  bmi.w    $3496
  00343C  subq.w   #$2, $2780(a5)
  003440  lea.l    $2700(a5), a1
  003444  movea.w  (a1, d7.w), a1
  003448  adda.l   #$100000, a1
  00344E  move.l   a0, (a1)
  003450  move.w   d0, $8(a1)
  003454  lea.l    -$7f00(a5), a0
  003458  move.l   a0, d7
loc_00345A:
  00345A  move.w   $4(a0), d7
  00345E  movea.l  d7, a0
  003460  cmp.w    $8(a0), d0
  003464  bcc.b    $345a
  003466  move.w   a0, $4(a1)
  00346A  move.w   $6(a0), $6(a1)
  003470  move.w   $6(a0), d7
  003474  move.w   a1, $6(a0)
  003478  movea.l  d7, a0
  00347A  move.w   a1, $4(a0)
  00347E  lea.l    $10(a1), a0
  003482  move.w   #$1e, d0
  003486  moveq    #$0, d7
loc_003488:
  003488  move.l   d7, (a0)+
  00348A  move.l   d7, (a0)+
  00348C  move.l   d7, (a0)+
  00348E  move.l   d7, (a0)+
  003490  dbra     d0, $3488
  003494  rts      
loc_003496:
  003496  lea.l    $a9642.l, a0
  00349C  jsr      $72d8.w                    ; texto_8x8
loc_0034A0:
  0034A0  bra.w    $34a0

; ----------------------------------------------------------------------
polar_to_xy:   ; $003662
  003662  move.l   d0, d4
  003664  move.w   d1, d5
  003666  bsr.w    $3678                      ; motor_003678
  00366A  exg.l    d0, d4
  00366C  move.b   d5, d1
  00366E  bsr.w    $367c                      ; motor_00367c
  003672  exg.l    d0, d5
  003674  neg.l    d5
  003676  rts      

; ----------------------------------------------------------------------
motor_003678:   ; $003678
  003678  addi.b   #$40, d1

; ----------------------------------------------------------------------
motor_00367c:   ; $00367C
  00367C  andi.l   #$ff, d1
  003682  tst.b    d1
  003684  bpl.b    $3688
  003686  neg.l    d0
loc_003688:
  003688  add.w    d1, d1
  00368A  lea.l    $c04000.l, a0
  003690  move.w   (a0, d1.w), d1
  003694  cmpi.w   #$1, d1
  003698  beq.b    $369e
  00369A  bra.w    $36a0                      ; add_signed
loc_00369E:
  00369E  rts      

; ----------------------------------------------------------------------
add_signed:   ; $0036A0
  0036A0  tst.l    d0
  0036A2  move.w   sr, d3
  0036A4  beq.b    $36c8
  0036A6  bpl.b    $36aa
  0036A8  neg.l    d0
loc_0036AA:
  0036AA  move.w   d0, d2
  0036AC  swap     d0
  0036AE  mulu.w   d1, d2
  0036B0  addi.l   #$8000, d2
  0036B6  clr.w    d2
  0036B8  swap     d2
  0036BA  mulu.w   d1, d0
  0036BC  add.l    d2, d0
  0036BE  move.w   d3, ccr
  0036C0  bpl.b    $36c4
  0036C2  neg.l    d0
loc_0036C4:
  0036C4  rts      
        ; ...
loc_0036C8:
  0036C8  moveq    #$0, d0
  0036CA  rts      

; ----------------------------------------------------------------------
motor_003822:   ; $003822
  003822  move.l   #$140, d4
  003828  swap     d4
  00382A  add.l    d4, d0
  00382C  add.l    d4, d1
  00382E  add.l    d4, d2
  003830  add.l    d4, d3
  003832  exg.l    d1, d3
  003834  moveq    #$0, d4
  003836  sub.l    d1, d3
  003838  bcc.b    $383e
  00383A  neg.l    d3
  00383C  moveq    #$1, d4
loc_00383E:
  00383E  sub.l    d0, d2
  003840  bcc.b    $3848
  003842  neg.l    d2
  003844  ori.w    #$2, d4
loc_003848:
  003848  moveq    #$0, d0
  00384A  clr.w    d2
  00384C  clr.w    d3
  00384E  swap     d2
  003850  swap     d3
loc_003852:
  003852  move.w   d2, d1
  003854  or.w     d3, d1
  003856  andi.w   #$ffc0, d1
  00385A  beq.b    $3864
  00385C  lsr.w    #$1, d2
  00385E  lsr.w    #$1, d3
  003860  addq.w   #$1, d0
  003862  bra.b    $3852
loc_003864:
  003864  lsl.w    #$6, d3
  003866  or.w     d2, d3
  003868  lea.l    $c03000.l, a0
  00386E  moveq    #$0, d1
  003870  move.b   (a0, d3.w), d1
  003874  lea.l    $c02000.l, a0
  00387A  tst.w    d0
  00387C  beq.b    $3880
  00387E  lsl.l    d0, d1
loc_003880:
  003880  swap     d1
  003882  moveq    #$0, d0
  003884  move.b   (a0, d3.w), d0
  003888  cmpi.w   #$2, d4
  00388C  beq.b    $389c
  00388E  cmpi.w   #$3, d4
  003892  beq.b    $38a4
  003894  cmpi.w   #$1, d4
  003898  beq.b    $38aa
  00389A  rts      
loc_00389C:
  00389C  neg.b    d0
  00389E  addi.b   #$80, d0
  0038A2  rts      
loc_0038A4:
  0038A4  addi.b   #$80, d0
  0038A8  rts      
loc_0038AA:
  0038AA  neg.b    d0
  0038AC  rts      

; ----------------------------------------------------------------------
limpa_sprites:   ; $003998
  003998  move.w   #$8200, d2
  00399C  move.w   #$17b, d0
  0039A0  move.w   #$0, d1
  0039A4  bsr.w    $39d4                      ; motor_0039d4
  0039A8  move.w   #$40, d2
  0039AC  move.w   #$5eff, d0
  0039B0  move.w   #$0, d1
  0039B4  bsr.w    $39d4                      ; motor_0039d4
  0039B8  move.w   #$8000, d2
  0039BC  move.w   #$17b, d0
  0039C0  move.w   #$fff, d1
  0039C4  bsr.w    $39d4                      ; motor_0039d4
  0039C8  move.l   #$8400c800, $3c0000.l
  0039D2  rts      

; ----------------------------------------------------------------------
motor_0039d4:   ; $0039D4
  0039D4  lea.l    $3c0000.l, a0
  0039DA  swap     d2
  0039DC  move.w   d1, d2
  0039DE  move.l   #$10000, d1
loc_0039E4:
  0039E4  move.l   d2, (a0)
  0039E6  add.l    d1, d2
  0039E8  dbra     d0, $39e4
  0039EC  rts      

; ----------------------------------------------------------------------
paletas_carrega_lista:   ; $004D50
  004D50  movea.l  $5926(a5), a2
loc_004D54:
  004D54  moveq    #$0, d0
  004D56  move.w   (a0)+, d0
  004D58  bmi.b    $4d46
  004D5A  move.w   (a0)+, (a2)
  004D5C  andi.w   #$ff, (a2)+
  004D60  lea.l    $2d77f0.l, a1
  004D66  lsl.l    #$5, d0
  004D68  adda.l   d0, a1
  004D6A  addq.l   #$2, a1
  004D6C  move.w   (a1)+, (a2)+
  004D6E  move.l   (a1)+, (a2)+
  004D70  move.l   (a1)+, (a2)+
  004D72  move.l   (a1)+, (a2)+
  004D74  move.l   (a1)+, (a2)+
  004D76  move.l   (a1)+, (a2)+
  004D78  move.l   (a1)+, (a2)+
  004D7A  move.l   (a1)+, (a2)+
  004D7C  bra.b    $4d54
        ; ...
loc_004D46:
  004D46  move.w   #$ffff, (a2)
  004D4A  move.l   a2, $5926(a5)
  004D4E  rts      

; ----------------------------------------------------------------------
motor_004d7e:   ; $004D7E
  004D7E  movea.l  $5926(a5), a2
loc_004D82:
  004D82  moveq    #$0, d0
  004D84  move.w   (a0)+, d0
  004D86  bmi.w    $4d46
  004D8A  move.w   (a1)+, (a2)
  004D8C  andi.w   #$ff, (a2)+
  004D90  lea.l    $2d77f0.l, a3
  004D96  lsl.l    #$5, d0
  004D98  adda.l   d0, a3
  004D9A  addq.l   #$2, a3
  004D9C  move.w   (a3)+, (a2)+
  004D9E  move.l   (a3)+, (a2)+
  004DA0  move.l   (a3)+, (a2)+
  004DA2  move.l   (a3)+, (a2)+
  004DA4  move.l   (a3)+, (a2)+
  004DA6  move.l   (a3)+, (a2)+
  004DA8  move.l   (a3)+, (a2)+
  004DAA  move.l   (a3)+, (a2)+
  004DAC  bra.b    $4d82
        ; ...
loc_004D46:
  004D46  move.w   #$ffff, (a2)
  004D4A  move.l   a2, $5926(a5)
  004D4E  rts      

; ----------------------------------------------------------------------
paletas_carrega_seguidas:   ; $004DE0
  004DE0  movea.l  $5926(a5), a2
  004DE4  moveq    #$0, d0
  004DE6  move.w   d1, d0
  004DE8  lea.l    $2d77f0.l, a3
  004DEE  lsl.l    #$5, d0
  004DF0  adda.l   d0, a3
loc_004DF2:
  004DF2  andi.w   #$ff, d2
  004DF6  move.w   d2, (a2)+
  004DF8  addq.w   #$1, d2
  004DFA  addq.l   #$2, a3
  004DFC  move.w   (a3)+, (a2)+
  004DFE  move.l   (a3)+, (a2)+
  004E00  move.l   (a3)+, (a2)+
  004E02  move.l   (a3)+, (a2)+
  004E04  move.l   (a3)+, (a2)+
  004E06  move.l   (a3)+, (a2)+
  004E08  move.l   (a3)+, (a2)+
  004E0A  move.l   (a3)+, (a2)+
  004E0C  dbra     d3, $4df2
  004E10  bra.w    $4d46
        ; ...
loc_004D46:
  004D46  move.w   #$ffff, (a2)
  004D4A  move.l   a2, $5926(a5)
  004D4E  rts      

; ----------------------------------------------------------------------
paletas_soma_brilho_lista:   ; $004F2C
  004F2C  move.w   $592e(a5), d0
  004F30  asr.w    #$1, d0
  004F32  movea.l  $5926(a5), a1
loc_004F36:
  004F36  tst.w    (a0)
  004F38  bmi.b    $4f22
  004F3A  move.w   (a0)+, (a1)+
  004F3C  moveq    #$e, d6
loc_004F3E:
  004F3E  move.b   (a0), d4
  004F40  move.w   (a0)+, d3
  004F42  bsr.w    $5068                      ; cor_para_rgb
  004F46  sub.w    d0, d2
  004F48  bpl.b    $4f4e
  004F4A  moveq    #$0, d2
  004F4C  bra.b    $4f56
loc_004F4E:
  004F4E  cmpi.w   #$1f, d2
  004F52  bls.b    $4f56
  004F54  moveq    #$1f, d2
loc_004F56:
  004F56  sub.w    d0, d3
  004F58  bpl.b    $4f5e
  004F5A  moveq    #$0, d3
  004F5C  bra.b    $4f66
loc_004F5E:
  004F5E  cmpi.w   #$1f, d3
  004F62  bls.b    $4f66
  004F64  moveq    #$1f, d3
loc_004F66:
  004F66  sub.w    d0, d4
  004F68  bpl.b    $4f6e
  004F6A  moveq    #$0, d4
  004F6C  bra.b    $4f76
loc_004F6E:
  004F6E  cmpi.w   #$1f, d4
  004F72  bls.b    $4f76
  004F74  moveq    #$1f, d4
loc_004F76:
  004F76  bsr.w    $50f6                      ; motor_0050f6
  004F7A  move.w   d1, (a1)+
  004F7C  dbra     d6, $4f3e
  004F80  bra.b    $4f36
        ; ...
loc_004F22:
  004F22  move.w   #$ffff, (a1)
  004F26  move.l   a1, $5926(a5)
  004F2A  rts      

; ----------------------------------------------------------------------
paletas_soma_brilho_faixas:   ; $004F8C
  004F8C  move.w   $592e(a5), d0
  004F90  asr.w    #$1, d0
  004F92  movea.l  $5926(a5), a1
  004F96  lea.l    $2d77f0.l, a3
loc_004F9C:
  004F9C  move.w   (a0)+, d1
  004F9E  bmi.b    $4f82
  004FA0  ext.l    d1
  004FA2  lsl.l    #$5, d1
  004FA4  lea.l    (a3, d1.l), a2
  004FA8  move.w   (a2)+, (a1)
  004FAA  andi.w   #$ff, (a1)+
  004FAE  moveq    #$e, d6
loc_004FB0:
  004FB0  move.b   (a2), d4
  004FB2  move.w   (a2)+, d3
  004FB4  bsr.w    $5068                      ; cor_para_rgb
  004FB8  sub.w    d0, d2
  004FBA  bpl.b    $4fc0
  004FBC  moveq    #$0, d2
  004FBE  bra.b    $4fc8
loc_004FC0:
  004FC0  cmpi.w   #$1f, d2
  004FC4  bls.b    $4fc8
  004FC6  moveq    #$1f, d2
loc_004FC8:
  004FC8  sub.w    d0, d3
  004FCA  bpl.b    $4fd0
  004FCC  moveq    #$0, d3
  004FCE  bra.b    $4fd8
loc_004FD0:
  004FD0  cmpi.w   #$1f, d3
  004FD4  bls.b    $4fd8
  004FD6  moveq    #$1f, d3
loc_004FD8:
  004FD8  sub.w    d0, d4
  004FDA  bpl.b    $4fe0
  004FDC  moveq    #$0, d4
  004FDE  bra.b    $4fe8
loc_004FE0:
  004FE0  cmpi.w   #$1f, d4
  004FE4  bls.b    $4fe8
  004FE6  moveq    #$1f, d4
loc_004FE8:
  004FE8  bsr.w    $50f6                      ; motor_0050f6
  004FEC  move.w   d1, (a1)+
  004FEE  dbra     d6, $4fb0
  004FF2  bra.b    $4f9c
        ; ...
loc_004F82:
  004F82  move.w   #$ffff, (a1)
  004F86  move.l   a1, $5926(a5)
  004F8A  rts      

; ----------------------------------------------------------------------
paletas_soma_brilho:   ; $004FF4
  004FF4  move.w   $592e(a5), d0
  004FF8  asr.w    #$1, d0
  004FFA  movea.l  $5926(a5), a1
loc_004FFE:
  004FFE  moveq    #$0, d1
  005000  move.w   (a0)+, d1
  005002  bmi.w    $505e
  005006  lea.l    $2d77f0.l, a2
  00500C  lsl.l    #$5, d1
  00500E  adda.l   d1, a2
  005010  tst.w    (a2)+
  005012  move.w   (a0)+, (a1)
  005014  andi.w   #$ff, (a1)+
  005018  moveq    #$e, d6
loc_00501A:
  00501A  move.b   (a2), d4
  00501C  move.w   (a2)+, d3
  00501E  bsr.w    $5068                      ; cor_para_rgb
  005022  sub.w    d0, d2
  005024  bpl.b    $502a
  005026  moveq    #$0, d2
  005028  bra.b    $5032
loc_00502A:
  00502A  cmpi.w   #$1f, d2
  00502E  bls.b    $5032
  005030  moveq    #$1f, d2
loc_005032:
  005032  sub.w    d0, d3
  005034  bpl.b    $503a
  005036  moveq    #$0, d3
  005038  bra.b    $5042
loc_00503A:
  00503A  cmpi.w   #$1f, d3
  00503E  bls.b    $5042
  005040  moveq    #$1f, d3
loc_005042:
  005042  sub.w    d0, d4
  005044  bpl.b    $504a
  005046  moveq    #$0, d4
  005048  bra.b    $5052
loc_00504A:
  00504A  cmpi.w   #$1f, d4
  00504E  bls.b    $5052
  005050  moveq    #$1f, d4
loc_005052:
  005052  bsr.w    $50f6                      ; motor_0050f6
  005056  move.w   d1, (a1)+
  005058  dbra     d6, $501a
  00505C  bra.b    $4ffe
loc_00505E:
  00505E  move.w   #$ffff, (a1)
  005062  move.l   a1, $5926(a5)
  005066  rts      

; ----------------------------------------------------------------------
cor_para_rgb:   ; $005068
  005068  move.b   d4, d7
  00506A  move.b   d3, d2
  00506C  andi.w   #$f, d2
  005070  roxl.b   #$4, d7
  005072  roxl.b   #$1, d2
  005074  lsr.b    #$3, d3
  005076  andi.w   #$1e, d3
  00507A  move.w   d7, d5
  00507C  andi.w   #$1, d5
  005080  or.w     d5, d3
  005082  roxr.b   #$2, d7
  005084  roxl.b   #$1, d4
  005086  andi.w   #$1f, d4
  00508A  rts      

; ----------------------------------------------------------------------
motor_0050f6:   ; $0050F6
  0050F6  add.w    d2, d2
  0050F8  move.w   $50b6(pc, d2.w), d1
  0050FC  add.w    d3, d3
  0050FE  or.w     $510a(pc, d3.w), d1
  005102  add.w    d4, d4
  005104  or.w     $514a(pc, d4.w), d1
  005108  rts      

; ----------------------------------------------------------------------
brilho_desce:   ; $005A74
  005A74  move.w   $d6(a4), $592e(a5)         ; o.acao_c
  005A7A  movea.l  $c2(a4), a0                ; o.acao_e
  005A7E  bsr.w    $4ff4                      ; paletas_soma_brilho
  005A82  bra.b    $5aa2
        ; ...
loc_005AA2:
  005AA2  subq.b   #$1, $d9(a4)
  005AA6  bcc.w    $5ada
  005AAA  move.b   $d8(a4), $d9(a4)           ; o.acao_d
  005AB0  move.w   $d2(a4), d0                ; o.acao_a
  005AB4  sub.w    d0, $d6(a4)                ; o.acao_c
  005AB8  move.w   $d6(a4), d0                ; o.acao_c
  005ABC  cmp.w    $d4(a4), d0                ; o.acao_b
  005AC0  bge.b    $5ada
  005AC2  ori.b    #$4, $278a(a5)
  005AC8  move.b   #$ff, $d8(a4)              ; o.acao_d
  005ACE  move.l   #$5ad6, (a4)               ; -> brilho_desce_fim
  005AD4  rts      
        ; ...
loc_005ADA:
  005ADA  rts      

; ----------------------------------------------------------------------
brilho_desce_fim:   ; $005AD6
  005AD6  jmp      $34a8.w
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
anim_step:   ; $005BA6
  005BA6  btst.b   #$6, $2787(a5)
  005BAC  beq.b    $5bb0
  005BAE  rts      
loc_005BB0:
  005BB0  move.w   $70(a4), d0                ; o.char_id
  005BB4  move.w   $72(a4), d1                ; o.acao
  005BB8  cmp.w    $76(a4), d0
  005BBC  bne.b    $5bc8
  005BBE  cmp.w    $78(a4), d1                ; o.acao_ant
  005BC2  beq.b    $5be8
  005BC4  move.w   d1, $78(a4)                ; o.acao_ant
loc_005BC8:
  005BC8  move.w   d0, $76(a4)
  005BCC  clr.w    $74(a4)                    ; o.anim_off
  005BD0  clr.b    $7a(a4)                    ; o.dur_resta
  005BD4  clr.b    $7c(a4)                    ; o.quadro_flags
  005BD8  clr.b    $7d(a4)                    ; o.quadro_evento
  005BDC  clr.w    $80(a4)                    ; o.elemento
  005BE0  bsr.w    $5c0e                      ; motor_005c0e
  005BE4  moveq    #$0, d0
  005BE6  rts      
loc_005BE8:
  005BE8  tst.b    $7c(a4)                    ; o.quadro_flags
  005BEC  bmi.b    $5c06
  005BEE  tst.b    $7a(a4)                    ; o.dur_resta
  005BF2  beq.b    $5c0a
  005BF4  tst.b    $7b(a4)                    ; o.retardo
  005BF8  beq.b    $5c02
  005BFA  subq.b   #$1, $7b(a4)               ; o.retardo
  005BFE  moveq    #$0, d0
  005C00  rts      
loc_005C02:
  005C02  subq.b   #$1, $7a(a4)               ; o.dur_resta
loc_005C06:
  005C06  moveq    #$0, d0
  005C08  rts      
loc_005C0A:
  005C0A  addq.w   #$6, $74(a4)               ; o.anim_off

; ----------------------------------------------------------------------
motor_005c0e:   ; $005C0E
  005C0E  jsr      $5da2(pc)                  ; motor_005da2
  005C12  clr.w    d0
  005C14  move.b   (a0), d0
  005C16  bpl.b    $5c40
  005C18  neg.b    d0
  005C1A  subq.w   #$1, d0
  005C1C  add.w    d0, d0
  005C1E  add.w    d0, d0
  005C20  movea.l  $5c28(pc, d0.w), a2
  005C24  jsr      (a2)
  005C26  bra.b    $5be8
        ; ...
loc_005C40:
  005C40  move.b   d0, $7a(a4)                ; o.dur_resta
  005C44  move.b   $1(a0), $7e(a4)            ; o.quadro_efeito
  005C4A  move.b   $4(a0), $7c(a4)            ; o.quadro_flags
  005C50  move.b   $5(a0), $7d(a4)            ; o.quadro_evento
  005C56  addq.w   #$1, $80(a4)               ; o.elemento
  005C5A  move.w   $2(a0), d1
  005C5E  move.w   $70(a4), d2                ; o.char_id
  005C62  move.w   #$1, d0
loc_005C66:
  005C66  move.w   d0, $2ffffe.l
  005C6C  cmp.w    $200000.l, d0
  005C72  bne.b    $5c66
  005C74  lea.l    $200002.l, a0
  005C7A  add.w    d2, d2
  005C7C  add.w    d2, d2
  005C7E  movea.l  (a0, d2.w), a0
  005C82  mulu.w   #$6, d1
  005C86  adda.w   d1, a0
  005C88  move.l   a0, $28(a4)
  005C8C  move.w   #$2, d0
loc_005C90:
  005C90  move.w   d0, $2ffffe.l
  005C96  cmp.w    $200000.l, d0
  005C9C  bne.b    $5c90
  005C9E  moveq    #$ff, d0
  005CA0  rts      
        ; ...
loc_005BE8:
  005BE8  tst.b    $7c(a4)                    ; o.quadro_flags
  005BEC  bmi.b    $5c06
  005BEE  tst.b    $7a(a4)                    ; o.dur_resta
  005BF2  beq.b    $5c0a
  005BF4  tst.b    $7b(a4)                    ; o.retardo
  005BF8  beq.b    $5c02
  005BFA  subq.b   #$1, $7b(a4)               ; o.retardo
  005BFE  moveq    #$0, d0
  005C00  rts      
loc_005C02:
  005C02  subq.b   #$1, $7a(a4)               ; o.dur_resta
loc_005C06:
  005C06  moveq    #$0, d0
  005C08  rts      
loc_005C0A:
  005C0A  addq.w   #$6, $74(a4)               ; o.anim_off

; ----------------------------------------------------------------------
motor_005da2:   ; $005DA2
  005DA2  move.w   $70(a4), d1                ; o.char_id
  005DA6  move.w   $72(a4), d2                ; o.acao
  005DAA  lea.l    $b9536.l, a0
  005DB0  add.w    d1, d1
  005DB2  add.w    d1, d1
  005DB4  movea.l  (a0, d1.w), a0
  005DB8  add.w    d2, d2
  005DBA  move.w   (a0, d2.w), d2
  005DBE  move.w   #$1, d0
loc_005DC2:
  005DC2  move.w   d0, $2ffffe.l
  005DC8  cmp.w    $200000.l, d0
  005DCE  bne.b    $5dc2
  005DD0  lea.l    $240000.l, a0
  005DD6  move.l   (a0, d1.w), $3c(a4)
  005DDC  move.w   #$2, d0
loc_005DE0:
  005DE0  move.w   d0, $2ffffe.l
  005DE6  cmp.w    $200000.l, d0
  005DEC  bne.b    $5de0
  005DEE  lea.l    $200002.l, a0
  005DF4  movea.l  (a0, d1.w), a0
  005DF8  add.w    d2, d2
  005DFA  add.w    d2, d2
  005DFC  movea.l  (a0, d2.w), a0
  005E00  adda.w   $74(a4), a0                ; o.anim_off
  005E04  rts      

; ----------------------------------------------------------------------
motor_006ec6:   ; $006EC6
  006EC6  clr.b    $64fd(a5)
  006ECA  swap     d0
  006ECC  bsr.w    $6ee0                      ; motor_006ee0
  006ED0  swap     d0
  006ED2  tst.b    $64fd(a5)
  006ED6  bne.b    $6f18
  006ED8  move.b   #$2, $64fd(a5)
  006EDE  bra.b    $6f18
        ; ...
loc_006F18:
  006F18  move.w   d0, d1
  006F1A  move.w   d0, d2
  006F1C  move.w   d0, d3
  006F1E  andi.w   #$f, d0
  006F22  andi.w   #$f0, d1
  006F26  lsr.w    #$4, d1
  006F28  andi.w   #$f00, d2
  006F2C  lsr.w    #$8, d2
  006F2E  andi.w   #$f000, d3
  006F32  rol.w    #$4, d3
  006F34  lea.l    $7896(pc), a1
  006F38  move.w   a0, d4
  006F3A  swap     d4
  006F3C  cmpi.b   #$1, $64fd(a5)
  006F42  beq.b    $6f52
  006F44  move.w   #$320, d4
  006F48  tst.w    d3
  006F4A  beq.b    $6f5e
  006F4C  move.b   #$1, $64fd(a5)
loc_006F52:
  006F52  move.w   #$0, d4
  006F56  move.b   (a1, d3.w), d4
  006F5A  or.w     $64fa(a5), d4
loc_006F5E:
  006F5E  move.l   d4, $3c0000.l
  006F64  adda.w   #$20, a0
  006F68  addi.l   #$200000, d4
  006F6E  cmpi.b   #$1, $64fd(a5)
  006F74  beq.b    $6f84
  006F76  move.w   #$320, d4
  006F7A  tst.w    d2
  006F7C  beq.b    $6f90
  006F7E  move.b   #$1, $64fd(a5)
loc_006F84:
  006F84  move.w   #$0, d4
  006F88  move.b   (a1, d2.w), d4
  006F8C  or.w     $64fa(a5), d4
loc_006F90:
  006F90  move.l   d4, $3c0000.l
  006F96  adda.w   #$20, a0
  006F9A  addi.l   #$200000, d4
  006FA0  tst.b    $64fd(a5)
  006FA4  bne.b    $6fb4
  006FA6  move.w   #$320, d4
  006FAA  tst.w    d1
  006FAC  beq.b    $6fc0
  006FAE  move.b   #$1, $64fd(a5)
loc_006FB4:
  006FB4  move.w   #$0, d4
  006FB8  move.b   (a1, d1.w), d4
  006FBC  or.w     $64fa(a5), d4
loc_006FC0:
  006FC0  move.l   d4, $3c0000.l
  006FC6  adda.w   #$20, a0
  006FCA  addi.l   #$200000, d4
  006FD0  tst.b    $64fd(a5)
  006FD4  bne.b    $6fe4
  006FD6  move.w   #$320, d4
  006FDA  tst.w    d0
  006FDC  beq.b    $6ff0
  006FDE  move.b   #$1, $64fd(a5)
loc_006FE4:
  006FE4  move.w   #$0, d4
  006FE8  move.b   (a1, d0.w), d4
  006FEC  or.w     $64fa(a5), d4
loc_006FF0:
  006FF0  move.l   d4, $3c0000.l
  006FF6  adda.w   #$20, a0
  006FFA  addi.l   #$200000, d4
  007000  rts      

; ----------------------------------------------------------------------
motor_006ee0:   ; $006EE0
  006EE0  move.w   d0, d1
  006EE2  move.w   d0, d2
  006EE4  andi.w   #$f, d0
  006EE8  andi.w   #$f0, d1
  006EEC  lsr.w    #$4, d1
  006EEE  andi.w   #$f00, d2
  006EF2  lsr.w    #$8, d2
  006EF4  lea.l    $7896(pc), a1
  006EF8  move.w   a0, d4
  006EFA  swap     d4
  006EFC  bra.w    $6f76
        ; ...
loc_006F76:
  006F76  move.w   #$320, d4
  006F7A  tst.w    d2
  006F7C  beq.b    $6f90
  006F7E  move.b   #$1, $64fd(a5)
  006F84  move.w   #$0, d4
  006F88  move.b   (a1, d2.w), d4
  006F8C  or.w     $64fa(a5), d4
loc_006F90:
  006F90  move.l   d4, $3c0000.l
  006F96  adda.w   #$20, a0
  006F9A  addi.l   #$200000, d4
  006FA0  tst.b    $64fd(a5)
  006FA4  bne.b    $6fb4
  006FA6  move.w   #$320, d4
  006FAA  tst.w    d1
  006FAC  beq.b    $6fc0
  006FAE  move.b   #$1, $64fd(a5)
loc_006FB4:
  006FB4  move.w   #$0, d4
  006FB8  move.b   (a1, d1.w), d4
  006FBC  or.w     $64fa(a5), d4
loc_006FC0:
  006FC0  move.l   d4, $3c0000.l
  006FC6  adda.w   #$20, a0
  006FCA  addi.l   #$200000, d4
  006FD0  tst.b    $64fd(a5)
  006FD4  bne.b    $6fe4
  006FD6  move.w   #$320, d4
  006FDA  tst.w    d0
  006FDC  beq.b    $6ff0
  006FDE  move.b   #$1, $64fd(a5)
loc_006FE4:
  006FE4  move.w   #$0, d4
  006FE8  move.b   (a1, d0.w), d4
  006FEC  or.w     $64fa(a5), d4
loc_006FF0:
  006FF0  move.l   d4, $3c0000.l
  006FF6  adda.w   #$20, a0
  006FFA  addi.l   #$200000, d4
  007000  rts      

; ----------------------------------------------------------------------
limpa_fix:   ; $007026
  007026  lea.l    $3c0002.l, a0
  00702C  move.w   #$7002, d0
  007030  move.w   d0, d3
  007032  moveq    #$27, d1
loc_007034:
  007034  moveq    #$1b, d2
loc_007036:
  007036  move.w   d3, -$2(a0)
  00703A  move.w   #$f20, (a0)
  00703E  addq.w   #$1, d3
  007040  dbra     d2, $7036
  007044  addi.w   #$20, d0
  007048  move.w   d0, d3
  00704A  dbra     d1, $7034
  00704E  move.w   #$7002, d0
  007052  moveq    #$1b, d1
loc_007054:
  007054  move.w   d0, -$2(a0)
  007058  move.w   #$3de, (a0)
  00705C  addq.w   #$1, d0
  00705E  dbra     d1, $7054
  007062  move.w   #$74e2, d0
  007066  moveq    #$1b, d1
loc_007068:
  007068  move.w   d0, -$2(a0)
  00706C  move.w   #$3de, (a0)
  007070  addq.w   #$1, d0
  007072  dbra     d1, $7068
  007076  move.w   #$7000, d0
  00707A  move.w   d0, d3
  00707C  moveq    #$1, d1
loc_00707E:
  00707E  moveq    #$27, d2
loc_007080:
  007080  move.w   d3, -$2(a0)
  007084  move.w   #$3de, (a0)
  007088  addi.w   #$20, d3
  00708C  dbra     d2, $7080
  007090  addq.w   #$1, d0
  007092  move.w   d0, d3
  007094  dbra     d1, $707e
  007098  move.w   #$701e, d0
  00709C  move.w   d0, d3
  00709E  moveq    #$1, d1
loc_0070A0:
  0070A0  moveq    #$27, d2
loc_0070A2:
  0070A2  move.w   d3, -$2(a0)
  0070A6  move.w   #$3de, (a0)
  0070AA  addi.w   #$20, d3
  0070AE  dbra     d2, $70a2
  0070B2  addq.w   #$1, d0
  0070B4  move.w   d0, d3
  0070B6  dbra     d1, $70a0
  0070BA  st.b     $64fc(a5)
  0070BE  rts      

; ----------------------------------------------------------------------
fix_escreve_texto:   ; $0070C0
  0070C0  move.b   (a0)+, d0
  0070C2  cmpi.b   #$ff, d0
  0070C6  beq.w    $70d4
  0070CA  move.l   d0, $3c0000.l
  0070D0  add.l    d1, d0
  0070D2  bra.b    $70c0                      ; fix_escreve_texto
loc_0070D4:
  0070D4  rts      

; ----------------------------------------------------------------------
fix_escreve_bloco:   ; $0070D6
  0070D6  move.w   d0, d4
  0070D8  move.w   d1, d5
  0070DA  bsr.w    $71e8                      ; fix_posicao_para_vram
  0070DE  move.w   d2, d0
loc_0070E0:
  0070E0  move.b   (a0)+, d0
  0070E2  cmpi.b   #$ff, d0
  0070E6  beq.w    $710e
  0070EA  cmpi.b   #$d, d0
  0070EE  bne.w    $7100
  0070F2  add.w    d3, d5
  0070F4  move.w   d4, d0
  0070F6  move.w   d5, d1
  0070F8  bsr.w    $71e8                      ; fix_posicao_para_vram
  0070FC  move.w   d2, d0
  0070FE  bra.b    $70e0
loc_007100:
  007100  move.l   d0, $3c0000.l
  007106  addi.l   #$200000, d0
  00710C  bra.b    $70e0
loc_00710E:
  00710E  rts      

; ----------------------------------------------------------------------
motor_00716a:   ; $00716A
  00716A  move.b   d1, d3
  00716C  andi.w   #$f0, d1
  007170  lsr.b    #$4, d1
  007172  move.b   $718e(pc, d1.w), d0
  007176  move.l   d0, $3c0000.l
  00717C  andi.w   #$f, d3
  007180  move.b   $718e(pc, d3.w), d0
  007184  add.l    d2, d0
  007186  move.l   d0, $3c0000.l
  00718C  rts      

; ----------------------------------------------------------------------
fix_posicao_para_vram:   ; $0071E8
  0071E8  lsl.w    #$5, d0
  0071EA  add.w    d1, d0
  0071EC  addi.w   #$7002, d0
  0071F0  swap     d0
  0071F2  rts      

; ----------------------------------------------------------------------
fix_apaga_bloco:   ; $0071F4
  0071F4  bsr.b    $71e8                      ; fix_posicao_para_vram
  0071F6  move.w   #$f20, d0
  0071FA  move.l   d0, d4
  0071FC  move.l   #$200000, d1
  007202  moveq    #$0, d6
loc_007204:
  007204  move.w   d2, d5
loc_007206:
  007206  move.l   d0, $3c0000.l
  00720C  add.l    d1, d0
  00720E  dbra     d5, $7206
  007212  move.l   d4, d0
  007214  addi.l   #$10000, d6
  00721A  add.l    d6, d0
  00721C  dbra     d3, $7204
  007220  rts      

; ----------------------------------------------------------------------
fix_apaga_bloco_2:   ; $00722A
  00722A  swap     d0
  00722C  move.w   #$f20, d0
  007230  move.l   d0, d4
  007232  move.l   #$200000, d1
  007238  moveq    #$0, d6
loc_00723A:
  00723A  move.w   d2, d5
loc_00723C:
  00723C  move.l   d0, d7
  00723E  swap     d7
  007240  cmpi.w   #$7022, d7
  007244  bcs.w    $7256
  007248  cmpi.w   #$74dd, d7
  00724C  bhi.w    $7256
  007250  move.l   d0, $3c0000.l
loc_007256:
  007256  add.l    d1, d0
  007258  dbra     d5, $723c
  00725C  move.l   d4, d0
  00725E  addi.l   #$10000, d6
  007264  add.l    d6, d0
  007266  dbra     d3, $723a
  00726A  rts      

; ----------------------------------------------------------------------
texto_8x8:   ; $0072D8
  0072D8  move.b   (a0), d0
  0072DA  move.b   d0, -(a7)
  0072DC  move.w   (a7)+, d0
  0072DE  move.b   $1(a0), d0
  0072E2  move.w   d0, d2

; ----------------------------------------------------------------------
fix_texto_com_posicao:   ; $0072E4
  0072E4  addq.l   #$2, a0
  0072E6  tst.b    $64fc(a5)
  0072EA  bmi.b    $7306
  0072EC  move.b   $64fc(a5), d1
  0072F0  andi.w   #$f, d1
  0072F4  ror.w    #$4, d1
  0072F6  move.b   (a0)+, d0
  0072F8  andi.w   #$f, d0
  0072FC  move.b   d0, -(a7)
  0072FE  move.w   (a7)+, d0
  007300  clr.b    d0
  007302  or.w     d1, d0
  007304  bra.b    $730e
loc_007306:
  007306  move.b   (a0)+, d0
  007308  move.b   d0, -(a7)
  00730A  move.w   (a7)+, d0
  00730C  clr.b    d0
loc_00730E:
  00730E  move.w   d2, $64f8(a5)
  007312  move.w   d0, $64fa(a5)
loc_007316:
  007316  moveq    #$0, d1
  007318  move.b   (a0)+, d1
  00731A  cmpi.b   #$d, d1
  00731E  bne.b    $7334
  007320  cmpi.b   #$a, (a0)
  007324  bne.b    $7334
  007326  tst.b    (a0)+
  007328  move.w   $64f8(a5), d2
  00732C  addq.w   #$1, d2
  00732E  move.w   $64fa(a5), d0
  007332  bra.b    $730e
loc_007334:
  007334  cmpi.b   #$fe, d1
  007338  beq.b    $72d8                      ; texto_8x8
  00733A  cmpi.b   #$ff, d1
  00733E  beq.b    $7354
  007340  or.w     d0, d1
  007342  swap     d2
  007344  move.w   d1, d2
  007346  move.l   d2, $3c0000.l
  00734C  swap     d2
  00734E  addi.w   #$20, d2
  007352  bra.b    $7316
loc_007354:
  007354  addq.w   #$1, $64f8(a5)
  007358  rts      

; ----------------------------------------------------------------------
fix_desenha_mapa:   ; $0073B2
  0073B2  moveq    #$0, d2
  0073B4  moveq    #$0, d3
  0073B6  move.b   (a0)+, d2
  0073B8  move.b   (a0)+, d3
loc_0073BA:
  0073BA  move.w   d0, d1
  0073BC  move.w   d2, d4
loc_0073BE:
  0073BE  swap     d1
  0073C0  move.w   (a0)+, d1
  0073C2  move.b   $64fc(a5), d5
  0073C6  bmi.w    $73d4
  0073CA  moveq    #$c, d6
  0073CC  lsl.w    d6, d5
  0073CE  andi.w   #$fff, d1
  0073D2  or.w     d5, d1
loc_0073D4:
  0073D4  move.l   d1, $3c0000.l
  0073DA  swap     d1
  0073DC  addi.w   #$20, d1
  0073E0  dbra     d4, $73be
  0073E4  addq.w   #$1, d0
  0073E6  dbra     d3, $73ba
  0073EA  rts      

; ----------------------------------------------------------------------
fix_desenha_mapa_2:   ; $0073EC
  0073EC  moveq    #$0, d2
  0073EE  moveq    #$0, d3
  0073F0  move.b   (a0)+, d2
  0073F2  move.b   (a0)+, d3
loc_0073F4:
  0073F4  move.w   d0, d1
  0073F6  move.w   d2, d4
loc_0073F8:
  0073F8  cmpi.w   #$7022, d1
  0073FC  bcs.w    $7426
  007400  cmpi.w   #$74dd, d1
  007404  bhi.w    $7426
  007408  swap     d1
  00740A  move.w   (a0), d1
  00740C  move.b   $64fc(a5), d5
  007410  bmi.w    $741e
  007414  moveq    #$c, d6
  007416  lsl.w    d6, d5
  007418  andi.w   #$fff, d1
  00741C  or.w     d5, d1
loc_00741E:
  00741E  move.l   d1, $3c0000.l
  007424  swap     d1
loc_007426:
  007426  addq.l   #$2, a0
  007428  addi.w   #$20, d1
  00742C  dbra     d4, $73f8
  007430  addq.w   #$1, d0
  007432  dbra     d3, $73f4
  007436  rts      

; ----------------------------------------------------------------------
fix_digito_2x4:   ; $007540
  007540  move.l   d0, $3c0000.l
  007546  addi.l   #$10000, d0
  00754C  addi.w   #$10, d0
  007550  move.l   d0, $3c0000.l
  007556  addi.l   #$10000, d0
  00755C  addi.w   #$10, d0
  007560  move.l   d0, $3c0000.l
  007566  addi.l   #$10000, d0
  00756C  addi.w   #$10, d0
  007570  move.l   d0, $3c0000.l
  007576  addi.l   #$1d0000, d0
  00757C  subi.w   #$2f, d0
  007580  move.l   d0, $3c0000.l
  007586  addi.l   #$10000, d0
  00758C  addi.w   #$10, d0
  007590  move.l   d0, $3c0000.l
  007596  addi.l   #$10000, d0
  00759C  addi.w   #$10, d0
  0075A0  move.l   d0, $3c0000.l
  0075A6  addi.l   #$10000, d0
  0075AC  addi.w   #$10, d0
  0075B0  move.l   d0, $3c0000.l
  0075B6  rts      

; ----------------------------------------------------------------------
fix_texto_grande:   ; $0075C4
  0075C4  addq.l   #$2, a0
  0075C6  tst.b    $64fc(a5)
  0075CA  bmi.b    $75e6
  0075CC  move.b   $64fc(a5), d1
  0075D0  andi.w   #$f, d1
  0075D4  ror.w    #$4, d1
  0075D6  move.b   (a0)+, d0
  0075D8  andi.w   #$f, d0
  0075DC  move.b   d0, -(a7)
  0075DE  move.w   (a7)+, d0
  0075E0  clr.b    d0
  0075E2  or.w     d1, d0
  0075E4  bra.b    $75ee
loc_0075E6:
  0075E6  move.b   (a0)+, d0
  0075E8  move.b   d0, -(a7)
  0075EA  move.w   (a7)+, d0
  0075EC  clr.b    d0
loc_0075EE:
  0075EE  move.w   d2, $64f8(a5)
  0075F2  move.w   d0, $64fa(a5)
loc_0075F6:
  0075F6  moveq    #$0, d1
  0075F8  move.b   (a0)+, d1
  0075FA  cmpi.b   #$d, d1
  0075FE  bne.b    $7614
  007600  cmpi.b   #$a, (a0)
  007604  bne.b    $7614
  007606  tst.b    (a0)+
  007608  move.w   $64f8(a5), d2
  00760C  addq.w   #$2, d2
  00760E  move.w   $64fa(a5), d0
  007612  bra.b    $75ee
loc_007614:
  007614  cmpi.b   #$fe, d1
  007618  beq.b    $75b8
  00761A  cmpi.b   #$ff, d1
  00761E  beq.b    $7644
  007620  or.w     d0, d1
  007622  swap     d2
  007624  move.w   d1, d2
  007626  move.l   d2, $3c0000.l
  00762C  addi.l   #$10000, d2
  007632  addi.w   #$100, d2
  007636  move.l   d2, $3c0000.l
  00763C  swap     d2
  00763E  addi.w   #$1f, d2
  007642  bra.b    $75f6
loc_007644:
  007644  addq.w   #$2, $64f8(a5)
  007648  rts      
        ; ...
loc_0075B8:
  0075B8  move.b   (a0), d0
  0075BA  move.b   d0, -(a7)
  0075BC  move.w   (a7)+, d0
  0075BE  move.b   $1(a0), d0
  0075C2  move.w   d0, d2

; ----------------------------------------------------------------------
fix_numero:   ; $0076AC
  0076AC  move.w   d1, d0
  0076AE  andi.w   #$f, d0
  0076B2  moveq    #$0, d3
  0076B4  move.b   $64fc(a5), d3
  0076B8  bpl.b    $76bc
  0076BA  moveq    #$0, d3
loc_0076BC:
  0076BC  andi.w   #$f, d3
  0076C0  ror.w    #$4, d3
  0076C2  addi.w   #$300, d3
  0076C6  swap     d2
  0076C8  move.w   d3, d2
  0076CA  lea.l    $7896(pc), a0
  0076CE  move.b   (a0, d0.w), d2
  0076D2  move.l   d2, $3c0000.l
  0076D8  addi.l   #$200000, d2
  0076DE  rts      

; ----------------------------------------------------------------------
play_music:   ; $007A6E
  007A6E  cmp.w    $593a(a5), d0
  007A72  beq.b    $7a7c
  007A74  move.w   d0, $593a(a5)
  007A78  bsr.w    $7a98                      ; play_sound
loc_007A7C:
  007A7C  rts      

; ----------------------------------------------------------------------
play_sound:   ; $007A98
  007A98  lea.l    $a9bce.l, a0
  007A9E  move.w   d0, d1
  007AA0  add.w    d0, d0
  007AA2  move.w   (a0, d0.w), $593c(a5)
  007AA8  lea.l    $5940(a5), a0
  007AAC  moveq    #$0, d0
  007AAE  move.b   $5938(a5), d0
  007AB2  move.w   $593c(a5), (a0, d0.w)
  007AB8  addq.b   #$2, $5938(a5)
  007ABC  rts      

; ----------------------------------------------------------------------
plano_cria:   ; $007AF8
  007AF8  lea.l    $30b4(a5), a1
  007AFC  move.w   d0, -(a7)
  007AFE  lsl.w    #$8, d0
  007B00  adda.w   d0, a1
  007B02  lea.l    (a1), a2
  007B04  move.w   #$f, d0
loc_007B08:
  007B08  clr.l    (a2)+
  007B0A  clr.l    (a2)+
  007B0C  clr.l    (a2)+
  007B0E  clr.l    (a2)+
  007B10  dbra     d0, $7b08
  007B14  move.l   a0, (a1)
  007B16  move.w   (a7)+, d0
  007B18  ori.b    #$80, $90(a1)
  007B1E  rts      

; ----------------------------------------------------------------------
plano_aloca:   ; $007B20
  007B20  move.w   d0, $70(a4)                ; o.char_id
  007B24  move.w   d1, $78(a4)                ; o.acao_ant
  007B28  lsr.w    #$6, d0
  007B2A  move.w   d0, d1
  007B2C  addi.w   #$8000, d0
  007B30  move.w   d0, $76(a4)
  007B34  addi.w   #$200, d0
  007B38  move.w   d0, $74(a4)                ; o.anim_off
  007B3C  addi.w   #$200, d0
  007B40  move.w   d0, $72(a4)                ; o.acao
  007B44  move.w   (a0)+, $7a(a4)             ; o.dur_resta
  007B48  move.w   (a0)+, $7c(a4)             ; o.quadro_flags
  007B4C  moveq    #$0, d0
  007B4E  move.w   (a0)+, d0
  007B50  lsl.w    #$4, d0
  007B52  move.w   d0, $18(a4)                ; o.x
  007B56  subi.w   #$10, d0
  007B5A  move.w   d0, $8a(a4)
  007B5E  addi.w   #$160, d0
  007B62  move.w   d0, $88(a4)
  007B66  moveq    #$0, d0
  007B68  move.w   (a0)+, d0
  007B6A  lsl.w    #$4, d0
  007B6C  move.w   d0, $1c(a4)
  007B70  subi.w   #$10, d0
  007B74  move.w   d0, $8c(a4)
  007B78  clr.l    $20(a4)                    ; o.altura
  007B7C  addi.w   #$120, d0
  007B80  move.w   d0, $8e(a4)
  007B84  move.l   a0, $80(a4)                ; o.elemento
  007B88  move.w   #$20, $60(a4)
  007B8E  move.w   #$ffff, $2e(a4)
  007B94  clr.l    $e0(a4)                    ; o.est0
  007B98  clr.l    $e4(a4)                    ; o.est4
  007B9C  clr.l    $e8(a4)                    ; o.barra
  007BA0  clr.l    $ec(a4)
  007BA4  clr.l    $f0(a4)
  007BA8  clr.l    $f4(a4)                    ; o.est_f4
  007BAC  clr.l    $f8(a4)
  007BB0  clr.l    $fc(a4)
  007BB4  clr.w    $6d48(a5)
  007BB8  rts      

; ----------------------------------------------------------------------
desliga_planos:   ; $007C58
  007C58  andi.b   #$7f, $3144(a5)
  007C5E  andi.b   #$7f, $3244(a5)
  007C64  andi.b   #$7f, $3344(a5)
  007C6A  andi.b   #$7f, $3444(a5)
  007C70  andi.b   #$7f, $3544(a5)
  007C76  andi.b   #$7f, $3644(a5)
  007C7C  andi.b   #$7f, $3744(a5)
  007C82  andi.b   #$7f, $3844(a5)
  007C88  rts      

; ----------------------------------------------------------------------
motor_007e34:   ; $007E34
  007E34  addq.b   #$1, $38b6(a5)
  007E38  lea.l    $650a(a5), a1
  007E3C  move.w   $18(a4), d0                ; o.x
  007E40  neg.w    d0
  007E42  move.w   d0, $42(a1)
  007E46  move.w   d0, d1
  007E48  lsl.w    #$7, d1
  007E4A  move.w   d1, (a1)
  007E4C  moveq    #$0, d7
  007E4E  cmpi.b   #$ff, $2e(a4)
  007E54  beq.b    $7eba
  007E56  btst.b   #$3, $90(a4)               ; o.caixa0
  007E5C  bne.b    $7e80
  007E5E  move.w   $2e(a4), d1
  007E62  andi.w   #$ff00, d1
  007E66  swap     d0
  007E68  clr.w    d0
  007E6A  jsr      $36a0.w                    ; add_signed
  007E6E  swap     d0
  007E70  move.w   #$ff, d1
  007E74  sub.b    $2e(a4), d1
  007E78  lsr.w    #$1, d1
  007E7A  add.w    d1, d0
  007E7C  lsr.w    #$2, d1
  007E7E  add.w    d1, d0
loc_007E80:
  007E80  add.w    $6a(a4), d7                ; o.tremor
  007E84  lsl.w    #$7, d7
  007E86  lsl.w    #$7, d0
  007E88  move.w   d0, d1
  007E8A  movea.l  $38b8(a5), a0
  007E8E  move.w   $72(a4), (a0)+             ; o.acao
  007E92  move.w   $78(a4), d0                ; o.acao_ant
  007E96  move.w   d0, (a0)+
  007E98  lea.l    (a0), a6
  007E9A  move.l   a0, -(a7)
  007E9C  lea.l    $40(a4), a2
  007EA0  lea.l    $8070(pc), a3
  007EA4  move.w   d0, d3
  007EA6  subq.w   #$1, d3
  007EA8  moveq    #$0, d2
  007EAA  moveq    #$0, d4
  007EAC  btst.b   #$3, $90(a4)               ; o.caixa0
  007EB2  beq.b    $7ef8
  007EB4  lea.l    $8090(pc), a3
  007EB8  bra.b    $7ef8
loc_007EBA:
  007EBA  add.w    $6a(a4), d7                ; o.tremor
  007EBE  lsl.w    #$7, d7
  007EC0  lsl.w    #$7, d0
  007EC2  move.w   d0, d1
  007EC4  movea.l  $38b8(a5), a0
  007EC8  move.w   $72(a4), (a0)+             ; o.acao
  007ECC  move.w   $78(a4), d0                ; o.acao_ant
  007ED0  move.w   d0, (a0)+
  007ED2  lea.l    (a0), a6
  007ED4  move.l   a0, -(a7)
  007ED6  move.w   d0, d3
  007ED8  subq.w   #$1, d3
loc_007EDA:
  007EDA  move.w   d1, (a0)+
  007EDC  addi.w   #$800, d1
  007EE0  move.w   d1, $2(a1)
  007EE4  move.w   $42(a1), $44(a1)
  007EEA  addi.w   #$10, $44(a1)
  007EF0  addq.l   #$2, a1
  007EF2  dbra     d3, $7eda
  007EF6  bra.b    $7f52
loc_007EF8:
  007EF8  move.w   d1, (a0)+
  007EFA  move.b   (a2, d2.w), d4
  007EFE  addq.w   #$1, d2
  007F00  andi.w   #$f, d2
  007F04  add.w    d4, d4
  007F06  add.w    (a3, d4.w), d1
  007F0A  move.w   (a1), $2(a1)
  007F0E  addi.w   #$800, $2(a1)
  007F14  move.w   $42(a1), $44(a1)
  007F1A  addi.w   #$10, $44(a1)
  007F20  addq.l   #$2, a1
  007F22  dbra     d3, $7ef8
  007F26  btst.b   #$5, $90(a4)               ; o.caixa0
  007F2C  bne.b    $7f52
  007F2E  move.w   $18(a4), d6                ; o.x
  007F32  andi.w   #$1f0, d6
  007F36  lsr.w    #$4, d6
  007F38  beq.b    $7f52
  007F3A  subq.w   #$1, d6
loc_007F3C:
  007F3C  move.w   d1, (a6)+
  007F3E  move.b   (a2, d2.w), d4
  007F42  addq.w   #$1, d2
  007F44  andi.w   #$f, d2
  007F48  add.w    d4, d4
  007F4A  add.w    (a3, d4.w), d1
  007F4E  dbra     d6, $7f3c
loc_007F52:
  007F52  move.w   d0, d3
  007F54  subq.w   #$1, d3
  007F56  movea.l  (a7)+, a1
loc_007F58:
  007F58  add.w    d7, (a1)+
  007F5A  dbra     d3, $7f58
  007F5E  move.w   $74(a4), (a0)+             ; o.anim_off
  007F62  move.w   d0, (a0)+
  007F64  move.w   d0, d7
  007F66  move.w   $1c(a4), d0
  007F6A  sub.w    $20(a4), d0                ; o.altura
  007F6E  move.b   $2f(a4), d1
  007F72  lsl.w    #$8, d1
  007F74  cmpi.w   #$ff00, d1
  007F78  bcc.b    $7f90
  007F7A  mulu.w   d1, d0
  007F7C  swap     d0
  007F7E  move.w   #$ff, d1
  007F82  sub.b    $2f(a4), d1
  007F86  add.w    d1, d0
  007F88  lsr.w    #$1, d1
  007F8A  add.w    d1, d0
  007F8C  lsr.w    #$3, d1
  007F8E  add.w    d1, d0
loc_007F90:
  007F90  add.w    $6c(a4), d0
  007F94  add.w    $6d48(a5), d0
  007F98  subi.w   #$10, d0
  007F9C  lsl.w    #$7, d0
  007F9E  move.w   d0, d1
  007FA0  move.w   d7, d0
  007FA2  btst.b   #$5, $90(a4)               ; o.caixa0
  007FA8  bne.w    $800a
  007FAC  lea.l    $650a(a5), a1
  007FB0  moveq    #$0, d4
  007FB2  tst.b    $2788(a5)
  007FB6  bmi.b    $7fc6
  007FB8  btst.b   #$0, $90(a4)               ; o.caixa0
  007FBE  bne.b    $7fc6
  007FC0  move.w   $60(a4), d4
  007FC4  or.w     d1, d4
loc_007FC6:
  007FC6  move.w   (a1)+, d2
  007FC8  addi.w   #$780, d2
  007FCC  cmpi.w   #$a600, d2
  007FD0  bhi.b    $7fd6
  007FD2  move.w   d4, (a0)+
  007FD4  bra.b    $7fd8
loc_007FD6:
  007FD6  move.w   d1, (a0)+
loc_007FD8:
  007FD8  subq.w   #$2, d0
  007FDA  swap     d2
  007FDC  move.b   $90(a4), d2                ; o.caixa0
  007FE0  andi.w   #$40, d2
  007FE4  or.w     d2, d1
  007FE6  or.w     d2, d4
  007FE8  swap     d2
loc_007FEA:
  007FEA  move.w   (a1)+, d2
  007FEC  addi.w   #$780, d2
  007FF0  cmpi.w   #$a600, d2
  007FF4  bhi.b    $7ffe
  007FF6  move.w   d4, (a0)+
  007FF8  dbra     d0, $7fea
  007FFC  bra.b    $8004
loc_007FFE:
  007FFE  move.w   d1, (a0)+
  008000  dbra     d0, $7fea
loc_008004:
  008004  move.l   a0, $38b8(a5)
  008008  rts      
loc_00800A:
  00800A  lea.l    $654c(a5), a1
  00800E  moveq    #$0, d4
  008010  tst.b    $2788(a5)
  008014  bmi.b    $8024
  008016  btst.b   #$0, $90(a4)               ; o.caixa0
  00801C  bne.b    $8024
  00801E  move.w   $60(a4), d4
  008022  or.w     d1, d4
loc_008024:
  008024  move.w   (a1)+, d2
  008026  add.w    $6a(a4), d2                ; o.tremor
  00802A  addi.w   #$f, d2
  00802E  cmpi.w   #$14c, d2
  008032  bhi.b    $8038
  008034  move.w   d4, (a0)+
  008036  bra.b    $803a
loc_008038:
  008038  move.w   d1, (a0)+
loc_00803A:
  00803A  subq.w   #$2, d0
  00803C  swap     d2
  00803E  move.b   $90(a4), d2                ; o.caixa0
  008042  andi.w   #$40, d2
  008046  or.w     d2, d1
  008048  or.w     d2, d4
  00804A  swap     d2
loc_00804C:
  00804C  move.w   (a1)+, d2
  00804E  sub.w    $6a(a4), d2                ; o.tremor
  008052  addi.w   #$f, d2
  008056  cmpi.w   #$14c, d2
  00805A  bhi.b    $8064
  00805C  move.w   d4, (a0)+
  00805E  dbra     d0, $804c
  008062  bra.b    $806a
loc_008064:
  008064  move.w   d1, (a0)+
  008066  dbra     d0, $804c
loc_00806A:
  00806A  move.l   a0, $38b8(a5)
  00806E  rts      

; ----------------------------------------------------------------------
motor_008314:   ; $008314
  008314  move.w   $2e(a4), d0
  008318  cmp.w    $a0(a4), d0
  00831C  bne.b    $8320
  00831E  rts      
loc_008320:
  008320  move.w   d0, $a0(a4)
  008324  addq.b   #$1, $38b7(a5)
  008328  movea.l  $38bc(a5), a0
  00832C  move.w   $76(a4), (a0)+
  008330  move.w   $78(a4), d0                ; o.acao_ant
  008334  move.w   d0, (a0)+
  008336  subq.w   #$1, d0
  008338  lea.l    $6be2.l, a1
  00833E  cmpi.w   #$ffff, $2e(a4)
  008344  beq.b    $8398
  008346  moveq    #$0, d1
  008348  moveq    #$0, d2
  00834A  move.b   $2f(a4), d1
  00834E  move.b   $2e(a4), d2
  008352  move.w   d2, d3
  008354  andi.w   #$f, d3
  008358  neg.w    d3
  00835A  addi.w   #$f, d3
  00835E  lsl.w    #$5, d3
  008360  adda.w   d3, a1
  008362  lsr.w    #$4, d2
  008364  moveq    #$0, d4
loc_008366:
  008366  move.w   d2, d3
  008368  sub.b    (a1)+, d3
  00836A  bpl.b    $837a
  00836C  clr.w    d3
  00836E  move.b   d3, $40(a4, d4.w)
  008372  addq.w   #$1, d4
  008374  andi.w   #$f, d4
  008378  bra.b    $838a
loc_00837A:
  00837A  move.b   d3, -(a7)
  00837C  move.b   d3, $40(a4, d4.w)
  008380  addq.w   #$1, d4
  008382  andi.w   #$f, d4
  008386  move.w   (a7)+, d3
  008388  clr.b    d3
loc_00838A:
  00838A  or.w     d1, d3
  00838C  move.w   d3, (a0)+
  00838E  dbra     d0, $8366
  008392  move.l   a0, $38bc(a5)
  008396  rts      
loc_008398:
  008398  move.w   #$fff, d3
loc_00839C:
  00839C  move.w   d3, (a0)+
  00839E  dbra     d0, $839c
  0083A2  move.l   #$f0f0f0f, $40(a4)
  0083AA  move.l   #$f0f0f0f, $44(a4)
  0083B2  move.l   #$f0f0f0f, $48(a4)
  0083BA  move.l   #$f0f0f0f, $4c(a4)
  0083C2  move.l   a0, $38bc(a5)
  0083C6  rts      

; ----------------------------------------------------------------------
camada_inicio:   ; $011988
  011988  move.w   $ca(a4), d0
  01198C  moveq    #$1, d1
  01198E  add.w    $d6(a4), d1                ; o.acao_c
  011992  lea.l    $b3cde.l, a0
  011998  jsr      $7b20.l                    ; plano_aloca
  01199E  move.w   $d8(a4), $60(a4)           ; o.acao_d
  0119A4  addi.w   #$1, $60(a4)
  0119AA  move.w   $d2(a4), $18(a4)           ; o.acao_a, o.x
  0119B0  move.w   $d4(a4), $1c(a4)           ; o.acao_b
  0119B6  move.w   $70(a4), d0                ; o.char_id
  0119BA  moveq    #$0, d1
  0119BC  move.w   $d6(a4), d1                ; o.acao_c
  0119C0  moveq    #$1f, d2
  0119C2  jsr      $296d6.l                   ; motor_0296d6
  0119C8  move.l   #$119ce, (a4)              ; -> camada_monta

; ----------------------------------------------------------------------
camada_monta:   ; $0119CE
  0119CE  move.w   $70(a4), d0                ; o.char_id
  0119D2  move.l   $c2(a4), $84(a4)           ; o.acao_e, o.pai
  0119D8  move.w   $d6(a4), d4                ; o.acao_c
  0119DC  move.w   $d8(a4), d2                ; o.acao_d
  0119E0  moveq    #$0, d5
  0119E2  move.b   $31(a4), d5                ; o.lado
  0119E6  andi.b   #$3, d5
  0119EA  bne.b    $11a28
  0119EC  jsr      $2d914.l                   ; hud_02d914
  0119F2  move.l   #$119f8, (a4)              ; -> plano_cenario_anda
        ; ...
loc_011A28:
  011A28  subq.w   #$1, d5
  011A2A  lsl.w    #$2, d5
  011A2C  lea.l    $11a40(pc), a0
  011A30  nop      
  011A32  movea.l  (a0, d5.w), a0
  011A36  jsr      (a0)
  011A38  move.l   #$119f8, (a4)              ; -> plano_cenario_anda
  011A3E  bra.b    $119f8                     ; plano_cenario_anda

; ----------------------------------------------------------------------
plano_cenario_anda:   ; $0119F8
  0119F8  bclr.b   #$2, $5d0(a5)
  0119FE  beq.b    $11a1a                     ; motor_011a1a
  011A00  ori.b    #$1, $90(a4)               ; o.caixa0
  011A06  move.l   #$11a0e, (a4)              ; -> motor_011a0e
  011A0C  bra.b    $11a1a                     ; motor_011a1a

; ----------------------------------------------------------------------
motor_011a0e:   ; $011A0E
  011A0E  andi.b   #$7f, $90(a4)              ; o.caixa0
  011A14  move.l   #$11a1a, (a4)              ; -> motor_011a1a

; ----------------------------------------------------------------------
motor_011a1a:   ; $011A1A
  011A1A  jsr      $8314.l                    ; motor_008314
  011A20  jsr      $7e34.l                    ; motor_007e34
  011A26  rts      

; ----------------------------------------------------------------------
motor_02833c:   ; $02833C
  02833C  moveq    #$0, d0
  02833E  move.w   d0, $d2(a4)                ; o.acao_a
  028342  move.b   $170(a4), d0               ; o.cpu
  028346  movea.l  $84(a4), a3                ; o.pai
  02834A  move.w   #$ffff, $2e(a4)
  028350  move.w   #$28, $70(a4)              ; o.char_id
  028356  move.w   #$ffff, $2c(a4)            ; o.camada
  02835C  clr.b    $d1(a4)                    ; o.cont_flags
  028360  clr.w    $168(a4)
  028364  move.b   #$3e, $3a(a4)
  02836A  clr.w    $164(a4)
  02836E  move.l   #$10da47, $c2(a4)          ; o.acao_e
  028376  lea.l    $284a(a5), a0
  02837A  move.w   #$7097, d2
  02837E  clr.w    $72(a4)                    ; o.acao
  028382  tst.b    d0
  028384  beq.b    $283a8
  028386  move.b   #$3f, $3a(a4)
  02838C  move.w   #$8, $164(a4)
  028392  move.w   #$1, $72(a4)               ; o.acao
  028398  move.l   #$10da5f, $c2(a4)          ; o.acao_e
  0283A0  lea.l    $285b(a5), a0
  0283A4  move.w   #$7397, d2
loc_0283A8:
  0283A8  move.w   #$e20, $ae(a4)
  0283AE  move.b   $3a(a4), $b1(a4)
  0283B4  move.w   #$ffff, $b2(a4)            ; o.atacante
  0283BA  movem.l  d2/a0, -(a7)
  0283BE  lea.l    $ae(a4), a0
  0283C2  jsr      $4d50.l                    ; paletas_carrega_lista
  0283C8  movem.l  (a7)+, d2/a0
  0283CC  move.l   a0, $c6(a4)
  0283D0  move.w   d2, $50(a4)                ; o.vel_x
  0283D4  move.b   $170(a4), d0               ; o.cpu
  0283D8  btst.l   d0, $27f2(a5)
  0283DC  beq.w    $292f6
  0283E0  move.b   $170(a4), d0               ; o.cpu
  0283E4  move.b   d0, d1
  0283E6  addq.b   #$2, d0
  0283E8  btst.l   d0, $6be7(a5)
  0283EC  bne.w    $28a24
  0283F0  bclr.b   d1, $6be6(a5)
  0283F4  bclr.b   d0, $6be6(a5)
  0283F8  clr.b    $1(a0)
  0283FC  clr.b    (a0)
  0283FE  clr.b    $3(a0)
  028402  move.b   #$ff, $4(a0)
  028408  move.b   #$ff, $5(a0)
  02840E  move.b   #$ff, $6(a0)
  028414  clr.b    $7(a0)
  028418  clr.b    $8(a0)
  02841C  clr.b    $9(a0)
  028420  clr.b    $10(a0)
  028424  lea.l    $28fda(pc), a0
  028428  nop      
  02842A  bsr.w    $27366                     ; kof_cria_objeto
  02842E  move.b   $170(a4), $170(a1)         ; o.cpu
  028434  move.l   #$2843a, (a4)              ; -> motor_02843a
        ; ...
loc_028A24:
  028A24  movea.l  $c6(a4), a0
  028A28  btst.b   #$0, $2849(a5)
  028A2E  beq.b    $28a4c
  028A30  cmpi.b   #$6, $2849(a5)
  028A36  beq.b    $28a4c
  028A38  cmpi.b   #$7, $2849(a5)
  028A3E  beq.w    $28a4c
  028A42  move.b   #$3, $3(a0)
  028A48  bra.w    $28b2c
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; motor_02892a
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> motor_028b2a
        ; ...
loc_028B2C:
  028B2C  lea.l    $b4446.l, a1
  028B32  lea.l    $50(a4), a0                ; o.vel_x
  028B36  move.l   (a1), $2(a0)
  028B3A  move.l   $4(a1), $6(a0)
  028B40  move.l   $8(a1), $a(a0)
  028B46  jsr      $72d8.l                    ; texto_8x8
  028B4C  move.b   $170(a4), d0               ; o.cpu
  028B50  addq.b   #$2, d0
  028B52  bset.b   d0, $6be7(a5)
  028B56  movea.l  $84(a4), a3                ; o.pai
  028B5A  subi.b   #$1, $d6(a3)
  028B60  movea.l  $c6(a4), a0
  028B64  move.b   #$0, $a(a0)
  028B6A  move.b   #$1, $b(a0)
  028B70  move.b   #$2, $c(a0)
  028B76  bsr.w    $28b82                     ; motor_028b82
  028B7A  move.l   #$28b80, (a4)              ; -> motor_028b80
        ; ...
loc_0292F6:
  0292F6  cmpi.b   #$7, $2849(a5)
  0292FC  bne.b    $29320                     ; motor_029320
  0292FE  movem.l  d0-d7/a0-a6, -(a7)
  029302  move.w   #$d000, d0
  029306  lea.l    $27a98(pc), a0
  02930A  jsr      $3434.l                    ; spawn_object
  029310  move.b   $170(a4), $170(a1)         ; o.cpu
  029316  movem.l  (a7)+, d0-d7/a0-a6
  02931A  move.l   #$29320, (a4)              ; -> motor_029320

; ----------------------------------------------------------------------
motor_02843a:   ; $02843A
  02843A  btst.b   #$1, $cf(a4)
  028440  bne.b    $28444
  028442  rts      
loc_028444:
  028444  lea.l    $290be(pc), a0
  028448  nop      
  02844A  bsr.w    $27366                     ; kof_cria_objeto
  02844E  move.b   $170(a4), $170(a1)         ; o.cpu
  028454  move.l   $c6(a4), $c6(a1)
  02845A  move.l   #$28460, (a4)              ; -> motor_028460

; ----------------------------------------------------------------------
motor_028460:   ; $028460
  028460  bclr.b   #$0, $ce(a4)
  028466  bne.b    $2846a
  028468  rts      
loc_02846A:
  02846A  lea.l    $28d1e(pc), a0
  02846E  nop      
  028470  bsr.w    $27366                     ; kof_cria_objeto
  028474  move.b   $170(a4), $170(a1)         ; o.cpu
  02847A  move.l   $c6(a4), $c6(a1)
  028480  move.l   a1, $120(a4)               ; o.salvo_120
  028484  lea.l    $28ce6(pc), a0
  028488  nop      
  02848A  bsr.w    $27366                     ; kof_cria_objeto
  02848E  move.b   $170(a4), $170(a1)         ; o.cpu
  028494  move.l   $c6(a4), $c6(a1)
  02849A  move.l   a1, $124(a4)               ; o.timer_124
  02849E  lea.l    $28cb0(pc), a0
  0284A2  nop      
  0284A4  bsr.w    $27366                     ; kof_cria_objeto
  0284A8  move.b   $170(a4), $170(a1)         ; o.cpu
  0284AE  move.l   $c6(a4), $c6(a1)
  0284B4  move.l   a1, $128(a4)
  0284B8  move.l   #$284c0, (a4)              ; -> motor_0284c0
  0284BE  rts      

; ----------------------------------------------------------------------
motor_0284c0:   ; $0284C0
  0284C0  moveq    #$0, d2
  0284C2  move.b   $10fd97.l, d2
  0284C8  tst.b    $170(a4)                   ; o.cpu
  0284CC  beq.b    $284d4
  0284CE  move.b   $10fd9d.l, d2
loc_0284D4:
  0284D4  movea.l  $84(a4), a3                ; o.pai
  0284D8  tst.w    $d2(a3)
  0284DC  bpl.b    $284e2
  0284DE  move.b   #$10, d2
loc_0284E2:
  0284E2  move.b   $170(a4), d4               ; o.cpu
  0284E6  addi.b   #$4, d4
  0284EA  btst.l   d4, $6be7(a5)
  0284EE  bne.w    $2855c
  0284F2  btst.b   #$4, d2
  0284F6  beq.w    $2851a
  0284FA  bset.b   d4, $6be7(a5)
  0284FE  movem.l  d0-d1/a0, -(a7)
  028502  move.w   #$1d, d0
  028506  jsr      $7a98.w                    ; play_sound
  02850A  movem.l  (a7)+, d0-d1/a0
  02850E  movea.l  $c6(a4), a0
  028512  move.b   $d7(a4), $2(a0)
  028518  rts      
loc_02851A:
  02851A  andi.b   #$f, d2
  02851E  tst.b    d2
  028520  beq.b    $2855a
  028522  movem.l  d0-d1/a0, -(a7)
  028526  move.w   #$1c, d0
  02852A  jsr      $7a98.w                    ; play_sound
  02852E  movem.l  (a7)+, d0-d1/a0
  028532  move.b   $ce(a4), d0
  028536  andi.b   #$6, d0
  02853A  bne.b    $2855a
  02853C  tst.w    $d6(a4)                    ; o.acao_c
  028540  beq.b    $2854e
  028542  clr.w    $d6(a4)                    ; o.acao_c
  028546  bset.b   #$2, $ce(a4)
  02854C  bra.b    $2855a
loc_02854E:
  02854E  move.w   #$1, $d6(a4)               ; o.acao_c
  028554  bset.b   #$1, $ce(a4)
loc_02855A:
  02855A  rts      
loc_02855C:
  02855C  btst.b   #$3, $ce(a4)
  028562  bne.b    $28566
  028564  rts      
loc_028566:
  028566  bclr.b   #$6, $ce(a4)
  02856C  move.b   d2, d3
  02856E  andi.b   #$f0, d3
  028572  tst.b    d3
  028574  bne.w    $28700
loc_028578:
  028578  move.b   d2, d7
  02857A  andi.b   #$f, d7
  02857E  tst.b    d7
  028580  beq.b    $28592
  028582  movem.l  d0-d1/a0, -(a7)
  028586  move.w   #$1c, d0
  02858A  jsr      $7a98.w                    ; play_sound
  02858E  movem.l  (a7)+, d0-d1/a0
loc_028592:
  028592  move.w   $164(a4), d0
  028596  btst.b   #$1, d2
  02859A  beq.b    $285ca
  02859C  addi.w   #$1, $168(a4)
  0285A2  cmpi.w   #$3, $168(a4)
  0285A8  ble.w    $285ca
  0285AC  cmpi.w   #$5, $168(a4)
  0285B2  bge.b    $285c6
  0285B4  cmpi.w   #$2, $164(a4)
  0285BA  ble.b    $285c6
  0285BC  cmpi.w   #$6, $164(a4)
  0285C2  bge.b    $285c6
  0285C4  bra.b    $285ca
loc_0285C6:
  0285C6  clr.w    $168(a4)
loc_0285CA:
  0285CA  btst.b   #$0, d2
  0285CE  beq.b    $285f8
  0285D0  subi.w   #$1, $168(a4)
  0285D6  tst.w    $168(a4)
  0285DA  bpl.b    $285f8
  0285DC  move.w   #$3, $168(a4)
  0285E2  cmpi.w   #$2, $164(a4)
  0285E8  ble.b    $285f8
  0285EA  cmpi.w   #$6, $164(a4)
  0285F0  bge.b    $285f8
  0285F2  move.w   #$4, $168(a4)
loc_0285F8:
  0285F8  btst.b   #$3, d2
  0285FC  beq.b    $28626
  0285FE  addi.w   #$1, $164(a4)
  028604  cmpi.w   #$4, $168(a4)
  02860A  beq.b    $28618
  02860C  cmpi.w   #$8, $164(a4)
  028612  ble.b    $28626
  028614  clr.w    $164(a4)
loc_028618:
  028618  cmpi.w   #$5, $164(a4)
  02861E  ble.b    $28626
  028620  move.w   #$3, $164(a4)
loc_028626:
  028626  btst.b   #$2, d2
  02862A  beq.b    $28656
  02862C  subi.w   #$1, $164(a4)
  028632  cmpi.w   #$4, $168(a4)
  028638  beq.b    $28648
  02863A  cmpi.w   #$0, $164(a4)
  028640  bge.b    $28656
  028642  move.w   #$8, $164(a4)
loc_028648:
  028648  cmpi.w   #$3, $164(a4)
  02864E  bge.b    $28656
  028650  move.w   #$5, $164(a4)
loc_028656:
  028656  bsr.w    $286e4                     ; motor_0286e4
  02865A  move.w   $ca(a4), $e0(a4)           ; o.est0
  028660  movea.l  $c6(a4), a0
  028664  cmpi.w   #$26, d0
  028668  bne.b    $28684
  02866A  cmpi.b   #$7, $2849(a5)
  028670  beq.w    $28578
  028674  cmpi.b   #$6, $2849(a5)
  02867A  beq.w    $28578
  02867E  bset.b   #$6, $ce(a4)
loc_028684:
  028684  cmp.b    $4(a0), d0
  028688  beq.w    $28578
  02868C  cmp.b    $5(a0), d0
  028690  beq.w    $28578
  028694  move.w   d0, d1
  028696  lsl.w    #$1, d1
  028698  lea.l    $b404e.l, a0
  02869E  tst.b    $170(a4)                   ; o.cpu
  0286A2  beq.b    $286aa
  0286A4  lea.l    $b424a.l, a0
loc_0286AA:
  0286AA  move.w   (a0, d1.w), d1
  0286AE  adda.w   d1, a0
  0286B0  lea.l    $52(a4), a1
  0286B4  moveq    #$a, d7
loc_0286B6:
  0286B6  move.b   (a0)+, (a1)+
  0286B8  dbra     d7, $286b6
  0286BC  add.w    d0, d0
  0286BE  lea.l    $b44c0.l, a0
  0286C4  move.w   (a0, d0.w), $18(a4)        ; o.x
  0286CA  lea.l    $b450e.l, a0
  0286D0  move.w   (a0, d0.w), $1c(a4)
  0286D6  lea.l    $50(a4), a0                ; o.vel_x
  0286DA  jsr      $72d8.l                    ; texto_8x8
  0286E0  bra.w    $2732e                     ; kof_mostra_sprite
        ; ...
loc_028700:
  028700  movem.l  d0-d1/a0, -(a7)
  028704  move.w   #$1d, d0
  028708  jsr      $7a98.w                    ; play_sound
  02870C  movem.l  (a7)+, d0-d1/a0
  028710  lea.l    $b4452.l, a0
  028716  move.w   $168(a4), d0
  02871A  lsl.w    #$2, d0
  02871C  movea.l  (a0, d0.w), a0
  028720  move.w   $164(a4), d0
  028724  add.w    d0, d0
  028726  move.w   (a0, d0.w), d0
  02872A  move.w   d0, $e0(a4)                ; o.est0
  02872E  cmpi.w   #$26, $e0(a4)              ; o.est0
  028734  beq.w    $2897c
  028738  movea.l  $c6(a4), a0
  02873C  moveq    #$0, d0
  02873E  moveq    #$0, d1
  028740  move.b   $3(a0), d0
  028744  move.b   $e1(a4), d1                ; o.est1
  028748  cmp.b    $4(a0), d1
  02874C  bne.b    $28750
  02874E  rts      
loc_028750:
  028750  cmp.b    $5(a0), d1
  028754  bne.b    $28758
  028756  rts      
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; motor_02892a
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> motor_028878
        ; ...
loc_02897C:
  02897C  movea.l  $c6(a4), a0
  028980  moveq    #$0, d0
  028982  moveq    #$0, d1
  028984  move.b   $3(a0), d0
  028988  move.b   d0, d1
  02898A  addi.b   #$2, d1
  02898E  move.b   d1, (a0)
  028990  move.b   $170(a4), d0               ; o.cpu
  028994  bset.b   d0, $6be6(a5)
  028998  bset.b   #$7, $ce(a4)
  02899E  move.b   d3, $174(a4)
  0289A2  move.w   #$1e, $d2(a4)              ; o.acao_a
  0289A8  move.l   #$289ae, (a4)              ; -> motor_0289ae
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; motor_02892a
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> motor_028b2a

; ----------------------------------------------------------------------
motor_0286e4:   ; $0286E4
  0286E4  lea.l    $b4452.l, a0
  0286EA  move.w   $168(a4), d0
  0286EE  lsl.w    #$2, d0
  0286F0  movea.l  (a0, d0.w), a0
  0286F4  move.w   $164(a4), d0
  0286F8  add.w    d0, d0
  0286FA  move.w   (a0, d0.w), d0
  0286FE  rts      

; ----------------------------------------------------------------------
motor_028878:   ; $028878
  028878  lea.l    $ae(a4), a0
  02887C  clr.w    $592e(a5)
  028880  bset.b   #$0, $cf(a4)
  028886  bne.b    $2889a
  028888  subi.w   #$1, $d2(a4)               ; o.acao_a
  02888E  bmi.w    $288ae
  028892  move.w   #$ffc1, $592e(a5)
  028898  bra.b    $288a4
loc_02889A:
  02889A  bclr.b   #$0, $cf(a4)
  0288A0  clr.w    $592e(a5)
loc_0288A4:
  0288A4  jsr      $4ff4.l                    ; paletas_soma_brilho
  0288AA  bra.w    $2732e                     ; kof_mostra_sprite
loc_0288AE:
  0288AE  move.l   $36(a4), (a4)
  0288B2  movea.l  $c6(a4), a0
  0288B6  moveq    #$10, d0
  0288B8  cmpi.b   #$2, $3(a0)
  0288BE  blt.b    $288c2
  0288C0  lsl.b    #$1, d0
loc_0288C2:
  0288C2  or.b     d0, $ce(a4)
  0288C6  cmpi.b   #$3, $3(a0)
  0288CC  bge.w    $28b2c
loc_0288D0:
  0288D0  addi.w   #$1, $164(a4)
  0288D6  cmpi.w   #$4, $168(a4)
  0288DC  beq.b    $288ea
  0288DE  cmpi.w   #$8, $164(a4)
  0288E4  ble.b    $288f8
  0288E6  clr.w    $164(a4)
loc_0288EA:
  0288EA  cmpi.w   #$5, $164(a4)
  0288F0  ble.b    $288f8
  0288F2  move.w   #$3, $164(a4)
loc_0288F8:
  0288F8  bsr.w    $286e4                     ; motor_0286e4
  0288FC  movea.l  $c6(a4), a0
  028900  cmp.b    $4(a0), d0
  028904  beq.b    $288d0
  028906  cmp.b    $5(a0), d0
  02890A  beq.b    $288d0
  02890C  add.w    d0, d0
  02890E  lea.l    $b44c0.l, a0
  028914  move.w   (a0, d0.w), $18(a4)        ; o.x
  02891A  lea.l    $b450e.l, a0
  028920  move.w   (a0, d0.w), $1c(a4)
  028926  bra.w    $2732e                     ; kof_mostra_sprite
        ; ...
loc_028B2C:
  028B2C  lea.l    $b4446.l, a1
  028B32  lea.l    $50(a4), a0                ; o.vel_x
  028B36  move.l   (a1), $2(a0)
  028B3A  move.l   $4(a1), $6(a0)
  028B40  move.l   $8(a1), $a(a0)
  028B46  jsr      $72d8.l                    ; texto_8x8
  028B4C  move.b   $170(a4), d0               ; o.cpu
  028B50  addq.b   #$2, d0
  028B52  bset.b   d0, $6be7(a5)
  028B56  movea.l  $84(a4), a3                ; o.pai
  028B5A  subi.b   #$1, $d6(a3)
  028B60  movea.l  $c6(a4), a0
  028B64  move.b   #$0, $a(a0)
  028B6A  move.b   #$1, $b(a0)
  028B70  move.b   #$2, $c(a0)
  028B76  bsr.w    $28b82                     ; motor_028b82
  028B7A  move.l   #$28b80, (a4)              ; -> motor_028b80

; ----------------------------------------------------------------------
motor_02892a:   ; $02892A
  02892A  cmpi.b   #$15, $4(a0, d0.w)
  028930  beq.b    $2894e
  028932  cmpi.b   #$16, $4(a0, d0.w)
  028938  beq.b    $2894e
  02893A  cmpi.b   #$17, $4(a0, d0.w)
  028940  beq.b    $2894e
  028942  cmpi.b   #$24, $4(a0, d0.w)
  028948  beq.b    $2894e
  02894A  bra.w    $2896e
loc_02894E:
  02894E  moveq    #$0, d2
  028950  btst.l   d0, $10(a0)
  028954  beq.b    $2895a
  028956  move.b   #$ff, d2
loc_02895A:
  02895A  moveq    #$0, d3
  02895C  btst.l   d7, $10(a1)
  028960  beq.b    $28966
  028962  move.b   #$ff, d3
loc_028966:
  028966  eor.b    d3, d2
  028968  tst.b    d2
  02896A  beq.b    $2896e
  02896C  rts      
loc_02896E:
  02896E  addi.b   #$1, d4
  028972  andi.b   #$3, d4
  028976  move.b   d4, $7(a0, d0.w)
  02897A  rts      

; ----------------------------------------------------------------------
motor_0289ae:   ; $0289AE
  0289AE  subi.w   #$1, $d2(a4)               ; o.acao_a
  0289B4  bmi.b    $289b8                     ; motor_0289b8
  0289B6  rts      

; ----------------------------------------------------------------------
motor_0289b8:   ; $0289B8
  0289B8  movea.l  $c6(a4), a0
  0289BC  moveq    #$0, d0
  0289BE  moveq    #$0, d1
  0289C0  move.b   $3(a0), d0
  0289C4  move.w   d0, d2
  0289C6  lsl.b    #$2, d2
  0289C8  lea.l    $120(a4), a1               ; o.salvo_120
  0289CC  adda.w   d2, a1
  0289CE  movea.l  (a1), a1
  0289D0  move.b   $d8(a1), d1
loc_0289D4:
  0289D4  cmp.b    $4(a0), d1
  0289D8  beq.b    $289e2
  0289DA  cmp.b    $5(a0), d1
  0289DE  beq.b    $289e2
  0289E0  bra.b    $289ee
loc_0289E2:
  0289E2  addq.b   #$1, d1
  0289E4  cmpi.b   #$26, d1
  0289E8  blt.b    $289d4
  0289EA  moveq    #$0, d1
  0289EC  bra.b    $289d4
loc_0289EE:
  0289EE  move.w   #$14, $d2(a4)              ; o.acao_a
  0289F4  move.l   #$28a12, (a4)              ; -> motor_028a12
  0289FA  move.b   $174(a4), d3
  0289FE  movem.l  d0-d1/a0, -(a7)
  028A02  move.w   #$1d, d0
  028A06  jsr      $7a98.w                    ; play_sound
  028A0A  movem.l  (a7)+, d0-d1/a0
  028A0E  bra.w    $28758
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; motor_02892a
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> motor_028b2a
        ; ...
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; motor_02892a
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> motor_028878

; ----------------------------------------------------------------------
motor_028a12:   ; $028A12
  028A12  subi.w   #$1, $d2(a4)               ; o.acao_a
  028A18  bmi.b    $28a1c
  028A1A  rts      
loc_028A1C:
  028A1C  move.l   #$289b8, (a4)              ; -> motor_0289b8
  028A22  rts      

; ----------------------------------------------------------------------
motor_028b2a:   ; $028B2A
  028B2A  rts      

; ----------------------------------------------------------------------
motor_028b80:   ; $028B80
  028B80  rts      

; ----------------------------------------------------------------------
motor_028b82:   ; $028B82
  028B82  lea.l    $28bf8(pc), a1
  028B86  nop      
  028B88  moveq    #$0, d1
loc_028B8A:
  028B8A  moveq    #$0, d5
  028B8C  move.b   (a1)+, d2
  028B8E  move.b   (a1)+, d3
  028B90  move.b   (a1)+, d4
  028B92  move.b   $4(a0), d0
  028B96  bsr.w    $28be6                     ; motor_028be6
  028B9A  move.b   $5(a0), d0
  028B9E  bsr.w    $28be6                     ; motor_028be6
  028BA2  move.b   $6(a0), d0
  028BA6  bsr.w    $28be6                     ; motor_028be6
  028BAA  cmpi.b   #$3, d5
  028BAE  beq.b    $28bca
  028BB0  addq.w   #$1, d1
  028BB2  cmpi.b   #$26, d1
  028BB6  ble.b    $28b8a
  028BB8  cmpi.b   #$2, (a0)
  028BBC  bge.b    $28bc2
  028BBE  move.b   #$1, (a0)
loc_028BC2:
  028BC2  move.b   #$e, $1(a0)
  028BC8  rts      
loc_028BCA:
  028BCA  cmpi.b   #$2, (a0)
  028BCE  bge.b    $28be0
  028BD0  move.b   #$0, (a0)
  028BD4  cmpi.b   #$e, $1(a0)
  028BDA  blt.b    $28be0
  028BDC  move.b   #$1, (a0)
loc_028BE0:
  028BE0  move.b   d1, $1(a0)
  028BE4  rts      

; ----------------------------------------------------------------------
motor_028be6:   ; $028BE6
  028BE6  cmp.b    d2, d0
  028BE8  beq.b    $28bf4
  028BEA  cmp.b    d3, d0
  028BEC  beq.b    $28bf4
  028BEE  cmp.b    d4, d0
  028BF0  beq.b    $28bf4
  028BF2  rts      
loc_028BF4:
  028BF4  addq.b   #$1, d5
  028BF6  rts      

; ----------------------------------------------------------------------
motor_029320:   ; $029320
  029320  move.b   #$ff, $4(a0)
  029326  move.b   #$ff, $5(a0)
  02932C  move.b   #$ff, $6(a0)
  029332  clr.b    $2(a0)
  029336  clr.b    $10(a0)
  02933A  moveq    #$0, d0
  02933C  move.b   $170(a4), d0               ; o.cpu
  029340  addq.b   #$4, d0
  029342  bset.b   d0, $6be7(a5)
  029346  clr.b    (a0)
  029348  clr.b    $3(a0)
  02934C  clr.b    $7(a0)
  029350  clr.b    $8(a0)
  029354  clr.b    $9(a0)
  029358  move.l   #$2935e, (a4)              ; -> motor_02935e

; ----------------------------------------------------------------------
motor_02935e:   ; $02935E
  02935E  btst.b   #$2, $2788(a5)
  029364  bne.b    $2939a
  029366  lea.l    $285b(a5), a0
  02936A  tst.b    $170(a4)                   ; o.cpu
  02936E  beq.b    $29374
  029370  lea.l    $284a(a5), a0
loc_029374:
  029374  cmpi.b   #$3, $3(a0)
  02937A  beq.b    $2937e
  02937C  rts      
loc_02937E:
  02937E  btst.b   #$3, $6d1c(a5)
  029384  bne.w    $29516
  029388  tst.b    $6be6(a5)
  02938C  bmi.w    $29412
  029390  cmpi.b   #$6, $2849(a5)
  029396  beq.w    $29654
loc_02939A:
  02939A  clr.b    $27f0(a5)
  02939E  bsr.w    $2da20                     ; motor_02da20
  0293A2  cmpi.b   #$7, $2849(a5)
  0293A8  beq.w    $29544
  0293AC  cmpi.w   #$5, d0
  0293B0  beq.w    $294f6
  0293B4  cmpi.w   #$6, d0
  0293B8  beq.w    $29504
  0293BC  moveq    #$9, d1
  0293BE  bsr.w    $296a4                     ; sorteia_ate
  0293C2  move.l   $2796(a5), d1
loc_0293C6:
  0293C6  btst.l   d0, d1
  0293C8  beq.b    $293d6
  0293CA  addq.w   #$1, d0
  0293CC  cmpi.w   #$8, d0
  0293D0  blt.b    $293c6
  0293D2  moveq    #$0, d0
  0293D4  bra.b    $293c6
loc_0293D6:
  0293D6  move.w   d0, d7
  0293D8  lea.l    $b4c5e.l, a0
  0293DE  add.w    d0, d0
  0293E0  move.w   (a0, d0.w), d0
  0293E4  adda.w   d0, a0
  0293E6  btst.b   #$2, $2788(a5)
  0293EC  bne.b    $29402
  0293EE  btst.b   #$0, $2849(a5)
  0293F4  beq.w    $294d2
  0293F8  cmpi.b   #$6, $2849(a5)
  0293FE  beq.w    $294d2
loc_029402:
  029402  move.b   (a0)+, $27ed(a5)
  029406  move.b   (a0)+, $27ee(a5)
  02940A  move.b   (a0)+, $27ef(a5)
loc_02940E:
  02940E  move.b   d7, $27ec(a5)
loc_029412:
  029412  movea.l  $c6(a4), a0
  029416  move.b   $27ec(a5), $1(a0)
  02941C  move.b   $27ec(a5), $27eb(a5)
  029422  move.b   $27ed(a5), $4(a0)
  029428  move.b   $27ee(a5), $5(a0)
  02942E  move.b   $27ef(a5), $6(a0)
  029434  move.b   $27f0(a5), $10(a0)
  02943A  move.b   $6bf7(a5), $6bf6(a5)
  029440  move.b   #$0, $a(a0)
  029446  move.b   #$1, $b(a0)
  02944C  move.b   #$2, $c(a0)
  029452  movea.l  $84(a4), a3                ; o.pai
  029456  subq.b   #$1, $d6(a3)
  02945A  moveq    #$0, d0
  02945C  move.b   $170(a4), d0               ; o.cpu
  029460  bset.b   d0, $6be7(a5)
  029464  addi.b   #$2, d0
  029468  bset.b   d0, $6be7(a5)
  02946C  btst.b   #$2, $2788(a5)
  029472  beq.b    $2947c
  029474  tst.b    $170(a4)                   ; o.cpu
  029478  beq.w    $294be
loc_02947C:
  02947C  movea.l  $8c(a4), a1
  029480  movea.l  $c6(a1), a1
  029484  moveq    #$0, d0
  029486  moveq    #$2, d6
loc_029488:
  029488  moveq    #$0, d7
  02948A  moveq    #$0, d4
  02948C  moveq    #$2, d5
  02948E  move.b   $4(a0, d0.w), d1
loc_029492:
  029492  cmp.b    $4(a1, d7.w), d1
  029496  bne.b    $294a2
  029498  tst.b    $7(a1, d7.w)
  02949C  bne.b    $294a2
  02949E  bsr.w    $2892a                     ; motor_02892a
loc_0294A2:
  0294A2  btst.b   #$0, $2849(a5)
  0294A8  beq.b    $294be
  0294AA  cmpi.b   #$7, $2849(a5)
  0294B0  beq.b    $294b8
  0294B2  addq.w   #$1, d7
  0294B4  dbra     d5, $29492
loc_0294B8:
  0294B8  addq.w   #$1, d0
  0294BA  dbra     d6, $29488
loc_0294BE:
  0294BE  move.b   #$3, $3(a0)
  0294C4  ori.b    #$c0, $6be6(a5)
  0294CA  move.l   #$294d0, (a4)              ; -> motor_0294d0
        ; ...
loc_0294D2:
  0294D2  moveq    #$3, d1
  0294D4  movem.l  a0, -(a7)
  0294D8  bsr.w    $296a4                     ; sorteia_ate
  0294DC  movem.l  (a7)+, a0
  0294E0  adda.w   d0, a0
  0294E2  move.b   (a0), $27ed(a5)
  0294E6  move.b   (a0), $27ee(a5)
  0294EA  move.b   (a0), $27ef(a5)
  0294EE  move.b   (a0), $6bfa(a5)
  0294F2  bra.w    $2940e
loc_0294F6:
  0294F6  moveq    #$3, d1
  0294F8  bsr.w    $296a4                     ; sorteia_ate
  0294FC  addi.w   #$9, d0
  029500  bra.w    $293d6
loc_029504:
  029504  movea.l  $c6(a4), a0
  029508  move.w   #$d, d0
  02950C  move.b   #$7, $27f0(a5)
  029512  bra.w    $293d6
loc_029516:
  029516  cmpi.b   #$c, $27eb(a5)
  02951C  beq.w    $29412
  029520  bsr.w    $2da20                     ; motor_02da20
  029524  subq.w   #$1, d0
  029526  moveq    #$0, d1
  029528  move.b   $27eb(a5), d1
  02952C  cmpi.b   #$c, d1
  029530  bge.w    $2939a
  029534  add.w    d0, d0
  029536  lea.l    $100080.l, a1
  02953C  move.w   d1, (a1, d0.w)
  029540  bra.w    $2939a
loc_029544:
  029544  btst.b   #$0, $6bf2(a5)
  02954A  bne.b    $2958e
  02954C  cmpi.b   #$c, d0
  029550  blt.b    $2956a
  029552  move.l   $2796(a5), d1
  029556  btst.b   #$c, d1
  02955A  beq.b    $29588
  02955C  move.w   #$d, d0
  029560  move.b   #$7, $27f0(a5)
  029566  bra.w    $293d6
loc_02956A:
  02956A  moveq    #$d, d1
  02956C  bsr.w    $296a4                     ; sorteia_ate
  029570  move.l   $2796(a5), d1
loc_029574:
  029574  btst.l   d0, d1
  029576  beq.b    $29584
  029578  addq.w   #$1, d0
  02957A  cmpi.w   #$d, d0
  02957E  blt.b    $29574
  029580  moveq    #$0, d0
  029582  bra.b    $29574
loc_029584:
  029584  bra.w    $293d6
loc_029588:
  029588  moveq    #$c, d0
  02958A  bra.w    $293d6
loc_02958E:
  02958E  cmpi.b   #$9, d0
  029592  beq.b    $295e4
  029594  cmpi.b   #$a, d0
  029598  beq.b    $295f6
  02959A  cmpi.b   #$b, d0
  02959E  beq.b    $29608
  0295A0  cmpi.b   #$c, d0
  0295A4  beq.w    $2961a
  0295A8  cmpi.b   #$d, d0
  0295AC  bge.w    $29634
  0295B0  moveq    #$10, d1
  0295B2  bsr.w    $296a4                     ; sorteia_ate
loc_0295B6:
  0295B6  cmpi.b   #$c, d0
  0295BA  blt.w    $295c0
  0295BE  addq.w   #$2, d0
loc_0295C0:
  0295C0  move.l   $2796(a5), d1
  0295C4  btst.l   d0, d1
  0295C6  beq.b    $295d4
  0295C8  addq.w   #$1, d0
  0295CA  cmpi.b   #$f, d0
  0295CE  ble.b    $295b6
  0295D0  moveq    #$0, d0
  0295D2  bra.b    $295c0
loc_0295D4:
  0295D4  move.w   d0, d7
  0295D6  mulu.w   #$3, d0
  0295DA  lea.l    $28c6e(pc), a0
  0295DE  adda.w   d0, a0
  0295E0  bra.w    $29402
loc_0295E4:
  0295E4  moveq    #$0, d0
  0295E6  moveq    #$12, d7
  0295E8  mulu.w   #$3, d0
  0295EC  lea.l    $28ca4(pc), a0
  0295F0  adda.w   d0, a0
  0295F2  bra.w    $29402
loc_0295F6:
  0295F6  moveq    #$1, d0
  0295F8  moveq    #$13, d7
  0295FA  mulu.w   #$3, d0
  0295FE  lea.l    $28ca4(pc), a0
  029602  adda.w   d0, a0
  029604  bra.w    $29402
loc_029608:
  029608  moveq    #$2, d0
  02960A  moveq    #$14, d7
  02960C  mulu.w   #$3, d0
  029610  lea.l    $28ca4(pc), a0
  029614  adda.w   d0, a0
  029616  bra.w    $29402
loc_02961A:
  02961A  move.b   #$7, $27f0(a5)
  029620  lea.l    $28c6e(pc), a0
  029624  move.w   #$d, d0
  029628  move.w   d0, d7
  02962A  mulu.w   #$3, d0
  02962E  adda.w   d0, a0
  029630  bra.w    $29402
loc_029634:
  029634  move.b   #$7, $27f0(a5)
  02963A  lea.l    $28c6e(pc), a0
  02963E  move.w   #$d, d0
  029642  move.w   d0, d7
  029644  mulu.w   #$3, d0
  029648  adda.w   d0, a0
  02964A  ori.b    #$2, $6bf2(a5)
  029650  bra.w    $29402
loc_029654:
  029654  bset.b   #$3, $ce(a4)
  02965A  move.l   #$2968c, (a4)              ; -> motor_02968c
  029660  move.w   #$1c6, $72(a4)             ; o.acao
  029666  tst.b    $170(a4)                   ; o.cpu
  02966A  beq.b    $29672
  02966C  move.w   #$1c7, $72(a4)             ; o.acao
loc_029672:
  029672  lea.l    $28d1e(pc), a0
  029676  bsr.w    $27366                     ; kof_cria_objeto
  02967A  move.b   $170(a4), $170(a1)         ; o.cpu
  029680  move.l   $c6(a4), $c6(a1)
  029686  move.l   a1, $120(a4)               ; o.salvo_120
  02968A  rts      

; ----------------------------------------------------------------------
motor_0294d0:   ; $0294D0
  0294D0  rts      

; ----------------------------------------------------------------------
motor_02968c:   ; $02968C
  02968C  moveq    #$0, d2
  02968E  move.b   $10fd97.l, d2
  029694  tst.b    $170(a4)                   ; o.cpu
  029698  bne.b    $296a0
  02969A  move.b   $10fd9d.l, d2
loc_0296A0:
  0296A0  bra.w    $2855c
        ; ...
loc_02855C:
  02855C  btst.b   #$3, $ce(a4)
  028562  bne.b    $28566
  028564  rts      
loc_028566:
  028566  bclr.b   #$6, $ce(a4)
  02856C  move.b   d2, d3
  02856E  andi.b   #$f0, d3
  028572  tst.b    d3
  028574  bne.w    $28700
loc_028578:
  028578  move.b   d2, d7
  02857A  andi.b   #$f, d7
  02857E  tst.b    d7
  028580  beq.b    $28592
  028582  movem.l  d0-d1/a0, -(a7)
  028586  move.w   #$1c, d0
  02858A  jsr      $7a98.w                    ; play_sound
  02858E  movem.l  (a7)+, d0-d1/a0
loc_028592:
  028592  move.w   $164(a4), d0
  028596  btst.b   #$1, d2
  02859A  beq.b    $285ca
  02859C  addi.w   #$1, $168(a4)
  0285A2  cmpi.w   #$3, $168(a4)
  0285A8  ble.w    $285ca
  0285AC  cmpi.w   #$5, $168(a4)
  0285B2  bge.b    $285c6
  0285B4  cmpi.w   #$2, $164(a4)
  0285BA  ble.b    $285c6
  0285BC  cmpi.w   #$6, $164(a4)
  0285C2  bge.b    $285c6
  0285C4  bra.b    $285ca
loc_0285C6:
  0285C6  clr.w    $168(a4)
loc_0285CA:
  0285CA  btst.b   #$0, d2
  0285CE  beq.b    $285f8
  0285D0  subi.w   #$1, $168(a4)
  0285D6  tst.w    $168(a4)
  0285DA  bpl.b    $285f8
  0285DC  move.w   #$3, $168(a4)
  0285E2  cmpi.w   #$2, $164(a4)
  0285E8  ble.b    $285f8
  0285EA  cmpi.w   #$6, $164(a4)
  0285F0  bge.b    $285f8
  0285F2  move.w   #$4, $168(a4)
loc_0285F8:
  0285F8  btst.b   #$3, d2
  0285FC  beq.b    $28626
  0285FE  addi.w   #$1, $164(a4)
  028604  cmpi.w   #$4, $168(a4)
  02860A  beq.b    $28618
  02860C  cmpi.w   #$8, $164(a4)
  028612  ble.b    $28626
  028614  clr.w    $164(a4)
loc_028618:
  028618  cmpi.w   #$5, $164(a4)
  02861E  ble.b    $28626
  028620  move.w   #$3, $164(a4)
loc_028626:
  028626  btst.b   #$2, d2
  02862A  beq.b    $28656
  02862C  subi.w   #$1, $164(a4)
  028632  cmpi.w   #$4, $168(a4)
  028638  beq.b    $28648
  02863A  cmpi.w   #$0, $164(a4)
  028640  bge.b    $28656
  028642  move.w   #$8, $164(a4)
loc_028648:
  028648  cmpi.w   #$3, $164(a4)
  02864E  bge.b    $28656
  028650  move.w   #$5, $164(a4)
loc_028656:
  028656  bsr.w    $286e4                     ; motor_0286e4
  02865A  move.w   $ca(a4), $e0(a4)           ; o.est0
  028660  movea.l  $c6(a4), a0
  028664  cmpi.w   #$26, d0
  028668  bne.b    $28684
  02866A  cmpi.b   #$7, $2849(a5)
  028670  beq.w    $28578
  028674  cmpi.b   #$6, $2849(a5)
  02867A  beq.w    $28578
  02867E  bset.b   #$6, $ce(a4)
loc_028684:
  028684  cmp.b    $4(a0), d0
  028688  beq.w    $28578
  02868C  cmp.b    $5(a0), d0
  028690  beq.w    $28578
  028694  move.w   d0, d1
  028696  lsl.w    #$1, d1
  028698  lea.l    $b404e.l, a0
  02869E  tst.b    $170(a4)                   ; o.cpu
  0286A2  beq.b    $286aa
  0286A4  lea.l    $b424a.l, a0
loc_0286AA:
  0286AA  move.w   (a0, d1.w), d1
  0286AE  adda.w   d1, a0
  0286B0  lea.l    $52(a4), a1
  0286B4  moveq    #$a, d7
loc_0286B6:
  0286B6  move.b   (a0)+, (a1)+
  0286B8  dbra     d7, $286b6
  0286BC  add.w    d0, d0
  0286BE  lea.l    $b44c0.l, a0
  0286C4  move.w   (a0, d0.w), $18(a4)        ; o.x
  0286CA  lea.l    $b450e.l, a0
  0286D0  move.w   (a0, d0.w), $1c(a4)
  0286D6  lea.l    $50(a4), a0                ; o.vel_x
  0286DA  jsr      $72d8.l                    ; texto_8x8
  0286E0  bra.w    $2732e                     ; kof_mostra_sprite
        ; ...
loc_028700:
  028700  movem.l  d0-d1/a0, -(a7)
  028704  move.w   #$1d, d0
  028708  jsr      $7a98.w                    ; play_sound
  02870C  movem.l  (a7)+, d0-d1/a0
  028710  lea.l    $b4452.l, a0
  028716  move.w   $168(a4), d0
  02871A  lsl.w    #$2, d0
  02871C  movea.l  (a0, d0.w), a0
  028720  move.w   $164(a4), d0
  028724  add.w    d0, d0
  028726  move.w   (a0, d0.w), d0
  02872A  move.w   d0, $e0(a4)                ; o.est0
  02872E  cmpi.w   #$26, $e0(a4)              ; o.est0
  028734  beq.w    $2897c
  028738  movea.l  $c6(a4), a0
  02873C  moveq    #$0, d0
  02873E  moveq    #$0, d1
  028740  move.b   $3(a0), d0
  028744  move.b   $e1(a4), d1                ; o.est1
  028748  cmp.b    $4(a0), d1
  02874C  bne.b    $28750
  02874E  rts      
loc_028750:
  028750  cmp.b    $5(a0), d1
  028754  bne.b    $28758
  028756  rts      
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; motor_02892a
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> motor_028878
        ; ...
loc_02897C:
  02897C  movea.l  $c6(a4), a0
  028980  moveq    #$0, d0
  028982  moveq    #$0, d1
  028984  move.b   $3(a0), d0
  028988  move.b   d0, d1
  02898A  addi.b   #$2, d1
  02898E  move.b   d1, (a0)
  028990  move.b   $170(a4), d0               ; o.cpu
  028994  bset.b   d0, $6be6(a5)
  028998  bset.b   #$7, $ce(a4)
  02899E  move.b   d3, $174(a4)
  0289A2  move.w   #$1e, $d2(a4)              ; o.acao_a
  0289A8  move.l   #$289ae, (a4)              ; -> motor_0289ae
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; motor_02892a
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> motor_028b2a

; ----------------------------------------------------------------------
sorteia_ate:   ; $0296A4
  0296A4  jsr      $33a8.l                    ; random
  0296AA  rol.b    #$1, d0
  0296AC  mulu.w   d1, d0
  0296AE  lsr.w    #$8, d0
  0296B0  rts      

; ----------------------------------------------------------------------
motor_0296d6:   ; $0296D6
  0296D6  swap     d0
  0296D8  lea.l    $3c0000.l, a0
loc_0296DE:
  0296DE  move.w   d2, d3
loc_0296E0:
  0296E0  move.w   #$0, d0
  0296E4  move.l   d0, (a0)
  0296E6  addi.l   #$10000, d0
  0296EC  move.w   #$0, d0
  0296F0  move.l   d0, (a0)
  0296F2  addi.l   #$10000, d0
  0296F8  dbra     d3, $296e0
  0296FC  dbra     d1, $296de
  029700  rts      

; ----------------------------------------------------------------------
motor_029d48:   ; $029D48
  029D48  rts      

; ----------------------------------------------------------------------
motor_029d4a:   ; $029D4A
  029D4A  lea.l    $284a(a5), a0
  029D4E  lea.l    $285b(a5), a1
  029D52  btst.b   #$0, $6c35(a5)
  029D58  bne.b    $29d68
  029D5A  lea.l    $285b(a5), a0
  029D5E  lea.l    $284a(a5), a1
  029D62  move.b   #$1, $170(a4)              ; o.cpu
loc_029D68:
  029D68  move.l   a0, $c6(a4)
  029D6C  move.b   #$3, $3(a1)
  029D72  bra.w    $29332
        ; ...
loc_029332:
  029332  clr.b    $2(a0)
  029336  clr.b    $10(a0)
  02933A  moveq    #$0, d0
  02933C  move.b   $170(a4), d0               ; o.cpu
  029340  addq.b   #$4, d0
  029342  bset.b   d0, $6be7(a5)
  029346  clr.b    (a0)
  029348  clr.b    $3(a0)
  02934C  clr.b    $7(a0)
  029350  clr.b    $8(a0)
  029354  clr.b    $9(a0)
  029358  move.l   #$2935e, (a4)              ; -> motor_02935e

; ----------------------------------------------------------------------
hud_02d914:   ; $02D914
  02D914  lea.l    $3c0002.l, a1
  02D91A  movea.l  $84(a4), a0                ; o.pai
  02D91E  move.w   $30(a4), d3
  02D922  clr.b    d3
  02D924  move.w   #$1, $2(a1)
loc_02D92A:
  02D92A  move.w   d2, d5
  02D92C  move.w   d0, -$2(a1)
loc_02D930:
  02D930  move.w   (a0)+, (a1)
  02D932  move.w   (a0)+, d1
  02D934  add.w    d3, d1
  02D936  move.w   d1, (a1)
  02D938  nop      
  02D93A  dbra     d5, $2d930
  02D93E  addi.w   #$40, d0
  02D942  dbra     d4, $2d92a
  02D946  rts      

; ----------------------------------------------------------------------
motor_02da20:   ; $02DA20
  02DA20  moveq    #$1f, d7
  02DA22  move.l   $2796(a5), d1
  02DA26  moveq    #$0, d0
  02DA28  bclr.b   #$c, d1
loc_02DA2C:
  02DA2C  btst.l   d7, d1
  02DA2E  beq.b    $2da32
  02DA30  addq.w   #$1, d0
loc_02DA32:
  02DA32  dbra     d7, $2da2c
  02DA36  rts      

; ----------------------------------------------------------------------
acha_lutador_do_lado:   ; $02F078
  02F078  lea.l    $100(a5), a0
  02F07C  lea.l    $284a(a5), a1
  02F080  lea.l    $300(a5), a2
  02F084  lea.l    $285b(a5), a3
  02F088  move.w   $6cbe(a5), d0
  02F08C  cmp.w    $6cc0(a5), d0
  02F090  bge.b    $2f096
  02F092  exg.l    a0, a2
  02F094  exg.l    a1, a3
loc_02F096:
  02F096  rts      

; ----------------------------------------------------------------------
lutador_controlado_pela_cpu:   ; $02F098
  02F098  bsr.b    $2f078                     ; acha_lutador_do_lado
  02F09A  moveq    #$0, d0
  02F09C  cmpi.b   #$7, $2849(a5)
  02F0A2  bne.b    $2f0ac
  02F0A4  tst.b    $170(a2)
  02F0A8  bpl.b    $2f0f8
  02F0AA  bra.b    $2f0b4
loc_02F0AC:
  02F0AC  btst.b   #$0, $2849(a5)
  02F0B2  beq.b    $2f0d6
loc_02F0B4:
  02F0B4  cmpi.b   #$c, $1(a3)
  02F0BA  bne.b    $2f0be
  02F0BC  bra.b    $2f0c6
loc_02F0BE:
  02F0BE  cmpi.b   #$d, $1(a3)
  02F0C4  bne.b    $2f0cc
loc_02F0C6:
  02F0C6  move.b   #$3, $3(a3)
loc_02F0CC:
  02F0CC  cmpi.b   #$2, $3(a3)
  02F0D2  bhi.b    $2f0f8
  02F0D4  bra.b    $2f0f6
loc_02F0D6:
  02F0D6  move.b   -$7f25(a5), d1
  02F0DA  addq.b   #$1, d1
  02F0DC  moveq    #$0, d3
  02F0DE  move.b   d1, d3
  02F0E0  add.w    d3, d3
  02F0E2  addq.w   #$1, d3
  02F0E4  cmp.b    $27f1(a5), d3
  02F0E8  bls.b    $2f0f8
  02F0EA  cmp.b    $d(a1), d1
  02F0EE  bls.b    $2f0f8
  02F0F0  cmp.b    $d(a3), d1
  02F0F4  bls.b    $2f0f8
loc_02F0F6:
  02F0F6  moveq    #$ff, d0
loc_02F0F8:
  02F0F8  rts      

; ----------------------------------------------------------------------
motor_02feba:   ; $02FEBA
  02FEBA  moveq    #$0, d1
  02FEBC  lea.l    $100(a5), a0
  02FEC0  move.w   $70(a0), d2
  02FEC4  cmp.w    $158(a0), d2
  02FEC8  bne.b    $2feda
  02FECA  lea.l    $300(a5), a0
  02FECE  move.w   $70(a0), d2
  02FED2  cmp.w    $158(a0), d2
  02FED6  bne.b    $2feda
  02FED8  moveq    #$ff, d1
loc_02FEDA:
  02FEDA  rts      

; ----------------------------------------------------------------------
comum_cria_marcas_cpu:   ; $030822
  030822  btst.b   #$0, $2849(a5)
  030828  beq.b    $30866
  03082A  lea.l    $100(a5), a0
  03082E  move.w   $70(a0), d1
  030832  bsr.w    $30868                     ; comum_cria_marca
  030836  tst.w    d0
  030838  beq.b    $30842
  03083A  subi.w   #$c0, $18(a0)
  030840  bra.b    $30848
loc_030842:
  030842  ori.b    #$4, $2841(a5)
loc_030848:
  030848  lea.l    $300(a5), a0
  03084C  move.w   $70(a0), d1
  030850  bsr.w    $30868                     ; comum_cria_marca
  030854  tst.w    d0
  030856  beq.b    $30860
  030858  addi.w   #$c0, $18(a0)
  03085E  bra.b    $30866
loc_030860:
  030860  ori.b    #$8, $2841(a5)
loc_030866:
  030866  rts      

; ----------------------------------------------------------------------
comum_cria_marca:   ; $030868
  030868  moveq    #$0, d0
  03086A  cmp.w    $158(a0), d1
  03086E  beq.b    $30872
  030870  moveq    #$1, d0
loc_030872:
  030872  rts      

; ----------------------------------------------------------------------
comum_conta_vitorias_seguidas:   ; $0308EC
  0308EC  tst.b    $2840(a5)
  0308F0  bpl.b    $30910
  0308F2  btst.b   #$2, $283f(a5)
  0308F8  beq.b    $3090e
  0308FA  bsr.w    $31b76                     ; comum_quem_venceu
  0308FE  cmpi.b   #$2, d0
  030902  beq.b    $3090e
  030904  subq.b   #$1, $155(a2)
  030908  andi.b   #$3, $155(a2)
loc_03090E:
  03090E  rts      
loc_030910:
  030910  btst.b   #$2, $283f(a5)
  030916  beq.b    $3091a
  030918  rts      
loc_03091A:
  03091A  bsr.w    $31b76                     ; comum_quem_venceu
  03091E  cmpi.b   #$2, d0
  030922  beq.b    $30930
  030924  addq.b   #$1, $155(a0)
  030928  andi.b   #$3, $155(a0)
  03092E  rts      
loc_030930:
  030930  btst.b   #$2, $283f(a5)
  030936  beq.b    $3093a
  030938  rts      
loc_03093A:
  03093A  addq.b   #$1, $255(a5)
  03093E  andi.b   #$3, $255(a5)
  030944  addq.b   #$1, $455(a5)
  030948  andi.b   #$3, $455(a5)
  03094E  rts      

; ----------------------------------------------------------------------
comum_desconta_vitoria:   ; $030950
  030950  bsr.w    $31b76                     ; comum_quem_venceu
  030954  cmpi.b   #$2, d0
  030958  beq.b    $3095e
  03095A  subq.b   #$1, $155(a2)
loc_03095E:
  03095E  rts      

; ----------------------------------------------------------------------
zoom_x_soma:   ; $030E0C
  030E0C  moveq    #$0, d1
  030E0E  move.w   #$0, ccr
  030E12  add.b    d0, $2e(a4)
  030E16  bcs.b    $30e1a
  030E18  rts      
loc_030E1A:
  030E1A  move.b   #$ff, $2e(a4)
  030E20  moveq    #$ff, d1
  030E22  rts      

; ----------------------------------------------------------------------
zoom_y_soma:   ; $030E24
  030E24  moveq    #$0, d1
  030E26  move.w   #$0, ccr
  030E2A  add.b    d0, $2f(a4)
  030E2E  bcs.b    $30e32
  030E30  rts      
loc_030E32:
  030E32  move.b   #$ff, $2f(a4)
  030E38  moveq    #$ff, d1
  030E3A  rts      

; ----------------------------------------------------------------------
zoom_x_subtrai:   ; $030E3C
  030E3C  moveq    #$0, d1
  030E3E  move.w   #$0, ccr
  030E42  sub.b    d0, $2e(a4)
  030E46  bcs.b    $30e4a
  030E48  rts      
loc_030E4A:
  030E4A  clr.b    $2e(a4)
  030E4E  moveq    #$ff, d1
  030E50  rts      

; ----------------------------------------------------------------------
zoom_y_subtrai:   ; $030E52
  030E52  moveq    #$0, d1
  030E54  move.w   #$0, ccr
  030E58  sub.b    d0, $2f(a4)
  030E5C  bcs.b    $30e60
  030E5E  rts      
loc_030E60:
  030E60  clr.b    $2f(a4)
  030E64  moveq    #$ff, d1
  030E66  rts      

; ----------------------------------------------------------------------
letreiro_prepara_sprite:   ; $0316E0
  0316E0  move.l   a4, $84(a1)
  0316E4  move.w   #$ffff, $2e(a1)
  0316EA  move.w   #$fff0, $2c(a1)
  0316F0  move.w   #$28, $70(a1)
  0316F6  move.l   $3084(a5), $18(a1)
  0316FC  move.l   $3094(a5), $1c(a1)
  031702  addi.w   #$53, $1c(a1)
  031708  rts      

; ----------------------------------------------------------------------
comum_quem_venceu:   ; $031B76
  031B76  bsr.w    $2f078                     ; acha_lutador_do_lado
  031B7A  move.w   $6cbe(a5), d0
  031B7E  cmp.w    $6cc0(a5), d0
  031B82  beq.w    $31b9a
  031B86  moveq    #$0, d0
  031B88  tst.w    $6cbe(a5)
  031B8C  bpl.b    $31b90
  031B8E  addq.b   #$1, d0
loc_031B90:
  031B90  tst.w    $6cc0(a5)
  031B94  bpl.b    $31b98
  031B96  addq.b   #$1, d0
loc_031B98:
  031B98  rts      
loc_031B9A:
  031B9A  moveq    #$2, d0
  031B9C  rts      

; ----------------------------------------------------------------------
comum_lado_e_da_cpu:   ; $032EF8
  032EF8  moveq    #$0, d0
  032EFA  move.b   $e7(a0), d0
  032EFE  bpl.b    $32f1e
  032F00  btst.b   #$0, $2849(a5)
  032F06  bne.b    $32f14
  032F08  cmpi.b   #$1, $3(a1)
  032F0E  bcc.b    $32f1e
  032F10  addq.w   #$1, d1
  032F12  rts      
loc_032F14:
  032F14  cmpi.b   #$2, $3(a1)
  032F1A  bcc.b    $32f1e
  032F1C  addq.w   #$1, d1
loc_032F1E:
  032F1E  rts      

; ----------------------------------------------------------------------
comum_lado_do_contador:   ; $033162
  033162  moveq    #$0, d0
  033164  move.b   $170(a4), d0               ; o.cpu
  033168  andi.b   #$1, d0
  03316C  lea.l    $2790(a5), a0
  033170  adda.w   d0, a0
  033172  rts      

; ----------------------------------------------------------------------
comum_nada:   ; $033174
  033174  rts      

; ----------------------------------------------------------------------
comum_marca_bit:   ; $033290
  033290  moveq    #$0, d3
  033292  move.b   d2, d3
  033294  subi.b   #$20, d3
  033298  bpl.b    $332a4
  03329A  move.l   (a1), d3
  03329C  bset.b   d2, d3
  03329E  move.l   d3, (a1)
  0332A0  bra.w    $332ae
loc_0332A4:
  0332A4  move.l   $4(a1), d2
  0332A8  bset.b   d3, d2
  0332AA  move.l   d2, $4(a1)
loc_0332AE:
  0332AE  rts      

; ----------------------------------------------------------------------
comum_conta_bits:   ; $0332B0
  0332B0  moveq    #$0, d0
  0332B2  move.l   $2796(a5), d2
  0332B6  moveq    #$1f, d1
loc_0332B8:
  0332B8  btst.l   d1, d2
  0332BA  beq.w    $332c0
  0332BE  addq.w   #$1, d0
loc_0332C0:
  0332C0  dbra     d1, $332b8
  0332C4  rts      

; ----------------------------------------------------------------------
comum_zera_entrada:   ; $03338E
  03338E  clr.b    (a6)
  033390  clr.b    $1(a6)
  033394  clr.b    $2(a6)
  033398  clr.b    $3(a6)
  03339C  clr.b    $4(a6)
  0333A0  clr.b    $5(a6)
  0333A4  clr.b    $6(a6)
  0333A8  clr.b    $7(a6)
  0333AC  clr.b    $8(a6)
  0333B0  clr.b    (a0)
  0333B2  clr.b    $1(a0)
  0333B6  rts      

; ----------------------------------------------------------------------
comum_confere_memoria:   ; $034B12
  034B12  lea.l    $66ac(a5), a3
  034B16  lea.l    $66b5(a5), a2
  034B1A  lea.l    $27e6(a5), a1
  034B1E  moveq    #$1e, d7
loc_034B20:
  034B20  move.b   (a3)+, d0
  034B22  bmi.b    $34b26
  034B24  move.b   d0, d1
loc_034B26:
  034B26  exg.l    d0, d1
  034B28  dbra     d7, $34b20
  034B2C  tst.b    d1
  034B2E  bne.b    $34b32
  034B30  rts      
loc_034B32:
  034B32  moveq    #$12, d2
loc_034B34:
  034B34  move.b   (a2)+, d0
  034B36  bpl.b    $34b3a
  034B38  move.b   d0, d1
loc_034B3A:
  034B3A  exg.l    d0, d1
  034B3C  dbra     d2, $34b34
  034B40  exg.l    d1, d5
  034B42  moveq    #$4, d3
loc_034B44:
  034B44  move.b   (a1)+, d0
  034B46  beq.b    $34b4a
  034B48  move.b   d0, d1
loc_034B4A:
  034B4A  exg.l    d0, d1
  034B4C  dbra     d3, $34b44
  034B50  cmp.b    d1, d5
  034B52  beq.b    $34b56
  034B54  rts      
loc_034B56:
  034B56  ori.b    #$10, $283e(a5)
  034B5C  move.b   #$ff, $5b98(a5)
  034B62  rts      

; ----------------------------------------------------------------------
paletas_ciclo_inicio:   ; $08DA2E
  08DA2E  move.w   $d4(a4), $d2(a4)           ; o.acao_b, o.acao_a
  08DA34  move.l   #$8da3a, (a4)              ; -> paletas_ciclo

; ----------------------------------------------------------------------
paletas_ciclo:   ; $08DA3A
  08DA3A  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DA3E  bmi.b    $8da42
  08DA40  rts      
loc_08DA42:
  08DA42  moveq    #$0, d1
  08DA44  moveq    #$0, d2
  08DA46  moveq    #$0, d3
  08DA48  move.w   $c2(a4), d1                ; o.acao_e
  08DA4C  move.w   $c4(a4), d2                ; o.timer_c4
  08DA50  move.w   $c6(a4), d3
  08DA54  jsr      $4de0.l                    ; paletas_carrega_seguidas
  08DA5A  addq.w   #$1, $c2(a4)               ; o.acao_e
  08DA5E  move.w   $c8(a4), d0
  08DA62  cmp.w    $c2(a4), d0                ; o.acao_e
  08DA66  bne.b    $8da2e                     ; paletas_ciclo_inicio
  08DA68  movea.l  $84(a4), a0                ; o.pai
  08DA6C  addq.b   #$1, $d1(a0)
  08DA70  jmp      $34a8.l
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
