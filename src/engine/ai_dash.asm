; ============================================================================
; ai_dash.asm -- CPU dash offence.
;
;  * dash strike: run in, let go in normal range and press a normal; the
;    hit-confirm (AI_ComboCheck) then routes it into a special or super.
;  * dash jump: run in, tap UP (hyper hop at run speed), press a strong air
;    normal once the fall brings the CPU level with the foe, and link a ground
;    normal on landing when the voadora touched (hit or guard).
;
; The CPU enters S_RUNF directly: the command scanner ignores CPU pads
; (CmdTryGo), so a synthetic F,F never ran.  The plan lives in the per-side
; AI_JUMP bits (AI_J_*) and its clock in AI_AIRT.
;
; Same CPU bank as the Fight section, which has no room left: near jsr works.
; tools/build_fight.py ends the packable part of bank 50 at $6C00 and
; TeamOrderNear starts at $7040.
; ============================================================================
.DEFINE AID_MIN     88                  ; px: closer than this the CPU walks
.DEFINE AID_STRIKE  65                  ; px: let go of the run below this; the
                                        ;   run-out covers the last 14
                                        ; px, + the length of the CPU's own
                                        ;   running hop (APF_TRAVEL):
.DEFINE AID_JMIN    21                  ; gap that allows a dash jump plan
.DEFINE AID_JFAR    44                  ; take off below this...
.DEFINE AID_JNEAR   3                   ; ...but not (minus) here: flies over
.DEFINE AID_TICKS   45                  ; longest run before giving up
.DEFINE AID_RUNIN   3                   ; ticks of run shown before a jump
.DEFINE AID_LEVELY  57                  ; px: falling below this = foe's level
.DEFINE AID_OVER    45                  ; px: already on top of the foe
.DEFINE AID_LINK    72                  ; px: reach of the follow-up normal

.IFDEF PVSNESLIB
.BANK 50 SLOT 0
.ELSE
.BANK 70 SLOT 0
.ENDIF
.ORGA $6C00
.SECTION "AiDashLow" FORCE

; Chance (of 256) that a decision taken outside AID_MIN dashes instead of
; walking, by level.  A walk lasts 20 frames, so the roll repeats quickly.
AIDashScale:
    .db 0,40,64,96,128,152,176,200,224,240

; From the decision tree, foe grounded and out of normal range.  Carry set =
; the CPU is running now.
AI_TryDash:
    sep #$20
    .ACCU 8
    lda AI_DIST
    cmp #AID_MIN.b
    bcc ATD_no
    cmp AI_ZLO                          ; zoners keep their authored distance
    bcc ATD_no
    lda AI_OPPY                         ; airborne foe: leave the ground free
    ora AI_OPPDOWN                      ;   for an anti-air
    bne ATD_no
    lda AI_LVL
    rep #$20
    .ACCU 16
    and #$00FF.w
    cmp #10.w
    bcc +
    lda #9.w
+   tax
    sep #$20
    .ACCU 8
    lda.l AIDashScale,x
    sta AI_TMP
    jsr AI_Rand
    cmp AI_TMP
    bcc ATD_go
ATD_no:
    clc
    rts
ATD_go:
    inc.w AI_DBG_DASH
    rep #$20
    .ACCU 16
    ldx fofs
    lda #S_RUNF.w
    jsr EnterState
    jsr AI_SideX                        ; A8, X = side
    .ACCU 8
    stz AI_TIMER1,x                     ; the run owns the pad now
    stz AI_HOLD1,x
    lda #AID_TICKS.b
    sta AI_AIRT,x
    lda #AI_J_DASH.b
    sta AI_JUMP,x
    jsr AID_Travel
    clc
    adc #AID_JMIN.b
    sta AI_TMP
    lda AI_DIST
    cmp AI_TMP
    bcc ATD_run
    lda AI_JUMPCD,x
    bne ATD_run
    jsr AI_Rand                         ; half of the long dashes jump (high
    bpl ATD_run                         ;   bit: the low one just alternates)
    lda #AI_J_DJMP.b
    sta AI_JUMP,x
ATD_run:
    jsr AI_DirFwd                       ; StRun stops without forward held
    sec
    rts

; A8 = px covered by this fighter's running hop.  Keeps X.
AID_Travel:
    rep #$20
    .ACCU 16
    lda #APF_TRAVEL.w
    jsl ArcFieldFar
    sep #$20
    .ACCU 8
    rts

