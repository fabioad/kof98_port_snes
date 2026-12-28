; ============================================================================
; msu_opening.asm — the arcade's animated opening, streamed from the .msu.
; Three more videos play through here, with SPC music only: MV_DEST = 1, THE
; KING OF FIGHTERS before the character select (tools/build_select_logo_stream.py),
; MV_DEST = 2, ending1, Omega Rugal's ship (tools/build_ending1_stream.py), and
; MV_DEST = 3, the intro of the campaign's Rugal fight
; (tools/build_rugal_intro_stream.py).
;
; The data comes from the N64 port's 60 fps opening, rewritten by
; tools/build_opening_stream.py as one packet per vblank: VRAM and CGRAM DMAs
; with their data inline, then the PPU registers.  Tiles that do not change are
; never sent again, so it needs about 1 KB per frame.
;
;   OpnFillFar    visible tick: MSU -> 16 KiB WRAM ring, 2048 bytes at a time
;   OpnVblankFar  NMI: plays the next packet straight out of the ring
;
; Each side owns one 16-bit byte counter (OP_WR / OP_RD), so neither needs a
; lock.  A packet that finds the ring empty, or vblank too far gone, is held
; for the next vblank; the picture then catches up through the light packets,
; so it does not drift from the voice track.
; ============================================================================
.DEFINE OP_RING     $8800                 ; $7E:8800-$C7FF (MsuOpeningRing)
.DEFINE OP_MASK     $3FFF
.DEFINE OP_CHUNK    2048
.DEFINE OP_GIVEUP   300                   ; vblanks behind (5 s) before giving up
.DEFINE OP_FILL     3                     ; chunks per tick, as in the generator
.DEFINE OP_WR       $8650                 ; .w bytes put in the ring
.DEFINE OP_RD       $8652                 ; .w bytes taken from the ring
.DEFINE OP_SRC0     $8654                 ; .w next chunk's file offset, low
.DEFINE OP_SRC1     $8656                 ; .w                           high
.DEFINE OP_LEFT     $8658                 ; .w chunks still in the file
.DEFINE OP_LEN      $865A                 ; .w length of the current packet
.DEFINE OP_CNT      $865C                 ; .w register pairs left
.DEFINE OP_BEHIND   $865E                 ; .w vblanks owed to the timeline
.DEFINE OP_HELD     $8660                 ; .w times a due packet had to wait
.DEFINE OP_VMAX     $8662                 ; .w last scanline any packet reached
.DEFINE OP_TICK     $8664                 ; .w packets played
.DEFINE OP_TODO     $8666                 ; .w chunks left in this tick

.BASE $00
.BANK 64 SLOT 0
.ORGA $4940                               ; after MsuPendingSeek
.SECTION "MsuOpeningStream" FORCE

; NMI off, display blanked, DB = $7E, A16/X16.
OpnStartFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #OP_TICK-OP_WR
-   stz.w OP_WR,x
    dex
    dex
    bpl -
    lda.w MV_DEST
    beq OS_opening
    dec a
    bne OS_ending1
    lda #MSU_LOGO_BASE_LO
    sta.w OP_SRC0
    lda #MSU_LOGO_BASE_HI
    sta.w OP_SRC1
    lda #MSU_LOGO_CHUNKS
    bra OS_source
OS_opening:
    lda #MSU_VIDEO_BASE_LO
    sta.w OP_SRC0
    lda #MSU_VIDEO_BASE_HI
    sta.w OP_SRC1
    lda #MSU_VIDEO_CHUNKS
    bra OS_source
OS_ending1:
    lda #$E0E0                            ; its packets only send the OAM bytes
    ldx #510                              ;   that change: start with no sprites
-   sta.w OAMBUF,x
    dex
    dex
    bpl -
    ldx #30
-   stz.w OAMBUF+512,x
    dex
    dex
    bpl -
    lda.w MV_DEST
    cmp #3
    beq OS_rugal
    lda #MSU_END1_BASE_LO
    sta.w OP_SRC0
    lda #MSU_END1_BASE_HI
    sta.w OP_SRC1
    lda #MSU_END1_CHUNKS
    bra OS_source
OS_rugal:
    lda #MSU_RINTRO_BASE_LO
    sta.w OP_SRC0
    lda #MSU_RINTRO_BASE_HI
    sta.w OP_SRC1
    lda #MSU_RINTRO_CHUNKS
OS_source:
    sta.w OP_LEFT
    jsr OpnScrollZero
    sep #$20
    .ACCU 8
    lda #0
    sta.l $00420C                         ; no HDMA: the ring DMAs use channel 4
    sta.l $002106                         ; mosaic off
    ldx #$0E
