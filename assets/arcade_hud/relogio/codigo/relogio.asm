; KOF'98 (68000), rotinas de relogio. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
relogio_digitos_pequenos:   ; $02D808
  02D808  move.w   #$a600, d3
  02D80C  move.w   d1, d2
  02D80E  move.w   #$725b, d0
  02D812  swap     d0
  02D814  move.w   d3, d0
  02D816  lsr.b    #$4, d1
  02D818  move.b   d1, d4
  02D81A  move.b   $2d876(pc, d1.w), d1
  02D81E  add.b    d1, d0
  02D820  bsr.w    $2d89c                     ; relogio_digito_2x2
  02D824  cmpi.b   #$6, d4
  02D828  bne.b    $2d832
  02D82A  move.w   #$727c, d0
  02D82E  bsr.w    $2d880                     ; relogio_ponta_do_6
loc_02D832:
  02D832  cmpi.b   #$7, d4
  02D836  bne.b    $2d840
  02D838  move.w   #$725c, d0
  02D83C  bsr.w    $2d88e                     ; relogio_ponta_do_7
loc_02D840:
  02D840  move.w   #$729b, d0
  02D844  swap     d0
  02D846  move.w   d3, d0
  02D848  andi.w   #$f, d2
  02D84C  move.b   d2, d4
  02D84E  move.b   $2d876(pc, d2.w), d2
  02D852  add.b    d2, d0
  02D854  bsr.w    $2d89c                     ; relogio_digito_2x2
  02D858  cmpi.b   #$6, d4
  02D85C  bne.b    $2d866
  02D85E  move.w   #$72bc, d0
  02D862  bsr.w    $2d880                     ; relogio_ponta_do_6
loc_02D866:
  02D866  cmpi.b   #$7, d4
  02D86A  bne.b    $2d874
  02D86C  move.w   #$729c, d0
  02D870  bsr.w    $2d88e                     ; relogio_ponta_do_7
loc_02D874:
  02D874  rts      

; ----------------------------------------------------------------------
relogio_ponta_do_6:   ; $02D880
  02D880  swap     d0
  02D882  move.w   #$a698, d0
  02D886  move.l   d0, $3c0000.l
  02D88C  rts      

; ----------------------------------------------------------------------
relogio_ponta_do_7:   ; $02D88E
  02D88E  swap     d0
  02D890  move.w   #$a699, d0
  02D894  move.l   d0, $3c0000.l
  02D89A  rts      

; ----------------------------------------------------------------------
relogio_digito_2x2:   ; $02D89C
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
relogio_numero_bcd:   ; $0305D0
  0305D0  movem.l  d6, -(a7)
  0305D4  move.w   d7, d1
  0305D6  andi.w   #$f0, d1
  0305DA  lsr.w    #$4, d1
  0305DC  jsr      $76ac.w                    ; fix_numero
  0305E0  swap     d2
  0305E2  move.b   d7, d1
  0305E4  andi.w   #$f, d1
  0305E8  jsr      $76ac.w                    ; fix_numero
  0305EC  movem.l  (a7)+, d6
  0305F0  rts      

; ----------------------------------------------------------------------
relogio_reinicia:   ; $0305F2
  0305F2  move.w   #$725d, d2
  0305F6  move.b   $64fc(a5), d0
  0305FA  lsl.w    #$4, d0
  0305FC  lsl.w    #$8, d0
  0305FE  ori.w    #$327, d0
  030602  swap     d2
  030604  move.w   d0, d2
  030606  move.l   d2, $3c0000.l
  03060C  move.w   #$72bd, d2
  030610  move.b   $64fc(a5), d0
  030614  lsl.w    #$4, d0
  030616  lsl.w    #$8, d0
  030618  ori.w    #$322, d0
  03061C  swap     d2
  03061E  move.w   d0, d2
  030620  move.l   d2, $3c0000.l
  030626  rts      

; ----------------------------------------------------------------------
relogio_conta:   ; $030656
  030656  move.b   $283d(a5), d0
  03065A  bpl.b    $3065e
  03065C  rts      
loc_03065E:
  03065E  btst.b   #$2, $283d(a5)
  030664  bne.b    $30670
  030666  btst.b   #$2, -$8000(a5)
  03066C  beq.b    $30670
  03066E  rts      
