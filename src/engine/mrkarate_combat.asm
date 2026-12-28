; Mr. Karate's native contact sequences and airborne casts. No other
; fighter changes behavior. Two hardware effect slots serve a queued volley.
.DEFINE MKC_ACTIVE  $F1D0
.DEFINE MKC_OWNER   $F1D1
.DEFINE MKC_LEFT    $F1D2
.DEFINE MKC_TOTAL   $F1D3
.DEFINE MKC_ACC     $F1D4
.DEFINE MKC_BUDGET  $F1D5
.DEFINE MKC_CLOCK   $F1D6
.DEFINE MKC_AGE     $F1D7                 ; word, bounded fail-safe
.DEFINE MKC_HITS    $F1D9
.DEFINE MKC_DAMAGE  $F1DA                ; word, actual HP removed
.DEFINE MKC_SHOTS   $F1DC                ; word, successful launches
.DEFINE MKC_THROW   $F1DE                ; 1 = 15-hit throw follow-up pending
.DEFINE MKB_KIND    $F1F0                ; two effect slots, 5 or 50
.DEFINE MKB_SERIAL  $F1F2
.DEFINE MKA_FLAG    $F200                ; fields indexed by fofs (0/$40)
.DEFINE MKA_HEIGHT  $F202                ; word, airborne cast height
.DEFINE MKA_HOLD    $1000                ; 16 px: highest safe air-cast altitude
.DEFINE MKQ_LEFT    $F204
.DEFINE MKQ_CD      $F205
.DEFINE MKQ_SID     $F206                ; native launch state
.DEFINE MKQ_VX      $F208
.DEFINE MKQ_DMG     $F20A
.DEFINE MKQ_GUARD   $F20C
.DEFINE MKQ_TTL     $F20E
.DEFINE MKQ_SERIAL  $F210
.DEFINE MKQ_CLAIM   $F211
.DEFINE MKQ_LATCH   $F212
.DEFINE MKQ_STEP    $F214               ; Doom volley: index of the next shot
.DEFINE MKQ_KIND    $F215               ; Doom volley: 1 Hidden Missiles, 2 super, 3 MAX super
.DEFINE MKW_VX     $F280
.DEFINE MKW_DMG    $F282
.DEFINE MKW_GUARD  $F284
.DEFINE MKW_FOFS   $F286
.DEFINE MKW_SID    $F288
.DEFINE MKW_SLOT   $F28A

.BASE $00
; This block used to sit at bank 64 $7908, right after CloseNormalProfiles.
; Dr. Doom's close-normal profile grew that table past $7988 and left no
; room before bank 64's $8000 boundary, so the whole combat helper moves to
; a free section in the FastROM bank (the engine reaches it with jsl/jml).
.BANK 64 SLOT 0
.ORGA $7908
.SECTION "MrKarateCombat" FORCE
.INCLUDE "gen_fight/mrkarate_kind.inc"

MkCombatResetFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    ldx #0
-   stz.w MKC_ACTIVE,x
    inx
    inx
    cpx #$30.w
    bcc -
    ldx #0
-   stz.w MKA_FLAG,x
    inx
    inx
    cpx #$80.w
    bcc -
    stz.w INTRO_DUCK
    plx
    plp
    rtl

; X16 = fighter. Carry set for the MSU form; preserves A16 and Y16.
MkIsFighter:
    pha
    sep #$20
    .ACCU 8
    lda.b msuok
    beq MKIF_no
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,x
    cmp #CharMrkarate.w
    bne MKIF_no16
    pla
    sec
    rts
MKIF_no:
    rep #$20
    .ACCU 16
MKIF_no16:
    pla
    clc
    rts

; A16 = native sid -> A16 = 0, 5, 50. Preserve X/Y.
; Callers must branch on an explicit `cmp #0.w`: relying on the flag left by
; this routine silently took the native/other path at the spawn hook.
MkKind:
    phx
    cmp #119.w
    bcs MKK_none
    tax
    lda.l MkMoveKind,x
    and #$00FF.w
    plx
    rts
MKK_none:
    lda #0
    plx
    rts

; Called before EnterState commits A16. A ground cast made in the air
; holds a low altitude, then returns through the ordinary jump/landing
; state machine. Knockback and KO always cancel the hold.
;
; The source animations are ground clips, so every hitbox and projectile
; leaves at the fighter's feet altitude.  Holding the actual jump height
; (up to 125 px on a D,U jump) put the attacks over a standing victim and
; made the air Ryuu Geki Ken fly above everybody: the projectile vertical
; window is only +/-36 px around the torso, and the melee Clsn1 leaves the
; fighter's axis.  Clamp the latched altitude to 16 px, the highest value
; that still connects against both standing and crouching victims.  The
; cast keeps hovering above the floor (still an air move) and lands
; normally when the animation ends.
MkCombatEnterFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ; Orochi's Oomiwa (sids 85/86 and the MAX 59) turns the stage white for
    ; the duration of the move.  A = sid, X = fofs.
    pha
    cmp #59.w
    beq OWE_check
    cmp #85.w
    beq OWE_check
    cmp #86.w
    beq OWE_check
    cmp #92.w
    beq OWE_intro
    bne OWE_done
OWE_check:
    ldx fofs
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,x                      ; descriptor address, not roster id
    cmp #CharOrochi.w
    sep #$20
    .ACCU 8
    bne OWE_restore8
    lda #72
    sta.l WHITEFX
    sta.l WHITEFX_TOTAL
    bra OWE_restore8
OWE_intro:
    ; Orochi's boss entrance: S_INTRO (92) is the get-up animation that
    ; follows the landing.  Shake the stage under it; MkNormalIntro clears
    ; the quake when the FIGHT banner starts, so it never leaks into the
    ; round.
    ldx fofs
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,x
    cmp #CharOrochi.w
    sep #$20
    .ACCU 8
    bne OWE_restore8
    lda #50
    sta.b shaketmr
    lda #4
    sta.b shakeamp
    bra OWE_restore8
OWE_restore8:
    rep #$20
    .ACCU 16
OWE_done:
    pla
    ldx fofs
    jsr MkIsFighter
    bcs +
    rtl
+   pha
    jsr MkKind
    cmp #0.w                            ; branch on the value, not on flags
    beq MKEN_other                      ;   left by a far subroutine
    sep #$20
    .ACCU 8
    stz.w MKQ_LATCH,x
    rep #$20
    .ACCU 16
    lda FP+F_Y,x
    beq MKEN_restore
    sep #$20
    .ACCU 8
    lda.w MKA_FLAG,x
    bne MKEN_restore8
    lda #1
    sta.w MKA_FLAG,x
    rep #$20
    .ACCU 16
    lda FP+F_Y,x
    cmp #MKA_HOLD.w
    bcc MKEN_latch                      ; already low: keep the real height
    lda #MKA_HOLD.w                     ; high cast: operate at a hittable
    sta FP+F_Y,x                        ;   altitude instead of the apex
