; KOF'98 (68000), rotinas de rush_hits. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
hits_soma_1_bcd:   ; $01A4E0
  01A4E0  moveq    #$1, d0
  01A4E2  move.b   $1b0(a4), d1               ; o.hits
  01A4E6  move.w   #$4, ccr
  01A4EA  abcd.b   d0, d1
  01A4EC  move.b   d1, $1b0(a4)               ; o.hits
  01A4F0  rts      

; ----------------------------------------------------------------------
hits_subtrai_1_bcd:   ; $01A4F2
  01A4F2  moveq    #$1, d0
  01A4F4  move.b   $1b0(a4), d1               ; o.hits
  01A4F8  move.w   #$4, ccr
  01A4FC  sbcd.b   d0, d1
  01A4FE  move.b   d1, $1b0(a4)               ; o.hits
  01A502  rts      

; ----------------------------------------------------------------------
rush_atualiza:   ; $01A504
  01A504  tst.b    $283e(a5)
  01A508  bmi.w    $16524
  01A50C  tst.b    $1cf(a4)
  01A510  bne.w    $1a562
  01A514  cmpi.b   #$2, $1b0(a4)              ; o.hits
  01A51A  bcs.w    $1a546
  01A51E  ori.b    #$20, $e4(a4)              ; o.est4
  01A524  move.b   $1b0(a4), d0               ; o.hits
  01A528  cmp.b    $1ce(a4), d0
  01A52C  beq.w    $1a5a2
  01A530  move.b   d0, $1ce(a4)
  01A534  move.w   #$1600, $1d0(a4)
  01A53A  move.b   $1b0(a4), d7               ; o.hits
  01A53E  jsr      $1a5a4(pc)                 ; rush_desenha
  01A542  nop      
  01A544  rts      
loc_01A546:
  01A546  bclr.b   #$5, $e4(a4)               ; o.est4
  01A54C  beq.w    $1a5a2
  01A550  move.b   $1ce(a4), $1d2(a4)
  01A556  clr.b    $1ce(a4)
  01A55A  move.b   #$d, $1cf(a4)
  01A560  rts      
loc_01A562:
  01A562  move.w   #$1600, $1d0(a4)
  01A568  btst.b   #$1, $1d3(a4)
  01A56E  beq.w    $1a578
  01A572  move.w   #$f600, $1d0(a4)
loc_01A578:
  01A578  move.b   $1d2(a4), d7
  01A57C  jsr      $1a5a4(pc)                 ; rush_desenha
  01A580  nop      
  01A582  subq.b   #$1, $1cf(a4)
  01A586  bne.w    $1a5a2
  01A58A  move.w   $1ca(a4), d0
  01A58E  move.w   $1cc(a4), d1
  01A592  subq.w   #$1, d1
  01A594  move.w   #$a, d2
  01A598  move.w   #$2, d3
  01A59C  jsr      $71f4.l                    ; fix_apaga_bloco
loc_01A5A2:
  01A5A2  rts      
        ; ...
loc_016524:
  016524  rts      

; ----------------------------------------------------------------------
rush_desenha:   ; $01A5A4
  01A5A4  move.w   $1ca(a4), d0
  01A5A8  move.w   $1cc(a4), d1
  01A5AC  movea.l  #$1a76a, a0
  01A5B2  move.w   $1d0(a4), d2
  01A5B6  move.w   #$1, d3
  01A5BA  jsr      $70d6.l                    ; fix_escreve_bloco
  01A5C0  moveq    #$0, d2
  01A5C2  move.w   $1ca(a4), d0
  01A5C6  addq.w   #$4, d0
  01A5C8  move.w   $1cc(a4), d1
  01A5CC  subq.w   #$1, d1
  01A5CE  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A5D4  move.w   $1d0(a4), d0
  01A5D8  moveq    #$0, d1
  01A5DA  move.b   d7, d1
  01A5DC  lsr.b    #$4, d1
  01A5DE  beq.w    $1a5f6
  01A5E2  mulu.w   #$6, d1
  01A5E6  lea.l    $1a782(pc), a0
  01A5EA  nop      
  01A5EC  adda.w   d1, a0
  01A5EE  jsr      $1a72c(pc)                 ; rush_digito_2x3
  01A5F2  nop      
  01A5F4  moveq    #$1, d2
loc_01A5F6:
  01A5F6  move.w   $1ca(a4), d0
  01A5FA  addq.w   #$5, d0
  01A5FC  tst.w    d2
  01A5FE  beq.w    $1a604
  01A602  addq.w   #$1, d0
loc_01A604:
  01A604  move.w   $1cc(a4), d1
  01A608  subq.w   #$1, d1
  01A60A  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A610  move.w   $1d0(a4), d0
  01A614  move.b   d7, d1
  01A616  andi.w   #$f, d1
  01A61A  mulu.w   #$6, d1
  01A61E  lea.l    $1a782(pc), a0
  01A622  nop      
  01A624  adda.w   d1, a0
  01A626  jsr      $1a72c(pc)                 ; rush_digito_2x3
  01A62A  nop      
  01A62C  rts      

