; ---------------------------------------------------------------------------
; Jason & Lucia's exclusive campaign ending.
;
; Same route as CJ's (cjending.asm): CjLatchFar remembers that Jason or
; Lucia beat the final boss (CJ_ISCJ = 2), CjEndRouteFar takes over at the
; last beat of ending1's ship explosion and the ending runs as gs 18, with
; CjEndTickFar handing each frame to JlEndTickFar.  Afterwards the
; campaign's own ending follows (CjResumeEndingFar): the traditional credits
; or the special SURVIVOR ending, which shows the PRODUCED BY SNK card.
;
; The scenes are full-screen stills (assets/jason_lucia_ending, converted by
; tools/build_jl_ending.py) timed to SONG_JL (music/gta6op.mid with the
; Capcom instruments, tools/build_jl_music.py): every cut sits on a bar, the
; last scene holds twice as long, and the next ending starts when the song
; ends.  Around each cut the screen fades out and back in (brightness =
; frames to/from the cut / 2, written after FightPresent like
; BossFadeTickFar).  START skips straight to the next ending.
;
; Subtitles (assets/jason_lucia_ending/quotes.md, the "jl_ending" block of
; the Q_LANG quote pack): the same look and place as CJ's -- HUD typeface
; with its outline, rows 23-26, centred, no box -- on BG2 over the still,
; priority tiles in palette 7.  build_jl_ending.py times the cards (JlCues,
; frames since the song started) and bakes them per language (JlLines).
;
; RAM: the CJ block is reused -- CJ_FRAME is the clock since the song
; started, CJ_SCENE the scene, CJ_CUE the card on screen ($FF none), CJ_BUF
; its text rows; CJ_DIRTY makes CjEndPresentFar flush them (to $3800 here).
;
; PPU while the ending runs (no OBJ, away from the OBJ CHR):
;   BG1 4bpp  art   tiles $4000-$77FF (<= 896), map $7800, palettes 0-3
;   BG2 4bpp  text  tiles $2000 (font, tile 0 blank), map $3800, palette 7
; ---------------------------------------------------------------------------

.BASE $00
.BANK 85 SLOT 0
.SECTION "JlEndCode" FREE

