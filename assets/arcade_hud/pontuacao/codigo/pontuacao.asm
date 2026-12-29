; KOF'98 (68000), rotinas de pontuacao. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
creditos_atualiza:   ; $009858
  009858  lea.l    $2816(a5), a1
  00985C  move.w   #$707d, d2
  009860  swap     d2
  009862  tst.b    $10fd82.l
  009868  beq.w    $98a4
  00986C  cmpi.b   #$1, $10fd8f.l
  009874  beq.w    $9888
  009878  cmpi.b   #$3, $10fd8f.l
  009880  beq.w    $9888
  009884  bra.w    $9900
loc_009888:
  009888  lea.l    $10fe00.l, a1
  00988E  tst.w    $10fe80.l
  009894  bne.b    $989c
  009896  lea.l    $d00034.l, a1
loc_00989C:
  00989C  cmpi.b   #$1, $66c4(a5)
  0098A2  bne.b    $98aa
loc_0098A4:
  0098A4  bsr.w    $98b0                      ; creditos_desenha
  0098A8  addq.l   #$1, a1
loc_0098AA:
  0098AA  move.w   #$73bd, d2
  0098AE  swap     d2
        ; ...
loc_009900:
  009900  rts      

; ----------------------------------------------------------------------
creditos_desenha:   ; $0098B0
  0098B0  lea.l    $990e(pc), a2
  0098B4  move.b   (a1), d0
  0098B6  cmpi.b   #$2, d0
  0098BA  bcc.b    $98c0
  0098BC  lea.l    $9902(pc), a2
loc_0098C0:
  0098C0  moveq    #$5, d7
loc_0098C2:
  0098C2  move.w   (a2)+, d2
  0098C4  move.l   d2, $3c0000.l
  0098CA  addi.l   #$200000, d2
  0098D0  dbra     d7, $98c2
  0098D4  move.b   (a1), d0
  0098D6  andi.w   #$ff, d0
  0098DA  move.w   d0, d1
  0098DC  lsr.w    #$4, d1
  0098DE  addi.w   #$3f0, d1
  0098E2  move.w   d1, d2
  0098E4  move.l   d2, $3c0000.l
  0098EA  addi.l   #$200000, d2
  0098F0  andi.w   #$f, d0
  0098F4  addi.w   #$3f0, d0
  0098F8  move.w   d0, d2
  0098FA  move.l   d2, $3c0000.l
  009900  rts      

; ----------------------------------------------------------------------
pontuacao_atualiza:   ; $033F3C
  033F3C  bsr.w    $34170                     ; marcas_de_vitoria
  033F40  cmpi.b   #$3, $27f2(a5)
  033F46  beq.w    $3409c
  033F4A  cmpi.b   #$7, $2849(a5)
  033F50  bne.b    $33f5a
  033F52  bsr.w    $33fe8                     ; pontos_ou_challenger
  033F56  bra.w    $34294                     ; vida_barra
loc_033F5A:
  033F5A  cmpi.b   #$6, $2849(a5)
  033F60  beq.w    $34294                     ; vida_barra
  033F64  move.l   $fc(a4), d0
  033F68  cmp.l    $100(a4), d0
  033F6C  beq.w    $34294                     ; vida_barra
  033F70  move.l   d0, $100(a4)
  033F74  tst.b    $170(a4)                   ; o.cpu
  033F78  bmi.b    $33fb8
  033F7A  btst.b   #$0, $170(a4)              ; o.cpu
  033F80  bne.b    $33f9e
  033F82  move.w   #$70a3, d2
  033F86  move.b   #$2, $64fc(a5)
  033F8C  lea.l    $b4dfa.l, a0
  033F92  jsr      $72e4.w                    ; fix_texto_com_posicao
  033F96  move.b   #$ff, $64fc(a5)
  033F9C  bra.b    $33fb8
loc_033F9E:
  033F9E  move.w   #$72e3, d2
  033FA2  lea.l    $b4e0b.l, a0
  033FA8  move.b   #$3, $64fc(a5)
  033FAE  jsr      $72e4.w                    ; fix_texto_com_posicao
  033FB2  move.b   #$ff, $64fc(a5)
loc_033FB8:
  033FB8  move.l   $100(a4), d0
  033FBC  movea.w  #$7143, a0
  033FC0  move.w   #$2300, $64fa(a5)
  033FC6  btst.b   #$0, $170(a4)              ; o.cpu
  033FCC  beq.b    $33fd8
  033FCE  movea.w  #$7383, a0
  033FD2  move.w   #$3300, $64fa(a5)
