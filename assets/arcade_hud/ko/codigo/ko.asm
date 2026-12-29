; KOF'98 (68000), rotinas de ko. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
ko_peca_some:   ; $031B3A
  031B3A  move.l   $c6(a4), d0
  031B3E  add.l    d0, $50(a4)                ; o.vel_x
  031B42  move.w   $50(a4), d0                ; o.vel_x
  031B46  add.w    d0, $24(a4)
  031B4A  move.w   $c2(a4), d0                ; o.acao_e
  031B4E  tst.b    $d1(a4)                    ; o.cont_flags
  031B52  bne.b    $31b5e
  031B54  cmp.w    $24(a4), d0
  031B58  blt.w    $31860
  031B5C  bra.b    $31b66
loc_031B5E:
  031B5E  cmp.w    $24(a4), d0
  031B62  bgt.w    $31860
loc_031B66:
  031B66  move.w   d0, $24(a4)
  031B6A  movea.l  $84(a4), a0                ; o.pai
  031B6E  addq.b   #$1, $d1(a0)
  031B72  jmp      $34a8.w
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
ko_acha_objeto:   ; $031D10
  031D10  moveq    #$0, d1
  031D12  btst.b   #$0, $2849(a5)
  031D18  bne.b    $31d44
  031D1A  moveq    #$0, d0
  031D1C  move.b   -$7f25(a5), d0
  031D20  addq.b   #$1, d0
  031D22  add.b    d0, d0
  031D24  addq.b   #$1, d0
  031D26  cmp.b    $27f1(a5), d0
  031D2A  bls.b    $31d4c
  031D2C  move.b   $d(a3), d0
  031D30  cmp.b    $d(a1), d0
  031D34  bne.b    $31d4e
  031D36  move.b   -$7f25(a5), d0
  031D3A  addq.b   #$2, d0
  031D3C  cmp.b    $d(a1), d0
  031D40  bls.b    $31d4c
  031D42  bra.b    $31d4e
loc_031D44:
  031D44  moveq    #$5, d0
  031D46  cmp.b    $27f1(a5), d0
  031D4A  bhi.b    $31d4e
loc_031D4C:
  031D4C  moveq    #$ff, d0
loc_031D4E:
  031D4E  rts      

; ----------------------------------------------------------------------
ko_diretor_pisca_fundo:   ; $031D50
  031D50  subq.w   #$1, $d4(a4)               ; o.acao_b
  031D54  bpl.b    $31d7a                     ; ko_diretor_inicio
  031D56  move.w   #$2, $d4(a4)               ; o.acao_b
  031D5C  eori.b   #$1, $cf(a4)
  031D62  andi.b   #$fd, $278a(a5)
  031D68  move.w   #$4f00, $5936(a5)
  031D6E  tst.b    $cf(a4)
  031D72  bne.b    $31d7a                     ; ko_diretor_inicio
  031D74  move.w   #$ffff, $5936(a5)

; ----------------------------------------------------------------------
ko_diretor_inicio:   ; $031D7A
  031D7A  cmpi.b   #$1, $d1(a4)               ; o.cont_flags
  031D80  bcc.b    $31d84
  031D82  rts      
loc_031D84:
  031D84  move.l   #$31d8a, (a4)              ; -> ko_diretor_escolhe

; ----------------------------------------------------------------------
ko_diretor_escolhe:   ; $031D8A
  031D8A  bsr.w    $2f098                     ; lutador_controlado_pela_cpu
  031D8E  tst.w    d0
  031D90  bne.b    $31dbc
  031D92  bsr.w    $31d10                     ; ko_acha_objeto
  031D96  tst.w    d0
  031D98  beq.b    $31da8
  031D9A  bsr.w    $31b76                     ; comum_quem_venceu
  031D9E  cmpi.b   #$2, d0
  031DA2  bne.b    $31da8
  031DA4  bra.w    $31dbc
loc_031DA8:
  031DA8  cmpi.b   #$7, $2849(a5)
  031DAE  bne.b    $31db2
  031DB0  bra.b    $31dbc
