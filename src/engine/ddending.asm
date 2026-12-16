; ---------------------------------------------------------------------------
; Dr. Doom's exclusive campaign ending.
;
; Same route as CJ's (cjending.asm): CjLatchFar remembers that Dr. Doom beat
; the final boss (CJ_ISCJ = 4), CjEndRouteFar takes over at the last beat of
; ending1's ship explosion and the ending runs as gs 18, with CjEndTickFar
; handing each frame to DdEndTickFar.  Afterwards the campaign's own ending
; follows (CjResumeEndingFar).
;
; Three full-screen stills (assets/dr_doom_ending/01..03.png, converted by
; tools/build_doom_ending.py) timed to his song: the pile of the fallen and
; Doom on his throne above them share the song in two halves (0-29 s and
; 29-57 s), the dark portrait closes it (57 s -> song end).  Around each cut
; the screen fades out and back in over 60 frames (brightness = frames / 4,
; capped at 15); the song itself ends on its own 5 s fade.  START skips
; straight to the next ending.
;
; The song is MSU-1 audio (assets/dr_doom_ending/doom_reed_trilha_musica.mp3
; -> track 4, tools/build_doom_msu.py): ending1's SNESMOD module is stopped
; with spcStop and the PCM track plays on $2000-$2007 with repeat off.  The
; ending lasts exactly the song's length (last entry of DdStarts).
;
; Subtitles (assets/data/quotes/*.json, the "drdoom_ending" block): the same
; HUD typeface with its outline, centred, no box, on BG2 over the still --
; three rows (24-26, the clear band under the body pile).  Scenes 1-2 are
; white stills (black fill), scene 3 is the dark portrait (white fill).
;
; RAM: the CJ block is reused -- CJ_FRAME is the clock since the song
; started, CJ_SCENE the scene, CJ_CUE the card on screen ($FF none), CJ_BUF
; its text rows; CJ_DIRTY makes CjEndPresentFar flush them (to $3800 here).
;
; PPU while the ending runs (no OBJ, away from the OBJ CHR):
;   BG1 4bpp  art   tiles $4000-$77FF (<= 896), map $7800, palettes 0-3
;   BG2 4bpp  text  tiles $2000 (font, tile 0 blank), map $3800, palette 7
; ---------------------------------------------------------------------------

.DEFINE DD_TRACK 4                     ; MSU-1 audio track (base-4.pcm)

.BASE $00
.BANK 85 SLOT 0
.SECTION "DdEndCode" FREE

; From CjEndRouteFar (gs 8, ending1's last ship-explosion frame).
DdEndStartFar:
    php
    sep #$20
    .ACCU 8
    lda #0
    jsr DdLoadScene                      ; scene 1, still black, NMI off
    jsr DdLoadFont                       ; subtitle font
    jsr DdStopSpc                        ; silence ending1's module
    rep #$20
    .ACCU 16
    stz.w CJ_FRAME                       ; clock starts with the song
    sep #$20
    .ACCU 8
    jsr DdPlayMusic                      ; MSU-1 track 4, no repeat
    bcs DDEM_started
    ; kof98-snes-4.pcm absent (or no MSU audio port): fall back to the
    ; ending1 SNESMOD theme LAST DANCE (MusPlaySongFar re-enables NMI).
    lda #SONG_LDANCE.b
    jsl MusPlaySongFar
DDEM_started:
    lda #$81.b
    sta.l NMITIMEN
    plp
    rtl

; From CjEndTickFar when CJ_ISCJ = 4 (DB = $7E).
DdEndTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.b huddirty
    inc.w CJ_FRAME
    lda.w FP+F_JOYPR                     ; START: straight to the next ending
    and #JOY_ST.w
    bne DDT_finish
    jsr DdUpdateCue                      ; subtitle card for this frame
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w CJ_SCENE
    and #$00FF.w
    asl a
    tax
    lda.l DdStarts+2,x                   ; next cut (the last one: song end)
    sec
    sbc.w CJ_FRAME
    beq DDT_cut
    bcc DDT_cut
    sta.b scr0                           ; frames to the cut
    lda.w CJ_FRAME
    sec
    sbc.l DdStarts,x                     ; frames since this scene's cut
    cmp.b scr0
    bcc +
    lda.b scr0                           ; min(in, out)
+   lsr a                                ; one level per 4 frames (60-frame fade)
    lsr a
    cmp #15.w
    bcc +
    lda #15.w
+   sep #$20
    .ACCU 8
    sta.l INIDISP
    plp
    rtl
DDT_cut:
    sep #$20
    .ACCU 8
    lda.w CJ_SCENE
    inc a
    cmp #DdSceneCount.b
    bcs DDT_finish8
    jsr DdLoadScene                      ; next still under forced blank
    lda #$81.b
    sta.l NMITIMEN                       ; the next tick starts its fade-in
    plp
    rtl
DDT_finish:
    sep #$20
    .ACCU 8
DDT_finish8:
    jsr DdStopMusic                      ; silence the MSU-1 track
    jsl CjResumeEndingFar                ; credits or the special ending
    plp
    rtl

; A(8) = scene index.  Uploads the still with DMA under forced blank and
; programs BG1, the text palette and BG2.  Leaves NMI disabled and the screen
; blanked: the caller re-enables NMI and the tick's fade starts from black.
DdLoadScene:
    php
    sep #$20
    .ACCU 8
    sta.w CJ_SCENE
    lda #0
    sta.l NMITIMEN
    sta.l $420C                          ; HDMA off during the upload
    lda #$80.b
    sta.l INIDISP
    lda #GS_CJEND.b
    sta.b gamestate                      ; NMI present: CJ ending path
    stz.w CJ_DIRTY
    stz.b huddirty
    stz.b camx
    stz.b camx+1
    stz.b shaketmr
    lda #$FF.b
    sta.w CJ_CUE                         ; no card yet: the scan redraws
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    lda #0
-   sta.w CJ_BUF,x                       ; blank subtitle rows
    inx
    inx
    cpx #256.w
    bne -
    ldx #$3800.w
    jsr CjClearMap                       ; BG2 text map: all blank (tile 0)
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w CJ_SCENE
    and #$00FF.w
    sta.b scr3
    asl a
    tay                                  ; Y = scene * 2
    clc
    adc.b scr3
    tax                                  ; X = scene * 3
    lda.l DdArtChr,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l DdArtChr+2,x
    sta.b sptr+2                         ; bank byte only
    rep #$20
    .ACCU 16
    tyx
    lda.l DdArtLen,x
    sta.b scr2
    ldx #$4000.w
    jsr JlDmaVram                        ; tiles
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.b scr3
    asl a
    clc
    adc.b scr3
    tax
    lda.l DdArtMap,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l DdArtMap+2,x
    sta.b sptr+2                         ; bank byte only
    rep #$20
    .ACCU 16
    lda #2048.w
    sta.b scr2
    ldx #$7800.w
    jsr JlDmaVram                        ; 32x32 map
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.b scr3
    asl a
    clc
    adc.b scr3
    tax
    lda.l DdArtPal,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l DdArtPal+2,x
    sta.b sptr+2                         ; bank byte only
    rep #$20
    .ACCU 16
    jsr JlDmaPal                         ; 64 colours (palettes 0-3)
    ; Subtitle palette 7 (CGRAM 112): scene 3 (dark portrait) flips the fill
    ; and outline so the letters stay legible on both backgrounds.
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #DdPalLight.w
    sta.b sptr
    sep #$20
    .ACCU 8
    lda #:DdPalLight
    sta.b sptr+2
    lda.w CJ_SCENE
    cmp #2
    bne DDLS_pal
    rep #$20
    .ACCU 16
    lda.b sptr
    clc
    adc #32.w
    sta.b sptr
    sep #$20
    .ACCU 8
DDLS_pal:
    ldx #112.w
    jsr CjCopyPal16
    sep #$20
    .ACCU 8
    lda #$01.b
    sta.l $2105                          ; mode 1
    lda #$78.b
    sta.l $2107                          ; BG1SC: map $7800, 32x32
    lda #$38.b
    sta.l $2108                          ; BG2SC: text map $3800, 32x32
    lda #$24.b
    sta.l $210B                          ; BG1 tiles $4000, BG2 tiles $2000
    lda #$03.b
    sta.l $212C                          ; TM = BG1 (art) + BG2 (text)
    lda #0
    sta.l $212D                          ; no subscreen, windows, colour
    sta.l $212E                          ;   math or mosaic left over from
    sta.l $212F                          ;   the fight / ending1
    sta.l $2130
    sta.l $2131
    sta.l $2106
    sta.l $210D                          ; BG1 scroll 0,0 (write-twice regs)
    sta.l $210D
    sta.l $210E
    sta.l $210E
    sta.l $210F                          ; BG2 scroll 0,0
    sta.l $210F
    sta.l $2110
    sta.l $2110
    plp
    rts

; Forced blank, NMI off: the subtitle font to BG2's tiles ($2000).
DdLoadFont:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #DdFont.w
    sta.b sptr
    sep #$20
    .ACCU 8
    lda #:DdFont
    sta.b sptr+2
    rep #$20
    .ACCU 16
    lda #DdFontLen.w
    sta.b scr2
    ldx #$2000.w
    jsr JlDmaVram
    plp
    rts

; Stop SNESMOD if a module is playing (ending1's theme at the hand-off).
DdStopSpc:
    php
    sep #$20
    .ACCU 8
    lda.w MUSON
    beq DDSS_out
    phd
    lda #0
    tcd
    jsl spcStop
    pld
    stz.w MUSON
DDSS_out:
    plp
    rts

; Start MSU-1 audio track DD_TRACK at full volume, no repeat.  Real hardware
; keeps $2000 bit 6 set while it opens the track file: wait (bounded) for
; busy to clear, then skip the play if the file is missing (bit 3).
; Carry set = track started; clear = unavailable (caller uses LAST DANCE).
DdPlayMusic:
    php
    sep #$20
    .ACCU 8
    lda.b msuok
    beq DDM_unavail
    lda #$FF.b
    sta.l $002006                          ; volume
    lda #DD_TRACK.b
    sta.l $002004                          ; track low
    lda #0
    sta.l $002005                          ; track high
    rep #$10
    .INDEX 16
    ldx #$0000
DDM_wait:
    lda.l $002000
    and #$40.b
    beq DDM_ready
    dex
    bne DDM_wait
DDM_ready:
    lda.l $002000
    and #$48.b
    bne DDM_noplay
    lda #1.b
    sta.l $002007                          ; play, no repeat
    sep #$10
    .INDEX 8
    plp
    sec
    rts
DDM_noplay:
    sep #$10
    .INDEX 8
DDM_unavail:
    plp
    clc
    rts

; Stop the MSU-1 audio track at hand-off / START skip.  Also stops the
; SNESMOD fallback module (MUSON is only set in that path).
DdStopMusic:
    php
    sep #$20
    .ACCU 8
    lda #0
    sta.l $002007
    jsr DdStopSpc
    plp
    rts

; Show the card DdCues assigns to CJ_FRAME (or none): rebuild CJ_BUF and
; let CjEndPresentFar flush it when it changes.  DB = $7E.
DdUpdateCue:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    ldy #DdCueCount.w
DUC_scan:
    lda.l DdCues,x                       ; first frame (sorted)
    cmp.w CJ_FRAME
    beq DUC_hit
    bcs DUC_none                         ; starts later: nothing on screen
    lda.l DdCues+2,x                     ; last frame (inclusive)
    cmp.w CJ_FRAME
    bcs DUC_hit
    inx
    inx
    inx
    inx
    inx
    dey
    bne DUC_scan
DUC_none:
    sep #$20
    .ACCU 8
    lda #$FF.b
    bra DUC_have
DUC_hit:
    sep #$20
    .ACCU 8
    lda.l DdCues+4,x                     ; card id
DUC_have:
    cmp.w CJ_CUE
    beq DUC_out
    sta.w CJ_CUE
    jsr DdBuildText                      ; A = card id or $FF (blank)
    lda #1
    sta.w CJ_DIRTY
DUC_out:
    plp
    rts

; A(8) = card id or $FF -> CJ_BUF: the card's rows in the Q_LANG language,
; centred, palette 7 + priority (over the still's BG1 tiles).  Buffer rows
; 1..3 = screen rows 24..26 (CJ_BUFROW + 1, the clear band under the pile).
DdBuildText:
    php
    sep #$20
    .ACCU 8
    sta.b scr6
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    lda #0
-   sta.w CJ_BUF,x
    inx
    inx
    cpx #256.w
    bne -
    sep #$20
    .ACCU 8
    lda.b scr6
    cmp #$FF.b
    bne +
    jmp DBT_out
+   lda.w Q_LANG
    cmp #5
    bcc +
    lda #0                               ; unknown language: English
+   rep #$20
    .ACCU 16
    and #$00FF.w
    sta.b scr4
    lda #0
-   dec.b scr4                           ; lang * DdCueCount
    bmi +
    clc
    adc #DdCueCount.w
    bra -
+   sta.b scr4
    lda.b scr6
    and #$00FF.w
    clc
    adc.b scr4                           ; + card
    sta.b scr4
    asl a
    clc
    adc.b scr4                           ; * 3: 24-bit pointers
    tax
    lda.l DdLines,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l DdLines+2,x
    sta.b sptr+2
    ldy #0
    lda [sptr],y                         ; row count
    sta.b scr1
    iny
    stz.b scr2                           ; row
DBT_row:
    lda.b scr2
    cmp.b scr1
    bcs DBT_out
    lda [sptr],y                         ; glyph count
    iny
    sta.b scr3
    ; dst = (row + 1) * 64 + ((32 - len) / 2) * 2
    lda #32
    sec
    sbc.b scr3
    lsr a
    asl a
    rep #$20
    .ACCU 16
    and #$00FF.w
    sta.b scr5
    lda.b scr2
    and #$00FF.w
    inc a                                ; buffer row 1 = screen row 24
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b scr5
    tax
    sep #$20
    .ACCU 8
    lda.b scr3
    beq DBT_next
DBT_cell:
    lda [sptr],y                         ; tile id (BG2 base $2000)
    iny
    rep #$20
    .ACCU 16
    and #$00FF.w
    ora #$3C00.w                         ; palette 7 + priority
    sta.w CJ_BUF,x
    inx
    inx
    sep #$20
    .ACCU 8
    dec.b scr3
    bne DBT_cell
DBT_next:
    inc.b scr2
    bra DBT_row
DBT_out:
    plp
    rts

.INCLUDE "gen_fight/dd_ending.inc"
.ENDS

.INCLUDE "gen_fight/dd_art.inc"
