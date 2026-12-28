; Secret Robert form and flawless campaign boss route. All entry points
; preserve the engine DBR/D conventions; cinematic never runs in attract.
.DEFINE SAFE1       $7E7F12             ; trusted P1 pick (campaign/survivor)
.DEFINE MKS_ACTOR   3                   ; Rugal, the boss scene's only actor
.BASE $00
.BANK 122 SLOT 0
.ORGA $0000
.SECTION "MrKarateCode" FORCE
MkResetFar:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    ldx #9
-   stz.w MK_LOST,x
    dex
    bpl -
    stz.w MK_PICK
    rtl

; A8 candidate, X16 fighter/pad offset. Only human selections get the form;
; the side is latched so the round sanitizer can tell a real pick apart from
; a form the CPU was never allowed to choose.
MkSelectFar:
    pha
    lda.w ROSTER_MODE
    bne MKSEL_roster_ok
    pla                                   ; ARCADE: only original picks
    jmp MKSEL_out
MKSEL_roster_ok:
    pla
MKSEL_chunli_start:
    ; Li-Fen (Lin Fen): L+R held while picking Chun-Li selects the hidden
    ; 18-year-old alternate.  Her tiles stream from MSU-1, so without the
    ; data file the plain Chun-Li pick stands; CPU/attract picks never get
    ; the alternate (the random pool also excludes hidden entries).
    cmp #CHUNLI_ID.b
    bne MKSEL_sak
    lda.b msuok
    beq MKSEL_chunli
    cpx #0
    bne MKSEL_lf_p2
    lda.b cpu1
    bra MKSEL_lf_cpu
MKSEL_lf_p2:
    lda.b cpu2
MKSEL_lf_cpu:
    bne MKSEL_chunli
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #(JOY_L|JOY_R).w
    sep #$20
    .ACCU 8
    bne MKSEL_chunli
    lda #LINFEN_ID.b
    brl MKSEL_out
MKSEL_chunli:
    lda #CHUNLI_ID.b
    brl MKSEL_out

MKSEL_sak:
    ; Sakura clássica: L+R held while picking Sakura selects the original
    ; KOF98 outfit (the default Sakura wears the SFV one).  Same rules as
    ; Li-Fen: human picks only, and only with the MSU data file present.
    cmp #SAKURA_ID.b
    bne MKSEL_cj
    lda.b msuok
    beq MKSEL_sakura
    cpx #0
    bne MKSEL_sak_p2
    lda.b cpu1
    bra MKSEL_sak_cpu
MKSEL_sak_p2:
    lda.b cpu2
MKSEL_sak_cpu:
    bne MKSEL_sakura
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #(JOY_L|JOY_R).w
    sep #$20
    .ACCU 8
    bne MKSEL_sakura
    lda #SAKURA_CLASSIC_ID.b
    brl MKSEL_out
MKSEL_sakura:
    lda #SAKURA_ID.b
    brl MKSEL_out

MKSEL_cj:
    ; Resolve CJ before recording the trusted P1 pick for campaign/Survivor.
    cmp #JOHN_ID.b
    bne MKSEL_robert
    lda.b msuok
    beq MKSEL_john
    cpx #0
    bne +
    lda.b cpu1
    bra ++
+   lda.b cpu2
++  bne MKSEL_john
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #(JOY_L|JOY_R).w
    sep #$20
    .ACCU 8
    bne MKSEL_john
    lda #CJ_ID.b
    brl MKSEL_out
MKSEL_john:
    lda #JOHN_ID.b
    brl MKSEL_out
MKSEL_robert:
    cmp #ROBERT_ID.b
    bne MKSEL_out
    pha
    lda.b msuok
    beq MKSEL_base
    cpx #0
    bne +
    lda.b cpu1
    bra ++
+   lda.b cpu2
++  bne MKSEL_base
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #(JOY_L|JOY_R).w
    sep #$20
    .ACCU 8
    bne MKSEL_base
    pla
    ; Record the human pick.  StartFight calls MkSanitizeFar on every round
    ; and drops Mr. Karate whenever both sides are CPU-driven (attract demo,
    ; CPU-vs-CPU harnesses); the latch preserves a form the player chose.
    lda.w MK_PICK
    cpx #0
    bne MKSEL_p2
    ora #$01
    bra MKSEL_latched
MKSEL_p2:
    ora #$02
MKSEL_latched:
    sta.w MK_PICK
    lda #MRKARATE_ID.b
    brl MKSEL_out
MKSEL_base:
    pla
MKSEL_out:
    ; A = final pick.  Keep the human P1 pick outside sel1's DP byte, which
    ; the fight/presentation path can double during a long round.  Resolve
    ; Kyo's L/R variants here too so the trusted value is the real fighter.
    cpx #0
    bne MKSEL_ret
    pha
    lda.b cpu1
    bne MKSEL_ret_pla
    pla
    pha
    lda.w ROSTER_MODE
    bne MKSEL_kyo_check
MKSEL_arc_kyo:
    pla                                   ; ARCADE: no Kyo EX variants
    bra MKSEL_save
MKSEL_kyo_check:
    pla
    cmp #KYO_BASE_ID.b
    bne MKSEL_save
    lda.b msuok
    beq MKSEL_save
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #JOY_L.w
    beq MKSEL_save_nests
    cmp #JOY_R.w
    beq MKSEL_save_ash
    sep #$20
    .ACCU 8
    lda #KYO_BASE_ID.b
    bra MKSEL_save
MKSEL_save_nests:
    sep #$20
    .ACCU 8
    lda #KYO_NESTS_ID.b
    bra MKSEL_save
MKSEL_save_ash:
    sep #$20
    .ACCU 8
    lda #KYO_ASH_ID.b
MKSEL_save:
    sta.l SAFE1
MKSEL_ret:
    rtl
MKSEL_ret_pla:
    pla
    rtl

; Stage policy runs after team members have populated sel1/sel2.
MkSanitizeFar:
    sep #$20
    .ACCU 8
    ; Single Play/Survivor: the fight/presentation path can double sel1
    ; during a long round.  Restore the human's trusted pick before the
    ; descriptor is loaded; Team Play reloads sel1 from T_TEAM1 itself.
    lda.w G_MODE
    cmp #1.b
    beq MKST_restore1
    cmp #4.b
    bne MKST_after_restore1
MKST_restore1:
    lda.w C_HUMAN_SIDE
    bne MKST_after_restore1
    lda.l SAFE1
    cmp #NROSTER.b
    bcs MKST_after_restore1
    sta.b sel1
