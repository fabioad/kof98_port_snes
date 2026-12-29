; KOF'98 (68000), rotinas de winner. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
winner_fim_proxima_tela:   ; $02E14A
  02E14A  cmpi.b   #$3, $6c35(a5)
  02E150  beq.w    $33096
  02E154  btst.b   #$0, $6c35(a5)
  02E15A  beq.b    $2e164
  02E15C  lea.l    $100(a5), a4
  02E160  bsr.w    $32f20                     ; motor_032f20
loc_02E164:
  02E164  btst.b   #$1, $6c35(a5)
  02E16A  beq.b    $2e174
  02E16C  lea.l    $300(a5), a4
  02E170  bsr.w    $32f20                     ; motor_032f20
loc_02E174:
  02E174  rts      
        ; ...
loc_033096:
  033096  cmpi.b   #$7, $2849(a5)
  03309C  beq.b    $330a8
  03309E  btst.b   #$1, $2849(a5)
  0330A4  bne.w    $33178
loc_0330A8:
  0330A8  move.b   #$3, $2784(a5)
  0330AE  move.b   $27f2(a5), $6d1b(a5)
  0330B4  andi.b   #$fc, $27f2(a5)
  0330BA  move.b   #$0, $10fdb6.l
  0330C2  move.b   #$0, $10fdb7.l
  0330CA  cmpi.b   #$7, $2849(a5)
  0330D0  bne.b    $330da
  0330D2  btst.b   #$0, $6bf2(a5)
  0330D8  bne.b    $33132
loc_0330DA:
  0330DA  tst.b    $10fd82.l
  0330E0  bne.b    $330e8
  0330E2  tst.w    $2816(a5)
  0330E6  beq.b    $33132
loc_0330E8:
  0330E8  tst.b    $10fd8b.l
  0330EE  beq.w    $33132
  0330F2  jsr      $1ce8.l                    ; motor_001ce8
  0330F8  btst.b   #$0, d0
  0330FC  beq.w    $33108
  033100  move.b   #$2, $10fdb6.l
loc_033108:
  033108  btst.b   #$1, d0
  03310C  beq.w    $33118
  033110  move.b   #$2, $10fdb7.l
loc_033118:
  033118  move.b   #$0, $2790(a5)
  03311E  move.b   #$0, $2791(a5)
  033124  clr.b    $6be7(a5)
  033128  move.l   #$8a55c, $500(a5)
  033130  rts      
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

; ----------------------------------------------------------------------
luta_fim_vai_para_winner:   ; $02EFCA
  02EFCA  jsr      $2cc8.w                    ; cortina_fecha
  02EFCE  beq.w    $2f054
  02EFD2  cmpi.l   #$8d360, $36(a4)
  02EFDA  beq.b    $2efe4
  02EFDC  move.w   #$5, d0
  02EFE0  jsr      $7a98.w                    ; play_sound
loc_02EFE4:
  02EFE4  tst.w    $25a(a5)
  02EFE8  beq.b    $2f002
  02EFEA  move.w   $25a(a5), d0
  02EFEE  add.w    d0, $238(a5)
  02EFF2  cmpi.w   #$67, $238(a5)
  02EFF8  blt.w    $2f002
  02EFFC  move.w   #$67, $238(a5)
loc_02F002:
  02F002  tst.w    $45a(a5)
  02F006  beq.b    $2f020
  02F008  move.w   $45a(a5), d0
  02F00C  add.w    d0, $438(a5)
  02F010  cmpi.w   #$67, $438(a5)
  02F016  blt.w    $2f020
  02F01A  move.w   #$67, $438(a5)
loc_02F020:
  02F020  cmpi.b   #$7, $2849(a5)
  02F026  bne.b    $2f040
  02F028  tst.b    $6c3f(a5)
  02F02C  beq.b    $2f040
  02F02E  moveq    #$0, d0
  02F030  move.b   $6c3f(a5), d0
  02F034  moveq    #$1, d1
  02F036  andi.b   #$e0, ccr
  02F03A  sbcd.b   d1, d0
  02F03C  move.b   d0, $6c3f(a5)
loc_02F040:
  02F040  andi.b   #$7f, $2788(a5)
  02F046  movem.l  d0-d7/a0-a6, -(a7)
  02F04A  movem.l  (a7)+, d0-d7/a0-a6
  02F04E  move.l   $36(a4), $500(a5)
loc_02F054:
  02F054  tst.b    $2841(a5)
  02F058  bmi.b    $2f066
  02F05A  movea.l  $6c0c(a5), a0
  02F05E  jsr      (a0)
  02F060  movea.l  $6c10(a5), a0
  02F064  jsr      (a0)
loc_02F066:
  02F066  movem.l  a4, -(a7)
  02F06A  lea.l    $500(a5), a4
  02F06E  bsr.w    $30628                     ; motor_030628
  02F072  movem.l  (a7)+, a4
  02F076  rts      

; ----------------------------------------------------------------------
conta_times_vencidos:   ; $0332B0
  0332B0  moveq    #$0, d0
  0332B2  move.l   $2796(a5), d2
  0332B6  moveq    #$1f, d1
loc_0332B8:
  0332B8  btst.l   d1, d2
  0332BA  beq.w    $332c0
  0332BE  addq.w   #$1, d0
loc_0332C0:
  0332C0  dbra     d1, $332b8
  0332C4  rts      

; ----------------------------------------------------------------------
camada_desenha:   ; $08D354
  08D354  jsr      $8314.l                    ; camada_zoom
  08D35A  jmp      $7e34.l                    ; camada_posiciona

; ----------------------------------------------------------------------
winner_entrada:   ; $08D360
  08D360  move.w   #$5, d0
  08D364  jsr      $7a98.w                    ; play_sound
  08D368  move.w   #$8, d0
  08D36C  jsr      $7a98.w                    ; play_sound
  08D370  move.w   #$8, d0
  08D374  jsr      $7a98.w                    ; play_sound
  08D378  jsr      $33d0.l                    ; limpa_objetos
  08D37E  jsr      $7c58.l                    ; desliga_planos
  08D384  jsr      $c004c8.l
  08D38A  bsr.w    $8e494                     ; winner_zera_variaveis
  08D38E  clr.b    $6d1c(a5)
  08D392  move.b   $27f2(a5), d0
  08D396  andi.b   #$3, d0
  08D39A  cmpi.b   #$3, d0
  08D39E  bne.b    $8d3ac
  08D3A0  move.l   $6c36(a5), $5aec(a5)
  08D3A6  move.l   $6c3a(a5), $5af0(a5)
loc_08D3AC:
  08D3AC  clr.l    $6d24(a5)
  08D3B0  clr.l    $6d28(a5)
  08D3B4  ori.b    #$2, $2788(a5)
  08D3BA  andi.b   #$fb, $2788(a5)
  08D3C0  andi.b   #$fd, $278a(a5)
  08D3C6  move.w   #$7fff, $5936(a5)
  08D3CC  lea.l    $6c1c(a5), a2
  08D3D0  btst.b   #$0, $6c35(a5)
  08D3D6  beq.b    $8d3dc
  08D3D8  lea.l    $6c28(a5), a2
loc_08D3DC:
  08D3DC  tst.l    (a2)
  08D3DE  beq.b    $8d3e6
  08D3E0  bset.b   #$0, $6d43(a5)
loc_08D3E6:
  08D3E6  move.l   #$8d3f0, $500(a5)
  08D3EE  rts      

; ----------------------------------------------------------------------
winner_paletas:   ; $08D3F0
  08D3F0  lea.l    $2db90.l, a0
  08D3F6  lea.l    $2db90.l, a1
  08D3FC  jsr      $4d7e.l                    ; paletas_carrega_lista
  08D402  move.l   #$8d40c, $500(a5)
  08D40A  rts      

; ----------------------------------------------------------------------
winner_escolhe_a_abertura:   ; $08D40C
  08D40C  bsr.w    $8f724                     ; winner_perdeu_o_chefe
  08D410  tst.w    d0
  08D412  bne.w    $8d462
  08D416  btst.b   #$0, $283d(a5)
  08D41C  beq.b    $8d446
  08D41E  andi.b   #$fd, $278a(a5)
  08D424  clr.w    $5936(a5)
  08D428  lea.l    $8dbf8(pc), a0
  08D42C  move.w   #$1000, d0
  08D430  jsr      $3434.l                    ; spawn_object
  08D436  move.l   a4, $84(a1)
  08D43A  move.l   #$8d518, $500(a5)
  08D442  bra.w    $8d518                     ; winner_espera_fim
loc_08D446:
  08D446  lea.l    $8d638(pc), a0
  08D44A  move.w   #$1000, d0
  08D44E  jsr      $3434.l                    ; spawn_object
  08D454  move.l   a4, $84(a1)
  08D458  move.l   #$8d488, $500(a5)
  08D460  bra.b    $8d488                     ; winner_espera_abertura_longa
loc_08D462:
  08D462  cmpi.w   #$2, d0
  08D466  beq.w    $8d550
  08D46A  lea.l    $8e194(pc), a0
  08D46E  move.w   #$1000, d0
  08D472  jsr      $3434.l                    ; spawn_object
  08D478  move.l   a4, $84(a1)
  08D47C  move.l   #$8d518, $500(a5)
  08D484  bra.w    $8d518                     ; winner_espera_fim
        ; ...
loc_08D550:
  08D550  clr.l    $6c14(a5)
  08D554  clr.l    $6c20(a5)
  08D558  clr.l    $6c18(a5)
  08D55C  clr.l    $6c24(a5)
  08D560  move.l   $5aec(a5), $6c36(a5)
  08D566  move.l   $5af0(a5), $6c3a(a5)
  08D56C  tst.b    $2849(a5)
  08D570  beq.b    $8d57c
  08D572  cmpi.b   #$1, $2849(a5)
  08D578  bne.w    $8d602
loc_08D57C:
  08D57C  cmpi.b   #$3, $27f2(a5)
  08D582  beq.w    $8d602
  08D586  lea.l    $6c36(a5), a0
  08D58A  lea.l    $270(a5), a3
  08D58E  btst.b   #$0, $6c35(a5)
  08D594  beq.b    $8d59e
  08D596  lea.l    $6c3a(a5), a0
  08D59A  lea.l    $470(a5), a3
loc_08D59E:
  08D59E  tst.b    (a3)
  08D5A0  bmi.b    $8d602
  08D5A2  tst.b    $6d44(a5)
  08D5A6  bmi.b    $8d602
  08D5A8  jsr      $332b0.l                   ; conta_times_vencidos
  08D5AE  cmpi.w   #$2, d0
  08D5B2  beq.b    $8d5c2
  08D5B4  cmpi.w   #$3, d0
  08D5B8  beq.b    $8d5da
  08D5BA  cmpi.w   #$4, d0
  08D5BE  beq.b    $8d5f2
  08D5C0  bra.b    $8d602
loc_08D5C2:
  08D5C2  btst.b   #$0, $283f(a5)
  08D5C8  beq.w    $8d602
  08D5CC  cmpi.l   #$100000, (a0)
  08D5D2  blt.w    $8d602
  08D5D6  bra.w    $8d5fc
loc_08D5DA:
  08D5DA  btst.b   #$0, $6d43(a5)
  08D5E0  beq.w    $8d602
  08D5E4  cmpi.l   #$100000, (a0)
  08D5EA  blt.w    $8d602
  08D5EE  bra.w    $8d5fc
loc_08D5F2:
  08D5F2  btst.b   #$1, $6d43(a5)
  08D5F8  beq.w    $8d602
loc_08D5FC:
  08D5FC  ori.b    #$80, $6d44(a5)
loc_08D602:
  08D602  clr.l    $6d24(a5)
  08D606  clr.l    $6d28(a5)
  08D60A  clr.l    $6c1c(a5)
  08D60E  clr.l    $6c28(a5)
  08D612  move.l   #$8d61c, $500(a5)
  08D61A  rts      

; ----------------------------------------------------------------------
winner_espera_abertura_longa:   ; $08D488
  08D488  tst.b    $6d2c(a5)
  08D48C  bmi.b    $8d4a8
  08D48E  cmpi.b   #$1, $6d2c(a5)
  08D494  beq.b    $8d498
  08D496  rts      
loc_08D498:
  08D498  jsr      $33d0.l                    ; limpa_objetos
  08D49E  move.l   #$8d4b2, $500(a5)
  08D4A6  rts      
loc_08D4A8:
  08D4A8  move.l   #$8d518, $500(a5)
  08D4B0  bra.b    $8d518                     ; winner_espera_fim

; ----------------------------------------------------------------------
winner_pula_inicio:   ; $08D4B2
  08D4B2  move.w   #$1, $5b9a(a5)
  08D4B8  move.w   #$0, $5b9c(a5)
  08D4BE  move.w   #$1, $5b9e(a5)
  08D4C4  move.w   #$1b, $5ba0(a5)
  08D4CA  ori.b    #$a, $2788(a5)
  08D4D0  move.l   #$8d4d8, $500(a5)

; ----------------------------------------------------------------------
winner_pula_fecha_cortina:   ; $08D4D8
  08D4D8  jsr      $2cc8.l                    ; cortina_fecha
  08D4DE  bne.b    $8d4e2
  08D4E0  rts      
loc_08D4E2:
  08D4E2  jsr      $33d0.l                    ; limpa_objetos
  08D4E8  jsr      $7c58.l                    ; desliga_planos
  08D4EE  jsr      $c004c8.l
  08D4F4  move.l   #$8d4fe, $500(a5)
  08D4FC  rts      

; ----------------------------------------------------------------------
winner_pula_cria_curta:   ; $08D4FE
  08D4FE  lea.l    $8dbf8(pc), a0
  08D502  move.w   #$1000, d0
  08D506  jsr      $3434.l                    ; spawn_object
  08D50C  move.l   a4, $84(a1)
  08D510  move.l   #$8d518, $500(a5)

; ----------------------------------------------------------------------
winner_espera_fim:   ; $08D518
  08D518  tst.b    $d1(a4)                    ; o.cont_flags
  08D51C  bne.b    $8d520
  08D51E  rts      
loc_08D520:
  08D520  clr.w    $d2(a4)                    ; o.acao_a
  08D524  move.l   #$8d548, (a4)              ; -> winner_espera_fim_60
  08D52A  btst.b   #$6, $6d43(a5)
  08D530  beq.b    $8d548                     ; winner_espera_fim_60
  08D532  movem.l  d0-d1/a0, -(a7)
  08D536  move.w   #$e, d0
  08D53A  jsr      $7a6e.w                    ; play_music
  08D53E  movem.l  (a7)+, d0-d1/a0
  08D542  move.w   #$3c, $d2(a4)              ; o.acao_a

; ----------------------------------------------------------------------
winner_espera_fim_60:   ; $08D548
  08D548  subq.w   #$1, $d2(a4)               ; o.acao_a
  08D54C  bmi.b    $8d550
  08D54E  rts      
