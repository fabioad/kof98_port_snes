; KOF'98 (68000), rotinas de round. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
round_diretor:   ; $02F79C
  02F79C  cmpi.b   #$7, $2849(a5)
  02F7A2  bne.b    $2f7b4
  02F7A4  move.b   #$1, $d1(a4)               ; o.cont_flags
  02F7AA  move.l   #$2f82a, (a4)              ; -> round_entrada_inicio
  02F7B0  bra.w    $2f82a                     ; round_entrada_inicio
loc_02F7B4:
  02F7B4  lea.l    $2f91a(pc), a0
  02F7B8  nop      
  02F7BA  move.w   #$4500, d0
  02F7BE  jsr      $3434.l                    ; spawn_object
  02F7C4  move.l   a4, $84(a1)
  02F7C8  move.w   #$a, $d4(a4)               ; o.acao_b
  02F7CE  move.l   #$2f7d4, (a4)              ; -> round_cria_letreiro

; ----------------------------------------------------------------------
round_cria_letreiro:   ; $02F7D4
  02F7D4  subq.w   #$1, $d4(a4)               ; o.acao_b
  02F7D8  bmi.b    $2f7dc
  02F7DA  rts      
loc_02F7DC:
  02F7DC  lea.l    $30a28(pc), a0
  02F7E0  move.w   #$3500, d0
  02F7E4  jsr      $3434.l                    ; spawn_object
  02F7EA  move.l   a4, $84(a1)
  02F7EE  move.l   #$524f554e, $10(a1)
  02F7F6  move.l   #$44535953, $14(a1)
  02F7FE  clr.b    $d1(a4)                    ; o.cont_flags
  02F802  move.l   #$2f808, (a4)              ; -> round_espera_letreiro

; ----------------------------------------------------------------------
round_espera_letreiro:   ; $02F808
  02F808  tst.b    $d1(a4)                    ; o.cont_flags
  02F80C  bne.b    $2f810
  02F80E  rts      
loc_02F810:
  02F810  tst.b    $27f1(a5)
  02F814  beq.b    $2f82a                     ; round_entrada_inicio
  02F816  btst.b   #$0, $2849(a5)
  02F81C  beq.w    $2f89c
  02F820  bsr.w    $2feba                     ; motor_02feba
  02F824  tst.w    d1
  02F826  bne.w    $2f89c
        ; ...
loc_02F89C:
  02F89C  andi.b   #$fb, $283e(a5)
  02F8A2  move.l   #$2f8aa, (a4)              ; -> round_entrada_limpa_nomes
  02F8A8  rts      

; ----------------------------------------------------------------------
round_entrada_inicio:   ; $02F82A
  02F82A  move.b   #$2, $d0(a4)
  02F830  lea.l    $2f9e6(pc), a0
  02F834  nop      
  02F836  move.w   #$4500, d0
  02F83A  jsr      $3434.l                    ; spawn_object
  02F840  move.l   a4, $84(a1)
  02F844  clr.b    $d1(a1)
  02F848  move.w   #$8, $d2(a1)
  02F84E  move.l   #$2f854, (a4)              ; -> round_entrada_rola

; ----------------------------------------------------------------------
round_entrada_rola:   ; $02F854
  02F854  tst.b    $d0(a4)
  02F858  bmi.b    $2f862
  02F85A  addi.w   #$2, $c2(a4)               ; o.acao_e
  02F860  bmi.b    $2f86c
loc_02F862:
  02F862  clr.w    $c2(a4)                    ; o.acao_e
  02F866  move.l   #$2f87e, (a4)              ; -> round_entrada_espera_vs
loc_02F86C:
  02F86C  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  02F872  lea.l    $2f910(pc), a0
  02F876  nop      
  02F878  jsr      $4f8c.w                    ; paletas_soma_brilho_faixas
  02F87C  rts      

; ----------------------------------------------------------------------
round_entrada_espera_vs:   ; $02F87E
  02F87E  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  02F884  bcc.b    $2f888
  02F886  rts      
loc_02F888:
  02F888  move.w   #$0, $d2(a4)               ; o.acao_a
  02F88E  move.l   #$2f894, (a4)              ; -> round_entrada_pausa