MKST_after_restore1:
    lda.b msuok
    beq MKST_strip
    lda.w MK_PICK                        ; a human selected the form: keep it
    bne MKST_clean
    lda.b cpu1
    and.b cpu2
    beq MKST_clean
MKST_strip:
    rep #$10
    .INDEX 16
    ldx #5
MKST_team_clean:
    lda.w T_TEAM1,x
    cmp #MRKARATE_ID.b
    bne +
    lda #ROBERT_ID.b
    sta.w T_TEAM1,x
+   dex
    bpl MKST_team_clean
    lda.b sel1
    cmp #MRKARATE_ID.b
    bne +
    lda #ROBERT_ID.b
    sta.b sel1
+   lda.b sel2
    cmp #MRKARATE_ID.b
    bne MKST_clean
    lda #ROBERT_ID.b
    sta.b sel2
MKST_clean:
; The boss scene is played by Rugal: the setup that shows it loads him on the
; boss side.  MkFightSetupFar hands the side back to Mr. Karate.
MkSceneCast:
    lda.b msuok
    beq MKSCA_out
    lda.w MK_BOSS
    beq MKSCA_out
    lda.w MK_SEEN
    bne MKSCA_out
    lda #MKS_ACTOR.b
    bra MkSetBossSel
MKSCA_out:
    rtl
; A8 = character of the boss side.
MkSetBossSel:
    pha
    lda.w C_HUMAN_SIDE
    bne +
    pla
    sta.b sel2
    rtl
+   pla
    sta.b sel1
    rtl
MkStageFar:
    sep #$20
    .ACCU 8
    lda.w MK_BOSS
    beq MKST_no
    lda #5
    sta.w STAGEF
    sec
    rtl
MKST_no:
    clc
    rtl

; Called at confrontation 6 only. Survivor intentionally has no secret route.
; Moved to bank 126 (see fight.asm SelMoveCode): MrKarateCode's bank 122 low
; half is exactly full.

; Record every lost round, including individual team members and
; continues. Carry set means this routine handled the secret solo scoring.
MkScoreFar:
    sep #$20
    .ACCU 8
    lda.w G_MODE
    cmp #1
    beq +
    cmp #2
    bne MKSC_no
+   lda.w C_PVP
    bne MKSC_no
    lda.b roundwin
    beq +
    lda.w C_HUMAN_SIDE
    inc a
    cmp.b roundwin
    beq +
    lda #1
    sta.w MK_LOST
+   lda.w MK_BOSS
    beq MKSC_no
    lda.w G_MODE
    cmp #1
    bne MKSC_no
    lda.b roundwin
    beq MKSC_next
    dec a
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    inc.b wins1,x
    lda.b wins1,x
    cmp #2
    bcc MKSC_next
    lda.w C_HUMAN_SIDE
    inc a
    cmp.b roundwin
    bne MKSC_loss
    lda #1
    sta.w MATWON
    jsl BossEndingFar
    sec
    rtl
MKSC_loss:
    lda #2
    sta.b nextflag
    bra MKSC_show
MKSC_next:
    inc.b roundno
    lda #1
    sta.b nextflag
MKSC_show:
    jsl MkCall_ShowTitle
    sep #$20
    .ACCU 8
    sec
    rtl
MKSC_no:
    clc
    rtl

MkEndingFar:
    sep #$20
    .ACCU 8
    lda.w MK_BOSS
    sta.w MK_END
    rtl

; First setup: Rugal's stage, empty, and he is thrown across it (three seconds
; plus the music fade).  Rebuilding the fight afterwards brings Mr. Karate in
; before Crystal and the entrance begin.
MkFightSetupFar:
    sep #$20
    .ACCU 8
    lda.b msuok
    beq MKFS_out
    lda.w MK_BOSS
    beq MKFS_out
    lda.w MK_SEEN
    bne MKFS_enter
    lda #1
    sta.w MK_SEEN
    sta.w MK_PHASE
    lda #GS_MK_SCENE.b
    sta.b gamestate
    rep #$20
    .ACCU 16
    lda #180.w
    sta.w MK_TICK
    sep #$20
    .ACCU 8
    lda #MRKARATE_ID.b
    jsl MkSetBossSel
    jsr MkBossSide
    jsr MkSceneSetup
    sep #$20
    .ACCU 8
    rtl
MKFS_enter:
    lda.w MK_PHASE
    cmp #2
    bne MKFS_out
    lda #3
    sta.w MK_PHASE
    jsr MkBossSide
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    tax
    stx.b fofs
    lda #$F000.w                       ; 240 px above the ground: offscreen
    sta FP+F_Y,x
    lda #S_STAND.w
    jsl MkCall_EnterState
MKFS_out:
    sep #$20
    .ACCU 8
    rtl

; A8 = MK_SIDE = fighter offset of the boss.
MkBossSide:
    .ACCU 8
    lda.w C_HUMAN_SIDE
    beq +
    lda #0
    bra ++
+   lda #FP2OFS.b
++  sta.w MK_SIDE
    rts

MkVolume:
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    phd
    pha
    lda #0
    tcd
    jsl spcSetModuleVolume
    rep #$20
    .ACCU 16
    pla
    pld
    sep #$20
    .ACCU 8
    rts

MkSceneTickFar:
    jsr MkSceneDraw
    lda.w MK_PHASE
    cmp #2
    beq MKSCENE_fade
    rep #$20
    .ACCU 16
    dec.w MK_TICK
    bne MKSCENE_out16
    sep #$20
    .ACCU 8
    lda #2
    sta.w MK_PHASE
    lda #240
    sta.w MK_VOLUME
    rtl
MKSCENE_fade:
    lda.w MK_VOLUME
    beq MKSCENE_start
    sec
    sbc #4
    sta.w MK_VOLUME
    jsr MkVolume
    rtl
MKSCENE_start:
    lda #1
    sta.w MK_MUSIC
    stz.w MUSIC_VALID
    lda.w G_MODE
    cmp #2
    bne +
    lda #1
    sta.w OR_READY                     ; resume the already chosen order
+   jsl MkCall_StartFight
    rtl
MKSCENE_out16:
    sep #$20
    .ACCU 8
    rtl

MkIntroTickFar:
    sep #$20
    .ACCU 8
    lda.w MK_PHASE
    cmp #3
    beq MKIT_enter
    jml MkNormalIntro
