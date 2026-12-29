; KOF'98 (68000), rotinas de congratulations. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
degrade_inicio:   ; $08F464
  08F464  move.w   #$10c0, d0
  08F468  moveq    #$14, d1
  08F46A  lea.l    $b3cde.l, a0
  08F470  jsr      $7b20.l                    ; camada_reserva_sprites
  08F476  move.w   #$20, $60(a4)
  08F47C  move.w   $70(a4), d0                ; o.char_id
  08F480  moveq    #$13, d1
  08F482  moveq    #$1f, d2
  08F484  jsr      $296d6.l                   ; camada_apaga_tiles
  08F48A  move.w   #$ffc0, $c6(a4)
  08F490  move.w   $c6(a4), $592e(a5)
  08F496  lea.l    $8f4ac(pc), a0
  08F49A  nop      
  08F49C  jsr      $4ff4.l                    ; paletas_soma_brilho
  08F4A2  move.l   #$8f4b6, (a4)              ; -> degrade_monta
  08F4A8  bra.w    $8f4b6                     ; degrade_monta

; ----------------------------------------------------------------------
degrade_monta:   ; $08F4B6
  08F4B6  move.w   $70(a4), d0                ; o.char_id
  08F4BA  move.l   #$e6b72, $84(a4)           ; o.pai
  08F4C2  move.w   #$13, d4
  08F4C6  move.w   #$d, d2
  08F4CA  jsr      $2d914.l                   ; camada_envia_tiles
  08F4D0  move.l   #$8f4d6, (a4)              ; -> degrade_sai_do_branco

; ----------------------------------------------------------------------
degrade_sai_do_branco:   ; $08F4D6
  08F4D6  addi.w   #$1, $c6(a4)
  08F4DC  cmpi.w   #$1, $c6(a4)
  08F4E2  beq.b    $8f4f8
  08F4E4  move.w   $c6(a4), $592e(a5)
  08F4EA  lea.l    $8f4ac(pc), a0
  08F4EE  jsr      $4ff4.l                    ; paletas_soma_brilho
  08F4F4  bra.w    $8f502                     ; camada_desenha_2
loc_08F4F8:
  08F4F8  addq.b   #$1, $5d1(a5)
  08F4FC  move.l   #$8f502, (a4)              ; -> camada_desenha_2

; ----------------------------------------------------------------------
camada_desenha_2:   ; $08F502
  08F502  jsr      $8314.l                    ; camada_zoom
  08F508  jmp      $7e34.l                    ; camada_posiciona

; ----------------------------------------------------------------------
letreiro_inicio:   ; $08F50E
  08F50E  move.w   #$10c0, d0
  08F512  moveq    #$14, d1
  08F514  lea.l    $b3cde.l, a0
  08F51A  jsr      $7b20.l                    ; camada_reserva_sprites
  08F520  move.w   #$20, $60(a4)
  08F526  move.w   $70(a4), d0                ; o.char_id
  08F52A  moveq    #$13, d1
  08F52C  moveq    #$1f, d2
  08F52E  jsr      $296d6.l                   ; camada_apaga_tiles
  08F534  ori.b    #$20, $90(a4)              ; o.caixa0
  08F53A  move.w   #$feb0, $18(a4)            ; o.x
  08F540  move.w   #$ffa8, $1c(a4)
  08F546  move.l   #$48000, $50(a4)           ; o.vel_x
  08F54E  move.l   #$8000, $c2(a4)            ; o.acao_e
  08F556  move.w   $70(a4), d0                ; o.char_id
  08F55A  move.l   #$e6fd2, $84(a4)           ; o.pai
  08F562  move.w   #$12, d4
  08F566  moveq    #$3, d2
  08F568  jsr      $2d914.l                   ; camada_envia_tiles
  08F56E  lea.l    $8f5a4(pc), a0
  08F572  nop      
  08F574  move.w   #$7500, d0
  08F578  jsr      $3434.l                    ; spawn_object
  08F57E  move.l   a4, $84(a1)
  08F582  move.w   #$1e, $d2(a4)              ; o.acao_a
  08F588  move.w   #$1c, d1
  08F58C  move.w   #$48, d2
  08F590  move.w   #$0, d3
  08F594  jsr      $4de0.l                    ; paletas_carrega
  08F59A  move.l   #$8f5ea, (a4)              ; -> letreiro_espera_30
  08F5A0  bra.w    $8f502                     ; camada_desenha_2

; ----------------------------------------------------------------------
cor_de_fundo_clareia:   ; $08F5A4
  08F5A4  move.b   #$1f, $c2(a4)              ; o.acao_e
  08F5AA  clr.w    $d2(a4)                    ; o.acao_a
  08F5AE  move.l   #$8f5b4, (a4)              ; -> cor_de_fundo_clareia_2

; ----------------------------------------------------------------------
cor_de_fundo_clareia_2:   ; $08F5B4
  08F5B4  subq.w   #$1, $d2(a4)               ; o.acao_a
  08F5B8  bmi.b    $8f5bc
  08F5BA  rts      
loc_08F5BC:
  08F5BC  lea.l    $bb1a0.l, a0
  08F5C2  moveq    #$0, d0
  08F5C4  move.b   $c2(a4), d0                ; o.acao_e
  08F5C8  add.w    d0, d0
  08F5CA  move.w   (a0, d0.w), $5936(a5)
  08F5D0  andi.b   #$fd, $278a(a5)
  08F5D6  subq.b   #$1, $c2(a4)               ; o.acao_e
  08F5DA  bmi.b    $8f5e4
  08F5DC  move.w   #$2, $d2(a4)               ; o.acao_a
  08F5E2  rts      
loc_08F5E4:
  08F5E4  jmp      $34a8.l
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
letreiro_espera_30:   ; $08F5EA
  08F5EA  subq.w   #$1, $d2(a4)               ; o.acao_a
  08F5EE  bpl.w    $8f502                     ; camada_desenha_2
  08F5F2  move.l   #$8f5f8, (a4)              ; -> letreiro_entra

; ----------------------------------------------------------------------
letreiro_entra:   ; $08F5F8
  08F5F8  move.l   $c2(a4), d0                ; o.acao_e
  08F5FC  add.l    d0, $50(a4)                ; o.vel_x
  08F600  move.l   $50(a4), d0                ; o.vel_x
  08F604  add.l    d0, $18(a4)                ; o.x
  08F608  move.w   #$fff4, d0
  08F60C  cmp.w    $18(a4), d0                ; o.x
  08F610  bgt.w    $8f502                     ; camada_desenha_2
  08F614  move.w   d0, $18(a4)                ; o.x
  08F618  clr.b    $ce(a4)
  08F61C  move.l   #$8f622, (a4)              ; -> letreiro_balanca

; ----------------------------------------------------------------------
letreiro_balanca:   ; $08F622
  08F622  lea.l    $8f66e(pc), a0
  08F626  nop      
  08F628  moveq    #$0, d1
  08F62A  move.b   $ce(a4), d1
  08F62E  add.w    d1, d1
  08F630  move.w   (a0, d1.w), d0
  08F634  addq.b   #$1, $ce(a4)
  08F638  cmpi.w   #$ffff, d0
  08F63C  beq.b    $8f646
  08F63E  move.w   d0, $18(a4)                ; o.x
  08F642  bra.w    $8f502                     ; camada_desenha_2
loc_08F646:
  08F646  move.w   #$fff4, $18(a4)            ; o.x
  08F64C  addq.b   #$1, $5d1(a5)
  08F650  move.l   #$8f656, (a4)              ; -> letreiro_parado

; ----------------------------------------------------------------------
letreiro_parado:   ; $08F656
  08F656  cmpi.b   #$5, $5d1(a5)
  08F65C  bcs.w    $8f502                     ; camada_desenha_2
  08F660  clr.b    $ce(a4)
  08F664  move.l   #$8f66a, (a4)              ; -> letreiro_fim

; ----------------------------------------------------------------------
letreiro_fim:   ; $08F66A
  08F66A  bra.w    $8f502                     ; camada_desenha_2

; ----------------------------------------------------------------------
winners_inicio:   ; $08F678
  08F678  move.w   #$1600, d0
  08F67C  moveq    #$20, d1
  08F67E  lea.l    $b3cde.l, a0
  08F684  jsr      $7b20.l                    ; camada_reserva_sprites
  08F68A  move.w   #$0, $18(a4)               ; o.x
  08F690  move.w   #$0, $1c(a4)
  08F696  move.l   #$10000, $50(a4)           ; o.vel_x
  08F69E  move.l   #$10000, $54(a4)           ; o.freio_x
  08F6A6  move.w   #$20, $60(a4)
  08F6AC  move.l   #$e6772, $84(a4)           ; o.pai
  08F6B4  move.w   $70(a4), d0                ; o.char_id
  08F6B8  move.w   #$f, d4
  08F6BC  moveq    #$f, d2
  08F6BE  jsr      $2d914.l                   ; camada_envia_tiles
  08F6C4  move.w   $70(a4), d0                ; o.char_id
  08F6C8  addi.w   #$20, d0
  08F6CC  move.w   #$f, d4
  08F6D0  moveq    #$f, d2
  08F6D2  jsr      $2d914.l                   ; camada_envia_tiles
  08F6D8  move.w   $70(a4), d0                ; o.char_id
  08F6DC  addi.w   #$400, d0
  08F6E0  move.w   #$f, d4
  08F6E4  moveq    #$f, d2
  08F6E6  jsr      $2d914.l                   ; camada_envia_tiles
  08F6EC  move.w   $70(a4), d0                ; o.char_id
  08F6F0  addi.w   #$420, d0
  08F6F4  move.w   #$f, d4
  08F6F8  moveq    #$f, d2
  08F6FA  jsr      $2d914.l                   ; camada_envia_tiles
  08F700  move.l   #$8f706, (a4)              ; -> winners_rolam

; ----------------------------------------------------------------------
winners_rolam:   ; $08F706
  08F706  move.l   $54(a4), d0                ; o.freio_x
  08F70A  add.l    d0, $1c(a4)
  08F70E  move.l   $50(a4), d0                ; o.vel_x
  08F712  add.l    d0, $18(a4)                ; o.x
  08F716  jsr      $8314.l                    ; camada_zoom
  08F71C  jsr      $7e34.l                    ; camada_posiciona
  08F722  rts      

; ----------------------------------------------------------------------
desafio_luta_espera:   ; $08F862
  08F862  subq.w   #$1, $5d2(a5)
  08F866  bpl.w    $8d34e
  08F86A  move.l   #$8f872, $500(a5)
        ; ...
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
        ; ...
loc_08D34E:
  08D34E  jmp      $2f054.l