loc_08D550:
  08D550  clr.l    $6c14(a5)
  08D554  clr.l    $6c20(a5)
  08D558  clr.l    $6c18(a5)
  08D55C  clr.l    $6c24(a5)
  08D560  move.l   $5aec(a5), $6c36(a5)
  08D566  move.l   $5af0(a5), $6c3a(a5)
  08D56C  tst.b    $2849(a5)
  08D570  beq.b    $8d57c
  08D572  cmpi.b   #$1, $2849(a5)
  08D578  bne.w    $8d602
loc_08D57C:
  08D57C  cmpi.b   #$3, $27f2(a5)
  08D582  beq.w    $8d602
  08D586  lea.l    $6c36(a5), a0
  08D58A  lea.l    $270(a5), a3
  08D58E  btst.b   #$0, $6c35(a5)
  08D594  beq.b    $8d59e
  08D596  lea.l    $6c3a(a5), a0
  08D59A  lea.l    $470(a5), a3
loc_08D59E:
  08D59E  tst.b    (a3)
  08D5A0  bmi.b    $8d602
  08D5A2  tst.b    $6d44(a5)
  08D5A6  bmi.b    $8d602
  08D5A8  jsr      $332b0.l                   ; conta_times_vencidos
  08D5AE  cmpi.w   #$2, d0
  08D5B2  beq.b    $8d5c2
  08D5B4  cmpi.w   #$3, d0
  08D5B8  beq.b    $8d5da
  08D5BA  cmpi.w   #$4, d0
  08D5BE  beq.b    $8d5f2
  08D5C0  bra.b    $8d602
loc_08D5C2:
  08D5C2  btst.b   #$0, $283f(a5)
  08D5C8  beq.w    $8d602
  08D5CC  cmpi.l   #$100000, (a0)
  08D5D2  blt.w    $8d602
  08D5D6  bra.w    $8d5fc
loc_08D5DA:
  08D5DA  btst.b   #$0, $6d43(a5)
  08D5E0  beq.w    $8d602
  08D5E4  cmpi.l   #$100000, (a0)
  08D5EA  blt.w    $8d602
  08D5EE  bra.w    $8d5fc
loc_08D5F2:
  08D5F2  btst.b   #$1, $6d43(a5)
  08D5F8  beq.w    $8d602
loc_08D5FC:
  08D5FC  ori.b    #$80, $6d44(a5)
loc_08D602:
  08D602  clr.l    $6d24(a5)
  08D606  clr.l    $6d28(a5)
  08D60A  clr.l    $6c1c(a5)
  08D60E  clr.l    $6c28(a5)
  08D612  move.l   #$8d61c, $500(a5)
  08D61A  rts      

; ----------------------------------------------------------------------
winner_fim:   ; $08D61C
  08D61C  andi.b   #$fd, $278a(a5)
  08D622  clr.w    $5936(a5)
  08D626  move.l   #$8d360, $536(a5)
  08D62E  move.l   #$2e14a, $500(a5)
  08D636  rts      

; ----------------------------------------------------------------------
longa_inicio:   ; $08D638
  08D638  lea.l    $8f764(pc), a0
  08D63C  nop      
  08D63E  move.w   #$3500, d0
  08D642  jsr      $3434.l                    ; spawn_object
  08D648  move.l   #$108500, $84(a1)
  08D650  andi.b   #$fd, $278a(a5)
  08D656  move.w   #$7fff, $5936(a5)
  08D65C  move.l   #$8d664, (a4)              ; -> longa_limpa_fix
  08D662  rts      

; ----------------------------------------------------------------------
longa_limpa_fix:   ; $08D664
  08D664  jsr      $7026.l                    ; limpa_fix
  08D66A  andi.b   #$f7, $2788(a5)
  08D670  move.l   #$8d676, (a4)              ; -> longa_som

; ----------------------------------------------------------------------
longa_som:   ; $08D676
  08D676  move.w   #$10, d0
  08D67A  jsr      $7a98.w                    ; play_sound
  08D67E  movem.l  d0-d1/a0, -(a7)
  08D682  move.w   #$24, d0
  08D686  jsr      $7a6e.w                    ; play_music
  08D68A  movem.l  (a7)+, d0-d1/a0
  08D68E  move.b   #$5, $d1(a4)               ; o.cont_flags
  08D694  move.l   #$8d69a, (a4)              ; -> longa_cria_clarao

; ----------------------------------------------------------------------
longa_cria_clarao:   ; $08D69A
  08D69A  moveq    #$2, d0
  08D69C  lea.l    $8e510(pc), a0
  08D6A0  jsr      $7af8.l                    ; camada_cria
  08D6A6  move.l   a4, $36(a1)
  08D6AA  move.l   #$8d6b0, (a4)              ; -> longa_espera_clarao

; ----------------------------------------------------------------------
longa_espera_clarao:   ; $08D6B0
  08D6B0  cmpi.b   #$6, $d1(a4)               ; o.cont_flags
  08D6B6  bcc.b    $8d6ba
  08D6B8  rts      
loc_08D6BA:
  08D6BA  move.l   #$8d6c2, (a4)              ; -> longa_cria_fundo
  08D6C0  rts      

; ----------------------------------------------------------------------
longa_cria_fundo:   ; $08D6C2
  08D6C2  andi.b   #$7f, $3385(a5)
  08D6C8  moveq    #$0, d0
  08D6CA  lea.l    $8e69e(pc), a0
  08D6CE  jsr      $7af8.l                    ; camada_cria
  08D6D4  move.l   a4, $36(a1)
  08D6D8  move.l   #$8d6de, (a4)              ; -> longa_espera_fundo

; ----------------------------------------------------------------------
longa_espera_fundo:   ; $08D6DE
  08D6DE  cmpi.b   #$7, $d1(a4)               ; o.cont_flags
  08D6E4  bcc.b    $8d6e8
  08D6E6  rts      
loc_08D6E8:
  08D6E8  moveq    #$1, d0
  08D6EA  lea.l    $8eef4(pc), a0
  08D6EE  jsr      $7af8.l                    ; camada_cria
  08D6F4  move.w   #$0, $c6(a1)
  08D6FA  move.w   #$0, $c8(a1)
  08D700  move.l   a4, $36(a1)
  08D704  lea.l    $284b(a5), a0
  08D708  btst.b   #$0, $6c35(a5)
  08D70E  beq.b    $8d714
  08D710  lea.l    $285c(a5), a0
loc_08D714:
  08D714  cmpi.b   #$c, (a0)
  08D718  beq.b    $8d728
  08D71A  cmpi.b   #$d, (a0)
  08D71E  beq.b    $8d728
  08D720  btst.b   #$0, $2849(a5)
  08D726  bne.b    $8d72e
loc_08D728:
  08D728  addq.b   #$2, $d1(a4)               ; o.cont_flags
  08D72C  bra.b    $8d768
loc_08D72E:
  08D72E  lea.l    $8e32e(pc), a0
  08D732  move.w   #$3500, d0
  08D736  jsr      $3434.l                    ; spawn_object
  08D73C  move.l   a4, $84(a1)
  08D740  move.b   #$80, $3b(a1)
  08D746  clr.b    $c6(a1)
  08D74A  lea.l    $8e32e(pc), a0
  08D74E  move.w   #$3500, d0
  08D752  jsr      $3434.l                    ; spawn_object
  08D758  move.l   a4, $84(a1)
  08D75C  move.b   #$80, $3b(a1)
  08D762  move.b   #$1, $c6(a1)
loc_08D768:
  08D768  move.l   #$8d76e, (a4)              ; -> longa_espera_retratos

; ----------------------------------------------------------------------
longa_espera_retratos:   ; $08D76E
  08D76E  cmpi.b   #$a, $d1(a4)               ; o.cont_flags
  08D774  bcc.b    $8d778
  08D776  rts      
loc_08D778:
  08D778  move.b   #$ff, $6d2c(a5)
  08D77E  move.w   #$1e, d1
  08D782  btst.b   #$0, $6c35(a5)
  08D788  beq.b    $8d78e
  08D78A  move.w   #$1f, d1
loc_08D78E:
  08D78E  move.w   #$22, d2
  08D792  move.w   #$0, d3
  08D796  jsr      $4de0.l                    ; paletas_carrega
  08D79C  moveq    #$4, d0
  08D79E  lea.l    $8e86a(pc), a0
  08D7A2  jsr      $7af8.l                    ; camada_cria
  08D7A8  moveq    #$5, d0
  08D7AA  lea.l    $8e906(pc), a0
  08D7AE  jsr      $7af8.l                    ; camada_cria
  08D7B4  move.l   a4, $84(a1)
  08D7B8  move.l   #$8d7be, (a4)              ; -> longa_abre_painel

; ----------------------------------------------------------------------
longa_abre_painel:   ; $08D7BE
  08D7BE  move.b   #$ff, $3504(a5)
  08D7C4  move.l   #$8d7ca, (a4)              ; -> longa_espera_frase

; ----------------------------------------------------------------------
longa_espera_frase:   ; $08D7CA
  08D7CA  cmpi.b   #$b, $d1(a4)               ; o.cont_flags
  08D7D0  bcc.b    $8d7d4
  08D7D2  rts      
loc_08D7D4:
  08D7D4  move.l   #$8dd2c, (a4)              ; -> bonus_escolhe
  08D7DA  rts      

; ----------------------------------------------------------------------
sobra_escurece_entrada:   ; $08D7DC
  08D7DC  lea.l    $8d8e6(pc), a0
  08D7E0  nop      
  08D7E2  lea.l    $40(a4), a1
  08D7E6  move.w   #$6, d7
loc_08D7EA:
  08D7EA  move.w   (a0)+, (a1)+
  08D7EC  dbra     d7, $8d7ea
  08D7F0  bsr.w    $8d8f4                     ; sobra_paleta_do_vencedor
  08D7F4  move.w   d1, $40(a4)
  08D7F8  move.b   #$0, $c6(a4)
  08D7FE  bsr.w    $8d980                     ; sobra_paleta_do_companheiro
  08D802  move.w   d1, $44(a4)
  08D806  move.b   #$1, $c6(a4)
  08D80C  bsr.w    $8d980                     ; sobra_paleta_do_companheiro
  08D810  move.w   d1, $48(a4)
  08D814  move.w   #$ffc0, $c2(a4)            ; o.acao_e
  08D81A  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08D820  lea.l    $40(a4), a0
  08D824  jsr      $4ff4.l                    ; paletas_soma_brilho
  08D82A  move.l   #$8d832, (a4)              ; -> sobra_escurece_entrada_2
  08D830  rts      

; ----------------------------------------------------------------------
sobra_escurece_entrada_2:   ; $08D832
  08D832  addi.w   #$2, $c2(a4)               ; o.acao_e
  08D838  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08D83E  lea.l    $40(a4), a0
  08D842  jsr      $4ff4.l                    ; paletas_soma_brilho
  08D848  tst.w    $c2(a4)                    ; o.acao_e
  08D84C  bpl.b    $8d850
  08D84E  rts      
loc_08D850:
  08D850  movea.l  $84(a4), a0                ; o.pai
  08D854  addq.b   #$1, $d1(a0)
  08D858  jmp      $34a8.l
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
sobra_escurece_saida_2:   ; $08D85E
  08D85E  move.w   #$0, $c2(a4)               ; o.acao_e
  08D864  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08D86A  lea.l    $40(a4), a0
  08D86E  jsr      $4ff4.l                    ; paletas_soma_brilho
  08D874  move.l   #$8d87c, (a4)              ; -> sobra_escurece_saida_3
  08D87A  rts      

; ----------------------------------------------------------------------
sobra_escurece_saida_3:   ; $08D87C
  08D87C  subi.w   #$2, $c2(a4)               ; o.acao_e
  08D882  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08D888  lea.l    $40(a4), a0
  08D88C  jsr      $4ff4.l                    ; paletas_soma_brilho
  08D892  cmpi.w   #$ffc0, $c2(a4)            ; o.acao_e
  08D898  beq.b    $8d89c
  08D89A  rts      
loc_08D89C:
  08D89C  movea.l  $84(a4), a0                ; o.pai
  08D8A0  addq.b   #$1, $d1(a0)
  08D8A4  jmp      $34a8.l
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
sobra_escurece_saida:   ; $08D8AA
  08D8AA  lea.l    $8d8e6(pc), a0
  08D8AE  nop      
  08D8B0  lea.l    $40(a4), a1
  08D8B4  move.w   #$6, d7
loc_08D8B8:
  08D8B8  move.w   (a0)+, (a1)+
  08D8BA  dbra     d7, $8d8b8
  08D8BE  bsr.w    $8d8f4                     ; sobra_paleta_do_vencedor
  08D8C2  move.w   d1, $40(a4)
  08D8C6  move.b   #$0, $c6(a4)
  08D8CC  bsr.w    $8d980                     ; sobra_paleta_do_companheiro
  08D8D0  move.w   d1, $44(a4)
  08D8D4  move.b   #$1, $c6(a4)
  08D8DA  bsr.w    $8d980                     ; sobra_paleta_do_companheiro
  08D8DE  move.w   d1, $48(a4)
  08D8E2  bra.w    $8d85e                     ; sobra_escurece_saida_2

; ----------------------------------------------------------------------
sobra_paleta_do_vencedor:   ; $08D8F4
  08D8F4  lea.l    $100(a5), a0
  08D8F8  lea.l    $284a(a5), a1
  08D8FC  btst.b   #$0, $6c35(a5)
  08D902  beq.b    $8d90c
  08D904  lea.l    $300(a5), a0
  08D908  lea.l    $285b(a5), a1
loc_08D90C:
  08D90C  lea.l    $a(a1), a2
  08D910  lea.l    $4(a1), a3
  08D914  moveq    #$0, d1
loc_08D916:
  08D916  moveq    #$0, d0
  08D918  move.b   (a2)+, d0
  08D91A  move.b   (a3, d0.w), d2
  08D91E  cmp.b    $71(a0), d2
  08D922  bne.b    $8d916
  08D924  lea.l    (a3, d0.w), a2
  08D928  lea.l    $7(a1), a3
  08D92C  lea.l    (a3, d0.w), a3
  08D930  lea.l    $2(a1), a1
  08D934  move.l   d0, d2
  08D936  moveq    #$0, d0
  08D938  move.b   (a2), d0
  08D93A  move.b   d0, d1
  08D93C  cmpi.b   #$24, d0
  08D940  beq.b    $8d94c
  08D942  subi.b   #$15, d0
  08D946  cmpi.b   #$2, d0
  08D94A  bhi.b    $8d968
loc_08D94C:
  08D94C  btst.l   d2, $e(a1)
  08D950  beq.b    $8d968
  08D952  cmpi.b   #$24, d0
  08D956  bne.b    $8d960
  08D958  lsl.w    #$3, d0
  08D95A  addi.w   #$a0, d0
  08D95E  bra.b    $8d96c
