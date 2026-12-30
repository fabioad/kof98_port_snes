; Super lock: the victim of a multi-hit super/MAX stays caught until the
; chain's last contact, instead of being pushed out of reach, recovering
; between hits or being knocked down by an early contact.
;
; The generator marks every sid of a meter-cost move's chain in the
; per-character LockTab (CH_LOCKTAB, 4 bytes per sid):
;   b0 bit7  sid belongs to a super chain (root or continuation)
;   b0 bit6  terminal: no later sid of the chain can still attack
;   b0 0-5   last MoveHitReset elem; a contact at or after it in a terminal
;            sid is the chain's final one (63 = not frame-known: projectile
;            or time-based re-arms, the final contact comes from elsewhere)
;   b0 bit0  capture that closes in: 1 px less every 4 elements (Yuri's Hien
;            Hou'ou Kyaku, MAME: 40 px at the first kick, 29 at the last one;
;            the victim stays and she walks)
;   b1       last elem with an attack box (63 = unknown / looping)
;   b2       capture distance in px, 0 = none.  Arcade (MAME, 30/12/2026):
;            Ryuuko Ranbu and its kin put the victim on the floor at a fixed
;            distance on the tick after the first contact, also one caught in
;            the air, and keep it there until the finisher.  bit7: against
;            the wall the owner keeps his ground (Takuma, Yuri); without it he
;            backs off to the whole distance (Ryo, Robert).
;
; Victim side (fighter page tail): F_LOCK bit7 held, bit6 a held contact
; deferred its knockdown (launch velocity in F_LOCKVX/F_LOCKVY), bit4
; captured (F_LOCKDX is fixed), bit3 capture bit7 above, F_LOCKT ticks since
; the last held contact.  EnterState drops the lock whenever
; the victim leaves S_HIT.
;
; Every entry point is far (JSL) and restores the caller's P register.

.BASE $00
; FREE: let the linker place it where the bank has room (bank 119
; collided with the SNES FX windows once the cancel gate moved here).
.SECTION "SuperLock" FREE

; A(16) = fighter offset -> LockTab row of its current state:
;   A(16) = flags (bit7 chain, bit6 terminal) | last re-arm elem << 8
;   Y(16) = last attack elem | capture distance << 8
; (255 = unknown; a sid outside every chain returns flags 0).  The
; descriptor's CH_LOCKTAB word points into SuperLockTabs: rows
; `.db sid, flags, last re-arm, last attack, distance`, $FF terminated.  Preserves X
; and fofs; clobbers boxp.  Callable from any bank.
SuperLockRowFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    tax
    lda fofs
    pha
    stx fofs                             ; CharPtr resolves through fofs
    lda FP+F_STATE,x
    and #$00FF.w
    pha                                  ; 1,s = sid
    ldy #CH_LOCKTAB.w
    ldx #boxp
    jsl MkCombat_CharPtr                 ; boxp = descriptor's table address
    sep #$20
    .ACCU 8
    lda #:SuperLockTabs                  ;   in the shared lock-table bank
    sta boxp+2
    ldy #0
SLR_scan:
    lda [boxp],y
    cmp #$FF.b
    beq SLR_none
    cmp 1,s
    beq SLR_hit
    iny
    iny
    iny
    iny
    iny
    cpy #(5*64).w                        ; malformed-table guard
    bcc SLR_scan
SLR_none:
    rep #$20
    .ACCU 16
    lda #$00FF.w
    sta 1,s
    lda #$FF00.w
    bra SLR_out
SLR_hit:
    rep #$20
    .ACCU 16
    iny
    iny
    iny
    lda [boxp],y                         ; last attack elem | distance << 8
    sta 1,s
    dey
    dey
    lda [boxp],y                         ; flags | last re-arm << 8
SLR_out:
    tax
    ply                                  ; Y = last attack elem | distance
    pla
    sta fofs
    txa
    plx
    plp
    rtl

LkRow:
    jsl SuperLockRowFar
    rts

; scr3 = owner offset.  Carry set when the owner has a live multi-hit super
; shot (its contacts keep the victim held even after the owner recovers).
; Clobbers X/Y; 16-bit A/X/Y in and out.
LkShotAlive:
    ldx #0
    ldy #0
LSA_loop:
    lda.w SPARKS+SPK_ANIM,x
    beq LSA_next
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    bpl LSA_next8                        ; cosmetic spark, not a hitbox shot
    and #$40.b                           ; bit6 = owner is P2
    beq +
    lda #FP2OFS.b
+   cmp scr3
    bne LSA_next8
    lda.w RT_PROJHITS,y
    beq LSA_next8                        ; single-hit or spent
    rep #$20
    .ACCU 16
    sec
    rts
LSA_next8:
    rep #$20
    .ACCU 16
LSA_next:
    iny
    txa
    clc
    adc #SPK_SIZE.w
    tax
    cpy #2.w
    bcc LSA_loop
    clc
    rts

; HitOne corner push.  Carry set when the attacker (aofs) is inside a super
; chain: the cornered victim must not recoil the attacker out of reach.
; Preserves A, X, Y and every scratch register but boxp.
SuperLockSidFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phy
    lda aofs
    jsr LkRow
    and #$0080.w
    beq SLS_no
    ply
    pla
    plp
    sec
    rtl
SLS_no:
    ply
    pla
    plp
    clc
    rtl

