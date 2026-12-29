; KOF'98 (68000), rotinas de special_rush. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
special_rush_desenha:   ; $01A8AA
  01A8AA  move.w   #$3, $d4(a4)               ; o.acao_b
  01A8B0  btst.b   #$0, $170(a4)              ; o.cpu
  01A8B6  bne.w    $1a8c0
  01A8BA  move.w   #$17, $d4(a4)              ; o.acao_b
loc_01A8C0:
  01A8C0  move.w   #$e, $d6(a4)               ; o.acao_c
  01A8C6  move.w   $d4(a4), d0                ; o.acao_b
  01A8CA  move.w   $d6(a4), d1                ; o.acao_c
  01A8CE  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A8D4  lea.l    $1a91a(pc), a0
  01A8D8  nop      
  01A8DA  move.w   #$f00, d0
  01A8DE  move.l   #$200000, d1
  01A8E4  jsr      $70c0.l                    ; fix_escreve_texto
  01A8EA  move.w   #$30, $d2(a4)              ; o.acao_a
  01A8F0  move.l   #$1a8f6, (a4)              ; -> special_rush_espera_e_apaga

; ----------------------------------------------------------------------
special_rush_espera_e_apaga:   ; $01A8F6
  01A8F6  subq.w   #$1, $d2(a4)               ; o.acao_a
  01A8FA  bpl.w    $16524
  01A8FE  move.w   $d4(a4), d0                ; o.acao_b
  01A902  move.w   $d6(a4), d1                ; o.acao_c
  01A906  move.w   #$d, d2
  01A90A  move.w   #$0, d3
  01A90E  jsr      $71f4.l                    ; fix_apaga_bloco
  01A914  jmp      $34a8.l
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
loc_016524:
  016524  rts      