MKEN_latch:
    sta.w MKA_HEIGHT,x
    stz FP+F_VY,x
    bra MKEN_restore
MKEN_other:
    pla
    cmp #118.w                          ; contact-loop animation
    beq MKEN_ret
    pha
    cmp #S_STAND.w
    beq MKEN_neutral
    cmp #S_CROUCH.w
    beq MKEN_neutral
    cmp #S_LAND.w
    beq MKEN_neutral
    cmp #S_HIT.w
    beq MKEN_clear
    cmp #S_DOWN.w
    beq MKEN_clear
    cmp #S_JUMP.w
    beq MKEN_clear
    bra MKEN_restore
MKEN_neutral:
    sep #$20
    .ACCU 8
    lda.w MKA_FLAG,x
    beq MKEN_restore8
    stz.w MKA_FLAG,x
    rep #$20
    .ACCU 16
    lda.w MKA_HEIGHT,x                  ; recover even after a source PosSet
    sta FP+F_Y,x
    stz FP+F_VY,x
    beq MKEN_restore
    pla
    lda #S_JUMP.w
    rtl
MKEN_clear:
    sep #$20
    .ACCU 8
    stz.w MKA_FLAG,x
MKEN_restore8:
    rep #$20
    .ACCU 16
MKEN_restore:
    pla
MKEN_ret:
    rtl

; Fallback for posture-mismatched command rows: only Mr. Karate's actual
; special/super targets become usable in the air. No airborne walk/throw.
MkAirCommandFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    ldx fofs
    jsr MkIsFighter
    bcc MKAC_no
    lda FP+F_Y,x
    beq MKAC_no
    iny
    iny
    iny
    lda [boxp],y
    and #$00FF.w
    jsr MkKind
    cmp #0.w
    beq MKAC_no
    ply
    plx
    sep #$20
    .ACCU 8
    sec
    rtl
MKAC_no:
    ply
    plx
    sep #$20
    .ACCU 8
    clc
    rtl

; Post-physics: source ground specials may set Pos Y=0 or jump. Keep the
; airborne cast steady only until its finite animation/transition ends.
MkAirRestoreFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    sep #$20
    .ACCU 8
    lda.w MKA_FLAG,x
    beq MKAR_done
    rep #$20
    .ACCU 16
    lda FP+F_STATE,x
    and #$00FF.w
    jsr MkKind
    cmp #0.w
    beq MKAR_done16
    lda.w MKA_HEIGHT,x
    sta FP+F_Y,x
    stz FP+F_VY,x
    lda FP+F_STIME,x
    cmp #240.w
    bcc MKAR_done16
    lda #S_STAND.w                      ; EnterState redirects this to falling
    jsl MkCombat_EnterState
MKAR_done16:
    sep #$20
    .ACCU 8
MKAR_done:
    rtl

; Capture-mode fighters animate without AI, source velocity, re-armed
; HitDefs or source TargetLifeAdd. The first valid contact owns the combo.
MkFighterTickFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MKC_ACTIVE
    and #$00FF.w
    beq MKFT_normal
    ldx fofs
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda #8
    sta FP+F_HTIMER,x
    inc FP+F_STIME,x
    txa
    sep #$20
    .ACCU 8
    cmp.w MKC_OWNER
    bne MKFT_animate
    lda FP+F_FTICK,x
    cmp #1
    bne MKFT_animate
    lda FP+F_FRAME,x
    inc a
    cmp FP+F_NFR,x
    bcc MKFT_animate
    rep #$20
    .ACCU 16
    lda #118.w
    jsl MkCombat_SetAnimSlot
    sec
    rtl
MKFT_animate:
    rep #$20
    .ACCU 16
    jsl MkCombat_AnimTick
    rep #$20
    .ACCU 16
    sec
    rtl
MKFT_normal:
    ldx fofs
    lda FP+F_SFRZ,x                     ; the opponent's super flash: hold the
    and #$00FF.w                        ;   pose and the hitstun
    bne +
    clc
    rtl
+   sep #$20
    .ACCU 8
    dec FP+F_SFRZ,x
    rep #$20
    .ACCU 16
    jsl MkCombat_PushHist               ; motions keep being read
    rep #$30
    .ACCU 16
    .INDEX 16
    sec
    rtl

; ActTab op30: SuperPause with movetime.  The opponent holds for `arg` ticks
; while this fighter's flash plays.  A bound or locked opponent is being posed
; by the super itself: C=1 asks the caller for the old global pause.
SuperFreezeFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda fofs
    eor #FP2OFS.w
    tax
    sep #$20
    .ACCU 8
    lda FP+F_GRAB,x
    bne SFF_global
    lda FP+F_LOCK,x
    bmi SFF_global
    lda FP+F_STATE,x
    cmp #S_VSHAKE.b
    bcc SFF_free
    cmp #S_BLAND.b
    bcc SFF_global
SFF_free:
    lda scr6+1
    cmp FP+F_SFRZ,x                     ; a cancel may already hold it longer
    bcc +
    sta FP+F_SFRZ,x
+   ldx fofs
    clc
    rtl
SFF_global:
    ldx fofs
    sec
    rtl

; Successful melee contact, after guard/parry checks and before ordinary
; damage. Carry set when Mr. Karate's contact sequence replaces the HitDef.
MkMeleeContactFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx aofs
    jsr MkIsFighter
    bcc MKMC_no
    lda FP+F_STATE,x
    and #$00FF.w
    jsr MkKind
    cmp #0.w
    beq MKMC_no
    jsr MkContactStart
    rep #$20
    .ACCU 16
    sec
    rtl
MKMC_no:
    rep #$20
    .ACCU 16
    clc
    rtl

; Successful projectile contact, after guard. Each volley has one contact
; owner: later members cannot multiply a fifty-hit super into 150 hits.
MkProjectileContactFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    stx.w MKW_SLOT
    lda.w SPARKS+SPK_ATTR,x
    and #$0040.w
    sta aofs
    eor #FP2OFS.w
    sta vofs
    ldx aofs
    jsr MkIsFighter
    bcc MKPC_no
    ldx.w MKW_SLOT
    cpx #SPK_SIZE.w
    lda #0
    bcc +
    inc a
+   tay
    lda.w MKB_KIND,y
    and #$00FF.w
    beq MKPC_no
    pha
    sep #$20
    .ACCU 8
    lda.w MKB_SERIAL,y
    ldx aofs
    cmp.w MKQ_CLAIM,x
    beq MKPC_claimed
    sta.w MKQ_CLAIM,x
    lda.w MKC_ACTIVE
    bne MKPC_claimed
    rep #$20
    .ACCU 16
    pla
    jsr MkContactStart
    bra MKPC_consume
MKPC_claimed:
    rep #$20
    .ACCU 16
    pla
