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
.DEFINE HB_LOG      $D400               ; rectangles drawn last frame (4 bytes each)
.DEFINE HB_NEWLOG   $D600               ; rectangles drawn this frame
.DEFINE HB_OLDROW   $D800               ; active rows from the previous frame
.DEFINE HB_LOGEND   $1FD                ; max append offset in a 512-byte log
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
.DEFINE HB_NEWLEN   HB_STATE+244        ; byte length of HB_NEWLOG
.DEFINE HB_HUDROW   $D860               ; rows touched by a HUD DMA (32 bytes)
.DEFINE HB_FULLHUD  $D850               ; full 2 KiB HUD repaint pending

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
    ldx #0
HBB_oldrow:
    lda.w HB_ACTIVE,x
    sta.w HB_OLDROW,x
    lda #0
    sta.w HB_ACTIVE,x
    inx
    cpx #32.w
    bne HBB_oldrow
    lda #0
    sta.w HB_FULLHUD
    lda #1.b
    sta.w HB_PREVON
    rep #$20
    .ACCU 16
    jsr HbEraseOld
    stz.w HB_NEWLEN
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
    ldx #0
HBB_copylog:
    cpx.w HB_NEWLEN
    bcc +
    bra HBB_copydone
+
    lda.w HB_NEWLOG,x
    sta.w HB_LOG,x
    inx
    inx
    bra HBB_copylog
HBB_copydone:
    lda.w HB_NEWLEN
    sta.w HB_LOGLEN
    ; Mark every row that had overlay cells last or this frame.
    sep #$20
    .ACCU 8
    ldx #0
HBB_dirtyrow:
    lda.w HB_ACTIVE,x
    ora.w HB_OLDROW,x
    beq +
    lda #1.b
    sta.w HB_DIRTY,x
+
    inx
    cpx #32.w
    bne HBB_dirtyrow
    rep #$20
    .ACCU 16
    jsr HbMergeHudRows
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
    sep #$20
    .ACCU 8
    lda.w HB_ACTIVE,x
    bne HBER_done
    lda.w HB_OLDROW,x
    bne HBER_mark
    rep #$20
    .ACCU 16
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy #0
HBER_copy:
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    inx
    inx
    iny
    cpy #32.w
    bne HBER_copy
    ldx.w HB_ROW
    sep #$20
    .ACCU 8
HBER_mark:
    lda #1.b
    sta.w HB_ACTIVE,x
HBER_done:
    rep #$20
    .ACCU 16
    rts

; Restore last frame's overlay cells from HUDMAP (column-major, no row loop).
HbEraseOld:
    ldy #0
HBE_rect:
    cpy.w HB_LOGLEN
    bcc +
    rts
+
    sty.w HB_YCUR
    lda.w HB_LOG,y
    sta.w HB_TMP4
    and #$001F.w
    sta.w HB_LEFT
    lda.w HB_TMP4
    xba
    and #$001F.w
    sta.w HB_RIGHT
    lda.w HB_LOG+2,y
    sta.w HB_TMP4
    and #$001F.w
    sta.w HB_TOPROW
    lda.w HB_TMP4
    xba
    and #$001F.w
    sta.w HB_BOTROW
    ; width
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    inc a
    sta.w HB_TMP3
    ; top row
    lda.w HB_TOPROW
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
    ldy.w HB_TMP3
    jsr HBR_copycells
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bne +
    jmp HBE_nextrect
+
    ; middle rows: R = bot - top - 1
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    dec a
    beq HBE_bottom
    sta.w HB_ENDOFS
    lda.w HB_TOPROW
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    sta.w HB_NEXT
HBE_midcol:
    lda.w HB_NEXT
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    ldy.w HB_ENDOFS
HBE_col4:
    cpy #4.w
    bcc HBE_colrem
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    lda.w HUDMAP+64,x
    sta.w HB_COMP+64,x
    lda.w HUDMAP+128,x
    sta.w HB_COMP+128,x
    lda.w HUDMAP+192,x
    sta.w HB_COMP+192,x
    txa
    clc
    adc #256.w
    tax
    dey
    dey
    dey
    dey
    bra HBE_col4
HBE_colrem:
    cpy #0.w
    beq HBE_coldone
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    txa
    clc
    adc #64.w
    tax
    dey
    bra HBE_colrem
HBE_coldone:
    inc.w HB_NEXT
    lda.w HB_NEXT
    cmp.w HB_RIGHT
    beq HBE_midcol
    bcc HBE_midcol
HBE_bottom:
    lda.w HB_BOTROW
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
    ldy.w HB_TMP3
    jsr HBR_copycells
