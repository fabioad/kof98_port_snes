; ============================================================================
; choi_air.asm -- Choi's Senpuu Hien Shitotsu (charge back, forward + kick) and
; the air combos built on it.
;
; Measured in the arcade ROM under MAME (docs/CHOI_COMBOS_AEREOS_2026-12-24.md):
;
;  * wind-up of 18 / 24 frames, then a dart of 7 / 9 px a frame;
;  * during a dart, a direction + any button turns him into a somersault that
;    hangs for 16 frames and ends in a new dart that way, up to three times.
;    The turn starts 5 frames after the press.  It is open for the first
;    frames of the dart and again after a contact;
;  * back, down-back and up-back are the forward darts facing the other way;
;  * the darts going up run out (15 / 19 frames) and he drops;
;  * a standing victim only slides; an airborne one is thrown like by the CD
;    and can be hit again by a dart or by the Tatsumaki before it lands.
;
; The states are sids 54-59, 66, 68, 98 and 109 of tools/build_fight.py.
; The CPU has no press buffer, so it only does the first dart.
; Entry points are far.
; ============================================================================

; Per fighter, indexed by fofs, after the AP_* words.
.DEFINE CA_N        $5320               ; new darts used in this move
.DEFINE CA_DIR      $5322               ; direction of the next one (IB_DIR)
.DEFINE CA_LIM      $5324               ; last tick of the dart that may turn
.DEFINE CA_HIT      $5326               ; this dart's contact was seen
.DEFINE CA_FVX      $5328               ; forward speed of the drop
.DEFINE CA_ROW      $532A               ; ChoiDartTab row in use
.DEFINE CA_OPEN     $532C               ; victim: thrown by a dart, still up

.DEFINE CA_WEAK     54                  ; wind-ups
.DEFINE CA_STRONG   55
.DEFINE CA_TURN     56                  ; somersault
.DEFINE CA_DROP     57
.DEFINE CA_DFWD     59                  ; darts
.DEFINE CA_UFWD     66
.DEFINE CA_UP       68
.DEFINE CA_DOWN     98
.DEFINE CA_FWD      109

; Bank 117: ArcadePhysics is at $9000, InputMotion at $E000.
.BASE $00
.BANK 117 SLOT 0
.ORGA $B000
.SECTION "ChoiAir" FORCE

; sid, forward speed, vertical speed (+ = down), gravity (0 = none), forward
; speed of the drop that follows.
ChoiDartTab:
CDT_weak:  .dw CA_FWD,  $0700, $FE40, $0040, 0
CDT_strong: .dw CA_FWD,  $0900, $FC40, $0040, 0
CDT_fwd:   .dw CA_FWD,  $0900, $0000, $0040, 0
CDT_ufwd:  .dw CA_UFWD, $065C, $F9A4, $0040, $032E
CDT_uback: .dw CA_UFWD, $065C, $F9A4, $0040, 0
CDT_up:    .dw CA_UP,   $0000, $F700, $0000, 0
CDT_dfwd:  .dw CA_DFWD, $065C, $065C, $0000, 0
CDT_down:  .dw CA_DOWN, $0000, $0900, $0000, 0

.DEFINE CDO_WEAK    0
.DEFINE CDO_STRONG  10
.DEFINE CDO_FWD     20
.DEFINE CDO_UFWD    30
.DEFINE CDO_UBACK   40
.DEFINE CDO_UP      50
.DEFINE CDO_DFWD    60
.DEFINE CDO_DOWN    70

; Direction bits (1 up, 2 down, 4 forward, 8 back) -> row.
ChoiDirTab:
    .dw CDO_FWD,  CDO_UP,    CDO_DOWN, CDO_FWD
    .dw CDO_FWD,  CDO_UFWD,  CDO_DFWD, CDO_FWD
    .dw CDO_FWD,  CDO_UBACK, CDO_DFWD, CDO_FWD
    .dw CDO_FWD,  CDO_FWD,   CDO_FWD,  CDO_FWD

