; KOF'98 (68000), rotinas de select_players. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
sel_entrada:   ; $027476
  027476  lea.l    $2db90(pc), a0
  02747A  nop      
  02747C  lea.l    $2db90(pc), a1
  027480  nop      
  027482  jsr      $4d7e.l                    ; motor_004d7e
  027488  andi.b   #$df, $2786(a5)
  02748E  jsr      $29ace(pc)                 ; motor_029ace
  027492  nop      
  027494  clr.l    $3084(a5)
  027498  clr.l    $3094(a5)
  02749C  move.l   #$274a6, $500(a5)
  0274A4  rts      

; ----------------------------------------------------------------------
sel_entrada_2:   ; $0274A6
  0274A6  btst.b   #$2, $2788(a5)
  0274AC  bne.b    $274be
  0274AE  move.w   #$8, d0
  0274B2  jsr      $7a98.w                    ; play_sound
  0274B6  move.w   #$8, d0
  0274BA  jsr      $7a98.w                    ; play_sound
loc_0274BE:
  0274BE  cmpi.b   #$4, $2849(a5)
  0274C4  ble.b    $274d2
  0274C6  move.b   #$1, $284a(a5)
  0274CC  move.b   #$1, $285b(a5)
loc_0274D2:
  0274D2  ori.b    #$3, $6be7(a5)
  0274D8  move.l   #$27596, (a4)              ; -> sel_prepara
  0274DE  rts      

; ----------------------------------------------------------------------
sel_continua:   ; $0274E0
  0274E0  bclr.b   #$7, $2788(a5)
  0274E6  andi.b   #$f8, $2787(a5)
  0274EC  btst.b   #$2, $2788(a5)
  0274F2  bne.b    $27524
  0274F4  move.b   $6be7(a5), d0
  0274F8  andi.b   #$c, d0
  0274FC  tst.b    d0
  0274FE  bne.b    $27506
  027500  move.b   #$4, $2784(a5)
loc_027506:
  027506  cmpi.b   #$7, $2849(a5)
  02750C  beq.b    $27524
  02750E  move.w   #$8, d0
  027512  jsr      $7a98.w                    ; play_sound
  027516  move.w   #$8, d0
  02751A  jsr      $7a98.w                    ; play_sound
  02751E  jsr      $1aca.l                    ; motor_001aca
loc_027524:
  027524  cmpi.b   #$3, $27f2(a5)
  02752A  beq.b    $2753a
  02752C  tst.b    $6be7(a5)
  027530  bne.b    $2754a
  027532  tst.l    $2796(a5)
  027536  beq.b    $2753a
  027538  bra.b    $2754a
loc_02753A:
  02753A  jsr      $c004c8.l
  027540  jsr      $7c58.l                    ; desliga_planos
  027546  bsr.w    $2d9aa                     ; tela_zera_2
loc_02754A:
  02754A  clr.b    $6bf6(a5)
  02754E  move.l   #$27558, $500(a5)
  027556  rts      

; ----------------------------------------------------------------------
sel_limpa_e_prepara:   ; $027558
  027558  jsr      $1ccc.l                    ; motor_001ccc
  02755E  btst.b   #$0, d0
  027562  beq.b    $2756a
  027564  move.b   #$2, $2790(a5)
loc_02756A:
  02756A  btst.b   #$1, d0
  02756E  beq.b    $27576
  027570  move.b   #$2, $2791(a5)
loc_027576:
  027576  move.b   $2818(a5), d0
  02757A  andi.b   #$18, d0
  02757E  bne.b    $27586
  027580  jsr      $2098.l                    ; motor_002098
loc_027586:
  027586  move.l   #$27596, $500(a5)
  02758E  andi.b   #$df, $2786(a5)
  027594  rts      

; ----------------------------------------------------------------------
sel_prepara:   ; $027596
  027596  jsr      $7026.l                    ; limpa_fix
  02759C  cmpi.b   #$3, $27f2(a5)
  0275A2  beq.b    $275b8
  0275A4  moveq    #$2, d0
  0275A6  btst.b   #$0, $27f2(a5)
  0275AC  bne.b    $275b0
  0275AE  moveq    #$3, d0
loc_0275B0:
  0275B0  btst.l   d0, $6be7(a5)
  0275B4  bne.w    $29b1c
loc_0275B8:
  0275B8  cmpi.w   #$23, $593a(a5)
  0275BE  beq.b    $2760c
  0275C0  cmpi.w   #$25, $593a(a5)
  0275C6  beq.b    $2760c
  0275C8  bsr.w    $2da20                     ; times_vencidos_conta
  0275CC  cmpi.b   #$6, d0
  0275D0  blt.b    $275f4
  0275D2  cmpi.b   #$3, $27f2(a5)
  0275D8  bge.b    $275f4
  0275DA  move.w   #$10, d0
  0275DE  jsr      $7a98.w                    ; play_sound
  0275E2  movem.l  d0-d1/a0, -(a7)
  0275E6  move.w   #$4a, d0
  0275EA  jsr      $7a6e.w                    ; play_music
  0275EE  movem.l  (a7)+, d0-d1/a0
  0275F2  bra.b    $2760c
loc_0275F4:
  0275F4  move.w   #$10, d0
  0275F8  jsr      $7a98.w                    ; play_sound
  0275FC  movem.l  d0-d1/a0, -(a7)
  027600  move.w   #$23, d0
  027604  jsr      $7a6e.w                    ; play_music
  027608  movem.l  (a7)+, d0-d1/a0
loc_02760C:
  02760C  lea.l    $29fca(pc), a0
  027610  nop      
  027612  jsr      $4d50.l                    ; paletas_carrega_lista
  027618  move.b   $27f2(a5), d0
  02761C  andi.b   #$3, d0
  027620  cmpi.b   #$3, d0
  027624  beq.w    $27680
  027628  btst.b   #$2, $2788(a5)
  02762E  bne.w    $27680
  027632  tst.l    $2796(a5)
  027636  bne.w    $27680
  02763A  cmpi.b   #$7, $2849(a5)
  027640  beq.w    $27680
  027644  lea.l    $e1602.l, a2
  02764A  moveq    #$4, d0
  02764C  moveq    #$0, d1
  02764E  moveq    #$0, d2
  027650  moveq    #$13, d3
  027652  moveq    #$d, d4
  027654  move.w   #$40, d5
  027658  bsr.w    $27338                     ; camada_cria
  02765C  move.b   #$f0, $30(a1)
  027662  lea.l    $27cc8(pc), a0
  027666  nop      
  027668  bsr.w    $27366                     ; obj_cria
  02766C  move.l   #$27676, $500(a5)
  027674  rts      
        ; ...
loc_027680:
  027680  lea.l    $e2742.l, a2
  027686  moveq    #$0, d0
  027688  move.w   #$ffe0, d1
  02768C  move.w   #$0, d2
  027690  moveq    #$f, d3
  027692  moveq    #$b, d4
  027694  move.w   #$f40, d5
  027698  bsr.w    $27338                     ; camada_cria
  02769C  lea.l    $e2a42.l, a2
  0276A2  moveq    #$1, d0
  0276A4  move.w   #$fff0, d1
  0276A8  move.w   #$0, d2
  0276AC  moveq    #$11, d3
  0276AE  moveq    #$b, d4
  0276B0  move.w   #$1440, d5
  0276B4  bsr.w    $27338                     ; camada_cria
  0276B8  lea.l    $e1f62.l, a2
  0276BE  moveq    #$4, d0
  0276C0  moveq    #$0, d1
  0276C2  moveq    #$0, d2
  0276C4  moveq    #$13, d3
  0276C6  moveq    #$d, d4
  0276C8  move.w   #$40, d5
  0276CC  bsr.w    $27338                     ; camada_cria
  0276D0  lea.l    $e1a62.l, a2
  0276D6  moveq    #$5, d0
  0276D8  moveq    #$0, d1
  0276DA  moveq    #$0, d2
  0276DC  moveq    #$13, d3
  0276DE  moveq    #$f, d4
  0276E0  move.w   #$540, d5
  0276E4  bsr.w    $27338                     ; camada_cria
  0276E8  lea.l    $e1a62.l, a2
  0276EE  moveq    #$6, d0
  0276F0  moveq    #$0, d1
  0276F2  move.w   #$100, d2
  0276F6  moveq    #$13, d3
  0276F8  moveq    #$f, d4
  0276FA  move.w   #$a40, d5
  0276FE  bsr.w    $27338                     ; camada_cria
  027702  lea.l    $280da(pc), a0
  027706  nop      
  027708  bsr.w    $27366                     ; obj_cria
  02770C  lea.l    $b3c2a.l, a0
  027712  clr.w    $592e(a5)
  027716  jsr      $4ff4.l                    ; paletas_soma_brilho
  02771C  clr.w    $5936(a5)
  027720  move.w   #$2000, d0
  027724  lea.l    $2833c(pc), a0
  027728  jsr      $3434.l                    ; spawn_object
  02772E  move.l   a4, $84(a1)
  027732  move.b   #$0, $170(a1)
  027738  lea.l    $284e(a5), a0
  02773C  move.l   a0, $c6(a1)
  027740  lea.l    (a1), a2
  027742  move.w   #$2000, d0
  027746  lea.l    $2833c(pc), a0
  02774A  jsr      $3434.l                    ; spawn_object
  027750  move.l   a4, $84(a1)
  027754  move.b   #$1, $170(a1)
  02775A  lea.l    $285f(a5), a0
  02775E  move.l   a0, $c6(a1)
  027762  move.l   a2, $8c(a1)
  027766  move.l   a1, $8c(a2)
  02776A  move.l   #$277a2, $500(a5)
  027772  move.w   #$30, $d2(a4)              ; o.acao_a
  027778  move.w   #$3c, $d4(a4)              ; o.acao_b
  02777E  move.b   #$2, $d6(a4)               ; o.acao_c
  027784  tst.b    $10fd82.l
  02778A  beq.b    $277a0
  02778C  lea.l    $b3cec.l, a0
  027792  jsr      $72d8.l                    ; texto_8x8
  027798  move.w   $d2(a4), d1                ; o.acao_a
  02779C  bsr.w    $2d808                     ; tempo_desenha
loc_0277A0:
  0277A0  rts      
        ; ...
loc_0279B8:
  0279B8  jsr      $33d0.l                    ; limpa_objetos
  0279BE  jsr      $7026.l                    ; limpa_fix
  0279C4  jsr      $c004c8.l
  0279CA  jsr      $7c58.l                    ; desliga_planos
  0279D0  jsr      $3998.l                    ; limpa_sprites
  0279D6  clr.w    $5930(a5)
  0279DA  clr.w    $5932(a5)
  0279DE  clr.w    $5934(a5)
  0279E2  clr.l    $5c2(a5)
  0279E6  clr.l    $5c6(a5)
  0279EA  clr.l    $5ca(a5)
  0279EE  clr.l    $5ce(a5)
  0279F2  andi.b   #$fd, $278a(a5)
  0279F8  clr.w    $5936(a5)
  0279FC  clr.b    $284d(a5)
  027A00  clr.b    $285e(a5)
  027A04  move.w   #$2000, d0
  027A08  lea.l    $29d4a(pc), a0
  027A0C  nop      
  027A0E  jsr      $3434.l                    ; spawn_object
  027A14  move.l   a4, $84(a1)
  027A18  movea.l  a1, a2
  027A1A  move.w   #$2100, d0
  027A1E  lea.l    $29d48(pc), a0
  027A22  nop      
  027A24  move.l   a4, $84(a1)
  027A28  jsr      $3434.l                    ; spawn_object
  027A2E  lea.l    $284a(a5), a3
  027A32  btst.b   #$0, $27f2(a5)
  027A38  bne.b    $27a3e
  027A3A  lea.l    $285b(a5), a3
loc_027A3E:
  027A3E  move.l   a1, $8c(a2)
  027A42  move.l   a2, $8c(a1)
  027A46  move.l   a3, $c6(a1)
  027A4A  move.l   a3, $88(a4)
  027A4E  move.l   #$27a56, $500(a5)
        ; ...
loc_029B1C:
  029B1C  cmpi.b   #$7, $2849(a5)
  029B22  beq.w    $279b8
  029B26  bsr.w    $2da20                     ; times_vencidos_conta
  029B2A  cmpi.w   #$6, d0
  029B2E  bge.b    $29b48
  029B30  move.w   #$10, d0
  029B34  jsr      $7a98.w                    ; play_sound
  029B38  movem.l  d0-d1/a0, -(a7)
  029B3C  move.w   #$23, d0
  029B40  jsr      $7a6e.w                    ; play_music
  029B44  movem.l  (a7)+, d0-d1/a0
loc_029B48:
  029B48  clr.b    $2784(a5)
  029B4C  ori.b    #$10, $6be6(a5)
  029B52  clr.l    $5c2(a5)
  029B56  clr.l    $5c6(a5)
  029B5A  clr.l    $5ca(a5)
  029B5E  clr.l    $5ce(a5)
  029B62  clr.l    $5d2(a5)
  029B66  clr.l    $5d6(a5)
  029B6A  clr.b    $284d(a5)
  029B6E  clr.b    $285e(a5)
  029B72  move.w   #$2000, d0
  029B76  lea.l    $29c56(pc), a0
  029B7A  bsr.w    $2736a                     ; obj_cria_com_prioridade
  029B7E  movea.l  a1, a2
  029B80  move.w   #$2100, d0
  029B84  lea.l    $29d48(pc), a0
  029B88  bsr.w    $27366                     ; obj_cria
  029B8C  lea.l    $284a(a5), a3
  029B90  btst.b   #$0, $27f2(a5)
  029B96  bne.b    $29b9c
  029B98  lea.l    $285b(a5), a3
