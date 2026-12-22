; Debug hitboxes on BG3, using the same compact/wide collision records as
; HitOne.  All WRAM shadow writes happen on the main thread; VRAM is touched
; only from FightPresent while the display is blanked in vblank.
;
; HB_COMP holds the composed BG3 tilemap.  HB_LOG stores the coloured
; rectangle spans drawn last frame (left/right/top/bottom packed into four
; bytes, with edge variants and palette index in the spare bits) so the old
; overlay is restored from HUDMAP before each redraw and HUD bands can be
; merged back under the boxes.  A compact key of the fighter/spark state
; skips the whole rebuild when nothing changed; only active rows are sent.
.DEFINE HB_COMP     $C800
.DEFINE HB_LOG      $D400               ; 12-byte rect records drawn this frame
.DEFINE HB_OLDROW   $E000               ; active rows from the previous frame
.DEFINE HB_HUDROW   $E020               ; rows touched by a HUD DMA (32 bytes)
.DEFINE HB_FULLHUD  $E040               ; full 2 KiB HUD repaint pending
.DEFINE HB_HUDANY   $E041               ; any HUD row noted since last merge
.DEFINE HB_LOGEND   $600                ; max append offset in a 1536-byte log
.DEFINE HB_STATE    $D300
.DEFINE HB_DIRTY    HB_STATE+0          ; one byte per BG3 row
.DEFINE HB_NOTED    HB_STATE+32
.DEFINE HB_ACTIVE   HB_STATE+64
.DEFINE HB_PREVON   HB_STATE+96
.DEFINE HB_ENDOFS   HB_STATE+250        ; right cell byte offset in HbRect
.DEFINE HB_LOGLEN   HB_STATE+98         ; byte length of HB_LOG
.DEFINE HB_SIDE     HB_STATE+100        ; fighter offset
.DEFINE HB_COUNT    HB_STATE+102
.DEFINE HB_YCUR     HB_STATE+104
.DEFINE HB_PAL      HB_STATE+106        ; tilemap base word (pal + priority)
.DEFINE HB_X0       HB_STATE+108
.DEFINE HB_Y0       HB_STATE+110
.DEFINE HB_X1       HB_STATE+112
.DEFINE HB_Y1       HB_STATE+114
.DEFINE HB_LEFT     HB_STATE+116
.DEFINE HB_RIGHT    HB_STATE+118
.DEFINE HB_TOPROW   HB_STATE+120
.DEFINE HB_BOTROW   HB_STATE+122
.DEFINE HB_ROW      HB_STATE+124
.DEFINE HB_TILE     HB_STATE+126
.DEFINE HB_CELLOFS  HB_STATE+128
.DEFINE HB_FEET     HB_STATE+130
.DEFINE HB_HURTTOP  HB_STATE+132
.DEFINE HB_SCAN     HB_STATE+134
.DEFINE HB_STUN     HB_STATE+136        ; per side: prev, latch, kind, linger
.DEFINE HB_TOPSIDE  HB_STATE+152        ; hurt union top, per side
.DEFINE HB_TEXTROW  HB_STATE+156
.DEFINE HB_TEXTCOL  HB_STATE+158
.DEFINE HB_TEXTLEN  HB_STATE+160
.DEFINE HB_TEXTPTR  HB_STATE+162
.DEFINE HB_VALUE    HB_STATE+164
.DEFINE HB_NEXT     HB_STATE+166
.DEFINE HB_ATTR     HB_STATE+168
.DEFINE HB_TMP      HB_STATE+170
.DEFINE HB_TMP2     HB_STATE+172
.DEFINE HB_TMP3     HB_STATE+174
.DEFINE HB_TMP4     HB_STATE+176
.DEFINE HB_KEY      HB_STATE+178        ; 58 bytes of last-drawn inputs
.DEFINE HB_PTR      HB_STATE+242        ; presentation row source pointer
.DEFINE HB_CBUF     HB_STATE+236        ; hurt-box cache write cursor
.DEFINE HB_VEC      HB_STATE+244        ; row-rowfast dispatch vector
.DEFINE HB_CACHE    $E100               ; 2 x 128 bytes decoded hurt rects
.DEFINE HB_DRLEN    $E700               ; HUD dirty-range bytes used
.DEFINE HB_DRBUF    $E702               ; 16 x (byte offset, byte length)
.DEFINE HB_PHASE    $E760               ; 1 = geometry frame done, render pending
.DEFINE HB_TBL_HBEV $E300
.DEFINE HB_TBL_HBRH $E330
.DEFINE HB_TBL_HBRV $E370
.DEFINE HB_TBL_HBRF $E3A0
.DEFINE HB_TBL_HBEC $E3B0
.DEFINE HB_TBL_HBRM $E3E0
.DEFINE HB_TBL_ROWOF $E408
.DEFINE HB_TBL_HBFAST $E448             ; 10x8 generated rect writers
.DEFINE HB_LCACHE   $E500               ; 4 x 128 bytes local box cache
.DEFINE HB_LOFF     HB_STATE+244
.DEFINE HB_LCUR     HB_STATE+246
.DEFINE HB_BOXKIND  HB_STATE+248

.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "HitboxOverlay" FREE

; A16/X16, DBR=$7E, DP=ENGINE_DP. Called once after each logic tick.
HbBuildFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w HB_ON
    and #$00FF.w
    bne +
    jmp HBB_off
+
    lda.b gamestate
    and #$00FF.w
    cmp #1.w
    beq HBB_gsok
    cmp #2.w
    beq HBB_gsok
    jmp HBB_off
HBB_gsok:
    lda.w PZ_ON
    and #$00FF.w
    bne HBB_gsbad
    lda.w CL_OPEN
    and #$00FF.w
    bne HBB_gsbad
    bra HBB_active
HBB_gsbad:
    jmp HBB_off
HBB_active:
    ; Keep the stun latches/lingers advancing even on frames we skip.
    ldx #0
    jsr HbStunState
    ldx #FP2OFS.w
    jsr HbStunState
    ; Adaptive deadline: skip/defer overlay work if the game logic already
    ; consumed most of the active-display window before the next vblank.
    rep #$20
    .ACCU 16
    stz.w HB_TMP4
    sep #$20
    .ACCU 8
    lda.l $213F
    lda.l $2137
    lda.l $213D
    sta.w HB_TMP4
    lda.l $213D
    and #1.b
    beq +
    lda #1.b
    sta.w HB_TMP4+1
+
    rep #$20
    .ACCU 16
    lda.w HB_TMP4
    cmp #224.w
    bcs HBB_dl_ok
    lda #224.w
    sec
    sbc.w HB_TMP4
    sta.w HB_NEXT
    lda.w HB_PHASE
    and #$00FF.w
    beq HBB_dl0
    lda.w HB_NEXT
    cmp #65.w
    bcc HBB_defer
    bra HBB_dl_ok
HBB_dl0:
    lda.w HB_NEXT
    cmp #80.w
    bcc HBB_defer
    bra HBB_dl_ok
HBB_dl_ok:
    lda.w HB_PHASE
    and #$00FF.w
    beq HBB_phase0
    jmp HBB_renderphase
HBB_defer:
    jmp HBB_idle
HBB_phase0:
    ; Compare the inputs that decide the overlay; update the cached key.
    stz.w HB_SCAN                       ; change counter
    ldx #0
    ldy #0
    jsr HbKeyFighter
    ldx #FP2OFS.w
    ldy #16
    jsr HbKeyFighter
    ldx #0
    ldy #32
    jsr HbKeySpark
    ldx #SPK_SIZE.w
    ldy #40
    jsr HbKeySpark
    ; Stun latch and linger visibility.
    lda.w HB_STUN+2
    cmp.w HB_KEY+48
    beq HBB_sk0
    sta.w HB_KEY+48
    inc.w HB_SCAN
HBB_sk0:
    lda.w HB_STUN+6
    beq HBB_sk0z
    lda #1.w
    bra HBB_sk0s
HBB_sk0z:
    lda #0
HBB_sk0s:
    cmp.w HB_KEY+50
    beq HBB_sk1
    sta.w HB_KEY+50
    inc.w HB_SCAN
HBB_sk1:
    lda.w HB_STUN+10
    cmp.w HB_KEY+52
    beq HBB_sk2
    sta.w HB_KEY+52
    inc.w HB_SCAN
HBB_sk2:
    lda.w HB_STUN+14
    beq HBB_sk2z
    lda #1.w
    bra HBB_sk2s
HBB_sk2z:
    lda #0
HBB_sk2s:
    cmp.w HB_KEY+54
    beq HBB_sk3
    sta.w HB_KEY+54
    inc.w HB_SCAN
HBB_sk3:
    lda.w FSC_ON
    and #$00FF.w
    cmp.w HB_KEY+56
    beq HBB_sk4
    sta.w HB_KEY+56
    inc.w HB_SCAN
HBB_sk4:
    lda.w HB_FULLHUD
    and #$00FF.w
    bne HBB_rebuild
    lda.w HB_PREVON
    and #$00FF.w
    beq HBB_rebuild
    lda.w HB_SCAN
    bne HBB_rebuild
    ; Keys unchanged: only merge HUD cells in rows a HUD DMA touched.
    jsr HbMergeHudRows
    jmp HBB_idle
HBB_rebuild:
    ; Snapshot active rows, erase last frame's overlay, then draw this one.
    sep #$20
    .ACCU 8
    lda #0
    sta.w HB_FULLHUD
    lda #1.b
    sta.w HB_PREVON
    rep #$20
    .ACCU 16
    ldx #0
HBB_oldrow:
    lda.w HB_ACTIVE,x
    sta.w HB_OLDROW,x
    sta.w HB_DIRTY,x
    stz.w HB_ACTIVE,x
    lda.w HB_ACTIVE+2,x
    sta.w HB_OLDROW+2,x
    sta.w HB_DIRTY+2,x
    stz.w HB_ACTIVE+2,x
    lda.w HB_ACTIVE+4,x
    sta.w HB_OLDROW+4,x
    sta.w HB_DIRTY+4,x
    stz.w HB_ACTIVE+4,x
    lda.w HB_ACTIVE+6,x
    sta.w HB_OLDROW+6,x
    sta.w HB_DIRTY+6,x
    stz.w HB_ACTIVE+6,x
    txa
    clc
    adc #8.w
    tax
    cpx #32.w
    bne HBB_oldrow
    jsr HbEraseOld
    stz.w HB_LOGLEN
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_PHASE
    rep #$20
    .ACCU 16
    ldx #0
    jsr HbFighter
    ldx #FP2OFS.w
    jsr HbFighter
    ldx #0
    jsr HbProjectile
    ldx #SPK_SIZE.w
    jsr HbProjectile
    ldx #0
    jsr HbStunDraw
    ldx #FP2OFS.w
    jsr HbStunDraw
    jmp HBB_idle
HBB_renderphase:
    jsr HbApplyHudRanges
    jsr HbRenderLog
    sep #$20
    .ACCU 8
    lda #0
    sta.w HB_PHASE
    sta.w HB_HUDANY
    rep #$20
    .ACCU 16
    stz.w HB_DRLEN
HBB_idle:
    plp
    rtl
HBB_off:
    lda.w HB_PREVON
    and #$00FF.w
    beq HBB_exit
    sep #$20
    .ACCU 8
    stz.w HB_PREVON
    rep #$20
    .ACCU 16
    jsr HbClearAll
HBB_exit:
    plp
    rtl

; Make sure HB_COMP's row has the HUD cells before the first overlay cell
; of a newly active row is written.  HB_ROW = row; clobbers A/X/Y.
HbEnsureRow:
    ldx.w HB_ROW
    lda.w HB_ACTIVE,x
    and #$00FF.w
    bne HBER_done
    lda.w HB_OLDROW,x
    and #$00FF.w
    bne HBER_mark
    ; new row: copy the 32 HUD cells into HB_COMP
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy #32.w
    jsr HBR_copycells
    ldx.w HB_ROW
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_DIRTY,x
    rep #$20
    .ACCU 16
HBER_mark:
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_ACTIVE,x
    rep #$20
    .ACCU 16
HBER_done:
    rts

; Restore last frame's overlay cells from HUDMAP (column blocks by height).
HbEraseOld:
    ldy #0
HBE_rect:
    cpy.w HB_LOGLEN
    bcc +
    rts