loc_030670:
  030670  subq.b   #$1, $283b(a5)
  030674  beq.b    $30678
  030676  rts      
loc_030678:
  030678  btst.b   #$2, $283d(a5)
  03067E  beq.b    $30690
  030680  cmpi.b   #$5, $6cc8(a5)
  030686  beq.b    $30690
  030688  move.w   #$20, d0
  03068C  jsr      $7a98.w                    ; play_sound
loc_030690:
  030690  moveq    #$1, d0
  030692  moveq    #$0, d1
  030694  move.b   $283a(a5), d1
  030698  sbcd.b   d0, d1
  03069A  bmi.b    $306b6
  03069C  move.b   d1, $283a(a5)
  0306A0  move.b   $283c(a5), $283b(a5)
  0306A6  btst.b   #$2, $283d(a5)
  0306AC  beq.b    $306b4
  0306AE  move.b   #$1, $283b(a5)
loc_0306B4:
  0306B4  rts      
loc_0306B6:
  0306B6  ori.b    #$80, $2840(a5)
  0306BC  ori.b    #$3, $2841(a5)
  0306C2  ori.b    #$80, $283d(a5)
  0306C8  clr.b    $283a(a5)
  0306CC  andi.b   #$fd, $2786(a5)
  0306D2  tst.w    $6cc2(a5)
  0306D6  bne.b    $306de
  0306D8  move.w   #$12c, $6cc2(a5)
loc_0306DE:
  0306DE  btst.b   #$2, $283d(a5)
  0306E4  bne.b    $306ee
  0306E6  move.w   #$1b, d0
  0306EA  jsr      $7a98.w                    ; play_sound
loc_0306EE:
  0306EE  rts      

; ----------------------------------------------------------------------
relogio_desenha:   ; $0306F0
  0306F0  tst.b    $6cca(a5)
  0306F4  beq.b    $3073c
  0306F6  tst.b    $6ccf(a5)
  0306FA  bne.b    $30718
  0306FC  move.w   #$7244, d0
  030700  swap     d0
  030702  move.w   #$8c4d, d0
  030706  move.l   d0, $3c0000.l
  03070C  addi.l   #$10010, d0
  030712  move.l   d0, $3c0000.l
loc_030718:
  030718  tst.b    $6cd0(a5)
  03071C  bne.b    $3073a
  03071E  move.w   #$72a4, d0
  030722  swap     d0
  030724  move.w   #$6b4d, d0
  030728  move.l   d0, $3c0000.l
  03072E  addi.l   #$10010, d0
  030734  move.l   d0, $3c0000.l
loc_03073A:
  03073A  rts      
loc_03073C:
  03073C  cmpi.b   #$5, $6cc8(a5)
  030742  beq.w    $307a6
  030746  move.w   #$e800, d3
  03074A  btst.b   #$2, $283d(a5)
  030750  bne.b    $30776
  030752  cmpi.b   #$10, $283a(a5)
  030758  bhi.b    $30776
  03075A  move.b   -$7f71(a5), d0
  03075E  andi.b   #$3, d0
  030762  bne.b    $3076a
  030764  eori.b   #$2, $283d(a5)
loc_03076A:
  03076A  btst.b   #$1, $283d(a5)
  030770  beq.b    $30776
  030772  move.w   #$800, d3
loc_030776:
  030776  move.w   #$7243, d0
  03077A  swap     d0
  03077C  move.w   d3, d0
  03077E  moveq    #$0, d1
  030780  move.b   d2, d1
  030782  lsr.b    #$4, d1
  030784  move.b   $307bc(pc, d1.w), d1
  030788  add.b    d1, d0
  03078A  jsr      $7540.w                    ; fix_digito_2x4
  03078E  move.w   #$7283, d0
  030792  swap     d0
  030794  move.w   d3, d0
  030796  andi.w   #$f, d2
  03079A  move.b   $307c6(pc, d2.w), d2
  03079E  add.b    d2, d0
  0307A0  jsr      $7540.w                    ; fix_digito_2x4
  0307A4  rts      
loc_0307A6:
  0307A6  move.w   #$7243, d2
  0307AA  move.b   #$ff, $64fc(a5)
  0307B0  lea.l    $307d0(pc), a0
  0307B4  nop      
  0307B6  jsr      $72e4.w                    ; fix_texto_com_posicao
  0307BA  rts      