MKIT_enter:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MK_SIDE
    and #$00FF.w
    tax
    stx.b fofs
    lda FP+F_Y,x
    sec
    sbc #$0200.w
    sta FP+F_Y,x
    bne MKIT_descend
    sep #$20
    .ACCU 8
    stz.w MK_PHASE
    rep #$20
    .ACCU 16
    lda #S_INTRO.w
    jsl MkCall_EnterState
    rep #$20
    .ACCU 16
    ldx #SPK_SIZE                         ; land on the active puff: give it
    lda.w SPARKS+SPK_ANIM,x               ;   the short fade-out tail
    beq +
    sep #$20
    .ACCU 8
    lda #48.b
    sta.w SPARKS+SPK_TTL,x
+   rep #$30
    .ACCU 16
    .INDEX 16
    jml MKIT_draw
MKIT_descend:
    ; One shared spark slot owns the whole descent cloud.  TickSpark follows
    ; the falling feet, the draw pass rebuilds the 16-cell page, and the
    ; landing hand-off below gives it a short fade-out tail.
    ; This path replaces FightTick, so the anim frame is never committed:
    ; F_PSPRID stays at StartFight's $FF sentinel and the streamed SNES meta
    ; would index the record table with it (garbage sprite, OAM overflow).
    ; Commit a side's pose while it still carries the sentinel.
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    lda FP+F_PSPRID_H,x
    and #$00FF.w
    cmp #$00FF.w
    bne +
    stx.b fofs
    jsl MkCall_AnimSetFrame
+   ldx #FP2OFS
    lda FP+F_PSPRID_H,x
    and #$00FF.w
    cmp #$00FF.w
    bne +
    stx.b fofs
    jsl MkCall_AnimSetFrame
+   lda.w MK_SIDE
    and #$00FF.w
    tax
    stx.b fofs
    lda.w MK_TICK
    inc a
    sta.w MK_TICK
    lda.w SPARKS+SPK_ANIM+SPK_SIZE
    bne +
    lda FP+F_Y,x                        ; X = fofs: spawn once the cloud's
    cmp #$8E00.w                        ;   64 px fit on screen (feet y >= 48);
    bcs +                               ;   OAM y has no clip, higher cells
    jsr MkSmokeSpawn                    ;   would wrap to the screen bottom
+   jsl MkCall_TickSpark                ; descent runs outside the normal
MKIT_draw:                              ;   intro tick: advance the cloud here
    ; This path replaces FightTick for the boss entrance, so stage the
    ; current pose's meta and CHR here: the SNES sprite set is streamed, and
    ; without a prep the pages still held the pose staged before the descent
    ; (the falling boss drew scattered garbage cells).
    rep #$30
    .ACCU 16
    .INDEX 16
    jsl MkCall_SprPrepBoth
    jsl MkCall_BuildOam
    rep #$20
    .ACCU 16
    rtl

; Boss scene, inside the first StartFight: that setup already put Rugal on the
; boss side (MkSceneCast) and his stage on BG1.  Nobody ticks here, so F_VX
; holds his screen x (16 bits: he starts and ends outside the picture) and
; F_VY his rise, 8.8 px per frame.
.DEFINE MKS_ENTER   120                 ; MK_TICK when he comes in (of 180)
.DEFINE MKS_CRY     (MKS_ENTER+8)       ; the voice takes ~10 frames to start
.DEFINE MKS_X0      340                 ; feet x, right of the screen
.DEFINE MKS_X1      -104                ; ...and past the left edge
.DEFINE MKS_SPEED   6                   ; px per frame
.DEFINE MKS_Y0      $2000               ; height on the way in
.DEFINE MKS_VY0     $0110
.DEFINE MKS_GRAV    $0008
.DEFINE MKS_POSE    115                 ; his AnimTab slot, flat in the air
MkSceneSetup:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w VQ_HEAD                       ; no voice of the intros just entered
    sta.w VQ_TAIL
    ldx #0.w
    jsr MkSceneClear
    ldx #FP2OFS.w
    jsr MkSceneClear
    lda.w MK_SIDE
    and #$00FF.w
    tax
    stx.b fofs
    lda #S_DOWN.w
    jsl MkCall_EnterState
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx.b fofs
    jsr MkSceneClear                    ; not the first cel of the fall...
    lda #MKS_POSE.w                     ; ...but the body already flat
    jsl MkCombat_SetAnimSlot
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MK_SIDE
    and #$00FF.w
    tax
    lda #1.w                            ; thrown backwards: he faces the side
    sta FP+F_FACING,x                   ;   he comes from
    lda #MKS_X0.w
    sta FP+F_VX,x
    lda #MKS_Y0.w
    sta FP+F_Y,x
    lda #MKS_VY0.w
    sta FP+F_VY,x
    jmp MkScenePlace

; X = fighter: drop the pose StartFight queued.  Without a meta he is not
; drawn, and without a request nothing brings the meta back.
MkSceneClear:
    .ACCU 16
    .INDEX 16
    stz FP+F_META,x
    sep #$20
    .ACCU 8
    stz FP+F_DMAREQ,x
    stz FP+F_DMAPOS,x
    lda #$FF.b
    sta FP+F_PSPRID,x
    sta FP+F_PSPRID_H,x
    rep #$20
    .ACCU 16
    rts

; F_VX (screen x) -> F_X, which only reaches 0..255, plus F_XOFF.  X = fighter.
MkScenePlace:
    .ACCU 16
    .INDEX 16
    stz.b scr0                          ; F_X, px
    lda FP+F_VX,x
    bmi MKSP_store                      ; left of the screen: all in F_XOFF
    cmp #256.w
    bcs +
    sta.b scr0
    lda #0.w
    bra MKSP_store
+   sec
    sbc #255.w
    pha
    lda #255.w
    sta.b scr0
    pla
MKSP_store:
    sep #$20
    .ACCU 8
    sta FP+F_XOFF,x
    rep #$20
    .ACCU 16
    lda.b scr0
    xba
    sta FP+F_X,x
    rts

; Every frame of the scene, music fade included.
MkSceneDraw:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MK_SIDE
    and #$00FF.w
    tax
    stx.b fofs
    lda.w MK_PHASE
    and #$00FF.w
    cmp #1.w
    bne MKSD_draw                       ; fading: he is gone
.IFDEF VOICE_RUGAL_EXTRA_BASE
    lda.w MK_TICK
    cmp #MKS_CRY.w
    bne +
    sep #$20
    .ACCU 8
    lda #VOICE_RUGAL_EXTRA_BASE.b       ; his K.O. cry
    jsl VoicePlayFar
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx.b fofs
+
.ENDIF
    lda.w MK_TICK
    cmp #(MKS_ENTER+1).w
    bcs MKSD_draw                       ; the stage alone
    lda FP+F_VX,x
    sec
    sbc #MKS_X1.w
    bmi MKSD_draw                       ; out on the left: stays there
    lda FP+F_VX,x
    sec
    sbc #MKS_SPEED.w
    sta FP+F_VX,x
    lda FP+F_Y,x
    clc
    adc FP+F_VY,x
    sta FP+F_Y,x
    lda FP+F_VY,x
    sec
    sbc #MKS_GRAV.w
    sta FP+F_VY,x