; HitOne normal-hit path, after MoveHitFinisher/AirBlowForce and before the
; knockdown branch.  aofs/vofs set, scr4 = sid*2 (kept), scr5 = HitDef flags
; (bit0 knockdown, bit11 trip; rewritten here), victim F_VX/F_VY already
; hold this contact's knockback.  scr6 = the hit pose: a capture swaps the
; airborne one for a standing one.  Preserves X/Y and scr4.
SuperLockHitFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    lda aofs
    jsr LkRow
    sta scr2
    tya
    xba
    and #$00FF.w
    sta scr1                             ; capture distance
    lda scr2
    ldx vofs
    and #$0080.w
    bne SLH_super
    sep #$20                             ; an ordinary contact: whatever held
    .ACCU 8                              ;   this victim is over
    stz FP+F_LOCK,x
    jmp SLH_out
SLH_super:
    .ACCU 16
    lda scr2                             ; final contact: terminal sid at or
    and #$0040.w                         ;   past its last re-arm
    beq SLH_hold
    lda scr2
    xba
    and #$00FF.w                         ; last re-arm elem
    cmp #$00FF.w
    beq SLH_hold
    sta scr3
    ldy aofs
    lda FP+F_FRAME,y
    and #$00FF.w
    cmp scr3
    bcc SLH_hold
    lda FP+F_LOCK,x                      ; land a knockdown an earlier contact
    and #$0040.w                         ;   deferred, with its own launch
    beq SLH_final                        ;   when this one has none
    lda scr5
    bit #$0001.w
    bne SLH_free
    ora #$0001.w
    sta scr5
    lda FP+F_LOCKVX,x
    sta FP+F_VX,x
    lda FP+F_LOCKVY,x
    sta FP+F_VY,x
    bra SLH_free
SLH_final:
    ; No deferred launch and this contact's HitDef does not knock down on
    ; its own: the chain's last contact still floors the victim, like the
    ; arcade finisher of every super/MAX.
    lda scr5
    bit #$0001.w
    bne SLH_free
    ora #$0001.w
    sta scr5
    ldx vofs
    jsr LkLaunch                         ; victim px launch if it has none
    ldx vofs
SLH_free:
    sep #$20
    .ACCU 8
    stz FP+F_LOCK,x
    jmp SLH_out
SLH_hold:
    .ACCU 16
    lda scr1                             ; the blow that starts a capture may
    beq SLH_defer                        ;   floor on its own: the finisher
    lda FP+F_LOCK,x                      ;   brings the launch
    and #$0080.w
    beq +
SLH_defer:
    lda scr5
    and #$0001.w
    beq +
    lda FP+F_VX,x                        ; this contact wanted the knockdown:
    sta FP+F_LOCKVX,x                    ;   keep its launch for the release
    lda FP+F_VY,x
    sta FP+F_LOCKVY,x
    sep #$20
    .ACCU 8
    lda FP+F_LOCK,x
    ora #$40.b
    sta FP+F_LOCK,x
    rep #$20
    .ACCU 16
+   lda scr5
    and #$F7FE.w                         ; held: no knockdown, no trip
    sta scr5
    stz FP+F_VX,x                        ; pinned: no pushback, no launch
    stz FP+F_VY,x
    lda scr1
    bne SLH_capture
    lda FP+F_X,x                         ; spacing to carry: victim px minus
    xba                                  ;   owner px (a rush keeps pushing
    and #$00FF.w                         ;   the victim instead of running
    sta scr3                             ;   through it)
    ldy aofs
    lda FP+F_X,y
    xba
    and #$00FF.w
    eor #$FFFF.w
    sec
    adc scr3
    bne +
    lda FP+F_FACING,y                    ; overlapping: carry along the
+   sta FP+F_LOCKDX,x                    ;   attacker's facing
    sep #$20
    .ACCU 8
    lda FP+F_LOCK,x
    and #$E7.b
    ora #$80.b
SLH_mark:
    sta FP+F_LOCK,x
    stz FP+F_LOCKT,x
    lda pausecnt                         ; a held contact keeps a short
    cmp #LOCK_PAUSE+1.b                  ;   hitstop; the final one keeps
    bcc SLH_out                          ;   its HitDef pausetime
    lda #LOCK_PAUSE.b
    sta pausecnt
SLH_out:
    rep #$30
    .ACCU 16
    ply
    plx
    plp
    rtl

; Capture: on the floor, standing, at the row's distance ahead of the owner.
SLH_capture:
    .ACCU 16
    and #$007F.w
    pha
    ldy aofs
    lda scr2
    and #$0001.w
    beq +
    lda FP+F_FRAME,y                     ; closing in: 1 px every 4 elements
    and #$00FF.w
    lsr a
    lsr a
    eor #$FFFF.w
    sec
    adc 1,s
    sta 1,s
+   pla
    jsl FscPxXFar
    ldy aofs
    ldx FP+F_FACING,y
    bpl +
    eor #$FFFF.w
    inc a
+   ldx vofs
    pha
    lda scr2
    and #$0001.w
    beq +
    lda FP+F_LOCK,x                      ; already captured: the owner walks
    and #$0010.w                         ;   the difference, not the victim
    beq +
    lda FP+F_LOCKDX,x
    sec
    sbc 1,s
    xba
    and #$FF00.w
    clc
    adc FP+F_X,y
    sta FP+F_X,y
+   pla
    sta FP+F_LOCKDX,x
    stz FP+F_Y,x
    lda scr6
    cmp #ANIM_HIT_AIR.w
    bne +
    lda #ANIM_HIT_HI+2.w
    sta scr6