loc_029B9C:
  029B9C  move.l   a1, $8c(a2)
  029BA0  move.l   a2, $8c(a1)
  029BA4  move.l   a3, $c6(a1)
  029BA8  move.l   a3, $88(a4)
  029BAC  move.l   #$29bb4, $500(a5)
  029BB4  btst.b   #$7, $6be6(a5)
  029BBA  bne.b    $29bbe
  029BBC  rts      
loc_029BBE:
  029BBE  clr.b    $284d(a5)
  029BC2  clr.b    $285e(a5)
  029BC6  ori.b    #$1, $3644(a5)
  029BCC  lea.l    $29d76(pc), a0
  029BD0  nop      
  029BD2  bsr.w    $27366                     ; obj_cria
  029BD6  move.b   #$80, $3544(a5)
  029BDC  move.l   $88(a4), $88(a1)
  029BE2  move.l   #$29bea, $500(a5)
  029BEA  btst.b   #$1, $5cf(a5)
  029BF0  bne.b    $29bf4
  029BF2  rts      
loc_029BF4:
  029BF4  andi.b   #$7f, $3544(a5)
  029BFA  andi.b   #$7f, $3644(a5)
  029C00  ori.b    #$1, $3144(a5)
  029C06  ori.b    #$1, $3244(a5)
  029C0C  move.l   #$29c16, $500(a5)
  029C14  rts      

; ----------------------------------------------------------------------
sel_monta:   ; $027676
  027676  btst.b   #$0, $5ce(a5)
  02767C  bne.b    $27680
  02767E  rts      
loc_027680:
  027680  lea.l    $e2742.l, a2
  027686  moveq    #$0, d0
  027688  move.w   #$ffe0, d1
  02768C  move.w   #$0, d2
  027690  moveq    #$f, d3
  027692  moveq    #$b, d4
  027694  move.w   #$f40, d5
  027698  bsr.w    $27338                     ; camada_cria
  02769C  lea.l    $e2a42.l, a2
  0276A2  moveq    #$1, d0
  0276A4  move.w   #$fff0, d1
  0276A8  move.w   #$0, d2
  0276AC  moveq    #$11, d3
  0276AE  moveq    #$b, d4
  0276B0  move.w   #$1440, d5
  0276B4  bsr.w    $27338                     ; camada_cria
  0276B8  lea.l    $e1f62.l, a2
  0276BE  moveq    #$4, d0
  0276C0  moveq    #$0, d1
  0276C2  moveq    #$0, d2
  0276C4  moveq    #$13, d3
  0276C6  moveq    #$d, d4
  0276C8  move.w   #$40, d5
  0276CC  bsr.w    $27338                     ; camada_cria
  0276D0  lea.l    $e1a62.l, a2
  0276D6  moveq    #$5, d0
  0276D8  moveq    #$0, d1
  0276DA  moveq    #$0, d2
  0276DC  moveq    #$13, d3
  0276DE  moveq    #$f, d4
  0276E0  move.w   #$540, d5
  0276E4  bsr.w    $27338                     ; camada_cria
  0276E8  lea.l    $e1a62.l, a2
  0276EE  moveq    #$6, d0
  0276F0  moveq    #$0, d1
  0276F2  move.w   #$100, d2
  0276F6  moveq    #$13, d3
  0276F8  moveq    #$f, d4
  0276FA  move.w   #$a40, d5
  0276FE  bsr.w    $27338                     ; camada_cria
  027702  lea.l    $280da(pc), a0
  027706  nop      
  027708  bsr.w    $27366                     ; obj_cria
  02770C  lea.l    $b3c2a.l, a0
  027712  clr.w    $592e(a5)
  027716  jsr      $4ff4.l                    ; paletas_soma_brilho
  02771C  clr.w    $5936(a5)
  027720  move.w   #$2000, d0
  027724  lea.l    $2833c(pc), a0
  027728  jsr      $3434.l                    ; spawn_object
  02772E  move.l   a4, $84(a1)
  027732  move.b   #$0, $170(a1)
  027738  lea.l    $284e(a5), a0
  02773C  move.l   a0, $c6(a1)
  027740  lea.l    (a1), a2
  027742  move.w   #$2000, d0
  027746  lea.l    $2833c(pc), a0
  02774A  jsr      $3434.l                    ; spawn_object
  027750  move.l   a4, $84(a1)
  027754  move.b   #$1, $170(a1)
  02775A  lea.l    $285f(a5), a0
  02775E  move.l   a0, $c6(a1)
  027762  move.l   a2, $8c(a1)
  027766  move.l   a1, $8c(a2)
  02776A  move.l   #$277a2, $500(a5)
  027772  move.w   #$30, $d2(a4)              ; o.acao_a
  027778  move.w   #$3c, $d4(a4)              ; o.acao_b
  02777E  move.b   #$2, $d6(a4)               ; o.acao_c
  027784  tst.b    $10fd82.l
  02778A  beq.b    $277a0
  02778C  lea.l    $b3cec.l, a0
  027792  jsr      $72d8.l                    ; texto_8x8
  027798  move.w   $d2(a4), d1                ; o.acao_a
  02779C  bsr.w    $2d808                     ; tempo_desenha
loc_0277A0:
  0277A0  rts      

; ----------------------------------------------------------------------
sel_comeca_a_contar:   ; $0277A2
  0277A2  clr.b    $d1(a4)                    ; o.cont_flags
  0277A6  clr.b    $3184(a5)
  0277AA  move.l   #$277b2, $500(a5)

; ----------------------------------------------------------------------
sel_conta_tempo:   ; $0277B2
  0277B2  tst.b    $10fd82.l
  0277B8  beq.w    $277f0                     ; sel_espera_os_dois_lados
  0277BC  subq.w   #$1, $d4(a4)               ; o.acao_b
  0277C0  bpl.w    $277e6
  0277C4  move.w   #$3c, $d4(a4)              ; o.acao_b
  0277CA  move.w   $d2(a4), d0                ; o.acao_a
  0277CE  moveq    #$2, d1
  0277D0  lsr.w    #$1, d1
  0277D2  sbcd.b   d1, d0
  0277D4  bcc.b    $277e2
  0277D6  move.w   #$ffff, d0
  0277DA  move.l   #$277f0, $500(a5)
loc_0277E2:
  0277E2  move.w   d0, $d2(a4)                ; o.acao_a
loc_0277E6:
  0277E6  move.w   $d2(a4), d1                ; o.acao_a
  0277EA  bmi.b    $277f0                     ; sel_espera_os_dois_lados
  0277EC  bsr.w    $2d808                     ; tempo_desenha

; ----------------------------------------------------------------------
sel_espera_os_dois_lados:   ; $0277F0
  0277F0  tst.b    $d6(a4)                    ; o.acao_c
  0277F4  beq.b    $277f8
  0277F6  rts      
loc_0277F8:
  0277F8  move.w   #$1e, $d2(a4)              ; o.acao_a
  0277FE  move.l   #$27806, $500(a5)

; ----------------------------------------------------------------------
sel_saida_pausa_30:   ; $027806
  027806  subq.w   #$1, $d2(a4)               ; o.acao_a
  02780A  bmi.b    $2780e
  02780C  rts      
loc_02780E:
  02780E  lea.l    $281ec(pc), a0
  027812  nop      
  027814  bsr.w    $27366                     ; obj_cria
  027818  lea.l    $28242(pc), a0
  02781C  nop      
  02781E  bsr.w    $27366                     ; obj_cria
  027822  lea.l    $2825c(pc), a0
  027826  nop      
  027828  bsr.w    $27366                     ; obj_cria
  02782C  lea.l    $28276(pc), a0
  027830  nop      
  027832  bsr.w    $27366                     ; obj_cria
  027836  ori.b    #$1, $3144(a5)
  02783C  ori.b    #$1, $3244(a5)
  027842  ori.b    #$1, $3344(a5)
  027848  lea.l    $b3c2a.l, a0
  02784E  move.w   #$3f, $592e(a5)
  027854  jsr      $4ff4.l                    ; paletas_soma_brilho
  02785A  move.w   #$2, $d2(a4)               ; o.acao_a
  027860  move.l   #$27868, $500(a5)

; ----------------------------------------------------------------------
sel_saida_grade_branca:   ; $027868
  027868  subi.w   #$1, $d2(a4)               ; o.acao_a
  02786E  bmi.b    $27872
  027870  rts      
loc_027872:
  027872  move.b   #$1, $3144(a5)
  027878  move.b   #$1, $3244(a5)
  02787E  move.b   #$1, $3344(a5)
  027884  lea.l    $b3c2a.l, a0
  02788A  move.w   #$ffc1, $592e(a5)
  027890  jsr      $4ff4.l                    ; paletas_soma_brilho
  027896  move.w   #$2, $d2(a4)               ; o.acao_a
  02789C  move.l   #$278a4, $500(a5)

; ----------------------------------------------------------------------
sel_saida_grade_preta:   ; $0278A4
  0278A4  subi.w   #$1, $d2(a4)               ; o.acao_a
  0278AA  bmi.b    $278ae
  0278AC  rts      
loc_0278AE:
  0278AE  lea.l    $b3c2a.l, a0
  0278B4  clr.w    $592e(a5)
  0278B8  jsr      $4ff4.l                    ; paletas_soma_brilho
  0278BE  bset.b   #$2, $5ce(a5)
  0278C4  move.w   #$a, $d2(a4)               ; o.acao_a
  0278CA  move.l   #$278d2, $500(a5)

; ----------------------------------------------------------------------
sel_saida_grade_encolhe:   ; $0278D2
  0278D2  subq.w   #$1, $d2(a4)               ; o.acao_a
  0278D6  bmi.b    $278da
  0278D8  rts      
loc_0278DA:
  0278DA  move.b   #$1, $5ce(a5)
  0278E0  moveq    #$0, d0
  0278E2  move.w   #$7257, d0
  0278E6  moveq    #$5, d2
  0278E8  moveq    #$5, d3
  0278EA  jsr      $826ae.l                   ; texto_apaga
  0278F0  lea.l    $b4d78.l, a0
  0278F6  jsr      $72d8.l                    ; texto_8x8
  0278FC  lea.l    $5adc.l, a0
  027902  move.w   #$e500, d0
  027906  movem.l  d1-d3/a2, -(a7)
  02790A  jsr      $3434.l                    ; spawn_object
  027910  movem.l  (a7)+, d1-d3/a2
  027914  move.l   a4, $84(a1)
  027918  move.l   #$b3c30, $c2(a1)
  027920  move.w   #$b, $d2(a1)
  027926  move.w   #$3f, $d4(a1)
  02792C  clr.w    $d6(a1)
  027930  move.w   #$101, $d8(a1)
  027936  move.l   a1, $88(a4)
  02793A  move.l   #$27940, (a4)              ; -> sel_saida_escurece

; ----------------------------------------------------------------------
sel_saida_escurece:   ; $027940
  027940  movea.l  $88(a4), a0
  027944  cmpi.b   #$ff, $d8(a0)
  02794A  beq.b    $2794e
  02794C  rts      
loc_02794E:
  02794E  cmpi.b   #$5, $2849(a5)
  027954  beq.w    $2797a
  027958  btst.b   #$0, $2849(a5)
  02795E  beq.w    $2797a
  027962  move.b   #$8, $3185(a5)
  027968  move.b   #$1, $3184(a5)
  02796E  move.l   #$27984, $500(a5)
  027976  bra.w    $27984                     ; sel_fim
loc_02797A:
  02797A  move.l   #$27984, $500(a5)
  027982  rts      

; ----------------------------------------------------------------------
sel_fim:   ; $027984
  027984  clr.b    $284d(a5)
  027988  clr.b    $285e(a5)
  02798C  cmpi.b   #$7, $2849(a5)
  027992  beq.w    $27a68
  027996  move.l   #$29fd0, $500(a5)
  02799E  cmpi.b   #$3, $27f2(a5)
  0279A4  bge.b    $279ae
  0279A6  btst.b   #$2, $2788(a5)
  0279AC  beq.b    $279b6
loc_0279AE:
  0279AE  move.l   #$2affc, $500(a5)
loc_0279B6:
  0279B6  rts      
        ; ...
loc_027A68:
  027A68  movem.l  d0-d1/a0, -(a7)
  027A6C  move.w   #$e, d0
  027A70  jsr      $7a6e.w                    ; play_music
  027A74  movem.l  (a7)+, d0-d1/a0
  027A78  move.l   #$2b616, $500(a5)
  027A80  move.b   $27f2(a5), d0
  027A84  andi.w   #$3, d0
  027A88  add.w    d0, d0
  027A8A  add.w    d0, d0
  027A8C  lea.l    $2b7ac(pc), a0
  027A90  nop      
  027A92  adda.w   d0, a0
  027A94  movea.l  (a0), a0
  027A96  jmp      (a0)

; ----------------------------------------------------------------------
sel_fim_modo_7:   ; $027A56
  027A56  btst.b   #$7, $6be6(a5)
  027A5C  bne.b    $27a60
  027A5E  rts      
loc_027A60:
  027A60  clr.b    $284d(a5)
  027A64  clr.b    $285e(a5)
  027A68  movem.l  d0-d1/a0, -(a7)
  027A6C  move.w   #$e, d0
  027A70  jsr      $7a6e.w                    ; play_music
  027A74  movem.l  (a7)+, d0-d1/a0
  027A78  move.l   #$2b616, $500(a5)
  027A80  move.b   $27f2(a5), d0
  027A84  andi.w   #$3, d0
  027A88  add.w    d0, d0
  027A8A  add.w    d0, d0
  027A8C  lea.l    $2b7ac(pc), a0
  027A90  nop      
  027A92  adda.w   d0, a0
  027A94  movea.l  (a0), a0
  027A96  jmp      (a0)