; ----------------------------------------------------------------------
desafio_luta_inicio:   ; $08F872
  08F872  move.w   #$1, $5b9a(a5)
  08F878  move.w   #$0, $5b9c(a5)
  08F87E  move.w   #$1, $5b9e(a5)
  08F884  move.w   #$1b, $5ba0(a5)
  08F88A  ori.b    #$a, $2788(a5)
  08F890  ori.b    #$80, $283e(a5)
  08F896  move.l   #$8f89e, $500(a5)

; ----------------------------------------------------------------------
desafio_luta_fecha_cortina:   ; $08F89E
  08F89E  jsr      $2cc8.l                    ; cortina_fecha
  08F8A4  beq.w    $8d34e
  08F8A8  ori.b    #$40, $283f(a5)
  08F8AE  lea.l    $8f8d6(pc), a0
  08F8B2  nop      
  08F8B4  lea.l    $8f8d6(pc), a1
  08F8B8  nop      
  08F8BA  jsr      $4d7e.l                    ; paletas_carrega_lista
  08F8C0  clr.b    $283a(a5)
  08F8C4  move.w   #$20, $d2(a4)              ; o.acao_a
  08F8CA  move.l   #$8f8e8, $500(a5)
  08F8D2  bra.w    $8f8e8                     ; desafio_luta_espera_32
        ; ...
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
        ; ...
loc_08D34E:
  08D34E  jmp      $2f054.l

; ----------------------------------------------------------------------
desafio_luta_espera_32:   ; $08F8E8
  08F8E8  subq.w   #$1, $d2(a4)               ; o.acao_a
  08F8EC  bpl.w    $8d34e
  08F8F0  move.l   #$8f8f8, $500(a5)
        ; ...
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
        ; ...
loc_08D34E:
  08D34E  jmp      $2f054.l

; ----------------------------------------------------------------------
desafio_luta_abre_cortina:   ; $08F8F8
  08F8F8  jsr      $2d84.l                    ; cortina_abre
  08F8FE  beq.w    $8d34e
  08F902  jsr      $31ea2.l                   ; ko_zera_estado_dos_lutadores
  08F908  andi.b   #$f7, $2788(a5)
  08F90E  bsr.w    $8f9a4                     ; desafio_tempo_mostra
  08F912  move.w   #$3c, $d2(a4)              ; o.acao_a
  08F918  move.l   #$8f920, $500(a5)
        ; ...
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
        ; ...
loc_08D34E:
  08D34E  jmp      $2f054.l

; ----------------------------------------------------------------------
desafio_luta_espera_60:   ; $08F920
  08F920  subq.w   #$1, $d2(a4)               ; o.acao_a
  08F924  bpl.w    $8d34e
  08F928  clr.l    $6c14(a5)
  08F92C  clr.l    $6c20(a5)
  08F930  clr.l    $6c18(a5)
  08F934  clr.l    $6c24(a5)
  08F938  clr.l    $6c1c(a5)
  08F93C  clr.l    $6c28(a5)
  08F940  clr.l    $6d24(a5)
  08F944  clr.l    $6d28(a5)
  08F948  clr.b    $6c3e(a5)
  08F94C  tst.b    $270(a5)
  08F950  bmi.b    $8f958
  08F952  move.l   $1fc(a5), $5aec(a5)
loc_08F958:
  08F958  tst.b    $470(a5)
  08F95C  bmi.b    $8f964
  08F95E  move.l   $3fc(a5), $5af0(a5)
loc_08F964:
  08F964  move.l   #$2ef08, $500(a5)
  08F96C  lea.l    $285b(a5), a0
  08F970  btst.b   #$0, $6c35(a5)
  08F976  beq.b    $8f97c
  08F978  lea.l    $284a(a5), a0
loc_08F97C:
  08F97C  cmpi.b   #$d, $1(a0)
  08F982  bne.b    $8f994
  08F984  btst.b   #$0, $6bf2(a5)
  08F98A  beq.b    $8f998
  08F98C  btst.b   #$1, $6bf2(a5)
  08F992  bne.b    $8f998
loc_08F994:
  08F994  bra.w    $8d34e
loc_08F998:
  08F998  move.l   #$8fb20, $500(a5)
  08F9A0  bra.w    $8fb20                     ; congra_entrada
        ; ...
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
        ; ...
loc_08D34E:
  08D34E  jmp      $2f054.l

; ----------------------------------------------------------------------
desafio_tempo_mostra:   ; $08F9A4
  08F9A4  move.b   #$1, $64fc(a5)
  08F9AA  lea.l    $bb03e.l, a0
  08F9B0  jsr      $7438.l                    ; texto_grande
  08F9B6  move.b   #$ff, $64fc(a5)
  08F9BC  move.b   #$a, $64fc(a5)
  08F9C2  move.w   #$720b, d2
  08F9C6  lea.l    $bb053.l, a0
  08F9CC  jsr      $7444.l                    ; texto_grande_em
  08F9D2  move.w   #$72cb, d2
  08F9D6  lea.l    $bb04e.l, a0
  08F9DC  jsr      $7444.l                    ; texto_grande_em
  08F9E2  bsr.w    $8f9e8                     ; desafio_tempo_desenha
  08F9E6  rts      

; ----------------------------------------------------------------------
desafio_tempo_desenha:   ; $08F9E8
  08F9E8  move.l   $6bfc(a5), d6
  08F9EC  moveq    #$0, d7
loc_08F9EE:
  08F9EE  subi.l   #$1770, d6
  08F9F4  bmi.b    $8fa00
  08F9F6  moveq    #$1, d0
  08F9F8  andi.b   #$e0, ccr
  08F9FC  abcd.b   d0, d7
  08F9FE  bra.b    $8f9ee
loc_08FA00:
  08FA00  addi.l   #$1770, d6
  08FA06  move.w   #$718b, d2
  08FA0A  move.b   #$a, $64fc(a5)
  08FA10  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  08FA14  moveq    #$0, d7
loc_08FA16:
  08FA16  subi.l   #$64, d6
  08FA1C  bmi.b    $8fa28
  08FA1E  moveq    #$1, d0
  08FA20  andi.b   #$e0, ccr
  08FA24  abcd.b   d0, d7
  08FA26  bra.b    $8fa16
loc_08FA28:
  08FA28  addi.l   #$64, d6
  08FA2E  move.w   #$724b, d2
  08FA32  move.b   #$a, $64fc(a5)
  08FA38  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  08FA3C  moveq    #$0, d7
loc_08FA3E:
  08FA3E  subi.l   #$1, d6
  08FA44  bmi.b    $8fa50
  08FA46  moveq    #$1, d0
  08FA48  andi.b   #$e0, ccr
  08FA4C  abcd.b   d0, d7
  08FA4E  bra.b    $8fa3e
loc_08FA50:
  08FA50  move.w   #$730b, d2
  08FA54  move.b   #$a, $64fc(a5)
  08FA5A  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  08FA5E  move.b   #$ff, $64fc(a5)
  08FA64  rts      

; ----------------------------------------------------------------------
desafio_tempo_dois_digitos:   ; $08FA66
  08FA66  movem.l  d6, -(a7)
  08FA6A  move.w   d2, d0
  08FA6C  swap     d0
  08FA6E  move.w   #$a430, d0
  08FA72  move.w   d7, d1
  08FA74  andi.w   #$f0, d1
  08FA78  lsr.w    #$4, d1
  08FA7A  add.b    d1, d0
  08FA7C  jsr      $74e8.l                    ; texto_grande_letra
  08FA82  addi.w   #$40, d2
  08FA86  move.w   d2, d0
  08FA88  swap     d0
  08FA8A  move.w   #$a430, d0
  08FA8E  move.b   d7, d1
  08FA90  andi.w   #$f, d1
  08FA94  add.b    d1, d0
  08FA96  jsr      $74e8.l                    ; texto_grande_letra
  08FA9C  movem.l  (a7)+, d6
  08FAA0  rts      

; ----------------------------------------------------------------------
desafio_bonus:   ; $08FAA2
  08FAA2  lea.l    $6d24(a5), a1
  08FAA6  btst.b   #$0, $6c35(a5)
  08FAAC  beq.w    $8fab4
  08FAB0  lea.l    $6d28(a5), a1
loc_08FAB4:
  08FAB4  cmpi.b   #$3, $6c3e(a5)
  08FABA  beq.b    $8fabe
  08FABC  rts      
loc_08FABE:
  08FABE  move.l   #$20000, (a1)
  08FAC4  rts      

; ----------------------------------------------------------------------
sobra_bonus_enderecos:   ; $08FAC6
  08FAC6  move.l   #$10ec18, $6d2e(a5)
  08FACE  move.l   #$10ec14, $6d32(a5)
  08FAD6  move.l   #$10ec1c, $6d36(a5)
  08FADE  move.l   #$10ed24, $6d3a(a5)
  08FAE6  move.l   #$1081fc, $6d3e(a5)
  08FAEE  btst.b   #$0, $6c35(a5)
  08FAF4  beq.b    $8fb1e
  08FAF6  move.l   #$10ec24, $6d2e(a5)
  08FAFE  move.l   #$10ec20, $6d32(a5)
  08FB06  move.l   #$10ec28, $6d36(a5)
  08FB0E  move.l   #$10ed28, $6d3a(a5)
  08FB16  move.l   #$1083fc, $6d3e(a5)
loc_08FB1E:
  08FB1E  rts      

; ----------------------------------------------------------------------
congra_entrada:   ; $08FB20
  08FB20  jsr      $33d0.l                    ; limpa_objetos
  08FB26  jsr      $7c58.l                    ; desliga_planos
  08FB2C  jsr      $c004c8.l
  08FB32  clr.w    $5936(a5)
  08FB36  bsr.w    $90d68                     ; congra_zera_variaveis
  08FB3A  move.w   #$10, d0
  08FB3E  jsr      $7a98.w                    ; play_sound
  08FB42  movem.l  d0-d1/a0, -(a7)
  08FB46  move.w   #$28, d0
  08FB4A  jsr      $7a6e.w                    ; play_music
  08FB4E  movem.l  (a7)+, d0-d1/a0
  08FB52  move.l   #$8fb5c, $500(a5)
  08FB5A  rts      

; ----------------------------------------------------------------------
congra_cria_letreiro:   ; $08FB5C
  08FB5C  moveq    #$0, d0
  08FB5E  lea.l    $8f50e(pc), a0
  08FB62  jsr      $7af8.l                    ; camada_cria
  08FB68  jsr      $7026.l                    ; limpa_fix
  08FB6E  andi.b   #$f7, $2788(a5)
  08FB74  move.l   #$8fb7e, $500(a5)
  08FB7C  rts      

; ----------------------------------------------------------------------
congra_espera_letreiro:   ; $08FB7E
  08FB7E  tst.b    $d1(a4)                    ; o.cont_flags
  08FB82  bne.b    $8fb86
  08FB84  rts      