-   sta.l $002123,x                       ; $2123-$2131: no windows, layers or
    dex                                   ;   colour math until a packet asks
    bpl -
    sta.l $002121
    ldx #512
-   sta.l $002122
    dex
    bne -
    rep #$20
    .ACCU 16
    lda #(OP_MASK+1)/OP_CHUNK
    jsr OpnFill
    lda.w MV_DEST
    beq +
    rtl                                   ; only the opening has an MSU audio track
+
    ; Arcade voice layer: MSU-1 audio track 1 (kof98-snes-1.pcm) plays over
    ; the Cipher SPC theme.  Open it here; OpnPlayFar starts it together with
    ; the first packet.  We only get here when msuok was set, and a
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
    ; finish instantly, which hid this.  Wait (bounded) for busy to clear.
    rep #$10
    .INDEX 16
    ldx #$0000
OS_waitaud:
    lda.l $002000
    and #$40.b
    beq OS_audready
    dex
    bne OS_waitaud                        ; 65536 polls (~0.15 s) max
OS_audready:
    rep #$20
    .ACCU 16
    rtl

; First tick after the pre-roll.  A16/X16 in and out.
OpnPlayFar:
    sep #$20
    .ACCU 8
    lda.l $002000
    and #$48.b                            ; busy still set or track missing
    bne +
    lda #1.b
    sta.l $002007                         ; play, no repeat
+   rep #$20
    .ACCU 16
    inc.w MV_STARTED
    rtl

; BG1-BG4 scroll to 0 (two writes each).
OpnScrollZero:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    ldx #7
    lda #0
-   sta.l $00210D,x
    sta.l $00210D,x
    dex
    bpl -
    plp
    rts

; The packets move all four scrolls; the title only sets the ones it uses.
OpnStopFar:
    jsr OpnScrollZero
    rtl

; ---------------------------------------------------------------------------
; Top the ring up.  Runs in the tick, and the NMI may land anywhere in it.
; ---------------------------------------------------------------------------
OpnFillFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #OP_FILL
    jsr OpnFill
    rtl

OpnFill:                                  ; A16 = chunk limit
    sta.w OP_TODO
OF_chunk:
    lda.w OP_LEFT
    beq OF_done
    lda.w OP_WR
    sec
    sbc.w OP_RD
    cmp #OP_MASK+2-OP_CHUNK               ; room for a whole chunk?
    bcs OF_done
    jsr OpnSeek
    bcs OF_done                           ; card too slow: same chunk next tick
    lda.w OP_WR
    and #OP_MASK
    clc
    adc #OP_RING
    tay                                   ; ring address of this sector
    ldx #OP_CHUNK/512
OF_sector:
    jsr OpnWaitLine
    tya
    sta.l $002181
    lda #$8008                            ; fixed source -> $2180
    sta.l $004340
    lda #$2001
    sta.l $004342
    lda #512
    sta.l $004345
    sep #$20
    .ACCU 8
    lda #0
    sta.l $004344
    sta.l $002183                         ; bank $7E
    lda #$10                              ; channel 4
    sta.l $00420B
    rep #$21
    .ACCU 16
    tya
    adc #512
    tay
    dex
    bne OF_sector
    lda.w OP_SRC0
    clc
    adc #OP_CHUNK
    sta.w OP_SRC0
    bcc +
    inc.w OP_SRC1
+   dec.w OP_LEFT
    lda.w OP_WR
    clc
    adc #OP_CHUNK
    sta.w OP_WR                           ; publish: the NMI may use it now
    dec.w OP_TODO
    bne OF_chunk
OF_done:
    rts

; Point the MSU at OP_SRC0/1.  A seek written over a running one is lost on
; the SD2SNES, so wait before and after; both waits are bounded.  Carry set:
; still busy, and $2001 would return old bytes (one wrong chunk derails every
; packet after it), so nothing may be read.
OpnSeek:
    sep #$20
    .ACCU 8
    ldx #$FFFF
-   lda.l $002000
    bpl +
    dex
    bne -
    bra OS_busy
+   lda.w OP_SRC0
    sta.l $002000
    lda.w OP_SRC0+1
    sta.l $002001
    lda.w OP_SRC1
    sta.l $002002
    lda.w OP_SRC1+1
    sta.l $002003
    ldx #$FFFF
-   lda.l $002000
    bpl +
    dex
    bne -
OS_busy:
    rep #$21
    .ACCU 16
    sec
    rts
+   rep #$21
    .ACCU 16
    rts

