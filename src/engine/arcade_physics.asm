; ============================================================================
; arcade_physics.asm -- KOF'98 movement and knockdown physics.
;
; Everything here was measured in the arcade ROM under MAME, reading the 16.16
; positions out of RAM frame by frame (tools/neogeo/physics_probe.lua,
; docs/FISICA_ARCADE_2026-12-23.md):
;
;  * walk, run, backdash, jump speed and gravity are per fighter; a hop is 3/4
;    of the jump speed, running or super jumps only add 50% of forward speed;
;  * on the frame a body starts to fall the arcade steps it twice;
;  * a launched body never bounces off the screen edge: it stops there and
;    falls straight down.  It bounces once, low, off the FLOOR.
;
; AP_GRAV is the gravity of the current arc (0 = the engine's own GRAV, which
; the scripted moves were authored for).  EnterState sets it; the hit code
; then refines the arc with the reaction's own speeds.
; Entry points are far; fofs = fighter unless noted.
; ============================================================================

; Bank 117 is never given to the character tables (_fixed_rom in
; tools/build_fight.py); JaQuoteCode uses its $8000.
.BASE $00
.BANK 117 SLOT 0
.ORGA $9000
.SECTION "ArcadePhysics" FORCE

.INCLUDE "engine/arcade_physics_tab.inc"

; A16 = APF_* -> A16 = the fighter's value in the scale in use.  Keeps X/Y.
ArcFieldFar:
    .ACCU 16
    .INDEX 16
    phx
    phy
    tax
    lda cptr                              ; callers may hold it
    pha
    lda cptr+1
    pha
    phx
    ldx fofs
    lda FP+F_CHAR,x
    sta cptr
    sep #$20
    .ACCU 8
    lda tblbank
    sta cptr+2
    rep #$20
    .ACCU 16
    pla
    ldy #CH_WALKF.w
    clc
    adc [cptr],y                          ; row of this fighter
    tax
    lda.w FSC_ON
    and #$00FF.w
    beq +
    txa
    clc
    adc #APF_COL.w
    tax
+   pla
    sta cptr+1
    pla
    sta cptr
    lda.l ArcTab,x
    ply
    plx
    rtl

; -> A16 = byte offset of the row of fofs' fighter (52 bytes a fighter).
; Keeps X/Y.
ArcRowFar:
    .ACCU 16
    .INDEX 16
    phx
    phy
    lda cptr
    pha
    lda cptr+1
    pha
    ldx fofs
    lda FP+F_CHAR,x
    sta cptr
    sep #$20
    .ACCU 8
    lda tblbank
    sta cptr+2
    rep #$20
    .ACCU 16
    ldy #CH_WALKF.w
    lda [cptr],y
    tax
    pla
    sta cptr+1
    pla
    sta cptr
    txa
    ply
    plx
    rtl

; A16 = APC_* -> A16 = shared reaction value in the scale in use.  Keeps X/Y.
ArcComFar:
    .ACCU 16
    phx
    tax
    lda.w FSC_ON
    and #$00FF.w
    beq +
    txa
    clc
    adc #APC_COL.w
    tax
+   lda.l ArcCommon,x
    plx
    rtl

; A16 signed x AP_M/256 (AP_M is consumed).  Keeps X/Y.
ArcMul:
    .ACCU 16
    phy
    sta.w AP_T1
    ora #$0000.w
    bpl +
    eor #$FFFF.w
    inc a
+   sta.w AP_T2
    lda #0.w
    ldy #8.w
-   lsr.w AP_M
    bcc +
    clc
    adc.w AP_T2
+   lsr a
    dey
    bne -
    ply
    bit.w AP_T1
    bpl +
    eor #$FFFF.w
    inc a
+   rts

ArcMulFar:
    jsr ArcMul
    rtl

; EnterState, right after F_STATE is written (tail-calls the hook that lived
; there).  Keeps A/X/Y/P.
ArcEnterFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    ldx fofs
    stz.w AP_DEC,x
    stz.w AP_APX,x
    stz.w AP_FL,x
    stz.w AP_BNC,x
    stz.w AP_CNT,x
    stz.w AP_STEP,x
    stz.w AP_FEET,x
    stz.w AP_WALL,x
    stz.w AP_FALL,x
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq AE_hit
    cmp #S_DOWN.w
    beq AE_hit
    cmp #S_VTHROW.w
    beq AE_throw
    stz.w AP_AIR,x
    cmp #S_JUMP.w
    beq AE_jump
    cmp #S_JUMPF.w
    beq AE_jump
    cmp #S_JUMPB.w
    beq AE_jump
    cmp #S_AGUARD.w
    beq AE_jump
    cmp #S_APUNCH.w
    bcc AE_own
    cmp #(S_ASKICK+1).w
    bcc AE_jump
