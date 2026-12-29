; ORDER SELECT (TEAM PLAY: first, second and third fighter) and the WINNER
; screen.  Both are the arcade's, with the arcade's photos: see "Presentation"
; and "WINNER" below.  Their art is at the end of the .msu (tools/build_pics.py),
; so without the .msu the order is the one picked and the winner gets the old
; banner.  StartFight rebuilds the PPU setup, tiles and maps on the way out.
.BASE $00
.BANK 87 SLOT 0
.ORGA $0000
.INCLUDE "gen_menu/ord/order_def.inc"
.INCLUDE "gen_fight/pics_def.inc"
.SECTION "TeamOrderSelect" FORCE

; Carry set when StartFight was intercepted. One READY token permits resume.
TeamOrderGate:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    lda.w G_MODE
    cmp #2.b
    bne TOG_skip
    lda.w OR_READY
    beq TOG_new
    stz.w OR_READY
    bra TOG_skip
TOG_new:
    lda.w T_SWAP
    ora.w T_I1
    ora.w T_I2
    bne TOG_skip                       ; member changes are not a new stage
    lda.b msuok                        ; the screen lives in the .msu
    beq TOG_skip
    lda.b cpu1
    and.b cpu2
    bne TOG_skip                       ; no human has an order to choose
    jsr TeamOrderEnter
    plp
    sec
    rtl
TOG_skip:
.IF MSU_RINTRO_CHUNKS > 0
    lda.w MK_SEEN                      ; Rugal is next: his intro first.  It
    cmp #RI_DUE.b                      ;   comes back through StartFight
    bne +
    jml MsuRugalIntro                  ; msu_opening.asm; never returns
+
.ENDIF
    plp
    clc
    rtl

TeamOrderEnter:
    sep #$20
    .ACCU 8
    lda #GS_TEAM_ORDER.b
    sta.b gamestate
    lda #0.b
    sta.l NMITIMEN
    sta.l HDMAEN
    stz.w T_START
    stz.w MUSIC_VALID
    stz.w OR_WAIT
    stz.w OR_READY
    stz.w OR_SIDE
    stz.w OR_CARD
    stz.w OR_COUNT
    stz.w OR_COUNT+1
    stz.w OR_CURSOR
    stz.w OR_CURSOR+1
    stz.w OR_MASK
    stz.w OR_MASK+1
    stz.w OR_ACTIVE
    lda.b cpu1
    eor #1.b
    sta.w OR_HUMAN
    lda.b cpu2
    eor #1.b
    sta.w OR_HUMAN+1
    lda #3.b
    sta.w OR_SIZE
    sta.w OR_SIZE+1
    lda.b cpu1
    beq +
    lda.w T_N2
    sta.w OR_SIZE
+   lda.b cpu2
    beq +
    lda.w T_N2
    sta.w OR_SIZE+1
+   rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0.w
TOE_copy:
    sep #$20
    .ACCU 8
    lda.w T_TEAM1,x
    sta.w OR_TEAM,x
    rep #$20
    .ACCU 16
    inx
    cpx #6.w
    bcc TOE_copy
    jsl OrderCall_Init
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l HDMAEN
    sta.w OT_PHASE                        ; nothing to present while loading
    sta.w OT_BRIGHT
    jsr OrderLoad
    jsr OrBoxWhite
    sep #$20
    .ACCU 8
    stz.w WN_ON                           ; the pieces went over it
    stz.w OR_SIDE
TOE_cpu:
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    lda.w OR_HUMAN,x
    bne TOE_next
    jsr OrderDefault                    ; CPU marks ready without pad input
TOE_next:
    inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcc TOE_cpu
    jsr OrderReset
    lda #SONG_KOF.b
    jsl OptCall_MusPlaySong
    jsl OptCall_ConsumePadEdges
    jsr OrderDraw
    lda #$81.b
    sta.l NMITIMEN
    rts

TeamOrderTick:
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda.w WN_ON
    beq +
    jmp WinnerTick
+   lda.w OT_PHASE
    beq TOT_draw                       ; entrance: no input yet
    lda.w OR_WAIT
    beq TOT_input
    lda.w OT_BRIGHT                    ; faded out: go
    bne TOT_draw
    jsr OrderCommit
    lda #1.b
    sta.w OR_READY
    stz.w OR_ACTIVE
    jsl OptCall_ConsumePadEdges
    jsl OrderCall_StartFight
    rtl
TOT_input:
    stz.w OR_SIDE
TOT_side:
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    lda.w OR_HUMAN,x
    beq TOT_next
    jsr OrderInput
TOT_next:
    inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcc TOT_side
    lda.w OR_COUNT
    cmp #3.b
    bne TOT_draw
    lda.w OR_COUNT+1
    cmp #3.b
    bne TOT_draw
    lda #1.b
    sta.w OR_WAIT
TOT_draw:
    jsr OrderDraw
    rtl

; X = side, A8. B undoes one choice, START keeps the remaining source order.
OrderInput:
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    beq OI_pad1
    lda FP+F_JOYPR+FP2OFS
    bra OI_pad
OI_pad1:
    lda FP+F_JOYPR
OI_pad:
    sta.w OR_KEYS
    and #JOY_B.w
    beq OI_start
    sep #$20
    .ACCU 8
    lda.w OR_COUNT,x
    bne OI_undo
    jmp OI_done
OI_undo:
    dec a
    sta.w OR_COUNT,x
    sta.b scr0
    jsr OrderSideBase                   ; Y = side*3
    rep #$20
    .ACCU 16
    lda.b scr0
    and #$00FF.w
    sta.b scr1
    tya
    clc
    adc.b scr1
    tay
    sep #$20
    .ACCU 8
    lda.w OR_SEQUENCE,y
    sta.w OR_CURSOR,x
    rep #$20
    .ACCU 16
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    jsr OrderBit
    eor #$FF.b
    and.w OR_MASK,x
    sta.w OR_MASK,x
    lda #SFX_BACK.b
    jsl OptCall_SfxPlay
    rts
OI_start:
    lda.w OR_KEYS
    and #JOY_ST.w
    beq OI_move
    jsr OrderDefault
    lda #SFX_SELECT.b
    jsl OptCall_SfxPlay
    rts
OI_move:
    sep #$20
    .ACCU 8
    lda.w OR_COUNT,x
    cmp #3.b
    beq OI_done
    rep #$20
    .ACCU 16
    lda.w OR_KEYS
    and #(JOY_UP|JOY_LF).w
    beq OI_forward
    sep #$20
    .ACCU 8
    lda.w OR_CURSOR,x
    bne +
    lda #3.b
+   dec a
    sta.w OR_CURSOR,x
    bra OI_confirm
OI_forward:
    lda.w OR_KEYS
    and #(JOY_DN|JOY_RT).w
    beq OI_confirm
    sep #$20
    .ACCU 8
    lda.w OR_CURSOR,x
    inc a
    cmp #3.b
    bcc +
    lda #0.b
+   sta.w OR_CURSOR,x
OI_confirm:
    rep #$20
    .ACCU 16
    lda.w OR_CURSOR,x
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    jsr OrderBit
    and.w OR_MASK,x
    beq OI_available
    rep #$20
    .ACCU 16
    lda.w OR_KEYS
    and #$0F00.w
    beq OI_done
    jmp OI_move                         ; skip already assigned cards
OI_available:
    rep #$20
    .ACCU 16
    lda.w OR_KEYS
    and #$0F00.w
    beq +
    sep #$20
    .ACCU 8
    lda #SFX_MOVE.b
    jsl OptCall_SfxPlay
    rep #$20
    .ACCU 16
+   lda.w OR_KEYS
    and #(JOY_A|JOY_X|JOY_Y).w
    beq OI_done
    sep #$20
    .ACCU 8
    jsr OrderPick
OI_done:
    sep #$20
    .ACCU 8
    rts

; Preserve the selected prefix, append each still-unused source card.
OrderDefault:
    stz.w OR_CARD
OD_loop:
    rep #$20
    .ACCU 16
    lda.w OR_CARD
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    jsr OrderBit
    and.w OR_MASK,x
    bne OD_next
    lda.w OR_CARD
    sta.w OR_CURSOR,x
    jsr OrderPick
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
OD_next:
    inc.w OR_CARD
    lda.w OR_CARD
    cmp #3.b
    bcc OD_loop
    rts

OrderPick:
    rep #$20
    .ACCU 16
    lda.w OR_CURSOR,x
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    jsr OrderBit
    and.w OR_MASK,x
    bne OP_deny
    jsr OrderBit
    ora.w OR_MASK,x
    sta.w OR_MASK,x
    lda.w OR_COUNT,x
    sta.b scr0
    jsr OrderSideBase
    rep #$20
    .ACCU 16
    lda.b scr0
    and #$00FF.w
    sta.b scr1
    tya
    clc
    adc.b scr1
    tay
    sep #$20
    .ACCU 8
    lda.w OR_CURSOR,x
    sta.w OR_SEQUENCE,y
    inc.w OR_COUNT,x
    lda.w OR_CURSOR,x
    inc a
    cmp #3.b
    bcc +
    lda #0.b
+   sta.w OR_CURSOR,x
    lda.w OR_COUNT,x
    cmp #3.b
    bcs OP_selected
OP_seek:
    rep #$20
    .ACCU 16
    lda.w OR_CURSOR,x
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    jsr OrderBit
    and.w OR_MASK,x
    beq OP_selected
    lda.w OR_CURSOR,x
    inc a
    cmp #3.b
    bcc +
    lda #0.b
+   sta.w OR_CURSOR,x
    bra OP_seek
OP_selected:
    lda #SFX_SELECT.b
    jsl OptCall_SfxPlay
    rts
OP_deny:
    lda #SFX_BACK.b
    jsl OptCall_SfxPlay
    rts

; Y = side*3, X preserved, A16 on return.
OrderSideBase:
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    sta.b scr6
    asl a
    clc
    adc.b scr6
    tay
    rts

OrderCommit:
    stz.w OR_SIDE
OC_side:
    rep #$20
    .ACCU 16
    lda.w OR_SIDE
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    lda.w OR_HUMAN,x
    beq OC_next
    jsr OrderSideBase
    sty.b scr4                         ; source/destination side base
    ldx #0.w
OC_member:
    txa
    clc
    adc.b scr4
    tay
    sep #$20
    .ACCU 8
    lda.w OR_SEQUENCE,y
    rep #$20
    .ACCU 16
    and #$00FF.w
    clc
    adc.b scr4
    tay
    sep #$20
    .ACCU 8
    lda.w OR_TEAM,y
    sta.b scr0
    rep #$20
    .ACCU 16
    txa
    clc
    adc.b scr4
    tay
    sep #$20
    .ACCU 8
    lda.b scr0
    sta.w T_TEAM1,y
    rep #$20
    .ACCU 16
    inx
    cpx #3.w
    bcc OC_member
OC_next:
    sep #$20
    .ACCU 8
    inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcc OC_side
    stz.w T_I1
    stz.w T_I2
    rts

