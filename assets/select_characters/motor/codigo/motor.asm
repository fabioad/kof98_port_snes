; KOF'98 (68000), rotinas de motor. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
motor_001aca:   ; $001ACA
  001ACA  bsr.w    $1afa                      ; motor_001afa
  001ACE  move.w   #$2, d0
  001AD2  move.w   #$0, d1
  001AD6  jsr      $a8682.l                   ; motor_0a8682
  001ADC  bcc.b    $1ae0
  001ADE  rts      
loc_001AE0:
  001AE0  move.w   #$2, d0
  001AE4  move.w   #$40, d1
  001AE8  jsr      $a8682.l                   ; motor_0a8682
  001AEE  bcc.b    $1af2
  001AF0  rts      
loc_001AF2:
  001AF2  move.b   #$2, $5ba4(a5)
  001AF8  rts      

; ----------------------------------------------------------------------
motor_001afa:   ; $001AFA
  001AFA  move.b   $27f2(a5), d0
  001AFE  andi.b   #$3, d0
  001B02  cmpi.b   #$3, d0
  001B06  bne.w    $1b46
  001B0A  move.w   $5af8(a5), d0
  001B0E  cmpi.w   #$99, d0
  001B12  bcs.b    $1b18
  001B14  move.w   #$99, d0
loc_001B18:
  001B18  move.w   #$0, d1
  001B1C  jsr      $a8008.l                   ; motor_0a8008
  001B22  bcc.b    $1b26
  001B24  rts      
loc_001B26:
  001B26  move.w   $5afa(a5), d0
  001B2A  cmpi.w   #$99, d0
  001B2E  bcs.b    $1b34
  001B30  move.w   #$99, d0
loc_001B34:
  001B34  move.w   #$40, d1
  001B38  jsr      $a8008.l                   ; motor_0a8008
  001B3E  bcc.b    $1b42
  001B40  rts      
loc_001B42:
  001B42  bra.w    $1b88
loc_001B46:
  001B46  lea.l    $5af8(a5), a2
  001B4A  btst.b   #$0, d0
  001B4E  bne.b    $1b54
  001B50  lea.l    $5afa(a5), a2
loc_001B54:
  001B54  move.w   (a2), d0
  001B56  cmpi.w   #$99, d0
  001B5A  bcs.b    $1b60
  001B5C  move.w   #$99, d0
loc_001B60:
  001B60  move.w   #$0, d1
  001B64  jsr      $a8008.l                   ; motor_0a8008
  001B6A  bcc.b    $1b6e
  001B6C  rts      
loc_001B6E:
  001B6E  move.w   (a2), d0
  001B70  cmpi.w   #$99, d0
  001B74  bcs.b    $1b7a
  001B76  move.w   #$99, d0
loc_001B7A:
  001B7A  move.w   #$40, d1
  001B7E  jsr      $a8008.l                   ; motor_0a8008
  001B84  bcc.b    $1b88
  001B86  rts      
loc_001B88:
  001B88  rts      

; ----------------------------------------------------------------------
motor_001bc8:   ; $001BC8
  001BC8  move.w   #$0, d1
  001BCC  jsr      $a859a.l                   ; motor_0a859a
  001BD2  move.w   #$0, d1
  001BD6  jsr      $a85d8.l                   ; motor_0a85d8
  001BDC  move.w   #$40, d1
  001BE0  jsr      $a859a.l                   ; motor_0a859a
  001BE6  move.w   #$40, d1
  001BEA  jsr      $a85d8.l                   ; motor_0a85d8
  001BF0  bsr.w    $1afa                      ; motor_001afa
  001BF4  bcc.b    $1bf8
  001BF6  rts      
loc_001BF8:
  001BF8  move.b   #$1, $5ba4(a5)
  001BFE  rts      

; ----------------------------------------------------------------------
motor_001ccc:   ; $001CCC
  001CCC  lea.l    $2790(a5), a0
  001CD0  moveq    #$0, d0
  001CD2  moveq    #$1, d1
  001CD4  move.w   d1, d2
loc_001CD6:
  001CD6  cmpi.b   #$1, (a0)+
  001CDA  bne.b    $1ce2
  001CDC  sub.w    d1, d2
  001CDE  bset.b   d2, d0
  001CE0  moveq    #$1, d2
loc_001CE2:
  001CE2  dbra     d1, $1cd6
  001CE6  rts      

; ----------------------------------------------------------------------
motor_002098:   ; $002098
  002098  cmpi.b   #$6, $2849(a5)
  00209E  beq.b    $20c6
  0020A0  cmpi.b   #$7, $2849(a5)
  0020A6  beq.b    $20c6
  0020A8  andi.b   #$fd, $2788(a5)
  0020AE  cmpi.b   #$6, $2849(a5)
  0020B4  bcs.b    $20ce
  0020B6  cmpi.b   #$7, $2849(a5)
  0020BC  bne.b    $20c6
  0020BE  btst.b   #$0, $6bf2(a5)
  0020C4  beq.b    $20ce
loc_0020C6:
  0020C6  ori.b    #$2, $2788(a5)
  0020CC  bra.b    $20d4
loc_0020CE:
  0020CE  andi.b   #$fe, $2786(a5)
loc_0020D4:
  0020D4  rts      

