; Hit-box helpers moved out of the 32 KiB Fight section (bank 50 high
; half was full).  Same CPU bank as SuperLock, reached with JSL from HitOne.
.DEFINE RUN_REACH   32                  ; extra px for the 2nd hit on

.BASE $00
.BANK 119 SLOT 0
.SECTION "HitBoxFar" FREE

; Box record at boxp: count byte, then count variable-length boxes.
; BoxCoord reads one coordinate at Y and advances Y: a signed byte in the
; compact form, a signed word in the wide form (selected by the box's flag
; byte, read once per box into HO_WIDE).  Always returns with A 16-bit.
BoxCoord:
    sep #$20
    .ACCU 8
    lda.l HO_WIDE
    bne BC_word
    lda [boxp],y
    iny
    rep #$20
    .ACCU 16
    and #$00FF.w
    bit #$0080.w
    beq +
    ora #$FF00.w
+   rts
BC_word:
    rep #$20
    .ACCU 16
    lda [boxp],y
    iny
    iny
    rts

; Decode one box at Y (flag byte + four coordinates) into scr0..scr3 and
; advance Y past it.
BoxDecode:
    sep #$20
    .ACCU 8
    lda [boxp],y
    sta.l HO_WIDE
    iny
    rep #$20
    .ACCU 16
    jsr BoxCoord
    sta scr0
    jsr BoxCoord
    sta scr1
    jsr BoxCoord
    sta scr2
    jsr BoxCoord
    sta scr3
    rts

; The visual overlay lives in another ROM bank, but decodes the very same
; authored compact/wide records as the combat engine.
BoxDecodeFar:
    jsr BoxDecode
    rtl


; The same, in the FIGHTER SCALE in effect.  Clobbers X.
BoxDecodeS:
    jsr BoxDecode
    jsl FscBoxFar
    rts

; X = fighter offset (aofs/vofs) -> HO_SIDE, the word index FscBoxFar uses to
; pick the per-char SNES box gain.  Keeps X and A.
SetBoxSide:
    rep #$20                            ; A16 in and out (every caller is A16)
    .ACCU 16
    pha
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.l HO_SIDE
    pla
    rts

; Union (bounding rectangle) of the box record at boxp, into HO_U0..HO_U6.
; Used only to reject a disjoint pair of sets before the all-pairs walk.
BoxUnion:
    sep #$20
    .ACCU 8
    ldy #0
    lda [boxp],y
    dec a
    sta.l HO_NLEFT
    iny                                 ; skip the count byte
    rep #$20
    .ACCU 16
    jsr BoxDecodeS
    lda scr0
    sta.l HO_U0
    lda scr1
    sta.l HO_U2
    lda scr2
    sta.l HO_U4
    lda scr3
    sta.l HO_U6
BU_loop:
    sep #$20
    .ACCU 8
    lda.l HO_NLEFT
    beq BU_done
    dec a
    sta.l HO_NLEFT
    jsr BoxDecodeS
    jsr BoxUnionLast
    bra BU_loop
BU_done:
    rep #$20
    .ACCU 16
    rtl

; Fold the last decoded box (scr0..scr3) into HO_U0..HO_U6.
BoxUnionLast:
    rep #$20
    .ACCU 16
    lda scr0
    cmp.l HO_U0
    bvc BU_m1
    eor #$8000.w
BU_m1:
    bpl BU_m2
    sta.l HO_U0
BU_m2:
    lda scr1
    cmp.l HO_U2
    bvc BU_m3
    eor #$8000.w
BU_m3:
    bpl BU_m4
    sta.l HO_U2
BU_m4:
    lda scr2
    cmp.l HO_U4
    bvc BU_m5
    eor #$8000.w
BU_m5:
    bmi BU_m6
    sta.l HO_U4
BU_m6:
    lda scr3
    cmp.l HO_U6
    bvc BU_m7
    eor #$8000.w
BU_m7:
    bmi BU_m8
    sta.l HO_U6
BU_m8:
    rts

