; ---------------------------------------------------------------------------
; CJ's exclusive campaign ending (Chun-Li homage), and Chun-Li & Li-Fen's.
;
; Chun-Li & Li-Fen (CJ_ISCJ = 3) run on this same engine with their own two
; stills, cues and subtitles and the same two songs: scene 1 Chun-Li and
; Li-Fen pray at her father's grave (the SF2 ending's words), scene 2 they
; spot CJ praying at his mother's grave.  Every table below is indexed by
; the slot (CjSlot): the scene for CJ, scene + 2 for Chun-Li & Li-Fen; their
; data comes from gen_fight/cl_ending.inc (free-placed, banks 64-125).
;
; After ending1 (Rugal's ship exploding), a campaign whose final boss fell to
; CJ plays two stills -- the cemetery and the hero outfit -- each with its own
; SNESMOD song (SONG_CJ1/SONG_CJ2: the SF2 Chun-Li ending themes transcribed
; to MIDI and converted with the Capcom BRR instruments,
; tools/build_cj_music.py) and localized subtitles.  Then the campaign's own
; ending carries on (CjResumeEndingFar): the traditional credits, or the
; special SURVIVOR ending after a perfect run that met Mr. Karate.  Only that
; last ending shows the PRODUCED BY SNK card.  The subtitles reuse the victory-quote
; language packs (Q_LANG) and the same HUD typeface, baked to tile ids at
; build time by tools/build_cj_ending.py (5 languages, ASCII + kana).
;
; The code lives in bank 85 because the Fight bank ($F2) is full.  It is
; entered from the gs=8 dispatch (CjEndRouteFar) and then runs as gs 18
; (CjEndTickFar).  The text tilemap is flushed by CjEndPresentFar under the
; forced blank FightPresent already sets, so no VRAM write happens during
; active display.
;
; PPU layout while the ending runs (VRAM word addresses, tile base $0000):
;   BG1 4bpp art   map $1800, tiles $0000-$13FF (up to 320 tiles)
;   BG2 4bpp text  map $1400, font tiles $1C00+ (tile 448+, palette 7 =
;                  CGRAM 112; tools/build_cj_ending.py FONT_TILE_BASE)
; ---------------------------------------------------------------------------
.DEFINE CJ_BUFROW   23                  ; first subtitle row (y = 184)

.BASE $00
.BANK 85 SLOT 0
.ORGA $8000
.SECTION "CjEndCode" FORCE

; Latch who won the last decided round: CJ (CJ_ISCJ = 1), Jason or Lucia
; (2, jlending.asm), Chun-Li or Li-Fen (3), anyone else (0).  Runs every
; MainLoop frame and samples
; the round winner's active fighter during the KO (gs 2), while FP is still
; valid (the ending clears it).  Every final-boss path runs the KO first (the
; Omega/Mr. Karate round end then fades out through gs 13).  The last KO
; of a cleared campaign is always the player's win over the final boss, so
; the latch ends up holding whoever beat the boss -- in Team Play the member
; that landed the KO.  (It used to latch P1's pick once per power-on, so the
; attract demo's fighter usually won and the endings never showed.)
CjLatchFar:
    php
    sep #$20
    .ACCU 8
    lda gamestate
    cmp #2.b                            ; KO: roundwin is decided
    bne CJL_out
    lda.b roundwin                      ; 1 = P1, 2 = P2, 0 = draw
    beq CJL_out
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    ldx #0.w
    cmp #1.w
    beq +
    ldx #FP2OFS.w
+   lda.w FP+F_CHAR,x
    cmp #CharCj.w
    beq CJL_cj
    cmp #CharJason.w                    ; Jason or Lucia: their own ending
    beq CJL_jl                          ;   (jlending.asm)
    cmp #CharLucia.w
    beq CJL_jl
    cmp #CharChunli.w                   ; Chun-Li or Li-Fen: their ending
    beq CJL_cl                          ;   (this engine, slots 2/3)
    cmp #CharLinfen.w
    beq CJL_cl
    cmp #CharDrdoom.w                   ; Dr. Doom: his own ending
    beq CJL_dd                          ;   (ddending.asm)
    sep #$20
    .ACCU 8
    lda #0
    bra CJL_store
CJL_cj:
    sep #$20
    lda #1
    bra CJL_store
CJL_jl:
    sep #$20
    lda #2
    bra CJL_store
CJL_cl:
    sep #$20
    lda #3
    bra CJL_store
CJL_dd:
    sep #$20
    lda #4
CJL_store:
    sta.w CJ_ISCJ
CJL_out:
    plp
    rtl

; A = 1 when the CJ ending has taken over this frame (skip EndTick).
CjEndRouteFar:
    php
    sep #$20
    .ACCU 8
    lda.w CJ_ISCJ
    beq CJR_no
    lda.w E_SCR                         ; last frame of ending1's ship
    cmp #4                              ;   explosion: take over before
    bne CJR_no                          ;   EndTick reaches ending2
    rep #$20
    .ACCU 16
    lda.w E_TICK
    cmp #2.w
    bcs CJR_no16
    sep #$20
    .ACCU 8
    lda.w CJ_ISCJ
    cmp #2
    beq CJR_jl
    cmp #4
    beq CJR_dd
    jsl CjEndStart
    bra CJR_started
CJR_jl:
    jsl JlEndStartFar                   ; Jason/Lucia stills + GTA theme
    bra CJR_started
CJR_dd:
    jsl DdEndStartFar                   ; Dr. Doom stills + MSU-1 track 4
CJR_started:
    sep #$20
    .ACCU 8
    lda #1
    bra CJR_out
CJR_no16:
    sep #$20
    .ACCU 8
CJR_no:
    lda #0
CJR_out:
    plp
    rtl

; Open scene 1.  Its song replaces ending1's module through spcLoad; no
; separate STOP first (a queued STOP can race the load handshake).
CjEndStart:
    php
    sep #$20
    .ACCU 8
    lda #0
    jsr CjLoadScene
    lda #18.b
    sta.b gamestate
    plp
    rtl

; ---------------------------------------------------------------------------
; A(8) = 0 scene 1 (cemetery), 1 scene 2 (hero outfit).
; Runs under forced blank: uploads art, font, palette, clears the text map,
; programs the Mode-1 registers and starts the scene's song.
; ---------------------------------------------------------------------------
CjLoadScene:
    php
    sep #$20
    .ACCU 8
    sta.w CJ_SCENE
    lda #0
    sta.l $4200                         ; NMI off for the upload burst
    lda #$80.b
    sta.l $2100                         ; forced blank
    stz.b huddirty                      ; never flush the fight HUD here
    stz.b camx
    stz.b camx+1
    stz.b shaketmr
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #$1400.w                         ; clear the BG1 text map
    jsr CjClearMap
    jsr CjSlot                           ; art slot: CJ 0/1, Chun-Li 2/3
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    sta.w CJ_TMP
    sta scr3
    asl a
    clc
    adc scr3                            ; scene * 3 (24-bit table stride)
    tax
    lda.l CjArtChr,x
    sta sptr
    lda.l CjArtChr+2,x
    and #$00FF.w
    sta sptr+2
    lda.w CJ_TMP
    asl a
    tax
    lda.l CjArtLen,x
    sta scr2
    ldx #$0000.w                         ; art tiles (BG base 0)
    jsr CjCopyVram
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w CJ_TMP
    sta scr3
    asl a
    clc
    adc scr3
    tax
    lda.l CjArtMap,x
    sta sptr
    lda.l CjArtMap+2,x
    and #$00FF.w
    sta sptr+2
    lda #2048.w
    sta scr2
    ldx #$1800.w
    jsr CjCopyVram                       ; art map
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w CJ_TMP
    sta scr3
    asl a
    clc
    adc scr3
    tax
    lda.l CjArtPal,x
    sta sptr
    lda.l CjArtPal+2,x
    and #$00FF.w
    sta sptr+2
    ldx #0
    jsr CjCopyPal64                      ; 64 art colours (0..127)
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #CjFont.w
    sta sptr
    lda #(:CjFont & $FF).w
    and #$00FF.w
    sta sptr+2
    lda #CjFont_End-CjFont.w
    sta scr2
    ldx #$1C00.w
    jsr CjCopyVram                       ; subtitle font tiles (tile 448+)
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #CjFontPal.w
    sta sptr
    lda #(:CjFontPal & $FF).w
    and #$00FF.w
    sta sptr+2
    ldx #112.w
    jsr CjCopyPal16                      ; BG palette 7 (CGRAM 112)
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #$01.b
    sta.l $2105                          ; mode 1: BG1/BG2 4bpp
    lda #$18.b
    sta.l $2107                          ; BG1SC: art map $1800
    lda #$14.b
    sta.l $2108                          ; BG2SC: text map $1400
    lda #$00.b
    sta.l $210B                          ; BG1/BG2 tiles $0000
    lda #0
    sta.l $210C
    lda #$03.b
    sta.l $212C                          ; TM = BG1 (art) + BG2 (text)
    lda #0
    sta.l $212D
    ldx #0
-   lda #0
    sta.l $210D                          ; BG1HOFS/2, BG2HOFS/2 = 0
    sta.l $210E
    sta.l $210F
    sta.l $2110
    inx
    cpx #2
    bne -
    stz.w CJ_FRAME
    stz.w CJ_FRAME+1
    lda #$FF.b
    sta.w CJ_CUE
    lda #0
    sta.w CJ_DIRTY
    rep #$20
    .ACCU 16
    ldx #0
    lda #0
-   sta.w CJ_BUF,x                       ; blank subtitle rows
    inx
    inx
    cpx #256.w
    bne -
    sep #$20
    .ACCU 8
    lda #18.b
    sta.b gamestate                      ; before NMI: no ending palette flush
    lda #$0F.b
    sta.l $2100
    lda #$81.b
    sta.l $4200
    ; Song: scene 1 -> cemetery, scene 2 -> hero outfit.  Each module loops
    ; on its own (Bxx back to the loop start), so the intro plays once
    ; however long the subtitles hold the scene.
    lda.w CJ_SCENE
    bne CJS_song2
    lda #SONG_CJ1.b
    jsl MusPlaySongFar
    bra CJS_done
CJS_song2:
    lda #SONG_CJ2.b
    jsl MusPlaySongFar
CJS_done:
    plp
    rts

; A(low byte) = table slot: CJ_SCENE for CJ, CJ_SCENE + 2 for Chun-Li &
; Li-Fen (CJ_ISCJ = 3).  Keeps the caller's register widths (a 16-bit caller
; must AND #$00FF).  DB = $7E.
CjSlot:
    php
    sep #$20
    .ACCU 8
    lda.w CJ_ISCJ
    cmp #3
    beq +
    lda.w CJ_SCENE
    plp
    rts
+   lda.w CJ_SCENE
    clc
    adc #2
    plp
    rts

; ---- uploads (forced blank only) -----------------------------------------
; sptr = 24-bit source, scr2 = byte length, X = VRAM word address.
CjCopyVram:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l $2115
    rep #$20
    .ACCU 16
    txa
    sta.l $2116
    ldy #0
-   lda [sptr],y
    sta.l $2118
    iny
    iny
    cpy scr2
    bne -
    plp
    rts

; sptr = 24-bit source, X = first CGRAM colour.  CGDATA is a byte port:
; each colour needs two 8-bit writes (CGADD auto-increments after the high
; byte), so a 16-bit store would hit $2123 instead of writing twice.
CjCopyPal64:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    txa
    sta.l $2121
    ldy #0
-   lda [sptr],y
    sta.l $2122
    iny
    lda [sptr],y
    sta.l $2122
    iny
    cpy #128.w
    bne -
    plp
    rts

CjCopyPal16:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    txa
    sta.l $2121
    ldy #0
-   lda [sptr],y
    sta.l $2122
    iny
    lda [sptr],y
    sta.l $2122
    iny
    cpy #32.w
    bne -
    plp
    rts

; X = VRAM word address: clear 32x32 map words.
CjClearMap:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l $2115
    rep #$20
    .ACCU 16
    txa
    sta.l $2116
    ldx #1024.w
    lda #0
-   sta.l $2118
    dex
    bne -
    plp
    rts

; ---------------------------------------------------------------------------
; gs 18 tick: advance the clock, switch scene at the end, follow the cues.
; ---------------------------------------------------------------------------
CjEndTickFar:
    phb
    php
    sep #$20
    .ACCU 8
    lda #$7E
    pha
    plb
    lda.w CJ_ISCJ
    cmp #2
    bne +
    jsl JlEndTickFar                    ; Jason/Lucia ending (jlending.asm)
    plp
    plb
    rtl
+   cmp #4
    bne +
    jsl DdEndTickFar                    ; Dr. Doom ending (ddending.asm)
    plp
    plb
    rtl
+   stz.b huddirty
    inc.w CJ_FRAME
    bne +
    inc.w CJ_FRAME+1
+
    rep #$20
    .ACCU 16
    lda.w FP+F_JOYPR                    ; START skips the current scene
    and #JOY_ST.w
    sep #$20
    .ACCU 8
    bne CJT_advance
    jsr CjSlot                           ; scene length for this slot
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    asl a
    tax
    lda.w CJ_FRAME
    cmp.l CjSceneLenTab,x
    sep #$20
    .ACCU 8
    bcs CJT_advance
    jsr CjUpdateCue
    plp
    plb
    rtl
CJT_advance:
    lda.w CJ_SCENE
    bne CJT_finish                       ; after the hero outfit: hand back
    inc a
    jsr CjLoadScene
    plp
    plb
    rtl
CJT_finish:
    jsl CjResumeEndingFar                ; traditional or special ending next
    plp
    plb
    rtl

; ---------------------------------------------------------------------------
; Leave a character ending (CJ or Jason/Lucia) and hand the screen back to
; the campaign's ending flow exactly where ending1 stopped: the last tick of
; screen 4.  The next EndTick advances to screen 5, where MkEndRouteFar
; picks the special SURVIVOR ending (perfect run + Mr. Karate) or the
; traditional credits -- whichever comes last shows the PRODUCED BY SNK card,
; so the character endings no longer carry one.  Its song replaces ours.
; DB = $7E.
; ---------------------------------------------------------------------------
CjResumeEndingFar:
    php
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l INIDISP                        ; black until EndLoad shows screen 5
    ; Black CGRAM too.  Screen 5's song loads (~0.6 s, MusPlaySong) before
    ; EndLoad replaces the art, and the display comes back on meanwhile: the
    ; normal flow fades screen 4 to black first, but here the still's palette
    ; was live and showed its tiles through the wrong map as garbage.
    ; EndLoad fades screen 5 in from black anyway.
    lda #$00.b
    sta.l $2121                          ; CGADD = 0
    rep #$10
    .INDEX 16
    ldx #$0200.w                         ; 256 colours x 2 bytes
-   sta.l $2122
    dex
    bne -
    stz.w CJ_ISCJ                        ; the route must not take over again
    stz.w CJ_DIRTY
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #0.w
    txa
-   sta.w IN_FCUR,x                      ; the ending's palette flush stays
    sta.w IN_FTGT,x                      ;   black on the hand-off frame
    inx
    inx
    cpx #$0080.w
    bne -
    lda #1.w
    sta.w E_TICK                         ; screen 4's last tick: advance now
    sep #$20
    .ACCU 8
    lda #4.b
    sta.w E_SCR
    lda #GS_END.b
    sta.b gamestate
    plp
    rtl

; Redraw the subtitle when the active cue changes.
CjUpdateCue:
    php
    sep #$20
    .ACCU 8
    jsr CjCueScan                       ; A = line index or $FF
    cmp.w CJ_CUE
    beq CUC_out
    sta.w CJ_CUE
    cmp #$FF.b
    beq CUC_clear
    jsr CjBuildText
    bra CUC_dirty
CUC_clear:
    rep #$20
    .ACCU 16
    ldx #0
    lda #0
-   sta.w CJ_BUF,x
    inx
    inx
    cpx #256.w
    bne -
    sep #$20
    .ACCU 8
CUC_dirty:
    lda #1
    sta.w CJ_DIRTY
CUC_out:
    plp
    rts

; A(8) = line index -> fill CJ_BUF with centred tile rows.
CjBuildText:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    sta scr6                            ; line index
    rep #$20
    .ACCU 16
    ldx #0
    lda #0
-   sta.w CJ_BUF,x                      ; clear the previous cue's rows
    inx
    inx
    cpx #256.w
    bne -
    sep #$20
    .ACCU 8
    ; index = lang * cue_count + line, *3 for the 24-bit pointer table
    lda.w Q_LANG
    cmp #5
    bcc +
    lda #0
+   sta scr5
    jsr CjSlot
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    tax
    sep #$20
    .ACCU 8
    lda.l CjCueCountTab,x
    sta scr4                            ; count
    stz scr3
    lda scr5
    beq CBT_idx
-   lda scr3
    clc
    adc scr4
    sta scr3
    dec scr5
    bne -
CBT_idx:
    lda scr3
    clc
    adc scr6
    sta scr3
    asl a
    clc
    adc scr3                            ; *3
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    pha                                 ; entry offset in the slot's table
    jsr CjSlot
    and #$00FF.w
    sta scr3
    asl a
    clc
    adc scr3                            ; slot * 3
    tax
    lda.l CjLinesTab,x                  ; sptr = the slot's line table
    sta sptr
    lda.l CjLinesTab+2,x
    and #$00FF.w
    sta sptr+2
    ply
    lda [sptr],y                        ; -> this line's rows
    tax
    iny
    iny
    lda [sptr],y
    and #$00FF.w
    sta sptr+2
    stx sptr
CBT_have:
    ldy #0
    sep #$20
    .ACCU 8
    lda [sptr],y                        ; row count
    sta scr1
    iny
    stz scr2                            ; row
CBT_row:
    lda scr2
    cmp scr1
    bcs CBT_done
    lda [sptr],y                        ; glyph count
    sta scr3
    iny
    ; dst = row*64 + ((32-len)/2)*2
    rep #$20
    .ACCU 16
    lda scr2
    and #$00FF.w
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a                               ; *64
    sta scr4
    sep #$20
    .ACCU 8
    lda #32
    sec
    sbc scr3
    lsr a
    asl a                               ; *2 bytes per cell
    rep #$20
    .ACCU 16
    and #$00FF.w
    clc
    adc scr4
    tax                                 ; X = buffer byte offset
    sep #$20
    .ACCU 8
    lda scr3
    beq CBT_rowdone
CBT_cell:
    rep #$20
    .ACCU 16
    lda [sptr],y                        ; 16-bit tile id (font at tile 448+)
    iny
    iny
    ora #$3C00.w                        ; BG palette 7 + priority 1
    sta.w CJ_BUF,x
    inx
    inx
    sep #$20
    .ACCU 8
    dec scr3
    bne CBT_cell
CBT_rowdone:
    inc scr2
    bra CBT_row
CBT_done:
    plp
    rts

; A(8) = cue line index (or $FF) for the current scene/frame.
CjCueScan:
    php
    rep #$10
    .INDEX 16
    jsr CjSlot
    rep #$30
    .ACCU 16
    .INDEX 16
    and #$00FF.w
    pha
    asl a
    clc
    adc 1,s                             ; slot * 3
    tax
    lda.l CjCuesTab,x                   ; sptr = the slot's cue table
    sta sptr
    lda.l CjCuesTab+2,x
    and #$00FF.w
    sta sptr+2
    plx                                 ; slot
    sep #$20
    .ACCU 8
    lda.l CjCueCountTab,x
    sta scr1                            ; remaining cues
    rep #$20
    .ACCU 16
    ldy #0
CSS_scan:
    sep #$20
    .ACCU 8
    lda scr1
    beq CSS_none
    dec scr1
    rep #$20
    .ACCU 16
    lda [sptr],y                        ; start
    cmp.w CJ_FRAME
    beq CSS_hit
    bcc CSS_after
    bra CSS_none                        ; sorted: start > frame
CSS_after:
    iny
    iny
    lda [sptr],y                        ; end
    cmp.w CJ_FRAME
    bcc CSS_next
    bra CSS_hit
CSS_next:
    iny
    iny
    iny                                 ; skip the line byte
    bra CSS_scan
CSS_hit:
    iny
    iny
    sep #$20
    .ACCU 8
    lda [sptr],y
    plp
    rts
CSS_none:
    sep #$20
    .ACCU 8
    lda #$FF.b
    plp
    rts

; ---------------------------------------------------------------------------
; Vblank text flush.  FightPresent has already forced the blank, and the
; 256-byte text map band (rows 23..26) is the only thing that moves: BG2's
; map at $1400 for CJ, at $3800 for Jason/Lucia (jlending.asm).
; ---------------------------------------------------------------------------
CjEndPresentFar:
    phb
    php
    sep #$20
    .ACCU 8
    lda #$7E
    pha
    plb
    lda.w CJ_DIRTY
    beq CEP_out
    lda #0
    sta.w CJ_DIRTY
    lda #$80.b
    sta.l $2115
    lda.w CJ_ISCJ                       ; Jason/Lucia, Dr. Doom: map at $3800
    cmp #2
    beq CEP_3800
    cmp #4
    beq CEP_3800
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #((CJ_BUFROW*32)+$1400).w
    bra CEP_map
CEP_3800:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda #((CJ_BUFROW*32)+$3800).w
CEP_map:
    sta.l $2116
    ldx #0
-   lda.w CJ_BUF,x
    sta.l $2118
    inx
    inx
    cpx #256.w                          ; 128 words = 256 bytes
    bne -
    sep #$20
    .ACCU 8
CEP_out:
    plp
    plb
    rtl

; ---- data ---------------------------------------------------------------
; Indexed by slot (CjSlot): CJ scene 1/2, then Chun-Li & Li-Fen scene 1/2.
CjArtChr:
    .dl CjS1Chr, CjS2Chr, ClS1Chr, ClS2Chr
CjArtMap:
    .dl CjS1Map, CjS2Map, ClS1Map, ClS2Map
CjArtPal:
    .dl CjS1Pal, CjS2Pal, ClS1Pal, ClS2Pal
CjArtLen:
    .dw CjS1ChrLen, CjS2ChrLen, ClS1ChrLen, ClS2ChrLen
CjSceneLenTab:
    .dw CjScene1Len, CjScene2Len, ClScene1Len, ClScene2Len
CjCueCountTab:
    .db CjCue1Count, CjCue2Count, ClCue1Count, ClCue2Count
CjCuesTab:
    .dl CjCues1, CjCues2, ClCues1, ClCues2
CjLinesTab:
    .dl CjLines1, CjLines2, ClLines1, ClLines2

CjFont:      .INCBIN "gen_fight/cj_font.chr"
CjFont_End:
CjFontPal:   .INCBIN "gen_fight/cj_font_pal.bin"
.INCLUDE "gen_fight/cj_quotes.inc"
.ENDS

; Scene art (each block < 12 KiB; kept out of the code bank).
.BASE $00
.BANK 86 SLOT 0
.ORGA $8000
.SECTION "CjEndArt" FORCE
CjS1Chr:     .INCBIN "gen_fight/cj_s1.chr"
CjS1Chr_End:
CjS1Map:     .INCBIN "gen_fight/cj_s1.map"
CjS1Pal:     .INCBIN "gen_fight/cj_s1.pal"
CjS2Chr:     .INCBIN "gen_fight/cj_s2.chr"
CjS2Chr_End:
CjS2Map:     .INCBIN "gen_fight/cj_s2.map"
CjS2Pal:     .INCBIN "gen_fight/cj_s2.pal"
.ENDS

; Chun-Li & Li-Fen: constants, stills and subtitles (build_cj_ending.py).
.INCLUDE "gen_fight/cl_ending.inc"

