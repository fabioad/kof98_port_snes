; KOF'98 (68000), rotinas de vida. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
vida_envia_buffers:   ; $00AEAC
  00AEAC  lea.l    $6c42(a5), a0
  00AEB0  lea.l    $6c62(a5), a1
  00AEB4  tst.w    (a0)+
  00AEB6  beq.w    $aec8
  00AEBA  move.l   #$70840000, d0
  00AEC0  bsr.w    $aee6                      ; vida_envia_uma_barra
  00AEC4  clr.w    $6c42(a5)
loc_00AEC8:
  00AEC8  lea.l    $6c80(a5), a0
  00AECC  lea.l    $6ca0(a5), a1
  00AED0  tst.w    (a0)+
  00AED2  beq.w    $aee4
  00AED6  move.l   #$72c40000, d0
  00AEDC  bsr.w    $aee6                      ; vida_envia_uma_barra
  00AEE0  clr.w    $6c80(a5)
loc_00AEE4:
  00AEE4  rts      

; ----------------------------------------------------------------------
vida_envia_uma_barra:   ; $00AEE6
  00AEE6  move.w   (a0)+, d0
  00AEE8  move.l   d0, $3c0000.l
  00AEEE  addi.l   #$10000, d0
  00AEF4  move.w   (a1)+, d0
  00AEF6  move.l   d0, $3c0000.l
  00AEFC  addi.l   #$1f0000, d0
  00AF02  move.w   (a0)+, d0
  00AF04  move.l   d0, $3c0000.l
  00AF0A  addi.l   #$10000, d0
  00AF10  move.w   (a1)+, d0
  00AF12  move.l   d0, $3c0000.l
  00AF18  addi.l   #$1f0000, d0
  00AF1E  move.w   (a0)+, d0
  00AF20  move.l   d0, $3c0000.l
  00AF26  addi.l   #$10000, d0
  00AF2C  move.w   (a1)+, d0
  00AF2E  move.l   d0, $3c0000.l
  00AF34  addi.l   #$1f0000, d0
  00AF3A  move.w   (a0)+, d0
  00AF3C  move.l   d0, $3c0000.l
  00AF42  addi.l   #$10000, d0
  00AF48  move.w   (a1)+, d0
  00AF4A  move.l   d0, $3c0000.l
  00AF50  addi.l   #$1f0000, d0
  00AF56  move.w   (a0)+, d0
  00AF58  move.l   d0, $3c0000.l
  00AF5E  addi.l   #$10000, d0
  00AF64  move.w   (a1)+, d0
  00AF66  move.l   d0, $3c0000.l
  00AF6C  addi.l   #$1f0000, d0
  00AF72  move.w   (a0)+, d0
  00AF74  move.l   d0, $3c0000.l
  00AF7A  addi.l   #$10000, d0
  00AF80  move.w   (a1)+, d0
  00AF82  move.l   d0, $3c0000.l
  00AF88  addi.l   #$1f0000, d0
  00AF8E  move.w   (a0)+, d0
  00AF90  move.l   d0, $3c0000.l
  00AF96  addi.l   #$10000, d0
  00AF9C  move.w   (a1)+, d0
  00AF9E  move.l   d0, $3c0000.l
  00AFA4  addi.l   #$1f0000, d0
  00AFAA  move.w   (a0)+, d0
  00AFAC  move.l   d0, $3c0000.l
  00AFB2  addi.l   #$10000, d0
  00AFB8  move.w   (a1)+, d0
  00AFBA  move.l   d0, $3c0000.l
  00AFC0  addi.l   #$1f0000, d0
  00AFC6  move.w   (a0)+, d0
  00AFC8  move.l   d0, $3c0000.l
  00AFCE  addi.l   #$10000, d0
  00AFD4  move.w   (a1)+, d0
  00AFD6  move.l   d0, $3c0000.l
  00AFDC  addi.l   #$1f0000, d0
  00AFE2  move.w   (a0)+, d0
  00AFE4  move.l   d0, $3c0000.l
  00AFEA  addi.l   #$10000, d0
  00AFF0  move.w   (a1)+, d0
  00AFF2  move.l   d0, $3c0000.l
  00AFF8  addi.l   #$1f0000, d0
  00AFFE  move.w   (a0)+, d0
  00B000  move.l   d0, $3c0000.l
  00B006  addi.l   #$10000, d0
  00B00C  move.w   (a1)+, d0
  00B00E  move.l   d0, $3c0000.l
  00B014  addi.l   #$1f0000, d0
  00B01A  move.w   (a0)+, d0
  00B01C  move.l   d0, $3c0000.l
  00B022  addi.l   #$10000, d0
  00B028  move.w   (a1)+, d0
  00B02A  move.l   d0, $3c0000.l
  00B030  addi.l   #$1f0000, d0
  00B036  move.w   (a0)+, d0
  00B038  move.l   d0, $3c0000.l
  00B03E  addi.l   #$10000, d0
  00B044  move.w   (a1)+, d0
  00B046  move.l   d0, $3c0000.l
  00B04C  addi.l   #$1f0000, d0
  00B052  move.w   (a0)+, d0
  00B054  move.l   d0, $3c0000.l
  00B05A  addi.l   #$10000, d0
  00B060  move.w   (a1)+, d0
  00B062  move.l   d0, $3c0000.l
  00B068  addi.l   #$1f0000, d0
  00B06E  rts      

