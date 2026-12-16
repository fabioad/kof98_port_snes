; ---------------------------------------------------------------------------
; Command-motion matcher (bank 44, FastROM).  CmdTry (fight.asm) walks the
; character's CmdTab; for each rule whose gates pass, CmdMatchFar decides
; whether the input ring completes that rule's motion.
;
; The rules follow the arcade, because its input shortcuts depend on them:
;
;   * Extra inputs between two directions are ignored, so half of a super
;     motion can be entered before a normal and the rest after it.
;   * The motion's LAST direction must still be held when the button is
;     pressed (or have been let go for at most FINAL_GRACE ticks).  Breaking
;     it on purpose -- QCF, back + C -- gives the normal and keeps the QCF in
;     the ring for the super that follows.
;   * A direction counts until it is released, however long it was held.
;   * The clock stops during hitstop and super flashes (CB_CLK).
;   * While another attack button is held down, specials and supers do not
;     come out; command normals do.
; ---------------------------------------------------------------------------
.DEFINE CB_CLK      $5A10               ; word: input clock (unpaused ticks)
.DEFINE CB_HOLD     $5A12               ; byte/side (+$40): ticks an attack
                                        ;   button has been held down
.DEFINE CB_HEND     $5A13               ; tick the visited direction was let go
.DEFINE CB_FIN      $5A14               ; 1: the final direction is next
.DEFINE CB_PDIR     $5A15               ; direction held at the button press
.DEFINE CB_STRICT   $5A16               ; 1: FF/BB, nothing between the taps
.DEFINE CB_T        $5A17
.DEFINE CB_SLOT     $5A18               ; ring slot of the visited entry
.DEFINE CB_SID      $5A19               ; target sid of the rule
.DEFINE CB_LOCK     $5A1A               ; 1: a held button blocks this rule

.DEFINE CB_MASK     $5A1C               ; unspent buttons pressed lately
.DEFINE CB_CMDN     $5A1D               ; 1: cancel scan out of a command normal
.DEFINE CB_NEL      $5A1E               ; element count of the rule just matched
.DEFINE MASK_AGE    24                  ; ticks a press may wait for its move

.DEFINE FINAL_GRACE 5                   ; ticks, exclusive
.DEFINE HOLD_LOCK   8                   ; ticks a button must have been held

.BASE $C0
.BANK 44 SLOT 0
.ORGA $8000
.SECTION "CmdMatch" FORCE

; Carry set = matched; ct_scan = ring slot to spend, ct_rel = charged slot
; with bit7 set (0 = none), ct_ts0 = tick of the button.
CmdMatchFar:
    ; Long motions (doubles and beyond) use the straight walker below.  The
    ; arcade walker's diagonal double-consumption mis-aligns repeated
    ; QCBx2/QCFx2, so the single QCB/QCF tail matches first.
    sep #$20
    .ACCU 8
    ldy #0
    lda [sptr],y
    cmp #5.b
    bcc CMF_complex
    ; Only the 85-89 super slots use the straight walker; ordinary long
    ; specials keep the arcade matcher.
    rep #$20
    .ACCU 16
    lda ct_row
    clc
    adc #6
    tay
    sep #$20
    .ACCU 8
    lda [boxp],y
    cmp #85.b
    bcc CMF_complex
    cmp #90.b
    bcs CMF_complex
    jsl SimpleMatchFar
    rtl
CMF_complex:
    rep #$20
    .ACCU 16
    lda ct_row
    clc
    adc #6
    tay
    sep #$20
    .ACCU 8
    stz.w CB_STRICT
    stz.w CB_FIN
    stz ct_rel
    lda [boxp],y
    sta.w CB_SID
    stz.w CB_LOCK
    cmp #45.b
    bcc CMF_nolock
    cmp #47.b
    bcs +
    inc.w CB_STRICT                     ; run / backdash
    ldx fofs
    lda.w CB_HOLD,x
    cmp #HOLD_LOCK.b
    bcc CMF_nolock
    clc                                 ; no running with a button held
    rtl
+   cmp #S_SPECIAL.b
    bcc CMF_nolock
    ldy #0
    lda [sptr],y
    cmp #3.b                            ; a real motion (command normals have
    bcc CMF_nolock                      ;   one direction and a button)
    inc.w CB_LOCK