; ----------------------------------------------------------------------
motor_002cc8:   ; $002CC8
  002CC8  move.w   $5b9a(a5), d0
  002CCC  move.w   $5b9c(a5), d1
  002CD0  jsr      $71e8.l                    ; fix_posicao_para_vram
  002CD6  movea.l  #$a95d2, a0
  002CDC  move.w   #$300, d0
  002CE0  move.l   #$200000, d1
  002CE6  jsr      $70c0.l                    ; fix_escreve_texto
  002CEC  move.w   $5b9e(a5), d0
  002CF0  move.w   $5ba0(a5), d1
  002CF4  jsr      $71e8.l                    ; fix_posicao_para_vram
  002CFA  movea.l  #$a95d2, a0
  002D00  move.w   #$300, d0
  002D04  move.l   #$200000, d1
  002D0A  jsr      $70c0.l                    ; fix_escreve_texto
  002D10  addq.w   #$1, $5b9c(a5)
  002D14  subq.w   #$1, $5ba0(a5)
  002D18  cmpi.w   #$d, $5b9c(a5)
  002D1E  bhi.w    $2d80
  002D22  move.w   $5b9a(a5), d0
  002D26  move.w   $5b9c(a5), d1
  002D2A  jsr      $71e8.l                    ; fix_posicao_para_vram
  002D30  movea.l  #$a95d2, a0
  002D36  move.w   #$300, d0
  002D3A  move.l   #$200000, d1
  002D40  jsr      $70c0.l                    ; fix_escreve_texto
  002D46  move.w   $5b9e(a5), d0
  002D4A  move.w   $5ba0(a5), d1
  002D4E  jsr      $71e8.l                    ; fix_posicao_para_vram
  002D54  movea.l  #$a95d2, a0
  002D5A  move.w   #$300, d0
  002D5E  move.l   #$200000, d1
  002D64  jsr      $70c0.l                    ; fix_escreve_texto
  002D6A  addq.w   #$1, $5b9c(a5)
  002D6E  subq.w   #$1, $5ba0(a5)
  002D72  cmpi.w   #$d, $5b9c(a5)
  002D78  bhi.w    $2d80
  002D7C  moveq    #$0, d0
  002D7E  rts      
loc_002D80:
  002D80  moveq    #$ff, d0
  002D82  rts      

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
motor_00471e:   ; $00471E
  00471E  lsl.w    #$3, d0
  004720  lea.l    $47d8(pc), a0
  004724  adda.w   d0, a0
  004726  move.w   (a0)+, d1
  004728  move.w   (a0)+, d2
  00472A  move.w   (a0)+, d3
  00472C  subq.w   #$1, d3
  00472E  move.w   (a0), $3c0006.l
  004734  bra.w    $4de0                      ; paletas_carrega_seguidas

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
motor_005494:   ; $005494
  005494  movea.l  $5926(a5), a2
  005498  clr.l    $592a(a5)
loc_00549C:
  00549C  tst.w    (a0)
  00549E  bmi.b    $548a
  0054A0  move.w   (a0), (a2)+
  0054A2  addq.l   #$3, a0
  0054A4  addq.l   #$3, a1
  0054A6  moveq    #$e, d6
loc_0054A8:
  0054A8  moveq    #$0, d2
  0054AA  moveq    #$0, d3
  0054AC  moveq    #$0, d4
  0054AE  move.b   (a0)+, d2
  0054B0  move.b   (a0)+, d3
  0054B2  move.b   (a0)+, d4
  0054B4  move.b   (a1)+, $64ad(a5)
  0054B8  move.b   (a1)+, $64ab(a5)
  0054BC  move.b   (a1)+, $64a9(a5)
  0054C0  cmp.w    $64ac(a5), d2
  0054C4  beq.b    $54ee
  0054C6  bhi.b    $54d8
  0054C8  add.w    $5934(a5), d2
  0054CC  cmp.w    $64ac(a5), d2
  0054D0  ble.b    $54e8
  0054D2  move.w   $64ac(a5), d2
  0054D6  bra.b    $54ee
loc_0054D8:
  0054D8  sub.w    $5934(a5), d2
  0054DC  cmp.w    $64ac(a5), d2
  0054E0  bge.b    $54e8
  0054E2  move.w   $64ac(a5), d2
  0054E6  bra.b    $54ee
loc_0054E8:
  0054E8  move.w   #$1, $592c(a5)
loc_0054EE:
  0054EE  cmp.w    $64aa(a5), d3
  0054F2  beq.b    $551c
  0054F4  bhi.b    $5506
  0054F6  add.w    $5932(a5), d3
  0054FA  cmp.w    $64aa(a5), d3
  0054FE  ble.b    $5516
  005500  move.w   $64aa(a5), d3
  005504  bra.b    $551c
loc_005506:
  005506  sub.w    $5932(a5), d3
  00550A  cmp.w    $64aa(a5), d3
  00550E  bge.b    $5516
  005510  move.w   $64aa(a5), d3
  005514  bra.b    $551c
loc_005516:
  005516  move.w   #$1, $592c(a5)
loc_00551C:
  00551C  cmp.w    $64a8(a5), d4
  005520  beq.b    $554a
  005522  bhi.b    $5534
  005524  add.w    $5930(a5), d4
  005528  cmp.w    $64a8(a5), d4
  00552C  ble.b    $5544
  00552E  move.w   $64a8(a5), d4
  005532  bra.b    $554a
loc_005534:
  005534  sub.w    $5930(a5), d4
  005538  cmp.w    $64a8(a5), d4
  00553C  bge.b    $5544
  00553E  move.w   $64a8(a5), d4
  005542  bra.b    $554a
loc_005544:
  005544  move.w   #$1, $592c(a5)
loc_00554A:
  00554A  bsr.w    $50f6                      ; motor_0050f6
  00554E  move.w   d1, (a2)+
  005550  dbra     d6, $54a8
  005554  bra.w    $549c
        ; ...
loc_00548A:
  00548A  move.w   #$ffff, (a2)
  00548E  move.l   a2, $5926(a5)
  005492  rts      

; ----------------------------------------------------------------------
paletas_transicao_prepara:   ; $005714
  005714  movea.l  $a(a4), a0
  005718  movea.l  $e(a4), a1
  00571C  lea.l    $22(a4), a2
  005720  lea.l    $112(a4), a3
loc_005724:
  005724  tst.w    (a0)
  005726  bmi.w    $578c
  00572A  lea.l    $2d77f0.l, a6
  005730  moveq    #$0, d0
  005732  move.w   (a0)+, d0
  005734  lsl.l    #$5, d0
  005736  adda.l   d0, a6
  005738  addq.l   #$2, a6
  00573A  move.w   (a0)+, (a2)
  00573C  move.l   a6, $64a0(a5)
  005740  lea.l    $2d77f0.l, a6
  005746  moveq    #$0, d0
  005748  move.w   (a1)+, d0
  00574A  lsl.l    #$5, d0
  00574C  adda.l   d0, a6
  00574E  move.w   (a6)+, (a3)
  005750  move.l   a6, $64a4(a5)
  005754  addq.l   #$3, a2
  005756  addq.l   #$3, a3
  005758  moveq    #$e, d6
