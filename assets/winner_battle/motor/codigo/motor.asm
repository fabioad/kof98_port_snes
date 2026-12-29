; KOF'98 (68000), rotinas de motor. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
hud_001c00:   ; $001C00
  001C00  bsr.w    $1c34                      ; motor_001c34
  001C04  bcc.b    $1c08
  001C06  rts      
loc_001C08:
  001C08  move.w   #$2, d0
  001C0C  move.w   #$0, d1
  001C10  jsr      $a8682.l                   ; motor_0a8682
  001C16  bcc.b    $1c1a
  001C18  rts      
loc_001C1A:
  001C1A  move.w   #$2, d0
  001C1E  move.w   #$40, d1
  001C22  jsr      $a8682.l                   ; motor_0a8682
  001C28  bcc.b    $1c2c
  001C2A  rts      
loc_001C2C:
  001C2C  move.b   #$2, $5ba4(a5)
  001C32  rts      

; ----------------------------------------------------------------------
motor_001c34:   ; $001C34
  001C34  move.w   $5af8(a5), d0
  001C38  cmpi.w   #$99, d0
  001C3C  bcs.b    $1c42
  001C3E  move.w   #$99, d0
loc_001C42:
  001C42  btst.b   #$0, $6c35(a5)
  001C48  beq.b    $1c4c
  001C4A  moveq    #$0, d0
loc_001C4C:
  001C4C  move.w   #$0, d1
  001C50  jsr      $a8008.l                   ; motor_0a8008
  001C56  bcc.b    $1c5a
  001C58  rts      
loc_001C5A:
  001C5A  move.w   $5afa(a5), d0
  001C5E  cmpi.w   #$99, d0
  001C62  bcs.b    $1c68
  001C64  move.w   #$99, d0
loc_001C68:
  001C68  btst.b   #$1, $6c35(a5)
  001C6E  beq.b    $1c72
  001C70  moveq    #$0, d0
loc_001C72:
  001C72  move.w   #$40, d1
  001C76  jsr      $a8008.l                   ; motor_0a8008
  001C7C  bcc.b    $1c80
  001C7E  rts      
loc_001C80:
  001C80  rts      

; ----------------------------------------------------------------------
hud_001caa:   ; $001CAA
  001CAA  move.w   #$40, d1
  001CAE  btst.b   #$1, $6c35(a5)
  001CB4  beq.b    $1cba
  001CB6  move.w   #$0, d1
loc_001CBA:
  001CBA  jsr      $a861e.l                   ; motor_0a861e
  001CC0  bcc.b    $1cc4
  001CC2  rts      
loc_001CC4:
  001CC4  move.b   #$2, $5ba4(a5)
  001CCA  rts      

; ----------------------------------------------------------------------
motor_001ce8:   ; $001CE8
  001CE8  lea.l    $2790(a5), a0
  001CEC  moveq    #$0, d0
  001CEE  moveq    #$1, d1
  001CF0  move.w   d1, d2
loc_001CF2:
  001CF2  cmpi.b   #$2, (a0)+
  001CF6  bne.b    $1cfe
  001CF8  sub.w    d1, d2
  001CFA  bset.b   d2, d0
  001CFC  moveq    #$1, d2
loc_001CFE:
  001CFE  dbra     d1, $1cf2
  001D02  rts      

; ----------------------------------------------------------------------
motor_0021ee:   ; $0021EE
  0021EE  move.b   $380000.l, d0
  0021F4  andi.b   #$30, d0
  0021F8  bne.b    $2202
  0021FA  move.b   #$0, $5ae6(a5)
  002200  rts      
loc_002202:
  002202  move.b   #$ff, $5ae6(a5)
  002208  rts      

; ----------------------------------------------------------------------
cortina_fecha:   ; $002CC8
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
cortina_abre:   ; $002D84
  002D84  move.w   $5b9a(a5), d0
  002D88  move.w   $5b9c(a5), d1
  002D8C  move.w   #$25, d2
  002D90  move.w   #$0, d3
  002D94  jsr      $71f4.l                    ; fix_apaga_bloco
  002D9A  move.w   $5b9e(a5), d0
  002D9E  move.w   $5ba0(a5), d1
  002DA2  move.w   #$25, d2
  002DA6  move.w   #$0, d3
  002DAA  jsr      $71f4.l                    ; fix_apaga_bloco
  002DB0  subq.w   #$1, $5b9c(a5)
  002DB4  addq.w   #$1, $5ba0(a5)
  002DB8  cmpi.w   #$1b, $5ba0(a5)
  002DBE  bhi.w    $2e04
  002DC2  move.w   $5b9a(a5), d0
  002DC6  move.w   $5b9c(a5), d1
  002DCA  move.w   #$25, d2
  002DCE  move.w   #$0, d3
  002DD2  jsr      $71f4.l                    ; fix_apaga_bloco
  002DD8  move.w   $5b9e(a5), d0
  002DDC  move.w   $5ba0(a5), d1
  002DE0  move.w   #$25, d2
  002DE4  move.w   #$0, d3
  002DE8  jsr      $71f4.l                    ; fix_apaga_bloco
  002DEE  subq.w   #$1, $5b9c(a5)
  002DF2  addq.w   #$1, $5ba0(a5)
  002DF6  cmpi.w   #$1b, $5ba0(a5)
  002DFC  bhi.w    $2e04
  002E00  moveq    #$0, d0
  002E02  rts      