loc_08D960:
  08D960  lsl.w    #$3, d0
  08D962  addi.w   #$240, d0
  08D966  bra.b    $8d96c
loc_08D968:
  08D968  move.b   d1, d0
  08D96A  lsl.w    #$3, d0
loc_08D96C:
  08D96C  moveq    #$0, d1
  08D96E  move.b   (a3), d1
  08D970  add.w    d1, d1
  08D972  add.w    d1, d0
  08D974  lea.l    $4bb8.l, a0
  08D97A  move.w   (a0, d0.w), d1
  08D97E  rts      

; ----------------------------------------------------------------------
sobra_paleta_do_companheiro:   ; $08D980
  08D980  lea.l    $100(a5), a0
  08D984  lea.l    $284a(a5), a1
  08D988  btst.b   #$0, $6c35(a5)
  08D98E  beq.b    $8d998
  08D990  lea.l    $300(a5), a0
  08D994  lea.l    $285b(a5), a1
loc_08D998:
  08D998  lea.l    $a(a1), a2
  08D99C  lea.l    $4(a1), a3
  08D9A0  moveq    #$0, d1
loc_08D9A2:
  08D9A2  moveq    #$0, d0
  08D9A4  move.b   (a2)+, d0
  08D9A6  move.b   (a3, d0.w), d2
  08D9AA  cmp.b    $71(a0), d2
  08D9AE  beq.b    $8d9d0
  08D9B0  cmp.b    $c6(a4), d1
  08D9B4  bne.b    $8d9ce
  08D9B6  moveq    #$0, d2
  08D9B8  move.b   $c6(a4), d2
  08D9BC  add.w    d2, d2
  08D9BE  lea.l    $8e1ec(pc), a2
  08D9C2  nop      
  08D9C4  move.w   (a2, d2.w), d5
  08D9C8  move.b   d5, $3a(a4)
  08D9CC  bra.b    $8d9d2
loc_08D9CE:
  08D9CE  addq.w   #$1, d1
loc_08D9D0:
  08D9D0  bra.b    $8d9a2
loc_08D9D2:
  08D9D2  lea.l    (a3, d0.w), a2
  08D9D6  lea.l    $7(a1), a3
  08D9DA  lea.l    (a3, d0.w), a3
  08D9DE  lea.l    $2(a1), a1
  08D9E2  move.l   d0, d2
  08D9E4  moveq    #$0, d0
  08D9E6  move.b   (a2), d0
  08D9E8  move.b   d0, d1
  08D9EA  cmpi.b   #$24, d0
  08D9EE  beq.b    $8d9fa
  08D9F0  subi.b   #$15, d0
  08D9F4  cmpi.b   #$2, d0
  08D9F8  bhi.b    $8da16
loc_08D9FA:
  08D9FA  btst.l   d2, $e(a1)
  08D9FE  beq.b    $8da16
  08DA00  cmpi.b   #$24, d0
  08DA04  bne.b    $8da0e
  08DA06  lsl.w    #$3, d0
  08DA08  addi.w   #$a0, d0
  08DA0C  bra.b    $8da1a
loc_08DA0E:
  08DA0E  lsl.w    #$3, d0
  08DA10  addi.w   #$240, d0
  08DA14  bra.b    $8da1a
loc_08DA16:
  08DA16  move.b   d1, d0
  08DA18  lsl.w    #$3, d0
loc_08DA1A:
  08DA1A  moveq    #$0, d1
  08DA1C  move.b   (a3), d1
  08DA1E  add.w    d1, d1
  08DA20  add.w    d1, d0
  08DA22  lea.l    $4bb8.l, a0
  08DA28  move.w   (a0, d0.w), d1
  08DA2C  rts      

; ----------------------------------------------------------------------
ciclo_de_paletas:   ; $08DA2E
  08DA2E  move.w   $d4(a4), $d2(a4)           ; o.acao_b, o.acao_a
  08DA34  move.l   #$8da3a, (a4)              ; -> ciclo_de_paletas_2

; ----------------------------------------------------------------------
ciclo_de_paletas_2:   ; $08DA3A
  08DA3A  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DA3E  bmi.b    $8da42
  08DA40  rts      
loc_08DA42:
  08DA42  moveq    #$0, d1
  08DA44  moveq    #$0, d2
  08DA46  moveq    #$0, d3
  08DA48  move.w   $c2(a4), d1                ; o.acao_e
  08DA4C  move.w   $c4(a4), d2                ; o.timer_c4
  08DA50  move.w   $c6(a4), d3
  08DA54  jsr      $4de0.l                    ; paletas_carrega
  08DA5A  addq.w   #$1, $c2(a4)               ; o.acao_e
  08DA5E  move.w   $c8(a4), d0
  08DA62  cmp.w    $c2(a4), d0                ; o.acao_e
  08DA66  bne.b    $8da2e                     ; ciclo_de_paletas
  08DA68  movea.l  $84(a4), a0                ; o.pai
  08DA6C  addq.b   #$1, $d1(a0)
  08DA70  jmp      $34a8.l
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
sobra_texto_com_cursor:   ; $08DA76
  08DA76  move.w   #$ffff, $2e(a4)
  08DA7C  move.w   #$ffff, $2c(a4)            ; o.camada
  08DA82  move.w   #$28, $70(a4)              ; o.char_id
  08DA88  move.w   #$d5, $72(a4)              ; o.acao
  08DA8E  move.w   $d2(a4), $d4(a4)           ; o.acao_a, o.acao_b
  08DA94  move.w   $d6(a4), $d2(a4)           ; o.acao_c, o.acao_a
  08DA9A  move.w   $d8(a4), $50(a4)           ; o.acao_d, o.vel_x
  08DAA0  clr.w    $ca(a4)
  08DAA4  clr.w    $cc(a4)
  08DAA8  clr.w    $8c(a4)
  08DAAC  clr.w    $8e(a4)
  08DAB0  move.l   #$8dab6, (a4)              ; -> sobra_texto_com_cursor_2

; ----------------------------------------------------------------------
sobra_texto_com_cursor_2:   ; $08DAB6
  08DAB6  bsr.w    $8db9e                     ; sobra_cursor_posicao
  08DABA  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DABE  bpl.w    $8d330
  08DAC2  move.w   $d4(a4), $d2(a4)           ; o.acao_b, o.acao_a
  08DAC8  addi.w   #$8, $ca(a4)
  08DACE  bsr.w    $8db9e                     ; sobra_cursor_posicao
  08DAD2  move.l   #$8dad8, (a4)              ; -> sobra_texto_com_cursor_3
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_texto_com_cursor_3:   ; $08DAD8
  08DAD8  movea.l  $88(a4), a0
  08DADC  cmpi.b   #$d, (a0)
  08DAE0  beq.w    $8db34
  08DAE4  cmpi.b   #$ff, (a0)
  08DAE8  beq.w    $8db6a
  08DAEC  move.b   $ce(a4), d1
  08DAF0  bsr.w    $8dbb8                     ; sobra_texto_letra
  08DAF4  move.l   a0, $88(a4)
  08DAF8  move.l   #$8dafe, (a4)              ; -> sobra_texto_com_cursor_4
        ; ...
loc_08DB34:
  08DB34  clr.w    $ca(a4)
  08DB38  clr.w    $8c(a4)
  08DB3C  addi.w   #$10, $cc(a4)
  08DB42  addi.w   #$2, $8e(a4)
  08DB48  adda.w   #$1, a0
  08DB4C  move.l   a0, $88(a4)
  08DB50  move.w   $d6(a4), $d2(a4)           ; o.acao_c, o.acao_a
  08DB56  bsr.w    $8db9e                     ; sobra_cursor_posicao
  08DB5A  move.l   #$8dab6, (a4)              ; -> sobra_texto_com_cursor_2
  08DB60  bra.w    $8d330
        ; ...
loc_08DB6A:
  08DB6A  subi.w   #$8, $ca(a4)
  08DB70  bsr.w    $8db9e                     ; sobra_cursor_posicao
  08DB74  movea.l  $84(a4), a0                ; o.pai
  08DB78  addq.b   #$1, $d1(a0)
  08DB7C  move.b   $d1(a0), $d1(a4)           ; o.cont_flags
  08DB82  move.l   #$8db88, (a4)              ; -> sobra_texto_com_cursor_fim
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_texto_com_cursor_4:   ; $08DAFE
  08DAFE  subq.w   #$1, $d8(a4)               ; o.acao_d
  08DB02  bpl.w    $8d330
  08DB06  move.w   $50(a4), $d8(a4)           ; o.vel_x, o.acao_d
  08DB0C  movea.l  $88(a4), a0
  08DB10  move.b   $ce(a4), d1
  08DB14  addi.b   #$10, d1
  08DB18  bsr.w    $8dbb8                     ; sobra_texto_letra
  08DB1C  adda.w   #$1, a0
  08DB20  move.l   a0, $88(a4)
  08DB24  addi.w   #$20, $8c(a4)
  08DB2A  move.l   #$8dab6, (a4)              ; -> sobra_texto_com_cursor_2
  08DB30  bra.w    $8d330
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_texto_com_cursor_fim:   ; $08DB88
  08DB88  movea.l  $84(a4), a0                ; o.pai
  08DB8C  move.b   $d1(a4), d0                ; o.cont_flags
  08DB90  cmp.b    $d1(a0), d0
  08DB94  beq.w    $8d330
  08DB98  jmp      $34a8.l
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_cursor_posicao:   ; $08DB9E
  08DB9E  move.w   $c2(a4), d0                ; o.acao_e
  08DBA2  add.w    $ca(a4), d0
  08DBA6  move.w   d0, $18(a4)                ; o.x
  08DBAA  move.w   $c4(a4), d0                ; o.timer_c4
  08DBAE  add.w    $cc(a4), d0
  08DBB2  move.w   d0, $1c(a4)
  08DBB6  rts      

; ----------------------------------------------------------------------
sobra_texto_letra:   ; $08DBB8
  08DBB8  move.w   #$7002, d0
  08DBBC  add.w    $c6(a4), d0
  08DBC0  add.w    $c8(a4), d0
  08DBC4  add.w    $8c(a4), d0
  08DBC8  add.w    $8e(a4), d0
  08DBCC  swap     d0
  08DBCE  lsl.w    #$8, d1
  08DBD0  move.b   (a0), d1
  08DBD2  move.w   d1, d0
  08DBD4  move.l   d0, $3c0000.l
  08DBDA  addi.l   #$10100, d0
  08DBE0  move.l   d0, $3c0000.l
  08DBE6  movem.l  d0-d7/a0-a6, -(a7)
  08DBEA  move.w   #$20, d0
  08DBEE  jsr      $7a98.w                    ; play_sound
  08DBF2  movem.l  (a7)+, d0-d7/a0-a6
  08DBF6  rts      

; ----------------------------------------------------------------------
curta_inicio:   ; $08DBF8
  08DBF8  moveq    #$a, d0
  08DBFA  jsr      $471e.l                    ; camada_carrega_paletas
  08DC00  move.w   #$1e, d1
  08DC04  btst.b   #$0, $6c35(a5)
  08DC0A  beq.b    $8dc10
  08DC0C  move.w   #$1f, d1
loc_08DC10:
  08DC10  move.w   #$22, d2
  08DC14  move.w   #$0, d3
  08DC18  jsr      $4de0.l                    ; paletas_carrega
  08DC1E  move.l   #$8dc26, (a4)              ; -> curta_cria_tudo
  08DC24  rts      

; ----------------------------------------------------------------------
curta_cria_tudo:   ; $08DC26
  08DC26  moveq    #$0, d0
  08DC28  lea.l    $8e7ca(pc), a0
  08DC2C  jsr      $7af8.l                    ; camada_cria
  08DC32  moveq    #$1, d0
  08DC34  lea.l    $8f11c(pc), a0
  08DC38  jsr      $7af8.l                    ; camada_cria
  08DC3E  move.w   #$0, $c6(a1)
  08DC44  move.w   #$0, $c8(a1)
  08DC4A  moveq    #$4, d0
  08DC4C  lea.l    $8e86a(pc), a0
  08DC50  jsr      $7af8.l                    ; camada_cria
  08DC56  moveq    #$5, d0
  08DC58  lea.l    $8e906(pc), a0
  08DC5C  jsr      $7af8.l                    ; camada_cria
  08DC62  move.l   a4, $84(a1)
  08DC66  lea.l    $284b(a5), a0
  08DC6A  btst.b   #$0, $6c35(a5)
  08DC70  beq.b    $8dc76
  08DC72  lea.l    $285c(a5), a0
loc_08DC76:
  08DC76  cmpi.b   #$c, (a0)
  08DC7A  beq.b    $8dcc4
  08DC7C  cmpi.b   #$d, (a0)
  08DC80  beq.b    $8dcc4
  08DC82  btst.b   #$0, $2849(a5)
  08DC88  beq.b    $8dcc4
  08DC8A  lea.l    $8e20c(pc), a0
  08DC8E  move.w   #$3500, d0
  08DC92  jsr      $3434.l                    ; spawn_object
  08DC98  move.l   a4, $84(a1)
  08DC9C  move.b   #$80, $3b(a1)
  08DCA2  clr.b    $c6(a1)
  08DCA6  lea.l    $8e20c(pc), a0
  08DCAA  move.w   #$3500, d0
  08DCAE  jsr      $3434.l                    ; spawn_object
  08DCB4  move.l   a4, $84(a1)
  08DCB8  move.b   #$80, $3b(a1)
  08DCBE  move.b   #$1, $c6(a1)
loc_08DCC4:
  08DCC4  move.b   #$ff, $6d2c(a5)
  08DCCA  move.l   #$8dcd2, (a4)              ; -> curta_abre_cortina
  08DCD0  rts      

; ----------------------------------------------------------------------
curta_abre_cortina:   ; $08DCD2
  08DCD2  jsr      $2d84.l                    ; cortina_abre
  08DCD8  bne.b    $8dcdc
  08DCDA  rts      
loc_08DCDC:
  08DCDC  cmpi.w   #$24, $593a(a5)
  08DCE2  beq.b    $8dcfc
  08DCE4  move.w   #$10, d0
  08DCE8  jsr      $7a98.w                    ; play_sound
  08DCEC  movem.l  d0-d1/a0, -(a7)
  08DCF0  move.w   #$49, d0
  08DCF4  jsr      $7a6e.w                    ; play_music
  08DCF8  movem.l  (a7)+, d0-d1/a0
loc_08DCFC:
  08DCFC  tst.b    $6d43(a5)
  08DD00  bmi.b    $8dd0a
  08DD02  move.w   #$4ac, d0
  08DD06  jsr      $7a98.w                    ; play_sound