; ----------------------------------------------------------------------
letras_kof_inicio:   ; $0280DA
  0280DA  ori.b    #$40, $3644(a5)
  0280E0  ori.b    #$40, $3744(a5)
  0280E6  move.l   #$280ec, (a4)              ; -> letras_kof_rolam

; ----------------------------------------------------------------------
letras_kof_rolam:   ; $0280EC
  0280EC  move.w   #$2, $d2(a4)               ; o.acao_a
  0280F2  move.l   #$280f8, (a4)              ; -> letras_kof_espera_2

; ----------------------------------------------------------------------
letras_kof_espera_2:   ; $0280F8
  0280F8  subi.w   #$1, $d2(a4)               ; o.acao_a
  0280FE  bmi.b    $28102
  028100  rts      
loc_028102:
  028102  move.w   #$2, $d2(a4)               ; o.acao_a
  028108  addi.w   #$1, $35d0(a5)
  02810E  addi.w   #$1, $36d0(a5)
  028114  bra.b    $280ec                     ; letras_kof_rolam

; ----------------------------------------------------------------------
grade_sai_parte_f5:   ; $0281EC
  0281EC  move.w   #$f5, $72(a4)              ; o.acao
  0281F2  move.w   #$a0, $18(a4)              ; o.x
  0281F8  move.w   #$6d, $1c(a4)
  0281FE  move.l   #$28204, (a4)              ; -> grade_sai_espera

; ----------------------------------------------------------------------
grade_sai_espera:   ; $028204
  028204  btst.b   #$2, $5ce(a5)
  02820A  beq.w    $2732e                     ; obj_mostra_sprite
  02820E  move.l   #$28216, (a4)              ; -> grade_sai_encolhe
  028214  bra.b    $28232
        ; ...
loc_028232:
  028232  btst.b   #$3, $5ce(a5)
  028238  beq.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
grade_sai_encolhe:   ; $028216
  028216  subi.w   #$2010, $2e(a4)
  02821C  cmpi.b   #$ff, $2e(a4)
  028222  bne.b    $28232
  028224  clr.w    $2e(a4)
  028228  move.l   #$2823c, (a4)              ; -> grade_sai_fim
  02822E  bra.w    $2732e                     ; obj_mostra_sprite
loc_028232:
  028232  btst.b   #$3, $5ce(a5)
  028238  beq.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
grade_sai_fim:   ; $02823C
  02823C  jmp      $34a8.l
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
grade_sai_parte_f4:   ; $028242
  028242  move.w   #$f4, $72(a4)              ; o.acao
  028248  move.w   #$a0, $18(a4)              ; o.x
  02824E  move.w   #$6d, $1c(a4)
  028254  move.l   #$28204, (a4)              ; -> grade_sai_espera
  02825A  bra.b    $28204                     ; grade_sai_espera

; ----------------------------------------------------------------------
grade_sai_parte_f6:   ; $02825C
  02825C  move.w   #$f6, $72(a4)              ; o.acao
  028262  move.w   #$a0, $18(a4)              ; o.x
  028268  move.w   #$6d, $1c(a4)
  02826E  move.l   #$28204, (a4)              ; -> grade_sai_espera
  028274  bra.b    $28204                     ; grade_sai_espera

; ----------------------------------------------------------------------
grade_sai_parte_f7:   ; $028276
  028276  move.w   #$f7, $72(a4)              ; o.acao
  02827C  move.w   #$a0, $18(a4)              ; o.x
  028282  move.w   #$69, $1c(a4)
  028288  move.l   #$28204, (a4)              ; -> grade_sai_espera
  02828E  bra.w    $28204                     ; grade_sai_espera

; ----------------------------------------------------------------------
paleta_transicao_cria:   ; $028304
  028304  andi.b   #$df, $278a(a5)
  02830A  lea.l    $5964.l, a0
  028310  move.w   #$e500, d0
  028314  jsr      $3434.l                    ; spawn_object
  02831A  move.l   a2, $a(a1)
  02831E  move.l   a3, $e(a1)
  028322  move.w   d1, $1a(a1)
  028326  move.w   d1, $1c(a1)
  02832A  move.w   d1, $1e(a1)
  02832E  move.b   #$1, $20(a1)
  028334  move.b   #$1f, $21(a1)
  02833A  rts      

; ----------------------------------------------------------------------
cursor_inicio:   ; $02833C
  02833C  moveq    #$0, d0
  02833E  move.w   d0, $d2(a4)                ; o.acao_a
  028342  move.b   $170(a4), d0               ; o.cpu
  028346  movea.l  $84(a4), a3                ; o.pai
  02834A  move.w   #$ffff, $2e(a4)
  028350  move.w   #$28, $70(a4)              ; o.char_id
  028356  move.w   #$ffff, $2c(a4)            ; o.camada
  02835C  clr.b    $d1(a4)                    ; o.cont_flags
  028360  clr.w    $168(a4)
  028364  move.b   #$3e, $3a(a4)
  02836A  clr.w    $164(a4)
  02836E  move.l   #$10da47, $c2(a4)          ; o.acao_e
  028376  lea.l    $284a(a5), a0
  02837A  move.w   #$7097, d2
  02837E  clr.w    $72(a4)                    ; o.acao
  028382  tst.b    d0
  028384  beq.b    $283a8
  028386  move.b   #$3f, $3a(a4)
  02838C  move.w   #$8, $164(a4)
  028392  move.w   #$1, $72(a4)               ; o.acao
  028398  move.l   #$10da5f, $c2(a4)          ; o.acao_e
  0283A0  lea.l    $285b(a5), a0
  0283A4  move.w   #$7397, d2
loc_0283A8:
  0283A8  move.w   #$e20, $ae(a4)
  0283AE  move.b   $3a(a4), $b1(a4)
  0283B4  move.w   #$ffff, $b2(a4)            ; o.atacante
  0283BA  movem.l  d2/a0, -(a7)
  0283BE  lea.l    $ae(a4), a0
  0283C2  jsr      $4d50.l                    ; paletas_carrega_lista
  0283C8  movem.l  (a7)+, d2/a0
  0283CC  move.l   a0, $c6(a4)
  0283D0  move.w   d2, $50(a4)                ; o.vel_x
  0283D4  move.b   $170(a4), d0               ; o.cpu
  0283D8  btst.l   d0, $27f2(a5)
  0283DC  beq.w    $292f6                     ; cpu_inicio
  0283E0  move.b   $170(a4), d0               ; o.cpu
  0283E4  move.b   d0, d1
  0283E6  addq.b   #$2, d0
  0283E8  btst.l   d0, $6be7(a5)
  0283EC  bne.w    $28a24                     ; cursor_ja_escolhido
  0283F0  bclr.b   d1, $6be6(a5)
  0283F4  bclr.b   d0, $6be6(a5)
  0283F8  clr.b    $1(a0)
  0283FC  clr.b    (a0)
  0283FE  clr.b    $3(a0)
  028402  move.b   #$ff, $4(a0)
  028408  move.b   #$ff, $5(a0)
  02840E  move.b   #$ff, $6(a0)
  028414  clr.b    $7(a0)
  028418  clr.b    $8(a0)
  02841C  clr.b    $9(a0)
  028420  clr.b    $10(a0)
  028424  lea.l    $28fda(pc), a0
  028428  nop      
  02842A  bsr.w    $27366                     ; obj_cria
  02842E  move.b   $170(a4), $170(a1)         ; o.cpu
  028434  move.l   #$2843a, (a4)              ; -> cursor_cria_modo

; ----------------------------------------------------------------------
cursor_cria_modo:   ; $02843A
  02843A  btst.b   #$1, $cf(a4)
  028440  bne.b    $28444
  028442  rts      
loc_028444:
  028444  lea.l    $290be(pc), a0
  028448  nop      
  02844A  bsr.w    $27366                     ; obj_cria
  02844E  move.b   $170(a4), $170(a1)         ; o.cpu
  028454  move.l   $c6(a4), $c6(a1)
  02845A  move.l   #$28460, (a4)              ; -> cursor_cria_retratos

; ----------------------------------------------------------------------
cursor_cria_retratos:   ; $028460
  028460  bclr.b   #$0, $ce(a4)
  028466  bne.b    $2846a
  028468  rts      
loc_02846A:
  02846A  lea.l    $28d1e(pc), a0
  02846E  nop      
  028470  bsr.w    $27366                     ; obj_cria
  028474  move.b   $170(a4), $170(a1)         ; o.cpu
  02847A  move.l   $c6(a4), $c6(a1)
  028480  move.l   a1, $120(a4)               ; o.salvo_120
  028484  lea.l    $28ce6(pc), a0
  028488  nop      
  02848A  bsr.w    $27366                     ; obj_cria
  02848E  move.b   $170(a4), $170(a1)         ; o.cpu
  028494  move.l   $c6(a4), $c6(a1)
  02849A  move.l   a1, $124(a4)               ; o.timer_124
  02849E  lea.l    $28cb0(pc), a0
  0284A2  nop      
  0284A4  bsr.w    $27366                     ; obj_cria
  0284A8  move.b   $170(a4), $170(a1)         ; o.cpu
  0284AE  move.l   $c6(a4), $c6(a1)
  0284B4  move.l   a1, $128(a4)
  0284B8  move.l   #$284c0, (a4)              ; -> cursor_le_controle
  0284BE  rts      

; ----------------------------------------------------------------------
cursor_le_controle:   ; $0284C0
  0284C0  moveq    #$0, d2
  0284C2  move.b   $10fd97.l, d2
  0284C8  tst.b    $170(a4)                   ; o.cpu
  0284CC  beq.b    $284d4
  0284CE  move.b   $10fd9d.l, d2
loc_0284D4:
  0284D4  movea.l  $84(a4), a3                ; o.pai
  0284D8  tst.w    $d2(a3)
  0284DC  bpl.b    $284e2
  0284DE  move.b   #$10, d2
loc_0284E2:
  0284E2  move.b   $170(a4), d4               ; o.cpu
  0284E6  addi.b   #$4, d4
  0284EA  btst.l   d4, $6be7(a5)
  0284EE  bne.w    $2855c
  0284F2  btst.b   #$4, d2
  0284F6  beq.w    $2851a
  0284FA  bset.b   d4, $6be7(a5)
  0284FE  movem.l  d0-d1/a0, -(a7)
  028502  move.w   #$1d, d0
  028506  jsr      $7a98.w                    ; play_sound
  02850A  movem.l  (a7)+, d0-d1/a0
  02850E  movea.l  $c6(a4), a0
  028512  move.b   $d7(a4), $2(a0)
  028518  rts      
loc_02851A:
  02851A  andi.b   #$f, d2
  02851E  tst.b    d2
  028520  beq.b    $2855a
  028522  movem.l  d0-d1/a0, -(a7)
  028526  move.w   #$1c, d0
  02852A  jsr      $7a98.w                    ; play_sound
  02852E  movem.l  (a7)+, d0-d1/a0
  028532  move.b   $ce(a4), d0
  028536  andi.b   #$6, d0
  02853A  bne.b    $2855a
  02853C  tst.w    $d6(a4)                    ; o.acao_c
  028540  beq.b    $2854e
  028542  clr.w    $d6(a4)                    ; o.acao_c
  028546  bset.b   #$2, $ce(a4)
  02854C  bra.b    $2855a
loc_02854E:
  02854E  move.w   #$1, $d6(a4)               ; o.acao_c
  028554  bset.b   #$1, $ce(a4)
loc_02855A:
  02855A  rts      
loc_02855C:
  02855C  btst.b   #$3, $ce(a4)
  028562  bne.b    $28566
  028564  rts      
loc_028566:
  028566  bclr.b   #$6, $ce(a4)
  02856C  move.b   d2, d3
  02856E  andi.b   #$f0, d3
  028572  tst.b    d3
  028574  bne.w    $28700
loc_028578:
  028578  move.b   d2, d7
  02857A  andi.b   #$f, d7
  02857E  tst.b    d7
  028580  beq.b    $28592
  028582  movem.l  d0-d1/a0, -(a7)
  028586  move.w   #$1c, d0
  02858A  jsr      $7a98.w                    ; play_sound
  02858E  movem.l  (a7)+, d0-d1/a0
loc_028592:
  028592  move.w   $164(a4), d0
  028596  btst.b   #$1, d2
  02859A  beq.b    $285ca
  02859C  addi.w   #$1, $168(a4)
  0285A2  cmpi.w   #$3, $168(a4)
  0285A8  ble.w    $285ca
  0285AC  cmpi.w   #$5, $168(a4)
  0285B2  bge.b    $285c6
  0285B4  cmpi.w   #$2, $164(a4)
  0285BA  ble.b    $285c6
  0285BC  cmpi.w   #$6, $164(a4)
  0285C2  bge.b    $285c6
  0285C4  bra.b    $285ca
loc_0285C6:
  0285C6  clr.w    $168(a4)
loc_0285CA:
  0285CA  btst.b   #$0, d2
  0285CE  beq.b    $285f8
  0285D0  subi.w   #$1, $168(a4)
  0285D6  tst.w    $168(a4)
  0285DA  bpl.b    $285f8
  0285DC  move.w   #$3, $168(a4)
  0285E2  cmpi.w   #$2, $164(a4)
  0285E8  ble.b    $285f8
  0285EA  cmpi.w   #$6, $164(a4)
  0285F0  bge.b    $285f8
  0285F2  move.w   #$4, $168(a4)
