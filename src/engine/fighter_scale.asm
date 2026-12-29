; ============================================================================
; fighter_scale.asm -- OPTIONS: FIGHTER SCALE (ARCADE / SNES) and the battery
; save of LEVEL, LANGUAGE and FIGHTER SCALE.
;
; SNES draws every fighter at 87.8%, the height ratio of Street Fighter II's
; Ryu, arcade -> Super Nintendo.  The hardware cannot scale OBJ, so the reduced
; tiles are a second CHR set in the .msu (tools/fighter_scale.py).  Nothing
; else is duplicated: collision boxes, throw binds, frame offsets, push boxes
; and projectile origins are scaled here, on the fly, from the arcade tables.
; Without the .msu file the reduced tiles do not exist and the game always
; runs as ARCADE.
;
; Lives in fast bank 31, next to the fast paths.
; ============================================================================

; Run-time state (".fighter_scale", $7E:58C8).
.DEFINE FSC_OPT     $58C8               ; OPTIONS choice: 0 ARCADE, 1 SNES
.DEFINE FSC_ON      $58C9               ; 1 = SNES in effect (choice && .msu)
.DEFINE FSC_KEY     $58CA               ; 2 words/side: descriptor last looked up
.DEFINE FSC_ROW     $58CE               ; 2 words/side: its SnesCharTab row or $FFFF
.DEFINE FSC_T0      $58D2
.DEFINE FSC_T1      $58D4
; Geometry the engine used to hold as constants; FscVarTab has both columns.
.DEFINE FSC_VARS    $58D8
.DEFINE FSC_BODYSEP FSC_VARS+0          ; push box between two axes (8.8)
.DEFINE FSC_REACH   FSC_VARS+2          ; attack box: guaranteed forward px
.DEFINE FSC_BLOWX   FSC_VARS+4          ; air blowback body box: half width
.DEFINE FSC_BLOWY   FSC_VARS+6          ;   and height
.DEFINE FSC_CLOSE   FSC_VARS+8          ; close normals: distance + 1 (8.8)
.DEFINE FSC_ANDY    FSC_VARS+10         ; Andy's Kuuha Dan double hit (8.8)
.DEFINE FSC_LKC     FSC_VARS+12         ; super lock: rush-in spacing + 1
.DEFINE FSC_PROJX   FSC_VARS+14         ; shot origin ahead of the axis (8.8)
.DEFINE FSC_TORSO   FSC_VARS+16         ; shot origin above the floor
.DEFINE FSC_HIGHY   FSC_VARS+18         ; upper-torso shot: screen Y
.DEFINE FSC_R24     FSC_VARS+20         ; shot hit radii
.DEFINE FSC_R40     FSC_VARS+22
.DEFINE FSC_R48     FSC_VARS+24
.DEFINE FSC_H34     FSC_VARS+26         ; shot hit heights
.DEFINE FSC_H32     FSC_VARS+28
.DEFINE FSC_H36     FSC_VARS+30
.DEFINE FSC_CLDX    FSC_VARS+32         ; shot vs shot
.DEFINE FSC_CLDY    FSC_VARS+34
.DEFINE FSC_PJBANK  FSC_VARS+36         ; bank of the projectile clips
.DEFINE FSC_NVARB   38                  ; bytes

; Expanded metasprites: two per side, one for each ping-pong tile page.
.DEFINE FSC_METAS   $4A00               ; bank $7F
.DEFINE FSC_BUFSZ   $0140

; Battery RAM.  ExHiROM maps it at $A0-$BF:6000 (and $20-$3F); two copies,
; so a power cut in the middle of a write cannot lose the settings.
;   +0 "K98S"  +4 version  +5 LEVEL  +6 LANGUAGE  +7 FIGHTER SCALE
;   +8 checksum  +9 checksum ^ $FF  +10 HITBOX  +11 HITBOX ^ $5A
.DEFINE SV_BASE     $B06000
.DEFINE SV_COPY2    $20
.DEFINE SV_VERSION  2                  ; v1 has no validated HITBOX field

