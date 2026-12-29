; KOF'98 (68000), rotinas de winner. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
winner_cria:   ; $03262E
  03262E  bsr.w    $2f078                     ; acha_lutador_do_lado
  032632  movea.l  a0, a3
  032634  lea.l    $326b6(pc), a0
  032638  nop      
  03263A  move.w   #$3500, d0
  03263E  jsr      $3434.l                    ; spawn_object
  032644  bsr.w    $316e0                     ; letreiro_prepara_sprite
  032648  move.w   #$44, $c6(a1)
  03264E  btst.b   #$0, $170(a3)
  032654  beq.b    $3265c
  032656  move.w   #$f8, $c6(a1)
loc_03265C:
  03265C  move.w   #$52, $c8(a1)
  032662  move.b   $170(a3), $170(a1)
  032668  move.w   #$c, $72(a1)
  03266E  move.w   #$a0, $24(a1)
  032674  move.w   #$68, $26(a1)
  03267A  move.b   #$10, $3b(a1)
  032680  move.b   #$79, $3a(a1)
  032686  move.w   #$f, $d2(a1)
  03268C  move.w   #$1e, $d4(a1)
  032692  clr.b    $d1(a4)                    ; o.cont_flags
  032696  move.l   #$3269c, (a4)              ; -> winner_espera

; ----------------------------------------------------------------------
winner_espera:   ; $03269C
  03269C  tst.b    $d1(a4)                    ; o.cont_flags
  0326A0  bne.b    $326a4
  0326A2  rts      
loc_0326A4:
  0326A4  move.l   #$326aa, (a4)              ; -> winner_fim

; ----------------------------------------------------------------------
winner_fim:   ; $0326AA
  0326AA  movea.l  $84(a4), a0                ; o.pai
  0326AE  addq.b   #$1, $d1(a0)
  0326B2  jmp      $34a8.w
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
winner_cria_6_letras:   ; $0326B6
  0326B6  lea.l    $32716(pc), a3
  0326BA  lea.l    $32722(pc), a2
  0326BE  lea.l    $3272e(pc), a0
  0326C2  moveq    #$0, d0
  0326C4  moveq    #$0, d1
  0326C6  moveq    #$5, d7
loc_0326C8:
  0326C8  movem.l  d0-d1/d7/a0, -(a7)
  0326CC  lea.l    $32d0e(pc), a0
  0326D0  move.w   #$d000, d0
  0326D4  jsr      $3434.l                    ; spawn_object
  0326DA  bsr.w    $316e0                     ; letreiro_prepara_sprite
  0326DE  movem.l  (a7)+, d0-d1/d7/a0
  0326E2  ori.b    #$10, $3b(a1)
  0326E8  move.w   #$68, $26(a1)
  0326EE  move.w   (a3, d0.w), $72(a1)
  0326F4  move.w   (a2, d0.w), $24(a1)
  0326FA  move.w   (a0, d0.w), $c2(a1)
  032700  move.b   d1, $ce(a1)
  032704  addq.w   #$2, d0
  032706  addq.w   #$1, d1
  032708  dbra     d7, $326c8
  03270C  move.l   #$3273a, (a4)              ; -> winner_grande_espera
  032712  bra.w    $3273a                     ; winner_grande_espera

; ----------------------------------------------------------------------
winner_grande_espera:   ; $03273A
  03273A  cmpi.b   #$6, $d1(a4)               ; o.cont_flags
  032740  bcc.b    $32744
  032742  rts      
loc_032744:
  032744  btst.b   #$6, $283f(a5)
  03274A  bne.w    $32760                     ; winner_grande_acende
  03274E  move.b   #$fe, $3a(a4)
  032754  move.w   #$2, $d2(a4)               ; o.acao_a
  03275A  move.l   #$32760, (a4)              ; -> winner_grande_acende

; ----------------------------------------------------------------------
winner_grande_acende:   ; $032760
  032760  btst.b   #$6, $283f(a5)
  032766  bne.w    $3277e
  03276A  subq.w   #$1, $d2(a4)               ; o.acao_a
  03276E  bpl.w    $31860
  032772  move.b   #$fd, $3a(a4)
  032778  move.w   #$2, $d2(a4)               ; o.acao_a
loc_03277E:
  03277E  move.l   #$32784, (a4)              ; -> winner_grande_clarao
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
winner_grande_clarao:   ; $032784
  032784  subq.w   #$1, $d2(a4)               ; o.acao_a
  032788  bpl.w    $31860
  03278C  move.b   #$7e, $3a(a4)
  032792  lea.l    $8da2e.l, a0
  032798  move.w   #$3500, d0
  03279C  jsr      $3434.l                    ; spawn_object
  0327A2  move.l   a4, $84(a1)
  0327A6  move.w   #$1, $d4(a1)
  0327AC  btst.b   #$6, $283f(a5)
  0327B2  beq.w    $327ba
  0327B6  clr.w    $d4(a1)