+
    sty.w HB_YCUR
    lda.w HB_LOG,y
    sta.w HB_LEFT
    lda.w HB_LOG+2,y
    sta.w HB_RIGHT
    lda.w HB_LOG+4,y
    sta.w HB_TOPROW
    lda.w HB_LOG+6,y
    sta.w HB_BOTROW
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    inc a
    sta.w HB_NEXT
    lda.w HB_TOPROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_TMP3
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_TMP3
    tax
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    inc a
    dec a
    asl a
    tay
    lda.w HB_TBL_HBEC,y
    sta.w $1D00
    jmp ($1D00)

HBEC_1:
    ldy.w HB_NEXT
HBEC_1_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    inx
    inx
    dey
    beq HBEC_1_done
    jmp HBEC_1_loop
HBEC_1_done:
    jmp HBE_nextrect

HBEC_2:
    ldy.w HB_NEXT
HBEC_2_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    inx
    inx
    dey
    beq HBEC_2_done
    jmp HBEC_2_loop
HBEC_2_done:
    jmp HBE_nextrect

HBEC_3:
    ldy.w HB_NEXT
HBEC_3_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    inx
    inx
    dey
    beq HBEC_3_done
    jmp HBEC_3_loop
HBEC_3_done:
    jmp HBE_nextrect

HBEC_4:
    ldy.w HB_NEXT
HBEC_4_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    inx
    inx
    dey
    beq HBEC_4_done
    jmp HBEC_4_loop
HBEC_4_done:
    jmp HBE_nextrect

HBEC_5:
    ldy.w HB_NEXT
HBEC_5_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    inx
    inx
    dey
    beq HBEC_5_done
    jmp HBEC_5_loop
HBEC_5_done:
    jmp HBE_nextrect

HBEC_6:
    ldy.w HB_NEXT
HBEC_6_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    inx
    inx
    dey
    beq HBEC_6_done
    jmp HBEC_6_loop
HBEC_6_done:
    jmp HBE_nextrect

HBEC_7:
    ldy.w HB_NEXT
HBEC_7_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    inx
    inx
    dey
    beq HBEC_7_done
    jmp HBEC_7_loop
HBEC_7_done:
    jmp HBE_nextrect

HBEC_8:
    ldy.w HB_NEXT
HBEC_8_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    inx
    inx
    dey
    beq HBEC_8_done
    jmp HBEC_8_loop
HBEC_8_done:
    jmp HBE_nextrect

HBEC_9:
    ldy.w HB_NEXT
HBEC_9_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    inx
    inx
    dey
    beq HBEC_9_done
    jmp HBEC_9_loop
HBEC_9_done:
    jmp HBE_nextrect

HBEC_10:
    ldy.w HB_NEXT
HBEC_10_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    inx
    inx
    dey
    beq HBEC_10_done
    jmp HBEC_10_loop
HBEC_10_done:
    jmp HBE_nextrect

HBEC_11:
    ldy.w HB_NEXT
HBEC_11_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    inx
    inx
    dey
    beq HBEC_11_done
    jmp HBEC_11_loop
HBEC_11_done:
    jmp HBE_nextrect

HBEC_12:
    ldy.w HB_NEXT
HBEC_12_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    inx
    inx
    dey
    beq HBEC_12_done
    jmp HBEC_12_loop
HBEC_12_done:
    jmp HBE_nextrect

HBEC_13:
    ldy.w HB_NEXT
HBEC_13_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    inx
    inx
    dey
    beq HBEC_13_done
    jmp HBEC_13_loop
HBEC_13_done:
    jmp HBE_nextrect

HBEC_14:
    ldy.w HB_NEXT
HBEC_14_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    inx
    inx
    dey
    beq HBEC_14_done
    jmp HBEC_14_loop
HBEC_14_done:
    jmp HBE_nextrect

HBEC_15:
    ldy.w HB_NEXT
HBEC_15_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    inx
    inx
    dey
    beq HBEC_15_done
    jmp HBEC_15_loop
HBEC_15_done:
    jmp HBE_nextrect

HBEC_16:
    ldy.w HB_NEXT
HBEC_16_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    inx
    inx
    dey
    beq HBEC_16_done
    jmp HBEC_16_loop
HBEC_16_done:
    jmp HBE_nextrect

HBEC_17:
    ldy.w HB_NEXT
HBEC_17_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    inx
    inx
    dey
    beq HBEC_17_done
    jmp HBEC_17_loop
HBEC_17_done:
    jmp HBE_nextrect

HBEC_18:
    ldy.w HB_NEXT
HBEC_18_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    inx
    inx
    dey
    beq HBEC_18_done
    jmp HBEC_18_loop
HBEC_18_done:
    jmp HBE_nextrect

HBEC_19:
    ldy.w HB_NEXT
HBEC_19_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    inx
    inx
    dey
    beq HBEC_19_done
    jmp HBEC_19_loop
HBEC_19_done:
    jmp HBE_nextrect

HBEC_20:
    ldy.w HB_NEXT
HBEC_20_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    lda.w HUDMAP+1216,x
    sta.w HB_COMP+1216,x
    inx
    inx
    dey
    beq HBEC_20_done
    jmp HBEC_20_loop
HBEC_20_done:
    jmp HBE_nextrect

HBEC_21:
    ldy.w HB_NEXT
HBEC_21_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    lda.w HUDMAP+1216,x
    sta.w HB_COMP+1216,x
    lda.w HUDMAP+1280,x
    sta.w HB_COMP+1280,x
    inx
    inx
    dey
    beq HBEC_21_done
    jmp HBEC_21_loop
HBEC_21_done:
    jmp HBE_nextrect

HBEC_22:
    ldy.w HB_NEXT
HBEC_22_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    lda.w HUDMAP+1216,x
    sta.w HB_COMP+1216,x
    lda.w HUDMAP+1280,x
    sta.w HB_COMP+1280,x
    lda.w HUDMAP+1344,x
    sta.w HB_COMP+1344,x
    inx
    inx
    dey
    beq HBEC_22_done
    jmp HBEC_22_loop
HBEC_22_done:
    jmp HBE_nextrect

HBEC_23:
    ldy.w HB_NEXT
HBEC_23_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    lda.w HUDMAP+1216,x
    sta.w HB_COMP+1216,x
    lda.w HUDMAP+1280,x
    sta.w HB_COMP+1280,x
    lda.w HUDMAP+1344,x
    sta.w HB_COMP+1344,x
    lda.w HUDMAP+1408,x
    sta.w HB_COMP+1408,x
    inx
    inx
    dey
    beq HBEC_23_done
    jmp HBEC_23_loop
HBEC_23_done:
    jmp HBE_nextrect

HBEC_24:
    ldy.w HB_NEXT
HBEC_24_loop:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    lda.w HUDMAP+256,x
    sta.w HB_COMP+256,x
    lda.w HUDMAP+320,x
    sta.w HB_COMP+320,x
    lda.w HUDMAP+384,x
    sta.w HB_COMP+384,x
    lda.w HUDMAP+448,x
    sta.w HB_COMP+448,x
    lda.w HUDMAP+512,x
    sta.w HB_COMP+512,x
    lda.w HUDMAP+576,x
    sta.w HB_COMP+576,x
    lda.w HUDMAP+640,x
    sta.w HB_COMP+640,x
    lda.w HUDMAP+704,x
    sta.w HB_COMP+704,x
    lda.w HUDMAP+768,x
    sta.w HB_COMP+768,x
    lda.w HUDMAP+832,x
    sta.w HB_COMP+832,x
    lda.w HUDMAP+896,x
    sta.w HB_COMP+896,x
    lda.w HUDMAP+960,x
    sta.w HB_COMP+960,x
    lda.w HUDMAP+1024,x
    sta.w HB_COMP+1024,x
    lda.w HUDMAP+1088,x
    sta.w HB_COMP+1088,x
    lda.w HUDMAP+1152,x
    sta.w HB_COMP+1152,x
    lda.w HUDMAP+1216,x
    sta.w HB_COMP+1216,x
    lda.w HUDMAP+1280,x
    sta.w HB_COMP+1280,x
    lda.w HUDMAP+1344,x
    sta.w HB_COMP+1344,x
    lda.w HUDMAP+1408,x
    sta.w HB_COMP+1408,x
    lda.w HUDMAP+1472,x
    sta.w HB_COMP+1472,x
    inx
    inx
    dey
    beq HBEC_24_done
    jmp HBEC_24_loop
HBEC_24_done:
    jmp HBE_nextrect

HBE_nextrect:
    ldy.w HB_YCUR
    lda.w HB_LOG+10,y
    and #$4000.w
    beq HBE_nextrec2
    lda.w HB_LOG+10,y
    jsr HbEraseCrossCell
HBE_nextrec2:
    ldy.w HB_YCUR
    tya
    clc
    adc #12.w
    tay
    jmp HBE_rect

; Copy Y cells from HUDMAP to HB_COMP starting at byte offset X.
HBR_copycells:
    cpy #1.w
    bcc +
    cpy #33.w
    bcc +
    rts
+
    tya
    dec a
    asl a
    tay
    lda.w HB_TBL_HBRH,y
    sta.w $1D00
    jmp ($1D00)
HBRH_32:
    lda.w HUDMAP+62,x
    sta.w HB_COMP+62,x
HBRH_31:
    lda.w HUDMAP+60,x
    sta.w HB_COMP+60,x
HBRH_30:
    lda.w HUDMAP+58,x
    sta.w HB_COMP+58,x
HBRH_29:
    lda.w HUDMAP+56,x
    sta.w HB_COMP+56,x
HBRH_28:
    lda.w HUDMAP+54,x
    sta.w HB_COMP+54,x
HBRH_27:
    lda.w HUDMAP+52,x
    sta.w HB_COMP+52,x
HBRH_26:
    lda.w HUDMAP+50,x
    sta.w HB_COMP+50,x
HBRH_25:
    lda.w HUDMAP+48,x
    sta.w HB_COMP+48,x
HBRH_24:
    lda.w HUDMAP+46,x
    sta.w HB_COMP+46,x
HBRH_23:
    lda.w HUDMAP+44,x
    sta.w HB_COMP+44,x
HBRH_22:
    lda.w HUDMAP+42,x
    sta.w HB_COMP+42,x
HBRH_21:
    lda.w HUDMAP+40,x
    sta.w HB_COMP+40,x
HBRH_20:
    lda.w HUDMAP+38,x
    sta.w HB_COMP+38,x
HBRH_19:
    lda.w HUDMAP+36,x
    sta.w HB_COMP+36,x
HBRH_18:
    lda.w HUDMAP+34,x
    sta.w HB_COMP+34,x
HBRH_17:
    lda.w HUDMAP+32,x
    sta.w HB_COMP+32,x
HBRH_16:
    lda.w HUDMAP+30,x
    sta.w HB_COMP+30,x
HBRH_15:
    lda.w HUDMAP+28,x
    sta.w HB_COMP+28,x
HBRH_14:
    lda.w HUDMAP+26,x
    sta.w HB_COMP+26,x
HBRH_13:
    lda.w HUDMAP+24,x
    sta.w HB_COMP+24,x
HBRH_12:
    lda.w HUDMAP+22,x
    sta.w HB_COMP+22,x
HBRH_11:
    lda.w HUDMAP+20,x
    sta.w HB_COMP+20,x
HBRH_10:
    lda.w HUDMAP+18,x
    sta.w HB_COMP+18,x
HBRH_9:
    lda.w HUDMAP+16,x
    sta.w HB_COMP+16,x
HBRH_8:
    lda.w HUDMAP+14,x
    sta.w HB_COMP+14,x
HBRH_7:
    lda.w HUDMAP+12,x
    sta.w HB_COMP+12,x
HBRH_6:
    lda.w HUDMAP+10,x
    sta.w HB_COMP+10,x
HBRH_5:
    lda.w HUDMAP+8,x
    sta.w HB_COMP+8,x
HBRH_4:
    lda.w HUDMAP+6,x
    sta.w HB_COMP+6,x
HBRH_3:
    lda.w HUDMAP+4,x
    sta.w HB_COMP+4,x
HBRH_2:
    lda.w HUDMAP+2,x
    sta.w HB_COMP+2,x
HBRH_1:
    lda.w HUDMAP+0,x
    sta.w HB_COMP+0,x
    rts

