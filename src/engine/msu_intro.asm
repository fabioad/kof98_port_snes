; ============================================================================
; msu_intro.asm — MSU-1 full-screen opening video (gamestate 14).
;
; The M1VID1 container embedded in kof98-snes.msu holds 665 frames in the
; endings' format: 256x224, 4 bpp tiles, a 32x32 map and four 15-colour
; palette bands.  Frames are packed as
;
;     CHR (chr_len bytes) | 2048-byte map | 128-byte palette
;
; and the 8-byte table entry is { u32 offset, u16 chr_len, u16 ticks }.
;
; The player lives in ROM bank 126's free high-half tail at CPU $3E:D300.
; MsuIntroEnterFar loads the table and frame 0 once.  From then on the video
; is double-buffered: while frame N is on screen, the visible tick stages
; frame N+1 into the hidden tile/map buffer in 4864-byte chunks; the NMI hook
; (IntroNmiHandler) then performs the WRAM->VRAM DMA at the top of vblank.
; A chunk may straddle the CHR->map boundary; the consume splits it into a
; tile DMA and a map DMA instead of wasting a tick on the boundary.  When the
; frame's ticks expire, the swap (DMA palette + BG2 base) happens inside
; vblank, so the screen never goes blank between frames.  The table uses a ~15 fps
; cadence (665 frames), totalling 2658 ticks = 44.3 s at 60 Hz.
; MsuIntroTickFar only counts ticks and handles START/finish.
;
; MSU traffic is sector-aligned and double-DMA'd: $2001 -> MsuStageBuf, then
; MsuStageBuf+prefix -> $2118/$2119.  This is the same path the CHR streamer
; validated on the SD2SNES; reading the data port at an arbitrary in-sector
; offset can make its cache serve stale sectors.
; ============================================================================

; Double-buffer state.  DBR is $7E in every caller, so these are ordinary
; 16-bit WRAM addresses.  $7E8600-$7E87FF is free in the hybrid RAM map.
.DEFINE MV_ACTIVE   $8600                 ; .w 0 = A ($2000/$1800), 1 = B
.DEFINE MV_NEXT     $8602                 ; .w frame being streamed
.DEFINE MV_CHRLEFT  $8604                 ; .w bytes left in the CHR segment
.DEFINE MV_SRC0     $8606                 ; .w source low word
.DEFINE MV_SRC1     $8608                 ; .w source high word
.DEFINE MV_TOTAL    $860C                 ; .w bytes left in CHR+map
.DEFINE MV_CHR      $860E                 ; .w CHR length of the new frame
.DEFINE MV_TICKS    $8610                 ; .w display ticks of the new frame
.DEFINE MV_READY    $8612                 ; .w 1 = CHR/map/palette buffered
.DEFINE MV_PAL0     $8614                 ; .w palette source low word
.DEFINE MV_PAL1     $8616                 ; .w palette source high word
.DEFINE MV_CHRBASE  $8618                 ; .w hidden tile base word
.DEFINE MV_MAPBASE  $861A                 ; .w hidden map base word
.DEFINE MV_BGSC     $861C                 ; .w hidden BG2SC value
.DEFINE MV_NBA      $861E                 ; .w hidden BG12NBA value
.DEFINE MV_FINISH   $8620                 ; .w last frame elapsed
.DEFINE MV_LEN      $8622                 ; .w current chunk length
.DEFINE MV_VRAM     $8624                 ; .w current VRAM word address
.DEFINE MV_STAGED   $8626                 ; .w 1 = chunk ready in MsuVideoStage
.DEFINE MV_SPREFIX  $8628                 ; .w in-sector prefix of the staged chunk
.DEFINE MV_SLEN     $862A                 ; .w payload length of the staged chunk
.DEFINE MV_CHRPART  $862C                 ; .w CHR bytes inside the staged chunk
.DEFINE MV_LOCK     $862E                 ; .w 1 = visible tick is staging
.DEFINE NMI_SAVE    $7E8630               ; 6-byte NMI scratch stash
; Video descriptor, set once at entry so the same player serves the opening
; (665 frames) and the character-select logo (14 frames).
.DEFINE MV_TBL0     $8636                 ; .w frame table low word
.DEFINE MV_TBL1     $8638                 ; .w frame table high word
.DEFINE MV_BASE0    $863A                 ; .w payload base low word
.DEFINE MV_BASE1    $863C                 ; .w payload base high word
.DEFINE MV_NFRAMES  $863E                 ; .w frame count
.DEFINE MV_DEST     $8640                 ; .w 0 = title, 1 = select screen
.DEFINE MV_TMP      $8642                 ; .w scratch
.DEFINE MV_TLEN     $8644                 ; .w table bytes (frames * 8)
.DEFINE MV_STARTED  $8646                 ; .w 1 = video timeline may run
.DEFINE MV_VOICE    $8648                 ; .w 1 = callout queued in pre-roll
.DEFINE MV_PALBUF   $8700                 ; 128-byte palette buffer
.DEFINE MV_CHUNK    4864                 ; bytes staged during active display
.DEFINE MSU_VIDEO_POLL 65535             ; cold-start seek budget for the video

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
    stz.w MV_DEST                          ; finish -> title screen
    lda #MSU_VIDEO_TABLE_LO
    sta.w MV_TBL0
    lda #MSU_VIDEO_TABLE_HI
    sta.w MV_TBL1
    lda #MSU_VIDEO_BASE_LO
    sta.w MV_BASE0
    lda #MSU_VIDEO_BASE_HI
    sta.w MV_BASE1
    lda #MSU_VIDEO_FRAMES.w
    jsr MI_BeginVideo
    ; Arcade voice layer: MSU-1 audio track 1 (kof98-snes-1.pcm) plays over
    ; the Cipher SPC theme.  We only get here when msuok was set, and a
    ; missing .pcm just leaves the track silent ($2000 bit 3), so the intro
    ; is unchanged without the file.
    sep #$20
    .ACCU 8
    lda #$FF.b
    sta.l $002006                          ; volume
    lda #1.b
    sta.l $002004                          ; track 1 (low)
    lda #0
    sta.l $002005                          ; track 1 (high)
    ; Real hardware (FXPAK/SD2SNES) keeps $2000 bit 6 (audio busy) set while
    ; it opens the track file; a play written meanwhile is ignored.  Emulators
    ; finish instantly, which hid this.  Wait (bounded) for busy to clear,
    ; then skip the play if the file is missing (bit 3 = audio error).
    rep #$10
    .INDEX 16
    ldx #$0000