loc_0327BA:
  0327BA  move.w   #$f58, $c2(a1)
  0327C0  move.w   #$7e, $c4(a1)
  0327C6  move.w   #$0, $c6(a1)
  0327CC  move.w   #$f60, $c8(a1)
  0327D2  move.w   #$4a8, d0
  0327D6  jsr      $7a98.w                    ; play_sound
  0327DA  move.l   #$327e0, (a4)              ; -> winner_grande_segura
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
winner_grande_segura:   ; $0327E0
  0327E0  cmpi.b   #$7, $d1(a4)               ; o.cont_flags
  0327E6  bcs.w    $31860
  0327EA  btst.b   #$0, $283d(a5)
  0327F0  bne.w    $327fa
  0327F4  ori.b    #$1, $2841(a5)
loc_0327FA:
  0327FA  btst.b   #$6, $283f(a5)
  032800  bne.w    $3280a
  032804  move.w   #$1e, $d2(a4)              ; o.acao_a
loc_03280A:
  03280A  move.l   #$32810, (a4)              ; -> winner_grande_solta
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
winner_grande_solta:   ; $032810
  032810  subq.w   #$1, $d2(a4)               ; o.acao_a
  032814  bpl.w    $31860
  032818  moveq    #$0, d0
  03281A  moveq    #$0, d1
  03281C  move.w   $24(a4), d0
  032820  move.w   $26(a4), d1
  032824  moveq    #$0, d2
  032826  move.w   $c6(a4), d2
  03282A  moveq    #$0, d3
  03282C  move.w   $c8(a4), d3
  032830  swap     d0
  032832  swap     d1
  032834  swap     d2
  032836  swap     d3
  032838  jsr      $3822.l                    ; motor_003822
  03283E  move.w   d0, $c2(a4)                ; o.acao_e
  032842  swap     d1
  032844  move.w   d1, $d4(a4)                ; o.acao_b
  032848  moveq    #$c, d0
  03284A  swap     d0
  03284C  move.w   $c2(a4), d1                ; o.acao_e
  032850  jsr      $3662.l                    ; polar_to_xy
  032856  move.l   d4, $50(a4)                ; o.vel_x
  03285A  move.l   d5, $54(a4)                ; o.freio_x
  03285E  move.l   #$32864, (a4)              ; -> winner_grande_encolhe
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
winner_grande_encolhe:   ; $032864
  032864  btst.b   #$6, $283f(a5)
  03286A  bne.w    $32960
  03286E  move.w   $50(a4), d4                ; o.vel_x
  032872  move.w   $54(a4), d5                ; o.freio_x
  032876  add.w    d4, $24(a4)
  03287A  add.w    d5, $26(a4)
  03287E  moveq    #$20, d0
  032880  bsr.w    $30e3c                     ; zoom_x_subtrai
  032884  moveq    #$0, d1
  032886  move.b   $2f(a4), d1
  03288A  subi.w   #$12, d1
  03288E  cmpi.w   #$67, d1
  032892  bge.b    $32898
  032894  move.b   #$67, d1
loc_032898:
  032898  move.b   d1, $2f(a4)
  03289C  move.w   $c6(a4), d0
  0328A0  btst.b   #$0, $170(a4)              ; o.cpu
  0328A6  bne.b    $328b2
  0328A8  cmp.w    $24(a4), d0
  0328AC  blt.w    $31860
  0328B0  bra.b    $328ba
loc_0328B2:
  0328B2  cmp.w    $24(a4), d0
  0328B6  bgt.w    $31860
loc_0328BA:
  0328BA  move.w   d0, $24(a4)
  0328BE  move.l   #$328c4, (a4)              ; -> winner_troca_espera
        ; ...
loc_032960:
  032960  clr.w    $d4(a4)                    ; o.acao_b
  032964  clr.b    $d1(a4)                    ; o.cont_flags
  032968  tst.b    $6cc6(a5)
  03296C  beq.b    $329a4
  03296E  cmpi.b   #$7, $2849(a5)
  032974  beq.b    $329a4
  032976  lea.l    $32a74(pc), a0
  03297A  nop      
  03297C  move.w   #$3500, d0
  032980  jsr      $3434.l                    ; spawn_object
  032986  move.l   a4, $84(a1)
  03298A  lea.l    $32a74(pc), a0
  03298E  nop      
  032990  move.w   #$3500, d0
  032994  jsr      $3434.l                    ; spawn_object
  03299A  move.l   a4, $84(a1)
  03299E  move.b   #$1, $170(a1)