; ---------------------------------------------------------------------------
; Presentation: the arcade ORDER SELECT.
;   BG1  the photos on top (priority 0) and in front (1), BG2 the middle ones:
;        96x96, one palette a card, moving in rows of 8 px (OrMaps).
;   BG3  the two panels, behind everything: 18 ready maps in $7F, one for each
;        column they stop at while they open and close.
;   OBJ  8x8/32x32: title/VS/TIME (palette 6), boxes and numbers (7; the red
;        set is the blue one with bit 3 on).
; Title, VS and boxes flatten like the Neo Geo's vertical zoom: OrGfxTick
; redraws their tiles into WRAM and TeamOrderPresent sends them.
; Art and tables: tools/build_order_arcade.py.
; ---------------------------------------------------------------------------
; State, in what loading leaves free below OW_RED: $F1C0-$F24F belong to
; Mr. Karate, whose route must survive this screen.
.DEFINE OT_PHASE    $B550                 ; 0 entrance, 1 selection, 2 exit
.DEFINE OT_T        $B551                 ; frame inside the phase
.DEFINE OT_BX       $B552                 ; word, panel columns (red mirrored)
.DEFINE OT_BRIGHT   $B554
.DEFINE OT_SEC      $B555                 ; TIME, seconds left
.DEFINE OT_SUB      $B556                 ; frames of the current second
.DEFINE OT_TDIRTY   $B557                 ; digits must be sent
.DEFINE OT_WIRE     $B558                 ; VS outline on screen
.DEFINE OT_PALF     $B559                 ; 1 black / 2 white: palettes 6 and 7
.DEFINE OT_BOXX     $B55A                 ; word, box offset (red mirrored)
.DEFINE OT_FACEF    $B55C                 ; 1 black / 2 white: every face
.DEFINE OT_HOLD     $B55D                 ; frames since both orders are complete
.DEFINE OT_GW       $B560                 ; picture wanted: box1, box2, title, VS
.DEFINE OT_GH       $B564                 ; picture in VRAM (0 none, 1-63 height,
                                          ;   64 whole, 65 black, 66 white)
.DEFINE OT_QN       $B568                 ; pictures queued for this vblank
.DEFINE OT_QOBJ     $B569                 ; 2 bytes, which
.DEFINE OT_QSRC     $B56C                 ; 2 words, WRAM source
.DEFINE OT_RR       $B570                 ; word, next object to serve
.DEFINE OT_BT       $B572                 ; 2 bytes, box step (0 = still)
.DEFINE OT_BV       $B574                 ; 2 bytes, box shown (0-2, 3 = none)
.DEFINE OT_CF       $B576                 ; 6 bytes, slot each card leaves
.DEFINE OT_CT       $B57C                 ; 6 bytes, slot each card goes to
.DEFINE OT_CK       $B582                 ; 6 bytes, step (5 = there)
.DEFINE OT_CL       $B588                 ; 6 bytes, frames of the pick flash left
.DEFINE OT_CY       $B58E                 ; 6 words, top row ($7FFF = hidden)
.DEFINE OT_PM       $B59A                 ; 2 bytes, OR_MASK last frame
.DEFINE OT_BL       $B59C                 ; word, OT_BX in VRAM
.DEFINE OT_MDIRTY   $B59E                 ; the photos' maps must be sent
.DEFINE OT_MLAST    $B59F                 ; they went in the last frame
.DEFINE OT_OX       $B5A0                 ; word, sprite list origin
.DEFINE OT_OY       $B5A2
.DEFINE OT_OA       $B5A4                 ; word, attribute
.DEFINE OT_ON       $B5A6                 ; word, sprites so far
.DEFINE OT_OBJ      $B5A8                 ; word, object being redrawn
.DEFINE OT_H        $B5AA                 ; word, its height now
.DEFINE OT_STEP     $B5AC                 ; word, 8.8 source lines per line
.DEFINE OT_ACC      $B5AE
.DEFINE OT_ROW      $B5B0
.DEFINE OT_TOP      $B5B2
.DEFINE OT_SRC      $B5B4
.DEFINE OT_DST      $B5B6
.DEFINE OT_TAB      $B5B8
.DEFINE OT_VEND     $B5BA                 ; word, worst scanline leaving vblank
.DEFINE OT_TMP      $B5BC
.DEFINE OT_SETTLED  $B5BE                 ; 2 bytes, no card of the side moving
.DEFINE OT_OLDN     $B5C0                 ; word, sprites of the last frame
.DEFINE OT_LOAD     $B5C2                 ; frames before the entrance starts
.DEFINE OT_LAY      $B5C3                 ; 6 bytes, layer of each card (0-2)
.DEFINE OT_LY       $B5CA                 ; 6 words, OT_CY in the maps
.DEFINE OT_LL       $B5D6                 ; 6 bytes, OT_LAY in the maps
.DEFINE OT_LB       $B5DC                 ; word, OT_BX in the maps
.DEFINE OT_MSIDE    $B5DE                 ; word, sides to redraw (1 blue, 2 red)

; WINNER
.DEFINE WN_ON       $B5E0                 ; 1 = this gamestate is the WINNER
.DEFINE WN_SIDE     $B5E1
.DEFINE WN_T        $B5E2                 ; word, frame
.DEFINE WN_LAYERS   $B5E4                 ; TM; 0 = black or a streak
.DEFINE WN_PIC      $B5E5                 ; streak picture, 0 = none
.DEFINE WN_WHITE    $B5E6                 ; COLDATA, 0-31
.DEFINE WN_BRIGHT   $B5E7
.DEFINE WN_SLIDE    $B5E8                 ; word, photo, px from its place
.DEFINE WN_BUF      $B5EA                 ; word, window table shown (0 / 16)
.DEFINE WN_TMP      $B5EC                 ; word

; WRAM work area: the .msu video ring and the hitbox overlay's buffers, both
; idle here (OrderCall_StartFight runs HbInitFar again).
.DEFINE OW_PIECES   $8800
.DEFINE OW_RED      $B600                 ; the three boxes in red
.DEFINE OW_STAGE    $CE80                 ; 2 redrawn pictures, $840 apart
; The second one only serves the exit; until then it is the white box:
.DEFINE OW_BOXW     OW_STAGE+$840
.DEFINE OW_PAL      $DF00                 ; OBJ CGRAM, sent every frame
.DEFINE OW_LIT      $E000                 ; six 32-byte photo palettes
.DEFINE OW_DIM      $E0C0                 ;   and their darkened copies
.DEFINE OW_OHI      $E180                 ; OAM high bits, a byte per sprite

.DEFINE OW_MAP1     $E200                 ; BG1 and BG2 maps, 28 rows each
.DEFINE OW_MAP2     $E900
.DEFINE OW_SPAN     $B4C0                 ; first and last+1 tile of each row of
                                          ;   the photos, 24 bytes a card
.DEFINE OW_WPAL     $DF00                 ; WINNER: wall green, blue, red; panel;
                                          ;   photo
.DEFINE OW_WIN      $E200                 ;   and its two window tables
.DEFINE OF_MAPS     $8000                 ; $7F: panel maps / the streaks

.DEFINE OV_CARDS    $0010                 ; photos: 144 tiles each, from tile 1
.DEFINE OV_MAP1     $3800
.DEFINE OV_MAP2     $3C00
.DEFINE OV_MAP3     $4000
.DEFINE OV_CHR3     $4400
.DEFINE OV_OBJ      $6000                 ; OBJ tiles

; DMA scr1 bytes from scr0 (bank $7E) to VRAM scr2.  A16/X16, forced blank.
OrVram:
    sep #$20
    .ACCU 8
    lda #$7E.b
OrVramBank:                               ; A8 = bank
    sta.l $4364
    rep #$20
    .ACCU 16
    lda.b scr2
    sta.l VMADDL
    lda #$1801.w
    sta.l $4360
    lda.b scr0
    sta.l $4362
    lda.b scr1
    sta.l $4365
OrDmaGo:
    sep #$20
    .ACCU 8
    lda #$40.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    rts

; A8 = first colour, X = source in $7E, Y = bytes.  A8 on return.
OrCgram:
    .ACCU 8
    sta.l CGADD
    lda #$7E.b
    sta.l $4364
    rep #$20
    .ACCU 16
    lda #$2200.w
    sta.l $4360
    txa
    sta.l $4362
    tya
    sta.l $4365
    jsr OrDmaGo
    sep #$20
    .ACCU 8
    rts

; scr3 rows of tiles, scr1 bytes each: OBJ VRAM keeps 16 tiles per row.
OrVramRows:
    .ACCU 16
    jsr OrVram
    lda.b scr0
    clc
    adc.b scr1
    sta.b scr0
    lda.b scr2
    clc
    adc #$0100.w
    sta.b scr2
    dec.b scr3
    bne OrVramRows
    rts

OrderCardIndex:
    jsr OrderSideBase
    tya
    clc
    adc.w OR_CARD                       ; mask byte: do not read OR_INDEX
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    tya
    sta.w OR_INDEX
    rts

; ---------------------------------------------------------------------------
; One frame of the screen, after the input.  A8/X16 in and out.
; ---------------------------------------------------------------------------
OrderDraw:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda.w OT_PHASE
    beq ODW_intro
    cmp #1.b
    beq ODW_select
    jsr OrPhaseExit
    bra ODW_common
ODW_intro:
    jsr OrPhaseIntro
    bra ODW_common
ODW_select:
    jsr OrPhaseSelect
ODW_common:
    jsr OrCards
    jsr OrMaps
    sep #$20
    .ACCU 8
    stz.w OT_QN
    lda.w OT_MDIRTY                       ; one or the other in a vblank
    bne +
    jsr OrGfxTick
+
    jsr OrPalettes
    jsr OrSprites
    sep #$20
    .ACCU 8
    rts

OrderReset:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0.w
-   stz.w OT_PHASE,x
    inx
    inx
    cpx #(OT_OLDN-OT_PHASE).w
    bcc -
    lda #128.w                            ; first frame: the whole table
    sta.w OT_OLDN
    lda #$FF98.w                          ; panels and boxes outside
    sta.w OT_BOXX
    lda #$FFF3.w
    sta.w OT_BX
    lda #$7FFF.w                          ; neither map was sent yet
    sta.w OT_BL
    sta.w OT_LB
    sep #$20
    .ACCU 8
    lda #$0F.b
    sta.w OT_BRIGHT
    lda #9.b
    sta.w OT_LOAD
    lda #20.b
    sta.w OT_SEC
    inc.w OT_TDIRTY
    ldx #5.w                              ; cards start in their slots
OTR_card:
    txa
    cmp #3.b
    bcc +
    sbc #3.b
+   phx
    sta.w OR_CARD
    lda #0.b
    cpx #3.w
    bcc +
    inc a
+   sta.w OR_SIDE
    jsr OrSlot
    plx
    sta.w OT_CT,x
    sta.w OT_CF,x
    lda #5.b
    sta.w OT_CK,x
    dex
    bpl OTR_card
    lda.w OR_MASK
    sta.w OT_PM
    lda.w OR_MASK+1
    sta.w OT_PM+1
    rts

; Entrance.  T = 1 is arcade frame 14: panels, VS outline, faces, title + boxes.
OrPhaseIntro:
    lda.w OT_LOAD                         ; the music upload takes these frames
    beq +
    dec.w OT_LOAD
    rts
+
    rep #$20
    .ACCU 16
    lda.w OT_T
    and #$00FF.w
    tax
    cpx #13.w
    bcc +
    ldx #13.w
+   lda.l OrIntroBx,x
    jsr OrSignExt
    sta.w OT_BX
    lda.w OT_T
    and #$00FF.w
    sec
    sbc #49.w
    bcs +
    lda #0.w
+   cmp #8.w
    bcc +
    lda #8.w