; Every tick of S_RUNF.  AI_smart already cleared the pad, so returning
; without a direction ends the run.
AI_DashRun:
    jsr AI_Perceive
    jsr AI_GuardRead                    ; the usual level-scaled guard read
    .ACCU 8
    bcs ADR_drop                        ;   (pad holds back: the run stops)
    lda AI_OPPY
    ora AI_OPPDOWN
    bne ADR_drop
    jsr AI_ProjThreat                   ; shot ahead: stop and think
    .ACCU 8
    bcs ADR_drop
    jsr AI_SideX
    lda AI_AIRT,x
    beq ADR_drop                        ; never got there
    dec a
    sta AI_AIRT,x
    lda AI_JUMP,x
    and #AI_J_DJMP.b
    beq ADR_strike
    jsr AID_Travel
    clc
    adc #AID_JFAR.b
    sta AI_TMP
    lda AI_DIST
    cmp AI_TMP
    bcs ADR_go
    adc #(AID_JFAR+AID_JNEAR).b         ; carry clear: gap >= travel-JNEAR?
    bcs +
    cmp AI_TMP
    bcc ADR_tostrike                    ; the foe came closer meanwhile
+   lda AI_AIRT,x
    cmp #(AID_TICKS-AID_RUNIN).b
    bcs ADR_go
    lda #(AI_J_FWD|AI_J_HOP).b
    sta AI_JUMP,x
    lda #40.b
    sta AI_JUMPCD,x
    inc.w AI_DBG_JUMP
    jsr AI_DirFwd                       ; X = fofs
    lda FP+F_JOY+1,x
    ora #$08.b                          ; UP, for this tick only
    sta FP+F_JOY+1,x
    rts
ADR_tostrike:
    lda #AI_J_DASH.b
    sta AI_JUMP,x
ADR_strike:
    lda AI_JUMP,x
    and #AI_J_DASH.b
    beq ADR_drop                        ; running without a plan
    lda AI_DIST
    cmp #AID_STRIKE.b
    bcs ADR_go
    lda #(AI_J_DASH|AI_J_FOLLOW).b      ; in range: stop, strike next tick
    sta AI_JUMP,x
    rts
ADR_go:
    jmp AI_DirFwd
ADR_drop:
    jsr AI_SideX
    stz AI_JUMP,x
    rts

; Airborne out of a dash jump: wait for the fall to reach the foe's height,
; or for the CPU to be right on top of it, then press a strong air normal.
AI_DashAir:
    jsr AI_Perceive
    sep #$20
    .ACCU 8
    ldx fofs
    lda FP+F_VY+1,x
    bmi ADA_ret                         ; still rising
    lda FP+F_Y+1,x                      ; height in px
    cmp #AID_LEVELY.b
    bcc ADA_press
    lda AI_DIST
    cmp #AID_OVER.b
    bcs ADA_ret
ADA_press:
    jsr AI_SideX
    lda #AI_J_LAND.b                    ; thrown: look for the link on landing
    sta AI_JUMP,x
    stz AI_AIRT,x
    inc.w AI_DBG_AIR
    ldx fofs
    jsr AI_Rand
    bpl ADA_punch
    lda #$80.b                          ; strong kick (A)
    sta FP+F_JOY+1,x
    sta FP+F_JOYPR+1,x
    rts
ADA_punch:
    lda #$80.b                          ; strong punch (X)
    sta FP+F_JOY,x
    sta FP+F_JOYPR,x
ADA_ret:
    rts

; S_LAND: keep the link of a dash jump alive through the recovery, drop any
; other jump plan.
AI_DashLand:
    jsr AI_SideX
    .ACCU 8
    lda AI_JUMP,x
    and #(AI_J_LAND|AI_J_FOLLOW).b
    beq +
    lda #AI_J_FOLLOW.b
+   sta AI_JUMP,x
    stz AI_AIRT,x
    rts

; First neutral tick after a dash or a dash jump.  Spends the plan and
; presses the normal: always out of a run, only on contact out of a jump.
; Carry set = pressed.
AI_FollowUp:
    jsr AI_SideX
    .ACCU 8
    lda AI_JUMP,x
    beq AFU_no
    stz AI_JUMP,x
    sta AI_TMP
    and #AI_J_FOLLOW.b
    beq AFU_no
    lda AI_OPPDOWN                      ; never hit a downed foe; an attacking
    ora AI_OPPATT                       ;   one goes to the guard read
    bne AFU_no
    lda AI_DIST
    cmp #AID_LINK.b
    bcs AFU_no
    lda AI_TMP
    and #AI_J_DASH.b
    bne AFU_go
    lda AI_OPPHIT
    ora AI_OPPGRD
    beq AFU_no
AFU_go:
    inc.w AI_DBG_FOLLOW
    jsr AI_DoNormal
    sec
    rts
AFU_no:
    clc
    rts
.ENDS