; ----------------------------------------------------------------------
round_entrada_pausa:   ; $02F894
  02F894  subq.w   #$1, $d2(a4)               ; o.acao_a
  02F898  bmi.b    $2f89c
  02F89A  rts      
loc_02F89C:
  02F89C  andi.b   #$fb, $283e(a5)
  02F8A2  move.l   #$2f8aa, (a4)              ; -> round_entrada_limpa_nomes
  02F8A8  rts      

; ----------------------------------------------------------------------
round_entrada_limpa_nomes:   ; $02F8AA
  02F8AA  move.l   $500(a5), d0
  02F8AE  cmpi.l   #$2e3c4, d0
  02F8B4  beq.b    $2f8f6
  02F8B6  btst.b   #$3, $2840(a5)
  02F8BC  bne.b    $2f8f6
  02F8BE  move.b   $283f(a5), d0
  02F8C2  andi.b   #$18, d0
  02F8C6  cmpi.b   #$18, d0
  02F8CA  beq.b    $2f8ce
  02F8CC  rts      
loc_02F8CE:
  02F8CE  move.w   #$7078, d2
  02F8D2  addi.w   #$80, d2
  02F8D6  lea.l    $b4c38.l, a0
  02F8DC  jsr      $75c4.w                    ; fix_texto_grande
  02F8E0  move.w   #$72b8, d2
  02F8E4  addi.w   #$80, d2
  02F8E8  lea.l    $b4c38.l, a0
  02F8EE  jsr      $75c4.w                    ; fix_texto_grande
  02F8F2  bsr.w    $2fb5e                     ; vs_oval_apaga
loc_02F8F6:
  02F8F6  addq.b   #$1, $d1(a4)               ; o.cont_flags
  02F8FA  lea.l    $2fbd2(pc), a0
  02F8FE  nop      
  02F900  lea.l    $2fbda(pc), a1
  02F904  nop      
  02F906  jsr      $4d7e.l                    ; motor_004d7e
  02F90C  jmp      $34a8.w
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
round_pular_com_botao:   ; $02F91A
  02F91A  movea.l  $84(a4), a0                ; o.pai
  02F91E  cmpi.b   #$2, $d0(a0)
  02F924  bne.w    $2f92c
  02F928  jmp      $34a8.w
loc_02F92C:
  02F92C  movea.l  $84(a4), a0                ; o.pai
  02F930  clr.b    $d0(a0)
  02F934  btst.b   #$4, $5a83(a5)
  02F93A  bne.b    $2f93e
  02F93C  rts      
loc_02F93E:
  02F93E  move.b   #$ff, $d0(a0)
  02F944  jmp      $34a8.w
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
round_letreiro_cria:   ; $030A28
  030A28  clr.b    $d1(a4)                    ; o.cont_flags
  030A2C  moveq    #$0, d0
  030A2E  btst.b   #$0, $2849(a5)
  030A34  beq.b    $30a40
  030A36  cmpi.b   #$5, $27f1(a5)
  030A3C  bcs.b    $30a72
  030A3E  bra.b    $30a70
loc_030A40:
  030A40  lea.l    $284a(a5), a1
  030A44  lea.l    $285b(a5), a3
  030A48  moveq    #$0, d1
  030A4A  move.b   -$7f25(a5), d1
  030A4E  addq.b   #$1, d1
  030A50  add.b    d1, d1
  030A52  addq.b   #$1, d1
  030A54  cmp.b    $27f1(a5), d1
  030A58  bls.b    $30a70
  030A5A  move.b   $d(a3), d1
  030A5E  cmp.b    $d(a1), d1
  030A62  bne.b    $30a72
  030A64  move.b   -$7f25(a5), d1
  030A68  addq.b   #$1, d1
  030A6A  cmp.b    $d(a1), d1
  030A6E  bhi.b    $30a72
loc_030A70:
  030A70  moveq    #$1, d0