; Widen the attacker's local union (HO_U0..HO_U6, facing right) so the cheap
; reject below stays a superset of every box MakeBox/MinReachBox can build:
; the point-blank clamp reaches the axis (x=0), MinReachBox guarantees 20 px
; forward, and the air-blowback latch (F_TFLAGS bit 4) covers +-48 x -160..0.
; X = fighter offset.  Signed compares go through SBC so V is valid.
UnionWidenAtk:
    rep #$20
    .ACCU 16
    lda.l HO_U0                         ; x0 = min(x0, 0)
    bmi +
    lda #0
    sta.l HO_U0
+   lda.l HO_U4                         ; x1 = max(x1, 20)
    sec
    sbc #20.w
    bvc +
    eor #$8000.w
+   bpl +
    lda #20
    sta.l HO_U4
+   lda FP+F_TFLAGS,x
    and #$0010.w
    beq UWA_out
    lda.l HO_U0                         ; blowback: x0 = min(x0, -48)
    sec
    sbc #-48.w
    bvc +
    eor #$8000.w
+   bmi +
    lda #-48
    sta.l HO_U0
+   lda.l HO_U4                         ; x1 = max(x1, 48)
    sec
    sbc #48.w
    bvc +
    eor #$8000.w
+   bpl +
    lda #48
    sta.l HO_U4
+   lda.l HO_U2                         ; y0 = min(y0, -160)
    sec
    sbc #-160.w
    bvc +
    eor #$8000.w
+   bmi +
    lda #-160
    sta.l HO_U2
+   lda.l HO_U6                         ; y1 = max(y1, 0)
    bpl UWA_out
    lda #0
    sta.l HO_U6
UWA_out:
    rts

; Move the local union HO_U0..HO_U6 of the fighter at X into screen space,
; exactly like MakeBox does for one box: mirror x when facing left, add the
; pixel X, and hang y from GROUND_Y - Y.  Both sets must be in the same space
; before they are compared (axis-relative unions of two different fighters
; never line up: that made every close hit and grab whiff).
UnionScreen:
    rep #$20
    .ACCU 16
    lda FP+F_FACING,x
    bpl US_right
    lda.l HO_U4                         ; facing left: x' = -x1 .. -x0
    eor #$FFFF.w
    inc a
    sta scr4
    lda.l HO_U0
    eor #$FFFF.w
    inc a
    sta.l HO_U4
    lda scr4
    sta.l HO_U0
US_right:
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr4                            ; pixel X
    clc
    adc.l HO_U0
    sta.l HO_U0
    lda scr4
    clc
    adc.l HO_U4
    sta.l HO_U4
    lda FP+F_Y,x
    xba
    and #$00FF.w
    sta scr5
    lda #GROUND_Y.w
    sec
    sbc scr5
    sta scr4                            ; base screen Y at the axis
    clc
    adc.l HO_U2
    sta.l HO_U2
    lda scr4
    clc
    adc.l HO_U6
    sta.l HO_U6
    rts

; Convert boxp AIR rectangle (x0,y0,x1,y1) for fofs to screen box0.
MakeBox:
    rep #$20
    .ACCU 16
    ldx fofs
    jsr SetBoxSide
    ldy #1                              ; first box follows the count byte
    sep #$20
    .ACCU 8
    lda.l HO_BSEL                       ; 0-based box index
    sta.l HO_NLEFT
MB_walk:
    lda.l HO_NLEFT
    beq MB_got
    dec a
    sta.l HO_NLEFT
    rep #$20
    .ACCU 16
    jsr BoxDecode                       ; boxes are variable length
    sep #$20
    .ACCU 8
    bra MB_walk
MB_got:
    rep #$20
    .ACCU 16
    jsr BoxDecodeS
    ldx fofs
    lda FP+F_FACING,x
    bpl +
    lda scr2                            ; facing left: x' = -x1 .. -x0
    eor #$FFFF.w
    inc a
    sta scr4
    lda scr0
    eor #$FFFF.w
    inc a
    sta scr2
    lda scr4
    sta scr0