loc_08DD0A:
  08DD0A  move.b   #$ff, $3504(a5)
  08DD10  andi.b   #$f7, $2788(a5)
  08DD16  move.l   #$8dd1c, (a4)              ; -> curta_espera_frase

; ----------------------------------------------------------------------
curta_espera_frase:   ; $08DD1C
  08DD1C  tst.b    $d1(a4)                    ; o.cont_flags
  08DD20  bne.b    $8dd24
  08DD22  rts      
loc_08DD24:
  08DD24  move.l   #$8dd2c, (a4)              ; -> bonus_escolhe
  08DD2A  rts      

; ----------------------------------------------------------------------
bonus_escolhe:   ; $08DD2C
  08DD2C  lea.l    $300(a5), a0
  08DD30  lea.l    $100(a5), a1
  08DD34  lea.l    $5af8(a5), a2
  08DD38  btst.b   #$0, $6c35(a5)
  08DD3E  beq.b    $8dd46
  08DD40  exg.l    a0, a1
  08DD42  lea.l    $5afa(a5), a2
loc_08DD46:
  08DD46  tst.b    $170(a0)
  08DD4A  bmi.b    $8dd8e
  08DD4C  tst.b    $170(a1)
  08DD50  bmi.w    $8de58
  08DD54  moveq    #$0, d0
  08DD56  move.b   $1(a2), d0
  08DD5A  cmpi.b   #$99, d0
  08DD5E  beq.w    $8dd72
  08DD62  moveq    #$1, d1
  08DD64  andi.b   #$e0, ccr
  08DD68  abcd.b   d1, d0
  08DD6A  move.b   d0, $1(a2)
  08DD6E  bra.w    $8de3a
loc_08DD72:
  08DD72  move.b   (a2), d0
  08DD74  cmpi.b   #$9, d0
  08DD78  beq.w    $8de3a
  08DD7C  moveq    #$1, d1
  08DD7E  andi.b   #$e0, ccr
  08DD82  abcd.b   d1, d0
  08DD84  move.b   d0, (a2)
  08DD86  clr.b    $1(a2)
  08DD8A  bra.w    $8de3a
loc_08DD8E:
  08DD8E  cmpi.b   #$7, $2849(a5)
  08DD94  beq.b    $8dd9c
  08DD96  bsr.w    $8dea8                     ; bonus_de_time_sem_perder
  08DD9A  bra.b    $8dda0
loc_08DD9C:
  08DD9C  bsr.w    $8faa2                     ; desafio_bonus
loc_08DDA0:
  08DDA0  bsr.w    $8ded8                     ; bonus_enderecos
  08DDA4  lea.l    $baf98.l, a0
  08DDAA  btst.b   #$0, $6c35(a5)
  08DDB0  beq.w    $8ddba
  08DDB4  lea.l    $bafc8.l, a0
loc_08DDBA:
  08DDBA  jsr      $7438.l                    ; texto_grande
  08DDC0  bsr.w    $8df32                     ; bonus_desenha
  08DDC4  move.w   #$1e, $d2(a4)              ; o.acao_a
  08DDCA  move.l   #$8ddd0, (a4)              ; -> bonus_espera_30
        ; ...
loc_08DE3A:
  08DE3A  jsr      $1caa.l                    ; hud_001caa
  08DE40  jsr      $1c00.l                    ; hud_001c00
  08DE46  lea.l    $5afa(a5), a0
  08DE4A  btst.b   #$0, $6c35(a5)
  08DE50  beq.b    $8de56
  08DE52  lea.l    $5af8(a5), a0
loc_08DE56:
  08DE56  clr.w    (a0)
loc_08DE58:
  08DE58  move.w   #$78, $d2(a4)              ; o.acao_a
  08DE5E  move.l   #$8de64, (a4)              ; -> winner_espera_120

; ----------------------------------------------------------------------
bonus_espera_30:   ; $08DDD0
  08DDD0  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DDD4  bmi.b    $8ddd8
  08DDD6  rts      
loc_08DDD8:
  08DDD8  lea.l    $8f786(pc), a0
  08DDDC  nop      
  08DDDE  move.w   #$3500, d0
  08DDE2  jsr      $3434.l                    ; spawn_object
  08DDE8  move.l   a4, $84(a1)
  08DDEC  move.l   #$100, $6c2c(a5)
  08DDF4  move.l   #$8ddfa, (a4)              ; -> bonus_conta

; ----------------------------------------------------------------------
bonus_conta:   ; $08DDFA
  08DDFA  tst.b    $6d42(a5)
  08DDFE  bmi.b    $8de14
  08DE00  bsr.w    $8e048                     ; bonus_passa_para_o_total
  08DE04  btst.b   #$1, $6d2d(a5)
  08DE0A  beq.w    $8de14
  08DE0E  bsr.w    $8df32                     ; bonus_desenha
  08DE12  rts      
loc_08DE14:
  08DE14  move.w   #$3c, $d2(a4)              ; o.acao_a
  08DE1A  clr.b    $6d42(a5)
  08DE1E  move.l   #$8de24, (a4)              ; -> bonus_espera_60

; ----------------------------------------------------------------------
bonus_espera_60:   ; $08DE24
  08DE24  bsr.w    $8df32                     ; bonus_desenha
  08DE28  tst.b    $6d42(a5)
  08DE2C  bmi.b    $8de58
  08DE2E  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DE32  bmi.b    $8de36
  08DE34  rts      
loc_08DE36:
  08DE36  bra.w    $8de58
        ; ...
loc_08DE58:
  08DE58  move.w   #$78, $d2(a4)              ; o.acao_a
  08DE5E  move.l   #$8de64, (a4)              ; -> winner_espera_120

; ----------------------------------------------------------------------
winner_espera_120:   ; $08DE64
  08DE64  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DE68  bmi.b    $8de6c
  08DE6A  rts      
loc_08DE6C:
  08DE6C  jsr      $7026.l                    ; limpa_fix
  08DE72  move.l   #$8de78, (a4)              ; -> winner_pausa

; ----------------------------------------------------------------------
winner_pausa:   ; $08DE78
  08DE78  move.w   #$3c, $d2(a4)              ; o.acao_a
  08DE7E  move.l   #$8de84, (a4)              ; -> winner_espera_60

; ----------------------------------------------------------------------
winner_espera_60:   ; $08DE84
  08DE84  subq.w   #$1, $d2(a4)               ; o.acao_a
  08DE88  bmi.b    $8de8c
  08DE8A  rts      
loc_08DE8C:
  08DE8C  addq.b   #$1, $d1(a4)               ; o.cont_flags
  08DE90  move.l   #$8de98, (a4)              ; -> winner_avisa_o_controle
  08DE96  rts      

; ----------------------------------------------------------------------
winner_avisa_o_controle:   ; $08DE98
  08DE98  movea.l  $84(a4), a0                ; o.pai
  08DE9C  move.b   #$ff, $d1(a0)
  08DEA2  jmp      $34a8.l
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
bonus_de_time_sem_perder:   ; $08DEA8
  08DEA8  lea.l    $284a(a5), a0
  08DEAC  lea.l    $6d24(a5), a1
  08DEB0  btst.b   #$0, $6c35(a5)
  08DEB6  beq.w    $8dec2
  08DEBA  lea.l    $285b(a5), a0
  08DEBE  lea.l    $6d28(a5), a1
loc_08DEC2:
  08DEC2  tst.b    $3(a0)
  08DEC6  beq.b    $8deca
  08DEC8  rts      
loc_08DECA:
  08DECA  move.l   #$20000, (a1)
  08DED0  bset.b   #$1, $6d43(a5)
  08DED6  rts      

; ----------------------------------------------------------------------
bonus_enderecos:   ; $08DED8
  08DED8  move.l   #$10ec18, $6d2e(a5)
  08DEE0  move.l   #$10ec14, $6d32(a5)
  08DEE8  move.l   #$10ec1c, $6d36(a5)
  08DEF0  move.l   #$10ed24, $6d3a(a5)
  08DEF8  move.l   #$10daec, $6d3e(a5)
  08DF00  btst.b   #$0, $6c35(a5)
  08DF06  beq.b    $8df30
  08DF08  move.l   #$10ec24, $6d2e(a5)
  08DF10  move.l   #$10ec20, $6d32(a5)
  08DF18  move.l   #$10ec28, $6d36(a5)
  08DF20  move.l   #$10ed28, $6d3a(a5)
  08DF28  move.l   #$10daf0, $6d3e(a5)
loc_08DF30:
  08DF30  rts      

; ----------------------------------------------------------------------
bonus_desenha:   ; $08DF32
  08DF32  movea.l  $6d2e(a5), a0
  08DF36  moveq    #$0, d6
  08DF38  move.w   #$15, d2
  08DF3C  move.w   #$5, d3
  08DF40  bsr.w    $8df8e                     ; bonus_desenha_numero
  08DF44  movea.l  $6d32(a5), a0
  08DF48  moveq    #$0, d6
  08DF4A  move.w   #$15, d2
  08DF4E  move.w   #$8, d3
  08DF52  bsr.w    $8df8e                     ; bonus_desenha_numero
  08DF56  movea.l  $6d36(a5), a0
  08DF5A  moveq    #$0, d6
  08DF5C  move.w   #$15, d2
  08DF60  move.w   #$b, d3
  08DF64  bsr.w    $8df8e                     ; bonus_desenha_numero
  08DF68  movea.l  $6d3a(a5), a0
  08DF6C  moveq    #$0, d6
  08DF6E  move.w   #$15, d2
  08DF72  move.w   #$e, d3
  08DF76  bsr.w    $8df8e                     ; bonus_desenha_numero
  08DF7A  movea.l  $6d3e(a5), a0
  08DF7E  moveq    #$1, d6
  08DF80  move.w   #$15, d2
  08DF84  move.w   #$12, d3
  08DF88  bsr.w    $8df8e                     ; bonus_desenha_numero
  08DF8C  rts      

; ----------------------------------------------------------------------
bonus_desenha_numero:   ; $08DF8E
  08DF8E  moveq    #$3, d7
  08DF90  andi.b   #$fe, $6d2d(a5)
loc_08DF96:
  08DF96  move.w   d2, d0
  08DF98  lsl.w    #$5, d0
  08DF9A  add.w    d3, d0
  08DF9C  addi.w   #$7002, d0
  08DFA0  swap     d0
  08DFA2  move.w   #$a430, d0
  08DFA6  tst.w    d6
  08DFA8  beq.b    $8dfbc
  08DFAA  move.w   #$2430, d0
  08DFAE  btst.b   #$0, $6c35(a5)
  08DFB4  beq.w    $8dfbc
  08DFB8  move.w   #$3430, d0
loc_08DFBC:
  08DFBC  move.b   (a0), d1
  08DFBE  lsr.b    #$4, d1
  08DFC0  btst.b   #$0, $6d2d(a5)
  08DFC6  bne.w    $8dfde
  08DFCA  tst.b    d1
  08DFCC  bne.w    $8dfd8
  08DFD0  move.b   #$40, d0
  08DFD4  bra.w    $8dfe0
loc_08DFD8:
  08DFD8  ori.b    #$1, $6d2d(a5)
loc_08DFDE:
  08DFDE  add.b    d1, d0
loc_08DFE0:
  08DFE0  jsr      $74e8.l                    ; texto_grande_letra
  08DFE6  addq.w   #$2, d2
  08DFE8  move.w   d2, d0
  08DFEA  lsl.w    #$5, d0
  08DFEC  add.w    d3, d0
  08DFEE  addi.w   #$7002, d0
  08DFF2  swap     d0
  08DFF4  move.w   #$a430, d0
  08DFF8  tst.w    d6
  08DFFA  beq.b    $8e00e
  08DFFC  move.w   #$2430, d0
  08E000  btst.b   #$0, $6c35(a5)
  08E006  beq.w    $8e00e
  08E00A  move.w   #$3430, d0
loc_08E00E:
  08E00E  move.b   (a0)+, d1
  08E010  andi.b   #$f, d1
  08E014  btst.b   #$0, $6d2d(a5)
  08E01A  bne.w    $8e038
  08E01E  tst.w    d7
  08E020  beq.w    $8e038
  08E024  tst.b    d1
  08E026  bne.w    $8e032
  08E02A  move.b   #$40, d0
  08E02E  bra.w    $8e03a
loc_08E032:
  08E032  ori.b    #$1, $6d2d(a5)
loc_08E038:
  08E038  add.b    d1, d0
loc_08E03A:
  08E03A  jsr      $74e8.l                    ; texto_grande_letra
  08E040  addq.w   #$2, d2
  08E042  dbra     d7, $8df96
  08E046  rts      

; ----------------------------------------------------------------------
bonus_passa_para_o_total:   ; $08E048
  08E048  btst.b   #$0, -$7f71(a5)
  08E04E  beq.b    $8e058
  08E050  move.w   #$20, d0
  08E054  jsr      $7a98.w                    ; play_sound
loc_08E058:
  08E058  andi.b   #$fd, $6d2d(a5)
  08E05E  lea.l    $6c30(a5), a0
  08E062  movea.l  $6d2e(a5), a1
  08E066  tst.l    (a1)
  08E068  beq.b    $8e092
  08E06A  bmi.b    $8e092
  08E06C  addq.l   #$4, a1
  08E06E  moveq    #$3, d0
  08E070  jsr      $3924.l                    ; hud_003924
  08E076  tst.l    (a1)
  08E078  bpl.w    $8e086
  08E07C  jsr      $8e15c(pc)                 ; bonus_soma_o_resto
  08E080  nop      
  08E082  bra.w    $8e092
loc_08E086:
  08E086  jsr      $8e130(pc)                 ; bonus_soma_100
  08E08A  nop      
  08E08C  ori.b    #$2, $6d2d(a5)
loc_08E092:
  08E092  lea.l    $6c30(a5), a0
  08E096  movea.l  $6d32(a5), a1
  08E09A  tst.l    (a1)
  08E09C  beq.b    $8e0c6
  08E09E  bmi.b    $8e0c6
  08E0A0  addq.l   #$4, a1
  08E0A2  moveq    #$3, d0
  08E0A4  jsr      $3924.l                    ; hud_003924
  08E0AA  tst.l    (a1)
  08E0AC  bpl.w    $8e0ba
  08E0B0  jsr      $8e15c(pc)                 ; bonus_soma_o_resto
  08E0B4  nop      
  08E0B6  bra.w    $8e0c6
loc_08E0BA:
  08E0BA  jsr      $8e130(pc)                 ; bonus_soma_100
  08E0BE  nop      
  08E0C0  ori.b    #$2, $6d2d(a5)