MKSD_draw:
    jsr MkScenePlace
    jsl MkCall_SprPrepBoth
    jsl MkCall_BuildOam
    sep #$20
    .ACCU 8
    rts
MkNormalIntro:
    php
    sep #$20
    .ACCU 8
    lda.w INTRO_DUCK
    bne +
    lda #1
    sta.w INTRO_DUCK
    lda #32                             ; duck the stage music under the intro
    jsr MkVolume
+   plp
    ldx #0
    jsl MkCall_KoMute
    stx fofs
    jsl MkCall_TickFighter
    ldx #FP2OFS
    jsl MkCall_KoMute
    stx fofs
    jsl MkCall_TickFighter
    jsl MkCall_TickSpark
    jsl MkCall_BuildOam
    sep #$20
    .ACCU 8
    lda.b gotime                          ; announcer already running?
    beq IT_entrance
    dec a                                 ; READY+GO still playing: keep both
    sta.b gotime                          ;   fighters idle until it finishes
    beq IT_start
    jsl MkCall_BannerTick                        ; FIGHT! logo keeps its countdown
IT_out:
    rep #$20
    .ACCU 16
    rtl
IT_entrance:
    rep #$20
    .ACCU 16
    lda FP+F_STATE
    ora FP+F_STATE+FP2OFS                 ; either one still mid-intro?
    bne IT_out
    sep #$20
    .ACCU 8
    lda #99.b                             ; clock is drawn now, but only
    sta rsecs                             ;   counts once gotime expires
    stz rframe
    jsl DrawTimer
    rep #$20                            ; FIGHT! logo across the centre
    .ACCU 16                            ;   rows; bantime clears it later
    lda #HudGo.w
    sta scr2
    lda #:HudGo.w
    sta scr2+2
    jsl BannerDrawFar
    sep #$20
    .ACCU 8
    lda #45.b
    sta.w BANTIME
    lda #1                              ; rows 9/10 lie outside the live HUD
    sta.w RT_HUDFULL                    ;   bands: the banded live-play flush
    lda huddirty                        ;   would skip the GO! logo otherwise
    ora #HUD_FULL
    sta huddirty
    lda #SFX_FIGHT.b
    jsl MkCall_SfxPlay
    lda #GO_WAIT.b
    sta.b gotime
    rep #$20
    .ACCU 16
    rtl
IT_start:
    ; A is 0 here (the gotime decrement above branched on zero); reuse it
    ; for the entrance flag and to stop the boss get-up quake with the intro.
    sta.w T_ENTERFLAG                    ; entrance finished: camera free
    sta.b shaketmr                       ; the boss get-up quake ends with
    sta.b shakeamp                       ;   the intro, never in the round
    lda #1.b                              ; GO over -> round is live
    sta gamestate
    php
    sep #$20
    .ACCU 8
    lda #240                            ; restore the stage music for the bout
    jsr MkVolume
    lda #0
    sta.w INTRO_DUCK
    plp
    rep #$20
    .ACCU 16
    rtl


MkCampStageFar:
    jsl MkStageFar
    bcc +
    rtl
+
    sep #$20
    .ACCU 8
    lda.w G_MODE
    beq CS_vs
    cmp #1
    beq CS_force
    cmp #2
    beq CS_force
    cmp #3
    beq CS_force
    cmp #4
    beq CS_force
    cmp #5
    beq CS_force
CS_random:
    lda #$FF.b                            ; free/versus: StagePick stays random
    sta.w STAGEF
    rtl
CS_vs:
    lda.b roundno
    cmp #1.b
    beq CS_random                         ; choose a fresh stage for the match
    lda.b stageidx
    sta.w STAGEF                          ; Single VS keeps it for every round
    rtl
CS_force:
    lda.w C_STAGE                         ; fixed for all rounds/members
    sta.w STAGEF
    rtl


MkEndRouteFar:
    sep #$20
    .ACCU 8
    lda.w MK_END
    beq +
    jml SvEndEnter
+   rtl

MkCampPickStageFar:
    sep #$20
    .ACCU 8
    inc rng
    lda.b rng
    eor.b framecnt
    jsl MkCall_ModStg
    cmp #5
    beq MkCampPickStageFar                     ; Rugal's stage is boss-only
    sta.w C_STAGE
    rtl

MkBossEndingFar:
    jsl MkEndingFar
    sep #$20
    .ACCU 8
    lda #1
    sta.w E_BLACKIN
    stz.b nextflag
    lda #15
    sta.b fadelevel
    lda #GS_BOSS_FADE.b
    sta.b gamestate
    rtl



; Populate the second spark/explod slot with the intro-smoke clip.
; SPK_ATTR bit7 stays clear, so the combat/impact path never treats it as a
; projectile; SPK_GRD=$12FF is the cosmetic-stream discriminator shared with
; TickSpark/DrawSparks/FxPrepareBoth, which then use the projectile-style
; per-frame streamed layout.  TTL=0 during the descent (the anim loops and
; MkSmokeTick anchors the cloud at the falling fighter's feet); the landing
; hand-off installs a short TTL which drives the dissipating reverse fade.
MkSmokeSpawn:
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    lda.b fofs
    tax
    lda FP+F_X,x                        ; feet: 8.8 fighter coords
    xba
    and #$00FF.w
    sta scr0
    lda FP+F_Y,x                        ; screen y = ground - 8.8 height
    xba
    and #$00FF.w
    eor #$FFFF.w
    sec
    adc #GROUND_Y.w
    sta scr1
    ldx #SPK_SIZE
    sep #$20
    .ACCU 8
    lda #<MkSmokeAnim
    sta.w SPARKS+SPK_ANIM,x
    lda #>MkSmokeAnim
    sta.w SPARKS+SPK_ANIM+1,x
    lda #0
    sta.w SPARKS+SPK_FIDX,x
    lda #3
    sta.w SPARKS+SPK_FTIM,x
    stz.w SPARKS+SPK_VX,x
    stz.w SPARKS+SPK_VX+1,x
    stz.w SPARKS+SPK_VY,x
    stz.w SPARKS+SPK_VY+1,x
    stz.w SPARKS+SPK_AY,x
    stz.w SPARKS+SPK_AY+1,x
    lda #0                              ; descent: TTL=0 loops the clip while
    sta.w SPARKS+SPK_TTL,x              ;   MkSmokeTick anchors it at the feet
    lda #$3E.b                          ; bit7 clear (cosmetic), prio 3, OBJ pal 7
    sta.w SPARKS+SPK_ATTR,x
    lda #:MkSmokeAnim
    sta.w SPARKS+SPK_BANK,x
    lda #$FF.b                          ; cosmetic streamed-layout discriminator
    sta.w SPARKS+SPK_GRD,x
    lda #$12.b
    sta.w SPARKS+SPK_GRD+1,x
    jsr MkSmokePalLoad                  ; OBJ palette 7: bluish-white ramp
    rep #$20                            ;   (X = slot: the position below
                                        ;   used to land in AY/TTL/ATTR)
    .ACCU 16
    lda scr0
    sta.w SPARKS,x
    lda scr1
    sta.w SPARKS+2,x
    plx
    rts

