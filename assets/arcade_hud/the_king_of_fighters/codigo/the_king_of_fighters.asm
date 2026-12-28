; KOF'98 (68000), rotinas de the_king_of_fighters. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
kof_mostra_sprite:   ; $02732E
  02732E  jsr      $5ba6.l                    ; anim_step
  027334  jmp      $600e.w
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
kof_cria_camada:   ; $027338
  027338  movem.l  d1-d5/a2, -(a7)
  02733C  lea.l    $11988.l, a0
  027342  jsr      $7af8.l                    ; plano_cria
  027348  movem.l  (a7)+, d1-d5/a2
  02734C  move.l   a2, $c2(a1)
  027350  move.w   d1, $d2(a1)
  027354  move.w   d2, $d4(a1)
  027358  move.w   d3, $d6(a1)
  02735C  move.w   d4, $d8(a1)
  027360  move.w   d5, $ca(a1)
  027364  rts      

; ----------------------------------------------------------------------
kof_cria_objeto:   ; $027366
  027366  move.w   #$5000, d0

; ----------------------------------------------------------------------
motor_02736a:   ; $02736A
  02736A  jsr      $3434.l                    ; spawn_object
  027370  move.w   #$28, $70(a1)
  027376  move.w   #$100, $2c(a1)
  02737C  move.w   #$ffff, $2e(a1)
  027382  move.l   a4, $84(a1)
  027386  rts      

; ----------------------------------------------------------------------
selecao_prepara_e_cria_kof:   ; $027596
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
  0275C8  bsr.w    $2da20                     ; motor_02da20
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
  027658  bsr.w    $27338                     ; kof_cria_camada
  02765C  move.b   #$f0, $30(a1)
  027662  lea.l    $27cc8(pc), a0
  027666  nop      
  027668  bsr.w    $27366                     ; kof_cria_objeto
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
  027698  bsr.w    $27338                     ; kof_cria_camada
  02769C  lea.l    $e2a42.l, a2
  0276A2  moveq    #$1, d0
  0276A4  move.w   #$fff0, d1
  0276A8  move.w   #$0, d2
  0276AC  moveq    #$11, d3
  0276AE  moveq    #$b, d4
  0276B0  move.w   #$1440, d5
  0276B4  bsr.w    $27338                     ; kof_cria_camada
  0276B8  lea.l    $e1f62.l, a2
  0276BE  moveq    #$4, d0
  0276C0  moveq    #$0, d1
  0276C2  moveq    #$0, d2
  0276C4  moveq    #$13, d3
  0276C6  moveq    #$d, d4
  0276C8  move.w   #$40, d5
  0276CC  bsr.w    $27338                     ; kof_cria_camada
  0276D0  lea.l    $e1a62.l, a2
  0276D6  moveq    #$5, d0
  0276D8  moveq    #$0, d1
  0276DA  moveq    #$0, d2
  0276DC  moveq    #$13, d3
  0276DE  moveq    #$f, d4
  0276E0  move.w   #$540, d5
  0276E4  bsr.w    $27338                     ; kof_cria_camada
  0276E8  lea.l    $e1a62.l, a2
  0276EE  moveq    #$6, d0
  0276F0  moveq    #$0, d1
  0276F2  move.w   #$100, d2
  0276F6  moveq    #$13, d3
  0276F8  moveq    #$f, d4
  0276FA  move.w   #$a40, d5
  0276FE  bsr.w    $27338                     ; kof_cria_camada
  027702  lea.l    $280da(pc), a0
  027706  nop      
  027708  bsr.w    $27366                     ; kof_cria_objeto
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
  02779C  bsr.w    $2d808                     ; relogio_digitos_pequenos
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
        ; ...