MIV_waitaud:
    lda.l $002000
    and #$40.b
    beq MIV_audready
    dex
    bne MIV_waitaud                        ; 65536 polls (~0.15 s) max
MIV_audready:
    lda.l $002000
    and #$48.b                             ; busy still set or track missing
    bne MIV_noplay
    lda #1.b
    sta.l $002007                          ; play, no repeat
MIV_noplay:
    rep #$20
    .ACCU 16
    jml OpnMsuReady

; ---------------------------------------------------------------------------
; Character-select logo animation (M1VID1 MSU_LOGO_*, 14 frames, 1.00 s).
; Entered from the mode-menu confirm path right after the select theme is
; queued, so the music and the "THE KING OF FIGHTERS" callout land with the
; animation.  Never returns: gamestate 19 owns the player, and MI_Handoff
; jumps to MsuSelIntroBridge when the last frame elapses.
; ---------------------------------------------------------------------------
.IF MSU_LOGO_FRAMES > 0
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
    ; A previous logo run leaves MV_FINISH set on purpose (the vblank hook
    ; must not re-assert BG2 over the new select art); the tick reads that as
    ; "video over" and would skip straight to the hand-off, so the animation
    ; only ever played once.  Clear the whole player state on every entry.
    stz.w MV_FINISH
    stz.w MV_ACTIVE
    stz.w MV_STAGED
    stz.w MV_LOCK
    stz.w MV_READY
    stz.w MV_TOTAL
    lda #$FFFF.w                           ;   to settle before frame 0 ticks.
    sta.w IN_MTICKS                        ;   Not MV_FINISH: the tick treats
                                           ;   that as "video over".  A swap
                                           ;   cannot be due while IN_MTICK <
                                           ;   IN_MTICKS; MsuIntroLoad sets the
                                           ;   real value when the video starts.
    lda #MSU_LOGO_TABLE_LO
    sta.w MV_TBL0
    lda #MSU_LOGO_TABLE_HI
    sta.w MV_TBL1
    lda #MSU_LOGO_BASE_LO
    sta.w MV_BASE0
    lda #MSU_LOGO_BASE_HI
    sta.w MV_BASE1
    lda #MSU_LOGO_FRAMES.w
    sta.w MV_NFRAMES
    ; Blank first: MI_SetRegs points TM at BG2 and moves its tile base while
    ; the menu's INIDISP is still on, so the first lines of the logo screen
    ; showed the old menu map for a frame.  Blank, then rebuild the video
    ; registers and wipe CGRAM + both BG2 maps so the pre-roll is black.
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l INIDISP
    jsr MI_SetRegs
    jsr MI_ResetVideo
    sep #$20                               ; MI_ResetVideo returns with A16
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
    sta.w MV_FINISH                        ; a late vblank must not re-assert
                                           ;   BG2 over the new select art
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

