; KOF'98 (68000), rotinas de order_select. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
paineis_entram:   ; $02AA2A
  02AA2A  btst.b   #$0, $2849(a5)
  02AA30  beq.w    $2aaa0                     ; paineis_no_lugar
  02AA34  cmpi.b   #$7, $2849(a5)
  02AA3A  beq.w    $2aaa0                     ; paineis_no_lugar
  02AA3E  move.w   $d2(a4), d0                ; o.acao_a
  02AA42  add.w    d0, d0
  02AA44  lea.l    $2aab8(pc), a0
  02AA48  nop      
  02AA4A  move.w   (a0, d0.w), d0
  02AA4E  sub.w    d0, $32cc(a5)
  02AA52  add.w    d0, $33cc(a5)
  02AA56  addi.w   #$1, $d2(a4)               ; o.acao_a
  02AA5C  cmpi.w   #$6, $d2(a4)               ; o.acao_a
  02AA62  beq.b    $2aa66
  02AA64  rts      
loc_02AA66:
  02AA66  move.l   #$2aa6e, (a4)              ; -> paineis_entram_voltam
  02AA6C  rts      

; ----------------------------------------------------------------------
paineis_entram_voltam:   ; $02AA6E
  02AA6E  addi.w   #$10, $32cc(a5)
  02AA74  subi.w   #$10, $33cc(a5)
  02AA7A  tst.w    $32cc(a5)
  02AA7E  bpl.w    $2aa84
  02AA82  rts      
loc_02AA84:
  02AA84  move.l   #$2aa8c, (a4)              ; -> paineis_entram_param
  02AA8A  rts      

; ----------------------------------------------------------------------
paineis_entram_param:   ; $02AA8C
  02AA8C  move.w   #$0, $32cc(a5)
  02AA92  move.w   #$ff40, $33cc(a5)
  02AA98  move.l   #$2aaa0, (a4)              ; -> paineis_no_lugar
  02AA9E  rts      

; ----------------------------------------------------------------------
paineis_no_lugar:   ; $02AAA0
  02AAA0  move.w   #$fff0, $32cc(a5)
  02AAA6  move.w   #$ff50, $33cc(a5)
  02AAAC  bset.b   #$5, $5cf(a5)
  02AAB2  jmp      $34a8.l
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
paineis_abrem:   ; $02AAC4
  02AAC4  move.w   #$3, $d2(a4)               ; o.acao_a
  02AACA  move.l   #$2aad0, (a4)              ; -> paineis_abrem_recuo

; ----------------------------------------------------------------------
paineis_abrem_recuo:   ; $02AAD0
  02AAD0  subi.w   #$a, $32cc(a5)
  02AAD6  addi.w   #$a, $33cc(a5)
  02AADC  subi.w   #$1, $d2(a4)               ; o.acao_a
  02AAE2  bmi.b    $2aae6
  02AAE4  rts      
loc_02AAE6:
  02AAE6  move.l   #$2aaee, (a4)              ; -> paineis_abrem_2
  02AAEC  rts      

; ----------------------------------------------------------------------
paineis_abrem_2:   ; $02AAEE
  02AAEE  move.w   #$5, $d2(a4)               ; o.acao_a
  02AAF4  move.l   #$2aafa, (a4)              ; -> paineis_abrem_avanco

; ----------------------------------------------------------------------
paineis_abrem_avanco:   ; $02AAFA
  02AAFA  addi.w   #$10, $32cc(a5)
  02AB00  subi.w   #$10, $33cc(a5)
  02AB06  subi.w   #$1, $d2(a4)               ; o.acao_a
  02AB0C  bmi.b    $2ab10
  02AB0E  rts      
loc_02AB10:
  02AB10  move.l   #$2ab18, (a4)              ; -> paineis_abertos
  02AB16  rts      

; ----------------------------------------------------------------------
paineis_abertos:   ; $02AB18
  02AB18  move.w   #$8, $32cc(a5)
  02AB1E  move.w   #$ff38, $33cc(a5)
  02AB24  bset.b   #$2, $5ca(a5)
  02AB2A  jmp      $34a8.l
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
ordem_prepara:   ; $02AFFC
  02AFFC  btst.b   #$7, $6d44(a5)
  02B002  beq.b    $2b018
  02B004  cmpi.b   #$3, $27f2(a5)
  02B00A  bge.b    $2b018
  02B00C  bset.b   #$5, $6d44(a5)
  02B012  bne.b    $2b018
  02B014  bra.w    $2ab30
loc_02B018:
  02B018  clr.b    $2784(a5)
  02B01C  ori.b    #$10, $6be6(a5)
  02B022  jsr      $33d0.l                    ; limpa_objetos
  02B028  jsr      $7026.l                    ; limpa_fix
  02B02E  jsr      $c004c8.l
  02B034  jsr      $7c58.l                    ; desliga_planos
  02B03A  jsr      $3998.l                    ; limpa_sprites
  02B040  bsr.w    $2d9aa                     ; tela_zera_2
  02B044  move.w   #$43c0, $3070(a5)
  02B04A  move.w   #$4b40, $3072(a5)
  02B050  move.w   #$1e, $3074(a5)
  02B056  move.w   #$1440, $307a(a5)
  02B05C  move.w   #$2980, $307c(a5)
  02B062  move.w   #$55, $307e(a5)
  02B068  ori.b    #$1, $3644(a5)
  02B06E  ori.b    #$1, $3744(a5)
  02B074  move.l   #$2b07e, $500(a5)
  02B07C  rts      
        ; ...
loc_02AB30:
  02AB30  clr.l    $5c2(a5)
  02AB34  clr.l    $5ce(a5)
  02AB38  moveq    #$0, d0
  02AB3A  bsr.w    $2da20                     ; times_vencidos_conta
  02AB3E  cmpi.b   #$5, d0
  02AB42  blt.b    $2ab5a
  02AB44  moveq    #$5, d1
  02AB46  bsr.w    $296a4                     ; sorteia_ate
  02AB4A  andi.l   #$7, d0
  02AB50  move.w   $6bf0(a5), d1
  02AB54  bclr.b   d0, d1
  02AB56  move.w   d1, $6bf0(a5)
loc_02AB5A:
  02AB5A  lea.l    $5adc.l, a0
  02AB60  move.w   #$3500, d0
  02AB64  jsr      $3434.l                    ; spawn_object
  02AB6A  move.l   a4, $84(a1)
  02AB6E  move.l   #$2afb8, $c2(a1)
  02AB76  move.w   #$1, $d2(a1)
  02AB7C  move.w   #$8, $d4(a1)
  02AB82  move.w   #$0, $d6(a1)
  02AB88  move.b   #$1, $d8(a1)
  02AB8E  move.b   $d8(a1), $d9(a1)
  02AB94  move.l   a1, $8c(a4)
  02AB98  move.l   #$2aba0, $500(a5)
  02ABA0  movea.l  $8c(a4), a0
  02ABA4  cmpi.b   #$ff, $d8(a0)
  02ABAA  beq.b    $2abae
  02ABAC  rts      
loc_02ABAE:
  02ABAE  lea.l    $2afb8(pc), a0
  02ABB2  nop      
  02ABB4  move.w   #$8, $592e(a5)
  02ABBA  jsr      $4ff4.l                    ; paletas_soma_brilho
  02ABC0  lea.l    $e85a2.l, a0
  02ABC6  move.w   #$94, d0
  02ABCA  movea.l  (a0, d0.w), a2
  02ABCE  moveq    #$2, d0
  02ABD0  move.w   #$a0, d1
  02ABD4  moveq    #$0, d2
  02ABD6  moveq    #$d, d3
  02ABD8  moveq    #$d, d4
  02ABDA  move.w   #$1440, d5
  02ABDE  bsr.w    $27338                     ; camada_cria
  02ABE2  lea.l    $e84b2.l, a2
  02ABE8  moveq    #$3, d0
  02ABEA  move.w   #$fff8, d1
  02ABEE  move.w   #$ff58, d2
  02ABF2  moveq    #$12, d3
  02ABF4  moveq    #$2, d4
  02ABF6  move.w   #$4b40, d5
  02ABFA  bsr.w    $27338                     ; camada_cria
  02ABFE  ori.b    #$21, $3444(a5)
  02AC04  lea.l    $285b(a5), a0
  02AC08  lea.l    $284a(a5), a1
  02AC0C  btst.b   #$0, $27f2(a5)
  02AC12  bne.b    $2ac1c
  02AC14  lea.l    $284a(a5), a0
  02AC18  lea.l    $285b(a5), a1
loc_02AC1C:
  02AC1C  move.l   a1, $88(a4)
  02AC20  move.l   a0, $8c(a4)
  02AC24  move.w   #$a48, d1
  02AC28  tst.b    $7(a0)
  02AC2C  beq.b    $2ac32
  02AC2E  move.w   #$a58, d1
loc_02AC32:
  02AC32  move.w   d1, $d8(a4)                ; o.acao_d
  02AC36  move.w   #$18, d2
  02AC3A  move.w   #$7, d3
  02AC3E  jsr      $4de0.l                    ; paletas_carrega_seguidas
  02AC44  move.w   #$6e6, d0
  02AC48  jsr      $7a98.w                    ; play_sound
  02AC4C  lea.l    $2ac6c(pc), a0
  02AC50  nop      
  02AC52  bsr.w    $27366                     ; obj_cria
  02AC56  move.l   #$2ac5e, $500(a5)
  02AC5E  btst.b   #$0, $5c2(a5)
  02AC64  bne.b    $2ac68
  02AC66  rts      
loc_02AC68:
  02AC68  bra.w    $2b018

; ----------------------------------------------------------------------
ordem_monta_fundo:   ; $02B07E
  02B07E  move.b   #$1, $3644(a5)
  02B084  move.b   #$1, $3744(a5)
  02B08A  clr.b    $284d(a5)
  02B08E  clr.b    $285e(a5)
  02B092  lea.l    $e1f62.l, a2
  02B098  moveq    #$0, d0
  02B09A  moveq    #$0, d1
  02B09C  moveq    #$0, d2
  02B09E  moveq    #$13, d3
  02B0A0  moveq    #$d, d4
  02B0A2  move.w   #$40, d5
  02B0A6  bsr.w    $27338                     ; camada_cria
  02B0AA  move.b   #$78, $30(a1)
  02B0B0  lea.l    $2afe8(pc), a0
  02B0B4  jsr      $4d50.l                    ; paletas_carrega_lista
  02B0BA  lea.l    $e23c2.l, a2
  02B0C0  moveq    #$2, d0
  02B0C2  move.w   #$fff0, d1
  02B0C6  btst.b   #$0, $2849(a5)
  02B0CC  beq.b    $2b0da
  02B0CE  cmpi.b   #$7, $2849(a5)
  02B0D4  beq.b    $2b0da
  02B0D6  move.w   #$70, d1
loc_02B0DA:
  02B0DA  moveq    #$0, d2
  02B0DC  moveq    #$7, d3
  02B0DE  moveq    #$d, d4
  02B0E0  move.w   #$540, d5
  02B0E4  bsr.w    $27338                     ; camada_cria
  02B0E8  lea.l    $e2582.l, a2
  02B0EE  moveq    #$3, d0
  02B0F0  move.w   #$ff50, d1
  02B0F4  btst.b   #$0, $2849(a5)
  02B0FA  beq.b    $2b108
  02B0FC  cmpi.b   #$7, $2849(a5)
  02B102  beq.b    $2b108
  02B104  move.w   #$fed0, d1
loc_02B108:
  02B108  moveq    #$0, d2
  02B10A  moveq    #$7, d3
  02B10C  moveq    #$d, d4
  02B10E  move.w   #$7c0, d5
  02B112  bsr.w    $27338                     ; camada_cria
  02B116  move.b   #$1, $30(a1)
  02B11C  lea.l    $5a74.l, a0
  02B122  move.w   #$e500, d0
  02B126  movem.l  d1-d3/a2, -(a7)
  02B12A  jsr      $3434.l                    ; spawn_object
  02B130  movem.l  (a7)+, d1-d3/a2
  02B134  move.l   a4, $84(a1)
  02B138  move.l   #$b3c42, $c2(a1)
  02B140  move.w   #$a, $d2(a1)
  02B146  clr.w    $d4(a1)
  02B14A  move.w   #$3f, $d6(a1)
  02B150  move.w   #$101, $d8(a1)
  02B156  move.l   a1, $88(a4)
  02B15A  move.l   #$2b162, (a4)              ; -> ordem_espera_clarear
  02B160  rts      

; ----------------------------------------------------------------------
ordem_espera_clarear:   ; $02B162
  02B162  movea.l  $88(a4), a0
  02B166  cmpi.b   #$ff, $d8(a0)
  02B16C  beq.b    $2b170
  02B16E  rts      
loc_02B170:
  02B170  lea.l    $2aa2a(pc), a0
  02B174  bsr.w    $27366                     ; obj_cria
  02B178  move.l   #$2b180, $500(a5)

; ----------------------------------------------------------------------
ordem_espera_paineis:   ; $02B180
  02B180  btst.b   #$5, $5cf(a5)
  02B186  bne.b    $2b18a
  02B188  rts      
loc_02B18A:
  02B18A  lea.l    $2bd72(pc), a0
  02B18E  nop      
  02B190  bsr.w    $27366                     ; obj_cria
  02B194  move.w   #$5, $d2(a4)               ; o.acao_a
  02B19A  move.l   #$2b1a2, $500(a5)

; ----------------------------------------------------------------------
ordem_espera_5:   ; $02B1A2
  02B1A2  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B1A8  bmi.b    $2b1ac
  02B1AA  rts      
loc_02B1AC:
  02B1AC  move.l   #$2b1b4, $500(a5)

; ----------------------------------------------------------------------
ordem_espera_vs_e_cria_lutadores:   ; $02B1B4
  02B1B4  btst.b   #$0, $5ce(a5)
  02B1BA  bne.b    $2b1be
  02B1BC  rts      
loc_02B1BE:
  02B1BE  move.b   #$2, $d6(a4)               ; o.acao_c
  02B1C4  move.w   #$2000, d0
  02B1C8  lea.l    $2cf2c(pc), a0
  02B1CC  jsr      $3434.l                    ; spawn_object
  02B1D2  move.l   a4, $84(a1)
  02B1D6  move.b   #$0, $170(a1)
  02B1DC  lea.l    $284a(a5), a0
  02B1E0  move.l   a0, $c6(a1)
  02B1E4  lea.l    (a1), a2
  02B1E6  move.w   #$2000, d0
  02B1EA  lea.l    $2cf2c(pc), a0
  02B1EE  jsr      $3434.l                    ; spawn_object
  02B1F4  move.l   a4, $84(a1)
  02B1F8  lea.l    $285b(a5), a0
  02B1FC  move.l   a0, $c6(a1)
  02B200  move.b   #$1, $170(a1)
  02B206  lea.l    (a1), a3
  02B208  move.l   a3, $88(a2)
  02B20C  move.l   a2, $88(a3)
  02B210  lea.l    $2be06(pc), a0
  02B214  nop      
  02B216  bsr.w    $27366                     ; obj_cria
  02B21A  move.l   a2, $88(a1)
  02B21E  move.l   a3, $8c(a1)
  02B222  move.l   a1, $50(a2)
  02B226  bset.b   #$7, $3b(a1)
  02B22C  lea.l    $2c2be(pc), a0
  02B230  nop      
  02B232  bsr.w    $27366                     ; obj_cria
  02B236  move.l   a2, $88(a1)
  02B23A  move.l   a3, $8c(a1)
  02B23E  move.l   a1, $54(a2)
  02B242  bset.b   #$7, $3b(a1)
  02B248  lea.l    $2c6e0(pc), a0
  02B24C  nop      
  02B24E  bsr.w    $27366                     ; obj_cria
  02B252  move.l   a2, $88(a1)
  02B256  move.l   a3, $8c(a1)
  02B25A  move.l   a1, $58(a2)
  02B25E  bset.b   #$7, $3b(a1)
  02B264  lea.l    $2be06(pc), a0
  02B268  nop      
  02B26A  bsr.w    $27366                     ; obj_cria
  02B26E  move.l   a3, $88(a1)
  02B272  move.l   a2, $8c(a1)
  02B276  move.l   a1, $50(a3)
  02B27A  bset.b   #$7, $3b(a1)
  02B280  lea.l    $2c2be(pc), a0
  02B284  nop      
  02B286  bsr.w    $27366                     ; obj_cria
  02B28A  move.l   a3, $88(a1)
  02B28E  move.l   a2, $8c(a1)
  02B292  move.l   a1, $54(a3)
  02B296  bset.b   #$7, $3b(a1)
  02B29C  lea.l    $2c6e0(pc), a0
  02B2A0  nop      
  02B2A2  bsr.w    $27366                     ; obj_cria
  02B2A6  move.l   a3, $88(a1)
  02B2AA  move.l   a2, $8c(a1)
  02B2AE  move.l   a1, $58(a3)
  02B2B2  bset.b   #$7, $3b(a1)
  02B2B8  move.l   #$2b2c0, $500(a5)

; ----------------------------------------------------------------------
ordem_cria_titulo:   ; $02B2C0
  02B2C0  btst.b   #$1, $5ce(a5)
  02B2C6  bne.b    $2b2ca
  02B2C8  rts      
loc_02B2CA:
  02B2CA  lea.l    $e3682.l, a2
  02B2D0  moveq    #$1, d0
  02B2D2  moveq    #$a0, d1
  02B2D4  moveq    #$f8, d2
  02B2D6  moveq    #$7, d3
  02B2D8  moveq    #$5, d4
  02B2DA  move.w   #$3ec0, d5
  02B2DE  bsr.w    $27338                     ; camada_cria
  02B2E2  btst.b   #$0, $2849(a5)
  02B2E8  bne.b    $2b2f0
  02B2EA  ori.b    #$1, $3244(a5)
loc_02B2F0:
  02B2F0  ori.b    #$10, $3244(a5)
  02B2F6  ori.b    #$10, $3344(a5)
  02B2FC  ori.b    #$10, $3444(a5)
  02B302  move.w   #$ffc1, $592e(a5)
  02B308  lea.l    $2b79c(pc), a0
  02B30C  nop      
  02B30E  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B314  move.w   #$2, $d2(a4)               ; o.acao_a
  02B31A  move.l   #$2b320, (a4)              ; -> ordem_titulo_branco

; ----------------------------------------------------------------------
ordem_titulo_branco:   ; $02B320
  02B320  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B326  bmi.b    $2b32a
  02B328  rts      
loc_02B32A:
  02B32A  move.w   #$3f, $592e(a5)
  02B330  lea.l    $2b79c(pc), a0
  02B334  nop      
  02B336  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B33C  move.w   #$2, $d2(a4)               ; o.acao_a
  02B342  move.l   #$2b348, (a4)              ; -> ordem_titulo_preto

; ----------------------------------------------------------------------
ordem_titulo_preto:   ; $02B348
  02B348  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B34E  bmi.b    $2b352
  02B350  rts      
loc_02B352:
  02B352  clr.w    $592e(a5)
  02B356  lea.l    $2b79c(pc), a0
  02B35A  nop      
  02B35C  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B362  bset.b   #$6, $5cf(a5)
  02B368  move.w   #$20, $d2(a4)              ; o.acao_a
  02B36E  move.w   #$3c, $d4(a4)              ; o.acao_b
  02B374  tst.b    $10fd82.l
  02B37A  beq.b    $2b398
  02B37C  btst.b   #$0, $2849(a5)
  02B382  beq.b    $2b398
  02B384  lea.l    $b3cec.l, a0
  02B38A  jsr      $72d8.l                    ; texto_8x8
  02B390  move.w   $d2(a4), d1                ; o.acao_a
  02B394  bsr.w    $2d808                     ; tempo_desenha
loc_02B398:
  02B398  move.l   #$2b3a0, $500(a5)

; ----------------------------------------------------------------------
ordem_conta_tempo:   ; $02B3A0
  02B3A0  tst.b    $10fd82.l
  02B3A6  bne.w    $2b3e0
  02B3AA  cmpi.b   #$4, $2849(a5)
  02B3B0  bge.b    $2b41e                     ; ordem_espera_os_dois_lados
  02B3B2  cmpi.b   #$3, $27f2(a5)
  02B3B8  blt.b    $2b41e                     ; ordem_espera_os_dois_lados
  02B3BA  moveq    #$0, d0
  02B3BC  move.w   #$7237, d0
  02B3C0  moveq    #$7, d2
  02B3C2  moveq    #$5, d3
  02B3C4  jsr      $826ae.l                   ; texto_apaga
  02B3CA  tst.b    -$7f34(a5)
  02B3CE  beq.b    $2b3dc
  02B3D0  lea.l    $2d7e6(pc), a0
  02B3D4  nop      
  02B3D6  jsr      $72d8.l                    ; texto_8x8