MKPC_consume:
    ldx.w MKW_SLOT
    stz.w SPARKS+SPK_ANIM,x
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    sec
    rtl
MKPC_no:
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    plx
    clc
    rtl

; A16 = 5, 15 or 50. Begin only after actual unguarded overlap. First impact
; and each follow-up use the same fractional budget, including zero-HP
; contacts in a 48-HP/50-hit super. Never round 50 hits up to 50 damage.
MkContactStart:
    sep #$20
    .ACCU 8
    sta.w MKC_TOTAL
    sta.w MKC_LEFT
    cmp #15
    beq MCS_throw
    cmp #50
    lda #9                              ; prototype 60/1000 -> 9 HP per volley
    bcc MCS_small
    lda #48.b                           ; super: 48 HP over 50 contacts (the
                                        ;   144-HP prototype's third, not
                                        ;   MAXHP/3 -- this bar is 200 HP)
    bra MCS_budget
MCS_small:
    sta.w MKC_BUDGET
    bra MCS_owner
MCS_throw:
    lda #40.b                           ; same -40 HP as the normal throw
MCS_budget:
    sta.w MKC_BUDGET
MCS_owner:
    lda aofs
    sta.w MKC_OWNER
    lda #1
    sta.w MKC_ACTIVE
    stz.w MKC_ACC
    stz.w MKC_HITS
    stz.w MKC_CLOCK
    stz.b pausecnt
    rep #$20
    .ACCU 16
    stz.w MKC_DAMAGE
    stz.w MKC_AGE
    ldx aofs
    stx fofs
    stz FP+F_GRAB,x
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda #118.w
    jsl MkCombat_EnterState
    rep #$20
    .ACCU 16
    lda.w MKC_OWNER
    and #$00FF.w
    sta aofs
    eor #FP2OFS.w
    sta vofs
    jsr MkImpact
    ldx vofs
    stx fofs
    stz FP+F_GRAB,x
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda #S_HIT.w
    jsl MkCombat_EnterState
    rep #$20
    .ACCU 16
    rts

; Consume one real impact, maintain combo/hitstun, apply absolute bounded
; damage (practice keeps HP). Defensive MAX/counter scaling is bypassed.
MkImpact:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MKC_OWNER
    and #$00FF.w
    sta aofs
    eor #FP2OFS.w
    sta vofs
    sep #$20
    .ACCU 8
    lda.w MKC_ACC
    clc
    adc.w MKC_BUDGET
    sta.w MKC_ACC
    stz.b scr0
MKI_divide:
    lda.w MKC_ACC
    cmp.w MKC_TOTAL
    bcc MKI_divided
    sec
    sbc.w MKC_TOTAL
    sta.w MKC_ACC
    inc.b scr0
    bra MKI_divide
MKI_divided:
    lda.b scr0
    rep #$20
    .ACCU 16
    and #$00FF.w
    sta scr0
    lda.w G_MODE
    and #$00FF.w
    cmp #5
    beq MKI_count
    ldx vofs
    lda FP+F_HP,x
    sec
    sbc scr0
    bcs +
    lda #0
+   sta FP+F_HP,x
    lda.w MKC_DAMAGE
    clc
    adc scr0
    sta.w MKC_DAMAGE
MKI_count:
    jsl MkCombat_ComboBump
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MKC_OWNER
    and #$00FF.w
    sta aofs
    eor #FP2OFS.w
    sta vofs
    tax
    lda #12
    sta FP+F_HTIMER,x
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0
    lda FP+F_Y,x
    xba
    and #$00FF.w
    sta scr1
    lda #(GROUND_Y-40).w
    sec
    sbc scr1
    sta scr1
    lda #SPARK_ANIM_HIT.w
    jsl MkCombat_SparkSpawnAt
    sep #$20
    .ACCU 8
    lda #SFX_HIT_LIGHT.b
    jsl MkCombat_SfxPlay
    sep #$20
    .ACCU 8
    inc.w MKC_HITS
    dec.w MKC_LEFT
    lda #4
    sta.w MKC_CLOCK
    rep #$20
    .ACCU 16
    rts

MkRelease:
    sep #$20
    .ACCU 8
    stz.w MKC_ACTIVE
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MKC_OWNER
    and #$00FF.w
    sta aofs
    eor #FP2OFS.w
    sta vofs
    tax
    stx fofs
    stz FP+F_GRAB,x
    lda #S_DOWN.w
    jsl MkCombat_EnterState
    rep #$20
    .ACCU 16
    ldx vofs
    lda #-$0300.w
    sta FP+F_VY,x
    lda #30
    sta FP+F_HTIMER,x
    ldx aofs
    stx fofs
    stz FP+F_GRAB,x
    stz FP+F_VX,x
    stz FP+F_VY,x
    lda FP+F_Y,x
    beq +
    lda #S_JUMP.w
    bra ++
+   lda #S_STAND.w
++  jsl MkCombat_EnterState
    ; The 15-hit throw follow-up ends with the normal throw launch instead
    ; of the generic knockdown: the victim goes airborne only after the
    ; Hien Shippuu Kyaku combo, matching the source throw's release.
    sep #$20
    .ACCU 8
    lda.w MKC_THROW
    beq MKR_no_throw
    stz.w MKC_THROW
    rep #$20
    .ACCU 16
    ldx vofs
    lda #S_VTHROW.w
    jsl MkCombat_EnterState
    rep #$20
    .ACCU 16
    ldx vofs
    lda #-$0680.w                      ; -6.5 px/tick launch
    sta FP+F_VY,x
    lda #30
    sta FP+F_HTIMER,x
    ldx aofs
    lda FP+F_FACING,x
    bmi MKR_throw_left
    lda #$0480.w                       ; 4.5 px/tick away from the thrower
    bra MKR_throw_store
MKR_throw_left:
    lda #-$0480.w
MKR_throw_store:
    ldx vofs
    sta FP+F_VX,x
MKR_no_throw:
    rep #$20
    .ACCU 16
    rts

; One visit per live frame; pause/join menus run before this hook. First
; contact pins the victim without teleporting, so dodged/blocked casts fail.
MkCombatTickFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.b pausecnt
    and #$00FF.w
    beq +
    sep #$20
    .ACCU 8
    rtl
+   lda.b fofs
    pha
    jsr MkVolleyTick
    sep #$20
    .ACCU 8
    lda.w MKC_ACTIVE
    beq MKCT_done
    rep #$20
    .ACCU 16
    inc.w MKC_AGE
    lda.w MKC_OWNER
    and #$00FF.w
    tax
    lda FP+F_HP,x
    beq MKCT_release
    txa
    eor #FP2OFS.w
    tax
    lda FP+F_HP,x
    beq MKCT_release
    lda.w MKC_AGE
    cmp #240.w
    bcs MKCT_release
    sep #$20
    .ACCU 8
    lda.w MKC_CLOCK
    beq MKCT_hit
    dec.w MKC_CLOCK
    bne MKCT_done