+   sep #$20
    .ACCU 8
    stz FP+F_NOGRAV,x
    lda scr1
    and #$80.b
    beq +
    lda #$08.b
+   ora #$90.b
    sta scr3
    lda FP+F_LOCK,x
    and #$E7.b
    ora scr3
    jmp SLH_mark

; StHit entry, fofs = victim.  Keeps a held victim in hitstun, in place and
; (airborne) hanging while the owner is still inside its chain, before the
; chain's last attack frame, or while its multi-hit shot lives.  Otherwise
; releases; a deferred knockdown lands then.  Carry set = released into
; S_DOWN (the caller must leave StHit).  X = fofs on exit.
SuperLockTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_LOCK,x
    and #$0080.w
    bne SLT_locked
SLT_free:
    ldx fofs
    plp
    clc
    rtl
SLT_locked:
    txa
    eor #FP2OFS.w
    sta scr3                             ; owner
    jsr LkRow
    sta scr2
    tya
    and #$00FF.w
    sta scr1                             ; last attack elem of this sid
    lda scr2
    and #$0080.w
    beq SLT_shot                         ; owner left its chain
    lda scr2
    and #$0040.w
    beq SLT_hold                         ; a later sid of the chain attacks
    lda scr1
    cmp #$00FF.w
    bcs SLT_hold
    ldy scr3
    lda FP+F_FRAME,y
    and #$00FF.w
    cmp scr1
    bcc SLT_hold
    beq SLT_hold
SLT_shot:
    jsr LkShotAlive
    bcs SLT_hold
    bra SLT_release
SLT_hold:
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_LOCKT,x
    cmp #LOCK_MAXT.b
    bcs SLT_release8                     ; fail-safe: no contact for too long
    inc a
    sta FP+F_LOCKT,x
    rep #$20
    .ACCU 16
    lda FP+F_HTIMER,x                    ; hitstun cannot run out
    cmp #2.w
    bcs +
    lda #2.w
    sta FP+F_HTIMER,x
+   stz FP+F_VX,x
    lda FP+F_Y,x
    beq SLT_ground
    stz FP+F_VY,x                        ; airborne: hang until the release
    sep #$20
    .ACCU 8
    lda #1
    sta FP+F_NOGRAV,x
    rep #$20
    .ACCU 16
SLT_ground:
    jsr LkCarry
    ldx fofs
    plp
    clc
    rtl

SLT_release8:
    rep #$20
    .ACCU 16
SLT_release:
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_LOCK,x
    stz FP+F_LOCK,x
    stz FP+F_NOGRAV,x
    and #$40.b
    rep #$20
    .ACCU 16
    beq SLR_kdown                        ; no deferred launch: the release
    lda #S_DOWN.w                        ;   itself is the finisher, the
    jsl MkCombat_EnterState              ;   deferred knockdown lands now
    ldx fofs
    lda FP+F_LOCKVX,x
    sta FP+F_VX,x
    lda FP+F_LOCKVY,x
    sta FP+F_VY,x
    bra SLR_lie
SLR_kdown:
    lda #S_DOWN.w                        ; the last contact of a super/MAX
    jsl MkCombat_EnterState              ;   always floors the victim
    ldx fofs
    jsr LkLaunch
    bra SLR_lie
SLR_lie:
    jsl ArcScaleVyFar                    ; X = fofs
    jsl GroundSlideMarkFar               ; deferred push with no launch
    ldx fofs
    lda #LIEDOWN.w
    sta FP+F_HTIMER,x
    plp
    sec
    rtl

; X = victim offset: give it the finisher launch — lift off the floor when
; grounded, 4 px/tick away from the owner when it has no momentum of its
; own.  16-bit A/X/Y in and out; clobbers Y.
LkLaunch:
    lda FP+F_Y,x
    bne +
    lda #KOVY.w                          ; grounded: lift off the floor
    sta FP+F_VY,x
+   lda FP+F_VX,x                        ; keep whatever momentum it had
    bne ++
    txa
    eor #FP2OFS.w
    tay
    lda FP+F_FACING,y                    ; or 4 px/tick away from the owner
    bmi +
    lda #$0400.w
    bra +++
+   lda #$FC00.w
+++ sta FP+F_VX,x
++  rts

; ProjHit, after ProjVictimDownFar.  X = spark slot, fofs = victim.  A
; multi-hit super shot that still has contacts left holds the victim in
; place (its last contact knocks down in ProjMultiTail); a one-hit shot
; landing inside an already held chain keeps the hold.  Preserves X/Y.
SuperLockProjFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    stz scr2
    cpx #SPK_SIZE.w
    bcc +
    inc scr2                             ; spark slot -> RT_PROJHITS index
+   sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    and #$01.b                           ; spawned as a multi-hit super shot
    beq SLP_single
    ldy scr2
    lda.w RT_PROJHITS,y
    cmp #2.b
    bcc SLP_out8                         ; last contact: knocked down later
    bra SLP_hold
SLP_single:
    ldy fofs                             ; a knockdown shot already left S_HIT
    lda FP+F_STATE,y                     ;   (EnterState dropped any lock)
    cmp #S_HIT.b
    bne SLP_out8
    lda FP+F_LOCK,y                      ; inside an already held chain
    bmi SLP_hold
    lda.w SPARKS+SPK_ATTR,x              ; or fired by an owner that is still
    and #$40.b                           ;   inside its super chain
    beq +
    lda #FP2OFS.b