loc_08E0C6:
  08E0C6  lea.l    $6c30(a5), a0
  08E0CA  movea.l  $6d36(a5), a1
  08E0CE  tst.l    (a1)
  08E0D0  beq.b    $8e0fa
  08E0D2  bmi.b    $8e0fa
  08E0D4  addq.l   #$4, a1
  08E0D6  moveq    #$3, d0
  08E0D8  jsr      $3924.l                    ; hud_003924
  08E0DE  tst.l    (a1)
  08E0E0  bpl.w    $8e0ee
  08E0E4  jsr      $8e15c(pc)                 ; bonus_soma_o_resto
  08E0E8  nop      
  08E0EA  bra.w    $8e0fa
loc_08E0EE:
  08E0EE  jsr      $8e130(pc)                 ; bonus_soma_100
  08E0F2  nop      
  08E0F4  ori.b    #$2, $6d2d(a5)
loc_08E0FA:
  08E0FA  lea.l    $6c30(a5), a0
  08E0FE  movea.l  $6d3a(a5), a1
  08E102  tst.l    (a1)
  08E104  beq.b    $8e12e
  08E106  bmi.b    $8e12e
  08E108  addq.l   #$4, a1
  08E10A  moveq    #$3, d0
  08E10C  jsr      $3924.l                    ; hud_003924
  08E112  tst.l    (a1)
  08E114  bpl.w    $8e122
  08E118  jsr      $8e15c(pc)                 ; bonus_soma_o_resto
  08E11C  nop      
  08E11E  bra.w    $8e12e
loc_08E122:
  08E122  jsr      $8e130(pc)                 ; bonus_soma_100
  08E126  nop      
  08E128  ori.b    #$2, $6d2d(a5)
loc_08E12E:
  08E12E  rts      

; ----------------------------------------------------------------------
bonus_soma_100:   ; $08E130
  08E130  lea.l    $6c30(a5), a0
  08E134  movea.l  $6d3e(a5), a1
  08E138  addq.l   #$4, a1
  08E13A  move.w   #$4, ccr
  08E13E  abcd.b   -(a0), -(a1)
  08E140  abcd.b   -(a0), -(a1)
  08E142  abcd.b   -(a0), -(a1)
  08E144  abcd.b   -(a0), -(a1)
  08E146  movea.l  $6d3e(a5), a1
  08E14A  cmpi.l   #$9999990, (a1)
  08E150  bcs.w    $8e15a
  08E154  move.l   #$9999990, (a1)
loc_08E15A:
  08E15A  rts      

; ----------------------------------------------------------------------
bonus_soma_o_resto:   ; $08E15C
  08E15C  addq.l   #$4, a0
  08E15E  addq.l   #$4, a1
  08E160  moveq    #$3, d0
  08E162  jsr      $3918.l                    ; hud_003918
  08E168  lea.l    $4(a1), a0
  08E16C  movea.l  $6d3e(a5), a1
  08E170  cmpi.l   #$9999990, (a1)
  08E176  bcc.w    $8e188
  08E17A  addq.l   #$4, a1
  08E17C  moveq    #$3, d0
  08E17E  jsr      $3918.l                    ; hud_003918
  08E184  clr.l    (a0)
  08E186  rts      
loc_08E188:
  08E188  move.l   #$9999990, (a1)
  08E18E  clr.l    -$4(a0)
  08E192  rts      

; ----------------------------------------------------------------------
bonus_sem_tela:   ; $08E194
  08E194  clr.l    $3084(a5)
  08E198  clr.l    $3094(a5)
  08E19C  andi.b   #$fd, $278a(a5)
  08E1A2  move.w   #$0, $5936(a5)
  08E1A8  move.l   #$8e1ca, $36(a4)
  08E1B0  move.w   #$1e, $d2(a4)              ; o.acao_a
  08E1B6  move.l   #$8e1bc, (a4)              ; -> bonus_sem_tela_espera_30

; ----------------------------------------------------------------------
bonus_sem_tela_espera_30:   ; $08E1BC
  08E1BC  subq.w   #$1, $d2(a4)               ; o.acao_a
  08E1C0  bmi.b    $8e1c4
  08E1C2  rts      
loc_08E1C4:
  08E1C4  move.l   #$8e1ca, (a4)              ; -> bonus_sem_tela_soma

; ----------------------------------------------------------------------
bonus_sem_tela_soma:   ; $08E1CA
  08E1CA  bsr.w    $8dea8                     ; bonus_de_time_sem_perder
  08E1CE  bsr.w    $8ded8                     ; bonus_enderecos
  08E1D2  bsr.w    $8f7c0                     ; bonus_soma_tudo
  08E1D6  movea.l  $84(a4), a0                ; o.pai
  08E1DA  move.b   #$ff, $d1(a0)
  08E1E0  tst.b    $5b98(a5)
  08E1E4  bne.b    $8e1ec
  08E1E6  jmp      $34a8.l
loc_08E1EC:
  08E1EC  ori.b    #$46, $21(a6, d0.w)
  08E1F2  ori.b    #$e0, -(a1)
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
companheiro_pronto_inicio:   ; $08E20C
  08E20C  move.w   #$ffff, $2e(a4)
  08E212  move.w   #$28, $70(a4)              ; o.char_id
  08E218  lea.l    $100(a5), a0
  08E21C  lea.l    $284a(a5), a1
  08E220  btst.b   #$0, $6c35(a5)
  08E226  beq.b    $8e230
  08E228  lea.l    $300(a5), a0
  08E22C  lea.l    $285b(a5), a1
loc_08E230:
  08E230  lea.l    $a(a1), a2
  08E234  lea.l    $4(a1), a3
  08E238  moveq    #$0, d1
loc_08E23A:
  08E23A  moveq    #$0, d0
  08E23C  move.b   (a2)+, d0
  08E23E  moveq    #$0, d2
  08E240  move.b   (a3, d0.w), d2
  08E244  cmp.b    $71(a0), d2
  08E248  beq.b    $8e2a2
  08E24A  cmp.b    $c6(a4), d1
  08E24E  bne.b    $8e2a0
  08E250  move.w   d2, $72(a4)                ; o.acao
  08E254  move.w   d2, $ca(a4)
  08E258  tst.w    $72(a4)                    ; o.acao
  08E25C  beq.b    $8e298
  08E25E  btst.l   d0, $10(a1)
  08E262  beq.b    $8e298
  08E264  move.b   #$1, $1d6(a4)              ; o.ex
  08E26A  cmpi.w   #$24, $72(a4)              ; o.acao
  08E270  beq.b    $8e292
  08E272  cmpi.w   #$15, $72(a4)              ; o.acao
  08E278  beq.b    $8e28a
  08E27A  cmpi.w   #$16, $72(a4)              ; o.acao
  08E280  beq.b    $8e28a
  08E282  cmpi.w   #$17, $72(a4)              ; o.acao
  08E288  bne.b    $8e298
loc_08E28A:
  08E28A  addi.w   #$11, $72(a4)              ; o.acao
  08E290  bra.b    $8e298
loc_08E292:
  08E292  addi.w   #$5, $72(a4)               ; o.acao
loc_08E298:
  08E298  addi.w   #$f8, $72(a4)              ; o.acao
  08E29E  bra.b    $8e2a4
loc_08E2A0:
  08E2A0  addq.w   #$1, d1
loc_08E2A2:
  08E2A2  bra.b    $8e23a
loc_08E2A4:
  08E2A4  moveq    #$0, d2
  08E2A6  move.b   $c6(a4), d2
  08E2AA  add.w    d2, d2
  08E2AC  lea.l    $8e1f4(pc), a2
  08E2B0  move.w   (a2, d2.w), d5
  08E2B4  move.b   d5, $30(a4)
  08E2B8  lea.l    $7(a1), a3
  08E2BC  move.b   (a3, d0.w), $da(a4)
  08E2C2  move.w   #$6, $5930(a5)
  08E2C8  move.w   #$6, $5932(a5)
  08E2CE  move.w   #$6, $5934(a5)
  08E2D4  moveq    #$1, d3
  08E2D6  moveq    #$0, d0
  08E2D8  move.w   $ca(a4), d0
  08E2DC  jsr      $4932.l                    ; paleta_do_lutador
  08E2E2  clr.w    $5930(a5)
  08E2E6  clr.w    $5932(a5)
  08E2EA  clr.w    $5934(a5)
  08E2EE  moveq    #$0, d2
  08E2F0  move.b   $c6(a4), d2
  08E2F4  add.w    d2, d2
  08E2F6  lea.l    $8e208(pc), a2
  08E2FA  move.w   (a2, d2.w), d5
  08E2FE  move.b   d5, $30(a4)
  08E302  move.w   #$cf, $1c(a4)
  08E308  move.w   #$37, $18(a4)              ; o.x
  08E30E  tst.b    $c6(a4)
  08E312  beq.b    $8e31a
  08E314  move.w   #$107, $18(a4)             ; o.x
loc_08E31A:
  08E31A  move.l   #$8e320, (a4)              ; -> companheiro_pronto_parado

; ----------------------------------------------------------------------
companheiro_pronto_parado:   ; $08E320
  08E320  tst.b    $5d8(a5)
  08E324  beq.w    $8d330
  08E328  jmp      $34a8.l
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
companheiro_inicio:   ; $08E32E
  08E32E  move.w   #$ffff, $2e(a4)
  08E334  move.w   #$28, $70(a4)              ; o.char_id
  08E33A  lea.l    $100(a5), a0
  08E33E  lea.l    $284a(a5), a1
  08E342  btst.b   #$0, $6c35(a5)
  08E348  beq.b    $8e352
  08E34A  lea.l    $300(a5), a0
  08E34E  lea.l    $285b(a5), a1
loc_08E352:
  08E352  lea.l    $a(a1), a2
  08E356  lea.l    $4(a1), a3
  08E35A  moveq    #$0, d1
loc_08E35C:
  08E35C  moveq    #$0, d0
  08E35E  move.b   (a2)+, d0
  08E360  moveq    #$0, d2
  08E362  move.b   (a3, d0.w), d2
  08E366  cmp.b    $71(a0), d2
  08E36A  beq.b    $8e3c4
  08E36C  cmp.b    $c6(a4), d1
  08E370  bne.b    $8e3c2
  08E372  move.w   d2, $72(a4)                ; o.acao
  08E376  move.w   d2, $ca(a4)
  08E37A  tst.w    $72(a4)                    ; o.acao
  08E37E  beq.b    $8e3ba
  08E380  btst.l   d0, $10(a1)
  08E384  beq.b    $8e3ba
  08E386  move.b   #$1, $1d6(a4)              ; o.ex
  08E38C  cmpi.w   #$24, $72(a4)              ; o.acao
  08E392  beq.b    $8e3b4
  08E394  cmpi.w   #$15, $72(a4)              ; o.acao
  08E39A  beq.b    $8e3ac
  08E39C  cmpi.w   #$16, $72(a4)              ; o.acao
  08E3A2  beq.b    $8e3ac
  08E3A4  cmpi.w   #$17, $72(a4)              ; o.acao
  08E3AA  bne.b    $8e3ba
loc_08E3AC:
  08E3AC  addi.w   #$11, $72(a4)              ; o.acao
  08E3B2  bra.b    $8e3ba
loc_08E3B4:
  08E3B4  addi.w   #$5, $72(a4)               ; o.acao
loc_08E3BA:
  08E3BA  addi.w   #$f8, $72(a4)              ; o.acao
  08E3C0  bra.b    $8e3c6
loc_08E3C2:
  08E3C2  addq.w   #$1, d1
loc_08E3C4:
  08E3C4  bra.b    $8e35c
loc_08E3C6:
  08E3C6  moveq    #$0, d2
  08E3C8  move.b   $c6(a4), d2
  08E3CC  add.w    d2, d2
  08E3CE  lea.l    $8e1f4(pc), a2
  08E3D2  move.w   (a2, d2.w), d5
  08E3D6  move.b   d5, $30(a4)
  08E3DA  lea.l    $7(a1), a3
  08E3DE  move.b   (a3, d0.w), $da(a4)
  08E3E4  move.w   #$6, $5930(a5)
  08E3EA  move.w   #$6, $5932(a5)
  08E3F0  move.w   #$6, $5934(a5)
  08E3F6  moveq    #$1, d3
  08E3F8  moveq    #$0, d0
  08E3FA  move.w   $ca(a4), d0
  08E3FE  jsr      $4932.l                    ; paleta_do_lutador
  08E404  clr.w    $5930(a5)
  08E408  clr.w    $5932(a5)
  08E40C  clr.w    $5934(a5)
  08E410  moveq    #$0, d2
  08E412  move.b   $c6(a4), d2
  08E416  add.w    d2, d2
  08E418  lea.l    $8e208(pc), a2
  08E41C  move.w   (a2, d2.w), d5
  08E420  move.b   d5, $30(a4)
  08E424  lea.l    $8e45c(pc), a2
  08E428  nop      
  08E42A  moveq    #$0, d2
  08E42C  move.b   $c6(a4), d2
  08E430  add.w    d2, d2
  08E432  move.w   (a2, d2.w), $18(a4)        ; o.x
  08E438  move.w   (a2, d2.w), $ca(a4)
  08E43E  subi.w   #$120, $18(a4)             ; o.x
  08E444  move.w   #$a, $50(a4)               ; o.vel_x
  08E44A  move.w   #$cf, $1c(a4)
  08E450  move.l   #$8e460, (a4)              ; -> companheiro_entra
  08E456  bra.b    $8e460                     ; companheiro_entra

; ----------------------------------------------------------------------
companheiro_entra:   ; $08E460
  08E460  move.w   $50(a4), d0                ; o.vel_x
  08E464  add.w    d0, $18(a4)                ; o.x
  08E468  move.w   $ca(a4), d0
  08E46C  cmp.w    $18(a4), d0                ; o.x
  08E470  bgt.w    $8d330
  08E474  move.w   d0, $18(a4)                ; o.x
  08E478  movea.l  $84(a4), a0                ; o.pai
  08E47C  addq.b   #$1, $d1(a0)
  08E480  move.l   #$8e486, (a4)              ; -> companheiro_parado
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
companheiro_parado:   ; $08E486
  08E486  tst.b    $5d8(a5)
  08E48A  beq.w    $8d330
  08E48E  jmp      $34a8.l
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
loc_08D330:
  08D330  jsr      $5ba6.l                    ; anim_step
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
winner_zera_variaveis:   ; $08E494
  08E494  move.w   #$4d80, $3070(a5)
  08E49A  move.w   #$5080, $3072(a5)
  08E4A0  move.w   #$c, $3074(a5)
  08E4A6  move.w   #$1d80, $307a(a5)
  08E4AC  move.w   #$2d80, $307c(a5)
  08E4B2  move.w   #$40, $307e(a5)
  08E4B8  move.b   #$3, $2789(a5)
  08E4BE  moveq    #$2, d0
  08E4C0  jsr      $471e.l                    ; camada_carrega_paletas
  08E4C6  moveq    #$a, d0
  08E4C8  jsr      $471e.l                    ; camada_carrega_paletas
  08E4CE  clr.l    $3084(a5)
  08E4D2  clr.l    $3094(a5)
  08E4D6  move.w   #$ff00, $30a4(a5)
  08E4DC  move.w   #$ff00, $30ac(a5)
  08E4E2  clr.b    $5d1(a5)
  08E4E6  clr.b    $6d2c(a5)
  08E4EA  clr.b    $6d42(a5)
  08E4EE  clr.l    $6c2c(a5)
  08E4F2  clr.b    $6d2d(a5)
  08E4F6  clr.b    $6d43(a5)
  08E4FA  clr.w    $5d8(a5)
  08E4FE  move.w   #$8, d0
  08E502  jsr      $7a98.w                    ; play_sound
  08E506  move.w   #$8, d0
  08E50A  jsr      $7a98.w                    ; play_sound
  08E50E  rts      