CMF_nolock:
    ldy #0
    lda [sptr],y                        ; element count
    sta.w CB_NEL
    asl a
    sta ct_ei
    sta ct_nelem
    ; Walking the ring costs a few hundred cycles per rule.  A rule whose
    ; finishing button nobody pressed cannot match: drop it right here.
    rep #$20
    .ACCU 16
    and #$00FF.w
    inc a
    tay
    sep #$20
    .ACCU 8
    lda [sptr],y
    beq +                               ; run / backdash: no button
    sta.w CB_T
    and.w CB_MASK
    cmp.w CB_T
    beq +
    clc
    rtl
+   ldy #0
    iny
    lda [sptr],y                        ; window
    sta ct_cut
    iny
    lda [sptr],y
    and #$20.b
    beq +
    lda #240.b                          ; charged motion: the hold itself
    sta ct_cut                          ;   spans 40..239 ticks
+   lda.w CB_CLK
    sta.w CB_HEND                       ; the newest direction is still held
    ldx fofs
    lda FP+F_HIST,x
    dec a
    and #$0F.b
    sta ct_j
CMF_scan:
    lda ct_j
    sta.w CB_SLOT
    asl a
    clc
    adc ct_j
    rep #$20
    .ACCU 16
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda [histp],y
    sta ct_edir
    iny
    lda [histp],y
    sta ct_ebtn
    iny
    lda [histp],y
    sta ct_ets
    lda.w CB_CLK
    sec
    sbc.w CB_HEND
    cmp ct_cut
    bcc +
    beq +
    jmp CMF_fail                        ; everything older is too old as well
+   rep #$20
    .ACCU 16
    lda ct_ei
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda [sptr],y                        ; element direction
    beq CMF_btn
    bit #$40.b
    bne CMF_rel
    ; a held diagonal contains its two cardinals: rolling F,DF,D,DB,B
    ; must complete D,DB,B or F,D,B,F instead of being shifted by the
    ; diagonals the player actually hits
    and #$0F.b
    sta.w CB_T
    lda ct_edir
    and #$0F.b
    and.w CB_T
    cmp.w CB_T
    beq +
    jmp CMF_next
+   lda ct_edir
    and #$40.b
    bne CMF_btn                         ; a fresh press of that direction
    ; The entry only re-reports a held direction.  It can still finish a
    ; direction+button element, anchored where the direction was pressed.
    iny
    lda [sptr],y
    bne +
    jmp CMF_next
+   sta ct_tmp
    lda ct_ebtn
    and ct_tmp
    cmp ct_tmp
    beq CMF_origin
    jmp CMF_next
CMF_origin:
    lda ct_j
    dec a
    and #$0F.b
    ldx fofs
    cmp FP+F_HIST,x
    bne +
    jmp CMF_fail
+   sta ct_j
    asl a
    clc
    adc ct_j
    rep #$20
    .ACCU 16
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda [histp],y
    and #$40.b
    beq CMF_origin
    bra CMF_elem
CMF_btn:
    iny
    lda [sptr],y
    beq CMF_elem                        ; no button on this element
    sta ct_tmp
    lda ct_ebtn
    and ct_tmp
    cmp ct_tmp
    beq CMF_elem
    jmp CMF_next
CMF_rel:                                ; ~X: the pad left direction X here
    and #$0F.b
    sta.w CB_T
    lda ct_edir
    and #$0F.b
    cmp.w CB_T
    beq +
    jmp CMF_next
+   lda ct_j
    inc a
    and #$0F.b
    sta ct_off
    asl a
    clc
    adc ct_off
    rep #$20
    .ACCU 16
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda [histp],y
    and #$0F.b
    cmp.w CB_T
    bne +
    jmp CMF_next                        ; still that direction afterwards
+   iny
    iny
    lda [histp],y
    sta ct_ets
CMF_elem:
    rep #$20
    .ACCU 16
    lda ct_ei
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda ct_ei
    cmp ct_nelem
    bne CMF_older
    ; Trailing button element: the button must be pressed while the motion's
    ; final direction (or a diagonal containing it) is held.  Otherwise a
    ; QCB+B whose B was on the way to the F of hcb,f+B would also complete
    ; the shorter QCB command and steal the throw.  A neutral press is left
    ; to CMF_older's FINAL_GRACE release check.
    lda [sptr],y
    bne CMF_lastdir_ok
    lda ct_ei
    cmp #2.b
    beq CMF_lastdir_ok
    rep #$20
    .ACCU 16
    lda ct_ei
    and #$00FF.w                        ; ct_ei is a byte; a bare word read
    sec                                 ;   would fold in ct_j ($65)
    sbc #2
    tay
    sep #$20
    .ACCU 8
    lda [sptr],y
    and #$0F.b
    beq CMF_lastdir_ok
    sta.w CB_T
    lda ct_edir
    and #$0F.b
    beq CMF_lastdir_ok
    and.w CB_T
    cmp.w CB_T
    beq CMF_lastdir_ok
    jmp CMF_next