loc_08FB86:
  08FB86  move.w   #$2, $d2(a4)               ; o.acao_a
  08FB8C  move.l   #$8fb94, $500(a5)

; ----------------------------------------------------------------------
congra_pisca_1:   ; $08FB94
  08FB94  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FB98  bmi.b    $8fb9c
  08FB9A  rts      
loc_08FB9C:
  08FB9C  move.w   #$fe, d1
  08FBA0  move.w   #$48, d2
  08FBA4  move.w   #$0, d3
  08FBA8  jsr      $4de0.l                    ; paletas_carrega
  08FBAE  move.w   #$2, $d2(a4)               ; o.acao_a
  08FBB4  move.l   #$8fbbc, $500(a5)

; ----------------------------------------------------------------------
congra_pisca_2:   ; $08FBBC
  08FBBC  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FBC0  bmi.b    $8fbc4
  08FBC2  rts      
loc_08FBC4:
  08FBC4  move.w   #$fd, d1
  08FBC8  move.w   #$48, d2
  08FBCC  move.w   #$0, d3
  08FBD0  jsr      $4de0.l                    ; paletas_carrega
  08FBD6  move.w   #$2, $d2(a4)               ; o.acao_a
  08FBDC  move.l   #$8fbe4, $500(a5)

; ----------------------------------------------------------------------
congra_pisca_3:   ; $08FBE4
  08FBE4  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FBE8  bmi.b    $8fbec
  08FBEA  rts      
loc_08FBEC:
  08FBEC  move.w   #$1d, d1
  08FBF0  move.w   #$48, d2
  08FBF4  move.w   #$0, d3
  08FBF8  jsr      $4de0.l                    ; paletas_carrega
  08FBFE  move.w   #$2, $d2(a4)               ; o.acao_a
  08FC04  move.l   #$8fc0c, $500(a5)

; ----------------------------------------------------------------------
congra_pisca_4:   ; $08FC0C
  08FC0C  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FC10  bmi.b    $8fc14
  08FC12  rts      
loc_08FC14:
  08FC14  move.w   #$47e, d0
  08FC18  jsr      $7a98.w                    ; play_sound
  08FC1C  move.w   #$1e, $d2(a4)              ; o.acao_a
  08FC22  move.l   #$8fc2a, $500(a5)

; ----------------------------------------------------------------------
congra_espera_30:   ; $08FC2A
  08FC2A  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FC2E  bmi.b    $8fc32
  08FC30  rts      
loc_08FC32:
  08FC32  clr.w    $c2(a4)                    ; o.acao_e
  08FC36  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08FC3C  lea.l    $8fc52(pc), a0
  08FC40  nop      
  08FC42  jsr      $4ff4.l                    ; paletas_soma_brilho
  08FC48  move.l   #$8fc58, $500(a5)
  08FC50  rts      

; ----------------------------------------------------------------------
congra_clareia:   ; $08FC58
  08FC58  subi.w   #$1, $c2(a4)               ; o.acao_e
  08FC5E  cmpi.w   #$ffbf, $c2(a4)            ; o.acao_e
  08FC64  beq.b    $8fc78
  08FC66  move.w   $c2(a4), $592e(a5)         ; o.acao_e
  08FC6C  lea.l    $8fc52(pc), a0
  08FC70  jsr      $4ff4.l                    ; paletas_soma_brilho
  08FC76  rts      
loc_08FC78:
  08FC78  move.w   #$7fff, $5936(a5)
  08FC7E  move.l   #$8fc88, $500(a5)
  08FC86  rts      

; ----------------------------------------------------------------------
congra_apaga_letreiro:   ; $08FC88
  08FC88  ori.b    #$1, $3144(a5)
  08FC8E  move.l   #$8fc98, $500(a5)
  08FC96  rts      

; ----------------------------------------------------------------------
congra_apaga_letreiro_2:   ; $08FC98
  08FC98  andi.b   #$7f, $3185(a5)
  08FC9E  move.l   #$8fca8, $500(a5)
  08FCA6  rts      

; ----------------------------------------------------------------------
congra_cria_fundo:   ; $08FCA8
  08FCA8  clr.b    $d1(a4)                    ; o.cont_flags
  08FCAC  clr.w    $d2(a4)                    ; o.acao_a
  08FCB0  moveq    #$0, d0
  08FCB2  lea.l    $8f464(pc), a0
  08FCB6  jsr      $7af8.l                    ; camada_cria
  08FCBC  moveq    #$1, d0
  08FCBE  lea.l    $8f678(pc), a0
  08FCC2  jsr      $7af8.l                    ; camada_cria
  08FCC8  move.l   #$8fcd2, $500(a5)
  08FCD0  rts      

; ----------------------------------------------------------------------
congra_espera_fundo:   ; $08FCD2
  08FCD2  move.l   #$8fcdc, $500(a5)
  08FCDA  rts      

; ----------------------------------------------------------------------
congra_espera_fundo_2:   ; $08FCDC
  08FCDC  tst.b    $d1(a4)                    ; o.cont_flags
  08FCE0  bne.b    $8fce4
  08FCE2  rts      
loc_08FCE4:
  08FCE4  move.w   #$a, $d2(a4)               ; o.acao_a
  08FCEA  move.l   #$8fcf2, $500(a5)

; ----------------------------------------------------------------------
congra_escolhe_vencedor:   ; $08FCF2
  08FCF2  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FCF6  bmi.b    $8fcfa
  08FCF8  rts      
loc_08FCFA:
  08FCFA  btst.b   #$0, $6bf2(a5)
  08FD00  bne.w    $8fe42
  08FD04  lea.l    $8fd20(pc), a0
  08FD08  move.w   #$3500, d0
  08FD0C  jsr      $3434.l                    ; spawn_object
  08FD12  move.l   a4, $84(a1)
  08FD16  move.l   #$8ff58, $500(a5)
  08FD1E  rts      
        ; ...
loc_08FE42:
  08FE42  moveq    #$2, d0
  08FE44  lea.l    $90b24(pc), a0
  08FE48  jsr      $7af8.l                    ; camada_cria
  08FE4E  moveq    #$4, d0
  08FE50  lea.l    $8e86a(pc), a0
  08FE54  jsr      $7af8.l                    ; camada_cria
  08FE5A  moveq    #$5, d0
  08FE5C  lea.l    $8e906(pc), a0
  08FE60  jsr      $7af8.l                    ; camada_cria
  08FE66  move.l   a4, $84(a1)
  08FE6A  move.l   #$8fe72, $500(a5)

; ----------------------------------------------------------------------
lutador_inicio:   ; $08FD20
  08FD20  move.w   #$ffff, $2e(a4)
  08FD26  move.w   #$28, $70(a4)              ; o.char_id
  08FD2C  lea.l    $100(a5), a0
  08FD30  lea.l    $284a(a5), a1
  08FD34  btst.b   #$0, $27f2(a5)
  08FD3A  bne.b    $8fd44
  08FD3C  lea.l    $300(a5), a0
  08FD40  lea.l    $285b(a5), a1
loc_08FD44:
  08FD44  move.w   $70(a0), $72(a4)           ; o.acao
  08FD4A  move.w   $70(a0), $ca(a4)
  08FD50  tst.b    $1d6(a0)
  08FD54  beq.b    $8fd8a
  08FD56  move.b   #$1, $1d6(a4)              ; o.ex
  08FD5C  cmpi.w   #$24, $72(a4)              ; o.acao
  08FD62  beq.b    $8fd84
  08FD64  cmpi.w   #$15, $72(a4)              ; o.acao
  08FD6A  beq.b    $8fd7c
  08FD6C  cmpi.w   #$16, $72(a4)              ; o.acao
  08FD72  beq.b    $8fd7c
  08FD74  cmpi.w   #$17, $72(a4)              ; o.acao
  08FD7A  bne.b    $8fd8a
loc_08FD7C:
  08FD7C  addi.w   #$11, $72(a4)              ; o.acao
  08FD82  bra.b    $8fd8a
loc_08FD84:
  08FD84  addi.w   #$5, $72(a4)               ; o.acao
loc_08FD8A:
  08FD8A  addi.w   #$f8, $72(a4)              ; o.acao
  08FD90  move.w   $8e1f4(pc), d5
  08FD94  move.b   d5, $30(a4)
  08FD98  move.b   $7(a1), $da(a4)
  08FD9E  clr.w    $5930(a5)
  08FDA2  clr.w    $5932(a5)
  08FDA6  clr.w    $5934(a5)
  08FDAA  moveq    #$1, d3
  08FDAC  moveq    #$0, d0
  08FDAE  move.w   $ca(a4), d0
  08FDB2  jsr      $4932.l                    ; paleta_do_lutador
  08FDB8  clr.b    $30(a4)
  08FDBC  move.w   #$220, $18(a4)             ; o.x
  08FDC2  move.w   #$100, $ca(a4)
  08FDC8  move.w   #$ffee, $50(a4)            ; o.vel_x
  08FDCE  move.w   #$90, $1c(a4)
  08FDD4  move.l   #$8fdda, (a4)              ; -> lutador_entra

; ----------------------------------------------------------------------
lutador_entra:   ; $08FDDA
  08FDDA  move.w   $50(a4), d0                ; o.vel_x
  08FDDE  add.w    d0, $18(a4)                ; o.x
  08FDE2  move.w   $ca(a4), d0
  08FDE6  cmp.w    $18(a4), d0                ; o.x
  08FDEA  blt.w    $8d330
  08FDEE  move.w   d0, $18(a4)                ; o.x
  08FDF2  clr.b    $ce(a4)
  08FDF6  move.l   #$8fdfc, (a4)              ; -> lutador_balanca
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
lutador_balanca:   ; $08FDFC
  08FDFC  lea.l    $8fe38(pc), a0
  08FE00  nop      
  08FE02  moveq    #$0, d1
  08FE04  move.b   $ce(a4), d1
  08FE08  add.w    d1, d1
  08FE0A  move.w   (a0, d1.w), d0
  08FE0E  addq.b   #$1, $ce(a4)
  08FE12  cmpi.w   #$ffff, d0
  08FE16  beq.b    $8fe20
  08FE18  move.w   d0, $18(a4)                ; o.x
  08FE1C  bra.w    $8d330
loc_08FE20:
  08FE20  move.w   #$100, $18(a4)             ; o.x
  08FE26  movea.l  $84(a4), a0                ; o.pai
  08FE2A  addq.b   #$1, $d1(a0)
  08FE2E  move.l   #$8fe34, (a4)              ; -> lutador_parado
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
lutador_parado:   ; $08FE34
  08FE34  bra.w    $8d330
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
congra_espera_frase:   ; $08FE72
  08FE72  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  08FE78  bcc.b    $8fe7c
  08FE7A  rts      