HbTablesRom:
    .dw 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    .dw HBRH_1,HBRH_2,HBRH_3,HBRH_4,HBRH_5,HBRH_6,HBRH_7,HBRH_8,HBRH_9,HBRH_10,HBRH_11,HBRH_12,HBRH_13,HBRH_14,HBRH_15,HBRH_16,HBRH_17,HBRH_18,HBRH_19,HBRH_20,HBRH_21,HBRH_22,HBRH_23,HBRH_24,HBRH_25,HBRH_26,HBRH_27,HBRH_28,HBRH_29,HBRH_30,HBRH_31,HBRH_32
    .dw 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    .dw HBR_rf_w1,HBR_rf_w2,HBR_rf_w3,HBR_rf_w4,HBR_rf_w5,HBR_rf_w6,HBR_rf_w7,HBR_rf_w8
    .dw HBEC_1,HBEC_2,HBEC_3,HBEC_4,HBEC_5,HBEC_6,HBEC_7,HBEC_8,HBEC_9,HBEC_10,HBEC_11,HBEC_12,HBEC_13,HBEC_14,HBEC_15,HBEC_16,HBEC_17,HBEC_18,HBEC_19,HBEC_20,HBEC_21,HBEC_22,HBEC_23,HBEC_24
    .dw HBRM_1,HBRM_2,HBRM_3,HBRM_4,HBRM_5,HBRM_6,HBRM_7,HBRM_8,HBRM_9,HBRM_10,HBRM_11,HBRM_12,HBRM_13,HBRM_14,HBRM_15,HBRM_16,HBRM_17,HBRM_18,HBRM_19,HBRM_20
    .dw 0,64,128,192,256,320,384,448,512,576,640,704,768,832,896,960,1024,1088,1152,1216,1280,1344,1408,1472,1536,1600,1664,1728,1792,1856,1920,1984
    .dw HBFA_1_1,HBFA_2_1,HBFA_3_1,HBFA_4_1,HBFA_5_1,HBFA_6_1,HBFA_7_1,HBFA_8_1
    .dw HBFA_1_2,HBFA_2_2,HBFA_3_2,HBFA_4_2,HBFA_5_2,HBFA_6_2,HBFA_7_2,HBFA_8_2
    .dw HBFA_1_3,HBFA_2_3,HBFA_3_3,HBFA_4_3,HBFA_5_3,HBFA_6_3,HBFA_7_3,HBFA_8_3
    .dw HBFA_1_4,HBFA_2_4,HBFA_3_4,HBFA_4_4,HBFA_5_4,HBFA_6_4,HBFA_7_4,HBFA_8_4
    .dw HBFA_1_5,HBFA_2_5,HBFA_3_5,HBFA_4_5,HBFA_5_5,HBFA_6_5,HBFA_7_5,HBFA_8_5
    .dw HBFA_1_6,HBFA_2_6,HBFA_3_6,HBFA_4_6,HBFA_5_6,HBFA_6_6,HBFA_7_6,HBFA_8_6
    .dw HBFA_1_7,HBFA_2_7,HBFA_3_7,HBFA_4_7,HBFA_5_7,HBFA_6_7,HBFA_7_7,HBFA_8_7
    .dw HBFA_1_8,HBFA_2_8,HBFA_3_8,HBFA_4_8,HBFA_5_8,HBFA_6_8,HBFA_7_8,HBFA_8_8
    .dw HBFA_1_9,HBFA_2_9,HBFA_3_9,HBFA_4_9,HBFA_5_9,HBFA_6_9,HBFA_7_9,HBFA_8_9
    .dw HBFA_1_10,HBFA_2_10,HBFA_3_10,HBFA_4_10,HBFA_5_10,HBFA_6_10,HBFA_7_10,HBFA_8_10
; Merge HUDMAP changes into active rows touched by a HUD DMA.
; Merge HUDMAP changes into active rows touched by a HUD DMA.
HbMergeHudRows:
    lda.w HB_HUDANY
    and #$00FF.w
    bne +
    jmp HHR_done
+
    sep #$20
    .ACCU 8
    lda #0
    sta.w HB_HUDANY
    rep #$20
    .ACCU 16
    ldy.w HB_DRLEN
    sty.w HB_TILE                ; list end pointer
    stz.w HB_DRLEN
    stz.w HB_TOPSIDE             ; list pointer
HHR_rangeloop:
    ldy.w HB_TOPSIDE
    cpy.w HB_TILE
    bcc +
    jmp HHR_done
+
    lda.w HB_DRBUF,y
    sta.w HB_CELLOFS
    lda.w HB_DRBUF+2,y
    lsr a
    sta.w HB_NEXT                ; cells
HHR_chunk:
    lda.w HB_NEXT
    beq HHR_copydone
    cmp #32.w
    bcc +
    lda #32.w
+   sta.w HB_COUNT
    tay
    ldx.w HB_CELLOFS
    jsr HBR_copycells
    lda.w HB_COUNT
    asl a
    clc
    adc.w HB_CELLOFS
    sta.w HB_CELLOFS
    lda.w HB_NEXT
    sec
    sbc.w HB_COUNT
    sta.w HB_NEXT
    bra HHR_chunk
HHR_copydone:
    ldy.w HB_TOPSIDE
    lda.w HB_DRBUF,y
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w HB_TEXTROW            ; current row
    lda.w HB_DRBUF+2,y
    clc
    adc.w HB_DRBUF,y
    dec a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w HB_TEXTCOL            ; end row
    tya
    clc
    adc #4.w
    sta.w HB_TOPSIDE
HHR_rowloop:
    ldx.w HB_TEXTROW
    lda.w HB_ACTIVE,x
    and #$00FF.w
    beq HHR_rownext
    stx.w HB_ROW
    jsr HHR_redraw_row
    ldx.w HB_TEXTROW
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_DIRTY,x
    rep #$20
    .ACCU 16
HHR_rownext:
    lda.w HB_TEXTROW
    cmp.w HB_TEXTCOL
    bne +
    jmp HHR_rangeloop
+
    inc.w HB_TEXTROW
    bra HHR_rowloop
HHR_done:
    rts

HHR_redraw_row:
HHR_rect:
    cpy.w HB_LOGLEN
    bcc +
    jmp HHR_red_done
+
    sty.w HB_YCUR
    lda.w HB_LOG,y
    sta.w HB_LEFT
    lda.w HB_LOG+2,y
    sta.w HB_RIGHT
    lda.w HB_LOG+4,y
    sta.w HB_TOPROW
    lda.w HB_LOG+6,y
    sta.w HB_BOTROW
    lda.w HB_LOG+8,y
    sta.w HB_PAL
    lda.w HB_LOG+10,y
    sta.w HB_TMP
    and #$000C.w
    beq +
    jmp HHR_cross
+
    ; attached cross cell (if this row is its ground row)
    lda.w HB_TMP
    and #$4000.w
    beq HHR_nocross
    lda.w HB_TMP
    xba
    and #$003E.w
    lsr a
    cmp.w HB_ROW
    bne HHR_nocross
    lda.w HB_TMP
    jsr HbDrawCrossCell
HHR_nocross:
    ; normal rectangle: check row in [top,bot]
    lda.w HB_ROW
    cmp.w HB_TOPROW
    bcs +
    jmp HHR_nextrect
+
    cmp.w HB_BOTROW
    beq HHR_rowok
    bcc +
    jmp HHR_nextrect
+
HHR_rowok:
    lda.w HB_TMP
    and #$0001.w
    sta.w HB_TMP2                       ; lv
    lda.w HB_TMP
    and #$0002.w
    lsr a
    sta.w HB_TMP                        ; rv
    ; pick top / middle / bottom attrs
    lda.w HB_ROW
    cmp.w HB_TOPROW
    bne HHR_nottop
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #(HB_TILE0+1).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_VALUE
    bra HHR_attrs_ready
HHR_nottop:
    lda.w HB_ROW
    cmp.w HB_BOTROW
    bne HHR_middle
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #(HB_TILE0+2).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_VALUE
    bra HHR_attrs_ready
HHR_middle:
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #HB_TILE0.w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_VALUE
HHR_attrs_ready:
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    sta.w HB_TMP3
    jsr HBR_rowfast
    bra HHR_nextrect
HHR_cross:
    lda.w HB_ROW
    cmp.w HB_TOPROW
    bne HHR_nextrect
    lda.w HB_TMP
    and #$0008.w
    beq HHR_crosscell
    jsr HbDrawTextRec
    bra HHR_nextrect
HHR_crosscell:
    lda.w HB_TMP
    and #$0001.w
    clc
    adc #(HB_TILE0+15).w
    ora.w HB_PAL
    sta.w HB_ATTR
HHR_specialdraw:
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    lda.w HB_ATTR
    sta.w HB_COMP,x
HHR_nextrect:
    ldy.w HB_YCUR
    tya
    clc
    adc #12.w
    tay
    jmp HHR_rect
HHR_red_done:
    rts

; Remove all overlay cells (HITBOX turned off / leaving the fight).
HbClearAll:
    jsr HbEraseOld
    sep #$20
    .ACCU 8
    ldx #0
HCA_active:
    lda.w HB_ACTIVE,x
    beq +
    lda #1.b
    sta.w HB_DIRTY,x
+
    lda #0
    sta.w HB_ACTIVE,x
    sta.w HB_OLDROW,x
    sta.w HB_HUDROW,x
    inx
    cpx #32.w
    bne HCA_active
    sta.w HB_HUDANY
    stz.w HB_DRLEN
    stz.w HB_PHASE
    lda #1.b
    sta.w HB_FULLHUD
    rep #$20
    .ACCU 16
    stz.w HB_LOGLEN
    rts

; Compare/update one fighter's key. X=fighter offset, Y=key offset.
HbKeyFighter:
    lda.w FP+F_X,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_Y,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_FACING,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_HURTBOX,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_ATKBOX,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_INVUL,x
    and #$00FF.w
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_TBANK,x
    and #$00FF.w
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w FP+F_STATE,x
    and #$00FF.w
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   rts

; Compare/update one spark slot's key. X=slot offset, Y=key offset.
HbKeySpark:
    lda.w SPARKS+SPK_ANIM,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w SPARKS+SPK_ATTR,x
    and #$00FF.w
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w SPARKS,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   iny
    iny
    lda.w SPARKS+2,x
    cmp.w HB_KEY,y
    beq +
    sta.w HB_KEY,y
    inc.w HB_SCAN
+   rts

HbInitFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    lda #0
-   sta.l $7E0000+HB_STATE,x
    inx
    inx
    cpx #$0100.w
    bne -
    ldx #0
    lda #0
-   sta.l $7E0000+HB_COMP,x
    inx
    inx
    cpx #$0800.w
    bne -
    sep #$20
    .ACCU 8
    lda #0
    ldx #0
-   sta.l $7E0000+HB_HUDROW,x
    inx
    cpx #32.w
    bne -
    sta.l $7E0000+HB_FULLHUD
    sta.l $7E0000+HB_HUDANY
    sta.l $7E0000+HB_DRLEN
    sta.l $7E0000+HB_DRLEN+1
    sta.l $7E0000+HB_PHASE
    rep #$20
    .ACCU 16
    ldx #0
-   lda.l HbTablesRom,x
    sta.l $7E0000+HB_TBL_HBEV,x
    inx
    inx
    cpx #488.w
    bne -
    lda #$FFFF.w
    sta.l $7E0000+HB_LCACHE
    sta.l $7E0000+HB_LCACHE+$80
    sta.l $7E0000+HB_LCACHE+$100
    sta.l $7E0000+HB_LCACHE+$180
    plp
    rtl

; ---------------------------------------------------------------------------
; Fighter boxes
; ---------------------------------------------------------------------------

; X = fighter offset.  Push box, hurt boxes and attack boxes, in that order.
HbFighter:
    stx.w HB_SIDE
    lda.w HB_LOGLEN
    sta.w HB_TEXTLEN              ; fighter log start (for cross attach)
    lda.w FP+F_Y,x
    xba
    and #$00FF.w
    sta.w HB_FEET
    lda #GROUND_Y.w
    sec
    sbc.w HB_FEET
    sta.w HB_FEET
    lda.w FSC_ON
    and #$00FF.w
    beq +
    lda.w HB_FEET
    sec
    sbc #8.w                     ; SNES sprites alone are lifted 8px
    sta.w HB_FEET
+
    lda.w HB_FEET
    sec
    sbc #64.w
    sta.w HB_HURTTOP
    lda.w FP+F_HURTBOX,x
    beq HBF_attack
    lda.w FP+F_INVUL,x
    and #$00FF.w
    bne HBF_attack
    lda #1.w
    sta.w HB_SCAN
    stz.w HB_BOXKIND
    lda.w FP+F_HURTBOX,x
    jsr HbSetPointer
    jsr HbScanHurt