loc_031DB2:
  031DB2  move.l   #$31e74, (a4)              ; -> ko_diretor_fim
  031DB8  bra.w    $31e74                     ; ko_diretor_fim
loc_031DBC:
  031DBC  move.l   #$31dc2, (a4)              ; -> ko_diretor_locutor

; ----------------------------------------------------------------------
ko_diretor_locutor:   ; $031DC2
  031DC2  cmpi.b   #$1, $d1(a4)               ; o.cont_flags
  031DC8  bcc.b    $31dcc
  031DCA  rts      
loc_031DCC:
  031DCC  lea.l    $8da2e.l, a0
  031DD2  move.w   #$3500, d0
  031DD6  jsr      $3434.l                    ; spawn_object
  031DDC  move.l   a4, $84(a1)
  031DE0  move.w   #$1, $d4(a1)
  031DE6  move.w   #$e90, $c2(a1)
  031DEC  move.w   #$77, $c4(a1)
  031DF2  move.w   #$0, $c6(a1)
  031DF8  move.w   #$e98, $c8(a1)
  031DFE  move.l   #$31e04, (a4)              ; -> ko_diretor_espera_queda

; ----------------------------------------------------------------------
ko_diretor_espera_queda:   ; $031E04
  031E04  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  031E0A  bcc.b    $31e0e
  031E0C  rts      
loc_031E0E:
  031E0E  move.w   #$4a7, d0
  031E12  jsr      $7a98.w                    ; play_sound
  031E16  move.l   #$31e1c, (a4)              ; -> ko_diretor_espera_parado

; ----------------------------------------------------------------------
ko_diretor_espera_parado:   ; $031E1C
  031E1C  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  031E22  bcc.b    $31e26
  031E24  rts      
loc_031E26:
  031E26  btst.b   #$6, $283e(a5)
  031E2C  beq.b    $31e36
  031E2E  clr.b    $ce(a4)
  031E32  bsr.w    $320fe                     ; perfect_cria
loc_031E36:
  031E36  addq.b   #$1, $d1(a4)               ; o.cont_flags
  031E3A  move.l   #$31e40, (a4)              ; -> ko_diretor_chama_winner

; ----------------------------------------------------------------------
ko_diretor_chama_winner:   ; $031E40
  031E40  cmpi.b   #$f, $d1(a4)               ; o.cont_flags
  031E46  bcc.b    $31e4a
  031E48  rts      
loc_031E4A:
  031E4A  bsr.w    $31ea2                     ; ko_zera_estado_dos_lutadores
  031E4E  bsr.w    $31b76                     ; comum_quem_venceu
  031E52  cmpi.b   #$2, d0
  031E56  beq.b    $31e7e
  031E58  lea.l    $3262e(pc), a0
  031E5C  move.w   #$3500, d0
  031E60  jsr      $3434.l                    ; spawn_object
  031E66  move.l   a4, $84(a1)
  031E6A  move.l   #$31e70, (a4)              ; -> ko_diretor_parado
        ; ...
loc_031E7E:
  031E7E  movea.l  $84(a4), a0                ; o.pai
  031E82  move.b   #$1, $d1(a0)
  031E88  jmp      $34a8.w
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
ko_diretor_parado:   ; $031E70
  031E70  bsr.w    $31e8c                     ; ko_pular_com_botao

; ----------------------------------------------------------------------
ko_diretor_fim:   ; $031E74
  031E74  cmpi.b   #$10, $d1(a4)              ; o.cont_flags
  031E7A  bcc.b    $31e7e
  031E7C  rts      
loc_031E7E:
  031E7E  movea.l  $84(a4), a0                ; o.pai
  031E82  move.b   #$1, $d1(a0)
  031E88  jmp      $34a8.w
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
ko_pular_com_botao:   ; $031E8C
  031E8C  btst.b   #$4, $5a83(a5)
  031E92  beq.b    $31ea0
  031E94  move.b   #$ff, $d1(a4)              ; o.cont_flags
  031E9A  ori.b    #$4, $2840(a5)