; HitOne's downed-victim gate, called with vofs set.  Returns scr5=1 when
; the hit must be refused.  CJ's crouching strong punch may juggle an
; airborne S_DOWN victim launched by his crouching strong kick.
; Crouch-cancel selector for StCrouchAtk.  Returns 1 for CJ's connected
; crouching strong punch -> long jump, 2 for the connected crouching strong
; kick -> crouching strong punch (trip juggle), 0 otherwise.
CrouchCancelFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_CHAR,x
    cmp #CharCj.w
    bne CCH_no
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq CCH_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_CSPUNCH.w
    bne CCH_chk
    lda FP+F_JOY,x
    and #(JOY_UP).w
    beq CCH_no
    lda #1.w
    bra CCH_out
CCH_chk:
    cmp #S_CSKICK.w
    bne CCH_no
    lda FP+F_JOY,x
    and #(JOY_X).w
    beq CCH_no
    lda #2.w
    bra CCH_out
CCH_no:
    lda #0.w
CCH_out:
    plp
    rtl

; The normal's source ActTab can issue MoveHitReset.  A connected normal is
; single-hit: don't re-arm it until EnterState chooses a new normal.
; Called from AO_hitreset, X=fofs, A8; carry set means keep the latch.
NormalResetGateFar:
    php
    sep #$20
    .ACCU 8
    lda FP+F_STATE,x
    cmp #S_PUNCH.b
    bcc NRG_allow
    cmp #(S_SKICK+1).b
    bcc NRG_normal
    cmp #S_CPUNCH.b
    bcc NRG_allow
    cmp #(S_CSKICK+1).b
    bcs NRG_allow
NRG_normal:
.IFDEF PVSNESLIB
    jsl CloseContactFar                 ; next strike of a close clip
    bcc NRG_allow
.ENDIF
    lda FP+F_NORMHIT,x
    bne NRG_block
NRG_allow:
    plp
    clc
    rtl
NRG_block:
    plp
    sec
    rtl

; Save only fresh A/B presses after a light normal has connected.  Hitstop
; buffers its inputs in PauseInputBuffer, which doesn't run TickFighter.
LightChainBufferFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq LCB_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_PUNCH.w
    beq LCB_press
    cmp #S_KICK.w
    beq LCB_press
    cmp #S_CPUNCH.w
    beq LCB_press
    cmp #S_CKICK.w
    bne LCB_out
LCB_press:
    sep #$20
    .ACCU 8
    lda.b pausecnt
    cmp #4.b
    bcs LCB_out                         ; too early in hitstop to chain
    rep #$20
    .ACCU 16
    lda FP+F_JOYPR,x
    and #(JOY_Y|JOY_B).w
    beq LCB_out
    xba                                ; Y/B are in the high joy byte
    sep #$20
    .ACCU 8
    and #$C0.b
    sta.b scr6
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #JOY_DN.w
    beq +
    lda #$0001.w                        ; pressed while crouching
+   sep #$20
    .ACCU 8
    ora.b scr6
    sta FP+F_CHAINP,x
    rep #$20
    .ACCU 16
    lda FP+F_STIME,x
    cmp #6.w
    bcc LCB_early
    sep #$20
    .ACCU 8
    stz FP+F_CHAINAT,x                  ; a fresh live press replaces an early one
    bra LCB_out
LCB_early:
    sep #$20
    .ACCU 8
    lda #1.b                            ; early presses buffered only to 6
    sta FP+F_CHAINAT,x
LCB_out:
    plp
    rtl

; Hit-confirmed light chain: press after the hit (or during its hitstop),
; never on whiff, and start no earlier than the arcade's ~17/19 frame gap.
; F_STIME excludes hitstop; 6 is about 2 live frames after contact.
; A16 = target normal sid, or 0; the caller enters it with SetState16.
LightChainTryFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    jsl LightChainBufferFar
    ldx fofs
    lda FP+F_HITDONE,x
    and #$00FF.w
    beq LCT_no
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_PUNCH.w
    beq LCT_time
    cmp #S_KICK.w
    beq LCT_time
    cmp #S_CPUNCH.w
    beq LCT_time
    cmp #S_CKICK.w
    bne LCT_no
LCT_time:
    lda FP+F_STIME,x
    cmp #6.w
    bcc LCT_no
    lda FP+F_CHAINAT,x
    and #$00FF.w
    beq LCT_ready
    lda FP+F_STIME,x
    cmp #9.w                            ; hitstop-buffered press: late end
    bcs LCT_no
LCT_ready:
    lda FP+F_CHAINP,x
    and #$00FF.w
    beq LCT_no
    pha
    sep #$20
    .ACCU 8
    stz FP+F_CHAINP,x
    rep #$20
    .ACCU 16
    pla
    sta.b scr6
    and #$0040.w                       ; simultaneous A+B: A wins
    beq LCT_kick
    lda #S_PUNCH.w
    bra LCT_posture
LCT_kick:
    lda #S_KICK.w
LCT_posture:
    pha
    lda.b scr6                         ; posture of the press itself
    and #$0001.w
    beq LCT_stand
    pla
    clc
    adc #(S_CPUNCH-S_PUNCH).w          ; 5→19 / 7→21
    bra LCT_done
LCT_stand:
    pla
    bra LCT_done
LCT_no:
    lda #0.w
LCT_done:
    plp
    rtl

; Ground normals start with a short push impulse; brake by 3/16 per tick.
; Called after Physics so the first tick travels at the full velocity.
NormalSlideFrictionFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda FP+F_PUSHFRIC,x
    and #$00FF.w
    beq NSF_done
    lda FP+F_Y,x
    bne NSF_done                        ; airborne knockback stays ballistic
    lda FP+F_VX,x
    bpl NSF_abs
    eor #$FFFF.w
    inc a
