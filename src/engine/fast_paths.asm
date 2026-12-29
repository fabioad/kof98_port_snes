; Fast paths, kept out of the Fight window in bank 50.  They live in a
; FastROM bank: on ExHiROM the old home (bank 64 = $40:xxxx) is SlowROM, so
; every opcode fetch of the hottest per-frame code (DrawCells, BOFill, ...)
; cost 8 master cycles instead of 6.  Banks 31-42 ($DF-$EA) are unused in
; the MSU build; the linker places the section anywhere in bank 31.
.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "FightFastPaths" FREE

.IFDEF DCP_CHECK
.DEFINE DCPK_PREHI  $7F6800
.DEFINE DCPK_OLD    $7F6820
.DEFINE DCPK_OLDHI  $7F6A20
.DEFINE DCPK_TOP    $7F6A40
.DEFINE DCPK_DROP   $7F6A42
.DEFINE DCPK_FORCE  $7F6A44
.DEFINE DCPK_CALLS  $7F6A46
.DEFINE DCPK_BAD    $7F6A48
.DEFINE DCPK_SAVE   $7F6A50
.ENDIF
DrawCellsFar:
.IFDEF KOF_PERF_VERIFY
    jmp DCF_verify
.ENDIF
.IFDEF DCP_CHECK
    jmp DCPK_run
.ENDIF
DrawCellsFastBody:
    rep #$30
    .ACCU 16
    .INDEX 16
    pei (scr0)
    pei (scr1)
    pei (scr2)
    ; scr0 bit0 = horizontal flip, bit1 = vertical flip (AIR flag "V").
    ; MUGEN mirrors the cel around its axis, so the V path negates the cel
    ; dy and sets OAM attribute bit7.  Keeping both bits here lets the cell
    ; loop pick the Y formula once per cel without extra scratch RAM.
    lda scr0
    and #$0003.w
    sta scr0
    lda scr2
    sec
    sbc #$0080.w
    sta scr2
    sep #$20
    .ACCU 8
    lda aofs
    sta scr5
    stz scr5+1
    lda scr0
    and #$02.b
    beq +
    lda scr5
    ora #$80.b                          ; OAM vertical flip
    sta scr5
+   lda scr0
    and #$01.b
    beq DCF_setup_plain
    lda scr5
    ora #$40.b
    sta scr5
    rep #$20
    .ACCU 16
    lda scr1
    clc
    adc #($0080-16).w
    sta scr1
    lda scr0
    cmp #$0001.w
    bne DCF_cell                        ; H+V flip: generic loop
.IFDEF DCP_CHECK
    lda.l DCPK_FORCE
    bne DCF_cell
.ENDIF
    jmp DrawCellsHflip
DCF_setup_plain:
    rep #$20
    .ACCU 16
    lda scr1
    sec
    sbc #$0080.w
    sta scr1
    lda scr0
    and #$0002.w
    sta scr0
    bne DCF_cell                        ; V flip: generic loop
.IFDEF DCP_CHECK
    lda.l DCPK_FORCE
    bne DCF_cell
.ENDIF
    jmp DrawCellsPlain
DCF_cell:
    cpx #512.w
    bcc DCF_in_range
    jmp DCF_over
DCF_in_range:
    lda [lptr],y
    sta scr3
    iny
    iny
    lda [lptr],y
    sta scr6
    iny
    iny
    ; vertical flip mirrors the cel about the axis: y = -dy - 16 (or -8
    ; for the 8x8 sub-cells).  Both paths add the same (-128) bias that
    ; scr2 already carries, so the OAM byte matches the horizontal path.
    lda scr0
    and #$0002.w
    bne DCF_y_vflip
    lda scr3
    xba
    and #$00FF.w
    eor #$0080.w
    clc
    adc scr2
    bra DCF_y_check
DCF_y_vflip:
    lda scr3
    xba
    and #$00FF.w
    eor #$00FF.w
    pha
    lda scr6
    bmi DCF_y_vflip8
    pla
    clc
    adc #$0071.w
    bra DCF_y_sum
DCF_y_vflip8:
    pla
    clc
    adc #$0079.w
DCF_y_sum:
    clc
    adc scr2
DCF_y_check:
    bpl DCF_y_visible
    lda #$00F0.w
DCF_y_visible:
    sep #$20
    .ACCU 8
    sta.w OAMBUF+1,x
    rep #$20
    .ACCU 16
    lda scr0
    and #$0001.w
    bne DCF_x_flip
    lda scr3
    and #$00FF.w
    eor #$0080.w
    clc
    adc scr1
    bra DCF_x_done
DCF_x_flip:
    lda scr3
    and #$00FF.w
    eor #$FF7F.w
    sec
    adc scr1
    bit scr6
    bpl DCF_x_done
    clc
    adc #8.w
DCF_x_done:
    cmp #$0100.w
    sep #$20
    .ACCU 8
    sta.w OAMBUF,x
    ror scr5+1
    lda scr6+1
    eor #$80.b
    asl a
    ror scr5+1
    rep #$20
    .ACCU 16
    lda scr6
    and #$7FFF.w
    clc
    adc pbase
    cmp #$0100.w
    sep #$20
    .ACCU 8
    sta.w OAMBUF+2,x
    lda scr5
    bcc DCF_attr_ready
    ora #$01.b
DCF_attr_ready:
    sta.w OAMBUF+3,x
    inx
    inx
    inx
    inx
    txa
    and #$0C.b
    bne DCF_cell_done
    rep #$20
    .ACCU 16
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    .ACCU 8
    lda scr5+1
    ora.w OAMHI-1,x
    sta.w OAMHI-1,x
    stz scr5+1
    plx
DCF_cell_done:
    dec scr4
    beq DCF_end
    rep #$20
    .ACCU 16
    jmp DCF_cell
DCF_end:
    .ACCU 8
    txa
    and #$0C.b
    beq DCF_done
DCF_partial_shift:
    lsr scr5+1
    lsr scr5+1
    clc
    adc #4.b
    cmp #16.b
    bne DCF_partial_shift
    rep #$20
    .ACCU 16
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    .ACCU 8
    lda scr5+1
    ora.w OAMHI,x
    sta.w OAMHI,x
    plx
    bra DCF_done
DCF_over:
    .ACCU 16
    inc.w RT_OAMDROP
DCF_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    stx oamtop
    pla
    sta scr2
    pla
    sta scr1
    pla
    sta scr0
    rtl

.IFDEF DCP_CHECK
; TEMP test build: draw each call with the generic loop, keep the result,
; poison the written range, redraw with the specialised loops and compare.
DCPK_run:
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    lda scr4
    sta.l DCPK_SAVE
    lda scr5
    sta.l DCPK_SAVE+2
    lda lptr
    sta.l DCPK_SAVE+4
    lda lptr+2
    sta.l DCPK_SAVE+6
    lda aofs
    sta.l DCPK_SAVE+8
    lda pbase
    sta.l DCPK_SAVE+10
    lda oamtop
    sta.l DCPK_SAVE+12
    lda.w RT_OAMDROP
    sta.l DCPK_DROP
    ldx #30.w
-   lda.w OAMHI,x
    sta.l DCPK_PREHI,x
    dex
    dex
    bpl -
    lda #1.w
    sta.l DCPK_FORCE
    lda 3,s
    tax
    lda 1,s
    tay
    jsl DrawCellsFastBody
    rep #$30
    lda #0.w
    sta.l DCPK_FORCE
    lda oamtop
    sta.l DCPK_TOP
    ldx #510.w
-   lda.w OAMBUF,x
    sta.l DCPK_OLD,x
    dex
    dex
    bpl -
    ldx #30.w
-   lda.w OAMHI,x
    sta.l DCPK_OLDHI,x
    lda.l DCPK_PREHI,x
    sta.w OAMHI,x
    dex
    dex
    bpl -
    lda 3,s                             ; poison what the reference wrote
    tax
-   cpx oamtop
    bcs +
    lda #$5A5A.w
    sta.w OAMBUF,x
    inx
    inx
    bra -
+   lda.l DCPK_SAVE
    sta scr4
    lda.l DCPK_SAVE+2
    sta scr5
    lda.l DCPK_SAVE+4
    sta lptr
    lda.l DCPK_SAVE+6
    sep #$20
    .ACCU 8
    sta lptr+2
    lda.l DCPK_SAVE+8
    sta aofs
    rep #$20
    .ACCU 16
    lda.l DCPK_SAVE+10
    sta pbase
    lda.l DCPK_SAVE+12
    sta oamtop
    lda.l DCPK_DROP
    sta.w RT_OAMDROP
    ply
    plx
    jsl DrawCellsFastBody
    rep #$30
    lda.l DCPK_CALLS
    inc a
    sta.l DCPK_CALLS
    lda oamtop
    cmp.l DCPK_TOP
    bne DCPK_bad
    ldx #510.w
-   lda.w OAMBUF,x
    cmp.l DCPK_OLD,x
    bne DCPK_bad
    dex
    dex
    bpl -
    ldx #30.w
-   lda.w OAMHI,x
    cmp.l DCPK_OLDHI,x
    bne DCPK_bad
    dex
    dex
    bpl -
    rtl
DCPK_bad:
    lda.l DCPK_BAD
    inc a
    sta.l DCPK_BAD
    rtl
.ENDIF