loc_0329A4:
  0329A4  move.l   #$329b4, (a4)              ; -> winner_pequeno_clarao
  0329AA  bra.w    $329b4                     ; winner_pequeno_clarao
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
winner_troca_espera:   ; $0328C4
  0328C4  btst.b   #$6, $283f(a5)
  0328CA  bne.w    $32960
  0328CE  move.w   #$18, d0
  0328D2  bsr.w    $30e3c                     ; zoom_x_subtrai
  0328D6  tst.w    d1
  0328D8  beq.w    $31860
  0328DC  move.w   #$3, $d2(a4)               ; o.acao_a
  0328E2  clr.w    $d2(a4)                    ; o.acao_a
  0328E6  move.l   #$328ec, (a4)              ; -> winner_vira_pequeno
        ; ...
loc_032960:
  032960  clr.w    $d4(a4)                    ; o.acao_b
  032964  clr.b    $d1(a4)                    ; o.cont_flags
  032968  tst.b    $6cc6(a5)
  03296C  beq.b    $329a4
  03296E  cmpi.b   #$7, $2849(a5)
  032974  beq.b    $329a4
  032976  lea.l    $32a74(pc), a0
  03297A  nop      
  03297C  move.w   #$3500, d0
  032980  jsr      $3434.l                    ; spawn_object
  032986  move.l   a4, $84(a1)
  03298A  lea.l    $32a74(pc), a0
  03298E  nop      
  032990  move.w   #$3500, d0
  032994  jsr      $3434.l                    ; spawn_object
  03299A  move.l   a4, $84(a1)
  03299E  move.b   #$1, $170(a1)
loc_0329A4:
  0329A4  move.l   #$329b4, (a4)              ; -> winner_pequeno_clarao
  0329AA  bra.w    $329b4                     ; winner_pequeno_clarao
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
winner_vira_pequeno:   ; $0328EC
  0328EC  btst.b   #$6, $283f(a5)
  0328F2  bne.w    $32960
  0328F6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0328FA  bpl.w    $31860
  0328FE  move.w   #$cb, $72(a4)              ; o.acao
  032904  move.b   #$79, $3a(a4)
  03290A  move.b   #$ff, $2f(a4)
  032910  move.l   #$32916, (a4)              ; -> winner_pequeno_vai_ao_canto
        ; ...
loc_032960:
  032960  clr.w    $d4(a4)                    ; o.acao_b
  032964  clr.b    $d1(a4)                    ; o.cont_flags
  032968  tst.b    $6cc6(a5)
  03296C  beq.b    $329a4
  03296E  cmpi.b   #$7, $2849(a5)
  032974  beq.b    $329a4
  032976  lea.l    $32a74(pc), a0
  03297A  nop      
  03297C  move.w   #$3500, d0
  032980  jsr      $3434.l                    ; spawn_object
  032986  move.l   a4, $84(a1)
  03298A  lea.l    $32a74(pc), a0
  03298E  nop      
  032990  move.w   #$3500, d0
  032994  jsr      $3434.l                    ; spawn_object
  03299A  move.l   a4, $84(a1)
  03299E  move.b   #$1, $170(a1)
loc_0329A4:
  0329A4  move.l   #$329b4, (a4)              ; -> winner_pequeno_clarao
  0329AA  bra.w    $329b4                     ; winner_pequeno_clarao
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
winner_pequeno_vai_ao_canto:   ; $032916
  032916  btst.b   #$6, $283f(a5)
  03291C  bne.w    $32960
  032920  move.w   #$18, d0
  032924  bsr.w    $30e0c                     ; zoom_x_soma
  032928  tst.w    d1
  03292A  beq.w    $31860
  03292E  clr.b    $ce(a4)
  032932  move.l   #$3293c, (a4)              ; -> winner_pequeno_cresce
  032938  bra.w    $31860
        ; ...
loc_032960:
  032960  clr.w    $d4(a4)                    ; o.acao_b
  032964  clr.b    $d1(a4)                    ; o.cont_flags
  032968  tst.b    $6cc6(a5)
  03296C  beq.b    $329a4
  03296E  cmpi.b   #$7, $2849(a5)
  032974  beq.b    $329a4
  032976  lea.l    $32a74(pc), a0
  03297A  nop      
  03297C  move.w   #$3500, d0
  032980  jsr      $3434.l                    ; spawn_object
  032986  move.l   a4, $84(a1)
  03298A  lea.l    $32a74(pc), a0
  03298E  nop      
  032990  move.w   #$3500, d0
  032994  jsr      $3434.l                    ; spawn_object
  03299A  move.l   a4, $84(a1)
  03299E  move.b   #$1, $170(a1)