MKCT_hit:
    jsr MkImpact
    sep #$20
    .ACCU 8
    lda.w MKC_LEFT
    bne MKCT_done
MKCT_release:
    jsr MkRelease
MKCT_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    sta fofs
    sep #$20
    .ACCU 8
    rtl

; Preserve the native caller's vx, damage/sound and guard row. A queued
; member reuses the launch row even after the fighter has recovered.
MkProjectileSpawnFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #0                              ; a fresh shot of any character must not
    sta.w RT_PROJSTORM                  ;   inherit the Marokare storm or the
    sta.w RT_PROJDEATH                  ;   death-combo mode (both slots)
    ldx fofs
    jsr MkIsFighter
    bcs MKPS_karate
    jml DoomSpawnGateFar               ; Doom's queued shots, else native spawn
MKPS_karate:
    lda scr0
    sta.w MKW_VX
    lda scr1
    sta.w MKW_DMG
    lda scr3
    sta.w MKW_GUARD
    lda fofs
    sta.w MKW_FOFS
    lda FP+F_STATE,x
    and #$00FF.w
    sta.w MKW_SID
    jsr MkKind
    cmp #0.w
    beq MKPS_normal
    sep #$20
    .ACCU 8
    lda.w MKQ_LATCH,x
    bne MKPS_duplicate
    lda #1
    sta.w MKQ_LATCH,x
    inc.w MKQ_SERIAL,x
    lda.w MKQ_SERIAL,x
    bne +
    inc.w MKQ_SERIAL,x                  ; serial zero means no claim
+   lda #0
    sta.w MKQ_CLAIM,x
    lda #3
    sta.w MKQ_LEFT,x
    lda #0
    sta.w MKQ_CD,x
    rep #$20
    .ACCU 16
    lda #240.w
    sta.w MKQ_TTL,x
    lda.w MKW_SID
    sta.w MKQ_SID,x
    lda.w MKW_VX
    sta.w MKQ_VX,x
    lda.w MKW_DMG
    sta.w MKQ_DMG,x
    lda.w MKW_GUARD
    sta.w MKQ_GUARD,x
    jsr MkLaunchQueued
    rtl
MKPS_duplicate:
    rep #$20
    .ACCU 16
    clc
    rtl
MKPS_normal:
    lda.w MKW_VX
    sta scr0
    lda.w MKW_DMG
    sta scr1
    lda.w MKW_GUARD
    sta scr3
    jml MkNativeProjSpawnFar

; X16 = side. Failed allocation keeps the member pending and retries; a
; full slot is never evicted. At most two actual projectiles exist at once.
MkLaunchQueued:
    rep #$30
    .ACCU 16
    .INDEX 16
    stx fofs
    phx
    lda FP+F_STATE,x
    pha
    lda.w MKQ_SID,x
    sta FP+F_STATE,x
    lda.w MKQ_VX,x
    sta scr0
    lda.w MKQ_DMG,x
    sta scr1
    lda.w MKQ_GUARD,x
    sta scr3
    jsl MkNativeProjSpawnFar
    php
    stx.w MKW_SLOT
    rep #$30
    .ACCU 16
    .INDEX 16
    plp
    bcc MKL_failed
    pla
    ldx fofs
    sta FP+F_STATE,x
    plx
    inc.w MKC_SHOTS
    sep #$20
    .ACCU 8
    dec.w MKQ_LEFT,x
    lda #12
    sta.w MKQ_CD,x
    rep #$20
    .ACCU 16
    lda.w MKQ_SID,x
    jsr MkKind
    pha
    lda.w MKQ_SERIAL,x
    and #$00FF.w
    pha
    lda FP+F_Y,x
    xba
    and #$00FF.w
    sta scr2
    ldx.w MKW_SLOT
    ; The contact controller owns all repeats; disable generic super pins.
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    and #$FE.b
    sta.w SPARKS+SPK_ATTR,x
    rep #$20
    .ACCU 16
    lda #0
    cpx #SPK_SIZE.w
    bcc +
    inc a
+   tay
    sep #$20
    .ACCU 8
    lda #0
    sta.w RT_PROJHITS,y
    rep #$20
    .ACCU 16
    pla
    sep #$20
    .ACCU 8
    sta.w MKB_SERIAL,y
    rep #$20
    .ACCU 16
    pla
    sep #$20
    .ACCU 8
    sta.w MKB_KIND,y
    rep #$20
    .ACCU 16
    lda scr2
    beq +
    lda #GROUND_Y.w
    sec
    sbc.w FSC_TORSO
    sec
    sbc scr2
    sta.w SPARKS+2,x                    ; cast height follows the aerial user
+   jsl DoomVolleyAfterFar              ; Dr. Doom: per-shot clip/vector/TTL
    sec
    rts
MKL_failed:
    rep #$30
    .ACCU 16
    .INDEX 16
    pla
    ldx fofs
    sta FP+F_STATE,x
    plx
    sep #$20
    .ACCU 8
    lda #3
    sta.w MKQ_CD,x
    rep #$20
    .ACCU 16
    clc
    rts

MkVolleyTick:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    jsr MKVT_side
    ldx #FP2OFS.w
    jsr MKVT_side
    rep #$20
    .ACCU 16
    rts
MKVT_side:
    sep #$20
    .ACCU 8
    lda.w MKQ_LEFT,x
    beq MKVT_done
    rep #$20
    .ACCU 16
    lda FP+F_HP,x
    beq MKVT_clear
    lda.w MKQ_TTL,x
    beq MKVT_clear
    dec.w MKQ_TTL,x
    sep #$20
    .ACCU 8
    lda.w MKQ_CD,x
    beq MKVT_launch
    dec.w MKQ_CD,x
    bne MKVT_done
MKVT_launch:
    jsr MkLaunchQueued
    rep #$20
    .ACCU 16
    rts
MKVT_clear:
    sep #$20
    .ACCU 8
    stz.w MKQ_LEFT,x
MKVT_done:
    rep #$20
    .ACCU 16
    rts
; Per-contact damage for Orochi's Marokare storm.  X = spark slot base,
; Y = victim offset, scr4 = the ProjTab damage already loaded.  RT_PROJDEATH
; marks the low-HP MAX (80% death combo): 3 per contact plus one extra on the
; last ten, so 50 contacts remove exactly 160 HP.
MkMaroDamageFar:
    php
    rep #$20
    .ACCU 16
    phx
    phy
    sep #$20
    .ACCU 8
    txa                                 ; spark slot offset -> 0/1 index
    cmp #SPK_SIZE.b
    bcc MMD_idx0
    lda #1
    bra MMD_hasidx
MMD_idx0:
    lda #0
