; ============================================================================
; stage_stream.asm -- 768 px stages: column streaming, animation and camera.
;
; tools/stage_n64_quant.py lays every stage out as 96 columns of 22 tiles and
; gives each tile a VRAM place for as long as a 35-column window needs it.  The
; engine keeps that window loaded around the camera:
;
;   StageLoadFar     StagePick, forced blank: palettes and the whole window
;   CameraTickFar    BuildOam: moves the camera, and everything on screen back
;   StagePresentFar  start of the vblank present: at most one new column
;   StageAnimPresentFar  end of the present: animation poses, while time lasts
;
; The scroll computed by the tick (SW_H/SW_V) is written by HudHdmaNmiGate.
; Tables: tools/build_stages.py.  Reference model: Vram in stage_n64_quant.py,
; which tools/test_stages_n64_headless.py compares with the console's VRAM.
; ============================================================================
.DEFINE SW_L        $5290               ; first loaded column, 0..SW_LMAX
.DEFINE SW_R        $5292               ; "camera going right" pointer table
.DEFINE SW_LF       $5294               ; "camera going left" (must follow SW_R)
.DEFINE SW_MAP      $5296               ; 64 bytes per column
.DEFINE SW_CLIPS    $5298               ; clip records...
.DEFINE SW_CEND     $529A               ; ...and their end
.DEFINE SW_PER      $529C               ; frames per pose, 0 = still
.DEFINE SW_BANK     $529E               ; CPU bank of the tables above
.DEFINE SW_H        $52A0               ; BG1HOFS and BG1VOFS of this frame
.DEFINE SW_V        $52A2
.DEFINE SW_T        $52A4               ; frames since the last pose change
.DEFINE SW_P        $52A6               ; current pose, 0..7
.DEFINE SW_POSES    $52A8               ; .w per clip (20): pose in VRAM
.DEFINE SW_RR       $52D0               ; next clip record to check
.DEFINE SW_F        $52D2               ; .b framecnt at the last present
                                    ; $52D4-52D7: free
.DEFINE SW_COL      $52D8
.DEFINE SW_END      $52DA
.DEFINE SW_T0       $52DC
.DEFINE SW_T1       $52DE
.DEFINE SW_WRAM     $7E0000             ; for .l access with a foreign DBR

.DEFINE SW_WIN      35                  ; columns in the window
.DEFINE SW_LMAX     61                  ; 96 - SW_WIN
.DEFINE SW_CAMMAX   512                 ; 768 - 256
.DEFINE SW_ROOM     1700                ; the largest column, in DMA time
.DEFINE CAM_SPEED   6                   ; px per frame, the arcade's limit

; Clip record: .w vram, bytes, first column, last column, bank, 8 sources, and
; the WRAM address of its SW_POSES word.
.DEFINE CLIP_REC    28

.BANK 46 SLOT 0
.ORGA $A800
.SECTION "StageStream" FORCE

.INCLUDE "gen_fight/stages_tab.inc"

; C = 1 while a stage is on screen: intro, fight, K.O., the ROUND n and
; winner banners and Mr. Karate's boss scene.
; Menus, title and endings reuse the BG1 tiles.  Keeps X/Y; A is lost.
SwActive:
    php
    sep #$20
    .ACCU 8
    lda gamestate
    beq SWA_inter
    cmp #4.b
    beq SWA_yes
    cmp #GS_MK_SCENE.b                  ; Rugal thrown across his stage
    beq SWA_yes
    cmp #3.b
    bcc SWA_yes
    bra SWA_no
SWA_inter:
    lda nextflag
    bne SWA_yes
SWA_no:
    plp
    clc
    rts
SWA_yes:
    plp
    sec
    rts