loc_0285F8:
  0285F8  btst.b   #$3, d2
  0285FC  beq.b    $28626
  0285FE  addi.w   #$1, $164(a4)
  028604  cmpi.w   #$4, $168(a4)
  02860A  beq.b    $28618
  02860C  cmpi.w   #$8, $164(a4)
  028612  ble.b    $28626
  028614  clr.w    $164(a4)
loc_028618:
  028618  cmpi.w   #$5, $164(a4)
  02861E  ble.b    $28626
  028620  move.w   #$3, $164(a4)
loc_028626:
  028626  btst.b   #$2, d2
  02862A  beq.b    $28656
  02862C  subi.w   #$1, $164(a4)
  028632  cmpi.w   #$4, $168(a4)
  028638  beq.b    $28648
  02863A  cmpi.w   #$0, $164(a4)
  028640  bge.b    $28656
  028642  move.w   #$8, $164(a4)
loc_028648:
  028648  cmpi.w   #$3, $164(a4)
  02864E  bge.b    $28656
  028650  move.w   #$5, $164(a4)
loc_028656:
  028656  bsr.w    $286e4                     ; grade_lutador_sob_o_cursor
  02865A  move.w   $ca(a4), $e0(a4)           ; o.est0
  028660  movea.l  $c6(a4), a0
  028664  cmpi.w   #$26, d0
  028668  bne.b    $28684
  02866A  cmpi.b   #$7, $2849(a5)
  028670  beq.w    $28578
  028674  cmpi.b   #$6, $2849(a5)
  02867A  beq.w    $28578
  02867E  bset.b   #$6, $ce(a4)
loc_028684:
  028684  cmp.b    $4(a0), d0
  028688  beq.w    $28578
  02868C  cmp.b    $5(a0), d0
  028690  beq.w    $28578
  028694  move.w   d0, d1
  028696  lsl.w    #$1, d1
  028698  lea.l    $b404e.l, a0
  02869E  tst.b    $170(a4)                   ; o.cpu
  0286A2  beq.b    $286aa
  0286A4  lea.l    $b424a.l, a0
loc_0286AA:
  0286AA  move.w   (a0, d1.w), d1
  0286AE  adda.w   d1, a0
  0286B0  lea.l    $52(a4), a1
  0286B4  moveq    #$a, d7
loc_0286B6:
  0286B6  move.b   (a0)+, (a1)+
  0286B8  dbra     d7, $286b6
  0286BC  add.w    d0, d0
  0286BE  lea.l    $b44c0.l, a0
  0286C4  move.w   (a0, d0.w), $18(a4)        ; o.x
  0286CA  lea.l    $b450e.l, a0
  0286D0  move.w   (a0, d0.w), $1c(a4)
  0286D6  lea.l    $50(a4), a0                ; o.vel_x
  0286DA  jsr      $72d8.l                    ; texto_8x8
  0286E0  bra.w    $2732e                     ; obj_mostra_sprite
        ; ...
loc_028700:
  028700  movem.l  d0-d1/a0, -(a7)
  028704  move.w   #$1d, d0
  028708  jsr      $7a98.w                    ; play_sound
  02870C  movem.l  (a7)+, d0-d1/a0
  028710  lea.l    $b4452.l, a0
  028716  move.w   $168(a4), d0
  02871A  lsl.w    #$2, d0
  02871C  movea.l  (a0, d0.w), a0
  028720  move.w   $164(a4), d0
  028724  add.w    d0, d0
  028726  move.w   (a0, d0.w), d0
  02872A  move.w   d0, $e0(a4)                ; o.est0
  02872E  cmpi.w   #$26, $e0(a4)              ; o.est0
  028734  beq.w    $2897c
  028738  movea.l  $c6(a4), a0
  02873C  moveq    #$0, d0
  02873E  moveq    #$0, d1
  028740  move.b   $3(a0), d0
  028744  move.b   $e1(a4), d1                ; o.est1
  028748  cmp.b    $4(a0), d1
  02874C  bne.b    $28750
  02874E  rts      
loc_028750:
  028750  cmp.b    $5(a0), d1
  028754  bne.b    $28758
  028756  rts      
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; cor_evita_repetida
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> cursor_pisca
        ; ...
loc_02897C:
  02897C  movea.l  $c6(a4), a0
  028980  moveq    #$0, d0
  028982  moveq    #$0, d1
  028984  move.b   $3(a0), d0
  028988  move.b   d0, d1
  02898A  addi.b   #$2, d1
  02898E  move.b   d1, (a0)
  028990  move.b   $170(a4), d0               ; o.cpu
  028994  bset.b   d0, $6be6(a5)
  028998  bset.b   #$7, $ce(a4)
  02899E  move.b   d3, $174(a4)
  0289A2  move.w   #$1e, $d2(a4)              ; o.acao_a
  0289A8  move.l   #$289ae, (a4)              ; -> sorteio_espera_30
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; cor_evita_repetida
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> cursor_parado

; ----------------------------------------------------------------------
grade_lutador_sob_o_cursor:   ; $0286E4
  0286E4  lea.l    $b4452.l, a0
  0286EA  move.w   $168(a4), d0
  0286EE  lsl.w    #$2, d0
  0286F0  movea.l  (a0, d0.w), a0
  0286F4  move.w   $164(a4), d0
  0286F8  add.w    d0, d0
  0286FA  move.w   (a0, d0.w), d0
  0286FE  rts      

; ----------------------------------------------------------------------
cursor_pisca:   ; $028878
  028878  lea.l    $ae(a4), a0
  02887C  clr.w    $592e(a5)
  028880  bset.b   #$0, $cf(a4)
  028886  bne.b    $2889a
  028888  subi.w   #$1, $d2(a4)               ; o.acao_a
  02888E  bmi.w    $288ae
  028892  move.w   #$ffc1, $592e(a5)
  028898  bra.b    $288a4
loc_02889A:
  02889A  bclr.b   #$0, $cf(a4)
  0288A0  clr.w    $592e(a5)
loc_0288A4:
  0288A4  jsr      $4ff4.l                    ; paletas_soma_brilho
  0288AA  bra.w    $2732e                     ; obj_mostra_sprite
loc_0288AE:
  0288AE  move.l   $36(a4), (a4)
  0288B2  movea.l  $c6(a4), a0
  0288B6  moveq    #$10, d0
  0288B8  cmpi.b   #$2, $3(a0)
  0288BE  blt.b    $288c2
  0288C0  lsl.b    #$1, d0
loc_0288C2:
  0288C2  or.b     d0, $ce(a4)
  0288C6  cmpi.b   #$3, $3(a0)
  0288CC  bge.w    $28b2c                     ; cursor_terminou
loc_0288D0:
  0288D0  addi.w   #$1, $164(a4)
  0288D6  cmpi.w   #$4, $168(a4)
  0288DC  beq.b    $288ea
  0288DE  cmpi.w   #$8, $164(a4)
  0288E4  ble.b    $288f8
  0288E6  clr.w    $164(a4)
loc_0288EA:
  0288EA  cmpi.w   #$5, $164(a4)
  0288F0  ble.b    $288f8
  0288F2  move.w   #$3, $164(a4)
loc_0288F8:
  0288F8  bsr.w    $286e4                     ; grade_lutador_sob_o_cursor
  0288FC  movea.l  $c6(a4), a0
  028900  cmp.b    $4(a0), d0
  028904  beq.b    $288d0
  028906  cmp.b    $5(a0), d0
  02890A  beq.b    $288d0
  02890C  add.w    d0, d0
  02890E  lea.l    $b44c0.l, a0
  028914  move.w   (a0, d0.w), $18(a4)        ; o.x
  02891A  lea.l    $b450e.l, a0
  028920  move.w   (a0, d0.w), $1c(a4)
  028926  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
cor_evita_repetida:   ; $02892A
  02892A  cmpi.b   #$15, $4(a0, d0.w)
  028930  beq.b    $2894e
  028932  cmpi.b   #$16, $4(a0, d0.w)
  028938  beq.b    $2894e
  02893A  cmpi.b   #$17, $4(a0, d0.w)
  028940  beq.b    $2894e
  028942  cmpi.b   #$24, $4(a0, d0.w)
  028948  beq.b    $2894e
  02894A  bra.w    $2896e
loc_02894E:
  02894E  moveq    #$0, d2
  028950  btst.l   d0, $10(a0)
  028954  beq.b    $2895a
  028956  move.b   #$ff, d2
loc_02895A:
  02895A  moveq    #$0, d3
  02895C  btst.l   d7, $10(a1)
  028960  beq.b    $28966
  028962  move.b   #$ff, d3
loc_028966:
  028966  eor.b    d3, d2
  028968  tst.b    d2
  02896A  beq.b    $2896e
  02896C  rts      
loc_02896E:
  02896E  addi.b   #$1, d4
  028972  andi.b   #$3, d4
  028976  move.b   d4, $7(a0, d0.w)
  02897A  rts      

; ----------------------------------------------------------------------
sorteio_espera_30:   ; $0289AE
  0289AE  subi.w   #$1, $d2(a4)               ; o.acao_a
  0289B4  bmi.b    $289b8                     ; sorteio_escolhe_um
  0289B6  rts      

; ----------------------------------------------------------------------
sorteio_escolhe_um:   ; $0289B8
  0289B8  movea.l  $c6(a4), a0
  0289BC  moveq    #$0, d0
  0289BE  moveq    #$0, d1
  0289C0  move.b   $3(a0), d0
  0289C4  move.w   d0, d2
  0289C6  lsl.b    #$2, d2
  0289C8  lea.l    $120(a4), a1               ; o.salvo_120
  0289CC  adda.w   d2, a1
  0289CE  movea.l  (a1), a1
  0289D0  move.b   $d8(a1), d1
loc_0289D4:
  0289D4  cmp.b    $4(a0), d1
  0289D8  beq.b    $289e2
  0289DA  cmp.b    $5(a0), d1
  0289DE  beq.b    $289e2
  0289E0  bra.b    $289ee
loc_0289E2:
  0289E2  addq.b   #$1, d1
  0289E4  cmpi.b   #$26, d1
  0289E8  blt.b    $289d4
  0289EA  moveq    #$0, d1
  0289EC  bra.b    $289d4
loc_0289EE:
  0289EE  move.w   #$14, $d2(a4)              ; o.acao_a
  0289F4  move.l   #$28a12, (a4)              ; -> sorteio_espera_20
  0289FA  move.b   $174(a4), d3
  0289FE  movem.l  d0-d1/a0, -(a7)
  028A02  move.w   #$1d, d0
  028A06  jsr      $7a98.w                    ; play_sound
  028A0A  movem.l  (a7)+, d0-d1/a0
  028A0E  bra.w    $28758
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; cor_evita_repetida
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> cursor_parado
        ; ...
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; cor_evita_repetida
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> cursor_pisca

; ----------------------------------------------------------------------
sorteio_espera_20:   ; $028A12
  028A12  subi.w   #$1, $d2(a4)               ; o.acao_a
  028A18  bmi.b    $28a1c
  028A1A  rts      
loc_028A1C:
  028A1C  move.l   #$289b8, (a4)              ; -> sorteio_escolhe_um
  028A22  rts      

; ----------------------------------------------------------------------
cursor_ja_escolhido:   ; $028A24
  028A24  movea.l  $c6(a4), a0
  028A28  btst.b   #$0, $2849(a5)
  028A2E  beq.b    $28a4c
  028A30  cmpi.b   #$6, $2849(a5)
  028A36  beq.b    $28a4c
  028A38  cmpi.b   #$7, $2849(a5)
  028A3E  beq.w    $28a4c
  028A42  move.b   #$3, $3(a0)
  028A48  bra.w    $28b2c                     ; cursor_terminou
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; cor_evita_repetida
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> cursor_parado

; ----------------------------------------------------------------------
cursor_parado:   ; $028B2A
  028B2A  rts      

; ----------------------------------------------------------------------
cursor_terminou:   ; $028B2C
  028B2C  lea.l    $b4446.l, a1
  028B32  lea.l    $50(a4), a0                ; o.vel_x
  028B36  move.l   (a1), $2(a0)
  028B3A  move.l   $4(a1), $6(a0)
  028B40  move.l   $8(a1), $a(a0)
  028B46  jsr      $72d8.l                    ; texto_8x8
  028B4C  move.b   $170(a4), d0               ; o.cpu
  028B50  addq.b   #$2, d0
  028B52  bset.b   d0, $6be7(a5)
  028B56  movea.l  $84(a4), a3                ; o.pai
  028B5A  subi.b   #$1, $d6(a3)
  028B60  movea.l  $c6(a4), a0
  028B64  move.b   #$0, $a(a0)
  028B6A  move.b   #$1, $b(a0)
  028B70  move.b   #$2, $c(a0)
  028B76  bsr.w    $28b82                     ; time_reconhece
  028B7A  move.l   #$28b80, (a4)              ; -> cursor_parado_2

; ----------------------------------------------------------------------
cursor_parado_2:   ; $028B80
  028B80  rts      

; ----------------------------------------------------------------------
time_reconhece:   ; $028B82
  028B82  lea.l    $28bf8(pc), a1
  028B86  nop      
  028B88  moveq    #$0, d1