; ---------------------------------------------------------------------------
; Shared setup.  MV_TBL0/1 and MV_BASE0/1 must already hold the descriptor;
; A16 = frame count.  NMI must be off; the display is left blanked.
; ---------------------------------------------------------------------------
MI_BeginVideo:
    sta.w MV_NFRAMES
    ; Read the frame table into WRAM once.  A direct byte copy is enough
    ; here: it runs once and avoids the shared MsuReadAlignedFar path, whose
    ; 24-bit destination bank byte aliases the scr3 chunk counter in this DP
    ; layout.
    jsr MI_LoadTable
    jsr MI_SetRegs
    jsr MI_ResetVideo                      ; wipe the check screen's palette/maps
    rep #$20
    .ACCU 16
    stz.w IN_MFRAME
    stz.w IN_MTICK
    jsr MsuIntroLoad                       ; frame 0 -> buffer A
    rep #$20
    .ACCU 16
    stz.w MV_ACTIVE                        ; A is on screen
    stz.w MV_FINISH
    stz.w MV_STAGED                        ; no chunk is pending yet
    stz.w MV_LOCK
    lda #1.w
    jsr MI_BeginStream                     ; stream frame 1 into buffer B
    lda #1.w
    sta.w MV_STARTED                       ; timeline may run
    rep #$20
    .ACCU 16
    rts

; One MainLoop tick.  The vblank hook (MsuVideoVblank) performs the buffer
; swap and streams the next frame; this routine only counts ticks, honours
; START and handles the final hand-off.
MsuIntroTickFar:
    rep #$20
    .ACCU 16
    lda FP+F_JOYPR.w                       ; either pad's edges
    ora FP+F_JOYPR+FP2OFS.w
    and #$1000.w                           ; START only
    beq +
    jml MI_Handoff
+   lda.w MV_FINISH
    bne MI_Handoff
    lda.w MV_STARTED
    bne MIK_running
    ; Logo pre-roll: MenuSelect just swapped in the select module, so the SPC
    ; is still loading the four UI effects and then the "THE KING OF FIGHTERS"
    ; callout.  Each of those loads blocks MainLoop for several frames;
    ; starting the video now would stretch its first (black) frames and the
    ; 1.00 s cadence with them.  Hold the timeline on a black screen until the
    ; queue drains, queue the callout, and start frame 0 once it is playing.
    lda.l $7E46F8
    bne MIK_hold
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
MIK_waitvoice:
    sep #$20
    .ACCU 8
    lda.b sfxtoken
    rep #$20
    .ACCU 16
    and #$00FF.w
    bne MIK_hold                           ; still loading the effect
    sep #$20
    .ACCU 8
    lda #0
    sta.l $4200                            ; frame 0 load needs the DMA ports
    rep #$20
    .ACCU 16
    lda.w MV_NFRAMES
    jsr MI_BeginVideo
    sep #$20
    .ACCU 8
    lda #$81.b
    sta.l $4200
    rep #$20
    .ACCU 16
MIK_running:
    inc.w IN_MTICK
MIK_done:
    jsr MV_StageChunk                       ; stage the next chunk while visible
    sep #$20
    .ACCU 8
    lda #$81.b
    sta.l $4200                            ; NMI + autojoy back on
    rep #$20
    .ACCU 16
    jml MainLoop
MIK_hold:
    sep #$20
    .ACCU 8
    lda #$81.b
    sta.l $4200
    rep #$20
    .ACCU 16
    jml MainLoop
; Leave gamestate 14 only after the video hook can no longer touch the
; PPU/VRAM.  A pending NMI used to run MsuVideoVblank while TitleEnter was
; loading the title art: it re-asserted TM=BG2, consumed a staged chunk
; into the hidden tile/map buffer and could overwrite the title's OBJ font
; or BG1 map.  That produced the periodically distorted title screen after
; a full opening playback.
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
    stz.w MV_STAGED                        ; no chunk left for a late vblank
    stz.w MV_LOCK
    stz.w MV_READY
    stz.w MV_TOTAL
    lda.w MV_DEST
    bne +
    stz.w MV_FINISH                        ; opening: NMI stays off until
    jml MsuTitleEnterBridge                ;   TitleEnter re-enables it
+   ; Logo path: keep MV_FINISH set.  ShowSelect turns NMI back on before the
+   ; select screen is complete, and a vblank in that window must not run the
+   ; video hook (it would re-assert BGMODE/TM=BG2 over the new art).
    jml SIE_finish                         ; ShowSelect + gs 5 + MainLoop