loc_002E04:
  002E04  moveq    #$ff, d0
  002E06  rts      

; ----------------------------------------------------------------------
motor_00329e:   ; $00329E
  00329E  cmp.l    -$7fc8(a5), d0
  0032A2  bcc.w    $32aa
  0032A6  moveq    #$ff, d0
  0032A8  rts      
loc_0032AA:
  0032AA  moveq    #$0, d0
  0032AC  rts      

; ----------------------------------------------------------------------
sorteia:   ; $0033A8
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
motor_0033ce:   ; $0033CE
  0033CE  rts      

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
motor_003576:   ; $003576
  003576  lea.l    $10(a4), a0
  00357A  move.w   #$1e, d0
loc_00357E:
  00357E  clr.l    (a0)+
  003580  clr.l    (a0)+
  003582  clr.l    (a0)+
  003584  clr.l    (a0)+
  003586  dbra     d0, $357e
  00358A  rts      

; ----------------------------------------------------------------------
motor_00358c:   ; $00358C
  00358C  lea.l    $100(a5), a4
  003590  bsr.b    $3576                      ; motor_003576
  003592  move.l   #$33ce, (a4)               ; -> motor_0033ce
  003598  move.l   #$504c4159, $10(a4)
  0035A0  move.l   #$45523149, $14(a4)
  0035A8  clr.b    $170(a4)                   ; o.cpu
  0035AC  ori.b    #$1, $170(a4)              ; o.cpu
  0035B2  move.l   #$108300, $b6(a4)          ; o.oponente
  0035BA  move.l   #$10da88, $27f6(a5)
  0035C2  lea.l    $300(a5), a4
  0035C6  bsr.b    $3576                      ; motor_003576
  0035C8  move.l   #$33ce, (a4)               ; -> motor_0033ce
  0035CE  move.l   #$504c4159, $10(a4)
  0035D6  move.l   #$45523249, $14(a4)
  0035DE  clr.b    $170(a4)                   ; o.cpu
  0035E2  ori.b    #$2, $170(a4)              ; o.cpu
  0035E8  move.l   #$108100, $b6(a4)          ; o.oponente
  0035F0  move.l   #$10daa0, $27fa(a5)
  0035F8  rts      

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
hud_003918:   ; $003918
  003918  move.w   #$4, ccr
loc_00391C:
  00391C  abcd.b   -(a0), -(a1)
  00391E  dbra     d0, $391c
  003922  rts      

; ----------------------------------------------------------------------
hud_003924:   ; $003924
  003924  move.w   #$4, ccr
  003928  sbcd     -(a0), -(a1), #$51c8

; ----------------------------------------------------------------------
camada_carrega_paletas:   ; $00471E
  00471E  lsl.w    #$3, d0
  004720  lea.l    $47d8(pc), a0
  004724  adda.w   d0, a0
  004726  move.w   (a0)+, d1
  004728  move.w   (a0)+, d2
  00472A  move.w   (a0)+, d3
  00472C  subq.w   #$1, d3
  00472E  move.w   (a0), $3c0006.l
  004734  bra.w    $4de0                      ; paletas_carrega

; ----------------------------------------------------------------------
motor_0048ce:   ; $0048CE
  0048CE  moveq    #$f, d3
  0048D0  move.w   $70(a4), d0                ; o.char_id
  0048D4  tst.w    d0
  0048D6  beq.b    $48e8
  0048D8  tst.b    $1d6(a4)                   ; o.ex
  0048DC  beq.b    $48e8
  0048DE  cmpi.w   #$24, d0
  0048E2  bne.b    $48e8
  0048E4  addi.w   #$2, d0
loc_0048E8:
  0048E8  add.w    d0, d0
  0048EA  lea.l    $4b6a(pc), a0
  0048EE  move.w   (a0, d0.w), d1
  0048F2  moveq    #$0, d2
  0048F4  move.b   $30(a4), d2
  0048F8  addi.w   #$20, d2
  0048FC  bra.w    $518a                      ; paletas_carrega_com_desconto

; ----------------------------------------------------------------------
motor_00492c:   ; $00492C
  00492C  moveq    #$f, d3
  00492E  move.w   $70(a4), d0                ; o.char_id

; ----------------------------------------------------------------------
paleta_do_lutador:   ; $004932
  004932  tst.w    d0
  004934  beq.b    $495e                      ; paleta_do_lutador_2
  004936  tst.b    $1d6(a4)                   ; o.ex
  00493A  beq.b    $495e                      ; paleta_do_lutador_2
  00493C  cmpi.w   #$24, d0
  004940  beq.b    $495a
  004942  cmpi.w   #$15, d0
  004946  beq.b    $4954
  004948  cmpi.w   #$16, d0
  00494C  beq.b    $4954
  00494E  cmpi.w   #$17, d0
  004952  bne.b    $495e                      ; paleta_do_lutador_2
loc_004954:
  004954  addi.w   #$11, d0
  004958  bra.b    $495e                      ; paleta_do_lutador_2
loc_00495A:
  00495A  addi.w   #$5, d0

; ----------------------------------------------------------------------
paleta_do_lutador_2:   ; $00495E
  00495E  lsl.w    #$3, d0
  004960  moveq    #$0, d1
  004962  move.b   $da(a4), d1
  004966  add.w    d1, d1
  004968  add.w    d1, d0
  00496A  lea.l    $4a1a(pc), a0
  00496E  move.w   (a0, d0.w), d1
  004972  moveq    #$0, d2
  004974  move.b   $30(a4), d2
  004978  addi.w   #$10, d2
  00497C  btst.b   #$0, $170(a4)              ; o.cpu
  004982  bne.b    $4988
  004984  bra.w    $518a                      ; paletas_carrega_com_desconto
