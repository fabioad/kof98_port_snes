; KOF'98 (68000), rotinas de good. A5 = $108000, A4 = objeto.
; ----------------------------------------------------------------------
good_cria:   ; $01A7BE
  01A7BE  lea.l    $1a7da(pc), a0
  01A7C2  nop      
  01A7C4  move.w   #$5000, d0
  01A7C8  jsr      $3434.l                    ; spawn_object
  01A7CE  move.l   a4, $84(a1)
  01A7D2  move.b   $170(a4), $170(a1)         ; o.cpu
  01A7D8  rts      

; ----------------------------------------------------------------------
good_desenha:   ; $01A7DA
  01A7DA  move.w   #$3, $d4(a4)               ; o.acao_b
  01A7E0  btst.b   #$0, $170(a4)              ; o.cpu
  01A7E6  beq.w    $1a7f0
  01A7EA  move.w   #$20, $d4(a4)              ; o.acao_b
loc_01A7F0:
  01A7F0  move.w   #$8, $d6(a4)               ; o.acao_c
  01A7F6  move.w   $d4(a4), d0                ; o.acao_b
  01A7FA  move.w   $d6(a4), d1                ; o.acao_c
  01A7FE  jsr      $71e8.l                    ; fix_posicao_para_vram
  01A804  lea.l    $1a84a(pc), a0
  01A808  nop      
  01A80A  move.w   #$f00, d0
  01A80E  move.l   #$200000, d1
  01A814  jsr      $70c0.l                    ; fix_escreve_texto
  01A81A  move.w   #$20, $d2(a4)              ; o.acao_a
  01A820  move.l   #$1a826, (a4)              ; -> good_espera_e_apaga

; ----------------------------------------------------------------------
good_espera_e_apaga:   ; $01A826
  01A826  subq.w   #$1, $d2(a4)               ; o.acao_a
  01A82A  bpl.w    $16524
  01A82E  move.w   $d4(a4), d0                ; o.acao_b
  01A832  move.w   $d6(a4), d1                ; o.acao_c
  01A836  move.w   #$4, d2
  01A83A  move.w   #$0, d3
  01A83E  jsr      $71f4.l                    ; fix_apaga_bloco
  01A844  jmp      $34a8.l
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
