; KOF'98 (68000), rotinas de ready_go. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
ready_cria_letras:   ; $030EAE
  030EAE  subq.w   #$1, $d2(a4)               ; o.acao_a
  030EB2  bmi.b    $30eb6
  030EB4  rts      
loc_030EB6:
  030EB6  bsr.w    $34b12                     ; comum_confere_memoria
  030EBA  lea.l    $30f02(pc), a3
  030EBE  moveq    #$0, d0
  030EC0  moveq    #$0, d1
  030EC2  moveq    #$4, d7
loc_030EC4:
  030EC4  movem.l  d0-d1/d7, -(a7)
  030EC8  lea.l    $3108e(pc), a0
  030ECC  move.w   #$d000, d0
  030ED0  jsr      $3434.l                    ; spawn_object
  030ED6  bsr.w    $316e0                     ; letreiro_prepara_sprite
  030EDA  movem.l  (a7)+, d0-d1/d7
  030EDE  ori.b    #$10, $3b(a1)
  030EE4  move.w   (a3, d0.w), $72(a1)
  030EEA  move.b   d1, $ce(a1)
  030EEE  addq.w   #$2, d0
  030EF0  addq.w   #$1, d1
  030EF2  dbra     d7, $30ec4
  030EF6  clr.b    $3a(a4)
  030EFA  move.l   #$30f0c, (a4)              ; -> ready_espera_letras
  030F00  rts      

; ----------------------------------------------------------------------
ready_espera_letras:   ; $030F0C
  030F0C  cmpi.b   #$5, $d1(a4)               ; o.cont_flags
  030F12  bcc.b    $30f16
  030F14  rts      
loc_030F16:
  030F16  addq.b   #$1, $d1(a4)               ; o.cont_flags
  030F1A  move.l   #$30f20, (a4)              ; -> ready_clarao

; ----------------------------------------------------------------------
ready_clarao:   ; $030F20
  030F20  cmpi.b   #$b, $d1(a4)               ; o.cont_flags
  030F26  bcc.b    $30f2a
  030F28  rts      
loc_030F2A:
  030F2A  move.w   #$49e, d0
  030F2E  jsr      $7a98.w                    ; play_sound
  030F32  lea.l    $8da2e.l, a0
  030F38  move.w   #$3500, d0
  030F3C  jsr      $3434.l                    ; spawn_object
  030F42  move.l   a4, $84(a1)
  030F46  move.w   #$1, $d4(a1)
  030F4C  move.w   #$e80, $c2(a1)
  030F52  move.w   #$74, $c4(a1)
  030F58  move.w   #$0, $c6(a1)
  030F5E  move.w   #$e88, $c8(a1)
  030F64  move.l   #$30f6a, (a4)              ; -> ready_segura

; ----------------------------------------------------------------------
ready_segura:   ; $030F6A
  030F6A  cmpi.b   #$c, $d1(a4)               ; o.cont_flags
  030F70  bcc.b    $30f74
  030F72  rts      
loc_030F74:
  030F74  move.w   #$a, $d2(a4)               ; o.acao_a
  030F7A  move.l   #$30f80, (a4)              ; -> ready_solta

; ----------------------------------------------------------------------
ready_solta:   ; $030F80
  030F80  subq.w   #$1, $d2(a4)               ; o.acao_a
  030F84  bmi.b    $30f88
  030F86  rts      
loc_030F88:
  030F88  addq.b   #$1, $d1(a4)               ; o.cont_flags
  030F8C  move.l   #$30f92, (a4)              ; -> ready_espera_saida

; ----------------------------------------------------------------------
ready_espera_saida:   ; $030F92
  030F92  cmpi.b   #$12, $d1(a4)              ; o.cont_flags
  030F98  bcc.b    $30f9c
  030F9A  rts      
loc_030F9C:
  030F9C  move.w   #$a, $d2(a4)               ; o.acao_a
  030FA2  move.l   #$30fa8, (a4)              ; -> go_cria_pecas

; ----------------------------------------------------------------------
go_cria_pecas:   ; $030FA8
  030FA8  subq.w   #$1, $d2(a4)               ; o.acao_a
  030FAC  bmi.b    $30fb0
  030FAE  rts      
loc_030FB0:
  030FB0  moveq    #$0, d0
  030FB2  moveq    #$0, d1
  030FB4  moveq    #$1, d7