loc_004988:
  004988  bra.w    $520a
        ; ...
loc_00520A:
  00520A  moveq    #$0, d4
  00520C  cmpi.w   #$f, d3
  005210  bne.b    $5214
  005212  moveq    #$1, d4
loc_005214:
  005214  movea.l  $5926(a5), a1
  005218  lea.l    $2d77f0.l, a2
  00521E  ext.l    d1
  005220  lsl.l    #$5, d1
  005222  adda.l   d1, a2
loc_005224:
  005224  movem.w  d2-d4, -(a7)
  005228  tst.w    d4
  00522A  beq.b    $523a
  00522C  cmpi.w   #$8, d3
  005230  bne.w    $523a
  005234  bsr.w    $5252                      ; motor_005252
  005238  bra.b    $523e
loc_00523A:
  00523A  bsr.w    $51b6                      ; paleta_desconta_rgb
loc_00523E:
  00523E  movem.w  (a7)+, d2-d4
  005242  addq.w   #$1, d2
  005244  dbra     d3, $5224
  005248  move.w   #$ffff, (a1)
  00524C  move.l   a1, $5926(a5)
  005250  rts      

; ----------------------------------------------------------------------
paletas_carrega_lista:   ; $004D7E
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
paletas_carrega:   ; $004DE0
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
paletas_carrega_com_desconto:   ; $00518A
  00518A  movea.l  $5926(a5), a1
  00518E  lea.l    $2d77f0.l, a2
  005194  ext.l    d1
  005196  lsl.l    #$5, d1
  005198  adda.l   d1, a2
loc_00519A:
  00519A  movem.w  d2-d3, -(a7)
  00519E  bsr.w    $51b6                      ; paleta_desconta_rgb
  0051A2  movem.w  (a7)+, d2-d3
  0051A6  addq.w   #$1, d2
  0051A8  dbra     d3, $519a
  0051AC  move.w   #$ffff, (a1)
  0051B0  move.l   a1, $5926(a5)
  0051B4  rts      

; ----------------------------------------------------------------------
paleta_desconta_rgb:   ; $0051B6
  0051B6  addq.l   #$2, a2
  0051B8  move.w   d2, (a1)
  0051BA  andi.w   #$ff, (a1)+
  0051BE  moveq    #$e, d6
loc_0051C0:
  0051C0  move.b   (a2), d4
  0051C2  move.w   (a2)+, d3
  0051C4  bsr.w    $5068                      ; cor_para_rgb
  0051C8  sub.w    $5934(a5), d2
  0051CC  bpl.b    $51d2
  0051CE  moveq    #$0, d2
  0051D0  bra.b    $51da
loc_0051D2:
  0051D2  cmpi.w   #$1f, d2
  0051D6  bls.b    $51da
  0051D8  moveq    #$1f, d2
loc_0051DA:
  0051DA  sub.w    $5932(a5), d3
  0051DE  bpl.b    $51e4
  0051E0  moveq    #$0, d3
  0051E2  bra.b    $51ec
loc_0051E4:
  0051E4  cmpi.w   #$1f, d3
  0051E8  bls.b    $51ec
  0051EA  moveq    #$1f, d3
loc_0051EC:
  0051EC  sub.w    $5930(a5), d4
  0051F0  bpl.b    $51f6
  0051F2  moveq    #$0, d4
  0051F4  bra.b    $51fe
loc_0051F6:
  0051F6  cmpi.w   #$1f, d4
  0051FA  bls.b    $51fe
  0051FC  moveq    #$1f, d4
loc_0051FE:
  0051FE  bsr.w    $50f6                      ; motor_0050f6
  005202  move.w   d1, (a1)+
  005204  dbra     d6, $51c0
  005208  rts      

; ----------------------------------------------------------------------
motor_005252:   ; $005252
  005252  addq.l   #$2, a2
  005254  move.w   d2, (a1)
  005256  andi.w   #$ff, (a1)+
  00525A  moveq    #$e, d6
loc_00525C:
  00525C  move.b   (a2), d4
  00525E  move.w   (a2)+, d3
  005260  bsr.w    $5068                      ; cor_para_rgb
  005264  sub.w    $5934(a5), d2
  005268  bpl.b    $526e
  00526A  moveq    #$0, d2
  00526C  bra.b    $5276
loc_00526E:
  00526E  cmpi.w   #$1f, d2
  005272  bls.b    $5276
  005274  moveq    #$1f, d2
loc_005276:
  005276  sub.w    $5932(a5), d3
  00527A  bpl.b    $5280
  00527C  moveq    #$0, d3
  00527E  bra.b    $5288
loc_005280:
  005280  cmpi.w   #$1f, d3
  005284  bls.b    $5288
  005286  moveq    #$1f, d3
loc_005288:
  005288  sub.w    $5930(a5), d4
  00528C  bpl.b    $5292
  00528E  moveq    #$0, d4
  005290  bra.b    $529a
loc_005292:
  005292  cmpi.w   #$1f, d4
  005296  bls.b    $529a
  005298  moveq    #$1f, d4
loc_00529A:
  00529A  bsr.w    $50f6                      ; motor_0050f6
  00529E  cmpi.w   #$2, d6
  0052A2  beq.b    $52a8
  0052A4  move.w   d1, (a1)+
  0052A6  bra.b    $52ac