loc_030A72:
  030A72  move.b   d0, $c2(a4)                ; o.acao_e
  030A76  tst.w    d0
  030A78  bne.b    $30ac6
  030A7A  lea.l    $30b30(pc), a2
  030A7E  nop      
  030A80  lea.l    $30b32(pc), a3
  030A84  nop      
  030A86  moveq    #$1, d7
  030A88  moveq    #$0, d0
loc_030A8A:
  030A8A  movem.l  d0/d7, -(a7)
  030A8E  bsr.w    $30b0a                     ; round_cria_peca
  030A92  movem.l  (a7)+, d0/d7
  030A96  move.w   #$67, $26(a1)
  030A9C  move.w   d0, d1
  030A9E  add.w    d1, d1
  030AA0  move.b   (a2, d0.w), $73(a1)
  030AA6  move.w   (a3, d1.w), $24(a1)
  030AAC  move.b   d0, $d1(a1)
  030AB0  move.b   #$7, $d6(a1)
  030AB6  addq.w   #$1, d0
  030AB8  dbra     d7, $30a8a
  030ABC  move.l   #$30b6c, (a4)              ; -> round_sincronismo_0
  030AC2  bra.w    $30b6c                     ; round_sincronismo_0
loc_030AC6:
  030AC6  bsr.w    $30b0a                     ; round_cria_peca
  030ACA  move.w   #$67, $26(a1)
  030AD0  move.b   #$d7, $73(a1)
  030AD6  move.w   #$a0, $24(a1)
  030ADC  move.b   #$2, $d1(a1)
  030AE2  move.l   #$30be2, (a4)              ; -> final_sincronismo_0
  030AE8  bra.w    $30be2                     ; final_sincronismo_0

; ----------------------------------------------------------------------
round_letreiro_objeto:   ; $030AEC
  030AEC  lea.l    $30b04(pc), a0
  030AF0  nop      
  030AF2  moveq    #$0, d0
  030AF4  move.b   $d1(a4), d0                ; o.cont_flags
  030AF8  add.w    d0, d0
  030AFA  move.w   (a0, d0.w), d0
  030AFE  lea.l    (a0, d0.w), a0
  030B02  jmp      (a0)

; ----------------------------------------------------------------------
round_cria_peca:   ; $030B0A
  030B0A  lea.l    $30aec(pc), a0
  030B0E  move.w   #$d000, d0
  030B12  jsr      $3434.l                    ; spawn_object
  030B18  bsr.w    $316e0                     ; letreiro_prepara_sprite
  030B1C  ori.b    #$10, $3b(a1)
  030B22  move.w   #$a0, $24(a1)
  030B28  move.w   #$67, $26(a1)
  030B2E  rts      

; ----------------------------------------------------------------------
round_sincronismo_0:   ; $030B6C
  030B6C  move.w   #$4a0, d0
  030B70  jsr      $7a98.w                    ; play_sound
  030B74  move.l   #$30b7a, (a4)              ; -> round_sincronismo_1

; ----------------------------------------------------------------------
round_sincronismo_1:   ; $030B7A
  030B7A  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  030B80  bcc.b    $30b84
  030B82  rts      
loc_030B84:
  030B84  move.w   #$1e, $d2(a4)              ; o.acao_a
  030B8A  move.l   #$30b90, (a4)              ; -> round_locutor

; ----------------------------------------------------------------------
round_locutor:   ; $030B90
  030B90  subq.w   #$1, $d2(a4)               ; o.acao_a
  030B94  bmi.b    $30b98
  030B96  rts      
loc_030B98:
  030B98  lea.l    $30b5a(pc), a0
  030B9C  moveq    #$0, d0
  030B9E  move.b   $27f1(a5), d0
  030BA2  add.w    d0, d0
  030BA4  move.w   (a0, d0.w), d0
  030BA8  jsr      $7a98.l                    ; play_sound
  030BAE  move.w   #$1e, $d2(a4)              ; o.acao_a
  030BB4  move.l   #$30bba, (a4)              ; -> round_sincronismo_2

; ----------------------------------------------------------------------
round_sincronismo_2:   ; $030BBA
  030BBA  subq.w   #$1, $d2(a4)               ; o.acao_a
  030BBE  bmi.b    $30bc2
  030BC0  rts      