; ----------------------------------------------------------------------
vida_barra:   ; $034294
  034294  lea.l    $b6970.l, a1
  03429A  lea.l    $6c42(a5), a2
  03429E  btst.b   #$0, $170(a4)              ; o.cpu
  0342A4  beq.b    $342b0
  0342A6  lea.l    $b6f2e.l, a1
  0342AC  lea.l    $6c80(a5), a2
loc_0342B0:
  0342B0  move.w   $138(a4), d1               ; o.vida
  0342B4  add.w    $13a(a4), d1               ; o.dano
  0342B8  cmp.w    $150(a4), d1
  0342BC  beq.w    $34526                     ; power_estoque
  0342C0  tst.w    (a2)
  0342C2  bne.w    $34526                     ; power_estoque
  0342C6  move.w   d1, $150(a4)
  0342CA  moveq    #$0, d1
  0342CC  move.w   $138(a4), d1               ; o.vida
  0342D0  add.w    $13a(a4), d1               ; o.dano
  0342D4  bpl.b    $342de
  0342D6  moveq    #$0, d1
  0342D8  move.w   #$68, d1
  0342DC  bra.b    $342e8
loc_0342DE:
  0342DE  cmpi.w   #$67, d1
  0342E2  ble.b    $342e8
  0342E4  move.w   #$67, d1
loc_0342E8:
  0342E8  mulu.w   #$e, d1
  0342EC  adda.w   d1, a1
  0342EE  lea.l    $6c46(a5), a2
  0342F2  lea.l    $6c64(a5), a3
  0342F6  move.w   #$70, d1
  0342FA  btst.b   #$0, $170(a4)              ; o.cpu
  034300  beq.b    $3430e
  034302  lea.l    $6c82(a5), a2
  034306  lea.l    $6ca0(a5), a3
  03430A  move.w   #$90, d1
loc_03430E:
  03430E  moveq    #$c, d3
  034310  move.b   (a1)+, d0
  034312  tst.b    $1d5(a4)                   ; o.modo_extra
  034316  beq.b    $34326
  034318  cmpi.w   #$10, $138(a4)             ; o.vida
  03431E  bgt.b    $34326
  034320  andi.w   #$f, d0
  034324  or.w     d1, d0
loc_034326:
  034326  lsl.w    #$8, d0
loc_034328:
  034328  move.b   (a1)+, d0
  03432A  move.w   d0, (a2)+
  03432C  addi.w   #$10, d0
  034330  move.w   d0, (a3)+
  034332  dbra     d3, $34328
  034336  moveq    #$0, d1
  034338  move.w   $138(a4), d1               ; o.vida
  03433C  bmi.w    $3447c
  034340  beq.w    $3447c
  034344  subq.w   #$1, d1
  034346  lsr.w    #$3, d1
  034348  move.w   d1, d2
  03434A  lea.l    $6c82(a5), a2
  03434E  lea.l    $6ca0(a5), a3
  034352  lea.l    $b7588.l, a1
  034358  move.b   #$90, d3
  03435C  btst.b   #$0, $170(a4)              ; o.cpu
  034362  bne.b    $34392
  034364  lea.l    $6c46(a5), a2
  034368  lea.l    $6c64(a5), a3
  03436C  moveq    #$0, d0
  03436E  lea.l    $344e8(pc), a1
  034372  move.b   (a1, d2.w), d0
  034376  add.w    d0, d0
  034378  lea.l    (a2, d0.w), a2
  03437C  lea.l    (a3, d0.w), a3
  034380  lea.l    $b74ec.l, a1
  034386  add.w    d2, d2
  034388  add.w    d2, d2
  03438A  movea.l  (a1, d2.w), a1
  03438E  move.b   #$70, d3
loc_034392:
  034392  move.b   (a1)+, d0
  034394  tst.b    $1d5(a4)                   ; o.modo_extra
  034398  beq.b    $343a8
  03439A  cmpi.w   #$10, $138(a4)             ; o.vida
  0343A0  bgt.b    $343a8
  0343A2  andi.b   #$f, d0
  0343A6  or.b     d3, d0
loc_0343A8:
  0343A8  lsl.w    #$8, d0