+   tax
    lda.l OrIntroBoxX,x
    jsr OrSignExt
    sta.w OT_BOXX
    sep #$20
    .ACCU 8
    ; VS: black outline, white, orange + small white, full, bounce
    stz.w OT_WIRE
    lda.w OT_T
    cmp #14.b
    bcc OPI_title
    cmp #24.b
    bcs OPI_vs
    lda #1.b
    sta.w OT_WIRE
    lda.w OT_T
    cmp #18.b
    bcc OPI_title
    inc.w OT_WIRE
    cmp #21.b
    bcc OPI_title
    inc.w OT_WIRE
    bra OPI_title
OPI_vs:
    ldx #64.w
    cmp #27.b
    beq +
    cmp #28.b
    bne OPI_vs_set
+   ldx #42.w
OPI_vs_set:
    txa
    sta.w OT_GW+3
OPI_title:
    lda.w OT_T
    cmp #48.b
    bcc OPI_out
    ldx #66.w                             ; title: white, black, on
    cmp #50.b
    bcc +
    dex
    cmp #52.b
    bcc +
    dex
+   txa
    sta.w OT_GW+2
    lda.w OR_HUMAN                        ; boxes of the sides that choose
    beq +
    lda #64.b
+   sta.w OT_GW
    lda.w OR_HUMAN+1
    beq +
    lda #64.b
+   sta.w OT_GW+1
    ldx #0.w                              ; flash when they stop
    lda.w OT_T
    cmp #57.b
    bcc +
    inx
    cmp #59.b
    bcc +
    inx
    cmp #61.b
    bcc +
    ldx #0.w
+   txa
    sta.w OT_PALF
OPI_out:
    inc.w OT_T
    lda.w OT_T
    cmp #62.b
    bcc +
    lda #1.b
    sta.w OT_PHASE
    sta.w OR_ACTIVE                       ; pads count from here on
    stz.w OT_T
    lda #5.b                              ; the intro moved the cards itself
    ldx #5.w
-   sta.w OT_CK,x
    dex
    bpl -
+   rts

; A8-wide table byte in A16 -> signed word.
OrSignExt:
    .ACCU 16
    and #$00FF.w
    cmp #$0080.w
    bcc +
    ora #$FF00.w
+   rts

; Selection: TIME, and the box of each side following its count.
OrPhaseSelect:
    .ACCU 8
    lda.w OR_WAIT
    beq OPS_time
    inc.w OT_HOLD
    lda.w OT_HOLD
    cmp #44.b
    bcc OPS_boxes
    lda #2.b
    sta.w OT_PHASE
    stz.w OT_T
    bra OPS_boxes
OPS_time:
    inc.w OT_SUB
    lda.w OT_SUB
    cmp #61.b
    bcc OPS_boxes
    stz.w OT_SUB
    lda.w OT_SEC
    beq OPS_over
    dec.w OT_SEC
    inc.w OT_TDIRTY
    bra OPS_boxes
OPS_over:                                 ; the rest goes in the current order
    stz.w OR_SIDE
OPS_over_side:
    ldx #0.w
    lda.w OR_SIDE
    beq +
    inx
+   lda.w OR_COUNT,x
    cmp #3.b
    bcs +
    jsr OrderDefault
+   sep #$20
    .ACCU 8
    inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcc OPS_over_side
OPS_boxes:
    ldx #1.w
OPS_box:
    lda.w OR_HUMAN,x
    beq OPS_box_next
    lda.w OT_BT,x
    bne OPS_box_run
    lda.w OT_BV,x
    cmp.w OR_COUNT,x
    beq OPS_box_next
    lda #0.b
OPS_box_run:
    inc a
    cmp #8.b                              ; flat: change the text
    bne OPS_box_step
    pha
    lda.w OR_COUNT,x
    sta.w OT_BV,x
    cmp #3.b
    pla
    bcc OPS_box_step
    dec a                                 ; complete: stay away until an undo
    sta.w OT_BT,x
    stz.w OT_GW,x
    bra OPS_box_next
OPS_box_step:
    cmp #24.b
    bcc +
    lda #0.b
+   sta.w OT_BT,x
    phx
    rep #$20
    .ACCU 16
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    lda.l OrBoxStep,x
    plx
    sta.w OT_GW,x
OPS_box_next:
    dex
    bpl OPS_box
    rts

; Exit: title and VS flash and flatten, photos flash; then they leave with the
; panels, and the picture fades.
OrPhaseExit:
    lda.w OT_T
    ldx #0.w
    cmp #4.b
    bcs +
    inx                                   ; 0-1 black, 2-3 white
    cmp #2.b
    bcc +
    inx
+   txa
    sta.w OT_PALF
    ldx #0.w
    lda.w OT_T
    cmp #4.b
    bcc +
    cmp #8.b
    bcs +
    inx                                   ; 4-5 black, 6-7 white
    cmp #6.b
    bcc +
    inx
+   txa
    sta.w OT_FACEF
    rep #$20
    .ACCU 16
    lda.w OT_T
    and #$00FF.w
    sec
    sbc #4.w
    bcc OPX_count
    cmp #8.w
    bcc +
    lda #7.w
+   tax
    sep #$20
    .ACCU 8
    lda.l OrExitTitle,x
    sta.w OT_GW+2
    lda.l OrExitVs,x
    sta.w OT_GW+3
    rep #$20
    .ACCU 16
    lda.w OT_T
    and #$00FF.w
    sec
    sbc #12.w                             ; once the title and VS are gone
    bcc OPX_count
    cmp #14.w
    bcc +
    lda #13.w
+   tax
    lda.l OrExitBx,x
    jsr OrSignExt
    sta.w OT_BX
    lda.w OT_T
    and #$00FF.w
    sec
    sbc #25.w
    bcc OPX_count
    sta.b scr0
    asl a
    sta.b scr1
    lda #15.w
    sec
    sbc.b scr1
    bcs +
    lda #0.w
+   sep #$20
    .ACCU 8
    sta.w OT_BRIGHT
OPX_count:
    sep #$20
    .ACCU 8
    inc.w OT_T
    rts

; A8 = resting slot (0 top, 1 middle, 2 front) of card OR_CARD/OR_SIDE.
; Chosen ones line up from the top; the cursor's is in front; the next
; candidates wait behind it, nearest first.
OrSlot:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w OR_SIDE
    and #$00FF.w
    tax
    jsr OrderSideBase
    sty.b scr4
    sep #$20
    .ACCU 8
    lda.w OR_COUNT,x
    sta.b scr5
    stz.b scr5+1
    lda #0.b
    sta.b scr0
OSL_rank:
    lda.b scr0
    cmp.b scr5
    bcs OSL_free
    lda.w OR_SEQUENCE,y
    cmp.w OR_CARD
    beq OSL_found
    iny
    inc.b scr0
    bra OSL_rank
OSL_found:
    lda.b scr0
    rts
OSL_free:
    lda.w OR_CARD
    sec
    sbc.w OR_CURSOR,x
    beq OSL_front
    bcs +
    adc #3.b
+   sta.b scr0                            ; 1 = next, 2 = the one after
    lda.b scr5
    bne OSL_middle                        ; only one other left
    lda #2.b
    sec
    sbc.b scr0
    rts
OSL_middle:
    lda #1.b
    rts
OSL_front:
    lda #2.b
    rts

; Targets, steps and lines of the six cards.
OrCards:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    stz.w OR_SIDE
OCA_side:
    ldx #0.w
    lda.w OR_SIDE
    beq +
    inx
+   lda.w OR_MASK,x                       ; fresh picks flash
    pha
    lda.w OT_PM,x
    eor #$FF.b
    and.w OR_MASK,x
    sta.w OT_TMP
    pla
    sta.w OT_PM,x
    lda #1.b
    sta.w OT_SETTLED,x
    stz.w OR_CARD
OCA_card:
    jsr OrSlot
    pha
    jsr OrderCardIndex
    tyx                                   ; X = card 0..5
    pla
    cmp.w OT_CT,x
    beq +
    pha
    lda.w OT_CT,x
    sta.w OT_CF,x
    pla
    sta.w OT_CT,x
    stz.w OT_CK,x
+   lsr.w OT_TMP
    bcc +
    lda.w OT_PHASE
    beq +
    lda #5.b
    sta.w OT_CL,x
+   lda.w OT_CL,x
    beq OCA_move
    dec a
    sta.w OT_CL,x
    bne OCA_busy
OCA_move:
    lda.w OT_CK,x
    cmp #5.b
    bcs OCA_line
    inc a
    sta.w OT_CK,x
OCA_busy:
    phx
    ldx #0.w
    lda.w OR_SIDE
    beq +
    inx
+   stz.w OT_SETTLED,x
    plx
OCA_line:
    lda.w OT_CT,x
    sta.b scr0
    lda.w OT_CL,x
    beq OCA_free
    lda.w OT_CK,x                         ; flashing in place
    bne +
    lda.w OT_CF,x
    sta.b scr0
+   bra OCA_rest
OCA_free:
    lda.w OT_CK,x
    beq OCA_rest
    cmp #5.b
    bcs OCA_rest
    lda.w OT_CF,x                         ; (from*3 + to)*4 + step-1
    asl a
    adc.w OT_CF,x
    adc.b scr0
    asl a
    asl a
    adc.w OT_CK,x
    dec a
    bra OCA_table
OCA_rest:
    lda.b scr0
    clc
    adc #36.b
OCA_table:
    stx.b scr2
    rep #$20
    .ACCU 16
    and #$00FF.w
    tax
    lda.l OrCardRow,x
    jsr OrSignExt
    sta.b scr1
    ldx.b scr2                            ; layer: where it goes, but one that
    sep #$20                              ;   leaves for the top does it behind
    .ACCU 8                               ;   the one that takes its place
    lda.w OT_CT,x
    bne +
    lda.w OT_CK,x
    cmp #2.b
    lda #0.b
    bcs +
    inc a
+   sta.w OT_LAY,x
    sep #$20
    .ACCU 8
    lda.w OT_PHASE                        ; entrance: they fall one by one
    bne OCA_put
    ldx.b scr2
    lda.w OT_CT,x
    rep #$20
    .ACCU 16
    and #$00FF.w
    asl a
    tax
    lda.w OT_T
    and #$00FF.w
    sec
    sbc.l OrCardStart,x
    bcs +
    lda #$7FFF.w
    bra OCA_drop
+   asl a                                 ; 4 rows a frame, past the slot by up
    asl a                                 ;   to 4, then back
    sec
    sbc #16.w
    bmi OCA_drop
    sbc #4.w
    bmi +
    cmp.b scr1
    beq +
    bcs OCA_put
+   clc
    adc #4.w
OCA_drop:
    sta.b scr1
OCA_put:
    rep #$20
    .ACCU 16
    lda.b scr2
    asl a
    tax
    ldy.b scr1
    lda.w OR_SIDE                         ; a card this team does not have
    and #$00FF.w
    phx
    tax
    sep #$20
    .ACCU 8
    lda.w OR_CARD
    cmp.w OR_SIZE,x
    plx
    bcc +
    ldy #$7FFF.w
+   rep #$20
    .ACCU 16
    tya
    sta.w OT_CY,x
    sep #$20
    .ACCU 8
    inc.w OR_CARD
    lda.w OR_CARD
    cmp #3.b
    bcs +
    jmp OCA_card
+   inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcs +
    jmp OCA_side
+   rts

; The photos' maps: a side is rebuilt when one of its cards moved, both when
; the panels did (a side takes a quarter of the frame).  A flattened
; picture and the maps do not fit in the same vblank: they take turns.
OrMaps:
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w OT_MSIDE
    lda.w OT_BX
    cmp.w OT_LB
    beq +
    lda #3.w                              ; both sides
    sta.w OT_MSIDE
    bra OMP_moved