loc_00575A:
  00575A  movea.l  $64a0(a5), a6
  00575E  move.b   (a6), d4
  005760  move.w   (a6)+, d3
  005762  move.l   a6, $64a0(a5)
  005766  bsr.w    $5068                      ; cor_para_rgb
  00576A  move.b   d2, (a2)+
  00576C  move.b   d3, (a2)+
  00576E  move.b   d4, (a2)+
  005770  movea.l  $64a4(a5), a6
  005774  move.b   (a6), d4
  005776  move.w   (a6)+, d3
  005778  move.l   a6, $64a4(a5)
  00577C  bsr.w    $5068                      ; cor_para_rgb
  005780  move.b   d2, (a3)+
  005782  move.b   d3, (a3)+
  005784  move.b   d4, (a3)+
  005786  dbra     d6, $575a
  00578A  bra.b    $5724
loc_00578C:
  00578C  move.w   #$ffff, (a2)
  005790  move.w   #$ffff, (a3)
  005794  rts      

; ----------------------------------------------------------------------
paletas_transicao_soma:   ; $005934
  005934  move.w   $12(a4), $5930(a5)
  00593A  move.w   $14(a4), $5932(a5)
  005940  move.w   $16(a4), $5934(a5)
  005946  bsr.w    $5494                      ; motor_005494
  00594A  move.w   $1a(a4), d0
  00594E  move.w   $1c(a4), d1
  005952  move.w   $1e(a4), d2
  005956  add.w    d0, $12(a4)
  00595A  add.w    d1, $14(a4)
  00595E  add.w    d2, $16(a4)
  005962  rts      

; ----------------------------------------------------------------------
paletas_transicao:   ; $005964
  005964  bsr.w    $5714                      ; paletas_transicao_prepara
  005968  bra.b    $5974
        ; ...
loc_005974:
  005974  lea.l    $22(a4), a0
  005978  lea.l    $112(a4), a1
  00597C  move.l   a0, $a(a4)
  005980  move.l   a1, $e(a4)
  005984  clr.w    $12(a4)
  005988  clr.w    $14(a4)
  00598C  clr.w    $16(a4)
  005990  move.b   $20(a4), $18(a4)           ; o.altura, o.x
  005996  move.l   #$599c, (a4)               ; -> paletas_transicao_passo

; ----------------------------------------------------------------------
paletas_transicao_passo:   ; $00599C
  00599C  subq.b   #$1, $18(a4)               ; o.x
  0059A0  bcc.b    $59be
  0059A2  move.b   $20(a4), $18(a4)           ; o.altura, o.x
  0059A8  movea.l  $a(a4), a0
  0059AC  movea.l  $e(a4), a1
  0059B0  bsr.b    $5934                      ; paletas_transicao_soma
  0059B2  tst.l    $592a(a5)
  0059B6  beq.b    $59c0
  0059B8  subq.b   #$1, $21(a4)
  0059BC  bmi.b    $59c0
loc_0059BE:
  0059BE  rts      
loc_0059C0:
  0059C0  ori.b    #$4, $278a(a5)
  0059C6  move.b   #$ff, $20(a4)              ; o.altura
  0059CC  move.l   #$59d4, (a4)               ; -> paletas_transicao_fim
  0059D2  rts      

; ----------------------------------------------------------------------
paletas_transicao_fim:   ; $0059D4
  0059D4  jmp      $34a8.l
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
brilho_sobe:   ; $005ADC
  005ADC  move.w   $d6(a4), $592e(a5)         ; o.acao_c
  005AE2  movea.l  $c2(a4), a0                ; o.acao_e
  005AE6  bsr.w    $4ff4                      ; paletas_soma_brilho
  005AEA  bra.b    $5b0a
        ; ...
loc_005B0A:
  005B0A  subq.b   #$1, $d9(a4)
  005B0E  bcc.w    $5b42
  005B12  move.b   $d8(a4), $d9(a4)           ; o.acao_d
  005B18  move.w   $d2(a4), d0                ; o.acao_a
  005B1C  add.w    d0, $d6(a4)                ; o.acao_c
  005B20  move.w   $d6(a4), d0                ; o.acao_c
  005B24  cmp.w    $d4(a4), d0                ; o.acao_b
  005B28  ble.b    $5b42
  005B2A  ori.b    #$4, $278a(a5)
  005B30  move.b   #$ff, $d8(a4)              ; o.acao_d
  005B36  move.l   #$5b3e, (a4)               ; -> brilho_sobe_fim
  005B3C  rts      
        ; ...
loc_005B42:
  005B42  rts      

; ----------------------------------------------------------------------
brilho_sobe_fim:   ; $005B3E
  005B3E  jmp      $34a8.w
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
texto_8x16:   ; $007438
  007438  move.b   (a0), d0
  00743A  move.b   d0, -(a7)
  00743C  move.w   (a7)+, d0
  00743E  move.b   $1(a0), d0
  007442  move.w   d0, d2
  007444  addq.l   #$2, a0
  007446  tst.b    $64fc(a5)
  00744A  bmi.b    $745c
  00744C  move.b   $64fc(a5), d1
  007450  andi.w   #$f, d1
  007454  ror.w    #$4, d1
  007456  tst.b    (a0)+
  007458  move.w   d1, d0
  00745A  bra.b    $7468
loc_00745C:
  00745C  move.b   (a0)+, d0
  00745E  andi.w   #$f0, d0
  007462  move.b   d0, -(a7)
  007464  move.w   (a7)+, d0
  007466  clr.b    d0
loc_007468:
  007468  move.w   d2, $64f8(a5)
  00746C  move.w   d0, $64fa(a5)
loc_007470:
  007470  moveq    #$0, d1
  007472  move.b   (a0)+, d1
  007474  cmpi.b   #$d, d1
  007478  bne.b    $748e
  00747A  cmpi.b   #$a, (a0)
  00747E  bne.b    $748e
  007480  tst.b    (a0)+
  007482  move.w   $64f8(a5), d2
  007486  addq.w   #$2, d2
  007488  move.w   $64fa(a5), d0
  00748C  bra.b    $7468
