; Normal special/super cancel gate (called with JSR from the Fight bank).
; Lives beside CancelTab in bank 50's low half, which shares the Fight
; code's CPU bank ($F2), so the call stays a near JSR.
; A(16) = 1 when the current normal may cancel into a special or super;
; X = fofs on exit.  The descriptor's CH_CANCELROW word points at a 22-byte
; row covering every normal sid (5..26).  Each byte is the animation element
; where the first third of that normal has elapsed, so the window opens on
; contact for any normal -- light or strong -- once the move is a third in.
CancelGate:
    rep #$30
    .ACCU 16
    .INDEX 16                          ; generated tables may leave WLA in X=8
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_HITDONE,x
    bne CG_contact
    ; A close normal's second-contact re-arm clears F_HITDONE 4 ticks
    ; after the hit; the F_NORMHIT latch still records that the move
    ; connected, so the cancel window must survive the clear.
    lda FP+F_NORMHIT,x
    beq CG_no8
CG_contact:
    jsl CancelCloseOnlyFar                 ; C5: far 5D does not cancel
    bcs CG_no8
    lda FP+F_STATE,x
    sec
    sbc #S_PUNCH.b                    ; normal sids are 5..26
    cmp #(S_ASKICK-S_PUNCH+1).b
    bcs CG_no8                        ; specials go through SpecialCancelGate
    sta ct_off                        ; row index = sid - 5
    rep #$20
    .ACCU 16
    ldy #CH_CANCELROW.w
    ldx #boxp
    jsr CharPtr                       ; boxp -> descriptor row pointer
    sep #$20
    .ACCU 8
    lda #:CancelTab.b                 ; rows live in the CancelData bank, not
    sta boxp+2                        ;   in the character's table bank
    rep #$20
    .ACCU 16
    lda ct_off
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    ldx fofs
    lda [boxp],y                      ; first cancelable anim element
    cmp FP+F_FRAME,x
    beq CG_yes8                       ; frame >= open: window is open
    bcc CG_yes8
CG_no8:
    rep #$20
    .ACCU 16
    lda #0
    rts
CG_yes8:
    rep #$20
    .ACCU 16
    lda #1
    rts

; A connected normal canceled into a projectile must keep the victim in
; hitstun long enough for the shot to travel.  ProjTab row (6B) bit0 at
; offset +5 marks a state that launches a projectile; extend the victim's
; hitstun to at least PROJ_COMBO_STUN ticks in that case.  Called from the
; human hit-cancel path and the CPU combo check, with ct_tmp = target sid
; and fofs = attacker.
.DEFINE PROJ_COMBO_STUN 64
ProjComboStun:
    rep #$20
    .ACCU 16
    ldy #CH_PROJTAB.w
    ldx #sptr
    jsr CharPtr                       ; sptr -> this fighter's ProjTab
    lda ct_tmp
    and #$00FF.w
    sta scr2
    asl a
    clc
    adc scr2
    asl a                             ; sid * 6-byte row
    clc
    adc #5                            ; +5 = guard | present<<8
    tay
    sep #$20
    .ACCU 8
    lda [sptr],y
    and #$01.b                        ; bit0 = projectile exists
    beq PCS_out
    rep #$20
    .ACCU 16
    lda fofs                          ; attacker offset -> victim offset
    and #$00FF.w
    eor #FP2OFS.w
    tax
    lda FP+F_HTIMER,x
    cmp #PROJ_COMBO_STUN.w
    bcs PCS_out
    lda #PROJ_COMBO_STUN.w
    sta FP+F_HTIMER,x
PCS_out:
    rep #$20
    .ACCU 16
    rts

; ProjHit entry gate for the sequential super projectile.  X = spark slot;
; carry set = ready to test a contact, clear = still cooling down (the
; cooldown is decremented here).  A returns 8-bit.
ProjCooldownReady:
    sep #$20
    .ACCU 8
    cpx #SPK_SIZE
    bcs PCD_slot1
    lda.w RT_PROJCD
    beq PCD_ready
    dec a
    sta.w RT_PROJCD
    clc
    rts
