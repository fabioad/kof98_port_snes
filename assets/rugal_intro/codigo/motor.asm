; Cena antes da luta contra o Omega Rugal (KOF'98)
; A4 = objeto, A5 = $108000 (estado global); $500(a5) = rotina do diretor

; ----------------------------------------------------------------------
random:   ; $0033A8
  0033A8  add.w    $3c0006.l, d0
  0033AE  lsr.w    #$3, d0
  0033B0  add.w    -$7f70(a5), d0
  0033B4  add.w    -$7f72(a5), d0
  0033B8  addq.w   #$1, -$7f70(a5)
  0033BC  lea.l    $c04200.l, a0
  0033C2  andi.l   #$ff, d0
  0033C8  move.b   (a0, d0.w), d0
  0033CC  rts      

; ----------------------------------------------------------------------
limpa_objetos:   ; $0033D0
  0033D0  lea.l    $100100.l, a0
  0033D6  move.l   #$33ce, (a0)
  0033DC  move.l   #$100300, d0
  0033E2  move.w   d0, $4(a0)
  0033E6  move.w   #$ffff, $6(a0)
  0033EC  move.l   #$33ce, $200(a0)
  0033F4  move.w   #$ffff, $204(a0)
  0033FA  move.l   #$100100, d0
  003400  move.w   d0, $206(a0)
  003404  move.w   #$ffff, $208(a0)
  00340A  lea.l    $2700(a5), a0
  00340E  move.l   #$107f00, d0
  003414  move.w   #$3d, d1
loc_003418:
  003418  move.w   d0, (a0)+
  00341A  subi.w   #$200, d0
  00341E  dbra     d1, $3418
  003422  move.w   #$7a, $2780(a5)
  003428  andi.b   #$80, $278c(a5)
  00342E  clr.b    $278d(a5)
  003432  rts      

; ----------------------------------------------------------------------
spawn_object:   ; $003434
  003434  move.w   $2780(a5), d7
  003438  bmi.w    $3496
  00343C  subq.w   #$2, $2780(a5)
  003440  lea.l    $2700(a5), a1
  003444  movea.w  (a1, d7.w), a1
  003448  adda.l   #$100000, a1
  00344E  move.l   a0, (a1)
  003450  move.w   d0, $8(a1)
  003454  lea.l    -$7f00(a5), a0
  003458  move.l   a0, d7
loc_00345A:
  00345A  move.w   $4(a0), d7
  00345E  movea.l  d7, a0
  003460  cmp.w    $8(a0), d0
  003464  bcc.b    $345a
  003466  move.w   a0, $4(a1)
  00346A  move.w   $6(a0), $6(a1)
  003470  move.w   $6(a0), d7
  003474  move.w   a1, $6(a0)
  003478  movea.l  d7, a0
  00347A  move.w   a1, $4(a0)
  00347E  lea.l    $10(a1), a0
  003482  move.w   #$1e, d0
  003486  moveq    #$0, d7
loc_003488:
  003488  move.l   d7, (a0)+
  00348A  move.l   d7, (a0)+
  00348C  move.l   d7, (a0)+
  00348E  move.l   d7, (a0)+
  003490  dbra     d0, $3488
  003494  rts      
loc_003496:
  003496  lea.l    $a9642.l, a0
  00349C  jsr      $72d8.w                    ; texto_8x8
loc_0034A0:
  0034A0  bra.w    $34a0

; ----------------------------------------------------------------------
destroy:   ; $0034A8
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
limpa_sprites:   ; $003998
  003998  move.w   #$8200, d2
  00399C  move.w   #$17b, d0
  0039A0  move.w   #$0, d1
  0039A4  bsr.w    $39d4                      ; motor_0039d4
  0039A8  move.w   #$40, d2
  0039AC  move.w   #$5eff, d0
  0039B0  move.w   #$0, d1
  0039B4  bsr.w    $39d4                      ; motor_0039d4
  0039B8  move.w   #$8000, d2
  0039BC  move.w   #$17b, d0
  0039C0  move.w   #$fff, d1
  0039C4  bsr.w    $39d4                      ; motor_0039d4
  0039C8  move.l   #$8400c800, $3c0000.l
  0039D2  rts      

; ----------------------------------------------------------------------
paletas_carrega_lista:   ; $004D50
  004D50  movea.l  $5926(a5), a2
loc_004D54:
  004D54  moveq    #$0, d0
  004D56  move.w   (a0)+, d0
  004D58  bmi.b    $4d46
  004D5A  move.w   (a0)+, (a2)
  004D5C  andi.w   #$ff, (a2)+
  004D60  lea.l    $2d77f0.l, a1
  004D66  lsl.l    #$5, d0
  004D68  adda.l   d0, a1
  004D6A  addq.l   #$2, a1
  004D6C  move.w   (a1)+, (a2)+
  004D6E  move.l   (a1)+, (a2)+
  004D70  move.l   (a1)+, (a2)+
  004D72  move.l   (a1)+, (a2)+
  004D74  move.l   (a1)+, (a2)+
  004D76  move.l   (a1)+, (a2)+
  004D78  move.l   (a1)+, (a2)+
  004D7A  move.l   (a1)+, (a2)+
  004D7C  bra.b    $4d54
        ; ...
loc_004D46:
  004D46  move.w   #$ffff, (a2)
  004D4A  move.l   a2, $5926(a5)
  004D4E  rts      

; ----------------------------------------------------------------------
paletas_carrega_faixa:   ; $004DE0
  004DE0  movea.l  $5926(a5), a2
  004DE4  moveq    #$0, d0
  004DE6  move.w   d1, d0
  004DE8  lea.l    $2d77f0.l, a3
  004DEE  lsl.l    #$5, d0
  004DF0  adda.l   d0, a3
loc_004DF2:
  004DF2  andi.w   #$ff, d2
  004DF6  move.w   d2, (a2)+
  004DF8  addq.w   #$1, d2
  004DFA  addq.l   #$2, a3
  004DFC  move.w   (a3)+, (a2)+
  004DFE  move.l   (a3)+, (a2)+
  004E00  move.l   (a3)+, (a2)+
  004E02  move.l   (a3)+, (a2)+
  004E04  move.l   (a3)+, (a2)+
  004E06  move.l   (a3)+, (a2)+
  004E08  move.l   (a3)+, (a2)+
  004E0A  move.l   (a3)+, (a2)+
  004E0C  dbra     d3, $4df2
  004E10  bra.w    $4d46
        ; ...
loc_004D46:
  004D46  move.w   #$ffff, (a2)
  004D4A  move.l   a2, $5926(a5)
  004D4E  rts      

; ----------------------------------------------------------------------
paletas_soma_brilho:   ; $004FF4
  004FF4  move.w   $592e(a5), d0
  004FF8  asr.w    #$1, d0
  004FFA  movea.l  $5926(a5), a1
loc_004FFE:
  004FFE  moveq    #$0, d1
  005000  move.w   (a0)+, d1
  005002  bmi.w    $505e
  005006  lea.l    $2d77f0.l, a2
  00500C  lsl.l    #$5, d1
  00500E  adda.l   d1, a2
  005010  tst.w    (a2)+
  005012  move.w   (a0)+, (a1)
  005014  andi.w   #$ff, (a1)+
  005018  moveq    #$e, d6
loc_00501A:
  00501A  move.b   (a2), d4
  00501C  move.w   (a2)+, d3
  00501E  bsr.w    $5068                      ; cor_para_rgb
  005022  sub.w    d0, d2
  005024  bpl.b    $502a
  005026  moveq    #$0, d2
  005028  bra.b    $5032
loc_00502A:
  00502A  cmpi.w   #$1f, d2
  00502E  bls.b    $5032
  005030  moveq    #$1f, d2
loc_005032:
  005032  sub.w    d0, d3
  005034  bpl.b    $503a
  005036  moveq    #$0, d3
  005038  bra.b    $5042
loc_00503A:
  00503A  cmpi.w   #$1f, d3
  00503E  bls.b    $5042
  005040  moveq    #$1f, d3
loc_005042:
  005042  sub.w    d0, d4
  005044  bpl.b    $504a
  005046  moveq    #$0, d4
  005048  bra.b    $5052
loc_00504A:
  00504A  cmpi.w   #$1f, d4
  00504E  bls.b    $5052
  005050  moveq    #$1f, d4
loc_005052:
  005052  bsr.w    $50f6                      ; motor_0050f6
  005056  move.w   d1, (a1)+
  005058  dbra     d6, $501a
  00505C  bra.b    $4ffe
loc_00505E:
  00505E  move.w   #$ffff, (a1)
  005062  move.l   a1, $5926(a5)
  005066  rts      

; ----------------------------------------------------------------------
cor_para_rgb:   ; $005068
  005068  move.b   d4, d7
  00506A  move.b   d3, d2
  00506C  andi.w   #$f, d2
  005070  roxl.b   #$4, d7
  005072  roxl.b   #$1, d2
  005074  lsr.b    #$3, d3
  005076  andi.w   #$1e, d3
  00507A  move.w   d7, d5
  00507C  andi.w   #$1, d5
  005080  or.w     d5, d3
  005082  roxr.b   #$2, d7
  005084  roxl.b   #$1, d4
  005086  andi.w   #$1f, d4
  00508A  rts      

; ----------------------------------------------------------------------
paletas_transicao_prepara:   ; $005714
  005714  movea.l  $a(a4), a0
  005718  movea.l  $e(a4), a1
  00571C  lea.l    $22(a4), a2
  005720  lea.l    $112(a4), a3
loc_005724:
  005724  tst.w    (a0)
  005726  bmi.w    $578c
  00572A  lea.l    $2d77f0.l, a6
  005730  moveq    #$0, d0
  005732  move.w   (a0)+, d0
  005734  lsl.l    #$5, d0
  005736  adda.l   d0, a6
  005738  addq.l   #$2, a6
  00573A  move.w   (a0)+, (a2)
  00573C  move.l   a6, $64a0(a5)
  005740  lea.l    $2d77f0.l, a6
  005746  moveq    #$0, d0
  005748  move.w   (a1)+, d0
  00574A  lsl.l    #$5, d0
  00574C  adda.l   d0, a6
  00574E  move.w   (a6)+, (a3)
  005750  move.l   a6, $64a4(a5)
  005754  addq.l   #$3, a2
  005756  addq.l   #$3, a3
  005758  moveq    #$e, d6
loc_00575A:
  00575A  movea.l  $64a0(a5), a6
  00575E  move.b   (a6), d4
  005760  move.w   (a6)+, d3
  005762  move.l   a6, $64a0(a5)
  005766  bsr.w    $5068                      ; cor_para_rgb
  00576A  move.b   d2, (a2)+
  00576C  move.b   d3, (a2)+
  00576E  move.b   d4, (a2)+
  005770  movea.l  $64a4(a5), a6
  005774  move.b   (a6), d4
  005776  move.w   (a6)+, d3
  005778  move.l   a6, $64a4(a5)
  00577C  bsr.w    $5068                      ; cor_para_rgb
  005780  move.b   d2, (a3)+
  005782  move.b   d3, (a3)+
  005784  move.b   d4, (a3)+
  005786  dbra     d6, $575a
  00578A  bra.b    $5724
loc_00578C:
  00578C  move.w   #$ffff, (a2)
  005790  move.w   #$ffff, (a3)
  005794  rts      

; ----------------------------------------------------------------------
paletas_transicao_soma:   ; $005934
  005934  move.w   $12(a4), $5930(a5)
  00593A  move.w   $14(a4), $5932(a5)
  005940  move.w   $16(a4), $5934(a5)
  005946  bsr.w    $5494                      ; motor_005494
  00594A  move.w   $1a(a4), d0
  00594E  move.w   $1c(a4), d1
  005952  move.w   $1e(a4), d2
  005956  add.w    d0, $12(a4)
  00595A  add.w    d1, $14(a4)
  00595E  add.w    d2, $16(a4)
  005962  rts      

; ----------------------------------------------------------------------
paletas_transicao:   ; $005964
  005964  bsr.w    $5714                      ; paletas_transicao_prepara
  005968  bra.b    $5974
        ; ...
loc_005974:
  005974  lea.l    $22(a4), a0
  005978  lea.l    $112(a4), a1
  00597C  move.l   a0, $a(a4)
  005980  move.l   a1, $e(a4)
  005984  clr.w    $12(a4)
  005988  clr.w    $14(a4)
  00598C  clr.w    $16(a4)
  005990  move.b   $20(a4), $18(a4)           ; o.altura, o.x
  005996  move.l   #$599c, (a4)               ; -> paletas_transicao_passo

; ----------------------------------------------------------------------
paletas_transicao_passo:   ; $00599C
  00599C  subq.b   #$1, $18(a4)               ; o.x
  0059A0  bcc.b    $59be
  0059A2  move.b   $20(a4), $18(a4)           ; o.altura, o.x
  0059A8  movea.l  $a(a4), a0
  0059AC  movea.l  $e(a4), a1
  0059B0  bsr.b    $5934                      ; paletas_transicao_soma
  0059B2  tst.l    $592a(a5)
  0059B6  beq.b    $59c0
  0059B8  subq.b   #$1, $21(a4)
  0059BC  bmi.b    $59c0
loc_0059BE:
  0059BE  rts      
loc_0059C0:
  0059C0  ori.b    #$4, $278a(a5)
  0059C6  move.b   #$ff, $20(a4)              ; o.altura
  0059CC  move.l   #$59d4, (a4)               ; -> paletas_transicao_fim
  0059D2  rts      

; ----------------------------------------------------------------------
paletas_transicao_fim:   ; $0059D4
  0059D4  jmp      $34a8.l                    ; destroy

; ----------------------------------------------------------------------
brilho_desce:   ; $005A74
  005A74  move.w   $d6(a4), $592e(a5)         ; o.acao_c
  005A7A  movea.l  $c2(a4), a0                ; o.acao_e
  005A7E  bsr.w    $4ff4                      ; paletas_soma_brilho
  005A82  bra.b    $5aa2
        ; ...
loc_005AA2:
  005AA2  subq.b   #$1, $d9(a4)
  005AA6  bcc.w    $5ada
  005AAA  move.b   $d8(a4), $d9(a4)           ; o.acao_d
  005AB0  move.w   $d2(a4), d0                ; o.acao_a
  005AB4  sub.w    d0, $d6(a4)                ; o.acao_c
  005AB8  move.w   $d6(a4), d0                ; o.acao_c
  005ABC  cmp.w    $d4(a4), d0                ; o.acao_b
  005AC0  bge.b    $5ada
  005AC2  ori.b    #$4, $278a(a5)
  005AC8  move.b   #$ff, $d8(a4)              ; o.acao_d
  005ACE  move.l   #$5ad6, (a4)               ; -> brilho_desce_fim
  005AD4  rts      
        ; ...
loc_005ADA:
  005ADA  rts      

; ----------------------------------------------------------------------
brilho_desce_fim:   ; $005AD6
  005AD6  jmp      $34a8.w                    ; destroy

; ----------------------------------------------------------------------
brilho_sobe:   ; $005ADC
  005ADC  move.w   $d6(a4), $592e(a5)         ; o.acao_c
  005AE2  movea.l  $c2(a4), a0                ; o.acao_e
  005AE6  bsr.w    $4ff4                      ; paletas_soma_brilho
  005AEA  bra.b    $5b0a
        ; ...
loc_005B0A:
  005B0A  subq.b   #$1, $d9(a4)
  005B0E  bcc.w    $5b42
  005B12  move.b   $d8(a4), $d9(a4)           ; o.acao_d
  005B18  move.w   $d2(a4), d0                ; o.acao_a
  005B1C  add.w    d0, $d6(a4)                ; o.acao_c
  005B20  move.w   $d6(a4), d0                ; o.acao_c
  005B24  cmp.w    $d4(a4), d0                ; o.acao_b
  005B28  ble.b    $5b42
  005B2A  ori.b    #$4, $278a(a5)
  005B30  move.b   #$ff, $d8(a4)              ; o.acao_d
  005B36  move.l   #$5b3e, (a4)               ; -> brilho_sobe_fim
  005B3C  rts      
        ; ...
loc_005B42:
  005B42  rts      

; ----------------------------------------------------------------------
brilho_sobe_fim:   ; $005B3E
  005B3E  jmp      $34a8.w                    ; destroy

; ----------------------------------------------------------------------
anim_step:   ; $005BA6
  005BA6  btst.b   #$6, $2787(a5)
  005BAC  beq.b    $5bb0
  005BAE  rts      
loc_005BB0:
  005BB0  move.w   $70(a4), d0                ; o.char_id
  005BB4  move.w   $72(a4), d1                ; o.acao
  005BB8  cmp.w    $76(a4), d0
  005BBC  bne.b    $5bc8
  005BBE  cmp.w    $78(a4), d1                ; o.acao_ant
  005BC2  beq.b    $5be8
  005BC4  move.w   d1, $78(a4)                ; o.acao_ant
loc_005BC8:
  005BC8  move.w   d0, $76(a4)
  005BCC  clr.w    $74(a4)                    ; o.anim_off
  005BD0  clr.b    $7a(a4)                    ; o.dur_resta
  005BD4  clr.b    $7c(a4)                    ; o.quadro_flags
  005BD8  clr.b    $7d(a4)                    ; o.quadro_evento
  005BDC  clr.w    $80(a4)                    ; o.elemento
  005BE0  bsr.w    $5c0e                      ; motor_005c0e
  005BE4  moveq    #$0, d0
  005BE6  rts      
loc_005BE8:
  005BE8  tst.b    $7c(a4)                    ; o.quadro_flags
  005BEC  bmi.b    $5c06
  005BEE  tst.b    $7a(a4)                    ; o.dur_resta
  005BF2  beq.b    $5c0a
  005BF4  tst.b    $7b(a4)                    ; o.retardo
  005BF8  beq.b    $5c02
  005BFA  subq.b   #$1, $7b(a4)               ; o.retardo
  005BFE  moveq    #$0, d0
  005C00  rts      
loc_005C02:
  005C02  subq.b   #$1, $7a(a4)               ; o.dur_resta
loc_005C06:
  005C06  moveq    #$0, d0
  005C08  rts      
loc_005C0A:
  005C0A  addq.w   #$6, $74(a4)               ; o.anim_off

; ----------------------------------------------------------------------
draw:   ; $00600E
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
limpa_fix:   ; $007026
  007026  lea.l    $3c0002.l, a0
  00702C  move.w   #$7002, d0
  007030  move.w   d0, d3
  007032  moveq    #$27, d1
loc_007034:
  007034  moveq    #$1b, d2
loc_007036:
  007036  move.w   d3, -$2(a0)
  00703A  move.w   #$f20, (a0)
  00703E  addq.w   #$1, d3
  007040  dbra     d2, $7036
  007044  addi.w   #$20, d0
  007048  move.w   d0, d3
  00704A  dbra     d1, $7034
  00704E  move.w   #$7002, d0
  007052  moveq    #$1b, d1
loc_007054:
  007054  move.w   d0, -$2(a0)
  007058  move.w   #$3de, (a0)
  00705C  addq.w   #$1, d0
  00705E  dbra     d1, $7054
  007062  move.w   #$74e2, d0
  007066  moveq    #$1b, d1
loc_007068:
  007068  move.w   d0, -$2(a0)
  00706C  move.w   #$3de, (a0)
  007070  addq.w   #$1, d0
  007072  dbra     d1, $7068
  007076  move.w   #$7000, d0
  00707A  move.w   d0, d3
  00707C  moveq    #$1, d1
loc_00707E:
  00707E  moveq    #$27, d2
loc_007080:
  007080  move.w   d3, -$2(a0)
  007084  move.w   #$3de, (a0)
  007088  addi.w   #$20, d3
  00708C  dbra     d2, $7080
  007090  addq.w   #$1, d0
  007092  move.w   d0, d3
  007094  dbra     d1, $707e
  007098  move.w   #$701e, d0
  00709C  move.w   d0, d3
  00709E  moveq    #$1, d1
loc_0070A0:
  0070A0  moveq    #$27, d2
loc_0070A2:
  0070A2  move.w   d3, -$2(a0)
  0070A6  move.w   #$3de, (a0)
  0070AA  addi.w   #$20, d3
  0070AE  dbra     d2, $70a2
  0070B2  addq.w   #$1, d0
  0070B4  move.w   d0, d3
  0070B6  dbra     d1, $70a0
  0070BA  st.b     $64fc(a5)
  0070BE  rts      

; ----------------------------------------------------------------------
texto_8x8:   ; $0072D8
  0072D8  move.b   (a0), d0
  0072DA  move.b   d0, -(a7)
  0072DC  move.w   (a7)+, d0
  0072DE  move.b   $1(a0), d0
  0072E2  move.w   d0, d2
  0072E4  addq.l   #$2, a0
  0072E6  tst.b    $64fc(a5)
  0072EA  bmi.b    $7306
  0072EC  move.b   $64fc(a5), d1
  0072F0  andi.w   #$f, d1
  0072F4  ror.w    #$4, d1
  0072F6  move.b   (a0)+, d0
  0072F8  andi.w   #$f, d0
  0072FC  move.b   d0, -(a7)
  0072FE  move.w   (a7)+, d0
  007300  clr.b    d0
  007302  or.w     d1, d0
  007304  bra.b    $730e
loc_007306:
  007306  move.b   (a0)+, d0
  007308  move.b   d0, -(a7)
  00730A  move.w   (a7)+, d0
  00730C  clr.b    d0
loc_00730E:
  00730E  move.w   d2, $64f8(a5)
  007312  move.w   d0, $64fa(a5)
loc_007316:
  007316  moveq    #$0, d1
  007318  move.b   (a0)+, d1
  00731A  cmpi.b   #$d, d1
  00731E  bne.b    $7334
  007320  cmpi.b   #$a, (a0)
  007324  bne.b    $7334
  007326  tst.b    (a0)+
  007328  move.w   $64f8(a5), d2
  00732C  addq.w   #$1, d2
  00732E  move.w   $64fa(a5), d0
  007332  bra.b    $730e
loc_007334:
  007334  cmpi.b   #$fe, d1
  007338  beq.b    $72d8                      ; texto_8x8
  00733A  cmpi.b   #$ff, d1
  00733E  beq.b    $7354
  007340  or.w     d0, d1
  007342  swap     d2
  007344  move.w   d1, d2
  007346  move.l   d2, $3c0000.l
  00734C  swap     d2
  00734E  addi.w   #$20, d2
  007352  bra.b    $7316
loc_007354:
  007354  addq.w   #$1, $64f8(a5)
  007358  rts      

; ----------------------------------------------------------------------
texto_8x16:   ; $007438
  007438  move.b   (a0), d0
  00743A  move.b   d0, -(a7)
  00743C  move.w   (a7)+, d0
  00743E  move.b   $1(a0), d0
  007442  move.w   d0, d2
  007444  addq.l   #$2, a0
  007446  tst.b    $64fc(a5)
  00744A  bmi.b    $745c
  00744C  move.b   $64fc(a5), d1
  007450  andi.w   #$f, d1
  007454  ror.w    #$4, d1
  007456  tst.b    (a0)+
  007458  move.w   d1, d0
  00745A  bra.b    $7468
loc_00745C:
  00745C  move.b   (a0)+, d0
  00745E  andi.w   #$f0, d0
  007462  move.b   d0, -(a7)
  007464  move.w   (a7)+, d0
  007466  clr.b    d0
loc_007468:
  007468  move.w   d2, $64f8(a5)
  00746C  move.w   d0, $64fa(a5)
loc_007470:
  007470  moveq    #$0, d1
  007472  move.b   (a0)+, d1
  007474  cmpi.b   #$d, d1
  007478  bne.b    $748e
  00747A  cmpi.b   #$a, (a0)
  00747E  bne.b    $748e
  007480  tst.b    (a0)+
  007482  move.w   $64f8(a5), d2
  007486  addq.w   #$2, d2
  007488  move.w   $64fa(a5), d0
  00748C  bra.b    $7468
loc_00748E:
  00748E  cmpi.b   #$fe, d1
  007492  beq.b    $7438                      ; texto_8x16
  007494  cmpi.b   #$ff, d1
  007498  beq.b    $74e2
  00749A  or.w     d0, d1
  00749C  swap     d2
  00749E  move.w   d1, d2
  0074A0  ori.w    #$400, d2
  0074A4  move.l   d2, $3c0000.l
  0074AA  addi.l   #$10000, d2
  0074B0  addi.w   #$100, d2
  0074B4  move.l   d2, $3c0000.l
  0074BA  addi.l   #$1f0000, d2
  0074C0  addi.w   #$100, d2
  0074C4  move.l   d2, $3c0000.l
  0074CA  addi.l   #$10000, d2
  0074D0  addi.w   #$100, d2
  0074D4  move.l   d2, $3c0000.l
  0074DA  swap     d2
  0074DC  addi.w   #$1f, d2
  0074E0  bra.b    $7470
loc_0074E2:
  0074E2  addq.w   #$2, $64f8(a5)
  0074E6  rts      

; ----------------------------------------------------------------------
play_music:   ; $007A6E
  007A6E  cmp.w    $593a(a5), d0
  007A72  beq.b    $7a7c
  007A74  move.w   d0, $593a(a5)
  007A78  bsr.w    $7a98                      ; play_sound
loc_007A7C:
  007A7C  rts      

; ----------------------------------------------------------------------
play_sound:   ; $007A98
  007A98  lea.l    $a9bce.l, a0
  007A9E  move.w   d0, d1
  007AA0  add.w    d0, d0
  007AA2  move.w   (a0, d0.w), $593c(a5)
  007AA8  lea.l    $5940(a5), a0
  007AAC  moveq    #$0, d0
  007AAE  move.b   $5938(a5), d0
  007AB2  move.w   $593c(a5), (a0, d0.w)
  007AB8  addq.b   #$2, $5938(a5)
  007ABC  rts      

; ----------------------------------------------------------------------
plano_cria:   ; $007AF8
  007AF8  lea.l    $30b4(a5), a1
  007AFC  move.w   d0, -(a7)
  007AFE  lsl.w    #$8, d0
  007B00  adda.w   d0, a1
  007B02  lea.l    (a1), a2
  007B04  move.w   #$f, d0
loc_007B08:
  007B08  clr.l    (a2)+
  007B0A  clr.l    (a2)+
  007B0C  clr.l    (a2)+
  007B0E  clr.l    (a2)+
  007B10  dbra     d0, $7b08
  007B14  move.l   a0, (a1)
  007B16  move.w   (a7)+, d0
  007B18  ori.b    #$80, $90(a1)
  007B1E  rts      

; ----------------------------------------------------------------------
plano_aloca:   ; $007B20
  007B20  move.w   d0, $70(a4)                ; o.char_id
  007B24  move.w   d1, $78(a4)                ; o.acao_ant
  007B28  lsr.w    #$6, d0
  007B2A  move.w   d0, d1
  007B2C  addi.w   #$8000, d0
  007B30  move.w   d0, $76(a4)
  007B34  addi.w   #$200, d0
  007B38  move.w   d0, $74(a4)                ; o.anim_off
  007B3C  addi.w   #$200, d0
  007B40  move.w   d0, $72(a4)                ; o.acao
  007B44  move.w   (a0)+, $7a(a4)             ; o.dur_resta
  007B48  move.w   (a0)+, $7c(a4)             ; o.quadro_flags
  007B4C  moveq    #$0, d0
  007B4E  move.w   (a0)+, d0
  007B50  lsl.w    #$4, d0
  007B52  move.w   d0, $18(a4)                ; o.x
  007B56  subi.w   #$10, d0
  007B5A  move.w   d0, $8a(a4)
  007B5E  addi.w   #$160, d0
  007B62  move.w   d0, $88(a4)
  007B66  moveq    #$0, d0
  007B68  move.w   (a0)+, d0
  007B6A  lsl.w    #$4, d0
  007B6C  move.w   d0, $1c(a4)
  007B70  subi.w   #$10, d0
  007B74  move.w   d0, $8c(a4)
  007B78  clr.l    $20(a4)                    ; o.altura
  007B7C  addi.w   #$120, d0
  007B80  move.w   d0, $8e(a4)
  007B84  move.l   a0, $80(a4)                ; o.elemento
  007B88  move.w   #$20, $60(a4)
  007B8E  move.w   #$ffff, $2e(a4)
  007B94  clr.l    $e0(a4)                    ; o.est0
  007B98  clr.l    $e4(a4)                    ; o.est4
  007B9C  clr.l    $e8(a4)                    ; o.barra
  007BA0  clr.l    $ec(a4)
  007BA4  clr.l    $f0(a4)
  007BA8  clr.l    $f4(a4)                    ; o.est_f4
  007BAC  clr.l    $f8(a4)
  007BB0  clr.l    $fc(a4)
  007BB4  clr.w    $6d48(a5)
  007BB8  rts      

; ----------------------------------------------------------------------
desliga_planos:   ; $007C58
  007C58  andi.b   #$7f, $3144(a5)
  007C5E  andi.b   #$7f, $3244(a5)
  007C64  andi.b   #$7f, $3344(a5)
  007C6A  andi.b   #$7f, $3444(a5)
  007C70  andi.b   #$7f, $3544(a5)
  007C76  andi.b   #$7f, $3644(a5)
  007C7C  andi.b   #$7f, $3744(a5)
  007C82  andi.b   #$7f, $3844(a5)
  007C88  rts      

; ----------------------------------------------------------------------
plano_cenario:   ; $011988
  011988  move.w   $ca(a4), d0
  01198C  moveq    #$1, d1
  01198E  add.w    $d6(a4), d1                ; o.acao_c
  011992  lea.l    $b3cde.l, a0
  011998  jsr      $7b20.l                    ; plano_aloca
  01199E  move.w   $d8(a4), $60(a4)           ; o.acao_d
  0119A4  addi.w   #$1, $60(a4)
  0119AA  move.w   $d2(a4), $18(a4)           ; o.acao_a, o.x
  0119B0  move.w   $d4(a4), $1c(a4)           ; o.acao_b
  0119B6  move.w   $70(a4), d0                ; o.char_id
  0119BA  moveq    #$0, d1
  0119BC  move.w   $d6(a4), d1                ; o.acao_c
  0119C0  moveq    #$1f, d2
  0119C2  jsr      $296d6.l                   ; motor_0296d6
  0119C8  move.l   #$119ce, (a4)              ; -> plano_cenario_monta

; ----------------------------------------------------------------------
plano_cenario_monta:   ; $0119CE
  0119CE  move.w   $70(a4), d0                ; o.char_id
  0119D2  move.l   $c2(a4), $84(a4)           ; o.acao_e, o.pai
  0119D8  move.w   $d6(a4), d4                ; o.acao_c
  0119DC  move.w   $d8(a4), d2                ; o.acao_d
  0119E0  moveq    #$0, d5
  0119E2  move.b   $31(a4), d5                ; o.lado
  0119E6  andi.b   #$3, d5
  0119EA  bne.b    $11a28
  0119EC  jsr      $2d914.l                   ; motor_02d914
  0119F2  move.l   #$119f8, (a4)              ; -> plano_cenario_anda
        ; ...
loc_011A28:
  011A28  subq.w   #$1, d5
  011A2A  lsl.w    #$2, d5
  011A2C  lea.l    $11a40(pc), a0
  011A30  nop      
  011A32  movea.l  (a0, d5.w), a0
  011A36  jsr      (a0)
  011A38  move.l   #$119f8, (a4)              ; -> plano_cenario_anda
  011A3E  bra.b    $119f8                     ; plano_cenario_anda

; ----------------------------------------------------------------------
plano_cenario_anda:   ; $0119F8
  0119F8  bclr.b   #$2, $5d0(a5)
  0119FE  beq.b    $11a1a                     ; motor_011a1a
  011A00  ori.b    #$1, $90(a4)               ; o.caixa0
  011A06  move.l   #$11a0e, (a4)              ; -> motor_011a0e
  011A0C  bra.b    $11a1a                     ; motor_011a1a

; ----------------------------------------------------------------------
sorteia_ate:   ; $0296A4
  0296A4  jsr      $33a8.l                    ; random
  0296AA  rol.b    #$1, d0
  0296AC  mulu.w   d1, d0
  0296AE  lsr.w    #$8, d0
  0296B0  rts      

; ----------------------------------------------------------------------
texto_apaga:   ; $0826AE
  0826AE  swap     d0
  0826B0  ori.w    #$320, d0
  0826B4  move.l   d0, d1
  0826B6  lea.l    $3c0000.l, a0
  0826BC  move.w   d3, d7
loc_0826BE:
  0826BE  move.l   d1, d0
  0826C0  move.w   d2, d6
loc_0826C2:
  0826C2  move.l   d0, (a0)
  0826C4  addi.l   #$200000, d0
  0826CA  dbra     d6, $826c2
  0826CE  addi.l   #$10000, d1
  0826D4  dbra     d7, $826be
  0826D8  rts      

; ----------------------------------------------------------------------
anima_e_desenha:   ; $0868E0
  0868E0  jsr      $5ba6.w                    ; anim_step
  0868E4  jmp      $600e.w                    ; draw

; ----------------------------------------------------------------------
cria_objeto_da_cena:   ; $089568
  089568  move.w   #$5000, d0
  08956C  jsr      $3434.l                    ; spawn_object
  089572  move.w   #$28, $70(a1)
  089578  move.w   #$100, $2c(a1)
  08957E  move.w   #$ffff, $2e(a1)
  089584  move.l   a4, $84(a1)
  089588  rts      

; ----------------------------------------------------------------------
staff_inicio:   ; $08958A
  08958A  moveq    #$7, d0
  08958C  jsr      $471e.l                    ; motor_00471e
  089592  jsr      $33d0.l                    ; limpa_objetos
  089598  jsr      $7026.l                    ; limpa_fix
  08959E  jsr      $3998.l                    ; limpa_sprites
  0895A4  jsr      $7c58.l                    ; desliga_planos
  0895AA  jsr      $8a1c2(pc)                 ; prepara_cena
  0895AE  nop      
  0895B0  move.w   #$8, d0
  0895B4  jsr      $7a98.w                    ; play_sound
  0895B8  move.w   #$8, d0
  0895BC  jsr      $7a98.w                    ; play_sound
  0895C0  lea.l    $89ed6(pc), a0
  0895C4  nop      
  0895C6  jsr      $4d50.l                    ; paletas_carrega_lista
  0895CC  move.w   #$fe0, d1
  0895D0  moveq    #$0, d2
  0895D2  moveq    #$e, d3
  0895D4  jsr      $4de0.l                    ; paletas_carrega_faixa
  0895DA  lea.l    $89eca(pc), a0
  0895DE  nop      
  0895E0  move.w   #$3f, $592e(a5)
  0895E6  jsr      $4ff4.l                    ; paletas_soma_brilho
  0895EC  move.l   #$89616, $500(a5)
  0895F4  cmpi.w   #$2a, $593a(a5)
  0895FA  beq.b    $89614
  0895FC  move.w   #$10, d0
  089600  jsr      $7a98.w                    ; play_sound
  089604  movem.l  d0-d1/a0, -(a7)
  089608  move.w   #$2a, d0
  08960C  jsr      $7a6e.w                    ; play_music
  089610  movem.l  (a7)+, d0-d1/a0
loc_089614:
  089614  rts      

; ----------------------------------------------------------------------
cria_plano_da_cena:   ; $089F70
  089F70  movem.l  d1-d5/a2, -(a7)
  089F74  lea.l    $11988.l, a0
  089F7A  jsr      $7af8.l                    ; plano_cria
  089F80  movem.l  (a7)+, d1-d5/a2
  089F84  move.l   a2, $c2(a1)
  089F88  move.w   d1, $d2(a1)
  089F8C  move.w   d2, $d4(a1)
  089F90  move.w   d3, $d6(a1)
  089F94  move.w   d4, $d8(a1)
  089F98  move.w   d5, $ca(a1)
  089F9C  rts      

; ----------------------------------------------------------------------
prepara_cena:   ; $08A1C2
  08A1C2  move.w   #$2580, $3070(a5)
  08A1C8  move.w   #$3ac0, $3072(a5)
  08A1CE  move.w   #$55, $3074(a5)
  08A1D4  move.w   #$a80, $307a(a5)
  08A1DA  move.w   #$e80, $307c(a5)
  08A1E0  move.w   #$10, $307e(a5)
  08A1E6  lea.l    $2db90.l, a0
  08A1EC  lea.l    $2db90.l, a1
  08A1F2  jsr      $4d7e.l                    ; motor_004d7e
  08A1F8  clr.l    $c2(a4)                    ; o.acao_e
  08A1FC  clr.l    $c6(a4)
  08A200  clr.l    $ca(a4)
  08A204  clr.l    $ce(a4)
  08A208  andi.b   #$f5, $2788(a5)
  08A20E  jmp      $1193e.l
        ; ...
  01193E  move.b   #$3, $2789(a5)
  011944  clr.w    $5930(a5)
  011948  clr.w    $5932(a5)
  01194C  clr.w    $5934(a5)
  011950  clr.l    $3084(a5)
  011954  clr.l    $3094(a5)
  011958  move.w   #$ff00, $30a4(a5)
  01195E  move.w   #$ff00, $30ac(a5)
  011964  clr.l    $c2(a4)                    ; o.acao_e
  011968  clr.l    $c6(a4)
  01196C  clr.l    $ca(a4)
  011970  clr.l    $ce(a4)
  011974  clr.l    $d2(a4)                    ; o.acao_a
  011978  clr.l    $d6(a4)                    ; o.acao_c
  01197C  andi.b   #$fd, $278a(a5)
  011982  clr.w    $5936(a5)
  011986  rts      

; ----------------------------------------------------------------------
cria_transicao_de_paletas:   ; $08A350
  08A350  andi.b   #$df, $278a(a5)
  08A356  lea.l    $5964.l, a0
  08A35C  move.w   #$e500, d0
  08A360  jsr      $3434.l                    ; spawn_object
  08A366  move.l   a2, $a(a1)
  08A36A  move.l   a3, $e(a1)
  08A36E  move.w   d1, $1a(a1)
  08A372  move.w   d1, $1c(a1)
  08A376  move.w   d1, $1e(a1)
  08A37A  move.b   #$1, $20(a1)
  08A380  move.b   #$1f, $21(a1)
  08A386  rts      