HBF_attack:
    ldx.w HB_SIDE
    lda.w FP+F_X,x
    xba
    and #$00FF.w
    sta.w HB_X0
    sta.w HB_X1
    lda.w FSC_BODYSEP
    xba
    and #$00FF.w
    lsr a
    sta.w HB_VALUE
    lda.w HB_X0
    sec
    sbc.w HB_VALUE
    sta.w HB_X0
    lda.w HB_X1
    clc
    adc.w HB_VALUE
    sta.w HB_X1
    lda.w HB_HURTTOP
    sta.w HB_Y0
    lda.w HB_FEET
    sta.w HB_Y1
    ldx.w HB_SIDE
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w HB_HURTTOP
    sta.w HB_TOPSIDE,x
    lda #$3000.w                  ; green push, palette 4
    sta.w HB_PAL
    jsr HbRect
    ldx.w HB_SIDE
    lda.w FP+F_HURTBOX,x
    beq HBF_red
    lda.w FP+F_INVUL,x
    and #$00FF.w
    bne HBF_red
    stz.w HB_SCAN
    lda #$2C00.w                  ; blue hurt, palette 3
    sta.w HB_PAL
    jsr HbLogCachedHurt
HBF_red:
    ldx.w HB_SIDE
    stz.w HB_SCAN
    lda #1.w
    sta.w HB_BOXKIND
    lda.w FP+F_ATKBOX,x
    beq HBF_cross
    jsr HbSetPointer
    lda #$3800.w                  ; red attack, palette 6
    sta.w HB_PAL
    jsr HbBoxes
HBF_cross:
    ldx.w HB_SIDE
    lda.w FP+F_X,x
    xba
    and #$00FF.w
    sta.w HB_X0
    lda.w HB_FEET
    sta.w HB_Y0
    jsr HbCross
    rts

; A = record offset, X = fighter offset. boxp is DP's 24-bit pointer.
HbSetPointer:
    sta.b boxp
    sep #$20
    .ACCU 8
    lda.w FP+F_TBANK,x
    sta.b boxp+2
    rep #$20
    .ACCU 16
    rts

; Fast cached union-scan for hurt boxes (local boxes keyed by record+bank+fsc).
HbScanHurt:
    lda.w HB_SIDE
    beq +
    lda #$0080.w
    bra ++
+
    lda #0
++  tax
    lda.b boxp
    cmp.w HB_LCACHE,x
    beq +
    jmp HSH_fallback
+
    lda.b boxp+2
    and #$00FF.w
    cmp.w HB_LCACHE+2,x
    beq +
    jmp HSH_fallback
+
    lda.w FSC_ON
    and #$00FF.w
    cmp.w HB_LCACHE+4,x
    beq +
    jmp HSH_fallback
+
    lda.w HB_LCACHE+6,x
    and #$00FF.w
    beq HSH_done
    sta.w HB_COUNT
    ; X = sidebase + 8 (first local box x0); y0 at +2
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
HSH_loop:
    lda.w HB_LCACHE+2,x
    clc
    adc.w HB_FEET
    cmp.w HB_HURTTOP
    bcs +
    sta.w HB_HURTTOP
+   txa
    clc
    adc #8.w
    tax
    dec.w HB_COUNT
    bne HSH_loop
HSH_done:
    rts
HSH_fallback:
    jmp HbBoxes

; Transform cached local hurt boxes to screen pixels and log them.
HbLogCachedHurt:
    lda.w HB_SIDE
    beq +
    lda #$0080.w
    bra ++
+
    lda #0
++  tax
    lda.w HB_LCACHE+6,x
    and #$00FF.w
    beq HLH_done
    sta.w HB_COUNT
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    ldy.w HB_SIDE
    lda.w FP+F_X,y
    xba
    and #$00FF.w
    sta.w HB_ROW                     ; FX
    lda.w HB_FEET
    sta.w HB_CELLOFS                 ; FEET
HLH_loop:
    ldx.w HB_LCUR
    ldy.w HB_SIDE
    lda.w FP+F_FACING,y
    bmi HLH_left
    lda.w HB_LCACHE,x
    clc
    adc.w HB_ROW
    sta.w HB_X0
    lda.w HB_LCACHE+4,x
    clc
    adc.w HB_ROW
    sta.w HB_X1
    bra HLH_y
HLH_left:
    lda.w HB_ROW
    sec
    sbc.w HB_LCACHE+4,x
    sta.w HB_X0
    lda.w HB_ROW
    sec
    sbc.w HB_LCACHE,x
    sta.w HB_X1
HLH_y:
    lda.w HB_LCACHE+2,x
    clc
    adc.w HB_CELLOFS
    sta.w HB_Y0
    lda.w HB_LCACHE+6,x
    clc
    adc.w HB_CELLOFS
    sta.w HB_Y1
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    jsr HbRect
    dec.w HB_COUNT
    bne HLH_loop
HLH_done:
    rts

HbBoxes:
    ldx.w HB_SIDE
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.l HO_SIDE
    ; pick local cache entry: side*128 + kind*256
    lda.w HB_SIDE
    beq HBX_s0
    lda #$0080.w
    bra HBX_sh
HBX_s0:
    lda #0
HBX_sh:
    ldx.w HB_BOXKIND
    beq HBX_k0
    clc
    adc #$0100.w
HBX_k0:
    sta.w HB_LOFF
    tax
    lda.b boxp
    cmp.w HB_LCACHE,x
    bne HBX_miss
    lda.b boxp+2
    and #$00FF.w
    cmp.w HB_LCACHE+2,x
    bne HBX_miss
    lda.w FSC_ON
    and #$00FF.w
    cmp.w HB_LCACHE+4,x
    bne HBX_miss
    ; cache hit
    lda.w HB_LCACHE+6,x
    sta.w HB_COUNT
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    lda.w HB_COUNT
    and #$00FF.w
    bne +
    jmp HBO_finished
+
    lda.w HB_SCAN
    beq +
    jsr HBO_scansetup
+
    jmp HBO_hnext
HBX_miss:
    ldy #0
    sep #$20
    .ACCU 8
    lda [boxp],y
    sta.w HB_COUNT
    rep #$20
    .ACCU 16
    iny
    lda.w HB_COUNT
    and #$00FF.w
    bne +
    jmp HBO_finished
+
    ldx.w HB_LOFF
    lda.b boxp
    sta.w HB_LCACHE,x
    lda.b boxp+2
    and #$00FF.w
    sta.w HB_LCACHE+2,x
    lda.w FSC_ON
    and #$00FF.w
    sta.w HB_LCACHE+4,x
    lda.w HB_COUNT
    and #$00FF.w
    sta.w HB_LCACHE+6,x
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    lda.w HB_SCAN
    beq +
    jsr HBO_scansetup
+
HBO_next:
    jsl BoxDecodeFar
    sty.w HB_YCUR
    jsl FscBoxFar
    ldx.w HB_LCUR
    lda scr0
    sta.w HB_LCACHE,x
    lda scr1
    sta.w HB_LCACHE+2,x
    lda scr2
    sta.w HB_LCACHE+4,x
    lda scr3
    sta.w HB_LCACHE+6,x
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    jsr HBO_box
    ldy.w HB_YCUR
    sep #$20
    .ACCU 8
    dec.w HB_COUNT
    rep #$20
    .ACCU 16
    lda.w HB_COUNT
    and #$00FF.w
    bne HBO_next
    jmp HBO_finished
HBO_hnext:
    ldx.w HB_LCUR
    lda.w HB_LCACHE,x
    sta scr0
    lda.w HB_LCACHE+2,x
    sta scr1
    lda.w HB_LCACHE+4,x
    sta scr2
    lda.w HB_LCACHE+6,x
    sta scr3
    txa
    clc
    adc #8.w
    sta.w HB_LCUR
    jsr HBO_box
    sep #$20
    .ACCU 8
    dec.w HB_COUNT
    rep #$20
    .ACCU 16
    lda.w HB_COUNT
    and #$00FF.w
    bne HBO_hnext
HBO_finished:
    rts

HBO_scansetup:
    lda.w HB_SIDE
    beq +
    lda #$0080.w
    bra ++
+
    lda #0
++  tax
    sep #$20
    .ACCU 8
    lda.w HB_COUNT
    sta.w HB_CACHE,x
    rep #$20
    .ACCU 16
    inx
    inx
    stx.w HB_CBUF
    rts

; Transform scr0..3 to screen rect and scan/draw it.
HBO_box:
    ldx.w HB_SIDE
    lda.w FP+F_FACING,x
    bpl HBO_right
    lda scr2
    eor #$FFFF.w
    inc a
    sta.w HB_X0
    lda scr0
    eor #$FFFF.w
    inc a
    sta.w HB_X1
    bra HBO_xy
HBO_right:
    lda scr0
    sta.w HB_X0
    lda scr2
    sta.w HB_X1
HBO_xy:
    lda.w FP+F_X,x
    xba
    and #$00FF.w
    clc
    adc.w HB_X0
    sta.w HB_X0
    lda.w FP+F_X,x
    xba
    and #$00FF.w
    clc
    adc.w HB_X1
    sta.w HB_X1
    lda.w HB_FEET
    clc
    adc scr1
    sta.w HB_Y0
    lda.w HB_FEET
    clc
    adc scr3
    sta.w HB_Y1
    lda.w HB_SCAN
    beq HBO_draw
    ldx.w HB_CBUF
    lda.w HB_X0
    sta.w HB_CACHE,x
    lda.w HB_X1
    sta.w HB_CACHE+2,x
    lda.w HB_Y0
    sta.w HB_CACHE+4,x
    lda.w HB_Y1
    sta.w HB_CACHE+6,x
    txa
    clc
    adc #8.w
    sta.w HB_CBUF
    lda.w HB_Y0
    sec
    sbc.w HB_HURTTOP
    bpl HBO_done
    lda.w HB_Y0
    sta.w HB_HURTTOP
    bra HBO_done
HBO_draw:
    jsr HbRect
HBO_done:
    rts

; Draw the hurt boxes cached by the union scan, avoiding a second decode.
HbCachedBoxes:
    lda.w HB_SIDE
    beq HBC_c0
    lda #$0080.w
    bra HBC_cside
HBC_c0:
    lda #0
HBC_cside:
    tax
    sep #$20
    .ACCU 8
    lda.w HB_CACHE,x
    sta.w HB_COUNT
    rep #$20
    .ACCU 16
    lda.w HB_COUNT
    and #$00FF.w
    beq HBC_done
    inx
    inx
    stx.w HB_CBUF
HBC_loop:
    ldx.w HB_CBUF
    lda.w HB_CACHE,x
    sta.w HB_X0
    lda.w HB_CACHE+2,x
    sta.w HB_X1
    lda.w HB_CACHE+4,x
    sta.w HB_Y0
    lda.w HB_CACHE+6,x
    sta.w HB_Y1
    txa
    clc
    adc #8.w
    sta.w HB_CBUF
    jsr HbRect
    sep #$20
    .ACCU 8
    dec.w HB_COUNT
    rep #$20
    .ACCU 16
    lda.w HB_COUNT
    and #$00FF.w
    bne HBC_loop
HBC_done:
    rts

; Spark hitbox slots only (ordinary hit/guard sparks have no attack box).
HbProjectile:
    lda.w SPARKS+SPK_ANIM,x
    beq HBP_done
    lda.w SPARKS+SPK_ATTR,x
    and #$0080.w
    beq HBP_done
    phx
    lda.w SPARKS,x
    xba
    and #$00FF.w
    sta.w HB_X0
    sta.w HB_X1
    lda.w SPARKS+2,x
    xba
    and #$00FF.w
    sta.w HB_Y0
    lda #GROUND_Y.w
    sec
    sbc.w HB_Y0
    sta.w HB_Y0
    sta.w HB_Y1
    jsl ProjRadiusFar
    sec
    sbc #12.w
    cmp #6.w
    bcs +
    lda #6.w
+   sta.w HB_VALUE
    lda.w HB_X0
    sec
    sbc.w HB_VALUE
    sta.w HB_X0
    lda.w HB_X1
    clc
    adc.w HB_VALUE
    sta.w HB_X1
    lda.w HB_Y0
    sec
    sbc #12.w
    sta.w HB_Y0
    lda.w HB_Y1
    clc
    adc #12.w
    sta.w HB_Y1
    lda #$3800.w
    sta.w HB_PAL
    jsr HbRect
    plx
HBP_done:
    rts

; Snap rectangle to 4px X / 8px Y cells and draw into HB_COMP.
HbRect:
    ; fast path for fully on-screen boxes (no clipping)
    lda.w HB_Y0
    bpl +
    jmp HBR_slow
+
    cmp.w HB_Y1
    bcc +
    jmp HBR_slow
+
    lda.w HB_Y1
    cmp #225.w
    bcc +
    jmp HBR_slow
+
    lda.w HB_X0
    bpl +
    jmp HBR_slow