loc_0329A4:
  0329A4  move.l   #$329b4, (a4)              ; -> winner_pequeno_clarao
  0329AA  bra.w    $329b4                     ; winner_pequeno_clarao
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
winner_pequeno_cresce:   ; $03293C
  03293C  btst.b   #$6, $283f(a5)
  032942  bne.w    $32960
  032946  moveq    #$0, d0
  032948  move.b   $ce(a4), d0
  03294C  move.b   $329ae(pc, d0.w), $3a(a4)
  032952  addq.b   #$1, $ce(a4)
  032956  cmpi.b   #$79, $3a(a4)
  03295C  bne.w    $31860
loc_032960:
  032960  clr.w    $d4(a4)                    ; o.acao_b
  032964  clr.b    $d1(a4)                    ; o.cont_flags
  032968  tst.b    $6cc6(a5)
  03296C  beq.b    $329a4
  03296E  cmpi.b   #$7, $2849(a5)
  032974  beq.b    $329a4
  032976  lea.l    $32a74(pc), a0
  03297A  nop      
  03297C  move.w   #$3500, d0
  032980  jsr      $3434.l                    ; spawn_object
  032986  move.l   a4, $84(a1)
  03298A  lea.l    $32a74(pc), a0
  03298E  nop      
  032990  move.w   #$3500, d0
  032994  jsr      $3434.l                    ; spawn_object
  03299A  move.l   a4, $84(a1)
  03299E  move.b   #$1, $170(a1)
loc_0329A4:
  0329A4  move.l   #$329b4, (a4)              ; -> winner_pequeno_clarao
  0329AA  bra.w    $329b4                     ; winner_pequeno_clarao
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
winner_pequeno_clarao:   ; $0329B4
  0329B4  subq.w   #$1, $d4(a4)               ; o.acao_b
  0329B8  bpl.w    $31860
  0329BC  lea.l    $8da2e.l, a0
  0329C2  move.w   #$3500, d0
  0329C6  jsr      $3434.l                    ; spawn_object
  0329CC  move.l   a4, $84(a1)
  0329D0  move.w   #$1, $d4(a1)
  0329D6  btst.b   #$6, $283f(a5)
  0329DC  beq.w    $329e4
  0329E0  clr.w    $d4(a1)
loc_0329E4:
  0329E4  move.w   #$79, $c4(a1)
  0329EA  move.w   #$0, $c6(a1)
  0329F0  move.w   #$ea0, $c2(a1)
  0329F6  move.w   #$ea8, $c8(a1)
  0329FC  btst.b   #$0, $170(a4)              ; o.cpu
  032A02  beq.b    $32a10
  032A04  move.w   #$ea8, $c2(a1)
  032A0A  move.w   #$eb0, $c8(a1)
loc_032A10:
  032A10  move.l   #$32a16, (a4)              ; -> winner_pequeno_parado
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
winner_pequeno_parado:   ; $032A16
  032A16  tst.b    $d1(a4)                    ; o.cont_flags
  032A1A  beq.w    $31860
  032A1E  btst.b   #$6, $283f(a5)
  032A24  bne.w    $32a34                     ; winner_pequeno_segura
  032A28  move.w   #$1e, $d2(a4)              ; o.acao_a
  032A2E  move.l   #$32a34, (a4)              ; -> winner_pequeno_segura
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
winner_pequeno_segura:   ; $032A34
  032A34  btst.b   #$6, $283f(a5)
  032A3A  bne.w    $32a62
  032A3E  subq.w   #$1, $d2(a4)               ; o.acao_a
  032A42  bpl.w    $31860
  032A46  movea.l  $84(a4), a0                ; o.pai
  032A4A  addq.b   #$1, $d1(a0)
  032A4E  move.l   #$32a54, (a4)              ; -> winner_pequeno_some
        ; ...
loc_032A62:
  032A62  jmp      $34a8.l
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

; ----------------------------------------------------------------------
winner_pequeno_some:   ; $032A54
  032A54  move.b   #$40, d0
  032A58  bsr.w    $30e3c                     ; zoom_x_subtrai
  032A5C  tst.w    d1
  032A5E  beq.w    $31860
  032A62  jmp      $34a8.l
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