PCD_slot1:
    lda.w RT_PROJCD+1
    beq PCD_ready
    dec a
    sta.w RT_PROJCD+1
    clc
    rts
PCD_ready:
    sec
    rts

; Sequential super-projectile tail.  Called from ProjHit with X = spark
; slot and Y = victim after damage and ComboBump.  Carry set = keep the shot
; alive for another contact; carry clear = consume it (normal shot or the
; fifth/last contact, which knocks the victim down).
ProjMultiTail:
    sep #$20
    .ACCU 8
    cpx #SPK_SIZE
    bcs PMT_slot1
    lda.w RT_PROJHITS
    beq PMT_no
    dec a
    sta.w RT_PROJHITS
    beq PMT_last
    lda.w RT_PROJSTORM                  ; Marokare storm: 3-tick cooldown so
    beq PMT_cd0                         ;   the 25/50 contacts fit the TTL
    lda #3
    bra PMT_cd0st
PMT_cd0:
    lda #4
PMT_cd0st:
    sta.w RT_PROJCD
    sec
    rts
PMT_slot1:
    lda.w RT_PROJHITS+1
    beq PMT_no
    dec a
    sta.w RT_PROJHITS+1
    beq PMT_last
    lda.w RT_PROJSTORM+1
    beq PMT_cd1
    lda #3
    bra PMT_cd1st
PMT_cd1:
    lda #4
PMT_cd1st:
    sta.w RT_PROJCD+1
    sec
    rts
PMT_last:
    rep #$20
    .ACCU 16
    phy                                 ; save victim offset (Y) on stack; EnterState clobbers DP
    lda #S_DOWN.w
    phx
    jsr EnterState
    plx                                 ; restore spark slot
    ply                                 ; restore victim offset to Y
    ; A stationary tall pillar (Terry's Power Geyser / Geese's Raging
    ; Storm) must not launch the victim sideways on the final contact:
    ; that slid them to the wall and panned the camera onto the stage edge.
    lda.w SPARKS+SPK_GRD,x
    and #$0001.w                        ; A is 16-bit here: an 8-bit `#$01.b`
    beq +                               ;   immediate swallowed the BEQ opcode
                                        ;   and ran the rest as garbage (BRK)
    lda #0
    bra ++
+   ; SPK_VX is zeroed by ProjPinIfMultiFar once the shot latches onto the
    ; victim.  The firing facing was saved to RT_PROJFACING at first contact
    ; (SPK_ATTR bit4) so PMT_last can use it after the spark slot is recycled.
    lda.w RT_PROJFACING,x
    beq +
    lda #$FC00.w
    bra ++
+   lda #$0400.w
++  sta scr5
    phx                                 ; keep the slot for PH_fx
    tyx                                 ; victim offset from Y to X (TXY wrote
                                        ;   the launch into FP+slot: the
                                        ;   caster flew across the stage and
                                        ;   the victim was never launched)
    lda #LIEDOWN.w
    sta FP+F_HTIMER,x
    lda #KOVY.w
    sta FP+F_VY,x
    lda scr5
    sta FP+F_VX,x
    plx
    sep #$20
    .ACCU 8
    clc
    rts
PMT_no:
    clc
    rts

; Ken's/Sakura's Shoryuken (Ken sids 52/53, Sakura sids 48/49): the source
; first contact carries a knockdown flag, so HitOne reaches HO_kdown.  Add
; the four remaining hits and keep the victim down, making the move a
; guaranteed five-hit knockdown.  aofs = attacker, vofs = victim.
MeleeShoryuBurst:
    rep #$20
    .ACCU 16
    ldx aofs
    lda FP+F_CHAR,x
    cmp #CharKen
    beq MSB_ken
    cmp #CharSakura
    beq MSB_sakura
    cmp #CharSakuraclassic                ; classic outfit, same moves
    beq MSB_sakura
    rts
MSB_ken:
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #52.w
    beq MSB_ok
    cmp #53.w
    beq MSB_ok
    rts