loc_029B1C:
  029B1C  cmpi.b   #$7, $2849(a5)
  029B22  beq.w    $279b8
  029B26  bsr.w    $2da20                     ; motor_02da20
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
  029B7A  bsr.w    $2736a                     ; motor_02736a
  029B7E  movea.l  a1, a2
  029B80  move.w   #$2100, d0
  029B84  lea.l    $29d48(pc), a0
  029B88  bsr.w    $27366                     ; kof_cria_objeto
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
  029BD2  bsr.w    $27366                     ; kof_cria_objeto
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
selecao_espera_kof_e_monta:   ; $027676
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
  027698  bsr.w    $27338                     ; kof_cria_camada
  02769C  lea.l    $e2a42.l, a2
  0276A2  moveq    #$1, d0
  0276A4  move.w   #$fff0, d1
  0276A8  move.w   #$0, d2
  0276AC  moveq    #$11, d3
  0276AE  moveq    #$b, d4
  0276B0  move.w   #$1440, d5
  0276B4  bsr.w    $27338                     ; kof_cria_camada
  0276B8  lea.l    $e1f62.l, a2
  0276BE  moveq    #$4, d0
  0276C0  moveq    #$0, d1
  0276C2  moveq    #$0, d2
  0276C4  moveq    #$13, d3
  0276C6  moveq    #$d, d4
  0276C8  move.w   #$40, d5
  0276CC  bsr.w    $27338                     ; kof_cria_camada
  0276D0  lea.l    $e1a62.l, a2
  0276D6  moveq    #$5, d0
  0276D8  moveq    #$0, d1
  0276DA  moveq    #$0, d2
  0276DC  moveq    #$13, d3
  0276DE  moveq    #$f, d4
  0276E0  move.w   #$540, d5
  0276E4  bsr.w    $27338                     ; kof_cria_camada
  0276E8  lea.l    $e1a62.l, a2
  0276EE  moveq    #$6, d0
  0276F0  moveq    #$0, d1
  0276F2  move.w   #$100, d2
  0276F6  moveq    #$13, d3
  0276F8  moveq    #$f, d4
  0276FA  move.w   #$a40, d5
  0276FE  bsr.w    $27338                     ; kof_cria_camada
  027702  lea.l    $280da(pc), a0
  027706  nop      
  027708  bsr.w    $27366                     ; kof_cria_objeto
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
  02779C  bsr.w    $2d808                     ; relogio_digitos_pequenos
loc_0277A0:
  0277A0  rts      

; ----------------------------------------------------------------------
motor_027a98:   ; $027A98
  027A98  move.w   #$7055, d2
  027A9C  tst.b    $170(a4)                   ; o.cpu
  027AA0  beq.b    $27aa6
  027AA2  move.w   #$7375, d2
loc_027AA6:
  027AA6  lea.l    $b3cf4.l, a0
  027AAC  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AB0  move.w   #$70f6, d2
  027AB4  tst.b    $170(a4)                   ; o.cpu
  027AB8  beq.b    $27abe
  027ABA  move.w   #$7416, d2
loc_027ABE:
  027ABE  lea.l    $b3d19.l, a0
  027AC4  btst.b   #$0, $6bf2(a5)
  027ACA  beq.b    $27ad2
  027ACC  lea.l    $b3d23.l, a0
loc_027AD2:
  027AD2  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AD6  move.w   #$7156, d2
  027ADA  tst.b    $170(a4)                   ; o.cpu
  027ADE  beq.b    $27ae4
  027AE0  move.w   #$7476, d2
loc_027AE4:
  027AE4  lea.l    $b3d14.l, a0
  027AEA  btst.b   #$0, $6bf2(a5)
  027AF0  beq.b    $27af8
  027AF2  lea.l    $b3d1e.l, a0
loc_027AF8:
  027AF8  jsr      $72e4.w                    ; fix_texto_com_posicao
  027AFC  bsr.w    $27c18                     ; motor_027c18
  027B00  bsr.w    $27b12                     ; motor_027b12
  027B04  bsr.w    $27b72                     ; motor_027b72
  027B08  bsr.w    $27bd4                     ; motor_027bd4
  027B0C  jmp      $34a8.l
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
motor_027b12:   ; $027B12
  027B12  move.w   #$7058, d2
  027B16  tst.b    $170(a4)                   ; o.cpu
  027B1A  beq.b    $27b20
  027B1C  move.w   #$7378, d2
loc_027B20:
  027B20  lea.l    $b3d04.l, a0
  027B26  jsr      $72e4.w                    ; fix_texto_com_posicao
  027B2A  moveq    #$0, d0
  027B2C  move.b   -$7f64(a5), d0
  027B30  cmpi.b   #$5, $2849(a5)
  027B36  beq.b    $27b3c
  027B38  move.b   -$7f64(a5), d0
loc_027B3C:
  027B3C  lea.l    $b404e.l, a0
  027B42  move.w   #$70b9, d2
  027B46  move.b   #$2, $64fc(a5)
  027B4C  tst.b    $170(a4)                   ; o.cpu
  027B50  beq.b    $27b5c
  027B52  move.w   #$73d9, d2
  027B56  move.b   #$3, $64fc(a5)