loc_02B3DC:
  02B3DC  bra.w    $2b41e                     ; ordem_espera_os_dois_lados
loc_02B3E0:
  02B3E0  btst.b   #$0, $2849(a5)
  02B3E6  beq.w    $2b41e                     ; ordem_espera_os_dois_lados
  02B3EA  subq.w   #$1, $d4(a4)               ; o.acao_b
  02B3EE  bpl.w    $2b414
  02B3F2  move.w   #$3c, $d4(a4)              ; o.acao_b
  02B3F8  move.w   $d2(a4), d0                ; o.acao_a
  02B3FC  moveq    #$2, d1
  02B3FE  lsr.w    #$1, d1
  02B400  sbcd.b   d1, d0
  02B402  bcc.b    $2b410
  02B404  move.w   #$ffff, d0
  02B408  move.l   #$2b41e, $500(a5)
loc_02B410:
  02B410  move.w   d0, $d2(a4)                ; o.acao_a
loc_02B414:
  02B414  move.w   $d2(a4), d1                ; o.acao_a
  02B418  bmi.b    $2b41e                     ; ordem_espera_os_dois_lados
  02B41A  bsr.w    $2d808                     ; tempo_desenha

; ----------------------------------------------------------------------
ordem_espera_os_dois_lados:   ; $02B41E
  02B41E  tst.b    $d6(a4)                    ; o.acao_c
  02B422  beq.b    $2b426
  02B424  rts      
loc_02B426:
  02B426  move.w   #$1e, $d2(a4)              ; o.acao_a
  02B42C  move.l   #$2b434, $500(a5)

; ----------------------------------------------------------------------
ordem_saida_pausa_30:   ; $02B434
  02B434  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B43A  bmi.b    $2b43e
  02B43C  rts      
loc_02B43E:
  02B43E  move.w   #$3f, $592e(a5)
  02B444  lea.l    $2b7a2(pc), a0
  02B448  nop      
  02B44A  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B450  move.w   #$2, $d2(a4)               ; o.acao_a
  02B456  move.l   #$2b45c, (a4)              ; -> ordem_saida_branco

; ----------------------------------------------------------------------
ordem_saida_branco:   ; $02B45C
  02B45C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B462  bmi.b    $2b466
  02B464  rts      
loc_02B466:
  02B466  move.w   #$ffc1, $592e(a5)
  02B46C  lea.l    $2b7a2(pc), a0
  02B470  nop      
  02B472  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B478  move.w   #$2, $d2(a4)               ; o.acao_a
  02B47E  move.l   #$2b484, (a4)              ; -> ordem_saida_preto

; ----------------------------------------------------------------------
ordem_saida_preto:   ; $02B484
  02B484  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B48A  bmi.b    $2b48e
  02B48C  rts      
loc_02B48E:
  02B48E  bsr.w    $2ba98                     ; tempo_apaga
  02B492  clr.w    $592e(a5)
  02B496  lea.l    $2b7a2(pc), a0
  02B49A  nop      
  02B49C  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B4A2  lea.l    $2b7bc(pc), a0
  02B4A6  nop      
  02B4A8  bsr.w    $27366                     ; obj_cria
  02B4AC  bset.b   #$7, $5cf(a5)
  02B4B2  move.w   #$4, $d2(a4)               ; o.acao_a
  02B4B8  move.l   #$2b4be, (a4)              ; -> ordem_saida_paineis_abrem

; ----------------------------------------------------------------------
ordem_saida_paineis_abrem:   ; $02B4BE
  02B4BE  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B4C4  bmi.b    $2b4c8
  02B4C6  rts      
loc_02B4C8:
  02B4C8  lea.l    $2aac4(pc), a0
  02B4CC  bsr.w    $27366                     ; obj_cria
  02B4D0  move.w   #$f, $d2(a4)               ; o.acao_a
  02B4D6  move.l   #$2b4de, $500(a5)

; ----------------------------------------------------------------------
ordem_cria_cenario:   ; $02B4DE
  02B4DE  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B4E4  bmi.b    $2b4e8
  02B4E6  rts      
loc_02B4E8:
  02B4E8  lea.l    $2b814(pc), a0
  02B4EC  nop      
  02B4EE  cmpi.b   #$4, $2849(a5)
  02B4F4  bge.b    $2b512
  02B4F6  cmpi.b   #$3, $27f2(a5)
  02B4FC  blt.b    $2b512
  02B4FE  tst.b    $10fd82.l
  02B504  bne.b    $2b512
  02B506  tst.b    -$7f34(a5)
  02B50A  beq.b    $2b512
  02B50C  lea.l    $2baf0(pc), a0
  02B510  nop      
loc_02B512:
  02B512  bsr.w    $27366                     ; obj_cria
  02B516  move.l   #$2b51e, $500(a5)

; ----------------------------------------------------------------------
ordem_espera_cenario:   ; $02B51E
  02B51E  btst.b   #$0, $5cf(a5)
  02B524  bne.b    $2b528
  02B526  rts      
loc_02B528:
  02B528  move.w   #$5, $d2(a4)               ; o.acao_a
  02B52E  move.l   #$2b536, $500(a5)

; ----------------------------------------------------------------------
ordem_espera_5_b:   ; $02B536
  02B536  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B53C  bmi.b    $2b540
  02B53E  rts      
loc_02B540:
  02B540  tst.b    $66ca(a5)
  02B544  beq.b    $2b56a
  02B546  move.b   $27ea(a5), d0
  02B54A  cmp.b    $66c8(a5), d0
  02B54E  bne.b    $2b56a
  02B550  ori.w    #$1b7, $2798(a5)
  02B556  move.w   #$ff, $6bf0(a5)
  02B55C  cmpi.b   #$d, $27eb(a5)
  02B562  bne.b    $2b56a
  02B564  move.b   #$4, $27eb(a5)
loc_02B56A:
  02B56A  lea.l    $5a74.l, a0
  02B570  move.w   #$e500, d0
  02B574  movem.l  d1-d3/a2, -(a7)
  02B578  jsr      $3434.l                    ; spawn_object
  02B57E  movem.l  (a7)+, d1-d3/a2
  02B582  move.l   a4, $84(a1)
  02B586  move.l   $8c(a4), $c2(a1)
  02B58C  move.w   #$d, $d2(a1)
  02B592  move.w   #$ffc1, $d4(a1)
  02B598  clr.w    $d6(a1)
  02B59C  move.w   #$101, $d8(a1)
  02B5A2  move.l   a1, $88(a4)
  02B5A6  move.l   #$2b5ae, (a4)              ; -> ordem_clarao
  02B5AC  rts      

; ----------------------------------------------------------------------
ordem_clarao:   ; $02B5AE
  02B5AE  movea.l  $88(a4), a0
  02B5B2  cmpi.b   #$ff, $d8(a0)
  02B5B8  beq.b    $2b5bc
  02B5BA  rts      
loc_02B5BC:
  02B5BC  movea.l  $8c(a4), a0
  02B5C0  move.w   #$ffc1, $592e(a5)
  02B5C6  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B5CC  movem.l  d0-d1/a0, -(a7)
  02B5D0  move.w   #$e, d0
  02B5D4  jsr      $7a6e.w                    ; play_music
  02B5D8  movem.l  (a7)+, d0-d1/a0
  02B5DC  move.l   #$2b5e4, $500(a5)

; ----------------------------------------------------------------------
ordem_decide_proxima_tela:   ; $02B5E4
  02B5E4  bsr.w    $2da20                     ; times_vencidos_conta
  02B5E8  cmpi.b   #$6, d0
  02B5EC  bne.b    $2b616                     ; ordem_fim
  02B5EE  cmpi.b   #$3, $27f2(a5)
  02B5F4  bge.b    $2b616                     ; ordem_fim
  02B5F6  cmpi.b   #$2, $2849(a5)
  02B5FC  bge.b    $2b616                     ; ordem_fim
  02B5FE  bset.b   #$5, $6be6(a5)
  02B604  bne.b    $2b616                     ; ordem_fim
  02B606  ori.b    #$1, $2786(a5)
  02B60C  move.l   #$868e8, $500(a5)
  02B614  rts      

; ----------------------------------------------------------------------
ordem_fim:   ; $02B616
  02B616  move.w   #$1, $5b9a(a5)
  02B61C  move.w   #$0, $5b9c(a5)
  02B622  move.w   #$1, $5b9e(a5)
  02B628  move.w   #$1b, $5ba0(a5)
  02B62E  ori.b    #$a, $2788(a5)
  02B634  move.l   #$2b63c, $500(a5)

; ----------------------------------------------------------------------
ordem_fim_espera_cortina:   ; $02B63C
  02B63C  jsr      $2cc8.l                    ; motor_002cc8
  02B642  bne.b    $2b646
  02B644  rts      
loc_02B646:
  02B646  cmpi.b   #$3, $27f2(a5)
  02B64C  bne.w    $2b6fc
  02B650  moveq    #$0, d0
  02B652  btst.b   #$1, $2849(a5)
  02B658  beq.b    $2b676
  02B65A  lea.l    $284a(a5), a0
  02B65E  move.b   $10fd96.l, d0
  02B664  tst.w    $5af8(a5)
  02B668  beq.b    $2b6b4
  02B66A  lea.l    $285b(a5), a0
  02B66E  move.b   $10fd9c.l, d0
  02B674  bra.b    $2b6b4
loc_02B676:
  02B676  tst.b    $6c35(a5)
  02B67A  bne.b    $2b698
  02B67C  lea.l    $284a(a5), a0
  02B680  move.b   $10fd96.l, d0
  02B686  tst.b    $6bfb(a5)
  02B68A  beq.b    $2b6b4
  02B68C  lea.l    $285b(a5), a0
  02B690  move.b   $10fd9c.l, d0
  02B696  bra.b    $2b6b4
loc_02B698:
  02B698  lea.l    $285b(a5), a0
  02B69C  move.b   $10fd9c.l, d0
  02B6A2  btst.b   #$1, $6c35(a5)
  02B6A8  bne.b    $2b6b4
  02B6AA  lea.l    $284a(a5), a0
  02B6AE  move.b   $10fd96.l, d0
loc_02B6B4:
  02B6B4  moveq    #$0, d7
  02B6B6  btst.b   #$5, d0
  02B6BA  beq.b    $2b6be
  02B6BC  moveq    #$1, d7
loc_02B6BE:
  02B6BE  btst.b   #$6, d0
  02B6C2  beq.b    $2b6c6
  02B6C4  moveq    #$2, d7
loc_02B6C6:
  02B6C6  move.b   $a(a0, d7.w), d7
  02B6CA  move.b   $4(a0, d7.w), d0
  02B6CE  move.w   d0, d1
  02B6D0  bsr.w    $2cbbe                     ; lutador_versao_orochi
  02B6D4  lea.l    $b3c00.l, a1
  02B6DA  move.b   (a1, d0.w), d0
  02B6DE  tst.w    d1
  02B6E0  bne.b    $2b6ec
  02B6E2  btst.l   d7, $10(a0)
  02B6E6  beq.b    $2b6ec
  02B6E8  move.b   #$11, d0
loc_02B6EC:
  02B6EC  cmpi.b   #$26, $1(a0)
  02B6F2  bne.b    $2b6f8
  02B6F4  move.b   #$15, d0
loc_02B6F8:
  02B6F8  move.b   d0, $6d5f(a5)
loc_02B6FC:
  02B6FC  clr.b    $284d(a5)
  02B700  clr.b    $2857(a5)
  02B704  clr.b    $2858(a5)
  02B708  clr.b    $2859(a5)
  02B70C  clr.b    $285e(a5)
  02B710  clr.b    $2868(a5)
  02B714  clr.b    $2869(a5)
  02B718  clr.b    $286a(a5)
  02B71C  clr.b    $27f1(a5)
  02B720  clr.b    $6c35(a5)
  02B724  andi.b   #$fb, $283e(a5)
  02B72A  andi.b   #$fd, $278a(a5)
  02B730  clr.w    $5936(a5)
  02B734  jsr      $7c58.l                    ; desliga_planos
  02B73A  jsr      $33d0.l                    ; limpa_objetos
  02B740  jsr      $c004c8.l
  02B746  move.b   $27f2(a5), d0
  02B74A  andi.b   #$3, d0
  02B74E  btst.b   #$2, $2788(a5)
  02B754  bne.b    $2b782
  02B756  jsr      $1bc8.l                    ; motor_001bc8
  02B75C  move.w   #$3c, $d2(a4)              ; o.acao_a
  02B762  move.l   #$2b76c, $500(a5)
  02B76A  rts      
        ; ...
loc_02B782:
  02B782  bclr.b   #$4, $6be6(a5)
  02B788  move.l   #$2e52c, $500(a5)
  02B790  jsr      $33a8.l                    ; random
  02B796  andi.w   #$1, d0
  02B79A  rts      

; ----------------------------------------------------------------------
ordem_fim_espera_som:   ; $02B76C
  02B76C  subq.w   #$1, $d2(a4)               ; o.acao_a
  02B770  bmi.w    $2b77e
  02B774  tst.b    $5ba4(a5)
  02B778  beq.b    $2b77c
  02B77A  rts      
loc_02B77C:
  02B77C  bra.b    $2b782
loc_02B77E:
  02B77E  clr.b    $5ba4(a5)
loc_02B782:
  02B782  bclr.b   #$4, $6be6(a5)
  02B788  move.l   #$2e52c, $500(a5)
  02B790  jsr      $33a8.l                    ; random
  02B796  andi.w   #$1, d0
  02B79A  rts      

; ----------------------------------------------------------------------
titulo_sai:   ; $02B7BC
  02B7BC  move.w   #$302, $3220(a5)
  02B7C2  move.l   #$2b7c8, (a4)              ; -> titulo_achata

; ----------------------------------------------------------------------
titulo_achata:   ; $02B7C8
  02B7C8  subi.b   #$20, $31e3(a5)
  02B7CE  subi.w   #$37, $3220(a5)
  02B7D4  cmpi.b   #$1f, $31e3(a5)
  02B7DA  beq.b    $2b7de
  02B7DC  rts      
loc_02B7DE:
  02B7DE  move.l   #$2b7e6, (a4)              ; -> titulo_achata_2
  02B7E4  rts      

; ----------------------------------------------------------------------
titulo_achata_2:   ; $02B7E6
  02B7E6  subi.w   #$3a, $3220(a5)
  02B7EC  move.b   #$0, $31e3(a5)
  02B7F2  move.l   #$2b7fa, (a4)              ; -> titulo_apaga
  02B7F8  rts      

; ----------------------------------------------------------------------
titulo_apaga:   ; $02B7FA
  02B7FA  ori.b    #$1, $3244(a5)
  02B800  move.l   #$2b808, (a4)              ; -> titulo_sai_fim
  02B806  rts      

; ----------------------------------------------------------------------
titulo_sai_fim:   ; $02B808
  02B808  andi.b   #$7f, $3244(a5)
  02B80E  jmp      $34a8.l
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
battle_in_inicio:   ; $02B814
  02B814  move.b   $27f2(a5), d0
  02B818  andi.w   #$3, d0
  02B81C  lsl.w    #$2, d0
  02B81E  lea.l    $2b7ac(pc), a0
  02B822  movea.l  (a0, d0.w), a0
  02B826  jsr      (a0)
  02B828  moveq    #$0, d0
  02B82A  move.b   $27ea(a5), d0
  02B82E  move.w   d0, $90(a4)                ; o.caixa0
  02B832  move.w   d0, d1
  02B834  lea.l    $e0(a4), a0                ; o.est0
  02B838  lsl.w    #$3, d1
  02B83A  addi.w   #$f10, d1
  02B83E  move.w   #$28, d2
  02B842  move.w   #$7, d7
loc_02B846:
  02B846  move.w   d1, (a0)+
  02B848  move.w   d2, (a0)+
  02B84A  addq.w   #$1, d1
  02B84C  addq.w   #$1, d2
  02B84E  dbra     d7, $2b846
  02B852  move.w   #$ffff, (a0)
  02B856  lea.l    $e0(a4), a0                ; o.est0
  02B85A  movem.l  d0, -(a7)
  02B85E  move.w   #$3f, $592e(a5)
  02B864  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B86A  movem.l  (a7)+, d0
  02B86E  lsl.w    #$2, d0
  02B870  lea.l    $b4d24.l, a0
  02B876  movea.l  (a0, d0.w), a2
  02B87A  moveq    #$1, d0
  02B87C  moveq    #$98, d1
  02B87E  moveq    #$c4, d2
  02B880  moveq    #$6, d3
  02B882  moveq    #$4, d4
  02B884  move.w   #$3ec0, d5
  02B888  bsr.w    $27338                     ; camada_cria
  02B88C  ori.b    #$1, $3244(a5)
  02B892  lea.l    $2bd2e(pc), a0
  02B896  nop      
  02B898  move.w   #$6000, d0
  02B89C  bsr.w    $2736a                     ; obj_cria_com_prioridade
  02B8A0  move.l   #$2b8a8, (a4)              ; -> cenario_abre
  02B8A6  rts      

; ----------------------------------------------------------------------
cenario_abre:   ; $02B8A8
  02B8A8  move.w   #$ff69, $3220(a5)
  02B8AE  move.b   #$80, $3244(a5)
  02B8B4  move.b   #$1f, $31e3(a5)
  02B8BA  move.l   #$2b8c2, (a4)              ; -> cenario_abre_cresce
  02B8C0  rts      

; ----------------------------------------------------------------------
cenario_abre_cresce:   ; $02B8C2
  02B8C2  addi.b   #$20, $31e3(a5)
  02B8C8  addi.w   #$3a, $3220(a5)
  02B8CE  cmpi.b   #$ff, $31e3(a5)
  02B8D4  beq.b    $2b8d8
  02B8D6  rts      
loc_02B8D8:
  02B8D8  clr.w    $3220(a5)
  02B8DC  move.w   #$ffc1, d0
  02B8E0  lea.l    $e0(a4), a0                ; o.est0
  02B8E4  move.w   d0, $592e(a5)
  02B8E8  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B8EE  bsr.w    $2da20                     ; times_vencidos_conta
  02B8F2  cmpi.w   #$6, d0
  02B8F6  blt.b    $2b900
  02B8F8  move.w   #$2, $3c0006.l
loc_02B900:
  02B900  lea.l    $5adc.l, a0
  02B906  move.w   #$e500, d0
  02B90A  movem.l  d1-d3/a2, -(a7)
  02B90E  jsr      $3434.l                    ; spawn_object
  02B914  movem.l  (a7)+, d1-d3/a2
  02B918  move.l   a4, $84(a1)
  02B91C  lea.l    $e0(a4), a0                ; o.est0
  02B920  move.l   a0, $c2(a1)
  02B924  move.w   #$10, $d2(a1)
  02B92A  clr.w    $d4(a1)
  02B92E  move.w   #$ffc1, $d6(a1)
  02B934  move.w   #$101, $d8(a1)
  02B93A  move.l   a1, $88(a4)
  02B93E  move.l   #$2b946, (a4)              ; -> battle_in_espera_clarear
  02B944  rts      

; ----------------------------------------------------------------------
battle_in_espera_clarear:   ; $02B946
  02B946  movea.l  $88(a4), a0
  02B94A  cmpi.b   #$ff, $d8(a0)
  02B950  beq.b    $2b954
  02B952  rts      
loc_02B954:
  02B954  clr.w    $592e(a5)
  02B958  lea.l    $e0(a4), a0                ; o.est0
  02B95C  jsr      $4ff4.l                    ; paletas_soma_brilho
  02B962  lea.l    $2ba32(pc), a0
  02B966  nop      
  02B968  bsr.w    $27366                     ; obj_cria
  02B96C  bsr.w    $2da20                     ; times_vencidos_conta
  02B970  cmpi.w   #$6, d0
  02B974  bge.b    $2b980
  02B976  lea.l    $2ba40(pc), a0
  02B97A  nop      
  02B97C  bsr.w    $27366                     ; obj_cria
loc_02B980:
  02B980  move.w   $90(a4), d0                ; o.caixa0
  02B984  addi.w   #$123, d0
  02B988  move.w   d0, $72(a1)
  02B98C  move.w   #$2d, $d2(a4)              ; o.acao_a
  02B992  move.l   #$2b998, (a4)              ; -> battle_in_mostra_45

; ----------------------------------------------------------------------
battle_in_mostra_45:   ; $02B998
  02B998  subi.w   #$1, $d2(a4)               ; o.acao_a
  02B99E  bmi.b    $2b9a2
  02B9A0  rts      
