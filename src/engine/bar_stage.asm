; FIGHTER SCALE = SNES: a whole pose per frame.
;
; A reduced pose is 1.6-2.7 KiB and always comes from the .msu, so its bytes
; cross the bus twice (.msu -> WRAM -> VRAM).  In vblank alone that took two
; frames a pose, three when it crossed an 8 KiB cache page, and four to six
; with both fighters moving: short attack poses never reached the screen.
;
; The letterbox (LboxHdma) already forces blank from line 209 on.  BarStageFar
; reads the .msu there, while MainLoop would only be waiting for the NMI, and
; hands the chunk to SprDmaFar as WRAM-resident CHR, half the vblank cost.
; What did not fit in the bar goes out in the same vblank through SprTailFar.
.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "BarStage" FREE

.DEFINE BAR_LINE  209                   ; first line under the bar
.DEFINE BAR_FULL  13                    ; lines a DMA started there may take
.DEFINE BAR_LAST  219                   ; from here on leave it to the vblank

; SprPrepOne: scr3 = bytes left of the pose in this page -> A = scr3 = bytes
; of the next chunk, Z set when none.  A16/X16.
SprChunkFar:
    .ACCU 16
    .INDEX 16
    lda.w FSC_ON
    and #$00FF.w
    bne SCK_out                         ; SprRoomFar sends what fits
    ; An effect page upload (up to 2 KiB) runs in the same vblank and eats
    ; most of it, so a full chunk would always be refused and the pose would
    ; freeze for the whole effect.  Use a smaller slice on those frames.
    lda #DMACHUNK.w
    ldy.w RT_FXUPLOAD
    beq +
    lda #DMACHUNK_FX.w
+   cmp scr3
    bcs SCK_out
    sta scr3
SCK_out:
    lda scr3
    rtl

; SprDmaFar: does the staged chunk fit the current vblank?  Y = side (0/2).
; C=1: send SP_COUNT,y bytes (possibly fewer than asked).  A16; X/Y kept.
; A .msu chunk crosses the bus twice (prefix + payload in, payload out).
; SPR_END leaves room for the code between this check and the last byte (it
; was one line, but takes about three: the end of a long chunk fell past the
; vblank and left the old picture in the last tile of the block).
.DEFINE SPR_END   257
SprRoomFar:
    rep #$20
    .ACCU 16
    lda.w SP_COUNT,y
    sta scr0
    lda.w SP_KIND,y
    and #$00FF.w
    cmp #2.w
    bne +
    lda scr0
    asl a
    clc
    adc.w SP_PREFIX,y
    sta scr0
+   stz.w RT_SPR_SCAN
    sep #$20
    .ACCU 8
    lda.l $213F
    lda.l $2137
    lda.l $213D
    sta.w RT_SPR_SCAN
    lda.l $213D
    lsr a                               ; V bit 8: 256-261, too late
    bcs SDR_late
    lda.w RT_SPR_SCAN
    cmp #225.b
    bcc SDR_late
    rep #$20
    .ACCU 16
    lda #SPR_END.w
    sec
    sbc.w RT_SPR_SCAN
    asl a                               ; * 160 bytes
    asl a
    asl a
    asl a
    asl a
    sta.w RT_SPR_ROOM
    asl a
    asl a
    adc.w RT_SPR_ROOM
    sta.w RT_SPR_ROOM
    cmp scr0
    bcc SDR_no
SDR_ok:
    sec
    rtl
SDR_late:
    rep #$20
    .ACCU 16
SDR_refuse:
    clc
    rtl
    ; Send what fits.  The present reaches this point on the same scanline
    ; every frame: a chunk that is a line too long would be refused forever,
    ; and a staged MSU chunk also holds the voice queue (Dr. Doom's intro
    ; never ended).
SDR_no:
    lda.w SP_KIND,y
    and #$00FF.w
    cmp #2.w
    bne +
    lda.w RT_SPR_ROOM                   ; MSU: prefix + 2 * payload
    sec
    sbc.w SP_PREFIX,y
    bcc SDR_refuse
    lsr a
    and #$FFE0.w
    cmp #256.w
    bcc SDR_refuse
    sta.w MS_SEEK_COUNT                 ; the port stops here (PORT_NEXT)
    sta.w SP_COUNT,y
    bra SDR_ok
+   lda.w RT_SPR_ROOM
    and #$FFE0.w
    cmp #256.w
    bcc SDR_refuse
    sta.w SP_COUNT,y
    bra SDR_ok