; ----------------------------------------------------------------------
rush_objeto_inicio:   ; $01A62E
  01A62E  clr.b    $d2(a4)                    ; o.acao_a
  01A632  move.w   #$2, $d4(a4)               ; o.acao_b
  01A638  btst.b   #$0, $170(a4)              ; o.cpu
  01A63E  bne.w    $1a648
  01A642  move.w   #$1b, $d4(a4)              ; o.acao_b
loc_01A648:
  01A648  move.w   #$8, $d6(a4)               ; o.acao_c
  01A64E  move.l   #$1a654, (a4)              ; -> rush_objeto_mostra

; ----------------------------------------------------------------------
rush_objeto_mostra:   ; $01A654
  01A654  movea.l  $84(a4), a0                ; o.pai
  01A658  move.b   $1b0(a0), d2
  01A65C  beq.w    $1a6fa
  01A660  cmp.b    $d2(a4), d2                ; o.acao_a
  01A664  beq.w    $16524
  01A668  move.b   d2, $d2(a4)                ; o.acao_a
  01A66C  move.w   $d4(a4), d0                ; o.acao_b
  01A670  move.w   $d6(a4), d1                ; o.acao_c
  01A674  movea.l  #$1a76a, a0
  01A67A  move.w   #$1600, d2
  01A67E  move.w   #$1, d3
  01A682  jsr      $70d6.l                    ; fix_escreve_bloco
  01A688  moveq    #$0, d2
  01A68A  move.w   $d4(a4), d0                ; o.acao_b
  01A68E  addq.w   #$4, d0
  01A690  move.w   $d6(a4), d1                ; o.acao_c
  01A694  subq.w   #$1, d1
  01A696  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A69C  move.w   #$1600, d0
  01A6A0  moveq    #$0, d1
  01A6A2  move.b   $d2(a4), d1                ; o.acao_a
  01A6A6  lsr.b    #$4, d1
  01A6A8  beq.w    $1a6c0
  01A6AC  mulu.w   #$6, d1
  01A6B0  lea.l    $1a782(pc), a0
  01A6B4  nop      
  01A6B6  adda.w   d1, a0
  01A6B8  jsr      $1a72c(pc)                 ; rush_digito_2x3
  01A6BC  nop      
  01A6BE  moveq    #$1, d2
loc_01A6C0:
  01A6C0  move.w   $d4(a4), d0                ; o.acao_b
  01A6C4  addq.w   #$5, d0
  01A6C6  tst.w    d2
  01A6C8  beq.w    $1a6ce
  01A6CC  addq.w   #$1, d0
loc_01A6CE:
  01A6CE  move.w   $d6(a4), d1                ; o.acao_c
  01A6D2  subq.w   #$1, d1
  01A6D4  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A6DA  move.w   #$1600, d0
  01A6DE  move.b   $d2(a4), d1                ; o.acao_a
  01A6E2  andi.w   #$f, d1
  01A6E6  mulu.w   #$6, d1
  01A6EA  lea.l    $1a782(pc), a0
  01A6EE  nop      
  01A6F0  adda.w   d1, a0
  01A6F2  jsr      $1a72c(pc)                 ; rush_digito_2x3
  01A6F6  nop      
  01A6F8  rts      
loc_01A6FA:
  01A6FA  move.w   #$8, $d2(a4)               ; o.acao_a
  01A700  move.l   #$1a706, (a4)              ; -> rush_objeto_apaga
        ; ...
loc_016524:
  016524  rts      

; ----------------------------------------------------------------------
rush_objeto_apaga:   ; $01A706
  01A706  subq.w   #$1, $d2(a4)               ; o.acao_a
  01A70A  bpl.w    $16524
  01A70E  move.w   $d4(a4), d0                ; o.acao_b
  01A712  move.w   $d6(a4), d1                ; o.acao_c
  01A716  subq.w   #$1, d1
  01A718  move.w   #$a, d2
  01A71C  move.w   #$2, d3
  01A720  jsr      $71f4.l                    ; fix_apaga_bloco
  01A726  jmp      $34a8.l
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
rush_digito_2x3:   ; $01A72C
  01A72C  lea.l    $3c0000.l, a1
  01A732  move.b   (a0)+, d0
  01A734  move.l   d0, (a1)
  01A736  addi.l   #$200000, d0
  01A73C  move.b   (a0)+, d0
  01A73E  move.l   d0, (a1)
  01A740  subi.l   #$1f0000, d0
  01A746  move.b   (a0)+, d0
  01A748  move.l   d0, (a1)
  01A74A  addi.l   #$200000, d0
  01A750  move.b   (a0)+, d0
  01A752  move.l   d0, (a1)
  01A754  subi.l   #$1f0000, d0
  01A75A  move.b   (a0)+, d0
  01A75C  move.l   d0, (a1)
  01A75E  addi.l   #$200000, d0
  01A764  move.b   (a0), d0
  01A766  move.l   d0, (a1)
  01A768  rts      
