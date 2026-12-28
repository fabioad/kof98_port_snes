; Proximity normals reuse the far normal's state with their own HitDef,
; animation body and element rows (tools/close_normals.py).
; Private per-side words use side index 0/2, independently of pose streaming.
.BASE $00
.BANK 64 SLOT 0
.ORGA $5000
.SECTION "CloseNormalCode" FORCE
CloseNormalInitFar:
    stz.w FINPAUSE
    stz.w TECHPR
    stz.w TECHPR+2
    stz.w TECHDMG
    stz.w TECHDMG+2
    stz.w CN_PROFILE
    stz.w CN_PROFILE+2
    stz.w CN_LEFT
    stz.w CN_LEFT+2
    stz.w CN_WAIT
    stz.w CN_WAIT+2
    rtl

CloseNormalEnterFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldx fofs
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda #0.w
    sta.w CN_PROFILE,y
    sta.w CN_LEFT,y
    sta.w CN_WAIT,y
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #5.w
    cmp #4.w
    bcs CNE_done
    lda FP+F_Y,x
    bne CNE_done
    txa
    eor #FP2OFS.w
    tax
    lda FP+F_Y,x
    bne CNE_done
    lda FP+F_X,x
    ldx fofs
    sec
    sbc FP+F_X,x
    bpl +
    eor #$FFFF.w
    inc a
+   cmp.w FSC_CLOSE                   ; 40 px between fighter origins
    bcs CNE_done
    lda FP+F_CHAR,x
    ldx #0.w
CNE_find:
    cmp.l CloseNormalDirectory,x
    beq CNE_found
    pha
    lda.l CloseNormalDirectory,x
    beq CNE_missing
    pla
    inx
    inx
    inx
    inx
    bra CNE_find
CNE_missing:
    pla
    bra CNE_done
CNE_found:
    lda.l CloseNormalDirectory+2,x
    sta cptr
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #5.w
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc cptr
    sta cptr
    sep #$20
    .ACCU 8
    lda #:CloseNormalData
    sta cptr+2
    rep #$20
    .ACCU 16
    phy
    ldy #0.w
    lda [cptr],y
    beq CNE_disabled
    ldy #2.w
    lda [cptr],y
    ply
    sta.w CN_LEFT,y
    lda cptr
    sta.w CN_PROFILE,y
    bra CNE_done
CNE_disabled:
    ply
CNE_done:
    ply
    plx
    pla
    plp
    rtl

; Called once per unpaused fighter tick, never once per collision pass.
; A contact holds the existing active pose long enough for a distinct hit.
CloseNormalTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldx fofs
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda.w CN_PROFILE,y
    beq CNT_done
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #5.w
    cmp #4.w
    bcc CNT_active
    lda #0.w
    sta.w CN_PROFILE,y
    sta.w CN_LEFT,y
    sta.w CN_WAIT,y
    bra CNT_done
CNT_active:
    lda.w CN_LEFT,y
    beq CNT_done
    bmi CNT_done                        ; own clip: CloseContactFar re-arms
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq CNT_done
    lda.w CN_WAIT,y
    bne CNT_wait
    lda #4.w
    sta.w CN_WAIT,y
    sep #$20
    .ACCU 8
    lda FP+F_FTICK,x
    cmp #6.b
    bcs CNT_done
    lda #6.b
    sta FP+F_FTICK,x
    bra CNT_done
CNT_wait:
    dec a
    sta.w CN_WAIT,y
    bne CNT_done
    lda.w CN_LEFT,y
    dec a
    sta.w CN_LEFT,y
    sep #$20
    .ACCU 8
    stz FP+F_HITDONE,x
CNT_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    pla
    plp
    jml ChoiAirTickFar                  ; choi_air.asm: same once-a-tick slot

; PauseTab byte with bit7 set (supers whose arcade hits stop briefly and
; whose final, launching contact freezes long): bits 5-6 = per-hit class
; (1/2/7/11 ticks), bits 0-4 = final hitstop / 2.  In: A(8) = byte.
; Out: A(8) = per-hit ticks, FINPAUSE = final ticks.  Keeps X/Y.
PauseSplitFar:
    php
    rep #$10
    .INDEX 16
    phx
    sep #$30
    .ACCU 8
    .INDEX 8
    pha
    and #$1F.b
    asl a
    sta.w FINPAUSE
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03.b
    tax
    lda.l PauseClass,x
    rep #$10
    .INDEX 16
    plx
    plp
    rtl