+   ; Point-blank compensation for a lone Clsn1 box: airborne frames can
    ; start their only box at the fist/foot, leaving the attacker's axis
    ; outside it.  At point-blank a move could visibly cross the body and
    ; whiff, so the box is widened to contain x=0.  Multi-box frames keep
    ; their authored geometry: widening each box would rebuild the old
    ; union and hit through the gaps between a staff's segments.
    sep #$20
    .ACCU 8
    lda.l HO_AN
    cmp #1
    bne MB_clamp_done
    lda fofs
    cmp aofs
    bne MB_clamp_done
    rep #$20
    .ACCU 16
    lda scr0                            ; leftmost offset
    bmi +
    stz scr0
+   lda scr2                            ; rightmost offset
    bpl +
    stz scr2
+   sep #$20
    .ACCU 8
MB_clamp_done:
    rep #$20
    .ACCU 16
    lda FP+F_X,x
    xba
    and #$00FF.w
    pha
    clc
    adc scr0
    sta box0
    pla
    clc
    adc scr2
    sta box0+4
    lda #GROUND_Y.w
    sta scr4
    lda FP+F_Y,x
    xba
    and #$00FF.w
    sta scr5
    lda scr4
    sec
    sbc scr5
    sta scr4                            ; base screen Y at character axis
    clc
    adc scr1
    sta box0+2
    lda scr4
    clc
    adc scr3
    sta box0+6
    jsl MinReachBox
    rtl

; Make every attacker's active box reach at least 20 px forward from the
; axis.  Imported hurt boxes can sit just beyond a short jab's authored
; reach, making a touching opponent unhittable.  Called after MakeBox has
; written the box for fofs; only the attacker's box is adjusted.
MinReachBox:
    rep #$20
    .ACCU 16
    lda fofs
    cmp aofs
    beq MRB_same
    jmp MRB_out
MRB_same:
    lda.l HO_AN
    and #$00FF.w
    cmp #1.w
    beq +
    jmp MRB_out                         ; multi-box frames keep the sets
+   ldx aofs
    lda FP+F_TFLAGS,x
    and #$0010.w
    beq MRB_normal
    ; Air blowback (R in the air) reuses sid 24's strong-air clip, whose
    ; Clsn1 only covers the fist/arm.  While the air-blowback latch is set,
    ; cover the whole body; the frame count and timing are unchanged.
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0                            ; attacker X (px)
    lda #GROUND_Y.w
    sta scr2
    lda FP+F_Y,x
    xba
    and #$00FF.w
    sta scr3
    lda scr2
    sec
    sbc scr3
    sta scr2                            ; base screen Y at the feet
    lda scr0
    sec
    sbc.w FSC_BLOWX
    cmp box0
    bpl MRB_keep_l
    sta box0
MRB_keep_l:
    lda scr0
    clc
    adc.w FSC_BLOWX
    cmp box0+4
    bmi MRB_keep_r
    sta box0+4
MRB_keep_r:
    lda scr2
    sec
    sbc.w FSC_BLOWY
    cmp box0+2
    bpl MRB_keep_t
    sta box0+2
MRB_keep_t:
    lda scr2
    cmp box0+6
    bmi MRB_keep_b
    sta box0+6
MRB_keep_b:
    jmp MRB_out
MRB_normal:
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0                            ; attacker X (px)
    lda FP+F_FACING,x
    bmi MRB_left
    lda scr0
    clc
    adc.w FSC_REACH
    sta scr2                            ; forward edge floor
    lda box0+4
    cmp scr2
    bpl MRB_out
    lda scr2
    sta box0+4
    bra MRB_out
MRB_left:
    lda scr0
    sec
    sbc.w FSC_REACH
    sta scr2
    lda box0
    cmp scr2
    bmi MRB_out
    lda scr2
    sta box0
MRB_out:
    rep #$20
    .ACCU 16
    rtl


FaceCloseAttack:
    rep #$20
    .ACCU 16
    ldx #0
    jsr FCA_side
    ldx #FP2OFS
    jsr FCA_side
    rep #$20
    .ACCU 16
    rtl

FCA_side:
    lda FP+F_Y,x
    bne FCA_out
    lda FP+F_GRAB,x
    and #$00FF.w
    bne FCA_out
    lda FP+F_STIME,x
    cmp #7.w
    bcs FCA_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #5.w
    bcc FCA_out
    cmp #9.w
    bcc FCA_ok
    cmp #19.w
    bcc FCA_out
    cmp #27.w
    bcc FCA_ok
    cmp #48.w
    bcc FCA_out
    cmp #70.w
    bcc FCA_ok
    cmp #85.w
    bcc FCA_out
    cmp #90.w
    bcs FCA_out