; ---------------------------------------------------------------------------
; Load IN_MFRAME from the MSU into BG2.  Keeps the display blanked and NMI
; off while the PPU ports are busy; the caller restores NMI after the load.
; ---------------------------------------------------------------------------
MsuIntroLoad:
    sep #$20
    .ACCU 8
    lda #0
    sta.l NMITIMEN                         ; keep the ISR off the DMA ports
    lda #$80.b
    sta.l INIDISP                          ; forced blank
    rep #$20
    .ACCU 16
    jsr MI_GetEntry                        ; IN_MCHR/IN_MTICKS + scr0/scr2
    ; CHR -> BG2 tiles ($2000 word)
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l $2115                            ; increment after $2119
    rep #$20
    .ACCU 16
    lda #$2000.w
    sta.l $2116
    lda.w IN_MCHR
    sta.b scr3
    jsr MI_StreamVram
    ; map -> BG2 map ($1800 word)
    lda #$1800.w
    sta.l $2116
    lda #2048.w
    sta.b scr3
    jsr MI_StreamVram
    ; palette -> CGRAM 0
    sep #$20
    .ACCU 8
    lda #0
    sta.l $2121
    rep #$20
    .ACCU 16
    lda #128.w
    sta.b scr3
    jsr MI_StreamCgram
    ; Stay blanked.  The first gs14 vblank (FightPresentDispatch) enables
    ; the display after the check screen/PPU state has fully settled.
    rep #$20
    .ACCU 16
    rts

; Clear CGRAM and both BG2 map buffers while the display is blanked.  The
; MSU check screen leaves gray/white BG3 palettes and maps around; wiping
; them here guarantees no stale colours/tiles can peek through the first
; video frames.
MI_ResetVideo:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda #0
    sta.l $2121                            ; CGRAM 0
    ldx #0
-   sta.l $2122
    inx
    cpx #512.w                             ; all 256 colors
    bne -
    rep #$20
    .ACCU 16
    lda #$80.b
    sta.l $2115
    lda #$1800.w
    sta.l $2116
    lda #0
    ldx #1024.w
-   sta.l $2118
    dex
    bne -
    lda #$1C00.w
    sta.l $2116
    lda #0
    ldx #1024.w
-   sta.l $2118
    dex
    bne -
    rep #$20
    .ACCU 16
    rts

; Read the current frame's table entry and compute its absolute MSU offset.
MI_GetEntry:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w IN_MFRAME
    asl a
    asl a
    asl a                                  ; frame * 8
    tax
    lda.w MsuVideoTable,x                  ; u32 offset, low word
    sta.w IN_MOFF0
    lda.w MsuVideoTable+2,x                ; high word
    sta.w IN_MOFF1
    lda.w MsuVideoTable+4,x                ; chr_len
    sta.w IN_MCHR
    lda.w MsuVideoTable+6,x                ; ticks
    sta.w IN_MTICKS
    lda.w MV_BASE0
    clc
    adc.w IN_MOFF0
    sta.b scr0
    lda.w MV_BASE1
    adc.w IN_MOFF1
    sta.b scr2
    rts

; ---------------------------------------------------------------------------
; Stream scr3 bytes from the 32-bit MSU offset in scr0/scr2 to the VRAM word
; address already written to VMADDL/H.  VMAIN must be $80 (mode-1 DMA).
;
; Each pass stages one 512-byte sector in MsuStageBuf, then DMAs the payload
; from stage+prefix to VRAM.  The source advances by the bytes actually read
; (scr6), not by the payload count (scr5): on a non-aligned start the two
; differ by the in-sector prefix.
; ---------------------------------------------------------------------------
MI_StreamVram:
    rep #$20
    .ACCU 16
MISV_loop:
    lda.b scr3
    bne MISV_body
    rts
MISV_body:
    ; prefix inside the 512-byte MSU sector
    lda.b scr0
    and #$01FF.w
    sta.b scr4
    ; bytes to fetch from the aligned sector: min(512, prefix+remaining)
    lda.b scr3
    clc
    adc.b scr4
    cmp #512.w
    bcc +
    lda #512.w
+   sta.b scr6
    ; payload bytes this pass: min(512-prefix, remaining)
    lda #512.w
    sec
    sbc.b scr4
    cmp.b scr3
    bcc +
    lda.b scr3
+   sta.b scr5
    ; sector-aligned seek
    lda.b scr0
    and #$FE00.w
    sta.b scr0
    jsr MI_Seek
    ; MSU -> MsuStageBuf (fixed source $00:2001)
    lda #(MsuStageBuf & $FFFF).w
    sta.l $2181
    lda #$8008.w
    sta.l $4350                            ; DMAP5 mode 0, BBAD5 $80
    lda #$2001.w
    sta.l $4352
    lda.b scr6
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$00.b
    sta.l $4354
    lda #$7F.b
    sta.l $2183
    lda #$20.b
    sta.l MDMAEN
    ; MsuStageBuf+prefix -> VRAM ($2118/$2119, A increment)
    rep #$20
    .ACCU 16
    lda #$1801.w
    sta.l $4350
    lda #(MsuStageBuf & $FFFF).w
    clc
    adc.b scr4
    sta.l $4352
    lda.b scr5
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.l $4354
    lda #$20.b
    sta.l MDMAEN
    ; advance the source (read bytes) and remaining (payload bytes)
    rep #$20
    .ACCU 16
    lda.b scr0
    clc
    adc.b scr6
    sta.b scr0
    lda.b scr2
    adc #0
    sta.b scr2
    lda.b scr3
    sec
    sbc.b scr5
    sta.b scr3
    jmp MISV_loop