HBE_nextrect:
    ldy.w HB_YCUR
    iny
    iny
    iny
    iny
    jmp HBE_rect

; Copy Y cells from HUDMAP to HB_COMP starting at byte offset X.
HBR_copycells:
    cpy #4.w
    bcc HBR_cc_rem
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    lda.w HUDMAP+2,x
    sta.w HB_COMP+2,x
    lda.w HUDMAP+4,x
    sta.w HB_COMP+4,x
    lda.w HUDMAP+6,x
    sta.w HB_COMP+6,x
    txa
    clc
    adc #8.w
    tax
    dey
    dey
    dey
    dey
    bra HBR_copycells
HBR_cc_rem:
    cpy #0.w
    beq HBR_cc_done
    lda.w HUDMAP,x
    sta.w HB_COMP,x
    inx
    inx
    dey
    bra HBR_cc_rem
HBR_cc_done:
    rts

; Merge HUDMAP changes into active rows touched by a HUD DMA.
HbMergeHudRows:
    stz.w HB_ROW
HHR_row:
    ldy.w HB_ROW
    lda.w HB_HUDROW,y
    and #$00FF.w
    bne +
    jmp HHR_nextrow
+
    sep #$20
    .ACCU 8
    lda #0
    sta.w HB_HUDROW,y
    rep #$20
    .ACCU 16
    lda.w HB_ACTIVE,y
    and #$00FF.w
    bne +
    jmp HHR_nextrow
+
    ; fresh HUD row
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    ldx.w HB_CELLOFS
    ldy #32.w
    jsr HBR_copycells
    ; overlay log rectangles in order, clipped to this row
    ldy #0
HHR_rect:
    cpy.w HB_LOGLEN
    bcc +
    jmp HHR_rowdone
+
    sty.w HB_YCUR
    lda.w HB_LOG,y
    sta.w HB_TMP4
    and #$001F.w
    sta.w HB_LEFT
    lda.w HB_TMP4
    xba
    and #$001F.w
    sta.w HB_RIGHT
    lda.w HB_TMP4
    and #$0040.w
    beq +
    jmp HHR_cross
+
    ; normal rectangle: check row in [top,bot]
    lda.w HB_LOG+2,y
    sta.w HB_TMP4
    and #$001F.w
    sta.w HB_TOPROW
    lda.w HB_TMP4
    xba
    and #$001F.w
    sta.w HB_BOTROW
    cmp.w HB_ROW
    bcs +
    jmp HHR_nextrect
+
    lda.w HB_TOPROW
    cmp.w HB_ROW
    bcc +
    jmp HHR_nextrect
+
    ; lvar/rvar from log bytes
    lda.w HB_LOG,y
    sta.w HB_TMP
    and #$0020.w
    beq +
    lda #1.w
    bra ++
+
    lda #0
++  sta.w HB_TMP2                        ; rvar? no: leftbyte bit5 -> lvar
    lda.w HB_TMP
    xba
    and #$0020.w
    beq +
    lda #1.w
    bra ++
+
    lda #0
++  sta.w HB_TMP3                        ; rvar
    ; palette base from top byte bits5-7
    lda.w HB_TMP4
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    xba
    ora #$2000.w
    sta.w HB_PAL
    ; pick row kind: top / bottom / middle
    lda.w HB_ROW
    cmp.w HB_TOPROW
    bne HHR_not_top
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+7).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #(HB_TILE0+1).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP3
    clc
    adc #(HB_TILE0+9).w
    ora.w HB_PAL
    sta.w HB_VALUE
    bra HHR_attrs_ready
HHR_not_top:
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
    lda.w HB_TMP3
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
    lda.w HB_TMP3
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_VALUE
HHR_attrs_ready:
    ; offset of left cell in this row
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
    jsr HBR_rowcells
    bra HHR_nextrect
HHR_cross:
    ; cross cell: left byte bit6 set, variant in bit5, row in top byte
    lda.w HB_LOG+2,y
    and #$001F.w
    cmp.w HB_ROW
    beq +
    jmp HHR_nextrect
+
    lda.w HB_TMP4
    and #$0020.w
    beq +
    lda #(HB_TILE0+16).w
    bra ++
+
    lda #(HB_TILE0+15).w
++  ora #$2C00.w
    sta.w HB_ATTR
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
    iny
    iny
    iny
    iny
    jmp HHR_rect
HHR_rowdone:
    sep #$20
    .ACCU 8
    ldy.w HB_ROW
    lda #1.b
    sta.w HB_DIRTY,y
    rep #$20
    .ACCU 16