loc_02B9A2:
  02B9A2  move.l   #$2b9fa, (a4)              ; -> battle_in_paineis_fecham
  02B9A8  lea.l    $e0(a4), a0                ; o.est0
  02B9AC  movea.l  $84(a4), a1                ; o.pai
  02B9B0  move.l   a0, $8c(a1)
  02B9B4  move.l   #$e4600d0, $100(a4)
  02B9BC  move.l   #$e2a008a, $104(a4)
  02B9C4  move.l   #$e2b008b, $108(a4)        ; o.idx_pontos
  02B9CC  move.l   #$df50055, $10c(a4)
  02B9D4  move.l   #$e4700d1, $110(a4)
  02B9DC  move.l   #$e280088, $114(a4)
  02B9E4  move.l   #$e270087, $118(a4)
  02B9EC  move.w   #$ffff, $11c(a4)
  02B9F2  bset.b   #$0, $5cf(a5)
  02B9F8  rts      

; ----------------------------------------------------------------------
battle_in_paineis_fecham:   ; $02B9FA
  02B9FA  subi.w   #$10, $32cc(a5)
  02BA00  addi.w   #$10, $33cc(a5)
  02BA06  move.l   #$2ba0e, (a4)              ; -> battle_in_paineis_abrem
  02BA0C  rts      

; ----------------------------------------------------------------------
battle_in_paineis_abrem:   ; $02BA0E
  02BA0E  addi.w   #$10, $32cc(a5)
  02BA14  subi.w   #$10, $33cc(a5)
  02BA1A  cmpi.w   #$6c, $32cc(a5)
  02BA20  bge.b    $2ba24
  02BA22  rts      
loc_02BA24:
  02BA24  bset.b   #$1, $5c6(a5)
  02BA2A  move.l   #$2ba30, (a4)              ; -> battle_in_parado

; ----------------------------------------------------------------------
battle_in_parado:   ; $02BA30
  02BA30  rts      

; ----------------------------------------------------------------------
letreiro_battle_in:   ; $02BA32
  02BA32  move.w   #$33, $1c(a4)
  02BA38  move.w   #$122, $72(a4)             ; o.acao
  02BA3E  bra.b    $2ba46
        ; ...
loc_02BA46:
  02BA46  move.w   #$200, $2c(a4)             ; o.camada
  02BA4C  move.w   #$a0, $18(a4)              ; o.x
  02BA52  move.w   #$19, $d2(a4)              ; o.acao_a
  02BA58  move.b   #$fe, $3a(a4)
  02BA5E  move.w   #$2, $d2(a4)               ; o.acao_a
  02BA64  move.l   #$2ba6a, (a4)              ; -> letreiro_branco

; ----------------------------------------------------------------------
letreiro_pais:   ; $02BA40
  02BA40  move.w   #$86, $1c(a4)
  02BA46  move.w   #$200, $2c(a4)             ; o.camada
  02BA4C  move.w   #$a0, $18(a4)              ; o.x
  02BA52  move.w   #$19, $d2(a4)              ; o.acao_a
  02BA58  move.b   #$fe, $3a(a4)
  02BA5E  move.w   #$2, $d2(a4)               ; o.acao_a
  02BA64  move.l   #$2ba6a, (a4)              ; -> letreiro_branco

; ----------------------------------------------------------------------
letreiro_branco:   ; $02BA6A
  02BA6A  subi.w   #$1, $d2(a4)               ; o.acao_a
  02BA70  bpl.w    $2732e                     ; obj_mostra_sprite
  02BA74  move.b   #$fd, $3a(a4)
  02BA7A  move.w   #$2, $d2(a4)               ; o.acao_a
  02BA80  move.l   #$2ba86, (a4)              ; -> letreiro_preto

; ----------------------------------------------------------------------
letreiro_preto:   ; $02BA86
  02BA86  subi.w   #$1, $d2(a4)               ; o.acao_a
  02BA8C  bpl.w    $2732e                     ; obj_mostra_sprite
  02BA90  clr.b    $3a(a4)
  02BA94  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
tempo_apaga:   ; $02BA98
  02BA98  moveq    #$0, d0
  02BA9A  move.w   #$7237, d0
  02BA9E  moveq    #$8, d2
  02BAA0  moveq    #$5, d3
  02BAA2  jsr      $826ae.l                   ; texto_apaga
  02BAA8  rts      

; ----------------------------------------------------------------------
cenario_escolha_inicio:   ; $02BAF0
  02BAF0  lea.l    $2baaa(pc), a0
  02BAF4  move.w   #$18, $592e(a5)
  02BAFA  jsr      $4ff4.l                    ; paletas_soma_brilho
  02BB00  moveq    #$0, d0
  02BB02  move.b   -$7f34(a5), d0
  02BB06  subq.w   #$1, d0
  02BB08  andi.b   #$7, d0
  02BB0C  add.w    d0, d0
  02BB0E  lea.l    $2bac4(pc), a0
  02BB12  lea.l    $2bada(pc), a1
  02BB16  move.w   (a0, d0.w), $6a(a4)        ; o.tremor
  02BB1C  move.w   (a1, d0.w), $6c(a4)
  02BB22  move.l   #$2bb2a, (a4)              ; -> cenario_escolha_monta
  02BB28  rts      

; ----------------------------------------------------------------------
cenario_escolha_monta:   ; $02BB2A
  02BB2A  moveq    #$0, d1
  02BB2C  bsr.w    $2bd50                     ; cenario_lista_de_paletas
  02BB30  lea.l    $e0(a4), a0                ; o.est0
  02BB34  jsr      $4d50.l                    ; paletas_carrega_lista
  02BB3A  lea.l    $b3d28.l, a0
  02BB40  jsr      $7438.l                    ; texto_8x16
  02BB46  lea.l    $e3fc2.l, a2
  02BB4C  moveq    #$1, d0
  02BB4E  move.w   #$ff98, d1
  02BB52  move.w   #$ffc4, d2
  02BB56  moveq    #$6, d3
  02BB58  moveq    #$4, d4
  02BB5A  move.w   #$3ec0, d5
  02BB5E  bsr.w    $27338                     ; camada_cria
  02BB62  lea.l    $2bd2e(pc), a0
  02BB66  nop      
  02BB68  move.w   #$6000, d0
  02BB6C  bsr.w    $2736a                     ; obj_cria_com_prioridade
  02BB70  move.l   #$2bb78, (a4)              ; -> cenario_escolha_le_controle
  02BB76  rts      

; ----------------------------------------------------------------------
cenario_escolha_le_controle:   ; $02BB78
  02BB78  lea.l    $b3d38.l, a0
  02BB7E  jsr      $75b8.l                    ; texto_8x16_so_cor
  02BB84  move.b   $5a83(a5), d0
  02BB88  btst.b   #$4, d0
  02BB8C  bne.w    $2bc94
  02BB90  move.b   d0, d7
  02BB92  andi.b   #$f, d7
  02BB96  tst.b    d7
  02BB98  beq.b    $2bbaa
  02BB9A  movem.l  d0-d1/a0, -(a7)
  02BB9E  move.w   #$1c, d0
  02BBA2  jsr      $7a98.w                    ; play_sound
  02BBA6  movem.l  (a7)+, d0-d1/a0
loc_02BBAA:
  02BBAA  btst.b   #$0, d0
  02BBAE  beq.b    $2bbbe
  02BBB0  subi.w   #$1, $6c(a4)
  02BBB6  bpl.b    $2bbbe
  02BBB8  move.w   #$2, $6c(a4)
loc_02BBBE:
  02BBBE  btst.b   #$1, d0
  02BBC2  beq.b    $2bbd6
  02BBC4  addi.w   #$1, $6c(a4)
  02BBCA  cmpi.w   #$3, $6c(a4)
  02BBD0  blt.b    $2bbd6
  02BBD2  clr.w    $6c(a4)
loc_02BBD6:
  02BBD6  btst.b   #$2, d0
  02BBDA  beq.b    $2bbea
  02BBDC  subi.w   #$1, $6a(a4)               ; o.tremor
  02BBE2  bpl.b    $2bbea
  02BBE4  move.w   #$2, $6a(a4)               ; o.tremor
loc_02BBEA:
  02BBEA  btst.b   #$3, d0
  02BBEE  beq.b    $2bc02
  02BBF0  addi.w   #$1, $6a(a4)               ; o.tremor
  02BBF6  cmpi.w   #$3, $6a(a4)               ; o.tremor
  02BBFC  blt.b    $2bc02
  02BBFE  clr.w    $6a(a4)                    ; o.tremor
loc_02BC02:
  02BC02  move.w   $6a(a4), d1                ; o.tremor
  02BC06  move.w   $6c(a4), d0
  02BC0A  mulu.w   #$3, d0
  02BC0E  add.w    d1, d0
  02BC10  move.w   d0, d2
  02BC12  lsl.w    #$1, d0
  02BC14  lea.l    $b3db6.l, a0
  02BC1A  move.w   (a0, d0.w), d0
  02BC1E  adda.w   d0, a0
  02BC20  movem.l  d2, -(a7)
  02BC24  jsr      $75b8.l                    ; texto_8x16_so_cor
  02BC2A  movem.l  (a7)+, d2
  02BC2E  lea.l    $b3c82.l, a0
  02BC34  lsl.w    #$1, d2
  02BC36  move.w   (a0, d2.w), d0
  02BC3A  cmpi.w   #$9, d0
  02BC3E  bne.b    $2bc5a
  02BC40  addi.w   #$1, $d2(a4)               ; o.acao_a
  02BC46  cmpi.w   #$4, $d2(a4)               ; o.acao_a
  02BC4C  bge.b    $2bc50
  02BC4E  rts      
loc_02BC50:
  02BC50  clr.w    $d2(a4)                    ; o.acao_a
  02BC54  moveq    #$8, d1
  02BC56  bsr.w    $296a4                     ; sorteia_ate
loc_02BC5A:
  02BC5A  move.w   $d8(a4), d1                ; o.acao_d
  02BC5E  cmp.w    d1, d0
  02BC60  bne.b    $2bc64
  02BC62  rts      
loc_02BC64:
  02BC64  move.w   d0, $d8(a4)                ; o.acao_d
  02BC68  move.w   d0, d1
  02BC6A  bsr.w    $2bd50                     ; cenario_lista_de_paletas
  02BC6E  lea.l    $e0(a4), a0                ; o.est0
  02BC72  movem.l  d0, -(a7)
  02BC76  jsr      $4d50.l                    ; paletas_carrega_lista
  02BC7C  movem.l  (a7)+, d0
  02BC80  lsl.w    #$2, d0
  02BC82  lea.l    $b4d24.l, a0
  02BC88  move.l   (a0, d0.w), $3238(a5)
  02BC8E  bsr.w    $2d948                     ; cenario_troca_tiles
  02BC92  rts      
loc_02BC94:
  02BC94  movem.l  d0-d1/a0, -(a7)
  02BC98  move.w   #$1d, d0
  02BC9C  jsr      $7a98.w                    ; play_sound
  02BCA0  movem.l  (a7)+, d0-d1/a0
  02BCA4  cmpi.w   #$9, $d8(a4)               ; o.acao_d
  02BCAA  beq.w    $2bd08
  02BCAE  move.w   #$5, $d6(a4)               ; o.acao_c
        ; ...
loc_02BD08:
  02BD08  moveq    #$1f, d1
  02BD0A  bsr.w    $296a4                     ; sorteia_ate
  02BD0E  addi.w   #$14, d0
  02BD12  move.w   d0, $d6(a4)                ; o.acao_c
  02BD16  move.l   #$2bd1c, (a4)              ; -> cenario_sorteia

; ----------------------------------------------------------------------
cenario_escolhido_pisca:   ; $02BCB4
  02BCB4  move.w   #$ffc1, $592e(a5)
  02BCBA  lea.l    $e0(a4), a0                ; o.est0
  02BCBE  jsr      $4ff4.l                    ; paletas_soma_brilho
  02BCC4  move.l   #$2bccc, (a4)              ; -> cenario_escolhido_pisca_2
  02BCCA  rts      

; ----------------------------------------------------------------------
cenario_escolhido_pisca_2:   ; $02BCCC
  02BCCC  clr.w    $592e(a5)
  02BCD0  lea.l    $e0(a4), a0                ; o.est0
  02BCD4  jsr      $4ff4.l                    ; paletas_soma_brilho
  02BCDA  subi.w   #$1, $d6(a4)               ; o.acao_c
  02BCE0  beq.b    $2bcea
  02BCE2  move.l   #$2bcb4, (a4)              ; -> cenario_escolhido_pisca
  02BCE8  rts      
loc_02BCEA:
  02BCEA  move.w   $d8(a4), d0                ; o.acao_d
  02BCEE  addi.w   #$1, d0
  02BCF2  cmpi.w   #$9, d0
  02BCF6  blt.b    $2bcfa
  02BCF8  moveq    #$0, d0
loc_02BCFA:
  02BCFA  move.b   d0, -$7f34(a5)
  02BCFE  jsr      $964de.l                   ; cenario_grava
  02BD04  bra.w    $2b9a2
        ; ...
loc_02B9A2:
  02B9A2  move.l   #$2b9fa, (a4)              ; -> battle_in_paineis_fecham
  02B9A8  lea.l    $e0(a4), a0                ; o.est0
  02B9AC  movea.l  $84(a4), a1                ; o.pai
  02B9B0  move.l   a0, $8c(a1)
  02B9B4  move.l   #$e4600d0, $100(a4)
  02B9BC  move.l   #$e2a008a, $104(a4)
  02B9C4  move.l   #$e2b008b, $108(a4)        ; o.idx_pontos
  02B9CC  move.l   #$df50055, $10c(a4)
  02B9D4  move.l   #$e4700d1, $110(a4)
  02B9DC  move.l   #$e280088, $114(a4)
  02B9E4  move.l   #$e270087, $118(a4)
  02B9EC  move.w   #$ffff, $11c(a4)
  02B9F2  bset.b   #$0, $5cf(a5)
  02B9F8  rts      

; ----------------------------------------------------------------------
cenario_sorteia:   ; $02BD1C
  02BD1C  subi.w   #$1, $d6(a4)               ; o.acao_c
  02BD22  beq.b    $2bcae
  02BD24  moveq    #$8, d1
  02BD26  bsr.w    $296a4                     ; sorteia_ate
  02BD2A  bra.w    $2bc64
        ; ...
loc_02BC64:
  02BC64  move.w   d0, $d8(a4)                ; o.acao_d
  02BC68  move.w   d0, d1
  02BC6A  bsr.w    $2bd50                     ; cenario_lista_de_paletas
  02BC6E  lea.l    $e0(a4), a0                ; o.est0
  02BC72  movem.l  d0, -(a7)
  02BC76  jsr      $4d50.l                    ; paletas_carrega_lista
  02BC7C  movem.l  (a7)+, d0
  02BC80  lsl.w    #$2, d0
  02BC82  lea.l    $b4d24.l, a0
  02BC88  move.l   (a0, d0.w), $3238(a5)
  02BC8E  bsr.w    $2d948                     ; cenario_troca_tiles
  02BC92  rts      
        ; ...
loc_02BCAE:
  02BCAE  move.w   #$5, $d6(a4)               ; o.acao_c

; ----------------------------------------------------------------------
moldura_inicio:   ; $02BD2E
  02BD2E  move.w   #$68, $18(a4)              ; o.x
  02BD34  move.w   #$3e, $1c(a4)
  02BD3A  move.w   #$1c5, $72(a4)             ; o.acao
  02BD40  move.l   #$2bd46, (a4)              ; -> moldura_mostra

; ----------------------------------------------------------------------
moldura_mostra:   ; $02BD46
  02BD46  move.b   $31e3(a5), $2f(a4)
  02BD4C  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
cenario_lista_de_paletas:   ; $02BD50
  02BD50  lea.l    $e0(a4), a0                ; o.est0
  02BD54  lsl.w    #$3, d1
  02BD56  addi.w   #$f10, d1
  02BD5A  moveq    #$28, d2
  02BD5C  move.w   #$7, d7
loc_02BD60:
  02BD60  move.w   d1, (a0)+
  02BD62  move.w   d2, (a0)+
  02BD64  addq.w   #$1, d1
  02BD66  addq.w   #$1, d2
  02BD68  dbra     d7, $2bd60
  02BD6C  move.w   #$ffff, (a0)
  02BD70  rts      

; ----------------------------------------------------------------------
vs_inicio:   ; $02BD72
  02BD72  move.w   #$a0, $18(a4)              ; o.x
  02BD78  move.w   #$99, $1c(a4)
  02BD7E  move.w   #$e, $72(a4)               ; o.acao
  02BD84  move.w   #$200, $2c(a4)             ; o.camada
  02BD8A  move.l   #$2bd90, (a4)              ; -> vs_entra

; ----------------------------------------------------------------------
vs_entra:   ; $02BD90
  02BD90  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  02BD96  beq.w    $2732e                     ; obj_mostra_sprite
  02BD9A  move.w   #$cccc, $2e(a4)
  02BDA0  move.w   #$2, $d2(a4)               ; o.acao_a
  02BDA6  move.l   #$2bdac, (a4)              ; -> vs_branco

; ----------------------------------------------------------------------
vs_branco:   ; $02BDAC
  02BDAC  subi.w   #$1, $d2(a4)               ; o.acao_a
  02BDB2  bpl.w    $2732e                     ; obj_mostra_sprite
  02BDB6  move.l   #$2bdc8, (a4)              ; -> vs_parado
  02BDBC  bset.b   #$0, $5ce(a5)
  02BDC2  move.w   #$ffff, $2e(a4)

; ----------------------------------------------------------------------
vs_parado:   ; $02BDC8
  02BDC8  btst.b   #$7, $5cf(a5)
  02BDCE  beq.w    $2732e                     ; obj_mostra_sprite
  02BDD2  move.l   #$2bdd8, (a4)              ; -> vs_achata

; ----------------------------------------------------------------------
vs_achata:   ; $02BDD8
  02BDD8  subi.b   #$20, $2f(a4)
  02BDDE  cmpi.b   #$1f, $2f(a4)
  02BDE4  bne.w    $2732e                     ; obj_mostra_sprite
  02BDE8  move.l   #$2bdf2, (a4)              ; -> vs_achata_2
  02BDEE  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
vs_achata_2:   ; $02BDF2
  02BDF2  move.b   #$1, $2f(a4)
  02BDF8  move.l   #$2be02, (a4)              ; -> vs_fim
  02BDFE  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
vs_fim:   ; $02BE02
  02BE02  jmp      $34a8.w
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
fila_frente_inicio:   ; $02BE06
  02BE06  moveq    #$0, d0
  02BE08  movea.l  $88(a4), a0
  02BE0C  movea.l  $c6(a0), a1
  02BE10  move.b   $4(a1), d0
  02BE14  move.b   $170(a0), $170(a4)         ; o.cpu
  02BE1A  move.b   d0, $d4(a4)                ; o.acao_b
  02BE1E  move.b   #$40, d1
  02BE22  add.b    $170(a4), d1               ; o.cpu
  02BE26  move.b   d1, $3a(a4)
  02BE2A  move.w   #$50, $18(a4)              ; o.x
  02BE30  move.b   $2851(a5), $aa(a4)         ; o.vel_empurrao
  02BE36  tst.b    $170(a4)                   ; o.cpu
  02BE3A  beq.b    $2be4e
  02BE3C  move.w   #$f0, $18(a4)              ; o.x
  02BE42  move.b   $2862(a5), $aa(a4)         ; o.vel_empurrao
  02BE48  move.b   #$1, $31(a4)               ; o.lado
loc_02BE4E:
  02BE4E  move.w   #$ffc0, $1c(a4)
  02BE54  move.w   #$160, $2c(a4)             ; o.camada
  02BE5A  movea.l  a1, a0
  02BE5C  bsr.w    $2cb1e                     ; retrato_grande_carrega
  02BE60  bsr.w    $2da20                     ; times_vencidos_conta
  02BE64  cmpi.w   #$6, d0
  02BE68  bne.b    $2be7a
  02BE6A  move.b   $170(a4), d1               ; o.cpu
  02BE6E  btst.l   d1, $27f2(a5)
  02BE72  bne.b    $2be7a
  02BE74  move.w   #$fe, $c2(a4)              ; o.acao_e
loc_02BE7A:
  02BE7A  move.w   #$0, d0
  02BE7E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02BE82  movea.l  $88(a4), a0
  02BE86  movea.l  $c6(a0), a1
  02BE8A  move.b   $4(a1), d0
  02BE8E  cmp.b    $5(a1), d0
  02BE92  beq.b    $2beae
  02BE94  move.l   #$2be9a, (a4)              ; -> fila_frente_cai
        ; ...