; From CjEndRouteFar (gs 8, ending1's last ship-explosion frame).
JlEndStartFar:
    php
    sep #$20
    .ACCU 8
    lda #0
    jsr JlLoadScene                      ; scene 1, still black, NMI off
    jsr JlLoadFont                       ; subtitle font + palette 7
    lda #SONG_JL.b                       ; spcLoad (~30 frames, NMI off):
    jsl MusPlaySongFar                   ;   the screen stays in forced blank
    rep #$20
    .ACCU 16
    stz.w CJ_FRAME                       ; clock starts with the song
    plp
    rtl

; From CjEndTickFar when CJ_ISCJ = 2 (DB = $7E).
JlEndTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.b huddirty
    inc.w CJ_FRAME
    lda.w FP+F_JOYPR                     ; START: straight to the next ending
    and #JOY_ST.w
    bne JLT_finish
    jsr JlUpdateCue                      ; subtitle card for this frame
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w CJ_SCENE
    and #$00FF.w
    asl a
    tax
    lda.l JlStarts+2,x                   ; next cut (the last one: song end)
    sec
    sbc.w CJ_FRAME
    beq JLT_cut
    bcc JLT_cut
    sta.b scr0                           ; frames to the cut
    lda.w CJ_FRAME
    sec
    sbc.l JlStarts,x                     ; frames since this scene's cut
    cmp.b scr0
    bcc +
    lda.b scr0                           ; min(in, out)
+   lsr a                                ; one level per 2 frames
    cmp #15.w
    bcc +
    lda #15.w
+   sep #$20
    .ACCU 8
    sta.l INIDISP
    plp
    rtl
JLT_cut:
    sep #$20
    .ACCU 8
    lda.w CJ_SCENE
    inc a
    cmp #JlSceneCount.b
    bcs JLT_finish8
    jsr JlLoadScene                      ; next still under forced blank
    lda #$81.b
    sta.l NMITIMEN                       ; the next tick starts its fade-in
    plp
    rtl
JLT_finish:
    sep #$20
    .ACCU 8
JLT_finish8:
    jsl CjResumeEndingFar                ; credits or the special ending
    plp
    rtl

; A(8) = scene index.  Uploads the still with DMA under forced blank and
; programs BG1.  Leaves NMI disabled and the screen blanked: the caller
; re-enables NMI (MusPlaySongFar does it for scene 1), and the tick's fade
; starts from black.
JlLoadScene:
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
    lda.l JlArtChr,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l JlArtChr+2,x
    sta.b sptr+2                         ; bank byte only
    rep #$20
    .ACCU 16
    tyx
    lda.l JlArtLen,x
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
    lda.l JlArtMap,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l JlArtMap+2,x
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
    lda.l JlArtPal,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l JlArtPal+2,x
    sta.b sptr+2                         ; bank byte only
    rep #$20
    .ACCU 16
    jsr JlDmaPal                         ; 64 colours (palettes 0-3)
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

; Forced blank, NMI off: the subtitle font to BG2's tiles ($2000) and the
; outline/fill palette CJ's ending uses to CGRAM 112 (BG palette 7).
JlLoadFont:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #JlFont.w
    sta.b sptr
    sep #$20
    .ACCU 8
    lda #:JlFont
    sta.b sptr+2
    rep #$20
    .ACCU 16
    lda #JlFontLen.w
    sta.b scr2
    ldx #$2000.w
    jsr JlDmaVram
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #CjFontPal.w
    sta.b sptr
    sep #$20
    .ACCU 8
    lda #:CjFontPal
    sta.b sptr+2
    ldx #112.w
    jsr CjCopyPal16
    plp
    rts

; Show the card JlCues assigns to CJ_FRAME (or none): rebuild CJ_BUF and
; let CjEndPresentFar flush it when it changes.  DB = $7E.
JlUpdateCue:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0
    ldy #JlCueCount.w
JUC_scan:
    lda.l JlCues,x                       ; first frame (sorted)
    cmp.w CJ_FRAME
    beq JUC_hit
    bcs JUC_none                         ; starts later: nothing on screen
    lda.l JlCues+2,x                     ; last frame (inclusive)
    cmp.w CJ_FRAME
    bcs JUC_hit
    inx
    inx
    inx
    inx
    inx
    dey
    bne JUC_scan
JUC_none:
    sep #$20
    .ACCU 8
    lda #$FF.b
    bra JUC_have
JUC_hit:
    sep #$20
    .ACCU 8
    lda.l JlCues+4,x                     ; card id
JUC_have:
    cmp.w CJ_CUE
    beq JUC_out
    sta.w CJ_CUE
    jsr JlBuildText                      ; A = card id or $FF (blank)
    lda #1
    sta.w CJ_DIRTY
JUC_out:
    plp
    rts

; A(8) = card id or $FF -> CJ_BUF: the card's rows in the Q_LANG language,
; centred, palette 7 + priority (over the still's BG1 tiles).
JlBuildText:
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
    jmp JBT_out
+   lda.w Q_LANG
    cmp #5
    bcc +
    lda #0                               ; unknown language: English
+   rep #$20
    .ACCU 16
    and #$00FF.w
    sta.b scr4
    lda #0
-   dec.b scr4                           ; lang * JlCueCount
    bmi +
    clc
    adc #JlCueCount.w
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
    lda.l JlLines,x
    sta.b sptr
    sep #$20
    .ACCU 8
    lda.l JlLines+2,x
    sta.b sptr+2
    ldy #0
    lda [sptr],y                         ; row count
    sta.b scr1
    iny
    stz.b scr2                           ; row
JBT_row:
    lda.b scr2
    cmp.b scr1
    bcs JBT_out
    lda [sptr],y                         ; glyph count
    iny
    sta.b scr3
    ; dst = row * 64 + ((32 - len) / 2) * 2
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
    beq JBT_next
JBT_cell:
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
    bne JBT_cell
JBT_next:
    inc.b scr2
    bra JBT_row
JBT_out:
    plp
    rts

; sptr = 24-bit source, scr2 = byte count, X(16) = VRAM word address.
; DMA channel 0, forced blank only (every user of ch0 programs it fully).
JlDmaVram:
    php
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l $2115                          ; VMAIN: +1 word after $2119
    rep #$20
    .ACCU 16
    txa
    sta.l $2116
    lda #$1801.w                         ; DMAP 1 (two regs), B-bus $2118
    sta.l $4300
    lda.b sptr
    sta.l $4302
    lda.b scr2
    sta.l $4305
    sep #$20
    .ACCU 8
    lda.b sptr+2
    sta.l $4304
    lda #$01.b
    sta.l $420B
    plp
    rts

; sptr = 24-bit source: 128 bytes to CGRAM 0 (four 16-colour palettes).
JlDmaPal:
    php
    sep #$20
    .ACCU 8
    lda #0
    sta.l $2121
    rep #$20
    .ACCU 16
    lda #$2200.w                         ; DMAP 0 (one reg), B-bus $2122
    sta.l $4300
    lda.b sptr
    sta.l $4302
    lda #128.w
    sta.l $4305
    sep #$20
    .ACCU 8
    lda.b sptr+2
    sta.l $4304
    lda #$01.b
    sta.l $420B
    plp
    rts

.INCLUDE "gen_fight/jl_ending.inc"
.ENDS

.INCLUDE "gen_fight/jl_art.inc"