.INCLUDE "gen_fight/snes_defs.inc"      ; FSC_HAVE, FSC_NROWS

.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "FighterScale" FREE

; --------------------------------------------------------------------------
; Settings
; --------------------------------------------------------------------------

; Boot: restore the saved OPTIONS (or keep the power-on defaults: FIGHTER
; SCALE = SNES, HITBOX off) and put them into effect.  D = ENGINE_DP, DB = ENGINE_DB, after MsuDetect.
SettingsBootFar:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda #1
    sta.w FSC_OPT
    lda #0
    sta.w HB_ON
    ldx #0
    jsr SvValid
    bcs SVB_load
    ldx #SV_COPY2.w
    jsr SvValid
    bcc SVB_done
SVB_load:
    lda.l SV_BASE+5,x
    sta.w DIFFICULTY
    lda.l SV_BASE+6,x
    sta.w Q_LANG
    lda.l SV_BASE+7,x
    sta.w FSC_OPT
    lda.l SV_BASE+10,x
    sta.w HB_ON
    jsl ApplyDifficulty
SVB_done:
    ; Per-side SNES box gain (FscRow fills it once the char is resolved).
    ; Cold WRAM can hold anything, and a zero here means "no correction".
    ; STZ has no long address, and A may arrive 8- or 16-bit (the save path
    ; returns from ApplyDifficulty with A16), so pin the width or the second
    ; store of each pair walks into the neighbour byte.
    sep #$20
    .ACCU 8
    lda #0
    sta.l HO_GID
    sta.l HO_GID+1
    sta.l HO_GID+2
    sta.l HO_GID+3
    sta.l HO_SIDE
    sta.l HO_SIDE+1
    rep #$20
    .ACCU 16
    jsl FighterScaleApplyFar
    plp
    rtl

; X = copy offset.  C=1 when that copy is a sane record.  A8/X16; keeps X.
SvValid:
    .ACCU 8
    lda.l SV_BASE,x
    cmp #'K'
    bne SVV_bad
    lda.l SV_BASE+1,x
    cmp #'9'
    bne SVV_bad
    lda.l SV_BASE+2,x
    cmp #'8'
    bne SVV_bad
    lda.l SV_BASE+3,x
    cmp #'S'
    bne SVV_bad
    lda.l SV_BASE+4,x
    cmp #SV_VERSION.b
    bne SVV_bad
    lda.l SV_BASE+5,x                   ; LEVEL 1..8
    dec a
    cmp #8.b
    bcs SVV_bad
    lda.l SV_BASE+6,x                   ; LANGUAGE 0..4
    cmp #5.b
    bcs SVV_bad
    lda.l SV_BASE+7,x                   ; FIGHTER SCALE 0..1
    cmp #2.b
    bcs SVV_bad
    lda.l SV_BASE+10,x                  ; HITBOX 0..1
    cmp #2.b
    bcs SVV_bad
    eor #$5A.b
    cmp.l SV_BASE+11,x
    bne SVV_bad
    jsr SvSum
    cmp.l SV_BASE+8,x
    bne SVV_bad
    eor #$FF.b
    cmp.l SV_BASE+9,x
    bne SVV_bad
    sec
    rts
SVV_bad:
    clc
    rts

; A8 = checksum of the record at X.
SvSum:
    .ACCU 8
    lda.l SV_BASE+4,x
    clc
    adc.l SV_BASE+5,x
    asl a
    adc.l SV_BASE+6,x
    asl a
    adc.l SV_BASE+7,x
    asl a
    adc.l SV_BASE+10,x
    eor #$A5.b
    rts