+
    lda.w HB_X1
    bpl +
    jmp HBR_slow
+
    cmp #257.w
    bcc +
    jmp HBR_slow
+
    lda.w HB_X0
    clc
    adc #2.w
    and #$FFFC.w
    sta.w HB_X0
    lda.w HB_X1
    clc
    adc #2.w
    and #$FFFC.w
    cmp.w HB_X0
    bcs +
    rts
+
    bne +
    jmp HBR_retfast
+
    dec a
    sta.w HB_X1
    lda.w HB_Y0
    sta.w HB_TMP3
    lda.w HB_Y1
    dec a
    sta.w HB_TMP4
    lda.w FSC_ON
    and #$00FF.w
    beq +
    lda.w HB_TMP3
    cmp #58.w
    bcs HBRY_lo0
    sec
    sbc #10.w
    bra HBRY_st0
HBRY_lo0:
    cmp #164.w
    bcc HBRY_st0
    clc
    adc #12.w
HBRY_st0:
    sta.w HB_TMP3
    lda.w HB_TMP4
    cmp #58.w
    bcs HBRY_lo1
    sec
    sbc #10.w
    bra HBRY_st1
HBRY_lo1:
    cmp #164.w
    bcc HBRY_st1
    clc
    adc #12.w
HBRY_st1:
    sta.w HB_TMP4
+
    lda.w HB_TMP3
    lsr a
    lsr a
    lsr a
    cmp #5.w
    bcs +
    lda #5.w
+   sta.w HB_TOPROW
    lda.w HB_TMP4
    lsr a
    lsr a
    lsr a
    cmp #26.w
    bcc +
    lda #26.w
+   sta.w HB_BOTROW
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bcc +
    jmp HBR_retfast
+
    jmp HBR_logappend
HBR_retfast:
    rts
HBR_slow:
    lda.w HB_Y0
    cmp.w HB_Y1
    bcc +
    jmp HBR_done
+
    lda.w HB_X0
    bmi HBR_x0zero
    cmp #256.w
    bcc HBR_x0ok
    jmp HBR_done
HBR_x0zero:
    lda #0
HBR_x0ok:
    clc
    adc #2.w
    and #$FFFC.w
    sta.w HB_X0
    lda.w HB_X1
    bpl +
    jmp HBR_done
+
    cmp #256.w
    bcc +
    lda #256.w
+   clc
    adc #2.w
    and #$FFFC.w
    cmp.w HB_X0
    bcs +
    jmp HBR_done
+
    bne +
    jmp HBR_done
+
    dec a
    sta.w HB_X1
    lda.w HB_Y0
    bmi HBR_y0zero
    cmp #224.w
    bcc HBR_y0ok
    jmp HBR_done
HBR_y0zero:
    lda #0
HBR_y0ok:
    sta.w HB_TMP3
    lda.w HB_Y1
    bpl +
    jmp HBR_done
+
    cmp #224.w
    bcc +
    lda #224.w
+   dec a
    sta.w HB_TMP4
    lda.w FSC_ON
    and #$00FF.w
    beq HBR_yplain
    lda.w HB_TMP3
    jsr HbBgY
    sta.w HB_TMP3
    lda.w HB_TMP4
    jsr HbBgY
    sta.w HB_TMP4
HBR_yplain:
    lda.w HB_TMP3
    lsr a
    lsr a
    lsr a
    cmp #5.w
    bcs +
    lda #5.w
+   sta.w HB_TOPROW
    lda.w HB_TMP4
    lsr a
    lsr a
    lsr a
    cmp #26.w
    bcc +
    lda #26.w
+   sta.w HB_BOTROW
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bcc +
    jmp HBR_done
+
HBR_logappend:
    ; append 12-byte record: L,R,T,B, PAL, flags
    ldy.w HB_LOGLEN
    cpy #HB_LOGEND.w
    bcs HBR_nologrect
    lda.w HB_X0
    lsr a
    lsr a
    lsr a
    sta.w HB_LOG,y
    lda.w HB_X1
    lsr a
    lsr a
    lsr a
    sta.w HB_LOG+2,y
    lda.w HB_TOPROW
    sta.w HB_LOG+4,y
    lda.w HB_BOTROW
    sta.w HB_LOG+6,y
    lda.w HB_PAL
    sta.w HB_LOG+8,y
    lda.w HB_X0
    and #$0004.w
    lsr a
    lsr a
    sta.w HB_TMP4
    lda.w HB_X1
    and #$0004.w
    lsr a
    ora.w HB_TMP4
    sta.w HB_LOG+10,y
    tya
    clc
    adc #12.w
    tay
    sty.w HB_LOGLEN
HBR_nologrect:
    rts
HBD_draw:
    ; fast path: old active rows at both ends => only mark ACTIVE bytes
    ldy.w HB_TOPROW
    lda.w HB_OLDROW,y
    and #$00FF.w
    beq HBR_ensfallback
    ldy.w HB_BOTROW
    lda.w HB_OLDROW,y
    and #$00FF.w
    beq HBR_ensfallback
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    inc a
    sta.w HB_NEXT
    ldx.w HB_TOPROW
    lda.w HB_NEXT
    lsr a
    tay
    beq HBR_ensfastodd
    lda #$0101.w
-
    sta.w HB_ACTIVE,x
    inx
    inx
    dey
    bne -
HBR_ensfastodd:
    lda.w HB_NEXT
    lsr a
    bcc HBR_ensdone
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_ACTIVE,x
    rep #$20
    .ACCU 16
    bra HBR_ensdone
HBR_ensfallback:
    ldx.w HB_TOPROW
HBR_ensloop:
    lda.w HB_ACTIVE,x
    and #$00FF.w
    bne HBR_ensnext
    lda.w HB_OLDROW,x
    and #$00FF.w
    beq HBR_enscopy
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_ACTIVE,x
    rep #$20
    .ACCU 16
    bra HBR_ensnext
HBR_enscopy:
    stx.w HB_ROW
    jsr HbEnsureRow
    ldx.w HB_ROW
HBR_ensnext:
    cpx.w HB_BOTROW
    beq HBR_ensdone
    inx
    bra HBR_ensloop
HBR_ensdone:
    ; fast path: generated writers for width 1..8, height 1..10
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    sta.w HB_NEXT                    ; width-1
    cmp #8.w
    bcs HBR_tallcheck
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    cmp #10.w
    bcs HBR_tallcheck
    asl a
    asl a
    asl a
    clc
    adc.w HB_NEXT
    asl a
    tay                              ; ((height-1)*8 + (width-1)) * 2
    lda.w HB_TOPROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    tax                              ; top-left cell byte offset
    lda.w HB_TBL_HBFAST,y
    sta.w $1D00
    jmp ($1D00)
HBR_tallcheck:
    lda.w HB_NEXT
    cmp #6.w
    bcs HBR_generic
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    cmp #10.w
    bcc HBR_generic
    cmp #14.w
    bcs HBR_generic
    sec
    sbc #10.w
    sta.w HB_CELLOFS                 ; height-11 (0..3)
    asl a
    asl a
    clc
    adc.w HB_CELLOFS
    clc
    adc.w HB_NEXT
    asl a
    tax
    lda.l HbFastTbl2,x
    sta.w $1D00
    lda.w HB_TOPROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    jmp ($1D00)
HBR_generic:
    ; top row
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #(HB_TILE0+1).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_VALUE
    lda.w HB_TOPROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    sta.w HB_TMP3
    jsr HBR_rowfast
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bne +
    rts
+
    ; middle rows: height-specialised multi-column blocks
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    dec a
    bne +
    lda.w HB_TMP4
    clc
    adc #4.w
    sta.w HB_TMP4
    inc.w HB_ATTR
    lda.w HB_VALUE
    clc
    adc #4.w
    sta.w HB_VALUE
    jmp HBR_bottom_draw
+
    sta.w HB_ENDOFS
    lda.w HB_TMP4
    sec
    sbc #4.w
    sta.w HB_TMP4
    dec.w HB_ATTR
    lda.w HB_VALUE
    sec
    sbc #4.w
    sta.w HB_VALUE
    lda.w HB_TOPROW
    inc a
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_TMP3                      ; middle row0 start col0
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_TMP3
    sta.w HB_CELLOFS                   ; left col offset
    tax
    lda.w HB_RIGHT
    asl a
    clc
    adc.w HB_TMP3
    sta.w HB_TMP3                      ; right col offset
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    sta.w HB_NEXT
    lda.w HB_ENDOFS
    dec a
    asl a
    tay
    lda.w HB_TBL_HBRM,y
    sta.w $1D00
    jmp ($1D00)
HBR_bottom:
    lda.w HB_TMP4
    clc
    adc #8.w
    sta.w HB_TMP4
    lda.w HB_ATTR
    clc
    adc #2.w
    sta.w HB_ATTR
    lda.w HB_VALUE
    clc
    adc #8.w
    sta.w HB_VALUE
HBR_bottom_draw:
    lda.w HB_BOTROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_CELLOFS
    sta.w HB_TMP3
    jsr HBR_rowfast
HBR_done:
    rts

; Draw one row: HB_TMP3 = left cell offset, HB_LEFT/HB_RIGHT = columns,
; HB_TMP4/HB_ATTR/HB_VALUE = left/mid/right tile attrs.
HBR_rowfast:
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    asl a
    tay
    cpy #16.w
    bcc +
    jmp HBR_rf_wide
+
    lda.w HB_TBL_HBRF,y
    sta.w $1D00
    jmp ($1D00)
HBR_rf_w1:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    rts
HBR_rf_w2:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_VALUE
    sta.w HB_COMP+2,x
    rts
HBR_rf_w3:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    lda.w HB_VALUE
    sta.w HB_COMP+4,x
    rts
HBR_rf_w4:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_VALUE
    sta.w HB_COMP+6,x
    rts
HBR_rf_w5:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_VALUE
    sta.w HB_COMP+8,x
    rts
HBR_rf_w6:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_VALUE
    sta.w HB_COMP+10,x
    rts
HBR_rf_w7:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_VALUE
    sta.w HB_COMP+12,x
    rts
HBR_rf_w8:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_ATTR
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_VALUE
    sta.w HB_COMP+14,x
    rts
HBR_rf_wide:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    asl a
    sta.w HB_NEXT
    txa
    clc
    adc.w HB_NEXT
    tay
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    dec a
    sta.w HB_NEXT
    inx
    inx
    lda.w HB_ATTR
HBR_rf_wloop:
    sta.w HB_COMP,x
    inx
    inx
    dec.w HB_NEXT
    bne HBR_rf_wloop
    lda.w HB_VALUE
    sta.w HB_COMP,y
    rts

; Draw one middle column: A = attr, X = cell byte offset, Y = row count.
HBR_col:
    sta.w $1D02
    tya
    dec a
    asl a
    tay
    lda.w HB_TBL_HBRV,y
    sta.w $1D00
    jmp ($1D00)
HBRV_24:
    lda.w $1D02
    sta.w HB_COMP+1472,x
HBRV_23:
    lda.w $1D02
    sta.w HB_COMP+1408,x
HBRV_22:
    lda.w $1D02
    sta.w HB_COMP+1344,x
HBRV_21:
    lda.w $1D02
    sta.w HB_COMP+1280,x
HBRV_20:
    lda.w $1D02
    sta.w HB_COMP+1216,x
HBRV_19:
    lda.w $1D02
    sta.w HB_COMP+1152,x
HBRV_18:
    lda.w $1D02
    sta.w HB_COMP+1088,x
HBRV_17:
    lda.w $1D02
    sta.w HB_COMP+1024,x
HBRV_16:
    lda.w $1D02
    sta.w HB_COMP+960,x
HBRV_15:
    lda.w $1D02
    sta.w HB_COMP+896,x
HBRV_14:
    lda.w $1D02
    sta.w HB_COMP+832,x
HBRV_13:
    lda.w $1D02
    sta.w HB_COMP+768,x
HBRV_12:
    lda.w $1D02
    sta.w HB_COMP+704,x
HBRV_11:
    lda.w $1D02
    sta.w HB_COMP+640,x
HBRV_10:
    lda.w $1D02
    sta.w HB_COMP+576,x
HBRV_9:
    lda.w $1D02
    sta.w HB_COMP+512,x
HBRV_8:
    lda.w $1D02
    sta.w HB_COMP+448,x
HBRV_7:
    lda.w $1D02
    sta.w HB_COMP+384,x
HBRV_6:
    lda.w $1D02
    sta.w HB_COMP+320,x
HBRV_5:
    lda.w $1D02
    sta.w HB_COMP+256,x