loc_0052A8:
  0052A8  move.w   #$4f00, (a1)+
loc_0052AC:
  0052AC  dbra     d6, $525c
  0052B0  rts      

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
texto_grande:   ; $007438
  007438  move.b   (a0), d0
  00743A  move.b   d0, -(a7)
  00743C  move.w   (a7)+, d0
  00743E  move.b   $1(a0), d0
  007442  move.w   d0, d2

; ----------------------------------------------------------------------
texto_grande_em:   ; $007444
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
  007492  beq.b    $7438                      ; texto_grande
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
texto_grande_letra:   ; $0074E8
  0074E8  movem.l  d1, -(a7)
  0074EC  tst.b    $64fc(a5)
  0074F0  bmi.b    $7504
  0074F2  moveq    #$0, d1
  0074F4  move.b   $64fc(a5), d1
  0074F8  andi.b   #$f, d1
  0074FC  ror.w    #$4, d1
  0074FE  andi.w   #$fff, d0
  007502  or.w     d1, d0
loc_007504:
  007504  move.l   d0, $3c0000.l
  00750A  addi.l   #$10000, d0
  007510  addi.w   #$100, d0
  007514  move.l   d0, $3c0000.l
  00751A  addi.l   #$1f0000, d0
  007520  addi.w   #$100, d0
  007524  move.l   d0, $3c0000.l
  00752A  addi.l   #$10000, d0
  007530  addi.w   #$100, d0
  007534  move.l   d0, $3c0000.l
  00753A  movem.l  (a7)+, d1
  00753E  rts      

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
texto_8x16:   ; $0075B8
  0075B8  move.b   (a0), d0
  0075BA  move.b   d0, -(a7)
  0075BC  move.w   (a7)+, d0
  0075BE  move.b   $1(a0), d0
  0075C2  move.w   d0, d2

; ----------------------------------------------------------------------
texto_8x16_em:   ; $0075C4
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
  007618  beq.b    $75b8                      ; texto_8x16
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
motor_00764a:   ; $00764A
  00764A  move.l   d0, $3c0000.l
  007650  addi.l   #$10000, d0
  007656  addi.w   #$100, d0
  00765A  move.l   d0, $3c0000.l
  007660  rts      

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
frase_escreve:   ; $0076E0
  0076E0  tst.b    -$7f32(a5)
  0076E4  beq.b    $76ec
  0076E6  bsr.w    $77d4                      ; frase_escreve_letras
  0076EA  bra.b    $76f0
loc_0076EC:
  0076EC  bsr.w    $7726                      ; frase_escreve_japones
loc_0076F0:
  0076F0  tst.w    d0
  0076F2  beq.b    $76f6
  0076F4  rts      
loc_0076F6:
  0076F6  move.w   $3c0006.l, d1
  0076FC  btst.b   #$3, d1
  007700  beq.b    $7722
  007702  moveq    #$0, d1
  007704  move.b   -$7f71(a5), d1
  007708  divu.w   #$5, d1
  00770C  swap     d1
  00770E  tst.w    d1
  007710  bne.b    $7722
  007712  tst.b    -$7f32(a5)
  007716  beq.b    $771e
  007718  bsr.w    $77d4                      ; frase_escreve_letras
  00771C  bra.b    $7722
loc_00771E:
  00771E  bsr.w    $7726                      ; frase_escreve_japones
loc_007722:
  007722  tst.w    d0
  007724  rts      

; ----------------------------------------------------------------------
frase_escreve_japones:   ; $007726
  007726  subq.b   #$1, $c9(a4)
  00772A  bcc.w    $77cc
  00772E  lea.l    $3c0000.l, a0
  007734  movea.l  $c2(a4), a1                ; o.acao_e
  007738  move.w   $c6(a4), d0
  00773C  subq.w   #$1, d0
loc_00773E:
  00773E  move.w   $70(a4), d1                ; o.char_id
  007742  add.w    $cc(a4), d1
  007746  add.w    $d0(a4), d1
  00774A  swap     d1
  00774C  move.w   (a1)+, d1
  00774E  cmpi.w   #$ffff, d1
  007752  beq.w    $77d0
  007756  cmpi.w   #$d, d1
  00775A  beq.b    $7764
  00775C  cmpi.w   #$fffe, d1
  007760  beq.b    $7774
  007762  bra.b    $7792
loc_007764:
  007764  move.w   $ca(a4), d1
  007768  lsl.w    #$6, d1
  00776A  move.w   d1, $cc(a4)
  00776E  addq.w   #$2, $d0(a4)
  007772  bra.b    $773e
loc_007774:
  007774  move.w   $ca(a4), d1
  007778  lsl.w    #$6, d1
  00777A  move.w   d1, $cc(a4)
  00777E  move.w   $ce(a4), d1
  007782  add.w    d1, d1
  007784  move.w   d1, $d0(a4)
  007788  move.w   d0, -(a7)
  00778A  jsr      $7abe.w                    ; motor_007abe
  00778E  move.w   (a7)+, d0
  007790  bra.b    $773e