loc_00748E:
  00748E  cmpi.b   #$fe, d1
  007492  beq.b    $7438                      ; texto_8x16
  007494  cmpi.b   #$ff, d1
  007498  beq.b    $74e2
  00749A  or.w     d0, d1
  00749C  swap     d2
  00749E  move.w   d1, d2
  0074A0  ori.w    #$400, d2
  0074A4  move.l   d2, $3c0000.l
  0074AA  addi.l   #$10000, d2
  0074B0  addi.w   #$100, d2
  0074B4  move.l   d2, $3c0000.l
  0074BA  addi.l   #$1f0000, d2
  0074C0  addi.w   #$100, d2
  0074C4  move.l   d2, $3c0000.l
  0074CA  addi.l   #$10000, d2
  0074D0  addi.w   #$100, d2
  0074D4  move.l   d2, $3c0000.l
  0074DA  swap     d2
  0074DC  addi.w   #$1f, d2
  0074E0  bra.b    $7470
loc_0074E2:
  0074E2  addq.w   #$2, $64f8(a5)
  0074E6  rts      

; ----------------------------------------------------------------------
texto_8x16_so_cor:   ; $0075B8
  0075B8  move.b   (a0), d0
  0075BA  move.b   d0, -(a7)
  0075BC  move.w   (a7)+, d0
  0075BE  move.b   $1(a0), d0
  0075C2  move.w   d0, d2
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
  007618  beq.b    $75b8                      ; texto_8x16_so_cor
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
  0119C2  jsr      $296d6.l                   ; planos_apaga_tiles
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
  0119EC  jsr      $2d914.l                   ; cenario_envia_tiles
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
obj_mostra_sprite:   ; $02732E
  02732E  jsr      $5ba6.l                    ; anim_step
  027334  jmp      $600e.w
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
camada_cria:   ; $027338
  027338  movem.l  d1-d5/a2, -(a7)
  02733C  lea.l    $11988.l, a0
  027342  jsr      $7af8.l                    ; plano_cria
  027348  movem.l  (a7)+, d1-d5/a2
  02734C  move.l   a2, $c2(a1)
  027350  move.w   d1, $d2(a1)
  027354  move.w   d2, $d4(a1)
  027358  move.w   d3, $d6(a1)
  02735C  move.w   d4, $d8(a1)
  027360  move.w   d5, $ca(a1)
  027364  rts      

; ----------------------------------------------------------------------
obj_cria:   ; $027366
  027366  move.w   #$5000, d0

; ----------------------------------------------------------------------
obj_cria_com_prioridade:   ; $02736A
  02736A  jsr      $3434.l                    ; spawn_object
  027370  move.w   #$28, $70(a1)
  027376  move.w   #$100, $2c(a1)
  02737C  move.w   #$ffff, $2e(a1)
  027382  move.l   a4, $84(a1)
  027386  rts      

; ----------------------------------------------------------------------
estatistica_modo_7:   ; $027A98
  027A98  move.w   #$7055, d2
  027A9C  tst.b    $170(a4)                   ; o.cpu
  027AA0  beq.b    $27aa6
  027AA2  move.w   #$7375, d2
loc_027AA6:
  027AA6  lea.l    $b3cf4.l, a0
  027AAC  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AB0  move.w   #$70f6, d2
  027AB4  tst.b    $170(a4)                   ; o.cpu
  027AB8  beq.b    $27abe
  027ABA  move.w   #$7416, d2
loc_027ABE:
  027ABE  lea.l    $b3d19.l, a0
  027AC4  btst.b   #$0, $6bf2(a5)
  027ACA  beq.b    $27ad2
  027ACC  lea.l    $b3d23.l, a0
loc_027AD2:
  027AD2  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AD6  move.w   #$7156, d2
  027ADA  tst.b    $170(a4)                   ; o.cpu
  027ADE  beq.b    $27ae4
  027AE0  move.w   #$7476, d2
loc_027AE4:
  027AE4  lea.l    $b3d14.l, a0
  027AEA  btst.b   #$0, $6bf2(a5)
  027AF0  beq.b    $27af8
  027AF2  lea.l    $b3d1e.l, a0
loc_027AF8:
  027AF8  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AFC  bsr.w    $27c18                     ; motor_027c18
  027B00  bsr.w    $27b12                     ; motor_027b12
  027B04  bsr.w    $27b72                     ; motor_027b72
  027B08  bsr.w    $27bd4                     ; motor_027bd4
  027B0C  jmp      $34a8.l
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
motor_027b12:   ; $027B12
  027B12  move.w   #$7058, d2
  027B16  tst.b    $170(a4)                   ; o.cpu
  027B1A  beq.b    $27b20
  027B1C  move.w   #$7378, d2
loc_027B20:
  027B20  lea.l    $b3d04.l, a0
  027B26  jsr      $72e4.w                    ; fix_texto_com_posicao
  027B2A  moveq    #$0, d0
  027B2C  move.b   -$7f64(a5), d0
  027B30  cmpi.b   #$5, $2849(a5)
  027B36  beq.b    $27b3c
  027B38  move.b   -$7f64(a5), d0
loc_027B3C:
  027B3C  lea.l    $b404e.l, a0
  027B42  move.w   #$70b9, d2
  027B46  move.b   #$2, $64fc(a5)
  027B4C  tst.b    $170(a4)                   ; o.cpu
  027B50  beq.b    $27b5c
  027B52  move.w   #$73d9, d2
  027B56  move.b   #$3, $64fc(a5)
loc_027B5C:
  027B5C  add.w    d0, d0
  027B5E  move.w   (a0, d0.w), d0
  027B62  adda.w   d0, a0
  027B64  subq.w   #$2, a0
  027B66  jsr      $72e4.w                    ; fix_texto_com_posicao
  027B6A  move.b   #$ff, $64fc(a5)
  027B70  rts      

; ----------------------------------------------------------------------
motor_027b72:   ; $027B72
  027B72  moveq    #$0, d2
  027B74  move.w   #$70fb, d2
  027B78  tst.b    $170(a4)                   ; o.cpu
  027B7C  beq.b    $27b82
  027B7E  move.w   #$741b, d2
loc_027B82:
  027B82  lea.l    -$7f68(a5), a0
  027B86  moveq    #$2, d7
loc_027B88:
  027B88  move.l   d2, d3
  027B8A  moveq    #$0, d0
  027B8C  move.w   #$2400, d0
  027B90  tst.b    $170(a4)                   ; o.cpu
  027B94  beq.b    $27b9a
  027B96  move.w   #$3400, d0