loc_02BEAE:
  02BEAE  move.w   #$cf, $1c(a4)
  02BEB4  movea.l  $88(a4), a0
  02BEB8  movea.l  $c6(a0), a1
  02BEBC  move.b   $4(a1), d0
  02BEC0  cmp.b    $5(a1), d0
  02BEC4  bne.b    $2becc
  02BEC6  bset.b   #$1, $5ce(a5)
loc_02BECC:
  02BECC  clr.w    $ac(a4)
  02BED0  movea.l  $88(a4), a0
  02BED4  movea.l  $c6(a0), a0
  02BED8  move.l   #$2bf10, $36(a4)
  02BEE0  move.w   #$28, $d6(a4)              ; o.acao_c
  02BEE6  cmpi.b   #$2, (a0)
  02BEEA  bne.b    $2bf10                     ; fila_frente_pronto
  02BEEC  btst.b   #$0, $2849(a5)
  02BEF2  bne.w    $2cce8                     ; roleta_inicio
  02BEF6  lea.l    $2cbf8(pc), a0
  02BEFA  nop      
  02BEFC  bsr.w    $27366                     ; obj_cria
  02BF00  move.l   $88(a4), $88(a1)
  02BF06  move.b   $170(a4), $170(a1)         ; o.cpu
  02BF0C  bra.w    $2cce8                     ; roleta_inicio

; ----------------------------------------------------------------------
fila_frente_cai:   ; $02BE9A
  02BE9A  addi.w   #$20, $1c(a4)
  02BEA0  cmpi.w   #$100, $1c(a4)
  02BEA6  beq.w    $2beae
  02BEAA  bra.w    $2732e                     ; obj_mostra_sprite
loc_02BEAE:
  02BEAE  move.w   #$cf, $1c(a4)
  02BEB4  movea.l  $88(a4), a0
  02BEB8  movea.l  $c6(a0), a1
  02BEBC  move.b   $4(a1), d0
  02BEC0  cmp.b    $5(a1), d0
  02BEC4  bne.b    $2becc
  02BEC6  bset.b   #$1, $5ce(a5)
loc_02BECC:
  02BECC  clr.w    $ac(a4)
  02BED0  movea.l  $88(a4), a0
  02BED4  movea.l  $c6(a0), a0
  02BED8  move.l   #$2bf10, $36(a4)
  02BEE0  move.w   #$28, $d6(a4)              ; o.acao_c
  02BEE6  cmpi.b   #$2, (a0)
  02BEEA  bne.b    $2bf10                     ; fila_frente_pronto
  02BEEC  btst.b   #$0, $2849(a5)
  02BEF2  bne.w    $2cce8                     ; roleta_inicio
  02BEF6  lea.l    $2cbf8(pc), a0
  02BEFA  nop      
  02BEFC  bsr.w    $27366                     ; obj_cria
  02BF00  move.l   $88(a4), $88(a1)
  02BF06  move.b   $170(a4), $170(a1)         ; o.cpu
  02BF0C  bra.w    $2cce8                     ; roleta_inicio

; ----------------------------------------------------------------------
fila_frente_pronto:   ; $02BF10
  02BF10  movea.l  $88(a4), a0
  02BF14  movea.l  $c6(a0), a1
  02BF18  move.b   $4(a1), d0
  02BF1C  cmp.b    $5(a1), d0
  02BF20  beq.w    $2c1f8                     ; single_inicio
  02BF24  move.l   #$2bf2a, (a4)              ; -> fila_frente_espera

; ----------------------------------------------------------------------
fila_frente_espera:   ; $02BF2A
  02BF2A  btst.b   #$6, $5cf(a5)
  02BF30  beq.w    $2732e                     ; obj_mostra_sprite
  02BF34  move.b   $5c6(a5), d0
  02BF38  andi.b   #$3, d0
  02BF3C  cmpi.b   #$3, d0
  02BF40  bne.w    $2732e                     ; obj_mostra_sprite
  02BF44  move.l   #$2bf4a, (a4)              ; -> fila_frente

; ----------------------------------------------------------------------
fila_frente:   ; $02BF4A
  02BF4A  movea.l  $88(a4), a0
  02BF4E  tst.b    $d8(a0)
  02BF52  beq.w    $2732e                     ; obj_mostra_sprite
  02BF56  move.w   #$4, $d2(a4)               ; o.acao_a
  02BF5C  cmpi.b   #$2, $d8(a0)
  02BF62  beq.b    $2bfd2
  02BF64  cmpi.b   #$3, $d8(a0)
  02BF6A  beq.w    $2c00c
  02BF6E  addi.w   #$20, $1c(a4)
  02BF74  move.l   #$2bf7e, (a4)              ; -> frente_vai_para_o_fundo
  02BF7A  bra.w    $2732e                     ; obj_mostra_sprite
        ; ...
loc_02BFD2:
  02BFD2  move.l   #$2bfd8, (a4)              ; -> frente_vai_para_o_meio
        ; ...
loc_02C00C:
  02C00C  movea.l  $88(a4), a0
  02C010  movea.l  $c6(a0), a1
  02C014  move.b   $e0(a4), $a(a1)            ; o.est0
  02C01A  moveq    #$3f, d0
  02C01C  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C020  move.w   #$2, $d2(a4)               ; o.acao_a
  02C026  move.l   #$2c02c, (a4)              ; -> ordem_1_branco

; ----------------------------------------------------------------------
frente_vai_para_o_fundo:   ; $02BF7E
  02BF7E  move.w   #$10, $1c(a4)
  02BF84  moveq    #$20, d0
  02BF86  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02BF8A  move.w   #$100, $2c(a4)             ; o.camada
  02BF90  move.l   #$2bf9a, (a4)              ; -> frente_vai_para_o_fundo_2
  02BF96  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
frente_vai_para_o_fundo_2:   ; $02BF9A
  02BF9A  move.w   #$20, $1c(a4)
  02BFA0  move.l   #$2bfaa, (a4)              ; -> frente_vai_para_o_fundo_3
  02BFA6  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
frente_vai_para_o_fundo_3:   ; $02BFAA
  02BFAA  move.w   #$40, $1c(a4)
  02BFB0  move.l   #$2bfba, (a4)              ; -> frente_vai_para_o_fundo_4
  02BFB6  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
frente_vai_para_o_fundo_4:   ; $02BFBA
  02BFBA  move.w   #$5f, $1c(a4)
  02BFC0  move.l   #$2c80a, (a4)              ; -> fila_fundo
  02BFC6  movea.l  $88(a4), a0
  02BFCA  move.l   a4, $58(a0)
  02BFCE  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
frente_vai_para_o_meio:   ; $02BFD8
  02BFD8  subi.w   #$12, $1c(a4)
  02BFDE  subi.w   #$1, $d2(a4)               ; o.acao_a
  02BFE4  bpl.w    $2732e                     ; obj_mostra_sprite
  02BFE8  move.w   #$120, $2c(a4)             ; o.camada
  02BFEE  move.w   #$8f, $1c(a4)
  02BFF4  move.l   #$2c3c8, (a4)              ; -> fila_meio
  02BFFA  movea.l  $88(a4), a0
  02BFFE  move.l   a4, $54(a0)
  02C002  moveq    #$18, d0
  02C004  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C008  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_1_branco:   ; $02C02C
  02C02C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C032  bpl.w    $2732e                     ; obj_mostra_sprite
  02C036  move.w   #$ffc1, d0
  02C03A  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C03E  move.w   #$2, $d2(a4)               ; o.acao_a
  02C044  move.l   #$2c04a, (a4)              ; -> ordem_1_preto

; ----------------------------------------------------------------------
ordem_1_preto:   ; $02C04A
  02C04A  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C050  bpl.w    $2732e                     ; obj_mostra_sprite
  02C054  moveq    #$0, d0
  02C056  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C05A  move.l   #$2c066, (a4)              ; -> ordem_1_sobe
  02C060  move.w   #$5, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
ordem_1_sobe:   ; $02C066
  02C066  lea.l    $b3cb8.l, a1
  02C06C  move.w   $d2(a4), d1                ; o.acao_a
  02C070  add.w    d1, d1
  02C072  move.w   (a1, d1.w), d1
  02C076  move.w   d1, $1c(a4)
  02C07A  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C080  bmi.b    $2c09c
  02C082  cmpi.w   #$4, $d2(a4)               ; o.acao_a
  02C088  bne.w    $2732e                     ; obj_mostra_sprite
  02C08C  moveq    #$24, d0
  02C08E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C092  move.w   #$80, $2c(a4)              ; o.camada
  02C098  bra.w    $2732e                     ; obj_mostra_sprite
loc_02C09C:
  02C09C  lea.l    $2d264(pc), a0
  02C0A0  nop      
  02C0A2  bsr.w    $27366                     ; obj_cria
  02C0A6  move.b   $170(a4), $170(a1)         ; o.cpu

; ----------------------------------------------------------------------
ordem_1_no_lugar:   ; $02C0AC
  02C0AC  move.l   #$2c0b2, (a4)              ; -> ordem_1_espera

; ----------------------------------------------------------------------
ordem_1_espera:   ; $02C0B2
  02C0B2  btst.b   #$7, $5cf(a5)
  02C0B8  beq.w    $2732e                     ; obj_mostra_sprite
  02C0BC  moveq    #$3f, d0
  02C0BE  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C0C2  move.w   #$2, $d2(a4)               ; o.acao_a
  02C0C8  move.l   #$2c0ce, (a4)              ; -> ordem_1_saida_branco

; ----------------------------------------------------------------------
ordem_1_saida_branco:   ; $02C0CE
  02C0CE  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C0D4  bpl.w    $2732e                     ; obj_mostra_sprite
  02C0D8  moveq    #$c1, d0
  02C0DA  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C0DE  move.w   #$2, $d2(a4)               ; o.acao_a
  02C0E4  move.l   #$2c0ea, (a4)              ; -> ordem_1_saida_preto

; ----------------------------------------------------------------------
ordem_1_saida_preto:   ; $02C0EA
  02C0EA  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C0F0  bpl.w    $2732e                     ; obj_mostra_sprite
  02C0F4  moveq    #$24, d0
  02C0F6  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C0FA  move.l   #$2c100, (a4)              ; -> ordem_1_sai

; ----------------------------------------------------------------------
ordem_1_sai:   ; $02C100
  02C100  move.w   #$3, $d2(a4)               ; o.acao_a
  02C106  move.l   #$2c10c, (a4)              ; -> ordem_1_recua

; ----------------------------------------------------------------------
ordem_1_recua:   ; $02C10C
  02C10C  addi.w   #$a, $18(a4)               ; o.x
  02C112  tst.b    $170(a4)                   ; o.cpu
  02C116  beq.b    $2c11e
  02C118  subi.w   #$14, $18(a4)              ; o.x
loc_02C11E:
  02C11E  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C124  bpl.w    $2732e                     ; obj_mostra_sprite
  02C128  moveq    #$24, d0
  02C12A  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C12E  move.l   #$2c138, (a4)              ; -> ordem_1_escurece
  02C134  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_1_escurece:   ; $02C138
  02C138  move.w   #$5, $d2(a4)               ; o.acao_a
  02C13E  move.l   #$2c144, (a4)              ; -> ordem_1_avanca

; ----------------------------------------------------------------------
ordem_1_avanca:   ; $02C144
  02C144  subi.w   #$10, $18(a4)              ; o.x
  02C14A  tst.b    $170(a4)                   ; o.cpu
  02C14E  beq.b    $2c156
  02C150  addi.w   #$20, $18(a4)              ; o.x
loc_02C156:
  02C156  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C15C  bpl.w    $2732e                     ; obj_mostra_sprite
  02C160  move.l   #$2c16a, (a4)              ; -> ordem_1_na_borda
  02C166  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_1_na_borda:   ; $02C16A
  02C16A  move.w   #$38, $18(a4)              ; o.x
  02C170  tst.b    $170(a4)                   ; o.cpu
  02C174  beq.b    $2c17c
  02C176  move.w   #$108, $18(a4)             ; o.x
loc_02C17C:
  02C17C  cmpi.b   #$4, $2849(a5)
  02C182  bge.b    $2c198
  02C184  btst.b   #$1, $2849(a5)
  02C18A  beq.b    $2c198
  02C18C  tst.b    -$7f34(a5)
  02C190  beq.b    $2c198
  02C192  moveq    #$24, d0
  02C194  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02C198:
  02C198  move.l   #$2c19e, (a4)              ; -> ordem_1_espera_cenario

; ----------------------------------------------------------------------
ordem_1_espera_cenario:   ; $02C19E
  02C19E  btst.b   #$0, $5cf(a5)
  02C1A4  beq.w    $2732e                     ; obj_mostra_sprite
  02C1A8  addi.w   #$10, $18(a4)              ; o.x
  02C1AE  tst.b    $170(a4)                   ; o.cpu
  02C1B2  beq.b    $2c1ba
  02C1B4  subi.w   #$20, $18(a4)              ; o.x
loc_02C1BA:
  02C1BA  move.w   #$6, $d2(a4)               ; o.acao_a
  02C1C0  move.l   #$2c1ca, (a4)              ; -> ordem_1_sai_da_tela
  02C1C6  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_1_sai_da_tela:   ; $02C1CA
  02C1CA  cmpi.w   #$1, $d2(a4)               ; o.acao_a
  02C1D0  bne.b    $2c1d8
  02C1D2  moveq    #$0, d0
  02C1D4  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02C1D8:
  02C1D8  subi.w   #$10, $18(a4)              ; o.x
  02C1DE  tst.b    $170(a4)                   ; o.cpu
  02C1E2  beq.b    $2c1ea
  02C1E4  addi.w   #$20, $18(a4)              ; o.x
loc_02C1EA:
  02C1EA  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C1F0  bpl.w    $2732e                     ; obj_mostra_sprite
  02C1F4  jmp      $34a8.w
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
single_inicio:   ; $02C1F8
  02C1F8  ori.b    #$2, $5ce(a5)
  02C1FE  movea.l  $88(a4), a0
  02C202  bset.b   #$2, $ce(a0)
  02C208  move.b   $170(a4), d0               ; o.cpu
  02C20C  bset.b   d0, $5c6(a5)
  02C210  move.w   #$3c, $d2(a4)              ; o.acao_a
  02C216  moveq    #$0, d0
  02C218  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C21C  move.l   #$2c222, (a4)              ; -> single_espera_60

; ----------------------------------------------------------------------
single_espera_60:   ; $02C222
  02C222  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C228  bpl.w    $2732e                     ; obj_mostra_sprite
  02C22C  movem.l  d0-d1/a0, -(a7)
  02C230  move.w   #$1d, d0
  02C234  jsr      $7a98.w                    ; play_sound
  02C238  movem.l  (a7)+, d0-d1/a0
  02C23C  move.w   #$ffc1, d0
  02C240  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C244  move.w   #$2, $d2(a4)               ; o.acao_a
  02C24A  move.l   #$2c250, (a4)              ; -> single_branco

; ----------------------------------------------------------------------
single_branco:   ; $02C250
  02C250  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C256  bpl.w    $2732e                     ; obj_mostra_sprite
  02C25A  move.w   #$3f, d0
  02C25E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C262  move.w   #$2, $d2(a4)               ; o.acao_a
  02C268  move.l   #$2c26e, (a4)              ; -> single_preto

; ----------------------------------------------------------------------
single_preto:   ; $02C26E
  02C26E  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C274  bpl.w    $2732e                     ; obj_mostra_sprite
  02C278  move.w   #$ffc1, d0
  02C27C  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C280  move.w   #$2, $d2(a4)               ; o.acao_a
  02C286  move.l   #$2c28c, (a4)              ; -> single_branco_2

; ----------------------------------------------------------------------
single_branco_2:   ; $02C28C
  02C28C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C292  bpl.w    $2732e                     ; obj_mostra_sprite
  02C296  move.w   #$3f, d0
  02C29A  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C29E  move.w   #$2, $d2(a4)               ; o.acao_a
  02C2A4  move.l   #$2c2aa, (a4)              ; -> single_preto_2

; ----------------------------------------------------------------------
single_preto_2:   ; $02C2AA
  02C2AA  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C2B0  bpl.w    $2732e                     ; obj_mostra_sprite
  02C2B4  moveq    #$24, d0
  02C2B6  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C2BA  bra.w    $2c0ac                     ; ordem_1_no_lugar

; ----------------------------------------------------------------------
fila_meio_inicio:   ; $02C2BE
  02C2BE  moveq    #$0, d0
  02C2C0  movea.l  $88(a4), a0
  02C2C4  movea.l  $c6(a0), a1
  02C2C8  move.b   $4(a1), d0
  02C2CC  cmp.b    $5(a1), d0
  02C2D0  bne.b    $2c2d8
  02C2D2  jmp      $34a8.l
loc_02C2D8:
  02C2D8  move.b   $170(a0), $170(a4)         ; o.cpu
  02C2DE  move.b   $5(a1), d0
  02C2E2  move.b   d0, $d4(a4)                ; o.acao_b
  02C2E6  move.b   #$42, d1
  02C2EA  add.b    $170(a4), d1               ; o.cpu
  02C2EE  move.b   d1, $3a(a4)
  02C2F2  move.w   #$50, $18(a4)              ; o.x
  02C2F8  move.b   $2852(a5), $aa(a4)         ; o.vel_empurrao
  02C2FE  tst.b    $170(a4)                   ; o.cpu
  02C302  beq.b    $2c316
  02C304  move.w   #$f0, $18(a4)              ; o.x
  02C30A  move.b   $2863(a5), $aa(a4)         ; o.vel_empurrao
  02C310  move.b   #$1, $31(a4)               ; o.lado
loc_02C316:
  02C316  move.w   #$ffc0, $1c(a4)
  02C31C  move.w   #$120, $2c(a4)             ; o.camada
  02C322  movea.l  a1, a0
  02C324  bsr.w    $2cb1e                     ; retrato_grande_carrega
  02C328  move.b   #$1, $e0(a4)               ; o.est0
  02C32E  move.w   #$18, d0
  02C332  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C336  move.w   #$6, $d2(a4)               ; o.acao_a
  02C33C  move.l   #$2c342, (a4)              ; -> fila_meio_espera_6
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
fila_meio_espera_6:   ; $02C342
  02C342  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C348  bmi.b    $2c34c
  02C34A  rts      
loc_02C34C:
  02C34C  addi.w   #$20, $1c(a4)
  02C352  cmpi.w   #$c0, $1c(a4)
  02C358  beq.w    $2c360
  02C35C  bra.w    $2732e                     ; obj_mostra_sprite
loc_02C360:
  02C360  move.w   #$8f, $1c(a4)
  02C366  movea.l  $88(a4), a0
  02C36A  movea.l  $c6(a0), a1
  02C36E  move.w   #$1, $ac(a4)
  02C374  move.l   #$2c39a, $36(a4)
  02C37C  move.w   #$32, $d6(a4)              ; o.acao_c
  02C382  movea.l  $88(a4), a0
  02C386  movea.l  $c6(a0), a0
  02C38A  cmpi.b   #$2, (a0)
  02C38E  beq.w    $2cce8                     ; roleta_inicio
  02C392  cmpi.b   #$3, (a0)
  02C396  beq.w    $2cce8                     ; roleta_inicio

; ----------------------------------------------------------------------
fila_meio_pronto:   ; $02C39A
  02C39A  move.w   #$18, d0
  02C39E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C3A2  move.l   #$2c3a8, (a4)              ; -> fila_meio_espera

; ----------------------------------------------------------------------
fila_meio_espera:   ; $02C3A8
  02C3A8  btst.b   #$6, $5cf(a5)
  02C3AE  beq.w    $2732e                     ; obj_mostra_sprite
  02C3B2  move.b   $5c6(a5), d0
  02C3B6  andi.b   #$3, d0
  02C3BA  cmpi.b   #$3, d0
  02C3BE  bne.w    $2732e                     ; obj_mostra_sprite
  02C3C2  move.l   #$2c3c8, (a4)              ; -> fila_meio

; ----------------------------------------------------------------------
fila_meio:   ; $02C3C8
  02C3C8  movea.l  $88(a4), a0
  02C3CC  tst.b    $d8(a0)
  02C3D0  beq.w    $2732e                     ; obj_mostra_sprite
  02C3D4  move.w   #$4, $d2(a4)               ; o.acao_a
  02C3DA  cmpi.b   #$2, $d8(a0)
  02C3E0  beq.b    $2c426
  02C3E2  cmpi.b   #$3, $d8(a0)
  02C3E8  beq.w    $2c460
  02C3EC  move.l   #$2c3f2, (a4)              ; -> meio_vai_para_a_frente
        ; ...
loc_02C426:
  02C426  move.l   #$2c42c, (a4)              ; -> meio_vai_para_o_fundo
        ; ...
loc_02C460:
  02C460  move.l   #$2c466, (a4)              ; -> meio_vira_frente_de_2