loc_08FE7C:
  08FE7C  move.w   #$78, $d2(a4)              ; o.acao_a
  08FE82  move.l   #$8fe8a, $500(a5)

; ----------------------------------------------------------------------
congra_espera_120:   ; $08FE8A
  08FE8A  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FE8E  bmi.b    $8fe92
  08FE90  rts      
loc_08FE92:
  08FE92  lea.l    $b3c6c.l, a0
  08FE98  move.w   #$3f, $592e(a5)
  08FE9E  jsr      $4ff4.l                    ; paletas_soma_brilho
  08FEA4  move.w   #$2, $d2(a4)               ; o.acao_a
  08FEAA  move.l   #$8feb2, $500(a5)

; ----------------------------------------------------------------------
congra_painel_branco:   ; $08FEB2
  08FEB2  subi.w   #$1, $d2(a4)               ; o.acao_a
  08FEB8  bne.b    $8febc
  08FEBA  rts      
loc_08FEBC:
  08FEBC  lea.l    $b3c6c.l, a0
  08FEC2  move.w   #$ffc1, $592e(a5)
  08FEC8  jsr      $4ff4.l                    ; paletas_soma_brilho
  08FECE  move.w   #$2, $d2(a4)               ; o.acao_a
  08FED4  move.l   #$8fedc, $500(a5)

; ----------------------------------------------------------------------
congra_painel_preto:   ; $08FEDC
  08FEDC  subi.w   #$1, $d2(a4)               ; o.acao_a
  08FEE2  bne.b    $8fee6
  08FEE4  rts      
loc_08FEE6:
  08FEE6  move.w   #$300, $3520(a5)
  08FEEC  ori.b    #$1, $3644(a5)
  08FEF2  move.l   #$8fefa, $500(a5)

; ----------------------------------------------------------------------
congra_painel_fecha:   ; $08FEFA
  08FEFA  subi.w   #$4a, $3520(a5)
  08FF00  subi.b   #$20, $34e3(a5)
  08FF06  cmpi.b   #$ff, $34e3(a5)
  08FF0C  beq.b    $8ff10
  08FF0E  rts      
loc_08FF10:
  08FF10  move.b   #$0, $34e3(a5)
  08FF16  ori.b    #$1, $3544(a5)
  08FF1C  move.l   #$8ff26, $500(a5)
  08FF24  rts      

; ----------------------------------------------------------------------
congra_painel_apaga:   ; $08FF26
  08FF26  andi.b   #$7f, $3544(a5)
  08FF2C  andi.b   #$7f, $3644(a5)
  08FF32  move.l   #$8ff3c, $500(a5)
  08FF3A  rts      

; ----------------------------------------------------------------------
congra_retrato_para_o_lado:   ; $08FF3C
  08FF3C  addq.b   #$1, $d1(a4)               ; o.cont_flags
  08FF40  move.l   #$8ff48, $500(a5)

; ----------------------------------------------------------------------
congra_espera_retrato:   ; $08FF48
  08FF48  cmpi.b   #$4, $d1(a4)               ; o.cont_flags
  08FF4E  bcc.b    $8ff52
  08FF50  rts      
loc_08FF52:
  08FF52  move.b   #$2, $d1(a4)               ; o.cont_flags

; ----------------------------------------------------------------------
congra_cria_quadro:   ; $08FF58
  08FF58  cmpi.b   #$2, $d1(a4)               ; o.cont_flags
  08FF5E  bcc.b    $8ff62
  08FF60  rts      
loc_08FF62:
  08FF62  moveq    #$4, d0
  08FF64  lea.l    $90a56(pc), a0
  08FF68  jsr      $7af8.l                    ; camada_cria
  08FF6E  move.l   #$8ff76, $500(a5)

; ----------------------------------------------------------------------
congra_espera_quadro:   ; $08FF76
  08FF76  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  08FF7C  bcc.b    $8ff80
  08FF7E  rts      
loc_08FF80:
  08FF80  bsr.w    $8ded8                     ; bonus_enderecos
  08FF84  move.w   #$3c, $d2(a4)              ; o.acao_a
  08FF8A  move.l   #$8ff92, $500(a5)

; ----------------------------------------------------------------------
congra_espera_60:   ; $08FF92
  08FF92  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FF96  bmi.b    $8ff9a
  08FF98  rts      
loc_08FF9A:
  08FF9A  move.b   #$2, $64fc(a5)
  08FFA0  btst.b   #$0, $27f2(a5)
  08FFA6  bne.b    $8ffae
  08FFA8  move.b   #$3, $64fc(a5)
loc_08FFAE:
  08FFAE  lea.l    $bb046.l, a0
  08FFB4  jsr      $7438.l                    ; texto_grande
  08FFBA  move.b   #$ff, $64fc(a5)
  08FFC0  move.b   #$a, $64fc(a5)
  08FFC6  move.w   #$70ea, d2
  08FFCA  lea.l    $bb053.l, a0
  08FFD0  jsr      $7444.l                    ; texto_grande_em
  08FFD6  move.w   #$71aa, d2
  08FFDA  lea.l    $bb04e.l, a0
  08FFE0  jsr      $7444.l                    ; texto_grande_em
  08FFE6  bsr.w    $909d8                     ; congra_tempo_desenha
  08FFEA  move.w   #$78, $d2(a4)              ; o.acao_a
  08FFF0  move.l   #$8fff8, $500(a5)

; ----------------------------------------------------------------------
congra_mostra_tempo_120:   ; $08FFF8
  08FFF8  subq.w   #$1, $d2(a4)               ; o.acao_a
  08FFFC  bmi.b    $90000
  08FFFE  rts      
loc_090000:
  090000  move.l   $6bfc(a5), d0
  090004  tst.l    -$7f6c(a5)
  090008  beq.b    $90012
  09000A  cmp.l    -$7f6c(a5), d0
  09000E  bge.w    $9015a                     ; congra_texto_final
loc_090012:
  090012  move.l   d0, -$7f6c(a5)
  090016  lea.l    $171(a5), a0
  09001A  lea.l    $2d5(a5), a1
  09001E  btst.b   #$0, $6c35(a5)
  090024  beq.b    $9002e
  090026  lea.l    $371(a5), a0
  09002A  lea.l    $4d5(a5), a1
loc_09002E:
  09002E  move.b   (a0), -$7f64(a5)
  090032  move.b   (a1), -$7f63(a5)
  090036  move.l   #$9003e, $500(a5)

; ----------------------------------------------------------------------
recorde_limpa:   ; $09003E
  09003E  jsr      $7026.l                    ; limpa_fix
  090044  move.l   #$9004e, $500(a5)
  09004C  rts      

; ----------------------------------------------------------------------
recorde_escreve:   ; $09004E
  09004E  lea.l    $bb00c.l, a0
  090054  jsr      $7438.l                    ; texto_grande
  09005A  move.b   #$ff, $64fc(a5)
  090060  lea.l    $900de(pc), a0
  090064  nop      
  090066  move.w   #$7500, d0
  09006A  jsr      $3434.l                    ; spawn_object
  090070  move.l   a4, $84(a1)
  090074  move.b   #$1, $d1(a4)               ; o.cont_flags
  09007A  move.l   #$90084, $500(a5)
  090082  rts      

; ----------------------------------------------------------------------
recorde_abre_nome:   ; $090084
  090084  tst.b    $d1(a4)                    ; o.cont_flags
  090088  bne.b    $9008c
  09008A  rts      
loc_09008C:
  09008C  lea.l    $100(a5), a0
  090090  btst.b   #$0, $27f2(a5)
  090096  bne.b    $9009c
  090098  lea.l    $300(a5), a0
loc_09009C:
  09009C  moveq    #$0, d0
  09009E  move.b   $170(a0), d0
  0900A2  andi.b   #$1, d0
  0900A6  addq.b   #$3, d0
  0900A8  bset.b   d0, $2818(a5)
  0900AC  ori.b    #$80, $2818(a5)
  0900B2  move.l   #$900ba, $500(a5)

; ----------------------------------------------------------------------
recorde_espera_nome:   ; $0900BA
  0900BA  move.b   $2818(a5), d0
  0900BE  andi.b   #$18, d0
  0900C2  beq.b    $900c6
  0900C4  rts      
loc_0900C6:
  0900C6  move.l   #$900cc, (a4)              ; -> recorde_fim

; ----------------------------------------------------------------------
recorde_fim:   ; $0900CC
  0900CC  addq.b   #$1, $d1(a4)               ; o.cont_flags
  0900D0  jsr      $7026.l                    ; limpa_fix
  0900D6  move.l   #$90122, (a4)              ; -> recorde_grava
  0900DC  rts      

; ----------------------------------------------------------------------
recorde_pisca_enter_your_name:   ; $0900DE
  0900DE  movea.l  $84(a4), a0                ; o.pai
  0900E2  cmpi.b   #$2, $d1(a0)
  0900E8  bcc.b    $9010c
  0900EA  lea.l    $bb0b9.l, a0
  0900F0  move.b   -$7f71(a5), d0
  0900F4  andi.b   #$10, d0
  0900F8  beq.b    $90100
  0900FA  lea.l    $bb0a6.l, a0
loc_090100:
  090100  move.w   #$70b4, d2
  090104  jsr      $75c4.l                    ; texto_8x16_em
  09010A  rts      
loc_09010C:
  09010C  lea.l    $bb0b9.l, a0
  090112  move.w   #$70b4, d2
  090116  jsr      $75c4.l                    ; texto_8x16_em
  09011C  jmp      $34a8.l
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
recorde_grava:   ; $090122
  090122  move.w   #$5a, $5d2(a5)
  090128  movem.l  d0-d7/a0-a6, -(a7)
  09012C  jsr      $21ee.l                    ; motor_0021ee
  090132  movem.l  (a7)+, d0-d7/a0-a6
  090136  move.l   #$9015a, $500(a5)
  09013E  tst.b    $5ae6(a5)
  090142  bmi.b    $9015a                     ; congra_texto_final
  090144  bsr.w    $903c0                     ; recorde_ficha
  090148  move.l   #$9015a, $536(a5)
  090150  move.l   #$2798, $500(a5)
  090158  rts      

; ----------------------------------------------------------------------
congra_texto_final:   ; $09015A
  09015A  move.w   #$5a, $5d2(a5)
  090160  move.l   #$90168, $500(a5)

; ----------------------------------------------------------------------
congra_texto_final_espera_90:   ; $090168
  090168  subq.w   #$1, $5d2(a5)
  09016C  bmi.b    $90170
  09016E  rts      
loc_090170:
  090170  jsr      $7026.l                    ; limpa_fix
  090176  btst.b   #$0, $6bf2(a5)
  09017C  bne.w    $901da
  090180  lea.l    $bb0cc.l, a0
  090186  jsr      $7438.l                    ; texto_grande
  09018C  move.w   #$f, $d2(a4)               ; o.acao_a
  090192  move.l   #$9019a, $500(a5)
        ; ...
