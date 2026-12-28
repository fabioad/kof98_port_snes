; Cena antes da luta contra o Omega Rugal (KOF'98)
; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor

; ----------------------------------------------------------------------
diretor_inicio:   ; $0868E8
  0868E8  move.w   #$f70, d1
  0868EC  move.w   #$50, d2
  0868F0  move.w   #$1f, d3
  0868F4  jsr      $4de0.l                    ; paletas_carrega_faixa
  0868FA  move.w   #$fb0, d1
  0868FE  move.w   #$70, d2
  086902  move.w   #$1f, d3
  086906  jsr      $4de0.l                    ; paletas_carrega_faixa
  08690C  ori.b    #$1, $2786(a5)
  086912  jsr      $33d0.l                    ; limpa_objetos
  086918  jsr      $7026.l                    ; limpa_fix
  08691E  jsr      $3998.l                    ; limpa_sprites
  086924  jsr      $7c58.l                    ; desliga_planos
  08692A  jsr      $8a1c2(pc)                 ; prepara_cena
  08692E  nop      
  086930  move.w   #$8, d0
  086934  jsr      $7a98.w                    ; play_sound
  086938  move.w   #$8, d0
  08693C  jsr      $7a98.w                    ; play_sound
  086940  move.b   $2851(a5), d0
  086944  move.b   $2851(a5), d0
  086948  btst.b   #$0, $27f2(a5)
  08694E  beq.b    $86954
  086950  move.b   $2862(a5), d0
loc_086954:
  086954  cmpi.b   #$1, d0
  086958  bne.b    $86960
  08695A  move.b   #$1, $5d8(a5)
loc_086960:
  086960  clr.w    $5936(a5)
  086964  clr.w    $592e(a5)
  086968  lea.l    $879e6(pc), a0
  08696C  nop      
  08696E  jsr      $4ff4.l                    ; paletas_soma_brilho
  086974  move.l   #$8697e, $500(a5)  ; -> diretor_liquido
  08697C  rts      

; ----------------------------------------------------------------------
diretor_liquido:   ; $08697E
  08697E  lea.l    $f5cd2.l, a2
  086984  moveq    #$0, d0
  086986  moveq    #$0, d1
  086988  moveq    #$0, d2
  08698A  moveq    #$13, d3
  08698C  moveq    #$e, d4
  08698E  move.w   #$5a40, d5
  086992  bsr.w    $89f70                     ; cria_plano_da_cena
  086996  move.b   #$f1, $30(a1)
  08699C  lea.l    $879f6(pc), a0
  0869A0  nop      
  0869A2  bsr.w    $89568                     ; cria_objeto_da_cena
  0869A6  lea.l    $5adc.l, a0
  0869AC  move.w   #$e500, d0
  0869B0  jsr      $3434.l                    ; spawn_object
  0869B6  move.l   a4, $84(a1)
  0869BA  move.l   #$879d0, $c2(a1)
  0869C2  move.w   #$2, $d2(a1)
  0869C8  clr.w    $d4(a1)
  0869CC  move.w   #$ffc1, $d6(a1)
  0869D2  move.w   #$101, $d8(a1)
  0869D8  move.l   a1, $88(a4)
  0869DC  move.l   #$869e6, (a4)              ; -> diretor_espera_abrir
  0869E2  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_espera_abrir:   ; $0869E6
  0869E6  movea.l  $88(a4), a0
  0869EA  cmpi.b   #$ff, $d8(a0)
  0869F0  bne.w    $8745a                     ; diretor_testa_pular
  0869F4  clr.w    $592e(a5)
  0869F8  lea.l    $879d0(pc), a0
  0869FC  nop      
  0869FE  jsr      $4ff4.l                    ; paletas_soma_brilho
  086A04  move.w   #$1e, $d2(a4)              ; o.acao_a
  086A0A  move.l   #$86a10, (a4)              ; -> diretor_solta_bolhas

; ----------------------------------------------------------------------
diretor_solta_bolhas:   ; $086A10
  086A10  subi.w   #$1, $d2(a4)               ; o.acao_a
  086A16  bpl.w    $8745a                     ; diretor_testa_pular
  086A1A  move.w   #$826, d0
  086A1E  jsr      $7a98.w                    ; play_sound
  086A22  lea.l    $87a3c(pc), a0
  086A26  nop      
  086A28  bsr.w    $89568                     ; cria_objeto_da_cena
  086A2C  move.w   #$64, $18(a1)
  086A32  move.w   #$be, $1c(a1)
  086A38  move.w   #$13c, $72(a1)
  086A3E  lea.l    $87a3c(pc), a0
  086A42  nop      
  086A44  bsr.w    $89568                     ; cria_objeto_da_cena
  086A48  move.w   #$84, $18(a1)
  086A4E  move.w   #$d8, $1c(a1)
  086A54  move.w   #$13c, $72(a1)
  086A5A  lea.l    $87a3c(pc), a0
  086A5E  nop      
  086A60  bsr.w    $89568                     ; cria_objeto_da_cena
  086A64  move.w   #$a2, $18(a1)
  086A6A  move.w   #$e2, $1c(a1)
  086A70  move.w   #$13c, $72(a1)
  086A76  lea.l    $87a3c(pc), a0
  086A7A  nop      
  086A7C  bsr.w    $89568                     ; cria_objeto_da_cena
  086A80  move.w   #$c0, $18(a1)
  086A86  move.w   #$be, $1c(a1)
  086A8C  move.w   #$13c, $72(a1)
  086A92  lea.l    $87a3c(pc), a0
  086A96  nop      
  086A98  bsr.w    $89568                     ; cria_objeto_da_cena
  086A9C  move.w   #$de, $18(a1)
  086AA2  move.w   #$d8, $1c(a1)
  086AA8  move.w   #$13c, $72(a1)
  086AAE  move.w   #$b2, $d2(a4)              ; o.acao_a
  086AB4  move.l   #$86aba, (a4)              ; -> diretor_liquido_desce

; ----------------------------------------------------------------------
diretor_liquido_desce:   ; $086ABA
  086ABA  subi.w   #$1, $d2(a4)               ; o.acao_a
  086AC0  bpl.w    $8745a                     ; diretor_testa_pular
  086AC4  lea.l    $5adc.l, a0
  086ACA  move.w   #$e500, d0
  086ACE  jsr      $3434.l                    ; spawn_object
  086AD4  move.l   a4, $84(a1)
  086AD8  move.l   #$879e0, $c2(a1)
  086AE0  move.w   #$1, $d2(a1)
  086AE6  move.w   #$3f, $d4(a1)
  086AEC  clr.w    $d6(a1)
  086AF0  move.w   #$201, $d8(a1)
  086AF6  move.l   a1, $88(a4)
  086AFA  move.l   #$86b04, (a4)              ; -> diretor_espera_escurecer
  086B00  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_espera_escurecer:   ; $086B04
  086B04  movea.l  $88(a4), a0
  086B08  cmpi.b   #$ff, $d8(a0)
  086B0E  bne.w    $8745a                     ; diretor_testa_pular
  086B12  bset.b   #$3, $5ce(a5)
  086B18  move.w   #$2f, d0
  086B1C  jsr      $7a98.w                    ; play_sound
  086B20  lea.l    $87ad4(pc), a0
  086B24  nop      
  086B26  bsr.w    $89568                     ; cria_objeto_da_cena
  086B2A  lea.l    $87b32(pc), a0
  086B2E  nop      
  086B30  bsr.w    $89568                     ; cria_objeto_da_cena
  086B34  lea.l    $5a74.l, a0
  086B3A  move.w   #$e500, d0
  086B3E  jsr      $3434.l                    ; spawn_object
  086B44  move.l   a4, $84(a1)
  086B48  move.l   #$87aca, $c2(a1)
  086B50  move.w   #$1, $d2(a1)
  086B56  clr.w    $d4(a1)
  086B5A  move.w   #$3f, $d6(a1)
  086B60  move.w   #$101, $d8(a1)
  086B66  move.l   a1, $88(a4)
  086B6A  move.l   #$86b74, (a4)              ; -> diretor_espera_luz
  086B70  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_espera_luz:   ; $086B74
  086B74  movea.l  $88(a4), a0
  086B78  cmpi.b   #$ff, $d8(a0)
  086B7E  bne.w    $8745a                     ; diretor_testa_pular
  086B82  move.w   #$96, $d2(a4)              ; o.acao_a
  086B88  move.l   #$86b90, $500(a5)  ; -> diretor_luz_parada

; ----------------------------------------------------------------------
diretor_luz_parada:   ; $086B90
  086B90  subi.w   #$1, $d2(a4)               ; o.acao_a
  086B96  bpl.w    $8745a                     ; diretor_testa_pular
  086B9A  bset.b   #$1, $5ce(a5)
  086BA0  move.l   #$86ba6, (a4)              ; -> diretor_caveiras_sobem

; ----------------------------------------------------------------------
diretor_caveiras_sobem:   ; $086BA6
  086BA6  btst.b   #$4, $5ce(a5)
  086BAC  beq.w    $8745a                     ; diretor_testa_pular
  086BB0  lea.l    $87b9e(pc), a0
  086BB4  nop      
  086BB6  bsr.w    $89568                     ; cria_objeto_da_cena
  086BBA  lea.l    $87bd4(pc), a0
  086BBE  nop      
  086BC0  bsr.w    $89568                     ; cria_objeto_da_cena
  086BC4  move.w   #$28, $d2(a4)              ; o.acao_a
  086BCA  move.l   #$86bd2, $500(a5)  ; -> diretor_chiado

; ----------------------------------------------------------------------
diretor_chiado:   ; $086BD2
  086BD2  subi.w   #$1, $d2(a4)               ; o.acao_a
  086BD8  bpl.w    $8745a                     ; diretor_testa_pular
  086BDC  bset.b   #$5, $5ce(a5)
  086BE2  move.l   #$86bea, $500(a5)  ; -> diretor_espera_chiado

; ----------------------------------------------------------------------
diretor_espera_chiado:   ; $086BEA
  086BEA  btst.b   #$6, $5ce(a5)
  086BF0  beq.w    $8745a                     ; diretor_testa_pular
  086BF4  move.w   #$2, $d2(a4)               ; o.acao_a
  086BFA  move.l   #$86c02, $500(a5)  ; -> diretor_corta_para_trono

; ----------------------------------------------------------------------
diretor_corta_para_trono:   ; $086C02
  086C02  subi.w   #$1, $d2(a4)               ; o.acao_a
  086C08  bpl.w    $8745a                     ; diretor_testa_pular
  086C0C  lea.l    $87c62(pc), a0
  086C10  nop      
  086C12  bsr.w    $89568                     ; cria_objeto_da_cena
  086C16  lea.l    $87c8a(pc), a0
  086C1A  nop      
  086C1C  bsr.w    $89568                     ; cria_objeto_da_cena
  086C20  move.l   #$86c28, $500(a5)  ; -> diretor_espera_trono

; ----------------------------------------------------------------------
diretor_espera_trono:   ; $086C28
  086C28  btst.b   #$7, $5ce(a5)
  086C2E  beq.w    $8745a                     ; diretor_testa_pular
  086C32  move.w   #$2, $d2(a4)               ; o.acao_a
  086C38  move.l   #$86c40, $500(a5)  ; -> diretor_volta_caveiras

; ----------------------------------------------------------------------
diretor_volta_caveiras:   ; $086C40
  086C40  subi.w   #$1, $d2(a4)               ; o.acao_a
  086C46  bpl.w    $8745a                     ; diretor_testa_pular
  086C4A  move.w   #$10, d0
  086C4E  jsr      $7a98.w                    ; play_sound
  086C52  lea.l    $87d7e(pc), a0
  086C56  nop      
  086C58  bsr.w    $89568                     ; cria_objeto_da_cena
  086C5C  move.w   #$3c, $d2(a4)              ; o.acao_a
  086C62  move.l   #$86c6a, $500(a5)  ; -> diretor_solta_sangue

; ----------------------------------------------------------------------
diretor_solta_sangue:   ; $086C6A
  086C6A  subi.w   #$1, $d2(a4)               ; o.acao_a
  086C70  bpl.w    $8745a                     ; diretor_testa_pular
  086C74  move.w   #$828, d0
  086C78  jsr      $7a98.w                    ; play_sound
  086C7C  lea.l    $87da6(pc), a0
  086C80  nop      
  086C82  bsr.w    $89568                     ; cria_objeto_da_cena
  086C86  move.l   #$86c8e, $500(a5)  ; -> diretor_espera_sangue

; ----------------------------------------------------------------------
diretor_espera_sangue:   ; $086C8E
  086C8E  btst.b   #$0, $5cf(a5)
  086C94  beq.w    $8745a                     ; diretor_testa_pular
  086C98  lea.l    $eff3a.l, a2
  086C9E  moveq    #$2, d0
  086CA0  moveq    #$0, d1
  086CA2  moveq    #$d0, d2
  086CA4  moveq    #$13, d3
  086CA6  moveq    #$6, d4
  086CA8  move.w   #$a40, d5
  086CAC  bsr.w    $89f70                     ; cria_plano_da_cena
  086CB0  move.b   #$f0, $30(a1)
  086CB6  lea.l    $87372(pc), a0
  086CBA  nop      
  086CBC  jsr      $4d50.l                    ; paletas_carrega_lista
  086CC2  move.l   #$86cce, $500(a5)  ; -> diretor_sangue_cheio
  086CCA  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_sangue_cheio:   ; $086CCE
  086CCE  move.w   #$3c, $d2(a4)              ; o.acao_a
  086CD4  move.l   #$86cda, (a4)              ; -> diretor_sangue_segura

; ----------------------------------------------------------------------
diretor_sangue_segura:   ; $086CDA
  086CDA  subi.w   #$1, $d2(a4)               ; o.acao_a
  086CE0  bpl.w    $8745a                     ; diretor_testa_pular
  086CE4  ori.b    #$1, $3344(a5)
  086CEA  bset.b   #$1, $5cf(a5)
  086CF0  move.l   #$86cfa, (a4)              ; -> diretor_chiado_vermelho
  086CF6  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_chiado_vermelho:   ; $086CFA
  086CFA  andi.b   #$7f, $3344(a5)
  086D00  move.w   #$0, $d4(a4)               ; o.acao_b
  086D06  andi.b   #$1f, $5ce(a5)
  086D0C  lea.l    $87b9e(pc), a0
  086D10  nop      
  086D12  bsr.w    $89568                     ; cria_objeto_da_cena
  086D16  move.b   #$7b, $3a(a1)
  086D1C  move.w   #$1e, $d2(a4)              ; o.acao_a
  086D22  move.l   #$86d2a, $500(a5)  ; -> diretor_chiado_vermelho_segura

; ----------------------------------------------------------------------
diretor_chiado_vermelho_segura:   ; $086D2A
  086D2A  subi.w   #$1, $d2(a4)               ; o.acao_a
  086D30  bpl.w    $8745a                     ; diretor_testa_pular
  086D34  bset.b   #$5, $5ce(a5)
  086D3A  move.l   #$86d42, $500(a5)  ; -> diretor_trono_vermelho

; ----------------------------------------------------------------------
diretor_trono_vermelho:   ; $086D42
  086D42  btst.b   #$6, $5ce(a5)
  086D48  beq.w    $8745a                     ; diretor_testa_pular
  086D4C  lea.l    $87c62(pc), a0
  086D50  nop      
  086D52  bsr.w    $89568                     ; cria_objeto_da_cena
  086D56  move.b   #$7b, $3a(a1)
  086D5C  move.w   #$2d, $d2(a4)              ; o.acao_a
  086D62  move.l   #$86d6a, $500(a5)  ; -> diretor_trono_vermelho_segura

; ----------------------------------------------------------------------
diretor_trono_vermelho_segura:   ; $086D6A
  086D6A  subi.w   #$1, $d2(a4)               ; o.acao_a
  086D70  bpl.w    $8745a                     ; diretor_testa_pular
  086D74  bset.b   #$7, $5ce(a5)
  086D7A  move.l   #$86d86, $500(a5)  ; -> diretor_volta_sangue
  086D82  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_volta_sangue:   ; $086D86
  086D86  subi.w   #$1, $d4(a4)               ; o.acao_b
  086D8C  bpl.w    $86d06
  086D90  move.w   #$10, d0
  086D94  jsr      $7a98.w                    ; play_sound
  086D98  ori.b    #$e0, $5ce(a5)
  086D9E  lea.l    $87372(pc), a0
  086DA2  nop      
  086DA4  clr.w    $592e(a5)
  086DA8  jsr      $4d50.l                    ; paletas_carrega_lista
  086DAE  lea.l    $87dea(pc), a0
  086DB2  nop      
  086DB4  bsr.w    $89568                     ; cria_objeto_da_cena
  086DB8  lea.l    $87e74(pc), a0
  086DBC  nop      
  086DBE  bsr.w    $89568                     ; cria_objeto_da_cena
  086DC2  move.w   #$842, d0
  086DC6  jsr      $7a98.w                    ; play_sound
  086DCA  move.w   #$43, $d2(a4)              ; o.acao_a
  086DD0  move.l   #$86dd8, $500(a5)  ; -> diretor_sangue_parado
        ; ...
loc_086D06:
  086D06  andi.b   #$1f, $5ce(a5)
  086D0C  lea.l    $87b9e(pc), a0
  086D10  nop      
  086D12  bsr.w    $89568                     ; cria_objeto_da_cena
  086D16  move.b   #$7b, $3a(a1)
  086D1C  move.w   #$1e, $d2(a4)              ; o.acao_a
  086D22  move.l   #$86d2a, $500(a5)  ; -> diretor_chiado_vermelho_segura

; ----------------------------------------------------------------------
diretor_sangue_parado:   ; $086DD8
  086DD8  subi.w   #$1, $d2(a4)               ; o.acao_a
  086DDE  bpl.w    $8745a                     ; diretor_testa_pular
  086DE2  lea.l    $5adc.l, a0
  086DE8  move.w   #$e500, d0
  086DEC  jsr      $3434.l                    ; spawn_object
  086DF2  move.l   a4, $84(a1)
  086DF6  move.l   #$87372, $c2(a1)
  086DFE  move.w   #$1, $d2(a1)
  086E04  move.w   #$18, $d4(a1)
  086E0A  clr.w    $d6(a1)
  086E0E  move.w   #$201, $d8(a1)
  086E14  move.l   a1, $88(a4)
  086E18  move.l   #$86e22, (a4)              ; -> diretor_espera_penumbra
  086E1E  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_espera_penumbra:   ; $086E22
  086E22  movea.l  $88(a4), a0
  086E26  cmpi.b   #$ff, $d8(a0)
  086E2C  bne.w    $8745a                     ; diretor_testa_pular
  086E30  move.l   #$86e36, (a4)              ; -> diretor_espera_caveiras_descerem

; ----------------------------------------------------------------------
diretor_espera_caveiras_descerem:   ; $086E36
  086E36  btst.b   #$2, $5cf(a5)
  086E3C  beq.w    $8745a                     ; diretor_testa_pular
  086E40  lea.l    $f5482.l, a2
  086E46  moveq    #$2, d0
  086E48  moveq    #$b0, d1
  086E4A  move.w   #$60, d2
  086E4E  moveq    #$9, d3
  086E50  moveq    #$f, d4
  086E52  move.w   #$540, d5
  086E56  bsr.w    $89f70                     ; cria_plano_da_cena
  086E5A  lea.l    $f5702.l, a2
  086E60  moveq    #$1, d0
  086E62  moveq    #$b0, d1
  086E64  move.w   #$60, d2
  086E68  moveq    #$9, d3
  086E6A  moveq    #$f, d4
  086E6C  move.w   #$40, d5
  086E70  bsr.w    $89f70                     ; cria_plano_da_cena
  086E74  lea.l    $877c6(pc), a0
  086E78  nop      
  086E7A  bsr.w    $89568                     ; cria_objeto_da_cena
  086E7E  move.w   #$829, d0
  086E82  jsr      $7a98.w                    ; play_sound
  086E86  lea.l    $5a74.l, a0
  086E8C  move.w   #$e500, d0
  086E90  jsr      $3434.l                    ; spawn_object
  086E96  move.l   a4, $84(a1)
  086E9A  move.l   #$8740c, $c2(a1)
  086EA2  move.w   #$2, $d2(a1)
  086EA8  clr.w    $d4(a1)
  086EAC  move.w   #$3f, $d6(a1)
  086EB2  move.w   #$101, $d8(a1)
  086EB8  move.l   a1, $88(a4)
  086EBC  move.l   #$86ec8, $500(a5)  ; -> diretor_circuito
  086EC4  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_circuito:   ; $086EC8
  086EC8  movea.l  $88(a4), a0
  086ECC  cmpi.b   #$ff, $d8(a0)
  086ED2  bne.w    $8745a                     ; diretor_testa_pular
  086ED6  move.w   #$10, d0
  086EDA  jsr      $7a98.w                    ; play_sound
  086EDE  movem.l  d0-d1/a0, -(a7)
  086EE2  move.w   #$29, d0
  086EE6  jsr      $7a6e.w                    ; play_music
  086EEA  movem.l  (a7)+, d0-d1/a0
  086EEE  lea.l    $8776a(pc), a0
  086EF2  nop      
  086EF4  bsr.w    $89568                     ; cria_objeto_da_cena
  086EF8  move.w   #$3c, $d2(a4)              ; o.acao_a
  086EFE  move.l   #$86f06, $500(a5)  ; -> diretor_circuito_pausa

; ----------------------------------------------------------------------
diretor_circuito_pausa:   ; $086F06
  086F06  subi.w   #$1, $d2(a4)               ; o.acao_a
  086F0C  bpl.w    $8745a                     ; diretor_testa_pular
  086F10  bset.b   #$3, $5cf(a5)
  086F16  move.l   #$86f1e, $500(a5)  ; -> diretor_espera_circuito_acender

; ----------------------------------------------------------------------
diretor_espera_circuito_acender:   ; $086F1E
  086F1E  btst.b   #$4, $5cf(a5)
  086F24  beq.w    $8745a                     ; diretor_testa_pular
  086F28  lea.l    $879aa(pc), a0
  086F2C  nop      
  086F2E  bsr.w    $89568                     ; cria_objeto_da_cena
  086F32  lea.l    $87818(pc), a0
  086F36  nop      
  086F38  bsr.w    $89568                     ; cria_objeto_da_cena
  086F3C  move.l   #$86f44, $500(a5)  ; -> diretor_sobe_pelo_circuito

; ----------------------------------------------------------------------
diretor_sobe_pelo_circuito:   ; $086F44
  086F44  btst.b   #$5, $5cf(a5)
  086F4A  beq.w    $8745a                     ; diretor_testa_pular
  086F4E  move.l   #$86f56, $500(a5)  ; -> diretor_nucleo

; ----------------------------------------------------------------------
diretor_nucleo:   ; $086F56
  086F56  btst.b   #$6, $5cf(a5)
  086F5C  beq.w    $8745a                     ; diretor_testa_pular
  086F60  lea.l    $5a74.l, a0
  086F66  move.w   #$e500, d0
  086F6A  jsr      $3434.l                    ; spawn_object
  086F70  move.l   a4, $84(a1)
  086F74  move.l   #$873f0, $c2(a1)
  086F7C  move.w   #$5, $d2(a1)
  086F82  move.w   #$ffc1, $d4(a1)
  086F88  clr.w    $d6(a1)
  086F8C  move.w   #$101, $d8(a1)
  086F92  move.l   a1, $88(a4)
  086F96  move.l   #$86fa2, $500(a5)  ; -> diretor_nucleo_para_branco
  086F9E  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_nucleo_para_branco:   ; $086FA2
  086FA2  movea.l  $88(a4), a0
  086FA6  cmpi.b   #$ff, $d8(a0)
  086FAC  bne.w    $8745a                     ; diretor_testa_pular
  086FB0  bset.b   #$7, $5cf(a5)
  086FB6  ori.b    #$1, $3344(a5)
  086FBC  ori.b    #$1, $3244(a5)
  086FC2  move.w   #$7fff, $5936(a5)
  086FC8  move.w   #$1e, $d2(a4)              ; o.acao_a
  086FCE  move.l   #$86fda, $500(a5)  ; -> diretor_branco
  086FD6  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_branco:   ; $086FDA
  086FDA  subi.w   #$1, $d2(a4)               ; o.acao_a
  086FE0  bpl.w    $8745a                     ; diretor_testa_pular
  086FE4  clr.w    $5936(a5)
  086FE8  andi.b   #$3f, $3244(a5)
  086FEE  andi.b   #$3f, $3344(a5)
  086FF4  move.l   #$87000, $500(a5)  ; -> diretor_mao
  086FFC  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_mao:   ; $087000
  087000  lea.l    $875d2(pc), a0
  087004  nop      
  087006  bsr.w    $89568                     ; cria_objeto_da_cena
  08700A  move.w   #$82b, d0
  08700E  jsr      $7a98.w                    ; play_sound
  087012  lea.l    $eff3a.l, a2
  087018  moveq    #$2, d0
  08701A  moveq    #$0, d1
  08701C  moveq    #$d0, d2
  08701E  moveq    #$13, d3
  087020  moveq    #$6, d4
  087022  move.w   #$a40, d5
  087026  bsr.w    $89f70                     ; cria_plano_da_cena
  08702A  move.b   #$f0, $30(a1)
  087030  lea.l    $5adc.l, a0
  087036  move.w   #$e500, d0
  08703A  jsr      $3434.l                    ; spawn_object
  087040  move.l   a4, $84(a1)
  087044  move.l   #$87416, $c2(a1)
  08704C  move.w   #$1, $d2(a1)
  087052  clr.w    $d4(a1)
  087056  move.w   #$ffc1, $d6(a1)
  08705C  move.w   #$101, $d8(a1)
  087062  move.l   a1, $88(a4)
  087066  move.l   #$87070, (a4)              ; -> diretor_mao_aparece
  08706C  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_mao_aparece:   ; $087070
  087070  movea.l  $88(a4), a0
  087074  cmpi.b   #$ff, $d8(a0)
  08707A  bne.w    $8745a                     ; diretor_testa_pular
  08707E  move.l   #$87086, $500(a5)  ; -> diretor_espera_destrocos

; ----------------------------------------------------------------------
diretor_espera_destrocos:   ; $087086
  087086  btst.b   #$1, $5ca(a5)
  08708C  beq.w    $8745a                     ; diretor_testa_pular
  087090  lea.l    $5adc.l, a0
  087096  move.w   #$e500, d0
  08709A  jsr      $3434.l                    ; spawn_object
  0870A0  move.l   a4, $84(a1)
  0870A4  move.l   #$87416, $c2(a1)
  0870AC  move.w   #$2, $d2(a1)
  0870B2  move.w   #$3f, $d4(a1)
  0870B8  clr.w    $d6(a1)
  0870BC  move.w   #$101, $d8(a1)
  0870C2  move.l   a1, $88(a4)
  0870C6  move.l   #$870d2, $500(a5)  ; -> diretor_mao_apaga
  0870CE  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_mao_apaga:   ; $0870D2
  0870D2  movea.l  $88(a4), a0
  0870D6  cmpi.b   #$ff, $d8(a0)
  0870DC  bne.w    $8745a                     ; diretor_testa_pular
  0870E0  bset.b   #$6, $5ca(a5)
  0870E6  move.w   #$7fff, $5936(a5)
  0870EC  lea.l    $eff3a.l, a2
  0870F2  moveq    #$1, d0
  0870F4  moveq    #$0, d1
  0870F6  moveq    #$0, d2
  0870F8  moveq    #$13, d3
  0870FA  moveq    #$6, d4
  0870FC  move.w   #$5540, d5
  087100  bsr.w    $89f70                     ; cria_plano_da_cena
  087104  lea.l    $eff3a.l, a2
  08710A  moveq    #$2, d0
  08710C  moveq    #$0, d1
  08710E  move.w   #$ff94, d2
  087112  moveq    #$13, d3
  087114  moveq    #$6, d4
  087116  move.w   #$5040, d5
  08711A  bsr.w    $89f70                     ; cria_plano_da_cena
  08711E  move.w   #$3c, $d2(a4)              ; o.acao_a
  087124  move.l   #$8712c, $500(a5)  ; -> diretor_escuro

; ----------------------------------------------------------------------
diretor_escuro:   ; $08712C
  08712C  subi.w   #$1, $d2(a4)               ; o.acao_a
  087132  bpl.w    $8745a                     ; diretor_testa_pular
  087136  lea.l    $8759a(pc), a0
  08713A  nop      
  08713C  bsr.w    $89568                     ; cria_objeto_da_cena
  087140  lea.l    $87436(pc), a0
  087144  nop      
  087146  move.w   #$ffc1, $592e(a5)
  08714C  jsr      $4ff4.l                    ; paletas_soma_brilho
  087152  lea.l    $87528(pc), a0
  087156  nop      
  087158  bsr.w    $89568                     ; cria_objeto_da_cena
  08715C  move.w   #$2, $d2(a4)               ; o.acao_a
  087162  move.l   #$8716a, $500(a5)  ; -> diretor_silhueta

; ----------------------------------------------------------------------
diretor_silhueta:   ; $08716A
  08716A  subi.w   #$1, $d2(a4)               ; o.acao_a
  087170  bpl.w    $8745a                     ; diretor_testa_pular
  087174  lea.l    $5adc.l, a0
  08717A  move.w   #$e500, d0
  08717E  jsr      $3434.l                    ; spawn_object
  087184  move.l   a4, $84(a1)
  087188  move.l   #$87436, $c2(a1)
  087190  move.w   #$2, $d2(a1)
  087196  clr.w    $d4(a1)
  08719A  move.w   #$ffc1, $d6(a1)
  0871A0  move.w   #$101, $d8(a1)
  0871A6  move.l   a1, $88(a4)
  0871AA  move.l   #$871b6, $500(a5)  ; -> diretor_silhueta_aparece
  0871B2  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_silhueta_aparece:   ; $0871B6
  0871B6  movea.l  $88(a4), a0
  0871BA  cmpi.b   #$ff, $d8(a0)
  0871C0  bne.w    $8745a                     ; diretor_testa_pular
  0871C4  lea.l    $5adc.l, a0
  0871CA  move.w   #$e500, d0
  0871CE  jsr      $3434.l                    ; spawn_object
  0871D4  move.l   a4, $84(a1)
  0871D8  move.l   #$87436, $c2(a1)
  0871E0  move.w   #$4, $d2(a1)
  0871E6  move.w   #$3f, $d4(a1)
  0871EC  clr.w    $d6(a1)
  0871F0  move.w   #$101, $d8(a1)
  0871F6  move.l   a1, $88(a4)
  0871FA  move.l   #$87206, $500(a5)  ; -> diretor_silhueta_escurece
  087202  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_silhueta_escurece:   ; $087206
  087206  movea.l  $88(a4), a0
  08720A  cmpi.b   #$ff, $d8(a0)
  087210  bne.w    $8745a                     ; diretor_testa_pular
  087214  move.l   #$8721c, $500(a5)  ; -> diretor_espera_cortina

; ----------------------------------------------------------------------
diretor_espera_cortina:   ; $08721C
  08721C  btst.b   #$2, $5ca(a5)
  087222  beq.w    $8745a                     ; diretor_testa_pular
  087226  lea.l    $f5982.l, a2
  08722C  moveq    #$3, d0
  08722E  move.w   #$ffb0, d1
  087232  move.w   #$38, d2
  087236  moveq    #$9, d3
  087238  moveq    #$d, d4
  08723A  move.w   #$540, d5
  08723E  bsr.w    $89f70                     ; cria_plano_da_cena
  087242  move.b   $5d8(a5), $30(a1)
  087248  lea.l    $87448(pc), a0
  08724C  nop      
  08724E  move.w   #$14, $592e(a5)
  087254  jsr      $4ff4.l                    ; paletas_soma_brilho
  08725A  move.w   #$3c, $d2(a4)              ; o.acao_a
  087260  move.l   #$87268, $500(a5)  ; -> diretor_corpo

; ----------------------------------------------------------------------
diretor_corpo:   ; $087268
  087268  subi.w   #$1, $d2(a4)               ; o.acao_a
  08726E  bpl.w    $8745a                     ; diretor_testa_pular
  087272  lea.l    $874ac(pc), a0
  087276  nop      
  087278  bsr.w    $89568                     ; cria_objeto_da_cena
  08727C  lea.l    $8748e(pc), a0
  087280  nop      
  087282  bsr.w    $89568                     ; cria_objeto_da_cena
  087286  move.l   #$8728e, $500(a5)  ; -> diretor_sobe_pelo_corpo

; ----------------------------------------------------------------------
diretor_sobe_pelo_corpo:   ; $08728E
  08728E  btst.b   #$3, $5ca(a5)
  087294  beq.w    $8745a                     ; diretor_testa_pular
  087298  move.w   #$1e, $d2(a4)              ; o.acao_a
  08729E  move.l   #$872a6, $500(a5)  ; -> diretor_rosto

; ----------------------------------------------------------------------
diretor_rosto:   ; $0872A6
  0872A6  subi.w   #$1, $d2(a4)               ; o.acao_a
  0872AC  bpl.w    $8745a                     ; diretor_testa_pular
  0872B0  lea.l    $5a74.l, a0
  0872B6  move.w   #$e500, d0
  0872BA  jsr      $3434.l                    ; spawn_object
  0872C0  move.l   a4, $84(a1)
  0872C4  move.l   #$87440, $c2(a1)
  0872CC  move.w   #$1, $d2(a1)
  0872D2  move.w   #$ffc1, $d4(a1)
  0872D8  move.w   #$14, $d6(a1)
  0872DE  move.w   #$101, $d8(a1)
  0872E4  move.l   a1, $88(a4)
  0872E8  move.l   #$872f4, $500(a5)  ; -> diretor_rosto_para_branco
  0872F0  bra.w    $8745a                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_rosto_para_branco:   ; $0872F4
  0872F4  movea.l  $88(a4), a0
  0872F8  cmpi.b   #$ff, $d8(a0)
  0872FE  bne.w    $8745a                     ; diretor_testa_pular
  087302  ori.b    #$1, $3444(a5)
  087308  move.w   #$50, $d2(a4)              ; o.acao_a
  08730E  move.l   #$87314, (a4)              ; -> diretor_branco_final

; ----------------------------------------------------------------------
diretor_branco_final:   ; $087314
  087314  subi.w   #$1, $d2(a4)               ; o.acao_a
  08731A  bpl.w    $8745a                     ; diretor_testa_pular
  08731E  andi.b   #$7f, $3444(a5)
  087324  move.w   #$e, d0
  087328  jsr      $7a98.w                    ; play_sound
  08732C  move.w   #$28, $d2(a4)              ; o.acao_a
  087332  move.l   #$8733a, $500(a5)  ; -> diretor_fim

; ----------------------------------------------------------------------
diretor_fim:   ; $08733A
  08733A  subi.w   #$1, $d2(a4)               ; o.acao_a
  087340  bpl.w    $8745a                     ; diretor_testa_pular
  087344  move.w   #$e, d0
  087348  jsr      $7a98.w                    ; play_sound
  08734C  ori.b    #$10, $5d0(a5)
  087352  andi.b   #$fd, $278a(a5)
  087358  clr.w    $5936(a5)
  08735C  bset.b   #$7, $5ca(a5)
  087362  bclr.b   #$0, $2786(a5)
  087368  move.l   #$2b616, $500(a5)
  087370  rts      

; ----------------------------------------------------------------------
diretor_testa_pular:   ; $08745A
  08745A  move.b   $5a83(a5), d0
  08745E  btst.b   #$4, d0
  087462  bne.b    $87466
  087464  rts      
loc_087466:
  087466  clr.w    $5936(a5)
  08746A  clr.w    $592e(a5)
  08746E  lea.l    $879d0(pc), a0
  087472  nop      
  087474  jsr      $4ff4.l                    ; paletas_soma_brilho
  08747A  move.w   #$5, d0
  08747E  jsr      $7a98.w                    ; play_sound
  087482  move.w   #$5, d0
  087486  jsr      $7a98.w                    ; play_sound
  08748A  bra.w    $87344
        ; ...
loc_087344:
  087344  move.w   #$e, d0
  087348  jsr      $7a98.w                    ; play_sound
  08734C  ori.b    #$10, $5d0(a5)
  087352  andi.b   #$fd, $278a(a5)
  087358  clr.w    $5936(a5)
  08735C  bset.b   #$7, $5ca(a5)
  087362  bclr.b   #$0, $2786(a5)
  087368  move.l   #$2b616, $500(a5)
  087370  rts      

; ----------------------------------------------------------------------
camera_corpo:   ; $08748E
  08748E  subi.l   #$8000, $33d0(a5)
  087496  cmpi.w   #$ffd0, $33d0(a5)
  08749C  beq.b    $874a0
  08749E  rts      
loc_0874A0:
  0874A0  bset.b   #$3, $5ca(a5)
  0874A6  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
olho:   ; $0874AC
  0874AC  move.b   $5d8(a5), $30(a4)
  0874B2  move.w   #$d0, $18(a4)              ; o.x
  0874B8  move.w   #$8, $1c(a4)
  0874BE  move.w   #$147, $72(a4)             ; o.acao
  0874C4  move.w   #$120, $2c(a4)             ; o.camada
  0874CA  move.l   #$874d4, (a4)              ; -> olho_0874d4
  0874D0  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
olho_0874d4:   ; $0874D4
  0874D4  addi.l   #$8000, $1c(a4)
  0874DC  btst.b   #$3, $5ca(a5)
  0874E2  beq.w    $868e4
  0874E6  move.w   #$6f, $1c(a4)
  0874EC  move.w   #$82a, d0
  0874F0  jsr      $7a98.w                    ; play_sound
  0874F4  move.l   #$874fa, (a4)              ; -> olho_0874fa
        ; ...
loc_0868E4:
  0868E4  jmp      $600e.w                    ; draw

; ----------------------------------------------------------------------
olho_0874fa:   ; $0874FA
  0874FA  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  087500  beq.w    $868e0                     ; anima_e_desenha
  087504  lea.l    $87448(pc), a0
  087508  clr.w    $592e(a5)
  08750C  jsr      $4ff4.l                    ; paletas_soma_brilho
  087512  move.l   #$87518, (a4)              ; -> olho_087518

; ----------------------------------------------------------------------
olho_087518:   ; $087518
  087518  btst.b   #$7, $5ca(a5)
  08751E  beq.w    $868e0                     ; anima_e_desenha
  087522  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cortina_preta_abre:   ; $087528
  087528  addi.w   #$2, $31d0(a5)
  08752E  subi.w   #$2, $32d0(a5)
  087534  move.w   #$3, $d2(a4)               ; o.acao_a
  08753A  move.l   #$87540, (a4)              ; -> cortina_preta_abre_087540

; ----------------------------------------------------------------------
cortina_preta_abre_087540:   ; $087540
  087540  subi.w   #$1, $d2(a4)               ; o.acao_a
  087546  bmi.b    $8754a
  087548  rts      
loc_08754A:
  08754A  addi.l   #$8000, $31d0(a5)
  087552  subi.l   #$8000, $32d0(a5)
  08755A  cmpi.w   #$ff60, $32d0(a5)
  087560  beq.b    $87564
  087562  rts      
loc_087564:
  087564  move.w   #$1e, $d2(a4)              ; o.acao_a
  08756A  move.l   #$87570, (a4)              ; -> cortina_preta_abre_087570

; ----------------------------------------------------------------------
cortina_preta_abre_087570:   ; $087570
  087570  subi.w   #$1, $d2(a4)               ; o.acao_a
  087576  bmi.b    $8757a
  087578  rts      
loc_08757A:
  08757A  bset.b   #$2, $5ca(a5)
  087580  ori.b    #$1, $3244(a5)
  087586  move.l   #$8758e, (a4)              ; -> cortina_preta_abre_08758e
  08758C  rts      

; ----------------------------------------------------------------------
cortina_preta_abre_08758e:   ; $08758E
  08758E  andi.b   #$3f, $3244(a5)
  087594  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
silhueta:   ; $08759A
  08759A  move.b   $5d8(a5), $30(a4)
  0875A0  move.w   #$a0, $18(a4)              ; o.x
  0875A6  move.w   #$9f, $1c(a4)
  0875AC  move.w   #$146, $72(a4)             ; o.acao
  0875B2  move.l   #$875b8, (a4)              ; -> silhueta_0875b8

; ----------------------------------------------------------------------
silhueta_0875b8:   ; $0875B8
  0875B8  btst.b   #$2, $5ca(a5)
  0875BE  beq.w    $868e0                     ; anima_e_desenha
  0875C2  move.l   #$875cc, (a4)              ; -> silhueta_0875cc
  0875C8  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
silhueta_0875cc:   ; $0875CC
  0875CC  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
mao:   ; $0875D2
  0875D2  move.w   #$b8, $18(a4)              ; o.x
  0875D8  move.w   #$100, $1c(a4)
  0875DE  move.w   #$142, $72(a4)             ; o.acao
  0875E4  move.b   $5d8(a5), $30(a4)
  0875EA  move.l   #$875f4, (a4)              ; -> mao_0875f4
  0875F0  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
mao_0875f4:   ; $0875F4
  0875F4  subi.w   #$1, $18(a4)               ; o.x
  0875FA  subi.w   #$6, $1c(a4)
  087600  cmpi.w   #$a8, $18(a4)              ; o.x
  087606  bgt.w    $868e0                     ; anima_e_desenha
  08760A  move.w   #$a8, $18(a4)              ; o.x
  087610  move.w   #$9f, $1c(a4)
  087616  move.l   #$876fa, (a4)              ; -> mao_0876fa
  08761C  lea.l    $8773c(pc), a0
  087620  nop      
  087622  bsr.w    $89568                     ; cria_objeto_da_cena
  087626  move.w   #$82, $18(a1)
  08762C  move.w   #$20, $1c(a1)
  087632  move.w   #$143, $72(a1)
  087638  lea.l    $8773c(pc), a0
  08763C  nop      
  08763E  bsr.w    $89568                     ; cria_objeto_da_cena
  087642  move.w   #$96, $18(a1)
  087648  move.w   #$ffd8, $1c(a1)
  08764E  move.w   #$144, $72(a1)
  087654  lea.l    $8773c(pc), a0
  087658  nop      
  08765A  bsr.w    $89568                     ; cria_objeto_da_cena
  08765E  move.w   #$af, $18(a1)
  087664  move.w   #$10, $1c(a1)
  08766A  move.w   #$145, $72(a1)
  087670  lea.l    $8773c(pc), a0
  087674  nop      
  087676  bsr.w    $89568                     ; cria_objeto_da_cena
  08767A  move.w   #$64, $18(a1)
  087680  move.w   #$0, $1c(a1)
  087686  move.w   #$176, $72(a1)
  08768C  lea.l    $8773c(pc), a0
  087690  nop      
  087692  bsr.w    $89568                     ; cria_objeto_da_cena
  087696  move.w   #$be, $18(a1)
  08769C  move.w   #$ffb8, $1c(a1)
  0876A2  move.w   #$177, $72(a1)
  0876A8  lea.l    $8773c(pc), a0
  0876AC  nop      
  0876AE  bsr.w    $89568                     ; cria_objeto_da_cena
  0876B2  move.w   #$87, $18(a1)
  0876B8  move.w   #$ffec, $1c(a1)
  0876BE  move.w   #$178, $72(a1)
  0876C4  bset.b   #$1, $5ca(a5)
  0876CA  move.w   #$1e, $d2(a4)              ; o.acao_a
  0876D0  move.l   #$876d6, (a4)              ; -> mao_0876d6

; ----------------------------------------------------------------------
mao_0876d6:   ; $0876D6
  0876D6  subi.w   #$1, $d2(a4)               ; o.acao_a
  0876DC  bpl.w    $868e0                     ; anima_e_desenha
  0876E0  move.w   #$14, $592e(a5)
  0876E6  lea.l    $87430(pc), a0
  0876EA  jsr      $4ff4.l                    ; paletas_soma_brilho
  0876F0  move.l   #$876fa, (a4)              ; -> mao_0876fa
  0876F6  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
mao_0876fa:   ; $0876FA
  0876FA  addi.l   #$1800, $18(a4)            ; o.x
  087702  addi.l   #$9090, $1c(a4)
  08770A  cmpi.w   #$b0, $18(a4)              ; o.x
  087710  blt.w    $868e0                     ; anima_e_desenha
  087714  move.w   #$b0, $18(a4)              ; o.x
  08771A  move.w   #$cf, $1c(a4)
  087720  move.w   #$1e, $d2(a4)              ; o.acao_a
  087726  move.l   #$8772c, (a4)              ; -> mao_08772c

; ----------------------------------------------------------------------
mao_08772c:   ; $08772C
  08772C  btst.b   #$6, $5ca(a5)
  087732  beq.w    $868e0                     ; anima_e_desenha
  087736  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
destroco_cai:   ; $08773C
  08773C  addi.l   #$2800, $5c(a4)            ; o.gravidade
  087744  move.l   $5c(a4), d0                ; o.gravidade
  087748  add.l    d0, $1c(a4)
  08774C  cmpi.w   #$91, $1c(a4)
  087752  blt.b    $8775a
  087754  bset.b   #$0, $5ca(a5)
loc_08775A:
  08775A  cmpi.w   #$fa, $1c(a4)
  087760  blt.w    $868e0                     ; anima_e_desenha
  087764  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
circuito_linhas_brilham:   ; $08776A
  08776A  addi.w   #$1, $d4(a4)               ; o.acao_b
  087770  cmpi.w   #$4, $d4(a4)               ; o.acao_b
  087776  beq.b    $8777a
  087778  rts      
loc_08777A:
  08777A  clr.w    $d4(a4)                    ; o.acao_b
  08777E  move.w   #$fc0, d1
  087782  add.w    $d2(a4), d1                ; o.acao_a
  087786  move.w   #$80, d2
  08778A  moveq    #$0, d3
  08778C  jsr      $4de0.l                    ; paletas_carrega_faixa
  087792  addi.w   #$1, $d2(a4)               ; o.acao_a
  087798  cmpi.w   #$6, $d2(a4)               ; o.acao_a
  08779E  beq.b    $877a2
  0877A0  rts      
loc_0877A2:
  0877A2  clr.w    $d2(a4)                    ; o.acao_a
  0877A6  btst.b   #$7, $5cf(a5)
  0877AC  bne.b    $877b0
  0877AE  rts      
loc_0877B0:
  0877B0  move.w   #$fc0, d1
  0877B4  move.w   #$80, d2
  0877B8  moveq    #$0, d3
  0877BA  jsr      $4de0.l                    ; paletas_carrega_faixa
  0877C0  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
circuito_acende:   ; $0877C6
  0877C6  move.w   #$50, $18(a4)              ; o.x
  0877CC  move.w   #$9f, $1c(a4)
  0877D2  move.w   #$130, $2c(a4)             ; o.camada
  0877D8  move.w   #$148, $72(a4)             ; o.acao
  0877DE  move.b   #$fe, $3a(a4)
  0877E4  move.l   #$877ee, (a4)              ; -> circuito_acende_0877ee
  0877EA  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
circuito_acende_0877ee:   ; $0877EE
  0877EE  btst.b   #$3, $5cf(a5)
  0877F4  beq.w    $868e4
  0877F8  clr.b    $3a(a4)
  0877FC  move.l   #$87802, (a4)              ; -> circuito_acende_087802
        ; ...
loc_0868E4:
  0868E4  jmp      $600e.w                    ; draw

; ----------------------------------------------------------------------
circuito_acende_087802:   ; $087802
  087802  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  087808  beq.w    $868e0                     ; anima_e_desenha
  08780C  bset.b   #$4, $5cf(a5)
  087812  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
nucleo:   ; $087818
  087818  move.w   #$87, $18(a4)              ; o.x
  08781E  move.w   #$ffc3, $1c(a4)
  087824  move.w   #$13d, $72(a4)             ; o.acao
  08782A  move.l   #$87830, (a4)              ; -> nucleo_087830

; ----------------------------------------------------------------------
nucleo_087830:   ; $087830
  087830  addi.l   #$8000, $1c(a4)
  087838  cmpi.w   #$53, $1c(a4)
  08783E  blt.w    $868e0                     ; anima_e_desenha
  087842  move.w   #$a, $d8(a4)               ; o.acao_d
  087848  move.w   #$6e, $d2(a4)              ; o.acao_a
  08784E  move.l   #$87854, (a4)              ; -> nucleo_087854

; ----------------------------------------------------------------------
nucleo_087854:   ; $087854
  087854  subi.w   #$1, $d2(a4)               ; o.acao_a
  08785A  bpl.w    $868e0                     ; anima_e_desenha
  08785E  move.w   #$1, $d6(a4)               ; o.acao_c
  087864  move.w   #$1, $d4(a4)               ; o.acao_b
  08786A  move.w   #$1, $d2(a4)               ; o.acao_a
  087870  move.w   $d8(a4), d0                ; o.acao_d
  087874  add.w    d0, $1c(a4)
  087878  sub.w    d0, $31d0(a5)
  08787C  sub.w    d0, $32d0(a5)
  087880  move.l   #$87886, (a4)              ; -> nucleo_087886

; ----------------------------------------------------------------------
nucleo_087886:   ; $087886
  087886  subi.w   #$1, $d2(a4)               ; o.acao_a
  08788C  bpl.w    $868e0                     ; anima_e_desenha
  087890  btst.b   #$7, $5cf(a5)
  087896  bne.w    $8797e
  08789A  move.w   #$1, $d2(a4)               ; o.acao_a
  0878A0  move.w   $d8(a4), d0                ; o.acao_d
  0878A4  sub.w    d0, $1c(a4)
  0878A8  add.w    d0, $31d0(a5)
  0878AC  add.w    d0, $32d0(a5)
  0878B0  move.l   #$878b6, (a4)              ; -> nucleo_0878b6
        ; ...
loc_08797E:
  08797E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
nucleo_0878b6:   ; $0878B6
  0878B6  subi.w   #$1, $d2(a4)               ; o.acao_a
  0878BC  bpl.w    $868e0                     ; anima_e_desenha
  0878C0  btst.b   #$7, $5cf(a5)
  0878C6  bne.w    $8797e
  0878CA  subi.w   #$1, $d4(a4)               ; o.acao_b
  0878D0  bpl.b    $8786a
  0878D2  move.w   #$f, $d8(a4)               ; o.acao_d
  0878D8  move.w   #$cd, $72(a4)              ; o.acao
  0878DE  move.w   #$82a, d0
  0878E2  jsr      $7a98.w                    ; play_sound
  0878E6  move.w   #$1, $d4(a4)               ; o.acao_b
  0878EC  move.w   #$1, $d2(a4)               ; o.acao_a
  0878F2  addi.w   #$2, $1c(a4)
  0878F8  subi.w   #$2, $31d0(a5)
  0878FE  subi.w   #$2, $32d0(a5)
  087904  move.l   #$8790a, (a4)              ; -> nucleo_08790a
        ; ...
loc_08797E:
  08797E  jmp      $34a8.l                    ; destroy
        ; ...
loc_08786A:
  08786A  move.w   #$1, $d2(a4)               ; o.acao_a
  087870  move.w   $d8(a4), d0                ; o.acao_d
  087874  add.w    d0, $1c(a4)
  087878  sub.w    d0, $31d0(a5)
  08787C  sub.w    d0, $32d0(a5)
  087880  move.l   #$87886, (a4)              ; -> nucleo_087886

; ----------------------------------------------------------------------
nucleo_08790a:   ; $08790A
  08790A  subi.w   #$1, $d2(a4)               ; o.acao_a
  087910  bpl.w    $868e0                     ; anima_e_desenha
  087914  btst.b   #$7, $5cf(a5)
  08791A  bne.b    $8797e
  08791C  move.w   #$1, $d2(a4)               ; o.acao_a
  087922  subi.w   #$2, $1c(a4)
  087928  addi.w   #$2, $31d0(a5)
  08792E  addi.w   #$2, $32d0(a5)
  087934  move.l   #$8793a, (a4)              ; -> nucleo_08793a
        ; ...
loc_08797E:
  08797E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
nucleo_08793a:   ; $08793A
  08793A  subi.w   #$1, $d2(a4)               ; o.acao_a
  087940  bpl.w    $868e0                     ; anima_e_desenha
  087944  subi.w   #$1, $d4(a4)               ; o.acao_b
  08794A  bpl.b    $878ec
  08794C  move.w   #$64, $d2(a4)              ; o.acao_a
  087952  tst.w    $d6(a4)                    ; o.acao_c
  087956  bne.b    $8795e
  087958  move.w   #$1e, $d2(a4)              ; o.acao_a
loc_08795E:
  08795E  move.l   #$87964, (a4)              ; -> nucleo_087964
        ; ...
loc_0878EC:
  0878EC  move.w   #$1, $d2(a4)               ; o.acao_a
  0878F2  addi.w   #$2, $1c(a4)
  0878F8  subi.w   #$2, $31d0(a5)
  0878FE  subi.w   #$2, $32d0(a5)
  087904  move.l   #$8790a, (a4)              ; -> nucleo_08790a

; ----------------------------------------------------------------------
nucleo_087964:   ; $087964
  087964  btst.b   #$7, $5cf(a5)
  08796A  bne.b    $8797e
  08796C  subi.w   #$1, $d2(a4)               ; o.acao_a
  087972  bpl.w    $868e0                     ; anima_e_desenha
  087976  btst.b   #$7, $5cf(a5)
  08797C  beq.b    $87984
loc_08797E:
  08797E  jmp      $34a8.l                    ; destroy
loc_087984:
  087984  subi.w   #$1, $d6(a4)               ; o.acao_c
  08798A  bpl.w    $87864
  08798E  bset.b   #$6, $5cf(a5)
  087994  move.l   #$8799a, (a4)              ; -> nucleo_08799a
        ; ...
loc_087864:
  087864  move.w   #$1, $d4(a4)               ; o.acao_b
  08786A  move.w   #$1, $d2(a4)               ; o.acao_a
  087870  move.w   $d8(a4), d0                ; o.acao_d
  087874  add.w    d0, $1c(a4)
  087878  sub.w    d0, $31d0(a5)
  08787C  sub.w    d0, $32d0(a5)
  087880  move.l   #$87886, (a4)              ; -> nucleo_087886

; ----------------------------------------------------------------------
nucleo_08799a:   ; $08799A
  08799A  btst.b   #$7, $5cf(a5)
  0879A0  beq.w    $868e0                     ; anima_e_desenha
  0879A4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
camera_circuito:   ; $0879AA
  0879AA  subi.l   #$8000, $31d0(a5)
  0879B2  subi.l   #$8000, $32d0(a5)
  0879BA  cmpi.w   #$ffd0, $32d0(a5)
  0879C0  beq.b    $879c4
  0879C2  rts      
loc_0879C4:
  0879C4  bset.b   #$5, $5cf(a5)
  0879CA  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
liquido:   ; $0879F6
  0879F6  move.w   #$50, $18(a4)              ; o.x
  0879FC  move.w   #$160, $1c(a4)
  087A02  move.w   #$1ee, $72(a4)             ; o.acao
  087A08  move.l   #$87a0e, (a4)              ; -> liquido_087a0e

; ----------------------------------------------------------------------
liquido_087a0e:   ; $087A0E
  087A0E  subi.l   #$a000, $1c(a4)
  087A16  cmpi.w   #$a0, $1c(a4)
  087A1C  bgt.w    $868e0                     ; anima_e_desenha
  087A20  move.l   #$87a2c, (a4)              ; -> liquido_087a2c
  087A26  move.w   #$a0, $1c(a4)

; ----------------------------------------------------------------------
liquido_087a2c:   ; $087A2C
  087A2C  btst.b   #$3, $5ce(a5)
  087A32  beq.w    $868e0                     ; anima_e_desenha
  087A36  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
bolha:   ; $087A3C
  087A3C  move.w   #$120, $2c(a4)             ; o.camada
  087A42  moveq    #$1f, d1
  087A44  jsr      $296a4.l                   ; sorteia_ate
  087A4A  lsl.w    #$1, d0
  087A4C  move.w   d0, $d2(a4)                ; o.acao_a
  087A50  move.l   #$87a56, (a4)              ; -> bolha_087a56

; ----------------------------------------------------------------------
bolha_087a56:   ; $087A56
  087A56  subi.w   #$4, $1c(a4)
  087A5C  subi.w   #$1, $d2(a4)               ; o.acao_a
  087A62  bmi.b    $87a66
  087A64  rts      
loc_087A66:
  087A66  move.l   #$87a6c, (a4)              ; -> bolha_087a6c

; ----------------------------------------------------------------------
bolha_087a6c:   ; $087A6C
  087A6C  moveq    #$0, d6
  087A6E  moveq    #$0, d7
  087A70  move.b   $2e(a4), d6
  087A74  move.b   $2f(a4), d7
  087A78  jsr      $33a8.l                    ; random
  087A7E  btst.b   #$0, d0
  087A82  beq.b    $87aa0
  087A84  addi.w   #$10, d6
  087A88  addi.w   #$10, d7
  087A8C  cmpi.w   #$ff, d6
  087A90  ble.w    $87ab2
  087A94  move.w   #$f8, d6
  087A98  move.w   #$f8, d7
  087A9C  bra.w    $87ab2
loc_087AA0:
  087AA0  subi.w   #$10, d6
  087AA4  subi.w   #$10, d7
  087AA8  tst.w    d6
  087AAA  bpl.w    $87ab2
  087AAE  moveq    #$10, d6
  087AB0  moveq    #$10, d7
loc_087AB2:
  087AB2  move.b   d6, $2e(a4)
  087AB6  move.b   d7, $2f(a4)
  087ABA  subi.w   #$2, $1c(a4)
  087AC0  bpl.w    $868e0                     ; anima_e_desenha
  087AC4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
luz_vermelha:   ; $087AD4
  087AD4  move.w   #$87, $18(a4)              ; o.x
  087ADA  move.w   #$53, $1c(a4)
  087AE0  move.w   #$13d, $72(a4)             ; o.acao
  087AE6  move.l   #$87aec, (a4)              ; -> luz_vermelha_087aec

; ----------------------------------------------------------------------
luz_vermelha_087aec:   ; $087AEC
  087AEC  btst.b   #$1, $5ce(a5)
  087AF2  beq.w    $868e0                     ; anima_e_desenha
  087AF6  move.l   #$87afc, (a4)              ; -> luz_vermelha_087afc

; ----------------------------------------------------------------------
luz_vermelha_087afc:   ; $087AFC
  087AFC  subi.l   #$6000, $1c(a4)
  087B04  cmpi.w   #$4c, $1c(a4)
  087B0A  bgt.w    $868e0                     ; anima_e_desenha
  087B0E  bset.b   #$2, $5ce(a5)
  087B14  move.l   #$87b1a, (a4)              ; -> luz_vermelha_087b1a

; ----------------------------------------------------------------------
luz_vermelha_087b1a:   ; $087B1A
  087B1A  subi.l   #$6000, $1c(a4)
  087B22  cmpi.w   #$14, $1c(a4)
  087B28  bgt.w    $868e0                     ; anima_e_desenha
  087B2C  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
caveiras_sobem:   ; $087B32
  087B32  move.w   #$50, $18(a4)              ; o.x
  087B38  move.w   #$ef, $1c(a4)
  087B3E  move.w   #$120, $2c(a4)             ; o.camada
  087B44  move.w   #$13e, $72(a4)             ; o.acao
  087B4A  move.l   #$87b50, (a4)              ; -> caveiras_sobem_087b50

; ----------------------------------------------------------------------
caveiras_sobem_087b50:   ; $087B50
  087B50  btst.b   #$2, $5ce(a5)
  087B56  beq.w    $868e0                     ; anima_e_desenha
  087B5A  move.l   #$87b60, (a4)              ; -> caveiras_sobem_087b60

; ----------------------------------------------------------------------
caveiras_sobem_087b60:   ; $087B60
  087B60  subi.l   #$8000, $1c(a4)
  087B68  cmpi.w   #$9f, $1c(a4)
  087B6E  bgt.w    $868e0                     ; anima_e_desenha
  087B72  move.l   #$87b7e, (a4)              ; -> caveiras_sobem_087b7e
  087B78  move.w   #$3c, $d2(a4)              ; o.acao_a

; ----------------------------------------------------------------------
caveiras_sobem_087b7e:   ; $087B7E
  087B7E  subi.w   #$1, $d2(a4)               ; o.acao_a
  087B84  bpl.w    $868e0                     ; anima_e_desenha
  087B88  bset.b   #$4, $5ce(a5)
  087B8E  move.l   #$87b98, (a4)              ; -> caveiras_sobem_087b98
  087B94  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
caveiras_sobem_087b98:   ; $087B98
  087B98  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
chiado:   ; $087B9E
  087B9E  move.w   #$827, d0
  087BA2  jsr      $7a98.w                    ; play_sound
  087BA6  move.w   #$b9, $72(a4)              ; o.acao
  087BAC  move.w   #$50, $18(a4)              ; o.x
  087BB2  move.w   #$a0, $1c(a4)
  087BB8  move.l   #$87bbe, (a4)              ; -> chiado_087bbe

; ----------------------------------------------------------------------
chiado_087bbe:   ; $087BBE
  087BBE  btst.b   #$5, $5ce(a5)
  087BC4  beq.w    $868e0                     ; anima_e_desenha
  087BC8  bset.b   #$6, $5ce(a5)
  087BCE  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
chiado_pisca:   ; $087BD4
  087BD4  move.l   #$87be6, (a4)              ; -> chiado_pisca_087be6
  087BDA  lea.l    $87c50(pc), a0
  087BDE  nop      
  087BE0  jmp      $4d50.l                    ; paletas_carrega_lista

; ----------------------------------------------------------------------
chiado_pisca_087be6:   ; $087BE6
  087BE6  move.l   #$87bd4, (a4)              ; -> chiado_pisca
  087BEC  lea.l    $87c56(pc), a0
  087BF0  nop      
  087BF2  jsr      $4d50.l                    ; paletas_carrega_lista
  087BF8  btst.b   #$5, $5ce(a5)
  087BFE  bne.b    $87c02
  087C00  rts      
loc_087C02:
  087C02  move.l   #$87c2e, (a4)              ; -> chiado_pisca_087c2e
  087C08  lea.l    $87c50(pc), a0
  087C0C  nop      
  087C0E  movem.l  a0, -(a7)
  087C12  jsr      $33a8.l                    ; random
  087C18  movem.l  (a7)+, a0
  087C1C  btst.b   #$0, d0
  087C20  bne.b    $87c28
  087C22  lea.l    $87c5c(pc), a0
  087C26  nop      
loc_087C28:
  087C28  jmp      $4d50.l                    ; paletas_carrega_lista

; ----------------------------------------------------------------------
chiado_pisca_087c2e:   ; $087C2E
  087C2E  move.l   #$87bd4, (a4)              ; -> chiado_pisca
  087C34  lea.l    $87c56(pc), a0
  087C38  nop      
  087C3A  jsr      $4d50.l                    ; paletas_carrega_lista
  087C40  btst.b   #$6, $5ce(a5)
  087C46  bne.b    $87c4a
  087C48  rts      
loc_087C4A:
  087C4A  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
chiado_com_trono:   ; $087C62
  087C62  move.w   #$50, $18(a4)              ; o.x
  087C68  move.w   #$9f, $1c(a4)
  087C6E  move.w   #$13f, $72(a4)             ; o.acao
  087C74  move.l   #$87c7a, (a4)              ; -> chiado_com_trono_087c7a

; ----------------------------------------------------------------------
chiado_com_trono_087c7a:   ; $087C7A
  087C7A  btst.b   #$7, $5ce(a5)
  087C80  beq.w    $868e0                     ; anima_e_desenha
  087C84  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
chiado_com_trono_cores:   ; $087C8A
  087C8A  lea.l    $87cca(pc), a0
  087C8E  nop      
  087C90  moveq    #$0, d0
  087C92  move.w   $d2(a4), d0                ; o.acao_a
  087C96  move.b   (a0, d0.w), d0
  087C9A  lea.l    $87d60(pc), a0
  087C9E  nop      
  087CA0  lsl.w    #$2, d0
  087CA2  movea.l  (a0, d0.w), a0
  087CA6  jsr      $4d50.l                    ; paletas_carrega_lista
  087CAC  addi.w   #$1, $d2(a4)               ; o.acao_a
  087CB2  cmpi.w   #$8c, $d2(a4)              ; o.acao_a
  087CB8  bgt.w    $87cbe
  087CBC  rts      
loc_087CBE:
  087CBE  bset.b   #$7, $5ce(a5)
  087CC4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
caveiras:   ; $087D7E
  087D7E  move.w   #$50, $18(a4)              ; o.x
  087D84  move.w   #$9f, $1c(a4)
  087D8A  move.w   #$13e, $72(a4)             ; o.acao
  087D90  move.l   #$87d96, (a4)              ; -> caveiras_087d96

; ----------------------------------------------------------------------
caveiras_087d96:   ; $087D96
  087D96  btst.b   #$1, $5cf(a5)
  087D9C  beq.w    $868e0                     ; anima_e_desenha
  087DA0  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
sangue_enchendo:   ; $087DA6
  087DA6  move.w   #$50, $18(a4)              ; o.x
  087DAC  move.w   #$9f, $1c(a4)
  087DB2  move.w   #$120, $2c(a4)             ; o.camada
  087DB8  move.w   #$140, $72(a4)             ; o.acao
  087DBE  move.l   #$87dc4, (a4)              ; -> sangue_enchendo_087dc4

; ----------------------------------------------------------------------
sangue_enchendo_087dc4:   ; $087DC4
  087DC4  bclr.b   #$7, $7c(a4)               ; o.quadro_flags
  087DCA  beq.w    $868e0                     ; anima_e_desenha
  087DCE  bset.b   #$0, $5cf(a5)
  087DD4  move.l   #$87dda, (a4)              ; -> sangue_enchendo_087dda

; ----------------------------------------------------------------------
sangue_enchendo_087dda:   ; $087DDA
  087DDA  btst.b   #$1, $5cf(a5)
  087DE0  beq.w    $868e0                     ; anima_e_desenha
  087DE4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
caveiras_descem:   ; $087DEA
  087DEA  move.w   #$50, $18(a4)              ; o.x
  087DF0  move.w   #$9f, $1c(a4)
  087DF6  move.w   #$13e, $72(a4)             ; o.acao
  087DFC  move.w   #$40, $d2(a4)              ; o.acao_a
  087E02  move.l   #$87e08, (a4)              ; -> caveiras_descem_087e08

; ----------------------------------------------------------------------
caveiras_descem_087e08:   ; $087E08
  087E08  subi.w   #$1, $d2(a4)               ; o.acao_a
  087E0E  bpl.w    $868e0                     ; anima_e_desenha
  087E12  move.l   #$87e18, (a4)              ; -> caveiras_descem_087e18

; ----------------------------------------------------------------------
caveiras_descem_087e18:   ; $087E18
  087E18  addi.l   #$6000, $1c(a4)
  087E20  cmpi.w   #$cf, $1c(a4)
  087E26  blt.w    $868e0                     ; anima_e_desenha
  087E2A  bset.b   #$2, $5cf(a5)
  087E30  move.l   #$87e36, (a4)              ; -> caveiras_descem_087e36

; ----------------------------------------------------------------------
caveiras_descem_087e36:   ; $087E36
  087E36  btst.b   #$4, $5cf(a5)
  087E3C  beq.w    $868e0                     ; anima_e_desenha
  087E40  move.l   #$87e46, (a4)              ; -> caveiras_descem_087e46

; ----------------------------------------------------------------------
caveiras_descem_087e46:   ; $087E46
  087E46  addi.l   #$8000, $1c(a4)
  087E4E  cmpi.w   #$ef, $1c(a4)
  087E54  blt.w    $868e0                     ; anima_e_desenha
  087E58  move.w   #$ef, $1c(a4)
  087E5E  move.l   #$87e64, (a4)              ; -> caveiras_descem_087e64

; ----------------------------------------------------------------------
caveiras_descem_087e64:   ; $087E64
  087E64  btst.b   #$7, $5cf(a5)
  087E6A  beq.w    $868e0                     ; anima_e_desenha
  087E6E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
sangue_desce:   ; $087E74
  087E74  move.w   #$50, $18(a4)              ; o.x
  087E7A  move.w   #$9f, $1c(a4)
  087E80  move.w   #$141, $72(a4)             ; o.acao
  087E86  move.w   #$140, $2c(a4)             ; o.camada
  087E8C  move.w   #$3c, $d2(a4)              ; o.acao_a
  087E92  move.l   #$87e9c, (a4)              ; -> sangue_desce_087e9c
  087E98  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
sangue_desce_087e9c:   ; $087E9C
  087E9C  subi.w   #$1, $d2(a4)               ; o.acao_a
  087EA2  bpl.w    $868e0                     ; anima_e_desenha
  087EA6  move.w   #$3, $d2(a4)               ; o.acao_a
  087EAC  move.l   #$87eb2, (a4)              ; -> sangue_desce_087eb2

; ----------------------------------------------------------------------
sangue_desce_087eb2:   ; $087EB2
  087EB2  subi.w   #$1, $d2(a4)               ; o.acao_a
  087EB8  bpl.w    $868e0                     ; anima_e_desenha
  087EBC  move.l   #$87ec2, (a4)              ; -> sangue_desce_087ec2

; ----------------------------------------------------------------------
sangue_desce_087ec2:   ; $087EC2
  087EC2  addi.l   #$6000, $1c(a4)
  087ECA  cmpi.w   #$cf, $1c(a4)
  087ED0  blt.w    $868e0                     ; anima_e_desenha
  087ED4  move.l   #$87eda, (a4)              ; -> sangue_desce_087eda

; ----------------------------------------------------------------------
sangue_desce_087eda:   ; $087EDA
  087EDA  btst.b   #$4, $5cf(a5)
  087EE0  beq.w    $868e0                     ; anima_e_desenha
  087EE4  move.l   #$87eea, (a4)              ; -> sangue_desce_087eea

; ----------------------------------------------------------------------
sangue_desce_087eea:   ; $087EEA
  087EEA  addi.l   #$8000, $1c(a4)
  087EF2  cmpi.w   #$ef, $1c(a4)
  087EF8  blt.w    $868e0                     ; anima_e_desenha
  087EFC  move.w   #$ef, $1c(a4)
  087F02  move.l   #$87f08, (a4)              ; -> sangue_desce_087f08

; ----------------------------------------------------------------------
sangue_desce_087f08:   ; $087F08
  087F08  btst.b   #$7, $5cf(a5)
  087F0E  beq.w    $868e0                     ; anima_e_desenha
  087F12  jmp      $34a8.l                    ; destroy