CMF_lastdir_ok:
    lda ct_ei                           ; the trailing-element check left Y
    tay                                 ;   at ct_ei-2; the finisher's own
    lda ct_edir                         ;   direction byte is at ct_ei
    bpl +                               ;   already spent on a command cannot
    jmp CMF_next                        ;   complete another
+   and #$10.b                          ; pressed with another button down
    beq +
    lda.w CB_LOCK
    beq +
    jmp CMF_fail
+   lda.w CB_CLK
    sec
    sbc ct_ets
    cmp ct_cut
    bcc +
    beq +
    jmp CMF_fail
+   lda.w CB_SLOT
    sta ct_scan
    lda ct_ets
    sta ct_ts0
    lda [sptr],y
    bne CMF_adv                         ; carries its own direction
    inc.w CB_FIN
    lda ct_edir
    and #$0F.b
    sta.w CB_PDIR
    bra CMF_adv
CMF_older:
    lda.w CB_FIN
    beq CMF_adv
    stz.w CB_FIN
    lda [sptr],y                        ; the motion's last direction
    and #$0F.b
    beq CMF_adv
    sta.w CB_T
    lda.w CB_PDIR
    and.w CB_T
    cmp.w CB_T
    beq CMF_adv                         ; held (a diagonal containing it too)
    lda.w CB_PDIR
    bne CMF_fail                        ; moved elsewhere: deliberate break
    lda ct_ts0                          ; let go: only just before the press
    sec
    sbc.w CB_HEND
    cmp #FINAL_GRACE.b
    bcs CMF_fail
CMF_adv:
    lda ct_ei
    cmp #2.b
    beq CMF_first
    lda [sptr],y
    bne +
    lda ct_edir                         ; button and direction on the same
    and #$40.b                          ;   tick: the entry supplies both
    beq +
    dec ct_ei
    dec ct_ei
    jmp CMF_scan
+   dec ct_ei
    dec ct_ei
    bra CMF_step
CMF_first:
    lda [sptr],y
    and #$20.b
    beq CMF_yes
    lda ct_edir                         ; the charged direction was already
    bmi CMF_next                        ;   spent by a previous move
    lda ct_ts0
    sec
    sbc ct_ets                          ; hold duration
    cmp #40.b
    bcc CMF_next
    cmp #240.b
    bcs CMF_next
    lda ct_j                            ; spend it along with the finisher
    ora #$80.b
    sta ct_rel
CMF_yes:
    sec
    rtl
CMF_fail:
    sep #$20
    .ACCU 8
    stz ct_rel
    clc
    rtl
CMF_next:
    .ACCU 8
    lda.w CB_STRICT
    beq CMF_step
    lda ct_edir                         ; run / backdash: another direction
    and #$40.b                          ;   between the two taps
    beq CMF_step
    lda ct_edir
    and #$0F.b
    bne CMF_fail
CMF_step:
    lda ct_edir
    and #$40.b
    beq +
    lda ct_ets                          ; the older direction ended here
    sta.w CB_HEND
+   lda ct_j
    dec a
    and #$0F.b
    ldx fofs
    cmp FP+F_HIST,x
    beq CMF_fail                        ; only stale slots remain
    sta ct_j
    jmp CMF_scan

; The current special's cancel rule, from the tail of its CancelTab row:
; A16 = 1 connected command normal, 2 connected special that cancels into a
; super, 0 neither.
; SpecialCancelGate moved to super_lock.asm (bank 44 was full)