loc_030BC2:
  030BC2  addq.b   #$1, $d1(a4)               ; o.cont_flags
  030BC6  move.l   #$30bcc, (a4)              ; -> round_fim

; ----------------------------------------------------------------------
round_fim:   ; $030BCC
  030BCC  cmpi.b   #$5, $d1(a4)               ; o.cont_flags
  030BD2  bcc.b    $30bd6
  030BD4  rts      
loc_030BD6:
  030BD6  movea.l  $84(a4), a0                ; o.pai
  030BDA  addq.b   #$1, $d1(a0)
  030BDE  jmp      $34a8.w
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
final_sincronismo_0:   ; $030BE2
  030BE2  move.w   #$4ad, d0
  030BE6  jsr      $7a98.w                    ; play_sound
  030BEA  move.l   #$30bf0, (a4)              ; -> final_locutor

; ----------------------------------------------------------------------
final_locutor:   ; $030BF0
  030BF0  cmpi.b   #$1, $d1(a4)               ; o.cont_flags
  030BF6  bcc.b    $30bfa
  030BF8  rts      
loc_030BFA:
  030BFA  move.w   #$3c, $d2(a4)              ; o.acao_a
  030C00  move.l   #$30c06, (a4)              ; -> final_espera

; ----------------------------------------------------------------------
final_espera:   ; $030C06
  030C06  subq.w   #$1, $d2(a4)               ; o.acao_a
  030C0A  bmi.b    $30c0e
  030C0C  rts      
loc_030C0E:
  030C0E  addq.b   #$1, $d1(a4)               ; o.cont_flags
  030C12  move.l   #$30c18, (a4)              ; -> final_fim

; ----------------------------------------------------------------------
final_fim:   ; $030C18
  030C18  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  030C1E  bcc.b    $30c22
  030C20  rts      
loc_030C22:
  030C22  movea.l  $84(a4), a0                ; o.pai
  030C26  addq.b   #$1, $d1(a0)
  030C2A  jmp      $34a8.w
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
final_abre_0:   ; $030C46
  030C46  subq.w   #$1, $d2(a4)               ; o.acao_a
  030C4A  bpl.w    $31864
  030C4E  move.w   #$e7e7, $2e(a4)
  030C54  move.w   #$2, $d2(a4)               ; o.acao_a
  030C5A  move.l   #$30c60, (a4)              ; -> final_abre_1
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
final_abre_1:   ; $030C60
  030C60  subq.w   #$1, $d2(a4)               ; o.acao_a
  030C64  bpl.w    $31864
  030C68  move.w   #$cdcd, $2e(a4)
  030C6E  move.w   #$2, $d2(a4)               ; o.acao_a
  030C74  move.l   #$30c7a, (a4)              ; -> final_abre_2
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
final_abre_2:   ; $030C7A
  030C7A  subq.w   #$1, $d2(a4)               ; o.acao_a
  030C7E  bpl.w    $31864
  030C82  move.w   #$ffff, $2e(a4)
  030C88  move.b   #$fe, $3a(a4)
  030C8E  move.w   #$2, $d2(a4)               ; o.acao_a
  030C94  move.l   #$30c9a, (a4)              ; -> final_abre_3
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
final_abre_3:   ; $030C9A
  030C9A  subq.w   #$1, $d2(a4)               ; o.acao_a
  030C9E  bpl.w    $31864
  030CA2  move.b   #$fd, $3a(a4)
  030CA8  move.w   #$2, $d2(a4)               ; o.acao_a
  030CAE  move.l   #$30cb4, (a4)              ; -> final_abre_4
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
final_abre_4:   ; $030CB4
  030CB4  subq.w   #$1, $d2(a4)               ; o.acao_a
  030CB8  bpl.w    $31864
  030CBC  move.b   #$7c, $3a(a4)
  030CC2  movea.l  $84(a4), a0                ; o.pai
  030CC6  addq.b   #$1, $d1(a0)
  030CCA  move.l   #$30cd0, (a4)              ; -> final_parado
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
final_parado:   ; $030CD0
  030CD0  movea.l  $84(a4), a0                ; o.pai
  030CD4  cmpi.b   #$2, $d1(a0)
  030CDA  bcs.w    $31864
  030CDE  move.l   #$30ce4, (a4)              ; -> final_fecha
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
final_fecha:   ; $030CE4
  030CE4  move.w   #$40, d0
  030CE8  bsr.w    $30e3c                     ; zoom_x_subtrai
  030CEC  tst.w    d1
  030CEE  beq.w    $31864
  030CF2  movea.l  $84(a4), a0                ; o.pai
  030CF6  addq.b   #$1, $d1(a0)
  030CFA  jmp      $34a8.w
        ; ...