; Specialised DrawCellsFastBody loops for the two common orientations
; (no flip, H flip only).  They stay in 16-bit A, store X/Y and tile/attr as
; words, and gather the OAMHI pairs in scr0 (restored by DCF_done) with the
; size bit inverted; `eor #$AA00` fixes it at flush time.  The $AAAA seed
; makes positions below the first entry of an unaligned group flush as 0.
DrawCellsPlain:
    .ACCU 16
    .INDEX 16
    lda scr5
    xba
    and #$FF00.w
    clc
    adc pbase
    sta scr5                            ; attribute<<8 + tile base (bit 8 =
    lda #$AAAA.w                        ;   name select carries into attr)
    sta scr0                            ; OAMHI bits, size stored inverted
    txa                                 ; room = (512 - X) / 4 entries; the
    eor #$FFFF.w                        ;   count is clamped once instead of
    sec                                 ;   testing X on every cell
    adc #512.w
    lsr a
    lsr a
    bne +
    jmp DCF_over
+   sta scr3
    lda scr4
    and #$00FF.w
    cmp scr3
    bcc +
    beq +
    lda scr3
    sta scr4
    pea $0001.w                         ; ran out of OAM: count the drop
    bra DrawCellsPlain_cell
+   sta scr4                            ; 16-bit cell count
    pea $0000.w
DrawCellsPlain_cell:
    lda [lptr],y
    sta scr3
    iny
    iny
    and #$00FF.w
    eor #$0080.w
    clc
    adc scr1
    sta.w OAMBUF,x                      ; X (byte +1 is rewritten below)
    cmp #$0100.w
    ror scr0                            ; X bit 8
    lda scr3
    xba
    and #$00FF.w
    eor #$0080.w
    clc
    adc scr2
    bpl +
    lda #$00F0.w
+   sta.w OAMBUF+1,x                    ; Y (byte +2 is rewritten below)
    lda [lptr],y
    iny
    iny
    asl a
    ror scr0                            ; 8x8 flag = inverted size bit
    lsr a                               ; carry = 0 (bit 0 came from asl)
    adc scr5
    sta.w OAMBUF+2,x
    inx
    inx
    inx
    inx
    txa
    and #$000C.w
    beq DrawCellsPlain_flush
DrawCellsPlain_next:
    dec scr4
    bne DrawCellsPlain_cell
    pla
    beq +
    jmp DCF_over                        ; X = 512: every group already flushed
+
    txa
    and #$000C.w
    beq DrawCellsPlain_done
    lda scr0
    eor #$AA00.w
    sta scr0
    txa
    and #$000C.w
-   lsr scr0
    lsr scr0
    clc
    adc #4.w
    cmp #16.w
    bne -
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    .ACCU 8
    lda scr0+1
    ora.w OAMHI,x
    sta.w OAMHI,x
    rep #$20
    .ACCU 16
    plx
DrawCellsPlain_done:
    jmp DCF_done
DrawCellsPlain_flush:
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda scr0
    eor #$AA00.w
    xba
    sep #$20
    .ACCU 8
    ora.w OAMHI-1,x
    sta.w OAMHI-1,x
    rep #$20
    .ACCU 16
    plx
    bra DrawCellsPlain_next

DrawCellsHflip:
    .ACCU 16
    .INDEX 16
    lda scr5
    xba
    and #$FF00.w
    clc
    adc pbase
    sta scr5                            ; attribute<<8 + tile base (bit 8 =
    lda #$AAAA.w                        ;   name select carries into attr)
    sta scr0                            ; OAMHI bits, size stored inverted
    txa                                 ; room = (512 - X) / 4 entries; the
    eor #$FFFF.w                        ;   count is clamped once instead of
    sec                                 ;   testing X on every cell
    adc #512.w
    lsr a
    lsr a
    bne +
    jmp DCF_over
+   sta scr3
    lda scr4
    and #$00FF.w
    cmp scr3
    bcc +
    beq +
    lda scr3
    sta scr4
    pea $0001.w                         ; ran out of OAM: count the drop
    bra DrawCellsHflip_cell
+   sta scr4                            ; 16-bit cell count
    pea $0000.w
DrawCellsHflip_cell:
    lda [lptr],y
    sta scr3
    iny
    iny
    lda [lptr],y
    sta scr6
    iny
    iny
    lda scr3
    and #$00FF.w
    eor #$FF7F.w
    sec
    adc scr1
    bit scr6
    bpl +
    clc
    adc #8.w
+   sta.w OAMBUF,x                      ; X (byte +1 is rewritten below)
    cmp #$0100.w
    ror scr0                            ; X bit 8
    lda scr3
    xba
    and #$00FF.w
    eor #$0080.w
    clc
    adc scr2
    bpl +
    lda #$00F0.w
+   sta.w OAMBUF+1,x                    ; Y (byte +2 is rewritten below)
    lda scr6
    asl a
    ror scr0                            ; 8x8 flag = inverted size bit
    lsr a                               ; carry = 0 (bit 0 came from asl)
    adc scr5
    sta.w OAMBUF+2,x
    inx
    inx
    inx
    inx
    txa
    and #$000C.w
    beq DrawCellsHflip_flush
DrawCellsHflip_next:
    dec scr4
    bne DrawCellsHflip_cell
    pla
    beq +
    jmp DCF_over                        ; X = 512: every group already flushed
+
    txa
    and #$000C.w
    beq DrawCellsHflip_done
    lda scr0
    eor #$AA00.w
    sta scr0
    txa
    and #$000C.w
-   lsr scr0
    lsr scr0
    clc
    adc #4.w
    cmp #16.w
    bne -
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    .ACCU 8
    lda scr0+1
    ora.w OAMHI,x
    sta.w OAMHI,x
    rep #$20
    .ACCU 16
    plx
DrawCellsHflip_done:
    jmp DCF_done
DrawCellsHflip_flush:
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda scr0
    eor #$AA00.w
    xba
    sep #$20
    .ACCU 8
    ora.w OAMHI-1,x
    sta.w OAMHI-1,x
    rep #$20
    .ACCU 16
    plx
    bra DrawCellsHflip_next

.IFDEF KOF_PERF_VERIFY
DCF_verify:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    sta.l PV_DRAW_IN_A
    txa
    sta.l PV_DRAW_IN_X
    tya
    sta.l PV_DRAW_IN_Y
    lda.l PV_DRAW_CALLS
    inc a
    sta.l PV_DRAW_CALLS
    bne DCF_calls_counted
    lda.l PV_DRAW_CALLS+2
    inc a
    sta.l PV_DRAW_CALLS+2
DCF_calls_counted:
    lda #0.w
    sta.l PV_NMISAVE                    ; retry flag: transient DP clobber must
    lda scr0                            ;   survive a full old+new re-run
    sta.l PV_DRAW_SCR0
    lda scr1
    sta.l PV_DRAW_SCR1
    lda scr2
    sta.l PV_DRAW_SCR2
    lda scr3
    sta.l PV_DRAW_SCR3
    lda scr4
    sta.l PV_DRAW_SCR4
    lda scr5
    sta.l PV_DRAW_SCR5
    lda scr6
    sta.l PV_DRAW_SCR6
    lda pbase
    sta.l PV_DRAW_PBASE
    lda lptr
    sta.l PV_DRAW_LPTR
    lda oamtop
    sta.l PV_DRAW_PRE_TOP
    lda.w RT_OAMDROP
    sta.l PV_DRAW_PRE_DROP
    sep #$20
    .ACCU 8
    lda aofs
    sta.l PV_DRAW_AOFS
    lda lptr+2
    sta.l PV_DRAW_LPTR+2
    ldx #0.w
DCF_save_pre_oam:
    lda.w OAMBUF,x
    sta.l PV_DRAW_PRE_OAM,x
    inx
    cpx #512.w
    bne DCF_save_pre_oam
    ldx #0.w
DCF_save_pre_hi:
    lda.w OAMHI,x
    sta.l PV_DRAW_PRE_OAM+512,x
    inx
    cpx #32.w
    bne DCF_save_pre_hi
    plp
    rep #$30                        ; the inline cell loop ran with X16/A16;
    .ACCU 16                        ; cpx #512 bails immediately under X8
    .INDEX 16
    sep #$20
    .ACCU 8
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.l PV_DRAW_IN_X
    tax
    lda.l PV_DRAW_IN_Y
    tay
    lda.l PV_DRAW_IN_A
    jsl DrawCellsOldFar
    rep #$30
    .ACCU 16
    .INDEX 16
    lda oamtop
    sta.l PV_DRAW_OLD_TOP
    lda.w RT_OAMDROP
    sta.l PV_DRAW_OLD_DROP
    lda scr0
    sta.l PV_DRAW_OLD_SCR0
    lda scr1
    sta.l PV_DRAW_OLD_SCR1
    lda scr2
    sta.l PV_DRAW_OLD_SCR2
    sep #$20
    .ACCU 8
    ldx #0.w
DCF_save_old_oam:
    lda.w OAMBUF,x
    sta.l PV_DRAW_OLD_OAM,x
    inx
    cpx #512.w
    bne DCF_save_old_oam
    ldx #0.w
DCF_save_old_hi:
    lda.w OAMHI,x
    sta.l PV_DRAW_OLD_OAM+512,x
    inx
    cpx #32.w
    bne DCF_save_old_hi
    ldx #0.w
DCF_restore_pre_oam:
    lda.l PV_DRAW_PRE_OAM,x
    sta.w OAMBUF,x
    inx
    cpx #512.w
    bne DCF_restore_pre_oam
    ldx #0.w
DCF_restore_pre_hi:
    lda.l PV_DRAW_PRE_OAM+512,x
    sta.w OAMHI,x
    inx
    cpx #32.w
    bne DCF_restore_pre_hi
DCF_run_new:
    rep #$20
    .ACCU 16
    lda.l PV_DRAW_SCR0
    sta scr0
    lda.l PV_DRAW_SCR1
    sta scr1
    lda.l PV_DRAW_SCR2
    sta scr2
    lda.l PV_DRAW_SCR3
    sta scr3
    lda.l PV_DRAW_SCR4
    sta scr4
    lda.l PV_DRAW_SCR5
    sta scr5
    lda.l PV_DRAW_SCR6
    sta scr6
    lda.l PV_DRAW_PBASE
    sta pbase
    lda.l PV_DRAW_LPTR
    sta lptr
    lda.l PV_DRAW_PRE_TOP
    sta oamtop
    lda.l PV_DRAW_PRE_DROP
    sta.w RT_OAMDROP
    sep #$20
    .ACCU 8
    lda.l PV_DRAW_AOFS
    sta aofs
    lda.l PV_DRAW_LPTR+2
    sta lptr+2
    rep #$20
    .ACCU 16
    lda.l PV_DRAW_IN_X
    tax
    lda.l PV_DRAW_IN_Y
    tay
    lda.l PV_DRAW_IN_A
    jsl DrawCellsFastBody
    php
    pha
    phx
    phy
    sep #$20
    .ACCU 8
    ldx #0.w
DCF_compare_oam:
    lda.w OAMBUF,x
    cmp.l PV_DRAW_OLD_OAM,x
    beq DCF_oam_equal
    lda #0.b
    sta.l PV_TMP_EXPECTED+1
    sta.l PV_TMP_ACTUAL+1
    lda.w OAMBUF,x
    sta.l PV_TMP_ACTUAL
    lda.l PV_DRAW_OLD_OAM,x
    sta.l PV_TMP_EXPECTED
    rep #$20
    txa
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_oam_equal:
    inx
    cpx #512.w
    bne DCF_compare_oam
    ldx #0.w
DCF_compare_hi:
    lda.w OAMHI,x
    cmp.l PV_DRAW_OLD_OAM+512,x
    beq DCF_hi_equal
    lda #0.b
    sta.l PV_TMP_EXPECTED+1
    sta.l PV_TMP_ACTUAL+1
    lda.w OAMHI,x
    sta.l PV_TMP_ACTUAL
    lda.l PV_DRAW_OLD_OAM+512,x
    sta.l PV_TMP_EXPECTED
    rep #$20
    txa
    clc
    adc #512.w
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_hi_equal:
    inx
    cpx #32.w
    bne DCF_compare_hi
    rep #$20
    .ACCU 16
    lda.l PV_DRAW_OLD_TOP
    cmp oamtop
    beq DCF_top_equal
    sta.l PV_TMP_EXPECTED
    lda oamtop
    sta.l PV_TMP_ACTUAL
    lda #$FFFE.w
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_top_equal:
    lda.l PV_DRAW_OLD_DROP
    cmp.w RT_OAMDROP
    beq DCF_drop_equal
    sta.l PV_TMP_EXPECTED
    lda.w RT_OAMDROP
    sta.l PV_TMP_ACTUAL
    lda #$FFFC.w
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_drop_equal:
    lda.l PV_DRAW_OLD_SCR0
    cmp scr0
    beq DCF_scr0_equal
    sta.l PV_TMP_EXPECTED
    lda scr0
    sta.l PV_TMP_ACTUAL
    lda #$FFF0.w
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_scr0_equal:
    lda.l PV_DRAW_OLD_SCR1
    cmp scr1
    beq DCF_scr1_equal
    sta.l PV_TMP_EXPECTED
    lda scr1
    sta.l PV_TMP_ACTUAL
    lda #$FFF2.w
    sta.l PV_TMP_OFFSET
    jmp DCF_mismatch
DCF_scr1_equal:
    lda.l PV_DRAW_OLD_SCR2
    cmp scr2
    bne DCF_scr2_mismatch
    jmp DCF_after_compare
DCF_scr2_mismatch:
    sta.l PV_TMP_EXPECTED
    lda scr2
    sta.l PV_TMP_ACTUAL
    lda #$FFF4.w
    sta.l PV_TMP_OFFSET
    bra DCF_mismatch
DCF_mismatch:
    sep #$20
    .ACCU 8
    lda.l PV_NMISAVE                    ; one full retry: an NMI that lands
    bne DCF_mismatch_count              ;   mid-run can trash a DP scratch in
    lda #1.b                            ;   either implementation; a genuine
    sta.l PV_NMISAVE                    ;   logic bug survives the re-run
    jmp DCF_retry
DCF_mismatch_count:
    rep #$20
    .ACCU 16
    lda.l PV_DRAW_MISMATCHES
    inc a
    sta.l PV_DRAW_MISMATCHES
    bne DCF_mismatch_counted
    lda.l PV_DRAW_MISMATCHES+2
    inc a
    sta.l PV_DRAW_MISMATCHES+2
DCF_mismatch_counted:
    sep #$20
    .ACCU 8
    lda.l PV_FIRST_VALID
    beq DCF_save_first
    jmp DCF_after_compare
DCF_save_first:
    lda #1.b
    sta.l PV_FIRST_VALID
    lda #1.b
    sta.l PV_FIRST_TYPE
    rep #$20
    .ACCU 16
    lda.l PV_TMP_OFFSET
    sta.l PV_FIRST_OFFSET
    lda.l PV_TMP_EXPECTED
    sta.l PV_FIRST_EXPECTED
    lda.l PV_TMP_ACTUAL
    sta.l PV_FIRST_ACTUAL
    lda.l PV_DRAW_IN_A
    sta.l PV_FIRST_CONTEXT
    lda.l PV_DRAW_IN_X
    sta.l PV_FIRST_CONTEXT+2
    lda.l PV_DRAW_IN_Y
    sta.l PV_FIRST_CONTEXT+4
    lda.l PV_DRAW_SCR0
    sta.l PV_FIRST_CONTEXT+6
    lda.l PV_DRAW_SCR1
    sta.l PV_FIRST_CONTEXT+8
    lda.l PV_DRAW_SCR2
    sta.l PV_FIRST_CONTEXT+10
    lda.l PV_DRAW_SCR3
    sta.l PV_FIRST_CONTEXT+12
    lda.l PV_DRAW_SCR4
    sta.l PV_FIRST_CONTEXT+14
    lda.l PV_DRAW_SCR5
    sta.l PV_FIRST_CONTEXT+16
    lda.l PV_DRAW_SCR6
    sta.l PV_FIRST_CONTEXT+18
    lda.l PV_DRAW_PBASE
    sta.l PV_FIRST_CONTEXT+20
    lda.l PV_DRAW_PRE_TOP
    sta.l PV_FIRST_CONTEXT+22
    lda.l PV_DRAW_PRE_DROP
    sta.l PV_FIRST_CONTEXT+24
    lda.l PV_DRAW_LPTR
    sta.l PV_FIRST_CONTEXT+26
    sep #$20
    .ACCU 8
    lda.l PV_DRAW_AOFS
    sta.l PV_FIRST_CONTEXT+28
    lda.l PV_DRAW_LPTR+2
    sta.l PV_FIRST_CONTEXT+29
    ldx #0.w
DCF_snapshot_old_oam:
    lda.l PV_DRAW_OLD_OAM,x
    sta.l PV_FIRST_OLD_OAM,x
    inx
    cpx #544.w
    bne DCF_snapshot_old_oam
    ldx #0.w
DCF_snapshot_new_oam:
    lda.w OAMBUF,x
    sta.l PV_FIRST_NEW_OAM,x
    inx
    cpx #512.w
    bne DCF_snapshot_new_oam
    ldx #0.w
DCF_snapshot_new_hi:
    lda.w OAMHI,x
    sta.l PV_FIRST_NEW_OAM+512,x
    inx
    cpx #32.w
    bne DCF_snapshot_new_hi
DCF_after_compare:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    pla
    plp
    rtl

DCF_retry:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    pla
    plp                             ; balance the pushes from the new run
    lda.l PV_DRAW_SCR0
    sta scr0
    lda.l PV_DRAW_SCR1
    sta scr1
    lda.l PV_DRAW_SCR2
    sta scr2
    lda.l PV_DRAW_SCR3
    sta scr3
    lda.l PV_DRAW_SCR4
    sta scr4
    lda.l PV_DRAW_SCR5
    sta scr5
    lda.l PV_DRAW_SCR6
    sta scr6
    lda.l PV_DRAW_PBASE
    sta pbase
    lda.l PV_DRAW_LPTR
    sta lptr
    lda.l PV_DRAW_PRE_TOP
    sta oamtop
    lda.l PV_DRAW_PRE_DROP
    sta.w RT_OAMDROP
    sep #$20
    .ACCU 8
    lda.l PV_DRAW_AOFS
    sta aofs
    lda.l PV_DRAW_LPTR+2
    sta lptr+2
    ldx #0.w
DCF_retry_pre_oam:
    lda.l PV_DRAW_PRE_OAM,x
    sta.w OAMBUF,x
    inx
    cpx #512.w
    bne DCF_retry_pre_oam
    ldx #0.w
DCF_retry_pre_hi:
    lda.l PV_DRAW_PRE_OAM+512,x
    sta.w OAMHI,x
    inx
    cpx #32.w
    bne DCF_retry_pre_hi
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.l PV_DRAW_IN_X
    tax
    lda.l PV_DRAW_IN_Y
    tay
    lda.l PV_DRAW_IN_A
    jsl DrawCellsOldFar
    rep #$30
    .ACCU 16
    .INDEX 16
    lda oamtop
    sta.l PV_DRAW_OLD_TOP
    lda.w RT_OAMDROP
    sta.l PV_DRAW_OLD_DROP
    lda scr0
    sta.l PV_DRAW_OLD_SCR0
    lda scr1
    sta.l PV_DRAW_OLD_SCR1
    lda scr2
    sta.l PV_DRAW_OLD_SCR2
    sep #$20
    .ACCU 8
    ldx #0.w
DCF_retry_old_oam:
    lda.w OAMBUF,x
    sta.l PV_DRAW_OLD_OAM,x
    inx
    cpx #512.w
    bne DCF_retry_old_oam
    ldx #0.w
DCF_retry_old_hi:
    lda.w OAMHI,x
    sta.l PV_DRAW_OLD_OAM+512,x
    inx
    cpx #32.w
    bne DCF_retry_old_hi
    ldx #0.w
DCF_retry_rst_oam:
    lda.l PV_DRAW_PRE_OAM,x
    sta.w OAMBUF,x
    inx
    cpx #512.w
    bne DCF_retry_rst_oam
    ldx #0.w
DCF_retry_rst_hi:
    lda.l PV_DRAW_PRE_OAM+512,x
    sta.w OAMHI,x
    inx
    cpx #32.w
    bne DCF_retry_rst_hi
    jmp DCF_run_new

DrawCellsOldFar:
DCF_old_cell:
    cpx #512.w
    bcc DCF_old_in_range
    inc.w RT_OAMDROP
    stx oamtop
    jmp DCF_old_done
DCF_old_in_range:
    rep #$20
    .ACCU 16
    tya
    clc
    adc #2
    tay
    lda [lptr],y
    sta scr6
    tya
    sec
    sbc #2
    tay
    sep #$20
    .ACCU 8
    lda [lptr],y
    sta scr3
    iny
    rep #$20
    .ACCU 16
    lda scr3
    and #$00FF.w
    bit #$0080.w
    beq DCF_old_dx_positive
    ora #$FF00.w
DCF_old_dx_positive:
    sta scr3
    lda scr0
    and #$0001.w
    beq DCF_old_dx_done
    lda scr3
    eor #$FFFF.w
    inc a
    sec
    sbc #8
    bit scr6
    bmi DCF_old_dx_done
    sec
    sbc #8
DCF_old_dx_done:
    sta scr3
    lda scr1
    clc
    adc scr3
    sta scr5
    sep #$20
    .ACCU 8
    sta.w OAMBUF,x
    lda [lptr],y
    sta scr3
    iny
    rep #$20
    .ACCU 16
    lda scr0
    and #$0002.w
    bne DCF_old_dy_vflip
    lda scr3
    xba
    and #$00FF.w
    bit #$0080.w
    beq DCF_old_dy_positive
    ora #$FF00.w
DCF_old_dy_positive:
    clc
    adc scr2
    bra DCF_old_y_done
DCF_old_dy_vflip:
    lda scr3
    xba
    and #$00FF.w
    eor #$00FF.w
    pha
    lda scr6
    bmi DCF_old_dy_vflip8
    pla
    clc
    adc #$0071.w
    bra DCF_old_dy_sum
DCF_old_dy_vflip8:
    pla
    clc
    adc #$0079.w
DCF_old_dy_sum:
    clc
    adc scr2
    sec
    sbc #$0080.w                       ; same -128 bias as the fast path
DCF_old_y_done:
    bpl DCF_old_y_visible
    lda #$00F0.w
DCF_old_y_visible:
    sep #$20
    .ACCU 8
    sta.w OAMBUF+1,x
    rep #$20
    .ACCU 16
    iny
    iny
    lda scr6
    and #$7FFF.w
    clc
    adc pbase
    sta scr3
    sep #$20
    .ACCU 8
    lda scr3
    sta.w OAMBUF+2,x
    lda aofs
    sta.w OAMBUF+3,x
    lda scr3+1
    beq DCF_old_attr_ok
    lda.w OAMBUF+3,x
    ora #$01.b
    sta.w OAMBUF+3,x
DCF_old_attr_ok:
    lda scr0
    and #$02.b
    beq +
    lda.w OAMBUF+3,x
    ora #$80.b                          ; OAM vertical flip
    sta.w OAMBUF+3,x
+   lda scr0
    and #$01.b
    beq DCF_old_flip_done
    lda.w OAMBUF+3,x
    ora #$40.b
    sta.w OAMBUF+3,x
DCF_old_flip_done:
    rep #$20
    .ACCU 16
    phx
    txa
    lsr a
    lsr a
    sta scr3
    and #$0003.w
    asl a
    tax
    lda #$0000.w
    bit scr6
    bmi DCF_old_size_ready
    lda #$0002.w
DCF_old_size_ready:
    phy
    ldy scr5
    bpl DCF_old_x_positive
    ora #$0001.w
DCF_old_x_positive:
    cpy #256.w
    bcc DCF_old_x_in_range
    ora #$0001.w
DCF_old_x_in_range:
    cpx #0
    beq DCF_old_shift_done
DCF_old_shift:
    asl a
    dex
    bne DCF_old_shift
DCF_old_shift_done:
    sta scr5
    lda scr3
    lsr a
    lsr a
    tax
    sep #$20
    .ACCU 8
    lda scr5
    ora.w OAMHI,x
    sta.w OAMHI,x
    rep #$20
    .ACCU 16
    ply
    plx
    inx
    inx
    inx
    inx
    sep #$20
    .ACCU 8
    dec scr4
    rep #$20
    .ACCU 16
    beq DCF_old_finish
    jmp DCF_old_cell
DCF_old_finish:
    stx oamtop
DCF_old_done:
    rtl
.ENDIF

BOFillFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx oamtop
    lda #$F0F0.w
BOF_head:
    cpx #512.w
    bcs BOF_done
    txa
    and #$000F.w
    beq BOF_bulk
    lda #$F0F0.w
    sta.w OAMBUF,x
    inx
    inx
    bra BOF_head
BOF_bulk:
    lda #$F0F0.w
    sta.w OAMBUF,x
    sta.w OAMBUF+2,x
    sta.w OAMBUF+4,x
    sta.w OAMBUF+6,x
    sta.w OAMBUF+8,x
    sta.w OAMBUF+10,x
    sta.w OAMBUF+12,x
    sta.w OAMBUF+14,x
    txa
    clc
    adc #16.w
    tax
    cpx #512.w
    bcc BOF_bulk
BOF_done:
    rtl

HpToPxFar:
    .ACCU 16
    .INDEX 16
.IFDEF KOF_PERF_VERIFY
    sta.l PV_HP_INPUT
    lda.l PV_HP_CALLS
    inc a
    sta.l PV_HP_CALLS
    bne HPT_calls_counted
    lda.l PV_HP_CALLS+2
    inc a
    sta.l PV_HP_CALLS+2
HPT_calls_counted:
    lda.l PV_HP_INPUT
.ENDIF
    and #$00FF.w
    sta scr1
    asl a
    asl a
    asl a
    clc
    adc scr1
    adc scr1
    adc scr1
    ldx #0.w
HPT_hundreds:
    cmp #250.w
    bcc HPT_tens_start
    sbc #250.w
    inx
    bra HPT_hundreds
HPT_tens_start:
    stx scr1
    ldx #0.w
HPT_tens:
    cmp #25.w
    bcc HPT_result
    sbc #25.w
    inx
    bra HPT_tens
HPT_result:
    lda scr1
    asl a
    sta scr1
    asl a
    asl a
    clc
    adc scr1
    stx scr1
    clc
    adc scr1
    tax
.IFDEF KOF_PERF_VERIFY
    sta.l PV_HP_FAST_A
    txa
    sta.l PV_HP_FAST_X
    lda.l PV_HP_INPUT
    jsr HPT_old
    sta.l PV_HP_OLD_A
    txa
    sta.l PV_HP_OLD_X
    lda.l PV_HP_FAST_A
    cmp.l PV_HP_OLD_A
    beq HPT_compare_x
    lda.l PV_HP_OLD_A
    sta.l PV_TMP_EXPECTED
    lda.l PV_HP_FAST_A
    sta.l PV_TMP_ACTUAL
    lda #0.w
    sta.l PV_TMP_OFFSET
    jmp HPT_mismatch
HPT_compare_x:
    lda.l PV_HP_FAST_X
    cmp.l PV_HP_OLD_X
    bne HPT_x_mismatch
    jmp HPT_compare_done
HPT_x_mismatch:
    lda.l PV_HP_OLD_X
    sta.l PV_TMP_EXPECTED
    lda.l PV_HP_FAST_X
    sta.l PV_TMP_ACTUAL
    lda #1.w
    sta.l PV_TMP_OFFSET
HPT_mismatch:
    rep #$20
    .ACCU 16
    lda.l PV_HP_MISMATCHES
    inc a
    sta.l PV_HP_MISMATCHES
    bne HPT_mismatch_counted
    lda.l PV_HP_MISMATCHES+2
    inc a
    sta.l PV_HP_MISMATCHES+2
HPT_mismatch_counted:
    sep #$20
    .ACCU 8
    lda.l PV_FIRST_VALID
    bne HPT_compare_done
    lda #1.b
    sta.l PV_FIRST_VALID
    lda #2.b
    sta.l PV_FIRST_TYPE
    rep #$20
    .ACCU 16
    lda.l PV_TMP_OFFSET
    sta.l PV_FIRST_OFFSET
    lda.l PV_TMP_EXPECTED
    sta.l PV_FIRST_EXPECTED
    lda.l PV_TMP_ACTUAL
    sta.l PV_FIRST_ACTUAL
    lda.l PV_HP_INPUT
    sta.l PV_FIRST_CONTEXT
    lda.l PV_HP_OLD_A
    sta.l PV_FIRST_CONTEXT+2
    lda.l PV_HP_FAST_A
    sta.l PV_FIRST_CONTEXT+4
    lda.l PV_HP_OLD_X
    sta.l PV_FIRST_CONTEXT+6
    lda.l PV_HP_FAST_X
    sta.l PV_FIRST_CONTEXT+8
HPT_compare_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.l PV_HP_FAST_X
    tax
    lda.l PV_HP_FAST_A
.ENDIF
    rtl
.IFDEF KOF_PERF_VERIFY
HPT_old:
    and #$00FF.w
    sta scr1
    asl a
    asl a
    asl a
    clc
    adc scr1
    adc scr1
    adc scr1
    ldx #0.w
HPT_old_loop:
    cmp #25.w
    bcc HPT_old_done
    sec
    sbc #25.w
    inx
    bra HPT_old_loop
HPT_old_done:
    txa
    rts
.ENDIF

PowToPxFar:
    .ACCU 16
    .INDEX 16
.IFDEF KOF_PERF_VERIFY
    sta.l PV_POW_INPUT
    lda.l PV_POW_CALLS
    inc a
    sta.l PV_POW_CALLS
    bne PTP_calls_counted
    lda.l PV_POW_CALLS+2
    inc a
    sta.l PV_POW_CALLS+2
PTP_calls_counted:
    lda.l PV_POW_INPUT
.ENDIF
    sta scr1
    asl a
    asl a
    asl a
    clc
    adc scr1
    adc scr1
    adc scr1
    ldx #0.w
PTP_thousands:
    cmp #3750.w
    bcc PTP_hundreds_start
    sbc #3750.w
    inx
    bra PTP_thousands
PTP_hundreds_start:
    stx scr1
    ldx #0.w
PTP_hundreds:
    cmp #375.w
    bcc PTP_result
    sbc #375.w
    inx
    bra PTP_hundreds
PTP_result:
    lda scr1
    asl a
    sta scr1
    asl a
    asl a
    clc
    adc scr1
    stx scr1
    clc
    adc scr1
    tax
.IFDEF KOF_PERF_VERIFY
    sta.l PV_POW_FAST_A
    txa
    sta.l PV_POW_FAST_X
    lda.l PV_POW_INPUT
    jsr PTP_old
    sta.l PV_POW_OLD_A
    txa
    sta.l PV_POW_OLD_X
    lda.l PV_POW_FAST_A
    cmp.l PV_POW_OLD_A
    beq PTP_compare_x
    lda.l PV_POW_OLD_A
    sta.l PV_TMP_EXPECTED
    lda.l PV_POW_FAST_A
    sta.l PV_TMP_ACTUAL
    lda #0.w
    sta.l PV_TMP_OFFSET
    jmp PTP_mismatch
PTP_compare_x:
    lda.l PV_POW_FAST_X
    cmp.l PV_POW_OLD_X
    bne PTP_x_mismatch
    jmp PTP_compare_done
PTP_x_mismatch:
    lda.l PV_POW_OLD_X
    sta.l PV_TMP_EXPECTED
    lda.l PV_POW_FAST_X
    sta.l PV_TMP_ACTUAL
    lda #1.w
    sta.l PV_TMP_OFFSET
PTP_mismatch:
    rep #$20
    .ACCU 16
    lda.l PV_POW_MISMATCHES
    inc a
    sta.l PV_POW_MISMATCHES
    bne PTP_mismatch_counted
    lda.l PV_POW_MISMATCHES+2
    inc a
    sta.l PV_POW_MISMATCHES+2
PTP_mismatch_counted:
    sep #$20
    .ACCU 8
    lda.l PV_FIRST_VALID
    bne PTP_compare_done
    lda #1.b
    sta.l PV_FIRST_VALID
    lda #3.b
    sta.l PV_FIRST_TYPE
    rep #$20
    .ACCU 16
    lda.l PV_TMP_OFFSET
    sta.l PV_FIRST_OFFSET
    lda.l PV_TMP_EXPECTED
    sta.l PV_FIRST_EXPECTED
    lda.l PV_TMP_ACTUAL
    sta.l PV_FIRST_ACTUAL
    lda.l PV_POW_INPUT
    sta.l PV_FIRST_CONTEXT
    lda.l PV_POW_OLD_A
    sta.l PV_FIRST_CONTEXT+2
    lda.l PV_POW_FAST_A
    sta.l PV_FIRST_CONTEXT+4
    lda.l PV_POW_OLD_X
    sta.l PV_FIRST_CONTEXT+6
    lda.l PV_POW_FAST_X
    sta.l PV_FIRST_CONTEXT+8
PTP_compare_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.l PV_POW_FAST_X
    tax
    lda.l PV_POW_FAST_A
.ENDIF
    rtl
.IFDEF KOF_PERF_VERIFY
PTP_old:
    sta scr1
    asl a
    asl a
    asl a
    clc
    adc scr1
    adc scr1
    adc scr1
    ldx #0.w
PTP_old_loop:
    cmp #375.w
    bcc PTP_old_done
    sec
    sbc #375.w
    inx
    bra PTP_old_loop
PTP_old_done:
    txa
    rts
.ENDIF

FillBarMemoFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    pei (scr0)
    pei (scr1)
    pei (scr2)
.IFDEF KOF_PERF_VERIFY
    lda.l PV_FB_CALLS
    inc a
    sta.l PV_FB_CALLS
    bne FBM_calls_counted
    lda.l PV_FB_CALLS+2
    inc a
    sta.l PV_FB_CALLS+2
FBM_calls_counted:
.ENDIF
    stx scr0
    sty scr1
    tyx
    sep #$20
    .ACCU 8
    lda.l FBM_CACHE+3,x
    bne FBM_valid
    jmp FBM_miss
FBM_valid:
    lda scr5
    cmp.l FBM_CACHE+0,x
    beq FBM_key_px_ok
    jmp FBM_miss
FBM_key_px_ok:
    lda scr6
    cmp.l FBM_CACHE+1,x
    beq FBM_key_attr_ok
    jmp FBM_miss
FBM_key_attr_ok:
    lda scr3
    cmp.l FBM_CACHE+2,x
    beq FBM_key_group_ok
    jmp FBM_miss
FBM_key_group_ok:
    rep #$20
    .ACCU 16
    lda scr0
    cmp.l FBM_CACHE+4,x
    beq FBM_hit
    jmp FBM_miss
FBM_hit:
.IFDEF KOF_PERF_VERIFY
    ldx scr0
    jsl FillBarNearT
    phx
    jsr FBM_rowstart
    sta scr2
    sep #$20
    .ACCU 8
    lda #$7E.b                        ; HUDMAP lives in bank $7E
    sta scr2+2
    rep #$20
    .ACCU 16
    ldx scr1
    ldy #0.w
    sep #$20
    .ACCU 8
FBM_verify_row:
    lda [scr2],y
    cmp.l FBM_CACHE+6,x
    beq FBM_verify_equal
    sta.l PV_TMP_ACTUAL
    lda.l FBM_CACHE+6,x
    sta.l PV_TMP_EXPECTED
    lda #0.b
    sta.l PV_TMP_ACTUAL+1
    sta.l PV_TMP_EXPECTED+1
    rep #$20
    .ACCU 16
    tya
    sta.l PV_TMP_OFFSET
    jmp FBM_verify_mismatch
FBM_verify_equal:
    iny
    inx
    cpy #22.w
    bne FBM_verify_row
    bra FBM_verify_done
FBM_verify_mismatch:
    lda.l PV_FB_MISMATCHES
    inc a
    sta.l PV_FB_MISMATCHES
    bne FBM_verify_counted
    lda.l PV_FB_MISMATCHES+2
    inc a
    sta.l PV_FB_MISMATCHES+2
FBM_verify_counted:
    sep #$20
    .ACCU 8
    lda.l PV_FIRST_VALID
    bne FBM_verify_done
    lda #1.b
    sta.l PV_FIRST_VALID
    lda #4.b
    sta.l PV_FIRST_TYPE
    rep #$20
    .ACCU 16
    lda.l PV_TMP_OFFSET
    sta.l PV_FIRST_OFFSET
    lda.l PV_TMP_EXPECTED
    sta.l PV_FIRST_EXPECTED
    lda.l PV_TMP_ACTUAL
    sta.l PV_FIRST_ACTUAL
    ldx scr1
    lda.l FBM_CACHE+0,x
    and #$00FF.w
    sta.l PV_FIRST_CONTEXT
    lda.l FBM_CACHE+1,x
    and #$00FF.w
    sta.l PV_FIRST_CONTEXT+2
    lda.l FBM_CACHE+2,x
    and #$00FF.w
    sta.l PV_FIRST_CONTEXT+4
    lda.l FBM_CACHE+4,x
    sta.l PV_FIRST_CONTEXT+6
    lda scr0
    sta.l PV_FIRST_CONTEXT+8
    lda scr1
    sta.l PV_FIRST_CONTEXT+10
FBM_verify_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    plx
    ldy #11.w
    jmp FBM_out
.ELSE
    ; WLA-DX uses source-bank, destination-bank operand order for MVN.
    jsr FBM_rowstart
    tay
    lda scr1
    clc
    adc #((FBM_CACHE+6)&$FFFF).w
    tax
    lda #21.w
    mvn $7F,$7E
    rep #$30
    .ACCU 16
    .INDEX 16
    lda scr6
    and #$0040.w
    bne FBM_cached_x_flip
    lda scr0
    clc
    adc #22.w
    tax
    bra FBM_cached_x_done
FBM_cached_x_flip:
    lda scr0
    sec
    sbc #22.w
    tax
FBM_cached_x_done:
    ldy #11.w
    jmp FBM_cached_result
.ENDIF
FBM_miss:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx scr1
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l FBM_CACHE+3,x
    lda scr5
    sta.l FBM_CACHE+0,x
    lda scr6
    sta.l FBM_CACHE+1,x
    lda scr3
    sta.l FBM_CACHE+2,x
    rep #$20
    .ACCU 16
    lda scr0
    sta.l FBM_CACHE+4,x
    ldx scr0
    jsl FillBarNearT
    phx
    jsr FBM_rowstart
    tax
    lda scr1
    clc
    adc #((FBM_CACHE+6)&$FFFF).w
    tay
    lda #21.w
    mvn $7E,$7F
    sep #$20
    .ACCU 8
    lda #$7E.b
    pha
    plb
    ldx scr1
    lda #1.b
    sta.l FBM_CACHE+3,x
    plx
    rep #$30
    .ACCU 16
    .INDEX 16
    ldy #11.w
    jmp FBM_out
FBM_cached_result:
    sep #$20
    .ACCU 8
    lda scr5
    sec
    sbc #80.b
    bcs FBM_last_width_ready
    lda #0.b
FBM_last_width_ready:
    cmp #8.b
    bcc FBM_last_width_store
    lda #8.b
FBM_last_width_store:
    sta scr4
    lda scr5
    sec
    sbc #88.b
    bcs FBM_remaining_ready
    lda #0.b
FBM_remaining_ready:
    sta scr5
    rep #$30
    .ACCU 16
    .INDEX 16
FBM_out:
    pla
    sta scr2
    pla
    sta scr1
    pla
    sta scr0
    rtl

FBM_rowstart:
    lda scr6
    and #$0040.w
    beq FBM_plain_row
    lda scr0
    sec
    sbc #20.w
    bra FBM_row_offset
FBM_plain_row:
    lda scr0
FBM_row_offset:
    clc
    adc #HUDMAP.w
    rts

FillBarMemoResetFar:
    rep #$20
    .ACCU 16
    lda #0.w
    sta.l FBM_CACHE+3
    sta.l FBM_CACHE+35
    sta.l FBM_CACHE+67
    sta.l FBM_CACHE+99
    rtl

.IFDEF KOF_PERF_VERIFY
PerfVerifyReset:
    php
    rep #$20
    .ACCU 16
    lda.l PV_SIGNATURE
    cmp #$5650.w
    bne PVR_initialize
    lda.l PV_SIGNATURE+2
    cmp #$3130.w
    beq PVR_done
PVR_initialize:
    lda #0.w
    sta.l PV_DRAW_CALLS
    sta.l PV_DRAW_CALLS+2
    sta.l PV_DRAW_MISMATCHES
    sta.l PV_DRAW_MISMATCHES+2
    sta.l PV_HP_CALLS
    sta.l PV_HP_CALLS+2
    sta.l PV_HP_MISMATCHES
    sta.l PV_HP_MISMATCHES+2
    sta.l PV_POW_CALLS
    sta.l PV_POW_CALLS+2
    sta.l PV_POW_MISMATCHES
    sta.l PV_POW_MISMATCHES+2
    sta.l PV_FB_CALLS
    sta.l PV_FB_CALLS+2
    sta.l PV_FB_MISMATCHES
    sta.l PV_FB_MISMATCHES+2
    sta.l PV_TMP_OFFSET
    sta.l PV_TMP_EXPECTED
    sta.l PV_TMP_ACTUAL
    lda #$5650.w
    sta.l PV_SIGNATURE
    lda #$3130.w
    sta.l PV_SIGNATURE+2
    sep #$20
    .ACCU 8
    lda #0.b
    sta.l PV_FIRST_VALID
    sta.l PV_FIRST_TYPE
PVR_done:
    plp
    rtl
.ENDIF

.ENDS

; ---------------------------------------------------------------------------
; MSU -> WRAM byte copy for MsuReadAlignedFar (streamed voices).  The port
; stays on the CPU data path (see MRA_ready), but the old one-byte loop ran
; from SlowROM bank $3E at ~160 master cycles per byte, so a 512-byte voice
; chunk plus its sector prefix took up to ~95 scanlines.  Here the prefix
; skip is unrolled x8 and the payload x16 with long stores into bank $7F.
; In:  A8/X16, D = engine DP, MSU_PREFIX = bytes to discard,
;      scr0 = 24-bit destination, scr3 = payload bytes.
; Out: A8/X16.  scr0/scr3 preserved; X/Y clobbered.
.SECTION "MsuCopyFast" FREE
MsuCopyFar:
    .ACCU 8
    .INDEX 16
    ldx.w MSU_PREFIX
MCF_skip8:
    cpx #8.w
    bcc MCF_skip1
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    lda.l MSU_DATA
    rep #$20
    .ACCU 16
    txa
    sec
    sbc #8.w
    tax
    sep #$20
    .ACCU 8
    bra MCF_skip8
MCF_skip1:
    cpx #0.w
    beq MCF_payload
    lda.l MSU_DATA
    dex
    bra MCF_skip1
MCF_payload:
    lda scr0+2
    cmp #$7F.b
    beq +
    jmp MCF_generic                     ; only the voice cache bank is unrolled
+   ldx scr0
    rep #$20
    .ACCU 16
    lda scr3
    lsr a
    lsr a
    lsr a
    lsr a
    bne +
    jmp MCF_tail
+   tay                                 ; Y = 16-byte blocks
    sep #$20
    .ACCU 8
MCF_block:
    lda.l MSU_DATA
    sta.l $7F0000,x
    lda.l MSU_DATA
    sta.l $7F0001,x
    lda.l MSU_DATA
    sta.l $7F0002,x
    lda.l MSU_DATA
    sta.l $7F0003,x
    lda.l MSU_DATA
    sta.l $7F0004,x
    lda.l MSU_DATA
    sta.l $7F0005,x
    lda.l MSU_DATA
    sta.l $7F0006,x
    lda.l MSU_DATA
    sta.l $7F0007,x
    lda.l MSU_DATA
    sta.l $7F0008,x
    lda.l MSU_DATA
    sta.l $7F0009,x
    lda.l MSU_DATA
    sta.l $7F000A,x
    lda.l MSU_DATA
    sta.l $7F000B,x
    lda.l MSU_DATA
    sta.l $7F000C,x
    lda.l MSU_DATA
    sta.l $7F000D,x
    lda.l MSU_DATA
    sta.l $7F000E,x
    lda.l MSU_DATA
    sta.l $7F000F,x
    rep #$21
    .ACCU 16
    txa
    adc #16.w
    tax
    sep #$20
    .ACCU 8
    dey
    beq MCF_tail
    jmp MCF_block                       ; the 16-byte body is beyond bne range
MCF_tail:
    rep #$20
    .ACCU 16
    lda scr3
    and #$000F.w
    tay
    sep #$20
    .ACCU 8
    cpy #0.w
    beq MCF_done
MCF_tail1:
    lda.l MSU_DATA
    sta.l $7F0000,x
    inx
    dey
    bne MCF_tail1
MCF_done:
    rtl
MCF_generic:
    ldy #0.w
MCF_gen1:
    cpy scr3
    bcs MCF_done
    lda.l MSU_DATA
    sta [scr0],y
    iny
    bra MCF_gen1
.ENDS

; ---------------------------------------------------------------------------
; Fighter OAM cache, far half (DrawFighterCache in fight.asm is the near
; trampoline).  One cache per side at OAMC1/OAMC2 ($7E, = ENGINE_DB):
;   +0  key: META.w X.w Y.w TILEPG XOFF YOFF FLAGS PFX(0/1) CHAR
;   +12 OAM start, +14 entry count (padded to a 4-entry high-table byte)
;   +16 OAM entries as drawn at OC_BASEX/OC_BASEY, +272 high-table bytes
;   +OC_* facing, bbox state, unpadded count, bbox, base position
; A hit means OAMBUF still holds last frame's draw at the same slot: only the
; high-table bytes are restored.  A draw whose pose is unchanged but whose
; pixel position or 16-byte-aligned slot moved is rebuilt from the stored
; entries plus a (dx, dy) delta instead of re-running DrawCellsFar (~1 scan
; line per cell at 64 cells in HI10).  The delta path only runs when every
; entry stays inside 0..255 on both axes and none was clipped (X bit 8 or
; the Y=$F0 parking), so it reproduces the full draw exactly.
; In:  A16/X16, fofs.  Out: C=1 done (oamtop advanced), C=0 caller draws;
;      DB = ENGINE_DB, A16/X16.
.SECTION "OamCacheFast" FREE
DfcTryFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #OAMC1.w
    ldx fofs
    beq +
    lda #OAMC2.w
+   sta.w OAMC_PTR
    tay                                 ; Y = cache base (bank $7E = DB)
.IFDEF DFC_CHECK
    stz.w OAMC_MOVED
.ENDIF
    lda FP+F_META,x
    sta.w OAMC_TMP
    lda FP+F_X,x
    sta.w OAMC_TMP+2
    lda FP+F_Y,x
    sta.w OAMC_TMP+4
    lda FP+F_TILEPG,x                   ; TILEPG, XOFF
    sta.w OAMC_TMP+6
    lda FP+F_YOFF,x                     ; YOFF, FLAGS
    sta.w OAMC_TMP+8
    sep #$20
    .ACCU 8
    jsl FlashPalFar                     ; 1 = drawn with the flash palette
    sta.w OAMC_TMP+10
    lda FP+F_CHAR,x
    sta.w OAMC_TMP+11
    lda FP+F_GDRWFACE,x                 ; guard turn: the same mirror the
    beq DFC_face_norm                   ;   full draw (DrawFighter) applies
    lda FP+F_FACING+1,x
    eor #$80.b
    bra DFC_face_mask
DFC_face_norm:
    lda FP+F_FACING+1,x                 ; facing flips the cel like FLAGS bit0
DFC_face_mask:
    and #$80.b
    sta.w OAMC_FACE
    cmp.w OC_FACE,y
    bne DTF_miss
    rep #$20
    .ACCU 16
    lda.w OAMC_TMP
    cmp.w $0000,y
    bne DTF_miss
    lda.w OAMC_TMP+6
    cmp.w $0006,y
    bne DTF_miss
    lda.w OAMC_TMP+8
    cmp.w $0008,y
    bne DTF_miss
    lda.w OAMC_TMP+10
    cmp.w $000A,y
    bne DTF_miss
    ; Same pose.  Sub-pixels never reach OAM: whole pixels + slot decide.
    sep #$20
    .ACCU 8
    lda.w OAMC_TMP+3
    cmp.w $0003,y
    bne DTF_move
    lda.w OAMC_TMP+5
    cmp.w $0005,y
    bne DTF_move
    rep #$20
    .ACCU 16
    lda oamtop
    cmp.w $000C,y
    bne DTF_move
    lda.w $000E,y
    sta scr4
    jmp DTF_high
DTF_miss:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda oamtop
    sta.w OAMC_START
    clc
    rtl

DTF_move:
    rep #$20
    .ACCU 16
    lda oamtop                          ; high-table bytes move whole: both
    and #$000F.w                        ;   slots must be 4-entry aligned
    bne DTF_miss
    lda.w $000C,y
    and #$000F.w
    bne DTF_miss
    lda.w $000E,y
    cmp #65.w
    bcs DTF_miss
    sta scr4                            ; padded entry count
    asl a
    asl a
    clc
    adc oamtop
    cmp #513.w
    bcs DTF_miss                        ; would not fit below the OAM cap
    lda.w OC_REAL,y
    asl a
    asl a
    clc
    adc.w $000C,y
    cmp #512.w
    bcs DTF_miss                        ; stored draw may have hit the cap
    sep #$20
    .ACCU 8
    lda.w OC_BBOX,y
    bne +
    jmp DTF_scan
+   cmp #1.b
    bne DTF_miss                        ; clipped draw: always redraw
DTF_bbox_ok:
    rep #$20
    .ACCU 16
    lda.w OAMC_TMP+3                    ; dx = x - base x
    and #$00FF.w
    sta scr5
    lda.w OC_BASEX,y
    and #$00FF.w
    sta scr6
    lda scr5
    sec
    sbc scr6
    sta.w OAMC_DX
    lda.w OC_MINX,y
    and #$00FF.w
    clc
    adc.w OAMC_DX
    bmi DTF_miss
    lda.w OC_MAXX,y
    and #$00FF.w
    clc
    adc.w OAMC_DX
    cmp #$0100.w
    bcs DTF_miss
    lda.w OC_BASEY,y                    ; dy = base y - y (screen y = GROUND_Y - y)
    and #$00FF.w
    sta scr5
    lda.w OAMC_TMP+5
    and #$00FF.w
    sta scr6
    lda scr5
    sec
    sbc scr6
    sta.w OAMC_DY
    lda.w OC_MINY,y
    and #$00FF.w
    clc
    adc.w OAMC_DY
    bmi DTF_miss2
    lda.w OC_MAXY,y
    and #$00FF.w
    clc
    adc.w OAMC_DY
    cmp #$0100.w
    bcs DTF_miss2
    bra +
DTF_miss2:
    jmp DTF_miss
+
    ; Both bytes stay in 0..255, so one 16-bit add moves X and Y at once.
    lda.w OAMC_DY
    xba
    and #$FF00.w
    clc
    adc.w OAMC_DX
    sta scr5                            ; scr5 = dy<<8 + dx
    ; Four entries per pass over the padded count (a multiple of 4: both
    ; slots are aligned); the pads are parked again afterwards.  When the
    ; slot did not change, OAMBUF already holds this pose's tile/attribute
    ; words (same key, drawn there last frame), so only X/Y are rewritten.
    lda scr4
    lsr a
    lsr a
    bne +
    jmp DTF_pads
+   sta scr6                            ; scr6 = 4-entry groups
    lda oamtop
    cmp.w $000C,y
    php
    tya
    clc
    adc #16.w
    tay                                 ; Y -> stored entries
    ldx oamtop                          ; X -> OAMBUF slot
    plp
    beq DTF_loop_xy
DTF_loop:
    lda.w $0000,y
    clc
    adc scr5
    sta.w OAMBUF+0,x
    lda.w $0002,y
    sta.w OAMBUF+2,x
    lda.w $0004,y
    clc
    adc scr5
    sta.w OAMBUF+4,x
    lda.w $0006,y
    sta.w OAMBUF+6,x
    lda.w $0008,y
    clc
    adc scr5
    sta.w OAMBUF+8,x
    lda.w $000A,y
    sta.w OAMBUF+10,x
    lda.w $000C,y
    clc
    adc scr5
    sta.w OAMBUF+12,x
    lda.w $000E,y
    sta.w OAMBUF+14,x
    tya
    clc
    adc #16.w
    tay
    txa
    clc
    adc #16.w
    tax
    dec scr6
    beq DTF_pads
    jmp DTF_loop
DTF_loop_xy:
    lda.w $0000,y
    clc
    adc scr5
    sta.w OAMBUF+0,x
    lda.w $0004,y
    clc
    adc scr5
    sta.w OAMBUF+4,x
    lda.w $0008,y
    clc
    adc scr5
    sta.w OAMBUF+8,x
    lda.w $000C,y
    clc
    adc scr5
    sta.w OAMBUF+12,x
    tya
    clc
    adc #16.w
    tay
    txa
    clc
    adc #16.w
    tax
    dec scr6
    bne DTF_loop_xy
DTF_pads:
    ldy.w OAMC_PTR
    lda scr4
    sec
    sbc.w OC_REAL,y
    beq DTF_key
    sta scr6
    lda.w OC_REAL,y
    asl a
    asl a
    clc
    adc oamtop
    tax                                 ; X -> first pad entry
    lda #$F0F0.w
-   sta.w OAMBUF,x
    sta.w OAMBUF+2,x
    inx
    inx
    inx
    inx
    dec scr6
    bne -
DTF_key:
.IFDEF DFC_CHECK
    inc.w OAMC_MOVED
.ENDIF
    lda.w OAMC_TMP+2                    ; OAMBUF now matches this position
    sta.w $0002,y
    lda.w OAMC_TMP+4
    sta.w $0004,y
    lda oamtop
    sta.w $000C,y
    bra DTF_high

; Hit or moved: high-table bytes (size bits; X bit 8 is clear on a move)
; go to the slot's OAMHI bytes, then oamtop advances.  Y = cache base.
; The end is always 4-entry aligned but the start is not (a shot of 6 cells
; before the body): the count rounds up, and the first byte keeps the bits
; the shot wrote this frame instead of the ones stored with the body.
DTF_high:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda scr4
    clc
    adc #3.w
    lsr a
    lsr a
    sta scr0
    beq DTF_adv
    tya
    clc
    adc #(16+256).w
    tax
    lda oamtop
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc #OAMHI.w
    tay
    sta scr6
    lda.w $0000,y
    sta scr5
    lda scr0
    dec a
    mvn $7E,$7E
    lda oamtop
    and #$000C.w
    beq DTF_adv
    lsr a
    lsr a
    tax
    ldy scr6
    sep #$20
    .ACCU 8
    lda.w $0000,y
    and.l DTF_himask-1,x
    ora scr5
    sta.w $0000,y
DTF_adv:
    rep #$20
    .ACCU 16
    lda scr4
    asl a
    asl a
    clc
    adc oamtop
    sta oamtop
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$20
    .ACCU 16
    sec
    rtl
DTF_himask:
    .db $FC,$F0,$C0                     ; 1, 2, 3 entries before the body

; First move of a stored pose: measure its bbox once.  A8, Y = cache base,
; scr4 = padded count.  Any X bit 8 or Y=$F0 (parked/clipped) entry marks the
; pose as clipped so later frames go straight to the full draw.
DTF_scan:
    .ACCU 8
    lda #2.b
    sta.w OC_BBOX,y
    rep #$20
    .ACCU 16
    lda scr4
    lsr a
    lsr a
    beq DTF_scan_cells
    tax
    tya
    clc
    adc #(16+256).w
    tay
    sep #$20
    .ACCU 8
-   lda.w $0000,y
    and #$55.b
    bne DTF_scan_bad
    iny
    dex
    bne -
DTF_scan_cells:
    sep #$20
    .ACCU 8
    ldy.w OAMC_PTR
    lda #$FF.b
    sta scr5                            ; min x / max x
    sta scr6                            ; min y / max y
    stz scr5+1
    stz scr6+1
    rep #$20
    .ACCU 16
    lda.w OC_REAL,y
    beq DTF_scan_done
    tax
    tya
    clc
    adc #16.w
    tay
    sep #$20
    .ACCU 8
DTF_scan_loop:
    lda.w $0000,y
    cmp scr5
    bcs +
    sta scr5
+   cmp scr5+1
    bcc +
    sta scr5+1
+   lda.w $0001,y
    cmp #$F0.b
    beq DTF_scan_bad
    cmp scr6
    bcs +
    sta scr6
+   cmp scr6+1
    bcc +
    sta scr6+1
+   iny
    iny
    iny
    iny
    dex
    bne DTF_scan_loop
DTF_scan_done:
    rep #$20
    .ACCU 16
    ldy.w OAMC_PTR
    lda scr5
    sta.w OC_MINX,y
    lda scr6
    sta.w OC_MINY,y
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w OC_BBOX,y
    jmp DTF_bbox_ok
DTF_scan_bad:
    ldy.w OAMC_PTR
    jmp DTF_miss

; After a full DrawFighter: pad to a high-table byte, then store key, base
; position and the drawn entries.  In: OAMC_PTR, OAMC_START, OAMC_TMP,
; OAMC_FACE.  Out: A16/X16, DB = ENGINE_DB.
DfcStoreFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldy.w OAMC_PTR
    lda oamtop
    sec
    sbc.w OAMC_START
    lsr a
    lsr a
    sta.w OC_REAL,y
DSF_pad:
    lda oamtop
    cmp #512.w
    bcs DSF_pad_done
    and #$000F.w
    beq DSF_pad_done
    ldx oamtop
    lda #$F0F0.w
    sta.w OAMBUF,x
    sta.w OAMBUF+2,x
    txa
    clc
    adc #4.w
    sta oamtop
    bra DSF_pad
DSF_pad_done:
    lda oamtop
    sec
    sbc.w OAMC_START
    lsr a
    lsr a
    sta scr4
    cmp #65.w
    bcc DSF_fits
    lda #0.w                            ; too big for the cache: invalidate
    sta.w $0000,y                       ;   (META 0 only matches empty draws)
    sta.w $000E,y
    sta.w OC_REAL,y
    jmp DSF_done
DSF_fits:
    sta.w $000E,y
    lda.w OAMC_TMP
    sta.w $0000,y
    lda.w OAMC_TMP+2
    sta.w $0002,y
    lda.w OAMC_TMP+4
    sta.w $0004,y
    lda.w OAMC_TMP+6
    sta.w $0006,y
    lda.w OAMC_TMP+8
    sta.w $0008,y
    lda.w OAMC_TMP+10
    sta.w $000A,y
    lda.w OAMC_START
    sta.w $000C,y
    sep #$20
    .ACCU 8
    lda.w OAMC_FACE
    sta.w OC_FACE,y
    lda #0.b
    sta.w OC_BBOX,y
    lda.w OAMC_TMP+3
    sta.w OC_BASEX,y
    lda.w OAMC_TMP+5
    sta.w OC_BASEY,y
    rep #$20
    .ACCU 16
    lda scr4
    asl a
    asl a
    beq DSF_done
    dec a
    pha
    tya
    clc
    adc #16.w
    tay
    lda.w OAMC_START
    clc
    adc #OAMBUF.w
    tax
    pla
    mvn $7E,$7E
    ldy.w OAMC_PTR
    lda scr4
    clc
    adc #3.w                            ; unaligned start: see DTF_high
    lsr a
    lsr a
    beq DSF_done
    dec a
    pha
    tya
    clc
    adc #(16+256).w
    tay
    lda.w OAMC_START
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc #OAMHI.w
    tax
    pla
    mvn $7E,$7E
DSF_done:
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    rtl
.IFDEF DFC_CHECK
; Test build only.  After a translated draw: keep a copy, rewind oamtop and
; clear the slot's high-table bytes so DrawFighter redraws it.  C=0 when the
; draw was a plain hit (nothing to check).
DfcCheckSaveFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w OAMC_MOVED
    and #$00FF.w
    bne +
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$20
    .ACCU 16
    clc
    rtl
+   ldy.w OAMC_PTR
    lda.w $000C,y
    sta.w OAMC_START
    lda.w $000E,y
    sta.w OAMC_CHKN
    asl a
    asl a
    beq DCS_rewind
    dec a
    pha
    lda.w OAMC_START
    clc
    adc #OAMBUF.w
    tax
    ldy #OAMC_CHK.w
    pla
    mvn $7E,$7E
    lda.w OAMC_CHKN
    lsr a
    lsr a
    sta scr0
    lda.w OAMC_START
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    ldy #0.w
    sep #$20
    .ACCU 8
-   cpy scr0
    beq DCS_rewind
    lda.w OAMHI,x
    sta.w OAMC_CHK+256,y
    stz.w OAMHI,x
    inx
    iny
    bra -
DCS_rewind:
    rep #$20
    .ACCU 16
    lda.w OAMC_START
    sta oamtop
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    inc.w OAMC_CHKCALLS
    sec
    rtl

DfcCheckCmpFar:
    rep #$30
    .ACCU 16
    .INDEX 16
-   lda oamtop                          ; same padding as DfcStoreFar
    cmp #512.w
    bcs +
    and #$000F.w
    beq +
    ldx oamtop
    lda #$F0F0.w
    sta.w OAMBUF,x
    sta.w OAMBUF+2,x
    txa
    clc
    adc #4.w
    sta oamtop
    bra -
+   lda oamtop
    sec
    sbc.w OAMC_START
    lsr a
    lsr a
    cmp.w OAMC_CHKN
    bne DCC_bad
    asl a
    asl a
    beq DCC_done
    tay                                 ; bytes to compare
    ldx.w OAMC_START
    lda #OAMC_CHK.w
    sta scr0
    sep #$20
    .ACCU 8
-   lda.w OAMBUF,x
    cmp (scr0)
    bne DCC_bad
    rep #$20
    .ACCU 16
    inc scr0
    sep #$20
    .ACCU 8
    inx
    dey
    bne -
    rep #$20
    .ACCU 16
    lda.w OAMC_CHKN
    lsr a
    lsr a
    beq DCC_done
    tay
    lda.w OAMC_START
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda #(OAMC_CHK+256).w
    sta scr0
    sep #$20
    .ACCU 8
-   lda.w OAMHI,x
    cmp (scr0)
    bne DCC_bad
    rep #$20
    .ACCU 16
    inc scr0
    sep #$20
    .ACCU 8
    inx
    dey
    bne -
    bra DCC_done
DCC_bad:
    rep #$30
    .ACCU 16
    .INDEX 16
    inc.w OAMC_CHKBAD
DCC_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    rtl
.ENDIF

.ENDS

; ---------------------------------------------------------------------------
; NMI (StubNMI in src/snes/boot64.asm).  PVSnesLib's VBlank ISR with two
; changes: the OAM DMA reads the engine's OAMBUF itself, so MainLoop no longer
; spends ~20 scanlines a frame copying it to the library's oamMemory; and the
; library's pad tables are not filled (ReadPads reads the registers).
; vblank_flag is only set by WaitForVBlank, inside WaitFightPresent: an NMI
; that lands anywhere else never sends a half-built OAMBUF.
.SECTION "FightNmiFast" FREE
FightNmi:
    rep #$38                            ; A/X/Y 16-bit, decimal off
    .ACCU 16
    .INDEX 16
    phb
    phd
    phx
    phy
    pha
    lda #tcc__registers_nmi_isr.w       ; nmi_handler must not clobber the C
    tcd                                 ;   imaginary registers
    pea $7E80
    plb                                 ; DB = $80
    sep #$10
    .INDEX 8
    ldx.w vblank_flag
    beq +
    stz.w $2102
    lda #$0400.w                        ; CPU -> OAM, auto increment
    sta.w $4370
    lda #544.w
    sta.w $4375
    lda #OAMBUF.w
    sta.w $4372
    ldx #ENGINE_DB.b
    stx.w $4374
    ldx #$80.b
    stx.w MDMAEN
+   rep #$30
    .ACCU 16
    .INDEX 16
    plb                                 ; DB = $7E
    phk
    pea FNM_back-1
    jml [nmi_handler]
FNM_back:
    rep #$30
    .ACCU 16
    .INDEX 16
    inc.w snes_vblank_count
    sep #$20
    .ACCU 8
    lda #$00.b
    pha
    plb
    lda.w vblank_flag
    beq FNM_out                         ; lag frame
    stz.w vblank_flag
    lda #1.b                            ; joypad auto-read must be over before
-   bit.w $4212                         ;   ReadPads
    bne -
FNM_out:
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    ply
    plx
    pld
    plb
    rti
.ENDS

; ---------------------------------------------------------------------------
; ROUND n / FINAL ROUND callouts.  A(8) = voice index -> soundbank source + 7.
; They used to go through spcLoadEffect, which only ever appends to SPC RAM:
; nothing is freed until the next module load, so on the stages with the
; largest songs a long match ran past $FFFF, wrapped over the sound driver
; and killed the SPC (no more sound, and a 14-frame stall per voice).  They
; now stream like the fighters' voices, from the cache slot the voice queue
; is not using.  As before, a callout is dropped while a voice is playing.
.DEFINE RV_TABLE $7F40                  ; SNESMOD sample record (8 bytes)
.DEFINE RV_LEN   $7F48                  ; sample bytes + 4
.SECTION "RoundVoiceStream" FREE
RoundVoiceStreamFar:
    php
    phb
    sep #$20
    .ACCU 8
    xba
    lda.l $00015A                       ; digi_active
    beq +
    plb
    plp
    rtl
+   lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    pei (lptr)
    pei (lptr+2)
    xba
    and #$00FF.w
    clc
    adc #7.w
    sta.w RV_TABLE
    asl a
    adc.w RV_TABLE                      ; source * 3
    tax
    lda.l SOUNDBANK__+$0184,x           ; SNESMOD source table
    sta lptr
    sep #$20
    .ACCU 8
    lda.l SOUNDBANK__+$0186,x
    clc
    adc #:SOUNDBANK__
    sta lptr+2
    rep #$20
    .ACCU 16
    lda [lptr]                          ; BRR bytes (then loop.w, data)
    tay
    clc
    adc #4.w
    sta.w RV_LEN
    tya
    ldx #0
-   inx                                 ; / 9 = blocks
    sec
    sbc #9.w
    beq +
    bcs -
+   stx.w RV_TABLE+3
    ldx #VQ_CACHE0.w
    lda.w VQ_SLOT
    bne +
    ldx #VQ_CACHE1.w
+   stx.w RV_TABLE+5
    lda #$0802.w                        ; pitch 2 = 4 kHz, center pan
    sta.w RV_TABLE
    sep #$20
    .ACCU 8
    lda #15.b
    sta.w RV_TABLE+2
    lda #$7F.b
    sta.w RV_TABLE+7
    rep #$20
    .ACCU 16
    ldy #4.w
-   lda [lptr],y                        ; words: 15 cycles per byte, not 24
    sta.l $7F0000,x
    inx
    inx
    iny
    iny
    cpy.w RV_LEN
    bcc -                               ; an odd length copies one byte more
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    sta.l $7E0052                       ; SoundTable = RV_TABLE
    rep #$20
    .ACCU 16
    lda #RV_TABLE.w
    sta.l $7E0050
    phd
    pea 0                               ; index
    pea 15                              ; volume
    lda #0.w
    tcd
    jsl spcPlaySoundV
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    pla
    pld
    pla
    sta lptr+2
    pla
    sta lptr
    ply
    plx
    plb
    plp
    rtl
.ENDS