; Write the current OPTIONS to the battery RAM.  Any widths; keeps P.
SettingsSaveFar:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    phx
    ldx #0
    jsr SvWrite
    ldx #SV_COPY2.w
    jsr SvWrite
    ; The SD2SNES only copies battery RAM to the card when an MSU-1 data seek
    ; comes in, and this screen makes none: switching off right here would
    ; lose the change.  Ask for one.  If the port is busy, the seek being
    ; served (or the next) does it instead.
    lda.b msuok
    beq +
    lda.l MSU_STAT
    bmi +
    stz.w MS_PORT_VALID
    stz.w MS_PORT_VALID+1
    stz.w MS_SEEK_STATE
    stz.w MS_SEEK_STATE+1
    lda #0
    sta.l MSU_STAT
    sta.l MSU_DATA
    sta.l $2002
    sta.l $2003
+   plx
    plp
    rtl

SvWrite:
    .ACCU 8
    lda #0                              ; invalid until it is complete
    sta.l SV_BASE,x
    lda #'9'
    sta.l SV_BASE+1,x
    lda #'8'
    sta.l SV_BASE+2,x
    lda #'S'
    sta.l SV_BASE+3,x
    lda #SV_VERSION.b
    sta.l SV_BASE+4,x
    lda.w DIFFICULTY
    sta.l SV_BASE+5,x
    lda.w Q_LANG
    sta.l SV_BASE+6,x
    lda.w FSC_OPT
    sta.l SV_BASE+7,x
    lda.w HB_ON
    and #$01.b
    sta.l SV_BASE+10,x
    eor #$5A.b
    sta.l SV_BASE+11,x
    jsr SvSum
    sta.l SV_BASE+8,x
    eor #$FF.b
    sta.l SV_BASE+9,x
    lda #'K'
    sta.l SV_BASE,x
    rts

; Put FSC_OPT into effect: FSC_ON plus the geometry variables.  Any widths;
; keeps P.  D = ENGINE_DP, DB = ENGINE_DB.
FighterScaleApplyFar:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    phx
    phy
    lda #0
.IF FSC_HAVE == 1
    lda.b msuok
    beq +
    lda.w FSC_OPT
    and #$01.b
+
.ENDIF
    sta.w FSC_ON
    rep #$20
    .ACCU 16
    and #$0001.w
    beq +
    lda #FSC_NVARB.w
+   tax
    ldy #0
-   lda.l FscVarTab,x
    sta.w FSC_VARS,y
    inx
    inx
    iny
    iny
    cpy #FSC_NVARB.w
    bne -
    lda #0                              ; no descriptor lives at 0
    sta.w FSC_KEY
    sta.w FSC_KEY+2
    lda #$FFFF.w
    sta.w FSC_ROW
    sta.w FSC_ROW+2
    ply
    plx
    plp
    rtl

; BODYSEP, REACH, BLOWX, BLOWY, CLOSE, ANDY, LKC, PROJX, TORSO, HIGHY,
; R24, R40, R48, H34, H32, H36, CLDX, CLDY, PJBANK
FscVarTab:
    .dw BODY_SEP, 20, 48, 160, $2801, 40<<8, 23, 14<<8, 40, GROUND_Y-60
    .dw 24, 40, 48, 34, 32, 36, 24, 32, (:ProjFxGlobal & $FF)
    .dw $1512, 18, 42, 140, $2320, $231F, 20, 12<<8, 35, GROUND_Y-53
.IF FSC_HAVE == 1
    .dw 21, 35, 42, 30, 28, 32, 21, 28, (:ProjFxSnes & $FF)
.ELSE
    .dw 21, 35, 42, 30, 28, 32, 21, 28, (:ProjFxGlobal & $FF)
.ENDIF

; --------------------------------------------------------------------------
; Scaling helpers.  All of them return the input untouched under ARCADE.
; --------------------------------------------------------------------------

; A16 = signed pixels -> A16 scaled.  Keep X and Y.
FscPxXFar:
    .ACCU 16
    .INDEX 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    bne +
    pla
    rtl