+   ldx #0.w                              ; blue, then red
-   lda.w OT_CY,x
    cmp.w OT_LY,x
    bne +
    lda.w OT_CY+2,x
    cmp.w OT_LY+2,x
    bne +
    lda.w OT_CY+4,x
    cmp.w OT_LY+4,x
    bne +
    phx
    txa
    lsr a
    tax
    lda.w OT_LAY,x
    eor.w OT_LL,x
    sta.b scr0
    lda.w OT_LAY+1,x
    eor.w OT_LL+1,x
    ora.b scr0
    plx
    and #$FFFF.w
    beq OMP_same
+   lda.l OrSideBit,x
    ora.w OT_MSIDE
    sta.w OT_MSIDE
OMP_same:
    cpx #6.w
    beq +
    ldx #6.w
    bra -
+   lda.w OT_MSIDE
    bne OMP_moved
    sep #$20
    .ACCU 8
    stz.w OT_MLAST
    rts
OMP_moved:
    sep #$20
    .ACCU 8
    lda.w OT_MLAST
    beq OMP_draw
    stz.w OT_MLAST
    ldx #3.w
-   lda.w OT_GW,x
    beq +
    cmp.w OT_GH,x
    beq +
    rts                                   ; its turn
+   dex
    bpl -
OMP_draw:
    lda #1.b
    sta.w OT_MDIRTY
    sta.w OT_MLAST
    rep #$20
    .ACCU 16
    ldx #10.w
-   lda.w OT_CY,x
    sta.w OT_LY,x
    dex
    dex
    bpl -
    ldx #4.w
-   lda.w OT_LAY,x
    sta.w OT_LL,x
    dex
    dex
    bpl -
    lda.w OT_BX
    sta.w OT_LB
    lda.w OT_MSIDE
    cmp #3.w
    bne +
    jmp OMP_clear
+   ldy #0.w                              ; one side: its 12 columns
    lsr a
    bcs +
    ldy #40.w
+   ldx #12.w
-   lda #0.w
.REPT 56 INDEX K
    sta.w OW_MAP1+K*64,y
.ENDR
    iny
    iny
    dex
    beq OMP_cards
    jmp -
OMP_clear:
    lda #$8008.w                          ; clear both: one zero byte, fixed
    sta.l $4360
    lda #OrZero.w
    sta.l $4362
    lda #3584.w
    sta.l $4365
    lda #OW_MAP1.w
    sta.l $2181
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l $2183
    lda #:OrZero
    sta.l $4364
    jsr OrDmaGo
OMP_cards:
    lda #0.w                              ; the front layer last, on top
    sta.b scr6
OMP_pass:
    ldy #0.w
OMP_card:
    tya
    asl a
    tax
    lda.l OrCardSide,x
    and.w OT_MSIDE
    beq +
    lda.w OT_LAY,y
    and #$0002.w
    cmp.b scr6
    bne +
    phy
    jsr OrDrawCard
    ply
+   iny
    cpy #6.w
    bcc OMP_card
    lda.b scr6
    bne +
    lda #2.w
    sta.b scr6
    bra OMP_pass
+   rts

; Y = card.  12 rows of its tiles into the map of its layer, clipped.
OrDrawCard:
    tya
    asl a
    tax
    lda.w OT_CY,x
    cmp #$7FFF.w
    bne +
    rts
+   sta.b scr0                            ; row on screen
    lda.l OrCardWord,x
    sta.b scr1                            ; first tile of the row
    lda.w OT_LAY,y
    and #$0003.w
    asl a
    tax
    lda.l OrLayPrio,x
    ora.b scr1
    sta.b scr1
    lda.b scr0
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l OrLayBase,x
    sta.b scr2                            ; that row in the map
    tya
    asl a                                 ; carry clear from here: small numbers
    asl a
    asl a
    sta.b scr3
    asl a
    adc.b scr3
    tay                                   ; its spans
    lda #12.w
    sta.b scr3
ODC_row:
    lda.b scr0
    cmp #28.w
    bcc +
    jmp ODC_next
+   lda.w OW_SPAN,y
    and #$00FF.w
    sta.b scr4                            ; first column
    lda #0.w
    sec
    sbc.w OT_BX
    bmi +
    cmp.b scr4                            ; outside the screen up to here
    bcc +
    sta.b scr4
+   lda.w OW_SPAN+1,y
    and #$00FF.w
    sta.b scr5                            ; last + 1
    sec
    sbc.b scr4
    beq ODC_none
    bcs +
ODC_none:
    jmp ODC_next
+   eor #$FFFF.w                          ; 12 - columns
    clc
    adc #13.w
    asl a
    asl a                                 ; 4 bytes of code a column
    bit.b scr1
    bvs ODC_red
    adc #(ODC_left-1).w
    pha
    lda.b scr4
    clc
    adc.w OT_BX
    asl a
    clc
    adc.b scr2
    tax
    lda.b scr1
    clc
    adc.b scr5
    dec a                                 ; right to left
    rts                                   ; to ODC_left + 4*(12-columns)
ODC_red:
    adc #(ODC_right-1).w
    pha
    lda #32.w
    sec
    sbc.b scr5
    sec
    sbc.w OT_BX
    asl a
    clc
    adc.b scr2
    tax
    lda.b scr1
    clc
    adc.b scr4
    rts
ODC_left:
.REPT 12 INDEX K
    sta.w 22-K*2,x
    dec a
.ENDR
    bra ODC_next
ODC_right:
.REPT 12 INDEX K
    sta.w 22-K*2,x
    inc a
.ENDR
ODC_next:
    iny
    iny
    lda.b scr1
    clc
    adc #12.w
    sta.b scr1
    lda.b scr2
    clc
    adc #64.w
    sta.b scr2
    inc.b scr0
    dec.b scr3
    beq +
    jmp ODC_row
+   rts

; Carry set when card OR_INDEX (OR_SIDE/OR_CARD) is the one being offered.
; Preserves widths, clobbers A, X.
OrIsLit:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    ldx #0.w
    lda.w OR_SIDE
    beq +
    inx
+   lda.w OR_HUMAN,x
    beq OIL_no
    lda.w OR_COUNT,x
    cmp #3.b
    bcs OIL_no
    lda.w OR_CURSOR,x
    cmp.w OR_CARD
    bne OIL_no
    plp
    sec
    rts
OIL_no:
    plp
    clc
    rts

; Called only in vblank by FightPresentDispatch, not the battle renderer.
; OAMBUF itself goes out at the top of the NMI (FightNmi).
TeamOrderPresent:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda.w WN_ON
    beq +
    jmp WinnerPresent
+   lda.w OT_BRIGHT                       ; still loading: stay blank
    bne +
    lda.w OT_PHASE
    bne +
    jmp TOP_out
+   lda #$8F.b
    sta.l INIDISP
    lda #$80.b
    sta.l VMAIN
    lda #32.b                             ; six photo palettes, then OBJ 6 and 7
    ldx #OW_PAL.w
    ldy #192.w
    jsr OrCgram
    lda #224.b
    ldx #(OW_PAL+192).w
    ldy #64.w
    jsr OrCgram
    rep #$20
    .ACCU 16
    lda.w OT_QN
    and #$00FF.w
    beq TOP_maps
    dec a
    tay
TOP_picture:
    lda.w OT_QOBJ,y
    and #$00FF.w
    asl a
    tax
    phy
    tya
    asl a
    tay
    lda.w OT_QSRC,y
    sta.b scr0
    lda.l OrObjWidth,x
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b scr1
    lda.l OrObjVram,x
    sta.b scr2
    lda.l OrObjLines,x
    lsr a
    lsr a
    lsr a
    sta.b scr3
    jsr OrVramRows
    ply
    dey
    bpl TOP_picture
    stz.w OT_QN
TOP_maps:
    lda.w OT_BX                           ; the panels, when they moved
    cmp.w OT_BL
    beq +
    sta.w OT_BL
    clc
    adc #13.w
    asl a
    tax
    lda.l OrPanelMap,x
    sta.b scr0
    lda #1792.w
    sta.b scr1
    lda #OV_MAP3.w
    sta.b scr2
    sep #$20
    .ACCU 8
    lda #$7F.b
    jsr OrVramBank
+   sep #$20
    .ACCU 8
    lda.w OT_MDIRTY
    beq TOP_time
    stz.w OT_MDIRTY
    ldx #0.w
    lda.w OT_PHASE                        ; the exit sends the panels too: only
    cmp #2.b                              ;   the rows in use
    bne +
    ldx #6.w
+   rep #$20
    .ACCU 16
    lda #OW_MAP1.w
    sta.b scr0
    lda.l OrMapLen1,x
    sta.b scr1
    lda #OV_MAP1.w
    sta.b scr2
    jsr OrVram
    lda.l OrMapFrom2,x
    clc
    adc #OW_MAP2.w
    sta.b scr0
    lda.l OrMapLen2,x
    sta.b scr1
    lda.l OrMapFrom2,x
    lsr a
    clc
    adc #OV_MAP2.w
    sta.b scr2
    jsr OrVram
TOP_time:
    sep #$20
    .ACCU 8
    lda.w OT_TDIRTY
    beq TOP_regs
    stz.w OT_TDIRTY
    lda.w OT_SEC
    ldx #0.w
-   cmp #10.b
    bcc +
    sbc #10.b
    inx
    bra -
+   phx
    rep #$20
    .ACCU 16
    and #$00FF.w
    ldx #(OV_OBJ+$BE*16).w
    jsr OrDigit
    pla
    ldx #(OV_OBJ+$BC*16).w
    jsr OrDigit
TOP_regs:
    sep #$20
    .ACCU 8
    lda #$17.b
    sta.l TM
    lda #0.b
    sta.l $212D
    lda.l $213F                           ; how far past vblank this ran
    lda.l $2137
    lda.l $213D
    xba
    lda.l $213D
    and #1.b
    xba
    rep #$20
    .ACCU 16
    cmp #200.w
    bcs +
    adc #262.w
+   cmp.w OT_VEND
    bcc +
    sta.w OT_VEND
+   sep #$20
    .ACCU 8
    lda.w OT_BRIGHT
    bne +
    lda #$80.b
+   sta.l INIDISP
TOP_out:
    sep #$20
    .ACCU 8
    inc.b framecnt
    plp
    rtl

; A16 = digit, X = VRAM of its 2x2 tiles.
OrDigit:
    stx.b scr2
    xba
    lsr a                                 ; *128
    clc
    adc #(OW_PIECES+ORA_DIGIT).w
    sta.b scr0
    lda #64.w
    sta.b scr1
    lda #2.w
    sta.b scr3
    jmp OrVramRows

; A8 = 1 << Y (Y=0..2), preserve the side index X.
OrderBit:
    .ACCU 8
    phx
    tyx
    lda #1.b
    cpx #0.w
    beq OB_done
OB_shift:
    asl a
    dex
    bne OB_shift
OB_done:
    plx
    rts

; Photo and OBJ palettes for this frame.
OrPalettes:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w OT_FACEF                        ; the exit flashes every photo
    and #$00FF.w
    beq OPL_faces
    ldx #0.w
    dec a
    beq +
    lda #$7FFF.w
+
-   sta.w OW_PAL,x
    inx
    inx
    cpx #192.w
    bcc -
    jmp OPL_art
OPL_faces:
    sep #$20
    .ACCU 8
    stz.w OR_SIDE
OPL_side:
    stz.w OR_CARD