AE_own:
    stz.w AP_GRAV,x
    bra AE_out
AE_jump:
    lda #APF_JG.w
    jsl ArcFieldFar
    sta.w AP_GRAV,x
    bra AE_out
AE_throw:
    lda #1.w                              ; thrown arcs have no double step
    sta.w AP_FL,x
AE_hit:
    lda #APC_CDG.w
    jsl ArcComFar
    sta.w AP_GRAV,x
    sta.w AP_BG,x
    lda #APC_BNV.w
    jsl ArcComFar
    sta.w AP_BVY,x
AE_out:
    plx
    pla
    plp
    jml ArcScriptEnterFar                 ; ...and the arcade move script

; One tick of an arcade arc: move by the current speed, then add gravity.
; Out: A16 = horizontal displacement for AddXClamped, X = fofs.
ArcStepFar:
    .ACCU 16
    .INDEX 16
    ldx fofs
    jsl WallPushFar                       ; launched off the wall: first tick
    stz.w AP_DX
ASF_step:
    lda.w AP_DX
    clc
    adc FP+F_VX,x
    sta.w AP_DX
    ; F_Y is an unsigned 8.8 height, F_VY a signed screen speed (+ = down).
    lda FP+F_VY,x
    sta.w AP_OLD
    bmi ASF_rise
    lda FP+F_Y,x
    sec
    sbc.w AP_OLD
    bcs ASF_cap
    lda #0.w
    bra ASF_store
ASF_rise:
    eor #$FFFF.w
    inc a
    clc
    adc FP+F_Y,x
ASF_cap:
    cmp #(MAX_LAUNCH_Y<<8).w
    bcc ASF_store
    lda #(MAX_LAUNCH_Y<<8).w
ASF_store:
    sta FP+F_Y,x
    lda.w AP_BNC,x
    bne +
    inc a                                 ; the landing will bounce
    sta.w AP_AIR,x
+   lda.w AP_FL,x
    and #$0002.w
    bne ASF_sweep
ASF_grav:
    lda.w AP_OLD
    clc
    adc.w AP_GRAV,x
ASF_newvy:
    sta FP+F_VY,x
    lda.w AP_FL,x
    lsr a
    bcs ASF_decay
    lda.w AP_OLD                          ; rising (or level) before...
    beq +
    bpl ASF_decay
+   lda FP+F_VY,x                         ; ...and falling now: the apex
    beq ASF_decay
    bmi ASF_decay
    stz.w AP_DEC,x
    lda.w AP_APX,x
    beq ASF_step
    sta.w AP_M
    lda FP+F_VX,x
    jsr ArcMul
    sta FP+F_VX,x
    bra ASF_step                          ; same frame, second step
ASF_decay:
    lda.w AP_DEC,x
    beq ASF_out
    dec.w AP_DECN,x
    bmi ASF_nodec
    sta.w AP_M
    lda FP+F_VX,x
    jsr ArcMul
    sta FP+F_VX,x
ASF_out:
    lda.w AP_DX
    rtl
ASF_nodec:
    stz.w AP_DEC,x
    bra ASF_out
ASF_sweep:
    lda.w AP_STEP,x
    inc a
    inc a
    cmp #APS_COL.w
    bcs ASF_grav                          ; table done: plain gravity
    sta.w AP_STEP,x
    phx
    pha
    lda.w FSC_ON
    and #$00FF.w
    beq +
    pla
    clc
    adc #APS_COL.w
    bra ++
+   pla
++  tax
    lda.l ArcSweepVy,x
    plx
    bra ASF_newvy

; Takeoff.  A16 = APF_JV / APF_HV.  The takeoff tick already shows the first
; airborne frame.
ArcJumpFar:
    .ACCU 16
    ldx fofs
    jsl ArcFieldFar
    sta FP+F_Y,x
    sta.w AP_T1
    lda #APF_JG.w
    jsl ArcFieldFar
    sec
    sbc.w AP_T1
    sta FP+F_VY,x                         ; -(v0 - g)
    rtl

; StBackD.  Carry set = the backdash is over.
ArcBackDashFar:
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_Y,x
    bne ABD_go
    lda.w AP_STEP,x
    bne ABD_landed
    lda FP+F_STIME,x
    cmp #4.w                              ; 3 frames of preparation
    bcs +
    stz FP+F_VX,x
    clc
    rtl