loc_027B9A:
  027B9A  move.b   (a0)+, d0
  027B9C  swap     d3
  027B9E  or.l     d3, d0
  027BA0  move.l   d0, $3c0000.l
  027BA6  addi.l   #$10100, d0
  027BAC  move.l   d0, $3c0000.l
  027BB2  addi.l   #$1f0100, d0
  027BB8  move.l   d0, $3c0000.l
  027BBE  addi.l   #$10100, d0
  027BC4  move.l   d0, $3c0000.l
  027BCA  addi.w   #$40, d2
  027BCE  dbra     d7, $27b88
  027BD2  rts      

; ----------------------------------------------------------------------
motor_027bd4:   ; $027BD4
  027BD4  moveq    #$0, d2
  027BD6  move.w   #$705b, d2
  027BDA  tst.b    $170(a4)                   ; o.cpu
  027BDE  beq.b    $27be4
  027BE0  move.w   #$737b, d2
loc_027BE4:
  027BE4  lea.l    -$7f63(a5), a0
  027BE8  moveq    #$0, d0
  027BEA  move.b   (a0), d0
  027BEC  add.w    d0, d0
  027BEE  add.w    d0, d0
  027BF0  lea.l    $b4d48.l, a0
  027BF6  movea.l  (a0, d0.w), a0
  027BFA  move.b   #$2, $64fc(a5)
  027C00  tst.b    $170(a4)                   ; o.cpu
  027C04  beq.b    $27c0c
  027C06  move.b   #$3, $64fc(a5)
loc_027C0C:
  027C0C  jsr      $72e4.w                    ; fix_texto_com_posicao
  027C10  move.b   #$ff, $64fc(a5)
  027C16  rts      

; ----------------------------------------------------------------------
motor_027c18:   ; $027C18
  027C18  move.l   -$7f6c(a5), d6
  027C1C  moveq    #$0, d7
loc_027C1E:
  027C1E  subi.l   #$1770, d6
  027C24  bmi.b    $27c30
  027C26  moveq    #$1, d0
  027C28  andi.b   #$e0, ccr
  027C2C  abcd.b   d0, d7
  027C2E  bra.b    $27c1e
loc_027C30:
  027C30  addi.l   #$1770, d6
  027C36  move.w   #$70b6, d2
  027C3A  tst.b    $170(a4)                   ; o.cpu
  027C3E  beq.b    $27c44
  027C40  move.w   #$73d6, d2
loc_027C44:
  027C44  bsr.w    $27c9c                     ; motor_027c9c
  027C48  moveq    #$0, d7
loc_027C4A:
  027C4A  subi.l   #$64, d6
  027C50  bmi.b    $27c5c
  027C52  moveq    #$1, d0
  027C54  andi.b   #$e0, ccr
  027C58  abcd.b   d0, d7
  027C5A  bra.b    $27c4a
loc_027C5C:
  027C5C  addi.l   #$64, d6
  027C62  move.w   #$7116, d2
  027C66  tst.b    $170(a4)                   ; o.cpu
  027C6A  beq.b    $27c70
  027C6C  move.w   #$7436, d2
loc_027C70:
  027C70  bsr.w    $27c9c                     ; motor_027c9c
  027C74  moveq    #$0, d7
loc_027C76:
  027C76  subi.l   #$1, d6
  027C7C  bmi.b    $27c88
  027C7E  moveq    #$1, d0
  027C80  andi.b   #$e0, ccr
  027C84  abcd.b   d0, d7
  027C86  bra.b    $27c76
loc_027C88:
  027C88  move.w   #$7176, d2
  027C8C  tst.b    $170(a4)                   ; o.cpu
  027C90  beq.b    $27c96
  027C92  move.w   #$7496, d2
loc_027C96:
  027C96  bsr.w    $27c9c                     ; motor_027c9c
  027C9A  rts      

; ----------------------------------------------------------------------
motor_027c9c:   ; $027C9C
  027C9C  movem.l  d6, -(a7)
  027CA0  move.w   d2, d0
  027CA2  swap     d0
  027CA4  move.w   #$a300, d0
  027CA8  btst.b   #$0, $6bf2(a5)
  027CAE  beq.b    $27cb4
  027CB0  move.w   #$c300, d0
loc_027CB4:
  027CB4  move.w   d7, d1
  027CB6  move.l   #$200000, d2
  027CBC  jsr      $716a.l                    ; motor_00716a
  027CC2  movem.l  (a7)+, d6
  027CC6  rts      

; ----------------------------------------------------------------------
sorteia_ate:   ; $0296A4
  0296A4  jsr      $33a8.l                    ; random
  0296AA  rol.b    #$1, d0
  0296AC  mulu.w   d1, d0
  0296AE  lsr.w    #$8, d0
  0296B0  rts      

; ----------------------------------------------------------------------
planos_apaga_tiles:   ; $0296D6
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
motor_029ace:   ; $029ACE
  029ACE  btst.b   #$1, $2849(a5)
  029AD4  bne.b    $29ad8
  029AD6  rts      
loc_029AD8:
  029AD8  andi.b   #$c0, $6be7(a5)
  029ADE  rts      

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
  029358  move.l   #$2935e, (a4)              ; -> cpu_escolhe_time

; ----------------------------------------------------------------------
paleta_do_lutador:   ; $029F9E
  029F9E  movea.l  a1, a0
  029FA0  bsr.w    $2cbbe                     ; lutador_versao_orochi
  029FA4  lea.l    $4a1a.l, a0
  029FAA  lsl.w    #$3, d0
  029FAC  lsl.w    #$1, d1
  029FAE  add.w    d1, d0
  029FB0  move.w   (a0, d0.w), d0
  029FB4  rts      

; ----------------------------------------------------------------------
tempo_desenha:   ; $02D808
  02D808  move.w   #$a600, d3
  02D80C  move.w   d1, d2
  02D80E  move.w   #$725b, d0
  02D812  swap     d0
  02D814  move.w   d3, d0
  02D816  lsr.b    #$4, d1
  02D818  move.b   d1, d4
  02D81A  move.b   $2d876(pc, d1.w), d1
  02D81E  add.b    d1, d0
  02D820  bsr.w    $2d89c                     ; tempo_desenha_digito
  02D824  cmpi.b   #$6, d4
  02D828  bne.b    $2d832
  02D82A  move.w   #$727c, d0
  02D82E  bsr.w    $2d880                     ; tempo_ajuste_do_6