MSB_sakura:
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #48.w
    beq MSB_ok
    cmp #49.w
    beq MSB_ok
    rts
MSB_ok:
    ldx aofs
    lda FP+F_STATE,x
    and #$00FF.w
    asl a
    sta scr2
    ldy #CH_DAMAGE.w
    ldx #sptr
    jsr CharPtr
    ldy scr2
    lda [sptr],y
    asl a
    asl a                              ; four remaining contacts
    sta scr4
    ldx vofs
    lda FP+F_HP,x
    sec
    sbc scr4
    bpl +
    lda #0
+   sta FP+F_HP,x
    jsr ComboBump
    jsr ComboBump
    jsr ComboBump
    jsr ComboBump
    lda vofs
    sta fofs
    stz fofs+1
    lda #S_DOWN.w
    jsr EnterState
    ldx fofs
    lda #LIEDOWN.w
    sta FP+F_HTIMER,x
    lda #KOVY.w
    sta FP+F_VY,x
    ldx aofs
    lda FP+F_FACING,x
    bmi +
    lda #$0400.w
    bra ++
+   lda #$FC00.w
++  ldx fofs
    sta FP+F_VX,x
    rep #$20
    .ACCU 16
    rts

; A(16) = side (0 = P1, 1 = P2).  Stop that side's in-flight stream and
; mark its queued records as cancelled; the other side's voice and queue
; records are left alone.
VoiceDropSide:
    phb
    rep #$30
    .ACCU 16
    pha                                ; save target side across DB switch
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    and #$00FF.w
    sta scr0
    lda.w VQ_CUR_SIDE
    and #$00FF.w
    cmp scr0
    bne VDS_filter
    lda.l $00015A
    and #$00FF.w
    beq VDS_filter
    sep #$20
    .ACCU 8
    lda #0
    sta.l $000158
    sta.l $00015A
    rep #$20
    .ACCU 16
    stz.w VQ_BUSY
    stz.w VQ_POS
    stz.w VQ_COUNT
    stz.w VQ_TOTAL
VDS_filter:
    lda.w VQ_HEAD
    sta scr4
VDS_loop:
    lda scr4
    cmp.w VQ_TAIL
    beq VDS_done
    tay
    lda.w VQ_DATA+2,y
    xba
    and #$00FF.w
    cmp scr0
    bne VDS_next
    sep #$20
    .ACCU 8
    lda #$FF
    sta.w VQ_DATA+2,y                  ; low byte = voice index: cancel it
    rep #$20
    .ACCU 16
VDS_next:
    lda scr4
    clc
    adc #4.w
    and #$003F.w
    sta scr4
    bra VDS_loop
VDS_done:
    sep #$20
    .ACCU 8
    plb
    rts

; Pad-controlled side move start/cancel: drop that side's old move voice
; before the new state can enqueue its own.  CPU-driven sides keep their
; voices, so P2 remains untouched when it is the CPU and becomes eligible
; when a pad drives it.
VoiceDropHuman:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #5.w
    bcc VDP_out
    cmp #27.w
    bcc VDP_go
    cmp #48.w
    bcc VDP_out
    cmp #90.w
    bcs VDP_out
VDP_go:
    sep #$20
    .ACCU 8
    lda fofs
    bne VDP_p2
    lda cpu1
    bne VDP_out
    lda #0
    bra VDP_call
VDP_p2:
    lda cpu2
    bne VDP_out
    lda #1
VDP_call:
    rep #$20
    .ACCU 16
    and #$00FF.w
    jsr VoiceDropSide
VDP_out:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    pla
    plp
    rts

; ProjPinIfMultiFar moved to fight.asm's bank-126 tail: the CancelData
; window in bank 50 had no room for the extra stationary-shot guard.

; Global hitstop normally skips TickFighter, which also skips PushHist.  A
; player who inputs the cancel motion while the hit is frozen used to lose
; the command entirely.  Keep the ring current for human sides only; the AI
; keeps its synthetic pad untouched and will enter its follow-up directly.
PauseInputBuffer:
    sep #$20
    .ACCU 8
    lda cpu1
    bne +
    ldx #0
    stx fofs
    jsr PushHist
    jsl LightChainBufferFar