loc_031EA0:
  031EA0  rts      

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
ko_esconde_cenario:   ; $031F30
  031F30  ori.b    #$1, $3144(a5)
  031F36  ori.b    #$1, $3244(a5)
  031F3C  ori.b    #$1, $3344(a5)
  031F42  ori.b    #$1, $3444(a5)
  031F48  ori.b    #$1, $3544(a5)
  031F4E  ori.b    #$1, $3644(a5)
  031F54  ori.b    #$1, $3744(a5)
  031F5A  ori.b    #$1, $3844(a5)
  031F60  ori.b    #$81, $2788(a5)
  031F66  rts      

; ----------------------------------------------------------------------
ko_mostra_cenario:   ; $031FCC
  031FCC  andi.b   #$fe, $3144(a5)
  031FD2  andi.b   #$fe, $3244(a5)
  031FD8  andi.b   #$fe, $3344(a5)
  031FDE  andi.b   #$fe, $3444(a5)
  031FE4  andi.b   #$fe, $3544(a5)
  031FEA  andi.b   #$fe, $3644(a5)
  031FF0  andi.b   #$fe, $3744(a5)
  031FF6  andi.b   #$fe, $3844(a5)
  031FFC  andi.b   #$7e, $2788(a5)
  032002  rts      

; ----------------------------------------------------------------------
ko_zera_contadores_de_hits:   ; $032004
  032004  ori.b    #$80, $283e(a5)
  03200A  clr.b    $2cf(a5)
  03200E  clr.b    $4cf(a5)
  032012  clr.b    $2b0(a5)
  032016  clr.b    $4b0(a5)
  03201A  clr.b    $2ce(a5)
  03201E  clr.b    $4ce(a5)
  032022  clr.b    $2d2(a5)
  032026  clr.b    $4d2(a5)
  03202A  bclr.b   #$5, $1e4(a5)
  032030  bclr.b   #$5, $3e4(a5)
  032036  rts      

; ----------------------------------------------------------------------
ko_fim_escurece_inicio:   ; $032038
  032038  movem.l  d0-d1/a0, -(a7)
  03203C  move.w   #$e, d0
  032040  jsr      $7a6e.w                    ; play_music
  032044  movem.l  (a7)+, d0-d1/a0
  032048  move.w   #$ffff, $278e(a5)
  03204E  ori.b    #$40, $2788(a5)
  032054  move.w   #$14, $d2(a4)              ; o.acao_a
  03205A  move.l   #$32060, (a4)              ; -> ko_fim_espera

; ----------------------------------------------------------------------
ko_fim_espera:   ; $032060
  032060  subq.w   #$1, $d2(a4)               ; o.acao_a
  032064  bmi.b    $32068
  032066  rts      
loc_032068:
  032068  clr.w    $d2(a4)                    ; o.acao_a
  03206C  movea.l  $84(a4), a0                ; o.pai
  032070  move.b   #$2, $d1(a0)
  032076  move.w   #$0, $c2(a4)               ; o.acao_e
  03207C  move.l   #$32082, (a4)              ; -> ko_fim_escurece

; ----------------------------------------------------------------------
ko_fim_escurece:   ; $032082
  032082  subq.w   #$3, $c2(a4)               ; o.acao_e
  032086  cmpi.w   #$ffc1, $c2(a4)            ; o.acao_e
  03208C  bge.b    $32094
  03208E  move.w   #$ffc1, $c2(a4)            ; o.acao_e
loc_032094:
  032094  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  03209A  lea.l    $5c20(a5), a0
  03209E  jsr      $4f2c.w                    ; paletas_soma_brilho_lista
  0320A2  lea.l    $6060(a5), a0
  0320A6  jsr      $4f2c.w                    ; paletas_soma_brilho_lista
  0320AA  lea.l    $5bba(a5), a0
  0320AE  jsr      $4f2c.w                    ; paletas_soma_brilho_lista
  0320B2  lea.l    $4d08.l, a0
  0320B8  jsr      $4f8c.w                    ; paletas_soma_brilho_faixas
  0320BC  move.w   #$7fff, $5936(a5)
  0320C2  cmpi.w   #$ffc1, $c2(a4)            ; o.acao_e
  0320C8  beq.b    $320cc
  0320CA  rts      
