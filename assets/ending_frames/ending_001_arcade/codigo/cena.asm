; Cena do ending após o Omega Rugal (KOF'98)
; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor

; ----------------------------------------------------------------------
diretor_inicio:   ; $087F18
  087F18  ori.b    #$1, $2786(a5)
  087F1E  move.w   #$ef0, d1
  087F22  move.w   #$50, d2
  087F26  moveq    #$1f, d3
  087F28  jsr      $4de0.l                    ; paletas_carrega_faixa
  087F2E  move.w   #$fb0, d1
  087F32  move.w   #$70, d2
  087F36  moveq    #$1f, d3
  087F38  jsr      $4de0.l                    ; paletas_carrega_faixa
  087F3E  jsr      $33d0.l                    ; limpa_objetos
  087F44  jsr      $7026.l                    ; limpa_fix
  087F4A  jsr      $3998.l                    ; limpa_sprites
  087F50  jsr      $7c58.l                    ; desliga_planos
  087F56  jsr      $8a1c2(pc)                 ; prepara_cena
  087F5A  nop      
  087F5C  move.w   #$10, d0
  087F60  jsr      $7a98.w                    ; play_sound
  087F64  move.w   #$2d, d0
  087F68  jsr      $7a98.w                    ; play_sound
  087F6C  move.w   #$fe0, d1
  087F70  moveq    #$0, d2
  087F72  moveq    #$e, d3
  087F74  jsr      $4de0.l                    ; paletas_carrega_faixa
  087F7A  lea.l    $88a9c(pc), a0
  087F7E  nop      
  087F80  bsr.w    $89568                     ; cria_objeto_da_cena
  087F84  lea.l    $f5cd2.l, a2
  087F8A  moveq    #$0, d0
  087F8C  moveq    #$0, d1
  087F8E  moveq    #$10, d2
  087F90  moveq    #$13, d3
  087F92  moveq    #$e, d4
  087F94  move.w   #$5540, d5
  087F98  bsr.w    $89f70                     ; cria_plano_da_cena
  087F9C  move.b   $2851(a5), d0
  087FA0  btst.b   #$0, $27f2(a5)
  087FA6  beq.b    $87fac
  087FA8  move.b   $2862(a5), d0
loc_087FAC:
  087FAC  cmpi.b   #$1, d0
  087FB0  bne.b    $87fb8
  087FB2  move.b   #$1, $5d8(a5)
loc_087FB8:
  087FB8  move.w   #$7fff, $5936(a5)
  087FBE  lea.l    $88c56(pc), a0
  087FC2  nop      
  087FC4  bsr.w    $89568                     ; cria_objeto_da_cena
  087FC8  tst.b    $2848(a5)
  087FCC  bne.b    $87fd8
  087FCE  lea.l    $88f1c(pc), a0
  087FD2  nop      
  087FD4  bsr.w    $89568                     ; cria_objeto_da_cena
loc_087FD8:
  087FD8  lea.l    $5adc.l, a0
  087FDE  move.w   #$e500, d0
  087FE2  jsr      $3434.l                    ; spawn_object
  087FE8  move.l   a4, $84(a1)
  087FEC  move.l   #$88f38, $c2(a1)
  087FF4  move.w   #$4, $d2(a1)
  087FFA  clr.w    $d4(a1)
  087FFE  move.w   #$ffc1, $d6(a1)
  088004  move.w   #$101, $d8(a1)
  08800A  move.l   a1, $88(a4)
  08800E  move.l   #$8801a, $500(a5)  ; -> diretor_abre_do_branco
  088016  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_abre_do_branco:   ; $08801A
  08801A  movea.l  $88(a4), a0
  08801E  cmpi.b   #$ff, $d8(a0)
  088024  bne.w    $88c0e                     ; diretor_testa_pular
  088028  bset.b   #$0, $5cb(a5)
  08802E  move.w   #$82c, d0
  088032  jsr      $7a98.w                    ; play_sound
  088036  lea.l    $88f66(pc), a0
  08803A  nop      
  08803C  bsr.w    $89568                     ; cria_objeto_da_cena
  088040  move.w   #$55, $18(a1)
  088046  move.w   #$20, $1c(a1)
  08804C  move.w   #$143, $72(a1)
  088052  move.w   #$80, $2c(a1)
  088058  move.l   #$1000, $ce(a1)
  088060  lea.l    $88f66(pc), a0
  088064  nop      
  088066  bsr.w    $89568                     ; cria_objeto_da_cena
  08806A  move.w   #$78, $18(a1)
  088070  move.w   #$0, $1c(a1)
  088076  move.w   #$144, $72(a1)
  08807C  move.w   #$140, $2c(a1)
  088082  move.l   #$1000, $ce(a1)
  08808A  lea.l    $88f66(pc), a0
  08808E  nop      
  088090  bsr.w    $89568                     ; cria_objeto_da_cena
  088094  move.w   #$cd, $18(a1)
  08809A  move.w   #$10, $1c(a1)
  0880A0  move.w   #$144, $72(a1)
  0880A6  move.w   #$140, $2c(a1)
  0880AC  move.l   #$1000, $ce(a1)
  0880B4  move.l   #$880bc, $500(a5)  ; -> diretor_espera_rugal_aparecer

; ----------------------------------------------------------------------
diretor_espera_rugal_aparecer:   ; $0880BC
  0880BC  btst.b   #$0, $5ce(a5)
  0880C2  beq.w    $88c0e                     ; diretor_testa_pular
  0880C6  move.w   #$14, $d2(a4)              ; o.acao_a
  0880CC  move.l   #$880d4, $500(a5)  ; -> diretor_pausa_1

; ----------------------------------------------------------------------
diretor_pausa_1:   ; $0880D4
  0880D4  subi.w   #$1, $d2(a4)               ; o.acao_a
  0880DA  bpl.w    $88c0e                     ; diretor_testa_pular
  0880DE  bset.b   #$1, $5ce(a5)
  0880E4  move.w   #$14, $d2(a4)              ; o.acao_a
  0880EA  move.l   #$880f2, $500(a5)  ; -> diretor_destrocos_1

; ----------------------------------------------------------------------
diretor_destrocos_1:   ; $0880F2
  0880F2  subi.w   #$1, $d2(a4)               ; o.acao_a
  0880F8  bpl.w    $88c0e                     ; diretor_testa_pular
  0880FC  move.w   #$82c, d0
  088100  jsr      $7a98.w                    ; play_sound
  088104  lea.l    $88f66(pc), a0
  088108  nop      
  08810A  bsr.w    $89568                     ; cria_objeto_da_cena
  08810E  move.w   #$64, $18(a1)
  088114  move.w   #$0, $1c(a1)
  08811A  move.w   #$144, $72(a1)
  088120  move.w   #$140, $2c(a1)
  088126  move.l   #$2800, $ce(a1)
  08812E  lea.l    $88f66(pc), a0
  088132  nop      
  088134  bsr.w    $89568                     ; cria_objeto_da_cena
  088138  move.w   #$cd, $18(a1)
  08813E  move.w   #$14, $1c(a1)
  088144  move.w   #$178, $72(a1)
  08814A  move.w   #$140, $2c(a1)
  088150  move.l   #$3800, $ce(a1)
  088158  move.l   #$88160, $500(a5)  ; -> diretor_espera_rugal_subir

; ----------------------------------------------------------------------
diretor_espera_rugal_subir:   ; $088160
  088160  btst.b   #$2, $5ce(a5)
  088166  beq.w    $88c0e                     ; diretor_testa_pular
  08816A  move.w   #$3c, $d2(a4)              ; o.acao_a
  088170  move.l   #$88178, $500(a5)  ; -> diretor_destrocos_2

; ----------------------------------------------------------------------
diretor_destrocos_2:   ; $088178
  088178  subi.w   #$1, $d2(a4)               ; o.acao_a
  08817E  bpl.w    $88c0e                     ; diretor_testa_pular
  088182  move.w   #$82c, d0
  088186  jsr      $7a98.w                    ; play_sound
  08818A  lea.l    $88f46(pc), a0
  08818E  nop      
  088190  bsr.w    $89568                     ; cria_objeto_da_cena
  088194  lea.l    $88f8c(pc), a0
  088198  nop      
  08819A  bsr.w    $89568                     ; cria_objeto_da_cena
  08819E  lea.l    $89018(pc), a0
  0881A2  nop      
  0881A4  bsr.w    $89568                     ; cria_objeto_da_cena
  0881A8  lea.l    $88fae(pc), a0
  0881AC  nop      
  0881AE  bsr.w    $89568                     ; cria_objeto_da_cena
  0881B2  lea.l    $88ff4(pc), a0
  0881B6  nop      
  0881B8  bsr.w    $89568                     ; cria_objeto_da_cena
  0881BC  lea.l    $88fd0(pc), a0
  0881C0  nop      
  0881C2  bsr.w    $89568                     ; cria_objeto_da_cena
  0881C6  lea.l    $88a0c(pc), a0
  0881CA  nop      
  0881CC  bsr.w    $89568                     ; cria_objeto_da_cena
  0881D0  move.w   #$a0, $d2(a4)              ; o.acao_a
  0881D6  move.l   #$881dc, (a4)              ; -> diretor_troca_para_close

; ----------------------------------------------------------------------
diretor_troca_para_close:   ; $0881DC
  0881DC  subi.w   #$1, $d2(a4)               ; o.acao_a
  0881E2  bpl.w    $88c0e                     ; diretor_testa_pular
  0881E6  bset.b   #$3, $5ce(a5)
  0881EC  lea.l    $8903c(pc), a0
  0881F0  nop      
  0881F2  bsr.w    $89568                     ; cria_objeto_da_cena
  0881F6  tst.b    $2848(a5)
  0881FA  bne.b    $88206
  0881FC  lea.l    $8907a(pc), a0
  088200  nop      
  088202  bsr.w    $89568                     ; cria_objeto_da_cena
loc_088206:
  088206  lea.l    $5adc.l, a0
  08820C  move.w   #$e500, d0
  088210  jsr      $3434.l                    ; spawn_object
  088216  move.l   a4, $84(a1)
  08821A  move.l   #$889a8, $c2(a1)
  088222  move.w   #$4, $d2(a1)
  088228  clr.w    $d4(a1)
  08822C  move.w   #$ffc1, $d6(a1)
  088232  move.w   #$101, $d8(a1)
  088238  move.l   a1, $88(a4)
  08823C  move.l   #$88246, (a4)              ; -> diretor_close
  088242  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_close:   ; $088246
  088246  movea.l  $88(a4), a0
  08824A  cmpi.b   #$ff, $d8(a0)
  088250  bne.w    $88c0e                     ; diretor_testa_pular
  088254  move.w   #$3c, $d2(a4)              ; o.acao_a
  08825A  move.l   #$88262, $500(a5)  ; -> diretor_mostra_detonador

; ----------------------------------------------------------------------
diretor_mostra_detonador:   ; $088262
  088262  subi.w   #$1, $d2(a4)               ; o.acao_a
  088268  bpl.w    $88c0e                     ; diretor_testa_pular
  08826C  lea.l    $890b8(pc), a0
  088270  nop      
  088272  bsr.w    $89568                     ; cria_objeto_da_cena
  088276  move.l   #$8827c, (a4)              ; -> diretor_espera_detonador

; ----------------------------------------------------------------------
diretor_espera_detonador:   ; $08827C
  08827C  btst.b   #$3, $5ca(a5)
  088282  beq.w    $88c0e                     ; diretor_testa_pular
  088286  lea.l    $89166(pc), a0
  08828A  nop      
  08828C  bsr.w    $89568                     ; cria_objeto_da_cena
  088290  tst.b    $2848(a5)
  088294  bne.b    $882a0
  088296  lea.l    $8918e(pc), a0
  08829A  nop      
  08829C  bsr.w    $89568                     ; cria_objeto_da_cena
loc_0882A0:
  0882A0  move.w   #$23, $d2(a4)              ; o.acao_a
  0882A6  move.l   #$882ae, $500(a5)  ; -> diretor_grito

; ----------------------------------------------------------------------
diretor_grito:   ; $0882AE
  0882AE  subi.w   #$1, $d2(a4)               ; o.acao_a
  0882B4  bpl.w    $88c0e                     ; diretor_testa_pular
  0882B8  bset.b   #$7, $5ca(a5)
  0882BE  move.w   #$3c, $d2(a4)              ; o.acao_a
  0882C4  move.l   #$882cc, $500(a5)  ; -> diretor_aperta

; ----------------------------------------------------------------------
diretor_aperta:   ; $0882CC
  0882CC  subi.w   #$1, $d2(a4)               ; o.acao_a
  0882D2  bpl.w    $88c0e                     ; diretor_testa_pular
  0882D6  lea.l    $eff3a.l, a2
  0882DC  moveq    #$2, d0
  0882DE  moveq    #$0, d1
  0882E0  moveq    #$e0, d2
  0882E2  moveq    #$13, d3
  0882E4  moveq    #$6, d4
  0882E6  move.w   #$a40, d5
  0882EA  bsr.w    $89f70                     ; cria_plano_da_cena
  0882EE  move.b   #$f0, $30(a1)
  0882F4  lea.l    $88a06(pc), a0
  0882F8  nop      
  0882FA  jsr      $4d50.l                    ; paletas_carrega_lista
  088300  move.w   #$1, $d2(a4)               ; o.acao_a
  088306  move.l   #$8830c, (a4)              ; -> diretor_pisca_som

; ----------------------------------------------------------------------
diretor_pisca_som:   ; $08830C
  08830C  subi.w   #$1, $d2(a4)               ; o.acao_a
  088312  bpl.w    $88c0e                     ; diretor_testa_pular
  088316  move.w   #$3, $d4(a4)               ; o.acao_b
  08831C  move.w   #$82e, d0
  088320  jsr      $7a98.w                    ; play_sound
  088324  lea.l    $8738a(pc), a2
  088328  tst.b    $5d8(a5)
  08832C  beq.b    $88332
  08832E  lea.l    $8739c(pc), a2
loc_088332:
  088332  lea.l    $87380(pc), a3
  088336  moveq    #$1, d1
  088338  moveq    #$1, d2
  08833A  bsr.w    $8a350                     ; cria_transicao_de_paletas
  08833E  move.l   a1, $88(a4)
  088342  move.l   #$8834e, $500(a5)  ; -> diretor_pisca_vai
  08834A  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_pisca_vai:   ; $08834E
  08834E  movea.l  $88(a4), a0
  088352  cmpi.b   #$ff, $20(a0)
  088358  bne.w    $88c0e                     ; diretor_testa_pular
  08835C  move.w   #$2, $d2(a4)               ; o.acao_a
  088362  move.l   #$88368, (a4)              ; -> diretor_pisca_segura

; ----------------------------------------------------------------------
diretor_pisca_segura:   ; $088368
  088368  subi.w   #$1, $d2(a4)               ; o.acao_a
  08836E  bpl.w    $88c0e                     ; diretor_testa_pular
  088372  lea.l    $873ae(pc), a2
  088376  lea.l    $873d2(pc), a3
  08837A  tst.b    $5d8(a5)
  08837E  beq.b    $88388
  088380  lea.l    $873c0(pc), a2
  088384  lea.l    $873dc(pc), a3
loc_088388:
  088388  moveq    #$5, d1
  08838A  moveq    #$1, d2
  08838C  bsr.w    $8a350                     ; cria_transicao_de_paletas
  088390  move.l   a1, $88(a4)
  088394  move.l   #$883a0, $500(a5)  ; -> diretor_pisca_volta
  08839C  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_pisca_volta:   ; $0883A0
  0883A0  movea.l  $88(a4), a0
  0883A4  cmpi.b   #$ff, $20(a0)
  0883AA  bne.w    $88c0e                     ; diretor_testa_pular
  0883AE  move.w   #$2, $d2(a4)               ; o.acao_a
  0883B4  move.l   #$883ba, (a4)              ; -> diretor_pisca_repete

; ----------------------------------------------------------------------
diretor_pisca_repete:   ; $0883BA
  0883BA  subi.w   #$1, $d2(a4)               ; o.acao_a
  0883C0  bpl.w    $88c0e                     ; diretor_testa_pular
  0883C4  subi.w   #$1, $d4(a4)               ; o.acao_b
  0883CA  bpl.w    $8831c
  0883CE  move.l   #$883d6, $500(a5)  ; -> diretor_espera_aperto
        ; ...
loc_08831C:
  08831C  move.w   #$82e, d0
  088320  jsr      $7a98.w                    ; play_sound
  088324  lea.l    $8738a(pc), a2
  088328  tst.b    $5d8(a5)
  08832C  beq.b    $88332
  08832E  lea.l    $8739c(pc), a2
loc_088332:
  088332  lea.l    $87380(pc), a3
  088336  moveq    #$1, d1
  088338  moveq    #$1, d2
  08833A  bsr.w    $8a350                     ; cria_transicao_de_paletas
  08833E  move.l   a1, $88(a4)
  088342  move.l   #$8834e, $500(a5)  ; -> diretor_pisca_vai
  08834A  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_espera_aperto:   ; $0883D6
  0883D6  btst.b   #$2, $5ca(a5)
  0883DC  beq.w    $88c0e                     ; diretor_testa_pular
  0883E0  lea.l    $8738a(pc), a0
  0883E4  tst.b    $5d8(a5)
  0883E8  beq.b    $883ee
  0883EA  lea.l    $8739c(pc), a0
loc_0883EE:
  0883EE  jsr      $4d50.l                    ; paletas_carrega_lista
  0883F4  ori.b    #$1, $3344(a5)
  0883FA  move.w   #$1e, $d2(a4)              ; o.acao_a
  088400  move.l   #$88408, $500(a5)  ; -> diretor_riscos_1

; ----------------------------------------------------------------------
diretor_riscos_1:   ; $088408
  088408  subi.w   #$1, $d2(a4)               ; o.acao_a
  08840E  bpl.w    $88c0e                     ; diretor_testa_pular
  088412  bset.b   #$5, $5ce(a5)
  088418  andi.b   #$7f, $3344(a5)
  08841E  lea.l    $891b0(pc), a0
  088422  nop      
  088424  bsr.w    $89568                     ; cria_objeto_da_cena
  088428  lea.l    $891e6(pc), a0
  08842C  nop      
  08842E  bsr.w    $89568                     ; cria_objeto_da_cena
  088432  move.w   #$f, $d2(a4)               ; o.acao_a
  088438  move.l   #$8843e, (a4)              ; -> diretor_cronometro_1

; ----------------------------------------------------------------------
diretor_cronometro_1:   ; $08843E
  08843E  subi.w   #$1, $d2(a4)               ; o.acao_a
  088444  bpl.w    $88c0e                     ; diretor_testa_pular
  088448  move.w   #$2e, d0
  08844C  jsr      $7a98.w                    ; play_sound
  088450  lea.l    $89246(pc), a0
  088454  nop      
  088456  bsr.w    $89568                     ; cria_objeto_da_cena
  08845A  lea.l    $89276(pc), a0
  08845E  nop      
  088460  bsr.w    $89568                     ; cria_objeto_da_cena
  088464  lea.l    $892ca(pc), a0
  088468  nop      
  08846A  bsr.w    $89568                     ; cria_objeto_da_cena
  08846E  move.l   #$88476, $500(a5)  ; -> diretor_corta_para_rugal_longe

; ----------------------------------------------------------------------
diretor_corta_para_rugal_longe:   ; $088476
  088476  btst.b   #$6, $5ce(a5)
  08847C  beq.w    $88c0e                     ; diretor_testa_pular
  088480  lea.l    $893de(pc), a0
  088484  nop      
  088486  bsr.w    $89568                     ; cria_objeto_da_cena
  08848A  tst.b    $2848(a5)
  08848E  bne.b    $8849a
  088490  lea.l    $89494(pc), a0
  088494  nop      
  088496  bsr.w    $89568                     ; cria_objeto_da_cena
loc_08849A:
  08849A  lea.l    $894e0(pc), a0
  08849E  nop      
  0884A0  bsr.w    $89568                     ; cria_objeto_da_cena
  0884A4  lea.l    $eff3a.l, a2
  0884AA  moveq    #$2, d0
  0884AC  moveq    #$0, d1
  0884AE  moveq    #$e0, d2
  0884B0  moveq    #$13, d3
  0884B2  moveq    #$6, d4
  0884B4  move.w   #$a40, d5
  0884B8  bsr.w    $89f70                     ; cria_plano_da_cena
  0884BC  move.b   #$f0, $30(a1)
  0884C2  lea.l    $f5bb2.l, a2
  0884C8  moveq    #$1, d0
  0884CA  moveq    #$b0, d1
  0884CC  moveq    #$88, d2
  0884CE  moveq    #$9, d3
  0884D0  moveq    #$6, d4
  0884D2  move.w   #$4b40, d5
  0884D6  bsr.w    $89f70                     ; cria_plano_da_cena
  0884DA  lea.l    $88a54(pc), a0
  0884DE  nop      
  0884E0  bsr.w    $89568                     ; cria_objeto_da_cena
  0884E4  lea.l    $8899a(pc), a0
  0884E8  nop      
  0884EA  jsr      $4d50.l                    ; paletas_carrega_lista
  0884F0  lea.l    $89438(pc), a0
  0884F4  nop      
  0884F6  bsr.w    $89568                     ; cria_objeto_da_cena
  0884FA  move.w   #$82f, d0
  0884FE  jsr      $7a98.w                    ; play_sound
  088502  move.w   #$4b, $d2(a4)              ; o.acao_a
  088508  move.l   #$88510, $500(a5)  ; -> diretor_som_alarme

; ----------------------------------------------------------------------
diretor_som_alarme:   ; $088510
  088510  subi.w   #$1, $d2(a4)               ; o.acao_a
  088516  bpl.w    $88c0e                     ; diretor_testa_pular
  08851A  move.w   #$7fb, d0
  08851E  jsr      $7a98.w                    ; play_sound
  088522  move.l   #$8852a, $500(a5)  ; -> diretor_espera_camera

; ----------------------------------------------------------------------
diretor_espera_camera:   ; $08852A
  08852A  btst.b   #$5, $5ca(a5)
  088530  beq.w    $88c0e                     ; diretor_testa_pular
  088534  move.w   #$1, $d2(a4)               ; o.acao_a
  08853A  move.l   #$88540, (a4)              ; -> diretor_fim_camera

; ----------------------------------------------------------------------
diretor_fim_camera:   ; $088540
  088540  subi.w   #$1, $d2(a4)               ; o.acao_a
  088546  bpl.w    $88c0e                     ; diretor_testa_pular
  08854A  bset.b   #$6, $5ca(a5)
  088550  move.l   #$88558, $500(a5)  ; -> diretor_espera_sumir

; ----------------------------------------------------------------------
diretor_espera_sumir:   ; $088558
  088558  btst.b   #$0, $5cf(a5)
  08855E  beq.w    $88c0e                     ; diretor_testa_pular
  088562  move.w   #$a, $d2(a4)               ; o.acao_a
  088568  move.l   #$88570, $500(a5)  ; -> diretor_apaga

; ----------------------------------------------------------------------
diretor_apaga:   ; $088570
  088570  subi.w   #$1, $d2(a4)               ; o.acao_a
  088576  bpl.w    $88c0e                     ; diretor_testa_pular
  08857A  ori.b    #$1, $3244(a5)
  088580  ori.b    #$1, $3344(a5)
  088586  clr.w    $5936(a5)
  08858A  move.l   #$88592, $500(a5)  ; -> diretor_escuro

; ----------------------------------------------------------------------
diretor_escuro:   ; $088592
  088592  andi.b   #$7f, $3244(a5)
  088598  andi.b   #$7f, $3344(a5)
  08859E  move.w   #$b4, $d2(a4)              ; o.acao_a
  0885A4  move.l   #$885ac, $500(a5)  ; -> diretor_riscos_2

; ----------------------------------------------------------------------
diretor_riscos_2:   ; $0885AC
  0885AC  subi.w   #$1, $d2(a4)               ; o.acao_a
  0885B2  beq.w    $88c0e                     ; diretor_testa_pular
  0885B6  bclr.b   #$6, $5ce(a5)
  0885BC  lea.l    $891b0(pc), a0
  0885C0  nop      
  0885C2  bsr.w    $89568                     ; cria_objeto_da_cena
  0885C6  lea.l    $891e6(pc), a0
  0885CA  nop      
  0885CC  bsr.w    $89568                     ; cria_objeto_da_cena
  0885D0  move.w   #$56, d0
  0885D4  jsr      $7a98.w                    ; play_sound
  0885D8  lea.l    $892e6(pc), a0
  0885DC  nop      
  0885DE  bsr.w    $89568                     ; cria_objeto_da_cena
  0885E2  lea.l    $89324(pc), a0
  0885E6  nop      
  0885E8  bsr.w    $89568                     ; cria_objeto_da_cena
  0885EC  lea.l    $89382(pc), a0
  0885F0  nop      
  0885F2  bsr.w    $89568                     ; cria_objeto_da_cena
  0885F6  move.l   #$885fe, $500(a5)  ; -> diretor_espera_zerar

; ----------------------------------------------------------------------
diretor_espera_zerar:   ; $0885FE
  0885FE  btst.b   #$3, $5cf(a5)
  088604  beq.w    $88c0e                     ; diretor_testa_pular
  088608  move.w   #$5a, $d2(a4)              ; o.acao_a
  08860E  move.l   #$88616, $500(a5)  ; -> diretor_zerou

; ----------------------------------------------------------------------
diretor_zerou:   ; $088616
  088616  subi.w   #$1, $d2(a4)               ; o.acao_a
  08861C  bpl.w    $88c0e                     ; diretor_testa_pular
  088620  lea.l    $5a74.l, a0
  088626  move.w   #$e500, d0
  08862A  jsr      $3434.l                    ; spawn_object
  088630  move.l   a4, $84(a1)
  088634  move.l   #$889b6, $c2(a1)
  08863C  move.w   #$4, $d2(a1)
  088642  move.w   #$ffc1, $d4(a1)
  088648  clr.w    $d6(a1)
  08864C  move.w   #$101, $d8(a1)
  088652  move.l   a1, $88(a4)
  088656  move.l   #$88660, (a4)              ; -> diretor_branco
  08865C  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_branco:   ; $088660
  088660  movea.l  $88(a4), a0
  088664  cmpi.b   #$ff, $d8(a0)
  08866A  bne.w    $88c0e                     ; diretor_testa_pular
  08866E  bset.b   #$6, $5ce(a5)
  088674  bset.b   #$4, $5cf(a5)
  08867A  lea.l    $eff3a.l, a2
  088680  moveq    #$2, d0
  088682  moveq    #$0, d1
  088684  moveq    #$e0, d2
  088686  moveq    #$13, d3
  088688  moveq    #$6, d4
  08868A  move.w   #$a40, d5
  08868E  bsr.w    $89f70                     ; cria_plano_da_cena
  088692  move.b   #$f0, $30(a1)
  088698  move.w   #$14, $d2(a4)              ; o.acao_a
  08869E  move.l   #$886a6, $500(a5)  ; -> diretor_branco_segura

; ----------------------------------------------------------------------
diretor_branco_segura:   ; $0886A6
  0886A6  subi.w   #$1, $d2(a4)               ; o.acao_a
  0886AC  bpl.w    $88c0e                     ; diretor_testa_pular
  0886B0  lea.l    $5adc.l, a0
  0886B6  move.w   #$e500, d0
  0886BA  jsr      $3434.l                    ; spawn_object
  0886C0  move.l   a4, $84(a1)
  0886C4  move.l   #$889c8, $c2(a1)
  0886CC  move.w   #$1, $d2(a1)
  0886D2  clr.w    $d4(a1)
  0886D6  move.w   #$ffc1, $d6(a1)
  0886DC  move.w   #$101, $d8(a1)
  0886E2  move.l   a1, $88(a4)
  0886E6  move.l   #$886f0, (a4)              ; -> diretor_preto
  0886EC  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_preto:   ; $0886F0
  0886F0  movea.l  $88(a4), a0
  0886F4  cmpi.b   #$ff, $d8(a0)
  0886FA  bne.w    $88c0e                     ; diretor_testa_pular
  0886FE  ori.b    #$1, $3344(a5)
  088704  lea.l    $889ce(pc), a0
  088708  nop      
  08870A  move.w   #$3f, $592e(a5)
  088710  jsr      $4ff4.l                    ; paletas_soma_brilho
  088716  move.w   #$5a, $d2(a4)              ; o.acao_a
  08871C  move.l   #$88724, $500(a5)  ; -> diretor_som_explosao

; ----------------------------------------------------------------------
diretor_som_explosao:   ; $088724
  088724  subi.w   #$1, $d2(a4)               ; o.acao_a
  08872A  bpl.w    $88c0e                     ; diretor_testa_pular
  08872E  move.w   #$830, d0
  088732  jsr      $7a98.w                    ; play_sound
  088736  move.w   #$b4, $d2(a4)              ; o.acao_a
  08873C  move.l   #$88744, $500(a5)  ; -> diretor_nuvens

; ----------------------------------------------------------------------
diretor_nuvens:   ; $088744
  088744  subi.w   #$1, $d2(a4)               ; o.acao_a
  08874A  bpl.w    $88c0e                     ; diretor_testa_pular
  08874E  andi.b   #$7f, $3344(a5)
  088754  lea.l    $88bc8(pc), a0
  088758  nop      
  08875A  bsr.w    $89568                     ; cria_objeto_da_cena
  08875E  lea.l    $5a74.l, a0
  088764  move.w   #$e500, d0
  088768  jsr      $3434.l                    ; spawn_object
  08876E  move.l   a4, $84(a1)
  088772  move.l   #$879ec, $c2(a1)
  08877A  move.w   #$1, $d2(a1)
  088780  clr.w    $d4(a1)
  088784  move.w   #$3f, $d6(a1)
  08878A  move.w   #$101, $d8(a1)
  088790  move.l   a1, $88(a4)
  088794  move.l   #$8879e, (a4)              ; -> diretor_nuvens_musica
  08879A  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_nuvens_musica:   ; $08879E
  08879E  movea.l  $88(a4), a0
  0887A2  cmpi.b   #$ff, $d8(a0)
  0887A8  bne.w    $88c0e                     ; diretor_testa_pular
  0887AC  move.w   #$826, d0
  0887B0  jsr      $7a98.w                    ; play_sound
  0887B4  move.w   #$bc, $d2(a4)              ; o.acao_a
  0887BA  move.l   #$887c2, $500(a5)  ; -> diretor_nuvens_para_branco

; ----------------------------------------------------------------------
diretor_nuvens_para_branco:   ; $0887C2
  0887C2  subi.w   #$1, $d2(a4)               ; o.acao_a
  0887C8  bpl.w    $88c0e                     ; diretor_testa_pular
  0887CC  lea.l    $5a74.l, a0
  0887D2  move.w   #$e500, d0
  0887D6  jsr      $3434.l                    ; spawn_object
  0887DC  move.l   a4, $84(a1)
  0887E0  move.l   #$879ec, $c2(a1)
  0887E8  move.w   #$1, $d2(a1)
  0887EE  move.w   #$ffc1, $d4(a1)
  0887F4  clr.w    $d6(a1)
  0887F8  move.w   #$101, $d8(a1)
  0887FE  move.l   a1, $88(a4)
  088802  move.l   #$8880c, (a4)              ; -> diretor_navio
  088808  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_navio:   ; $08880C
  08880C  movea.l  $88(a4), a0
  088810  cmpi.b   #$ff, $d8(a0)
  088816  bne.w    $88c0e                     ; diretor_testa_pular
  08881A  bset.b   #$5, $5cf(a5)
  088820  lea.l    $88b0c(pc), a0
  088824  nop      
  088826  bsr.w    $89568                     ; cria_objeto_da_cena
  08882A  lea.l    $88b58(pc), a0
  08882E  nop      
  088830  bsr.w    $89568                     ; cria_objeto_da_cena
  088834  move.w   #$10, d0
  088838  jsr      $7a98.w                    ; play_sound
  08883C  movem.l  d0-d1/a0, -(a7)
  088840  move.w   #$2a, d0
  088844  jsr      $7a6e.w                    ; play_music
  088848  movem.l  (a7)+, d0-d1/a0
  08884C  lea.l    $eff3a.l, a2
  088852  moveq    #$2, d0
  088854  moveq    #$0, d1
  088856  moveq    #$e0, d2
  088858  moveq    #$13, d3
  08885A  moveq    #$6, d4
  08885C  move.w   #$a40, d5
  088860  bsr.w    $89f70                     ; cria_plano_da_cena
  088864  move.b   #$f0, $30(a1)
  08886A  lea.l    $5adc.l, a0
  088870  move.w   #$e500, d0
  088874  jsr      $3434.l                    ; spawn_object
  08887A  move.l   a4, $84(a1)
  08887E  move.l   #$889ec, $c2(a1)
  088886  move.w   #$1, $d2(a1)
  08888C  clr.w    $d4(a1)
  088890  move.w   #$ffc1, $d6(a1)
  088896  move.w   #$101, $d8(a1)
  08889C  move.l   a1, $88(a4)
  0888A0  move.l   #$888aa, (a4)              ; -> diretor_navio_aberto
  0888A6  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_navio_aberto:   ; $0888AA
  0888AA  movea.l  $88(a4), a0
  0888AE  cmpi.b   #$ff, $d8(a0)
  0888B4  bne.w    $88c0e                     ; diretor_testa_pular
  0888B8  clr.w    $592e(a5)
  0888BC  lea.l    $889ec(pc), a0
  0888C0  nop      
  0888C2  jsr      $4ff4.l                    ; paletas_soma_brilho
  0888C8  bset.b   #$6, $5cf(a5)
  0888CE  move.w   #$33, $d2(a4)              ; o.acao_a
  0888D4  move.l   #$888da, (a4)              ; -> diretor_navio_desliza

; ----------------------------------------------------------------------
diretor_navio_desliza:   ; $0888DA
  0888DA  subi.w   #$1, $d2(a4)               ; o.acao_a
  0888E0  bpl.w    $88c0e                     ; diretor_testa_pular
  0888E4  bset.b   #$7, $5cf(a5)
  0888EA  move.w   #$831, d0
  0888EE  jsr      $7a98.w                    ; play_sound
  0888F2  move.l   #$888fa, $500(a5)  ; -> diretor_helicoptero

; ----------------------------------------------------------------------
diretor_helicoptero:   ; $0888FA
  0888FA  btst.b   #$0, $5ca(a5)
  088900  beq.w    $88c0e                     ; diretor_testa_pular
  088904  move.w   #$f, $d2(a4)               ; o.acao_a
  08890A  move.l   #$88912, $500(a5)  ; -> diretor_sepia

; ----------------------------------------------------------------------
diretor_sepia:   ; $088912
  088912  subi.w   #$1, $d2(a4)               ; o.acao_a
  088918  bpl.w    $88c0e                     ; diretor_testa_pular
  08891C  lea.l    $889f0(pc), a2
  088920  nop      
  088922  lea.l    $889fe(pc), a3
  088926  nop      
  088928  moveq    #$1, d1
  08892A  moveq    #$2, d2
  08892C  bsr.w    $8a350                     ; cria_transicao_de_paletas
  088930  move.l   a1, $88(a4)
  088934  move.l   #$8893e, (a4)              ; -> diretor_sepia_segura
  08893A  bra.w    $88c0e                     ; diretor_testa_pular

; ----------------------------------------------------------------------
diretor_sepia_segura:   ; $08893E
  08893E  movea.l  $88(a4), a0
  088942  cmpi.b   #$ff, $20(a0)
  088948  bne.w    $88c0e                     ; diretor_testa_pular
  08894C  move.w   #$b4, $d2(a4)              ; o.acao_a
  088952  move.l   #$88958, (a4)              ; -> diretor_fim

; ----------------------------------------------------------------------
diretor_fim:   ; $088958
  088958  subi.w   #$1, $d2(a4)               ; o.acao_a
  08895E  bpl.w    $88c0e                     ; diretor_testa_pular
  088962  move.w   #$8, d0
  088966  jsr      $7a98.w                    ; play_sound
  08896A  ori.b    #$10, $5d0(a5)
  088970  andi.b   #$fd, $278a(a5)
  088976  clr.w    $5936(a5)
  08897A  ori.b    #$4, $278a(a5)
  088980  move.l   #$8958a, $500(a5)  ; -> staff_inicio
  088988  rts      

; ----------------------------------------------------------------------
destroco_mangueira:   ; $088A0C
  088A0C  move.w   #$82, $18(a4)              ; o.x
  088A12  move.w   #$23, $1c(a4)
  088A18  move.w   #$1b7, $72(a4)             ; o.acao
  088A1E  move.w   #$160, $2c(a4)             ; o.camada
  088A24  move.l   #$88a2e, (a4)              ; -> destroco_mangueira_088a2e
  088A2A  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
destroco_mangueira_088a2e:   ; $088A2E
  088A2E  subi.w   #$1, $18(a4)               ; o.x
  088A34  addi.l   #$2400, $54(a4)            ; o.freio_x
  088A3C  move.l   $54(a4), d0                ; o.freio_x
  088A40  add.l    d0, $1c(a4)
  088A44  cmpi.w   #$4c, $18(a4)              ; o.x
  088A4A  bgt.w    $868e0                     ; anima_e_desenha
  088A4E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
alarme_pisca:   ; $088A54
  088A54  lea.l    $8899a(pc), a2
  088A58  lea.l    $889a4(pc), a3
  088A5C  moveq    #$1, d1
  088A5E  moveq    #$1, d2
  088A60  bsr.w    $8a350                     ; cria_transicao_de_paletas
  088A64  move.l   a1, $88(a4)
  088A68  move.l   #$88a70, (a4)              ; -> alarme_pisca_088a70
  088A6E  rts      

; ----------------------------------------------------------------------
alarme_pisca_088a70:   ; $088A70
  088A70  movea.l  $88(a4), a0
  088A74  cmpi.b   #$ff, $20(a0)
  088A7A  beq.b    $88a7e
  088A7C  rts      
loc_088A7E:
  088A7E  btst.b   #$6, $5ca(a5)
  088A84  beq.w    $88a8c
  088A88  jmp      $868e0(pc)                 ; anima_e_desenha
loc_088A8C:
  088A8C  move.l   #$88a94, (a4)              ; -> alarme_pisca_088a94
  088A92  rts      

; ----------------------------------------------------------------------
alarme_pisca_088a94:   ; $088A94
  088A94  move.l   #$88a54, (a4)              ; -> alarme_pisca
  088A9A  rts      

; ----------------------------------------------------------------------
elenco_escreve:   ; $088A9C
  088A9C  move.l   #$88ace, (a4)              ; -> elenco_escreve_088ace
  088AA2  move.w   $d8(a4), d0                ; o.acao_d
  088AA6  move.w   d0, d1
  088AA8  lea.l    $b9dfc.l, a0
  088AAE  lsl.w    #$2, d0
  088AB0  movea.l  (a0, d0.w), a0
  088AB4  lea.l    $b9e24.l, a1
  088ABA  move.b   (a1, d1.w), d1
  088ABE  tst.b    d1
  088AC0  bne.b    $88ac8
  088AC2  jmp      $72d8.l                    ; texto_8x8
loc_088AC8:
  088AC8  jmp      $7438.l                    ; texto_8x16

; ----------------------------------------------------------------------
elenco_escreve_088ace:   ; $088ACE
  088ACE  move.w   #$14f, $d2(a4)             ; o.acao_a
  088AD4  move.l   #$88ada, (a4)              ; -> elenco_escreve_088ada

; ----------------------------------------------------------------------
elenco_escreve_088ada:   ; $088ADA
  088ADA  subi.w   #$1, $d2(a4)               ; o.acao_a
  088AE0  bmi.b    $88ae4
  088AE2  rts      
loc_088AE4:
  088AE4  move.l   #$88a9c, (a4)              ; -> elenco_escreve
  088AEA  addi.w   #$1, $d8(a4)               ; o.acao_d
  088AF0  cmpi.w   #$a, $d8(a4)               ; o.acao_d
  088AF6  blt.b    $88afe
  088AF8  jmp      $34a8.l                    ; destroy
loc_088AFE:
  088AFE  move.w   #$7022, d0
  088B02  moveq    #$27, d2
  088B04  moveq    #$19, d3
  088B06  jmp      $826ae.l                   ; texto_apaga

; ----------------------------------------------------------------------
navio:   ; $088B0C
  088B0C  move.w   #$30, $18(a4)              ; o.x
  088B12  move.w   #$92, $1c(a4)
  088B18  move.w   #$1c8, $72(a4)             ; o.acao
  088B1E  move.l   #$88b24, (a4)              ; -> navio_088b24

; ----------------------------------------------------------------------
navio_088b24:   ; $088B24
  088B24  btst.b   #$6, $5cf(a5)
  088B2A  beq.w    $868e0                     ; anima_e_desenha
  088B2E  move.l   #$88b34, (a4)              ; -> navio_088b34

; ----------------------------------------------------------------------
navio_088b34:   ; $088B34
  088B34  addi.l   #$4000, $18(a4)            ; o.x
  088B3C  addi.l   #$4000, $1c(a4)
  088B44  cmpi.w   #$af, $1c(a4)
  088B4A  blt.w    $868e0                     ; anima_e_desenha
  088B4E  move.l   #$88b54, (a4)              ; -> navio_088b54

; ----------------------------------------------------------------------
navio_088b54:   ; $088B54
  088B54  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
helicoptero:   ; $088B58
  088B58  move.w   #$89, $18(a4)              ; o.x
  088B5E  move.w   #$1f, $1c(a4)
  088B64  move.w   #$170, $72(a4)             ; o.acao
  088B6A  move.w   #$220, $2c(a4)             ; o.camada
  088B70  move.b   #$5c, $3a(a4)
  088B76  move.l   #$88b7c, (a4)              ; -> helicoptero_088b7c

; ----------------------------------------------------------------------
helicoptero_088b7c:   ; $088B7C
  088B7C  btst.b   #$7, $5cf(a5)
  088B82  beq.w    $868e0                     ; anima_e_desenha
  088B86  move.l   #$88b8c, (a4)              ; -> helicoptero_088b8c

; ----------------------------------------------------------------------
helicoptero_088b8c:   ; $088B8C
  088B8C  subi.l   #$1333, $18(a4)            ; o.x
  088B94  addi.l   #$4000, $1c(a4)
  088B9C  cmpi.w   #$6f, $1c(a4)
  088BA2  blt.w    $868e0                     ; anima_e_desenha
  088BA6  move.l   #$88bc4, (a4)              ; -> helicoptero_088bc4
  088BAC  move.w   #$71, $18(a4)              ; o.x
  088BB2  move.w   #$6f, $1c(a4)
  088BB8  bset.b   #$0, $5ca(a5)
  088BBE  move.w   #$171, $72(a4)             ; o.acao

; ----------------------------------------------------------------------
helicoptero_088bc4:   ; $088BC4
  088BC4  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
nuvens:   ; $088BC8
  088BC8  move.w   #$50, $18(a4)              ; o.x
  088BCE  move.w   #$a0, $1c(a4)
  088BD4  move.w   #$1ee, $72(a4)             ; o.acao
  088BDA  move.l   #$88be0, (a4)              ; -> nuvens_088be0

; ----------------------------------------------------------------------
nuvens_088be0:   ; $088BE0
  088BE0  addi.l   #$a000, $1c(a4)
  088BE8  cmpi.w   #$160, $1c(a4)
  088BEE  blt.w    $868e0                     ; anima_e_desenha
  088BF2  move.w   #$160, $1c(a4)
  088BF8  move.l   #$88bfe, (a4)              ; -> nuvens_088bfe

; ----------------------------------------------------------------------
nuvens_088bfe:   ; $088BFE
  088BFE  btst.b   #$5, $5cf(a5)
  088C04  beq.w    $868e0                     ; anima_e_desenha
  088C08  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
diretor_testa_pular:   ; $088C0E
  088C0E  move.b   $5a83(a5), d0
  088C12  btst.b   #$4, d0
  088C16  bne.b    $88c1a
  088C18  rts      
loc_088C1A:
  088C1A  clr.w    $5936(a5)
  088C1E  ori.b    #$1, $3344(a5)
  088C24  move.w   #$5, d0
  088C28  jsr      $7a98.w                    ; play_sound
  088C2C  move.w   #$5, d0
  088C30  jsr      $7a98.w                    ; play_sound
  088C34  move.l   #$8958a, $500(a5)  ; -> staff_inicio
  088C3C  jsr      $33d0.l                    ; limpa_objetos
  088C42  ori.b    #$4, $278a(a5)
  088C48  moveq    #$0, d1
  088C4A  moveq    #$0, d2
  088C4C  moveq    #$f, d3
  088C4E  jsr      $4de0.l                    ; paletas_carrega_faixa
  088C54  rts      

; ----------------------------------------------------------------------
rugal_corpo:   ; $088C56
  088C56  move.w   #$163, $72(a4)             ; o.acao
  088C5C  move.b   $5d8(a5), $30(a4)
  088C62  move.w   #$a0, $18(a4)              ; o.x
  088C68  move.w   #$8f, $1c(a4)
  088C6E  move.l   #$88c74, (a4)              ; -> rugal_corpo_088c74

; ----------------------------------------------------------------------
rugal_corpo_088c74:   ; $088C74
  088C74  btst.b   #$0, $5cb(a5)
  088C7A  beq.w    $868e0                     ; anima_e_desenha
  088C7E  move.w   #$3c, $d2(a4)              ; o.acao_a
  088C84  move.l   #$88c8a, (a4)              ; -> rugal_corpo_088c8a

; ----------------------------------------------------------------------
rugal_corpo_088c8a:   ; $088C8A
  088C8A  subi.w   #$1, $d2(a4)               ; o.acao_a
  088C90  bpl.w    $868e0                     ; anima_e_desenha
  088C94  move.w   #$1, $d4(a4)               ; o.acao_b
  088C9A  move.w   #$2, $d2(a4)               ; o.acao_a
  088CA0  move.l   #$88ca6, (a4)              ; -> rugal_corpo_088ca6

; ----------------------------------------------------------------------
rugal_corpo_088ca6:   ; $088CA6
  088CA6  subi.w   #$1, $d2(a4)               ; o.acao_a
  088CAC  bpl.w    $868e0                     ; anima_e_desenha
  088CB0  move.w   #$2, $d2(a4)               ; o.acao_a
  088CB6  move.l   #$88cbc, (a4)              ; -> rugal_corpo_088cbc

; ----------------------------------------------------------------------
rugal_corpo_088cbc:   ; $088CBC
  088CBC  subi.w   #$1, $d2(a4)               ; o.acao_a
  088CC2  bmi.b    $88cc6
  088CC4  rts      
loc_088CC6:
  088CC6  move.l   #$88d0e, (a4)              ; -> rugal_corpo_088d0e
  088CCC  tst.b    $d8(a4)                    ; o.acao_d
  088CD0  bne.w    $868e0                     ; anima_e_desenha
  088CD4  lea.l    $5adc.l, a0
  088CDA  move.w   #$e500, d0
  088CDE  jsr      $3434.l                    ; spawn_object
  088CE4  move.l   a4, $84(a1)
  088CE8  move.l   #$88f38, $c2(a1)
  088CF0  move.w   #$4, $d2(a1)
  088CF6  clr.w    $d4(a1)
  088CFA  move.w   #$ffc1, $d6(a1)
  088D00  move.w   #$101, $d8(a1)
  088D06  move.l   a1, $88(a4)
  088D0A  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088d0e:   ; $088D0E
  088D0E  tst.b    $d8(a4)                    ; o.acao_d
  088D12  beq.b    $88d22
  088D14  bclr.b   #$1, $5ca(a5)
  088D1A  beq.w    $868e0                     ; anima_e_desenha
  088D1E  bra.w    $88d40                     ; rugal_corpo_088d40
loc_088D22:
  088D22  movea.l  $88(a4), a0
  088D26  cmpi.b   #$ff, $d8(a0)
  088D2C  bne.w    $868e0                     ; anima_e_desenha
  088D30  move.l   #$88d40, (a4)              ; -> rugal_corpo_088d40
  088D36  bset.b   #$1, $5ca(a5)
  088D3C  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088d40:   ; $088D40
  088D40  move.w   #$f, $d2(a4)               ; o.acao_a
  088D46  move.l   #$88d4c, (a4)              ; -> rugal_corpo_088d4c

; ----------------------------------------------------------------------
rugal_corpo_088d4c:   ; $088D4C
  088D4C  subi.w   #$1, $d2(a4)               ; o.acao_a
  088D52  bmi.b    $88d56
  088D54  rts      
loc_088D56:
  088D56  subi.w   #$1, $d4(a4)               ; o.acao_b
  088D5C  bpl.w    $88c9a
  088D60  bset.b   #$0, $5ce(a5)
  088D66  move.l   #$88d6c, (a4)              ; -> rugal_corpo_088d6c
        ; ...
loc_088C9A:
  088C9A  move.w   #$2, $d2(a4)               ; o.acao_a
  088CA0  move.l   #$88ca6, (a4)              ; -> rugal_corpo_088ca6

; ----------------------------------------------------------------------
rugal_corpo_088d6c:   ; $088D6C
  088D6C  btst.b   #$1, $5ce(a5)
  088D72  beq.w    $868e0                     ; anima_e_desenha
  088D76  move.l   #$88d7c, (a4)              ; -> rugal_corpo_088d7c

; ----------------------------------------------------------------------
rugal_corpo_088d7c:   ; $088D7C
  088D7C  addi.l   #$8000, $1c(a4)
  088D84  cmpi.w   #$b4, $1c(a4)
  088D8A  blt.w    $868e0                     ; anima_e_desenha
  088D8E  subi.l   #$8000, $1c(a4)
  088D96  move.w   #$5, $d2(a4)               ; o.acao_a
  088D9C  move.l   #$88da2, (a4)              ; -> rugal_corpo_088da2

; ----------------------------------------------------------------------
rugal_corpo_088da2:   ; $088DA2
  088DA2  addi.l   #$8000, $1c(a4)
  088DAA  subi.w   #$1, $d2(a4)               ; o.acao_a
  088DB0  bmi.b    $88db4
  088DB2  rts      
loc_088DB4:
  088DB4  move.l   #$88dfc, (a4)              ; -> rugal_corpo_088dfc
  088DBA  tst.b    $d8(a4)                    ; o.acao_d
  088DBE  bne.w    $868e0                     ; anima_e_desenha
  088DC2  lea.l    $5adc.l, a0
  088DC8  move.w   #$e500, d0
  088DCC  jsr      $3434.l                    ; spawn_object
  088DD2  move.l   a4, $84(a1)
  088DD6  move.l   #$88f38, $c2(a1)
  088DDE  move.w   #$4, $d2(a1)
  088DE4  clr.w    $d4(a1)
  088DE8  move.w   #$ffc1, $d6(a1)
  088DEE  move.w   #$101, $d8(a1)
  088DF4  move.l   a1, $88(a4)
  088DF8  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088dfc:   ; $088DFC
  088DFC  addi.l   #$8000, $1c(a4)
  088E04  tst.b    $d8(a4)                    ; o.acao_d
  088E08  beq.b    $88e1e
  088E0A  bclr.b   #$1, $5ca(a5)
  088E10  beq.w    $868e0                     ; anima_e_desenha
  088E14  move.l   #$88e42, (a4)              ; -> rugal_corpo_088e42
  088E1A  bra.w    $868e0                     ; anima_e_desenha
loc_088E1E:
  088E1E  movea.l  $88(a4), a0
  088E22  cmpi.b   #$ff, $d8(a0)
  088E28  bne.w    $868e0                     ; anima_e_desenha
  088E2C  move.l   #$88e3c, (a4)              ; -> rugal_corpo_088e3c
  088E32  bset.b   #$1, $5ca(a5)
  088E38  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088e3c:   ; $088E3C
  088E3C  move.l   #$88e42, (a4)              ; -> rugal_corpo_088e42

; ----------------------------------------------------------------------
rugal_corpo_088e42:   ; $088E42
  088E42  addi.l   #$8000, $1c(a4)
  088E4A  cmpi.w   #$df, $1c(a4)
  088E50  blt.w    $868e0                     ; anima_e_desenha
  088E54  move.w   #$df, $1c(a4)
  088E5A  move.w   #$14, $d2(a4)              ; o.acao_a
  088E60  move.l   #$88e66, (a4)              ; -> rugal_corpo_088e66

; ----------------------------------------------------------------------
rugal_corpo_088e66:   ; $088E66
  088E66  subi.w   #$1, $d2(a4)               ; o.acao_a
  088E6C  bpl.w    $868e0                     ; anima_e_desenha
  088E70  move.w   #$3, $d2(a4)               ; o.acao_a
  088E76  move.l   #$88e7c, (a4)              ; -> rugal_corpo_088e7c

; ----------------------------------------------------------------------
rugal_corpo_088e7c:   ; $088E7C
  088E7C  subi.w   #$1, $d2(a4)               ; o.acao_a
  088E82  bmi.b    $88e86
  088E84  rts      
loc_088E86:
  088E86  move.l   #$88ece, (a4)              ; -> rugal_corpo_088ece
  088E8C  tst.b    $d8(a4)                    ; o.acao_d
  088E90  bne.w    $868e0                     ; anima_e_desenha
  088E94  lea.l    $5adc.l, a0
  088E9A  move.w   #$e500, d0
  088E9E  jsr      $3434.l                    ; spawn_object
  088EA4  move.l   a4, $84(a1)
  088EA8  move.l   #$88f38, $c2(a1)
  088EB0  move.w   #$4, $d2(a1)
  088EB6  clr.w    $d4(a1)
  088EBA  move.w   #$ffc1, $d6(a1)
  088EC0  move.w   #$101, $d8(a1)
  088EC6  move.l   a1, $88(a4)
  088ECA  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088ece:   ; $088ECE
  088ECE  tst.b    $d8(a4)                    ; o.acao_d
  088ED2  beq.b    $88ee2
  088ED4  bclr.b   #$1, $5ca(a5)
  088EDA  beq.w    $868e0                     ; anima_e_desenha
  088EDE  bra.w    $88f00                     ; rugal_corpo_088f00
loc_088EE2:
  088EE2  movea.l  $88(a4), a0
  088EE6  cmpi.b   #$ff, $d8(a0)
  088EEC  bne.w    $868e0                     ; anima_e_desenha
  088EF0  move.l   #$88f00, (a4)              ; -> rugal_corpo_088f00
  088EF6  bset.b   #$1, $5ca(a5)
  088EFC  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_corpo_088f00:   ; $088F00
  088F00  bset.b   #$2, $5ce(a5)
  088F06  move.l   #$88f0c, (a4)              ; -> rugal_corpo_088f0c

; ----------------------------------------------------------------------
rugal_corpo_088f0c:   ; $088F0C
  088F0C  btst.b   #$3, $5ce(a5)
  088F12  beq.w    $868e0                     ; anima_e_desenha
  088F16  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
rugal_corpo_sangue:   ; $088F1C
  088F1C  move.w   #$164, $72(a4)             ; o.acao
  088F22  move.w   #$130, $2c(a4)             ; o.camada
  088F28  move.w   #$5100, $8(a4)             ; o.ant
  088F2E  move.b   #$ff, $d8(a4)              ; o.acao_d
  088F34  bra.w    $88c62
        ; ...
loc_088C62:
  088C62  move.w   #$a0, $18(a4)              ; o.x
  088C68  move.w   #$8f, $1c(a4)
  088C6E  move.l   #$88c74, (a4)              ; -> rugal_corpo_088c74

; ----------------------------------------------------------------------
destroco_a:   ; $088F46
  088F46  move.w   #$82, $18(a4)              ; o.x
  088F4C  move.w   #$1e, $1c(a4)
  088F52  move.w   #$143, $72(a4)             ; o.acao
  088F58  move.w   #$140, $2c(a4)             ; o.camada
  088F5E  move.l   #$1800, $ce(a4)

; ----------------------------------------------------------------------
destroco_cai:   ; $088F66
  088F66  move.l   #$88f6c, (a4)              ; -> destroco_cai_088f6c

; ----------------------------------------------------------------------
destroco_cai_088f6c:   ; $088F6C
  088F6C  move.l   $ce(a4), d0
  088F70  add.l    d0, $5c(a4)                ; o.gravidade
  088F74  move.l   $5c(a4), d0                ; o.gravidade
  088F78  add.l    d0, $1c(a4)
  088F7C  cmpi.w   #$fa, $1c(a4)
  088F82  blt.w    $868e0                     ; anima_e_desenha
  088F86  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
destroco_b:   ; $088F8C
  088F8C  move.w   #$9e, $18(a4)              ; o.x
  088F92  move.w   #$ffc4, $1c(a4)
  088F98  move.w   #$144, $72(a4)             ; o.acao
  088F9E  move.w   #$80, $2c(a4)              ; o.camada
  088FA4  move.l   #$1800, $ce(a4)
  088FAC  bra.b    $88f66                     ; destroco_cai

; ----------------------------------------------------------------------
destroco_c:   ; $088FAE
  088FAE  move.w   #$b4, $18(a4)              ; o.x
  088FB4  move.w   #$10, $1c(a4)
  088FBA  move.w   #$145, $72(a4)             ; o.acao
  088FC0  move.w   #$80, $2c(a4)              ; o.camada
  088FC6  move.l   #$1000, $ce(a4)
  088FCE  bra.b    $88f66                     ; destroco_cai

; ----------------------------------------------------------------------
destroco_d:   ; $088FD0
  088FD0  move.w   #$5a, $18(a4)              ; o.x
  088FD6  move.w   #$8, $1c(a4)
  088FDC  move.w   #$178, $72(a4)             ; o.acao
  088FE2  move.w   #$140, $2c(a4)             ; o.camada
  088FE8  move.l   #$1000, $ce(a4)
  088FF0  bra.w    $88f66                     ; destroco_cai

; ----------------------------------------------------------------------
destroco_e:   ; $088FF4
  088FF4  move.w   #$cd, $18(a4)              ; o.x
  088FFA  move.w   #$ffb0, $1c(a4)
  089000  move.w   #$177, $72(a4)             ; o.acao
  089006  move.w   #$140, $2c(a4)             ; o.camada
  08900C  move.l   #$1400, $ce(a4)
  089014  bra.w    $88f66                     ; destroco_cai

; ----------------------------------------------------------------------
destroco_f:   ; $089018
  089018  move.w   #$8c, $18(a4)              ; o.x
  08901E  move.w   #$ffec, $1c(a4)
  089024  move.w   #$176, $72(a4)             ; o.acao
  08902A  move.w   #$140, $2c(a4)             ; o.camada
  089030  move.l   #$1800, $ce(a4)
  089038  bra.w    $88f66                     ; destroco_cai

; ----------------------------------------------------------------------
rugal_close:   ; $08903C
  08903C  move.w   #$50, $18(a4)              ; o.x
  089042  move.w   #$8f, $1c(a4)
  089048  move.w   #$165, $72(a4)             ; o.acao
  08904E  move.b   $5d8(a5), $30(a4)
  089054  move.l   #$8905a, (a4)              ; -> rugal_close_08905a

; ----------------------------------------------------------------------
rugal_close_08905a:   ; $08905A
  08905A  btst.b   #$4, $5ce(a5)
  089060  beq.w    $868e0                     ; anima_e_desenha
  089064  move.l   #$8906a, (a4)              ; -> rugal_close_08906a

; ----------------------------------------------------------------------
rugal_close_08906a:   ; $08906A
  08906A  btst.b   #$5, $5ce(a5)
  089070  beq.w    $868e0                     ; anima_e_desenha
  089074  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
rugal_close_sangue:   ; $08907A
  08907A  move.w   #$50, $18(a4)              ; o.x
  089080  move.w   #$8f, $1c(a4)
  089086  move.w   #$166, $72(a4)             ; o.acao
  08908C  move.w   #$120, $2c(a4)             ; o.camada
  089092  move.l   #$89098, (a4)              ; -> rugal_close_sangue_089098

; ----------------------------------------------------------------------
rugal_close_sangue_089098:   ; $089098
  089098  btst.b   #$4, $5ce(a5)
  08909E  beq.w    $868e0                     ; anima_e_desenha
  0890A2  move.l   #$890a8, (a4)              ; -> rugal_close_sangue_0890a8

; ----------------------------------------------------------------------
rugal_close_sangue_0890a8:   ; $0890A8
  0890A8  btst.b   #$5, $5ce(a5)
  0890AE  beq.w    $868e0                     ; anima_e_desenha
  0890B2  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
detonador:   ; $0890B8
  0890B8  move.b   $5d8(a5), $30(a4)
  0890BE  move.w   #$4f00, $8(a4)             ; o.ant
  0890C4  move.w   #$af, $18(a4)              ; o.x
  0890CA  move.w   #$d7, $1c(a4)
  0890D0  move.w   #$172, $72(a4)             ; o.acao
  0890D6  move.w   #$180, $2c(a4)             ; o.camada
  0890DC  move.w   #$6000, $8(a4)             ; o.ant
  0890E2  move.l   #$890ec, (a4)              ; -> detonador_0890ec
  0890E8  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
detonador_0890ec:   ; $0890EC
  0890EC  subi.w   #$1, $1c(a4)
  0890F2  cmpi.w   #$8f, $1c(a4)
  0890F8  bgt.w    $868e4
  0890FC  move.w   #$1e, $d2(a4)              ; o.acao_a
  089102  move.l   #$89108, (a4)              ; -> detonador_089108
        ; ...
loc_0868E4:
  0868E4  jmp      $600e.w                    ; draw

; ----------------------------------------------------------------------
detonador_089108:   ; $089108
  089108  subi.w   #$1, $d2(a4)               ; o.acao_a
  08910E  bpl.w    $868e4
  089112  bset.b   #$3, $5ca(a5)
  089118  btst.b   #$7, $5ca(a5)
  08911E  beq.w    $868e4
  089122  move.w   #$82d, d0
  089126  jsr      $7a98.w                    ; play_sound
  08912A  move.w   #$3c, $d2(a4)              ; o.acao_a
  089130  move.l   #$89136, (a4)              ; -> detonador_089136
        ; ...
loc_0868E4:
  0868E4  jmp      $600e.w                    ; draw

; ----------------------------------------------------------------------
detonador_089136:   ; $089136
  089136  subi.w   #$1, $d2(a4)               ; o.acao_a
  08913C  bpl.w    $868e0                     ; anima_e_desenha
  089140  bset.b   #$4, $5ce(a5)
  089146  move.l   #$89156, (a4)              ; -> detonador_089156
  08914C  bset.b   #$2, $5ca(a5)
  089152  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
detonador_089156:   ; $089156
  089156  btst.b   #$5, $5ce(a5)
  08915C  beq.w    $868e0                     ; anima_e_desenha
  089160  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
rugal_grito:   ; $089166
  089166  move.b   $5d8(a5), $30(a4)
  08916C  move.w   #$70, $18(a4)              ; o.x
  089172  move.w   #$5f, $1c(a4)
  089178  move.w   #$167, $72(a4)             ; o.acao
  08917E  move.w   #$160, $2c(a4)             ; o.camada
  089184  move.l   #$8905a, (a4)              ; -> rugal_close_08905a
  08918A  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
rugal_grito_sangue:   ; $08918E
  08918E  move.w   #$70, $18(a4)              ; o.x
  089194  move.w   #$5f, $1c(a4)
  08919A  move.w   #$168, $72(a4)             ; o.acao
  0891A0  move.w   #$170, $2c(a4)             ; o.camada
  0891A6  move.l   #$89098, (a4)              ; -> rugal_close_sangue_089098
  0891AC  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
riscos_fundo:   ; $0891B0
  0891B0  move.w   #$90, $2c(a4)              ; o.camada
  0891B6  move.w   #$50, $18(a4)              ; o.x
  0891BC  move.w   #$8f, $1c(a4)
  0891C2  move.w   #$ba, $72(a4)              ; o.acao
  0891C8  move.b   #$7b, $3a(a4)
  0891CE  move.l   #$891d4, (a4)              ; -> riscos_fundo_0891d4

; ----------------------------------------------------------------------
riscos_fundo_0891d4:   ; $0891D4
  0891D4  bclr.b   #$7, $7c(a4)               ; o.quadro_flags
  0891DA  beq.w    $89236                     ; cronometro_desenha
  0891DE  clr.w    $78(a4)                    ; o.acao_ant
  0891E2  bra.w    $89236                     ; cronometro_desenha

; ----------------------------------------------------------------------
riscos_frente:   ; $0891E6
  0891E6  move.w   #$150, $2c(a4)             ; o.camada
  0891EC  move.w   #$50, $18(a4)              ; o.x
  0891F2  move.w   #$8f, $1c(a4)
  0891F8  move.w   #$bb, $72(a4)              ; o.acao
  0891FE  move.b   #$7b, $3a(a4)
  089204  moveq    #$15, d1
  089206  jsr      $296a4.l                   ; sorteia_ate
  08920C  addq.w   #$8, d0
  08920E  move.w   d0, $d2(a4)                ; o.acao_a
  089212  move.l   #$89218, (a4)              ; -> riscos_frente_089218

; ----------------------------------------------------------------------
riscos_frente_089218:   ; $089218
  089218  subi.w   #$1, $d2(a4)               ; o.acao_a
  08921E  bmi.b    $89222
  089220  rts      
loc_089222:
  089222  move.l   #$8922e, (a4)              ; -> riscos_frente_08922e
  089228  move.w   #$6, $d2(a4)               ; o.acao_a

; ----------------------------------------------------------------------
riscos_frente_08922e:   ; $08922E
  08922E  subi.b   #$1, $d2(a4)               ; o.acao_a
  089234  bmi.b    $89204
        ; ...
loc_089204:
  089204  moveq    #$15, d1
  089206  jsr      $296a4.l                   ; sorteia_ate
  08920C  addq.w   #$8, d0
  08920E  move.w   d0, $d2(a4)                ; o.acao_a
  089212  move.l   #$89218, (a4)              ; -> riscos_frente_089218

; ----------------------------------------------------------------------
cronometro_desenha:   ; $089236
  089236  btst.b   #$6, $5ce(a5)
  08923C  beq.w    $868e0                     ; anima_e_desenha
  089240  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cronometro_1_minutos:   ; $089246
  089246  move.w   #$93, $18(a4)              ; o.x
  08924C  move.w   #$8e, $1c(a4)
  089252  move.w   #$169, $72(a4)             ; o.acao
  089258  move.l   #$8925e, (a4)              ; -> cronometro_1_minutos_08925e

; ----------------------------------------------------------------------
cronometro_1_minutos_08925e:   ; $08925E
  08925E  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  089264  beq.w    $868e0                     ; anima_e_desenha
  089268  bset.b   #$1, $5cf(a5)
  08926E  move.l   #$89274, (a4)              ; -> cronometro_1_minutos_089274

; ----------------------------------------------------------------------
cronometro_1_minutos_089274:   ; $089274
  089274  bra.b    $89236                     ; cronometro_desenha

; ----------------------------------------------------------------------
cronometro_1_decimos:   ; $089276
  089276  move.w   #$d7, $18(a4)              ; o.x
  08927C  move.w   #$16b, $72(a4)             ; o.acao
  089282  move.w   #$8a, $1c(a4)
  089288  move.l   #$8928e, (a4)              ; -> cronometro_1_decimos_08928e

; ----------------------------------------------------------------------
cronometro_1_decimos_08928e:   ; $08928E
  08928E  btst.b   #$1, $5cf(a5)
  089294  bne.b    $892a8
  089296  bclr.b   #$7, $7c(a4)               ; o.quadro_flags
  08929C  beq.w    $868e0                     ; anima_e_desenha
  0892A0  clr.w    $78(a4)                    ; o.acao_ant
  0892A4  bra.w    $868e0                     ; anima_e_desenha
loc_0892A8:
  0892A8  move.w   #$19, $d2(a4)              ; o.acao_a
  0892AE  move.l   #$892b4, (a4)              ; -> cronometro_1_decimos_0892b4

; ----------------------------------------------------------------------
cronometro_1_decimos_0892b4:   ; $0892B4
  0892B4  subi.w   #$1, $d2(a4)               ; o.acao_a
  0892BA  beq.w    $868e0                     ; anima_e_desenha
  0892BE  bset.b   #$6, $5ce(a5)
  0892C4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cronometro_1_centesimos:   ; $0892CA
  0892CA  move.w   #$e3, $18(a4)              ; o.x
  0892D0  move.w   #$16c, $72(a4)             ; o.acao
  0892D6  move.w   #$8a, $1c(a4)
  0892DC  move.l   #$892e2, (a4)              ; -> cronometro_1_centesimos_0892e2

; ----------------------------------------------------------------------
cronometro_1_centesimos_0892e2:   ; $0892E2
  0892E2  bra.w    $89236                     ; cronometro_desenha

; ----------------------------------------------------------------------
cronometro_2_minutos:   ; $0892E6
  0892E6  move.w   #$93, $18(a4)              ; o.x
  0892EC  move.w   #$8e, $1c(a4)
  0892F2  move.w   #$16a, $72(a4)             ; o.acao
  0892F8  move.l   #$892fe, (a4)              ; -> cronometro_2_minutos_0892fe

; ----------------------------------------------------------------------
cronometro_2_minutos_0892fe:   ; $0892FE
  0892FE  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  089304  beq.w    $868e0                     ; anima_e_desenha
  089308  bset.b   #$2, $5cf(a5)
  08930E  move.l   #$89314, (a4)              ; -> cronometro_2_minutos_089314

; ----------------------------------------------------------------------
cronometro_2_minutos_089314:   ; $089314
  089314  btst.b   #$4, $5cf(a5)
  08931A  beq.w    $868e0                     ; anima_e_desenha
  08931E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cronometro_2_decimos:   ; $089324
  089324  move.w   #$d7, $18(a4)              ; o.x
  08932A  move.w   #$16b, $72(a4)             ; o.acao
  089330  move.w   #$8a, $1c(a4)
  089336  move.l   #$8933c, (a4)              ; -> cronometro_2_decimos_08933c

; ----------------------------------------------------------------------
cronometro_2_decimos_08933c:   ; $08933C
  08933C  btst.b   #$2, $5cf(a5)
  089342  bne.b    $89356
  089344  bclr.b   #$7, $7c(a4)               ; o.quadro_flags
  08934A  beq.w    $868e0                     ; anima_e_desenha
  08934E  clr.w    $78(a4)                    ; o.acao_ant
  089352  bra.w    $868e0                     ; anima_e_desenha
loc_089356:
  089356  move.l   #$8935c, (a4)              ; -> cronometro_2_decimos_08935c

; ----------------------------------------------------------------------
cronometro_2_decimos_08935c:   ; $08935C
  08935C  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  089362  beq.w    $868e0                     ; anima_e_desenha
  089366  bset.b   #$3, $5cf(a5)
  08936C  move.l   #$89372, (a4)              ; -> cronometro_2_decimos_089372

; ----------------------------------------------------------------------
cronometro_2_decimos_089372:   ; $089372
  089372  btst.b   #$4, $5cf(a5)
  089378  beq.w    $868e0                     ; anima_e_desenha
  08937C  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cronometro_2_centesimos:   ; $089382
  089382  move.w   #$e3, $18(a4)              ; o.x
  089388  move.w   #$16c, $72(a4)             ; o.acao
  08938E  move.w   #$8a, $1c(a4)
  089394  move.l   #$8939a, (a4)              ; -> cronometro_2_centesimos_08939a

; ----------------------------------------------------------------------
cronometro_2_centesimos_08939a:   ; $08939A
  08939A  btst.b   #$3, $5cf(a5)
  0893A0  beq.w    $868e0                     ; anima_e_desenha
  0893A4  move.w   #$16b, $72(a4)             ; o.acao
  0893AA  move.w   #$e0, $18(a4)              ; o.x
  0893B0  move.l   #$893b6, (a4)              ; -> cronometro_2_centesimos_0893b6

; ----------------------------------------------------------------------
cronometro_2_centesimos_0893b6:   ; $0893B6
  0893B6  btst.b   #$7, $7c(a4)               ; o.quadro_flags
  0893BC  beq.w    $868e0                     ; anima_e_desenha
  0893C0  move.w   #$10, d0
  0893C4  jsr      $7a98.w                    ; play_sound
  0893C8  move.l   #$893ce, (a4)              ; -> cronometro_2_centesimos_0893ce

; ----------------------------------------------------------------------
cronometro_2_centesimos_0893ce:   ; $0893CE
  0893CE  btst.b   #$4, $5cf(a5)
  0893D4  beq.w    $868e0                     ; anima_e_desenha
  0893D8  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
rugal_longe:   ; $0893DE
  0893DE  move.w   #$99, $18(a4)              ; o.x
  0893E4  move.w   #$67, $1c(a4)
  0893EA  move.w   #$16d, $72(a4)             ; o.acao
  0893F0  move.w   #$110, $2c(a4)             ; o.camada
  0893F6  move.b   $5d8(a5), $30(a4)
  0893FC  move.l   #$89402, (a4)              ; -> rugal_longe_089402

; ----------------------------------------------------------------------
rugal_longe_089402:   ; $089402
  089402  btst.b   #$4, $5ca(a5)
  089408  beq.w    $868e0                     ; anima_e_desenha
  08940C  move.l   #$89412, (a4)              ; -> rugal_longe_089412

; ----------------------------------------------------------------------
rugal_longe_089412:   ; $089412
  089412  addi.l   #$3000, $1c(a4)
  08941A  btst.b   #$6, $5ca(a5)
  089420  bne.b    $8942c
  089422  cmpi.w   #$b7, $1c(a4)
  089428  ble.w    $868e0                     ; anima_e_desenha
loc_08942C:
  08942C  bset.b   #$0, $5cf(a5)
  089432  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
camera_treme_e_sobe:   ; $089438
  089438  move.w   #$8, $d2(a4)               ; o.acao_a
  08943E  move.l   #$89444, (a4)              ; -> camera_treme_e_sobe_089444

; ----------------------------------------------------------------------
camera_treme_e_sobe_089444:   ; $089444
  089444  addi.w   #$2, $31d0(a5)
  08944A  subi.w   #$1, $d2(a4)               ; o.acao_a
  089450  bmi.b    $89454
  089452  rts      
loc_089454:
  089454  move.w   #$a, $d2(a4)               ; o.acao_a
  08945A  move.l   #$89460, (a4)              ; -> camera_treme_e_sobe_089460

; ----------------------------------------------------------------------
camera_treme_e_sobe_089460:   ; $089460
  089460  subi.w   #$1, $d2(a4)               ; o.acao_a
  089466  bmi.b    $8946a
  089468  rts      
loc_08946A:
  08946A  bset.b   #$4, $5ca(a5)
  089470  move.l   #$89476, (a4)              ; -> camera_treme_e_sobe_089476

; ----------------------------------------------------------------------
camera_treme_e_sobe_089476:   ; $089476
  089476  addi.l   #$3000, $31d0(a5)
  08947E  cmpi.w   #$ffd0, $31d0(a5)
  089484  beq.b    $89488
  089486  rts      
loc_089488:
  089488  bset.b   #$5, $5ca(a5)
  08948E  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
rugal_longe_sangue:   ; $089494
  089494  move.w   #$99, $18(a4)              ; o.x
  08949A  move.w   #$67, $1c(a4)
  0894A0  move.w   #$16e, $72(a4)             ; o.acao
  0894A6  move.w   #$120, $2c(a4)             ; o.camada
  0894AC  move.l   #$894b2, (a4)              ; -> rugal_longe_sangue_0894b2

; ----------------------------------------------------------------------
rugal_longe_sangue_0894b2:   ; $0894B2
  0894B2  btst.b   #$4, $5ca(a5)
  0894B8  beq.w    $868e0                     ; anima_e_desenha
  0894BC  move.l   #$894c2, (a4)              ; -> rugal_longe_sangue_0894c2

; ----------------------------------------------------------------------
rugal_longe_sangue_0894c2:   ; $0894C2
  0894C2  btst.b   #$6, $5ca(a5)
  0894C8  bne.b    $894da
  0894CA  addi.w   #$3000, $1c(a4)
  0894D0  cmpi.w   #$b7, $1c(a4)
  0894D6  ble.w    $868e0                     ; anima_e_desenha
loc_0894DA:
  0894DA  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
cenario_vermelho_treme:   ; $0894E0
  0894E0  move.w   #$50, $18(a4)              ; o.x
  0894E6  move.w   #$6b, $1c(a4)
  0894EC  move.w   #$16f, $72(a4)             ; o.acao
  0894F2  move.l   #$894f8, (a4)              ; -> cenario_vermelho_treme_0894f8

; ----------------------------------------------------------------------
cenario_vermelho_treme_0894f8:   ; $0894F8
  0894F8  addi.w   #$18, $1c(a4)
  0894FE  move.l   #$89508, (a4)              ; -> cenario_vermelho_treme_089508
  089504  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089508:   ; $089508
  089508  subi.w   #$18, $1c(a4)
  08950E  move.l   #$89518, (a4)              ; -> cenario_vermelho_treme_089518
  089514  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089518:   ; $089518
  089518  addi.w   #$c, $1c(a4)
  08951E  move.l   #$89528, (a4)              ; -> cenario_vermelho_treme_089528
  089524  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089528:   ; $089528
  089528  subi.w   #$c, $1c(a4)
  08952E  move.l   #$89538, (a4)              ; -> cenario_vermelho_treme_089538
  089534  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089538:   ; $089538
  089538  addi.w   #$18, $1c(a4)
  08953E  move.l   #$89548, (a4)              ; -> cenario_vermelho_treme_089548
  089544  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089548:   ; $089548
  089548  subi.w   #$18, $1c(a4)
  08954E  move.l   #$89558, (a4)              ; -> cenario_vermelho_treme_089558
  089554  bra.w    $868e0                     ; anima_e_desenha

; ----------------------------------------------------------------------
cenario_vermelho_treme_089558:   ; $089558
  089558  btst.b   #$5, $5ca(a5)
  08955E  beq.w    $868e0                     ; anima_e_desenha
  089562  jmp      $34a8.l                    ; destroy