HBRV_4:
    lda.w $1D02
    sta.w HB_COMP+192,x
HBRV_3:
    lda.w $1D02
    sta.w HB_COMP+128,x
HBRV_2:
    lda.w $1D02
    sta.w HB_COMP+64,x
HBRV_1:
    lda.w $1D02
    sta.w HB_COMP+0,x
    rts

HBRM_1:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    ldy.w HB_NEXT
    bne HBRM_1_hasright
    jmp HBRM_1_done
HBRM_1_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    ldy.w HB_NEXT
    dey
    bne HBRM_1_hasinner
    jmp HBRM_1_done
HBRM_1_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_1_col:
    sta.w HB_COMP+0,x
    inx
    inx
    dey
    bne HBRM_1_col
HBRM_1_done:
    jmp HBR_bottom
HBRM_2:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    ldy.w HB_NEXT
    bne HBRM_2_hasright
    jmp HBRM_2_done
HBRM_2_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    ldy.w HB_NEXT
    dey
    bne HBRM_2_hasinner
    jmp HBRM_2_done
HBRM_2_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_2_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    inx
    inx
    dey
    bne HBRM_2_col
HBRM_2_done:
    jmp HBR_bottom
HBRM_3:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    ldy.w HB_NEXT
    bne HBRM_3_hasright
    jmp HBRM_3_done
HBRM_3_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    ldy.w HB_NEXT
    dey
    bne HBRM_3_hasinner
    jmp HBRM_3_done
HBRM_3_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_3_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    inx
    inx
    dey
    bne HBRM_3_col
HBRM_3_done:
    jmp HBR_bottom
HBRM_4:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    ldy.w HB_NEXT
    bne HBRM_4_hasright
    jmp HBRM_4_done
HBRM_4_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    ldy.w HB_NEXT
    dey
    bne HBRM_4_hasinner
    jmp HBRM_4_done
HBRM_4_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_4_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    inx
    inx
    dey
    bne HBRM_4_col
HBRM_4_done:
    jmp HBR_bottom
HBRM_5:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    ldy.w HB_NEXT
    bne HBRM_5_hasright
    jmp HBRM_5_done
HBRM_5_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    ldy.w HB_NEXT
    dey
    bne HBRM_5_hasinner
    jmp HBRM_5_done
HBRM_5_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_5_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    inx
    inx
    dey
    bne HBRM_5_col
HBRM_5_done:
    jmp HBR_bottom
HBRM_6:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    ldy.w HB_NEXT
    bne HBRM_6_hasright
    jmp HBRM_6_done
HBRM_6_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    ldy.w HB_NEXT
    dey
    bne HBRM_6_hasinner
    jmp HBRM_6_done
HBRM_6_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_6_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    inx
    inx
    dey
    bne HBRM_6_col
HBRM_6_done:
    jmp HBR_bottom
HBRM_7:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    ldy.w HB_NEXT
    bne HBRM_7_hasright
    jmp HBRM_7_done
HBRM_7_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    ldy.w HB_NEXT
    dey
    bne HBRM_7_hasinner
    jmp HBRM_7_done
HBRM_7_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_7_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    inx
    inx
    dey
    bne HBRM_7_col
HBRM_7_done:
    jmp HBR_bottom
HBRM_8:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    ldy.w HB_NEXT
    bne HBRM_8_hasright
    jmp HBRM_8_done
HBRM_8_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    ldy.w HB_NEXT
    dey
    bne HBRM_8_hasinner
    jmp HBRM_8_done
HBRM_8_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_8_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    inx
    inx
    dey
    bne HBRM_8_col
HBRM_8_done:
    jmp HBR_bottom
HBRM_9:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    ldy.w HB_NEXT
    bne HBRM_9_hasright
    jmp HBRM_9_done
HBRM_9_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    ldy.w HB_NEXT
    dey
    bne HBRM_9_hasinner
    jmp HBRM_9_done
HBRM_9_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_9_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    inx
    inx
    dey
    bne HBRM_9_col
HBRM_9_done:
    jmp HBR_bottom
HBRM_10:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    ldy.w HB_NEXT
    bne HBRM_10_hasright
    jmp HBRM_10_done
HBRM_10_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    ldy.w HB_NEXT
    dey
    bne HBRM_10_hasinner
    jmp HBRM_10_done
HBRM_10_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_10_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    inx
    inx
    dey
    bne HBRM_10_col
HBRM_10_done:
    jmp HBR_bottom
HBRM_11:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    ldy.w HB_NEXT
    bne HBRM_11_hasright
    jmp HBRM_11_done
HBRM_11_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    ldy.w HB_NEXT
    dey
    bne HBRM_11_hasinner
    jmp HBRM_11_done
HBRM_11_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_11_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    inx
    inx
    dey
    bne HBRM_11_col
HBRM_11_done:
    jmp HBR_bottom
HBRM_12:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    ldy.w HB_NEXT
    bne HBRM_12_hasright
    jmp HBRM_12_done
HBRM_12_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    ldy.w HB_NEXT
    dey
    bne HBRM_12_hasinner
    jmp HBRM_12_done
HBRM_12_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_12_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    inx
    inx
    dey
    bne HBRM_12_col
HBRM_12_done:
    jmp HBR_bottom
HBRM_13:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    ldy.w HB_NEXT
    bne HBRM_13_hasright
    jmp HBRM_13_done
HBRM_13_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    ldy.w HB_NEXT
    dey
    bne HBRM_13_hasinner
    jmp HBRM_13_done
HBRM_13_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_13_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    inx
    inx
    dey
    bne HBRM_13_col
HBRM_13_done:
    jmp HBR_bottom
HBRM_14:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    ldy.w HB_NEXT
    bne HBRM_14_hasright
    jmp HBRM_14_done
HBRM_14_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    ldy.w HB_NEXT
    dey
    bne HBRM_14_hasinner
    jmp HBRM_14_done
HBRM_14_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_14_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    inx
    inx
    dey
    bne HBRM_14_col
HBRM_14_done:
    jmp HBR_bottom
HBRM_15:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    ldy.w HB_NEXT
    bne HBRM_15_hasright
    jmp HBRM_15_done
HBRM_15_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    ldy.w HB_NEXT
    dey
    bne HBRM_15_hasinner
    jmp HBRM_15_done
HBRM_15_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_15_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    inx
    inx
    dey
    bne HBRM_15_col
HBRM_15_done:
    jmp HBR_bottom
HBRM_16:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    ldy.w HB_NEXT
    bne HBRM_16_hasright
    jmp HBRM_16_done
HBRM_16_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    ldy.w HB_NEXT
    dey
    bne HBRM_16_hasinner
    jmp HBRM_16_done
HBRM_16_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_16_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    inx
    inx
    dey
    bne HBRM_16_col
HBRM_16_done:
    jmp HBR_bottom
HBRM_17:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    ldy.w HB_NEXT
    bne HBRM_17_hasright
    jmp HBRM_17_done
HBRM_17_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    ldy.w HB_NEXT
    dey
    bne HBRM_17_hasinner
    jmp HBRM_17_done
HBRM_17_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_17_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    inx
    inx
    dey
    bne HBRM_17_col
HBRM_17_done:
    jmp HBR_bottom
HBRM_18:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    ldy.w HB_NEXT
    bne HBRM_18_hasright
    jmp HBRM_18_done
HBRM_18_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    ldy.w HB_NEXT
    dey
    bne HBRM_18_hasinner
    jmp HBRM_18_done
HBRM_18_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_18_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    inx
    inx
    dey
    bne HBRM_18_col
HBRM_18_done:
    jmp HBR_bottom
HBRM_19:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    ldy.w HB_NEXT
    bne HBRM_19_hasright
    jmp HBRM_19_done
HBRM_19_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    ldy.w HB_NEXT
    dey
    bne HBRM_19_hasinner
    jmp HBRM_19_done
HBRM_19_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_19_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    inx
    inx
    dey
    bne HBRM_19_col
HBRM_19_done:
    jmp HBR_bottom
HBRM_20:
    lda.w HB_TMP4
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    sta.w HB_COMP+1216,x
    ldy.w HB_NEXT
    bne HBRM_20_hasright
    jmp HBRM_20_done
HBRM_20_hasright:
    ldx.w HB_TMP3
    lda.w HB_VALUE
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    sta.w HB_COMP+1216,x
    ldy.w HB_NEXT
    dey
    bne HBRM_20_hasinner
    jmp HBRM_20_done
HBRM_20_hasinner:
    ldx.w HB_CELLOFS
    inx
    inx
    lda.w HB_ATTR
HBRM_20_col:
    sta.w HB_COMP+0,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    sta.w HB_COMP+832,x
    sta.w HB_COMP+896,x
    sta.w HB_COMP+960,x
    sta.w HB_COMP+1024,x
    sta.w HB_COMP+1088,x
    sta.w HB_COMP+1152,x
    sta.w HB_COMP+1216,x
    inx
    inx
    dey
    bne HBRM_20_col
HBRM_20_done:
    jmp HBR_bottom
; Copy pending HUD dirty ranges into HB_COMP before drawing a new overlay.
HbApplyHudRanges:
    ldy.w HB_DRLEN
    bne +
    jmp HAP_empty
+
    sty.w HB_YCUR
    stz.w HB_TOPSIDE
HAP_entry:
    ldy.w HB_TOPSIDE
    cpy.w HB_YCUR
    bcc +
    jmp HAP_done
+
    lda.w HB_DRBUF,y
    sta.w HB_TMP3                ; byte offset
    lda.w HB_DRBUF+2,y
    sta.w HB_TMP4                ; byte length
    lda.w HB_TMP3
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w HB_TOPROW
    lda.w HB_TMP3
    clc
    adc.w HB_TMP4
    dec a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w HB_BOTROW
    lda.w HB_TOPSIDE
    clc
    adc #4.w
    sta.w HB_TOPSIDE
HAP_row:
    ldx.w HB_TOPROW
    lda.w HB_OLDROW,x
    and #$00FF.w
    bne +
    jmp HAP_rownext
+
    lda.w HB_TOPROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    lda.w HB_TMP3
    cmp.w HB_CELLOFS
    bcs +
    lda.w HB_CELLOFS
+   sta.w HB_NEXT
    lda.w HB_TMP3
    clc
    adc.w HB_TMP4
    dec a
    sta.w HB_ATTR
    lda.w HB_CELLOFS
    clc
    adc #63.w
    cmp.w HB_ATTR
    bcc +
    lda.w HB_ATTR
+   sec
    sbc.w HB_NEXT
    inc a
    lsr a
    beq HAP_rownext
    tay
    ldx.w HB_NEXT
    jsr HBR_copycells
HAP_rownext:
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bne +
    jmp HAP_entry
+
    inc.w HB_TOPROW
    bra HAP_row
HAP_done:
    stz.w HB_DRLEN
HAP_empty:
    rts

; Render the frozen log into HB_COMP (phase B of the split rebuild).
HbRenderLog:
    stz.w HB_YCUR
HRL_loop:
    ldy.w HB_YCUR
    cpy.w HB_LOGLEN
    bcc +
    rts
+
    lda.w HB_LOG,y
    sta.w HB_LEFT
    lda.w HB_LOG+2,y
    sta.w HB_RIGHT
    lda.w HB_LOG+4,y
    sta.w HB_TOPROW
    lda.w HB_LOG+6,y
    sta.w HB_BOTROW
    lda.w HB_LOG+8,y
    sta.w HB_PAL
    lda.w HB_LOG+10,y
    sta.w HB_TMP
    and #$000C.w
    bne HRL_special
    lda.w HB_TMP
    sta.w HB_TEXTCOL              ; keep attached-cross bits
    sta.w HB_TMP2
    and #$0001.w
    sta.w HB_TMP
    lda.w HB_TMP2
    and #$0002.w
    lsr a
    sta.w HB_TMP2
    jsr HBD_draw
    lda.w HB_TEXTCOL
    and #$4000.w
    beq HRL_next
    jsr HbDrawAttachedCross
    bra HRL_next
HRL_special:
    lda.w HB_TMP
    and #$0008.w
    beq HRL_single
    jsr HbDrawTextRec
    bra HRL_next
HRL_single:
    lda.w HB_TOPROW
    sta.w HB_ROW
    jsr HbEnsureRow
    lda.w HB_TMP
    and #$0001.w
    clc
    adc #(HB_TILE0+15).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TOPROW
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w HB_LEFT
    asl a
    tax
    lda.w HB_ATTR
    sta.w HB_COMP,x
HRL_next:
    lda.w HB_YCUR
    clc
    adc #12.w
    sta.w HB_YCUR
    jmp HRL_loop