loc_02D832:
  02D832  cmpi.b   #$7, d4
  02D836  bne.b    $2d840
  02D838  move.w   #$725c, d0
  02D83C  bsr.w    $2d88e                     ; tempo_ajuste_do_7
loc_02D840:
  02D840  move.w   #$729b, d0
  02D844  swap     d0
  02D846  move.w   d3, d0
  02D848  andi.w   #$f, d2
  02D84C  move.b   d2, d4
  02D84E  move.b   $2d876(pc, d2.w), d2
  02D852  add.b    d2, d0
  02D854  bsr.w    $2d89c                     ; tempo_desenha_digito
  02D858  cmpi.b   #$6, d4
  02D85C  bne.b    $2d866
  02D85E  move.w   #$72bc, d0
  02D862  bsr.w    $2d880                     ; tempo_ajuste_do_6
loc_02D866:
  02D866  cmpi.b   #$7, d4
  02D86A  bne.b    $2d874
  02D86C  move.w   #$729c, d0
  02D870  bsr.w    $2d88e                     ; tempo_ajuste_do_7
loc_02D874:
  02D874  rts      

; ----------------------------------------------------------------------
tempo_ajuste_do_6:   ; $02D880
  02D880  swap     d0
  02D882  move.w   #$a698, d0
  02D886  move.l   d0, $3c0000.l
  02D88C  rts      

; ----------------------------------------------------------------------
tempo_ajuste_do_7:   ; $02D88E
  02D88E  swap     d0
  02D890  move.w   #$a699, d0
  02D894  move.l   d0, $3c0000.l
  02D89A  rts      

; ----------------------------------------------------------------------
tempo_desenha_digito:   ; $02D89C
  02D89C  move.l   d0, $3c0000.l
  02D8A2  addi.l   #$200000, d0
  02D8A8  addq.w   #$1, d0
  02D8AA  move.l   d0, $3c0000.l
  02D8B0  addi.l   #$10000, d0
  02D8B6  addi.w   #$10, d0
  02D8BA  cmpi.b   #$6, d4
  02D8BE  beq.b    $2d8c6
  02D8C0  move.l   d0, $3c0000.l
loc_02D8C6:
  02D8C6  subi.l   #$200000, d0
  02D8CC  subq.w   #$1, d0
  02D8CE  cmpi.b   #$7, d4
  02D8D2  beq.b    $2d8da
  02D8D4  move.l   d0, $3c0000.l
loc_02D8DA:
  02D8DA  rts      

; ----------------------------------------------------------------------
cenario_envia_tiles:   ; $02D914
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
cenario_troca_tiles:   ; $02D948
  02D948  move.w   #$3ec0, d0
  02D94C  moveq    #$6, d4
  02D94E  moveq    #$4, d2
  02D950  lea.l    $3c0002.l, a1
  02D956  movea.l  $3238(a5), a0
  02D95A  move.w   $31e4(a5), d3
  02D95E  clr.b    d3
  02D960  move.w   #$1, $2(a1)
loc_02D966:
  02D966  move.w   d2, d5
  02D968  move.w   d0, -$2(a1)
loc_02D96C:
  02D96C  move.w   (a0)+, (a1)
  02D96E  move.w   (a0)+, d1
  02D970  add.w    d3, d1
  02D972  move.w   d1, (a1)
  02D974  nop      
  02D976  dbra     d5, $2d96c
  02D97A  addi.w   #$40, d0
  02D97E  dbra     d4, $2d966
  02D982  rts      

; ----------------------------------------------------------------------
tela_zera_1:   ; $02D984
  02D984  move.w   #$2840, $3070(a5)
  02D98A  move.w   #$3d80, $3072(a5)
  02D990  move.w   #$55, $3074(a5)
  02D996  move.w   #$1e40, $307a(a5)
  02D99C  move.w   #$20c0, $307c(a5)
  02D9A2  move.w   #$a, $307e(a5)
  02D9A8  bra.b    $2d9ce
        ; ...
loc_02D9CE:
  02D9CE  move.b   #$3, $2789(a5)
  02D9D4  clr.w    $5930(a5)
  02D9D8  clr.w    $5932(a5)
  02D9DC  clr.w    $5934(a5)
  02D9E0  moveq    #$5, d0
  02D9E2  jsr      $471e.l                    ; motor_00471e
  02D9E8  clr.l    $5c2(a5)
  02D9EC  clr.l    $5c6(a5)
  02D9F0  clr.l    $5ca(a5)
  02D9F4  clr.l    $5ce(a5)
  02D9F8  clr.l    $5d2(a5)
  02D9FC  clr.l    $5d6(a5)
  02DA00  clr.w    $3084(a5)
  02DA04  clr.w    $3094(a5)
  02DA08  move.w   #$ff00, $30a4(a5)
  02DA0E  move.w   #$ff00, $30ac(a5)
  02DA14  andi.b   #$fd, $278a(a5)
  02DA1A  clr.w    $5936(a5)
  02DA1E  rts      

; ----------------------------------------------------------------------
tela_zera_2:   ; $02D9AA
  02D9AA  move.w   #$3240, $3070(a5)
  02D9B0  move.w   #$43c0, $3072(a5)
  02D9B6  move.w   #$46, $3074(a5)
  02D9BC  move.w   #$1e40, $307a(a5)
  02D9C2  move.w   #$2340, $307c(a5)
  02D9C8  move.w   #$14, $307e(a5)
  02D9CE  move.b   #$3, $2789(a5)
  02D9D4  clr.w    $5930(a5)
  02D9D8  clr.w    $5932(a5)
  02D9DC  clr.w    $5934(a5)
  02D9E0  moveq    #$5, d0
  02D9E2  jsr      $471e.l                    ; motor_00471e
  02D9E8  clr.l    $5c2(a5)
  02D9EC  clr.l    $5c6(a5)
  02D9F0  clr.l    $5ca(a5)
  02D9F4  clr.l    $5ce(a5)
  02D9F8  clr.l    $5d2(a5)
  02D9FC  clr.l    $5d6(a5)
  02DA00  clr.w    $3084(a5)
  02DA04  clr.w    $3094(a5)
  02DA08  move.w   #$ff00, $30a4(a5)
  02DA0E  move.w   #$ff00, $30ac(a5)
  02DA14  andi.b   #$fd, $278a(a5)
  02DA1A  clr.w    $5936(a5)
  02DA1E  rts      