+   lda cpu2
    bne +
    ldx #FP2OFS
    stx fofs
    jsr PushHist
    jsl LightChainBufferFar
+   rep #$20
    .ACCU 16
    rts

; Close-range normal: punch or kick, weak or strong, with a stronger bias
; when the foe is already inside the pushbox.  Kept beside CancelGate to
; leave room in the 32 KiB Fight bank.
AI_DoNormal:
    rep #$20
    .ACCU 16
    ldx fofs
    stz FP+F_JOY,x
    stz FP+F_JOYPR,x
    sep #$20
    .ACCU 8
    jsr AI_Rand
    and #$03
    sta AI_TMP
    lda AI_DIST
    cmp #40
    bcs +
    lda AI_TMP
    ora #$02
    sta AI_TMP
+   lda AI_TMP
    and #$01
    beq AI_normal_punch
    lda AI_TMP
    and #$02
    beq +
    lda #$80.b                          ; strong kick (A)
    bra ++
+   lda #$40.b                          ; weak kick (B)
++  ldx fofs
    sta FP+F_JOY+1,x
    sta FP+F_JOYPR+1,x
    bra AI_normal_done
AI_normal_punch:
    lda AI_TMP
    and #$02
    beq +
    lda #$80.b                          ; strong punch (X)
    bra ++
+   lda #$40.b                          ; weak punch (Y)
++  ldx fofs
    sta FP+F_JOY,x
    sta FP+F_JOYPR,x
AI_normal_done:
    lda #6
    sta AI_TMP
    jmp AI_SetTimer

; Connected normal -> combo hit-confirm.  CancelGate only gates human pad
; input; the CPU enters the follow-up directly, so it uses the same contact
; and first-third gate plus a level-scaled commit rate.  Normal -> normal
; chains are deliberately excluded: the CPU may only route into a special
; or a super, with either the weak or the strong button.  Levels 2-3 use
; specials, 4-6 raise the special rate, and 7+ may spend a stock on a super
; first.  A short per-side throttle keeps a missed scan from retrying every
; tick.
AC_fail:
    sep #$20                            ; AI_one's state dispatch reads the
    .ACCU 8                             ;   next state with an 8-bit A
    clc
    rts
AI_ComboCheck:
    rep #$20
    .ACCU 16
    jsr CancelGate                     ; contact + first third of the normal
    beq AC_fail
    lda AI_LVL
    and #$00FF.w
    cmp #2.w
    bcc AC_fail
    jsr AI_SideX
    sep #$20
    .ACCU 8
    lda AI_TIMER2,x
    bne AC_fail
    lda #10
    sta AI_TIMER2,x
    lda AI_AGGR
    jsr AI_Rate
    sta AI_TMP
    jsr AI_Rand
    cmp AI_TMP
    bcs AC_fail
    jsr AI_Perceive                    ; refresh distance/opponent state
    sep #$20
    .ACCU 8
    ldx fofs
    lda FP+F_STATE,x
    cmp #S_APUNCH.b
    bcs AC_fail                        ; airborne: no special/super combo
    lda AI_LVL
    cmp #7.b
    bcs AC_try_super
    bra AC_try_special
AC_try_super:
    rep #$20
    .ACCU 16
    ldx fofs
    lda FP+F_POWER,x
    cmp #1000.w
    bcc AC_try_special
    sep #$20
    .ACCU 8
    lda AI_SUPER
    jsr AI_Rate
    sta AI_TMP
    jsr AI_Rand
    cmp AI_TMP
    bcs AC_try_special
    lda #2                             ; super/MAX-super table
    sta AI_SCANMODE
    jsr AI_ScanMove
    bcc AC_try_special
    bra AC_have_move
AC_try_special:
    sep #$20
    .ACCU 8
    lda AI_SPEC
    jsr AI_Rate
    sta AI_TMP
    jsr AI_Rand
    cmp AI_TMP
    bcs AC_fail_near
    lda #0                             ; plain special (weak or strong)
    sta AI_SCANMODE
    jsr AI_ScanMove
    bcc AC_fail_near