NSF_abs:
    sta scr0
    lsr a
    lsr a
    lsr a
    lsr a
    sta scr1                            ; speed / 16
    lda scr0
    lsr a
    lsr a
    sec
    sbc scr1                            ; speed * 3/16
    sta scr1
    lda scr0
    sec
    sbc scr1
    pha
    lda FP+F_VX,x
    bpl NSF_positive
    pla
    eor #$FFFF.w
    inc a
    bra NSF_store
NSF_positive:
    pla
NSF_store:
    sta FP+F_VX,x
NSF_done:
    plp
    rtl

DownedGateFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx aofs
    lda FP+F_SFRZ,x                       ; frozen by a super flash: no hits
    and #$00FF.w
    ora.w AP_FALL,x                       ; or only falling after his special
    beq +
    jmp DG_block
+   ldx vofs
    lda FP+F_GRAB,x
    and #$00FF.w
    beq +
    jmp DG_block
+   ; A counter-hit CD leaves the falling victim open until the body lands.
    ; (Absolute jumps above: the OTG test below pushed DG_block/DG_allow
    ; past the +127-byte range of a short branch.)
    lda FP+F_JUGOPEN,x
    and #$00FF.w
    beq +
    lda FP+F_Y,x
    beq +
    jmp DG_allow
+   lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_DOWN.w
    bne DG_getup
    lda.w AP_BNC,x
    bne DG_floor                          ; the floor bounce counts as lying
    lda FP+F_Y,x
    bne DG_down_air                       ; airborne: the normal juggle path
DG_floor:
    ; Grounded downed victim (y=0): a true OTG.  Iori's rush (87) and the
    ; Saku Tsumakushi pickup (88) must reach a body lying on the floor, or
    ; the arcade sequence (knock down -> pick up -> launch) can never run:
    ; the body stands up long before the pickup's active frame.  K2 opens the
    ; same window per move: LockTab bit5 marks the sids the arcade lets start
    ; from the floor (tools/arcade_combat.py, OTG_STATES).
    ldx aofs
    lda FP+F_CHAR,x
    cmp #CharIori.w
    bne DG_otg_bit
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #87.w
    beq DG_otg_allow
    cmp #88.w
    beq DG_otg_allow
DG_otg_bit:
    lda aofs
    jsl SuperLockRowFar
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$0020.w
    beq DG_otg_block
DG_otg_allow:
    jmp DG_allow                          ; absolute: the OTG test pushed the
DG_otg_block:                             ; short branches past +127 bytes
    jmp DG_block
DG_down_air:
    ldx aofs
    lda FP+F_CHAR,x
    cmp #CharCj.w
    bne DG_iori
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_CSPUNCH.w
    bne DG_block
    bra DG_allow
DG_iori:
    ; Iori's Ya Otome: the opening strike (85/86) now floors the victim
    ; like the arcade DM, so the rush (87) keeps connecting off the ground.
    ; The first rush contact on a floored victim launches him back up
    ; (IoriOtgHitFar), the later ones juggle.  The Saku Tsumakushi pickup
    ; (88) connects the same way.
    cmp #CharIori.w
    bne DG_super
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #87.w
    beq DG_allow
    cmp #88.w
    beq DG_allow
    ; falls through
DG_super:
    jsl ChoiJuggleFar                     ; thrown by one of Choi's darts
    bcs DG_allow
    ; A super reaches a victim that is still falling (K2); everything else
    ; needs the fall to be open (counter hit).
    lda aofs
    jsl SuperLockRowFar
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$0080.w
    bne DG_allow
    bra DG_block
DG_getup:
    cmp #S_GETUP.w
    beq DG_block
DG_allow:
    sep #$20
    .ACCU 8
    stz scr5
    plp
    rtl
DG_block:
    sep #$20
    .ACCU 8
    lda #1
    sta scr5
    plp
    rtl

; Iori OTG: the Ya Otome opening strike (85/86) floors the victim like the
; arcade DM.  The rush (87) then keeps connecting off the ground: the gate
; above lets it reach a body lying on the floor, and it deliberately does
; NOT launch -- the body stays down so every rush contact lands, exactly
; like the arcade flurry, until the finisher takes over.  The Saku
; Tsumakushi pickup (88) is the one that lifts the floored victim straight
; up so the follow-up has a live airborne target.  In from HitOne before
; the knockdown branch: aofs/vofs, scr5 = HitDef flags.  Lives here because
; bank 126 is full.  Preserves X/Y/scr4-6.
IoriOtgHitFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    ldx vofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_DOWN.w
    bne IOH_out                           ; victim not floored: nothing to do
    lda FP+F_Y,x
    bne IOH_out                           ; still falling: the normal airborne
                                        ;   hit path handles the juggle
    ldy aofs
    lda FP+F_CHAR,y
    cmp #CharIori.w
    bne IOH_out
    lda FP+F_STATE,y
    and #$00FF.w
    cmp #88.w
    beq IOH_launch
    bra IOH_out
IOH_launch:
    ; The pickup HitDef carries zeroed ground velocities (the old pinned
    ; design kept the victim close); a floored victim needs the arcade
    ; pickup launch instead: straight up, barely drifting away, so the
    ; follow-up stays in range.
    lda FP+F_VY,x
    bmi +                                 ; HitDef already launches: keep it
    lda #$F980.w                          ; -6.5 px/tick up
    sta FP+F_VY,x
    lda #$0080.w                          ; 0.5 px/tick away
    sta scr0
    ldy aofs
    lda FP+F_FACING,y
    bpl ++
    lda scr0
    eor #$FFFF.w
    inc a
    sta scr0
++  lda scr0
    sta FP+F_VX,x
+   lda scr5                              ; never pin a floored victim: this
    ora #$0001.w                          ;   contact always knocks down again
    sta scr5
    stz FUS_JUGGLE,x                      ; spend the juggle budget: no
    bra IOH_out                           ;   re-grounding loops off the lift
IOH_out:
    ply
    plx
    plp
    rtl

; A(16) = how long the victim stays floored after this knockdown.  Iori's
; Saku Tsumakushi (89) gets a longer lie-down so the 3210 dash uppercut
; (88), whose active frame only comes ~90 ticks after the chain, can pick
; the body off the floor and launch it -- the arcade sequence.  Every other
; knockdown keeps the standard 60-tick LIEDOWN.  Called from HO_kdown with
; fofs/vofs/aofs live; preserves X/Y/DP/flags.
IoriLieDownFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    phx
    phy
    ldy aofs
    lda FP+F_STATE,y
    and #$00FF.w
    cmp #89.w
    bne +
    lda FP+F_CHAR,y
    cmp #CharIori.w
    bne +
    lda #130.w                            ; covers the 88's wind-up
    bra ++