; MainLoop, right after SprPrepBoth: any widths in, A8/X16 out.
BarStageFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w BAR_COUNT
    ldy.w SP_MSUOWN                     ; the side whose seek is in place
    cpy #4.w                            ;   ($FF = none)
    sep #$20
    .ACCU 8
    bcs BSF_out
    lda.w FSC_ON
    beq BSF_out
    lda.w BARS_ON
    beq BSF_out
    lda.w PZ_ON                         ; these presents skip the fighters
    ora.w CL_OPEN
    ora.w RT_HUDFULL
    bne BSF_out
    lda.l CINE_TIMER                    ; owns INIDISP
    bne BSF_out
    lda.w SP_KIND,y
    cmp #2.b
    beq +
BSF_out:
    sep #$20
    .ACCU 8
    rtl
+   stz scr6
BSF_wait:
    lda.l $213F                         ; reset the OPVCT read flip-flop
    lda.l $2137                         ; latch H/V
    lda.l $213D                         ; V bits 0-7
    xba
    lda.l $213D                         ; V bit 8
    and #1.b
    bne BSF_out
    xba
    cmp #BAR_LINE.b
    bcs +
    lda #1.b                            ; caught the top of BAR_LINE: the
    sta scr6                            ;   whole line counts
    bra BSF_wait
+   cmp #BAR_LAST.b
    bcs BSF_out
    ; lines = BAR_FULL-1 less the ones already gone; the DMA has to end
    ; before the NMI at 225 or this frame is presented twice.
    eor #$FF.b
    sec
    adc #(BAR_LINE+BAR_FULL-1).b
    clc
    adc scr6
    rep #$20
    .ACCU 16
    and #$00FF.w                        ; * 160 bytes
    asl a
    asl a
    asl a
    asl a
    asl a
    sta scr0
    asl a
    asl a
    adc scr0
    sec
    sbc.w SP_PREFIX,y
    bcc BSF_out
    and #$FFE0.w
    cmp #256.w
    bcc BSF_out
    cmp.w SP_COUNT,y
    bcc +
    lda.w SP_COUNT,y
+   sta.w SP_COUNT,y
    sta.w BAR_COUNT
    sta.w MS_SEEK_COUNT                 ; the port stops here (PORT_NEXT)
    sta scr3
    lda.w SP_PREFIX,y
    sta.w MSU_PREFIX
    clc
    adc #(MsuStageBuf & $FFFF).w
    sta.w SP_SRC,y                      ; for the vblank: CHR already in WRAM
    lda #$007F.w
    sta.w SP_SRCBANK,y
    lda #1.w
    sta.w SP_KIND,y
    lda #(MsuStageBuf & $FFFF).w
    sta scr1
    tya                                 ; side offset -> fighter offset
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda FP+F_DMAPOS,x
    and #$00FF.w
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w BAR_COUNT
    cmp.w SP_LEN,y
    bcc +                               ; keep the port until the pose is whole
    tya
    eor #2.w
    sta.w MS_SEEK_NEXT                  ; then the other side seeks
+
    sep #$20
    .ACCU 8
    ; No HDMA may start inside the DMA.  The tables have nothing left to send
    ; below this line and HudHdmaNmiGate arms them again in the NMI.
    lda #$80.b
    sta.l INIDISP
    lda #0.b
    sta.l HDMAEN
    jsl MsuStageDmaFar
    sep #$20
    .ACCU 8
    rtl

; SprDmaFar, after sending a chunk that did not finish the pose.  X = fighter
; offset, Y = side, scr0 = bytes sent so far.  When that chunk came from the
; bar the port still points at the next byte: stage the rest for this vblank.
; Out: A8/X16, C=1 = SP_KIND is ready for another round.
SprTailFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w BAR_COUNT                     ; 0: not from the bar
    beq STF_no
    stz.w BAR_COUNT
    cmp.w SP_COUNT,y                    ; cut short by SprRoomFar: the port is
    bne STF_no                          ;   past the bytes that are missing
    lda.w MS_PORT_VALID
    beq STF_no
    lda.w SP_LEN,y
    sec
    sbc scr0
    sta.w SP_COUNT,y
    sta.w MS_SEEK_COUNT
    lda.w MS_PORT_NEXT                  ; never across an 8 KiB cache page
    sta.w MS_SEEK_GOAL
    and #$1FFF.w
    beq STF_no
    clc
    adc.w SP_COUNT,y
    cmp #$2001.w
    bcs STF_no
    lda.w MS_PORT_NEXT+2
    sta.w MS_SEEK_GOAL+2
    lda #0.w
    sta.w SP_PREFIX,y
    sty.w SP_MSUOWN
    sep #$20
    .ACCU 8
    lda #2.b
    sta.w SP_KIND,y
    sec
    rtl
STF_no:
    sep #$20
    .ACCU 8
    lda #0.b
    sta.w SP_KIND,y
    clc
    rtl
.ENDS