loc_007792:
  007792  move.w   $30(a4), d2
  007796  move.l   d1, (a0)
  007798  addi.l   #$10000, d1
  00779E  move.w   d2, d1
  0077A0  move.l   d1, (a0)
  0077A2  addi.w   #$40, $cc(a4)
  0077A8  dbra     d0, $773e
  0077AC  move.l   a1, $c2(a4)                ; o.acao_e
  0077B0  move.b   $c8(a4), $c9(a4)
  0077B6  cmpi.w   #$fffe, (a1)
  0077BA  beq.b    $77c2
  0077BC  cmpi.w   #$ffff, (a1)
  0077C0  bne.b    $77cc
loc_0077C2:
  0077C2  move.b   $c8(a4), d0
  0077C6  lsl.b    #$4, d0
  0077C8  move.b   d0, $c9(a4)
loc_0077CC:
  0077CC  moveq    #$0, d0
  0077CE  rts      
loc_0077D0:
  0077D0  moveq    #$ff, d0
  0077D2  rts      

; ----------------------------------------------------------------------
frase_escreve_letras:   ; $0077D4
  0077D4  subq.b   #$1, $c9(a4)
  0077D8  bcc.w    $788e
  0077DC  lea.l    $3c0000.l, a0
  0077E2  movea.l  $c2(a4), a1                ; o.acao_e
  0077E6  move.w   $c6(a4), d2
  0077EA  subq.w   #$1, d2
loc_0077EC:
  0077EC  move.w   $cc(a4), d0
  0077F0  move.w   $d0(a4), d1
  0077F4  bsr.w    $71e8                      ; fix_posicao_para_vram
  0077F8  move.b   (a1)+, d0
  0077FA  cmpi.b   #$ff, d0
  0077FE  beq.w    $7892
  007802  cmpi.b   #$d, d0
  007806  beq.b    $7810
  007808  cmpi.b   #$fe, d0
  00780C  beq.b    $781c
  00780E  bra.b    $7854
loc_007810:
  007810  move.w   $ca(a4), $cc(a4)
  007816  addq.w   #$2, $d0(a4)
  00781A  bra.b    $77ec
loc_00781C:
  00781C  move.w   d2, -(a7)
  00781E  move.w   $cc(a4), d2
  007822  move.w   $d0(a4), d3
  007826  sub.w    $ca(a4), d2
  00782A  sub.w    $ce(a4), d3
  00782E  addq.w   #$2, d3
  007830  addq.w   #$1, d2
  007832  subq.w   #$1, d3
  007834  move.w   $ca(a4), d0
  007838  move.w   $ce(a4), d1
  00783C  move.w   d2, d2
  00783E  move.w   d3, d3
  007840  jsr      $71f4(pc)                  ; fix_apaga_bloco
  007844  move.w   (a7)+, d2
  007846  move.w   $ca(a4), $cc(a4)
  00784C  move.w   $ce(a4), $d0(a4)
  007852  bra.b    $77ec
loc_007854:
  007854  andi.w   #$ff, d0
  007858  or.w     $30(a4), d0
  00785C  move.l   d0, (a0)
  00785E  addi.l   #$10100, d0
  007864  move.l   d0, (a0)
  007866  addq.w   #$1, $cc(a4)
  00786A  dbra     d2, $77ec
  00786E  move.l   a1, $c2(a4)                ; o.acao_e
  007872  move.b   $c8(a4), $c9(a4)
  007878  cmpi.b   #$fe, (a1)
  00787C  beq.b    $7884
  00787E  cmpi.b   #$ff, (a1)
  007882  bne.b    $788e
loc_007884:
  007884  move.b   $c8(a4), d0
  007888  lsl.b    #$4, d0
  00788A  move.b   d0, $c9(a4)
loc_00788E:
  00788E  moveq    #$0, d0
  007890  rts      
loc_007892:
  007892  moveq    #$ff, d0
  007894  rts      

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
motor_007abe:   ; $007ABE
  007ABE  move.w   $70(a4), d0                ; o.char_id
  007AC2  move.w   $78(a4), d1                ; o.acao_ant
  007AC6  subq.w   #$1, d1
  007AC8  moveq    #$1f, d2
  007ACA  move.w   #$1, $3c0004.l
loc_007AD2:
  007AD2  move.w   d0, $3c0000.l
  007AD8  move.w   d2, d3
loc_007ADA:
  007ADA  move.w   #$0, $3c0002.l
  007AE2  move.w   #$0, $3c0002.l
  007AEA  dbra     d3, $7ada
  007AEE  addi.w   #$40, d0
  007AF2  dbra     d1, $7ad2
  007AF6  rts      

; ----------------------------------------------------------------------
camada_cria:   ; $007AF8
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
camada_reserva_sprites:   ; $007B20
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
camada_posiciona:   ; $007E34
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
camada_zoom:   ; $008314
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
camada_apaga_tiles:   ; $0296D6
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
camada_envia_tiles:   ; $02D914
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
motor_030628:   ; $030628
  030628  tst.b    $283e(a5)
  03062C  bpl.b    $30630
  03062E  rts      
loc_030630:
  030630  addq.b   #$1, $278b(a5)
  030634  lea.l    $500(a5), a4
  030638  move.b   $283a(a5), d2
  03063C  bsr.w    $306f0                     ; relogio_desenha
  030640  bsr.w    $30656                     ; relogio_conta
  030644  bsr.w    $33444                     ; hud_atualiza_p1_e_p2
  030648  lea.l    $500(a5), a4
  03064C  bsr.w    $333dc                     ; nomes_troca
  030650  subq.b   #$1, $278b(a5)
  030654  rts      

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