; ---------------------------------------------------------------------------
; Stream scr3 bytes from scr0/scr2 to CGRAM, starting at the CGADD the caller
; already wrote.  The palette is only 128 bytes, but the loop handles a
; sector crossing.
; ---------------------------------------------------------------------------
MI_StreamCgram:
    rep #$20
    .ACCU 16
MISC_loop:
    lda.b scr3
    bne MISC_body
    rts
MISC_body:
    lda.b scr0
    and #$01FF.w
    sta.b scr4
    lda.b scr3
    clc
    adc.b scr4
    cmp #512.w
    bcc +
    lda #512.w
+   sta.b scr6
    lda #512.w
    sec
    sbc.b scr4
    cmp.b scr3
    bcc +
    lda.b scr3
+   sta.b scr5
    lda.b scr0
    and #$FE00.w
    sta.b scr0
    jsr MI_Seek
    ; MSU -> MsuStageBuf
    lda #(MsuStageBuf & $FFFF).w
    sta.l $2181
    lda #$8008.w
    sta.l $4350
    lda #$2001.w
    sta.l $4352
    lda.b scr6
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$00.b
    sta.l $4354
    lda #$7F.b
    sta.l $2183
    lda #$20.b
    sta.l MDMAEN
    ; advance the source before reusing scr0 as the WRAM pointer
    rep #$20
    .ACCU 16
    lda.b scr0
    clc
    adc.b scr6
    sta.b scr0
    lda.b scr2
    adc #0
    sta.b scr2
    lda.b scr3
    sec
    sbc.b scr5
    sta.b scr3
    ; CGRAM copy: pointer = MsuStageBuf + prefix.  Use lptr (not scr0) so
    ; scr0 keeps the advanced source word for a palette that crosses a
    ; 512-byte sector and needs a second pass.
    lda #(MsuStageBuf & $FFFF).w
    clc
    adc.b scr4
    sta.b lptr
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.b lptr+2                          ; bank byte of the 24-bit ptr
    ldy #0
MISC_copy:
    lda [lptr],y
    sta.l $2122
    iny
    cpy.b scr5
    bcc MISC_copy
    rep #$20
    .ACCU 16
    jmp MISC_loop

; ---------------------------------------------------------------------------
; Prepare the hidden buffer for frame A.  Reads its table entry, computes the
; CHR/map/palette addresses and selects the buffer that is not on screen.
; A16 = frame index, returns A16.
; ---------------------------------------------------------------------------
MI_BeginStream:
    rep #$30
    .ACCU 16
    .INDEX 16
    sta.w MV_NEXT
    asl a
    asl a
    asl a                                  ; frame * 8
    tax
    lda.w MsuVideoTable,x                  ; offset low word
    sta.b scr0
    lda.w MsuVideoTable+2,x                ; offset high word
    sta.b scr2
    lda.w MV_BASE0
    clc
    adc.b scr0
    sta.w MV_SRC0
    lda.w MV_BASE1
    adc.b scr2
    sta.w MV_SRC1
    lda.w MsuVideoTable+4,x                ; chr_len
    sta.w MV_CHR
    lda.w MsuVideoTable+6,x                ; ticks
    sta.w MV_TICKS
    lda.w MV_CHR
    sta.w MV_CHRLEFT
    clc
    adc #2048.w
    sta.w MV_TOTAL
    ; palette source = frame base + chr_len + 2048
    lda.w MV_SRC0
    clc
    adc.w MV_CHR
    sta.b scr0
    lda.w MV_SRC1
    adc #0
    sta.b scr2
    lda.b scr0
    clc
    adc #2048.w
    sta.w MV_PAL0
    lda.b scr2
    adc #0
    sta.w MV_PAL1
    stz.w MV_READY
    ; target the buffer that is not active
    lda.w MV_ACTIVE
    bne MIB_targetA
    lda #$5000.w
    sta.w MV_CHRBASE
    lda #$1C00.w
    sta.w MV_MAPBASE
    lda #$1C.w
    sta.w MV_BGSC
    lda #$50.w
    sta.w MV_NBA
    bra MIB_target_done
MIB_targetA:
    lda #$2000.w
    sta.w MV_CHRBASE
    lda #$1800.w
    sta.w MV_MAPBASE
    lda #$18.w
    sta.w MV_BGSC
    lda #$20.w
    sta.w MV_NBA
MIB_target_done:
    lda.w MV_CHRBASE
    sta.w MV_VRAM
    rts