loc_027B5C:
  027B5C  add.w    d0, d0
  027B5E  move.w   (a0, d0.w), d0
  027B62  adda.w   d0, a0
  027B64  subq.w   #$2, a0
  027B66  jsr      $72e4.w                    ; fix_texto_com_posicao
  027B6A  move.b   #$ff, $64fc(a5)
  027B70  rts      

; ----------------------------------------------------------------------
motor_027b72:   ; $027B72
  027B72  moveq    #$0, d2
  027B74  move.w   #$70fb, d2
  027B78  tst.b    $170(a4)                   ; o.cpu
  027B7C  beq.b    $27b82
  027B7E  move.w   #$741b, d2
loc_027B82:
  027B82  lea.l    -$7f68(a5), a0
  027B86  moveq    #$2, d7
loc_027B88:
  027B88  move.l   d2, d3
  027B8A  moveq    #$0, d0
  027B8C  move.w   #$2400, d0
  027B90  tst.b    $170(a4)                   ; o.cpu
  027B94  beq.b    $27b9a
  027B96  move.w   #$3400, d0
loc_027B9A:
  027B9A  move.b   (a0)+, d0
  027B9C  swap     d3
  027B9E  or.l     d3, d0
  027BA0  move.l   d0, $3c0000.l
  027BA6  addi.l   #$10100, d0
  027BAC  move.l   d0, $3c0000.l
  027BB2  addi.l   #$1f0100, d0
  027BB8  move.l   d0, $3c0000.l
  027BBE  addi.l   #$10100, d0
  027BC4  move.l   d0, $3c0000.l
  027BCA  addi.w   #$40, d2
  027BCE  dbra     d7, $27b88
  027BD2  rts      

; ----------------------------------------------------------------------
motor_027bd4:   ; $027BD4
  027BD4  moveq    #$0, d2
  027BD6  move.w   #$705b, d2
  027BDA  tst.b    $170(a4)                   ; o.cpu
  027BDE  beq.b    $27be4
  027BE0  move.w   #$737b, d2
loc_027BE4:
  027BE4  lea.l    -$7f63(a5), a0
  027BE8  moveq    #$0, d0
  027BEA  move.b   (a0), d0
  027BEC  add.w    d0, d0
  027BEE  add.w    d0, d0
  027BF0  lea.l    $b4d48.l, a0
  027BF6  movea.l  (a0, d0.w), a0
  027BFA  move.b   #$2, $64fc(a5)
  027C00  tst.b    $170(a4)                   ; o.cpu
  027C04  beq.b    $27c0c
  027C06  move.b   #$3, $64fc(a5)
loc_027C0C:
  027C0C  jsr      $72e4.w                    ; fix_texto_com_posicao
  027C10  move.b   #$ff, $64fc(a5)
  027C16  rts      

; ----------------------------------------------------------------------
motor_027c18:   ; $027C18
  027C18  move.l   -$7f6c(a5), d6
  027C1C  moveq    #$0, d7
loc_027C1E:
  027C1E  subi.l   #$1770, d6
  027C24  bmi.b    $27c30
  027C26  moveq    #$1, d0
  027C28  andi.b   #$e0, ccr
  027C2C  abcd.b   d0, d7
  027C2E  bra.b    $27c1e
loc_027C30:
  027C30  addi.l   #$1770, d6
  027C36  move.w   #$70b6, d2
  027C3A  tst.b    $170(a4)                   ; o.cpu
  027C3E  beq.b    $27c44
  027C40  move.w   #$73d6, d2
loc_027C44:
  027C44  bsr.w    $27c9c                     ; motor_027c9c
  027C48  moveq    #$0, d7
loc_027C4A:
  027C4A  subi.l   #$64, d6
  027C50  bmi.b    $27c5c
  027C52  moveq    #$1, d0
  027C54  andi.b   #$e0, ccr
  027C58  abcd.b   d0, d7
  027C5A  bra.b    $27c4a
loc_027C5C:
  027C5C  addi.l   #$64, d6
  027C62  move.w   #$7116, d2
  027C66  tst.b    $170(a4)                   ; o.cpu
  027C6A  beq.b    $27c70
  027C6C  move.w   #$7436, d2
loc_027C70:
  027C70  bsr.w    $27c9c                     ; motor_027c9c
  027C74  moveq    #$0, d7