MMD_hasidx:
    tay
    lda.w RT_PROJDEATH,y
    beq MMD_out
    rep #$20
    .ACCU 16
    lda #3
    sta scr4
    sep #$20
    .ACCU 8
    lda.w RT_PROJHITS,y                 ; remaining 10..1 = the last ten
    cmp #11.b
    bcs MMD_out8
    inc.b scr4
MMD_out8:
    rep #$20
    .ACCU 16
MMD_out:
    ply
    plx
    plp
    rtl
.ENDS

.ORGA $52A0                         ; gap after CloseNormalCode ($5292)
.SECTION "MrKarateProjectile" FORCE
MkNativeProjSpawnFar:
    rep #$20
    .ACCU 16
    ldx #0
    lda.w SPARKS+SPK_ANIM,x
    beq +
    ldx #SPK_SIZE
    lda.w SPARKS+SPK_ANIM,x
    beq +
    ; A projectile may evict a cosmetic spark, but never another active
    ; projectile. This prevents a hitbox from silently disappearing.
    ldx #0
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    bpl PS_slot
    ldx #SPK_SIZE
    lda.w SPARKS+SPK_ATTR,x
    bpl PS_slot
    rep #$20
    .ACCU 16
    inc.w RT_PROJDROP
    clc
    rtl
PS_slot:
    phx
    sep #$20
    .ACCU 8
    txa                                 ; spark slot offset -> 0/1 index
    cmp #SPK_SIZE.b
    bcc PS_idx0
    lda #1
    bra PS_hasidx
PS_idx0:
    lda #0
PS_hasidx:
    tay
    lda #0
    sta.w RT_PROJSTORM,y                ; a reused slot must not inherit the
    sta.w RT_PROJDEATH,y                ;   Marokare storm/death-combo mode
    plx
    rep #$20
    .ACCU 16
+   ldy fofs
    lda FP+F_X,y                        ; positions are 8.8 fixed point
    pha
    lda FP+F_FACING,y
    bmi +                               ; left-facing: spawn left of caster
    pla
    clc
    adc.w FSC_PROJX
    bra ++
+   pla
    sec
    sbc.w FSC_PROJX
++  xba                                ; sparks are stored in screen pixels
    and #$00FF.w
    sta.w SPARKS,x
    lda FP+F_Y,y                        ; convert world height to screen Y
    xba
    and #$00FF.w
    sta scr2
    lda #GROUND_Y.w
    sec
    sbc scr2
    sec
    sbc.w FSC_TORSO                     ; mid torso, ~40px above the floor
    sta.w SPARKS+2,x
    rep #$20
    .ACCU 16
    phx
    ldx #sptr.w
    ldy #CH_PROJFXTAB.w
    jsl MkCombat_CharPtr                         ; char-specific anim pointer table
    plx                                 ; restore spark slot base
    sep #$20
    .ACCU 8
    lda #:ProjFxGlobal
    sta sptr+2
    rep #$20
    .ACCU 16
    lda.w RT_PROJAIR                    ; per-shot override (air Shippuu Ken)
    and #$00FF.w
    beq PS_readmode
    lda #2.w
    bra PS_havemode
