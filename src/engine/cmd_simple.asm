; Long-motion (5+ element) command matcher.  The arcade walker reuses a
; diagonal entry for two cardinals, which mis-aligns repeated QCBx2/QCFx2
; and lets the single QCB/QCF tail match first.  This walker consumes one
; ring entry per element, newest first, and allows a diagonal only to
; satisfy a cardinal of that same entry.  FREE section: the linker places
; it in a spare bank (bank 44 is full).
.SECTION "CmdSimple" FREE
SimpleMatchFar:
    sep #$20
    .ACCU 8
    stz ct_rel
    ldy #0
    lda [sptr],y                        ; element count
    sta.w CB_NEL
    asl a
    sta ct_nelem
    iny
    lda [sptr],y                        ; window (ticks)
    sta ct_cut
    lda.w CB_NEL
    asl a
    clc
    adc #1
    tay
    lda [sptr],y                        ; trailing button
    sta.w CB_T
    and.w CB_MASK
    cmp.w CB_T
    beq +
    clc
    rtl
+   lda.w CB_NEL
    asl a
    sta ct_ei
    ldx fofs
    lda FP+F_HIST,x
    dec a
    and #$0F
    sta ct_j
    sta ct_off                          ; start slot
SM_elem:
    lda ct_ei
    beq SM_yes
    tay
    lda [sptr],y                        ; expected dir
    and #$0F
    sta.w CB_PDIR
    iny
    lda [sptr],y                        ; expected button
    sta.w CB_T
SM_find:
    lda ct_j
    sta scr3
    asl a
    clc
    adc scr3
    tay
    lda [histp],y                       ; ring dir
    and #$0F
    sta ct_edir
    iny
    lda [histp],y                       ; ring button
    sta ct_ebtn
    iny
    lda [histp],y                       ; ring tick
    sta ct_ets
    lda.w CB_PDIR
    beq SM_btn
    and ct_edir
    cmp.w CB_PDIR
    bne SM_step
SM_btn:
    lda.w CB_T
    beq SM_hit
    and ct_ebtn
    cmp.w CB_T
    bne SM_step
SM_hit:
    lda.w CB_CLK
    sec
    sbc ct_ets
    bcc SM_ageok
    cmp ct_cut
    bcs SM_fail
SM_ageok:
    lda ct_ei
    cmp ct_nelem
    bne +
    lda ct_j
    sta ct_scan
    lda ct_ets
    sta ct_ts0
+   lda ct_ei
    sec
    sbc #2
    sta ct_ei
    beq SM_yes
    lda ct_j
    dec a
    and #$0F
    sta ct_j
    cmp ct_off
    beq SM_fail
    jmp SM_elem
SM_step:
    lda ct_j
    dec a
    and #$0F
    sta ct_j
    cmp ct_off
    beq SM_fail
    jmp SM_find
SM_yes:
    sec
    rtl
SM_fail:
    stz ct_rel
    clc
    rtl

.ENDS