loc_028B8A:
  028B8A  moveq    #$0, d5
  028B8C  move.b   (a1)+, d2
  028B8E  move.b   (a1)+, d3
  028B90  move.b   (a1)+, d4
  028B92  move.b   $4(a0), d0
  028B96  bsr.w    $28be6                     ; time_conta_se_pertence
  028B9A  move.b   $5(a0), d0
  028B9E  bsr.w    $28be6                     ; time_conta_se_pertence
  028BA2  move.b   $6(a0), d0
  028BA6  bsr.w    $28be6                     ; time_conta_se_pertence
  028BAA  cmpi.b   #$3, d5
  028BAE  beq.b    $28bca
  028BB0  addq.w   #$1, d1
  028BB2  cmpi.b   #$26, d1
  028BB6  ble.b    $28b8a
  028BB8  cmpi.b   #$2, (a0)
  028BBC  bge.b    $28bc2
  028BBE  move.b   #$1, (a0)
loc_028BC2:
  028BC2  move.b   #$e, $1(a0)
  028BC8  rts      
loc_028BCA:
  028BCA  cmpi.b   #$2, (a0)
  028BCE  bge.b    $28be0
  028BD0  move.b   #$0, (a0)
  028BD4  cmpi.b   #$e, $1(a0)
  028BDA  blt.b    $28be0
  028BDC  move.b   #$1, (a0)
loc_028BE0:
  028BE0  move.b   d1, $1(a0)
  028BE4  rts      

; ----------------------------------------------------------------------
time_conta_se_pertence:   ; $028BE6
  028BE6  cmp.b    d2, d0
  028BE8  beq.b    $28bf4
  028BEA  cmp.b    d3, d0
  028BEC  beq.b    $28bf4
  028BEE  cmp.b    d4, d0
  028BF0  beq.b    $28bf4
  028BF2  rts      
loc_028BF4:
  028BF4  addq.b   #$1, d5
  028BF6  rts      

; ----------------------------------------------------------------------
retrato_3_inicio:   ; $028CB0
  028CB0  btst.b   #$0, $2849(a5)
  028CB6  beq.b    $28cc2
  028CB8  cmpi.b   #$6, $2849(a5)
  028CBE  beq.b    $28cc2
  028CC0  bra.b    $28cc8
loc_028CC2:
  028CC2  jmp      $34a8.l
loc_028CC8:
  028CC8  move.b   #$2, $d2(a4)               ; o.acao_a
  028CCE  move.b   #$4c, d0
  028CD2  move.w   #$60, $18(a4)              ; o.x
  028CD8  tst.b    $170(a4)                   ; o.cpu
  028CDC  beq.b    $28d34
  028CDE  move.w   #$e0, $18(a4)              ; o.x
  028CE4  bra.b    $28d34
        ; ...
loc_028D34:
  028D34  move.w   #$c6, $1c(a4)
  028D3A  add.b    $170(a4), d0               ; o.cpu
  028D3E  move.b   d0, $3a(a4)
  028D42  move.w   $d2(a4), d0                ; o.acao_a
  028D46  move.l   #$28d4c, (a4)              ; -> retrato_segue_o_cursor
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
retrato_2_inicio:   ; $028CE6
  028CE6  btst.b   #$0, $2849(a5)
  028CEC  beq.b    $28cfa
  028CEE  cmpi.b   #$6, $2849(a5)
  028CF4  beq.b    $28cfa
  028CF6  bra.w    $28d00
loc_028CFA:
  028CFA  jmp      $34a8.l
loc_028D00:
  028D00  move.b   #$1, $d2(a4)               ; o.acao_a
  028D06  move.b   #$4a, d0
  028D0A  move.w   #$40, $18(a4)              ; o.x
  028D10  tst.b    $170(a4)                   ; o.cpu
  028D14  beq.b    $28d34
  028D16  move.w   #$100, $18(a4)             ; o.x
  028D1C  bra.b    $28d34
        ; ...
loc_028D34:
  028D34  move.w   #$c6, $1c(a4)
  028D3A  add.b    $170(a4), d0               ; o.cpu
  028D3E  move.b   d0, $3a(a4)
  028D42  move.w   $d2(a4), d0                ; o.acao_a
  028D46  move.l   #$28d4c, (a4)              ; -> retrato_segue_o_cursor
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
retrato_1_inicio:   ; $028D1E
  028D1E  move.b   #$48, d0
  028D22  move.w   #$20, $18(a4)              ; o.x
  028D28  tst.b    $170(a4)                   ; o.cpu
  028D2C  beq.b    $28d34
  028D2E  move.w   #$120, $18(a4)             ; o.x
loc_028D34:
  028D34  move.w   #$c6, $1c(a4)
  028D3A  add.b    $170(a4), d0               ; o.cpu
  028D3E  move.b   d0, $3a(a4)
  028D42  move.w   $d2(a4), d0                ; o.acao_a
  028D46  move.l   #$28d4c, (a4)              ; -> retrato_segue_o_cursor

; ----------------------------------------------------------------------
retrato_segue_o_cursor:   ; $028D4C
  028D4C  movea.l  $84(a4), a0                ; o.pai
  028D50  move.b   $ce(a0), d0
  028D54  andi.b   #$c0, d0
  028D58  tst.b    d0
  028D5A  bne.b    $28d6a
  028D5C  moveq    #$3, d0
  028D5E  add.b    $d2(a4), d0                ; o.acao_a
  028D62  btst.l   d0, $ce(a0)
  028D66  bne.b    $28d6a
  028D68  rts      
loc_028D6A:
  028D6A  movea.l  $c6(a4), a1
  028D6E  moveq    #$0, d0
  028D70  move.b   $d2(a4), d0                ; o.acao_a
  028D74  cmp.b    $3(a1), d0
  028D78  blt.w    $28ed0
  028D7C  move.w   $164(a0), d0
  028D80  move.w   $168(a0), d1
  028D84  lea.l    $b4452.l, a0
  028D8A  add.w    d0, d0
  028D8C  lsl.w    #$2, d1
  028D8E  movea.l  (a0, d1.w), a0
  028D92  move.w   (a0, d0.w), d0
  028D96  cmpi.b   #$26, d0
  028D9A  beq.w    $28e52
loc_028D9E:
  028D9E  moveq    #$0, d2
  028DA0  move.b   $170(a4), d2               ; o.cpu
  028DA4  cmpi.b   #$6, $2849(a5)
  028DAA  bne.b    $28db4
  028DAC  btst.l   d2, $27f2(a5)
  028DB0  bne.b    $28db4
  028DB2  bra.b    $28df6
loc_028DB4:
  028DB4  add.w    d2, d2
  028DB6  move.b   $10fdac.l, d1
  028DBC  btst.l   d2, d1
  028DBE  beq.b    $28df6
  028DC0  cmpi.b   #$15, d0
  028DC4  bne.b    $28dcc
  028DC6  move.b   #$26, d0
  028DCA  bra.b    $28df6
loc_028DCC:
  028DCC  cmpi.b   #$16, d0
  028DD0  bne.b    $28dd8
  028DD2  move.b   #$27, d0
  028DD6  bra.b    $28df6
loc_028DD8:
  028DD8  cmpi.b   #$17, d0
  028DDC  bne.b    $28de4
  028DDE  move.b   #$28, d0
  028DE2  bra.b    $28df6
loc_028DE4:
  028DE4  tst.b    $10fd82.l
  028DEA  bne.b    $28df6
  028DEC  cmpi.b   #$24, d0
  028DF0  bne.b    $28df6
  028DF2  move.b   #$29, d0
loc_028DF6:
  028DF6  bsr.w    $28dfe                     ; retrato_troca_lutador
  028DFA  bra.w    $2732e                     ; obj_mostra_sprite
        ; ...
loc_028E52:
  028E52  cmpi.b   #$2, $d9(a4)
  028E58  blt.b    $28e9c
  028E5A  movem.l  d0-d1/a0, -(a7)
  028E5E  move.w   #$1c, d0
  028E62  jsr      $7a98.w                    ; play_sound
  028E66  movem.l  (a7)+, d0-d1/a0
  028E6A  moveq    #$26, d1
  028E6C  bsr.w    $296a4                     ; sorteia_ate
  028E70  movea.l  $c6(a4), a0
  028E74  move.b   $3(a0), d1
loc_028E78:
  028E78  cmp.b    $4(a0), d0
  028E7C  beq.b    $28e90
  028E7E  cmp.b    $5(a0), d0
  028E82  beq.b    $28e90
  028E84  move.b   d0, $d8(a4)                ; o.acao_d
  028E88  clr.b    $d9(a4)
  028E8C  bra.w    $28d9e
loc_028E90:
  028E90  addq.w   #$1, d0
  028E92  cmpi.b   #$26, d0
  028E96  blt.b    $28e78
  028E98  moveq    #$0, d0
  028E9A  bra.b    $28e78
loc_028E9C:
  028E9C  movea.l  $c6(a4), a0
  028EA0  move.b   $3(a0), d1
  028EA4  addi.b   #$1, $d9(a4)
  028EAA  moveq    #$0, d0
  028EAC  move.b   $d8(a4), d0                ; o.acao_d
  028EB0  cmp.b    $4(a0), d0
  028EB4  beq.b    $28ec0
  028EB6  cmp.b    $5(a0), d0
  028EBA  beq.b    $28ec0
  028EBC  bra.w    $28d9e
loc_028EC0:
  028EC0  addq.w   #$1, d0
  028EC2  cmpi.b   #$26, d0
  028EC6  blt.w    $28d9e
  028ECA  moveq    #$0, d0
  028ECC  bra.w    $28d9e
loc_028ED0:
  028ED0  moveq    #$0, d1
  028ED2  movea.l  $84(a4), a0                ; o.pai
  028ED6  move.b   $10(a1), d1
  028EDA  move.w   d0, d2
  028EDC  move.b   $4(a1, d0.w), d0
  028EE0  btst.l   d2, d1
  028EE2  beq.b    $28f12
  028EE4  cmpi.b   #$15, d0
  028EE8  bne.b    $28ef0
  028EEA  move.b   #$26, d0
  028EEE  bra.b    $28f12
loc_028EF0:
  028EF0  cmpi.b   #$16, d0
  028EF4  bne.b    $28efc
  028EF6  move.b   #$27, d0
  028EFA  bra.b    $28f12
loc_028EFC:
  028EFC  cmpi.b   #$17, d0
  028F00  bne.b    $28f08
  028F02  move.b   #$28, d0
  028F06  bra.b    $28f12
loc_028F08:
  028F08  cmpi.b   #$24, d0
  028F0C  bne.b    $28f12
  028F0E  move.b   #$29, d0
loc_028F12:
  028F12  bsr.w    $28dfe                     ; retrato_troca_lutador
  028F16  move.w   $d6(a4), $ca(a4)           ; o.acao_c
  028F1C  move.b   $3a(a4), $cd(a4)
  028F22  move.w   #$ffff, $ce(a4)
  028F28  move.l   #$28f38, (a4)              ; -> retrato_pisca
  028F2E  move.w   #$c, $d2(a4)               ; o.acao_a
  028F34  clr.b    $d4(a4)                    ; o.acao_b

; ----------------------------------------------------------------------
retrato_troca_lutador:   ; $028DFE
  028DFE  move.w   d0, d1
  028E00  addi.w   #$dfa, d1
  028E04  addi.w   #$13, d0
  028E08  move.w   d0, $d4(a4)                ; o.acao_b
  028E0C  cmpi.b   #$39, d0
  028E10  bne.b    $28e18
  028E12  move.w   #$df1, d1
  028E16  bra.b    $28e3a
loc_028E18:
  028E18  cmpi.b   #$3a, d0
  028E1C  bne.b    $28e24
  028E1E  move.w   #$df2, d1
  028E22  bra.b    $28e3a
loc_028E24:
  028E24  cmpi.b   #$3b, d0
  028E28  bne.b    $28e30
  028E2A  move.w   #$df3, d1
  028E2E  bra.b    $28e3a
loc_028E30:
  028E30  cmpi.b   #$3c, d0
  028E34  bne.b    $28e3a
  028E36  move.w   #$df6, d1
loc_028E3A:
  028E3A  move.w   d1, $d6(a4)                ; o.acao_c
  028E3E  move.w   d0, $72(a4)                ; o.acao
  028E42  moveq    #$0, d2
  028E44  move.b   $3a(a4), d2
  028E48  moveq    #$0, d3
  028E4A  jsr      $4de0.l                    ; paletas_carrega_seguidas
  028E50  rts      

; ----------------------------------------------------------------------
retrato_pisca:   ; $028F38
  028F38  lea.l    $ca(a4), a0
  028F3C  tst.b    $d4(a4)                    ; o.acao_b
  028F40  bne.b    $28f50
  028F42  move.w   #$ffc1, $592e(a5)
  028F48  ori.b    #$1, $d4(a4)               ; o.acao_b
  028F4E  bra.b    $28f58
loc_028F50:
  028F50  clr.b    $d4(a4)                    ; o.acao_b
  028F54  clr.w    $592e(a5)
loc_028F58:
  028F58  jsr      $4ff4.l                    ; paletas_soma_brilho
  028F5E  subi.w   #$1, $d2(a4)               ; o.acao_a
  028F64  bpl.w    $2732e                     ; obj_mostra_sprite
  028F68  move.l   #$28f6e, (a4)              ; -> retrato_escurece

; ----------------------------------------------------------------------
retrato_escurece:   ; $028F6E
  028F6E  lea.l    $ca(a4), a0
  028F72  move.w   #$18, $592e(a5)
  028F78  jsr      $4ff4.l                    ; paletas_soma_brilho
  028F7E  move.l   #$28f84, (a4)              ; -> retrato_espera_saida