; ----------------------------------------------------------------------
meio_vai_para_a_frente:   ; $02C3F2
  02C3F2  addi.w   #$12, $1c(a4)
  02C3F8  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C3FE  bpl.w    $2732e                     ; obj_mostra_sprite
  02C402  move.w   #$cf, $1c(a4)
  02C408  move.w   #$160, $2c(a4)             ; o.camada
  02C40E  move.l   #$2bf4a, (a4)              ; -> fila_frente
  02C414  movea.l  $88(a4), a0
  02C418  move.l   a4, $50(a0)
  02C41C  moveq    #$0, d0
  02C41E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C422  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
meio_vai_para_o_fundo:   ; $02C42C
  02C42C  subi.w   #$8, $1c(a4)
  02C432  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C438  bpl.w    $2732e                     ; obj_mostra_sprite
  02C43C  move.l   #$2c80a, (a4)              ; -> fila_fundo
  02C442  move.w   #$5f, $1c(a4)
  02C448  move.w   #$100, $2c(a4)             ; o.camada
  02C44E  movea.l  $88(a4), a0
  02C452  move.l   a4, $58(a0)
  02C456  moveq    #$20, d0
  02C458  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C45C  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
meio_vira_frente_de_2:   ; $02C466
  02C466  addi.w   #$10, $1c(a4)
  02C46C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C472  bpl.w    $2732e                     ; obj_mostra_sprite
  02C476  move.w   #$cf, $1c(a4)
  02C47C  move.w   #$160, $2c(a4)             ; o.camada
  02C482  move.l   #$2c4a2, (a4)              ; -> fila_de_2_frente
  02C488  movea.l  $88(a4), a0
  02C48C  move.l   a4, $54(a0)
  02C490  moveq    #$0, d0
  02C492  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C496  movea.l  $88(a4), a0
  02C49A  clr.b    $d8(a0)
  02C49E  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fila_de_2_frente:   ; $02C4A2
  02C4A2  movea.l  $88(a4), a0
  02C4A6  tst.b    $d8(a0)
  02C4AA  beq.w    $2732e                     ; obj_mostra_sprite
  02C4AE  move.w   #$4, $d2(a4)               ; o.acao_a
  02C4B4  cmpi.b   #$3, $d8(a0)
  02C4BA  beq.w    $2c4f8
  02C4BE  move.l   #$2c4c4, (a4)              ; -> frente_de_2_vai_para_tras
        ; ...
loc_02C4F8:
  02C4F8  movea.l  $88(a4), a0
  02C4FC  movea.l  $c6(a0), a1
  02C500  move.b   $e0(a4), $b(a1)            ; o.est0
  02C506  moveq    #$3f, d0
  02C508  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C50C  move.w   #$2, $d2(a4)               ; o.acao_a
  02C512  move.l   #$2c518, (a4)              ; -> ordem_2_branco

; ----------------------------------------------------------------------
frente_de_2_vai_para_tras:   ; $02C4C4
  02C4C4  subi.w   #$10, $1c(a4)
  02C4CA  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C4D0  bpl.w    $2732e                     ; obj_mostra_sprite
  02C4D4  move.l   #$2c906, (a4)              ; -> fila_de_2_tras
  02C4DA  move.w   #$120, $2c(a4)             ; o.camada
  02C4E0  movea.l  $88(a4), a0
  02C4E4  move.l   a4, $58(a0)
  02C4E8  move.w   #$8f, $1c(a4)
  02C4EE  moveq    #$18, d0
  02C4F0  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C4F4  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_2_branco:   ; $02C518
  02C518  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C51E  bpl.w    $2732e                     ; obj_mostra_sprite
  02C522  move.w   #$ffc1, d0
  02C526  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C52A  move.w   #$2, $d2(a4)               ; o.acao_a
  02C530  move.l   #$2c536, (a4)              ; -> ordem_2_preto

; ----------------------------------------------------------------------
ordem_2_preto:   ; $02C536
  02C536  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C53C  bpl.w    $2732e                     ; obj_mostra_sprite
  02C540  moveq    #$0, d0
  02C542  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C546  move.l   #$2c552, (a4)              ; -> ordem_2_sobe
  02C54C  move.w   #$5, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
ordem_2_sobe:   ; $02C552
  02C552  lea.l    $b3c94.l, a0
  02C558  lea.l    $b3ca0.l, a1
  02C55E  move.w   $d2(a4), d0                ; o.acao_a
  02C562  add.w    d0, d0
  02C564  move.w   d0, d1
  02C566  move.w   (a0, d0.w), d0
  02C56A  move.w   (a1, d1.w), d1
  02C56E  sub.w    d1, $1c(a4)
  02C572  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C578  bpl.w    $2732e                     ; obj_mostra_sprite
  02C57C  moveq    #$24, d0
  02C57E  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C582  lea.l    $2d2a4(pc), a0
  02C586  nop      
  02C588  bsr.w    $27366                     ; obj_cria
  02C58C  move.b   $170(a4), $170(a1)         ; o.cpu
  02C592  move.l   #$2c598, (a4)              ; -> ordem_2_espera

; ----------------------------------------------------------------------
ordem_2_espera:   ; $02C598
  02C598  btst.b   #$7, $5cf(a5)
  02C59E  beq.w    $2732e                     ; obj_mostra_sprite
  02C5A2  moveq    #$3f, d0
  02C5A4  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C5A8  move.w   #$2, $d2(a4)               ; o.acao_a
  02C5AE  move.l   #$2c5b4, (a4)              ; -> ordem_2_saida_branco

; ----------------------------------------------------------------------
ordem_2_saida_branco:   ; $02C5B4
  02C5B4  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C5BA  bpl.w    $2732e                     ; obj_mostra_sprite
  02C5BE  moveq    #$c1, d0
  02C5C0  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C5C4  move.w   #$2, $d2(a4)               ; o.acao_a
  02C5CA  move.l   #$2c5d0, (a4)              ; -> ordem_2_saida_preto

; ----------------------------------------------------------------------
ordem_2_saida_preto:   ; $02C5D0
  02C5D0  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C5D6  bpl.w    $2732e                     ; obj_mostra_sprite
  02C5DA  moveq    #$24, d0
  02C5DC  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C5E0  move.l   #$2c5e6, (a4)              ; -> ordem_2_sai

; ----------------------------------------------------------------------
ordem_2_sai:   ; $02C5E6
  02C5E6  move.w   #$3, $d2(a4)               ; o.acao_a
  02C5EC  move.l   #$2c5f2, (a4)              ; -> ordem_2_recua

; ----------------------------------------------------------------------
ordem_2_recua:   ; $02C5F2
  02C5F2  addi.w   #$a, $18(a4)               ; o.x
  02C5F8  tst.b    $170(a4)                   ; o.cpu
  02C5FC  beq.b    $2c604
  02C5FE  subi.w   #$14, $18(a4)              ; o.x
loc_02C604:
  02C604  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C60A  bpl.w    $2732e                     ; obj_mostra_sprite
  02C60E  moveq    #$24, d0
  02C610  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C614  move.l   #$2c61e, (a4)              ; -> ordem_2_escurece
  02C61A  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_2_escurece:   ; $02C61E
  02C61E  move.w   #$5, $d2(a4)               ; o.acao_a
  02C624  move.l   #$2c62a, (a4)              ; -> ordem_2_avanca

; ----------------------------------------------------------------------
ordem_2_avanca:   ; $02C62A
  02C62A  subi.w   #$10, $18(a4)              ; o.x
  02C630  tst.b    $170(a4)                   ; o.cpu
  02C634  beq.b    $2c63c
  02C636  addi.w   #$20, $18(a4)              ; o.x
loc_02C63C:
  02C63C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C642  bpl.w    $2732e                     ; obj_mostra_sprite
  02C646  move.l   #$2c650, (a4)              ; -> ordem_2_na_borda
  02C64C  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_2_na_borda:   ; $02C650
  02C650  move.w   #$38, $18(a4)              ; o.x
  02C656  tst.b    $170(a4)                   ; o.cpu
  02C65A  beq.b    $2c662
  02C65C  move.w   #$108, $18(a4)             ; o.x
loc_02C662:
  02C662  cmpi.b   #$4, $2849(a5)
  02C668  bge.b    $2c67e
  02C66A  btst.b   #$1, $2849(a5)
  02C670  beq.b    $2c67e
  02C672  tst.b    -$7f34(a5)
  02C676  beq.b    $2c67e
  02C678  moveq    #$24, d0
  02C67A  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02C67E:
  02C67E  move.l   #$2c684, (a4)              ; -> ordem_2_espera_cenario

; ----------------------------------------------------------------------
ordem_2_espera_cenario:   ; $02C684
  02C684  btst.b   #$0, $5cf(a5)
  02C68A  beq.w    $2732e                     ; obj_mostra_sprite
  02C68E  addi.w   #$10, $18(a4)              ; o.x
  02C694  tst.b    $170(a4)                   ; o.cpu
  02C698  beq.b    $2c6a0
  02C69A  subi.w   #$20, $18(a4)              ; o.x
loc_02C6A0:
  02C6A0  move.w   #$6, $d2(a4)               ; o.acao_a
  02C6A6  move.l   #$2c6b0, (a4)              ; -> ordem_2_sai_da_tela
  02C6AC  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_2_sai_da_tela:   ; $02C6B0
  02C6B0  cmpi.w   #$1, $d2(a4)               ; o.acao_a
  02C6B6  bne.b    $2c6be
  02C6B8  moveq    #$0, d0
  02C6BA  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02C6BE:
  02C6BE  subi.w   #$10, $18(a4)              ; o.x
  02C6C4  tst.b    $170(a4)                   ; o.cpu
  02C6C8  beq.b    $2c6d0
  02C6CA  addi.w   #$20, $18(a4)              ; o.x
loc_02C6D0:
  02C6D0  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C6D6  bpl.w    $2732e                     ; obj_mostra_sprite
  02C6DA  jmp      $34a8.w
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
fila_fundo_inicio:   ; $02C6E0
  02C6E0  moveq    #$0, d0
  02C6E2  movea.l  $88(a4), a0
  02C6E6  movea.l  $c6(a0), a1
  02C6EA  move.b   $6(a1), d0
  02C6EE  cmp.b    $5(a1), d0
  02C6F2  bne.b    $2c6fa
  02C6F4  jmp      $34a8.l
loc_02C6FA:
  02C6FA  move.b   $170(a0), $170(a4)         ; o.cpu
  02C700  move.b   d0, $d4(a4)                ; o.acao_b
  02C704  move.b   #$45, d1
  02C708  add.b    $170(a4), d1               ; o.cpu
  02C70C  move.b   d1, $3a(a4)
  02C710  move.w   #$50, $18(a4)              ; o.x
  02C716  move.b   $2853(a5), $aa(a4)         ; o.vel_empurrao
  02C71C  tst.b    $170(a4)                   ; o.cpu
  02C720  beq.b    $2c734
  02C722  move.w   #$f0, $18(a4)              ; o.x
  02C728  move.b   $2864(a5), $aa(a4)         ; o.vel_empurrao
  02C72E  move.b   #$1, $31(a4)               ; o.lado
loc_02C734:
  02C734  move.w   #$ffc0, $1c(a4)
  02C73A  movea.l  a1, a0
  02C73C  bsr.w    $2cb1e                     ; retrato_grande_carrega
  02C740  move.b   #$2, $e0(a4)               ; o.est0
  02C746  move.w   #$20, d0
  02C74A  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C74E  move.w   #$c, $d2(a4)               ; o.acao_a
  02C754  move.l   #$2c75a, (a4)              ; -> fila_fundo_espera_12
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
fila_fundo_espera_12:   ; $02C75A
  02C75A  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C760  bmi.b    $2c764
  02C762  rts      
loc_02C764:
  02C764  move.l   #$2c76a, (a4)              ; -> fila_fundo_cai

; ----------------------------------------------------------------------
fila_fundo_cai:   ; $02C76A
  02C76A  addi.w   #$20, $1c(a4)
  02C770  cmpi.w   #$a0, $1c(a4)
  02C776  beq.b    $2c77c
  02C778  bra.w    $2732e                     ; obj_mostra_sprite
loc_02C77C:
  02C77C  bset.b   #$1, $5ce(a5)
  02C782  move.w   #$5f, $1c(a4)
  02C788  move.w   #$2, $ac(a4)
  02C78E  movea.l  $88(a4), a0
  02C792  movea.l  $c6(a0), a0
  02C796  move.l   #$2c7c6, $36(a4)
  02C79E  move.w   #$3c, $d6(a4)              ; o.acao_c
  02C7A4  cmpi.b   #$2, (a0)
  02C7A8  blt.w    $2c7c6                     ; fila_fundo_pronto
  02C7AC  lea.l    $2cbf8(pc), a0
  02C7B0  nop      
  02C7B2  bsr.w    $27366                     ; obj_cria
  02C7B6  move.l   $88(a4), $88(a1)
  02C7BC  move.b   $170(a4), $170(a1)         ; o.cpu
  02C7C2  bra.w    $2cce8                     ; roleta_inicio

; ----------------------------------------------------------------------
fila_fundo_pronto:   ; $02C7C6
  02C7C6  move.w   #$20, d0
  02C7CA  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C7CE  move.l   #$2c7e6, (a4)              ; -> fila_fundo_espera
  02C7D4  movea.l  $88(a4), a0
  02C7D8  bset.b   #$2, $ce(a0)
  02C7DE  move.b   $170(a4), d0               ; o.cpu
  02C7E2  bset.b   d0, $5c6(a5)

; ----------------------------------------------------------------------
fila_fundo_espera:   ; $02C7E6
  02C7E6  btst.b   #$6, $5cf(a5)
  02C7EC  beq.w    $2732e                     ; obj_mostra_sprite
  02C7F0  move.b   $5c6(a5), d0
  02C7F4  andi.b   #$3, d0
  02C7F8  cmpi.b   #$3, d0
  02C7FC  bne.w    $2732e                     ; obj_mostra_sprite
  02C800  move.l   #$2c80a, (a4)              ; -> fila_fundo
  02C806  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fila_fundo:   ; $02C80A
  02C80A  movea.l  $88(a4), a0
  02C80E  tst.b    $d8(a0)
  02C812  beq.w    $2732e                     ; obj_mostra_sprite
  02C816  move.w   #$4, $d2(a4)               ; o.acao_a
  02C81C  cmpi.b   #$2, $d8(a0)
  02C822  beq.b    $2c868
  02C824  cmpi.b   #$3, $d8(a0)
  02C82A  beq.w    $2c8cc
  02C82E  move.l   #$2c834, (a4)              ; -> fundo_vai_para_o_meio
        ; ...
loc_02C868:
  02C868  move.l   #$2c878, (a4)              ; -> fundo_vai_para_a_frente
  02C86E  move.w   #$40, $1c(a4)
  02C874  bra.w    $2732e                     ; obj_mostra_sprite
        ; ...
loc_02C8CC:
  02C8CC  move.l   #$2c8d2, (a4)              ; -> fundo_vira_tras_de_2

; ----------------------------------------------------------------------
fundo_vai_para_o_meio:   ; $02C834
  02C834  addi.w   #$8, $1c(a4)
  02C83A  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C840  bpl.w    $2732e                     ; obj_mostra_sprite
  02C844  move.l   #$2c3c8, (a4)              ; -> fila_meio
  02C84A  move.w   #$8f, $1c(a4)
  02C850  move.w   #$120, $2c(a4)             ; o.camada
  02C856  movea.l  $88(a4), a0
  02C85A  move.l   a4, $54(a0)
  02C85E  moveq    #$18, d0
  02C860  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C864  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fundo_vai_para_a_frente:   ; $02C878
  02C878  move.l   #$2c888, (a4)              ; -> fundo_vai_para_a_frente_2
  02C87E  move.w   #$20, $1c(a4)
  02C884  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fundo_vai_para_a_frente_2:   ; $02C888
  02C888  move.l   #$2c898, (a4)              ; -> fundo_vai_para_a_frente_3
  02C88E  move.w   #$10, $1c(a4)
  02C894  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fundo_vai_para_a_frente_3:   ; $02C898
  02C898  move.w   #$ef, $1c(a4)
  02C89E  move.w   #$160, $2c(a4)             ; o.camada
  02C8A4  move.l   #$2c8ae, (a4)              ; -> fundo_vai_para_a_frente_4
  02C8AA  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fundo_vai_para_a_frente_4:   ; $02C8AE
  02C8AE  move.w   #$cf, $1c(a4)
  02C8B4  move.l   #$2bf4a, (a4)              ; -> fila_frente
  02C8BA  movea.l  $88(a4), a0
  02C8BE  move.l   a4, $50(a0)
  02C8C2  moveq    #$0, d0
  02C8C4  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C8C8  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fundo_vira_tras_de_2:   ; $02C8D2
  02C8D2  addi.w   #$b, $1c(a4)
  02C8D8  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C8DE  bpl.w    $2732e                     ; obj_mostra_sprite
  02C8E2  move.w   #$8f, $1c(a4)
  02C8E8  move.w   #$120, $2c(a4)             ; o.camada
  02C8EE  move.l   #$2c906, (a4)              ; -> fila_de_2_tras
  02C8F4  movea.l  $88(a4), a0
  02C8F8  move.l   a4, $58(a0)
  02C8FC  moveq    #$18, d0
  02C8FE  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C902  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
fila_de_2_tras:   ; $02C906
  02C906  movea.l  $88(a4), a0
  02C90A  tst.b    $d8(a0)
  02C90E  beq.w    $2732e                     ; obj_mostra_sprite
  02C912  move.w   #$4, $d2(a4)               ; o.acao_a
  02C918  cmpi.b   #$3, $d8(a0)
  02C91E  beq.w    $2c95c
  02C922  move.l   #$2c928, (a4)              ; -> tras_de_2_vai_para_a_frente
        ; ...
loc_02C95C:
  02C95C  movea.l  $88(a4), a0
  02C960  movea.l  $c6(a0), a1
  02C964  move.b   $e0(a4), $c(a1)            ; o.est0
  02C96A  move.w   #$4, $d2(a4)               ; o.acao_a
  02C970  move.l   #$2c976, (a4)              ; -> ordem_3_espera_4

; ----------------------------------------------------------------------
tras_de_2_vai_para_a_frente:   ; $02C928
  02C928  addi.w   #$b, $1c(a4)
  02C92E  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C934  bpl.w    $2732e                     ; obj_mostra_sprite
  02C938  move.l   #$2c4a2, (a4)              ; -> fila_de_2_frente
  02C93E  move.w   #$160, $2c(a4)             ; o.camada
  02C944  movea.l  $88(a4), a0
  02C948  move.l   a4, $54(a0)
  02C94C  move.w   #$cf, $1c(a4)
  02C952  moveq    #$0, d0
  02C954  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C958  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_3_espera_4:   ; $02C976
  02C976  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C97C  bpl.w    $2732e                     ; obj_mostra_sprite
  02C980  move.l   #$2c98c, (a4)              ; -> ordem_3_desce
  02C986  move.w   #$5, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
ordem_3_desce:   ; $02C98C
  02C98C  lea.l    $b3c94.l, a0
  02C992  lea.l    $b3ca0.l, a1
  02C998  move.w   $d2(a4), d0                ; o.acao_a
  02C99C  add.w    d0, d0
  02C99E  move.w   d0, d1
  02C9A0  move.w   (a0, d0.w), d0
  02C9A4  move.w   (a1, d1.w), d1
  02C9A8  add.w    d1, $1c(a4)
  02C9AC  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C9B2  bpl.w    $2732e                     ; obj_mostra_sprite
  02C9B6  moveq    #$24, d0
  02C9B8  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C9BC  move.w   #$170, $2c(a4)             ; o.camada
  02C9C2  lea.l    $2d2e4(pc), a0
  02C9C6  nop      
  02C9C8  bsr.w    $27366                     ; obj_cria
  02C9CC  move.b   $170(a4), $170(a1)         ; o.cpu
  02C9D2  move.l   #$2c9d8, (a4)              ; -> ordem_3_espera

; ----------------------------------------------------------------------
ordem_3_espera:   ; $02C9D8
  02C9D8  btst.b   #$7, $5cf(a5)
  02C9DE  beq.w    $2732e                     ; obj_mostra_sprite
  02C9E2  moveq    #$3f, d0
  02C9E4  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02C9E8  move.w   #$2, $d2(a4)               ; o.acao_a
  02C9EE  move.l   #$2c9f4, (a4)              ; -> ordem_3_saida_branco

; ----------------------------------------------------------------------
ordem_3_saida_branco:   ; $02C9F4
  02C9F4  subi.w   #$1, $d2(a4)               ; o.acao_a
  02C9FA  bpl.w    $2732e                     ; obj_mostra_sprite
  02C9FE  moveq    #$c1, d0
  02CA00  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CA04  move.w   #$2, $d2(a4)               ; o.acao_a
  02CA0A  move.l   #$2ca10, (a4)              ; -> ordem_3_saida_preto