loc_027C76:
  027C76  subi.l   #$1, d6
  027C7C  bmi.b    $27c88
  027C7E  moveq    #$1, d0
  027C80  andi.b   #$e0, ccr
  027C84  abcd.b   d0, d7
  027C86  bra.b    $27c76
loc_027C88:
  027C88  move.w   #$7176, d2
  027C8C  tst.b    $170(a4)                   ; o.cpu
  027C90  beq.b    $27c96
  027C92  move.w   #$7496, d2
loc_027C96:
  027C96  bsr.w    $27c9c                     ; motor_027c9c
  027C9A  rts      

; ----------------------------------------------------------------------
motor_027c9c:   ; $027C9C
  027C9C  movem.l  d6, -(a7)
  027CA0  move.w   d2, d0
  027CA2  swap     d0
  027CA4  move.w   #$a300, d0
  027CA8  btst.b   #$0, $6bf2(a5)
  027CAE  beq.b    $27cb4
  027CB0  move.w   #$c300, d0
loc_027CB4:
  027CB4  move.w   d7, d1
  027CB6  move.l   #$200000, d2
  027CBC  jsr      $716a.l                    ; motor_00716a
  027CC2  movem.l  (a7)+, d6
  027CC6  rts      

; ----------------------------------------------------------------------
kof_inicio:   ; $027CC8
  027CC8  move.w   #$4af, d0
  027CCC  jsr      $7a98.w                    ; play_sound
  027CD0  lea.l    $5a74.l, a0
  027CD6  move.w   #$e500, d0
  027CDA  jsr      $3434.l                    ; spawn_object
  027CE0  move.l   a4, $84(a1)
  027CE4  lea.l    $29fca(pc), a2
  027CE8  nop      
  027CEA  move.l   a2, $c2(a1)
  027CEE  move.w   #$6, $d2(a1)
  027CF4  move.w   #$0, $d4(a1)
  027CFA  move.w   #$3f, $d6(a1)
  027D00  move.w   #$101, $d8(a1)
  027D06  move.l   a1, $88(a4)
  027D0A  move.l   #$27d12, (a4)              ; -> kof_espera_fundo_clarear
  027D10  rts      

; ----------------------------------------------------------------------
kof_espera_fundo_clarear:   ; $027D12
  027D12  movea.l  $88(a4), a0
  027D16  cmpi.b   #$ff, $d8(a0)
  027D1C  beq.b    $27d20
  027D1E  rts      
loc_027D20:
  027D20  move.w   #$1, $d2(a4)               ; o.acao_a
  027D26  move.l   #$27d2c, (a4)              ; -> kof_cria_metade_1

; ----------------------------------------------------------------------
kof_cria_metade_1:   ; $027D2C
  027D2C  subi.w   #$1, $d2(a4)               ; o.acao_a
  027D32  bmi.b    $27d36
  027D34  rts      
loc_027D36:
  027D36  lea.l    $28292(pc), a0
  027D3A  nop      
  027D3C  bsr.w    $27366                     ; kof_cria_objeto
  027D40  lea.l    $e12e2.l, a2
  027D46  moveq    #$0, d0
  027D48  move.w   #$b8, d1
  027D4C  move.w   #$fff0, d2
  027D50  moveq    #$8, d3
  027D52  moveq    #$6, d4
  027D54  move.w   #$540, d5
  027D58  bsr.w    $27338                     ; kof_cria_camada
  027D5C  bset.b   #$5, $90(a1)
  027D62  lea.l    $e14e2.l, a2
  027D68  moveq    #$2, d0
  027D6A  move.w   #$ff28, d1
  027D6E  move.w   #$ff80, d2
  027D72  moveq    #$8, d3
  027D74  moveq    #$3, d4
  027D76  move.w   #$f40, d5
  027D7A  bsr.w    $27338                     ; kof_cria_camada
  027D7E  bset.b   #$5, $90(a1)
  027D84  move.w   #$2, $d2(a4)               ; o.acao_a
  027D8A  move.l   #$27d94, (a4)              ; -> kof_metade_1_entra
  027D90  bra.w    $28092                     ; kof_pular_com_botao_a