OPL_card:
    jsr OrderCardIndex
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w OR_INDEX
    and #$00FF.w
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b scr1                            ; card*32
    lda.w OT_CL,y
    and #$00FF.w
    beq OPL_plain
    cmp #3.w                              ; 4,3 black; 2,1 white
    lda #0.w
    bcs +
    lda #$7FFF.w
+   ldy.b scr1
    ldx #16.w
-   sta.w OW_PAL,y
    iny
    iny
    dex
    bne -
    bra OPL_next
OPL_plain:
    lda.w OT_CK,y                         ; lit only once in front
    and #$00FF.w
    cmp #5.w
    bcc OPL_dim
    jsr OrIsLit
    bcc OPL_dim
    lda.b scr1
    clc
    adc #OW_LIT.w
    bra OPL_copy
OPL_dim:
    lda.b scr1
    clc
    adc #OW_DIM.w
OPL_copy:
    tax
    lda.b scr1
    clc
    adc #OW_PAL.w
    tay
    lda #31.w
    mvn $7E,$7E
OPL_next:
    sep #$20
    .ACCU 8
    inc.w OR_CARD
    lda.w OR_CARD
    cmp #3.b
    bcc OPL_card
    inc.w OR_SIDE
    lda.w OR_SIDE
    cmp #2.b
    bcc OPL_side
OPL_art:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #62.w
-   lda.l OrPalObj,x
    sta.w OW_PAL+192,x
    dex
    dex
    bpl -
    lda.w OT_PALF                         ; flash: title and VS in the exit,
    and #$00FF.w                          ;   the boxes in the entrance
    beq OPL_wire
    dec a
    beq +
    lda #$7FFF.w
+   tay
    ldx #0.w
    lda.w OT_PHASE
    and #$00FF.w
    bne +
    ldx #32.w
+   lda #16.w
    sta.b scr0
    tya
-   sta.w OW_PAL+192,x
    inx
    inx
    dec.b scr0
    bne -
    rts
OPL_wire:
    lda.w OT_WIRE                         ; VS outline: colours 1 big, 2 small
    and #$00FF.w
    beq OPL_out
    asl a
    asl a
    tax
    lda.l ((OrWirePal-4)&$FFFFFF).l,x
    sta.w OW_PAL+226
    lda.l ((OrWirePal-2)&$FFFFFF).l,x
    sta.w OW_PAL+228
OPL_out:
    rts

; ---- sprites ----------------------------------------------------------------
; A16 = list, OT_OX/OT_OY = origin, OT_OA = attribute.
OrSpr:
    sta.b scr2
    sep #$20
    .ACCU 8
    lda #:OrSprBox1
    sta.b scr2+2
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.b [scr2]
    and #$00FF.w
    sta.b scr5
    ldy #1.w
    lda.w OT_OY
    cmp #$0100.w
    bcs OSP_loop
    xba
    ora.w OT_OX
    sta.b scr0                            ; y:x, one addition per sprite
    lda.w OT_OX
    cmp #153.w                            ; 13 tiles from here still fit
    bcs OSP_loop
    lda.w OT_OA
    xba
    sta.w OT_TMP
    lda.w OT_ON
    tax
    clc
    adc.b scr5
    cmp #129.w
    bcs OSP_out
    sta.w OT_ON
    txa
    asl a
    asl a
    tax
OSP_fast:
    lda.b [scr2],y
    clc
    adc.b scr0
    sta.w OAMBUF,x
    iny
    iny
    lda.b [scr2],y
    bmi OSP_big
    ora.w OT_TMP
    sta.w OAMBUF+2,x
    lda #0.w
    bra OSP_high
OSP_big:
    and #$7FFF.w
    ora.w OT_TMP
    sta.w OAMBUF+2,x
    lda #2.w
OSP_high:
    iny
    iny
    phx
    pha
    txa
    lsr a
    lsr a
    tax
    pla
    sep #$20
    .ACCU 8
    sta.w OW_OHI,x
    rep #$20
    .ACCU 16
    plx
    inx
    inx
    inx
    inx
    dec.b scr5
    bne OSP_fast
OSP_out:
    rts
OSP_loop:
    lda.b [scr2],y
    and #$00FF.w
    clc
    adc.w OT_OX
    sta.b scr0
    clc
    adc #31.w
    cmp #287.w
    bcs OSP_skip
    iny
    lda.b [scr2],y
    dey
    and #$00FF.w
    clc
    adc.w OT_OY
    sta.b scr1
    clc
    adc #31.w
    cmp #255.w
    bcs OSP_skip
    ldx.w OT_ON
    cpx #128.w
    bcs OSP_skip
    sep #$20
    .ACCU 8
    iny
    iny
    iny
    lda.b [scr2],y                        ; size bit 7 -> OAM high bit 1,
    asl a
    lda.b scr0+1                          ;   x bit 8 -> bit 0
    and #1.b
    bcc +
    ora #2.b
+   sta.w OW_OHI,x
    rep #$20
    .ACCU 16
    txa
    asl a
    asl a
    tax
    sep #$20
    .ACCU 8
    lda.b scr0
    sta.w OAMBUF,x
    lda.b scr1
    sta.w OAMBUF+1,x
    lda.b [scr2],y
    and #$01.b
    ora.w OT_OA
    sta.w OAMBUF+3,x
    dey
    lda.b [scr2],y
    sta.w OAMBUF+2,x
    dey
    dey
    rep #$20
    .ACCU 16
    inc.w OT_ON
OSP_skip:
    iny
    iny
    iny
    iny
    dec.b scr5
    bne OSP_loop
    rts

OrSprites:
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w OT_ON
    ; numbers of the cards at rest
    lda.w OT_PHASE
    and #$00FF.w
    beq OSS_boxes
    cmp #2.w
    bne +
    lda.w OT_T
    and #$00FF.w
    cmp #5.w
    bcs OSS_boxes
+   lda #$003E.w
    sta.w OT_OA
    ldx #0.w
OSS_num_side:
    lda.w OT_SETTLED,x
    and #$00FF.w
    beq OSS_num_next
    lda.w OR_COUNT,x
    and #$00FF.w
    beq OSS_num_next
    phx
    sep #$20
    .ACCU 8
    cmp.w OR_SIZE,x                       ; a boss has fewer than three
    bcc +
    lda.w OR_SIZE,x
+   rep #$20
    .ACCU 16
    and #$00FF.w
    sta.b scr6
    txa                                   ; side*3 lists
    sta.b scr4
    asl a
    adc.b scr4
    asl a
    sta.b scr4
    ldy #6.w
    cpx #0.w
    beq +
    ldy #230.w
+   sty.w OT_OX
    ldx #0.w
OSS_num:
    lda.l OrSlotY,x
    clc
    adc #4.w
    sta.w OT_OY
    phx
    txa
    clc
    adc.b scr4
    tax
    lda.l OrNumLists,x
    jsr OrSpr
    plx
    inx
    inx
    dec.b scr6
    bne OSS_num
    plx
OSS_num_next:
    inx
    cpx #2.w
    bcc OSS_num_side
OSS_boxes:
    ; The wire and VS go before the boxes: where all three meet (lines 176-179)
    ; there are more than 34 tiles, the PPU drops the first sprites of the
    ; list, and VS is empty there.
    lda #$003E.w
    sta.w OT_OA
    lda.w OT_WIRE
    and #$00FF.w
    beq +
    lda #83.w
    sta.w OT_OX
    lda #114.w
    sta.w OT_OY
    lda #OrSprWire.w
    jsr OrSpr
+   lda #$003C.w
    sta.w OT_OA
    lda.w OT_GH+3
    and #$00FF.w
    beq +
    lda #95.w
    sta.w OT_OX
    lda #124.w
    sta.w OT_OY
    lda #OrSprVs.w
    jsr OrSpr
+   lda #176.w
    sta.w OT_OY
    lda #$003E.w
    sta.w OT_OA
    lda.w OT_GH
    and #$00FF.w
    beq +
    lda.w OT_BOXX
    sta.w OT_OX
    lda #OrSprBox1.w
    jsr OrSpr
+   lda.w OT_GH+1
    and #$00FF.w
    beq +
    lda #152.w
    sec
    sbc.w OT_BOXX
    sta.w OT_OX
    lda #OrSprBox2.w
    jsr OrSpr
+   lda #$003C.w
    sta.w OT_OA
    lda.w OT_GH+2
    and #$00FF.w
    beq +
    lda #81.w
    sta.w OT_OX
    lda #12.w
    sta.w OT_OY
    lda #OrSprTitle.w
    jsr OrSpr
+   lda.w OT_PHASE                        ; TIME: from the selection on
    and #$00FF.w
    beq OSS_end
    cmp #2.w
    bne +
    lda.w OT_T
    and #$00FF.w
    cmp #5.w
    bcs OSS_end
+   lda #112.w
    sta.w OT_OX
    lda #186.w
    sta.w OT_OY
    lda #OrSprTime.w
    jsr OrSpr
OSS_end:
    ; switch off what the last frame used beyond these, pack the high table
    lda.w OT_ON
    tay
    asl a
    asl a
    tax
-   cpy.w OT_OLDN
    bcs +
    lda #$F000.w
    sta.w OAMBUF,x
    sep #$20
    .ACCU 8
    lda #0.b
    sta.w OW_OHI,y
    rep #$20
    .ACCU 16
    iny
    inx
    inx
    inx
    inx
    bra -
+   lda.w OT_ON
    sta.w OT_OLDN
    tya                                   ; the longer of the two counts
    clc
    adc #3.w
    lsr a
    lsr a
    sta.b scr0
    ldx #0.w
    ldy #0.w
-   lda.w OW_OHI+2,x                      ; bits 0-1 of each byte
    asl a
    asl a
    asl a
    asl a
    ora.w OW_OHI,x
    sta.b scr1
    xba
    asl a
    asl a
    ora.b scr1
    sep #$20
    .ACCU 8
    sta.w OAMHI,y
    rep #$20
    .ACCU 16
    inx
    inx
    inx
    inx
    iny
    cpy.b scr0
    bcc -
    rts

; ---- software zoom ----------------------------------------------------------
; Redraw one picture whose wanted state changed, in turns.
OrGfxTick:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda #4.b
    sta.w OT_TMP
OGT_loop:
    rep #$20
    .ACCU 16
    lda.w OT_RR
    inc a
    and #3.w
    sta.w OT_RR
    tax
    sep #$20
    .ACCU 8
    lda.w OT_GW,x
    beq OGT_none
    cmp.w OT_GH,x
    beq OGT_next
    lda.w OT_QN                           ; one a frame: more would overrun
    bne OGT_next                          ;   the vblank and drop frames
    lda.w OT_GW,x
    sta.w OT_GH,x
    jsr OrGfxDraw
    sep #$20
    .ACCU 8
    bra OGT_next
OGT_none:
    stz.w OT_GH,x
OGT_next:
    dec.w OT_TMP
    bne OGT_loop
    rts

; A8 = state (1-63 height, 64 whole, 65 black, 66 white), X = object.
OrGfxDraw:
    sta.w OT_H
    stz.w OT_H+1
    stx.w OT_OBJ
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w OT_QN
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    txa
    sta.w OT_QOBJ,y
    rep #$20
    .ACCU 16
    txa
    asl a
    tax
    lda.l OrObjSrc,x
    cpx #4.w
    bcs OGD_src
    sta.w OT_SRC                          ; boxes: + shown*2080
    phy
    ldy.w OT_OBJ
    lda.w OT_BV,y
    ply
    and #$0003.w
    beq OGD_box
-   pha
    lda.w OT_SRC
    clc
    adc #ORA_BOX1_LEN.w
    sta.w OT_SRC
    pla
    dec a
    bne -