; ----------------------------------------------------------------------
ordem_3_saida_preto:   ; $02CA10
  02CA10  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CA16  bpl.w    $2732e                     ; obj_mostra_sprite
  02CA1A  moveq    #$24, d0
  02CA1C  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CA20  move.l   #$2ca26, (a4)              ; -> ordem_3_sai

; ----------------------------------------------------------------------
ordem_3_sai:   ; $02CA26
  02CA26  move.w   #$3, $d2(a4)               ; o.acao_a
  02CA2C  move.l   #$2ca32, (a4)              ; -> ordem_3_recua

; ----------------------------------------------------------------------
ordem_3_recua:   ; $02CA32
  02CA32  addi.w   #$a, $18(a4)               ; o.x
  02CA38  tst.b    $170(a4)                   ; o.cpu
  02CA3C  beq.b    $2ca44
  02CA3E  subi.w   #$14, $18(a4)              ; o.x
loc_02CA44:
  02CA44  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CA4A  bpl.w    $2732e                     ; obj_mostra_sprite
  02CA4E  moveq    #$24, d0
  02CA50  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CA54  move.l   #$2ca5e, (a4)              ; -> ordem_3_escurece
  02CA5A  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_3_escurece:   ; $02CA5E
  02CA5E  move.w   #$5, $d2(a4)               ; o.acao_a
  02CA64  move.l   #$2ca6a, (a4)              ; -> ordem_3_avanca

; ----------------------------------------------------------------------
ordem_3_avanca:   ; $02CA6A
  02CA6A  subi.w   #$10, $18(a4)              ; o.x
  02CA70  tst.b    $170(a4)                   ; o.cpu
  02CA74  beq.b    $2ca7c
  02CA76  addi.w   #$20, $18(a4)              ; o.x
loc_02CA7C:
  02CA7C  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CA82  bpl.w    $2732e                     ; obj_mostra_sprite
  02CA86  move.l   #$2ca90, (a4)              ; -> ordem_3_na_borda
  02CA8C  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_3_na_borda:   ; $02CA90
  02CA90  move.w   #$38, $18(a4)              ; o.x
  02CA96  tst.b    $170(a4)                   ; o.cpu
  02CA9A  beq.b    $2caa2
  02CA9C  move.w   #$108, $18(a4)             ; o.x
loc_02CAA2:
  02CAA2  cmpi.b   #$4, $2849(a5)
  02CAA8  bge.b    $2cabe
  02CAAA  btst.b   #$1, $2849(a5)
  02CAB0  beq.b    $2cabe
  02CAB2  tst.b    -$7f34(a5)
  02CAB6  beq.b    $2cabe
  02CAB8  moveq    #$24, d0
  02CABA  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02CABE:
  02CABE  move.l   #$2cac4, (a4)              ; -> ordem_3_espera_cenario

; ----------------------------------------------------------------------
ordem_3_espera_cenario:   ; $02CAC4
  02CAC4  btst.b   #$0, $5cf(a5)
  02CACA  beq.w    $2732e                     ; obj_mostra_sprite
  02CACE  addi.w   #$10, $18(a4)              ; o.x
  02CAD4  tst.b    $170(a4)                   ; o.cpu
  02CAD8  beq.b    $2cae0
  02CADA  subi.w   #$20, $18(a4)              ; o.x
loc_02CAE0:
  02CAE0  move.w   #$6, $d2(a4)               ; o.acao_a
  02CAE6  move.l   #$2caf0, (a4)              ; -> ordem_3_sai_da_tela
  02CAEC  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
ordem_3_sai_da_tela:   ; $02CAF0
  02CAF0  cmpi.w   #$1, $d2(a4)               ; o.acao_a
  02CAF6  bne.b    $2cafe
  02CAF8  moveq    #$0, d0
  02CAFA  bsr.w    $2cb5e                     ; retrato_grande_brilho
loc_02CAFE:
  02CAFE  subi.w   #$10, $18(a4)              ; o.x
  02CB04  tst.b    $170(a4)                   ; o.cpu
  02CB08  beq.b    $2cb10
  02CB0A  addi.w   #$20, $18(a4)              ; o.x
loc_02CB10:
  02CB10  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CB16  bpl.w    $2732e                     ; obj_mostra_sprite
  02CB1A  jmp      $34a8.w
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
retrato_grande_carrega:   ; $02CB1E
  02CB1E  moveq    #$0, d2
  02CB20  moveq    #$0, d3
  02CB22  bsr.w    $2cb8e                     ; time_acha_posicao
  02CB26  bsr.w    $2cbbe                     ; lutador_versao_orochi
  02CB2A  move.w   d0, d1
  02CB2C  addi.w   #$3d, d1
  02CB30  move.w   d1, $72(a4)                ; o.acao
  02CB34  lea.l    $4a1a.l, a0
  02CB3A  lsl.w    #$3, d0
  02CB3C  move.w   (a0, d0.w), d0
  02CB40  move.b   $aa(a4), d3                ; o.vel_empurrao
  02CB44  lsl.w    #$4, d3
  02CB46  add.w    d3, d0
  02CB48  addi.w   #$6, d0
  02CB4C  move.w   d0, $c2(a4)                ; o.acao_e
  02CB50  move.b   $3a(a4), $c5(a4)
  02CB56  move.w   #$ffff, $c6(a4)
  02CB5C  rts      

; ----------------------------------------------------------------------
retrato_grande_brilho:   ; $02CB5E
  02CB5E  lea.l    $c2(a4), a0                ; o.acao_e
  02CB62  move.w   d0, $592e(a5)
  02CB66  jmp      $4ff4.l                    ; paletas_soma_brilho

; ----------------------------------------------------------------------
time_acha_posicao:   ; $02CB8E
  02CB8E  moveq    #$0, d7
  02CB90  cmp.b    $4(a0), d0
  02CB94  bne.b    $2cb98
  02CB96  rts      
loc_02CB98:
  02CB98  moveq    #$1, d7
  02CB9A  cmp.b    $5(a0), d0
  02CB9E  bne.b    $2cba2
  02CBA0  rts      
loc_02CBA2:
  02CBA2  moveq    #$2, d7
  02CBA4  rts      

; ----------------------------------------------------------------------
lutador_versao_orochi:   ; $02CBBE
  02CBBE  btst.l   d7, $10(a0)
  02CBC2  bne.b    $2cbc6
  02CBC4  rts      
loc_02CBC6:
  02CBC6  cmpi.b   #$15, d0
  02CBCA  beq.b    $2cbe0
  02CBCC  cmpi.b   #$16, d0
  02CBD0  beq.b    $2cbe6
  02CBD2  cmpi.b   #$17, d0
  02CBD6  beq.b    $2cbec
  02CBD8  cmpi.b   #$24, d0
  02CBDC  beq.b    $2cbf2
  02CBDE  rts      
loc_02CBE0:
  02CBE0  move.b   #$26, d0
  02CBE4  rts      
loc_02CBE6:
  02CBE6  move.b   #$27, d0
  02CBEA  rts      
loc_02CBEC:
  02CBEC  move.b   #$28, d0
  02CBF0  rts      
loc_02CBF2:
  02CBF2  move.b   #$29, d0
  02CBF6  rts      

; ----------------------------------------------------------------------
roulette_start_inicio:   ; $02CBF8
  02CBF8  moveq    #$0, d0
  02CBFA  move.b   $170(a4), d0               ; o.cpu
  02CBFE  move.b   d0, d1
  02CC00  addi.b   #$2, d1
  02CC04  btst.l   d0, $5cb(a5)
  02CC08  bne.b    $2cc10
  02CC0A  jmp      $34a8.l
loc_02CC10:
  02CC10  move.b   d0, $30(a4)
  02CC14  move.w   #$32, $d2(a4)              ; o.acao_a
  02CC1A  move.w   #$6, $d2(a4)               ; o.acao_a
  02CC20  move.l   #$2cc42, (a4)              ; -> roulette_start_entra
  02CC26  move.w   #$1f3, $72(a4)             ; o.acao
  02CC2C  move.w   #$c7, $1c(a4)
  02CC32  move.w   #$fff0, $18(a4)            ; o.x
  02CC38  tst.b    d0
  02CC3A  beq.b    $2cc42                     ; roulette_start_entra
  02CC3C  move.w   #$150, $18(a4)             ; o.x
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
roulette_start_entra:   ; $02CC42
  02CC42  addi.w   #$10, $18(a4)              ; o.x
  02CC48  tst.b    $170(a4)                   ; o.cpu
  02CC4C  beq.b    $2cc54
  02CC4E  subi.w   #$20, $18(a4)              ; o.x
loc_02CC54:
  02CC54  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CC5A  bpl.w    $2732e                     ; obj_mostra_sprite
  02CC5E  move.b   #$fe, $3a(a4)
  02CC64  clr.b    $30(a4)
  02CC68  move.w   #$50, $18(a4)              ; o.x
  02CC6E  tst.b    $170(a4)                   ; o.cpu
  02CC72  beq.b    $2cc7a
  02CC74  move.w   #$f0, $18(a4)              ; o.x
loc_02CC7A:
  02CC7A  move.w   #$2, $d2(a4)               ; o.acao_a
  02CC80  move.l   #$2cc86, (a4)              ; -> roulette_start_branco

; ----------------------------------------------------------------------
roulette_start_branco:   ; $02CC86
  02CC86  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CC8C  bpl.w    $2732e                     ; obj_mostra_sprite
  02CC90  move.w   #$2, $d2(a4)               ; o.acao_a
  02CC96  move.l   #$2cca2, (a4)              ; -> roulette_start_preto
  02CC9C  move.b   #$fd, $3a(a4)

; ----------------------------------------------------------------------
roulette_start_preto:   ; $02CCA2
  02CCA2  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CCA8  bpl.w    $2732e                     ; obj_mostra_sprite
  02CCAC  clr.b    $3a(a4)
  02CCB0  move.b   $170(a4), $30(a4)          ; o.cpu
  02CCB6  move.w   #$32, $d2(a4)              ; o.acao_a
  02CCBC  move.l   #$2ccc2, (a4)              ; -> roulette_start_mostra_50

; ----------------------------------------------------------------------
roulette_start_mostra_50:   ; $02CCC2
  02CCC2  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CCC8  bpl.w    $2732e                     ; obj_mostra_sprite
  02CCCC  move.l   #$2ccd2, (a4)              ; -> roulette_start_achata

; ----------------------------------------------------------------------
roulette_start_achata:   ; $02CCD2
  02CCD2  subi.b   #$20, $2f(a4)
  02CCD8  cmpi.b   #$ff, $2f(a4)
  02CCDE  bne.w    $2732e                     ; obj_mostra_sprite
  02CCE2  jmp      $34a8.l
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
roleta_inicio:   ; $02CCE8
  02CCE8  move.b   $170(a4), d0               ; o.cpu
  02CCEC  btst.l   d0, $5cb(a5)
  02CCF0  beq.w    $2cef6                     ; roleta_fim
  02CCF4  move.w   #$f, $d2(a4)               ; o.acao_a
  02CCFA  move.l   #$2cd00, (a4)              ; -> roleta_espera_15

; ----------------------------------------------------------------------
roleta_espera_15:   ; $02CD00
  02CD00  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CD06  bpl.w    $2732e                     ; obj_mostra_sprite
  02CD0A  movea.l  $88(a4), a0
  02CD0E  movea.l  $c6(a0), a0
  02CD12  moveq    #$0, d2
  02CD14  move.b   $e0(a4), d2                ; o.est0
  02CD18  bclr.b   d2, $10(a0)
  02CD1C  clr.b    $7(a0, d2.w)
  02CD20  clr.b    $aa(a4)                    ; o.vel_empurrao
  02CD24  move.l   #$2cd2a, (a4)              ; -> roleta_gira

; ----------------------------------------------------------------------
roleta_gira:   ; $02CD2A
  02CD2A  cmpi.b   #$2, $d9(a4)
  02CD30  blt.b    $2cd7e
  02CD32  movem.l  d0-d1/a0, -(a7)
  02CD36  move.w   #$1c, d0
  02CD3A  jsr      $7a98.w                    ; play_sound
  02CD3E  movem.l  (a7)+, d0-d1/a0
  02CD42  moveq    #$26, d1
  02CD44  bsr.w    $296a4                     ; sorteia_ate
  02CD48  movea.l  $88(a4), a0
  02CD4C  movea.l  $c6(a0), a0
  02CD50  move.b   $3(a0), d1
loc_02CD54:
  02CD54  cmp.b    $4(a0), d0
  02CD58  beq.b    $2cd72
  02CD5A  cmp.b    $5(a0), d0
  02CD5E  beq.b    $2cd72
  02CD60  cmp.b    $6(a0), d0
  02CD64  beq.b    $2cd72
  02CD66  move.b   d0, $d8(a4)                ; o.acao_d
  02CD6A  clr.b    $d9(a4)
  02CD6E  bra.w    $2cdb8
loc_02CD72:
  02CD72  addq.w   #$1, d0
  02CD74  cmpi.b   #$25, d0
  02CD78  blt.b    $2cd54
  02CD7A  moveq    #$0, d0
  02CD7C  bra.b    $2cd54
loc_02CD7E:
  02CD7E  movea.l  $88(a4), a0
  02CD82  movea.l  $c6(a0), a0
  02CD86  move.b   $3(a0), d1
  02CD8A  addi.b   #$1, $d9(a4)
  02CD90  moveq    #$0, d0
  02CD92  move.b   $d8(a4), d0                ; o.acao_d
loc_02CD96:
  02CD96  cmp.b    $4(a0), d0
  02CD9A  beq.b    $2cdac
  02CD9C  cmp.b    $5(a0), d0
  02CDA0  beq.b    $2cdac
  02CDA2  cmp.b    $6(a0), d0
  02CDA6  beq.b    $2cdac
  02CDA8  bra.w    $2cdb8
loc_02CDAC:
  02CDAC  addq.w   #$1, d0
  02CDAE  cmpi.b   #$25, d0
  02CDB2  blt.b    $2cd96
  02CDB4  moveq    #$0, d0
  02CDB6  bra.b    $2cd96
loc_02CDB8:
  02CDB8  movea.l  $8c(a4), a1
  02CDBC  movea.l  $c6(a1), a1
  02CDC0  moveq    #$0, d2
  02CDC2  move.b   $e0(a4), d2                ; o.est0
  02CDC6  clr.b    $7(a0, d2.w)
  02CDCA  movem.l  d0-d1, -(a7)
  02CDCE  move.w   d0, d1
  02CDD0  move.b   $e0(a4), d0                ; o.est0
  02CDD4  moveq    #$2, d7
  02CDD6  btst.b   #$0, $2849(a5)
  02CDDC  bne.b    $2cde0
  02CDDE  moveq    #$0, d7
loc_02CDE0:
  02CDE0  moveq    #$0, d4
  02CDE2  cmp.b    $4(a1, d7.w), d1
  02CDE6  bne.b    $2cdf2
  02CDE8  cmp.b    $7(a1, d7.w), d4
  02CDEC  bne.b    $2cdf2
  02CDEE  bsr.w    $2892a                     ; cor_evita_repetida
loc_02CDF2:
  02CDF2  dbra     d7, $2cde0
  02CDF6  move.b   $7(a0, d0.w), $aa(a4)      ; o.vel_empurrao
  02CDFC  movem.l  (a7)+, d0-d1
  02CE00  bsr.w    $2cb1e                     ; retrato_grande_carrega
  02CE04  moveq    #$0, d0
  02CE06  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CE0A  subi.w   #$1, $d6(a4)               ; o.acao_c
  02CE10  bpl.w    $2732e                     ; obj_mostra_sprite
  02CE14  movem.l  d0-d1/a0, -(a7)
  02CE18  move.w   #$1d, d0
  02CE1C  jsr      $7a98.w                    ; play_sound
  02CE20  movem.l  (a7)+, d0-d1/a0
  02CE24  move.w   #$ffc1, d0
  02CE28  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CE2C  move.w   #$2, $d2(a4)               ; o.acao_a
  02CE32  move.l   #$2ce38, (a4)              ; -> roleta_para_branco

; ----------------------------------------------------------------------
roleta_para_branco:   ; $02CE38
  02CE38  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CE3E  bpl.w    $2732e                     ; obj_mostra_sprite
  02CE42  move.w   #$0, d0
  02CE46  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CE4A  move.w   #$2, $d2(a4)               ; o.acao_a
  02CE50  move.l   #$2ce56, (a4)              ; -> roleta_para_normal

; ----------------------------------------------------------------------
roleta_para_normal:   ; $02CE56
  02CE56  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CE5C  bpl.w    $2732e                     ; obj_mostra_sprite
  02CE60  move.w   #$ffc1, d0
  02CE64  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CE68  move.w   #$2, $d2(a4)               ; o.acao_a
  02CE6E  move.l   #$2ce74, (a4)              ; -> roleta_para_branco_2

; ----------------------------------------------------------------------
roleta_para_branco_2:   ; $02CE74
  02CE74  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CE7A  bpl.w    $2732e                     ; obj_mostra_sprite
  02CE7E  moveq    #$0, d0
  02CE80  tst.b    $e0(a4)                    ; o.est0
  02CE84  beq.b    $2ce92
  02CE86  moveq    #$18, d0
  02CE88  cmpi.b   #$1, $e0(a4)               ; o.est0
  02CE8E  beq.b    $2ce92
  02CE90  moveq    #$20, d0
loc_02CE92:
  02CE92  bsr.w    $2cb5e                     ; retrato_grande_brilho
  02CE96  movea.l  $88(a4), a0
  02CE9A  movea.l  $c6(a0), a0
  02CE9E  move.w   $ac(a4), d1
  02CEA2  move.w   $72(a4), d0                ; o.acao
  02CEA6  subi.w   #$3d, d0
  02CEAA  bsr.w    $2cefc                     ; lutador_versao_normal
  02CEAE  move.b   d0, $4(a0, d1.w)
  02CEB2  move.b   d0, $d4(a4)                ; o.acao_b
  02CEB6  cmpi.b   #$0, $2849(a5)
  02CEBC  beq.b    $2ced8
  02CEBE  cmpi.b   #$2, $2849(a5)
  02CEC4  beq.b    $2ced8
  02CEC6  cmpi.b   #$6, $2849(a5)
  02CECC  beq.b    $2ced8
  02CECE  cmpi.b   #$7, $2849(a5)
  02CED4  beq.b    $2ced8
  02CED6  bra.b    $2cee0
loc_02CED8:
  02CED8  move.b   d0, $5(a0, d1.w)
  02CEDC  move.b   d0, $6(a0, d1.w)
loc_02CEE0:
  02CEE0  move.w   #$a, $d2(a4)               ; o.acao_a
  02CEE6  move.l   #$2ceec, (a4)              ; -> roleta_espera_10

; ----------------------------------------------------------------------
roleta_espera_10:   ; $02CEEC
  02CEEC  subi.w   #$1, $d2(a4)               ; o.acao_a
  02CEF2  bpl.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
roleta_fim:   ; $02CEF6
  02CEF6  movea.l  $36(a4), a0
  02CEFA  jmp      (a0)

; ----------------------------------------------------------------------
lutador_versao_normal:   ; $02CEFC
  02CEFC  cmpi.b   #$29, d0
  02CF00  bne.b    $2cf08
  02CF02  move.b   #$24, d0
  02CF06  rts      
loc_02CF08:
  02CF08  cmpi.b   #$26, d0
  02CF0C  bne.b    $2cf14
  02CF0E  move.b   #$15, d0
  02CF12  rts      
loc_02CF14:
  02CF14  cmpi.b   #$27, d0
  02CF18  bne.b    $2cf20
  02CF1A  move.b   #$16, d0
  02CF1E  rts      
loc_02CF20:
  02CF20  cmpi.b   #$28, d0
  02CF24  bne.b    $2cf2a
  02CF26  move.b   #$17, d0
loc_02CF2A:
  02CF2A  rts      

; ----------------------------------------------------------------------
ordem_jogador_inicio:   ; $02CF2C
  02CF2C  moveq    #$0, d0
  02CF2E  moveq    #$5, d7
  02CF30  lea.l    $b4c38.l, a0
  02CF36  lea.l    $fc(a4), a1
loc_02CF3A:
  02CF3A  move.l   (a0)+, (a1)+
  02CF3C  dbra     d7, $2cf3a
  02CF40  moveq    #$2, d0
  02CF42  add.b    $170(a4), d0               ; o.cpu
  02CF46  bset.b   d0, $6be6(a5)
  02CF4A  beq.b    $2cf54
  02CF4C  move.b   $170(a4), d0               ; o.cpu
  02CF50  bset.b   d0, $5cb(a5)