; ----------------------------------------------------------------------
winner_letra_inicio:   ; $032D0E
  032D0E  btst.b   #$6, $283f(a5)
  032D14  bne.w    $32df4
  032D18  cmpi.b   #$3, $ce(a4)
  032D1E  bcc.b    $32d34
  032D20  move.l   #$0, $50(a4)               ; o.vel_x
  032D28  move.l   #$1e000, $ca(a4)
  032D30  bra.w    $32d44
loc_032D34:
  032D34  move.l   #$0, $50(a4)               ; o.vel_x
  032D3C  move.l   #$fffe2000, $ca(a4)
loc_032D44:
  032D44  lea.l    $32a68(pc), a0
  032D48  moveq    #$0, d0
  032D4A  move.b   $ce(a4), d0
  032D4E  add.w    d0, d0
  032D50  move.w   (a0, d0.w), $d2(a4)        ; o.acao_a
  032D56  move.l   #$32d5c, (a4)              ; -> winner_letra_atraso
        ; ...
loc_032DF4:
  032DF4  move.w   $c2(a4), $24(a4)           ; o.acao_e
  032DFA  movea.l  $84(a4), a0                ; o.pai
  032DFE  addq.b   #$1, $d1(a0)
  032E02  move.l   #$32e08, (a4)              ; -> winner_letra_some

; ----------------------------------------------------------------------
winner_letra_atraso:   ; $032D5C
  032D5C  btst.b   #$6, $283f(a5)
  032D62  bne.w    $32df4
  032D66  subq.w   #$1, $d2(a4)               ; o.acao_a
  032D6A  bpl.w    $31860
  032D6E  move.l   #$32d74, (a4)              ; -> winner_letra_voa
        ; ...
loc_032DF4:
  032DF4  move.w   $c2(a4), $24(a4)           ; o.acao_e
  032DFA  movea.l  $84(a4), a0                ; o.pai
  032DFE  addq.b   #$1, $d1(a0)
  032E02  move.l   #$32e08, (a4)              ; -> winner_letra_some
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
winner_letra_voa:   ; $032D74
  032D74  btst.b   #$6, $283f(a5)
  032D7A  bne.w    $32df4
  032D7E  move.l   $ca(a4), d0
  032D82  add.l    d0, $50(a4)                ; o.vel_x
  032D86  move.w   $50(a4), d0                ; o.vel_x
  032D8A  add.w    d0, $24(a4)
  032D8E  move.w   $c2(a4), d0                ; o.acao_e
  032D92  cmpi.b   #$3, $ce(a4)
  032D98  bcc.b    $32da4
  032D9A  cmp.w    $24(a4), d0
  032D9E  bgt.w    $31860
  032DA2  bra.b    $32dac
loc_032DA4:
  032DA4  cmp.w    $24(a4), d0
  032DA8  blt.w    $31860
loc_032DAC:
  032DAC  move.w   d0, $24(a4)
  032DB0  clr.b    $c6(a4)
  032DB4  move.l   #$32dba, (a4)              ; -> winner_letra_chega
        ; ...
loc_032DF4:
  032DF4  move.w   $c2(a4), $24(a4)           ; o.acao_e
  032DFA  movea.l  $84(a4), a0                ; o.pai
  032DFE  addq.b   #$1, $d1(a0)
  032E02  move.l   #$32e08, (a4)              ; -> winner_letra_some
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
winner_letra_chega:   ; $032DBA
  032DBA  btst.b   #$6, $283f(a5)
  032DC0  bne.w    $32df4
  032DC4  lea.l    $32e1c(pc), a0
  032DC8  nop      
  032DCA  moveq    #$0, d0
  032DCC  move.b   $c6(a4), d0
  032DD0  add.w    d0, d0
  032DD2  move.w   (a0, d0.w), d0
  032DD6  addq.b   #$1, $c6(a4)
  032DDA  tst.w    d0
  032DDC  bmi.b    $32df4
  032DDE  cmpi.b   #$3, $ce(a4)
  032DE4  bcs.b    $32de8
  032DE6  neg.w    d0
loc_032DE8:
  032DE8  add.w    $c2(a4), d0                ; o.acao_e
  032DEC  move.w   d0, $24(a4)
  032DF0  bra.w    $31860
loc_032DF4:
  032DF4  move.w   $c2(a4), $24(a4)           ; o.acao_e
  032DFA  movea.l  $84(a4), a0                ; o.pai
  032DFE  addq.b   #$1, $d1(a0)
  032E02  move.l   #$32e08, (a4)              ; -> winner_letra_some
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
winner_letra_some:   ; $032E08
  032E08  movea.l  $84(a4), a0                ; o.pai
  032E0C  cmpi.b   #$6, $d1(a0)
  032E12  bcs.w    $31860
  032E16  jmp      $34a8.l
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