PauseClass: .db 1,2,7,11

; EnterState (ES_vdone): A(16) = the AnimTab pointer of the state being
; entered.  With a proximity profile on, swap in its own animation body
; (profile word 15: the close clip, or the far sprites on the arcade close
; timing and boxes; 0 = keep the far clip).  The body lives in the fighter's F_TBANK, like
; every AnimTab entry.  Keeps X/Y; clobbers cptr.
CloseNormalAnimFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    pha
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #5.w
    cmp #4.w
    bcs CNA_done
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w CN_PROFILE,x
    beq CNA_done
    sta cptr
    sep #$20
    .ACCU 8
    lda #:CloseNormalData
    sta cptr+2
    rep #$20
    .ACCU 16
    ldy #30.w
    lda [cptr],y
    beq CNA_done
    sta 1,s                             ; replace the caller's A
CNA_done:
    pla
    ply
    plx
    plp
    rtl

; CharPtr's X is the output DP pointer; Y is the descriptor field.
; Adjust its base for the caller's original sid * record-size indexing.
; The other descriptor fields stay shared.
CloseNormalPtrFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    phx
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #5.w
    cmp #4.w
    bcs CNP_out
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w CN_PROFILE,x
    beq CNP_out
    sta cptr
    cpy #94.w
    bcs CNP_out
    tya
    tax
    lda.l CNFields,x
    cmp #$FFFF.w
    beq CNP_out
    bit #$0080.w
    bne CNP_body
    bra CNP_field
CNP_out:
    brl CNP_none                        ; out of 8-bit branch range
CNP_field:
    pha                                 ; high byte = stride, low = field offset
    and #$00FF.w
    clc
    adc cptr
    sta cptr
    ; Intermediate contacts retain the target; the last uses source pushback.
    ; The low byte of CNFields is the profile word offset: 12 = HitVel,
    ; 20 = guard velocity.  (The high byte is the field stride.)
    lda 1,s
    and #$00FF.w
    cmp #12.w
    beq CNP_push
    cmp #20.w
    bne CNP_stride
CNP_push:
    phx
    ldx fofs
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w CN_LEFT,x
    beq +
    lda #CNZeroVel.w
    sta cptr
+   plx
CNP_stride:
    pla
    xba
    and #$00FF.w
    tay
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
CNP_sub:
    pha
    lda cptr
    sec
    sbc 1,s
    sta cptr
    pla
    dey
    bne CNP_sub
    plx
    lda cptr
    sta 0,x
    sep #$20
    .ACCU 8
    lda #:CloseNormalData
    sta 2,x
    bra CNP_done
; ActiveTab/PosTab/ActTab: one word each before the animation body (low
; nibble = distance), in the fighter's F_TBANK (already in 2,x).
CNP_body:
    and #$000F.w
    pha
    sep #$20
    .ACCU 8
    lda #:CloseNormalData
    sta cptr+2
    rep #$20
    .ACCU 16
    ldy #30.w
    lda [cptr],y
    beq CNP_nobody
    sec
    sbc 1,s
    sta 1,s
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    asl a                               ; the caller adds state * 2
    eor #$FFFF.w
    sec
    adc 1,s
    ply
    plx
    sta 0,x
    bra CNP_done
CNP_nobody:
    pla
CNP_none:
    plx
CNP_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    pla
    plp
    rtl
; CNP_sub subtracts stride*(state-5) from the zero pointer; keep enough
; zero padding before CNZeroVel for the widest field (8 bytes * 3).
CNZeroPad: .dsb 32,0
CNZeroVel: .dw 0,0,0,0
.ENDS
.ORGA $5800
.SECTION "CloseNormalProfiles" FORCE
.INCLUDE "gen_fight/close_normals.inc"
.ENDS

; Throw-tech helpers: bank 64 is full, so they live in a FREE window of
; bank 31 (like RosterModeFar).  Called with DBR = $7E (FP is .w).
.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "ThrowTechFar" FREE
; Descriptor field -> profile word: high byte = stride, low byte = offset in
; the profile, or $80 | distance before the animation body.
CNFields:
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $0286                           ; 6 = ActiveTab
    .dw $0204
    .dw $0206
    .dw $0208
    .dw $080C
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $021A
    .dw $0614
    .dw $020A
    .dw $FFFF
    .dw $FFFF
    .dw $0284                           ; 44 = PosTab
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $0282                           ; 58 = ActTab
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $011C
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF
    .dw $FFFF