loc_02CF54:
  02CF54  clr.w    $d8(a4)                    ; o.acao_d
  02CF58  move.w   #$7095, d1
  02CF5C  tst.b    d0
  02CF5E  beq.b    $2cf64
  02CF60  move.w   #$7395, d1
loc_02CF64:
  02CF64  move.w   d1, $fc(a4)
  02CF68  move.l   #$2cf6e, (a4)              ; -> ordem_jogador_espera_fila

; ----------------------------------------------------------------------
ordem_jogador_espera_fila:   ; $02CF6E
  02CF6E  move.b   $5c6(a5), d0
  02CF72  andi.b   #$3, d0
  02CF76  cmpi.b   #$3, d0
  02CF7A  beq.b    $2cf7e
  02CF7C  rts      
loc_02CF7E:
  02CF7E  movea.l  $c6(a4), a0
  02CF82  move.b   $4(a0), d0
  02CF86  cmp.b    $5(a0), d0
  02CF8A  beq.w    $2d324                     ; ordem_jogador_single
  02CF8E  lea.l    $2d452(pc), a0
  02CF92  nop      
  02CF94  bsr.w    $27366                     ; obj_cria
  02CF98  move.b   $170(a4), $170(a1)         ; o.cpu
  02CF9E  move.l   $c6(a4), $c6(a1)
  02CFA4  move.l   #$2cfaa, (a4)              ; -> ordem_jogador_espera_painel

; ----------------------------------------------------------------------
ordem_jogador_espera_painel:   ; $02CFAA
  02CFAA  btst.b   #$0, $ce(a4)
  02CFB0  bne.b    $2cfb4
  02CFB2  rts      
loc_02CFB4:
  02CFB4  move.w   #$a, $d2(a4)               ; o.acao_a
  02CFBA  move.l   #$2cfc0, (a4)              ; -> ordem_jogador_le_controle

; ----------------------------------------------------------------------
ordem_jogador_le_controle:   ; $02CFC0
  02CFC0  moveq    #$0, d1
  02CFC2  move.b   $170(a4), d1               ; o.cpu
  02CFC6  btst.l   d1, $27f2(a5)
  02CFCA  beq.w    $2d3c6                     ; ordem_cpu_decide
  02CFCE  add.b    d1, d1
  02CFD0  move.b   $10fd97.l, d0
  02CFD6  lea.l    $b4cca.l, a0
  02CFDC  tst.b    d1
  02CFDE  beq.b    $2cfec
  02CFE0  move.b   $10fd9d.l, d0
  02CFE6  lea.l    $b4ce8.l, a0
loc_02CFEC:
  02CFEC  movem.l  d0-d1, -(a7)
  02CFF0  jsr      $72d8.l                    ; texto_8x8
  02CFF6  movem.l  (a7)+, d0-d1
  02CFFA  tst.b    $10fd82.l
  02D000  bne.b    $2d04e
  02D002  cmpi.b   #$4, $2849(a5)
  02D008  bge.b    $2d04e
  02D00A  cmpi.b   #$3, $27f2(a5)
  02D010  bne.b    $2d04e
  02D012  addq.w   #$1, d1
  02D014  move.b   $10fdad.l, d2
  02D01A  btst.l   d1, d2
  02D01C  beq.b    $2d04e
  02D01E  tst.b    -$7f34(a5)
  02D022  bne.b    $2d03a
  02D024  move.b   $27ea(a5), d6
  02D028  addi.b   #$1, d6
  02D02C  cmpi.b   #$9, d6
  02D030  blt.b    $2d034
  02D032  moveq    #$0, d6
loc_02D034:
  02D034  move.b   d6, -$7f34(a5)
  02D038  bra.b    $2d03e
loc_02D03A:
  02D03A  clr.b    -$7f34(a5)
loc_02D03E:
  02D03E  movem.l  d0-d1/a0, -(a7)
  02D042  move.w   #$1d, d0
  02D046  jsr      $7a98.w                    ; play_sound
  02D04A  movem.l  (a7)+, d0-d1/a0
loc_02D04E:
  02D04E  movea.l  $84(a4), a3                ; o.pai
  02D052  tst.w    $d2(a3)
  02D056  bpl.b    $2d05c
  02D058  move.b   #$10, d0
loc_02D05C:
  02D05C  move.b   d0, d7
  02D05E  andi.b   #$f, d7
  02D062  tst.b    d7
  02D064  beq.b    $2d076
  02D066  movem.l  d0-d1/a0, -(a7)
  02D06A  move.w   #$1c, d0
  02D06E  jsr      $7a98.w                    ; play_sound
  02D072  movem.l  (a7)+, d0-d1/a0
loc_02D076:
  02D076  clr.b    $d8(a4)                    ; o.acao_d
  02D07A  btst.b   #$3, d0
  02D07E  beq.b    $2d088
  02D080  move.b   #$2, $d8(a4)               ; o.acao_d
  02D086  bra.b    $2d0b0
loc_02D088:
  02D088  btst.b   #$2, d0
  02D08C  beq.b    $2d096
  02D08E  move.b   #$1, $d8(a4)               ; o.acao_d
  02D094  bra.b    $2d0b0
loc_02D096:
  02D096  btst.b   #$0, d0
  02D09A  beq.b    $2d0a4
  02D09C  move.b   #$1, $d8(a4)               ; o.acao_d
  02D0A2  bra.b    $2d0b0
loc_02D0A4:
  02D0A4  btst.b   #$1, d0
  02D0A8  beq.b    $2d0b0
  02D0AA  move.b   #$2, $d8(a4)               ; o.acao_d
loc_02D0B0:
  02D0B0  btst.b   #$4, d0
  02D0B4  bne.w    $2d190                     ; ordem_jogador_confirma
  02D0B8  moveq    #$0, d1
  02D0BA  move.b   $170(a4), d1               ; o.cpu
  02D0BE  btst.l   d1, $27f2(a5)
  02D0C2  beq.w    $2d18e
  02D0C6  add.w    d1, d1
  02D0C8  move.b   $10fdac.l, d2
  02D0CE  btst.l   d1, d2
  02D0D0  beq.w    $2d18e
  02D0D4  movea.l  $58(a4), a1                ; o.vel_y
  02D0D8  movea.l  $54(a4), a2                ; o.freio_x
  02D0DC  movea.l  $50(a4), a3                ; o.vel_x
  02D0E0  movea.l  $c6(a4), a0
  02D0E4  tst.b    $3(a0)
  02D0E8  beq.w    $2d10e
  02D0EC  cmpi.b   #$1, $3(a0)
  02D0F2  bne.b    $2d102
  02D0F4  movea.l  $50(a4), a1                ; o.vel_x
  02D0F8  movea.l  $58(a4), a2                ; o.vel_y
  02D0FC  movea.l  $54(a4), a3                ; o.freio_x
  02D100  bra.b    $2d10e
loc_02D102:
  02D102  movea.l  $50(a4), a1                ; o.vel_x
  02D106  movea.l  $58(a4), a2                ; o.vel_y
  02D10A  movea.l  $54(a4), a3                ; o.freio_x
loc_02D10E:
  02D10E  cmpi.b   #$1, $3(a0)
  02D114  bgt.w    $2d18e
  02D118  move.w   $72(a3), d0
  02D11C  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D120  move.w   #$7093, d0
  02D124  tst.b    d1
  02D126  beq.b    $2d12c
  02D128  move.w   #$7453, d0
loc_02D12C:
  02D12C  move.w   d0, $e0(a4)                ; o.est0
  02D130  lea.l    $e0(a4), a0                ; o.est0
  02D134  movem.l  d1/a1-a3, -(a7)
  02D138  jsr      $72d8.l                    ; texto_8x8
  02D13E  movem.l  (a7)+, d1/a1-a3
  02D142  move.w   $72(a2), d0
  02D146  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D14A  move.w   #$708c, d0
  02D14E  tst.b    d1
  02D150  beq.b    $2d156
  02D152  move.w   #$744c, d0
loc_02D156:
  02D156  move.w   d0, $e0(a4)                ; o.est0
  02D15A  lea.l    $e0(a4), a0                ; o.est0
  02D15E  movem.l  d1/a1-a3, -(a7)
  02D162  jsr      $72d8.l                    ; texto_8x8
  02D168  movem.l  (a7)+, d1/a1-a3
  02D16C  move.w   $72(a1), d0
  02D170  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D174  move.w   #$7085, d0
  02D178  tst.b    d1
  02D17A  beq.b    $2d180
  02D17C  move.w   #$7445, d0
loc_02D180:
  02D180  move.w   d0, $e0(a4)                ; o.est0
  02D184  lea.l    $e0(a4), a0                ; o.est0
  02D188  jsr      $72d8.l                    ; texto_8x8
loc_02D18E:
  02D18E  rts      

; ----------------------------------------------------------------------
ordem_jogador_confirma:   ; $02D190
  02D190  movem.l  d0-d1/a0, -(a7)
  02D194  move.w   #$1d, d0
  02D198  jsr      $7a98.w                    ; play_sound
  02D19C  movem.l  (a7)+, d0-d1/a0
  02D1A0  move.b   #$3, $d8(a4)               ; o.acao_d
  02D1A6  movea.l  $c6(a4), a0
  02D1AA  tst.b    $3(a0)
  02D1AE  bne.b    $2d1f4
  02D1B0  move.b   $170(a4), d0               ; o.cpu
  02D1B4  bset.b   d0, $5ca(a5)
  02D1B8  move.l   #$2d1c0, (a4)              ; -> ordem_jogador_confirma_2
  02D1BE  rts      
        ; ...
loc_02D1F4:
  02D1F4  move.b   $170(a4), d0               ; o.cpu
  02D1F8  bset.b   d0, $5ca(a5)
  02D1FC  movea.l  $c6(a4), a0
  02D200  move.b   #$2, $3(a0)
  02D206  movea.l  $84(a4), a0                ; o.pai
  02D20A  subi.b   #$1, $d6(a0)
  02D210  movea.l  $c6(a4), a0
  02D214  move.b   #$3, $3(a0)
  02D21A  cmpi.b   #$2, (a0)
  02D21E  blt.b    $2d224
  02D220  bsr.w    $28b82                     ; time_reconhece
loc_02D224:
  02D224  move.l   #$2d22a, (a4)              ; -> ordem_jogador_parado

; ----------------------------------------------------------------------
ordem_jogador_confirma_2:   ; $02D1C0
  02D1C0  move.l   #$2d1c8, (a4)              ; -> ordem_jogador_proximo
  02D1C6  rts      

; ----------------------------------------------------------------------
ordem_jogador_proximo:   ; $02D1C8
  02D1C8  movea.l  $c6(a4), a0
  02D1CC  addq.b   #$1, $3(a0)
  02D1D0  move.w   #$6, $d2(a4)               ; o.acao_a
  02D1D6  move.l   #$2d1dc, (a4)              ; -> ordem_jogador_espera_6

; ----------------------------------------------------------------------
ordem_jogador_espera_6:   ; $02D1DC
  02D1DC  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D1E2  bmi.b    $2d1e6
  02D1E4  rts      
loc_02D1E6:
  02D1E6  move.w   #$a, $d2(a4)               ; o.acao_a
  02D1EC  move.l   #$2cfc0, (a4)              ; -> ordem_jogador_le_controle
  02D1F2  rts      

; ----------------------------------------------------------------------
ordem_jogador_parado:   ; $02D22A
  02D22A  rts      

; ----------------------------------------------------------------------
afinidade_monta_carinha:   ; $02D22C
  02D22C  subi.w   #$3d, d0
  02D230  bsr.w    $2cefc                     ; lutador_versao_normal
  02D234  lea.l    $1000a1.l, a0
  02D23A  moveq    #$0, d2
  02D23C  move.b   (a0, d0.w), d2
  02D240  cmpi.b   #$2, d2
  02D244  ble.b    $2d248
  02D246  moveq    #$2, d2
loc_02D248:
  02D248  lea.l    $b4ca4.l, a0
  02D24E  add.w    d2, d2
  02D250  move.w   (a0, d2.w), d2
  02D254  adda.w   d2, a0
  02D256  move.l   (a0)+, $e0(a4)             ; o.est0
  02D25A  move.l   (a0)+, $e4(a4)             ; o.est4
  02D25E  move.l   (a0)+, $e8(a4)             ; o.barra
  02D262  rts      

; ----------------------------------------------------------------------
numero_1:   ; $02D264
  02D264  move.l   #$2d294, (a4)              ; -> numero_1_mostra
  02D26A  move.w   #$1b9, $72(a4)             ; o.acao
  02D270  move.w   #$43, $1c(a4)
  02D276  move.w   #$18, $18(a4)              ; o.x
  02D27C  move.b   #$8a, $3a(a4)
  02D282  tst.b    $170(a4)                   ; o.cpu
  02D286  beq.b    $2d294                     ; numero_1_mostra
  02D288  move.w   #$124, $18(a4)             ; o.x
  02D28E  move.b   #$8b, $3a(a4)

; ----------------------------------------------------------------------
numero_1_mostra:   ; $02D294
  02D294  btst.b   #$7, $5cf(a5)
  02D29A  beq.w    $2732e                     ; obj_mostra_sprite
  02D29E  jmp      $34a8.l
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
numero_2:   ; $02D2A4
  02D2A4  move.l   #$2d2d4, (a4)              ; -> numero_2_mostra
  02D2AA  move.w   #$1ba, $72(a4)             ; o.acao
  02D2B0  move.w   #$73, $1c(a4)
  02D2B6  move.w   #$18, $18(a4)              ; o.x
  02D2BC  move.b   #$8a, $3a(a4)
  02D2C2  tst.b    $170(a4)                   ; o.cpu
  02D2C6  beq.b    $2d2d4                     ; numero_2_mostra
  02D2C8  move.w   #$124, $18(a4)             ; o.x
  02D2CE  move.b   #$8b, $3a(a4)

; ----------------------------------------------------------------------
numero_2_mostra:   ; $02D2D4
  02D2D4  btst.b   #$7, $5cf(a5)
  02D2DA  beq.w    $2732e                     ; obj_mostra_sprite
  02D2DE  jmp      $34a8.l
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
numero_3:   ; $02D2E4
  02D2E4  move.l   #$2d314, (a4)              ; -> numero_3_mostra
  02D2EA  move.w   #$1bb, $72(a4)             ; o.acao
  02D2F0  move.w   #$a5, $1c(a4)
  02D2F6  move.w   #$18, $18(a4)              ; o.x
  02D2FC  move.b   #$8a, $3a(a4)
  02D302  tst.b    $170(a4)                   ; o.cpu
  02D306  beq.b    $2d314                     ; numero_3_mostra
  02D308  move.w   #$124, $18(a4)             ; o.x
  02D30E  move.b   #$8b, $3a(a4)

; ----------------------------------------------------------------------
numero_3_mostra:   ; $02D314
  02D314  btst.b   #$7, $5cf(a5)
  02D31A  beq.w    $2732e                     ; obj_mostra_sprite
  02D31E  jmp      $34a8.l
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
ordem_jogador_single:   ; $02D324
  02D324  move.b   #$0, $a(a0)
  02D32A  move.b   #$1, $b(a0)
  02D330  move.b   #$2, $c(a0)
  02D336  move.w   #$50, $d2(a4)              ; o.acao_a
  02D33C  move.l   #$2d342, (a4)              ; -> ordem_jogador_single_espera

; ----------------------------------------------------------------------
ordem_jogador_single_espera:   ; $02D342
  02D342  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D348  bmi.w    $2d3aa
  02D34C  tst.b    $10fd82.l
  02D352  bne.b    $2d3a8
  02D354  cmpi.b   #$4, $2849(a5)
  02D35A  bge.b    $2d3a8
  02D35C  cmpi.b   #$3, $27f2(a5)
  02D362  blt.b    $2d3a8
  02D364  moveq    #$0, d1
  02D366  move.b   $170(a4), d1               ; o.cpu
  02D36A  add.w    d1, d1
  02D36C  addq.w   #$1, d1
  02D36E  move.b   $10fdad.l, d2
  02D374  btst.l   d1, d2
  02D376  beq.b    $2d3a8
  02D378  tst.b    -$7f34(a5)
  02D37C  bne.b    $2d394
  02D37E  move.b   $27ea(a5), d6
  02D382  addi.b   #$1, d6
  02D386  cmpi.b   #$9, d6
  02D38A  blt.b    $2d38e
  02D38C  moveq    #$0, d6
loc_02D38E:
  02D38E  move.b   d6, -$7f34(a5)
  02D392  bra.b    $2d398
loc_02D394:
  02D394  clr.b    -$7f34(a5)
loc_02D398:
  02D398  movem.l  d0-d1/a0, -(a7)
  02D39C  move.w   #$1d, d0
  02D3A0  jsr      $7a98.w                    ; play_sound
  02D3A4  movem.l  (a7)+, d0-d1/a0
loc_02D3A8:
  02D3A8  rts      
loc_02D3AA:
  02D3AA  movea.l  $c6(a4), a0
  02D3AE  move.b   #$3, $3(a0)
  02D3B4  movea.l  $84(a4), a0                ; o.pai
  02D3B8  subi.b   #$1, $d6(a0)
  02D3BE  move.l   #$2d22a, (a4)              ; -> ordem_jogador_parado
  02D3C4  rts      

; ----------------------------------------------------------------------
ordem_cpu_decide:   ; $02D3C6
  02D3C6  btst.b   #$3, $5cf(a5)
  02D3CC  bne.w    $2d41e
  02D3D0  btst.b   #$2, $5cf(a5)
  02D3D6  bne.b    $2d414
  02D3D8  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D3DE  bmi.b    $2d3e2
  02D3E0  rts      
loc_02D3E2:
  02D3E2  moveq    #$3, d1
  02D3E4  bsr.w    $296a4                     ; sorteia_ate
  02D3E8  tst.b    d0
  02D3EA  bne.b    $2d3f6
  02D3EC  bset.b   #$3, $5cf(a5)
  02D3F2  bra.w    $2d190                     ; ordem_jogador_confirma
loc_02D3F6:
  02D3F6  bset.b   #$2, $5cf(a5)
  02D3FC  move.b   #$2, $d8(a4)               ; o.acao_d
  02D402  cmpi.b   #$2, d0
  02D406  beq.w    $2d0b8
  02D40A  move.b   #$1, $d8(a4)               ; o.acao_d
  02D410  bra.w    $2d0b8
loc_02D414:
  02D414  bset.b   #$3, $5cf(a5)
  02D41A  bra.w    $2d190                     ; ordem_jogador_confirma
loc_02D41E:
  02D41E  btst.b   #$4, $5cf(a5)
  02D424  bne.w    $2d190                     ; ordem_jogador_confirma
  02D428  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D42E  bmi.b    $2d432
  02D430  rts      
loc_02D432:
  02D432  jsr      $33a8.l                    ; random
  02D438  btst.b   #$7, d0
  02D43C  bne.b    $2d442
  02D43E  bra.w    $2d190                     ; ordem_jogador_confirma
loc_02D442:
  02D442  bset.b   #$4, $5cf(a5)
  02D448  move.b   #$1, $d8(a4)               ; o.acao_d
  02D44E  bra.w    $2d0b8
        ; ...
loc_02D0B8:
  02D0B8  moveq    #$0, d1
  02D0BA  move.b   $170(a4), d1               ; o.cpu
  02D0BE  btst.l   d1, $27f2(a5)
  02D0C2  beq.w    $2d18e
  02D0C6  add.w    d1, d1
  02D0C8  move.b   $10fdac.l, d2
  02D0CE  btst.l   d1, d2
  02D0D0  beq.w    $2d18e
  02D0D4  movea.l  $58(a4), a1                ; o.vel_y
  02D0D8  movea.l  $54(a4), a2                ; o.freio_x
  02D0DC  movea.l  $50(a4), a3                ; o.vel_x
  02D0E0  movea.l  $c6(a4), a0
  02D0E4  tst.b    $3(a0)
  02D0E8  beq.w    $2d10e
  02D0EC  cmpi.b   #$1, $3(a0)
  02D0F2  bne.b    $2d102
  02D0F4  movea.l  $50(a4), a1                ; o.vel_x
  02D0F8  movea.l  $58(a4), a2                ; o.vel_y
  02D0FC  movea.l  $54(a4), a3                ; o.freio_x
  02D100  bra.b    $2d10e
loc_02D102:
  02D102  movea.l  $50(a4), a1                ; o.vel_x
  02D106  movea.l  $58(a4), a2                ; o.vel_y
  02D10A  movea.l  $54(a4), a3                ; o.freio_x