; ---------------------------------------------------------------------------
; Forced blank, NMI and HDMA off.  Loads stage `stageidx` around `camx`.
; ---------------------------------------------------------------------------
StageLoadFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda stageidx
    and #$00FF.w
    jsr SwNpcRow
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l StageTab+0,x
    sta.w SW_R
    lda.l StageTab+2,x
    sta.w SW_LF
    lda.l StageTab+4,x
    sta.w SW_MAP
    lda.l StageTab+6,x
    sta.w SW_CLIPS
    lda.l StageTab+8,x
    sta.w SW_CEND
    sta.w SW_RR                         ; every pose is loaded below
    lda.l StageTab+10,x
    sta.w SW_PER
    lda.l StageTab+14,x                 ; $40-$7D = ROM banks 64-125,
    and #$00FF.w                        ;   $C0-$FF = 0-63: both show whole
    ora #$0040.w                        ;   (build_stages.place fixes them)
    sta.w SW_BANK
    ; BG palettes 2-4 and 7
    sta.l $004364
    lda.l StageTab+12,x
    sta.l $004362
    lda #$2200.w
    sta.l $004360
    lda #96.w
    sta.l $004365
    sep #$20
    .ACCU 8
    lda #32.b
    sta.l CGADD
    lda #$40.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    lda #32.w
    sta.l $004365
    sep #$20
    .ACCU 8
    lda #112.b
    sta.l CGADD
    lda #$40.b
    sta.l MDMAEN
    lda framecnt
    sta.w SW_F
    rep #$20
    .ACCU 16
    stz.w SW_T
    stz.w SW_P
    lda camx
    sta.w SW_H
    lda #$FFFF.w                        ; line n of the screen is BG line n+1
    sta.w SW_V
    lda camx
    lsr a
    lsr a
    lsr a
    beq +
    dec a                               ; leave a column on the left
+   cmp #SW_LMAX+1
    bcc +
    lda #SW_LMAX.w
+   sta.w SW_L
    ; The window's tiles are what a camera coming from the left edge leaves.
    lda #0.w
SWL_col:
    pha
    ldx #0.w
    jsr SwColumn
    lda.w SW_L
    clc
    adc #SW_WIN-1
    cmp 1,s
    beq SWL_done
    pla
    inc a
    bra SWL_col
SWL_done:
    pla
    plp
    rtl

; Wharf: Mr. Big (with the two girls) and Duck King watch the fight from the
; crowd.  Whoever is fighting must not be there too, so StageTab has rows
; without them.  In team play the stage is loaded once per match and a member
; swap keeps it, so every member of both teams counts.
; A16 = stage -> StageTab row.  XY16, D = ENGINE_DP.  Changes X, Y.
SwNpcRow:
    .ACCU 16
    .INDEX 16
.IFNDEF KOF_TINY
    cmp #STG_NPC0.w
    bcc SNR_out
    cmp #STG_NPC1.w
    bcs SNR_out
    pha
    stz.w SW_T0                         ; bit 0 Mr. Big, bit 1 Duck King
    lda.w G_MODE
    and #$00FF.w
    cmp #2.w                            ; 2, 3 = team play / team versus
    bcc SNR_pair
    cmp #4.w
    bcs SNR_pair
    ldy #5.w                            ; T_TEAM1 and T_TEAM2, 3 bytes each
SNR_team:
    lda.w T_TEAM1,y
    jsr SwNpcFlag
    dey
    bpl SNR_team
    bra SNR_row
SNR_pair:
    lda sel1
    jsr SwNpcFlag
    lda sel2
    jsr SwNpcFlag
SNR_row:
    pla
    ldx.w SW_T0
    beq SNR_out
    sec
    sbc #STG_NPC0.w
    sta.w SW_T1
    asl a
    adc.w SW_T1                         ; x3, C = 0
    adc.w SW_T0
    adc #(NSTAGES-1).w
SNR_out:
.ENDIF
    rts

.IFNDEF KOF_TINY
; Low byte of A = character id: sets its bit in SW_T0.  Changes X.
SwNpcFlag:
    and #$00FF.w
    asl a
    tax
    lda.l CharSelTab,x
    cmp #CharMrbig.w
    bne +
    lda #1.w
    bra SNF_set
+   cmp #CharDuckking.w
    bne SNF_out
    lda #2.w
SNF_set:
    tsb.w SW_T0
SNF_out:
    rts
.ENDIF