+   pla
    phx
    jsr FscX
    plx
    rtl
FscPxYFar:
    pha
    lda.w FSC_ON
    and #$00FF.w
    bne +
    pla
    rtl
+   pla
    phx
    jsr FscY
    plx
    rtl

; A16 signed -> scaled; clobbers X.  Magnitudes saturate at 511 px, twice
; the screen (full-screen Clsn sentinels are far past that).
FscX:
    .ACCU 16
    .INDEX 16
    cmp #$8000.w
    bcs FSX_neg
    cmp #512.w
    bcc +
    lda #511.w
+   asl a
    tax
    lda.l FscTabX,x
    rts
FSX_neg:
    eor #$FFFF.w
    inc a
    cmp #512.w
    bcc +
    lda #511.w
+   asl a
    tax
    lda.l FscTabX,x
    eor #$FFFF.w
    inc a
    rts
FscY:
    cmp #$8000.w
    bcs FSY_neg
    cmp #512.w
    bcc +
    lda #511.w
+   asl a
    tax
    lda.l FscTabY,x
    rts
FSY_neg:
    eor #$FFFF.w
    inc a
    cmp #512.w
    bcc +
    lda #511.w
+   asl a
    tax
    lda.l FscTabY,x
    eor #$FFFF.w
    inc a
    rts

; One decoded AIR box: scr0..scr3 = x0,y0,x1,y1.  A16/X16; clobbers A, X.
FscBoxFar:
    .ACCU 16
    .INDEX 16
    lda.w FSC_ON
    and #$00FF.w
    beq FBX_out
    lda scr0
    jsr FscX
    sta scr0
    lda scr1
    jsr FscY
    sta scr1
    lda scr2
    jsr FscX
    sta scr2
    lda scr3
    jsr FscY
    sta scr3
    ; Full-scale SNES sets: the boxes come from art already multiplied by
    ; char_scale, so they need a 1/char_scale correction on top of the 0.878
    ; pass.  Ids: 1 = 1.171875 (+1/8 +1/32 +1/64), 2 = 1.25 (+1/4),
    ; 3 = 1.375; 0 keeps the plain 0.878 all other fighters use.
    phy                                 ; BoxDecodeS callers walk with Y
    lda.l HO_SIDE                       ; word: fighter of the box
    tay
    tya                                 ; wla-dx has no long,Y: pick the side
    beq FBX_gid0
    lda.l HO_GID+2
    bra FBX_gidhave
FBX_gid0:
    lda.l HO_GID
FBX_gidhave:
    and #$00FF.w
    beq FBX_nogain
    sep #$20
    .ACCU 8
    sta.l HO_GAINID
    rep #$20
    .ACCU 16
    lda scr0
    jsr FscGrow
    sta scr0
    lda scr1
    jsr FscGrow
    sta scr1
    lda scr2
    jsr FscGrow
    sta scr2
    lda scr3
    jsr FscGrow
    sta scr3
+   ply
    rtl
FBX_nogain:
    ply
    rtl
FBX_out:
    rtl

; A16 signed -> A16 grown by the fraction in HO_GAINID:
;   1 = +1/8 +1/32 +1/64 (1.171875), 2 = +1/4 (1.25), 3 = +3/8 (1.375).
; The arithmetic shifts keep the sign, so negatives grow symmetrically and
; the rounding error stays under a pixel.
FscGrow:
    .ACCU 16
    sta.l HO_GTMP
    lda.l HO_GAINID
    and #$00FF.w
    beq FG_out
    cmp #2.w
    beq FG_quarter
    cmp #3.w
    beq FG_three8
    ; id 1: +1/8 +1/32 +1/64
    lda.l HO_GTMP
    ldx #3
    jsr FscAsr
    sta.l HO_GTMP2
    lda.l HO_GTMP
    ldx #5
    jsr FscAsr
    clc
    adc.l HO_GTMP2
    sta.l HO_GTMP2
    lda.l HO_GTMP
    ldx #6
    jsr FscAsr
    clc
    adc.l HO_GTMP2
    clc
    adc.l HO_GTMP
    rts