OGD_box:
    lda.w OT_SRC
OGD_src:
    sta.w OT_SRC
    lda.w OT_H
    cmp #64.w
    bne OGD_redraw
    lda.w OT_SRC                          ; whole: straight from the source
OGD_direct:
    jsr OGD_queue
    rts
OGD_redraw:
    cmp #66.w
    bne +
    cpx #4.w
    bcs +
    lda #OW_BOXW.w                        ; white box: ready since the load
    bra OGD_direct
+
    lda #OW_STAGE.w
    cpy #0.w
    beq +
    lda #(OW_STAGE+$840).w
+   sta.w OT_DST
    jsr OGD_queue
    lda.w OT_H
    cmp #65.w
    bcs +
    jmp OrSquash
+   bne +
    cpx #4.w
    bcc OrBoxBlack
+   jmp OrSilhouette
OGD_queue:
    pha
    tya
    asl a
    tay
    pla
    sta.w OT_QSRC,y
    sep #$20
    .ACCU 8
    inc.w OT_QN
    rep #$20
    .ACCU 16
    rts

; The boxes' own silhouette is ready in OW_BOXW (white); black keeps plane 0.
OrBoxBlack:
    ldx #OW_BOXW.w
    ldy.w OT_DST
    lda #65.w
    sta.b scr3
OBB_tile:
.REPT 8 INDEX K
    lda.w K*2,x
    and #$00FF.w
    sta.w K*2,y
.ENDR
    lda #0.w
.REPT 8 INDEX K
    sta.w K*2+16,y
.ENDR
    txa
    clc
    adc #32.w
    tax
    tya
    clc
    adc #32.w
    tay
    dec.b scr3
    bne OBB_tile
    rts

OrBoxWhite:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0.w
    lda.l OrObjSrc,x
    sta.w OT_SRC
    lda #OW_BOXW.w
    sta.w OT_DST
    lda #66.w
; A = 65/66, X = object*2.  Silhouette: colour 1 (black) or 15 (white) wherever there is a pixel.
OrSilhouette:
    ldy #$FFFF.w
    sty.b scr1
    sty.b scr2
    cmp #66.w
    beq +
    ldy #$00FF.w
    sty.b scr1
    stz.b scr2
+
    lda.l OrObjTiles,x
    sta.b scr3
    ldx.w OT_SRC
    ldy.w OT_DST
OSI_tile:
.REPT 8 INDEX K
    lda.w K*2,x
    ora.w K*2+16,x
    sta.b scr0
    xba
    ora.b scr0
    and.b scr1
    sta.w K*2,y
    and.b scr2
    sta.w K*2+16,y
.ENDR
    txa
    clc
    adc #32.w
    tax
    tya
    clc
    adc #32.w
    tay
    dec.b scr3
    beq +
    jmp OSI_tile
+   rts

; OT_H lines out of the picture's own, centred.
OrSquash:
    lda.l OrObjRowTab,x
    sta.w OT_TAB
    lda.l OrObjLines,x
    sta.w OT_ROW                          ; output lines left
    lda.l OrObjHeight,x
    sta.b scr0
    sec
    sbc.w OT_H
    lsr a
    sta.w OT_TOP
    lda.b scr0
    xba
    sta.l $4204                           ; height*256 / wanted
    sep #$20
    .ACCU 8
    lda.w OT_H
    sta.l $4206
    rep #$20
    .ACCU 16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l $4214
    sta.w OT_STEP
    lsr a
    sta.w OT_ACC
OSQ_line:
    ldx.w OT_TAB
    lda.l OrRowBox,x
    clc
    adc.w OT_DST
    tay
    lda.w OT_TOP
    beq OSQ_in
    dec.w OT_TOP
OSQ_blank:
    jsr OrLineBlank
    bra OSQ_next
OSQ_in:
    lda.w OT_H
    beq OSQ_blank
    dec.w OT_H
    lda.w OT_OBJ                          ; source line = accumulator / 256
    asl a
    tax
    lda.w OT_ACC
    xba
    and #$00FF.w
    asl a
    clc
    adc.l OrObjRowTab,x
    tax
    lda.w OT_ACC
    clc
    adc.w OT_STEP
    sta.w OT_ACC
    lda.l OrRowBox,x
    clc
    adc.w OT_SRC
    tax
    jsr OrLineCopy
OSQ_next:
    inc.w OT_TAB
    inc.w OT_TAB
    dec.w OT_ROW
    bne OSQ_line
    rts

; One pixel line of a picture 13, 12 or 9 tiles wide: X -> Y.
OrLineCopy:
    lda.w OT_OBJ
    cmp #2.w
    bcc OLC_13
    beq OLC_12
    jmp OLC_9
OLC_13:
    lda.w 12*32,x
    sta.w 12*32,y
    lda.w 12*32+16,x
    sta.w 12*32+16,y
OLC_12:
.REPT 3 INDEX K
    lda.w (11-K)*32,x
    sta.w (11-K)*32,y
    lda.w (11-K)*32+16,x
    sta.w (11-K)*32+16,y
.ENDR
OLC_9:
.REPT 9 INDEX K
    lda.w (8-K)*32,x
    sta.w (8-K)*32,y
    lda.w (8-K)*32+16,x
    sta.w (8-K)*32+16,y
.ENDR
    rts

OrLineBlank:
    lda.w OT_OBJ
    cmp #2.w
    lda #0.w
    bcs OLB_12
    sta.w 12*32,y
    sta.w 12*32+16,y
OLB_12:                                   ; (the VS is 9 wide: its next row is
.REPT 12 INDEX K                          ;   drawn later, the last one spills
    sta.w K*32,y                          ;   into the gap between buffers)
    sta.w K*32+16,y
.ENDR
    rts

; ---- the .msu block (tools/build_pics.py) ------------------------------------
; A16/X16 = low/high word of an offset in the block: seek there and wait.  The
; game's own readers are told that the port moved.
PicSeek:
    .ACCU 16
    .INDEX 16
    clc
    adc #((PIC_SLICE&1)*$8000).w
    sta.b scr0
    txa
    adc #(PIC_SLICE>>1).w
    sta.b scr1
    stz.w MS_SEEK_STATE
    stz.w MS_PORT_VALID
    lda #$FFFF.w
    sta.w MV_SEEK+2
    jsr PicWait                           ; a seek over another one is lost
    sep #$20
    .ACCU 8
    lda.b scr0
    sta.l MSU_STAT
    lda.b scr0+1
    sta.l MSU_DATA
    lda.b scr1
    sta.l $2002
    lda.b scr1+1
    sta.l $2003
    rep #$20
    .ACCU 16
PicWait:
    sep #$20
    .ACCU 8
    ldx #0.w
    ldy #8.w                              ; seconds, at worst
-   lda.l MSU_STAT
    bpl +
    dex
    bne -
    dey
    bne -
+   rep #$20
    .ACCU 16
    rts

; The next A bytes of the .msu go to VRAM word Y.  Forced blank.
PicVram:
    sta.l $4365
    tya
    sta.l VMADDL
    lda #$1809.w                          ; fixed source, two registers
    bra PicDma
; The next A bytes go to X in WRAM, bank Y (0 = $7E, 1 = $7F).
PicRam:
    sta.l $4365
    txa
    sta.l $2181
    tya
    sep #$20
    .ACCU 8
    sta.l $2183
    rep #$20
    .ACCU 16
    lda #$8008.w
PicDma:
    sta.l $4360
    lda #$2001.w
    sta.l $4362
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l $4364
    lda #$80.b
    sta.l VMAIN
    jmp OrDmaGo

; A8 = fighter, X = offset in its record.
PicFighter:
    .ACCU 8
    cmp #PIC_COUNT.b
    bcc +
    lda #0.b
+   rep #$20
    .ACCU 16
    and #$00FF.w
    clc
    adc #(PIC_CHARS>>16).w
    phx
    tax
    pla
    jmp PicSeek

; A = first word address, Y = bytes: zeros.
OrClearVram:
    sta.l VMADDL
    lda #$1809.w
    sta.l $4360
    lda #OrZero.w
    sta.l $4362
    tya
    sta.l $4365
    sep #$20
    .ACCU 8
    lda #:OrZero
    sta.l $4364
    lda #$80.b
    sta.l VMAIN
    jmp OrDmaGo

; Red copy of scr1 bytes of blue tiles: scr0 -> scr2 ($7E).  Plane 3 on
; wherever the pixel is not transparent.
OrMakeRed:
    ldx.b scr0
    ldy.b scr2
OMR_tile:
    lda #8.w
    sta.b scr3
OMR_row:
    lda.w $0000,x
    sta.w $0000,y
    ora.w $0010,x
    sta.b scr4
    xba
    ora.b scr4
    and #$FF00.w
    ora.w $0010,x
    sta.w $0010,y
    inx
    inx
    iny
    iny
    dec.b scr3
    bne OMR_row
    txa
    clc
    adc #16.w
    tax
    tya
    clc
    adc #16.w
    tay
    lda.b scr1
    sec
    sbc #32.w
    sta.b scr1
    bne OMR_tile
    rts

; Everything in VRAM/CGRAM, under the forced blank PpuInit left on.
OrderLoad:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #$0000.w                          ; the empty tile, the photos' maps and
    ldy #$0020.w                          ;   the OBJ tiles
    jsr OrClearVram
    lda #OV_MAP1.w
    ldy #$1000.w
    jsr OrClearVram
    lda #OV_OBJ.w
    ldy #$4000.w
    jsr OrClearVram
    lda #(PIC_ORDER_OBJ&$FFFF).w            ; three blocks in a row
    ldx #(PIC_ORDER_OBJ>>16).w
    jsr PicSeek
    lda #ORA_PIECES_LEN.w
    ldx #OW_PIECES.w
    ldy #0.w
    jsr PicRam
    lda #ORA_BG3_LEN.w
    ldy #OV_CHR3.w
    jsr PicVram
    lda #ORA_MAPS_LEN.w
    ldx #OF_MAPS.w
    ldy #1.w
    jsr PicRam
    ; TIME and VS outline
    lda #(OW_PIECES+ORA_LABEL).w
    sta.b scr0
    lda #ORA_LABEL_LEN.w
    sta.b scr1
    lda #(OV_OBJ+$AC*16).w
    sta.b scr2
    jsr OrVram
    lda #(OW_PIECES+ORA_WIRE).w
    sta.b scr0
    lda #(12*32).w
    sta.b scr1
    lda #OV_OBJ.w
    sta.b scr2
    lda #9.w
    sta.b scr3
    jsr OrVramRows
    ; numbers: blue, then the red copy
    lda #(OW_PIECES+ORA_NUM).w
    ldx #0.w
    jsr OrLoadNumbers
    lda #(OW_PIECES+ORA_NUM).w
    sta.b scr0
    lda #OW_STAGE.w
    sta.b scr2
    lda #ORA_NUM_LEN.w
    sta.b scr1
    jsr OrMakeRed
    lda #OW_STAGE.w
    ldx #6.w
    jsr OrLoadNumbers
    lda #OW_PIECES.w                      ; BOX1..BOX3
    sta.b scr0
    lda #OW_RED.w
    sta.b scr2
    lda #(ORA_BOX1_LEN*3).w
    sta.b scr1
    jsr OrMakeRed
    jsr OrLoadPhotos
    ldx #62.w                             ; panel palettes, 32 colours