HHR_nextrow:
    inc.w HB_ROW
    lda.w HB_ROW
    cmp #32.w
    bcc +
    jmp HHR_done
+
    jmp HHR_row
HHR_done:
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
    sta.l $7E0000+HB_FULLHUD
    rep #$20
    .ACCU 16
    stz.w HB_LOGLEN
    stz.w HB_NEWLEN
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
    rep #$20
    .ACCU 16
    plp
    rtl

; ---------------------------------------------------------------------------
; Fighter boxes
; ---------------------------------------------------------------------------

; X = fighter offset.  Push box, hurt boxes and attack boxes, in that order.
HbFighter:
    stx.w HB_SIDE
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
    lda.w FP+F_HURTBOX,x
    jsr HbSetPointer
    jsr HbBoxes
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
    lda.w FP+F_HURTBOX,x
    jsr HbSetPointer
    lda #$2C00.w                  ; blue hurt, palette 3
    sta.w HB_PAL
    jsr HbBoxes
HBF_red:
    ldx.w HB_SIDE
    lda.w FP+F_ATKBOX,x
    beq HBF_cross
    stz.w HB_SCAN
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

HbBoxes:
    ldx.w HB_SIDE
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.l HO_SIDE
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
    bne HBO_next
    rts
HBO_next:
    jsl BoxDecodeFar
    sty.w HB_YCUR
    jsl FscBoxFar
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
    ldy.w HB_YCUR
    sep #$20
    .ACCU 8
    dec.w HB_COUNT
    rep #$20
    .ACCU 16
    lda.w HB_COUNT
    and #$00FF.w
    beq HBO_finished
    jmp HBO_next
HBO_finished:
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
    lda.w HB_Y0
    cmp.w HB_Y1
    bcc +
    beq +
    rts
+
    lda.w HB_X0
    bmi HBR_x0zero
    cmp #256.w
    bcc +
    jmp HBR_done
HBR_x0zero:
    lda #0
+   clc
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
    cmp #256.w
    bcc +
    lda #256.w
+   cmp.w HB_X0
    bne +
    jmp HBR_done
+   bcs +
    jmp HBR_done
+
    dec a
    sta.w HB_X1
    lda.w HB_Y0
    bmi HBR_y0zero
    cmp #224.w
    bcc +
    jmp HBR_done
HBR_y0zero:
    lda #0
+   jsr HbBgY
    lsr a
    lsr a
    lsr a
    sta.w HB_TOPROW
    lda.w HB_Y1
    bpl +
    jmp HBR_done
+
    cmp #224.w
    bcc +
    lda #224.w
+   dec a
    jsr HbBgY
    lsr a
    lsr a
    lsr a
    sta.w HB_BOTROW
    lda.w HB_TOPROW
    cmp #5.w
    bcs +
    lda #5.w
    sta.w HB_TOPROW
+   lda.w HB_BOTROW
    cmp #26.w
    bcc +
    lda #26.w
    sta.w HB_BOTROW
+   lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bcc +
    jmp HBR_done
+
    lda.w HB_X0
    lsr a
    lsr a
    lsr a
    sta.w HB_LEFT
    lda.w HB_X1
    lsr a
    lsr a
    lsr a
    sta.w HB_RIGHT
    ; edge variants
    lda.w HB_X0
    and #$0004.w
    lsr a
    lsr a
    sta.w HB_TMP                        ; lvar
    lda.w HB_X1
    and #$0004.w
    lsr a
    lsr a
    sta.w HB_TMP2                       ; rvar
    ; append rectangle (leftbyte, rightbyte, topbyte, botbyte)
    ldy.w HB_NEWLEN
    cpy #HB_LOGEND.w
    bcs HBR_nologrect
    lda.w HB_TMP
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_TMP4
    lda.w HB_LEFT
    ora.w HB_TMP4
    sta.w HB_TMP4                       ; leftbyte
    lda.w HB_TMP2
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_VALUE
    lda.w HB_RIGHT
    ora.w HB_VALUE
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG,y
    lda.w HB_PAL
    xba
    lsr a
    lsr a
    and #$0007.w
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w HB_TOPROW
    sta.w HB_TMP4
    lda.w HB_BOTROW
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG+2,y
    iny
    iny
    iny
    iny
    sty.w HB_NEWLEN
HBR_nologrect:
    ; ensure every row of the box is active/initialised
    lda.w HB_TOPROW
    sta.w HB_ROW