AC_have_move:
    lda scr3                           ; sid selected by AI_ScanMove
    sta ct_tmp
    jsr ProjComboStun                  ; projectile follow-ups need the same
    lda scr3                           ;   extended hitstun as human cancels
    jsr AI_StartMove
AC_commit:
    inc.w AI_DBG_COMBO
    jsr AI_SideX
    stz AI_TIMER2,x
    sep #$20                            ; keep the caller's 8-bit dispatch mode
    .ACCU 8
    sec
    rts
AC_fail_near:
    sep #$20
    .ACCU 8
    clc
    rts

; FUSION generic air throw (near JSR from Fight).
AirThrowTry:
    rep #$20
    .ACCU 16
    ldx fofs
    txa
    eor #FP2OFS.w
    sta scr6                              ; victim offset
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    bne +
    jmp AT_no
+
    cmp #S_DOWN.w
    bne +
    jmp AT_no
+
    cmp #S_GETUP.w
    bne +
    jmp AT_no
+
    lda FP+F_INVUL,x
    and #$00FF.w
    beq +
    jmp AT_no
+
    lda FP+F_Y,x
    bne +
    jmp AT_no                              ; victim must be airborne
+
    sta scr0
    ldx fofs
    lda FP+F_Y,x
    sec
    sbc scr0
    bpl +
    eor #$FFFF.w
    inc a
+   cmp #(40<<8).w
    bcs AT_no
    ldx fofs
    lda FP+F_X,x
    sta scr0
    ldx scr6
    lda FP+F_X,x
    sec
    sbc scr0
    bpl +
    eor #$FFFF.w
    inc a
+   cmp #(32<<8).w
    bcs AT_no
    ; --- hit: damage + slam the victim down ---
    lda FP+F_HP,x
    sec
    sbc #30.w
    bpl +
    lda #0
+   sta FP+F_HP,x
    lda fofs
    pha
    ldx scr6
    stx fofs
    lda #S_DOWN.w
    jsr EnterState
    ldx fofs
    stz FP+F_VX,x
    lda #$0300.w
    sta FP+F_VY,x
    lda #LIEDOWN.w
    sta FP+F_HTIMER,x
    sep #$20
    .ACCU 8
    lda #6.b
    sta FP+F_PFX,x
    lda #SFX_HIT_HEAVY.b
    jsr SfxPlay
    rep #$20
    .ACCU 16
    pla
    sta fofs
    tax
    lda #S_AIRTHROW.w
    jsr EnterState
    lda #ANIM_AIRT.w
    jsr SetAnimSlot
    ldx fofs
    stz FP+F_VX,x
    stz FP+F_VY,x
    rep #$20
    .ACCU 16
    sec
    rts
AT_no:
    rep #$20
    .ACCU 16
    clc
    rts


StAirThrow:                            ; 108: generic air-throw fall
    rep #$20
    .ACCU 16
    ldx fofs
    lda FP+F_Y,x
    bne +
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda #S_LAND.w
    jmp SetState16
+   jsr Physics
    jsr AnimTick
    jmp ClampX



BumpWord125:                            ; A signed -> A + A/4
    sta scr3
    bpl +
    eor #$FFFF.w
    inc a
    lsr a
    lsr a
    eor #$FFFF.w
    inc a
    bra ++
+   lsr a
    lsr a
++  clc
    adc scr3
    rts

DizzyCheck:
    rep #$20
    .ACCU 16
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_STAND.w
    beq +
    cmp #S_WALKF.w
    beq +
    cmp #S_WALKB.w
    beq +
    cmp #S_CROUCH.w
    beq +
    cmp #S_GETUP.w
    beq +
    lda #0
    bra ++