+   inc.w AP_STEP,x
    lda #APF_BDG.w
    jsl ArcFieldFar
    sta.w AP_GRAV,x
    lda #APF_BDV.w
    jsl ArcFieldFar
    eor #$FFFF.w
    inc a
    sta FP+F_VY,x
    lda #APF_BDMUL.w
    jsl ArcFieldFar
    sta.w AP_DEC,x
    lda #$00FF.w
    sta.w AP_DECN,x
    lda #1.w
    sta.w AP_FL,x                         ; no double step
    lda #APF_BDX.w
    jsl ArcFieldFar
    bit FP+F_FACING,x
    bmi +
    eor #$FFFF.w
    inc a
+   sta FP+F_VX,x
ABD_go:
    clc
    rtl
ABD_landed:
    stz FP+F_VX,x
    stz FP+F_VY,x
    inc.w AP_STEP,x
    lda.w AP_STEP,x
    cmp #5.w                              ; 3 frames of landing
    rtl

; ---- reactions -------------------------------------------------------------

; X = victim -> AP_SGN = $FFFF when the push goes left.
ArcSign:
    .ACCU 16
    lda FP+F_VX,x
    beq +
    bmi AS_left
    bra AS_right
+   txa                                   ; no speed yet: away from the foe
    eor #FP2OFS.w
    tay
    lda FP+F_X,x
    cmp FP+F_X,y
    beq AS_face
    bcc AS_left
AS_right:
    stz.w AP_SGN
    rts
AS_face:
    lda FP+F_FACING,x
    bmi AS_right                          ; knocked away from where it looks
AS_left:
    lda #$FFFF.w
    sta.w AP_SGN
    rts

; X = victim, A16 = APC_* of a speed -> F_VX, away from the attacker.
ArcPutVx:
    jsl ArcComFar
    bit.w AP_SGN
    bpl +
    eor #$FFFF.w
    inc a
+   sta FP+F_VX,x
    rts

; X = victim, A16 = APC_* of a speed -> F_VY, upwards.
ArcPutVy:
    jsl ArcComFar
    eor #$FFFF.w
    inc a
    sta FP+F_VY,x
    rts

; Knockdown of the CD and of every other normal that floors.
ArcSetCd:
    lda #APC_CDX.w
    jsr ArcPutVx
    lda #208.w                            ; vx x13/16, five times...
    sta.w AP_DEC,x
    sta.w AP_APX,x                        ; ...and once more at the apex
    lda #5.w
    sta.w AP_DECN,x
    lda #APC_CDV.w
    bra ArcPutVy

ArcSetSweep:
    lda #APC_SWX.w
    jsr ArcPutVx
    lda #2.w
    sta.w AP_FL,x                         ; rises along ArcSweepVy
    stz.w AP_STEP,x
    lda #APC_SWG.w
    jsl ArcComFar
    sta.w AP_GRAV,x
    sta.w AP_BG,x
    lda #APC_SBV.w
    jsl ArcComFar
    sta.w AP_BVY,x
    lda #APC_SWV.w
    bra ArcPutVy

; A16 = attacker state -> C = 1 for a normal or the ground CD.
ArcIsNormal:
    cmp #67.w
    beq AIN_yes
    cmp #S_PUNCH.w
    bcc AIN_no
    cmp #(S_SKICK+1).w
    bcc AIN_yes
    cmp #S_CPUNCH.w
    bcc AIN_no
    cmp #(S_ASKICK+1).w
    bcs AIN_no
AIN_yes:
    sec
    rts
AIN_no:
    clc
    rts

; X = victim: a scripted launch is authored for the arcade's 1:1 pixels and
; 0.5 gravity; under the SNES scale it shrinks with the fighters.
ArcScaleVyFar:
    .ACCU 16
    lda.w FSC_ON
    and #$00FF.w
    beq +
    lda FP+F_VY,x
    beq +
    lda #224.w
    sta.w AP_M
    lda FP+F_VY,x
    jsr ArcMul
    sta FP+F_VY,x
+   rtl

; HitOne, knockdown branch: the victim just entered S_DOWN with the HitDef's
; own speeds.  scr5 = HitDef flags.  Out: A = lie-down ticks.
ArcKnockdownFar:
    jsl WallPushHitFar
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    ldx aofs
    jsr ChoiDart                          ; (choi_air.asm) thrown like by a CD
    bcs AKD_dart
    lda FP+F_STATE,x
    and #$00FF.w
    pha
    jsr ArcIsNormal
    pla
    ldx vofs
    bcc AKD_script
    pha
    jsr ArcSign
    pla
    cmp #S_CSKICK.w
    beq AKD_sweep
    lda scr5
    and #$0800.w                          ; ground.type = Trip
    bne AKD_sweep
AKD_cd:
    jsr ArcSetCd
    bra AKD_out