; ----------------------------------------------------------------------
clarao_inicio:   ; $08E510
  08E510  move.w   #$3dc0, d0
  08E514  moveq    #$14, d1
  08E516  lea.l    $b3cde.l, a0
  08E51C  jsr      $7b20.l                    ; camada_reserva_sprites
  08E522  move.w   #$e, $60(a4)
  08E528  ori.b    #$21, $90(a4)              ; o.caixa0
  08E52E  move.w   $70(a4), d0                ; o.char_id
  08E532  moveq    #$13, d1
  08E534  moveq    #$1f, d2
  08E536  jsr      $296d6.l                   ; camada_apaga_tiles
  08E53C  move.w   $70(a4), d0                ; o.char_id
  08E540  move.l   #$e7792, $84(a4)           ; o.pai
  08E548  move.w   #$13, d4
  08E54C  move.w   #$d, d2
  08E550  jsr      $2d914.l                   ; camada_envia_tiles
  08E556  clr.w    $5936(a5)
  08E55A  move.w   #$fe, d1
  08E55E  move.w   #$20, d2
  08E562  move.w   #$0, d3
  08E566  jsr      $4de0.l                    ; paletas_carrega
  08E56C  move.w   #$fe, d1
  08E570  move.w   #$21, d2
  08E574  move.w   #$0, d3
  08E578  jsr      $4de0.l                    ; paletas_carrega
  08E57E  move.w   #$c, $d2(a4)               ; o.acao_a
  08E584  clr.b    $d1(a4)                    ; o.cont_flags
  08E588  move.l   #$8e58e, (a4)              ; -> clarao_espera_12

; ----------------------------------------------------------------------
clarao_espera_12:   ; $08E58E
  08E58E  subq.w   #$1, $d2(a4)               ; o.acao_a
  08E592  bpl.w    $8d354                     ; camada_desenha
  08E596  andi.b   #$fe, $90(a4)              ; o.caixa0
  08E59C  lea.l    $8da2e(pc), a0
  08E5A0  move.w   #$3500, d0
  08E5A4  jsr      $3434.l                    ; spawn_object
  08E5AA  move.l   a4, $84(a1)
  08E5AE  move.w   #$1, $d4(a1)
  08E5B4  move.w   #$ed0, $c2(a1)
  08E5BA  move.w   #$20, $c4(a1)
  08E5C0  move.w   #$0, $c6(a1)
  08E5C6  move.w   #$ee0, $c8(a1)
  08E5CC  move.l   #$8e5d2, (a4)              ; -> clarao_risco

; ----------------------------------------------------------------------
clarao_risco:   ; $08E5D2
  08E5D2  tst.b    $d1(a4)                    ; o.cont_flags
  08E5D6  beq.w    $8d354                     ; camada_desenha
  08E5DA  ori.b    #$1, $90(a4)               ; o.caixa0
  08E5E0  move.w   #$6, $d2(a4)               ; o.acao_a
  08E5E6  move.l   #$8e5ec, (a4)              ; -> clarao_espera_6

; ----------------------------------------------------------------------
clarao_espera_6:   ; $08E5EC
  08E5EC  subq.w   #$1, $d2(a4)               ; o.acao_a
  08E5F0  bpl.w    $8d354                     ; camada_desenha
  08E5F4  move.w   $70(a4), d0                ; o.char_id
  08E5F8  moveq    #$13, d1
  08E5FA  moveq    #$1f, d2
  08E5FC  jsr      $296d6.l                   ; camada_apaga_tiles
  08E602  move.w   $70(a4), d0                ; o.char_id
  08E606  move.l   #$e7bf2, $84(a4)           ; o.pai
  08E60E  move.w   #$13, d4
  08E612  move.w   #$d, d2
  08E616  jsr      $2d914.l                   ; camada_envia_tiles
  08E61C  move.w   #$3, $d2(a4)               ; o.acao_a
  08E622  move.l   #$8e628, (a4)              ; -> clarao_espera_3

; ----------------------------------------------------------------------
clarao_espera_3:   ; $08E628
  08E628  subq.w   #$1, $d2(a4)               ; o.acao_a
  08E62C  bpl.w    $8d354                     ; camada_desenha
  08E630  andi.b   #$fe, $90(a4)              ; o.caixa0
  08E636  lea.l    $8da2e(pc), a0
  08E63A  move.w   #$3500, d0
  08E63E  jsr      $3434.l                    ; spawn_object
  08E644  move.l   a4, $84(a1)
  08E648  move.w   #$3, $d4(a1)
  08E64E  move.w   #$ee0, $c2(a1)
  08E654  move.w   #$21, $c4(a1)
  08E65A  move.w   #$0, $c6(a1)
  08E660  move.w   #$ef0, $c8(a1)
  08E666  move.l   #$8e66c, (a4)              ; -> clarao_abre

; ----------------------------------------------------------------------
clarao_abre:   ; $08E66C
  08E66C  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  08E672  bcs.w    $8d354                     ; camada_desenha
  08E676  move.w   #$7fff, $5936(a5)
  08E67C  movea.l  $36(a4), a0
  08E680  addq.b   #$1, $d1(a0)
  08E684  ori.b    #$1, $90(a4)               ; o.caixa0
  08E68A  move.l   #$8e694, (a4)              ; -> clarao_fim
  08E690  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
clarao_fim:   ; $08E694
  08E694  andi.b   #$7f, $90(a4)              ; o.caixa0
  08E69A  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
fundo_inicio:   ; $08E69E
  08E69E  move.w   #$40, d0
  08E6A2  moveq    #$14, d1
  08E6A4  lea.l    $b3cde.l, a0
  08E6AA  jsr      $7b20.l                    ; camada_reserva_sprites
  08E6B0  move.w   #$e, $60(a4)
  08E6B6  move.w   $70(a4), d0                ; o.char_id
  08E6BA  moveq    #$13, d1
  08E6BC  moveq    #$1f, d2
  08E6BE  jsr      $296d6.l                   ; camada_apaga_tiles
  08E6C4  move.w   #$fd, d1
  08E6C8  move.w   #$22, d2
  08E6CC  move.w   #$0, d3
  08E6D0  jsr      $4de0.l                    ; paletas_carrega
  08E6D6  move.w   #$7fff, $5936(a5)
  08E6DC  move.l   #$8e6e2, (a4)              ; -> fundo_monta

; ----------------------------------------------------------------------
fundo_monta:   ; $08E6E2
  08E6E2  move.w   $70(a4), d0                ; o.char_id
  08E6E6  move.l   #$e8052, $84(a4)           ; o.pai
  08E6EE  move.w   #$13, d4
  08E6F2  move.w   #$d, d2
  08E6F6  jsr      $2d914.l                   ; camada_envia_tiles
  08E6FC  lea.l    $8e754(pc), a0
  08E700  move.w   #$7500, d0
  08E704  jsr      $3434.l                    ; spawn_object
  08E70A  move.l   a4, $84(a1)
  08E70E  clr.b    $d1(a4)                    ; o.cont_flags
  08E712  move.l   #$8e718, (a4)              ; -> fundo_espera_clarear

; ----------------------------------------------------------------------
fundo_espera_clarear:   ; $08E718
  08E718  tst.b    $d1(a4)                    ; o.cont_flags
  08E71C  beq.w    $8d354                     ; camada_desenha
  08E720  move.w   #$4ac, d0
  08E724  jsr      $7a98.w                    ; play_sound
  08E728  ori.b    #$80, $6d43(a5)
  08E72E  move.w   #$2d, $d2(a4)              ; o.acao_a
  08E734  move.l   #$8e73a, (a4)              ; -> fundo_espera_45

; ----------------------------------------------------------------------
fundo_espera_45:   ; $08E73A
  08E73A  subq.w   #$1, $d2(a4)               ; o.acao_a
  08E73E  bpl.w    $8d354                     ; camada_desenha
  08E742  movea.l  $36(a4), a0
  08E746  addq.b   #$1, $d1(a0)
  08E74A  move.l   #$8e750, (a4)              ; -> fundo_parado

; ----------------------------------------------------------------------
fundo_parado:   ; $08E750
  08E750  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
fundo_sai_do_branco:   ; $08E754
  08E754  move.w   #$ffc0, $c2(a4)            ; o.acao_e
  08E75A  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08E760  lea.l    $8e7be(pc), a0
  08E764  nop      
  08E766  btst.b   #$0, $6c35(a5)
  08E76C  beq.b    $8e774
  08E76E  lea.l    $8e7c4(pc), a0
  08E772  nop      
loc_08E774:
  08E774  jsr      $4ff4.l                    ; paletas_soma_brilho
  08E77A  move.l   #$8e782, (a4)              ; -> fundo_sai_do_branco_2
  08E780  rts      

; ----------------------------------------------------------------------
fundo_sai_do_branco_2:   ; $08E782
  08E782  addi.w   #$2, $c2(a4)               ; o.acao_e
  08E788  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08E78E  lea.l    $8e7be(pc), a0
  08E792  nop      
  08E794  btst.b   #$0, $6c35(a5)
  08E79A  beq.b    $8e7a2
  08E79C  lea.l    $8e7c4(pc), a0
  08E7A0  nop      
loc_08E7A2:
  08E7A2  jsr      $4ff4.l                    ; paletas_soma_brilho
  08E7A8  tst.w    $c2(a4)                    ; o.acao_e
  08E7AC  bpl.b    $8e7b0
  08E7AE  rts      
loc_08E7B0:
  08E7B0  movea.l  $84(a4), a0                ; o.pai
  08E7B4  addq.b   #$1, $d1(a0)
  08E7B8  jmp      $34a8.l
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
fundo_pronto_inicio:   ; $08E7CA
  08E7CA  move.w   #$40, d0
  08E7CE  moveq    #$14, d1
  08E7D0  lea.l    $b3cde.l, a0
  08E7D6  jsr      $7b20.l                    ; camada_reserva_sprites
  08E7DC  move.w   #$e, $60(a4)
  08E7E2  move.w   $70(a4), d0                ; o.char_id
  08E7E6  moveq    #$13, d1
  08E7E8  moveq    #$1f, d2
  08E7EA  jsr      $296d6.l                   ; camada_apaga_tiles
  08E7F0  move.l   #$8e7f6, (a4)              ; -> fundo_pronto_monta

; ----------------------------------------------------------------------
fundo_pronto_monta:   ; $08E7F6
  08E7F6  move.w   $70(a4), d0                ; o.char_id
  08E7FA  move.l   #$e8052, $84(a4)           ; o.pai
  08E802  move.w   #$13, d4
  08E806  move.w   #$d, d2
  08E80A  jsr      $2d914.l                   ; camada_envia_tiles
  08E810  move.l   #$8e816, (a4)              ; -> fundo_pronto_parado

; ----------------------------------------------------------------------
fundo_pronto_parado:   ; $08E816
  08E816  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
sobra_camada:   ; $08E81A
  08E81A  move.w   #$ac0, d0
  08E81E  moveq    #$14, d1
  08E820  lea.l    $b3cde.l, a0
  08E826  jsr      $7b20.l                    ; camada_reserva_sprites
  08E82C  move.w   #$10, $60(a4)
  08E832  move.w   $70(a4), d0                ; o.char_id
  08E836  moveq    #$a, d1
  08E838  moveq    #$1f, d2
  08E83A  jsr      $296d6.l                   ; camada_apaga_tiles
  08E840  clr.l    $18(a4)                    ; o.x
  08E844  clr.l    $1c(a4)
  08E848  move.l   #$8e84e, (a4)              ; -> sobra_camada_monta

; ----------------------------------------------------------------------
sobra_camada_monta:   ; $08E84E
  08E84E  move.w   $70(a4), d0                ; o.char_id
  08E852  move.w   #$13, d4
  08E856  move.w   #$f, d2
  08E85A  jsr      $2d914.l                   ; camada_envia_tiles
  08E860  move.l   #$8e866, (a4)              ; -> sobra_camada_parada

; ----------------------------------------------------------------------
sobra_camada_parada:   ; $08E866
  08E866  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
painel_inicio:   ; $08E86A
  08E86A  move.w   #$53c0, d0
  08E86E  moveq    #$13, d1
  08E870  lea.l    $b3cde.l, a0
  08E876  jsr      $7b20.l                    ; camada_reserva_sprites
  08E87C  move.w   #$3, $60(a4)
  08E882  move.w   #$ff, $2e(a4)
  08E888  ori.b    #$20, $90(a4)              ; o.caixa0
  08E88E  move.w   $70(a4), d0                ; o.char_id
  08E892  moveq    #$12, d1
  08E894  moveq    #$1f, d2
  08E896  jsr      $296d6.l                   ; camada_apaga_tiles
  08E89C  move.w   #$fff8, $18(a4)            ; o.x
  08E8A2  move.w   #$ff58, $1c(a4)
  08E8A8  move.w   $70(a4), d0                ; o.char_id
  08E8AC  move.l   #$e84b2, $84(a4)           ; o.pai
  08E8B4  move.w   #$12, d4
  08E8B8  move.w   #$2, d2
  08E8BC  jsr      $2d914.l                   ; camada_envia_tiles
  08E8C2  move.l   #$8e8cc, (a4)              ; -> painel_espera
  08E8C8  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
painel_espera:   ; $08E8CC
  08E8CC  tst.b    $3504(a5)
  08E8D0  beq.w    $8d354                     ; camada_desenha
  08E8D4  move.l   #$8e8da, (a4)              ; -> painel_abre

; ----------------------------------------------------------------------
painel_abre:   ; $08E8DA
  08E8DA  addi.w   #$10, $c2(a4)              ; o.acao_e
  08E8E0  move.b   $c3(a4), $2e(a4)
  08E8E6  cmpi.w   #$ff, $c2(a4)              ; o.acao_e
  08E8EC  blt.w    $8d354                     ; camada_desenha
  08E8F0  move.b   #$ff, $2e(a4)
  08E8F6  move.b   #$ff, $3604(a5)
  08E8FC  move.l   #$8d354, (a4)              ; -> camada_desenha
  08E902  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
