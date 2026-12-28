; ============================================================================
; msu_intro.asm — MSU-1 full-screen video states (gamestate 14).
;
; Every video is a packet stream played by msu_opening.asm; this file enters
; and leaves the state.  MV_DEST tells the videos apart: 0 = the opening, 1 =
; THE KING OF FIGHTERS before the character select, 2 = ending1, 3 = the intro
; of the campaign's Rugal fight.
;
; It lives in ROM bank 126's free high-half tail at CPU $3E:D300.
; MsuIntroTickFar keeps the packet ring full and handles START and the finish;
; the NMI hook (IntroNmiHandler) plays one packet per vblank.
; ============================================================================

; DBR is $7E in every caller, so these are ordinary 16-bit WRAM addresses.
.DEFINE MV_FINISH   $8620                 ; .w the last packet was played
.DEFINE NMI_SAVE    $7E8630               ; 6-byte NMI scratch stash
.DEFINE MV_DEST     $8640                 ; .w 0 = title, 1 = select screen, 2 = ending1, 3 = Rugal
.DEFINE MV_STARTED  $8646                 ; .w 1 = video timeline may run
.DEFINE MV_VOICE    $8648                 ; .w 1 = callout queued in pre-roll

.BASE $C0
.BANK 126 SLOT 0
.ORGA $D300
.SECTION "MsuIntroVideo" FORCE

; A16/X16 on entry and exit (MainLoop leaves D=ENGINE_DP, DBR=$7E).
MsuIntroEnterFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #0
    sta.l $4200                            ; NMI off during the setup
    rep #$20
    .ACCU 16
    stz.w MV_DEST                          ; packets; finish -> title screen
    stz.w MV_FINISH
    stz.w MV_STARTED                       ; pre-roll: wait for the SPC queue
    jsl OpnStartFar                        ; fill the ring, reset the PPU, open the voices
    jml OpnMsuReady

; ---------------------------------------------------------------------------
; THE KING OF FIGHTERS, the arcade's animation before the character select
; (MSU_LOGO_*, tools/build_select_logo_stream.py: 85 arcade frames, 1.44 s).
; Entered from the mode-menu confirm path right after the select theme is
; queued, so the music and the "THE KING OF FIGHTERS" callout land with the
; animation.  Never returns: gamestate 14 owns the player, and MI_Handoff
; jumps to SIE_finish after the last frame.
; ---------------------------------------------------------------------------
.IF MSU_LOGO_CHUNKS > 0
MsuSelIntroEnterFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #ENGINE_DP.w
    tcd                                   ; callers may arrive with any D
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb                                   ; .w vars below are WRAM ($7E)
    lda.b msuok
    beq SIE_nomsu                          ; no .msu: plain select screen
    lda #0
    sta.l $4200                            ; NMI off during the setup
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w MV_DEST                          ; finish -> character select
    stz.w MV_STARTED                       ; pre-roll: wait for the SPC queue
    stz.w MV_VOICE                         ;   and for the callout effect
    ; A previous run leaves MV_FINISH set on purpose (see SIE_finish), and the
    ; tick reads that as "video over": clear it on every entry.
    stz.w MV_FINISH
    ; Blank before OpnStartFar turns the layers off: the menu is still on.
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l INIDISP
    rep #$20
    .ACCU 16
    jsl OpnStartFar                        ; fill the ring, reset the PPU
    sep #$20
    .ACCU 8
    lda #GS_INTRO_MSU.b                    ; same player state as the opening;
    sta.b gamestate                        ;   MV_DEST routes the exit
    lda #$81.b
    sta.l $4200                            ; NMI + autojoy back on
    rep #$20
    .ACCU 16
    jml MainLoop
SIE_nomsu:
    jmp SIE_finish                         ; no animation: straight to select

; Shared tail (also reached from MI_Handoff after the last frame).  PpuInit,
; LoadStaticGfx and StagePick already ran in MenuSelect; this is the part of
; MenuSelect's tail that was moved here, plus the voice de-duplication.
SIE_finish:
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w MV_FINISH                        ; a late vblank must not play a
                                           ;   packet over the new select art
    jsl YLFar_ShowSelect                   ; backdrop, then char select
    sep #$20
    .ACCU 8
    ; ShowSelect just cleared both lock latches.  The "you lose" repick asks
    ; for one side to stay locked; apply it here so the animated entry
    ; behaves like the old direct one.
    lda.w SEL_LOCK
    beq SIEF_nolock
    cmp #1.b
    bne SIEF_lock2
    lda #1
    sta.b lock1
    stz.b lock2
    bra SIEF_nolock
SIEF_lock2:
    lda #1
    sta.b lock2
    stz.b lock1
SIEF_nolock:
    stz.w SEL_LOCK
    ; Swallow the callout only when the logo really queued it: without a
    ; .msu there was no animation and ShowSelect's own callout must play.
    lda.w MV_VOICE
    beq SIEF_voice
    stz.b sfxtoken
SIEF_voice:
    lda #5
    sta.b gamestate                        ; ShowSelect re-enabled NMI already
    rep #$20
    .ACCU 16
    jml MainLoop
.ENDIF

; One MainLoop tick.  The vblank hook plays the packets; this routine keeps
; the ring full, honours START and handles the final hand-off.
MsuIntroTickFar:
    rep #$20
    .ACCU 16
    lda FP+F_JOYPR.w                       ; either pad's edges
    ora FP+F_JOYPR+FP2OFS.w
    and #$1000.w                           ; START only
    beq +