loc_030FB6:
  030FB6  movem.l  d0-d1/d7, -(a7)
  030FBA  lea.l    $31252(pc), a0
  030FBE  move.w   #$d000, d0
  030FC2  jsr      $3434.l                    ; spawn_object
  030FC8  bsr.w    $316e0                     ; letreiro_prepara_sprite
  030FCC  movem.l  (a7)+, d0-d1/d7
  030FD0  ori.b    #$10, $3b(a1)
  030FD6  move.w   #$ff, $2e(a1)
  030FDC  move.w   #$a0, $24(a1)
  030FE2  move.w   #$6f, $26(a1)
  030FE8  move.w   d1, $72(a1)
  030FEC  addi.w   #$b7, $72(a1)
  030FF2  move.b   d1, $d1(a1)
  030FF6  addq.w   #$2, d0
  030FF8  addq.w   #$1, d1
  030FFA  dbra     d7, $30fb6
  030FFE  move.l   #$31004, (a4)              ; -> go_clarao

; ----------------------------------------------------------------------
go_clarao:   ; $031004
  031004  cmpi.b   #$16, $d1(a4)              ; o.cont_flags
  03100A  bcc.b    $3100e
  03100C  rts      
loc_03100E:
  03100E  lea.l    $8da2e.l, a0
  031014  move.w   #$3500, d0
  031018  jsr      $3434.l                    ; spawn_object
  03101E  move.l   a4, $84(a1)
  031022  move.w   #$1, $d4(a1)
  031028  move.w   #$e88, $c2(a1)
  03102E  move.w   #$75, $c4(a1)
  031034  move.w   #$0, $c6(a1)
  03103A  move.w   #$e90, $c8(a1)
  031040  move.l   #$31046, (a4)              ; -> go_locutor

; ----------------------------------------------------------------------
go_locutor:   ; $031046
  031046  cmpi.b   #$17, $d1(a4)              ; o.cont_flags
  03104C  bcc.b    $31050
  03104E  rts      
loc_031050:
  031050  move.w   #$49f, d0
  031054  jsr      $7a98.w                    ; play_sound
  031058  move.w   #$0, $d2(a4)               ; o.acao_a
  03105E  move.l   #$31064, (a4)              ; -> go_solta

; ----------------------------------------------------------------------
go_solta:   ; $031064
  031064  subq.w   #$1, $d2(a4)               ; o.acao_a
  031068  bmi.b    $3106c
  03106A  rts      
loc_03106C:
  03106C  addq.b   #$1, $d1(a4)               ; o.cont_flags
  031070  move.l   #$31076, (a4)              ; -> go_fim

; ----------------------------------------------------------------------
go_fim:   ; $031076
  031076  cmpi.b   #$1c, $d1(a4)              ; o.cont_flags
  03107C  bcc.b    $31080
  03107E  rts      
loc_031080:
  031080  movea.l  $84(a4), a0                ; o.pai
  031084  move.b   #$1, $d1(a0)
  03108A  jmp      $34a8.w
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
ready_letra_inicio:   ; $03108E
  03108E  move.b   #$74, $3a(a4)
  031094  lea.l    $31234(pc), a0
  031098  nop      
  03109A  moveq    #$0, d0
  03109C  move.b   $ce(a4), d0
  0310A0  add.w    d0, d0
  0310A2  move.w   (a0, d0.w), $d2(a4)        ; o.acao_a
  0310A8  move.w   #$68, $26(a4)
  0310AE  lea.l    $31248(pc), a0
  0310B2  nop      
  0310B4  move.w   (a0, d0.w), $24(a4)
  0310BA  jsr      $5ba6.l                    ; anim_step
  0310C0  move.l   #$310c6, (a4)              ; -> ready_letra_atraso

; ----------------------------------------------------------------------
ready_letra_atraso:   ; $0310C6
  0310C6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0310CA  bmi.b    $310ce
  0310CC  rts      
loc_0310CE:
  0310CE  move.l   #$310d4, (a4)              ; -> ready_letra_atraso_2

; ----------------------------------------------------------------------
ready_letra_atraso_2:   ; $0310D4
  0310D4  move.b   #$fe, $3a(a4)
  0310DA  move.w   #$2, $d2(a4)               ; o.acao_a
  0310E0  move.l   #$310e6, (a4)              ; -> ready_letra_contorno