; ----------------------------------------------------------------------
kof_metade_1_entra:   ; $027D94
  027D94  subi.w   #$14, $30cc(a5)
  027D9A  addi.w   #$14, $32cc(a5)
  027DA0  subi.w   #$1, $d2(a4)               ; o.acao_a
  027DA6  bpl.w    $28092                     ; kof_pular_com_botao_a
  027DAA  lea.l    $e13e2.l, a2
  027DB0  moveq    #$1, d0
  027DB2  move.w   #$ffec, d1
  027DB6  move.w   #$fff0, d2
  027DBA  moveq    #$8, d3
  027DBC  moveq    #$6, d4
  027DBE  move.w   #$a40, d5
  027DC2  bsr.w    $27338                     ; kof_cria_camada
  027DC6  bset.b   #$5, $90(a1)
  027DCC  lea.l    $e1572.l, a2
  027DD2  moveq    #$3, d0
  027DD4  move.w   #$fed4, d1
  027DD8  move.w   #$ff80, d2
  027DDC  moveq    #$8, d3
  027DDE  moveq    #$3, d4
  027DE0  move.w   #$1440, d5
  027DE4  bsr.w    $27338                     ; kof_cria_camada
  027DE8  bset.b   #$5, $90(a1)
  027DEE  move.w   #$8, $d2(a4)               ; o.acao_a
  027DF4  move.l   #$27dfe, (a4)              ; -> kof_duas_metades_entram
  027DFA  bra.w    $28092                     ; kof_pular_com_botao_a

; ----------------------------------------------------------------------
kof_duas_metades_entram:   ; $027DFE
  027DFE  subi.w   #$14, $30cc(a5)
  027E04  subi.w   #$14, $31cc(a5)
  027E0A  addi.w   #$14, $32cc(a5)
  027E10  addi.w   #$14, $33cc(a5)
  027E16  subi.w   #$1, $d2(a4)               ; o.acao_a
  027E1C  bpl.w    $28092                     ; kof_pular_com_botao_a
  027E20  move.w   #$fff0, $30cc(a5)
  027E26  move.w   #$ff60, $31cc(a5)
  027E2C  move.w   #$fff0, $32cc(a5)
  027E32  move.w   #$ff60, $33cc(a5)
  027E38  move.w   #$6, $d2(a4)               ; o.acao_a
  027E3E  move.l   #$27e44, (a4)              ; -> kof_parado

; ----------------------------------------------------------------------
kof_parado:   ; $027E44
  027E44  subi.w   #$1, $d2(a4)               ; o.acao_a
  027E4A  bpl.w    $28092                     ; kof_pular_com_botao_a
  027E4E  move.w   #$2, $d2(a4)               ; o.acao_a
  027E54  move.l   #$27e5a, (a4)              ; -> kof_parado_2

; ----------------------------------------------------------------------
kof_parado_2:   ; $027E5A
  027E5A  subi.w   #$1, $d2(a4)               ; o.acao_a
  027E60  bpl.w    $28092                     ; kof_pular_com_botao_a
  027E64  move.l   #$27e7e, (a4)              ; -> kof_encolhe
  027E6A  move.w   #$fc, d0
  027E6E  move.w   d0, $3120(a5)
  027E72  move.w   d0, $3220(a5)
  027E76  move.w   d0, $3320(a5)
  027E7A  move.w   d0, $3420(a5)

; ----------------------------------------------------------------------
kof_encolhe:   ; $027E7E
  027E7E  move.w   #$10, d0
  027E82  sub.w    d0, $3120(a5)
  027E86  sub.w    d0, $3220(a5)
  027E8A  sub.w    d0, $3320(a5)
  027E8E  sub.w    d0, $3420(a5)
  027E92  subi.w   #$808, $30e2(a5)
  027E98  subi.w   #$808, $31e2(a5)
  027E9E  subi.w   #$808, $32e2(a5)
  027EA4  subi.w   #$808, $33e2(a5)
  027EAA  cmpi.b   #$af, $33e2(a5)
  027EB0  beq.b    $27eb6
  027EB2  bra.w    $28092                     ; kof_pular_com_botao_a
loc_027EB6:
  027EB6  move.l   #$27ebc, (a4)              ; -> kof_encolhe_rapido