AKD_dart:
    ldx vofs
    jsr ArcSign
    bra AKD_cd
AKD_sweep:
    jsr ArcSetSweep
    bra AKD_out
AKD_script:
    jsl ArcScaleVyFar
AKD_out:
    ply
    plx
    plp
    jml IoriLieDownFar

; HitOne, hitstun branch (after the brake): a normal that catches an airborne
; victim flips it back onto its feet.
ArcAirHitFar:
    jsl SlideBrakeFar
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    ldx vofs
    lda FP+F_LOCK,x
    and #$0080.w
    bne AAH_out                           ; held by a super: pinned
    ldy aofs
    lda FP+F_STATE,y
    and #$00FF.w
    jsr ArcIsNormal
    bcc AAH_script
    lda FP+F_Y,x
    beq AAH_script
    jsr ArcSign
    lda #APC_ARX.w
    jsr ArcPutVx
    lda #250.w                            ; vx x250/256 while it rises
    sta.w AP_DEC,x
    sta.w AP_APX,x
    lda #99.w
    sta.w AP_DECN,x
    lda #APC_ARG.w
    jsl ArcComFar
    sta.w AP_GRAV,x
    lda #APC_ARV.w
    jsr ArcPutVy
    stz FP+F_SLIDE,x                      ; ballistic: no slide window
    lda #$00FF.w
    sta FP+F_HTIMER,x                     ; no control before the floor
    lda FP+F_JUGOPEN,x                    ; a fall opened by a counter CD
    and #$00FF.w                          ;   still ends on the floor
    bne AAH_out
    inc.w AP_FEET,x
    bra AAH_out
AAH_script:
    jsl ArcScaleVyFar
AAH_out:
    ply
    plx
    plp
    rtl

; StHit, touchdown while falling (fofs = victim).
ArcLandFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda.w AP_FEET,x
    bne +
    plp
    jml ProjLandDownFar
+   lda #S_LAND.w
    jsl MkCombat_EnterState
    plp
    rtl

; KO (fofs = victim, already in S_DOWN).  A light hit drops the body almost
; in place, anything else throws it like a CD.
ArcKoFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phy
    ldx fofs
    jsr ArcSign
    jsr ArcSetCd
    txa
    eor #FP2OFS.w
    tay
    lda FP+F_STATE,y
    and #$00FF.w
    cmp #S_PUNCH.w
    beq AKO_light
    cmp #S_KICK.w
    beq AKO_light
    cmp #S_CPUNCH.w
    beq AKO_light
    cmp #S_CKICK.w
    beq AKO_light
    cmp #S_APUNCH.w
    beq AKO_light
    cmp #S_AKICK.w
    bne AKO_out
AKO_light:
    stz.w AP_DEC,x
    stz.w AP_APX,x
    lda #APC_KOX.w
    jsr ArcPutVx
AKO_out:
    ply
    plp
    rtl

; StDown with the body on the floor.  An airborne arrival stops dead, waits
; 3 ticks and bounces once; the bounce ends on the spot.  Leaves F_VY = 0
; except on the tick the bounce starts.  X = fofs in and out.
ArcFloorFar:
    .ACCU 16
    .INDEX 16
    lda FP+F_PUSHFRIC,x
    and #$00FF.w
    bne AFL_slide                         ; knocked down without leaving it
    lda.w AP_BNC,x
    bne AFL_end
    lda.w AP_CNT,x
    bne AFL_wait
    lda.w AP_AIR,x
    beq AFL_slide
    stz.w AP_AIR,x
    lda FP+F_VX,x
    sta.w AP_BVX,x
    lda #3.w
    sta.w AP_CNT,x
AFL_stop:
    stz FP+F_VX,x
    stz FP+F_VY,x
    rtl
AFL_wait:
    dec.w AP_CNT,x
    bne AFL_stop
    inc.w AP_BNC,x
    lda #1.w
    sta.w AP_FL,x                         ; no double step
    stz.w AP_DEC,x
    stz.w AP_APX,x
    lda.w AP_BG,x
    sta.w AP_GRAV,x
    lda.w AP_BVX,x
    sta FP+F_VX,x
    lda.w AP_BVY,x
    eor #$FFFF.w
    inc a
    sta FP+F_VY,x
    lda FP+F_HTIMER,x                     ; the bounce is part of the lie
    sec
    sbc #10.w
    bcc +
    beq +
    sta FP+F_HTIMER,x
+   rtl
AFL_end:
    stz.w AP_BNC,x
    bra AFL_stop
AFL_slide:
    jsl DownSlideFar
    ldx fofs
    stz FP+F_VY,x
    rtl

.ENDS