PS_readmode:
    ; ProjFxTab header: .dw primary anim, .dw alternate anim, .db height.
    ; The height byte is always at offset 4; reading offset 2 here would
    ; pick the low byte of the second anim pointer (non-zero), which sent
    ; every primary shot to the floor (hadouken at GROUND_Y instead of the
    ; caster's torso).  Ground rows keep mode 1 and are unaffected.
    ldy #4
    lda [sptr],y                        ; spawn-height mode
    and #$00FF.w                        ;   0 = caster torso, 1 = floor,
PS_havemode:
    beq +                               ;   2 = fixed upper torso (air shots)
    cmp #2.w
    bne PS_ground
    lda.w FSC_HIGHY                     ; airborne throw: keep the ball at a
    sta.w SPARKS+2,x                    ;   height a standing victim can hit
    bra +
PS_ground:
    lda #GROUND_Y.w
    sta.w SPARKS+2,x
+
    sep #$20
    .ACCU 8
    lda #90.b                           ; normal projectile lifetime
    sta.w SPARKS+SPK_TTL,x
    rep #$20
    .ACCU 16
    jsl ProjBallisticSetup              ; per-shot offset / high-drop profile
    ldy #0
    lda.w RT_PROJFX2                    ; 0 = primary ProjFxAnim,
    and #$0001.w                        ; 1 = the alternate geyser clip
    beq +
    ldy #2
+   lda [sptr],y
    sta.w SPARKS+SPK_ANIM,x
    ; Yuki's Kusanagi super (sid 89) draws Kyo in the alternate clip.  Against
    ; Kyo himself that would duplicate the opponent, so fall back to the
    ; primary clip -- the visible shot the super used to draw -- instead of
    ; hiding it.  Hitbox, damage and guard are untouched.
    ldy fofs
    lda FP+F_STATE,y
    and #$00FF.w
    cmp #89
    bne PS_kyo_done
    lda FP+F_CHAR,y
    cmp #CharYuki
    bne PS_kyo_done
    lda fofs
    eor #FP2OFS.w
    tay
    lda FP+F_CHAR,y
    cmp #CharKyo
    beq PS_kyo_primary
    cmp #CharKyonests
    beq PS_kyo_primary
    cmp #CharKyoash
    bne PS_kyo_done
PS_kyo_primary:
    ldy #0
    lda [sptr]
    sta.w SPARKS+SPK_ANIM,x
PS_kyo_done:
    ; Per-sid clip tables: Dr. Doom's borrowed shots and Rugal's Kaiser
    ; Wave.  Every clip lives in the shared ProjFx bank, so only the 16-bit
    ; anim pointer changes.  Entry flags bit0 = fire away from the caster
    ; (backwards projectile).
    sep #$20
    .ACCU 8
    stz scr5                            ; default: forward shot
    rep #$20
    .ACCU 16
    ldy fofs
    lda FP+F_CHAR,y
    phx
    ldx #0
-   cmp.l PS_ClipChars,x
    beq PS_clip_have
    inx
    inx
    inx
    inx
    inx
    cpx #(PS_ClipChars_End-PS_ClipChars).w
    bcc -
    plx
    jmp PS_doomclip_done
PS_ClipChars:                           ; fighters with a clip per move
    .dw CharDrdoom, drdoomProjClipTab
    .db :drdoomProjClipTab
    .dw CharRugal, rugalProjClipTab
    .db :rugalProjClipTab
    .dw CharJoe, joeProjClipTab         ; MAX Screw Upper: the orange tornado
    .db :joeProjClipTab
    .dw CharLeona, leonaProjClipTab
    .db :leonaProjClipTab
    .dw CharKrauser, krauserProjClipTab
    .db :krauserProjClipTab
    .dw CharGeese, geeseProjClipTab
    .db :geeseProjClipTab
    .dw CharMrbig, mrbigProjClipTab
    .db :mrbigProjClipTab
    .dw CharKasumi, kasumiProjClipTab
    .db :kasumiProjClipTab
PS_ClipChars_End:
PS_clip_have:
    lda.l PS_ClipChars+2,x
    sta lptr
    sep #$20
    .ACCU 8
    lda.l PS_ClipChars+4,x
    sta lptr+2
    plx
    ldy fofs
    lda FP+F_STATE,y
    ora.w AM_CLIP                       ; $80: the row for a second object
    sta scr2
    ldy #0
PS_doomclip_loop:
    lda [lptr],y
    cmp #$FF.b
    beq PS_doomclip_miss
    cmp scr2
    beq PS_doomclip_hit
    iny
    iny
    iny
    iny
    bra PS_doomclip_loop
PS_doomclip_hit:
    iny
    lda [lptr],y                        ; flags: bit0 = backwards shot
    sta scr5
    iny
    rep #$20
    .ACCU 16
    lda [lptr],y
    sta.w SPARKS+SPK_ANIM,x
    bra PS_doomclip_done
PS_doomclip_miss:
    rep #$20
    .ACCU 16
PS_doomclip_done:
    sep #$20
    .ACCU 8
    lda.w FSC_PJBANK                    ; arcade or reduced clips
    sta.w SPARKS+SPK_BANK,x
    lda scr5
    and #$01.b
    beq PS_doomclip_fwd
    rep #$20
    .ACCU 16
    lda scr0                            ; negate the forward-relative speed
    eor #$FFFF.w
    inc a
    sta scr0
    ldy fofs                            ; and mirror the spawn behind Doom
    lda.w FSC_PROJX
    asl a
    xba
    and #$00FF.w
    sta scr2
    lda FP+F_FACING,y
    bmi PS_doomclip_backleft
    lda.w SPARKS,x
    sec
    sbc scr2
    sta.w SPARKS,x
    bra PS_doomclip_fwd16
PS_doomclip_backleft:
    lda.w SPARKS,x
    clc
    adc scr2
    sta.w SPARKS,x
PS_doomclip_fwd16:
    rep #$20
    .ACCU 16
    bra PS_doomclip_vx
PS_doomclip_fwd:
    rep #$20
    .ACCU 16
PS_doomclip_vx:
    lda scr0                            ; vx magnitude -> signed by facing
    ldy fofs
    lda FP+F_FACING,y
    bmi +
    lda scr0
    bra ++
+   lda scr0
    eor #$FFFF.w
    inc a
++  sta.w SPARKS+SPK_VX,x
    lda scr1                            ; dmg byte -> SPK_AY low
    and #$00FF.w
    sta.w SPARKS+SPK_AY,x
    sep #$20
    .ACCU 8
    lda scr1+1                          ; launch state's HitDef sound
    sta.w SPARKS+SPK_AY+1,x
    lda scr3                            ; per-shot guard mask (H/M/L/A<<4)
    sta.w SPARKS+SPK_GRD,x
    stz.w SPARKS+SPK_FIDX,x             ; begin at frame 0
    rep #$20
    .ACCU 16
    jsl ProjVyFixFar                    ; default vy=0; Benimaru strong arcs
    lda.w SPARKS+SPK_ANIM,x             ; anim rec: byte0 = nframes
    sta sptr
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_BANK,x
    sta sptr+2
    rep #$20
    .ACCU 16
    ldy #1                              ; first frame pointer -> ticks
    lda [sptr],y
    sta sptr
    sep #$20
    .ACCU 8
    lda [sptr]
    sta.w SPARKS+SPK_FTIM,x
    lda #$80.b                          ; projectile flag; OAM palette is per side
    ldy fofs
    cpy #FP2OFS.w                       ; Y remains 16-bit even with acc8
    bne +
    ora #$40.b                          ; owner = P2
+   sta.w SPARKS+SPK_ATTR,x
    sep #$20
    .ACCU 8
    lda.w RT_PROJFX2
    and #$01.b
    beq +
    rep #$20                            ; the alternates between these marks
    .ACCU 16                            ;   travel and repeat (Haoh Shikou Ken)
    lda.w SPARKS+SPK_ANIM,x
    cmp #ProjFxLoopStart.w
    bcc PS_oneshot
    cmp #ProjFxSolidStart.w
    bcs PS_oneshot
    sep #$20
    .ACCU 8
    bra +
PS_oneshot:
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    ora #$08.b                          ; bit3 = one-shot clip (no loop)
    sta.w SPARKS+SPK_ATTR,x
+   ldy fofs
    lda FP+F_FACING+1,y                 ; bit4: projectile art faces left
    bpl +
    lda.w SPARKS+SPK_ATTR,x
    ora #$10.b
    sta.w SPARKS+SPK_ATTR,x
+   lda scr5                            ; backwards shots face opposite way
    and #$01.b
    beq +
    lda.w SPARKS+SPK_ATTR,x
    eor #$10.b
    sta.w SPARKS+SPK_ATTR,x
+   ldy fofs
    lda FP+F_STATE,y                     ; remember whether the launch state
    jsl MkCombat_IsSpecialState                    ;   was a special/super (survivor)
    bcc PTS_idx0                          ; not a special: single-hit setup
    lda.w SPARKS+SPK_ATTR,x
    ora #$20.b                           ; bit5 = special/super projectile
    sta.w SPARKS+SPK_ATTR,x
    stz scr3                             ; spark slot -> 0/1 table index
    cpx #SPK_SIZE
    bcc PTS_idx0
    lda #1
    sta scr3
PTS_idx0:
    ldy scr3
    lda #0                               ; single-hit by default
    sta.w RT_PROJHITS,y
    sta.w RT_PROJCD,y
    sta.w RT_PROJHIT,x                   ; no contact yet: let the shot fly
    lda.w SPARKS+SPK_AY+1,x              ; reaction class 3 = measured: one
    cmp #$C0.b                           ;   contact that launches, or five
    bcc PTS_noclass                      ;   (bit7 of the damage)
    cmp #$FF.b                           ; no sound at all, not a class
    beq PTS_noclass
    lda.w SPARKS+SPK_AY,x
    bpl PTS_one
    and #$7F.b
    sta.w SPARKS+SPK_AY,x
    lda.w SPARKS+SPK_AY+1,x
    and #$3F.b
    sta.w SPARKS+SPK_AY+1,x
    brl PTS_multi5
PTS_one:
    brl PTS_notmulti
PTS_noclass:
    ldy fofs
    lda FP+F_STATE,y
    cmp #S_SUPPER.b                      ; 85..89 = super projectile:
    bcc PTS_chkiori                      ;   five sequential hits
    cmp #90.b
    bcs PTS_chkiori
    brl PTS_multi5
PTS_chkiori:
    ; Kyo's Orochinagi wave (sid 60) and the MAX Mushiki finisher flame
    ; (sid 121), for Kyo/Nests/Ash: the stationary flame burns through
    ; five contacts instead of vanishing on the first one.
    cmp #60.b
    beq PTS_kyo
    cmp #121.b
    bne PTS_iori
PTS_kyo:
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,y
    cmp #CharKyo.w
    beq PTS_kyo_yes
    cmp #CharKyonests.w
    beq PTS_kyo_yes
    cmp #CharKyoash.w
    beq PTS_kyo_yes
    sep #$20
    .ACCU 8
    brl PTS_notmulti
PTS_kyo_yes:
    sep #$20
    .ACCU 8
    brl PTS_multi5
PTS_nm_far:                               ; never fallen into: a long hop for
    brl PTS_notmulti                      ;   the short branches below
    ; Takuma's Haoh (sid 111) is a single heavy palm blast: its 5 px/tick
    ; shot crosses the victim, so the five-contact tail only landed one hit
    ; and the move stayed at 14 HP.  Leave it on the normal one-hit path.
PTS_iori:
    ; Iori's Ya Sakazuki (sids 106..108) is a stationary super pillar like
    ; Geese's storm: the arcade flame burns in place for several contacts,
    ; so it needs the same five-contact tail the 85..89 supers get.
    cmp #106.b
    bcc PTS_nm_far
    cmp #109.b
    bcs PTS_nm_far
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,y
    cmp #CharIori.w
    sep #$20
    .ACCU 8
    bne PTS_nm_far
PTS_multi5:
    lda #5
    ldy scr3
    sta.w RT_PROJHITS,y
    ; Orochi Marokare (87) / MAX (88): 25/50 full-screen contacts.  The MAX
    ; started at <=10% HP latches the 80% death-combo mode: 3 damage per
    ; contact and +1 on the last ten (40*3 + 10*4 = 160 = 80% of 200 HP).
    ldy fofs
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,y                      ; descriptor address, not roster id
    cmp #CharOrochi.w
    sep #$20
    .ACCU 8
    bne PTS_maro_done
    lda FP+F_STATE,y
    cmp #87.b
    beq PTS_maro25
    cmp #88.b
    bne PTS_maro_done
    lda #50
    bra PTS_maro_set
PTS_maro25:
    lda #25
PTS_maro_set:
    ldy scr3
    sta.w RT_PROJHITS,y
    sta.b scr4                           ; hit count survives the flag writes
    ; Full-screen contact: RT_PROJSTORM (ProjRadius) reaches every column
    ; and SPK_GRD bit0 keeps the tall hitbox, so jumps are hit too.  SPK_ATTR
    ; bits 1-2 are the bounce stage (TickSpark skips the hit test while they
    ; are set), so the storm/death flags get their own per-slot bytes.
    ldy scr3
    lda #1
    sta.w RT_PROJSTORM,y
    lda.w SPARKS+SPK_GRD,x
    ora #$01.b
    sta.w SPARKS+SPK_GRD,x
    ; Multi-hit storm: mark the shot so ProjHit bypasses the one-shot
    ; per-fall guard.  The S_DOWN + F_Y=0 check still refuses a victim
    ; lying on the floor, so the storm juggles a falling opponent without
    ; becoming an easy OTG.
    lda.w SPARKS+SPK_ATTR,x
    ora #$01.b
    sta.w SPARKS+SPK_ATTR,x
    ; The 50-contact storm outlives the generic 90-tick projectile cap.
    lda.b scr4
    asl a
    asl a
    clc
    adc #8
    sta.w SPARKS+SPK_TTL,x
    ; White stage for the whole storm: 8 in, hits*4 full, 8 out.
    lda.b scr4
    asl a
    asl a
    clc
    adc #16
    sta.l WHITEFX
    sta.l WHITEFX_TOTAL
    ; The super activation flash is still dimming the stage here and it
    ; rewrites COLDATA/CGADSUB every frame, which swallowed the storm's
    ; 8-tick white fade-in (the stage jumped straight to full white).  Drop
    ; it: the Marokare whiteout owns the stage from this frame on.
    lda #0
    sta.l SUPERFX
    sta.l SUPERFX_MODE
    sta.l SUPERFX_BLUE
    lda.b scr4
    cmp #50.b
    bne PTS_maro_done
    ldy fofs
    lda FP+F_HP,y
    cmp #21.b                            ; <= 20 HP = 10% of MAXHP 200
    bcs PTS_maro_done
    ldy scr3
    lda #1
    sta.w RT_PROJDEATH,y                 ; 80% death combo mode
    sep #$20
    .ACCU 8
    lda #3.b
    sta.w SPARKS+SPK_AY,x                ; +1 on the last ten in the hit path
    rep #$20
    .ACCU 16
PTS_maro_done:
    ; Geese's Raising Storm keeps the five-contact super tail but needs the
    ; tall anti-air column and the one-proj-per-fall exemption.  Geese's
    ; runtime F_CHAR is 253 (0xFD); the descriptor labels are 16-bit
    ; addresses, which is why the old cmp #CharGeese never matched.
    sep #$20
    .ACCU 8
    ldy fofs
    lda FP+F_CHAR,y
    cmp #253
    bne PTS_notstorm
    lda FP+F_STATE,y
    cmp #85
    beq PTS_storm
    cmp #86
    beq PTS_storm
    cmp #87
    bne PTS_notstorm
PTS_storm:
    lda.w SPARKS+SPK_GRD,x
    ora #$01.b
    sta.w SPARKS+SPK_GRD,x
PTS_notstorm:
    lda.w SPARKS+SPK_ATTR,x
    ora #$01.b
    sta.w SPARKS+SPK_ATTR,x
PTS_sakura_check:
    ; Sakura's Shinkuu travels far, so it lands 8 contacts (8 HP, MAX 12)
    ; instead of the generic five-contact super sequence.
    rep #$20
    .ACCU 16
    ldy fofs
    lda FP+F_CHAR,y
    cmp #CharSakura
    beq PTS_sak_char
    cmp #CharChin                         ; Gouran Enjin: a burst of small
    beq PTS_chin_char                     ;   gourd-breath shots
    cmp #CharSakuraclassic                ; classic outfit, same moves
    bne PTS_notmulti
PTS_sak_char:
    sep #$20
    .ACCU 8
    lda FP+F_STATE,y
    cmp #85
    beq PTS_sak_many
    cmp #86
    beq PTS_sak_many
    cmp #87
    beq PTS_sak_many
    brl PTS_notmulti
PTS_chin_char:
    ; Chin's super breath (1900/1910) fires a small shot every other
    ; element (AnimElem 4..26) after the big one: the arcade counter reads
    ; ~15 for the super (MAME A21), not the generic five.
    sep #$20
    .ACCU 8
    lda FP+F_STATE,y
    cmp #85
    beq PTS_chin_many
    cmp #86
    bne PTS_notmulti
PTS_chin_many:
    lda #15
    ldy scr3
    sta.w RT_PROJHITS,y
    bra PTS_notmulti
PTS_sak_many:
    lda #8
    ldy scr3
    sta.w RT_PROJHITS,y
PTS_notmulti:
+   rep #$20
    .ACCU 16
    sec
    rtl

; Called from AO_tlife for a negative TargetLifeAdd.  Mr. Karate's normal
; throw damage row (-40 HP at state 810 element 8) becomes a 15-hit Hien
; Shippuu Kyaku follow-up.  The same budget is reused, so the combo spends
; exactly the standard throw's energy before the victim is launched.
MkThrowComboFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_CHAR,x
    cmp #CharMrkarate.w
    bne MTC_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_TSEQ.w                       ; throw bind sequence (sid 75)
    bne MTC_no
    sep #$20
    .ACCU 8
    lda scr6+1
    bpl MTC_no8                         ; only the negative throw life row
    ldx scr5
    lda FP+F_GRAB,x
    bit #$01.b                          ; victim still bound to this fighter
    beq MTC_no8
    lda FP+F_OWNER,x
    cmp.b fofs
    bne MTC_no8
    rep #$20
    .ACCU 16
    lda fofs
    sta aofs
    lda scr5
    sta vofs
    lda #15.w
    jsr MkContactStart
    lda #51.w                           ; strong Hien Shippuu Kyaku clip
    jsl MkCombat_SetAnimSlot
    sep #$20
    .ACCU 8
    lda #1
    sta.w MKC_THROW
    rep #$20
    .ACCU 16
    sec
    rtl
MTC_no8:
    rep #$20
    .ACCU 16
MTC_no:
    clc
    rtl

; Projectile victim reaction.  X = spark slot, fofs = victim offset.
; A shot whose ProjTab damage byte carries bit7 (PROJECTILE_KNOCKDOWN) knocks
; the victim down: it crumples with the crouching-sweep trip clip (5070) and
; lies down.  Every other shot keeps the short 8-tick projectile hitstun.
ProjVictimDownFar:
    phx                                  ; EnterState/SetAnimSlot clobber X;
    rep #$20                             ;   the caller still owns the shot slot
    .ACCU 16
    lda.w SPARKS+SPK_AY,x
    and #$0080.w
    beq PVD_stun
    lda #S_DOWN.w
    jsl MkCombat_EnterState
    lda #ANIM_TRIP.w
    jsl MkCombat_SetAnimSlot
    ldx fofs
    lda #LIEDOWN.w
    sta FP+F_HTIMER,x
    rep #$20
    .ACCU 16
    plx
    rtl
PVD_stun:
    ; D8: per-shot class (super_lock.asm).  Class 1/2 sets the longer push
    ; window measured in the arcade; class 0 falls through to the default.
    jsl ProjStunSetFar
    bcs PVD_done
    ldx fofs
    sep #$20
    .ACCU 8
    ; D8 (MAME, 13/12/2026): every measured arcade shot keeps the victim in
    ; hitstun for 11 ticks (handler 1DB1A, contact+1..+11): Ryo, Robert, Iori,
    ; Mai, King and Kensou all match.  The port used 8.
    lda #11.b
    sta FP+F_HTIMER,x
    lda #5.b
    sta FP+F_SLIDE,x
PVD_done:
    rep #$20
    .ACCU 16
    plx
    rtl

; Spawn a cosmetic, streamed ProjFx clip (ActTab op29).  Joe's tornado is
; painted by the source as Explod AIR 1001; the shared 16-cell explod pages
; cannot hold the 8-frame growing animation, so this reuses the per-frame
; streamed projectile layout without a hitbox.  scr6.h selects the clip:
; 0 = primary ProjFxAnim, 1 = alternate ProjFx2Anim.  SPK_GRD=$FF with
; SPK_GRD+1=$13 marks the slot as a cosmetic projectile stream (the existing
; $12 marker is the intro smoke, which forces OBJ palette 7); $13 keeps the
; shot's shared palette, so no hit spark or damage is ever produced.
MkCosmeticShotFar:
    rep #$20
    .ACCU 16
    ldx #SPK_SIZE                       ; prefer the character-effect slot
    lda.w SPARKS+SPK_ANIM,x
    beq CS_have
    lda.w SPARKS+SPK_ATTR,x
    bpl CS_have                         ; cosmetic spark: reuse the slot
    ldx #0
    lda.w SPARKS+SPK_ANIM,x
    beq CS_have
    lda.w SPARKS+SPK_ATTR,x
    bpl CS_have
    clc                                 ; both slots hold shots: drop it
    rtl
CS_have:
    ldy fofs
    lda FP+F_X,y
    xba
    and #$00FF.w
    sta scr0                            ; screen x
    lda FP+F_Y,y
    xba
    and #$00FF.w
    eor #$FFFF.w
    sec
    adc #GROUND_Y.w
    sec
    sbc.w FSC_TORSO                     ; mid torso, like a projectile
    sta scr1
    phx
    ldx #sptr.w
    ldy #CH_PROJFXTAB.w
    jsl MkCombat_CharPtr                ; sptr = this char's ProjFxTab
    plx
    sep #$20
    .ACCU 8
    lda #:ProjFxGlobal                  ; the tab lives in the shared clip bank
    sta sptr+2
    rep #$20
    .ACCU 16
    lda scr6+1
    and #$00FF.w
    beq +
    ldy #2                              ; alternate clip
    bra ++
+   ldy #0
++  lda [sptr],y
    sta.w SPARKS+SPK_ANIM,x
    sep #$20
    .ACCU 8
    lda.w FSC_PJBANK                    ; arcade or reduced clips
    sta.w SPARKS+SPK_BANK,x
    sta sptr+2
    rep #$20
    .ACCU 16
    lda.w SPARKS+SPK_ANIM,x
    sta sptr
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_BANK,x
    sta sptr+2
    rep #$20
    .ACCU 16
    ldy #1
    lda [sptr],y
    sta sptr
    sep #$20
    .ACCU 8
    lda [sptr]
    sta.w SPARKS+SPK_FTIM,x
    stz.w SPARKS+SPK_FIDX,x
    lda #20                             ; 8 frames x 2-3 ticks
    sta.w SPARKS+SPK_TTL,x
    lda #PROJ_OBJATTR.b                 ; projectile palette, no hitbox
    sta.w SPARKS+SPK_ATTR,x
    lda #$FF.b
    sta.w SPARKS+SPK_GRD,x
    lda #$13.b                          ; cosmetic stream, shot palette
    sta.w SPARKS+SPK_GRD+1,x
    rep #$20
    .ACCU 16
    stz.w SPARKS+SPK_VX,x
    stz.w SPARKS+SPK_VY,x
    stz.w SPARKS+SPK_AY,x
    lda scr0
    sta.w SPARKS,x
    lda scr1
    sta.w SPARKS+2,x
    clc
    rtl

.ENDS