; ---------------------------------------------------------------------------
; Read the 128-byte palette at MV_PAL0/1 into MV_PALBUF and mark the stream
; ready.  Runs inside a vblank; 128 CPU reads are cheap.
; ---------------------------------------------------------------------------
MI_ReadPalette:
    rep #$30
    .ACCU 16
    .INDEX 16
    ; Read prefix+128 bytes from the aligned sector into MsuStageBuf, then
    ; copy the 128-byte payload.  Direct reads at a non-zero in-sector offset
    ; can make the SD2SNES cache serve stale sectors.
    lda.w MV_PAL0
    and #$01FF.w
    sta.w MSU_PREFIX
    lda.w MV_PAL0
    and #$FE00.w
    sta.b scr0
    lda.w MV_PAL1
    sta.b scr2
    jsr MI_Seek
    lda.w MSU_PREFIX
    clc
    adc #128.w
    sta.w MV_LEN
    lda #(MsuStageBuf & $FFFF).w
    sta.l $2181
    lda #$8008.w
    sta.l $4350
    lda #$2001.w
    sta.l $4352
    lda.w MV_LEN
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$00.b
    sta.l $4354
    lda #$7F.b
    sta.l $2183
    lda #$20.b
    sta.l MDMAEN
    ; copy the palette out of stage+prefix
    rep #$20
    .ACCU 16
    lda #(MsuStageBuf & $FFFF).w
    clc
    adc.w MSU_PREFIX
    sta.b scr0
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.b scr1
    ldy #0
-   lda [scr0],y
    sta.w MV_PALBUF,y
    iny
    cpy #128.w
    bcc -
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w MV_READY
    rts

; ---------------------------------------------------------------------------
; Swap the hidden buffer on screen: copy its palette to CGRAM, program the
; new BG2 base, advance IN_MFRAME and start streaming the following frame.
; Called from the vblank hook, so none of this is visible.
; ---------------------------------------------------------------------------
MI_SwapBuffers:
    sep #$20
    .ACCU 8
    lda #0
    sta.l $2121                            ; CGRAM 0
    ; 128-byte palette via GPDMA ch6.  The CPU loop this replaces spent
    ; most of the vblank window on CGRAM writes and pushed the swap into
    ; the visible area, blacking out the top scanlines.
    rep #$20
    .ACCU 16
    lda #$2200.w                        ; mode 0, BBAD6 $22 (CGDATA)
    sta.l $4360
    lda #(MV_PALBUF & $FFFF).w
    sta.l $4362
    sep #$20
    .ACCU 8
    lda #$7E.b
    sta.l $4364
    lda #128.b
    sta.l $4365
    stz $4366
    lda #$40.b                            ; channel 6
    sta.l MDMAEN
    lda.w MV_BGSC
    sta.l $2108                            ; BG2SC
    lda.w MV_NBA
    sta.l $210B                            ; BG12NBA
    lda #$01.b
    sta.l $2105                            ; BGMODE 1
    lda #$02.b
    sta.l $212C                            ; TM = BG2
    rep #$20
    .ACCU 16
    lda.w MV_NEXT
    sta.w IN_MFRAME
    lda.w MV_TICKS
    sta.w IN_MTICKS
    stz.w IN_MTICK
    lda.w MV_ACTIVE
    eor #1.w
    sta.w MV_ACTIVE
    lda.w IN_MFRAME
    inc a
    cmp.w MV_NFRAMES
    bcs MISB_no_next
    jsr MI_BeginStream
    bra MISB_done
MISB_no_next:
    stz.w MV_READY
    stz.w MV_TOTAL
MISB_done:
    rts

; ---------------------------------------------------------------------------
; Vblank hook for gamestate 14, called at the top of vblank by
; FightPresentDispatch.  It re-asserts the PPU mode, performs a due buffer
; swap, and streams at most MV_CHUNK bytes into the hidden VRAM buffer.
; ---------------------------------------------------------------------------
MsuVideoVblank:
    ; Once the last frame has elapsed the visible tick owns the hand-off.
    ; Never re-assert BG2 (or consume a staged chunk) afterwards: a late
    ; vblank during TitleEnter used to overwrite the title map/OBJ.
    sep #$20
    .ACCU 8
    lda.w MV_FINISH
    bne MVV_out
    ; Keep BG2 on the active buffer even if the library ISR touched the PPU.
    lda #$01.b
    sta.l $2105                            ; BGMODE 1
    lda #$02.b
    sta.l $212C                            ; TM = BG2 only
    lda #0
    sta.l $212D                            ; TS off
    sta.l $210F
    sta.l $210F                            ; BG2HOFS 0
    sta.l $2110
    sta.l $2110                            ; BG2VOFS 0
    lda.w MV_ACTIVE
    bne MVV_activeB
    lda #$18.b
    sta.l $2108
    lda #$20.b
    sta.l $210B
    bra MVV_regs_done
MVV_activeB:
    lda #$1C.b
    sta.l $2108
    lda #$50.b
    sta.l $210B