loc_0320CC:
  0320CC  move.l   #$320d2, (a4)              ; -> ko_fim_escuro

; ----------------------------------------------------------------------
ko_fim_escuro:   ; $0320D2
  0320D2  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  0320D8  lea.l    $5bba(a5), a0
  0320DC  jsr      $4f2c.w                    ; paletas_soma_brilho_lista
  0320E0  movea.l  $84(a4), a0                ; o.pai
  0320E4  move.b   #$10, $d1(a0)
  0320EA  ori.b    #$4, $2840(a5)
  0320F0  ori.b    #$80, $2841(a5)
  0320F6  clr.w    $592e(a5)
  0320FA  jmp      $34a8.w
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
letreiro_encolhe_x:   ; $032256
  032256  moveq    #$0, d0
  032258  subi.w   #$20, $c2(a4)              ; o.acao_e
  03225E  move.b   $c3(a4), $2e(a4)
  032264  tst.w    $c2(a4)                    ; o.acao_e
  032268  bpl.w    $32276
  03226C  clr.b    $2e(a4)
  032270  clr.w    $c2(a4)                    ; o.acao_e
  032274  moveq    #$ff, d0
loc_032276:
  032276  rts      

; ----------------------------------------------------------------------
ko_letreiro_cria:   ; $032278
  032278  move.l   #$322a2, (a4)              ; -> ko_clarao
  03227E  clr.w    $d4(a4)                    ; o.acao_b
  032282  bsr.w    $31b76                     ; comum_quem_venceu
  032286  cmpi.b   #$2, d0
  03228A  beq.w    $322a2                     ; ko_clarao
  03228E  move.w   #$1e, $d4(a4)              ; o.acao_b
  032294  btst.b   #$0, $283f(a5)
  03229A  beq.b    $322a2                     ; ko_clarao
  03229C  move.w   #$1e, $d4(a4)              ; o.acao_b

; ----------------------------------------------------------------------
ko_clarao:   ; $0322A2
  0322A2  subq.w   #$1, $d4(a4)               ; o.acao_b
  0322A6  bmi.b    $322aa
  0322A8  rts      
loc_0322AA:
  0322AA  clr.w    $278e(a5)
  0322AE  lea.l    $323d8(pc), a0
  0322B2  nop      
  0322B4  move.w   #$3500, d0
  0322B8  jsr      $3434.l                    ; spawn_object
  0322BE  move.l   a4, $84(a1)
  0322C2  move.w   #$4, $d2(a4)               ; o.acao_a
  0322C8  move.l   #$322ce, (a4)              ; -> ko_espera

; ----------------------------------------------------------------------
ko_espera:   ; $0322CE
  0322CE  subq.w   #$1, $d2(a4)               ; o.acao_a
  0322D2  bmi.b    $322d6
  0322D4  rts      
loc_0322D6:
  0322D6  move.w   #$4, $d2(a4)               ; o.acao_a
  0322DC  move.l   #$322e2, (a4)              ; -> ko_cria_cheio_e_contorno

; ----------------------------------------------------------------------
ko_cria_cheio_e_contorno:   ; $0322E2
  0322E2  subq.w   #$1, $d2(a4)               ; o.acao_a
  0322E6  bmi.b    $322ea
  0322E8  rts      