loc_0901DA:
  0901DA  lea.l    $bb0e4.l, a0
  0901E0  jsr      $7438.l                    ; texto_grande
  0901E6  move.w   #$8, $d2(a4)               ; o.acao_a
  0901EC  move.l   #$901f4, $500(a5)

; ----------------------------------------------------------------------
another_survivor_espera_15:   ; $09019A
  09019A  subq.w   #$1, $d2(a4)               ; o.acao_a
  09019E  bmi.b    $901a2
  0901A0  rts      
loc_0901A2:
  0901A2  lea.l    $bb123.l, a0
  0901A8  jsr      $7438.l                    ; texto_grande
  0901AE  lea.l    $bb142.l, a0
  0901B4  jsr      $75b8.w                    ; texto_8x16
  0901B8  move.w   #$78, $d2(a4)              ; o.acao_a
  0901BE  move.l   #$901c6, $500(a5)

; ----------------------------------------------------------------------
another_survivor_espera_120:   ; $0901C6
  0901C6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0901CA  bmi.b    $901ce
  0901CC  rts      
loc_0901CE:
  0901CE  move.l   #$902a6, $500(a5)
  0901D6  bra.w    $902a6                     ; pose_inicio

; ----------------------------------------------------------------------
very_good_fight:   ; $0901F4
  0901F4  subq.w   #$1, $d2(a4)               ; o.acao_a
  0901F8  bmi.b    $901fc
  0901FA  rts      
loc_0901FC:
  0901FC  lea.l    $bb0f1.l, a0
  090202  jsr      $7438.l                    ; texto_grande
  090208  move.w   #$f, $d2(a4)               ; o.acao_a
  09020E  move.l   #$90216, $500(a5)

; ----------------------------------------------------------------------
very_good_you_are:   ; $090216
  090216  subq.w   #$1, $d2(a4)               ; o.acao_a
  09021A  bmi.b    $9021e
  09021C  rts      
loc_09021E:
  09021E  lea.l    $bb0fb.l, a0
  090224  jsr      $7438.l                    ; texto_grande
  09022A  move.w   #$8, $d2(a4)               ; o.acao_a
  090230  move.l   #$90238, $500(a5)

; ----------------------------------------------------------------------
very_good_a:   ; $090238
  090238  subq.w   #$1, $d2(a4)               ; o.acao_a
  09023C  bmi.b    $90240
  09023E  rts      
loc_090240:
  090240  lea.l    $bb106.l, a0
  090246  jsr      $7438.l                    ; texto_grande
  09024C  move.w   #$8, $d2(a4)               ; o.acao_a
  090252  move.l   #$9025a, $500(a5)

; ----------------------------------------------------------------------
very_good_marvelous:   ; $09025A
  09025A  subq.w   #$1, $d2(a4)               ; o.acao_a
  09025E  bmi.b    $90262
  090260  rts      
loc_090262:
  090262  lea.l    $bb10b.l, a0
  090268  jsr      $7438.l                    ; texto_grande
  09026E  move.w   #$8, $d2(a4)               ; o.acao_a
  090274  move.l   #$9027c, $500(a5)

; ----------------------------------------------------------------------
very_good_player:   ; $09027C
  09027C  subq.w   #$1, $d2(a4)               ; o.acao_a
  090280  bmi.b    $90284
  090282  rts      
loc_090284:
  090284  lea.l    $bb118.l, a0
  09028A  jsr      $7438.l                    ; texto_grande
  090290  move.w   #$78, $d2(a4)              ; o.acao_a
  090296  move.l   #$9029e, $500(a5)

; ----------------------------------------------------------------------
very_good_espera_120:   ; $09029E
  09029E  subq.w   #$1, $d2(a4)               ; o.acao_a
  0902A2  bmi.b    $902a6                     ; pose_inicio
  0902A4  rts      

; ----------------------------------------------------------------------
pose_inicio:   ; $0902A6
  0902A6  move.w   #$1, $5b9a(a5)
  0902AC  move.w   #$0, $5b9c(a5)
  0902B2  move.w   #$1, $5b9e(a5)
  0902B8  move.w   #$1b, $5ba0(a5)
  0902BE  ori.b    #$a, $2788(a5)
  0902C4  move.l   #$902cc, $500(a5)

; ----------------------------------------------------------------------
pose_fecha_cortina:   ; $0902CC
  0902CC  jsr      $2cc8.l                    ; cortina_fecha
  0902D2  bne.b    $902d6
  0902D4  rts      
loc_0902D6:
  0902D6  jsr      $33d0.l                    ; limpa_objetos
  0902DC  jsr      $c004c8.l
  0902E2  ori.b    #$1, $3544(a5)
  0902E8  lea.l    $908b6(pc), a0
  0902EC  move.w   #$3500, d0
  0902F0  jsr      $3434.l                    ; spawn_object
  0902F6  move.l   a4, $84(a1)
  0902FA  lea.l    $905e6(pc), a0
  0902FE  move.w   #$3500, d0
  090302  jsr      $3434.l                    ; spawn_object
  090308  move.l   a4, $84(a1)
  09030C  ori.b    #$1, $3344(a5)
  090312  andi.b   #$fd, $278a(a5)
  090318  clr.w    $5936(a5)
  09031C  clr.b    $d1(a4)                    ; o.cont_flags
  090320  move.l   #$90328, $500(a5)

; ----------------------------------------------------------------------
pose_abre_cortina:   ; $090328
  090328  jsr      $2d84.l                    ; cortina_abre
  09032E  bne.b    $90332
  090330  rts      
loc_090332:
  090332  clr.b    $3344(a5)
  090336  andi.b   #$f7, $2788(a5)
  09033C  move.b   #$1, $d1(a4)               ; o.cont_flags
  090342  move.w   #$78, $5d2(a5)
  090348  move.l   #$90350, $500(a5)

; ----------------------------------------------------------------------
pose_espera_game_over:   ; $090350
  090350  cmpi.b   #$3, $d1(a4)               ; o.cont_flags
  090356  beq.b    $9035a
  090358  rts      
loc_09035A:
  09035A  move.l   #$90362, $500(a5)

; ----------------------------------------------------------------------
pose_espera:   ; $090362
  090362  subq.w   #$1, $5d2(a5)
  090366  bmi.b    $9036a
  090368  rts      
loc_09036A:
  09036A  move.l   #$90372, $500(a5)

; ----------------------------------------------------------------------
pose_fim:   ; $090372
  090372  jsr      $33d0.l                    ; limpa_objetos
  090378  jsr      $7c58.l                    ; desliga_planos
  09037E  jsr      $7026.l                    ; limpa_fix
  090384  jsr      $c004c8.l
  09038A  move.b   #$0, $10fdb6.l
  090392  move.b   #$0, $10fdb7.l
  09039A  move.b   #$1, $10fdaf.l
  0903A2  move.b   #$0, $2790(a5)
  0903A8  move.b   #$0, $2791(a5)
  0903AE  jsr      $358c.l                    ; motor_00358c
  0903B4  clr.b    $2784(a5)
  0903B8  addq.l   #$4, a7
  0903BA  jmp      $c00444.l

; ----------------------------------------------------------------------
recorde_ficha:   ; $0903C0
  0903C0  move.b   #$a, $64fc(a5)
  0903C6  btst.b   #$0, $6bf2(a5)
  0903CC  beq.b    $903d4
  0903CE  move.b   #$c, $64fc(a5)
loc_0903D4:
  0903D4  move.w   #$7066, d2
  0903D8  lea.l    $bb076.l, a0
  0903DE  jsr      $75c4.l                    ; texto_8x16_em
  0903E4  move.b   #$ff, $64fc(a5)
  0903EA  move.w   #$7188, d2
  0903EE  lea.l    $bb053.l, a0
  0903F4  jsr      $75c4.l                    ; texto_8x16_em
  0903FA  move.w   #$71e8, d2
  0903FE  lea.l    $bb04e.l, a0
  090404  jsr      $75c4.l                    ; texto_8x16_em
  09040A  bsr.w    $9047c                     ; recorde_ficha_tempo
  09040E  lea.l    $100(a5), a2
  090412  btst.b   #$0, $6c35(a5)
  090418  beq.b    $9041e
  09041A  lea.l    $300(a5), a2
loc_09041E:
  09041E  move.b   #$a, $64fc(a5)
  090424  btst.b   #$0, $6bf2(a5)
  09042A  beq.b    $90432
  09042C  move.b   #$c, $64fc(a5)
loc_090432:
  090432  bsr.w    $9051e                     ; recorde_ficha_lutador
  090436  bsr.w    $90572                     ; recorde_ficha_nome
  09043A  bsr.w    $9044c                     ; recorde_ficha_modo
  09043E  move.b   #$ff, $64fc(a5)
  090444  move.l   #$9044a, (a4)              ; -> recorde_ficha_parada

; ----------------------------------------------------------------------
recorde_ficha_parada:   ; $09044A
  09044A  rts      

; ----------------------------------------------------------------------
recorde_ficha_modo:   ; $09044C
  09044C  moveq    #$0, d2
  09044E  move.w   #$7092, d2
  090452  lea.l    -$7f63(a5), a0
  090456  cmpi.b   #$7, $2849(a5)
  09045C  beq.b    $90462
  09045E  lea.l    -$7f63(a5), a0
loc_090462:
  090462  moveq    #$0, d0
  090464  move.b   (a0), d0
  090466  add.w    d0, d0
  090468  add.w    d0, d0
  09046A  lea.l    $b4d48.l, a0
  090470  movea.l  (a0, d0.w), a0
  090474  jsr      $72e4.l                    ; fix_texto_com_posicao
  09047A  rts      

; ----------------------------------------------------------------------
recorde_ficha_tempo:   ; $09047C
  09047C  move.l   -$7f6c(a5), d6
  090480  moveq    #$0, d7
loc_090482:
  090482  subi.l   #$1770, d6
  090488  bmi.b    $90494
  09048A  moveq    #$1, d0
  09048C  andi.b   #$e0, ccr
  090490  abcd.b   d0, d7
  090492  bra.b    $90482
loc_090494:
  090494  addi.l   #$1770, d6
  09049A  move.w   #$7148, d2
  09049E  bsr.w    $904e2                     ; recorde_ficha_dois_digitos
  0904A2  moveq    #$0, d7
loc_0904A4:
  0904A4  subi.l   #$64, d6
  0904AA  bmi.b    $904b6
  0904AC  moveq    #$1, d0
  0904AE  andi.b   #$e0, ccr
  0904B2  abcd.b   d0, d7
  0904B4  bra.b    $904a4