FG_quarter:
    lda.l HO_GTMP
    ldx #2
    jsr FscAsr
    clc
    adc.l HO_GTMP
    rts
FG_three8:
    lda.l HO_GTMP
    ldx #2
    jsr FscAsr
    sta.l HO_GTMP2
    lda.l HO_GTMP
    ldx #3
    jsr FscAsr
    clc
    adc.l HO_GTMP2
    clc
    adc.l HO_GTMP
    rts
FG_out:
    lda.l HO_GTMP
    rts

; A16 >> X, arithmetic (bit 15 copied in), X >= 1.  Clobbers X only.
FscAsr:
    .ACCU 16
    cmp #$8000.w
    ror a
    dex
    bne FscAsr
    rts

; Pending frame offsets of the fighter at X (A8/X16).  Keeps X and Y.
FscOffsFar:
    .ACCU 8
    .INDEX 16
    lda.w FSC_ON
    bne +
    rtl
+   phx
    rep #$20
    .ACCU 16
    lda FP+F_PXOFF,x                    ; PXOFF, PYOFF
    pha
    jsr FscSext
    jsr FscX
    sta.w FSC_T0
    pla
    xba
    jsr FscSext
    jsr FscY
    plx
    sep #$20
    .ACCU 8
    sta FP+F_PYOFF,x
    lda.w FSC_T0
    sta FP+F_PXOFF,x
    rtl

; A16: sign-extend the low byte.
FscSext:
    .ACCU 16
    and #$00FF.w
    cmp #$0080.w
    bcc +
    ora #$FF00.w
+   rts

; ThrowBind: low byte of A16 = signed px -> A16 = 8.8.  Clobbers X.
FscBindXFar:
    .ACCU 16
    .INDEX 16
    jsr FscSext
    jsl FscPxXFar
    xba
    and #$FF00.w
    rtl
FscBindYFar:
    jsr FscSext
    jsl FscPxYFar
    xba
    and #$FF00.w
    rtl

; A16 = signed 8.8 push velocity -> x 27/32 in the SNES layout.  The scaled
; fighters are narrower AND their light punch reaches less (67 px against 79
; in ARCADE), so the separation has to shrink by that same ratio or a
; point-blank light-punch string gains a hit.  Measured with the string
; repeated at 10..26 frame gaps: 1/2 (14.6 px) gave 4 hits, 13/16 (23.8) still
; gave 3 at the slow end; 27/32 (24.7 px) matches ARCADE's 3,3,3,3,2 for the
; same gaps, with the push 16% shorter than ARCADE.  Keeps X and Y.
FscVelXFar:
    .ACCU 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    bne +
    pla
    rtl
+   pla
    bpl FVX_pos
    eor #$FFFF.w
    inc a
    jsr FVX_mag
    eor #$FFFF.w
    inc a
    rtl
FVX_pos:
    jsr FVX_mag
    rtl
FVX_mag:
    sta.w FSC_T0
    lsr a
    lsr a
    lsr a
    sta.w FSC_T1                           ; x/8
    lda.w FSC_T0
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.w FSC_T1                           ; x/32 + x/8 = 5x/32
    sta.w FSC_T1
    lda.w FSC_T0
    sec
    sbc.w FSC_T1                           ; x - 5x/32 = 27x/32
    rts

; A16 = distance in px as the CPU should judge it: its ranges are authored
; for arcade reach.  x 1.14, at most 255.  Keeps X and Y.
FscAiDistFar:
    .ACCU 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    bne +
    pla
    rtl
+   pla
    jsr FscInv
    cmp #256.w
    bcc +
    lda #255.w
+   rtl