+   lda #60.w                             ; LIEDOWN
++  jsl GroundSlideMarkFar
    ply
    plx
    plp
    rtl

; A knockdown of a grounded victim with no launch (F_Y = F_VY = 0) slides on
; its back.  The CNS speed (10.5 px/tick for most heavy specials) is written
; for MUGEN's stand friction; the light floor friction below (DOWNFRI) let it
; run ~440 px, i.e. to the wall, where the arcade stops at 28/62 px (MAME,
; saisyu_sp.log: Oniyaki C 380 -> 442).  Mark it so DownSlideFar brakes it
; like a normal's push.  In: fofs = victim, already in S_DOWN with its final
; velocity.  Keeps A/X/Y and P.
GroundSlideMarkFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    ldx fofs
    lda FP+F_Y,x
    ora FP+F_VY,x
    bne +                                 ; launched: ballistic + DOWNFRI
    sep #$20
    .ACCU 8
    lda #1.b
    sta FP+F_PUSHFRIC,x                   ; cleared by the next EnterState
    rep #$20
    .ACCU 16
+   plx
    pla
    plp
    rtl

; StDown on the floor: bleed the slide off instead of stopping dead.  A
; marked grounded knockdown uses the normals' braking, a landed launch the
; linear DOWNFRI.  X = fofs, 16-bit A/X/Y in and out.
DownSlideFar:
    lda FP+F_PUSHFRIC,x
    and #$00FF.w
    beq +
    jsl NormalSlideFrictionFar
    ldx fofs
    rtl
+   lda FP+F_VX,x
    beq DSF_out
    bmi DSF_left
    sec
    sbc #DOWNFRI.w
    bpl DSF_store
    bra DSF_stop                          ; crossed zero
DSF_left:
    clc
    adc #DOWNFRI.w
    bmi DSF_store
DSF_stop:
    lda #0.w
DSF_store:
    sta FP+F_VX,x
DSF_out:
    rtl

; OBJ palette 7 is shared with the intro wood explods (WoodPal, uploaded at
; boot).  The smoke borrows it for the descent+fade tail: request the bluish
; ramp at spawn and the wood ramp back when the tail ends or the screen
; changes ownership.  CGRAM is only writable in vblank/forced blank, so the
; game tick just posts the request; MkSmokePalPresent (FightPresent, under
; forced blank) performs the 32-byte upload.  Preserves A/X/Y and P.
MkSmokePalLoad:
    php
    sep #$20
    .ACCU 8
    lda #MKSP_SMOKE.b
    sta.l MK_SMOKEPAL
    plp
    rts

MkSmokePalRestore:
    php
    sep #$20
    .ACCU 8
    lda #MKSP_WOOD.b
    sta.l MK_SMOKEPAL
    plp
    rts

; Far wrapper for MkSmokePalRestore (MkSmokeTick / MkSmokeOut, bank 84).
MkSmokePalRestoreFar:
    jsr MkSmokePalRestore
    rtl

.ENDS