-   lda.l OrPalBg3,x
    sta.w OW_PAL,x
    dex
    dex
    bpl -
    sep #$20
    .ACCU 8
    lda #0.b
    ldx #OW_PAL.w
    ldy #64.w
    jsr OrCgram
    lda #$23.b                            ; OBJ 8x8/32x32, tiles at $6000
    sta.l OBSEL
    lda #(OV_MAP1>>10<<2).b
    sta.l BG1SC
    lda #(OV_MAP2>>10<<2).b
    sta.l BG2SC
    lda #(OV_MAP3>>10<<2).b
    sta.l BG3SC
    lda #0.b
    sta.l BG12NBA
    lda #(OV_MAP3>>12).b
    sta.l BG34NBA
; BG1-BG3 at x 0, with their line 0 on the first visible line.  A8.
OrScrollHome:
    lda #0.b
    sta.l $210D
    sta.l $210D
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.l $2111
    sta.l $2111
    lda #$FF.b
    sta.l $210E
    sta.l $210E
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.l $2112
    sta.l $2112
    rts

; A = three 3x4-tile numbers in $7E, X = first entry of OrNumVram.
OrLoadNumbers:
    .ACCU 16
    sta.b scr0
    ldy #3.w
OLN_one:
    lda.l OrNumVram,x
    sta.b scr2
    lda #96.w
    sta.b scr1
    lda #4.w
    sta.b scr3
    jsr OrVramRows
    inx
    inx
    dey
    bne OLN_one
    rts

; Six photos: palette (and a darkened copy), 144 tiles, the spans of the rows.
OrLoadPhotos:
    stz.w OT_TMP
OLF_card:
    ldy.w OT_TMP
    sep #$20
    .ACCU 8
    lda.w OR_TEAM,y
    ldx #0.w
    jsr PicFighter
    lda.w OT_TMP                          ; card*32
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #OW_LIT.w
    tax
    phx
    lda #32.w
    ldy #0.w
    jsr PicRam
    lda.w OT_TMP                          ; + card*144 tiles
    xba
    sta.b scr0                            ; *256
    asl a
    asl a
    asl a
    clc
    adc.b scr0                            ; *2304
    adc #OV_CARDS.w
    tay
    lda #4608.w
    jsr PicVram
    lda.w OT_TMP
    asl a
    asl a
    asl a
    sta.b scr0
    asl a
    adc.b scr0
    adc #OW_SPAN.w
    tax
    lda #24.w
    ldy #0.w
    jsr PicRam
    plx
    ldy #16.w
-   lda.w $0000,x
    lsr a
    and #$3DEF.w
    sta.w OW_DIM-OW_LIT,x
    inx
    inx
    dey
    bne -
    inc.w OT_TMP
    lda.w OT_TMP
    cmp #6.w
    bcc OLF_card
    rts

; ---------------------------------------------------------------------------
; WINNER, the arcade's screen after a battle, in the same gamestate.
;   BG2  the wall, green and then the side's colour (three palettes)
;   BG1  the winner's photo, 144x120, sliding in from the right
;   OBJ  the message panel, 24 sprites 16x16/32x32
;   BG3  the message, already drawn: 30x5 tiles in the player's language
; The two white streaks are window tables, one a frame, that uncover a plain
; backdrop (HDMA 3 and 4).  Frames count from the arcade's black start.
; ---------------------------------------------------------------------------
.DEFINE WT_WALL     91                    ; white, then the wall comes out of it
.DEFINE WT_PHOTO    172
.DEFINE WT_COLOUR   201
.DEFINE WT_TEXT     216
.DEFINE WT_TEXTEND  338
.DEFINE WT_CLOSE    406
.DEFINE WT_FADE     426
.DEFINE WT_END      438

; Carry set when the match just decided gets this screen (not a draw).  A8.
WinnerWanted:
    .ACCU 8
    lda.b nextflag
    cmp #2.b
    bne WNW_no
    lda.b msuok
    beq WNW_no
    lda.b wins1
    cmp.b wins2
    beq WNW_no
    sec
    rts
WNW_no:
    clc
    rts

; StageCenterFar: carry set = no stage behind it, only darkness.  A8.
WinnerBlankFar:
    jsr WinnerWanted
    bcc +
    lda #0.b
    sta.l HDMAEN
    lda #$8F.b
    sta.l INIDISP
    sec
+   rtl

; ShowTitle, once W.mid is loaded.  A8.
WinnerEnterFar:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    jsr WinnerWanted
    bcs +
    rtl
+   lda #GS_TEAM_ORDER.b
    sta.b gamestate
    lda #0.b
    sta.l NMITIMEN
    sta.l HDMAEN
    jsl OrderCall_Init                    ; leaves the screen blank
    sep #$20
    .ACCU 8
    lda #1.b
    sta.b winvoice                        ; the announcer, when W.mid is ready
    sta.w WN_ON
    stz.w OR_ACTIVE
    ldx #0.w
    lda.b wins1
    cmp.b wins2
    bcs +
    inx
+   txa
    sta.w WN_SIDE
    rep #$20
    .ACCU 16
    stz.w WN_T
    stz.w WN_LAYERS                       ; and WN_PIC
    stz.w WN_WHITE                        ; and WN_BRIGHT
    stz.w WN_BUF
    jsr WinnerLoad
    sep #$20
    .ACCU 8
    lda.l $004210
    lda #$81.b
    sta.l NMITIMEN
    rtl

WinnerLoad:
    .ACCU 16
    lda #$4000.w                          ; empty tiles of BG1 and BG3, maps
    ldy #$0020.w
    jsr OrClearVram
    lda #$50F0.w
    ldy #$0020.w
    jsr OrClearVram
    lda #$3800.w
    ldy #$1000.w
    jsr OrClearVram
    lda #$5800.w
    ldy #$1000.w
    jsr OrClearVram
    lda #(PIC_WALL&$FFFF).w               ; five blocks in a row
    ldx #(PIC_WALL>>16).w
    jsr PicSeek
    lda #28672.w
    ldy #0.w
    jsr PicVram
    lda #(96+32).w                        ; three walls and the panel
    ldx #OW_WPAL.w
    ldy #0.w
    jsr PicRam
    lda #6144.w
    ldy #$6000.w
    jsr PicVram
    lda #WIN_STREAKS_LEN.w
    ldx #OF_MAPS.w
    ldy #1.w
    jsr PicRam
    jsr WinnerFighter
    ldx #PIC_WINPIC.w
    jsr PicFighter
    lda #32.w
    ldx #(OW_WPAL+128).w
    ldy #0.w
    jsr PicRam
    lda #8640.w
    ldy #$4010.w
    jsr PicVram
    ; the message: one of four, in the language of the options
    lda.w Q_LANG
    and #$0007.w
    cmp #5.w
    bcc +
    lda #0.w
+   asl a
    asl a
    sta.b scr0
    lda.b rng
    and #$0003.w
    ora.b scr0
    asl a
    tax
    lda.l OrQuoteOfs,x
    tax
    phx
    jsr WinnerFighter
    plx
    jsr PicFighter
    lda #PIC_QUOTE_LEN.w
    ldy #$5100.w
    jsr PicVram
    ; maps
    lda #$3800.w                          ; the wall, tile by tile, palette 2
    sta.l VMADDL
    lda #$0800.w
-   sta.l VMDATAL
    inc a
    cmp #($0800+896).w
    bcc -
    lda #$3C00.w
    sta.l VMADDL
    lda #$001F.w                          ; BG3: empty
    ldx #1024.w
-   sta.l VMDATAL
    dex
    bne -
    ldx #($3C00+21*32+1).w                ; 5 rows of 30, priority 1
    lda #$2020.w
-   pha
    txa
    sta.l VMADDL
    clc
    adc #32.w
    tax
    pla
    ldy #30.w
--  sta.l VMDATAL
    inc a
    dey
    bne --
    cmp #($2020+150).w
    bcc -
    ldx #($5800+7*32+7).w                 ; 15 rows of 18, palette 1
    lda #$0401.w
-   pha
    txa
    sta.l VMADDL
    clc
    adc #32.w
    tax
    pla
    ldy #18.w
--  sta.l VMDATAL
    inc a
    dey
    bne --
    cmp #($0401+270).w
    bcc -
    ; colours: message (0), photo (1), green wall (2), panel (OBJ 0)
    ldx #6.w
-   lda.l WinTextPal,x
    sta.w OW_WPAL+160,x
    dex
    dex
    bpl -
    sep #$20
    .ACCU 8
    lda #0.b
    ldx #(OW_WPAL+160).w
    ldy #8.w
    jsr OrCgram
    lda #16.b
    ldx #(OW_WPAL+128).w
    ldy #32.w
    jsr OrCgram
    lda #32.b
    ldx #OW_WPAL.w
    ldy #32.w
    jsr OrCgram
    lda #128.b
    ldx #(OW_WPAL+96).w
    ldy #32.w
    jsr OrCgram
    lda #$63.b                            ; OBJ 16x16/32x32, tiles at $6000
    sta.l OBSEL
    lda #($5800>>8|1).b                   ; 64x32: the photo waits outside
    sta.l BG1SC
    lda #($3800>>8).b
    sta.l BG2SC
    lda #($3C00>>8).b
    sta.l BG3SC
    lda #$04.b
    sta.l BG12NBA
    lda #$05.b
    sta.l BG34NBA
    jsr OrScrollHome
    lda #3.b                              ; photo on lines 52-171
    sta.l $210E
    lda #0.b
    sta.l $210E
    lda #$FB.b                            ; message on lines 172-211
    sta.l $2112
    lda #$FF.b
    sta.l $2112
    lda #0.b                              ; windows: 1 only
    sta.l $2123
    sta.l $2124
    sta.l $212A
    sta.l $212B
    sta.l $212D
    sta.l $212F
    lda #$10.b                            ; it cuts OBJ
    sta.l $212E
    lda #$23.b                            ; panel: hidden outside.  Colours:
    sta.l $2125                           ;   black outside (CGWSEL)
    ldx #0.w                              ; HDMA 3: window; 4: backdrop colour
    lda #$01.b
    sta.l $4330
    lda #$26.b
    sta.l $4331
    lda #$03.b
    sta.l $4340
    lda #$21.b
    sta.l $4341
    lda #$7F.b
    sta.l $4344
    rep #$20
    .ACCU 16
    rts

; A8 = the winner's fighter id.
WinnerFighter:
    sep #$20
    .ACCU 8
    lda.b wins1
    cmp.b wins2
    lda.b sel1
    bcs +
    lda.b sel2
+   rts

WinTextPal: .dw $0000,$7FFF,$6F16,$660C

WinnerTick:
    .ACCU 8
    lda.b winvoice                        ; the module's effects load a few
    beq +                                 ;   frames after the song
    lda.l $7E46F8
    bne +
    stz.b winvoice
    lda.w UI_SFXLOAD
    beq +
    lda #SFX_WIN.b
    jsl OptCall_SfxPlay
+   rep #$20
    .ACCU 16
    lda FP+F_JOYPR                        ; a button skips the long opening
    ora FP+F_JOYPR+FP2OFS
    and #(JOY_A|JOY_X|JOY_Y|JOY_ST).w
    beq +
    lda.w WN_T
    cmp #(WT_PHOTO-1).w
    bcs +
    lda #(WT_PHOTO-1).w
    sta.w WN_T
+   inc.w WN_T
    lda.w WN_T
    cmp #WT_END.w
    bcc +
    jmp WinnerLeave