; ----------------------------------------------------------------------
kof_encolhe_rapido:   ; $027EBC
  027EBC  move.w   #$20, d0
  027EC0  sub.w    d0, $3120(a5)
  027EC4  sub.w    d0, $3220(a5)
  027EC8  sub.w    d0, $3320(a5)
  027ECC  sub.w    d0, $3420(a5)
  027ED0  subi.w   #$1010, $30e2(a5)
  027ED6  subi.w   #$1010, $31e2(a5)
  027EDC  subi.w   #$1010, $32e2(a5)
  027EE2  subi.w   #$1010, $33e2(a5)
  027EE8  cmpi.b   #$7f, $33e2(a5)
  027EEE  beq.b    $27ef4
  027EF0  bra.w    $28092                     ; kof_pular_com_botao_a
loc_027EF4:
  027EF4  move.l   #$27efa, (a4)              ; -> kof_estreita

; ----------------------------------------------------------------------
kof_estreita:   ; $027EFA
  027EFA  subi.b   #$10, $30e2(a5)
  027F00  subi.b   #$10, $31e2(a5)
  027F06  subi.b   #$10, $32e2(a5)
  027F0C  subi.b   #$10, $33e2(a5)
  027F12  cmpi.b   #$20, $30e2(a5)
  027F18  blt.b    $27f1e
  027F1A  bra.w    $28092                     ; kof_pular_com_botao_a
loc_027F1E:
  027F1E  move.b   #$1, $30e2(a5)
  027F24  move.b   #$1, $31e2(a5)
  027F2A  move.b   #$1, $32e2(a5)
  027F30  move.b   #$1, $33e2(a5)
  027F36  move.l   #$27f40, (a4)              ; -> kof_estreita_fim
  027F3C  bra.w    $28092                     ; kof_pular_com_botao_a

; ----------------------------------------------------------------------
kof_estreita_fim:   ; $027F40
  027F40  clr.b    $30e2(a5)
  027F44  clr.b    $31e2(a5)
  027F48  clr.b    $32e2(a5)
  027F4C  clr.b    $33e2(a5)
  027F50  move.l   #$27f5a, (a4)              ; -> kof_apaga_letras
  027F56  bra.w    $28092                     ; kof_pular_com_botao_a

; ----------------------------------------------------------------------
kof_apaga_letras:   ; $027F5A
  027F5A  ori.b    #$1, $3144(a5)
  027F60  ori.b    #$1, $3244(a5)
  027F66  ori.b    #$1, $3344(a5)
  027F6C  ori.b    #$1, $3444(a5)
  027F72  move.l   #$27f7c, (a4)              ; -> kof_cria_grade
  027F78  bra.w    $28092                     ; kof_pular_com_botao_a

; ----------------------------------------------------------------------
kof_cria_grade:   ; $027F7C
  027F7C  lea.l    $28116(pc), a0
  027F80  nop      
  027F82  bsr.w    $27366                     ; kof_cria_objeto
  027F86  lea.l    $28178(pc), a0
  027F8A  nop      
  027F8C  bsr.w    $27366                     ; kof_cria_objeto
  027F90  lea.l    $2819e(pc), a0
  027F94  nop      
  027F96  bsr.w    $27366                     ; kof_cria_objeto
  027F9A  lea.l    $281c4(pc), a0
  027F9E  nop      
  027FA0  bsr.w    $27366                     ; kof_cria_objeto
  027FA4  lea.l    $282de(pc), a0
  027FA8  nop      
  027FAA  bsr.w    $27366                     ; kof_cria_objeto
  027FAE  move.l   #$27fb4, (a4)              ; -> kof_espera_grade_crescer

; ----------------------------------------------------------------------
kof_espera_grade_crescer:   ; $027FB4
  027FB4  btst.b   #$0, $ce(a4)
  027FBA  beq.w    $28092                     ; kof_pular_com_botao_a
  027FBE  andi.b   #$7f, $3144(a5)
  027FC4  andi.b   #$7f, $3244(a5)
  027FCA  andi.b   #$7f, $3344(a5)
  027FD0  andi.b   #$7f, $3444(a5)
  027FD6  move.w   #$4, $d2(a4)               ; o.acao_a
  027FDC  move.l   #$27fe2, (a4)              ; -> kof_espera_escurecer

; ----------------------------------------------------------------------
kof_espera_escurecer:   ; $027FE2
  027FE2  subi.w   #$1, $d2(a4)               ; o.acao_a
  027FE8  bpl.w    $28092                     ; kof_pular_com_botao_a
  027FEC  lea.l    $b3c2a.l, a0
  027FF2  move.w   #$3f, $592e(a5)
  027FF8  jsr      $4ff4.l                    ; paletas_soma_brilho
  027FFE  move.w   #$2, $d2(a4)               ; o.acao_a
  028004  move.l   #$2800a, (a4)              ; -> kof_grade_preta

