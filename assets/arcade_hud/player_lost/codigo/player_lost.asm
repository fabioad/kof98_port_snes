; KOF'98 (68000), rotinas de player_lost. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
lost_escolhe_lado:   ; $032A74
  032A74  bsr.w    $2f078                     ; acha_lutador_do_lado
  032A78  move.l   a2, $88(a4)
  032A7C  move.w   $6cc0(a5), d0
  032A80  cmp.w    $6cbe(a5), d0
  032A84  beq.b    $32aa6
  032A86  bgt.w    $32a98
  032A8A  tst.b    $170(a4)                   ; o.cpu
  032A8E  beq.w    $32acc
  032A92  moveq    #$1, d0
  032A94  bra.w    $32ab6
loc_032A98:
  032A98  tst.b    $170(a4)                   ; o.cpu
  032A9C  bne.w    $32acc
  032AA0  moveq    #$0, d0
  032AA2  bra.w    $32ab6
loc_032AA6:
  032AA6  tst.b    $27f2(a5)
  032AAA  beq.b    $32acc
  032AAC  moveq    #$0, d0
  032AAE  tst.b    $170(a4)                   ; o.cpu
  032AB2  beq.b    $32ab6
  032AB4  moveq    #$1, d0
loc_032AB6:
  032AB6  tst.b    $6cd3(a5)
  032ABA  bne.b    $32acc
  032ABC  lea.l    $32ad2(pc), a0
  032AC0  nop      
  032AC2  add.w    d0, d0
  032AC4  add.w    d0, d0
  032AC6  movea.l  (a0, d0.w), a0
  032ACA  jmp      (a0)
loc_032ACC:
  032ACC  jmp      $34a8.l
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
lost_p1_inicio:   ; $032ADA
  032ADA  movea.l  $88(a4), a0
  032ADE  tst.b    $170(a0)
  032AE2  bmi.b    $32acc
  032AE4  cmpi.b   #$2, $1e7(a0)
  032AEA  bcc.b    $32acc
  032AEC  move.l   #$32c3c, $8c(a4)
  032AF4  cmpi.b   #$3, $27f2(a5)
  032AFA  bne.b    $32b04
  032AFC  move.l   #$32c48, $8c(a4)
loc_032B04:
  032B04  move.l   #$32b0a, (a4)              ; -> lost_p1_linha_1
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
loc_032ACC:
  032ACC  jmp      $34a8.l

; ----------------------------------------------------------------------
lost_p1_linha_1:   ; $032B0A
  032B0A  movea.l  $8c(a4), a1
  032B0E  movea.l  (a1)+, a0
  032B10  move.l   a1, $8c(a4)
  032B14  move.w   #$7049, d2
  032B18  move.b   #$c, $64fc(a5)
  032B1E  jsr      $75c4.w                    ; fix_texto_grande
  032B22  move.b   #$ff, $64fc(a5)
  032B28  move.w   #$2, $d2(a4)               ; o.acao_a
  032B2E  move.l   #$32b34, (a4)              ; -> lost_p1_linha_2

; ----------------------------------------------------------------------
lost_p1_linha_2:   ; $032B34
  032B34  subq.w   #$1, $d2(a4)               ; o.acao_a
  032B38  bmi.b    $32b3c
  032B3A  rts      
loc_032B3C:
  032B3C  movea.l  $8c(a4), a1
  032B40  movea.l  (a1)+, a0
  032B42  move.l   a1, $8c(a4)
  032B46  move.w   #$704c, d2
  032B4A  move.b   #$c, $64fc(a5)
  032B50  jsr      $75c4.w                    ; fix_texto_grande
  032B54  move.b   #$ff, $64fc(a5)
  032B5A  move.w   #$2, $d2(a4)               ; o.acao_a
  032B60  move.l   #$32b66, (a4)              ; -> lost_p1_linha_3

; ----------------------------------------------------------------------
lost_p1_linha_3:   ; $032B66
  032B66  subq.w   #$1, $d2(a4)               ; o.acao_a
  032B6A  bmi.b    $32b6e
  032B6C  rts      
loc_032B6E:
  032B6E  movea.l  $8c(a4), a1
  032B72  movea.l  (a1), a0
  032B74  move.w   #$7051, d2
  032B78  jsr      $75c4.w                    ; fix_texto_grande
  032B7C  move.b   #$ff, $64fc(a5)
  032B82  bra.w    $32acc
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
loc_032ACC:
  032ACC  jmp      $34a8.l

; ----------------------------------------------------------------------
lost_p2_inicio:   ; $032B86
  032B86  movea.l  $88(a4), a0
  032B8A  tst.b    $170(a0)
  032B8E  bmi.w    $32acc
  032B92  cmpi.b   #$2, $1e7(a0)
  032B98  bcc.w    $32acc
  032B9C  move.l   #$32c3c, $8c(a4)
  032BA4  cmpi.b   #$3, $27f2(a5)
  032BAA  bne.b    $32bb4
  032BAC  move.l   #$32c54, $8c(a4)
loc_032BB4:
  032BB4  move.l   #$32bba, (a4)              ; -> lost_p2_linha_1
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
loc_032ACC:
  032ACC  jmp      $34a8.l

; ----------------------------------------------------------------------
lost_p2_linha_1:   ; $032BBA
  032BBA  movea.l  $8c(a4), a1
  032BBE  movea.l  (a1)+, a0
  032BC0  move.l   a1, $8c(a4)
  032BC4  move.w   #$73c9, d2
  032BC8  cmpi.b   #$3, $27f2(a5)
  032BCE  bne.b    $32bd4
  032BD0  move.w   #$7329, d2
loc_032BD4:
  032BD4  move.b   #$c, $64fc(a5)
  032BDA  jsr      $75c4.w                    ; fix_texto_grande
  032BDE  move.b   #$ff, $64fc(a5)
  032BE4  move.w   #$2, $d2(a4)               ; o.acao_a
  032BEA  move.l   #$32bf0, (a4)              ; -> lost_p2_linha_2

; ----------------------------------------------------------------------
lost_p2_linha_2:   ; $032BF0
  032BF0  subq.w   #$1, $d2(a4)               ; o.acao_a
  032BF4  bmi.b    $32bf8
  032BF6  rts      
loc_032BF8:
  032BF8  movea.l  $8c(a4), a1
  032BFC  movea.l  (a1)+, a0
  032BFE  move.l   a1, $8c(a4)
  032C02  move.w   #$738c, d2
  032C06  move.b   #$c, $64fc(a5)
  032C0C  jsr      $75c4.w                    ; fix_texto_grande
  032C10  move.b   #$ff, $64fc(a5)
  032C16  move.w   #$2, $d2(a4)               ; o.acao_a
  032C1C  move.l   #$32c22, (a4)              ; -> lost_p2_linha_3

; ----------------------------------------------------------------------
lost_p2_linha_3:   ; $032C22
  032C22  subq.w   #$1, $d2(a4)               ; o.acao_a
  032C26  bmi.b    $32c2a
  032C28  rts      
loc_032C2A:
  032C2A  movea.l  $8c(a4), a1
  032C2E  movea.l  (a1), a0
  032C30  move.w   #$7391, d2
  032C34  jsr      $75c4.w                    ; fix_texto_grande
  032C38  bra.w    $32acc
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
loc_032ACC:
  032ACC  jmp      $34a8.l