; ShowTitle, main loop, A8: ROUND n and the winner banner cut back to the
; middle of the stage.  Leaves the screen dark; the next NMI arms the letterbox
; and the present behind it turns the picture on.
StageCenterFar:
    php
    sep #$20
    .ACCU 8
    lda nextflag
    beq SCF_out                         ; title: no stage
    jsl WinnerBlankFar                  ; WINNER has its own wall
    bcs SCF_out
    lda #0.b
    sta.l NMITIMEN
    sta.l HDMAEN
    lda #$8F.b
    sta.l INIDISP
    rep #$20
    .ACCU 16
    lda #SW_CAMMID.w
    sta camx
    jsl StageLoadFar
    sep #$20
    .ACCU 8
    lda.l $004210
    lda #$81.b
    sta.l NMITIMEN
SCF_out:
    plp
    rtl

; ---------------------------------------------------------------------------
; Load one column.  A16 = column, X = 0 entering on the right, 2 on the left.
; DBR = $7E.  Channel 6.
; ---------------------------------------------------------------------------
SwColumn:
    sta.w SW_COL
    asl a
    clc
    adc.w SW_R,x
    tay                                 ; its two pointers: first run, end
    phb
    phd
    lda #$4300.w
    tcd
    sep #$20
    .ACCU 8
    lda.w SW_BANK
    pha
    plb                                 ; DBR = the stage's tables
    lda #$80.b
    sta.l VMAIN
    rep #$20
    .ACCU 16
    lda #$1801.w
    sta.b $60
    lda.w $0002,y
    sta.l SW_WRAM+SW_END
    lda.w $0000,y
    tax
SWC_run:
    txa
    cmp.l SW_WRAM+SW_END
    beq SWC_map
    lda.w $0000,x                       ; .w vram, source, bank, bytes
    bmi SWC_clip
    sta.l VMADDL
    lda.w $0002,x
    sta.b $62
    lda.w $0004,x
    ora #$0040.w
    sta.b $64
    lda.w $0006,x
    sta.b $65
    sep #$20
    .ACCU 8
    lda #$40.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
SWC_next:
    txa
    clc
    adc #8.w
    tax
    bra SWC_run
SWC_clip:                               ; .w $8000, clip record
    phx
    ldy.w $0002,x
    jsr SwClipDma
    plx
    bra SWC_next
SWC_map:
    lda.l SW_WRAM+SW_COL
    and #$0020.w                        ; second half of the 64x32 map
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.l SW_WRAM+SW_T0
    lda.l SW_WRAM+SW_COL
    and #$001F.w
    ora #BG1MAP.w
    ora.l SW_WRAM+SW_T0
    sta.l VMADDL
    lda.l SW_WRAM+SW_COL
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l SW_WRAM+SW_MAP
    sta.b $62
    lda.l SW_WRAM+SW_BANK
    sta.b $64
    lda #64.w
    sta.b $65
    sep #$20
    .ACCU 8
    lda #$81.b                          ; down the column
    sta.l VMAIN
    lda #$40.b
    sta.l MDMAEN
    lda #$80.b
    sta.l VMAIN
    rep #$20
    .ACCU 16
    pld
    plb
    rts

; Send the current pose of the clip at Y.  D = $4300, DBR = tables, channel 6
; set for VRAM.  Keeps Y.
SwClipDma:
    ldx.w $001A,y
    lda.l SW_WRAM+SW_P
    sta.l SW_WRAM,x
    asl a
    sta.l SW_WRAM+SW_T0
    tya
    clc
    adc.l SW_WRAM+SW_T0
    tax
    lda.w $000A,x
    sta.b $62
    lda.w $0008,y
    ora #$0040.w
    sta.b $64
    lda.w $0002,y
    sta.b $65
    lda.w $0000,y
    sta.l VMADDL
    sep #$20
    .ACCU 8
    lda #$40.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
    rts

; C = 1 if A16 bytes fit in this vblank.  Counts 128 bytes a line (DMA does
; 165) plus two lines, and must end before line 259.
SwRoom:
    xba
    and #$00FF.w                        ; /256
    asl a                               ; -> two lines each
    inc a
    inc a
    inc a
    sta.l SW_WRAM+SW_T0
    sep #$20
    .ACCU 8
    lda.l $00213F                       ; reset the OPVCT flip-flop
    lda.l $002137
    lda.l $00213D
    xba
    lda.l $00213D
    and #1.b
    xba
    rep #$20
    .ACCU 16
    cmp #225.w
    bcc SWR_no
    clc
    adc.l SW_WRAM+SW_T0
    cmp #259.w
    bcs SWR_no
    sec
    rts