loc_0322EA:
  0322EA  lea.l    $32446(pc), a0
  0322EE  nop      
  0322F0  move.w   #$3500, d0
  0322F4  jsr      $3434.l                    ; spawn_object
  0322FA  bsr.w    $316e0                     ; letreiro_prepara_sprite
  0322FE  move.w   #$bc, $72(a1)
  032304  move.w   #$a0, $24(a1)
  03230A  move.w   #$58, $26(a1)
  032310  clr.b    $d1(a1)
  032314  ori.b    #$10, $3b(a1)
  03231A  lea.l    (a1), a2
  03231C  lea.l    $32446(pc), a0
  032320  nop      
  032322  move.w   #$3500, d0
  032326  jsr      $3434.l                    ; spawn_object
  03232C  bsr.w    $316e0                     ; letreiro_prepara_sprite
  032330  move.w   #$bd, $72(a1)
  032336  move.w   #$a0, $24(a1)
  03233C  move.w   #$58, $26(a1)
  032342  move.b   #$1, $d1(a1)
  032348  ori.b    #$10, $3b(a1)
  03234E  move.l   a2, $88(a1)
  032352  move.l   a1, $88(a2)
  032356  move.l   #$3235c, (a4)              ; -> ko_sincronismo_0

; ----------------------------------------------------------------------
ko_sincronismo_0:   ; $03235C
  03235C  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  032362  bcc.b    $32366
  032364  rts      
loc_032366:
  032366  movea.l  $84(a4), a0                ; o.pai
  03236A  addq.b   #$1, $d1(a0)
  03236E  move.l   #$32374, (a4)              ; -> ko_sincronismo_1

; ----------------------------------------------------------------------
ko_sincronismo_1:   ; $032374
  032374  movea.l  $84(a4), a0                ; o.pai
  032378  cmpi.b   #$2, $d1(a0)
  03237E  bcc.b    $32382
  032380  rts      
loc_032382:
  032382  addq.b   #$1, $d1(a4)               ; o.cont_flags
  032386  move.l   #$3238c, (a4)              ; -> ko_sincronismo_2

; ----------------------------------------------------------------------
ko_sincronismo_2:   ; $03238C
  03238C  cmpi.b   #$5, $d1(a4)               ; o.cont_flags
  032392  bcc.b    $32396
  032394  rts      
loc_032396:
  032396  movea.l  $84(a4), a0                ; o.pai
  03239A  addq.b   #$1, $d1(a0)
  03239E  move.l   #$323a4, (a4)              ; -> ko_sincronismo_3

; ----------------------------------------------------------------------
ko_sincronismo_3:   ; $0323A4
  0323A4  movea.l  $84(a4), a0                ; o.pai
  0323A8  cmpi.b   #$4, $d1(a0)
  0323AE  bcc.b    $323b2
  0323B0  rts      
loc_0323B2:
  0323B2  addq.b   #$1, $d1(a4)               ; o.cont_flags
  0323B6  move.l   #$323bc, (a4)              ; -> ko_fim

; ----------------------------------------------------------------------
ko_fim:   ; $0323BC
  0323BC  cmpi.b   #$d, $d1(a4)               ; o.cont_flags
  0323C2  bcc.b    $323c6
  0323C4  rts      
loc_0323C6:
  0323C6  movea.l  $84(a4), a0                ; o.pai
  0323CA  move.b   #$f, $d1(a0)
  0323D0  jmp      $34a8.l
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
ko_pisca_0:   ; $0323D8
  0323D8  tst.b    -$7f24(a5)
  0323DC  beq.w    $3242e                     ; ko_pisca_fim
  0323E0  bsr.w    $31f30                     ; ko_esconde_cenario
  0323E4  andi.b   #$fd, $278a(a5)
  0323EA  clr.w    $5936(a5)
  0323EE  move.w   #$2, $d2(a4)               ; o.acao_a
  0323F4  move.l   #$323fa, (a4)              ; -> ko_pisca_1

; ----------------------------------------------------------------------
ko_pisca_1:   ; $0323FA
  0323FA  subq.w   #$1, $d2(a4)               ; o.acao_a
  0323FE  bmi.b    $32402
  032400  rts      
loc_032402:
  032402  andi.b   #$fd, $278a(a5)
  032408  move.w   #$7fff, $5936(a5)
  03240E  move.w   #$2, $d2(a4)               ; o.acao_a
  032414  move.l   #$3241a, (a4)              ; -> ko_pisca_2

; ----------------------------------------------------------------------
ko_pisca_2:   ; $03241A
  03241A  subq.w   #$1, $d2(a4)               ; o.acao_a
  03241E  bmi.b    $32422
  032420  rts      
