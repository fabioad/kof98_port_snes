; KOF'98 (68000), rotinas de perfect. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
perfect_cria:   ; $0320FE
  0320FE  lea.l    $32114(pc), a0
  032102  nop      
  032104  move.w   #$3500, d0
  032108  jsr      $3434.l                    ; spawn_object
  03210E  move.l   a4, $84(a1)
  032112  rts      

; ----------------------------------------------------------------------
perfect_diretor_inicio:   ; $032114
  032114  lea.l    $321e0(pc), a0
  032118  nop      
  03211A  move.w   #$3500, d0
  03211E  jsr      $3434.l                    ; spawn_object
  032124  bsr.w    $316e0                     ; letreiro_prepara_sprite
  032128  move.w   #$cc, $72(a1)
  03212E  move.w   #$a0, $24(a1)
  032134  move.w   #$8c, $26(a1)
  03213A  tst.w    $26(a4)
  03213E  beq.b    $32146
  032140  move.w   $26(a4), $26(a1)
loc_032146:
  032146  move.l   #$ffffff, $c2(a1)
  03214E  clr.b    $d1(a1)
  032152  ori.b    #$10, $3b(a1)
  032158  move.w   #$0, $d2(a4)               ; o.acao_a
  03215E  move.b   #$7a, $c2(a4)              ; o.acao_e
  032164  clr.b    $d1(a4)                    ; o.cont_flags
  032168  move.l   #$32170, (a4)              ; -> perfect_clarao
  03216E  rts      

; ----------------------------------------------------------------------
perfect_clarao:   ; $032170
  032170  subq.w   #$1, $d2(a4)               ; o.acao_a
  032174  bmi.b    $32178
  032176  rts      
loc_032178:
  032178  tst.b    $d1(a4)                    ; o.cont_flags
  03217C  bne.b    $3218c
  03217E  move.b   #$fe, $c2(a4)              ; o.acao_e
  032184  move.w   #$3, $d2(a4)               ; o.acao_a
  03218A  bra.b    $32198
loc_03218C:
  03218C  move.b   #$fd, $c2(a4)              ; o.acao_e
  032192  move.w   #$3, $d2(a4)               ; o.acao_a
loc_032198:
  032198  addq.b   #$1, $d1(a4)               ; o.cont_flags
  03219C  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  0321A2  beq.b    $321a6
  0321A4  rts      
loc_0321A6:
  0321A6  move.w   #$a, $d2(a4)               ; o.acao_a
  0321AC  move.l   #$321b2, (a4)              ; -> perfect_locutor

; ----------------------------------------------------------------------
perfect_locutor:   ; $0321B2
  0321B2  subq.w   #$1, $d2(a4)               ; o.acao_a
  0321B6  bmi.b    $321ba
  0321B8  rts      
loc_0321BA:
  0321BA  move.w   #$4a9, d0
  0321BE  jsr      $7a98.w                    ; play_sound
  0321C2  move.l   #$321c8, (a4)              ; -> perfect_espera

; ----------------------------------------------------------------------
perfect_espera:   ; $0321C8
  0321C8  movea.l  $84(a4), a0                ; o.pai
  0321CC  tst.b    $ce(a0)
  0321D0  bne.b    $321d4
  0321D2  rts      
loc_0321D4:
  0321D4  move.l   #$321dc, (a4)              ; -> perfect_fim
  0321DA  rts      

; ----------------------------------------------------------------------
perfect_fim:   ; $0321DC
  0321DC  jmp      $34a8.w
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
perfect_peca_abre:   ; $0321E0
  0321E0  movea.l  $84(a4), a0                ; o.pai
  0321E4  move.b   $c2(a0), $3a(a4)
  0321EA  cmpi.b   #$3, $d1(a0)
  0321F0  bne.w    $31860
  0321F4  move.b   #$7a, $3a(a4)
  0321FA  move.w   #$ff, $c2(a4)              ; o.acao_e
  032200  move.b   #$1, $ca(a4)
  032206  move.w   #$50, $d2(a4)              ; o.acao_a
  03220C  move.l   #$32212, (a4)              ; -> perfect_peca_parada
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
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
perfect_peca_parada:   ; $032212
  032212  subq.w   #$1, $d2(a4)               ; o.acao_a
  032216  bpl.w    $31860
  03221A  move.l   #$32220, (a4)              ; -> perfect_peca_fecha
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
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w

; ----------------------------------------------------------------------
perfect_peca_fecha:   ; $032220
  032220  bsr.w    $32256                     ; letreiro_encolhe_x
  032224  tst.w    d0
  032226  beq.w    $31860
  03222A  jmp      $34a8.w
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
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