; ----------------------------------------------------------------------
retrato_espera_saida:   ; $028F84
  028F84  btst.b   #$2, $5ce(a5)
  028F8A  beq.w    $2732e                     ; obj_mostra_sprite
  028F8E  move.w   $d2(a4), d0                ; o.acao_a
  028F92  lsl.w    #$3, d0
  028F94  addi.w   #$a, d0
  028F98  move.w   d0, $d2(a4)                ; o.acao_a
  028F9C  move.l   #$28fa2, (a4)              ; -> retrato_sai_espera

; ----------------------------------------------------------------------
retrato_sai_espera:   ; $028FA2
  028FA2  subi.w   #$1, $d2(a4)               ; o.acao_a
  028FA8  bpl.w    $2732e                     ; obj_mostra_sprite
  028FAC  move.l   #$28fb8, (a4)              ; -> retrato_sai_desliza
  028FB2  move.w   #$7, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
retrato_sai_desliza:   ; $028FB8
  028FB8  subi.w   #$10, $18(a4)              ; o.x
  028FBE  tst.b    $170(a4)                   ; o.cpu
  028FC2  beq.b    $28fca
  028FC4  addi.w   #$20, $18(a4)              ; o.x
loc_028FCA:
  028FCA  subi.w   #$1, $d2(a4)               ; o.acao_a
  028FD0  bpl.w    $2732e                     ; obj_mostra_sprite
  028FD4  jmp      $34a8.l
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
letreiro_mode_select_inicio:   ; $028FDA
  028FDA  move.w   #$3, $d2(a4)               ; o.acao_a
  028FE0  move.l   #$28fe6, (a4)              ; -> letreiro_espera

; ----------------------------------------------------------------------
letreiro_espera:   ; $028FE6
  028FE6  subi.w   #$1, $d2(a4)               ; o.acao_a
  028FEC  bmi.b    $28ff0
  028FEE  rts      
loc_028FF0:
  028FF0  move.w   #$4, $72(a4)               ; o.acao
  028FF6  move.w   #$b7, $1c(a4)
  028FFC  move.w   #$42, d0
  029000  add.b    $170(a4), d0               ; o.cpu
  029004  move.b   d0, $3a(a4)
  029008  move.w   #$e21, $c2(a4)             ; o.acao_e
  02900E  move.w   d0, $c4(a4)                ; o.timer_c4
  029012  move.w   #$ffff, $c6(a4)
  029018  lea.l    $c2(a4), a0                ; o.acao_e
  02901C  jsr      $4d50.l                    ; paletas_carrega_lista
  029022  moveq    #$4, d0
  029024  add.b    $170(a4), d0               ; o.cpu
  029028  btst.l   d0, $6be7(a5)
  02902C  bne.w    $29076
  029030  move.l   #$2904e, (a4)              ; -> letreiro_mode_select_mostra
  029036  move.w   #$e, $d2(a4)               ; o.acao_a
  02903C  move.w   #$40, $18(a4)              ; o.x
  029042  tst.b    $170(a4)                   ; o.cpu
  029046  beq.b    $2904e                     ; letreiro_mode_select_mostra
  029048  move.w   #$ff, $18(a4)              ; o.x
        ; ...
loc_029076:
  029076  movea.l  $84(a4), a0                ; o.pai
  02907A  bset.b   #$1, $cf(a0)
  029080  move.w   #$46, $18(a4)              ; o.x
  029086  tst.b    $170(a4)                   ; o.cpu
  02908A  beq.b    $29092
  02908C  move.w   #$f6, $18(a4)              ; o.x
loc_029092:
  029092  move.w   #$5, $72(a4)               ; o.acao
  029098  move.l   #$290a4, (a4)              ; -> letreiro_player_select_mostra
  02909E  move.w   #$e, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
letreiro_mode_select_mostra:   ; $02904E
  02904E  subi.w   #$1, $d2(a4)               ; o.acao_a
  029054  bpl.w    $2732e                     ; obj_mostra_sprite
  029058  movea.l  $84(a4), a0                ; o.pai
  02905C  bset.b   #$1, $cf(a0)
  029062  move.l   #$29068, (a4)              ; -> letreiro_espera_modo

; ----------------------------------------------------------------------
letreiro_espera_modo:   ; $029068
  029068  movea.l  $84(a4), a0                ; o.pai
  02906C  btst.b   #$2, $cf(a0)
  029072  bne.b    $29076
  029074  rts      
loc_029076:
  029076  movea.l  $84(a4), a0                ; o.pai
  02907A  bset.b   #$1, $cf(a0)
  029080  move.w   #$46, $18(a4)              ; o.x
  029086  tst.b    $170(a4)                   ; o.cpu
  02908A  beq.b    $29092
  02908C  move.w   #$f6, $18(a4)              ; o.x
loc_029092:
  029092  move.w   #$5, $72(a4)               ; o.acao
  029098  move.l   #$290a4, (a4)              ; -> letreiro_player_select_mostra
  02909E  move.w   #$e, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
letreiro_player_select_mostra:   ; $0290A4
  0290A4  subi.w   #$1, $d2(a4)               ; o.acao_a
  0290AA  bpl.w    $2732e                     ; obj_mostra_sprite
  0290AE  movea.l  $84(a4), a0                ; o.pai
  0290B2  bset.b   #$3, $ce(a0)
  0290B8  jmp      $34a8.l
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
modo_inicio:   ; $0290BE
  0290BE  move.w   #$f, $72(a4)               ; o.acao
  0290C4  move.w   #$a6, $1c(a4)
  0290CA  moveq    #$4, d0
  0290CC  add.b    $170(a4), d0               ; o.cpu
  0290D0  btst.l   d0, $6be7(a5)
  0290D4  beq.b    $290ee
  0290D6  movea.l  $84(a4), a0                ; o.pai
  0290DA  ori.b    #$1, $ce(a0)
  0290E0  movea.l  $c6(a0), a1
  0290E4  move.b   $2(a1), $d4(a4)            ; o.acao_b
  0290EA  bra.w    $291d2
loc_0290EE:
  0290EE  move.w   #$e2e, $c2(a4)             ; o.acao_e
  0290F4  move.w   #$40, $c4(a4)              ; o.timer_c4
  0290FA  move.w   #$ffff, $c6(a4)
  029100  move.b   #$40, $3a(a4)
  029106  move.w   #$ffdc, $18(a4)            ; o.x
  02910C  move.w   #$4, $d2(a4)               ; o.acao_a
  029112  tst.b    $170(a4)                   ; o.cpu
  029116  beq.b    $2912a
  029118  move.b   #$41, $3a(a4)
  02911E  move.w   #$41, $c4(a4)              ; o.timer_c4
  029124  move.w   #$164, $18(a4)             ; o.x
loc_02912A:
  02912A  lea.l    $c2(a4), a0                ; o.acao_e
  02912E  jsr      $4d50.l                    ; paletas_carrega_lista
  029134  move.w   #$e2f, $ca(a4)
  02913A  move.l   $c4(a4), $cc(a4)           ; o.timer_c4
  029140  move.w   #$e25, $e0(a4)             ; o.est0
  029146  move.l   $c4(a4), $e2(a4)           ; o.timer_c4, o.est2
  02914C  move.w   #$7, $d2(a4)               ; o.acao_a
  029152  move.l   #$29158, (a4)              ; -> modo_entra
        ; ...
loc_0291D2:
  0291D2  movea.l  $84(a4), a0                ; o.pai
  0291D6  bset.b   #$2, $cf(a0)
  0291DC  move.w   #$7055, d0
  0291E0  moveq    #$36, d1
  0291E2  tst.b    $170(a4)                   ; o.cpu
  0291E6  beq.b    $291ee
  0291E8  move.w   #$7455, d0
  0291EC  moveq    #$36, d1
loc_0291EE:
  0291EE  move.w   d0, $50(a4)                ; o.vel_x
  0291F2  lea.l    $b4d6c.l, a1
  0291F8  move.l   (a1)+, $52(a4)
  0291FC  move.l   (a1)+, $56(a4)
  029200  move.l   (a1), $5a(a4)
  029204  move.b   d1, $52(a4)
  029208  tst.b    $d4(a4)                    ; o.acao_b
  02920C  beq.b    $2922a
  02920E  addi.w   #$a050, $52(a4)
  029214  addi.l   #$50505000, $54(a4)        ; o.freio_x
  02921C  addi.l   #$505050, $58(a4)          ; o.vel_y
  029224  addi.b   #$50, $5c(a4)              ; o.gravidade
loc_02922A:
  02922A  lea.l    $50(a4), a0                ; o.vel_x
  02922E  jsr      $72d8.l                    ; texto_8x8
  029234  jmp      $34a8.l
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
modo_entra:   ; $029158
  029158  addi.w   #$10, $18(a4)              ; o.x
  02915E  tst.b    $170(a4)                   ; o.cpu
  029162  beq.b    $2916a
  029164  subi.w   #$20, $18(a4)              ; o.x
loc_02916A:
  02916A  subi.w   #$1, $d2(a4)               ; o.acao_a
  029170  bpl.w    $2732e                     ; obj_mostra_sprite
  029174  move.w   #$3e, $18(a4)              ; o.x
  02917A  tst.b    $170(a4)                   ; o.cpu
  02917E  beq.b    $29186
  029180  move.w   #$100, $18(a4)             ; o.x
loc_029186:
  029186  move.l   #$2919c, (a4)              ; -> modo_espera_escolha
  02918C  movea.l  $84(a4), a0                ; o.pai
  029190  ori.b    #$1, $ce(a0)
  029196  move.w   #$4, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
modo_espera_escolha:   ; $02919C
  02919C  moveq    #$4, d0
  02919E  add.b    $170(a4), d0               ; o.cpu
  0291A2  btst.l   d0, $6be7(a5)
  0291A6  beq.w    $2923a
  0291AA  move.l   #$291b6, (a4)              ; -> modo_sai
  0291B0  move.w   #$7, $d2(a4)               ; o.acao_a
        ; ...
loc_02923A:
  02923A  movea.l  $84(a4), a0                ; o.pai
  02923E  btst.b   #$1, $ce(a0)
  029244  bne.b    $29252
  029246  btst.b   #$2, $ce(a0)
  02924C  bne.b    $292a6
  02924E  bra.w    $2732e                     ; obj_mostra_sprite
loc_029252:
  029252  move.w   #$10, $72(a4)              ; o.acao
  029258  lea.l    $e0(a4), a2                ; o.est0
  02925C  lea.l    $ca(a4), a3
  029260  moveq    #$6, d1
  029262  bsr.w    $28304                     ; paleta_transicao_cria
  029266  move.w   #$8, $d2(a4)               ; o.acao_a
  02926C  move.l   #$29272, (a4)              ; -> modo_vira_extra
        ; ...
loc_0292A6:
  0292A6  move.w   #$f, $72(a4)               ; o.acao
  0292AC  lea.l    $c2(a4), a3                ; o.acao_e
  0292B0  lea.l    $e0(a4), a2                ; o.est0
  0292B4  moveq    #$6, d1
  0292B6  bsr.w    $28304                     ; paleta_transicao_cria
  0292BA  move.w   #$8, $d2(a4)               ; o.acao_a
  0292C0  move.l   #$292c6, (a4)              ; -> modo_vira_advanced

; ----------------------------------------------------------------------
modo_sai:   ; $0291B6
  0291B6  subi.w   #$10, $18(a4)              ; o.x
  0291BC  tst.b    $170(a4)                   ; o.cpu
  0291C0  beq.b    $291c8
  0291C2  addi.w   #$20, $18(a4)              ; o.x
loc_0291C8:
  0291C8  subi.w   #$1, $d2(a4)               ; o.acao_a
  0291CE  bpl.w    $2732e                     ; obj_mostra_sprite
  0291D2  movea.l  $84(a4), a0                ; o.pai
  0291D6  bset.b   #$2, $cf(a0)
  0291DC  move.w   #$7055, d0
  0291E0  moveq    #$36, d1
  0291E2  tst.b    $170(a4)                   ; o.cpu
  0291E6  beq.b    $291ee
  0291E8  move.w   #$7455, d0
  0291EC  moveq    #$36, d1
loc_0291EE:
  0291EE  move.w   d0, $50(a4)                ; o.vel_x
  0291F2  lea.l    $b4d6c.l, a1
  0291F8  move.l   (a1)+, $52(a4)
  0291FC  move.l   (a1)+, $56(a4)
  029200  move.l   (a1), $5a(a4)
  029204  move.b   d1, $52(a4)
  029208  tst.b    $d4(a4)                    ; o.acao_b
  02920C  beq.b    $2922a
  02920E  addi.w   #$a050, $52(a4)
  029214  addi.l   #$50505000, $54(a4)        ; o.freio_x
  02921C  addi.l   #$505050, $58(a4)          ; o.vel_y
  029224  addi.b   #$50, $5c(a4)              ; o.gravidade
loc_02922A:
  02922A  lea.l    $50(a4), a0                ; o.vel_x
  02922E  jsr      $72d8.l                    ; texto_8x8
  029234  jmp      $34a8.l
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
modo_vira_extra:   ; $029272
  029272  subi.w   #$1, $d2(a4)               ; o.acao_a
  029278  bpl.w    $2732e                     ; obj_mostra_sprite
  02927C  lea.l    $ca(a4), a0
  029280  jsr      $4d50.l                    ; paletas_carrega_lista
  029286  move.l   #$2919c, (a4)              ; -> modo_espera_escolha
  02928C  movea.l  $84(a4), a0                ; o.pai
  029290  bclr.b   #$1, $ce(a0)
  029296  move.w   #$1, $d6(a0)
  02929C  move.b   #$1, $d4(a4)               ; o.acao_b
  0292A2  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