; ----------------------------------------------------------------------
ready_letra_contorno:   ; $0310E6
  0310E6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0310EA  bpl.w    $31864
  0310EE  move.b   #$fd, $3a(a4)
  0310F4  move.w   #$2, $d2(a4)               ; o.acao_a
  0310FA  move.l   #$31100, (a4)              ; -> ready_letra_contorno_2
        ; ...
loc_031864:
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
ready_letra_contorno_2:   ; $031100
  031100  subq.w   #$1, $d2(a4)               ; o.acao_a
  031104  bpl.w    $31864
  031108  movea.l  $84(a4), a0                ; o.pai
  03110C  addq.b   #$1, $d1(a0)
  031110  move.b   #$74, $3a(a4)
  031116  move.l   #$31120, (a4)              ; -> ready_letra_cheia
  03111C  bra.w    $31860
        ; ...
loc_031860:
  031860  jsr      $5ba6.w                    ; anim_step
loc_031864:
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
ready_letra_cheia:   ; $031120
  031120  movea.l  $84(a4), a0                ; o.pai
  031124  cmpi.b   #$6, $d1(a0)
  03112A  bcs.w    $31860
  03112E  move.b   #$fe, $3a(a4)
  031134  move.w   #$2, $d2(a4)               ; o.acao_a
  03113A  move.l   #$31144, (a4)              ; -> ready_letra_clarao
  031140  bra.w    $31860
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
ready_letra_clarao:   ; $031144
  031144  subq.w   #$1, $d2(a4)               ; o.acao_a
  031148  bpl.w    $31860
  03114C  move.b   #$fd, $3a(a4)
  031152  move.w   #$2, $d2(a4)               ; o.acao_a
  031158  move.l   #$31162, (a4)              ; -> ready_letra_cor
  03115E  bra.w    $31860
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
ready_letra_cor:   ; $031162
  031162  subq.w   #$1, $d2(a4)               ; o.acao_a
  031166  bpl.w    $31860
  03116A  move.b   #$74, $3a(a4)
  031170  movea.l  $84(a4), a0                ; o.pai
  031174  addq.b   #$1, $d1(a0)
  031178  move.l   #$31182, (a4)              ; -> ready_letra_parada
  03117E  bra.w    $31860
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
ready_letra_parada:   ; $031182
  031182  movea.l  $84(a4), a0                ; o.pai
  031186  cmpi.b   #$d, $d1(a0)
  03118C  bcs.w    $31860
  031190  move.l   #$ffd80000, $50(a4)        ; o.vel_x
  031198  move.l   #$1000, $ca(a4)
  0311A0  lea.l    $3123e(pc), a0
  0311A4  nop      
  0311A6  moveq    #$0, d0
  0311A8  move.b   $ce(a4), d0
  0311AC  add.w    d0, d0
  0311AE  move.w   (a0, d0.w), $d2(a4)        ; o.acao_a
  0311B4  move.l   #$311ba, (a4)              ; -> ready_letra_estica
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
ready_letra_estica:   ; $0311BA
  0311BA  subq.w   #$1, $d2(a4)               ; o.acao_a
  0311BE  bpl.w    $31860
  0311C2  move.l   #$311c8, (a4)              ; -> ready_letra_sai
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
ready_letra_sai:   ; $0311C8
  0311C8  cmpi.b   #$3, $ce(a4)
  0311CE  bcs.b    $311e2
  0311D0  move.l   #$0, $50(a4)               ; o.vel_x
  0311D8  move.l   #$12000, $ca(a4)
  0311E0  bra.b    $31204
loc_0311E2:
  0311E2  cmpi.b   #$2, $ce(a4)
  0311E8  bne.b    $311f4
  0311EA  clr.l    $50(a4)                    ; o.vel_x
  0311EE  clr.l    $ca(a4)
  0311F2  bra.b    $31204
loc_0311F4:
  0311F4  move.l   #$0, $50(a4)               ; o.vel_x
  0311FC  move.l   #$fffee000, $ca(a4)
loc_031204:
  031204  move.l   #$3120a, (a4)              ; -> ready_letra_some