loc_031864:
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
round_peca_inicio:   ; $030CFE
  030CFE  move.b   #$72, $3a(a4)
  030D04  cmpi.w   #$c0, $72(a4)              ; o.acao
  030D0A  beq.b    $30d12
  030D0C  move.b   #$73, $3a(a4)
loc_030D12:
  030D12  move.w   #$1, $d2(a4)               ; o.acao_a
  030D18  jsr      $5ba6.l                    ; anim_step
  030D1E  move.l   #$30d24, (a4)              ; -> round_abre_0

; ----------------------------------------------------------------------
round_abre_0:   ; $030D24
  030D24  subq.w   #$1, $d2(a4)               ; o.acao_a
  030D28  bpl.w    $31864
  030D2C  move.w   #$e7e7, $2e(a4)
  030D32  move.w   #$2, $d2(a4)               ; o.acao_a
  030D38  move.l   #$30d3e, (a4)              ; -> round_abre_1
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
round_abre_1:   ; $030D3E
  030D3E  subq.w   #$1, $d2(a4)               ; o.acao_a
  030D42  bpl.w    $31864
  030D46  move.w   #$cdcd, $2e(a4)
  030D4C  move.w   #$2, $d2(a4)               ; o.acao_a
  030D52  move.l   #$30d58, (a4)              ; -> round_abre_2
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
round_abre_2:   ; $030D58
  030D58  subq.w   #$1, $d2(a4)               ; o.acao_a
  030D5C  bpl.w    $31864
  030D60  move.w   #$ffff, $2e(a4)
  030D66  move.b   #$fe, $3a(a4)
  030D6C  move.w   #$2, $d2(a4)               ; o.acao_a
  030D72  move.l   #$30d78, (a4)              ; -> round_abre_3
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
round_abre_3:   ; $030D78
  030D78  subq.w   #$1, $d2(a4)               ; o.acao_a
  030D7C  bpl.w    $31864
  030D80  move.b   #$fd, $3a(a4)
  030D86  move.w   #$2, $d2(a4)               ; o.acao_a
  030D8C  move.l   #$30d92, (a4)              ; -> round_abre_4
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
round_abre_4:   ; $030D92
  030D92  subq.w   #$1, $d2(a4)               ; o.acao_a
  030D96  bpl.w    $31864
  030D9A  move.b   #$7b, $3a(a4)
  030DA0  cmpi.w   #$c0, $72(a4)              ; o.acao
  030DA6  beq.b    $30dae
  030DA8  move.b   #$7c, $3a(a4)
loc_030DAE:
  030DAE  movea.l  $84(a4), a0                ; o.pai
  030DB2  addq.b   #$1, $d1(a0)
  030DB6  move.l   #$30dbc, (a4)              ; -> round_parado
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
round_parado:   ; $030DBC
  030DBC  movea.l  $84(a4), a0                ; o.pai
  030DC0  cmpi.b   #$3, $d1(a0)
  030DC6  bcs.w    $31864
  030DCA  move.l   #$30dd0, (a4)              ; -> round_fecha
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
round_fecha:   ; $030DD0
  030DD0  move.w   #$40, d0
  030DD4  bsr.w    $30e3c                     ; zoom_x_subtrai
  030DD8  tst.w    d1
  030DDA  beq.w    $31864
  030DDE  movea.l  $84(a4), a0                ; o.pai
  030DE2  addq.b   #$1, $d1(a0)
  030DE6  jmp      $34a8.w
        ; ...
loc_031864:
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
