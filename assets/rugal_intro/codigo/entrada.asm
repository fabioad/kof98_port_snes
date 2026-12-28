; Cena antes da luta contra o Omega Rugal (KOF'98)
; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor

; ----------------------------------------------------------------------
entrada_espera_escurecer:   ; $02B5AE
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
  02B5DC  move.l   #$2b5e4, $500(a5)  ; -> entrada_decide

; ----------------------------------------------------------------------
entrada_decide:   ; $02B5E4
  02B5E4  bsr.w    $2da20                     ; conta_vencidos
  02B5E8  cmpi.b   #$6, d0
  02B5EC  bne.b    $2b616
  02B5EE  cmpi.b   #$3, $27f2(a5)
  02B5F4  bge.b    $2b616
  02B5F6  cmpi.b   #$2, $2849(a5)
  02B5FC  bge.b    $2b616
  02B5FE  bset.b   #$5, $6be6(a5)
  02B604  bne.b    $2b616
  02B606  ori.b    #$1, $2786(a5)
  02B60C  move.l   #$868e8, $500(a5)  ; -> diretor_inicio
  02B614  rts      
loc_02B616:
  02B616  move.w   #$1, $5b9a(a5)
  02B61C  move.w   #$0, $5b9c(a5)
  02B622  move.w   #$1, $5b9e(a5)
  02B628  move.w   #$1b, $5ba0(a5)
  02B62E  ori.b    #$a, $2788(a5)
  02B634  move.l   #$2b63c, $500(a5)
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
  02B6D0  bsr.w    $2cbbe                     ; motor_02cbbe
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
conta_vencidos:   ; $02DA20
  02DA20  moveq    #$1f, d7
  02DA22  move.l   $2796(a5), d1
  02DA26  moveq    #$0, d0
  02DA28  bclr.b   #$c, d1
loc_02DA2C:
  02DA2C  btst.l   d7, d1
  02DA2E  beq.b    $2da32
  02DA30  addq.w   #$1, d0
loc_02DA32:
  02DA32  dbra     d7, $2da2c
  02DA36  rts      