loc_0904B6:
  0904B6  addi.l   #$64, d6
  0904BC  move.w   #$71a8, d2
  0904C0  bsr.w    $904e2                     ; recorde_ficha_dois_digitos
  0904C4  moveq    #$0, d7
loc_0904C6:
  0904C6  subi.l   #$1, d6
  0904CC  bmi.b    $904d8
  0904CE  moveq    #$1, d0
  0904D0  andi.b   #$e0, ccr
  0904D4  abcd.b   d0, d7
  0904D6  bra.b    $904c6
loc_0904D8:
  0904D8  move.w   #$7208, d2
  0904DC  bsr.w    $904e2                     ; recorde_ficha_dois_digitos
  0904E0  rts      

; ----------------------------------------------------------------------
recorde_ficha_dois_digitos:   ; $0904E2
  0904E2  movem.l  d6, -(a7)
  0904E6  move.w   d2, d0
  0904E8  swap     d0
  0904EA  move.w   #$a930, d0
  0904EE  move.w   d7, d1
  0904F0  andi.w   #$f0, d1
  0904F4  lsr.w    #$4, d1
  0904F6  add.b    d1, d0
  0904F8  jsr      $764a.l                    ; motor_00764a
  0904FE  addi.w   #$20, d2
  090502  move.w   d2, d0
  090504  swap     d0
  090506  move.w   #$a930, d0
  09050A  move.b   d7, d1
  09050C  andi.w   #$f, d1
  090510  add.b    d1, d0
  090512  jsr      $764a.l                    ; motor_00764a
  090518  movem.l  (a7)+, d6
  09051C  rts      

; ----------------------------------------------------------------------
recorde_ficha_lutador:   ; $09051E
  09051E  move.w   #$706a, d2
  090522  lea.l    $bb086.l, a0
  090528  jsr      $75c4.l                    ; texto_8x16_em
  09052E  moveq    #$0, d0
  090530  move.b   -$7f64(a5), d0
  090534  cmpi.b   #$7, $2849(a5)
  09053A  beq.b    $90540
  09053C  move.b   -$7f64(a5), d0
loc_090540:
  090540  lea.l    $b455c.l, a0
  090546  move.w   #$714c, d2
  09054A  move.b   #$2, $64fc(a5)
  090550  tst.b    $170(a2)
  090554  beq.b    $9055c
  090556  move.b   #$3, $64fc(a5)
loc_09055C:
  09055C  add.w    d0, d0
  09055E  add.w    d0, d0
  090560  movea.l  (a0, d0.w), a0
  090564  jsr      $75c4.l                    ; texto_8x16_em
  09056A  move.b   #$ff, $64fc(a5)
  090570  rts      

; ----------------------------------------------------------------------
recorde_ficha_nome:   ; $090572
  090572  move.w   #$7070, d2
  090576  lea.l    $bb096.l, a0
  09057C  jsr      $75c4.l                    ; texto_8x16_em
  090582  moveq    #$0, d2
  090584  move.w   #$7152, d2
  090588  lea.l    -$7f68(a5), a0
  09058C  cmpi.b   #$7, $2849(a5)
  090592  beq.b    $90598
  090594  lea.l    -$7f68(a5), a0
loc_090598:
  090598  moveq    #$2, d7
loc_09059A:
  09059A  move.l   d2, d3
  09059C  moveq    #$0, d0
  09059E  move.w   #$2400, d0
  0905A2  tst.b    $170(a2)
  0905A6  beq.b    $905ac
  0905A8  move.w   #$3400, d0
loc_0905AC:
  0905AC  move.b   (a0)+, d0
  0905AE  swap     d3
  0905B0  or.l     d3, d0
  0905B2  move.l   d0, $3c0000.l
  0905B8  addi.l   #$10100, d0
  0905BE  move.l   d0, $3c0000.l
  0905C4  addi.l   #$1f0100, d0
  0905CA  move.l   d0, $3c0000.l
  0905D0  addi.l   #$10100, d0
  0905D6  move.l   d0, $3c0000.l
  0905DC  addi.w   #$60, d2
  0905E0  dbra     d7, $9059a
  0905E4  rts      

; ----------------------------------------------------------------------
game_over_inicio:   ; $0905E6
  0905E6  movea.l  $84(a4), a0                ; o.pai
  0905EA  cmpi.b   #$2, $d1(a0)
  0905F0  beq.b    $905f4
  0905F2  rts      
loc_0905F4:
  0905F4  lea.l    $9066c(pc), a3
  0905F8  lea.l    $9067c(pc), a2
  0905FC  lea.l    $9068c(pc), a0
  090600  moveq    #$0, d0
  090602  moveq    #$0, d1
  090604  move.w   #$0, d2
  090608  moveq    #$7, d7
loc_09060A:
  09060A  movem.l  d0-d2/d7/a0, -(a7)
  09060E  lea.l    $906d6(pc), a0
  090612  move.w   #$d000, d0
  090616  jsr      $3434.l                    ; spawn_object
  09061C  move.l   a4, $84(a1)
  090620  move.w   #$ffff, $2e(a1)
  090626  move.w   #$28, $70(a1)
  09062C  movem.l  (a7)+, d0-d2/d7/a0
  090630  move.w   d2, $2c(a1)
  090634  ori.b    #$10, $3b(a1)
  09063A  move.w   #$32, $26(a1)
  090640  move.w   (a3, d0.w), $72(a1)
  090646  move.w   (a2, d0.w), $24(a1)
  09064C  move.w   (a0, d0.w), $c2(a1)
  090652  move.b   d1, $ce(a1)
  090656  addq.w   #$2, d0
  090658  addq.w   #$1, d1
  09065A  addi.w   #$100, d2
  09065E  dbra     d7, $9060a
  090662  move.l   #$9069c, (a4)              ; -> game_over_espera_letras
  090668  bra.w    $9069c                     ; game_over_espera_letras

; ----------------------------------------------------------------------
congratulations_09068c:   ; $09068C
  09068C  ori.b    #$43, -(a1)
  090690  ori.w    #$8a, -(a7)
  090694  ori.l    #$d800fb, $11c.w

; ----------------------------------------------------------------------
game_over_espera_letras:   ; $09069C
  09069C  cmpi.b   #$8, $d1(a4)               ; o.cont_flags
  0906A2  bcc.b    $906a6
  0906A4  rts      
loc_0906A6:
  0906A6  movea.l  $84(a4), a0                ; o.pai
  0906AA  addq.b   #$1, $d1(a0)
  0906AE  move.l   #$906b4, (a4)              ; -> game_over_parado

; ----------------------------------------------------------------------
game_over_parado:   ; $0906B4
  0906B4  rts      

; ----------------------------------------------------------------------
game_over_letra_inicio:   ; $0906D6
  0906D6  cmpi.b   #$4, $ce(a4)
  0906DC  bcc.b    $906f2
  0906DE  move.l   #$0, $50(a4)               ; o.vel_x
  0906E6  move.l   #$1e000, $ca(a4)
  0906EE  bra.w    $90702
loc_0906F2:
  0906F2  move.l   #$0, $50(a4)               ; o.vel_x
  0906FA  move.l   #$fffe2000, $ca(a4)
loc_090702:
  090702  lea.l    $906c6(pc), a0
  090706  moveq    #$0, d0
  090708  move.b   $ce(a4), d0
  09070C  add.w    d0, d0
  09070E  move.w   (a0, d0.w), $d2(a4)        ; o.acao_a
  090714  move.l   #$9071a, (a4)              ; -> game_over_letra_espera

; ----------------------------------------------------------------------
game_over_letra_espera:   ; $09071A
  09071A  subq.w   #$1, $d2(a4)               ; o.acao_a
  09071E  bpl.w    $8d330
  090722  move.l   #$90728, (a4)              ; -> game_over_letra_vira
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
game_over_letra_vira:   ; $090728
  090728  move.l   $ca(a4), d0
  09072C  add.l    d0, $50(a4)                ; o.vel_x
  090730  move.w   $50(a4), d0                ; o.vel_x
  090734  add.w    d0, $24(a4)
  090738  move.w   $c2(a4), d0                ; o.acao_e
  09073C  cmpi.b   #$4, $ce(a4)
  090742  bcc.b    $9074e
  090744  cmp.w    $24(a4), d0
  090748  bgt.w    $8d330
  09074C  bra.b    $90756
loc_09074E:
  09074E  cmp.w    $24(a4), d0
  090752  blt.w    $8d330
loc_090756:
  090756  move.w   d0, $24(a4)
  09075A  clr.b    $c6(a4)
  09075E  move.l   #$90764, (a4)              ; -> game_over_letra_balanca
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
game_over_letra_balanca:   ; $090764
  090764  lea.l    $907e6(pc), a0
  090768  nop      
  09076A  moveq    #$0, d0
  09076C  move.b   $c6(a4), d0
  090770  add.w    d0, d0
  090772  move.w   (a0, d0.w), d0
  090776  addq.b   #$1, $c6(a4)
  09077A  tst.w    d0
  09077C  bmi.b    $90794
  09077E  cmpi.b   #$4, $ce(a4)
  090784  bcs.b    $90788
  090786  neg.w    d0
loc_090788:
  090788  add.w    $c2(a4), d0                ; o.acao_e
  09078C  move.w   d0, $24(a4)
  090790  bra.w    $8d330
loc_090794:
  090794  move.w   $c2(a4), $24(a4)           ; o.acao_e
  09079A  move.b   #$fd, $3a(a4)
  0907A0  move.w   #$2, $d2(a4)               ; o.acao_a
  0907A6  move.l   #$907ac, (a4)              ; -> game_over_letra_branca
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
game_over_letra_branca:   ; $0907AC
  0907AC  subq.w   #$1, $d2(a4)               ; o.acao_a
  0907B0  bpl.w    $8d330
  0907B4  move.b   #$fe, $3a(a4)
  0907BA  move.w   #$2, $d2(a4)               ; o.acao_a
  0907C0  move.l   #$907c6, (a4)              ; -> game_over_letra_preta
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
game_over_letra_preta:   ; $0907C6
  0907C6  subq.w   #$1, $d2(a4)               ; o.acao_a
  0907CA  bpl.w    $8d330
  0907CE  move.b   #$4c, $3a(a4)
  0907D4  movea.l  $84(a4), a0                ; o.pai
  0907D8  addq.b   #$1, $d1(a0)
  0907DC  move.l   #$907e2, (a4)              ; -> game_over_letra_parada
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
game_over_letra_parada:   ; $0907E2
  0907E2  bra.w    $8d330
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
sobra_letra_inicio:   ; $0907F0
  0907F0  jsr      $5ba6.l                    ; anim_step
  0907F6  move.l   #$907fc, (a4)              ; -> sobra_letra_espera