; X = fighter.  C = 1 when it is Choi in a dart.  A16/X16, clobbers A.
ChoiDart:
    .ACCU 16
    .INDEX 16
    lda FP+F_CHAR,x
    cmp #CharChoi.w
    bne CDA_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #CA_FWD.w
    beq CDA_yes
    cmp #CA_UFWD.w
    beq CDA_yes
    cmp #CA_UP.w
    beq CDA_yes
    cmp #CA_DFWD.w
    beq CDA_yes
    cmp #CA_DOWN.w
    beq CDA_yes
CDA_no:
    clc
    rts
CDA_yes:
    sec
    rts

; A16 = arcade speed -> in the fighter scale in use.  Keeps X/Y.
ChoiScale:
    .ACCU 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    beq +
    lda #224.w
    sta.w AP_M
    pla
    jmp ArcMul
+   pla
    rts

; A16 = forward speed -> F_VX.  X = fofs, kept.
ChoiPutVx:
    .ACCU 16
    jsr ChoiScale
    bit FP+F_FACING,x
    bpl +
    eor #$FFFF.w
    inc a
+   sta FP+F_VX,x
    rts

; A16 = CDO_* : start that dart.  fofs = Choi.  Returns A16/X16, X = fofs.
ChoiLaunch:
    .ACCU 16
    .INDEX 16
    ldx fofs
    sta.w CA_ROW,x
    tax
    lda.l ChoiDartTab,x
    jsl MkCombat_EnterState               ; clears the arc and F_NOGRAV
    rep #$30
    ldx fofs
    stz.w CA_HIT,x
    lda #16.w
    sta.w CA_LIM,x
    lda #1.w
    sta.w AP_FL,x                         ; no double step at the apex
    lda.w CA_ROW,x
    tax
    lda.l ChoiDartTab+2,x
    ldx fofs
    jsr ChoiPutVx
    lda.w CA_ROW,x
    tax
    lda.l ChoiDartTab+4,x
    jsr ChoiScale
    ldx fofs
    sta FP+F_VY,x
    lda.w CA_ROW,x
    tax
    lda.l ChoiDartTab+8,x
    ldx fofs
    sta.w CA_FVX,x
    lda.w CA_ROW,x
    tax
    lda.l ChoiDartTab+6,x
    jsr ChoiScale
    ldx fofs
    sta.w AP_GRAV,x
    cmp #0.w
    bne CLA_out
ChoiFloat:                                ; X = fofs: no gravity
    sep #$20
    .ACCU 8
    lda #1.b
    sta FP+F_NOGRAV,x
    rep #$20
    .ACCU 16
CLA_out:
    rts

; Once per unpaused fighter tick, before the input ring and the state handler
; (tail of CloseNormalTickFar).  F_STIME is n on the n-th tick after a state
; this routine entered, n-1 after one the state handler entered.
ChoiAirTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldx fofs
    lda FP+F_Y,x                          ; as a victim: the juggle ends on the
    beq CAT_shut                          ;   floor or with the reaction
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq CAT_own
    cmp #S_DOWN.w
    beq CAT_own
CAT_shut:
    stz.w CA_OPEN,x
CAT_own:
    lda FP+F_CHAR,x
    cmp #CharChoi.w
    bne CAT_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #CA_WEAK.w
    beq CAT_weak
    cmp #CA_STRONG.w
    beq CAT_strong
    cmp #CA_TURN.w
    beq CAT_turn
    jsr ChoiDart
    bcc CAT_out
    jsr ChoiDartTick
CAT_out:
    rep #$30
    ply
    plx
    pla
    plp
    rtl

CAT_weak:
    stz.w CA_N,x
    lda FP+F_STIME,x
    cmp #17.w
    bcc CAT_out
    lda #CDO_WEAK.w
    bra CAT_launch
CAT_strong:
    stz.w CA_N,x
    lda FP+F_STIME,x
    cmp #23.w
    bcc CAT_out
    lda #CDO_STRONG.w
    bra CAT_launch
CAT_turn:
    lda FP+F_STIME,x
    cmp #16.w
    bcc CAT_out
    lda.w CA_DIR,x
    and #$0008.w
    beq +
    lda FP+F_FACING,x                     ; backwards: turn round
    eor #$FFFF.w
    inc a
    sta FP+F_FACING,x
+   lda.w CA_DIR,x
    and #$000F.w
    asl a
    tax
    lda.l ChoiDirTab,x