; Draw the cross attached to a normal log record (flags bit14).
; A = full flags word.
HbDrawAttachedCross:
    sta.w HB_TMP4
    xba
    and #$003E.w
    lsr a
    sta.w HB_ROW
    jsr HbEnsureRow
    lda.w HB_TMP4
    jsr HbDrawCrossCell
    rts

; Draw the cross cell on HB_ROW.  A = flags word; row already active.
HbDrawCrossCell:
    sta.w HB_TMP2
    lsr a
    lsr a
    lsr a
    lsr a
    and #$001F.w
    sta.w HB_TMP3                  ; column
    lda.w HB_TMP2
    and #$8000.w
    beq HBDCC_plain
    lda #1.w
HBDCC_plain:
    clc
    adc #(HB_TILE0+15).w
    ora #$2C00.w
    sta.w HB_ATTR
    lda.w HB_ROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_TMP3
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    lda.w HB_ATTR
    sta.w HB_COMP,x
    rts

; Restore the attached cross cell from HUDMAP.  A = flags word.
HbEraseCrossCell:
    sta.w HB_TMP2
    xba
    and #$003E.w
    lsr a
    sta.w HB_ROW
    lda.w HB_TMP2
    lsr a
    lsr a
    lsr a
    lsr a
    and #$001F.w
    sta.w HB_TMP3
    lda.w HB_ROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_CELLOFS
    lda.w HB_TMP3
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    rts

; Draw one text record (flags bit3): L/R = column range, T = row,
; flags high byte = value (7 bits) | block kind (bit15).
HbDrawTextRec:
    lda.w HB_TOPROW
    sta.w HB_ROW
    jsr HbEnsureRow
    lda.w HB_TOPROW
    asl a
    tax
    lda.w HB_TBL_ROWOF,x
    sta.w HB_TMP2
    lda.w HB_LEFT
    asl a
    clc
    adc.w HB_TMP2
    sta.w HB_TMP2                ; destination cell byte offset
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    inc a
    sta.w HB_NEXT                ; total cells
    lda.w HB_TMP
    xba
    and #$007F.w
    sta.w HB_TMP3                ; value
    ldx #0
-   cmp #10.w
    bcc +
    sec
    sbc #10.w
    inx
    bra -
+   clc
    adc #27.w
    sta.w HB_ATTR
    lda.w HB_ATTR
    ora #$2000.w
    ora.w HB_PAL
    sta.w HB_ATTR                ; ones attr
    txa
    clc
    adc #27.w
    sta.w HB_VALUE
    lda.w HB_VALUE
    ora #$2000.w
    ora.w HB_PAL
    sta.w HB_VALUE               ; tens attr
    lda.w HB_NEXT
    sec
    sbc #2.w
    sta.w HB_NEXT                ; table glyph count (incl space)
    ldy.w HB_TMP2
    ldx #0
HBDTR_loop:
    lda.w HB_TMP
    and #$8000.w
    bne HBDTR_block
    sep #$20
    .ACCU 8
    lda.l HbHitText,x
    rep #$20
    .ACCU 16
    bra HBDTR_got
HBDTR_block:
    sep #$20
    .ACCU 8
    lda.l HbBlockText,x
    rep #$20
    .ACCU 16
HBDTR_got:
    and #$00FF.w
    ora #$2000.w
    ora.w HB_PAL
    sta.w HB_COMP,y
    iny
    iny
    inx
    dec.w HB_NEXT
    bne HBDTR_loop
    lda.w HB_VALUE
    sta.w HB_COMP,y
    iny
    iny
    lda.w HB_ATTR
    sta.w HB_COMP,y
    rts

; Screen pixel -> BG3 bitmap pixel, including SNES-scale HUD HDMA splits.
HbBgY:
    pha
    lda.w FSC_ON
    and #$00FF.w
    beq HBY_plain
    pla
    cmp #58.w
    bcs HBY_lower
    sec
    sbc #10.w
    rts
HBY_lower:
    cmp #164.w
    bcc HBY_done
    clc
    adc #12.w
HBY_done:
    rts
HBY_plain:
    pla
    rts

; Ground axis cross, one priority cell.
HbCross:
    lda.w HB_X0
    bpl HBC_x0ok
HBC_ret:
    rts
HBC_x0ok:
    cmp #256.w
    bcc +
    rts
+
    lda.w HB_X0
    lsr a
    lsr a
    lsr a
    sta.w HB_TMP2                    ; column
    lda.w HB_Y0
    sec
    sbc #5.w
    jsr HbBgY
    clc
    adc #4.w
    lsr a
    lsr a
    lsr a
    cmp #5.w
    bcs +
    rts
+
    cmp #27.w
    bcc +
    rts
+
    sta.w HB_TMP                     ; row
    lda.w HB_X0
    and #$0004.w
    lsr a
    lsr a
    sta.w HB_TMP4                    ; cross variant 0/1
    ldy.w HB_LOGLEN
    cpy.w HB_TEXTLEN
    beq HBC_standalone
    ; attach to this fighter's previous log record:
    ; bits4-8 col, bits9-13 row, bit14 present, bit15 variant
    lda.w HB_LOG-2,y
    and #$0003.w
    sta.w HB_CELLOFS
    lda.w HB_TMP2
    asl a
    asl a
    asl a
    asl a
    ora.w HB_CELLOFS
    sta.w HB_CELLOFS
    lda.w HB_TMP
    xba
    asl a
    ora.w HB_CELLOFS
    ora #$4000.w
    sta.w HB_CELLOFS
    lda.w HB_TMP4
    and #$0001.w
    beq HBC_novar
    lda.w HB_CELLOFS
    ora #$8000.w
    sta.w HB_CELLOFS
HBC_novar:
    lda.w HB_CELLOFS
    sta.w HB_LOG-2,y
    rts
HBC_standalone:
    cpy #HB_LOGEND.w
    bcc +
    jmp HBC_ret
+
    lda.w HB_TMP2
    sta.w HB_LOG,y
    sta.w HB_LOG+2,y
    lda.w HB_TMP
    sta.w HB_LOG+4,y
    sta.w HB_LOG+6,y
    lda #$2C00.w
    sta.w HB_LOG+8,y
    lda.w HB_TMP4
    ora #$0004.w
    sta.w HB_LOG+10,y
    tya
    clc
    adc #12.w
    tay
    sty.w HB_LOGLEN
    rts

; ---------------------------------------------------------------------------
; Stun frame counters
; ---------------------------------------------------------------------------

; X = fighter offset.  Advance the latch and linger state every tick.
HbStunState:
    txa
    lsr a
    lsr a
    lsr a
    tay
    lda.w FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq HBSS_hit
    cmp #S_GHIT.w
    beq HBSS_block
    cmp #S_AGUARD.w
    bne HBSS_decay
HBSS_block:
    lda #2.w
    bra HBSS_kind
HBSS_hit:
    lda #1.w
HBSS_kind:
    sta.w HB_TMP
    lda.w FP+F_HTIMER,x
    beq HBSS_decay
    lda.w HB_STUN+4,y
    cmp.w HB_TMP
    bne HBSS_latch
    lda.w HB_STUN,y
    beq HBSS_latch
    lda.w FP+F_HTIMER,x
    cmp.w HB_STUN,y
    bcs HBSS_latch
    lda.w HB_STUN,y
    sec
    sbc #1.w
    cmp.w FP+F_HTIMER,x
    beq HBSS_keep
HBSS_latch:
    lda.w FP+F_HTIMER,x
    sta.w HB_STUN+2,y
HBSS_keep:
    lda.w FP+F_HTIMER,x
    sta.w HB_STUN,y
    lda.w HB_TMP
    sta.w HB_STUN+4,y
    lda #90.w
    sta.w HB_STUN+6,y
    rts
HBSS_decay:
    lda #0
    sta.w HB_STUN,y
    lda.w HB_STUN+6,y
    beq HBSS_end
    dec a
    sta.w HB_STUN+6,y
HBSS_end:
    rts

; X = fighter offset.  Draw HITSTUN/BLOCKSTUN nn while lingering.
HbStunDraw:
    stx.w HB_SIDE
    txa
    lsr a
    lsr a
    lsr a
    tay
    lda.w HB_STUN+6,y
    bne +
    rts
+
    lda.w HB_STUN+2,y
    cmp #100.w
    bcc +
    lda #99.w
+   sta.w HB_VALUE
    lda.w HB_STUN+4,y
    cmp #2.w
    beq HBSD_blockstr
    stz.w HB_TMP4
    lda #10.w
    sta.w HB_TEXTLEN
    lda #$3400.w
    sta.w HB_PAL
    bra HBSD_position
HBSD_blockstr:
    lda #$8000.w
    sta.w HB_TMP4
    lda #12.w
    sta.w HB_TEXTLEN
    lda #$2C00.w
    sta.w HB_PAL
HBSD_position:
    ldx.w HB_SIDE
    lda.w HB_TEXTLEN
    lsr a
    sta.w HB_NEXT
    lda.w FP+F_X,x
    xba
    and #$00FF.w
    lsr a
    lsr a
    lsr a
    sec
    sbc.w HB_NEXT
    bpl +
    lda #0
+   cmp #19.w
    bcc +
    lda #19.w
+   sta.w HB_TEXTCOL
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w HB_TOPSIDE,x
    sec
    sbc #12.w
    bpl +
    lda #0
+   jsr HbBgY
    lsr a
    lsr a
    lsr a
    cmp #10.w
    bcs +
    lda #10.w
+   cmp #21.w
    bcc +
    lda #20.w
+   sta.w HB_TEXTROW
    ; one log record for the whole string (L..R columns, row T/B)
    ldy.w HB_LOGLEN
    cpy #HB_LOGEND.w
    bcs HBSD_nolog
    lda.w HB_TEXTCOL
    sta.w HB_LOG,y
    clc
    adc.w HB_TEXTLEN
    dec a
    sta.w HB_LOG+2,y
    lda.w HB_TEXTROW
    sta.w HB_LOG+4,y
    sta.w HB_LOG+6,y
    lda.w HB_PAL
    sta.w HB_LOG+8,y
    lda.w HB_VALUE
    xba
    ora #$0008.w
    ora.w HB_TMP4
    sta.w HB_LOG+10,y
    tya
    clc
    adc #12.w
    tay
    sty.w HB_LOGLEN
HBSD_nolog:
    rts

HbHitText:   .db 8,9,20,19,20,21,14,0,0,0      ; HITSTUN nn
HbBlockText: .db 2,12,15,3,11,19,20,21,14,0,0,0 ; BLOCKSTUN nn

; ---------------------------------------------------------------------------
; Presentation hooks
; ---------------------------------------------------------------------------

; The HUD DMA just sent scr1 (VRAM word address), scr2 bytes from HUDMAP.
; Never change its DP scratch or A/X/Y: telemetry and DMA setup follow.
HbNoteFar:
    php
    pha
    phx
    phy
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w HB_PREVON
    and #$00FF.w
    bne +
    jmp HBN_exit
+
    lda scr2
    cmp #2048.w
    bcc HBN_partial
    lda.w HB_PHASE
    and #$00FF.w
    beq HBN_fullset
    ; building: full HUD dirty range 0..2048
    stz.w HB_TMP3
    lda #1.w
    sta.w HB_TMP4
    bra HBN_append
HBN_fullset:
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_FULLHUD
    rep #$20
    .ACCU 16
    jmp HBN_exit
HBN_partial:
    lda scr1
    sec
    sbc #BG3MAP.w
    bcs +
    jmp HBN_exit
+
    sta.w HB_TMP3                ; word offset in BG3 map
    lda.w HB_PHASE
    and #$00FF.w
    beq HBN_partial_scan
    ; building: record every HUD range unconditionally
    lda #1.w
    sta.w HB_TMP4
    bra HBN_append
HBN_partial_scan:
    lda.w HB_TMP3
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda scr2
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    bne +
    jmp HBN_exit
+
    stz.w HB_TMP4                ; active-row-touched flag
HBN_next:
    cpx #32.w
    bcs HBN_append
    lda.w HB_ACTIVE,x
    and #$00FF.w
    beq +
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_NOTED,x
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w HB_TMP4
+   inx
    dey
    bne HBN_next
HBN_append:
    lda.w HB_TMP4
    and #$00FF.w
    bne +
    jmp HBN_exit
+
    lda.w HB_TMP3
    asl a
    sta.w HB_CELLOFS
    clc
    adc scr2
    cmp #2049.w
    bcc +
    jmp HBN_exit
