; KOF'98 (68000), rotinas de time_over. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
time_over_sincronismo_0:   ; $031572
  031572  cmpi.b   #$4, $d1(a4)               ; o.cont_flags
  031578  bcc.b    $3157c
  03157A  rts      
loc_03157C:
  03157C  move.w   #$a, $d2(a4)               ; o.acao_a
  031582  move.l   #$31588, (a4)              ; -> time_over_sincronismo_1

; ----------------------------------------------------------------------
time_over_sincronismo_1:   ; $031588
  031588  subq.w   #$1, $d2(a4)               ; o.acao_a
  03158C  bmi.b    $31590
  03158E  rts      
loc_031590:
  031590  move.b   #$fe, $3a(a4)
  031596  move.w   #$2, $d2(a4)               ; o.acao_a
  03159C  move.l   #$315a2, (a4)              ; -> time_over_sincronismo_2

; ----------------------------------------------------------------------
time_over_sincronismo_2:   ; $0315A2
  0315A2  subq.w   #$1, $d2(a4)               ; o.acao_a
  0315A6  bmi.b    $315aa
  0315A8  rts      
loc_0315AA:
  0315AA  move.b   #$fd, $3a(a4)
  0315B0  move.w   #$2, $d2(a4)               ; o.acao_a
  0315B6  move.l   #$315bc, (a4)              ; -> time_over_sincronismo_3

; ----------------------------------------------------------------------
time_over_sincronismo_3:   ; $0315BC
  0315BC  subq.w   #$1, $d2(a4)               ; o.acao_a
  0315C0  bmi.b    $315c4
  0315C2  rts      
loc_0315C4:
  0315C4  move.b   #$ff, $3a(a4)
  0315CA  move.l   #$315d0, (a4)              ; -> time_over_clarao

; ----------------------------------------------------------------------
time_over_clarao:   ; $0315D0
  0315D0  cmpi.b   #$6, $d1(a4)               ; o.cont_flags
  0315D6  bcc.b    $315da
  0315D8  rts      
loc_0315DA:
  0315DA  lea.l    $8da2e.l, a0
  0315E0  move.w   #$3500, d0
  0315E4  jsr      $3434.l                    ; spawn_object
  0315EA  move.l   a4, $84(a1)
  0315EE  move.w   #$1, $d4(a1)
  0315F4  move.w   #$e98, $c2(a1)
  0315FA  move.w   #$76, $c4(a1)
  031600  move.w   #$0, $c6(a1)
  031606  move.w   #$ea0, $c8(a1)
  03160C  move.l   #$31612, (a4)              ; -> time_over_locutor

; ----------------------------------------------------------------------
time_over_locutor:   ; $031612
  031612  cmpi.b   #$7, $d1(a4)               ; o.cont_flags
  031618  bcc.b    $3161c
  03161A  rts      
loc_03161C:
  03161C  move.w   #$1e, $d2(a4)              ; o.acao_a
  031622  move.l   #$31628, (a4)              ; -> time_over_espera

; ----------------------------------------------------------------------
time_over_espera:   ; $031628
  031628  subq.w   #$1, $d2(a4)               ; o.acao_a
  03162C  bmi.b    $31630
  03162E  rts      
loc_031630:
  031630  addq.b   #$1, $d1(a4)               ; o.cont_flags
  031634  move.l   #$3163a, (a4)              ; -> time_over_vencedor_ou_empate

; ----------------------------------------------------------------------
time_over_vencedor_ou_empate:   ; $03163A
  03163A  cmpi.b   #$a, $d1(a4)               ; o.cont_flags
  031640  bcc.b    $31644
  031642  rts      
loc_031644:
  031644  bsr.w    $31b76                     ; comum_quem_venceu
  031648  cmpi.b   #$2, d0
  03164C  beq.w    $316be
  031650  ori.b    #$1, $2841(a5)
  031656  lea.l    $3262e(pc), a0
  03165A  move.w   #$3500, d0
  03165E  jsr      $3434.l                    ; spawn_object
  031664  move.l   a4, $84(a1)
  031668  move.l   a1, $88(a4)
  03166C  move.l   #$31672, (a4)              ; -> time_over_mostra_beat_by
        ; ...
loc_0316BE:
  0316BE  move.w   #$3c, $d2(a4)              ; o.acao_a
  0316C4  move.l   #$316ca, (a4)              ; -> time_over_espera_3

; ----------------------------------------------------------------------
time_over_mostra_beat_by:   ; $031672
  031672  bsr.w    $31e8c                     ; ko_pular_com_botao
  031676  cmpi.b   #$b, $d1(a4)               ; o.cont_flags
  03167C  bcc.b    $31680
  03167E  rts      
loc_031680:
  031680  tst.b    $6cc6(a5)
  031684  beq.b    $316a2
  031686  move.w   #$7049, d2
  03168A  lea.l    $32cbc(pc), a0
  03168E  nop      
  031690  jsr      $75c4.w                    ; fix_texto_grande
  031694  move.w   #$7329, d2
  031698  lea.l    $32cbc(pc), a0
  03169C  nop      
  03169E  jsr      $75c4.w                    ; fix_texto_grande