; ---------------------------------------------------------------------------
; Intro smoke data: eight 2 KiB OBJ atlases in projectile-stream layout plus
; the animation table and 15-colour ramp.  Bank 84's high half is free up to
; MenuP2StartFar at $E700 and is never handed to the PVS packer (the packer
; only claims bank 84's low half), so this fixed block cannot be overwritten
; by generated tables.  The tick/retire/ghost code lives here too: the Fight
; section (bank 50) has no space left.
; ---------------------------------------------------------------------------
.BASE $00
.BANK 84 SLOT 0
.ORGA $8000
.SECTION "MrKarateSmoke" FORCE

; Mr. Karate's intro cloud is a cosmetic streamed page: SPK_ATTR bit7 is
; clear, so the combat/impact path never touches it, while SPK_GRD=$12FF
; gives TickSpark/DrawSparks/FxPrepareBoth permission to use the projectile
; frame layout.  During descent TTL=0 means "follow the falling fighter"
; (burst, then the full-cloud cels churn); the landing hand-off installs a
; 48-tick tail that plays the dissipation forward into dust, and the TTL
; expiry frees the slot.  Entered with JSL from TickSpark every tick (and
; again after a cel load); X = spark slot offset.  Preserves X.
MkSmokeTick:
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_GRD,x
    cmp #$FF.b
    beq +
MTS_no:
    rtl
+   lda.w SPARKS+SPK_GRD+1,x
    cmp #$12.b
    bne MTS_no
    stz.w SPARKS+SPK_VX,x
    stz.w SPARKS+SPK_VX+1,x
    stz.w SPARKS+SPK_VY,x
    stz.w SPARKS+SPK_VY+1,x
    stz.w SPARKS+SPK_AY,x
    stz.w SPARKS+SPK_AY+1,x
    lda.w SPARKS+SPK_TTL,x
    bne MTS_tail
    rep #$20                            ; descent: anchor at the falling feet
    .ACCU 16
    txa
    phx
    lda.w MK_SIDE
    and #$00FF.w
    tax
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0
    lda FP+F_Y,x
    xba
    and #$00FF.w
    eor #$FFFF.w
    sec
    adc #GROUND_Y.w
    plx
    sta.w SPARKS+2,x
    lda scr0
    sta.w SPARKS,x
    sep #$20
    .ACCU 8
    ; Burst cels 0-1 grow into the full cloud; while falling keep churning
    ; between the two full-cloud cels 2/3 (build_mk_smoke.py ORDER).
    lda.w SPARKS+SPK_FIDX,x
    cmp #4.b
    bcc +
    lda #2.b
    sta.w SPARKS+SPK_FIDX,x
+   rtl
MTS_tail:                                 ; TickSpark already counted it down
    cmp #1.b                              ; last tail tick: hand palette 7
    bne +                                 ;   back to the wood explods
    phx
    jsl MkSmokePalRestoreFar
    plx
    sep #$20
    .ACCU 8
+   ; Touchdown: play the dissipation forward over the 48-tick tail,
    ; fidx = min(10, 3 + (48-ttl)/5) -- full cloud, breaking up, dust --
    ; holding the last dust cel until TTL frees the slot.
    lda.w SPARKS+SPK_TTL,x
    sta scr0
    lda #48.b
    sec
    sbc scr0                            ; elapsed = 48 - ttl  (0..47)
    bcs +
    lda #0.b
+   stz scr1
-   cmp #5.b
    bcc +
    sec
    sbc #5.b
    inc scr1
    bra -
+   lda scr1
    clc
    adc #3.b
    cmp #11.b
    bcc +
    lda #10.b
+   sta.w SPARKS+SPK_FIDX,x
    lda #$FF.b                          ; freeze the normal cel advance: only
    sta.w SPARKS+SPK_FTIM,x             ;   this reverse map moves the frame
    rtl

; Vblank side of MkSmokePalLoad/MkSmokePalRestore: FightPresent calls this
; under forced blank, the only time CGRAM writes are reliable.  Uploads the
; requested 16-colour ramp to OBJ palette 7 (CGRAM 240) and clears the
; request.  Preserves X/Y and P.
MkSmokePalPresent:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda.l MK_SMOKEPAL
    beq MSPP_out
    phx
    lda #240.b
    sta.l CGADD
    ldx #0.w
    lda.l MK_SMOKEPAL
    cmp #MKSP_SMOKE.b
    bne MSPP_wood
-   lda.l MkSmokePal,x
    sta.l CGDATA
    inx
    cpx #32.w
    bne -
    bra MSPP_done
MSPP_wood:
-   lda.l WoodPal,x
    sta.l CGDATA
    inx
    cpx #32.w
    bne -
MSPP_done:
    lda #0.b
    sta.l MK_SMOKEPAL
    plx
MSPP_out:
    plp
    rtl

; Retire the smoke slot during screen ownership changes.  Regular slots use
; their own generation counters; the cosmetic cloud is an intro-only effect,
; so it never survives ShowTitle/ShowSelect even if the hand-off was skipped.
; Entered with JSL from fight.asm.
MkSmokeOut:
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_GRD+SPK_SIZE
    cmp #$FF.b
    bne MSO_done
    lda.w SPARKS+SPK_GRD+SPK_SIZE+1
    cmp #$12.b
    bne MSO_done
    ldx #SPK_SIZE
    stz.w SPARKS+SPK_ANIM+SPK_SIZE
    stz.w SPARKS+SPK_ANIM+SPK_SIZE+1
    jsl MkCall_ProjFxLoadBoth           ; the streamed page is gone with the
    jsl MkSmokePalRestoreFar            ;   slot: re-upload static pages and
MSO_done:                               ;   hand OBJ palette 7 back to wood
    rep #$20
    .ACCU 16
    rtl

; ---------------------------------------------------------------------------
; Afterimage trail routines, relocated here because the Fight bank is full.
; While F_TFLAGS bit2 is set a snapshot of the current metasprite is pushed
; every 4 ticks; each slot self-expires via its ttl so the trail fades out a
; few frames after the move ends.  Slot layout at GHBUF (+GHP2 for P2),
; 12 bytes each, slot0 = newest:
;   +0 x.w, +2 y.w, +4 meta.w, +6 tilepg, +7 flip, +8 xoff, +9 yoff, +10 ttl
; Entered with JSL from FightTick; returns with RTL.
GhostTick:                              ; fofs = fighter; called once/tick
    rep #$20
    .ACCU 16
    ldx fofs
    txa
    beq +
    lda #GHP2.w
+   tax                                 ; X = ghost slot base (0 or GHP2)
    sep #$20
    .ACCU 8
    lda.w GHBUF+10,x                    ; ttl decay: expired slots free
    beq +                               ;   themselves for the renderer
    dec a
    sta.w GHBUF+10,x
    bne +
    stz.w GHBUF+4,x                     ; meta is a WORD: clear both bytes or
    stz.w GHBUF+5,x                     ;   the stale hi byte draws garbage
+   lda.w GHBUF+22,x
    beq +
    dec a
    sta.w GHBUF+22,x
    bne +
    stz.w GHBUF+16,x
    stz.w GHBUF+17,x
+   ldy fofs
    lda FP+F_TFLAGS,y                   ; push only while the trail is on
    and #$04.b
    beq GT_out
    lda framecnt
    and #$03.b
    bne GT_out
    jsr GhostPush
GT_out:
    rep #$20
    .ACCU 16
    rtl

GhostPush:                              ; shift slot0->1, store current pose
    rep #$20
    .ACCU 16
    ldx fofs
    txa
    beq +
    lda #GHP2.w
+   tax
    lda.w GHBUF+0,x
    sta.w GHBUF+12,x
    lda.w GHBUF+2,x
    sta.w GHBUF+14,x
    lda.w GHBUF+4,x
    sta.w GHBUF+16,x
    lda.w GHBUF+6,x
    sta.w GHBUF+18,x
    lda.w GHBUF+8,x
    sta.w GHBUF+20,x
    lda.w GHBUF+10,x
    sta.w GHBUF+22,x
    ldy fofs
    lda FP+F_X,y
    sta.w GHBUF+0,x
    lda FP+F_Y,y
    sta.w GHBUF+2,x
    lda FP+F_META,y
    sta.w GHBUF+4,x
    sep #$20
    .ACCU 8
    lda FP+F_TILEPG,y
    sta.w GHBUF+6,x
    lda FP+F_FLAGS,y                      ; resolve flip = anim flips ^ facing
    and #$03.b
    sta scr0
    lda FP+F_FACING+1,y
    bpl +
    lda scr0
    eor #$01.b
    sta scr0
+   lda scr0
    sta.w GHBUF+7,x
    lda FP+F_XOFF,y
    sta.w GHBUF+8,x
    lda FP+F_YOFF,y
    sta.w GHBUF+9,x
    lda #8.b
    sta.w GHBUF+10,x
    ; Remember which upload generation owns this physical tile page.
    lda.w GHBUF+6,x
    beq +
    lda #1.b
+   sta scr0
    ldy fofs
    cpy #0.w
    beq +
    lda scr0
    clc
    adc #2.b
    sta scr0
+   phx
    ldx scr0
    lda.w RT_GHOSTGEN,x
    plx
    sta.w GHBUF+11,x
    rep #$20
    .ACCU 16
    rts

; Retire every afterimage snapshot.  FightTick normally ages these slots in
; GhostTick, but the ROUND/winner/select screens do not run it: without this
; the last trail stays in GHBUF and BuildOam keeps painting its cells over
; the intermission art.  Entered with JSL from fight.asm.
ClearGhostsFar:
    rep #$20
    .ACCU 16
    ldx #0
    txa
-   sta.w GHBUF,x
    inx
    inx
    cpx #GHP2*2.w
    bne -
    sep #$20
    .ACCU 8
    rtl

MkSmokeAnim:
.INCLUDE "gen_fight/mk_smoke.inc"
MkSmokePal: .INCBIN "gen_fight/mk_smoke_pal.bin"
MkSmokeChr: .INCBIN "gen_fight/mk_smoke.chr"
.ENDS