FCA_ok:
    txa
    eor #FP2OFS.w
    tay
    ; Compare the raw 8.8 X words unsigned.  Subtracting first and testing
    ; the sign overflowed at 128 px: a fighter 140 px away looked "left" and
    ; turned his back to the opponent at long range (the left-corner bug).
    lda FP+F_X,y
    cmp FP+F_X,x
    beq FCA_out
    bcc FCA_left
    lda #1
    sta FP+F_FACING,x
    rts
FCA_left:
    lda #$FFFF.w
    sta FP+F_FACING,x
FCA_out:
    rts

HitBoxTest:
    ; --- authored attacker set (Clsn1) ---
    ldx aofs
    lda FP+F_ATKBOX,x
    bne +
        jmp HBT_no
    +
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    ldy #0
    lda [boxp],y                        ; box count
    sta.l HO_AN
    rep #$20
    .ACCU 16
    ; --- authored victim set (Clsn2) ---
    ldx vofs
    lda FP+F_HURTBOX,x
    bne +
        jmp HBT_no
    +
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    ldy #0
    lda [boxp],y                        ; box count
    sta.l HO_HN
    lda #0
    sta.l HO_AI
    rep #$20
    .ACCU 16
    ; --- cheap reject on the two sets' bounding rectangles ---
    ; If the unions do not overlap, no Clsn1/Clsn2 pair can, so skip the
    ; O(n*m) MakeBox walk.  A 9x9 frame would otherwise cost 81 box builds
    ; on every whiff tick.
    ldx aofs
    lda FP+F_ATKBOX,x
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    rep #$20
    .ACCU 16
    jsr SetBoxSide
    jsl BoxUnion
    ldx aofs
    jsr UnionWidenAtk
    jsr UnionScreen
    lda.l HO_U0
    sta.l HO_AU0
    lda.l HO_U2
    sta.l HO_AU2
    lda.l HO_U4
    sta.l HO_AU4
    lda.l HO_U6
    sta.l HO_AU6
    ldx aofs                              ; the arcade's later hits of a move
    lda.l $7E0000+AM_RUN,x                ;   always follow the first one: the
    beq +                                 ;   rival may stand some pixels off
    lda.l HO_AU0
    sec
    sbc #RUN_REACH.w
    sta.l HO_AU0
    lda.l HO_AU2
    sec
    sbc #RUN_REACH.w
    sta.l HO_AU2
    lda.l HO_AU4
    clc
    adc #RUN_REACH.w
    sta.l HO_AU4
    lda.l HO_AU6
    clc
    adc #RUN_REACH.w
    sta.l HO_AU6
+
    ldx vofs
    lda FP+F_HURTBOX,x
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    rep #$20
    .ACCU 16
    jsr SetBoxSide
    jsl BoxUnion
    ldx vofs
    jsr UnionScreen
    ; Both unions are now screen rectangles.  SBC (not CMP) so V is valid
    ; for the signed test.  Edges touching count as a hit, matching the
    ; inclusive pair test below.
    lda.l HO_U0                         ; victim x0 <= attacker x1
    sec
    sbc.l HO_AU4
    bvc HBT_uc1
    eor #$8000.w
HBT_uc1:
    bmi HBT_uc2
    beq HBT_uc2
    jmp HBT_no
HBT_uc2:
    lda.l HO_U4                         ; victim x1 >= attacker x0
    sec
    sbc.l HO_AU0
    bvc HBT_uc3
    eor #$8000.w
HBT_uc3:
    bpl HBT_uc4
    jmp HBT_no
HBT_uc4:
    lda.l HO_U2                         ; victim y0 <= attacker y1
    sec
    sbc.l HO_AU6
    bvc HBT_uc5
    eor #$8000.w
HBT_uc5:
    bmi HBT_uc6
    beq HBT_uc6
    jmp HBT_no
HBT_uc6:
    lda.l HO_U6                         ; victim y1 >= attacker y0
    sec
    sbc.l HO_AU2
    bvc HBT_uc7
    eor #$8000.w