+
    ldy.w HB_DRLEN
    cpy #64.w
    bcs HBN_flow
    lda.w HB_CELLOFS
    sta.w HB_DRBUF,y
    lda scr2
    sta.w HB_DRBUF+2,y
    tya
    clc
    adc #4.w
    sta.w HB_DRLEN
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_HUDANY
    rep #$20
    .ACCU 16
    jmp HBN_exit
HBN_flow:
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_FULLHUD
    rep #$20
    .ACCU 16
HBN_exit:
    ply
    plx
    pla
    plp
    rtl

; Budgeted 64-byte row DMAs on channel 6. A declined row stays queued.
HbPresentFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    lda.w HB_PHASE
    and #$00FF.w
    beq +
    jmp HBP_end
+
    lda.b gamestate
    and #$00FF.w
    cmp #1.w
    beq HBP_start
    cmp #2.w
    beq HBP_start
    jmp HBP_end
HBP_start:
    ; Nothing to send (always so with HITBOX off): leave in under two lines.
    ; The full walk took five, which starved the stage animation behind it.
    ldy #30
-   lda.w HB_DIRTY,y
    ora.w HB_NOTED,y
    bne HBP_work
    dey
    dey
    bpl -
    jmp HBP_end
HBP_work:
    ldy #0
HBP_row:
    lda.w HB_DIRTY,y
    and #$00FF.w
    bne HBP_send
    lda.w HB_NOTED,y
    and #$00FF.w
    beq HBP_advance
HBP_send:
    sty.w HB_ROW
    lda #64.w
    jsl VblankRoomFar
    bcc HBP_end
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    txa
    clc
    adc #HB_COMP.w
    sta.w HB_PTR
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #BG3MAP.w
    sta.l VMADDL
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l VMAIN
    lda #$01.b
    sta.l $4360
    lda #$18.b
    sta.l $4361
    rep #$20
    .ACCU 16
    lda.w HB_PTR
    sta.l $4362
    lda #64.w
    sta.l $4365
    sep #$20
    .ACCU 8
    lda #$7E.b
    sta.l $4364
    lda #$40.b
    sta.l MDMAEN
    lda #0
    sta.w HB_DIRTY,y
    sta.w HB_NOTED,y
    rep #$20
    .ACCU 16
HBP_advance:
    iny
    cpy #32.w
    beq HBP_end
    jmp HBP_row
HBP_end:
    ply
    plx
    pla
    plp
    rtl
; Generated fast rectangle writers: width 1..8, height 1..10.
HBFA_1_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    rts
HBFA_2_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    rts
HBFA_3_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    rts
HBFA_4_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    rts
HBFA_5_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    rts
HBFA_6_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    rts
HBFA_7_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    rts
HBFA_8_1:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    rts
HBFA_1_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    rts
HBFA_2_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    rts
HBFA_3_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    rts
HBFA_4_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    rts
HBFA_5_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    rts
HBFA_6_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    rts
HBFA_7_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    rts
HBFA_8_2:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    rts
HBFA_1_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    rts
HBFA_2_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+130,x
    rts
HBFA_3_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+132,x
    rts
HBFA_4_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+134,x
    rts
HBFA_5_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+136,x
    rts
HBFA_6_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+138,x
    rts
HBFA_7_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+140,x
    rts
HBFA_8_3:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+142,x
    rts
HBFA_1_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    rts
HBFA_2_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+194,x
    rts
HBFA_3_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+196,x
    rts
HBFA_4_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+198,x
    rts
HBFA_5_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+200,x
    rts
HBFA_6_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+202,x
    rts
HBFA_7_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+204,x
    rts
HBFA_8_4:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+206,x
    rts
HBFA_1_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    rts
HBFA_2_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+258,x
    rts
HBFA_3_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+260,x
    rts
HBFA_4_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+262,x
    rts
HBFA_5_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+264,x
    rts
HBFA_6_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+266,x
    rts
HBFA_7_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+268,x
    rts
HBFA_8_5:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+270,x
    rts
HBFA_1_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    rts
HBFA_2_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+322,x
    rts
HBFA_3_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+324,x
    rts
HBFA_4_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+326,x
    rts
HBFA_5_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+328,x
    rts
HBFA_6_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+330,x
    rts
HBFA_7_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+268,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+332,x
    rts
HBFA_8_6:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    sta.w HB_COMP+270,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+332,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+334,x
    rts
HBFA_1_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    rts
HBFA_2_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+386,x
    rts
HBFA_3_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+388,x
    rts
HBFA_4_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+390,x
    rts
HBFA_5_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+392,x
    rts
HBFA_6_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+394,x
    rts
HBFA_7_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+332,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+396,x
    rts
HBFA_8_7:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+332,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    sta.w HB_COMP+270,x
    sta.w HB_COMP+334,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+396,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+398,x
    rts
HBFA_1_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    rts
HBFA_2_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+450,x
    rts
HBFA_3_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+452,x
    rts
HBFA_4_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+454,x
    rts
HBFA_5_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+456,x
    rts
HBFA_6_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+458,x
    rts
HBFA_7_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+396,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+460,x
    rts
HBFA_8_8:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+396,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    sta.w HB_COMP+270,x
    sta.w HB_COMP+334,x
    sta.w HB_COMP+398,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+460,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+462,x
    rts
HBFA_1_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    rts
HBFA_2_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+514,x
    rts
HBFA_3_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+516,x
    rts
HBFA_4_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+518,x
    rts
HBFA_5_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+520,x
    rts
HBFA_6_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+522,x
    rts
HBFA_7_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+396,x
    sta.w HB_COMP+460,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+522,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+524,x
    rts
HBFA_8_9:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+396,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+460,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    sta.w HB_COMP+270,x
    sta.w HB_COMP+334,x
    sta.w HB_COMP+398,x
    sta.w HB_COMP+462,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+524,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+526,x
    rts
HBFA_1_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    rts
HBFA_2_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+578,x
    rts
HBFA_3_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+516,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+580,x
    rts
HBFA_4_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+518,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+582,x
    rts
HBFA_5_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+520,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+584,x
    rts
HBFA_6_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+522,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+586,x
    rts
HBFA_7_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+12,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+522,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+76,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+396,x
    sta.w HB_COMP+460,x
    sta.w HB_COMP+524,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+586,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+588,x
    rts
HBFA_8_10:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    sta.w HB_COMP+10,x
    sta.w HB_COMP+12,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+14,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+74,x
    sta.w HB_COMP+76,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+140,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+204,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+268,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+332,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+396,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+460,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+524,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+78,x
    sta.w HB_COMP+142,x
    sta.w HB_COMP+206,x
    sta.w HB_COMP+270,x
    sta.w HB_COMP+334,x
    sta.w HB_COMP+398,x
    sta.w HB_COMP+462,x
    sta.w HB_COMP+526,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+586,x
    sta.w HB_COMP+588,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+590,x
    rts
; Tall generated rectangle writers: width 1..6, height 11..14.
HBFT_1_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    rts
HBFT_2_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+642,x
    rts
HBFT_3_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+580,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+642,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+644,x
    rts
HBFT_4_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+582,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+646,x
    rts
HBFT_5_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+584,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+648,x
    rts
HBFT_6_11:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+586,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+648,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+650,x
    rts
HBFT_1_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    rts
HBFT_2_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+706,x
    rts
HBFT_3_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+644,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+706,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+708,x
    rts
HBFT_4_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+646,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+710,x
    rts
HBFT_5_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+648,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+712,x
    rts
HBFT_6_12:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+648,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+586,x
    sta.w HB_COMP+650,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    sta.w HB_COMP+712,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+714,x
    rts
HBFT_1_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    rts
HBFT_2_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+706,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+770,x
    rts
HBFT_3_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+706,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+708,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+770,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+772,x
    rts
HBFT_4_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+710,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+774,x
    rts
HBFT_5_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+648,x
    sta.w HB_COMP+712,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    sta.w HB_COMP+774,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+776,x
    rts
HBFT_6_13:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+648,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    sta.w HB_COMP+712,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+586,x
    sta.w HB_COMP+650,x
    sta.w HB_COMP+714,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    sta.w HB_COMP+774,x
    sta.w HB_COMP+776,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+778,x
    rts
HBFT_1_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    rts
HBFT_2_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+2,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+770,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+834,x
    rts
HBFT_3_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+4,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+770,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+68,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+772,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+834,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+836,x
    rts
HBFT_4_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+6,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+70,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+710,x
    sta.w HB_COMP+774,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+834,x
    sta.w HB_COMP+836,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+838,x
    rts
HBFT_5_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+8,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    sta.w HB_COMP+774,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+72,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+648,x
    sta.w HB_COMP+712,x
    sta.w HB_COMP+776,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+834,x
    sta.w HB_COMP+836,x
    sta.w HB_COMP+838,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+840,x
    rts
HBFT_6_14:
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_COMP+0,x
    lda.w HB_PAL
    ora #(HB_TILE0+1).w
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    sta.w HB_COMP+8,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_COMP+10,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    sta.w HB_COMP+256,x
    sta.w HB_COMP+320,x
    sta.w HB_COMP+384,x
    sta.w HB_COMP+448,x
    sta.w HB_COMP+512,x
    sta.w HB_COMP+576,x
    sta.w HB_COMP+640,x
    sta.w HB_COMP+704,x
    sta.w HB_COMP+768,x
    lda.w HB_PAL
    ora #(HB_TILE0+0).w
    sta.w HB_COMP+66,x
    sta.w HB_COMP+68,x
    sta.w HB_COMP+70,x
    sta.w HB_COMP+72,x
    sta.w HB_COMP+130,x
    sta.w HB_COMP+132,x
    sta.w HB_COMP+134,x
    sta.w HB_COMP+136,x
    sta.w HB_COMP+194,x
    sta.w HB_COMP+196,x
    sta.w HB_COMP+198,x
    sta.w HB_COMP+200,x
    sta.w HB_COMP+258,x
    sta.w HB_COMP+260,x
    sta.w HB_COMP+262,x
    sta.w HB_COMP+264,x
    sta.w HB_COMP+322,x
    sta.w HB_COMP+324,x
    sta.w HB_COMP+326,x
    sta.w HB_COMP+328,x
    sta.w HB_COMP+386,x
    sta.w HB_COMP+388,x
    sta.w HB_COMP+390,x
    sta.w HB_COMP+392,x
    sta.w HB_COMP+450,x
    sta.w HB_COMP+452,x
    sta.w HB_COMP+454,x
    sta.w HB_COMP+456,x
    sta.w HB_COMP+514,x
    sta.w HB_COMP+516,x
    sta.w HB_COMP+518,x
    sta.w HB_COMP+520,x
    sta.w HB_COMP+578,x
    sta.w HB_COMP+580,x
    sta.w HB_COMP+582,x
    sta.w HB_COMP+584,x
    sta.w HB_COMP+642,x
    sta.w HB_COMP+644,x
    sta.w HB_COMP+646,x
    sta.w HB_COMP+648,x
    sta.w HB_COMP+706,x
    sta.w HB_COMP+708,x
    sta.w HB_COMP+710,x
    sta.w HB_COMP+712,x
    sta.w HB_COMP+770,x
    sta.w HB_COMP+772,x
    sta.w HB_COMP+774,x
    sta.w HB_COMP+776,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_COMP+74,x
    sta.w HB_COMP+138,x
    sta.w HB_COMP+202,x
    sta.w HB_COMP+266,x
    sta.w HB_COMP+330,x
    sta.w HB_COMP+394,x
    sta.w HB_COMP+458,x
    sta.w HB_COMP+522,x
    sta.w HB_COMP+586,x
    sta.w HB_COMP+650,x
    sta.w HB_COMP+714,x
    sta.w HB_COMP+778,x
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_COMP+832,x
    lda.w HB_PAL
    ora #(HB_TILE0+2).w
    sta.w HB_COMP+834,x
    sta.w HB_COMP+836,x
    sta.w HB_COMP+838,x
    sta.w HB_COMP+840,x
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_COMP+842,x
    rts
HbFastTbl2:
    .dw HBFT_1_11,HBFT_2_11,HBFT_3_11,HBFT_4_11,HBFT_5_11,HBFT_6_11
    .dw HBFT_1_12,HBFT_2_12,HBFT_3_12,HBFT_4_12,HBFT_5_12,HBFT_6_12
    .dw HBFT_1_13,HBFT_2_13,HBFT_3_13,HBFT_4_13,HBFT_5_13,HBFT_6_13
    .dw HBFT_1_14,HBFT_2_14,HBFT_3_14,HBFT_4_14,HBFT_5_14,HBFT_6_14
.ENDS