MIK_exit:
    jml MI_Handoff
+   lda.w MV_FINISH
    bne MIK_exit
    lda.w MV_STARTED
    bne MIK_running
    ; Pre-roll.  Select: MenuSelect just swapped in the select module, so the
    ; SPC is still loading the four UI effects and then the "THE KING OF
    ; FIGHTERS" callout, and each load blocks MainLoop for several frames.
    ; Hold a black screen until the queue drains, queue the callout, and start
    ; the picture with it.
    lda.l $7E46F8
    bne MIK_hold
    lda.w MV_DEST
    beq MIK_opening
    cmp #2.w
    bcs MIK_ending1                       ; ending1, Rugal's intro
    lda.w MV_VOICE
    bne MIK_waitvoice
    sep #$20
    .ACCU 8
    lda #1
    sta.b sfxtoken                         ; callout lands with frame 0
    sta.w MV_VOICE
    rep #$20
    .ACCU 16
    bra MIK_hold
MIK_opening:                              ; the theme's effects are loaded:
    jsl OpnPlayFar                        ;   voice and picture start together
    bra MIK_hold
MIK_ending1:
    inc.w MV_STARTED                      ; the song is on: start the scene
    bra MIK_hold
MIK_waitvoice:
    sep #$20
    .ACCU 8
    lda.b sfxtoken
    rep #$20
    .ACCU 16
    and #$00FF.w
    bne MIK_hold                           ; still loading the effect
    inc.w MV_STARTED                      ; the callout is on: so is the picture
    bra MIK_hold
MIK_running:
    jsl OpnFillFar                        ; keep the ring full
MIK_hold:
    sep #$20
    .ACCU 8
    lda #$81.b
    sta.l $4200
    rep #$20
    .ACCU 16
    jml MainLoop
; Leave gamestate 14 only after the video hook can no longer touch the
; PPU/VRAM: one that lands while TitleEnter loads the title art would play a
; packet over it.
MI_Handoff:
    sep #$20
    .ACCU 8
    lda #0
    sta.l $4200                            ; NMI off until TitleEnter re-enables
    lda #$80.b
    sta.l INIDISP                          ; blank before the handoff
    lda #0
    sta.l $002007                          ; stop the voice track (START skip)
    rep #$20
    .ACCU 16
    lda.w MV_DEST
.IF MSU_END1_CHUNKS > 0
    cmp #2.w
    bne ++
    jml MI_End1Done                       ; msu_opening.asm
++
.ENDIF
.IF MSU_RINTRO_CHUNKS > 0
    cmp #3.w
    bne ++
    jml MI_RugalIntroDone                 ; msu_opening.asm
++
.ENDIF
    jsl OpnStopFar                         ; the next screen expects BG scroll 0
    lda.w MV_DEST
    bne +
    stz.w MV_FINISH                        ; opening: NMI stays off until
    jml MsuTitleEnterBridge                ;   TitleEnter re-enables it
+   ; ShowSelect turns NMI back on before the select screen is complete:
    ; SIE_finish keeps MV_FINISH set so the video hook stays out of it.
    jml SIE_finish                         ; ShowSelect + gs 5 + MainLoop

; ---------------------------------------------------------------------------
; PVSnesLib NMI hook.  The library ISR transfers OAM and then jumps here
; before scanning the pads.  Playing the packet at this point gives its DMAs
; the full vblank window; after WaitForVBlank only part of it is left.
; Non-video states fall through to the library's consoleVblank unchanged.
; ---------------------------------------------------------------------------
IntroNmiHandler:
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    phd
    phb
.IFDEF KOF_PERF_VERIFY
    sep #$20
    .ACCU 8
    lda.l PV_DBG+15
    beq +
    lda.l PV_DBG+14
    inc a
    sta.l PV_DBG+14
+   rep #$30
    .ACCU 16
    .INDEX 16
.ENDIF
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$20
    .ACCU 16
    lda #ENGINE_DP.w
    tcd
    sep #$20
    .ACCU 8
    jsl HudHdmaNmiGate                     ; HUD gradient HDMA: fight states only
    lda gamestate
    cmp #GS_INTRO_MSU.b
    beq IntroNmi_video
    ; Present before the library waits for autojoy and scans controllers.
    ; Only an armed MainLoop wait may enter: its DP scratch is idle, unlike
    ; other NMIs that can interrupt a seek, audio load or screen setup.
    lda.w RT_PRESENT_READY
    beq IntroNmi_console
    lda.l vblank_flag
    beq IntroNmi_console
    stz.w RT_PRESENT_READY
    jsl FightPresentFar
IntroNmi_console:
    rep #$30
    .ACCU 16
    plb
    pld
    ply
    plx
    pla
    jml consoleVblank
IntroNmi_video:
    ldx #$05.w                            ; preserve scr0..scr2 for the tick
-   lda $10.b,x
    sta.l NMI_SAVE,x
    dex
    bpl -
    jsl OpnVblankFar
    sep #$20
    .ACCU 8
    lda #$0F.b
    sta.l INIDISP
    ldx #$05.w
-   lda.l NMI_SAVE,x
    sta $10.b,x
    dex
    bpl -
    rep #$30
    .ACCU 16
    plb
    pld
    ply
    plx
    pla
    rtl

.ENDS