HBT_uc7:
    bpl +
    jmp HBT_no
+
HBT_ai:
    ; one Clsn1 box -> box1
    ldx aofs
    stx fofs
    lda FP+F_ATKBOX,x
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    lda.l HO_AI
    sta.l HO_BSEL
    rep #$20
    .ACCU 16
    jsl MakeBox
    lda box0
    sta box1
    lda box0+2
    sta box1+2
    lda box0+4
    sta box1+4
    lda box0+6
    sta box1+6
    ldx aofs
    lda.l $7E0000+AM_RUN,x
    beq +
    lda box1
    sec
    sbc #RUN_REACH.w
    sta box1
    lda box1+2
    sec
    sbc #RUN_REACH.w
    sta box1+2
    lda box1+4
    clc
    adc #RUN_REACH.w
    sta box1+4
    lda box1+6
    clc
    adc #RUN_REACH.w
    sta box1+6
+   lda #0
    sta.l HO_HI
HBT_hi:
    ; one Clsn2 box -> box0.  Every pair is tested: MUGEN hits when any
    ; Clsn1 rectangle overlaps any Clsn2 rectangle, never through the empty
    ; space between two boxes.
    ldx vofs
    stx fofs
    lda FP+F_HURTBOX,x
    sta boxp
    sep #$20
    .ACCU 8
    lda FP+F_TBANK,x
    sta boxp+2
    lda.l HO_HI
    sta.l HO_BSEL
    rep #$20
    .ACCU 16
    jsl MakeBox
    ; overlap: victim x0<x1' && x1>x0' && y0<y1' && y1>y0'
    ; signed compares: boxes near the left edge legitimately go negative
    ; SBC rather than CMP: CMP leaves V untouched, so the BVC below would
    ; read a stale flag and could flip the sign of the comparison.
    lda box0
    sec
    sbc box1+4
    bvc +
    eor #$8000.w
+   bmi +
        jmp HBT_next
    +
    lda box0+4
    sec
    sbc box1
    bvc +
    eor #$8000.w
+   bpl +
        jmp HBT_next
    +
    lda box0+2
    sec
    sbc box1+6
    bvc +
    eor #$8000.w
+   bmi +
        jmp HBT_next
    +
    lda box0+6
    sec
    sbc box1+2
    bvc +
    eor #$8000.w
+   bpl +
        jmp HBT_next
    +
    bra HBT_hit
HBT_next:
    sep #$20
    .ACCU 8
    lda.l HO_HI
    inc a
    sta.l HO_HI
    cmp.l HO_HN
    rep #$20
    .ACCU 16
    bcc HBT_hi
    sep #$20
    .ACCU 8
    lda.l HO_AI
    inc a
    sta.l HO_AI
    cmp.l HO_AN
    rep #$20
    .ACCU 16
    bcs +                               ; HBT_ai is out of 8-bit branch range
    jmp HBT_ai
+   jmp HBT_no
HBT_hit:
    rep #$20
    .ACCU 16
    ; SparkSpawn takes the middle of the overlap with unsigned compares: a
    ; box past the left edge or the top counts from 0, or the spark lands
    ; behind the attacker.
    lda box0
    bpl +
    stz box0
+   lda box0+2
    bpl +
    stz box0+2
+   lda box1
    bpl +
    stz box1
+   lda box1+2
    bpl +
    stz box1+2
+
    lda #1
    rtl
HBT_no:
    rep #$20
    .ACCU 16
    lda #0
    rtl


; ProjHit: X = shot, Y = victim, A16.  Carry clear = the shot is between the
; victim's head (3 * FSC_H32) and feet.  Keeps X/Y; clobbers scr5.
PH_diveFar:
    .ACCU 16
    .INDEX 16
    lda.w FSC_H32
    asl a
    adc.w FSC_H32
    sta scr5
    lda FP+F_Y,y
    xba
    and #$00FF.w
    clc
    adc.w SPARKS+2,x
    clc
    adc scr5
    sec
    sbc #GROUND_Y.w                     ; 0 = at the head
    cmp scr5                            ; above the head wraps past it
    rtl
.ENDS