HBR_ensloop:
    jsr HbEnsureRow
    lda.w HB_ROW
    cmp.w HB_BOTROW
    beq HBR_ensdone
    inc.w HB_ROW
    bra HBR_ensloop
HBR_ensdone:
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
    jsr HBR_rowcells
    lda.w HB_TOPROW
    cmp.w HB_BOTROW
    bne +
    rts
+
    ; middle rows (column-major, 4 rows per store group)
    lda.w HB_BOTROW
    sec
    sbc.w HB_TOPROW
    dec a
    bne +
    jmp HBR_bottom
+
    sta.w HB_ENDOFS
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+3).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #HB_TILE0.w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+5).w
    ora.w HB_PAL
    sta.w HB_VALUE
    lda.w HB_TOPROW
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_CELLOFS
    lda.w HB_LEFT
    sta.w HB_NEXT
HBR_midcol:
    lda.w HB_NEXT
    asl a
    clc
    adc.w HB_CELLOFS
    tax
    lda.w HB_NEXT
    cmp.w HB_LEFT
    bne +
    lda.w HB_TMP4
    bra HBR_midattr
+
    cmp.w HB_RIGHT
    bne +
    lda.w HB_VALUE
    bra HBR_midattr
+
    lda.w HB_ATTR
HBR_midattr:
    ldy.w HB_ENDOFS
HBR_mid4:
    cpy #4.w
    bcc HBR_midrem
    sta.w HB_COMP,x
    sta.w HB_COMP+64,x
    sta.w HB_COMP+128,x
    sta.w HB_COMP+192,x
    txa
    clc
    adc #256.w
    tax
    dey
    dey
    dey
    dey
    bra HBR_mid4
HBR_midrem:
    cpy #0.w
    beq HBR_middone
    sta.w HB_COMP,x
    txa
    clc
    adc #64.w
    tax
    dey
    bra HBR_midrem
HBR_middone:
    inc.w HB_NEXT
    lda.w HB_NEXT
    cmp.w HB_RIGHT
    beq HBR_midcol
    bcc HBR_midcol
HBR_bottom:
    ; bottom row
    lda.w HB_TMP
    clc
    adc #(HB_TILE0+11).w
    ora.w HB_PAL
    sta.w HB_TMP4
    lda #(HB_TILE0+2).w
    ora.w HB_PAL
    sta.w HB_ATTR
    lda.w HB_TMP2
    clc
    adc #(HB_TILE0+13).w
    ora.w HB_PAL
    sta.w HB_VALUE
    lda.w HB_BOTROW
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
    jsr HBR_rowcells
HBR_done:
    rts

; Draw one row: HB_TMP3 = left cell offset, HB_LEFT/HB_RIGHT = columns,
; HB_TMP4/HB_ATTR/HB_VALUE = left/mid/right tile attrs.
HBR_rowcells:
    ldx.w HB_TMP3
    lda.w HB_TMP4
    sta.w HB_COMP,x
    lda.w HB_LEFT
    cmp.w HB_RIGHT
    beq HBR_rc_done
    inx
    inx
    lda.w HB_RIGHT
    sec
    sbc.w HB_LEFT
    dec a
    tay
    beq HBR_rc_middone
    lda.w HB_ATTR
HBR_rc4:
    cpy #4.w
    bcc HBR_rc_rem
    sta.w HB_COMP,x
    sta.w HB_COMP+2,x
    sta.w HB_COMP+4,x
    sta.w HB_COMP+6,x
    txa
    clc
    adc #8.w
    tax
    dey
    dey
    dey
    dey
    bra HBR_rc4
HBR_rc_rem:
    cpy #0.w
    beq HBR_rc_middone
    sta.w HB_COMP,x
    inx
    inx
    dey
    bra HBR_rc_rem
HBR_rc_middone:
    lda.w HB_VALUE
    sta.w HB_COMP,x
HBR_rc_done:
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
    bpl +
    rts
+   cmp #256.w
    bcc +
    rts
+   sta.w HB_ROW                        ; temp col value in Y0? no store later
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
+   cmp #27.w
    bcc +
    rts
+   sta.w HB_ROW
    jsr HbEnsureRow
    lda.w HB_ROW
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w HB_TMP
    lda.w HB_X0
    lsr a
    lsr a
    lsr a
    sta.w HB_TMP2
    clc
    adc.w HB_TMP
    asl a
    tax                                 ; cell byte offset
    ; log the single-cell cross with special bit6 and variant bit5
    ldy.w HB_NEWLEN
    cpy #HB_LOGEND.w
    bcs HBCross_nolog
    lda.w HB_X0
    and #$0004.w
    beq +
    lda #$0020.w
    bra ++