; A 512-byte DMA holds the CPU for three lines.  Do not start one that would
; delay the NMI of line 225.
OpnWaitLine:
    phx
-   jsr OpnLine
    cmp #221
    bcc +
    cmp #226
    bcc -
+   plx
    rts

OpnLine:                                  ; -> A16 = scanline
    sep #$20
    .ACCU 8
    lda.l $00213F                         ; reset the high/low flip-flop
    lda.l $002137
    lda.l $00213D
    xba
    lda.l $00213D
    and #1
    xba
    rep #$20
    .ACCU 16
    rts

; ---------------------------------------------------------------------------
; Vblank hook (IntroNmi_video).  DB = $7E; D is restored.
; ---------------------------------------------------------------------------
OpnVblankFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MV_FINISH
    beq +
    rtl
+   lda.w MV_STARTED
    bne +
    rtl                                   ; pre-roll: black until the voice starts
+   phd
    lda #$4300
    tcd
    inc.w OP_BEHIND                       ; one more packet is due
OV_next:
    lda.w OP_RD
    and #OP_MASK
    tay
    clc
    adc #OP_RING
    tax
    lda.w OP_WR
    sec
    sbc.w OP_RD
    beq OV_hold                           ; ring empty
    sta.w OP_LEN                          ; bytes available, for now
    lda.w $0000,x
    beq OV_end
    cmp #$FFFF
    beq OV_wrap
    cmp.w OP_LEN
    beq +
    bcs OV_hold                           ; not all of it is here yet
+   sta.w OP_LEN
    jsr OpnLine
    cmp #225
    bcc OV_hold
    cmp.w $0002,x
    beq +
    bcs OV_hold                           ; would run past vblank
+   jsr OpnPacket
    lda.w OP_RD
    clc
    adc.w OP_LEN
    sta.w OP_RD
    inc.w OP_TICK
    dec.w OP_BEHIND
    bne OV_next                           ; late: try to catch up
    pld
    rtl
OV_wrap:                                  ; skip to the start of the ring
    tya
    eor #OP_MASK
    inc a                                 ; bytes up to the end
    cmp.w OP_LEN
    beq +
    bcs OV_hold
+   clc
    adc.w OP_RD
    sta.w OP_RD
    bra OV_next
OV_end:
    lda #1
    sta.w MV_FINISH
    pld
    rtl
OV_hold:
    ; Nothing is checked on the way here: the largest packets end on the last
    ; line of vblank.  A bad length never fits and ends up here as well.
    lda.w OP_BEHIND
    cmp #OP_GIVEUP
    bcs OV_end                            ; the stream is dead: go to the title
    inc.w OP_HELD
    pld
    rtl

; Play the packet at X.  D = $4300; channel 5.
OpnPacket:
    sep #$20
    .ACCU 8
    lda #$80
    sta.l $002100                         ; the NMI hook turns it back on
    sta.l $002115
    lda #$7E
    sta.b $54
    rep #$21
    .ACCU 16
    txa
    adc #4
    tax
    lda #$1801                            ; words to $2118/9
    sta.b $50
    lda.w $0000,x
    beq OP_cgram
OP_vrun:
    sta.b $55
    lda.w $0002,x
    sta.l $002116
    jsr OpnRun
    lda.w $0000,x
    bne OP_vrun
OP_cgram:
    inx
    inx
    lda #$2200                            ; bytes to $2122
    sta.b $50
    lda.w $0000,x
    beq OP_regs
OP_crun:
    sta.b $55
    lda.w $0002,x
    bmi OP_oam
    sep #$20
    .ACCU 8
    sta.l $002121
    rep #$20
    .ACCU 16
    jsr OpnRun
OP_cnext:
    lda.w $0000,x
    bne OP_crun
OP_regs:
    lda.w $0002,x
    beq OP_done
    sta.w OP_CNT
    txy
OP_reg:
    lda.w $0004,y
    and #$00FF
    tax
    sep #$20
    .ACCU 8
    lda.w $0005,y
    sta.l $002100,x
    rep #$20
    .ACCU 16
    iny
    iny
    dec.w OP_CNT
    bne OP_reg
OP_done:
    jsr OpnLine
    cmp #225
    bcs +
    adc #262                              ; ran into the next picture
+   cmp.w OP_VMAX
    bcc +
    sta.w OP_VMAX
+   rts