; A16 unsigned x 1.14 (1 + 1/8 + 1/64).
FscInv:
    sta.w FSC_T0
    lsr a
    lsr a
    lsr a
    sta.w FSC_T1
    lsr a
    lsr a
    lsr a
    clc
    adc.w FSC_T1
    adc.w FSC_T0
    rts

; ProjReflect: shot relative to the reflector, back to arcade space, where
; the ReflectTab boxes are.  A16 signed.  Keeps X and Y.
FscUnXFar:
    .ACCU 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    bne +
    pla
    rtl
+   pla
    bpl FUX_pos
    eor #$FFFF.w
    inc a
    jsr FscInv
    eor #$FFFF.w
    inc a
    rtl
FUX_pos:
    jsr FscInv
    rtl

; TransDistGate: C=1 when the opponent (scr3 px away) is inside the row's
; reach (scr2 low byte).  A16/X16.
FscTransDistFar:
    .ACCU 16
    lda scr2
    and #$00FF.w
    jsl FscPxXFar
    cmp scr3
    rtl

; --------------------------------------------------------------------------
; Reduced artwork
; --------------------------------------------------------------------------

; X = data fighter (0/$40) -> C=1 and X = its SnesCharTab row, or C=0.
; A16/X16; clobbers A, Y.
FscRow:
    .ACCU 16
    .INDEX 16
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    lda FP+F_CHAR,x
    cmp.w FSC_KEY,y
    beq FSR_have
    sta.w FSC_KEY,y
    ldx #0
FSR_find:
    cmp.l SnesCharTab,x
    beq FSR_store
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx #(FSC_NROWS*8).w
    bne FSR_find
    ldx #$FFFF.w
FSR_store:
    txa
    sta.w FSC_ROW,y
    cmp #$FFFF.w
    beq FSR_nogain
    ; Characters excluded from the reduced set carry a $FFFF offset.  Make
    ; the cached row a sentinel so the shared tail returns C=0 (full art).
    lda.l SnesCharTab+2,x
    cmp #$FFFF.w
    bne +
    lda #$FFFF.w
    sta.w FSC_ROW,y
    bra FSR_nogain
+   ; SNES box gain: fighters whose reduced set was built from the full-size
    ; art (Billy, Chang) need 1/char_scale on top of the 0.878 pass.  The id
    ; comes from SnesCharTab+5 and is consumed by FscGrow.
    lda.l SnesCharTab+5,x
    and #$00FF.w
    bra FSR_setgain
FSR_nogain:
    lda #0
FSR_setgain:
    sep #$20
    .ACCU 8
    cpy #0                              ; no long,Y: the two sides are +0/+2
    beq FSR_gid0
    sta.l HO_GID+2
    bra FSR_gidend
FSR_gid0:
    sta.l HO_GID
FSR_gidend:
    rep #$20
    .ACCU 16
FSR_have:
    lda.w FSC_ROW,y
    tax
    cmp #$FFFF.w
    beq +
    sec
    rts
+   clc
    rts

; SprPrepOne at the arcade size, for a fighter of COMPACT_METAS (build_fight.py):
; lptr = its packed record, cptr = its descriptor (MetaBankX).  Out as
; FscPrepFar.  X16.
FscPackFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w FSC_ON
    and #$00FF.w
    bne FPK_out
    ldy #CH_MBANK.w
    lda [cptr],y
    sep #$20
    .ACCU 8
    sta lptr+2
    rep #$20
    .ACCU 16
    bra FPR_record
FPK_out:
    rtl

; SprPrepOne under SNES.  fofs = fighter, X = data fighter, scr6 = sprite id.
; Expands the pose's compact record into the WRAM buffer that goes with the
; hidden tile page.  Out: C=1, scr6 = lptr = that metasprite (bank $7F).
; C=0 when the fighter has no reduced set.  A16/X16; clobbers scr0..scr5.
FscPrepFar:
    .ACCU 16
    .INDEX 16
    jsr FscRow
    bcs +
    rtl