loc_0343AA:
  0343AA  move.b   (a1)+, d0
  0343AC  move.w   d0, (a2)+
  0343AE  addi.w   #$10, d0
  0343B2  move.w   d0, (a3)+
  0343B4  dbra     d1, $343aa
  0343B8  cmpi.w   #$67, $138(a4)             ; o.vida
  0343BE  beq.w    $3447c
  0343C2  tst.w    $138(a4)                   ; o.vida
  0343C6  bmi.w    $3447c
  0343CA  move.w   $138(a4), d1               ; o.vida
  0343CE  addq.w   #$1, d1
  0343D0  move.w   d1, d2
  0343D2  andi.w   #$7, d2
  0343D6  beq.w    $3447c
  0343DA  subq.w   #$1, d2
  0343DC  move.w   d2, d3
  0343DE  add.w    d2, d2
  0343E0  add.w    d2, d2
  0343E2  lea.l    $3450a(pc), a2
  0343E6  movea.l  (a2, d2.w), a1
  0343EA  lsr.w    #$3, d1
  0343EC  move.w   d1, d2
  0343EE  lea.l    $6c82(a5), a2
  0343F2  lea.l    $6ca0(a5), a3
  0343F6  moveq    #$0, d0
  0343F8  lea.l    $344f5(pc), a0
  0343FC  nop      
  0343FE  move.b   (a0, d2.w), d0
  034402  add.w    d0, d0
  034404  lea.l    (a2, d0.w), a2
  034408  lea.l    (a3, d0.w), a3
  03440C  move.b   #$8c, d4
  034410  move.b   #$90, d7
  034414  btst.b   #$0, $170(a4)              ; o.cpu
  03441A  bne.b    $34442
  03441C  lea.l    $6c46(a5), a2
  034420  lea.l    $6c64(a5), a3
  034424  lea.l    $344e8(pc), a0
  034428  nop      
  03442A  moveq    #$0, d0
  03442C  move.b   (a0, d2.w), d0
  034430  add.w    d0, d0
  034432  lea.l    (a2, d0.w), a2
  034436  lea.l    (a3, d0.w), a3
  03443A  move.b   #$6b, d4
  03443E  move.b   #$70, d7
loc_034442:
  034442  move.w   $13a(a4), d1               ; o.dano
  034446  moveq    #$0, d2
  034448  lea.l    $34502(pc), a0
  03444C  nop      
  03444E  move.b   (a0, d3.w), d2
  034452  cmp.w    d1, d2
  034454  bge.b    $34458
  034456  move.w   d2, d1
loc_034458:
  034458  adda.w   d1, a1
  03445A  tst.b    $1d5(a4)                   ; o.modo_extra
  03445E  beq.b    $3446e
  034460  cmpi.w   #$10, $138(a4)             ; o.vida
  034466  bgt.b    $3446e
  034468  andi.b   #$f, d4
  03446C  or.b     d7, d4
loc_03446E:
  03446E  move.b   d4, d0
  034470  lsl.w    #$8, d0
  034472  move.b   (a1)+, d0
  034474  move.w   d0, (a2)
  034476  addi.w   #$10, d0
  03447A  move.w   d0, (a3)
loc_03447C:
  03447C  lea.l    $6c9c(a5), a2
  034480  lea.l    $6cba(a5), a3
  034484  move.w   #$8c4d, d0
  034488  move.w   #$9000, d1
  03448C  btst.b   #$0, $170(a4)              ; o.cpu
  034492  bne.b    $344a4
  034494  lea.l    $6c44(a5), a2
  034498  lea.l    $6c62(a5), a3
  03449C  move.w   #$6b4d, d0
  0344A0  move.w   #$7000, d1
loc_0344A4:
  0344A4  tst.b    $1d5(a4)                   ; o.modo_extra
  0344A8  beq.b    $344b8
  0344AA  cmpi.w   #$10, $138(a4)             ; o.vida
  0344B0  bgt.b    $344b8
  0344B2  andi.w   #$fff, d0
  0344B6  or.w     d1, d0
loc_0344B8:
  0344B8  move.w   d0, (a2)
  0344BA  addi.w   #$10, d0
  0344BE  move.w   d0, (a3)
  0344C0  lea.l    $6ccf(a5), a3
  0344C4  lea.l    $6c42(a5), a2
  0344C8  btst.b   #$0, $170(a4)              ; o.cpu
  0344CE  beq.b    $344d8
  0344D0  lea.l    $6c80(a5), a2
  0344D4  lea.l    $6cd0(a5), a3
loc_0344D8:
  0344D8  clr.w    (a2)
  0344DA  tst.b    (a3)
  0344DC  bne.w    $34526                     ; power_estoque
  0344E0  move.w   #$ffff, (a2)
  0344E4  bra.w    $34526                     ; power_estoque