; ----------------------------------------------------------------------
ready_letra_some:   ; $03120A
  03120A  move.l   $ca(a4), d0
  03120E  add.l    d0, $50(a4)                ; o.vel_x
  031212  move.w   $50(a4), d0                ; o.vel_x
  031216  add.w    d0, $24(a4)
  03121A  move.b   #$14, d0
  03121E  bsr.w    $30e3c                     ; zoom_x_subtrai
  031222  tst.w    d1
  031224  beq.w    $31860
  031228  movea.l  $84(a4), a0                ; o.pai
  03122C  addq.b   #$1, $d1(a0)
  031230  jmp      $34a8.w
        ; ...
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

; ----------------------------------------------------------------------
go_peca_inicio:   ; $031252
  031252  jsr      $5ba6.l                    ; anim_step
  031258  move.w   #$a0, $c2(a4)              ; o.acao_e
  03125E  move.l   #$280000, $50(a4)          ; o.vel_x
  031266  move.l   #$fffff000, $c6(a4)
  03126E  move.w   #$ffa0, $24(a4)
  031274  tst.b    $d1(a4)                    ; o.cont_flags
  031278  beq.b    $31290
  03127A  move.l   #$ffd80000, $50(a4)        ; o.vel_x
  031282  move.l   #$1000, $c6(a4)
  03128A  move.w   #$1a0, $24(a4)
loc_031290:
  031290  move.l   #$31296, (a4)              ; -> go_peca_cresce

; ----------------------------------------------------------------------
go_peca_cresce:   ; $031296
  031296  move.b   #$14, d0
  03129A  bsr.w    $30e0c                     ; zoom_x_soma
  03129E  bsr.w    $325fc                     ; ko_peca_acelera_ate_alvo
  0312A2  tst.w    d0
  0312A4  beq.w    $31864
  0312A8  move.b   #$ff, $2e(a4)
  0312AE  movea.l  $84(a4), a0                ; o.pai
  0312B2  addq.b   #$1, $d1(a0)
  0312B6  move.l   #$312c0, (a4)              ; -> go_peca_cresce_2
  0312BC  bra.w    $31864
        ; ...
loc_031864:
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
go_peca_cresce_2:   ; $0312C0
  0312C0  movea.l  $84(a4), a0                ; o.pai
  0312C4  cmpi.b   #$12, $d1(a0)
  0312CA  bcs.w    $31864
  0312CE  move.l   #$312d4, (a4)              ; -> go_peca_espera
        ; ...
loc_031864:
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
go_peca_espera:   ; $0312D4
  0312D4  move.w   #$e7e7, $2e(a4)
  0312DA  move.w   #$2, $d2(a4)               ; o.acao_a
  0312E0  move.l   #$312e6, (a4)              ; -> go_peca_treme_0

; ----------------------------------------------------------------------
go_peca_treme_0:   ; $0312E6
  0312E6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0312EA  bpl.w    $31864
  0312EE  move.w   #$cdcd, $2e(a4)
  0312F4  move.w   #$2, $d2(a4)               ; o.acao_a
  0312FA  move.l   #$31300, (a4)              ; -> go_peca_treme_1
        ; ...
loc_031864:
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
go_peca_treme_1:   ; $031300
  031300  subq.w   #$1, $d2(a4)               ; o.acao_a
  031304  bpl.w    $31864
  031308  move.w   #$ffff, $2e(a4)
  03130E  move.b   #$fe, $3a(a4)
  031314  move.w   #$2, $d2(a4)               ; o.acao_a
  03131A  move.l   #$31320, (a4)              ; -> go_peca_treme_2
        ; ...
loc_031864:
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
go_peca_treme_2:   ; $031320
  031320  subq.w   #$1, $d2(a4)               ; o.acao_a
  031324  bpl.w    $31864
  031328  move.b   #$fd, $3a(a4)
  03132E  move.w   #$2, $d2(a4)               ; o.acao_a
  031334  move.l   #$3133a, (a4)              ; -> go_peca_treme_3
        ; ...
loc_031864:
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
go_peca_treme_3:   ; $03133A
  03133A  subq.w   #$1, $d2(a4)               ; o.acao_a
  03133E  bpl.w    $31864
  031342  move.b   #$75, $3a(a4)
  031348  movea.l  $84(a4), a0                ; o.pai
  03134C  addq.b   #$1, $d1(a0)
  031350  move.l   #$3135a, (a4)              ; -> go_peca_parada
  031356  bra.w    $31864
        ; ...