; ----------------------------------------------------------------------
ko_zera_estado_dos_lutadores:   ; $031EA2
  031EA2  move.w   $238(a5), d0
  031EA6  subq.w   #$1, d0
  031EA8  move.w   d0, $250(a5)
  031EAC  move.w   $438(a5), d0
  031EB0  subq.w   #$1, d0
  031EB2  move.w   d0, $450(a5)
  031EB6  move.w   #$ffff, $24e(a5)
  031EBC  move.w   #$ffff, $44e(a5)
  031EC2  move.w   #$ffff, $256(a5)
  031EC8  move.w   #$ffff, $456(a5)
  031ECE  move.l   #$ffffffff, $200(a5)
  031ED6  move.l   #$ffffffff, $400(a5)
  031EDE  move.w   #$ffff, $20c(a5)
  031EE4  move.w   #$ffff, $40c(a5)
  031EEA  move.b   #$ff, $6c40(a5)
  031EF0  clr.b    $25d(a5)
  031EF4  clr.b    $45d(a5)
  031EF8  clr.b    $25e(a5)
  031EFC  clr.b    $45e(a5)
  031F00  tst.b    $2d5(a5)
  031F04  bne.b    $31f12
  031F06  cmpi.b   #$2, $21f(a5)
  031F0C  bcc.b    $31f12
  031F0E  clr.b    $21f(a5)
loc_031F12:
  031F12  tst.b    $4d5(a5)
  031F16  bne.b    $31f24
  031F18  cmpi.b   #$2, $41f(a5)
  031F1E  bcc.b    $31f24
  031F20  clr.b    $41f(a5)
loc_031F24:
  031F24  clr.b    $6cd6(a5)
  031F28  andi.b   #$7f, $283e(a5)
  031F2E  rts      

; ----------------------------------------------------------------------
motor_032f20:   ; $032F20
  032F20  tst.b    $170(a4)                   ; o.cpu
  032F24  bmi.w    $33192
  032F28  cmpi.b   #$7, $2849(a5)
  032F2E  beq.b    $32f3a
  032F30  btst.b   #$1, $2849(a5)
  032F36  bne.w    $33178
loc_032F3A:
  032F3A  moveq    #$0, d0
  032F3C  move.b   $170(a4), d0               ; o.cpu
  032F40  andi.b   #$1, d0
  032F44  lea.l    $10fdb6.l, a0
  032F4A  lea.l    (a0, d0.w), a1
  032F4E  move.b   #$0, (a1)
  032F52  tst.b    $10fd8b.l
  032F58  beq.b    $32f74
  032F5A  move.b   #$2, (a1)
  032F5E  tst.b    $10fd82.l
  032F64  bne.b    $32f74
  032F66  lea.l    $2816(a5), a0
  032F6A  tst.b    (a0, d0.w)
  032F6E  bne.b    $32f74
  032F70  move.b   #$3, (a1)
loc_032F74:
  032F74  move.b   $27f2(a5), $6d1b(a5)
  032F7A  move.b   $170(a4), d0               ; o.cpu
  032F7E  andi.b   #$1, d0
  032F82  bclr.b   d0, $27f2(a5)
  032F86  movea.l  $b6(a4), a0                ; o.oponente
  032F8A  tst.b    $170(a0)
  032F8E  bmi.w    $3303a
  032F92  bsr.w    $33162                     ; comum_lado_do_contador
  032F96  clr.b    (a0)
  032F98  clr.b    $2818(a5)
  032F9C  clr.b    $2819(a5)
  032FA0  lea.l    $2818(a5), a1
  032FA4  move.l   $5aec(a5), d0
  032FA8  btst.b   #$0, $170(a4)              ; o.cpu
  032FAE  beq.b    $32fb4
  032FB0  move.l   $5af0(a5), d0
loc_032FB4:
  032FB4  jsr      $329e.w                    ; motor_00329e
  032FB8  bmi.b    $32fd4
  032FBA  moveq    #$0, d0
  032FBC  move.b   $170(a4), d0               ; o.cpu
  032FC0  andi.b   #$7f, d0
  032FC4  addq.b   #$3, d0
  032FC6  bset.b   d0, $2818(a5)
  032FCA  jsr      $8b6ba.l                   ; motor_08b6ba
  032FD0  lea.l    $2819(a5), a1
loc_032FD4:
  032FD4  lea.l    $281a(a5), a0
  032FD8  move.w   #$6, (a0)
  032FDC  btst.b   #$0, $170(a4)              ; o.cpu
  032FE2  beq.b    $32fe8
  032FE4  move.w   #$17, (a0)
loc_032FE8:
  032FE8  move.w   #$1, $2(a0)
  032FEE  move.b   $170(a4), $c(a0)           ; o.cpu
  032FF4  move.b   #$9, $6(a0)
  032FFA  move.b   #$3c, $7(a0)
  033000  move.l   a4, $8(a0)
  033004  tst.b    $10fd8b.l
  03300A  beq.w    $3323c
  03300E  ori.b    #$1, (a1)
  033012  tst.b    $10fd82.l
  033018  bne.w    $3323c
  03301C  moveq    #$0, d0
  03301E  move.b   $170(a4), d0               ; o.cpu
  033022  andi.b   #$7f, d0
  033026  lea.l    $2816(a5), a0
  03302A  tst.b    (a0, d0.w)
  03302E  bne.w    $3323c
  033032  ori.b    #$2, (a1)
  033036  bra.w    $3323c