; MoveHitReset (op18) in a standing normal, X = fofs: the close clip's next
; contact.  Out: carry clear = re-arm the HitDef.  Keeps A, X, Y.
CloseContactFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.w CN_PROFILE,x
    beq CCF_no
    lda.w CN_LEFT,x
    bpl CCF_no
    dec a
    bit #$7FFF.w
    bne +
    lda #0.w                            ; the last one: source pushback
+   sta.w CN_LEFT,x
    plx
    pla
    plp
    clc
    rtl
CCF_no:
    plx
    pla
    plp
    sec
    rtl
; Throw tech (StVictimHeld): the states do not run in the grab's hitstop,
; so a held victim's presses there are latched here and read (and cleared)
; by TechPressFar on its first unpaused ticks.
TechLatchFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    lda.w FP+F_STATE
    and #$00FF.w
    cmp #S_VHELD.w
    beq +
    stz.w TECHPR                          ; not held: nothing to keep
    stz.w TECHDMG
    bra ++
+   ldx #0
    jsr TechInput
    tsb.w TECHPR
++  lda.w FP+F_STATE+FP2OFS
    and #$00FF.w
    cmp #S_VHELD.w
    beq +
    stz.w TECHPR+2
    stz.w TECHDMG+2
    bra ++
+   ldx #FP2OFS
    jsr TechInput
    tsb.w TECHPR+2
++  plx
    plp
    rtl

; X = fofs.  A(16) = the fresh attack-button presses when the stick is held
; back or forward (4/6, the 投げ外し input), else 0.  R is the CD macro.
TechInput:
    lda.w FP+F_JOY,x
    and #(JOY_LF|JOY_RT).w
    beq +
    lda.w FP+F_JOYPR,x
    and #(JOY_Y|JOY_B|JOY_X|JOY_A|JOY_L|JOY_R).w
+   rts

; In: X = fofs (victim).  Out: A(16) = the 4/6+button presses, fresh or
; latched in the hitstop (0 = none); the latch is cleared.  Clobbers Y.
TechPressFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay                                   ; side 0/2
    lda.w FP+F_STIME,x                    ; past the window: nothing left
    cmp #ESCWIN.w                         ;   to refund
    bcc +
    lda #0
    sta.w TECHDMG,y
+   jsr TechInput
    ora.w TECHPR,y
    pha
    lda #0
    sta.w TECHPR,y
    pla
    rtl

; AO_tlife: A(16) = signed life change, X = victim fofs.  A loss dealt by
; a normal throw (owner in S_TSEQ) while its victim can still tech is
; remembered in TECHDMG.  Preserves A, X, Y and P.
TechDmgNoteFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phy
    phx
    tay
    bpl TD_out
    lda.w FP+F_STIME,x
    cmp #ESCWIN.w
    bcs TD_out
    lda.w FP+F_STATE,x
    and #$00FF.w
    cmp #S_VHELD.w
    bne TD_out
    lda.w FP+F_OWNER,x
    and #$00FF.w
    tax
    lda.w FP+F_STATE,x
    and #$00FF.w
    cmp #S_TSEQ.w
    bne TD_out
    lda 1,s                               ; victim fofs -> side 0/2
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    tya
    eor #$FFFF.w
    inc a
    clc
    adc.w TECHDMG,x
    sta.w TECHDMG,x
TD_out:
    plx
    ply
    pla
    plp
    rtl

; HitOne: A(16) = attacker state, scr0 = damage, vofs = victim.  A normal
; throw's grab (S_THROW) hits for the 1-point floor although the arcade
; grab deals nothing: remember it for TechRefundFar.  Preserves A, X, P.
TechGrabDmgFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    cmp #S_THROW.w
    bne +
    lda.b vofs
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda.b scr0
    sta.w TECHDMG,x
+   plx
    phx
    lda.w AM_GC,x                         ; a guard-cancel blow barely hurts
    beq +
    lda #12.w                             ;   (arcade: 6 of 103)
    sta.b scr0
+   plx
    pla
    plp
    rtl

; VH_escape: X = victim fofs.  Give back what the grab took (TECHDMG).
TechRefundFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda.w TECHDMG,y
    beq +
    clc
    adc.w FP+F_HP,x
    cmp #201.w
    bcc ++
    lda #200.w
++  sta.w FP+F_HP,x
    lda #0
    sta.w TECHDMG,y
+   rtl
.ENDS
.BASE $00