MVV_regs_done:
    rep #$20
    .ACCU 16
    ; Consume one pre-staged chunk (WRAM -> VRAM only; the MSU read ran
    ; during the visible part of the previous frame).
    lda.w MV_STAGED
    beq MVV_check_swap
    jsr MV_ConsumeChunk
MVV_check_swap:
    ; A swap is due when the tick counter has reached the frame's ticks.
    lda.w IN_MTICK
    cmp.w IN_MTICKS
    bcc MVV_out
    lda.w MV_NFRAMES
    dec a
    sta.w MV_TMP
    lda.w IN_MFRAME
    cmp.w MV_TMP
    bcs MVV_finish
    lda.w MV_READY
    beq MVV_out
    jsr MI_SwapBuffers
    bra MVV_out
MVV_finish:
    lda #1.w
    sta.w MV_FINISH
MVV_out:
    rep #$20
    .ACCU 16
    rtl

; ---------------------------------------------------------------------------
; Copy the staged chunk from MsuVideoStage to VRAM.  Called from the vblank
; hook, so the forced blank around the DMA is invisible.
; ---------------------------------------------------------------------------
MV_ConsumeChunk:
    rep #$20
    .ACCU 16
    sep #$20
    .ACCU 8
    lda #$8F.b
    sta.l INIDISP                          ; blank during the VRAM DMAs
    lda #$80.b
    sta.l $2115                            ; increment after $2119
    rep #$20
    .ACCU 16
    lda #$1801.w
    sta.l $4350                            ; mode 1, BBAD5 $2118
    sep #$20
    .ACCU 8
    lda #$7E.b
    sta.l $4354
    rep #$20
    .ACCU 16
    ; A chunk may cross the CHR -> map boundary.  Split the VRAM DMA
    ; into a CHR part and a map part; the staged bytes are contiguous.
    lda.w MV_SLEN
    cmp.w MV_CHRLEFT
    bcc +
    lda.w MV_CHRLEFT
+   sta.w MV_CHRPART
    beq MVC_map
    ; CHR part -> tile page
    lda.w MV_VRAM
    sta.l $2116
    lda #(MsuVideoStage & $FFFF).w
    clc
    adc.w MV_SPREFIX
    sta.l $4352
    lda.w MV_CHRPART
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$20.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    lda.w MV_CHRPART
    lsr a
    clc
    adc.w MV_VRAM
    sta.w MV_VRAM
    lda.w MV_SRC0
    clc
    adc.w MV_CHRPART
    sta.w MV_SRC0
    lda.w MV_SRC1
    adc #0
    sta.w MV_SRC1
    lda.w MV_CHRLEFT
    sec
    sbc.w MV_CHRPART
    sta.w MV_CHRLEFT
    lda.w MV_TOTAL
    sec
    sbc.w MV_CHRPART
    sta.w MV_TOTAL
    lda.w MV_CHRLEFT
    bne MVC_finish
    lda.w MV_MAPBASE                       ; CHR done: next bytes are the map
    sta.w MV_VRAM
MVC_map:
    ; map part -> map page
    lda.w MV_SLEN
    sec
    sbc.w MV_CHRPART
    beq MVC_finish
    sta.w MV_LEN
    lda.w MV_VRAM
    sta.l $2116
    lda #(MsuVideoStage & $FFFF).w
    clc
    adc.w MV_SPREFIX
    clc
    adc.w MV_CHRPART
    sta.l $4352
    lda.w MV_LEN
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$20.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    lda.w MV_LEN
    lsr a
    clc
    adc.w MV_VRAM
    sta.w MV_VRAM
    lda.w MV_SRC0
    clc
    adc.w MV_LEN
    sta.w MV_SRC0
    lda.w MV_SRC1
    adc #0
    sta.w MV_SRC1
    lda.w MV_TOTAL
    sec
    sbc.w MV_LEN
    sta.w MV_TOTAL
MVC_finish:
    stz.w MV_STAGED
    rep #$20
    .ACCU 16
    rts

; ---------------------------------------------------------------------------
; Stage one chunk from the MSU into MsuVideoStage.  Called from the tick,
; i.e. during the visible part of the frame, so the MSU read/DMA never eats
; into vblank.  When the last map chunk is staged, the palette is read into
; MV_PALBUF in the same pass, ready for the vblank swap.
; ---------------------------------------------------------------------------
MV_StageChunk:
    rep #$20
    .ACCU 16
    lda.w MV_STAGED
    bne MVS_out
    lda.w MV_READY
    bne MVS_out
    lda.w MV_TOTAL
    beq MVS_out
    lda #1.w
    sta.w MV_LOCK                          ; the NMI hook must not touch MV_*
    lda.w MV_TOTAL
    cmp #MV_CHUNK.w
    bcc +
    lda #MV_CHUNK.w