frase_inicio:   ; $08E906
  08E906  move.w   #$5900, d0
  08E90A  moveq    #$14, d1
  08E90C  lea.l    $b3cde.l, a0
  08E912  jsr      $7b20.l                    ; camada_reserva_sprites
  08E918  move.w   #$3, $60(a4)
  08E91E  moveq    #$0, d0
  08E920  move.w   $70(a4), d0                ; o.char_id
  08E924  moveq    #$13, d1
  08E926  moveq    #$1f, d2
  08E928  jsr      $296d6.l                   ; camada_apaga_tiles
  08E92E  bsr.w    $8ea52                     ; frase_escolhe
  08E932  move.w   d0, $6d1e(a5)
  08E936  move.w   #$fff0, $18(a4)            ; o.x
  08E93C  move.w   #$ff52, $1c(a4)
  08E942  clr.b    $3604(a5)
  08E946  move.l   #$8e94e, (a4)              ; -> frase_prepara
  08E94C  rts      

; ----------------------------------------------------------------------
frase_prepara:   ; $08E94E
  08E94E  move.b   #$0, $c8(a4)
  08E954  move.w   #$0, $ca(a4)
  08E95A  move.w   #$0, $ce(a4)
  08E960  move.w   $ca(a4), d0
  08E964  lsl.w    #$6, d0
  08E966  move.w   d0, $cc(a4)
  08E96A  move.w   $ce(a4), d0
  08E96E  add.w    d0, d0
  08E970  move.w   d0, $d0(a4)
  08E974  move.w   #$f00, $30(a4)
  08E97A  tst.b    -$7f32(a5)
  08E97E  beq.w    $8e9a6
  08E982  move.w   #$fd00, $30(a4)
  08E988  move.b   #$0, $c8(a4)
  08E98E  move.w   #$2, $ca(a4)
  08E994  move.w   #$16, $ce(a4)
  08E99A  move.w   $ca(a4), $cc(a4)
  08E9A0  move.w   $ce(a4), $d0(a4)
loc_08E9A6:
  08E9A6  move.w   #$0, d0
loc_08E9AA:
  08E9AA  move.w   d0, $2ffffe.l
  08E9B0  cmp.w    $200000.l, d0
  08E9B6  bne.b    $8e9aa
  08E9B8  move.w   $c2(a4), d1                ; o.acao_e
  08E9BC  bsr.w    $8ea2e                     ; frase_acha_texto
  08E9C0  move.l   a0, $c2(a4)                ; o.acao_e
  08E9C4  move.w   #$1, $c6(a4)
  08E9CA  move.b   $c8(a4), $c9(a4)
  08E9D0  jsr      $7e34.l                    ; camada_posiciona
  08E9D6  move.l   #$8e9dc, (a4)              ; -> frase_espera_painel

; ----------------------------------------------------------------------
frase_espera_painel:   ; $08E9DC
  08E9DC  tst.b    $3604(a5)
  08E9E0  bne.b    $8e9e4
  08E9E2  rts      
loc_08E9E4:
  08E9E4  move.l   #$8e9ea, (a4)              ; -> frase_escreve_inteira

; ----------------------------------------------------------------------
frase_escreve_inteira:   ; $08E9EA
  08E9EA  move.w   #$0, d0
loc_08E9EE:
  08E9EE  move.w   d0, $2ffffe.l
  08E9F4  cmp.w    $200000.l, d0
  08E9FA  bne.b    $8e9ee
  08E9FC  jsr      $76e0.l                    ; frase_escreve
  08EA02  move.w   d0, d1
  08EA04  move.w   #$2, d0
loc_08EA08:
  08EA08  move.w   d0, $2ffffe.l
  08EA0E  cmp.w    $200000.l, d0
  08EA14  bne.b    $8ea08
  08EA16  tst.w    d1
  08EA18  beq.b    $8e9ea                     ; frase_escreve_inteira
  08EA1A  movea.l  $84(a4), a0                ; o.pai
  08EA1E  addq.b   #$1, $d1(a0)
  08EA22  move.l   #$8ea28, (a4)              ; -> frase_pronta

; ----------------------------------------------------------------------
frase_pronta:   ; $08EA28
  08EA28  jmp      $7e34.l                    ; camada_posiciona

; ----------------------------------------------------------------------
frase_acha_texto:   ; $08EA2E
  08EA2E  moveq    #$0, d0
  08EA30  move.b   -$7f32(a5), d0
  08EA34  add.w    d0, d0
  08EA36  add.w    d0, d0
  08EA38  lea.l    $29d690.l, a0
  08EA3E  movea.l  (a0, d0.w), a0
  08EA42  move.w   $6d1e(a5), d0
  08EA46  add.w    d0, d0
  08EA48  move.w   (a0, d0.w), d0
  08EA4C  lea.l    (a0, d0.w), a0
  08EA50  rts      

; ----------------------------------------------------------------------
frase_escolhe:   ; $08EA52
  08EA52  moveq    #$0, d1
  08EA54  tst.b    -$7f32(a5)
  08EA58  bne.w    $8eada
  08EA5C  cmpi.b   #$7, $2849(a5)
  08EA62  beq.w    $8eaf0
  08EA66  btst.b   #$0, $2849(a5)
  08EA6C  beq.w    $8eaf0
  08EA70  cmpi.b   #$11, $284b(a5)
  08EA76  bcc.b    $8eaf0
  08EA78  cmpi.b   #$11, $285c(a5)
  08EA7E  bcc.b    $8eaf0
  08EA80  move.w   $170(a5), d0
  08EA84  moveq    #$0, d1
  08EA86  move.b   $285c(a5), d1
  08EA8A  move.b   $284b(a5), d2
  08EA8E  lea.l    $285b(a5), a1
  08EA92  btst.b   #$1, $6c35(a5)
  08EA98  bne.b    $8eaac
  08EA9A  move.w   $370(a5), d0
  08EA9E  moveq    #$0, d1
  08EAA0  move.b   $284b(a5), d1
  08EAA4  move.b   $285c(a5), d2
  08EAA8  lea.l    $284a(a5), a1
loc_08EAAC:
  08EAAC  cmpi.w   #$24, d0
  08EAB0  bne.b    $8eaba
  08EAB2  cmpi.b   #$d, d2
  08EAB6  bne.w    $8eb58
loc_08EABA:
  08EABA  lea.l    $8eb8a(pc), a0
  08EABE  add.w    d0, d0
  08EAC0  move.w   (a0, d0.w), d0
  08EAC4  lea.l    (a0, d0.w), a0
  08EAC8  move.b   (a0, d1.w), d0
  08EACC  cmpi.b   #$ff, d0
  08EAD0  beq.b    $8eaf0
  08EAD2  andi.w   #$ff, d0
  08EAD6  bra.w    $8eb88
loc_08EADA:
  08EADA  moveq    #$0, d0
  08EADC  move.w   $170(a5), d0
  08EAE0  btst.b   #$1, $6c35(a5)
  08EAE6  bne.b    $8eaec
  08EAE8  move.w   $370(a5), d0
loc_08EAEC:
  08EAEC  bra.w    $8eb88
loc_08EAF0:
  08EAF0  moveq    #$0, d1
  08EAF2  lea.l    $8eb8a(pc), a0
  08EAF6  move.w   $170(a5), d1
  08EAFA  move.w   $370(a5), d2
  08EAFE  lea.l    $285c(a5), a1
  08EB02  lea.l    $284b(a5), a2
  08EB06  btst.b   #$1, $6c35(a5)
  08EB0C  bne.b    $8eb1e
  08EB0E  move.w   $370(a5), d1
  08EB12  move.w   $170(a5), d2
  08EB16  lea.l    $284b(a5), a1
  08EB1A  lea.l    $285c(a5), a2
loc_08EB1E:
  08EB1E  cmpi.b   #$11, (a1)
  08EB22  bcc.b    $8eb58
  08EB24  tst.b    (a1)
  08EB26  bmi.b    $8eb58
  08EB28  btst.b   #$0, $2849(a5)
  08EB2E  beq.w    $8eb58
  08EB32  move.w   d1, d0
  08EB34  moveq    #$0, d1
  08EB36  move.b   (a1), d1
  08EB38  lea.l    $8eb8a(pc), a0
  08EB3C  add.w    d0, d0
  08EB3E  move.w   (a0, d0.w), d0
  08EB42  lea.l    (a0, d0.w), a0
  08EB46  move.b   (a0, d1.w), d0
  08EB4A  cmpi.b   #$ff, d0
  08EB4E  beq.b    $8eb58
  08EB50  andi.w   #$ff, d0
  08EB54  bra.w    $8eb88
loc_08EB58:
  08EB58  lea.l    $8ee5c(pc), a1
  08EB5C  jsr      $33a8.l                    ; sorteia
  08EB62  andi.w   #$3, d0
  08EB66  move.w   d0, d1
  08EB68  moveq    #$0, d0
  08EB6A  move.w   $170(a5), d0
  08EB6E  btst.b   #$1, $6c35(a5)
  08EB74  bne.b    $8eb7a
  08EB76  move.w   $370(a5), d0
loc_08EB7A:
  08EB7A  add.w    d0, d0
  08EB7C  add.w    d0, d0
  08EB7E  add.w    d1, d0
  08EB80  move.b   (a1, d0.w), d0
  08EB84  andi.w   #$ff, d0
loc_08EB88:
  08EB88  rts      

; ----------------------------------------------------------------------
retrato_inicio:   ; $08EEF4
  08EEF4  move.w   #$3dc0, d0
  08EEF8  moveq    #$15, d1
  08EEFA  lea.l    $b3cde.l, a0
  08EF00  jsr      $7b20.l                    ; camada_reserva_sprites
  08EF06  move.w   #$e, $60(a4)
  08EF0C  ori.b    #$20, $90(a4)              ; o.caixa0
  08EF12  move.w   $70(a4), d0                ; o.char_id
  08EF16  moveq    #$14, d1
  08EF18  moveq    #$1f, d2
  08EF1A  jsr      $296d6.l                   ; camada_apaga_tiles
  08EF20  move.w   $c8(a4), $1c(a4)
  08EF26  lea.l    $100(a5), a0
  08EF2A  btst.b   #$0, $6c35(a5)
  08EF30  beq.b    $8ef36
  08EF32  lea.l    $300(a5), a0
loc_08EF36:
  08EF36  moveq    #$0, d0
  08EF38  move.w   $70(a0), d0
  08EF3C  move.w   d0, $c2(a4)                ; o.acao_e
  08EF40  moveq    #$0, d1
  08EF42  move.b   $1d6(a0), d1
  08EF46  move.b   d1, $c4(a4)                ; o.timer_c4
  08EF4A  move.b   $da(a0), $da(a4)
  08EF50  bsr.w    $8f1d2                     ; retrato_paletas
  08EF54  move.l   #$8ef5a, (a4)              ; -> retrato_acha_posicao

; ----------------------------------------------------------------------
retrato_acha_posicao:   ; $08EF5A
  08EF5A  move.w   $c2(a4), d0                ; o.acao_e
  08EF5E  tst.b    $c4(a4)                    ; o.timer_c4
  08EF62  beq.b    $8ef8a
  08EF64  tst.w    d0
  08EF66  beq.b    $8ef8a
  08EF68  cmpi.w   #$24, d0
  08EF6C  beq.b    $8ef86
  08EF6E  cmpi.w   #$15, d0
  08EF72  beq.b    $8ef80
  08EF74  cmpi.w   #$16, d0
  08EF78  beq.b    $8ef80
  08EF7A  cmpi.w   #$17, d0
  08EF7E  bne.b    $8ef8a
loc_08EF80:
  08EF80  addi.w   #$11, d0
  08EF84  bra.b    $8ef8a
loc_08EF86:
  08EF86  addi.w   #$5, d0
loc_08EF8A:
  08EF8A  add.w    d0, d0
  08EF8C  lea.l    $8f34a(pc), a0
  08EF90  nop      
  08EF92  move.w   (a0, d0.w), $ca(a4)
  08EF98  move.w   $ca(a4), d0
  08EF9C  neg.w    $ca(a4)
  08EFA0  addi.w   #$100, d0
  08EFA4  neg.w    d0
  08EFA6  move.w   d0, $18(a4)                ; o.x
  08EFAA  move.w   $ca(a4), d0
  08EFAE  subi.w   #$10, d0
  08EFB2  move.w   d0, $cc(a4)
  08EFB6  move.w   #$24, $50(a4)              ; o.vel_x
  08EFBC  move.l   #$fffdd000, $c6(a4)
  08EFC4  bsr.w    $8f2e8                     ; retrato_monta
  08EFC8  move.l   #$8efce, (a4)              ; -> retrato_entra

; ----------------------------------------------------------------------
retrato_entra:   ; $08EFCE
  08EFCE  move.l   $c6(a4), d0
  08EFD2  add.l    d0, $50(a4)                ; o.vel_x
  08EFD6  move.l   $50(a4), d0                ; o.vel_x
  08EFDA  add.l    d0, $18(a4)                ; o.x
  08EFDE  move.w   $cc(a4), d0
  08EFE2  cmp.w    $18(a4), d0                ; o.x
  08EFE6  bgt.w    $8d354                     ; camada_desenha
  08EFEA  move.w   $cc(a4), $18(a4)           ; o.x
  08EFF0  move.l   #$8eff6, (a4)              ; -> retrato_chega_devagar

; ----------------------------------------------------------------------
retrato_chega_devagar:   ; $08EFF6
  08EFF6  move.l   $50(a4), d0                ; o.vel_x
  08EFFA  add.l    d0, $18(a4)                ; o.x
  08EFFE  move.w   $ca(a4), d0
  08F002  cmp.w    $18(a4), d0                ; o.x
  08F006  bgt.w    $8d354                     ; camada_desenha
  08F00A  move.w   d0, $18(a4)                ; o.x
  08F00E  movea.l  $36(a4), a0
  08F012  addq.b   #$1, $d1(a0)
  08F016  move.l   #$8f01c, (a4)              ; -> retrato_parado

; ----------------------------------------------------------------------
retrato_parado:   ; $08F01C
  08F01C  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
retrato_pronto_inicio:   ; $08F11C
  08F11C  move.w   #$3dc0, d0
  08F120  moveq    #$15, d1
  08F122  lea.l    $b3cde.l, a0
  08F128  jsr      $7b20.l                    ; camada_reserva_sprites
  08F12E  move.w   #$e, $60(a4)
  08F134  ori.b    #$20, $90(a4)              ; o.caixa0
  08F13A  move.w   $70(a4), d0                ; o.char_id
  08F13E  moveq    #$14, d1
  08F140  moveq    #$1f, d2
  08F142  jsr      $296d6.l                   ; camada_apaga_tiles
  08F148  move.w   $c8(a4), $1c(a4)
  08F14E  lea.l    $100(a5), a0
  08F152  btst.b   #$0, $6c35(a5)
  08F158  beq.b    $8f15e
  08F15A  lea.l    $300(a5), a0