+
    lda #0
++  sta.w HB_TMP4
    lda.w HB_TMP2
    ora.w HB_TMP4
    ora #$0040.w
    sta.w HB_TMP4                       ; leftbyte
    lda.w HB_TMP2
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG,y
    lda.w HB_ROW
    ora #$0060.w                        ; palette 3 -> bits5-7 = 3
    sta.w HB_TMP4
    lda.w HB_ROW
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG+2,y
    iny
    iny
    iny
    iny
    sty.w HB_NEWLEN
HBCross_nolog:
    lda.w HB_X0
    and #$0004.w
    beq +
    lda #(HB_TILE0+16).w
    bra ++
+
    lda #(HB_TILE0+15).w
++  ora #$2C00.w
    sta.w HB_COMP,x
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
    lda #HbHitText.w
    sta.w HB_TEXTPTR
    lda #10.w
    sta.w HB_TEXTLEN
    lda #$3400.w
    sta.w HB_PAL
    bra HBSD_position
HBSD_blockstr:
    lda #HbBlockText.w
    sta.w HB_TEXTPTR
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
    lda.w HB_TEXTROW
    sta.w HB_ROW
    jsr HbEnsureRow
    ; log the text row span (textcol .. textcol+len-1, textrow)
    ldy.w HB_NEWLEN
    cpy #HB_LOGEND.w
    bcs HBSD_nolog
    lda.w HB_TEXTCOL
    sta.w HB_TMP4
    lda.w HB_TEXTCOL
    clc
    adc.w HB_TEXTLEN
    dec a
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG,y
    ; top byte: row | palIdx<<5
    lda.w HB_PAL
    xba
    lsr a
    lsr a
    and #$0007.w
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w HB_TEXTROW
    sta.w HB_TMP4
    lda.w HB_TEXTROW
    xba
    ora.w HB_TMP4
    sta.w HB_NEWLOG+2,y
    iny
    iny
    iny
    iny
    sty.w HB_NEWLEN
HBSD_nolog:
    ldy #0
HBSD_char:
    cpy.w HB_TEXTLEN
    bcc +
    rts
+
    tya
    clc
    adc.w HB_TEXTCOL
    sta.w HB_TMP
    lda.w HB_TEXTROW
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w HB_TMP
    asl a
    sta.w HB_CELLOFS
    lda.w HB_TEXTLEN
    sec
    sbc #2.w
    sta.w HB_TMP
    cpy.w HB_TMP
    beq HBSD_tens
    lda.w HB_TMP
    inc a
    sta.w HB_TMP
    cpy.w HB_TMP
    beq HBSD_ones
    lda.w HB_TEXTPTR
    cmp #HbHitText.w
    beq HBSD_hitglyph
    tyx
    sep #$20
    .ACCU 8
    lda.l HbBlockText,x
    rep #$20
    .ACCU 16
    bra HBSD_glyph
HBSD_hitglyph:
    tyx
    sep #$20
    .ACCU 8
    lda.l HbHitText,x
    rep #$20
    .ACCU 16
HBSD_glyph:
    and #$00FF.w
    bra HBSD_write
HBSD_tens:
    lda.w HB_VALUE
    ldx #0
-   cmp #10.w
    bcc +
    sec
    sbc #10.w
    inx
    bra -
+   txa
    clc
    adc #27.w
    bra HBSD_write
HBSD_ones:
    lda.w HB_VALUE
-   cmp #10.w
    bcc +
    sec
    sbc #10.w
    bra -
+   clc
    adc #27.w
HBSD_write:
    ora #$2000.w
    ora.w HB_PAL
    ldx.w HB_CELLOFS
    sta.w HB_COMP,x
    iny
    jmp HBSD_char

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
    beq HBN_exit
    lda scr2
    cmp #2048.w
    bcc HBN_partial
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_FULLHUD
    rep #$20
    .ACCU 16
    bra HBN_exit
HBN_partial:
    lda scr1
    sec
    sbc #BG3MAP.w
    bcc HBN_exit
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
    beq HBN_exit
HBN_next:
    cpx #32.w
    bcs HBN_exit
    lda.w HB_ACTIVE,x
    and #$00FF.w
    beq +
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w HB_NOTED,x
    sta.w HB_HUDROW,x
    rep #$20
    .ACCU 16
+   inx
    dey
    bne HBN_next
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
    lda.b gamestate
    and #$00FF.w
    cmp #1.w
    beq HBP_start
    cmp #2.w
    beq HBP_start
    jmp HBP_end
HBP_start:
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
.ENDS