; ----------------------------------------------------------------------
sobra_letra_espera:   ; $0907FC
  0907FC  subq.w   #$1, $d2(a4)               ; o.acao_a
  090800  bpl.w    $8d336
  090804  move.l   #$9080a, (a4)              ; -> sobra_letra_entra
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_entra:   ; $09080A
  09080A  move.l   $54(a4), d0                ; o.freio_x
  09080E  add.l    d0, $50(a4)                ; o.vel_x
  090812  move.l   $50(a4), d0                ; o.vel_x
  090816  add.l    d0, $18(a4)                ; o.x
  09081A  move.w   $ca(a4), d0
  09081E  cmp.w    $18(a4), d0                ; o.x
  090822  blt.w    $8d336
  090826  move.w   d0, $18(a4)                ; o.x
  09082A  move.w   #$2, $d2(a4)               ; o.acao_a
  090830  move.l   #$90836, (a4)              ; -> sobra_letra_estica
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_estica:   ; $090836
  090836  subq.w   #$1, $d2(a4)               ; o.acao_a
  09083A  bpl.w    $8d336
  09083E  subi.w   #$2, $18(a4)               ; o.x
  090844  move.w   #$e0ff, $2e(a4)
  09084A  move.b   #$fe, $3a(a4)
  090850  move.w   #$2, $d2(a4)               ; o.acao_a
  090856  move.l   #$9085c, (a4)              ; -> sobra_letra_volta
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_volta:   ; $09085C
  09085C  subq.w   #$1, $d2(a4)               ; o.acao_a
  090860  bpl.w    $8d336
  090864  addi.w   #$2, $18(a4)               ; o.x
  09086A  move.b   #$fd, $3a(a4)
  090870  move.w   #$ffff, $2e(a4)
  090876  move.w   #$2, $d2(a4)               ; o.acao_a
  09087C  move.l   #$90882, (a4)              ; -> sobra_letra_branca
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_branca:   ; $090882
  090882  subq.w   #$1, $d2(a4)               ; o.acao_a
  090886  bpl.w    $8d336
  09088A  move.b   #$4c, $3a(a4)
  090890  move.w   #$2, $d2(a4)               ; o.acao_a
  090896  move.l   #$9089c, (a4)              ; -> sobra_letra_preta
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_preta:   ; $09089C
  09089C  subq.w   #$1, $d2(a4)               ; o.acao_a
  0908A0  bpl.w    $8d336
  0908A4  movea.l  $84(a4), a0                ; o.pai
  0908A8  addq.b   #$1, $d1(a0)
  0908AC  move.l   #$908b2, (a4)              ; -> sobra_letra_parada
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
sobra_letra_parada:   ; $0908B2
  0908B2  bra.w    $8d336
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
pose_lutador_inicio:   ; $0908B6
  0908B6  lea.l    $100(a5), a0
  0908BA  btst.b   #$0, $6c35(a5)
  0908C0  beq.b    $908c6
  0908C2  lea.l    $300(a5), a0
loc_0908C6:
  0908C6  move.l   a0, $c2(a4)                ; o.acao_e
  0908CA  move.w   $70(a0), $70(a4)           ; o.char_id
  0908D0  move.b   #$0, $30(a4)
  0908D6  move.b   $da(a0), $da(a4)
  0908DC  move.b   $1d6(a0), $1d6(a4)         ; o.ex
  0908E2  move.b   $1d5(a0), $1d5(a4)         ; o.modo_extra
  0908E8  jsr      $492c.l                    ; motor_00492c
  0908EE  jsr      $48ce.l                    ; motor_0048ce
  0908F4  move.b   #$1, $31(a4)               ; o.lado
  0908FA  move.w   #$ffff, $2e(a4)
  090900  move.w   #$80, $2c(a4)              ; o.camada
  090906  move.w   #$a0, $18(a4)              ; o.x
  09090C  move.w   #$c6, $1c(a4)
  090912  move.w   #$0, $72(a4)               ; o.acao
  090918  jsr      $5ba6.l                    ; anim_step
  09091E  move.l   #$90924, (a4)              ; -> pose_lutador_espera

; ----------------------------------------------------------------------
pose_lutador_espera:   ; $090924
  090924  movea.l  $84(a4), a0                ; o.pai
  090928  cmpi.b   #$1, $d1(a0)
  09092E  bne.w    $8d336
  090932  lea.l    $bb14c.l, a0
  090938  moveq    #$0, d0
  09093A  move.b   $71(a4), d0
  09093E  tst.b    $1d6(a4)                   ; o.ex
  090942  beq.b    $90966
  090944  cmpi.b   #$24, d0
  090948  beq.b    $90962
  09094A  cmpi.b   #$15, d0
  09094E  beq.b    $9095c
  090950  cmpi.b   #$16, d0
  090954  beq.b    $9095c
  090956  cmpi.b   #$17, d0
  09095A  bne.b    $90966
loc_09095C:
  09095C  addi.w   #$11, d0
  090960  bra.b    $90966
loc_090962:
  090962  addi.w   #$5, d0
loc_090966:
  090966  add.w    d0, d0
  090968  move.w   (a0, d0.w), $72(a4)        ; o.acao
  09096E  clr.b    $d4(a4)                    ; o.acao_b
  090972  move.w   #$12c, $d2(a4)             ; o.acao_a
  090978  move.l   #$9097e, (a4)              ; -> pose_lutador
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
loc_08D336:
  08D336  jmp      $600e.l

; ----------------------------------------------------------------------
pose_lutador:   ; $09097E
  09097E  subq.w   #$1, $d2(a4)               ; o.acao_a
  090982  bmi.b    $9098c
  090984  tst.b    $7c(a4)                    ; o.quadro_flags
  090988  bpl.w    $9099a                     ; pose_lutador_som
loc_09098C:
  09098C  movea.l  $84(a4), a0                ; o.pai
  090990  addq.b   #$1, $d1(a0)
  090994  move.l   #$9099a, (a4)              ; -> pose_lutador_som

; ----------------------------------------------------------------------
pose_lutador_som:   ; $09099A
  09099A  cmpi.w   #$15, $70(a4)              ; o.char_id
  0909A0  bne.w    $8d330
  0909A4  tst.b    $1d6(a4)                   ; o.ex
  0909A8  beq.w    $8d330
  0909AC  btst.b   #$5, $7c(a4)               ; o.quadro_flags
  0909B2  beq.w    $8d330
  0909B6  tst.b    $d4(a4)                    ; o.acao_b
  0909BA  bne.w    $8d330
  0909BE  move.b   #$1, $d4(a4)               ; o.acao_b
  0909C4  move.w   #$14, d0
  0909C8  jsr      $7a98.w                    ; play_sound
  0909CC  move.w   #$5dc, d0
  0909D0  jsr      $7a98.w                    ; play_sound
  0909D4  bra.w    $8d330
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
congra_tempo_desenha:   ; $0909D8
  0909D8  move.l   $6bfc(a5), d6
  0909DC  moveq    #$0, d7
loc_0909DE:
  0909DE  subi.l   #$1770, d6
  0909E4  bmi.b    $909f0
  0909E6  moveq    #$1, d0
  0909E8  andi.b   #$e0, ccr
  0909EC  abcd.b   d0, d7
  0909EE  bra.b    $909de
loc_0909F0:
  0909F0  addi.l   #$1770, d6
  0909F6  move.w   #$706a, d2
  0909FA  move.b   #$a, $64fc(a5)
  090A00  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  090A04  moveq    #$0, d7
loc_090A06:
  090A06  subi.l   #$64, d6
  090A0C  bmi.b    $90a18
  090A0E  moveq    #$1, d0
  090A10  andi.b   #$e0, ccr
  090A14  abcd.b   d0, d7
  090A16  bra.b    $90a06
loc_090A18:
  090A18  addi.l   #$64, d6
  090A1E  move.w   #$712a, d2
  090A22  move.b   #$a, $64fc(a5)
  090A28  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  090A2C  moveq    #$0, d7
loc_090A2E:
  090A2E  subi.l   #$1, d6
  090A34  bmi.b    $90a40
  090A36  moveq    #$1, d0
  090A38  andi.b   #$e0, ccr
  090A3C  abcd.b   d0, d7
  090A3E  bra.b    $90a2e
loc_090A40:
  090A40  move.w   #$71ea, d2
  090A44  move.b   #$a, $64fc(a5)
  090A4A  bsr.w    $8fa66                     ; desafio_tempo_dois_digitos
  090A4E  move.b   #$ff, $64fc(a5)
  090A54  rts      

; ----------------------------------------------------------------------
quadro_inicio:   ; $090A56
  090A56  move.w   #$2400, d0
  090A5A  moveq    #$a, d1
  090A5C  lea.l    $b3cde.l, a0
  090A62  jsr      $7b20.l                    ; camada_reserva_sprites
  090A68  move.w   #$e, $60(a4)
  090A6E  move.w   #$fff0, $18(a4)            ; o.x
  090A74  move.w   #$f8, $1c(a4)
  090A7A  move.l   #$0, $54(a4)               ; o.freio_x
  090A82  move.l   #$fffe4000, $c6(a4)
  090A8A  move.w   $70(a4), d0                ; o.char_id
  090A8E  moveq    #$9, d1
  090A90  moveq    #$1f, d2
  090A92  jsr      $296d6.l                   ; camada_apaga_tiles
  090A98  move.w   $70(a4), d0                ; o.char_id
  090A9C  move.l   #$e7102, $84(a4)           ; o.pai
  090AA4  move.w   #$9, d4
  090AA8  move.w   #$d, d2
  090AAC  jsr      $2d914.l                   ; camada_envia_tiles
  090AB2  move.l   #$90ab8, (a4)              ; -> quadro_desce

; ----------------------------------------------------------------------
quadro_desce:   ; $090AB8
  090AB8  move.l   $c6(a4), d0
  090ABC  add.l    d0, $54(a4)                ; o.freio_x
  090AC0  move.l   $54(a4), d0                ; o.freio_x
  090AC4  add.l    d0, $1c(a4)
  090AC8  cmpi.w   #$0, $1c(a4)
  090ACE  bgt.w    $8f502                     ; camada_desenha_2
  090AD2  move.w   #$0, $1c(a4)
  090AD8  clr.b    $ce(a4)
  090ADC  move.l   #$90ae2, (a4)              ; -> quadro_balanca

; ----------------------------------------------------------------------
quadro_balanca:   ; $090AE2
  090AE2  lea.l    $90b1a(pc), a0
  090AE6  nop      
  090AE8  moveq    #$0, d1
  090AEA  move.b   $ce(a4), d1
  090AEE  add.w    d1, d1
  090AF0  move.w   (a0, d1.w), d0
  090AF4  addq.b   #$1, $ce(a4)
  090AF8  cmpi.w   #$ffff, d0
  090AFC  beq.b    $90b06
  090AFE  move.w   d0, $1c(a4)
  090B02  bra.w    $8f502                     ; camada_desenha_2