+   rep #$20
    .ACCU 16
    and #$00FF.w
    jsr LkRow
    and #$0080.w
    beq SLP_out
    sep #$20
    .ACCU 8
SLP_hold:
    ldx fofs
    lda FP+F_LOCK,x
    bmi +
    stz FP+F_LOCKDX,x                    ; fresh hold by a shot: no carry
    stz FP+F_LOCKDX+1,x
+   ora #$80.b
    sta FP+F_LOCK,x
    stz FP+F_LOCKT,x
    rep #$20
    .ACCU 16
    stz FP+F_VX,x
    lda FP+F_Y,x
    beq +
    stz FP+F_VY,x
+   lda FP+F_HTIMER,x
    cmp #12.w
    bcs SLP_out
    lda #12.w
    sta FP+F_HTIMER,x
    bra SLP_out
SLP_out8:
    rep #$20
    .ACCU 16
SLP_out:
    ply
    plx
    plp
    rtl

.DEFINE LKC_CLOSE   22                  ; rush-in target spacing (px)
.DEFINE LKC_WALL    30                  ; cornered capture, owner not moved

; Carry the held victim (X = fofs) in front of the owner (scr3) at the
; spacing of the last held contact (F_LOCKDX px, signed; 0 = none), like a
; TargetBind: a rush pushes the victim along and a step back keeps it in
; reach.  Against a stage bound the owner backs off instead, so the rush
; cannot run through a cornered victim.  16-bit A/X/Y.
LkCarry:
    lda FP+F_LOCKDX,x
    bne +
    rts