SWR_no:
    clc
    rts

; ---------------------------------------------------------------------------
; Start of the present: keep the 33 visible columns inside the window.  The
; camera cannot leave it (CameraTickFar), so a declined column only waits.
; ---------------------------------------------------------------------------
StagePresentFar:
    jsr SwActive
    bcs +
    rtl
+   php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w SW_L
    asl a
    asl a
    asl a
    sta.w SW_T1
    lda camx
    sec
    sbc.w SW_T1
    bmi SWP_left
    cmp #21.w
    bcs SWP_right
    cmp #3.w
    bcs SWP_out
SWP_left:
    lda.w SW_L
    beq SWP_out
    lda #SW_ROOM.w
    jsr SwRoom
    bcc SWP_out
    dec.w SW_L
    lda.w SW_L
    ldx #2.w
    jsr SwColumn
    bra SWP_out
SWP_right:
    lda.w SW_L
    cmp #SW_LMAX.w
    bcs SWP_out
    lda #SW_ROOM.w
    jsr SwRoom
    bcc SWP_out
    inc.w SW_L
    lda.w SW_L
    clc
    adc #SW_WIN-1
    ldx #0.w
    jsr SwColumn
SWP_out:
    plp
    rtl

; ---------------------------------------------------------------------------
; End of the present: one clock and one pose for the whole stage.  A pose may
; take several vblanks to go out; the next one waits for it.
; ---------------------------------------------------------------------------
StageAnimPresentFar:
    jsr SwActive
    bcs +
    rtl
+   php
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w SW_PER
    bne +
    plp
    rtl
+   sep #$20
    .ACCU 8
    lda framecnt                        ; frames since the last call: a late
    pha                                 ;   present does not get here
    sec
    sbc.w SW_F
    xba
    pla
    sta.w SW_F
    lda #0.b
    xba
    rep #$20
    .ACCU 16
    clc
    adc.w SW_T
    sta.w SW_T
    cmp.w SW_PER
    bcc SWN_drain
    lda.w SW_RR
    cmp.w SW_CEND
    bcc SWN_drain                       ; last pose still going out
    lda.w SW_T
    sec
    sbc.w SW_PER                        ; keep the remainder (no drift)
    cmp.w SW_PER
    bcc +
    lda #0.w                            ; a whole pose late: resynchronise
+   sta.w SW_T
    lda.w SW_P
    inc a
    and #7.w
    sta.w SW_P
    lda.w SW_CLIPS
    sta.w SW_RR
SWN_drain:
    lda.w SW_RR
    cmp.w SW_CEND
    bcc +
    plp
    rtl
+   tay
    phb
    phd
    lda #$4300.w
    tcd
    sep #$20
    .ACCU 8
    lda.w SW_BANK
    pha
    plb
    lda #$80.b
    sta.l VMAIN
    rep #$20
    .ACCU 16
    lda #$1801.w
    sta.b $60
SWN_clip:
    tya
    cmp.l SW_WRAM+SW_CEND
    bcs SWN_done
    lda.l SW_WRAM+SW_L
    cmp.w $0006,y                       ; outside the window: the column that
    beq +                               ;   brings it in loads it
    bcs SWN_skip
+   clc
    adc #SW_WIN-1
    cmp.w $0004,y
    bcc SWN_skip
    ldx.w $001A,y
    lda.l SW_WRAM,x
    cmp.l SW_WRAM+SW_P
    beq SWN_skip
    asl a                               ; many poses repeat the last tiles
    jsr SwPoseSrc
    sta.l SW_WRAM+SW_T1
    lda.l SW_WRAM+SW_P
    asl a
    jsr SwPoseSrc
    cmp.l SW_WRAM+SW_T1
    beq SWN_same
    lda.w $0002,y
    jsr SwRoom
    bcc SWN_done
    jsr SwClipDma
    bra SWN_skip
SWN_same:
    ldx.w $001A,y
    lda.l SW_WRAM+SW_P
    sta.l SW_WRAM,x
SWN_skip:
    tya
    clc
    adc #CLIP_REC.w
    tay
    bra SWN_clip
SWN_done:
    tya
    sta.l SW_WRAM+SW_RR
    pld
    plb
    plp
    rtl