loc_031864:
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
go_peca_parada:   ; $03135A
  03135A  movea.l  $84(a4), a0                ; o.pai
  03135E  cmpi.b   #$18, $d1(a0)
  031364  bcs.w    $31864
  031368  move.w   #$b0, $c2(a4)              ; o.acao_e
  03136E  move.l   #$e0000, $50(a4)           ; o.vel_x
  031376  move.l   #$fffe0000, $c6(a4)
  03137E  tst.b    $d1(a4)                    ; o.cont_flags
  031382  beq.b    $3139a
  031384  move.w   #$90, $c2(a4)              ; o.acao_e
  03138A  move.l   #$fff20000, $50(a4)        ; o.vel_x
  031392  move.l   #$20000, $c6(a4)
loc_03139A:
  03139A  move.l   #$313a0, (a4)              ; -> go_peca_segura
        ; ...
loc_031864:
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
go_peca_segura:   ; $0313A0
  0313A0  bsr.w    $325fc                     ; ko_peca_acelera_ate_alvo
  0313A4  tst.w    d0
  0313A6  beq.w    $31864
  0313AA  movea.l  $84(a4), a0                ; o.pai
  0313AE  addq.b   #$1, $d1(a0)
  0313B2  move.l   #$313bc, (a4)              ; -> go_peca_estica_0
  0313B8  bra.w    $31864
        ; ...
loc_031864:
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
go_peca_estica_0:   ; $0313BC
  0313BC  movea.l  $84(a4), a0                ; o.pai
  0313C0  cmpi.b   #$1a, $d1(a0)
  0313C6  bne.w    $31860
  0313CA  move.l   #$313d0, (a4)              ; -> go_peca_estica_1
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
go_peca_estica_1:   ; $0313D0
  0313D0  move.b   #$fe, $3a(a4)
  0313D6  move.w   #$2, $d2(a4)               ; o.acao_a
  0313DC  jsr      $5ba6.l                    ; anim_step
  0313E2  move.l   #$313e8, (a4)              ; -> go_peca_estica_2

; ----------------------------------------------------------------------
go_peca_estica_2:   ; $0313E8
  0313E8  subq.w   #$1, $d2(a4)               ; o.acao_a
  0313EC  bpl.w    $31860
  0313F0  move.b   #$fd, $3a(a4)
  0313F6  move.w   #$2, $d2(a4)               ; o.acao_a
  0313FC  move.l   #$31402, (a4)              ; -> go_peca_estica_3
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
go_peca_estica_3:   ; $031402
  031402  subq.w   #$1, $d2(a4)               ; o.acao_a
  031406  bpl.w    $31860
  03140A  move.b   #$75, $3a(a4)
  031410  move.w   #$75, d1
  031414  move.w   #$75, d2
  031418  move.w   #$0, d3
  03141C  jsr      $4de0.l                    ; paletas_carrega_seguidas
  031422  move.l   #$31428, (a4)              ; -> go_peca_estica_4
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
go_peca_estica_4:   ; $031428
  031428  move.w   #$ffd0, $c2(a4)            ; o.acao_e
  03142E  move.l   #$fff00000, $50(a4)        ; o.vel_x
  031436  move.l   #$fffe0000, $c6(a4)
  03143E  tst.b    $d1(a4)                    ; o.cont_flags
  031442  beq.b    $3145a
  031444  move.w   #$16f, $c2(a4)             ; o.acao_e
  03144A  move.l   #$100000, $50(a4)          ; o.vel_x
  031452  move.l   #$20000, $c6(a4)
loc_03145A:
  03145A  move.w   #$5, $d2(a4)               ; o.acao_a
  031460  move.l   #$31466, (a4)              ; -> go_peca_sai

; ----------------------------------------------------------------------
go_peca_sai:   ; $031466
  031466  subq.w   #$1, $d2(a4)               ; o.acao_a
  03146A  bpl.w    $31860
  03146E  move.l   #$31474, (a4)              ; -> go_peca_some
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
go_peca_some:   ; $031474
  031474  move.b   #$14, d0
  031478  bsr.w    $30e3c                     ; zoom_x_subtrai
  03147C  bra.w    $31b3a                     ; ko_peca_some