+   sta.w MV_SLEN
    ; sector-aligned seek
    lda.w MV_SRC0
    and #$01FF.w
    sta.w MV_SPREFIX
    lda.w MV_SRC0
    and #$FE00.w
    sta.b scr0
    lda.w MV_SRC1
    sta.b scr2
    jsr MI_Seek
    ; MSU -> MsuVideoStage (channel 4, fixed source $00:2001)
    lda #(MsuVideoStage & $FFFF).w
    sta.l $2181
    lda #$8008.w
    sta.l $4340
    lda #$2001.w
    sta.l $4342
    lda.w MV_SPREFIX
    clc
    adc.w MV_SLEN
    sta.l $4345
    sep #$20
    .ACCU 8
    lda #$00.b
    sta.l $4344
    lda #$7E.b
    sta.l $2183
    lda #$10.b                            ; channel 4
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w MV_STAGED
    ; If this chunk completes the CHR+map payload, read the palette now.
    lda.w MV_SLEN
    cmp.w MV_TOTAL
    bne MVS_out
    jsr MI_ReadPalette
MVS_out:
    stz.w MV_LOCK
    rep #$20
    .ACCU 16
    rts

; Re-assert the Mode 1/BG2-only setup.  Other front-end ticks (and the
; library NMI) may touch the PPU registers while the video is running.
MI_SetRegs:
    sep #$20
    .ACCU 8
    lda #$01.b
    sta.l $2105                            ; BGMODE 1
    lda #$18.b
    sta.l $2108                            ; BG2SC: map word $1800, 32x32
    lda #$20.b
    sta.l $210B                            ; BG12NBA: BG2 tiles word $2000
    lda #$02.b
    sta.l $212C                            ; TM = BG2 only
    lda #0
    sta.l $212D                            ; TS off
    sta.l $210F
    sta.l $210F                            ; BG2HOFS 0
    sta.l $2110
    sta.l $2110                            ; BG2VOFS 0
    rep #$20
    .ACCU 16
    rts

; Copy the M1VID1 frame table into MsuVideoTable.  The table starts at
; video_off+24, i.e. at a non-zero in-sector offset; direct reads there can
; make the SD2SNES cache serve the wrong sector and corrupt the first frame
; entries.  Read from the aligned sector into MsuStageBuf, then copy the
; requested window.
MI_LoadTable:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MV_TBL0
    and #$01FF.w
    sta.w MSU_PREFIX
    lda.w MV_TBL0
    and #$FE00.w
    sta.b scr0
    lda.w MV_TBL1
    sta.b scr2
    jsr MI_Seek
    lda.w MV_NFRAMES
    asl a
    asl a
    asl a                                  ; frames * 8
    sta.w MV_TLEN
    clc
    adc.w MSU_PREFIX
    sta.w MV_LEN
    lda #(MsuStageBuf & $FFFF).w
    sta.l $2181
    lda #$8008.w
    sta.l $4350
    lda #$2001.w
    sta.l $4352
    lda.w MV_LEN
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$00.b
    sta.l $4354
    lda #$7F.b
    sta.l $2183
    lda #$20.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    lda #(MsuStageBuf & $FFFF).w
    clc
    adc.w MSU_PREFIX
    sta.b scr0
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.b scr1                            ; bank byte at scr0+2
    ldy #0
-   lda [scr0],y
    sta.w MsuVideoTable,y
    iny
    cpy.w MV_TLEN
    bcc -
    rep #$20
    .ACCU 16
    rts

; Wait for the pending MSU seek.  Bounded like the CHR streamer; if the
; board never answers the DMA simply transfers stale bytes rather than
; hanging the intro.
MI_Seek:
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    ldx #MSU_VIDEO_POLL.w               ; let a running seek finish first: the
-   lda.l $2000                         ;   SD2SNES loses one written over it
    bpl +
    dex
    bne -
+   lda.b scr0
    sta.l $2000
    lda.b scr0+1
    sta.l $2001
    lda.b scr2
    sta.l $2002
    lda.b scr2+1
    sta.l $2003
    ldx #MSU_VIDEO_POLL.w
-   lda.l $2000
    bpl +
    dex
    bne -
+   rep #$20
    .ACCU 16
    rts


; ---------------------------------------------------------------------------
; PVSnesLib NMI hook.  The library ISR transfers OAM and then jumps here
; before scanning the pads.  Running the video consume/swap at this point
; gives the VRAM DMA the full vblank window; doing it after WaitForVBlank
; left only part of vblank and blanked the top scanlines on some frames.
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
    lda.w MV_LOCK                         ; visible tick is mid-update: skip
    bne IntroNmi_restore
    rep #$20
    .ACCU 16
    jsl MsuVideoVblank
    sep #$20
    .ACCU 8
    lda #$0F.b
    sta.l INIDISP
IntroNmi_restore:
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