; ----------------------------------------------------------------------
kof_grade_preta:   ; $02800A
  02800A  subi.w   #$1, $d2(a4)               ; o.acao_a
  028010  bpl.w    $28092                     ; kof_pular_com_botao_a
  028014  ori.b    #$1, $3544(a5)
  02801A  lea.l    $b3c2a.l, a0
  028020  move.w   #$ffc1, $592e(a5)
  028026  jsr      $4ff4.l                    ; paletas_soma_brilho
  02802C  move.w   #$2, $d2(a4)               ; o.acao_a
  028032  move.l   #$28038, (a4)              ; -> kof_grade_branca_e_clarao

; ----------------------------------------------------------------------
kof_grade_branca_e_clarao:   ; $028038
  028038  subi.w   #$1, $d2(a4)               ; o.acao_a
  02803E  bpl.w    $28092                     ; kof_pular_com_botao_a
  028042  move.w   #$7fff, $5936(a5)
  028048  lea.l    $b3c2a.l, a0
  02804E  clr.w    $592e(a5)
  028052  jsr      $4ff4.l                    ; paletas_soma_brilho
  028058  lea.l    $e2742.l, a2
  02805E  moveq    #$0, d0
  028060  move.w   #$ffe0, d1
  028064  move.w   #$0, d2
  028068  moveq    #$f, d3
  02806A  moveq    #$b, d4
  02806C  move.w   #$f40, d5
  028070  bsr.w    $27338                     ; kof_cria_camada
  028074  lea.l    $e2a42.l, a2
  02807A  moveq    #$1, d0
  02807C  move.w   #$fff0, d1
  028080  move.w   #$0, d2
  028084  moveq    #$11, d3
  028086  moveq    #$b, d4
  028088  move.w   #$1440, d5
  02808C  bsr.w    $27338                     ; kof_cria_camada
  028090  bra.b    $280aa
        ; ...
loc_0280AA:
  0280AA  ori.b    #$1, $3344(a5)
  0280B0  bset.b   #$4, $5ce(a5)
  0280B6  ori.b    #$1, $3444(a5)
  0280BC  move.l   #$280c4, (a4)              ; -> kof_fim
  0280C2  rts      

; ----------------------------------------------------------------------
kof_pular_com_botao_a:   ; $028092
  028092  move.b   $5a83(a5), d0
  028096  btst.b   #$4, d0
  02809A  bne.b    $2809e
  02809C  rts      
loc_02809E:
  02809E  ori.b    #$1, $3144(a5)
  0280A4  ori.b    #$1, $3244(a5)
  0280AA  ori.b    #$1, $3344(a5)
  0280B0  bset.b   #$4, $5ce(a5)
  0280B6  ori.b    #$1, $3444(a5)
  0280BC  move.l   #$280c4, (a4)              ; -> kof_fim
  0280C2  rts      

; ----------------------------------------------------------------------
kof_fim:   ; $0280C4
  0280C4  move.b   #$1, $3344(a5)
  0280CA  move.b   #$1, $3444(a5)
  0280D0  bset.b   #$0, $5ce(a5)
  0280D6  jmp      $34a8.w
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
grade_parte_f5:   ; $028116
  028116  move.w   #$f5, $72(a4)              ; o.acao
  02811C  move.w   #$a0, $18(a4)              ; o.x
  028122  move.w   #$6d, $1c(a4)
  028128  move.w   #$1783, $2e(a4)
  02812E  move.l   #$28136, (a4)              ; -> grade_cresce
  028134  bra.b    $28168                     ; grade_mostra

; ----------------------------------------------------------------------
grade_cresce:   ; $028136
  028136  addi.w   #$804, $2e(a4)
  02813C  cmpi.b   #$7f, $2e(a4)
  028142  bne.b    $28168                     ; grade_mostra
  028144  move.l   #$2814a, (a4)              ; -> grade_cresce_rapido

; ----------------------------------------------------------------------
grade_cresce_rapido:   ; $02814A
  02814A  addi.w   #$200c, $2e(a4)
  028150  cmpi.b   #$ff, $2e(a4)
  028156  bne.b    $28168                     ; grade_mostra
  028158  move.l   #$28168, (a4)              ; -> grade_mostra
  02815E  movea.l  $84(a4), a0                ; o.pai
  028162  bset.b   #$0, $ce(a0)