loc_033FD8:
  033FD8  tst.b    $170(a4)                   ; o.cpu
  033FDC  bmi.w    $34294                     ; vida_barra
  033FE0  jsr      $6ec6.w                    ; motor_006ec6
  033FE4  bra.w    $34294                     ; vida_barra
        ; ...
loc_03409C:
  03409C  move.w   $10a(a4), d7
  0340A0  cmp.w    $10c(a4), d7
  0340A4  beq.w    $34294                     ; vida_barra
  0340A8  move.w   d7, $10c(a4)
  0340AC  btst.b   #$0, $170(a4)              ; o.cpu
  0340B2  bne.b    $340fe
  0340B4  move.w   #$70a3, d2
  0340B8  move.b   #$2, $64fc(a5)
  0340BE  tst.w    d7
  0340C0  beq.b    $340f4
  0340C2  lea.l    $34161(pc), a0
  0340C6  jsr      $72e4.w                    ; fix_texto_com_posicao
  0340CA  move.w   d7, d1
  0340CC  andi.w   #$f00, d1
  0340D0  beq.b    $340da
  0340D2  lsr.w    #$8, d1
  0340D4  jsr      $76ac.w                    ; fix_numero
  0340D8  swap     d2
loc_0340DA:
  0340DA  move.b   d7, d1
  0340DC  andi.w   #$f0, d1
  0340E0  lsr.w    #$4, d1
  0340E2  jsr      $76ac.w                    ; fix_numero
  0340E6  swap     d2
  0340E8  move.b   d7, d1
  0340EA  andi.w   #$f, d1
  0340EE  jsr      $76ac.w                    ; fix_numero
  0340F2  bra.b    $34146
loc_0340F4:
  0340F4  lea.l    $34150(pc), a0
  0340F8  jsr      $72e4.w                    ; fix_texto_com_posicao
  0340FC  bra.b    $34146
loc_0340FE:
  0340FE  move.w   #$72c3, d2
  034102  move.b   #$3, $64fc(a5)
  034108  tst.w    d7
  03410A  beq.b    $3413e
  03410C  lea.l    $34161(pc), a0
  034110  jsr      $72e4.w                    ; fix_texto_com_posicao
  034114  move.w   d7, d1
  034116  andi.w   #$f00, d1
  03411A  beq.b    $34124
  03411C  lsr.w    #$8, d1
  03411E  jsr      $76ac.w                    ; fix_numero
  034122  swap     d2
loc_034124:
  034124  move.b   d7, d1
  034126  andi.w   #$f0, d1
  03412A  lsr.w    #$4, d1
  03412C  jsr      $76ac.w                    ; fix_numero
  034130  swap     d2
  034132  move.b   d7, d1
  034134  andi.w   #$f, d1
  034138  jsr      $76ac.w                    ; fix_numero
  03413C  bra.b    $34146
loc_03413E:
  03413E  lea.l    $34150(pc), a0
  034142  jsr      $72e4.w                    ; fix_texto_com_posicao
loc_034146:
  034146  move.b   #$ff, $64fc(a5)
  03414C  bra.w    $34294                     ; vida_barra

; ----------------------------------------------------------------------
pontos_ou_challenger:   ; $033FE8
  033FE8  btst.b   #$0, $170(a4)              ; o.cpu
  033FEE  bne.b    $3400c
  033FF0  tst.b    $170(a4)                   ; o.cpu
  033FF4  bmi.b    $34026
  033FF6  move.w   #$70a3, d2
  033FFA  move.b   #$2, $64fc(a5)
  034000  lea.l    $b4e1c.l, a0
  034006  jsr      $72e4.w                    ; fix_texto_com_posicao
  03400A  bra.b    $34026
loc_03400C:
  03400C  tst.b    $170(a4)                   ; o.cpu
  034010  bmi.b    $34026
  034012  move.w   #$72c3, d2
  034016  move.b   #$3, $64fc(a5)
  03401C  lea.l    $b4e2d.l, a0
  034022  jsr      $72e4.w                    ; fix_texto_com_posicao
loc_034026:
  034026  move.b   $6c3f(a5), d0
  03402A  cmp.b    $6c40(a5), d0
  03402E  beq.w    $3407c
  034032  move.b   d0, $6c40(a5)
  034036  tst.b    $270(a5)
  03403A  bpl.b    $3405a
  03403C  move.w   #$70a3, d2
  034040  move.b   #$2, $64fc(a5)
  034046  lea.l    $b4e3e.l, a0
  03404C  jsr      $72e4.w                    ; fix_texto_com_posicao
  034050  move.w   #$71c3, d2
  034054  bsr.w    $3407e                     ; pontos_numero
  034058  bra.b    $3407c