loc_032422:
  032422  bsr.w    $31fcc                     ; ko_mostra_cenario
  032426  move.l   #$3242e, (a4)              ; -> ko_pisca_fim
  03242C  rts      

; ----------------------------------------------------------------------
ko_pisca_fim:   ; $03242E
  03242E  andi.b   #$fd, $278a(a5)
  032434  clr.w    $5936(a5)
  032438  movea.l  $84(a4), a0                ; o.pai
  03243C  addq.b   #$1, $d1(a0)
  032440  jmp      $34a8.l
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
ko_peca_inicio:   ; $032446
  032446  move.w   #$4, $d2(a4)               ; o.acao_a
  03244C  move.l   #$32452, (a4)              ; -> ko_peca_branca

; ----------------------------------------------------------------------
ko_peca_branca:   ; $032452
  032452  subq.w   #$1, $d2(a4)               ; o.acao_a
  032456  bpl.w    $31860
  03245A  move.w   #$a6a6, $2e(a4)
  032460  move.w   #$2, $d2(a4)               ; o.acao_a
  032466  move.l   #$3246c, (a4)              ; -> ko_peca_cor_0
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
ko_peca_cor_0:   ; $03246C
  03246C  subq.w   #$1, $d2(a4)               ; o.acao_a
  032470  bpl.w    $31860
  032474  move.w   #$ffff, $2e(a4)
  03247A  move.w   #$a, $d2(a4)               ; o.acao_a
  032480  move.l   #$32486, (a4)              ; -> ko_peca_cor_1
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
ko_peca_cor_1:   ; $032486
  032486  subq.w   #$1, $d2(a4)               ; o.acao_a
  03248A  bpl.w    $31860
  03248E  movea.l  $84(a4), a0                ; o.pai
  032492  addq.b   #$1, $d1(a0)
  032496  move.l   #$3249c, (a4)              ; -> ko_peca_cor_2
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
ko_peca_cor_2:   ; $03249C
  03249C  movea.l  $84(a4), a0                ; o.pai
  0324A0  cmpi.b   #$4, $d1(a0)
  0324A6  bcs.w    $31860
  0324AA  move.w   #$1e, $d2(a4)              ; o.acao_a
  0324B0  move.l   #$324b6, (a4)              ; -> ko_peca_segura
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
ko_peca_segura:   ; $0324B6
  0324B6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0324BA  bpl.w    $31860
  0324BE  movea.l  $84(a4), a0                ; o.pai
  0324C2  addq.b   #$1, $d1(a0)
  0324C6  move.l   #$324cc, (a4)              ; -> ko_peca_solta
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
ko_peca_solta:   ; $0324CC
  0324CC  movea.l  $84(a4), a0                ; o.pai
  0324D0  cmpi.b   #$7, $d1(a0)
  0324D6  bcs.w    $31860
  0324DA  move.w   #$1e, $d2(a4)              ; o.acao_a
  0324E0  btst.b   #$6, $283e(a5)
  0324E6  beq.b    $324ee
  0324E8  move.w   #$5a, $d2(a4)              ; o.acao_a
loc_0324EE:
  0324EE  move.l   #$324f4, (a4)              ; -> ko_peca_parada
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
ko_peca_parada:   ; $0324F4
  0324F4  subq.w   #$1, $d2(a4)               ; o.acao_a
  0324F8  bpl.w    $31860
  0324FC  move.l   #$32502, (a4)              ; -> ko_peca_sai_inicio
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
ko_peca_sai_inicio:   ; $032502
  032502  move.w   #$9c, $c2(a4)              ; o.acao_e
  032508  move.l   #$100000, $50(a4)          ; o.vel_x
  032510  move.l   #$fffe0000, $c6(a4)
  032518  tst.b    $d1(a4)                    ; o.cont_flags
  03251C  beq.b    $32534
  03251E  move.w   #$9c, $c2(a4)              ; o.acao_e
  032524  move.l   #$fff00000, $50(a4)        ; o.vel_x
  03252C  move.l   #$20000, $c6(a4)