; A super canceled into on a victim in hitstun: hold that victim (F_SFRZ) for
; the number of ticks the super takes to connect, listed at the end of the
; CancelTab row.  Any hit clears it (EnterState).  ct_tmp = target sid.
SuperHoldFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda fofs
    eor #FP2OFS.w
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    bne SHF_out
    lda.b boxp                          ; the scan's CmdTab pointer
    pha
    lda.b boxp+1
    pha
    sep #$20
    .ACCU 8
    lda.b boxp+2
    pha
    rep #$20
    .ACCU 16
    ldx fofs
    ldy #CH_CANCELROW.w
    ldx #boxp
    jsl MkCombat_CharPtr
    sep #$20
    .ACCU 8
    lda #:CancelTab.b
    sta.b boxp+2
    ldy #22.w
SHF_l1:
    lda [boxp],y                        ; skip the command normals
    iny
    cmp #$FF.b
    bne SHF_l1
SHF_l2:
    lda [boxp],y                        ; skip the super-cancelable specials
    iny
    cmp #$FF.b
    bne SHF_l2
SHF_l3:
    lda [boxp],y
    iny
    cmp #$FF.b
    beq SHF_end
    cmp ct_tmp
    beq SHF_hit
    iny
    bra SHF_l3
SHF_hit:
    rep #$20
    .ACCU 16
    lda fofs
    eor #FP2OFS.w
    tax
    sep #$20
    .ACCU 8
    lda [boxp],y
    sta FP+F_SFRZ,x
SHF_end:
    sep #$20
    .ACCU 8
    pla
    sta.b boxp+2
    rep #$20
    .ACCU 16
    pla
    sta.b boxp+1
    pla
    sta.b boxp
SHF_out:
    rtl

; TargetLifeAdd on a bound victim (scr5), fofs = attacker.  Carry set = Mr.
; Karate's throw took the row over.  The damage of a special or super grab is
; a hit in the counter (arcade: Choi's rush counts 31); a normal throw and a
; life gain are not.  Preserves scr4-scr6.
TargetLifeFar:
    jsl MkThrowComboFar
    bcc +
    rtl
+   rep #$30
    .ACCU 16
    .INDEX 16
    lda scr6+1
    bit #$0080.w
    beq TLF_out
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_SPECIAL.w
    bcc TLF_out
    cmp #S_THROW.w
    beq TLF_out
    cmp #S_TSEQ.w
    beq TLF_out
    lda scr4
    pha
    lda scr5
    pha
    lda scr6
    pha
    ldx fofs
    sep #$20
    .ACCU 8
    lda combohit,x
    cmp #99.b
    bcs +
    inc a
    sta combohit,x
+   stz combotmr,x
    jsl ComboDraw
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    sta scr6
    pla
    sta scr5
    pla
    sta scr4
TLF_out:
    rep #$30
    .ACCU 16
    .INDEX 16
    clc
    rtl

; CB_MASK = every unspent button in the ring younger than MASK_AGE ticks.
; histp = ring, fofs = fighter.  Any accumulator size; returns A8.
CmdMaskFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    ldy #45.w                           ; 16 entries of 3 bytes
    sep #$20
    .ACCU 8
    stz.w CB_MASK
CMK_loop:
    lda [histp],y
    bmi CMK_next                        ; spent on an earlier move
    iny
    iny
    lda.w CB_CLK
    sec
    sbc [histp],y
    dey                                 ; the entry's button byte
    cmp #MASK_AGE.b
    bcs CMK_back
    lda [histp],y
    tsb.w CB_MASK
CMK_back:
    dey
CMK_next:
    dey
    dey
    dey
    bpl CMK_loop
    rtl

; Per-tick bookkeeping from PushHist: A8, X = fofs.  Counts how long an
; attack button has been down without being pressed again.  A press made once
; the count reaches HOLD_LOCK is pushed with bit4 set in its direction byte.
CmdHoldTickFar:
    rep #$20
    .ACCU 16
    lda FP+F_JOYPR,x
    eor #$FFFF.w
    and FP+F_JOY,x
    and #(JOY_B|JOY_Y|JOY_A|JOY_X).w
    sep #$20
    .ACCU 8
    beq +
    lda.w CB_HOLD,x
    inc a
    beq ++
    sta.w CB_HOLD,x
++  rtl
+   stz.w CB_HOLD,x
    rtl

; A8, X = fofs, ct_tmp = the buttons about to be pushed: flag the entry.
CmdLockMarkFar:
    lda ct_tmp
    beq +
    lda.w CB_HOLD,x
    cmp #HOLD_LOCK.b
    bcc +
    lda ct_edir
    ora #$10.b
    sta ct_edir
+   rtl


.ENDS