; ----------------------------------------------------------------------
times_vencidos_conta:   ; $02DA20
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
lados_escolha_zera:   ; $02DA38
  02DA38  jsr      $1ccc.l                    ; motor_001ccc
  02DA3E  not.b    d0
  02DA40  and.b    d0, $6be7(a5)
  02DA44  rol.b    #$2, d0
  02DA46  and.b    d0, $6be7(a5)
  02DA4A  rol.b    #$2, d0
  02DA4C  and.b    d0, $6be7(a5)
  02DA50  rts      

; ----------------------------------------------------------------------
cor_do_outro_lado:   ; $02DA96
  02DA96  moveq    #$0, d0
  02DA98  moveq    #$0, d2
  02DA9A  moveq    #$0, d4
  02DA9C  move.b   (a6), d0
  02DA9E  move.b   $2(a0), d1
  02DAA2  move.b   $170(a4), d5               ; o.cpu
  02DAA6  andi.w   #$1, d5
  02DAAA  eori.b   #$1, d5
  02DAAE  lea.l    $4(a1), a3
  02DAB2  moveq    #$0, d7
  02DAB4  move.b   $3(a1), d7
  02DAB8  subq.w   #$1, d7
  02DABA  bmi.w    $2db52
  02DABE  btst.b   #$0, $2849(a5)
  02DAC4  bne.b    $2dac8
  02DAC6  moveq    #$0, d7
loc_02DAC8:
  02DAC8  cmp.b    (a3)+, d0
  02DACA  beq.w    $2dad8
loc_02DACE:
  02DACE  addq.b   #$1, d4
  02DAD0  dbra     d7, $2dac8
  02DAD4  bra.w    $2db52
loc_02DAD8:
  02DAD8  btst.l   d5, $27f2(a5)
  02DADC  bne.w    $2db04
  02DAE0  movem.l  d0/a0, -(a7)
  02DAE4  move.b   $3(a6), d0
  02DAE8  andi.w   #$ff, d0
  02DAEC  lea.l    $2db6e(pc), a0
  02DAF0  nop      
  02DAF2  move.b   (a0, d0.w), d0
  02DAF6  eori.b   #$1, d0
  02DAFA  move.b   d0, $2(a3)
  02DAFE  movem.l  (a7)+, d0/a0
  02DB02  bra.b    $2dace
loc_02DB04:
  02DB04  move.b   $2(a3), d2
  02DB08  andi.w   #$ff, d2
  02DB0C  lea.l    $2db6e(pc), a2
  02DB10  nop      
  02DB12  move.b   (a2, d2.w), d2
  02DB16  cmp.b    $2(a1), d1
  02DB1A  bne.b    $2db58
  02DB1C  subi.b   #$15, d0
  02DB20  cmpi.b   #$2, d0
  02DB24  bhi.b    $2db4c
  02DB26  cmpi.b   #$3, $27f2(a5)
  02DB2C  beq.b    $2db4c
  02DB2E  btst.l   d3, $10(a0)
  02DB32  beq.b    $2db40
  02DB34  btst.l   d4, $10(a1)
  02DB38  bne.b    $2db4c
  02DB3A  move.b   $3(a6), d2
  02DB3E  bra.b    $2db60
loc_02DB40:
  02DB40  btst.l   d4, $10(a1)
  02DB44  beq.b    $2db4c
  02DB46  move.b   $3(a6), d2
  02DB4A  bra.b    $2db60
loc_02DB4C:
  02DB4C  eori.b   #$1, d2
  02DB50  bra.b    $2db60
loc_02DB52:
  02DB52  lea.l    $2db6e(pc), a2
  02DB56  nop      
loc_02DB58:
  02DB58  move.b   $3(a6), d2
  02DB5C  move.b   (a2, d2.w), d2
loc_02DB60:
  02DB60  tst.b    $2(a0)
  02DB64  beq.b    $2db68
  02DB66  addq.b   #$2, d2
loc_02DB68:
  02DB68  move.b   d2, $3(a6)
  02DB6C  rts      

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
texto_apaga:   ; $0826AE
  0826AE  swap     d0
  0826B0  ori.w    #$320, d0
  0826B4  move.l   d0, d1
  0826B6  lea.l    $3c0000.l, a0
  0826BC  move.w   d3, d7
loc_0826BE:
  0826BE  move.l   d1, d0
  0826C0  move.w   d2, d6
loc_0826C2:
  0826C2  move.l   d0, (a0)
  0826C4  addi.l   #$200000, d0
  0826CA  dbra     d6, $826c2
  0826CE  addi.l   #$10000, d1
  0826D4  dbra     d7, $826be
  0826D8  rts      

; ----------------------------------------------------------------------
motor_0a8008:   ; $0A8008
  0A8008  movem.l  d2/d4/a0, -(a7)
  0A800C  tst.l    $10fe70.l
  0A8012  beq.b    $a8000
  0A8014  movea.l  $10fe70.l, a0
  0A801A  btst.b   #$0, (a0)
  0A801E  bne.b    $a8000
  0A8020  andi.w   #$ff, d0
  0A8024  move.b   d0, d4
  0A8026  swap     d4
  0A8028  move.b   d0, d4
  0A802A  andi.b   #$f, d0
  0A802E  or.b     d1, d0
  0A8030  andi.b   #$f0, d4
  0A8034  beq.b    $a8048
  0A8036  swap     d4
  0A8038  lsl.w    #$8, d1
  0A803A  andi.w   #$f0, d4
  0A803E  lsl.w    #$4, d4
  0A8040  or.w     d1, d4
  0A8042  addi.w   #$2000, d4
  0A8046  bra.b    $a8050
loc_0A8048:
  0A8048  lsl.w    #$8, d1
  0A804A  move.w   #$3f00, d4
  0A804E  add.w    d1, d4
loc_0A8050:
  0A8050  or.w     d4, d0
  0A8052  swap     d0
  0A8054  move.w   #$8002, d0
  0A8058  swap     d0
  0A805A  bsr.w    $a80d2                     ; motor_0a80d2
  0A805E  move.w   #$0, ccr
loc_0A8062:
  0A8062  movem.l  (a7)+, d2/d4/a0
  0A8066  rts      
        ; ...