+   tax
    sep #$20
    .ACCU 8
    stz.w WN_PIC
    stz.w WN_WHITE
    lda #15.b
    sta.w WN_BRIGHT
    cpx #WT_WALL.w
    bcs WNT_wall
    stz.w WN_LAYERS                       ; black, or a streak across it
    lda.l WinShow,x
    cmp #255.b
    beq WNT_white
    sta.w WN_PIC
    rtl
WNT_white:
    ldx #WT_WALL.w
WNT_wall:
    lda #$02.b
    sta.w WN_LAYERS
    rep #$20
    .ACCU 16
    txa                                   ; out of the white, 1 step a frame
    sec
    sbc #(WT_WALL+32).w
    bcs +
    eor #$FFFF.w
    sep #$20
    .ACCU 8
    sta.w WN_WHITE
    rtl
+   cpx #WT_PHOTO.w
    bcs +
    sep #$20
    .ACCU 8
    rtl
    .ACCU 16
+   lda #$0003.w
    sta.w WN_LAYERS
    txa
    sec
    sbc #WT_PHOTO.w
    cmp #12.w
    bcc +
    lda #11.w
+   phx
    tax
    lda.l WinSlide,x
    and #$00FF.w
    sta.w WN_SLIDE
    plx
    cpx #(WT_COLOUR+1).w                  ; the panel opens in 16 steps
    bcc WNT_done
    cpx #(WT_CLOSE+7).w
    bcs WNT_fade
    stx.w WN_TMP
    jsr WinnerBoard
    ldx.w WN_TMP
    sep #$20
    .ACCU 8
    lda #$13.b
    cpx #WT_TEXT.w
    bcc +
    cpx #WT_TEXTEND.w
    bcs +
    ora #$04.b
+   sta.w WN_LAYERS
    rtl
WNT_fade:
    .ACCU 16
    cpx #WT_FADE.w
    bcc WNT_done
    stx.w WN_TMP
    lda #(WT_END-1).w                     ; 12 frames to black
    sec
    sbc.w WN_TMP
    sta.w WN_TMP
    lsr a
    lsr a
    clc
    adc.w WN_TMP
    sep #$20
    .ACCU 8
    sta.w WN_BRIGHT
WNT_done:
    sep #$20
    .ACCU 8
    rtl

; Panel sprites and window for frame X: it opens from the middle, its ends
; sliding out over the rest, and closes towards its middle line.
WinnerBoard:
    .ACCU 16
    txa
    sec
    sbc #(WT_COLOUR+1).w
    cmp #16.w
    bcc +
    lda #15.w
+   sta.b scr0                            ; step 0-15
    stz.b scr1                            ; lines cut from each side
    txa
    sec
    sbc #(WT_CLOSE-1).w
    bcc +
    sta.b scr1
    asl a
    adc.b scr1
    sta.b scr1
+   lda.b scr0                            ; 24 bytes a step
    asl a
    asl a
    asl a
    sta.b scr2
    asl a
    adc.b scr2
    sta.b scr2
    ldy #0.w                              ; Y = sprite*4
WNB_sprite:
    tya
    lsr a
    lsr a
    clc
    adc.b scr2
    tax
    lda.l WinBoardX,x
    and #$00FF.w
    sta.b scr3
    tya
    lsr a
    tax
    lda.l WinBoard,x                      ; line, tile
    sta.b scr4
    and #$00FF.w
    bne +
    lda.b scr1                            ; the top border comes down
    bra WNB_line
+   lda.b scr1                            ; the lower sprites leave once the
    cmp #9.w                              ;   others cover their place
    lda.b scr4
    bcc WNB_line
    lda #72.w                             ; below the picture
WNB_line:
    and #$00FF.w
    clc
    adc #168.w
    xba
    ora.b scr3
    sta.w OAMBUF,y
    lda.b scr4
    xba
    and #$00FF.w
    ora #$2000.w                          ; priority 2, palette 0
    sta.w OAMBUF+2,y
    iny
    iny
    iny
    iny
    cpy #96.w
    bcc WNB_sprite
    lda #$AAAA.w                          ; the first eight are 32x32
    sta.w OAMHI
    stz.w OAMHI+2
    stz.w OAMHI+4
    ; the window, in the table that is not on screen
    lda.w WN_BUF
    eor #16.w
    sta.w WN_BUF
    tay
    lda.b scr0                            ; half width: 7.75 px a step
    inc a
    asl a
    asl a
    asl a
    cmp #125.w
    bcc +
    lda #124.w
+   sta.b scr3
    sep #$20
    .ACCU 8
    lda #127.b
    sta.w OW_WIN,y
    lda.b scr1
    clc
    adc #41.b
    sta.w OW_WIN+3,y
    lda.b scr1
    asl a
    eor #$FF.b
    sec
    adc #48.b
    sta.w OW_WIN+6,y
    lda #1.b
    sta.w OW_WIN+9,y
    sta.w OW_WIN+1,y                      ; 1-0: closed
    sta.w OW_WIN+4,y
    sta.w OW_WIN+10,y
    lda #0.b
    sta.w OW_WIN+2,y
    sta.w OW_WIN+5,y
    sta.w OW_WIN+11,y
    sta.w OW_WIN+12,y
    lda #128.b
    sec
    sbc.b scr3
    sta.w OW_WIN+7,y
    lda #127.b
    clc
    adc.b scr3
    sta.w OW_WIN+8,y
    rep #$20
    .ACCU 16
    rts

; Vblank, from TeamOrderPresent (php on the stack).  A8/X16.
WinnerPresent:
    .ACCU 8
    lda #0.b                              ; backdrop: black but for the streaks
    sta.l CGADD
    sta.l CGDATA
    sta.l CGDATA
    ldx.w WN_T
    cpx #WT_COLOUR.w
    bne +
    ldx #(OW_WPAL+32).w                   ; the wall turns blue or red at once
    lda.w WN_SIDE
    beq ++
    ldx #(OW_WPAL+64).w
++  lda #32.b
    ldy #32.w
    jsr OrCgram
+   lda.w WN_PIC
    beq WNP_layers
    rep #$20
    .ACCU 16
    and #$00FF.w
    dec a
    tax
    lda #(OF_MAPS-WIN_STREAK).w
    inx
-   clc
    adc #WIN_STREAK.w
    dex
    bne -
    sta.l $4332
    clc
    adc #452.w
    sta.l $4342
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.l $4334
    lda #$40.b                            ; black outside the window
    sta.l CGWSEL
    lda #0.b
    sta.l CGADSUB
    sta.l TM
    lda #$18.b
    sta.l HDMAEN
    bra WNP_on
WNP_layers:
    lda #0.b
    sta.l CGWSEL
    lda #$22.b                            ; fixed colour over wall and backdrop
    sta.l CGADSUB
    lda.w WN_WHITE
    ora #$E0.b
    sta.l COLDATA
    lda #0.b                              ; photo: x 0 of its map at WN_SLIDE
    sec
    sbc.w WN_SLIDE
    sta.l $210D
    lda #0.b
    sbc.w WN_SLIDE+1
    sta.l $210D
    lda.w WN_LAYERS
    sta.l TM
    and #$10.b
    beq +
    rep #$20
    .ACCU 16
    lda.w WN_BUF
    clc
    adc #OW_WIN.w
    sta.l $4332
    sep #$20
    .ACCU 8
    lda #$7E.b
    sta.l $4334
    lda #$08.b
+   sta.l HDMAEN
WNP_on:
    lda.w WN_BRIGHT
    sta.l INIDISP
    jmp TOP_out

; Time is up: the fight's PPU setup, dark, and on as TitleTick would.
WinnerLeave:
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l NMITIMEN
    sta.l HDMAEN
    lda #$80.b
    sta.l INIDISP
    lda #0.b
    sta.l $2125
    sta.l $212E
    lda #$E0.b
    sta.l COLDATA
    jsl OrderCall_Init
    jsl HbInitFar                         ; this screen used its buffers
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    stz.w WN_ON
    stz.b gamestate
    lda.l $004210
    lda #$81.b
    sta.l NMITIMEN
    jsl OrderCall_WinnerDone
    rtl

; ---- tables -----------------------------------------------------------------
.INCLUDE "gen_menu/ord/order_tab.inc"
.INCLUDE "gen_menu/ord/win_tab.inc"
OrPalBg3: .INCBIN "gen_menu/ord/order_bg3.pal"
OrPalObj: .INCBIN "gen_menu/ord/order_obj.pal"
OrPanelMap:
.REPT 18 INDEX K
    .dw OF_MAPS+K*1792
.ENDR
OrMapLen1:  .dw 28*64,0,0, 26*64          ; whole maps / the exit's rows
OrMapFrom2: .dw 0,0,0, 6*64
OrMapLen2:  .dw 28*64,0,0, 12*64
OrCardWord:                               ; first tile, palette, flip
.REPT 6 INDEX K
    .dw (1+K*144) | (K+2)<<10 | (K/3)<<14
.ENDR
OrSideBit:  .dw 1,0,0, 2
OrCardSide: .dw 1,1,1, 2,2,2
OrLayBase:  .dw OW_MAP1,OW_MAP2,OW_MAP1
OrLayPrio:  .dw 0,$2000,$2000
OrQuoteOfs:
.REPT 20 INDEX K
    .dw PIC_QUOTES+K*PIC_QUOTE_LEN
.ENDR
OrZero: .dw 0
.ENDS

; Same CPU bank as Fight, in its free low-ROM window. Near calls remain
; valid without growing the full $8000..$FFFF battle section.
.BASE $C0
.BANK 50 SLOT 0
.ORGA $7040
.SECTION "TeamOrderNear" FORCE
; MainLoop's per-vblank presentation entry.  Gamestate 14 owns the PPU setup
; and streams the opening video; every other state keeps the fight path.
FightPresentDispatch:
    sep #$20
    .ACCU 8
    lda gamestate
    cmp #GS_TEAM_ORDER.b
    bne +
    jsl TeamOrderPresent
    rts
+   cmp #GS_INTRO_MSU.b
    bne +
    ; OpnVblankFar runs from IntroNmiHandler at the top of the NMI, so the
    ; VRAM DMA gets the whole vblank window.  Only the frame counter is left.
    lda #$0F.b
    sta.l INIDISP
    inc.w framecnt
    rts
+   cmp #0.b
    bne +
    jsl TitlePaletteFar                   ; rewrite CGRAM inside vblank
+   jsr FightPresent
    rts


; Same-bank bridges used by the far ORDER SELECT and WINNER screens.
OrderCall_Init:
    jsr VoiceQueueDrop
    stz.b winvoice
    stz.b sfxtoken
    jsr ResetSuperFx
    jsr PpuInit
    jsr LoadStaticGfx
    rtl
OrderCall_StartFight:
    jsl HbInitFar                         ; this screen used its buffers
    jsr StartFight
    rtl

OrderCall_WinnerDone:                     ; what TitleTick does when time is up
    jsr StopWinnerMusic
    rtl

; Keep the near label in the Fight bank, below its full high-code window.
MtStrDense:
    rep #$20
    .ACCU 16
    ldx.b oamtop
    ldy #0
    sep #$20
    .ACCU 8
    lda.b [scr2],y
    sta.b scr5
    iny
-   lda.b scr0
    sta.w OAMBUF,x
    lda.b scr1
    sta.w OAMBUF+1,x
    lda.b [scr2],y
    sta.w OAMBUF+2,x
    lda.b scr4
    sta.w OAMBUF+3,x
    lda.b scr0
    clc
    adc #6.b
    sta.b scr0
    inx
    inx
    inx
    inx
    iny
    dec.b scr5
    bne -
    rep #$20
    .ACCU 16
    stx.b oamtop
    rts


.ENDS