loc_03405A:
  03405A  move.w   #$72e3, d2
  03405E  lea.l    $b4e4e.l, a0
  034064  move.b   #$3, $64fc(a5)
  03406A  jsr      $72e4.w                    ; fix_texto_com_posicao
  03406E  move.w   #$7423, d2
  034072  bsr.w    $3407e                     ; pontos_numero
  034076  move.b   #$ff, $64fc(a5)
loc_03407C:
  03407C  rts      

; ----------------------------------------------------------------------
pontos_numero:   ; $03407E
  03407E  move.b   $6c40(a5), d7
  034082  move.b   d7, d1
  034084  andi.w   #$f0, d1
  034088  lsr.w    #$4, d1
  03408A  jsr      $76ac.w                    ; fix_numero
  03408E  swap     d2
  034090  move.b   d7, d1
  034092  andi.w   #$f, d1
  034096  jsr      $76ac.w                    ; fix_numero
  03409A  rts      

; ----------------------------------------------------------------------
marcas_de_vitoria:   ; $034170
  034170  btst.b   #$0, $2849(a5)
  034176  beq.b    $3417a
  034178  rts      
loc_03417A:
  03417A  cmpi.b   #$6, $2849(a5)
  034180  bne.b    $34184
  034182  rts      
loc_034184:
  034184  move.w   #$7068, d0
  034188  btst.b   #$0, $170(a4)              ; o.cpu
  03418E  beq.b    $34194
  034190  move.w   #$7468, d0
loc_034194:
  034194  swap     d0
  034196  move.w   #$13bc, d0
  03419A  move.l   d0, $3c0000.l
  0341A0  addi.l   #$200010, d0
  0341A6  move.l   d0, $3c0000.l
  0341AC  moveq    #$0, d6
  0341AE  add.b    -$7f25(a5), d6
  0341B2  move.w   #$70a8, d1
  0341B6  btst.b   #$0, $170(a4)              ; o.cpu
  0341BC  beq.b    $341d0
  0341BE  moveq    #$0, d0
  0341C0  move.b   -$7f25(a5), d0
  0341C4  add.w    d0, d0
  0341C6  lea.l    $34256(pc), a0
  0341CA  nop      
  0341CC  move.w   (a0, d0.w), d1
loc_0341D0:
  0341D0  swap     d1
  0341D2  move.w   #$13ac, d1
loc_0341D6:
  0341D6  move.l   d1, $3c0000.l
  0341DC  addi.l   #$200000, d1
  0341E2  dbra     d6, $341d6
  0341E6  lea.l    $34262(pc), a2
  0341EA  nop      
  0341EC  lea.l    $284a(a5), a1
  0341F0  move.w   #$70a8, d1
  0341F4  btst.b   #$0, $170(a4)              ; o.cpu
  0341FA  beq.b    $3421e
  0341FC  lea.l    $285b(a5), a1
  034200  moveq    #$0, d0
  034202  move.b   $d(a1), d0
  034206  beq.b    $34212
  034208  cmpi.b   #$6, d0
  03420C  bcs.b    $34210
  03420E  moveq    #$5, d0
loc_034210:
  034210  subq.w   #$1, d0
loc_034212:
  034212  add.w    d0, d0
  034214  lea.l    $34256(pc), a0
  034218  nop      
  03421A  move.w   (a0, d0.w), d1
loc_03421E:
  03421E  moveq    #$0, d0
  034220  move.b   $d(a1), d0
  034224  cmpi.b   #$6, d0
  034228  bcs.b    $3422c
  03422A  moveq    #$5, d0
loc_03422C:
  03422C  add.w    d0, d0
  03422E  move.w   (a2, d0.w), d0
  034232  lea.l    (a2, d0.w), a3
  034236  swap     d1
  034238  move.b   (a3)+, d1
  03423A  lsl.w    #$8, d1
loc_03423C:
  03423C  move.b   (a3)+, d1
  03423E  cmpi.b   #$ff, d1
  034242  bne.b    $34246
  034244  rts      
loc_034246:
  034246  move.l   d1, $3c0000.l
  03424C  addi.l   #$200000, d1
  034252  bra.b    $3423c