+   lda.l SnesCharTab+2,x               ; <name>SnesOfs
    sta lptr
    lda.l SnesCharTab+4,x               ; its bank
    sep #$20
    .ACCU 8
    sta lptr+2
    rep #$20
    .ACCU 16
    lda scr6
    asl a
    tay
    lda [lptr],y
    sta lptr                            ; -> compact record
FPR_record:
    ldx fofs
    lda FP+F_TILEPG,x
    and #$00FF.w
    cmp #$0001.w                        ; C=1: page B shown, A is hidden
    lda #FSC_METAS.w
    bcs +
    adc #FSC_BUFSZ.w
+   cpx #0.w
    beq +
    clc
    adc #(FSC_BUFSZ*2).w
+   sta scr6
    lda FP+F_DMAPOS,x                   ; later chunk of the same pose
    and #$00FF.w
    bne +
    ldx scr6                            ; the pose waits here a frame or more
    lda lptr                            ;   for the .msu: expand it only once
    cmp.l $7F0005,x
    bne FPR_expand
    lda lptr+2
    and #$00FF.w
    cmp.l $7F0007,x
    beq +
FPR_expand:
    jsr FscExpand
+   lda scr6
    sta lptr
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta lptr+2
    rep #$20
    .ACCU 16
    sec
    rtl

; Compact record at lptr -> engine metasprite at $7F:scr6.
;   ($80, then a whole engine metasprite: a pose whose cells share tiles)
;   +0 16x16 cells  +1 8x8 cells  +2.w first tile  +4 tiles  +5 x0  +6 y0
;   then one byte per 16x16 cell (cy<<4 | cx, in 16 px), then one per 8x8
;   cell (hx | hy<<4, in 8 px).  Tile numbers are implied by the order.
FscExpand:
    .ACCU 16
    .INDEX 16
    lda.w OAMC1                         ; the OAM cache may still be keyed to
    cmp scr6                            ;   the pose this buffer held
    bne +
    stz.w OAMC1
+   lda.w OAMC2
    cmp scr6
    bne +
    stz.w OAMC2
+   ldx scr6
    lda [lptr]
    bit #$0080.w
    beq +
    jmp FXE_raw
+   sta scr0                            ; 16x16 count | 8x8 count << 8
    ldy #2
    lda [lptr],y
    sta.l $7F0001,x                     ; first tile
    ldy #4
    lda [lptr],y
    and #$00FF.w
    pha
    and #$007F.w                        ; bit 7: 8x8 cells are 2 bytes wide
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.l $7F0003,x                     ; CHR bytes
    pla
    and #$0080.w
    sep #$20
    .ACCU 8
    sta scr5                            ; 0 = nibbles, $80 = hx, hy
    rep #$20
    .ACCU 16
    lda lptr                            ; (bounding box: unused at run time)
    sta.l $7F0005,x                     ; which record this is, for FscPrepFar
    lda lptr+2
    and #$00FF.w
    sta.l $7F0007,x
    iny
    lda [lptr],y
    sta scr1                            ; x0 | y0 << 8
    stz scr2                            ; tile number
    ldy #7
    sep #$20
    .ACCU 8
    lda scr0
    clc
    adc scr0+1
    sta.l $7F0000,x                     ; cells
    lda scr0
    beq FXE_small
FXE_big:
    lda [lptr],y
    asl a
    asl a
    asl a
    asl a
    clc
    adc scr1
    sta.l $7F0009,x                     ; dx
    lda [lptr],y
    and #$F0.b
    clc
    adc scr1+1
    sta.l $7F000A,x                     ; dy
    iny
    lda scr2
    sta.l $7F000B,x                     ; tile: 0,2..14, 32,34..46, 64..
    inc a
    inc a
    bit #$10.b
    beq +
    clc
    adc #$10.b
