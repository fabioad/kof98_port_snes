; Keep a cold SD seek alive across frame boundaries.
;
; A seek must never be issued while the port is busy.  The SD2SNES services
; one at a time and, when it finishes, clears the busy flag *and* the pending
; request: a seek written meanwhile is lost, yet the port reads as ready and
; serves the previous offset -- the fighter's page fills with the wrong tiles.
; Battery RAM makes that likely: the firmware checksums it before every seek
; (sd2snes src/msu1.c, prepare_data -> msu_savecheck).
;
; MSS_LINE: the wait for the seek ends at this scanline, so MainLoop reaches
; WaitFightPresent before the vblank at 225; waiting longer loses that frame.
.DEFINE MSS_LINE 212
.BASE $00
.BANK 64 SLOT 0
.ORGA $4800
.SECTION "MsuPendingSeek" FORCE
MsuSeekPrepareFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    jsl MsuChrPageClamp
    lda.w MS_SEEK_STATE
    beq MSS_start
    ; A team member/state reset may invalidate a saved request. Reuse a seek
    ; only if owner, aligned file offset and complete geometry still match.
    lda.w SP_SIDE
    cmp.w MS_SEEK_SIDE
    bne MSS_start
    lda scr0
    cmp.w MS_SEEK_SOURCE
    bne MSS_start
    lda scr4
    cmp.w MS_SEEK_SOURCE+2
    bne MSS_start
    lda scr3
    cmp.w MS_SEEK_COUNT
    bne MSS_start
    lda.w MSU_PREFIX
    cmp.w MS_SEEK_PREFIX
    bne MSS_start
    jmp MSS_poll
MSS_start:
    lda.w SP_SIDE
    sta.w MS_SEEK_SIDE
    lda scr0
    sta.w MS_SEEK_SOURCE
    lda scr4
    sta.w MS_SEEK_SOURCE+2
    lda scr3
    sta.w MS_SEEK_COUNT
    lda.w MSU_PREFIX
    sta.w MS_SEEK_PREFIX
    sta.w MS_SEEK_READ_PREFIX
    clc
    adc scr0
    sta.w MS_SEEK_GOAL
    lda scr4
    adc #0.w
    sta.w MS_SEEK_GOAL+2
    stz.w MS_SEEK_WAITS
    lda #1.w
    sta.w MS_SEEK_STATE
    ; The next chunk of this pose often starts exactly at the current read
    ; pointer. Continue within the same 8 KiB cache page without a new seek
    ; or re-reading its sector prefix. Voices/transitions invalidate this.
    lda.w MS_PORT_VALID
    beq MSS_seek
    lda.w MS_SEEK_GOAL
    and #$1FFF.w
    beq MSS_seek                        ; refill a new cache page via aligned seek
    lda.w MS_SEEK_GOAL
    cmp.w MS_PORT_NEXT
    bne MSS_seek
    lda.w MS_SEEK_GOAL+2
    cmp.w MS_PORT_NEXT+2
    bne MSS_seek
    stz.w MS_SEEK_READ_PREFIX
    bra MSS_poll
MSS_seek:
    stz.w MS_PORT_VALID
    sep #$20
    .ACCU 8
    jsr MsuWaitLine                     ; never over a running seek
    bcc MSS_busy
    lda scr0
    sta.l MSU_STAT
    lda scr0+1
    sta.l MSU_DATA
    lda scr4
    sta.l $2002
    lda scr4+1
    sta.l $2003
    rep #$20
    .ACCU 16
    lda #$FFFF.w
    sta.w MV_SEEK+2                     ; the port is no longer at a voice
MSS_poll:
    sep #$20
    .ACCU 8
    jsr MsuWaitLine
    bcs MSS_ready
    rep #$20
    .ACCU 16
    inc.w RT_MSUFAIL
    inc.w MS_SEEK_WAITS
    lda.w MS_SEEK_WAITS
    cmp #120.w
    bcc MSS_later
    lda.w MS_SEEK_SIDE
    eor #2.w
    sta.w MS_SEEK_NEXT
    stz.w MS_SEEK_STATE                  ; bounded recovery for an absent device
MSS_later:
    clc
    rtl
MSS_busy:
    rep #$20
    .ACCU 16
    stz.w MS_SEEK_STATE                  ; nothing of ours in flight: ask again
    clc                                  ;   next frame
    rtl
MSS_ready:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #2.w
    sta.w MS_SEEK_STATE                  ; don't let voices steal an unconsumed seek
    lda.w MS_SEEK_READ_PREFIX
    sta.w MSU_PREFIX
    sec
    rtl

; Wait until the port is ready (C=1) or the scanline reaches the limit (C=0):
; MSS_LINE, or A in the far entry.  Always looks at least once.  A8; A and
; scr5 clobbered.
MsuWaitLine:
    .ACCU 8
    lda #MSS_LINE.b
MWL_any:
    sta scr5
MWL_look:
    lda.l MSU_STAT
    bpl MWL_ready
    lda.l $213F                         ; reset the OPVCT read flip-flop
    lda.l $2137                         ; latch H/V
    lda.l $213D                         ; V bits 0-7
    xba
    lda.l $213D                         ; V bit 8
    and #1.b
    bne MWL_no
    xba
    cmp scr5
    bcc MWL_look
MWL_no:
    clc
    rts
MWL_ready:
    sec
    rts
MsuWaitLineFar:
    jsr MWL_any
    rtl

MsuSeekConsumedFar:
    rep #$20
    .ACCU 16
    lda.w MS_SEEK_GOAL
    clc
    adc.w MS_SEEK_COUNT
    sta.w MS_PORT_NEXT
    lda.w MS_SEEK_GOAL+2
    adc #0.w
    sta.w MS_PORT_NEXT+2
    lda #1.w
    sta.w MS_PORT_VALID
    stz.w MS_SEEK_STATE
    rtl
.ENDS