; A run for the sprites (bit 15 of the index): patch OAMBUF, which FightNmi
; sends again every frame, and send it now so it lands with this packet.
OP_oam:
    and #$7FFF
    clc
    adc #OAMBUF
    tay
    lda.w $0000,x
    dec a
    inx
    inx
    inx
    inx
    mvn $7E,$7E                           ; X -> next run
    lda #0
    sta.l $002102
    lda #$0400                            ; bytes to $2104
    sta.b $50
    lda #OAMBUF
    sta.b $52
    lda #544
    sta.b $55
    sep #$20
    .ACCU 8
    lda #$20
    sta.l $00420B
    rep #$20
    .ACCU 16
    lda #$2200                            ; back to CGRAM
    sta.b $50
    bra OP_cnext

; DMA the run whose header is at X; X -> next run.
OpnRun:
    txa
    clc
    adc #4
    sta.b $52
    sep #$20
    .ACCU 8
    lda #$20
    sta.l $00420B
    rep #$20
    .ACCU 16
    ldx.b $52                             ; the DMA left it past the data
    rts

; ---------------------------------------------------------------------------
; ending1 (EndEnter): the arcade's Omega Rugal scene.  Returns only without
; the data file; EndEnter then shows the still screens.  D = ENGINE_DP,
; DB = $7E, A8/X16, NMI off.
; ---------------------------------------------------------------------------
.IF MSU_END1_CHUNKS > 0
MsuEnd1EnterFar:
    .ACCU 8
    .INDEX 16
    lda.b msuok
    bne +
    rtl
+   rep #$10
    .INDEX 16
    ldx #2.w
MsuSceneEnter:                            ; X = MV_DEST
    stx.w MV_DEST
    lda #$80.b
    sta.l INIDISP                          ; black while the song loads
    lda #SONG_LDANCE.b
    jsl OptCall_MusPlaySong
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda #0
    sta.l $4200                            ; the song load turned NMI back on
    lda #$80.b
    sta.l INIDISP
    rep #$20
    .ACCU 16
    stz.w MV_FINISH
    stz.w MV_STARTED
    jsl OpnStartFar
    sep #$20
    .ACCU 8
    lda #GS_INTRO_MSU.b
    sta.b gamestate
    lda #$81.b
    sta.l $4200
    rep #$20
    .ACCU 16
    jml MainLoop

; The scene is over, or START: leave the ending on the last tick of the last
; ending1 screen.  CjEndRouteFar and EndTick go on from there as always.
MI_End1Done:
    .ACCU 16
    jsl OpnStopFar
    lda #1.w
    sta.w E_TICK
    lda #0.w
    ldx #$007E.w
-   sta.w IN_FCUR,x                        ; black, and so is the palette flush
    sta.w IN_FTGT,x
    dex
    dex
    bpl -
    sep #$20
    .ACCU 8
    sta.w IN_FX
    sta.l $2121
    ldx #512.w
-   sta.l $2122
    dex
    bne -
    lda #4.b
    sta.w E_SCR
    lda #GS_END.b
    sta.b gamestate
    lda #$81.b
    sta.l $4200
    rep #$20
    .ACCU 16
    jml MainLoop

; ---------------------------------------------------------------------------
; Rugal's intro: the arcade's scene before Omega Rugal, with ending1's song.
; TeamOrderGate jumps here from the StartFight of the seventh confrontation
; when MkChooseBossFar did not send the campaign to Mr. Karate.  It drops the
; caller's stack, like every gs 14 video (MainLoop resets S), and the end or
; START calls StartFight again.
; ---------------------------------------------------------------------------
.IF MSU_RINTRO_CHUNKS > 0
MsuRugalIntro:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda #1.b
    sta.w MK_SEEN                          ; once: not again after a continue
    lda #0
    sta.l $4200
    jsl MkCall_VoiceQueueClear             ; the MSU port is the video's now
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    stz.b winvoice
    stz.b huddirty
    ldx #3.w
    jmp MsuSceneEnter

; From MI_Handoff: NMI off, screen blanked.
MI_RugalIntroDone:
    .ACCU 16
    .INDEX 16
    jsl OpnStopFar
    lda #1.w
    sta.w MV_FINISH                        ; no more packets, whoever turns
    sep #$20                               ;   NMI on first
    .ACCU 8
    stz.b gamestate                        ; nor the video's NMI branch, which
    lda #$81.b                             ;   lights the screen
    sta.l $4200
    stz.w MUSIC_VALID                      ; StartFight loads the stage's song
    lda.w G_MODE
    cmp #2.b
    bne +
    lda #1.b
    sta.w OR_READY                         ; the order is already chosen
+   jsl OptCall_ConsumePadEdges
    jsl MkCall_StartFight
    rep #$20
    .ACCU 16
    jml MainLoop
.ENDIF
.ENDIF
.ENDS