+   sta scr2
    lda #0
    sta.l $7F000C,x
    inx
    inx
    inx
    inx
    dec scr0
    bne FXE_big
FXE_small:
    lda scr0+1
    bne +
    jmp FXE_done                        ; out of range of a short branch
+
    ; 8x8 cells take the tiles the 16x16 ones left: the rest of the current
    ; row, then the second row past them, then everything below.
    lda scr2
    and #$0F.b
    sta scr3                            ; columns in use
    lda scr2
    and #$F0.b
    clc
    adc #$10.b
    sta scr4                            ; second row: skip those columns
    lda scr5
    bne FXE_wide
FXE_cell:
    lda [lptr],y                        ; hx | hy << 4
    iny
    sta scr5
    and #$0F.b
    asl a
    asl a
    asl a
    clc
    adc scr1
    sta.l $7F0009,x                     ; dx
    lda scr5
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    clc
    adc scr1+1
    sta.l $7F000A,x                     ; dy
    lda scr2
    sta.l $7F000B,x
    inc a
    cmp scr4
    bne +
    clc
    adc scr3
+   sta scr2
    lda #$80.b                          ; 8x8
    sta.l $7F000C,x
    inx
    inx
    inx
    inx
    dec scr0+1
    bne FXE_cell
    bra FXE_done
FXE_wide:                               ; same cells, explicit hx, hy bytes
    lda [lptr],y
    asl a
    asl a
    asl a
    clc
    adc scr1
    sta.l $7F0009,x
    iny
    lda [lptr],y
    asl a
    asl a
    asl a
    clc
    adc scr1+1
    sta.l $7F000A,x
    iny
    lda scr2
    sta.l $7F000B,x
    inc a
    cmp scr4
    bne +
    clc
    adc scr3
+   sta scr2
    lda #$80.b
    sta.l $7F000C,x
    inx
    inx
    inx
    inx
    dec scr0+1
    bne FXE_wide
FXE_done:
    rep #$20
    .ACCU 16
    rts
FXE_raw:
    ldy #1                              ; cells, first tile, CHR bytes, box
-   lda [lptr],y
    sta.l $7F0000,x
    inx
    inx
    iny
    iny
    cpy #9.w
    bcc -
    ldx scr6
    lda.l $7F0000,x
    and #$00FF.w
    sta scr0
    lda lptr                            ; see above: the box makes room for
    sta.l $7F0005,x                     ;   the record's address
    lda lptr+2
    and #$00FF.w
    sta.l $7F0007,x
    ldy #10
    lda scr0
    beq FXR_done
FXR_cell:
    lda [lptr],y
    sta.l $7F0009,x
    iny
    iny
    lda [lptr],y
    sta.l $7F000B,x
    iny
    iny
    inx
    inx
    inx
    inx
    dec scr0
    bne FXR_cell
FXR_done:
    rts

; SprPrepOne: X = data fighter.  Under SNES replace the CHR source it just
; read (scr2/scr3/msuf) with the fighter's reduced set.  A16/X16; keeps X.
FscChrFar:
    .ACCU 16
    .INDEX 16
    lda.w FSC_ON
    and #$00FF.w
    beq FCH_out
    phx
    jsr FscRow
    bcc FCH_none
    lda.l SnesCharTab+6,x               ; 32 KiB slice in the .msu
    xba
    and #$00FF.w
    sta scr2                            ; as an MSU descriptor stores it:
    lda.l SnesCharTab+6,x               ;   high byte here, low byte in scr3
    and #$00FF.w
    sta scr3
    lda #1
    sta msuf
FCH_none:
    plx
FCH_out:
    rtl

.INCLUDE "gen_fight/snes_scale.inc"

.ENDS

; Compact metasprites and reduced projectile clips (fixed windows).
.INCLUDE "gen_fight/snes_banks.inc"
.BASE $C0