loc_0316A2:
  0316A2  move.w   #$3c, $d2(a4)              ; o.acao_a
  0316A8  move.l   #$316ae, (a4)              ; -> time_over_espera_2

; ----------------------------------------------------------------------
time_over_espera_2:   ; $0316AE
  0316AE  subq.w   #$1, $d2(a4)               ; o.acao_a
  0316B2  bmi.b    $316b6
  0316B4  rts      
loc_0316B6:
  0316B6  move.l   #$316d2, (a4)              ; -> time_over_fim
  0316BC  rts      

; ----------------------------------------------------------------------
time_over_espera_3:   ; $0316CA
  0316CA  subq.w   #$1, $d2(a4)               ; o.acao_a
  0316CE  bmi.b    $316d2                     ; time_over_fim
  0316D0  rts      

; ----------------------------------------------------------------------
time_over_fim:   ; $0316D2
  0316D2  movea.l  $84(a4), a0                ; o.pai
  0316D6  move.b   #$1, $d1(a0)
  0316DC  jmp      $34a8.w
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
time_over_peca_entra_zoom_y:   ; $03170A
  03170A  move.w   #$30, d0
  03170E  bsr.w    $30e24                     ; zoom_y_soma
  031712  move.l   $c6(a4), d0
  031716  add.l    d0, $54(a4)                ; o.freio_x
  03171A  move.w   $54(a4), d0                ; o.freio_x
  03171E  add.w    d0, $26(a4)
  031722  move.w   $c2(a4), d0                ; o.acao_e
  031726  tst.b    $d1(a4)                    ; o.cont_flags
  03172A  bne.b    $31736
  03172C  cmp.w    $26(a4), d0
  031730  bgt.w    $31860
  031734  bra.b    $3173e
loc_031736:
  031736  cmp.w    $26(a4), d0
  03173A  blt.w    $31860
loc_03173E:
  03173E  move.w   d0, $26(a4)
  031742  clr.b    $ce(a4)
  031746  movea.l  $84(a4), a0                ; o.pai
  03174A  addq.b   #$1, $d1(a0)
  03174E  move.l   #$3178c, (a4)              ; -> time_over_peca_aberta
  031754  bra.w    $31860
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_aberta:   ; $03178C
  03178C  movea.l  $84(a4), a0                ; o.pai
  031790  cmpi.b   #$2, $d1(a0)
  031796  bcs.w    $31860
  03179A  move.l   #$317a0, (a4)              ; -> time_over_peca_abre_x
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_abre_x:   ; $0317A0
  0317A0  move.w   #$30, d0
  0317A4  bsr.w    $30e24                     ; zoom_y_soma
  0317A8  lea.l    $31758(pc), a0
  0317AC  tst.b    $d1(a4)                    ; o.cont_flags
  0317B0  beq.b    $317b6
  0317B2  lea.l    $31772(pc), a0
loc_0317B6:
  0317B6  moveq    #$0, d0
  0317B8  move.b   $ce(a4), d0
  0317BC  add.w    d0, d0
  0317BE  move.w   (a0, d0.w), d0
  0317C2  addq.b   #$1, $ce(a4)
  0317C6  tst.w    d0
  0317C8  bmi.b    $317d2
  0317CA  move.w   d0, $26(a4)
  0317CE  bra.w    $31860
loc_0317D2:
  0317D2  move.b   #$ff, $2f(a4)
  0317D8  movea.l  $84(a4), a0                ; o.pai
  0317DC  addq.b   #$1, $d1(a0)
  0317E0  move.l   #$317ea, (a4)              ; -> time_over_peca_cheia
  0317E6  bra.w    $31860
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_cheia:   ; $0317EA
  0317EA  movea.l  $84(a4), a0                ; o.pai
  0317EE  cmpi.b   #$4, $d1(a0)
  0317F4  bcs.w    $31860
  0317F8  move.l   #$317fe, (a4)              ; -> time_over_peca_ajusta
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_ajusta:   ; $0317FE
  0317FE  movea.l  $84(a4), a0                ; o.pai
  031802  tst.b    $3a(a0)
  031806  beq.b    $31860
  031808  cmpi.b   #$ff, $3a(a0)
  03180E  beq.b    $3181a
  031810  move.b   $3a(a0), $3a(a4)
  031816  bra.w    $31860
loc_03181A:
  03181A  move.b   #$76, $3a(a4)
  031820  movea.l  $84(a4), a0                ; o.pai
  031824  addq.b   #$1, $d1(a0)
  031828  move.l   #$31832, (a4)              ; -> time_over_peca_parada
  03182E  bra.w    $31860
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_parada:   ; $031832
  031832  movea.l  $84(a4), a0                ; o.pai
  031836  cmpi.b   #$8, $d1(a0)
  03183C  bcs.w    $31860
  031840  move.l   #$31846, (a4)              ; -> time_over_peca_fecha
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
time_over_peca_fecha:   ; $031846
  031846  move.b   #$14, d0
  03184A  bsr.w    $30e3c                     ; zoom_x_subtrai
  03184E  tst.w    d1
  031850  beq.w    $31860
  031854  movea.l  $84(a4), a0                ; o.pai
  031858  addq.b   #$1, $d1(a0)
  03185C  jmp      $34a8.w
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
  031864  jmp      $600e.w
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