; ----------------------------------------------------------------------
grade_mostra:   ; $028168
  028168  btst.b   #$4, $5ce(a5)
  02816E  beq.w    $2732e                     ; kof_mostra_sprite
  028172  jmp      $34a8.l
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
grade_parte_f4:   ; $028178
  028178  move.w   #$f4, $72(a4)              ; o.acao
  02817E  move.w   #$a0, $18(a4)              ; o.x
  028184  move.w   #$6d, $1c(a4)
  02818A  move.w   #$1783, $2e(a4)
  028190  move.b   #$1, $d4(a4)               ; o.acao_b
  028196  move.l   #$28136, (a4)              ; -> grade_cresce
  02819C  bra.b    $28168                     ; grade_mostra

; ----------------------------------------------------------------------
grade_parte_f6:   ; $02819E
  02819E  move.w   #$f6, $72(a4)              ; o.acao
  0281A4  move.w   #$a0, $18(a4)              ; o.x
  0281AA  move.w   #$6d, $1c(a4)
  0281B0  move.w   #$1783, $2e(a4)
  0281B6  move.b   #$2, $d4(a4)               ; o.acao_b
  0281BC  move.l   #$28136, (a4)              ; -> grade_cresce
  0281C2  bra.b    $28168                     ; grade_mostra

; ----------------------------------------------------------------------
grade_parte_f7:   ; $0281C4
  0281C4  move.w   #$f7, $72(a4)              ; o.acao
  0281CA  move.w   #$a0, $18(a4)              ; o.x
  0281D0  move.w   #$69, $1c(a4)
  0281D6  move.w   #$1783, $2e(a4)
  0281DC  move.b   #$3, $d4(a4)               ; o.acao_b
  0281E2  move.l   #$28136, (a4)              ; -> grade_cresce
  0281E8  bra.w    $28168                     ; grade_mostra

; ----------------------------------------------------------------------
luz_passa_duas_vezes:   ; $028292
  028292  move.w   #$e30, d1
  028296  move.w   #$80, d2
  02829A  add.b    $d2(a4), d1                ; o.acao_a
  02829E  moveq    #$0, d3
  0282A0  jsr      $4de0.l                    ; paletas_carrega_seguidas
  0282A6  addi.b   #$1, $d2(a4)               ; o.acao_a
  0282AC  cmpi.b   #$f, $d2(a4)               ; o.acao_a
  0282B2  beq.b    $282b6
  0282B4  rts      
loc_0282B6:
  0282B6  clr.b    $d2(a4)                    ; o.acao_a
  0282BA  addi.b   #$1, $d4(a4)               ; o.acao_b
  0282C0  cmpi.b   #$2, $d4(a4)               ; o.acao_b
  0282C6  bge.b    $282ca
  0282C8  rts      
loc_0282CA:
  0282CA  move.w   #$e30, d1
  0282CE  move.w   #$80, d2
  0282D2  moveq    #$0, d3
  0282D4  jsr      $4de0.l                    ; paletas_carrega_seguidas
  0282DA  jmp      $34a8.w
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
luz_passa_duas_vezes_2:   ; $0282DE
  0282DE  move.w   #$e30, d1
  0282E2  move.w   #$80, d2
  0282E6  add.b    $d2(a4), d1                ; o.acao_a
  0282EA  moveq    #$0, d3
  0282EC  jsr      $4de0.l                    ; paletas_carrega_seguidas
  0282F2  addi.b   #$1, $d2(a4)               ; o.acao_a
  0282F8  cmpi.b   #$f, $d2(a4)               ; o.acao_a
  0282FE  beq.b    $28302
  028300  rts      
loc_028302:
  028302  bra.b    $282b6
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
loc_0282B6:
  0282B6  clr.b    $d2(a4)                    ; o.acao_a
  0282BA  addi.b   #$1, $d4(a4)               ; o.acao_b
  0282C0  cmpi.b   #$2, $d4(a4)               ; o.acao_b
  0282C6  bge.b    $282ca
  0282C8  rts      
loc_0282CA:
  0282CA  move.w   #$e30, d1
  0282CE  move.w   #$80, d2
  0282D2  moveq    #$0, d3
  0282D4  jsr      $4de0.l                    ; paletas_carrega_seguidas
  0282DA  jmp      $34a8.w