modo_vira_advanced:   ; $0292C6
  0292C6  subi.w   #$1, $d2(a4)               ; o.acao_a
  0292CC  bpl.w    $2732e                     ; obj_mostra_sprite
  0292D0  lea.l    $c2(a4), a0                ; o.acao_e
  0292D4  jsr      $4d50.l                    ; paletas_carrega_lista
  0292DA  move.l   #$2919c, (a4)              ; -> modo_espera_escolha
  0292E0  movea.l  $84(a4), a0                ; o.pai
  0292E4  bclr.b   #$2, $ce(a0)
  0292EA  clr.w    $d6(a0)
  0292EE  clr.b    $d4(a4)                    ; o.acao_b
  0292F2  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
cpu_inicio:   ; $0292F6
  0292F6  cmpi.b   #$7, $2849(a5)
  0292FC  bne.b    $29320                     ; cpu_inicio_2
  0292FE  movem.l  d0-d7/a0-a6, -(a7)
  029302  move.w   #$d000, d0
  029306  lea.l    $27a98(pc), a0
  02930A  jsr      $3434.l                    ; spawn_object
  029310  move.b   $170(a4), $170(a1)         ; o.cpu
  029316  movem.l  (a7)+, d0-d7/a0-a6
  02931A  move.l   #$29320, (a4)              ; -> cpu_inicio_2

; ----------------------------------------------------------------------
cpu_inicio_2:   ; $029320
  029320  move.b   #$ff, $4(a0)
  029326  move.b   #$ff, $5(a0)
  02932C  move.b   #$ff, $6(a0)
  029332  clr.b    $2(a0)
  029336  clr.b    $10(a0)
  02933A  moveq    #$0, d0
  02933C  move.b   $170(a4), d0               ; o.cpu
  029340  addq.b   #$4, d0
  029342  bset.b   d0, $6be7(a5)
  029346  clr.b    (a0)
  029348  clr.b    $3(a0)
  02934C  clr.b    $7(a0)
  029350  clr.b    $8(a0)
  029354  clr.b    $9(a0)
  029358  move.l   #$2935e, (a4)              ; -> cpu_escolhe_time

; ----------------------------------------------------------------------
cpu_escolhe_time:   ; $02935E
  02935E  btst.b   #$2, $2788(a5)
  029364  bne.b    $2939a
  029366  lea.l    $285b(a5), a0
  02936A  tst.b    $170(a4)                   ; o.cpu
  02936E  beq.b    $29374
  029370  lea.l    $284a(a5), a0
loc_029374:
  029374  cmpi.b   #$3, $3(a0)
  02937A  beq.b    $2937e
  02937C  rts      
loc_02937E:
  02937E  btst.b   #$3, $6d1c(a5)
  029384  bne.w    $29516
  029388  tst.b    $6be6(a5)
  02938C  bmi.w    $29412
  029390  cmpi.b   #$6, $2849(a5)
  029396  beq.w    $29654
loc_02939A:
  02939A  clr.b    $27f0(a5)
  02939E  bsr.w    $2da20                     ; times_vencidos_conta
  0293A2  cmpi.b   #$7, $2849(a5)
  0293A8  beq.w    $29544
  0293AC  cmpi.w   #$5, d0
  0293B0  beq.w    $294f6
  0293B4  cmpi.w   #$6, d0
  0293B8  beq.w    $29504
  0293BC  moveq    #$9, d1
  0293BE  bsr.w    $296a4                     ; sorteia_ate
  0293C2  move.l   $2796(a5), d1
loc_0293C6:
  0293C6  btst.l   d0, d1
  0293C8  beq.b    $293d6
  0293CA  addq.w   #$1, d0
  0293CC  cmpi.w   #$8, d0
  0293D0  blt.b    $293c6
  0293D2  moveq    #$0, d0
  0293D4  bra.b    $293c6
loc_0293D6:
  0293D6  move.w   d0, d7
  0293D8  lea.l    $b4c5e.l, a0
  0293DE  add.w    d0, d0
  0293E0  move.w   (a0, d0.w), d0
  0293E4  adda.w   d0, a0
  0293E6  btst.b   #$2, $2788(a5)
  0293EC  bne.b    $29402
  0293EE  btst.b   #$0, $2849(a5)
  0293F4  beq.w    $294d2
  0293F8  cmpi.b   #$6, $2849(a5)
  0293FE  beq.w    $294d2
loc_029402:
  029402  move.b   (a0)+, $27ed(a5)
  029406  move.b   (a0)+, $27ee(a5)
  02940A  move.b   (a0)+, $27ef(a5)
loc_02940E:
  02940E  move.b   d7, $27ec(a5)
loc_029412:
  029412  movea.l  $c6(a4), a0
  029416  move.b   $27ec(a5), $1(a0)
  02941C  move.b   $27ec(a5), $27eb(a5)
  029422  move.b   $27ed(a5), $4(a0)
  029428  move.b   $27ee(a5), $5(a0)
  02942E  move.b   $27ef(a5), $6(a0)
  029434  move.b   $27f0(a5), $10(a0)
  02943A  move.b   $6bf7(a5), $6bf6(a5)
  029440  move.b   #$0, $a(a0)
  029446  move.b   #$1, $b(a0)
  02944C  move.b   #$2, $c(a0)
  029452  movea.l  $84(a4), a3                ; o.pai
  029456  subq.b   #$1, $d6(a3)
  02945A  moveq    #$0, d0
  02945C  move.b   $170(a4), d0               ; o.cpu
  029460  bset.b   d0, $6be7(a5)
  029464  addi.b   #$2, d0
  029468  bset.b   d0, $6be7(a5)
  02946C  btst.b   #$2, $2788(a5)
  029472  beq.b    $2947c
  029474  tst.b    $170(a4)                   ; o.cpu
  029478  beq.w    $294be
loc_02947C:
  02947C  movea.l  $8c(a4), a1
  029480  movea.l  $c6(a1), a1
  029484  moveq    #$0, d0
  029486  moveq    #$2, d6
loc_029488:
  029488  moveq    #$0, d7
  02948A  moveq    #$0, d4
  02948C  moveq    #$2, d5
  02948E  move.b   $4(a0, d0.w), d1
loc_029492:
  029492  cmp.b    $4(a1, d7.w), d1
  029496  bne.b    $294a2
  029498  tst.b    $7(a1, d7.w)
  02949C  bne.b    $294a2
  02949E  bsr.w    $2892a                     ; cor_evita_repetida
loc_0294A2:
  0294A2  btst.b   #$0, $2849(a5)
  0294A8  beq.b    $294be
  0294AA  cmpi.b   #$7, $2849(a5)
  0294B0  beq.b    $294b8
  0294B2  addq.w   #$1, d7
  0294B4  dbra     d5, $29492
loc_0294B8:
  0294B8  addq.w   #$1, d0
  0294BA  dbra     d6, $29488
loc_0294BE:
  0294BE  move.b   #$3, $3(a0)
  0294C4  ori.b    #$c0, $6be6(a5)
  0294CA  move.l   #$294d0, (a4)              ; -> cpu_parado
        ; ...
loc_0294D2:
  0294D2  moveq    #$3, d1
  0294D4  movem.l  a0, -(a7)
  0294D8  bsr.w    $296a4                     ; sorteia_ate
  0294DC  movem.l  (a7)+, a0
  0294E0  adda.w   d0, a0
  0294E2  move.b   (a0), $27ed(a5)
  0294E6  move.b   (a0), $27ee(a5)
  0294EA  move.b   (a0), $27ef(a5)
  0294EE  move.b   (a0), $6bfa(a5)
  0294F2  bra.w    $2940e
loc_0294F6:
  0294F6  moveq    #$3, d1
  0294F8  bsr.w    $296a4                     ; sorteia_ate
  0294FC  addi.w   #$9, d0
  029500  bra.w    $293d6
loc_029504:
  029504  movea.l  $c6(a4), a0
  029508  move.w   #$d, d0
  02950C  move.b   #$7, $27f0(a5)
  029512  bra.w    $293d6
loc_029516:
  029516  cmpi.b   #$c, $27eb(a5)
  02951C  beq.w    $29412
  029520  bsr.w    $2da20                     ; times_vencidos_conta
  029524  subq.w   #$1, d0
  029526  moveq    #$0, d1
  029528  move.b   $27eb(a5), d1
  02952C  cmpi.b   #$c, d1
  029530  bge.w    $2939a
  029534  add.w    d0, d0
  029536  lea.l    $100080.l, a1
  02953C  move.w   d1, (a1, d0.w)
  029540  bra.w    $2939a
loc_029544:
  029544  btst.b   #$0, $6bf2(a5)
  02954A  bne.b    $2958e
  02954C  cmpi.b   #$c, d0
  029550  blt.b    $2956a
  029552  move.l   $2796(a5), d1
  029556  btst.b   #$c, d1
  02955A  beq.b    $29588
  02955C  move.w   #$d, d0
  029560  move.b   #$7, $27f0(a5)
  029566  bra.w    $293d6
loc_02956A:
  02956A  moveq    #$d, d1
  02956C  bsr.w    $296a4                     ; sorteia_ate
  029570  move.l   $2796(a5), d1
loc_029574:
  029574  btst.l   d0, d1
  029576  beq.b    $29584
  029578  addq.w   #$1, d0
  02957A  cmpi.w   #$d, d0
  02957E  blt.b    $29574
  029580  moveq    #$0, d0
  029582  bra.b    $29574
loc_029584:
  029584  bra.w    $293d6
loc_029588:
  029588  moveq    #$c, d0
  02958A  bra.w    $293d6
loc_02958E:
  02958E  cmpi.b   #$9, d0
  029592  beq.b    $295e4
  029594  cmpi.b   #$a, d0
  029598  beq.b    $295f6
  02959A  cmpi.b   #$b, d0
  02959E  beq.b    $29608
  0295A0  cmpi.b   #$c, d0
  0295A4  beq.w    $2961a
  0295A8  cmpi.b   #$d, d0
  0295AC  bge.w    $29634
  0295B0  moveq    #$10, d1
  0295B2  bsr.w    $296a4                     ; sorteia_ate
loc_0295B6:
  0295B6  cmpi.b   #$c, d0
  0295BA  blt.w    $295c0
  0295BE  addq.w   #$2, d0
loc_0295C0:
  0295C0  move.l   $2796(a5), d1
  0295C4  btst.l   d0, d1
  0295C6  beq.b    $295d4
  0295C8  addq.w   #$1, d0
  0295CA  cmpi.b   #$f, d0
  0295CE  ble.b    $295b6
  0295D0  moveq    #$0, d0
  0295D2  bra.b    $295c0
loc_0295D4:
  0295D4  move.w   d0, d7
  0295D6  mulu.w   #$3, d0
  0295DA  lea.l    $28c6e(pc), a0
  0295DE  adda.w   d0, a0
  0295E0  bra.w    $29402
loc_0295E4:
  0295E4  moveq    #$0, d0
  0295E6  moveq    #$12, d7
  0295E8  mulu.w   #$3, d0
  0295EC  lea.l    $28ca4(pc), a0
  0295F0  adda.w   d0, a0
  0295F2  bra.w    $29402
loc_0295F6:
  0295F6  moveq    #$1, d0
  0295F8  moveq    #$13, d7
  0295FA  mulu.w   #$3, d0
  0295FE  lea.l    $28ca4(pc), a0
  029602  adda.w   d0, a0
  029604  bra.w    $29402
loc_029608:
  029608  moveq    #$2, d0
  02960A  moveq    #$14, d7
  02960C  mulu.w   #$3, d0
  029610  lea.l    $28ca4(pc), a0
  029614  adda.w   d0, a0
  029616  bra.w    $29402
loc_02961A:
  02961A  move.b   #$7, $27f0(a5)
  029620  lea.l    $28c6e(pc), a0
  029624  move.w   #$d, d0
  029628  move.w   d0, d7
  02962A  mulu.w   #$3, d0
  02962E  adda.w   d0, a0
  029630  bra.w    $29402
loc_029634:
  029634  move.b   #$7, $27f0(a5)
  02963A  lea.l    $28c6e(pc), a0
  02963E  move.w   #$d, d0
  029642  move.w   d0, d7
  029644  mulu.w   #$3, d0
  029648  adda.w   d0, a0
  02964A  ori.b    #$2, $6bf2(a5)
  029650  bra.w    $29402
loc_029654:
  029654  bset.b   #$3, $ce(a4)
  02965A  move.l   #$2968c, (a4)              ; -> treino_le_controle_do_outro
  029660  move.w   #$1c6, $72(a4)             ; o.acao
  029666  tst.b    $170(a4)                   ; o.cpu
  02966A  beq.b    $29672
  02966C  move.w   #$1c7, $72(a4)             ; o.acao
loc_029672:
  029672  lea.l    $28d1e(pc), a0
  029676  bsr.w    $27366                     ; obj_cria
  02967A  move.b   $170(a4), $170(a1)         ; o.cpu
  029680  move.l   $c6(a4), $c6(a1)
  029686  move.l   a1, $120(a4)               ; o.salvo_120
  02968A  rts      

; ----------------------------------------------------------------------
cpu_parado:   ; $0294D0
  0294D0  rts      

; ----------------------------------------------------------------------
treino_le_controle_do_outro:   ; $02968C
  02968C  moveq    #$0, d2
  02968E  move.b   $10fd97.l, d2
  029694  tst.b    $170(a4)                   ; o.cpu
  029698  bne.b    $296a0
  02969A  move.b   $10fd9d.l, d2