loc_090B06:
  090B06  move.w   #$0, $1c(a4)
  090B0C  addq.b   #$1, $5d1(a5)
  090B10  move.l   #$8f502, (a4)              ; -> camada_desenha_2
  090B16  bra.w    $8f502                     ; camada_desenha_2

; ----------------------------------------------------------------------
retrato_congra_inicio:   ; $090B24
  090B24  move.w   #$1e40, d0
  090B28  moveq    #$15, d1
  090B2A  lea.l    $b3cde.l, a0
  090B30  jsr      $7b20.l                    ; camada_reserva_sprites
  090B36  move.w   #$e, $60(a4)
  090B3C  ori.b    #$20, $90(a4)              ; o.caixa0
  090B42  move.w   $70(a4), d0                ; o.char_id
  090B46  moveq    #$14, d1
  090B48  moveq    #$1f, d2
  090B4A  jsr      $296d6.l                   ; camada_apaga_tiles
  090B50  lea.l    $100(a5), a0
  090B54  btst.b   #$0, $27f2(a5)
  090B5A  bne.b    $90b60
  090B5C  lea.l    $300(a5), a0
loc_090B60:
  090B60  moveq    #$0, d0
  090B62  move.w   $70(a0), d0
  090B66  move.w   d0, $c2(a4)                ; o.acao_e
  090B6A  moveq    #$0, d1
  090B6C  move.b   $1d6(a0), d1
  090B70  move.b   d1, $c4(a4)                ; o.timer_c4
  090B74  move.b   $da(a0), $da(a4)
  090B7A  bsr.w    $8f1d2                     ; retrato_paletas
  090B7E  move.l   #$90b84, (a4)              ; -> retrato_congra_acha_posicao

; ----------------------------------------------------------------------
retrato_congra_acha_posicao:   ; $090B84
  090B84  move.w   $c2(a4), d0                ; o.acao_e
  090B88  tst.b    $c4(a4)                    ; o.timer_c4
  090B8C  beq.b    $90bb4
  090B8E  tst.w    d0
  090B90  beq.b    $90bb4
  090B92  cmpi.w   #$24, d0
  090B96  beq.b    $90bb0
  090B98  cmpi.w   #$15, d0
  090B9C  beq.b    $90baa
  090B9E  cmpi.w   #$16, d0
  090BA2  beq.b    $90baa
  090BA4  cmpi.w   #$17, d0
  090BA8  bne.b    $90bb4
loc_090BAA:
  090BAA  addi.w   #$11, d0
  090BAE  bra.b    $90bb4
loc_090BB0:
  090BB0  addi.w   #$5, d0
loc_090BB4:
  090BB4  add.w    d0, d0
  090BB6  lea.l    $8f34a(pc), a0
  090BBA  move.w   (a0, d0.w), $ca(a4)
  090BC0  move.w   $ca(a4), d0
  090BC4  neg.w    $ca(a4)
  090BC8  addi.w   #$100, d0
  090BCC  neg.w    d0
  090BCE  move.w   d0, $18(a4)                ; o.x
  090BD2  move.w   $ca(a4), d0
  090BD6  subi.w   #$10, d0
  090BDA  move.w   d0, $cc(a4)
  090BDE  move.w   #$24, $50(a4)              ; o.vel_x
  090BE4  move.l   #$fffdd000, $c6(a4)
  090BEC  bsr.w    $8f2e8                     ; retrato_monta
  090BF0  move.l   #$90bf6, (a4)              ; -> retrato_congra_entra

; ----------------------------------------------------------------------
retrato_congra_entra:   ; $090BF6
  090BF6  move.l   $c6(a4), d0
  090BFA  add.l    d0, $50(a4)                ; o.vel_x
  090BFE  move.l   $50(a4), d0                ; o.vel_x
  090C02  add.l    d0, $18(a4)                ; o.x
  090C06  move.w   $cc(a4), d0
  090C0A  cmp.w    $18(a4), d0                ; o.x
  090C0E  bgt.w    $8d354                     ; camada_desenha
  090C12  move.w   $cc(a4), $18(a4)           ; o.x
  090C18  move.l   #$90c1e, (a4)              ; -> retrato_congra_chega_devagar

; ----------------------------------------------------------------------
retrato_congra_chega_devagar:   ; $090C1E
  090C1E  move.l   $50(a4), d0                ; o.vel_x
  090C22  add.l    d0, $18(a4)                ; o.x
  090C26  move.w   $ca(a4), d0
  090C2A  cmp.w    $18(a4), d0                ; o.x
  090C2E  bgt.w    $8d354                     ; camada_desenha
  090C32  move.w   d0, $18(a4)                ; o.x
  090C36  move.b   #$1, $3504(a5)
  090C3C  move.l   #$90c42, (a4)              ; -> retrato_congra_espera

; ----------------------------------------------------------------------
retrato_congra_espera:   ; $090C42
  090C42  cmpi.b   #$3, $5d1(a5)
  090C48  bcs.w    $8d354                     ; camada_desenha
  090C4C  subi.w   #$50, $ca(a4)
  090C52  move.l   #$fffc0000, $50(a4)        ; o.vel_x
  090C5A  move.l   #$90c60, (a4)              ; -> retrato_congra_vai_para_o_lado

; ----------------------------------------------------------------------
retrato_congra_vai_para_o_lado:   ; $090C60
  090C60  move.l   $50(a4), d0                ; o.vel_x
  090C64  add.l    d0, $18(a4)                ; o.x
  090C68  move.w   $ca(a4), d0
  090C6C  cmp.w    $18(a4), d0                ; o.x
  090C70  blt.w    $8d354                     ; camada_desenha
  090C74  move.w   d0, $18(a4)                ; o.x
  090C78  addq.b   #$1, $5d1(a5)
  090C7C  move.l   #$90c82, (a4)              ; -> retrato_congra_parado

; ----------------------------------------------------------------------
retrato_congra_parado:   ; $090C82
  090C82  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
sobra_fundo:   ; $090C86
  090C86  move.w   #$40, d0
  090C8A  moveq    #$14, d1
  090C8C  lea.l    $b3cde.l, a0
  090C92  jsr      $7b20.l                    ; camada_reserva_sprites
  090C98  move.w   #$e, $60(a4)
  090C9E  move.w   $70(a4), d0                ; o.char_id
  090CA2  moveq    #$13, d1
  090CA4  moveq    #$1f, d2
  090CA6  jsr      $296d6.l                   ; camada_apaga_tiles
  090CAC  move.w   $70(a4), d0                ; o.char_id
  090CB0  move.l   #$e4b62, $84(a4)           ; o.pai
  090CB8  move.w   #$13, d4
  090CBC  move.w   #$d, d2
  090CC0  jsr      $2d914.l                   ; camada_envia_tiles
  090CC6  move.l   #$8d354, (a4)              ; -> camada_desenha
  090CCC  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
sobra_fundo_rola:   ; $090CD0
  090CD0  move.w   #$540, d0
  090CD4  moveq    #$20, d1
  090CD6  lea.l    $b3cde.l, a0
  090CDC  jsr      $7b20.l                    ; camada_reserva_sprites
  090CE2  move.w   #$20, $60(a4)
  090CE8  move.l   #$10000, $50(a4)           ; o.vel_x
  090CF0  move.l   #$10000, $54(a4)           ; o.freio_x
  090CF8  move.w   $70(a4), d0                ; o.char_id
  090CFC  move.w   #$f, d4
  090D00  moveq    #$f, d2
  090D02  jsr      $2d914.l                   ; camada_envia_tiles
  090D08  move.w   $70(a4), d0                ; o.char_id
  090D0C  addi.w   #$20, d0
  090D10  move.w   #$f, d4
  090D14  moveq    #$f, d2
  090D16  jsr      $2d914.l                   ; camada_envia_tiles
  090D1C  move.w   $70(a4), d0                ; o.char_id
  090D20  addi.w   #$400, d0
  090D24  move.w   #$f, d4
  090D28  moveq    #$f, d2
  090D2A  jsr      $2d914.l                   ; camada_envia_tiles
  090D30  move.w   $70(a4), d0                ; o.char_id
  090D34  addi.w   #$420, d0
  090D38  move.w   #$f, d4
  090D3C  moveq    #$f, d2
  090D3E  jsr      $2d914.l                   ; camada_envia_tiles
  090D44  andi.b   #$fd, $278a(a5)
  090D4A  clr.w    $5936(a5)
  090D4E  move.l   #$90d54, (a4)              ; -> sobra_fundo_rola_2

; ----------------------------------------------------------------------
sobra_fundo_rola_2:   ; $090D54
  090D54  move.l   $54(a4), d0                ; o.freio_x
  090D58  add.l    d0, $1c(a4)
  090D5C  move.l   $50(a4), d0                ; o.vel_x
  090D60  add.l    d0, $18(a4)                ; o.x
  090D64  bra.w    $8d354                     ; camada_desenha

; ----------------------------------------------------------------------
congra_zera_variaveis:   ; $090D68
  090D68  move.w   #$2e80, $3070(a5)
  090D6E  move.w   #$3d80, $3072(a5)
  090D74  move.w   #$3c, $3074(a5)
  090D7A  move.w   #$80, $307a(a5)
  090D80  move.w   #$1080, $307c(a5)
  090D86  move.w   #$40, $307e(a5)
  090D8C  move.b   #$3, $2789(a5)
  090D92  move.w   #$1, d1
  090D96  move.w   #$1, d2
  090D9A  move.w   #$e, d3
  090D9E  jsr      $4de0.l                    ; paletas_carrega
  090DA4  move.w   #$40, d1
  090DA8  move.w   #$40, d2
  090DAC  move.w   #$f, d3
  090DB0  jsr      $4de0.l                    ; paletas_carrega
  090DB6  move.w   #$e50, d1
  090DBA  move.w   #$50, d2
  090DBE  move.w   #$f, d3
  090DC2  jsr      $4de0.l                    ; paletas_carrega
  090DC8  move.w   #$20, d1
  090DCC  move.w   #$20, d2
  090DD0  move.w   #$f, d3
  090DD4  jsr      $4de0.l                    ; paletas_carrega
  090DDA  clr.l    $3084(a5)
  090DDE  clr.l    $3094(a5)
  090DE2  move.w   #$ff00, $30a4(a5)
  090DE8  move.w   #$ff00, $30ac(a5)
  090DEE  clr.l    $5c2(a5)
  090DF2  clr.l    $5c6(a5)
  090DF6  clr.l    $5ca(a5)
  090DFA  clr.l    $5ce(a5)
  090DFE  clr.b    $6d2c(a5)
  090E02  clr.b    $6d42(a5)
  090E06  clr.l    $6c2c(a5)
  090E0A  clr.b    $6d2d(a5)
  090E0E  rts      