loc_032534:
  032534  move.l   #$3253a, (a4)              ; -> ko_peca_clareia_0

; ----------------------------------------------------------------------
ko_peca_clareia_0:   ; $03253A
  03253A  bsr.w    $325fc                     ; ko_peca_acelera_ate_alvo
  03253E  tst.w    d0
  032540  beq.w    $31860
  032544  move.b   #$fe, $3a(a4)
  03254A  move.w   #$2, $d2(a4)               ; o.acao_a
  032550  move.l   #$32556, (a4)              ; -> ko_peca_clareia_1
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
ko_peca_clareia_1:   ; $032556
  032556  subq.w   #$1, $d2(a4)               ; o.acao_a
  03255A  bpl.w    $31860
  03255E  move.b   #$fd, $3a(a4)
  032564  move.w   #$2, $d2(a4)               ; o.acao_a
  03256A  move.l   #$32570, (a4)              ; -> ko_peca_vira_contorno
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
ko_peca_vira_contorno:   ; $032570
  032570  subq.w   #$1, $d2(a4)               ; o.acao_a
  032574  bpl.w    $31860
  032578  movea.l  $84(a4), a0                ; o.pai
  03257C  addq.b   #$1, $d1(a0)
  032580  move.b   #$77, $3a(a4)
  032586  addq.w   #$2, $72(a4)               ; o.acao
  03258A  move.l   #$32590, (a4)              ; -> ko_peca_contorno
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
ko_peca_contorno:   ; $032590
  032590  move.w   #$ffd0, $c2(a4)            ; o.acao_e
  032596  move.l   #$fff00000, $50(a4)        ; o.vel_x
  03259E  move.l   #$fffe0000, $c6(a4)
  0325A6  tst.b    $d1(a4)                    ; o.cont_flags
  0325AA  beq.b    $325c2
  0325AC  move.w   #$16f, $c2(a4)             ; o.acao_e
  0325B2  move.l   #$100000, $50(a4)          ; o.vel_x
  0325BA  move.l   #$20000, $c6(a4)
loc_0325C2:
  0325C2  move.w   #$5, $d2(a4)               ; o.acao_a
  0325C8  move.l   #$325ce, (a4)              ; -> ko_peca_contorno_espera

; ----------------------------------------------------------------------
ko_peca_contorno_espera:   ; $0325CE
  0325CE  subq.w   #$1, $d2(a4)               ; o.acao_a
  0325D2  bpl.w    $31860
  0325D6  movea.l  $84(a4), a0                ; o.pai
  0325DA  addq.b   #$1, $d1(a0)
  0325DE  move.l   #$325e4, (a4)              ; -> ko_peca_contorno_sai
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
ko_peca_contorno_sai:   ; $0325E4
  0325E4  move.b   #$40, d0
  0325E8  bsr.w    $30e3c                     ; zoom_x_subtrai
  0325EC  tst.w    d1
  0325EE  beq.w    $31b3a                     ; ko_peca_some
  0325F2  move.l   #$31b3a, (a4)              ; -> ko_peca_some
  0325F8  bra.w    $31b3a                     ; ko_peca_some

; ----------------------------------------------------------------------
ko_peca_acelera_ate_alvo:   ; $0325FC
  0325FC  moveq    #$0, d0
  0325FE  move.l   $c6(a4), d1
  032602  add.l    d1, $50(a4)                ; o.vel_x
  032606  move.w   $50(a4), d1                ; o.vel_x
  03260A  add.w    d1, $24(a4)
  03260E  move.w   $c2(a4), d1                ; o.acao_e
  032612  tst.b    $d1(a4)                    ; o.cont_flags
  032616  bne.b    $32620
  032618  cmp.w    $24(a4), d1
  03261C  bgt.b    $3262c
  03261E  bra.b    $32626
loc_032620:
  032620  cmp.w    $24(a4), d1
  032624  blt.b    $3262c
loc_032626:
  032626  move.w   d1, $24(a4)
  03262A  moveq    #$1, d0
loc_03262C:
  03262C  rts      