loc_03303A:
  03303A  move.b   #$3, $2784(a5)
  033040  cmpi.b   #$7, $2849(a5)
  033046  bne.b    $33050
  033048  btst.b   #$0, $6bf2(a5)
  03304E  bne.b    $3308c
loc_033050:
  033050  tst.b    $10fd82.l
  033056  bne.b    $33060
  033058  tst.w    $2816(a5)
  03305C  beq.w    $3308c
loc_033060:
  033060  tst.b    $10fd8b.l
  033066  beq.b    $3308c
  033068  move.l   a4, -(a7)
  03306A  movea.l  $b6(a4), a4                ; o.oponente
  03306E  jsr      $33174(pc)                 ; comum_nada
  033072  nop      
  033074  movea.l  (a7)+, a4
  033076  move.b   #$0, $2790(a5)
  03307C  move.b   #$0, $2791(a5)
  033082  move.l   #$8a55c, $500(a5)
  03308A  rts      
loc_03308C:
  03308C  move.l   #$8a4bc, $500(a5)
  033094  rts      
        ; ...
loc_033132:
  033132  move.l   #$8a4bc, $500(a5)
  03313A  jsr      $1ce8.l                    ; motor_001ce8
  033140  btst.b   #$0, d0
  033144  beq.w    $33150
  033148  move.b   #$3, $10fdb6.l
loc_033150:
  033150  btst.b   #$1, d0
  033154  beq.w    $33160
  033158  move.b   #$3, $10fdb7.l
loc_033160:
  033160  rts      
        ; ...
loc_033178:
  033178  jsr      $29ace.l                   ; motor_029ace
  03317E  cmpi.b   #$b, $2849(a5)
  033184  bne.b    $33188
  033186  bra.b    $33132
loc_033188:
  033188  move.l   #$273a6, $500(a5)
  033190  rts      
loc_033192:
  033192  cmpi.b   #$3, $6c35(a5)
  033198  bne.b    $3319c
  03319A  rts      
loc_03319C:
  03319C  moveq    #$0, d0
  03319E  moveq    #$0, d1
  0331A0  move.b   $27ea(a5), d0
  0331A4  cmpi.b   #$c, $27eb(a5)
  0331AA  beq.b    $331b6
  0331AC  move.w   $6bf0(a5), d1
  0331B0  bset.b   d0, d1
  0331B2  move.w   d1, $6bf0(a5)
loc_0331B6:
  0331B6  moveq    #$0, d0
  0331B8  move.b   $27eb(a5), d0
  0331BC  cmpi.b   #$7, $2849(a5)
  0331C2  beq.b    $331d6
  0331C4  cmpi.b   #$d, d0
  0331C8  bcs.w    $331d6
  0331CC  move.l   #$87f18, $500(a5)
  0331D4  rts      
loc_0331D6:
  0331D6  move.l   $2796(a5), d1
  0331DA  bset.b   d0, d1
  0331DC  move.l   d1, $2796(a5)
  0331E0  lea.l    $b4c4e.l, a0
  0331E6  moveq    #$0, d1
  0331E8  move.w   (a0, d1.w), d1
  0331EC  lea.l    (a0, d1.w), a0
  0331F0  move.w   d0, d1
  0331F2  add.w    d1, d1
  0331F4  move.w   (a0, d1.w), d1
  0331F8  lea.l    (a0, d1.w), a0
  0331FC  lea.l    $6be8(a5), a1
  033200  moveq    #$0, d2
  033202  move.b   (a0)+, d2
  033204  bsr.w    $33290                     ; comum_marca_bit
  033208  move.b   (a0)+, d2
  03320A  bsr.w    $33290                     ; comum_marca_bit
  03320E  move.b   (a0)+, d2
  033210  bsr.w    $33290                     ; comum_marca_bit
  033214  andi.b   #$3f, $6be6(a5)
  03321A  cmpi.b   #$7, $2849(a5)
  033220  beq.b    $3323c
  033222  cmpi.b   #$6, $2849(a5)
  033228  beq.b    $3323c
  03322A  cmpi.b   #$8, $2849(a5)
  033230  beq.b    $3323c
  033232  jsr      $332b0(pc)                 ; conta_times_vencidos
  033236  nop      
  033238  bra.w    $3323c
loc_03323C:
  03323C  cmpi.b   #$b, $2849(a5)
  033242  bne.b    $33248
  033244  bra.w    $33132
loc_033248:
  033248  lea.l    $100(a5), a4
  03324C  btst.b   #$0, $6c35(a5)
  033252  bne.b    $33258
  033254  lea.l    $300(a5), a4
loc_033258:
  033258  moveq    #$0, d0
  03325A  move.b   $170(a4), d0               ; o.cpu
  03325E  andi.b   #$1, d0
  033262  bclr.b   d0, $6be7(a5)
  033266  addq.b   #$2, d0
  033268  bclr.b   d0, $6be7(a5)
  03326C  cmpi.l   #$8d360, $536(a5)
  033274  beq.b    $33284
  033276  jsr      $33d0.w                    ; limpa_objetos
  03327A  jsr      $c004c8.l
  033280  jsr      $7c58.w                    ; desliga_planos
loc_033284:
  033284  move.l   #$274e0, $500(a5)
  03328C  rts      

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
  033466  bne.w    $33f3c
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
  0334C6  beq.w    $33f3c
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
  033544  bne.w    $33f3c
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
  0335C2  bra.w    $33f3c
        ; ...
