; KOF'98 (68000), rotinas de counter_critical. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
aviso_cria:   ; $01A92A
  01A92A  tst.b    $283e(a5)
  01A92E  bmi.w    $1a950
  01A932  lea.l    $1a954(pc), a0
  01A936  nop      
  01A938  move.w   #$3000, d0
  01A93C  jsr      $3434.l                    ; spawn_object
  01A942  move.l   a4, $84(a1)
  01A946  move.b   $170(a4), $170(a1)         ; o.cpu
  01A94C  moveq    #$0, d0
  01A94E  rts      
loc_01A950:
  01A950  moveq    #$1, d0
  01A952  rts      

; ----------------------------------------------------------------------
aviso_inicio_branco:   ; $01A954
  01A954  lea.l    $1aa6c(pc), a0
  01A958  nop      
  01A95A  move.w   $d2(a4), d0                ; o.acao_a
  01A95E  add.w    d0, d0
  01A960  add.w    d0, d0
  01A962  move.l   (a0, d0.w), $c2(a4)        ; o.acao_e
  01A968  move.w   #$1b, d0
  01A96C  move.w   #$20, $d8(a4)              ; o.acao_d
  01A972  btst.b   #$0, $170(a4)              ; o.cpu
  01A978  beq.w    $1a984
  01A97C  move.w   #$2, d0
  01A980  neg.w    $d8(a4)                    ; o.acao_d
loc_01A984:
  01A984  move.w   #$a, d1
  01A988  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A98E  swap     d0
  01A990  move.w   d0, $d4(a4)                ; o.acao_b
  01A994  move.b   #$e, $64fc(a5)
  01A99A  movea.l  $c2(a4), a0                ; o.acao_e
  01A99E  jsr      $73b2.l                    ; fix_desenha_mapa
  01A9A4  move.w   #$2, $32(a4)
  01A9AA  move.l   #$1a9b0, (a4)              ; -> aviso_cor_f

; ----------------------------------------------------------------------
aviso_cor_f:   ; $01A9B0
  01A9B0  tst.b    $283e(a5)
  01A9B4  bmi.w    $1aa66
  01A9B8  subq.w   #$1, $32(a4)
  01A9BC  bpl.w    $16524
  01A9C0  move.w   $d4(a4), d0                ; o.acao_b
  01A9C4  move.b   #$f, $64fc(a5)
  01A9CA  movea.l  $c2(a4), a0                ; o.acao_e
  01A9CE  jsr      $73b2.l                    ; fix_desenha_mapa
  01A9D4  move.w   #$2, $32(a4)
  01A9DA  move.l   #$1a9e0, (a4)              ; -> aviso_segura
        ; ...
loc_01AA66:
  01AA66  jmp      $34a8.l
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
loc_016524:
  016524  rts      

; ----------------------------------------------------------------------
aviso_segura:   ; $01A9E0
  01A9E0  tst.b    $283e(a5)
  01A9E4  bmi.w    $1aa66
  01A9E8  subq.w   #$1, $32(a4)
  01A9EC  bpl.w    $16524
  01A9F0  move.w   #$30, $32(a4)
  01A9F6  move.l   #$1a9fc, (a4)              ; -> aviso_mostra
        ; ...
loc_01AA66:
  01AA66  jmp      $34a8.l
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
loc_016524:
  016524  rts      

; ----------------------------------------------------------------------
aviso_mostra:   ; $01A9FC
  01A9FC  tst.b    $283e(a5)
  01AA00  bmi.w    $1aa66
  01AA04  move.w   $d4(a4), d0                ; o.acao_b
  01AA08  move.b   #$ff, $64fc(a5)
  01AA0E  movea.l  $c2(a4), a0                ; o.acao_e
  01AA12  jsr      $73b2.l                    ; fix_desenha_mapa
  01AA18  subq.w   #$1, $32(a4)
  01AA1C  bpl.w    $16524
  01AA20  move.w   #$10, $32(a4)
  01AA26  move.l   #$1aa2c, (a4)              ; -> aviso_desliza_para_fora
        ; ...
loc_01AA66:
  01AA66  jmp      $34a8.l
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
loc_016524:
  016524  rts      

; ----------------------------------------------------------------------
aviso_desliza_para_fora:   ; $01AA2C
  01AA2C  tst.b    $283e(a5)
  01AA30  bmi.w    $1aa66
  01AA34  move.w   $d4(a4), d0                ; o.acao_b
  01AA38  moveq    #$a, d2
  01AA3A  moveq    #$2, d3
  01AA3C  jsr      $722a.l                    ; fix_apaga_bloco_2
  01AA42  move.w   $d8(a4), d0                ; o.acao_d
  01AA46  add.w    d0, $d4(a4)                ; o.acao_b
  01AA4A  move.b   #$ff, $64fc(a5)
  01AA50  move.w   $d4(a4), d0                ; o.acao_b
  01AA54  movea.l  $c2(a4), a0                ; o.acao_e
  01AA58  jsr      $73ec.l                    ; fix_desenha_mapa_2
  01AA5E  subq.w   #$1, $32(a4)
  01AA62  bpl.w    $16524
loc_01AA66:
  01AA66  jmp      $34a8.l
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
loc_016524:
  016524  rts      