+   lda #1
++  and #$00FF.w
    beq DC_no
    sep #$20
    .ACCU 8
    lda FUS_DIZZY,x
    cmp #24.b
    bcc DC_no
    lda FUS_DIZZYT,x
    bne DC_no
    stz FUS_DIZZY,x
    lda #120.b
    sta FUS_DIZZYT,x
    rep #$20
    .ACCU 16
    lda #S_DIZZY.w
    jsr EnterState
    ldx fofs
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda #ANIM_DIZZY.w
    jsr SetAnimSlot
    rep #$20
    .ACCU 16
    rts
DC_no:
    rep #$20
    .ACCU 16
    rts

; FUSION Cover Attack: in team modes a dizzy fighter can be covered by a
; living partner.  Happy synergy always covers, neutral 50%, angry never.

; FUSION Quick MAX check (near JSR from the Fight section).
TryQuickMax:
    rep #$20
    .ACCU 16
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_MAX,x
    bne TQM_no8
    lda FP+F_HITDONE,x
    bne +
    lda FP+F_NORMHIT,x                  ; close-normal latch survives its
    beq TQM_no8                         ;   F_HITDONE re-arm
+   rep #$20
    .ACCU 16
    lda FP+F_JOYPR,x
    and #(JOY_Y|JOY_B|JOY_X).w
    cmp #(JOY_Y|JOY_B|JOY_X).w
    bne TQM_no
    lda FP+F_POWER,x
    cmp #1000.w
    bcc TQM_no
    lda #96.w
    jsr EnterState
    rep #$20
    .ACCU 16
    sec
    rts
TQM_no8:
    rep #$20
    .ACCU 16
TQM_no:
    clc
    rts

; ---------------------------------------------------------------------------
; Moved out of the full Fight section (bank 50 high half) when the super lock
; hooks were added; this window shares the Fight CPU bank, so callers keep
; their near JSR.
HitModifiers:
    rep #$20
    .ACCU 16
    stz FUS_CTR
    ; --- juggle budget (airborne victims only) ---------------------------
    ldx vofs
    lda FP+F_LOCK,x                     ; a victim held by a super chain is
    and #$0080.w                        ;   not being juggled: its contacts
    bne HM_counter                      ;   spend no juggle points
    lda FP+F_Y,x
    beq HM_counter
    lda scr5
    and #$C000.w                        ; bits14-15 = cost tier
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0003.w
    bne +
    lda #1                              ; any real hit costs at least 1
+   sta scr0
    ldx vofs
    lda FUS_JUGGLE,x
    cmp scr0
    bcc HM_whiff
    sec
    sbc scr0
    sta FUS_JUGGLE,x
HM_counter:
    ; --- counter hit: victim was in an attack state ----------------------
    ldx vofs
    jsr IsAttackState
    sta FUS_CTR
    beq HM_ok
    sep #$20
    .ACCU 8
    lda #30.b
    sta FUS_FLASH
    rep #$20
    .ACCU 16
    jsl CounterDraw
    sep #$20
    .ACCU 8
    ldx aofs
    lda #6.b
    sta FP+F_PFX,x
    ldx vofs
    lda #6.b
    sta FP+F_PFX,x
    rep #$20
    .ACCU 16
HM_ok:
    rep #$20
    .ACCU 16
    clc
    rts
HM_whiff:
    rep #$20
    .ACCU 16
    ldx aofs
    sep #$20
    .ACCU 8
    stz FP+F_HITDONE,x                  ; a rejected juggle is not contact
    rep #$20
    .ACCU 16
    sec
    rts

; A(8) = ActTab element-row scan cap in bytes for fofs' current state: the
; historical 16 rows, or 63 rows for a super-chain sid (LockTab bit7) --
; long flurries (Ralf's Vulcan Punch, Heavy D!'s rush) re-arm their HitDef
; well past the 16th row, and those contacts were silently dropped.
; Clobbers boxp and Y; X = fofs on exit.
AA_ScanCap:
    rep #$20
    .ACCU 16
    lda fofs
    jsl SuperLockRowFar
    ldx fofs
    sep #$20
    .ACCU 8
    and #$80.b
    beq +
    lda #252.b
    rts
+   lda #64.b
    rts