loc_033F3C:
  033F3C  bsr.w    $34170                     ; marcas_de_vitoria
  033F40  cmpi.b   #$3, $27f2(a5)
  033F46  beq.w    $3409c
  033F4A  cmpi.b   #$7, $2849(a5)
  033F50  bne.b    $33f5a
  033F52  bsr.w    $33fe8                     ; pontos_ou_challenger
  033F56  bra.w    $34294
loc_033F5A:
  033F5A  cmpi.b   #$6, $2849(a5)
  033F60  beq.w    $34294
  033F64  move.l   $fc(a4), d0
  033F68  cmp.l    $100(a4), d0
  033F6C  beq.w    $34294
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
  033FDC  bmi.w    $34294
  033FE0  jsr      $6ec6.w                    ; motor_006ec6
  033FE4  bra.w    $34294
        ; ...
loc_03409C:
  03409C  move.w   $10a(a4), d7
  0340A0  cmp.w    $10c(a4), d7
  0340A4  beq.w    $34294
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
  03414C  bra.w    $34294
        ; ...
loc_034294:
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
  0342BC  beq.w    $34526
  0342C0  tst.w    (a2)
  0342C2  bne.w    $34526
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
  0344DC  bne.w    $34526
  0344E0  move.w   #$ffff, (a2)
  0344E4  bra.w    $34526
        ; ...
loc_034526:
  034526  lea.l    $6cd1(a5), a1
  03452A  move.b   $170(a4), d0               ; o.cpu
  03452E  andi.w   #$7f, d0
  034532  tst.b    (a1, d0.w)
  034536  bne.w    $3480c
  03453A  cmpi.b   #$6, $2849(a5)
  034540  beq.w    $3454e
  034544  cmpi.b   #$2, $1ec(a4)              ; o.est_1ec
  03454A  beq.w    $3480c
loc_03454E:
  03454E  tst.b    $1d5(a4)                   ; o.modo_extra
  034552  bne.w    $3480c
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
  034582  beq.w    $3480c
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
  0345D4  bra.w    $3480c
        ; ...
loc_03480C:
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

; ----------------------------------------------------------------------
motor_08b6ba:   ; $08B6BA
  08B6BA  lea.l    $5b50(a5), a3
  08B6BE  lea.l    $284a(a5), a6
  08B6C2  btst.b   #$0, $170(a4)              ; o.cpu
  08B6C8  beq.b    $8b6d2
  08B6CA  lea.l    $5b70(a5), a3
  08B6CE  lea.l    $285b(a5), a6
loc_08B6D2:
  08B6D2  move.b   $4(a6), $1a(a3)
  08B6D8  move.b   #$ff, $1b(a3)
  08B6DE  move.b   #$ff, $1c(a3)
  08B6E4  moveq    #$0, d0
  08B6E6  tst.b    $7(a6)
  08B6EA  beq.b    $8b6f0
  08B6EC  ori.b    #$2, d0
loc_08B6F0:
  08B6F0  tst.b    $8(a6)
  08B6F4  beq.b    $8b6fa
  08B6F6  ori.b    #$4, d0
loc_08B6FA:
  08B6FA  tst.b    $9(a6)
  08B6FE  beq.b    $8b704
  08B700  ori.b    #$8, d0
loc_08B704:
  08B704  or.b     d0, $1d(a3)
  08B708  btst.b   #$0, $2849(a5)
  08B70E  beq.b    $8b71c
  08B710  move.b   $5(a6), $1b(a3)
  08B716  move.b   $6(a6), $1c(a3)
loc_08B71C:
  08B71C  rts      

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
motor_0a8070:   ; $0A8070
  0A8070  movem.l  a4, -(a7)
  0A8074  tst.l    $10fe70.l
  0A807A  beq.b    $a8068
  0A807C  movea.l  $10fe70.l, a4
  0A8082  btst.b   #$0, (a4)
  0A8086  bne.b    $a8068
  0A8088  swap     d0
  0A808A  move.w   #$8001, d0
  0A808E  swap     d0
  0A8090  bsr.w    $a80d2                     ; motor_0a80d2
  0A8094  move.w   #$0, ccr
loc_0A8098:
  0A8098  movem.l  (a7)+, a4
  0A809C  rts      
        ; ...
loc_0A8068:
  0A8068  move.w   #$1, ccr
  0A806C  bra.w    $a8098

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
motor_0a861e:   ; $0A861E
  0A861E  movem.l  d0/d2-d3/a0, -(a7)
  0A8622  move.l   $10fe70.l, d0
  0A8628  beq.b    $a8616
  0A862A  movea.l  d0, a0
  0A862C  btst.b   #$0, (a0)
  0A8630  bne.b    $a8616
  0A8632  move.w   #$10, d2
  0A8636  clr.w    d3
  0A8638  move.b   #$93, d0
  0A863C  tst.w    d1
  0A863E  beq.b    $a864a
  0A8640  move.w   #$24, d2
  0A8644  moveq    #$1, d3
  0A8646  move.b   #$9b, d0
loc_0A864A:
  0A864A  jsr      $a8070.l                   ; motor_0a8070
  0A8650  bcs.b    $a8664
  0A8652  move.b   $a8902.l, $f(a0, d2.w)
  0A865A  bset.b   #$2, $8(a0, d3.w)
  0A8660  move.w   #$0, ccr
loc_0A8664:
  0A8664  movem.l  (a7)+, d0/d2-d3/a0
  0A8668  rts      
        ; ...
loc_0A8616:
  0A8616  move.w   #$1, ccr
  0A861A  bra.w    $a8664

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