loc_0296A0:
  0296A0  bra.w    $2855c
        ; ...
loc_02855C:
  02855C  btst.b   #$3, $ce(a4)
  028562  bne.b    $28566
  028564  rts      
loc_028566:
  028566  bclr.b   #$6, $ce(a4)
  02856C  move.b   d2, d3
  02856E  andi.b   #$f0, d3
  028572  tst.b    d3
  028574  bne.w    $28700
loc_028578:
  028578  move.b   d2, d7
  02857A  andi.b   #$f, d7
  02857E  tst.b    d7
  028580  beq.b    $28592
  028582  movem.l  d0-d1/a0, -(a7)
  028586  move.w   #$1c, d0
  02858A  jsr      $7a98.w                    ; play_sound
  02858E  movem.l  (a7)+, d0-d1/a0
loc_028592:
  028592  move.w   $164(a4), d0
  028596  btst.b   #$1, d2
  02859A  beq.b    $285ca
  02859C  addi.w   #$1, $168(a4)
  0285A2  cmpi.w   #$3, $168(a4)
  0285A8  ble.w    $285ca
  0285AC  cmpi.w   #$5, $168(a4)
  0285B2  bge.b    $285c6
  0285B4  cmpi.w   #$2, $164(a4)
  0285BA  ble.b    $285c6
  0285BC  cmpi.w   #$6, $164(a4)
  0285C2  bge.b    $285c6
  0285C4  bra.b    $285ca
loc_0285C6:
  0285C6  clr.w    $168(a4)
loc_0285CA:
  0285CA  btst.b   #$0, d2
  0285CE  beq.b    $285f8
  0285D0  subi.w   #$1, $168(a4)
  0285D6  tst.w    $168(a4)
  0285DA  bpl.b    $285f8
  0285DC  move.w   #$3, $168(a4)
  0285E2  cmpi.w   #$2, $164(a4)
  0285E8  ble.b    $285f8
  0285EA  cmpi.w   #$6, $164(a4)
  0285F0  bge.b    $285f8
  0285F2  move.w   #$4, $168(a4)
loc_0285F8:
  0285F8  btst.b   #$3, d2
  0285FC  beq.b    $28626
  0285FE  addi.w   #$1, $164(a4)
  028604  cmpi.w   #$4, $168(a4)
  02860A  beq.b    $28618
  02860C  cmpi.w   #$8, $164(a4)
  028612  ble.b    $28626
  028614  clr.w    $164(a4)
loc_028618:
  028618  cmpi.w   #$5, $164(a4)
  02861E  ble.b    $28626
  028620  move.w   #$3, $164(a4)
loc_028626:
  028626  btst.b   #$2, d2
  02862A  beq.b    $28656
  02862C  subi.w   #$1, $164(a4)
  028632  cmpi.w   #$4, $168(a4)
  028638  beq.b    $28648
  02863A  cmpi.w   #$0, $164(a4)
  028640  bge.b    $28656
  028642  move.w   #$8, $164(a4)
loc_028648:
  028648  cmpi.w   #$3, $164(a4)
  02864E  bge.b    $28656
  028650  move.w   #$5, $164(a4)
loc_028656:
  028656  bsr.w    $286e4                     ; grade_lutador_sob_o_cursor
  02865A  move.w   $ca(a4), $e0(a4)           ; o.est0
  028660  movea.l  $c6(a4), a0
  028664  cmpi.w   #$26, d0
  028668  bne.b    $28684
  02866A  cmpi.b   #$7, $2849(a5)
  028670  beq.w    $28578
  028674  cmpi.b   #$6, $2849(a5)
  02867A  beq.w    $28578
  02867E  bset.b   #$6, $ce(a4)
loc_028684:
  028684  cmp.b    $4(a0), d0
  028688  beq.w    $28578
  02868C  cmp.b    $5(a0), d0
  028690  beq.w    $28578
  028694  move.w   d0, d1
  028696  lsl.w    #$1, d1
  028698  lea.l    $b404e.l, a0
  02869E  tst.b    $170(a4)                   ; o.cpu
  0286A2  beq.b    $286aa
  0286A4  lea.l    $b424a.l, a0
loc_0286AA:
  0286AA  move.w   (a0, d1.w), d1
  0286AE  adda.w   d1, a0
  0286B0  lea.l    $52(a4), a1
  0286B4  moveq    #$a, d7
loc_0286B6:
  0286B6  move.b   (a0)+, (a1)+
  0286B8  dbra     d7, $286b6
  0286BC  add.w    d0, d0
  0286BE  lea.l    $b44c0.l, a0
  0286C4  move.w   (a0, d0.w), $18(a4)        ; o.x
  0286CA  lea.l    $b450e.l, a0
  0286D0  move.w   (a0, d0.w), $1c(a4)
  0286D6  lea.l    $50(a4), a0                ; o.vel_x
  0286DA  jsr      $72d8.l                    ; texto_8x8
  0286E0  bra.w    $2732e                     ; obj_mostra_sprite
        ; ...
loc_028700:
  028700  movem.l  d0-d1/a0, -(a7)
  028704  move.w   #$1d, d0
  028708  jsr      $7a98.w                    ; play_sound
  02870C  movem.l  (a7)+, d0-d1/a0
  028710  lea.l    $b4452.l, a0
  028716  move.w   $168(a4), d0
  02871A  lsl.w    #$2, d0
  02871C  movea.l  (a0, d0.w), a0
  028720  move.w   $164(a4), d0
  028724  add.w    d0, d0
  028726  move.w   (a0, d0.w), d0
  02872A  move.w   d0, $e0(a4)                ; o.est0
  02872E  cmpi.w   #$26, $e0(a4)              ; o.est0
  028734  beq.w    $2897c
  028738  movea.l  $c6(a4), a0
  02873C  moveq    #$0, d0
  02873E  moveq    #$0, d1
  028740  move.b   $3(a0), d0
  028744  move.b   $e1(a4), d1                ; o.est1
  028748  cmp.b    $4(a0), d1
  02874C  bne.b    $28750
  02874E  rts      
loc_028750:
  028750  cmp.b    $5(a0), d1
  028754  bne.b    $28758
  028756  rts      
loc_028758:
  028758  move.b   d1, $4(a0, d0.w)
  02875C  cmpi.w   #$26, $e0(a4)              ; o.est0
  028762  beq.w    $287e2
  028766  cmpi.b   #$0, d1
  02876A  beq.b    $287be
  02876C  cmpi.b   #$15, d1
  028770  beq.b    $287be
  028772  cmpi.b   #$16, d1
  028776  beq.b    $287be
  028778  cmpi.b   #$17, d1
  02877C  beq.b    $287be
  02877E  cmpi.b   #$3, d1
  028782  beq.b    $287be
  028784  cmpi.b   #$4, d1
  028788  beq.b    $287be
  02878A  cmpi.b   #$5, d1
  02878E  beq.b    $287be
  028790  cmpi.b   #$6, d1
  028794  beq.b    $287be
  028796  cmpi.b   #$7, d1
  02879A  beq.b    $287be
  02879C  cmpi.b   #$8, d1
  0287A0  beq.b    $287be
  0287A2  cmpi.b   #$1a, d1
  0287A6  beq.b    $287be
  0287A8  cmpi.b   #$10, d1
  0287AC  beq.b    $287be
  0287AE  tst.b    $10fd82.l
  0287B4  bne.w    $287e2
  0287B8  cmpi.b   #$24, d1
  0287BC  bne.b    $287e2
loc_0287BE:
  0287BE  move.b   $170(a4), d6               ; o.cpu
  0287C2  cmpi.b   #$6, $2849(a5)
  0287C8  bne.b    $287d2
  0287CA  btst.l   d6, $27f2(a5)
  0287CE  bne.b    $287d2
  0287D0  bra.b    $287e2
loc_0287D2:
  0287D2  add.b    d6, d6
  0287D4  move.b   $10fdac.l, d7
  0287DA  btst.l   d6, d7
  0287DC  beq.b    $287e2
  0287DE  bset.b   d0, $10(a0)
loc_0287E2:
  0287E2  addi.b   #$1, $3(a0)
  0287E8  cmpi.b   #$3, $3(a0)
  0287EE  bne.b    $287f6
  0287F0  bclr.b   #$7, $ce(a4)
loc_0287F6:
  0287F6  clr.b    $7(a0, d0.w)
  0287FA  btst.b   #$4, d3
  0287FE  bne.b    $2881e
  028800  move.b   #$1, $7(a0, d0.w)
  028806  btst.b   #$5, d3
  02880A  bne.b    $2881e
  02880C  move.b   #$2, $7(a0, d0.w)
  028812  btst.b   #$6, d3
  028816  bne.b    $2881e
  028818  move.b   #$3, $7(a0, d0.w)
loc_02881E:
  02881E  btst.b   #$0, $2849(a5)
  028824  beq.w    $28a4c
  028828  cmpi.b   #$7, $2849(a5)
  02882E  beq.w    $28a4c
  028832  cmpi.b   #$6, $2849(a5)
  028838  beq.w    $28a4c
  02883C  movea.l  $8c(a4), a1
  028840  move.b   $170(a1), d2
  028844  btst.l   d2, $27f2(a5)
  028848  beq.b    $28868
  02884A  move.b   $7(a0, d0.w), d4
  02884E  movea.l  $c6(a1), a1
  028852  moveq    #$2, d7
loc_028854:
  028854  cmp.b    $4(a1, d7.w), d1
  028858  bne.b    $28864
  02885A  cmp.b    $7(a1, d7.w), d4
  02885E  bne.b    $28864
  028860  bsr.w    $2892a                     ; cor_evita_repetida
loc_028864:
  028864  dbra     d7, $28854
loc_028868:
  028868  move.l   (a4), $36(a4)
  02886C  move.w   #$4, $d2(a4)               ; o.acao_a
  028872  move.l   #$28878, (a4)              ; -> cursor_pisca
        ; ...
loc_02897C:
  02897C  movea.l  $c6(a4), a0
  028980  moveq    #$0, d0
  028982  moveq    #$0, d1
  028984  move.b   $3(a0), d0
  028988  move.b   d0, d1
  02898A  addi.b   #$2, d1
  02898E  move.b   d1, (a0)
  028990  move.b   $170(a4), d0               ; o.cpu
  028994  bset.b   d0, $6be6(a5)
  028998  bset.b   #$7, $ce(a4)
  02899E  move.b   d3, $174(a4)
  0289A2  move.w   #$1e, $d2(a4)              ; o.acao_a
  0289A8  move.l   #$289ae, (a4)              ; -> sorteio_espera_30
        ; ...
loc_028A4C:
  028A4C  move.b   $170(a4), d0               ; o.cpu
  028A50  addq.b   #$2, d0
  028A52  bset.b   d0, $6be7(a5)
  028A56  move.b   $4(a0), $5(a0)
  028A5C  move.b   $4(a0), $6(a0)
  028A62  clr.b    $a(a0)
  028A66  clr.b    $b(a0)
  028A6A  clr.b    $c(a0)
  028A6E  cmpi.b   #$7, $2849(a5)
  028A74  bne.b    $28a82
  028A76  move.b   $7(a0), $8(a0)
  028A7C  move.b   $7(a0), $9(a0)
loc_028A82:
  028A82  move.b   #$3, $3(a0)
  028A88  movea.l  $84(a4), a3                ; o.pai
  028A8C  clr.b    $ac(a4)
  028A90  moveq    #$0, d2
  028A92  movea.l  $8c(a4), a1
  028A96  move.b   $170(a1), d2
  028A9A  btst.l   d2, $27f2(a5)
  028A9E  beq.b    $28acc
  028AA0  addq.b   #$2, d2
  028AA2  btst.l   d2, $6be7(a5)
  028AA6  beq.b    $28acc
  028AA8  moveq    #$0, d5
  028AAA  move.b   $4(a0), d1
  028AAE  move.b   d1, d5
  028AB0  movea.l  $c6(a1), a1
  028AB4  cmp.b    $4(a1), d1
  028AB8  bne.b    $28acc
  028ABA  move.b   $7(a0), d4
  028ABE  cmp.b    $7(a1), d4
  028AC2  bne.b    $28acc
  028AC4  moveq    #$0, d0
  028AC6  moveq    #$0, d7
  028AC8  bsr.w    $2892a                     ; cor_evita_repetida
loc_028ACC:
  028ACC  subi.b   #$1, $d6(a3)
  028AD2  moveq    #$0, d5
  028AD4  move.b   $4(a0), d1
  028AD8  move.b   d1, d5
  028ADA  divu.w   #$3, d5
  028ADE  cmpi.b   #$c, d5
  028AE2  blt.b    $28af2
  028AE4  move.b   #$e, d5
  028AE8  cmpi.b   #$2, (a0)
  028AEC  beq.b    $28af2
  028AEE  move.b   #$1, (a0)
loc_028AF2:
  028AF2  move.b   d5, $1(a0)
  028AF6  lea.l    $b4446.l, a1
  028AFC  lea.l    $50(a4), a0                ; o.vel_x
  028B00  move.l   (a1), $2(a0)
  028B04  move.l   $4(a1), $6(a0)
  028B0A  move.l   $8(a1), $a(a0)
  028B10  jsr      $72d8.l                    ; texto_8x8
  028B16  cmpi.b   #$7, $2849(a5)
  028B1C  bne.b    $28b24
  028B1E  jsr      $7026.l                    ; limpa_fix
loc_028B24:
  028B24  move.l   #$28b2a, (a4)              ; -> cursor_parado