loc_08F15E:
  08F15E  moveq    #$0, d0
  08F160  move.w   $70(a0), d0
  08F164  move.w   d0, $c2(a4)                ; o.acao_e
  08F168  moveq    #$0, d1
  08F16A  move.b   $1d6(a0), d1
  08F16E  move.b   d1, $c4(a4)                ; o.timer_c4
  08F172  move.b   $da(a0), $da(a4)
  08F178  bsr.w    $8f1d2                     ; retrato_paletas
  08F17C  move.l   #$8f182, (a4)              ; -> retrato_pronto_acha_posicao

; ----------------------------------------------------------------------
retrato_pronto_acha_posicao:   ; $08F182
  08F182  move.w   $c2(a4), d0                ; o.acao_e
  08F186  tst.b    $c4(a4)                    ; o.timer_c4
  08F18A  beq.b    $8f1b2
  08F18C  tst.w    d0
  08F18E  beq.b    $8f1b2
  08F190  cmpi.w   #$24, d0
  08F194  beq.b    $8f1ae
  08F196  cmpi.w   #$15, d0
  08F19A  beq.b    $8f1a8
  08F19C  cmpi.w   #$16, d0
  08F1A0  beq.b    $8f1a8
  08F1A2  cmpi.w   #$17, d0
  08F1A6  bne.b    $8f1b2
loc_08F1A8:
  08F1A8  addi.w   #$11, d0
  08F1AC  bra.b    $8f1b2
loc_08F1AE:
  08F1AE  addi.w   #$5, d0
loc_08F1B2:
  08F1B2  add.w    d0, d0
  08F1B4  lea.l    $8f34a(pc), a0
  08F1B8  nop      
  08F1BA  move.w   (a0, d0.w), $18(a4)        ; o.x
  08F1C0  neg.w    $18(a4)                    ; o.x
  08F1C4  bsr.w    $8f2e8                     ; retrato_monta
  08F1C8  move.l   #$8f1ce, (a4)              ; -> retrato_pronto_parado

; ----------------------------------------------------------------------
retrato_pronto_parado:   ; $08F1CE
  08F1CE  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
retrato_paletas:   ; $08F1D2
  08F1D2  moveq    #$f, d3
  08F1D4  tst.w    d0
  08F1D6  beq.b    $8f1fe
  08F1D8  tst.b    d1
  08F1DA  beq.b    $8f1fe
  08F1DC  cmpi.w   #$24, d0
  08F1E0  beq.b    $8f1fa
  08F1E2  cmpi.w   #$15, d0
  08F1E6  beq.b    $8f1f4
  08F1E8  cmpi.w   #$16, d0
  08F1EC  beq.b    $8f1f4
  08F1EE  cmpi.w   #$17, d0
  08F1F2  bne.b    $8f1fe
loc_08F1F4:
  08F1F4  addi.w   #$11, d0
  08F1F8  bra.b    $8f1fe
loc_08F1FA:
  08F1FA  addi.w   #$5, d0
loc_08F1FE:
  08F1FE  jsr      $495e.l                    ; paleta_do_lutador_2
  08F204  rts      

; ----------------------------------------------------------------------
sobra_companheiro_1:   ; $08F206
  08F206  move.w   #$800, d0
  08F20A  moveq    #$6, d1
  08F20C  lea.l    $b3cde.l, a0
  08F212  jsr      $7b20.l                    ; camada_reserva_sprites
  08F218  move.w   #$8, $60(a4)
  08F21E  move.w   $70(a4), d0                ; o.char_id
  08F222  moveq    #$5, d1
  08F224  moveq    #$1f, d2
  08F226  jsr      $296d6.l                   ; camada_apaga_tiles
  08F22C  move.w   $c6(a4), $18(a4)           ; o.x
  08F232  move.w   $c8(a4), $1c(a4)
  08F238  lea.l    $284f(a5), a0
  08F23C  btst.b   #$0, $6c35(a5)
  08F242  beq.b    $8f248
  08F244  lea.l    $2860(a5), a0
loc_08F248:
  08F248  moveq    #$0, d0
  08F24A  move.b   (a0), d0
  08F24C  move.w   d0, $c2(a4)                ; o.acao_e
  08F250  moveq    #$1, d3
  08F252  move.b   #$e0, $30(a4)
  08F258  jsr      $4932.l                    ; paleta_do_lutador
  08F25E  move.l   #$8f264, (a4)              ; -> sobra_companheiro_1_monta

; ----------------------------------------------------------------------
sobra_companheiro_1_monta:   ; $08F264
  08F264  clr.b    $30(a4)
  08F268  bsr.w    $8f3f2                     ; sobra_companheiro_vazio
  08F26C  move.l   #$8f272, (a4)              ; -> sobra_companheiro_1_parado

; ----------------------------------------------------------------------
sobra_companheiro_1_parado:   ; $08F272
  08F272  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
sobra_companheiro_2:   ; $08F276
  08F276  move.w   #$580, d0
  08F27A  moveq    #$6, d1
  08F27C  lea.l    $b3cde.l, a0
  08F282  jsr      $7b20.l                    ; camada_reserva_sprites
  08F288  move.w   #$8, $60(a4)
  08F28E  move.w   $70(a4), d0                ; o.char_id
  08F292  moveq    #$4, d1
  08F294  moveq    #$1f, d2
  08F296  jsr      $296d6.l                   ; camada_apaga_tiles
  08F29C  move.w   $c6(a4), $18(a4)           ; o.x
  08F2A2  move.w   $c8(a4), $1c(a4)
  08F2A8  lea.l    $2850(a5), a0
  08F2AC  btst.b   #$0, $6c35(a5)
  08F2B2  beq.b    $8f2b8
  08F2B4  lea.l    $2861(a5), a0
loc_08F2B8:
  08F2B8  moveq    #$0, d0
  08F2BA  move.b   (a0), d0
  08F2BC  move.w   d0, $c2(a4)                ; o.acao_e
  08F2C0  moveq    #$1, d3
  08F2C2  move.b   #$e2, $30(a4)
  08F2C8  jsr      $4932.l                    ; paleta_do_lutador
  08F2CE  move.l   #$8f2d4, (a4)              ; -> sobra_companheiro_2_monta

; ----------------------------------------------------------------------
sobra_companheiro_2_monta:   ; $08F2D4
  08F2D4  move.b   #$2, $30(a4)
  08F2DA  bsr.w    $8f3f2                     ; sobra_companheiro_vazio
  08F2DE  move.l   #$8f2e4, (a4)              ; -> sobra_companheiro_2_parado

; ----------------------------------------------------------------------
sobra_companheiro_2_parado:   ; $08F2E4
  08F2E4  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
retrato_monta:   ; $08F2E8
  08F2E8  lea.l    $e85a2.l, a0
  08F2EE  move.w   $c2(a4), d0                ; o.acao_e
  08F2F2  tst.b    $c4(a4)                    ; o.timer_c4
  08F2F6  beq.b    $8f31e
  08F2F8  tst.w    d0
  08F2FA  beq.b    $8f31e
  08F2FC  cmpi.w   #$24, d0
  08F300  beq.b    $8f31a
  08F302  cmpi.w   #$15, d0
  08F306  beq.b    $8f314
  08F308  cmpi.w   #$16, d0
  08F30C  beq.b    $8f314
  08F30E  cmpi.w   #$17, d0
  08F312  bne.b    $8f31e
loc_08F314:
  08F314  addi.w   #$11, d0
  08F318  bra.b    $8f31e
loc_08F31A:
  08F31A  addi.w   #$5, d0
loc_08F31E:
  08F31E  add.w    d0, d0
  08F320  move.w   d0, d1
  08F322  add.w    d0, d0
  08F324  move.b   $5b98(a5), d2
  08F328  ext.l    d2
  08F32A  add.w    d2, d0
  08F32C  move.l   (a0, d0.w), $84(a4)        ; o.pai
  08F332  move.w   $70(a4), d0                ; o.char_id
  08F336  lea.l    $8f39e(pc), a0
  08F33A  nop      
  08F33C  move.w   (a0, d1.w), d4
  08F340  move.w   #$d, d2
  08F344  jmp      $2d914.l                   ; camada_envia_tiles

; ----------------------------------------------------------------------
sobra_companheiro_vazio:   ; $08F3F2
  08F3F2  rts      

; ----------------------------------------------------------------------
sobra_paleta_do_retrato:   ; $08F3F4
  08F3F4  moveq    #$0, d1
  08F3F6  move.b   $da(a4), d1
  08F3FA  moveq    #$0, d0
  08F3FC  move.w   $c2(a4), d0                ; o.acao_e
  08F400  tst.b    $66be(a5)
  08F404  bpl.b    $8f410
  08F406  cmpi.b   #$1b, d0
  08F40A  bne.b    $8f410
  08F40C  addi.w   #$8, d0
loc_08F410:
  08F410  moveq    #$7, d3
  08F412  lsl.w    #$3, d0
  08F414  lea.l    $badc4.l, a0
  08F41A  add.w    d1, d1
  08F41C  add.w    d0, d1
  08F41E  move.w   (a0, d1.w), d1
  08F422  moveq    #$0, d2
  08F424  move.b   #$10, d2
  08F428  jsr      $4de0.l                    ; paletas_carrega
  08F42E  rts      

; ----------------------------------------------------------------------
sobra_numero_do_vencedor:   ; $08F430
  08F430  lea.l    $100(a5), a0
  08F434  btst.b   #$0, $6c35(a5)
  08F43A  beq.b    $8f440
  08F43C  lea.l    $300(a5), a0
loc_08F440:
  08F440  move.w   $70(a0), $c2(a4)           ; o.acao_e
  08F446  move.b   $da(a0), $da(a4)
  08F44C  tst.w    $c2(a4)                    ; o.acao_e
  08F450  bne.b    $8f454
  08F452  rts      
loc_08F454:
  08F454  tst.b    $1d6(a0)
  08F458  bne.b    $8f45c
  08F45A  rts      
loc_08F45C:
  08F45C  addi.w   #$b, $c2(a4)               ; o.acao_e
  08F462  rts      

; ----------------------------------------------------------------------
winner_perdeu_o_chefe:   ; $08F724
  08F724  lea.l    $284a(a5), a0
  08F728  lea.l    $100(a5), a1
  08F72C  lea.l    $285b(a5), a2
  08F730  lea.l    $300(a5), a3
  08F734  btst.b   #$0, $6c35(a5)
  08F73A  bne.b    $8f74c
  08F73C  lea.l    $285b(a5), a0
  08F740  lea.l    $284a(a5), a2
  08F744  lea.l    $300(a5), a1
  08F748  lea.l    $100(a5), a3
loc_08F74C:
  08F74C  cmpi.b   #$d, $1(a0)
  08F752  beq.b    $8f760
  08F754  moveq    #$0, d0
  08F756  rts      
        ; ...
loc_08F760:
  08F760  moveq    #$3, d0
  08F762  rts      

; ----------------------------------------------------------------------
longa_pular_com_botao_a:   ; $08F764
  08F764  tst.b    $6d2c(a5)
  08F768  bmi.b    $8f780
  08F76A  btst.b   #$4, $5a83(a5)
  08F770  bne.b    $8f774
  08F772  rts      
loc_08F774:
  08F774  move.b   #$1, $6d2c(a5)
  08F77A  ori.b    #$40, $6d43(a5)
loc_08F780:
  08F780  jmp      $34a8.l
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
bonus_pular_com_botao_a:   ; $08F786
  08F786  lea.l    $5a47(a5), a0
  08F78A  btst.b   #$0, $6c35(a5)
  08F790  beq.b    $8f796
  08F792  lea.l    $5a5f(a5), a0
loc_08F796:
  08F796  btst.b   #$4, (a0)
  08F79A  bne.b    $8f79e
  08F79C  rts      
loc_08F79E:
  08F79E  bsr.w    $8f7c0                     ; bonus_soma_tudo
  08F7A2  move.b   #$ff, $6d42(a5)
  08F7A8  rts      

; ----------------------------------------------------------------------
bonus_pular_com_botao_a_b:   ; $08F7AA
  08F7AA  btst.b   #$4, $5a83(a5)
  08F7B0  bne.b    $8f7b4
  08F7B2  rts      
loc_08F7B4:
  08F7B4  bsr.w    $8f7c0                     ; bonus_soma_tudo
  08F7B8  move.b   #$ff, $6d42(a5)
  08F7BE  rts      

; ----------------------------------------------------------------------
bonus_soma_tudo:   ; $08F7C0
  08F7C0  movea.l  $6d2e(a5), a0
  08F7C4  addq.l   #$4, a0
  08F7C6  movea.l  $6d3e(a5), a1
  08F7CA  cmpi.l   #$9999990, (a1)
  08F7D0  bcc.w    $8f842
  08F7D4  addq.l   #$4, a1
  08F7D6  moveq    #$3, d0
  08F7D8  jsr      $3918.l                    ; hud_003918
  08F7DE  clr.l    (a0)
  08F7E0  movea.l  $6d32(a5), a0
  08F7E4  addq.l   #$4, a0
  08F7E6  movea.l  $6d3e(a5), a1
  08F7EA  cmpi.l   #$9999990, (a1)
  08F7F0  bcc.w    $8f842
  08F7F4  addq.l   #$4, a1
  08F7F6  moveq    #$3, d0
  08F7F8  jsr      $3918.l                    ; hud_003918
  08F7FE  clr.l    (a0)
  08F800  movea.l  $6d36(a5), a0
  08F804  addq.l   #$4, a0
  08F806  movea.l  $6d3e(a5), a1
  08F80A  cmpi.l   #$9999990, (a1)
  08F810  bcc.w    $8f842
  08F814  addq.l   #$4, a1
  08F816  moveq    #$3, d0
  08F818  jsr      $3918.l                    ; hud_003918
  08F81E  clr.l    (a0)
  08F820  movea.l  $6d3a(a5), a0
  08F824  addq.l   #$4, a0
  08F826  movea.l  $6d3e(a5), a1
  08F82A  cmpi.l   #$9999990, (a1)
  08F830  bcc.w    $8f842
  08F834  addq.l   #$4, a1
  08F836  moveq    #$3, d0
  08F838  jsr      $3918.l                    ; hud_003918
  08F83E  clr.l    (a0)
  08F840  rts      
loc_08F842:
  08F842  move.l   #$9999990, (a1)
  08F848  movea.l  $6d2e(a5), a0
  08F84C  clr.l    (a0)
  08F84E  movea.l  $6d32(a5), a0
  08F852  clr.l    (a0)
  08F854  movea.l  $6d36(a5), a0
  08F858  clr.l    (a0)
  08F85A  movea.l  $6d3a(a5), a0
  08F85E  clr.l    (a0)
  08F860  rts      