+   ; Arcade rush-in: a multi-hit super's owner closes in between contacts,
    ;   so the follow-up hits — authored for point-blank — connect.  The
    ;   port cannot reproduce the source's input-conditioned VelSets, so the
    ;   held victim's carry spacing tightens 1 px every other tick towards
    ;   close range instead (the victim slides in hitstun, reading as the
    ;   owner's advance pushing in).  Without it, a first contact at 40 px
    ;   pinned the victim at 40 px for the whole chain and every short
    ;   follow-up whiffed (Benimaru's Raiko Katategoma, Choi's Zan En
    ;   Getsu Rin, Mai's MAX2 dance, Mature's Nocturnal Rites).
    sta scr1
    lda FP+F_LOCK,x                        ; captured: the distance is fixed
    and #$0010.w
    bne LKC_have
    lda FP+F_LOCKT,x                       ; alternate ticks: 1 px per 2 ticks
    and #$0001.w
    bne LKC_have
    lda scr1
    bmi LKC_neg
    cmp.w FSC_LKC                         ; positive side: shrink when > CLOSE
    bcc LKC_have                           ;   (unsigned ok: dx in 1..255 px)
    dec scr1
    bra LKC_have
LKC_neg:
    eor #$FFFF.w                           ; magnitude = -dx
    inc a
    cmp.w FSC_LKC                         ; shrink when magnitude > CLOSE
    bcc LKC_have
    inc scr1                               ;   pull 1 px towards the owner
LKC_have:
    lda scr1
    sta FP+F_LOCKDX,x
    ldy scr3
    lda FP+F_X,y
    xba
    and #$00FF.w
    clc
    adc scr1
    sta scr0                             ; wanted victim px (signed)
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr2                             ; victim px
    lda FP+F_LOCK,x                      ; this owner stays close at the wall
    and #$0008.w
    beq ++
    lda #LKC_WALL.w
    jsl FscPxXFar
    bit scr1
    bpl +
    eor #$FFFF.w
    inc a
+   sta scr1
++  lda scr1
    bmi LKC_left
    lda scr0                             ; victim on the owner's right
    sec
    sbc #STAGE_R+1.w
    bmi +
    lda #STAGE_R.w                       ; cornered: pin the victim on the
    sta scr2                             ;   bound and back the owner off
    xba
    sta FP+F_X,x
    lda #STAGE_R.w
    sec
    sbc scr1
    xba
    and #$FF00.w
    cmp FP+F_X,y
    bcs LKC_out
    sta FP+F_X,y
    rts
+   lda scr0
    xba
    and #$FF00.w
    sta FP+F_X,x
    rts
LKC_left:
    lda scr0                             ; victim on the owner's left
    sec
    sbc #STAGE_L.w
    bpl +
    lda #STAGE_L.w
    xba
    sta FP+F_X,x
    lda #STAGE_L.w
    sec
    sbc scr1                             ; L - dx (dx < 0)
    xba
    and #$FF00.w
    cmp FP+F_X,y
    bcc LKC_out
    beq LKC_out
    sta FP+F_X,y
    rts
+   lda scr0
    xba
    and #$FF00.w
    sta FP+F_X,x
LKC_out:
    rts

; D8: per-shot victim reaction class.  The generator packs it into bits 6-7
; of the shot's hit-sound byte (ProjTab +3), so it survives both the native
; spawn and the queued Kyokugen launch without a new field.  Class 0 keeps
; the engine default (11 ticks / 5 slide).  Class 1 = 22 ticks / 28 px,
; class 2 = 42 ticks / 62 px, class 3 = launch (MAME 13/12/2026: 91 ticks,
; ~48 px up, ~161 px forward).
; Input: X = spark slot, fofs = victim (F_VX already set to +/-6 by ProjPushFar).
; Output: carry set when a class was applied; SPK_AY bits 14-15 are cleared so
; PH_fx plays the real sound id.
ProjStunSetFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w SPARKS+SPK_AY,x
    and #$C000.w
    beq PSS_none
    pha                                  ; class bits
    lda.w SPARKS+SPK_AY,x
    and #$3FFF.w
    sta.w SPARKS+SPK_AY,x                ; plain damage/sound for SfxPlay
    pla
    cmp #$4000.w
    beq PSS_short
    cmp #$8000.w
    beq PSS_long
    ; class 3: launch.  Mark a soft knockdown (F_LOCK bit5, read at landing
    ; before EnterState clears the byte) and lift the victim.
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_LOCK,x
    ora #$20.b
    sta FP+F_LOCK,x
    lda #$FF.b                           ; hitstun outlasts the flight
    sta FP+F_HTIMER,x
    sta FP+F_SLIDE,x
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #$F980.w                         ; VY = -6.5 px/tick -> ~48 px up
    sta FP+F_VY,x
    phy
    lda #40.w                            ; flying on his back, as in the arcade
    jsl MkCombat_SetAnimSlot
    rep #$30
    ply
    ldx fofs
    lda #$0596.w                         ; |VX| = 5.59 px/tick -> ~161 px in the air
    bra PSS_vx
PSS_short:
    lda #22.w
    bra PSS_timer
PSS_long:
    lda #42.w
PSS_timer:
    ldx fofs
    sep #$20
    .ACCU 8
    sta FP+F_HTIMER,x
    sta FP+F_SLIDE,x
    rep #$30
    .ACCU 16
    .INDEX 16
    cmp #22.w
    beq PSS_vshort
    lda #$017A.w                         ; long: 1.477 px/tick x 42 -> ~62 px
    bra PSS_vx
PSS_vshort:
    lda #$0146.w                         ; short: 1.273 px/tick x 22 -> ~28 px
PSS_vx:
    pha                                  ; magnitude
    ldx fofs
    lda FP+F_VX,x
    bpl +
    pla                                  ; keep the push direction
    eor #$FFFF.w
    inc a
    bra ++
+   pla
++  sta FP+F_VX,x
    plp
    sec
    rtl
PSS_none:
    plp
    clc
    rtl

; StHit landing (fofs = victim): a soft projectile knockdown (F_LOCK bit5,
; set by class 3 above) lies down for SOFTDOWN ticks instead of LIEDOWN.
; Every other knockdown keeps LIEDOWN.  Called in place of the inline
; S_DOWN + LIEDOWN block, which also frees Fight-bank space.
ProjLandDownFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    sep #$20
    .ACCU 8
    lda FP+F_LOCK,x
    and #$20.b
    beq PLD_hard
    rep #$20
    .ACCU 16
    stz FP+F_VX,x                        ; the launch stops at touchdown
    lda #35.w                            ; soft: shorter lie before get-up
    bra PLD_have
PLD_hard:
    rep #$20
    .ACCU 16                             ; A is 8-bit on this branch: a .w
    lda #LIEDOWN.w                       ;   immediate would emit a stray 00
                                         ;   that the CPU executes as BRK
PLD_have:
    sep #$20
    .ACCU 8
    pha                                  ; EnterState must not lose the timer
    lda #S_DOWN.b
    rep #$20
    .ACCU 16
    jsl MkCombat_EnterState
    ldx fofs
    sep #$20
    .ACCU 8
    pla
    sta FP+F_HTIMER,x
    rep #$20
    .ACCU 16
    plp
    rtl

; C5: only the close version of the standing heavy kick cancels.  The arcade
; (MAME 14/12/2026) allows 5D (close) -> 236A but not the far 5D, for Ryo,
; Terry, Robert, King and Kyo.  The proximity profile is chosen when the
; normal starts (CloseNormalEnterFar); state 8 is the standing D.
; Input: fofs.  Output: carry set = block the cancel.
CancelCloseOnlyFar:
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
    cmp #8.w
    bne CCO_no
    lda fofs
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda.w CN_PROFILE,y
    beq CCO_block
CCO_no:
    ply
    plx
    pla
    plp
    clc
    rtl
CCO_block:
    ply
    plx
    pla
    plp
    sec
    rtl

; CancelTab row: 16 entries of 4 bytes (sids 5-8, 19-26, then the close 5-8):
;   first and last tick of the special cancel; last: bits 6-7 = 1 specials
;   only, 63 = to the end;  first and last tick of the light chain; last:
;   bit 7 = both only after a contact.  0 = never.
; Then the command normals: sid, first, last, and first, last of the version
; that came out of a normal ($FF = never); $FF.  Then the super-cancelable
; specials; $FF.  Then (super, hold) pairs; $FF.
.DEFINE CT_TAIL     64

; boxp -> row of this fighter, Y = entry of the current normal, X = fofs.
; Carry set = not a normal.
NormRow:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldy #CH_CANCELROW.w
    ldx #boxp
    jsl MkCombat_CharPtr
    sep #$20
    .ACCU 8
    lda #:CancelTab.b
    sta boxp+2
    rep #$20
    .ACCU 16
    ldx fofs
    lda FP+F_STATE,x
    and #$00FF.w
    sec
    sbc #S_PUNCH.w
    bcc NR_no
    cmp #(S_ASKICK-S_PUNCH+1).w
    bcs NR_no
    cmp #4.w
    bcc +
    sbc #10.w                             ; 19-26 -> 4-11 (9-18: no attack)
    bcc NR_no
    cmp #4.w
    bcc NR_no
    bra NR_off
+   pha
    lda fofs
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda.w CN_PROFILE,y
    beq +
    pla
    clc
    adc #12.w
    bra NR_off
+   pla
NR_off:
    asl a
    asl a
    tay
    clc
    rts
NR_no:
    sec
    rts

; A16 = 1: this normal cancels now.  CB_CMDN = 1: into specials only.
NormCancelFar:
    jsr NormRow
    .ACCU 16
    .INDEX 16
    stz.w AM_CT,x
    bcs NC_no
    lda FP+F_HITDONE,x
    ora FP+F_NORMHIT,x                    ; (a close normal's latch outlives
    and #$00FF.w                          ;  the re-arm of F_HITDONE)
    sta.w AM_CT,x
    lda [boxp],y
    and #$00FF.w
    beq NC_no
    dec a
    cmp FP+F_STIME,x
    bcs NC_no                             ; too early
    lda.w AM_CT,x
    bne +
    iny
    iny
    lda [boxp],y                          ; high byte = the chain's last tick
    bmi NC_no                             ; needs a contact
    dey
    dey
+   iny
    lda [boxp],y
    and #$003F.w
    cmp #63.w
    beq NC_yes
    pha
    lda.w AM_CT,x
    beq +
    pla
    inc a                                 ; the hitstop is over: a little slack
    inc a
    inc a
    bra NC_cmp
+   pla
NC_cmp:
    cmp FP+F_STIME,x
    bcc NC_no
NC_yes:
    lda [boxp],y
    and #$00C0.w
    eor #$0040.w
    beq +
    lda #1.w
+   eor #1.w
    sep #$20
    .ACCU 8
    sta.w CB_CMDN
    rep #$20
    .ACCU 16
    lda #1.w
    rtl
NC_no:
    lda #0.w
    rtl

; A16 = 1: this light normal may start another one now.
LightRowFar:
    jsr NormRow
    .ACCU 16
    .INDEX 16
    bcs NC_no
    iny
    iny
    lda [boxp],y
    and #$00FF.w
    beq NC_no
    dec a
    cmp FP+F_STIME,x
    bcs NC_no
    iny
    lda [boxp],y
    bit #$0080.w
    beq +
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq NC_no
    lda [boxp],y
+   and #$007F.w
    cmp FP+F_STIME,x
    bcc NC_no
    lda #1.w
    rtl

SpecialCancelGate:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda.w AP_FALL,x                       ; falling after the move: too late
    bne SCG_no
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq SCG_no
    ldy #CH_CANCELROW.w
    ldx #boxp
    jsl MkCombat_CharPtr
    sep #$20
    .ACCU 8
    lda #:CancelTab.b
    sta boxp+2
    ldx fofs
    ldy #CT_TAIL.w
SCG_cmdn:
    lda [boxp],y
    cmp #$FF.b
    beq SCG_sup0
    cmp FP+F_STATE,x
    beq SCG_row
    iny
    iny
    iny
    iny
    iny
    bra SCG_cmdn
SCG_row:
    lda.w AM_FN,x
    beq +
    iny                                   ; it came out of a normal
    iny
+   iny
    lda [boxp],y
    cmp #$FF.b
    beq SCG_no
    dec a
    cmp FP+F_STIME,x
    bcs SCG_no
    iny
    lda [boxp],y
    clc
    adc #3.b
    cmp FP+F_STIME,x
    bcc SCG_no
    rep #$20
    .ACCU 16
    lda #1.w
    rtl
SCG_sup0:
    .ACCU 8
    iny
SCG_super:
    lda [boxp],y
    iny
    cmp #$FF.b
    beq SCG_no
    cmp FP+F_STATE,x
    bne SCG_super
    rep #$20
    .ACCU 16
    lda #2.w
    rtl
SCG_no:
    rep #$20
    .ACCU 16
    lda #0.w
    rtl

.INCLUDE "gen_fight/super_lock_tabs.inc"

.ENDS

; Same bank, own sections: the linker places them in any free window.
.DEFINE SAI_RISE    3                       ; AIR element 4: he takes off
.SECTION "WallPush" FREE
; Corner push.  Arcade (MAME, 24/12/2026, umfe_probe.lua with the victim held
; at the bound): on every tick the attacker takes exactly the part of the
; victim's slide the wall denies, on hit and on guard, also when the victim
; only reaches the wall halfway (30 px of room: 29 px he slides, 29 px the
; attacker recoils).  Nothing moves during the hitstop, so a cancel starts at
; the distance it has mid-stage.  The port used to throw the attacker the
; whole 28 / 63 px back on the contact tick, and Kyo's strong punch into the
; Oniyaki fell short in the corner only.  A body in the air is not pushed
; back (a launch gives its first tick), nor is the owner of a projectile.
;
; HitOne: the victim (vofs) just entered its hit, guard or knockdown state,
; which cleared the mark.  A super that locks the victim keeps its distance
; on hit; on guard there is no lock.  Both keep A/X/Y and P.
WallPushHitFar:
    php
    jsl SuperLockSidFar
    bcs +
    jsl WallPushMarkFar
+   plp
    rtl
WallPushMarkFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    ldx vofs
    lda #1.w
    sta.w AP_WALL,x                         ; cleared by the next EnterState
    plx
    pla
    plp
    rtl

; Before a body moves by its F_VX.  X = fofs, A16/X16.  Out: A = F_VX.  Keeps
; X and Y.
WallPushFar:
    .ACCU 16
    .INDEX 16
    lda.w AP_WALL,x
    beq WPF_out
    lda FP+F_Y,x
    bne WPF_out
    phy
    txa
    eor #FP2OFS.w
    tay                                     ; the attacker
    lda FP+F_VX,x
    bmi WPF_left
    lda #STAGE_R<<8.w
    sec
    sbc FP+F_X,x                            ; room up to the wall
    cmp FP+F_VX,x
    bcs WPF_done
    sec
    sbc FP+F_VX,x                           ; minus what the wall denies
    clc
    adc FP+F_X,y
    bcc WPF_low                             ; went past 0
    cmp #STAGE_L<<8.w
    bcs WPF_store
WPF_low:
    lda #STAGE_L<<8.w
    bra WPF_store
WPF_left:
    eor #$FFFF.w
    inc a
    sta.w AP_T1
    lda FP+F_X,x
    sec
    sbc #STAGE_L<<8.w
    cmp.w AP_T1
    bcs WPF_done
    sta.w AP_T2
    lda.w AP_T1
    sec
    sbc.w AP_T2
    clc
    adc FP+F_X,y
    bcs WPF_high                            ; went past 255
    cmp #STAGE_R<<8.w
    bcc WPF_store
WPF_high:
    lda #STAGE_R<<8.w
WPF_store:
    sta FP+F_X,y
WPF_done:
    ply
WPF_out:
    lda FP+F_VX,x
    rtl
.ENDS

.SECTION "SpecialFall" FREE
; AnimTick, animation over with nothing left to wait for.  A = next state
; (A16).  A special or super that ends in the air used to drop into S_STAND:
; the fighter fell in his standing pose with full control, so a normal, a jump
; or another special came out on the way down (Ryo's Koho and some thirty
; others).  He now falls in the move's last pose, harmless and without
; control, and lands in S_LAND.
; C = 1: keep the pose.  C = 0: enter the state in A.  Keeps Y.
SpecialFallFar:
    .ACCU 16
    .INDEX 16
    ldx fofs
    cmp #S_STAND.w
    bne SFF_go
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_SPECIAL.w
    bcc SFF_stand
    cmp #S_VSHAKE.w                         ; 48-69 specials
    bcc SFF_move
    cmp #S_SUPPER.w                         ; 85-89 supers
    bcc SFF_stand
    cmp #S_WPOSE.w
    bcc SFF_move
    cmp #S_REVACT.w                         ; 103-121 follow-ups
    bcc SFF_stand
SFF_move:
    lda FP+F_Y,x
    bne SFF_hold
    lda.w AP_FALL,x
    beq SFF_stand
    lda #S_LAND.w                           ; touchdown
SFF_go:
    clc
    rtl
SFF_stand:
    lda #S_STAND.w
    clc
    rtl
SFF_hold:
    lda #1.w
    sta.w AP_FALL,x                         ; cleared by the next EnterState
    stz FP+F_VX,x                           ; what the state change used to end
    sep #$20
    .ACCU 8
    stz FP+F_NOGRAV,x
    stz FP+F_VMUL,x
    stz FP+F_INVUL,x
    stz FP+F_PFX,x
    dec FP+F_FRAME,x                        ; the pose stays as uploaded: no
    lda #1.b                                ;   AnimSetFrame, so its actions
    sta FP+F_FTICK,x                        ;   and shifts do not run again
    rep #$20
    .ACCU 16
    sec
    rtl
.ENDS

.SECTION "SlideBrake" FREE
; HitOne, victim left in S_HIT with its final F_VX and F_SLIDE: choose
; whether StHit brakes the push (NormalSlideFrictionFar).
;   * normals: always (arcade 28 px light / 62 px heavy, and 28 px for every
;     jump normal: unbraked they ran 62 / 170 px);
;   * specials and supers: only the long, fast pushes, 5.5 px/tick or more for
;     at least 9 ticks.  They ran 75-190 px at constant speed, because the CNS
;     velocities are written for MUGEN's stand friction.  Braked they stop at
;     28-57 px.  Slower or shorter pushes (multi-hit moves) stay as authored;
;   * CJ keeps his own mechanics; projectiles are unchanged.
; In: aofs/vofs.  Clobbers scr0.  Keeps P.
SlideBrakeFar:
    jsl WallPushHitFar
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx aofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_PUNCH.w
    bcc SBF_out
    cmp #(S_SKICK+1).w
    bcc SBF_brake
    cmp #S_CPUNCH.w
    bcc SBF_out
    cmp #(S_ASKICK+1).w                     ; 19-22 crouching, 23-26 jumping
    bcc SBF_brake
    cmp #S_SPECIAL.w
    bcc SBF_out
    lda FP+F_CHAR,x
    cmp #CharCj.w
    beq SBF_out
    ldx vofs
    lda FP+F_SLIDE,x
    cmp #9.w
    bcc SBF_out
    lda #$0580.w                            ; same scale as F_VX
    jsl FscVelXFar
    sta scr0
    lda FP+F_VX,x
    bpl +
    eor #$FFFF.w
    inc a
+   cmp scr0
    bcc SBF_out
SBF_brake:
    ldx vofs
    sep #$20
    .ACCU 8
    lda #1.b
    sta FP+F_PUSHFRIC,x                     ; cleared by the next EnterState
    rep #$20
    .ACCU 16
SBF_out:
    plp
    rtl

; Saisyu's strong Oniyaki (sid 51, MUGEN 1110) has two HitDefs and the table
; row holds one.  Arcade (MAME, 22/12/2026): the ground contact pushes the
; victim 62 px and leaves it standing; a victim still in reach when he takes
; off (30 px, not 60 px) is hit again for half the damage and launched; an
; airborne one is launched by the first contact.  ActTab op18 already re-arms
; the hit on the take-off element.
; C = 1 when aofs is in that move.  A16/X16 in and out, clobbers A and X.
SaisyuOniyaki:
    ldx aofs
    lda.w AM_PTR,x                          ; scripted: its own lines
    ora.w AM_LINE,x
    bne SON_no
    lda FP+F_CHAR,x
    cmp #CharSaisyu.w
    bne SON_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #51.w
    bne SON_no
    sec
    rts
SON_no:
    clc
    rts

; HitOne, before the knockdown branch.  scr5 = HitDef flags, F_VX/F_VY = the
; row's velocities, already signed.  Keeps X/Y, scr1-4, scr6 and P.
SaisyuRiseHitFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    jsr SaisyuOniyaki
    bcc SRH_out
    lda FP+F_FRAME,x
    ldx vofs
    cmp #SAI_RISE.w
    bcs SRH_rise
    lda FP+F_Y,x
    beq SRH_out                             ; ground contact: stays standing
    bra SRH_fall                            ; airborne: the row launches it
SRH_rise:
    lda FP+F_Y,x
    bne SRH_fall
    lda #$F400.w                            ; rising HitDef: -2,-12
    sta FP+F_VY,x
    lda #$0200.w
    jsl FscVelXFar
    sta scr0
    lda FP+F_VX,x                           ; away from the attacker
    bpl +
    lda scr0
    eor #$FFFF.w
    inc a
    bra ++
+   lda scr0
++  sta FP+F_VX,x
SRH_fall:
    lda scr5
    ora #$0001.w                            ; knockdown
    sta scr5
SRH_out:
    plx
    plp
    jml ChoiHitFar                          ; Choi's darts (choi_air.asm)

; HitOne, before the damage is applied: scr0 = damage.  The rising contact
; on a victim still reeling from the first deals half (11 -> 5 in the
; arcade).  Keeps X/Y and P.
SaisyuRiseDmgFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    jsr SaisyuOniyaki
    bcc SRD_out
    lda FP+F_FRAME,x
    cmp #SAI_RISE.w
    bcc SRD_out
    ldx vofs
    lda FP+F_Y,x
    bne SRD_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    bne SRD_out
    lsr scr0
SRD_out:
    plx
    plp
    jml DoomChainDmgFar                     ; Dr. Doom's normal chains
.ENDS

; Dr. Doom is the only fighter whose normals run into one another freely
; (NORMAL_COMBO_EASE), so a chain of them alone could take the whole bar.  Each
; normal that lands on a victim still reeling from the previous one deals at
; most half of what that one took, down to 2% of the life bar.  An opening
; normal, a jump-in before the first ground normal and every special or super
; keep their damage; a special or a projectile in between ends the chain
; (ProjHalfLifeFar clears it for the shots).
.DEFINE DOOM_CHAIN  $53BC                   ; word/side (+$40): damage of the last
                                            ;   chained normal, 0 = no chain
.DEFINE DOOM_FLOOR  MAXHP/50                ; 2%

.SECTION "DoomChain" FREE
; HitOne (tail of SaisyuRiseDmgFar), before the damage is applied: scr0 =
; damage.  Keeps X/Y and P.  His normals have one contact each (no close
; clips), so every contact here is a new move.
DoomChainDmgFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    ldx aofs
    lda FP+F_CHAR,x
    cmp #CharDrdoom.w
    bne DCD_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_PUNCH.w
    bcc DCD_clear
    cmp #(S_SKICK+1).w
    bcc DCD_ground
    cmp #S_CPUNCH.w
    bcc DCD_clear
    cmp #S_APUNCH.w
    bcc DCD_ground
    cmp #(S_ASKICK+1).w
    bcs DCD_clear
    jsr DoomChainLive                       ; air normal: goes on with a chain,
    bcc DCD_clear                           ;   never starts one
    lda.w DOOM_CHAIN,x
    beq DCD_out
    bra DCD_half
DCD_ground:
    jsr DoomChainLive
    bcc DCD_store
    lda.w DOOM_CHAIN,x
    beq DCD_store
DCD_half:
    lsr a
    cmp #DOOM_FLOOR.w
    bcs +
    lda #DOOM_FLOOR.w
+   cmp scr0
    bcs DCD_store                           ; it already deals less
    sta scr0
DCD_store:
    lda scr0
    sta.w DOOM_CHAIN,x
    bra DCD_out
DCD_clear:
    stz.w DOOM_CHAIN,x
DCD_out:
    plx
    plp
    rtl

; C = 1 when this contact goes on with the combo, by the rule of the HITS
; counter (ComboBump).  X = aofs on exit, clobbers A.
DoomChainLive:
    .ACCU 16
    .INDEX 16
    ldx vofs
    lda FP+F_STATE,x
    ldx aofs
    and #$00FF.w
    cmp #S_HIT.w
    beq DCL_yes
    cmp #S_DOWN.w
    beq DCL_yes
    lda.w combohit,x                        ; run still open: covers the grace and
    and #$00FF.w                            ;   the very frame the victim recovers
    bne DCL_yes                             ;   (combotmr is armed only later)
    clc
    rts
DCL_yes:
    sec
    rts
.ENDS