CAT_launch:
    jsr ChoiLaunch
    bra CAT_out

; X = fofs, Choi in a dart.
ChoiDartTick:
    .ACCU 16
    .INDEX 16
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq CDK_window
    lda.w CA_HIT,x
    bne CDK_window
    inc.w CA_HIT,x                        ; contact: open again for a while
    lda FP+F_STIME,x
    clc
    adc #12.w
    cmp.w CA_LIM,x
    bcc CDK_window
    sta.w CA_LIM,x
CDK_window:
    lda.w CA_N,x
    cmp #3.w
    bcs CDK_end
    lda.w CA_LIM,x
    cmp FP+F_STIME,x
    bcc CDK_end
    lda.w IB_BTN,x
    and #$00FF.w
    beq CDK_end
    lda.w IB_DIR,x
    and #$000F.w
    beq CDK_end                           ; no direction: nothing happens
    lda.w IB_AGE,x                        ; frames since the press, hitstop
    and #$00FF.w                          ;   included
    cmp #4.w
    bcc CDK_end
    lda.w CB_CLK                          ; pressed before this dart: no
    sec
    sbc.w IB_T,x
    and #$00FF.w
    cmp FP+F_STIME,x
    beq CDK_turn
    bcs CDK_end
CDK_turn:
    lda.w IB_DIR,x
    and #$000F.w
    sta.w CA_DIR,x
    inc.w CA_N,x
    sep #$20
    .ACCU 8
    stz.w IB_BTN,x                        ; the press is used
    rep #$20
    .ACCU 16
    lda #CA_TURN.w
    jsl MkCombat_EnterState
    rep #$30
    ldx fofs
    stz FP+F_VX,x
    stz FP+F_VY,x
    jmp ChoiFloat
CDK_end:
    lda FP+F_STATE,x                      ; the rising darts run out
    and #$00FF.w
    cmp #CA_UFWD.w
    beq CDK_ufwd
    cmp #CA_UP.w
    bne CDK_out
    lda FP+F_STIME,x
    cmp #15.w
    bcc CDK_out
    lda #$FB50.w                          ; -4.69
    bra CDK_drop
CDK_ufwd:
    lda FP+F_STIME,x
    cmp #19.w
    bcc CDK_out
    lda #$FEF3.w                          ; -1.05
CDK_drop:
    pha
    lda #CA_DROP.w
    jsl MkCombat_EnterState
    rep #$30
    ldx fofs
    lda #1.w
    sta.w AP_FL,x
    lda.w CA_FVX,x
    jsr ChoiPutVx
    pla
    jsr ChoiScale
    sta FP+F_VY,x
    lda #$0090.w                          ; 0.5625
    jsr ChoiScale
    sta.w AP_GRAV,x
CDK_out:
    rts

; HitOne, before the knockdown branch (tail of SaisyuRiseHitFar): a dart floors
; an airborne victim, never a standing one.  scr5 = HitDef flags.  Keeps X/Y,
; the other scratch words and P.
ChoiHitFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    ldx aofs
    jsr ChoiDart
    bcc CHF_out
    ldx vofs
    lda FP+F_Y,x
    beq CHF_out
    lda #1.w
    sta.w CA_OPEN,x
    ora scr5                              ; knockdown: ArcKnockdownFar gives
    sta scr5                              ;   it the arc of the CD
CHF_out:
    plx
    plp
    rtl

; DownedGateFar, victim falling in S_DOWN.  C = 1 when a dart or the Tatsumaki
; (107/108) may hit a body that a dart threw.  A16/X16, clobbers A and X.
ChoiJuggleFar:
    .ACCU 16
    .INDEX 16
    ldx vofs
    lda.w CA_OPEN,x
    beq CJG_no
    lda FP+F_HP,x
    beq CJG_no
    ldx aofs
    jsr ChoiDart
    bcs CJG_out
    lda FP+F_CHAR,x
    cmp #CharChoi.w
    bne CJG_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #107.w
    beq CJG_yes
    cmp #108.w
    beq CJG_yes
CJG_no:
    clc
CJG_out:
    rtl
CJG_yes:
    sec
    rtl
.ENDS