; A = pose*2, Y = clip -> A = its source.
SwPoseSrc:
    sta.l SW_WRAM+SW_T0
    tya
    clc
    adc.l SW_WRAM+SW_T0
    tax
    lda.w $000A,x
    rts

; ---------------------------------------------------------------------------
; BuildOam prologue.  Fighters live in screen coordinates and the screen edges
; are their walls.  When their midpoint leaves the centre the camera follows,
; and everything drawn in screen coordinates moves back by the same amount.
; Intros, hit-stop and a team entrance hold the camera.
; ---------------------------------------------------------------------------
CameraTickFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    jsr SwActive
    bcs +
    jmp CAMT_out
+   lda gamestate
    and #$00FF.w
    beq CAMT_hold                       ; intermission
    cmp #4.w
    beq CAMT_hold
    cmp #GS_MK_SCENE.w
    beq CAMT_hold
    lda pausecnt
    and #$00FF.w
    ora.w T_ENTERFLAG
    bne CAMT_hold
    lda FP+F_X
    xba
    and #$00FF.w
    sta scr0
    lda FP+F_X+FP2OFS
    xba
    and #$00FF.w
    clc
    adc scr0
    lsr a
    sec
    sbc #128.w                          ; midpoint -> wanted camera step
    bmi CAMT_neg
    cmp #CAM_SPEED+1
    bcc CAMT_step
    lda #CAM_SPEED.w
    bra CAMT_step
CAMT_hold:
    jmp CAMT_scroll
CAMT_neg:
    cmp #-CAM_SPEED.w
    bcs CAMT_step
    lda #-CAM_SPEED.w
CAMT_step:
    clc
    adc camx
    jsr CamClamp
    sta scr0
    sec
    sbc camx
    beq CAMT_scroll
    sta scr1                            ; step, px
    lda scr0
    sta camx
    lda scr1
    xba
    and #$FF00.w
    sta scr0                            ; step, 8.8
    ldx #0.w
CAMT_side:
    lda FP+F_X,x
    sec
    sbc scr0
    sta FP+F_X,x
    lda FP+F_TFLAGS,x                   ; back throw: a stored target x
    and #$0040.w
    beq +
    lda FP+F_LASTSCAN,x
    sec
    sbc scr0
    sta FP+F_LASTSCAN,x
+   txa
    bne +
    ldx #FP2OFS.w
    bra CAMT_side
+   ldx #SPK_SIZE.w
-   lda.w SPARKS,x
    sec
    sbc scr1
    sta.w SPARKS,x
    txa
    sec
    sbc #SPK_SIZE.w
    tax
    bpl -
    ldx #(GHP2+12).w
-   lda.w GHBUF,x
    sec
    sbc scr0
    sta.w GHBUF,x
    txa
    sec
    sbc #12.w
    tax
    bpl -
CAMT_scroll:
    ; EnvShake: +/- shakeamp on alternate frames, on both axes.
    stz scr0
    lda shaketmr                        ; .b shaketmr, .b shakeamp (0..7)
    and #$00FF.w
    beq CAMT_shook
    lda shakeamp
    and #$00FF.w
    cmp #8.w
    bcs CAMT_shook
    sta scr0
    lda framecnt
    and #$0001.w
    bne CAMT_shook
    lda #0.w
    sec
    sbc scr0
    sta scr0
CAMT_shook:
    lda scr0
    dec a
    sta.w SW_V
    lda scr0
    clc
    adc camx
    jsr CamClamp
    sta.w SW_H
CAMT_out:
    jml GuardFaceFar

; A16 (signed) -> inside the stage and the loaded window.  Clobbers scr2.
CamClamp:
    cmp #$8000.w
    bcc +
    lda #0.w
+   cmp #SW_CAMMAX+1
    bcc +
    lda #SW_CAMMAX.w
+   sta scr2
    lda.w SW_L
    asl a
    asl a
    asl a
    cmp scr2
    bcs +                               ; window start, or beyond the camera
    adc #24.w
    cmp scr2
    bcc +
    lda scr2
+   rts

; Screens without a stage keep BG1 at 0,0 (FightPresent, every state).
StageScrollIdleFar:
    jsr SwActive
    bcs +
    lda #0.b
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.l BG1VOFS
    sta.l BG1VOFS
+   rtl
.ENDS