loc_0A8000:
  0A8000  move.w   #$1, ccr
  0A8004  bra.w    $a8062

; ----------------------------------------------------------------------
motor_0a80d2:   ; $0A80D2
  0A80D2  movem.l  d1/d4/d7/a3-a4, -(a7)
  0A80D6  movea.l  $10fe70.l, a4
  0A80DC  move.b   $2(a4), d1
  0A80E0  sub.b    $3(a4), d1
  0A80E4  bpl.b    $a80e8
  0A80E6  neg.b    d1
loc_0A80E8:
  0A80E8  move.b   $1(a4), d4
  0A80EC  sub.b    d1, d4
  0A80EE  move.l   d0, d7
  0A80F0  swap     d7
  0A80F2  andi.w   #$ff, d7
  0A80F6  cmp.b    d4, d7
  0A80F8  bhi.w    $a8136
  0A80FC  lea.l    $38(a4), a3
  0A8100  move.b   $1(a4), d1
  0A8104  subq.b   #$1, d1
  0A8106  moveq    #$0, d4
  0A8108  move.b   $2(a4), d4
  0A810C  subq.b   #$1, d7
  0A810E  tst.l    d0
  0A8110  bpl.b    $a8122
loc_0A8112:
  0A8112  move.b   d0, (a3, d4.w)
  0A8116  addq.b   #$1, d4
  0A8118  and.b    d1, d4
  0A811A  subq.b   #$1, d7
  0A811C  bmi.b    $a812e
  0A811E  lsr.w    #$8, d0
  0A8120  bra.b    $a8112
loc_0A8122:
  0A8122  move.b   (a0)+, (a3, d4.w)
  0A8126  addq.b   #$1, d4
  0A8128  and.b    d1, d4
  0A812A  dbra     d7, $a8122
loc_0A812E:
  0A812E  move.b   d4, $2(a4)
  0A8132  bset.b   #$7, (a4)
loc_0A8136:
  0A8136  movem.l  (a7)+, d1/d4/d7/a3-a4
  0A813A  rts      

; ----------------------------------------------------------------------
motor_0a859a:   ; $0A859A
  0A859A  movem.l  d2/a0, -(a7)
  0A859E  move.l   $10fe70.l, d2
  0A85A4  beq.b    $a85d2
  0A85A6  movea.l  d2, a0
  0A85A8  btst.b   #$0, (a0)
  0A85AC  bne.b    $a85d2
  0A85AE  moveq    #$0, d2
  0A85B0  move.w   #$10, d2
  0A85B4  tst.w    d1
  0A85B6  beq.b    $a85c0
  0A85B8  moveq    #$1, d2
  0A85BA  swap     d2
  0A85BC  move.w   #$24, d2
loc_0A85C0:
  0A85C0  swap     d2
  0A85C2  bclr.b   #$0, $8(a0, d2.w)
  0A85C8  beq.b    $a85d2
  0A85CA  swap     d2
  0A85CC  andi.b   #$fc, (a0, d2.w)
loc_0A85D2:
  0A85D2  movem.l  (a7)+, d2/a0
  0A85D6  rts      

; ----------------------------------------------------------------------
motor_0a85d8:   ; $0A85D8
  0A85D8  movem.l  d0/a0, -(a7)
  0A85DC  move.l   $10fe70.l, d0
  0A85E2  beq.b    $a8610
  0A85E4  movea.l  d0, a0
  0A85E6  btst.b   #$0, (a0)
  0A85EA  bne.b    $a8610
  0A85EC  movem.w  d2, -(a7)
  0A85F0  move.w   #$10, d0
  0A85F4  sub.w    d2, d2
  0A85F6  tst.w    d1
  0A85F8  beq.b    $a8600
  0A85FA  move.w   #$24, d0
  0A85FE  addq.w   #$1, d2
loc_0A8600:
  0A8600  bclr.b   #$2, (a0, d0.w)
  0A8606  bclr.b   #$2, $8(a0, d2.w)
  0A860C  movem.w  (a7)+, d2
loc_0A8610:
  0A8610  movem.l  (a7)+, d0/a0
  0A8614  rts      

; ----------------------------------------------------------------------
motor_0a8682:   ; $0A8682
  0A8682  movem.l  d2-d3/d7/a0-a1/a4, -(a7)
  0A8686  clr.w    d3
  0A8688  move.l   $10fe70.l, d7
  0A868E  beq.w    $a86fa
  0A8692  movea.l  d7, a0
  0A8694  btst.b   #$0, (a0)
  0A8698  bne.b    $a86fa
  0A869A  move.w   #$10, d7
  0A869E  moveq    #$0, d2
  0A86A0  tst.w    d1
  0A86A2  beq.b    $a86aa
  0A86A4  move.w   #$24, d7
  0A86A8  addq.b   #$1, d2
loc_0A86AA:
  0A86AA  movea.l  a0, a4
  0A86AC  adda.w   d7, a4
  0A86AE  tst.b    d3
  0A86B0  beq.b    $a86d2
  0A86B2  moveq    #$0, d7
  0A86B4  bclr.b   #$0, $8(a0, d2.w)
  0A86BA  beq.w    $a86fa
  0A86BE  andi.b   #$fc, (a4)
  0A86C2  tst.b    d0
  0A86C4  beq.b    $a86cc
  0A86C6  bset.b   #$1, (a4)
  0A86CA  bra.b    $a86f2
loc_0A86CC:
  0A86CC  bset.b   #$0, (a4)
  0A86D0  bra.b    $a86f2
loc_0A86D2:
  0A86D2  bset.b   #$0, $8(a0, d2.w)
  0A86D8  andi.b   #$fc, (a4)
  0A86DC  clr.b    $e(a4)
  0A86E0  move.b   d0, $c(a4)
  0A86E4  lea.l    $a88fc.l, a1
  0A86EA  adda.w   d0, a1
  0A86EC  move.b   (a1), $d(a4)
  0A86F0  moveq    #$0, d7
loc_0A86F2:
  0A86F2  move.w   d7, ccr
  0A86F4  movem.l  (a7)+, d2-d3/d7/a0-a1/a4
  0A86F8  rts      
loc_0A86FA:
  0A86FA  moveq    #$1, d7
  0A86FC  bra.b    $a86f2