loc_02D10E:
  02D10E  cmpi.b   #$1, $3(a0)
  02D114  bgt.w    $2d18e
  02D118  move.w   $72(a3), d0
  02D11C  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D120  move.w   #$7093, d0
  02D124  tst.b    d1
  02D126  beq.b    $2d12c
  02D128  move.w   #$7453, d0
loc_02D12C:
  02D12C  move.w   d0, $e0(a4)                ; o.est0
  02D130  lea.l    $e0(a4), a0                ; o.est0
  02D134  movem.l  d1/a1-a3, -(a7)
  02D138  jsr      $72d8.l                    ; texto_8x8
  02D13E  movem.l  (a7)+, d1/a1-a3
  02D142  move.w   $72(a2), d0
  02D146  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D14A  move.w   #$708c, d0
  02D14E  tst.b    d1
  02D150  beq.b    $2d156
  02D152  move.w   #$744c, d0
loc_02D156:
  02D156  move.w   d0, $e0(a4)                ; o.est0
  02D15A  lea.l    $e0(a4), a0                ; o.est0
  02D15E  movem.l  d1/a1-a3, -(a7)
  02D162  jsr      $72d8.l                    ; texto_8x8
  02D168  movem.l  (a7)+, d1/a1-a3
  02D16C  move.w   $72(a1), d0
  02D170  bsr.w    $2d22c                     ; afinidade_monta_carinha
  02D174  move.w   #$7085, d0
  02D178  tst.b    d1
  02D17A  beq.b    $2d180
  02D17C  move.w   #$7445, d0
loc_02D180:
  02D180  move.w   d0, $e0(a4)                ; o.est0
  02D184  lea.l    $e0(a4), a0                ; o.est0
  02D188  jsr      $72d8.l                    ; texto_8x8
loc_02D18E:
  02D18E  rts      

; ----------------------------------------------------------------------
painel_1st_inicio:   ; $02D452
  02D452  move.w   #$220, $2c(a4)             ; o.camada
  02D458  move.w   #$6, $72(a4)               ; o.acao
  02D45E  bset.b   #$7, $3b(a4)
  02D464  move.l   #$2d494, (a4)              ; -> painel_1st_entra
  02D46A  move.w   #$7, $d2(a4)               ; o.acao_a
  02D470  move.b   #$83, $3a(a4)
  02D476  move.w   #$c7, $1c(a4)
  02D47C  move.w   #$fff0, $18(a4)            ; o.x
  02D482  tst.b    $170(a4)                   ; o.cpu
  02D486  beq.b    $2d494                     ; painel_1st_entra
  02D488  move.w   #$150, $18(a4)             ; o.x
  02D48E  move.b   #$84, $3a(a4)

; ----------------------------------------------------------------------
painel_1st_entra:   ; $02D494
  02D494  addi.w   #$10, $18(a4)              ; o.x
  02D49A  tst.b    $170(a4)                   ; o.cpu
  02D49E  beq.b    $2d4a6
  02D4A0  subi.w   #$20, $18(a4)              ; o.x
loc_02D4A6:
  02D4A6  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D4AC  bpl.w    $2732e                     ; obj_mostra_sprite
  02D4B0  move.w   #$50, $18(a4)              ; o.x
  02D4B6  tst.b    $170(a4)                   ; o.cpu
  02D4BA  beq.b    $2d4c2
  02D4BC  move.w   #$f0, $18(a4)              ; o.x
loc_02D4C2:
  02D4C2  movea.l  $84(a4), a0                ; o.pai
  02D4C6  bset.b   #$0, $ce(a0)
  02D4CC  move.l   #$2d4d6, (a4)              ; -> painel_1st_branco
  02D4D2  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_1st_branco:   ; $02D4D6
  02D4D6  move.w   #$2, $d2(a4)               ; o.acao_a
  02D4DC  move.b   #$fe, $3a(a4)
  02D4E2  move.l   #$2d4e8, (a4)              ; -> painel_1st_branco_2

; ----------------------------------------------------------------------
painel_1st_branco_2:   ; $02D4E8
  02D4E8  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D4EE  bpl.w    $2732e                     ; obj_mostra_sprite
  02D4F2  move.b   #$fd, $3a(a4)
  02D4F8  move.l   #$2d504, (a4)              ; -> painel_1st_preto
  02D4FE  move.w   #$2, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
painel_1st_preto:   ; $02D504
  02D504  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D50A  bpl.w    $2732e                     ; obj_mostra_sprite
  02D50E  move.b   #$83, $3a(a4)
  02D514  tst.b    $170(a4)                   ; o.cpu
  02D518  beq.b    $2d520
  02D51A  move.b   #$84, $3a(a4)
loc_02D520:
  02D520  move.l   #$2d526, (a4)              ; -> painel_1st_mostra

; ----------------------------------------------------------------------
painel_1st_mostra:   ; $02D526
  02D526  movea.l  $c6(a4), a0
  02D52A  tst.b    $3(a0)
  02D52E  beq.w    $2732e                     ; obj_mostra_sprite
  02D532  move.l   #$2d538, (a4)              ; -> painel_1st_achata

; ----------------------------------------------------------------------
painel_1st_achata:   ; $02D538
  02D538  subi.b   #$20, $2f(a4)
  02D53E  cmpi.b   #$1f, $2f(a4)
  02D544  bne.w    $2732e                     ; obj_mostra_sprite
  02D548  move.l   #$2d552, (a4)              ; -> painel_1st_achata_2
  02D54E  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_1st_achata_2:   ; $02D552
  02D552  clr.b    $2f(a4)
  02D556  move.l   #$2d560, (a4)              ; -> painel_vira_2nd
  02D55C  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_vira_2nd:   ; $02D560
  02D560  move.w   #$7, $72(a4)               ; o.acao
  02D566  move.w   #$4, $d2(a4)               ; o.acao_a
  02D56C  move.l   #$2d572, (a4)              ; -> painel_vira_2nd_espera

; ----------------------------------------------------------------------
painel_vira_2nd_espera:   ; $02D572
  02D572  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D578  bpl.w    $2732e                     ; obj_mostra_sprite
  02D57C  move.l   #$2d582, (a4)              ; -> painel_2nd_abre

; ----------------------------------------------------------------------
painel_2nd_abre:   ; $02D582
  02D582  addi.b   #$20, $2f(a4)
  02D588  cmpi.b   #$e0, $2f(a4)
  02D58E  bne.w    $2732e                     ; obj_mostra_sprite
  02D592  move.l   #$2d59c, (a4)              ; -> painel_2nd_branco
  02D598  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_2nd_branco:   ; $02D59C
  02D59C  move.b   #$ff, $2f(a4)
  02D5A2  movea.l  $84(a4), a0                ; o.pai
  02D5A6  bset.b   #$1, $ce(a0)
  02D5AC  move.w   #$2, $d2(a4)               ; o.acao_a
  02D5B2  move.b   #$fe, $3a(a4)
  02D5B8  move.l   #$2d5be, (a4)              ; -> painel_2nd_branco_2

; ----------------------------------------------------------------------
painel_2nd_branco_2:   ; $02D5BE
  02D5BE  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D5C4  bpl.w    $2732e                     ; obj_mostra_sprite
  02D5C8  move.b   #$fd, $3a(a4)
  02D5CE  move.l   #$2d5da, (a4)              ; -> painel_2nd_preto
  02D5D4  move.w   #$2, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
painel_2nd_preto:   ; $02D5DA
  02D5DA  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D5E0  bpl.w    $2732e                     ; obj_mostra_sprite
  02D5E4  move.b   #$83, $3a(a4)
  02D5EA  tst.b    $170(a4)                   ; o.cpu
  02D5EE  beq.b    $2d5f6
  02D5F0  move.b   #$84, $3a(a4)
loc_02D5F6:
  02D5F6  move.l   #$2d5fc, (a4)              ; -> painel_2nd_mostra

; ----------------------------------------------------------------------
painel_2nd_mostra:   ; $02D5FC
  02D5FC  movea.l  $c6(a4), a0
  02D600  cmpi.b   #$2, $3(a0)
  02D606  blt.w    $2732e                     ; obj_mostra_sprite
  02D60A  move.l   #$2d610, (a4)              ; -> painel_2nd_achata

; ----------------------------------------------------------------------
painel_2nd_achata:   ; $02D610
  02D610  subi.b   #$20, $2f(a4)
  02D616  cmpi.b   #$1f, $2f(a4)
  02D61C  bne.w    $2732e                     ; obj_mostra_sprite
  02D620  move.l   #$2d62a, (a4)              ; -> painel_2nd_achata_2
  02D626  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_2nd_achata_2:   ; $02D62A
  02D62A  clr.b    $2f(a4)
  02D62E  move.l   #$2d638, (a4)              ; -> painel_fim
  02D634  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
painel_fim:   ; $02D638
  02D638  jmp      $34a8.l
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
retrato_pequeno_pisca:   ; $02D67A
  02D67A  lea.l    $ca(a4), a0
  02D67E  tst.b    $d4(a4)                    ; o.acao_b
  02D682  bne.b    $2d692
  02D684  move.w   #$ffc1, $592e(a5)
  02D68A  ori.b    #$1, $d4(a4)               ; o.acao_b
  02D690  bra.b    $2d69a
loc_02D692:
  02D692  clr.b    $d4(a4)                    ; o.acao_b
  02D696  clr.w    $592e(a5)
loc_02D69A:
  02D69A  jsr      $4ff4.l                    ; paletas_soma_brilho
  02D6A0  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D6A6  bpl.w    $2732e                     ; obj_mostra_sprite
  02D6AA  move.l   #$2d6b0, (a4)              ; -> retrato_pequeno_escurece

; ----------------------------------------------------------------------
retrato_pequeno_escurece:   ; $02D6B0
  02D6B0  lea.l    $ca(a4), a0
  02D6B4  move.w   #$18, $592e(a5)
  02D6BA  jsr      $4ff4.l                    ; paletas_soma_brilho
  02D6C0  move.l   #$2d6c6, (a4)              ; -> retrato_pequeno_espera

; ----------------------------------------------------------------------
retrato_pequeno_espera:   ; $02D6C6
  02D6C6  btst.b   #$2, $5ce(a5)
  02D6CC  beq.w    $2732e                     ; obj_mostra_sprite
  02D6D0  move.l   #$2d6d6, (a4)              ; -> retrato_pequeno_sai

; ----------------------------------------------------------------------
retrato_pequeno_sai:   ; $02D6D6
  02D6D6  bra.w    $2732e                     ; obj_mostra_sprite

; ----------------------------------------------------------------------
retrato_pequeno_desliza:   ; $02D6F0
  02D6F0  subi.w   #$10, $18(a4)              ; o.x
  02D6F6  tst.b    $170(a4)                   ; o.cpu
  02D6FA  beq.b    $2d702
  02D6FC  addi.w   #$20, $18(a4)              ; o.x
loc_02D702:
  02D702  subi.w   #$1, $d2(a4)               ; o.acao_a
  02D708  bpl.w    $2732e                     ; obj_mostra_sprite
  02D70C  jmp      $34a8.l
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
cenario_da_luta_0:   ; $096286
  096286  jsr      $33a8.l                    ; random
  09628C  divu.w   #$7, d0
  096290  swap     d0
  096292  move.b   d0, $27ea(a5)
  096296  rts      

; ----------------------------------------------------------------------
cenario_da_luta_1p:   ; $096298
  096298  cmpi.b   #$7, $2849(a5)
  09629E  beq.w    $9636c
  0962A2  moveq    #$0, d0
  0962A4  move.b   $285c(a5), d0
  0962A8  cmpi.b   #$9, d0
  0962AC  bne.b    $962b8
  0962AE  move.w   #$1f, $6bf0(a5)
  0962B4  bra.w    $9631e
loc_0962B8:
  0962B8  cmpi.b   #$a, d0
  0962BC  bne.b    $962c8
  0962BE  move.w   #$3f, $6bf0(a5)
  0962C4  bra.w    $9631e
loc_0962C8:
  0962C8  cmpi.b   #$b, d0
  0962CC  bne.b    $962d8
  0962CE  move.w   #$7f, $6bf0(a5)
  0962D4  bra.w    $9631e
loc_0962D8:
  0962D8  cmpi.b   #$d, d0
  0962DC  bne.b    $962e8
  0962DE  move.w   #$ff, $6bf0(a5)
  0962E4  bra.w    $9631e
loc_0962E8:
  0962E8  tst.b    $6bf9(a5)
  0962EC  bpl.b    $96332
  0962EE  tst.b    $6bf8(a5)
  0962F2  bne.b    $9632a
  0962F4  jsr      $33a8.l                    ; random
  0962FA  divu.w   #$4, d0
  0962FE  swap     d0
loc_096300:
  096300  moveq    #$0, d1
  096302  move.w   $6bf0(a5), d1
  096306  btst.l   d0, d1
  096308  beq.b    $96316
  09630A  addq.w   #$1, d0
  09630C  cmpi.b   #$5, d0
  096310  bcs.b    $96300
  096312  moveq    #$0, d0
  096314  bra.b    $96300
loc_096316:
  096316  move.b   d0, $27ea(a5)
  09631A  bra.w    $9633e
loc_09631E:
  09631E  bsr.w    $964c8                     ; motor_0964c8
  096322  move.b   d0, $27ea(a5)
  096326  bra.w    $9633e
loc_09632A:
  09632A  clr.b    $6bf8(a5)
  09632E  bra.w    $9633e
loc_096332:
  096332  move.b   $6bf9(a5), $27ea(a5)
  096338  move.b   #$ff, $6bf9(a5)
loc_09633E:
  09633E  cmpi.b   #$c, $285c(a5)
  096344  bne.b    $9634c
  096346  tst.b    $6d44(a5)
  09634A  bne.b    $96364
loc_09634C:
  09634C  move.b   $285f(a5), $27ed(a5)
  096352  move.b   $2860(a5), $27ee(a5)
  096358  move.b   $2861(a5), $27ef(a5)
  09635E  move.b   $286b(a5), $27f0(a5)
loc_096364:
  096364  move.b   $6bf6(a5), $6bf7(a5)
  09636A  rts      
loc_09636C:
  09636C  jsr      $332b0.l                   ; comum_conta_bits
  096372  tst.w    d0
  096374  bne.b    $96388
  096376  jsr      $33a8.l                    ; random
  09637C  divu.w   #$7, d0
  096380  swap     d0
  096382  move.b   d0, $27ea(a5)
  096386  bra.b    $9633e
loc_096388:
  096388  cmpi.b   #$d, $285c(a5)
  09638E  bne.b    $96398
  096390  move.b   #$8, $27ea(a5)
  096396  bra.b    $9633e
loc_096398:
  096398  move.b   $27ea(a5), d0
  09639C  addq.b   #$1, d0
  09639E  cmpi.b   #$8, d0
  0963A2  bcc.b    $963aa
  0963A4  move.b   d0, $27ea(a5)
  0963A8  bra.b    $9633e
loc_0963AA:
  0963AA  clr.b    $27ea(a5)
  0963AE  bra.b    $9633e

; ----------------------------------------------------------------------
cenario_da_luta_2p:   ; $0963B0
  0963B0  cmpi.b   #$7, $2849(a5)
  0963B6  beq.w    $96484
  0963BA  moveq    #$0, d0
  0963BC  move.b   $284b(a5), d0
  0963C0  cmpi.b   #$9, d0
  0963C4  bne.b    $963d0
  0963C6  move.w   #$1f, $6bf0(a5)
  0963CC  bra.w    $96436
loc_0963D0:
  0963D0  cmpi.b   #$a, d0
  0963D4  bne.b    $963e0
  0963D6  move.w   #$3f, $6bf0(a5)
  0963DC  bra.w    $96436
loc_0963E0:
  0963E0  cmpi.b   #$b, d0
  0963E4  bne.b    $963f0
  0963E6  move.w   #$7f, $6bf0(a5)
  0963EC  bra.w    $96436
loc_0963F0:
  0963F0  cmpi.b   #$d, d0
  0963F4  bne.b    $96400
  0963F6  move.w   #$ff, $6bf0(a5)
  0963FC  bra.w    $96436
loc_096400:
  096400  tst.b    $6bf9(a5)
  096404  bpl.b    $9644a
  096406  tst.b    $6bf8(a5)
  09640A  bne.b    $96442
  09640C  jsr      $33a8.l                    ; random
  096412  divu.w   #$4, d0
  096416  swap     d0
loc_096418:
  096418  moveq    #$0, d1
  09641A  move.w   $6bf0(a5), d1
  09641E  btst.l   d0, d1
  096420  beq.b    $9642e
  096422  addq.w   #$1, d0
  096424  cmpi.b   #$5, d0
  096428  bcs.b    $96418
  09642A  moveq    #$0, d0
  09642C  bra.b    $96418
loc_09642E:
  09642E  move.b   d0, $27ea(a5)
  096432  bra.w    $96456
loc_096436:
  096436  bsr.w    $964c8                     ; motor_0964c8
  09643A  move.b   d0, $27ea(a5)
  09643E  bra.w    $96456
loc_096442:
  096442  clr.b    $6bf8(a5)
  096446  bra.w    $96456
loc_09644A:
  09644A  move.b   $6bf9(a5), $27ea(a5)
  096450  move.b   #$ff, $6bf9(a5)
loc_096456:
  096456  cmpi.b   #$c, $284b(a5)
  09645C  bne.b    $96464
  09645E  tst.b    $6d44(a5)
  096462  bne.b    $9647c
loc_096464:
  096464  move.b   $284e(a5), $27ed(a5)
  09646A  move.b   $284f(a5), $27ee(a5)
  096470  move.b   $2850(a5), $27ef(a5)
  096476  move.b   $285a(a5), $27f0(a5)
loc_09647C:
  09647C  move.b   $6bf6(a5), $6bf7(a5)
  096482  rts      
loc_096484:
  096484  jsr      $332b0.l                   ; comum_conta_bits
  09648A  tst.w    d0
  09648C  bne.b    $964a0
  09648E  jsr      $33a8.l                    ; random
  096494  divu.w   #$7, d0
  096498  swap     d0
  09649A  move.b   d0, $27ea(a5)
  09649E  bra.b    $96456
loc_0964A0:
  0964A0  cmpi.b   #$d, $284b(a5)
  0964A6  bne.b    $964b0
  0964A8  move.b   #$8, $27ea(a5)
  0964AE  bra.b    $96456
loc_0964B0:
  0964B0  move.b   $27ea(a5), d0
  0964B4  addq.b   #$1, d0
  0964B6  cmpi.b   #$8, d0
  0964BA  bcc.b    $964c2
  0964BC  move.b   d0, $27ea(a5)
  0964C0  bra.b    $96456
loc_0964C2:
  0964C2  clr.b    $27ea(a5)
  0964C6  bra.b    $96456

; ----------------------------------------------------------------------
motor_0964c8:   ; $0964C8
  0964C8  moveq    #$0, d0
  0964CA  moveq    #$0, d1
  0964CC  move.w   $6bf0(a5), d1
  0964D0  moveq    #$8, d7
loc_0964D2:
  0964D2  btst.l   d0, d1
  0964D4  beq.b    $964d8
  0964D6  addq.w   #$1, d0
loc_0964D8:
  0964D8  dbra     d7, $964d2
  0964DC  rts      

; ----------------------------------------------------------------------
cenario_grava:   ; $0964DE
  0964DE  moveq    #$0, d0
  0964E0  tst.b    -$7f34(a5)
  0964E4  beq.b    $964f8
  0964E6  move.b   #$2, $6bf4(a5)
  0964EC  move.b   -$7f34(a5), d0
  0964F0  subq.b   #$1, d0
  0964F2  move.b   d0, $27ea(a5)
  0964F6  rts      
loc_0964F8:
  0964F8  tst.b    $6bf4(a5)
  0964FC  bmi.b    $9653c
  0964FE  bne.b    $96512
loc_096500:
  096500  clr.b    $6bf4(a5)
  096504  jsr      $33a8.l                    ; random
  09650A  divu.w   #$8, d0
  09650E  swap     d0
  096510  bra.b    $96524
loc_096512:
  096512  move.b   #$1, $6bf4(a5)
  096518  jsr      $33a8.l                    ; random
  09651E  divu.w   #$8, d0
  096522  swap     d0
loc_096524:
  096524  cmp.b    $27ea(a5), d0
  096528  bne.b    $96536
  09652A  addq.b   #$1, d0
  09652C  cmpi.b   #$8, d0
  096530  bcs.w    $96536
  096534  clr.b    d0
loc_096536:
  096536  move.b   d0, $27ea(a5)
  09653A  rts      
loc_09653C:
  09653C  jsr      $33a8.l                    ; random
  096542  andi.w   #$1, d0
  096546  beq.b    $96500
  096548  bra.b    $96512
