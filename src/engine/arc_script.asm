; ============================================================================
; arc_script.asm -- the arcade's special moves, tick by tick.
;
; Every special whose timeline was measured in the arcade ROM
; (tools/arcade_moves.json, written by tools/kof98_re/port_moves.py) has a
; small script next to its animation: when the body changes speed, when it
; lands, which HitDef line the next contact uses, and where the move goes
; after a contact or a landing.  Scripts are emitted by tools/arcade_moves.py
; into gen_fight/arc_script_tabs.inc: ROM bank 0 ($C0) from AM_SPLIT up and,
; for what does not fit there, bank 117 ($75) below it.  AmRd0-AmRdB read either.
;
; Script: `.db wait, op, args`; wait = ticks since the previous event, $FF ends
; it.  Speeds are arcade pixels (8.8) and shrink with FIGHTER SCALE = SNES.
; The script clock starts with the animation clock (the tick after the entry),
; so an event at tick N belongs to the frame that starts at tick N.
; Entry points are far; fofs = fighter.
; ============================================================================

; Per fighter, indexed by fofs, after the CA_* words of choi_air.asm.
.DEFINE AM_PTR      $532E               ; next event, 0 = no script
.DEFINE AM_WAIT     $5330               ; ticks to it
.DEFINE AM_LINE     $5332               ; HitDef line in use, 0 = the state's
.DEFINE AM_CPTR     $5334               ; script taken on a contact, 0 = none
.DEFINE AM_CFR      $5336               ; ...and its first frame
.DEFINE AM_LPTR     $5338               ; script taken on landing, 0 = none
.DEFINE AM_LFR      $533A
.DEFINE AM_T        $538C               ; scratch
.DEFINE AM_KPTR     $538E               ; follow-ups being listened to, 0 = none
.DEFINE AM_KT       $5390               ; ticks since then
.DEFINE AM_KL       $5392               ; follow-up already asked for, 0 = none

.DEFINE AM_HPOS     $5396               ; held rival: x from us (s8), height (u8)
; held at this distance or more: the wall pushes the holder back
.DEFINE HOLD_WALL   60
.DEFINE AM_HPOSE    $53B4               ; ...and the animation it shows, 0 = its own
.DEFINE AM_BIND     $53B6               ; bound (long stun): its last timer, 0 = not
.DEFINE AM_BT       $53B8               ; ...ticks to the next loss of life
.DEFINE AM_PREV     $539C               ; last state entered
.DEFINE AM_CT       $539E               ; the current normal has connected
.DEFINE AM_FN       $53A0               ; 1: this move canceled a hit normal
.DEFINE AM_GAIN     $53A2               ; meter for each contact of this move
.DEFINE AM_GC       $53A4               ; 1: came out of a guard
.DEFINE AM_PASS     $53A8               ; 1: runs through the rival; more: a
                                        ;   normal throw it can still break
.DEFINE AM_GMUL     $539A               ; throw damage factor, 32 = 1, 0 = none
.DEFINE AM_HON      $5398               ; 1 = holding, 2 = last tick of it

.DEFINE AM_RMASK    $53AA               ; counter stance: postures it catches,
                                        ;   0 = none, $80 = caught one
.DEFINE AM_RPTR     $53AC               ; ...script taken then
.DEFINE AM_RFR      $53AE               ; ...and its first frame

.DEFINE AM_SHD      $53B0               ; Heavy D!'s Shadow: powered moves left
.DEFINE AM_SHN      $53B2               ; ...this move is one of them

.DEFINE AM_CLIP     $53BA               ; $80 while a script lets go its second
                                        ;   object (ProjClipTab row + 128)
; $53BC = DOOM_CHAIN (super_lock.asm)
.DEFINE AM_HOME     $53BE               ; stage x to come back to; $FFFF = the
                                        ;   pad steers the leap instead

.DEFINE AMO_VX      1                   ; .dw vx (forward +)
.DEFINE AMO_VY      2                   ; .dw vy (+ = down), gravity
.DEFINE AMO_LAND    3
.DEFINE AMO_HIT     4                   ; .db line: re-arm the attack
.DEFINE AMO_CONTACT 5                   ; .dw script .db frame
.DEFINE AMO_LANDTO  6                   ; .dw script .db frame
.DEFINE AMO_END     7
.DEFINE AMO_LISTEN  8                   ; .dw follow-ups, 0 = stop listening
.DEFINE AMO_SHOT    9                   ; let go the object of a follow-up

.DEFINE AMO_CATCH   10                  ; as 5, but a block does not count
.DEFINE AMO_HOLD    11                  ; .db dx, height, pose: the rival is ours
.DEFINE AMO_FROMN   15                  ; .dw script .db frame: out of a normal
.DEFINE AMO_MUL     14                  ; .db f: throw damage *f/32
.DEFINE AMO_AIM     13                  ; leap at the rival: a 32nd of the way
.DEFINE AMO_TURN    16                  ; faces the other way from here on
.DEFINE AMO_TECH    18                  ; the rival can break this throw
.DEFINE AMO_REV     19                  ; .db postures .dw script .db frame
.DEFINE AMO_DAZE    20                  ; .db ticks: the caught rival reels
.DEFINE AMO_PUT     21                  ; .db damage, ticks, fall
                                        ; .dw x, height (*64), vx, vy: the object
.DEFINE AMO_GONE    22                  ; the object is over
.DEFINE AMO_FLASH   23                  ; .db ticks: the rival blinks
.DEFINE AMO_SHADOW  27                  ; as 15, for a move powered by Shadow
.DEFINE AMO_POWER   28                  ; .db n: the next n specials are powered
.DEFINE AMO_GOTO    29                  ; .dw script: carry on over there
.DEFINE AMO_HOME    30                  ; .db 0: to the edge behind us, 1: back
.DEFINE AMO_FACE    31                  ; turns if the rival is behind
.DEFINE AMO_STEER   32                  ; forward/back move the leap
.DEFINE AMO_FREE    12                  ; ...until the end of this tick

; Follow-ups: `.db lo, hi` = command numbers (pseudo states 128 on, CmdTab rows
; no other scan accepts), then 6-byte rows, 0 ends:
;   .db command, ticks before it may start | $80 = only after a contact
;   .dw script .db first frame, stocks it costs (0 or 1)
; Commands 1-6 are not commands: punch held, punch let go, kick held, let go,
; any button pressed (the attack out of a dodge), up held.

.BASE $00
.BANK 117 SLOT 0
.ORGA $A280
.SECTION "ArcScript" FORCE

; Y = fofs.  A16 = arcade speed -> in the scale in use.  Keeps X/Y.
AmScale:
    .ACCU 16
    .INDEX 16
    pha
    lda.w FSC_ON
    and #$00FF.w
    beq +
    lda.w AP_T1                           ; ArcMul works in these two, and the
    pha                                   ;   callers keep a slot in them
    lda.w AP_T2
    pha
    lda #224.w
    sta.w AP_M
    lda 5,s
    jsl ArcMulFar
    sta 5,s
    pla
    sta.w AP_T2
    pla
    sta.w AP_T1
+   pla
    rts

; EnterState done, A16 = state, out of a guard: invincible until the blow or
; for the start of the roll.
ArcGuardCancelFar:
    .ACCU 16
    .INDEX 16
    ldx fofs
    ldy #14.w
    cmp #67.w
    bne +
    ldy #20.w
+   lda #1.w
    sta.w AM_GC,x
    tya
    sta FP+F_INVUL,x
    lda #4.w
    sta FP+F_PFX,x
    rtl

; Meter earned by a contact, arcade units ($8000 a stock) -> 1000 a stock.
; ArcGainFar: X = aofs on exit, by the state of the attacker.
; ArcGainMoveFar: X = the fighter; the last special it let go.
ArcGainFar:
    .ACCU 16
    .INDEX 16
    ldx aofs
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #67.w
    beq AGN_cd
    cmp #5.w
    bcc ArcGainMoveFar                    ; a shot that lands later
    cmp #27.w
    bcs ArcGainMoveFar
    lsr a
    lda #47.w                             ; $600: weak normals (odd states)
    bcs +
    lda #94.w                             ; $C00: strong ones
+   rtl
AGN_cd:
    lda #125.w                            ; $1000
    rtl
ArcGainMoveFar:
    lda.w AM_GAIN,x
    bne +
    lda #75.w
+   rtl

; EnterState (tail of ArcEnterFar).  Keeps A/X/Y/P.
ArcScriptEnterFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldx fofs
    stz.w AM_PTR,x
    stz.w AM_LINE,x
    stz.w AM_CPTR,x
    stz.w AM_LPTR,x
    stz.w AM_KPTR,x
    stz.w AM_HON,x
    stz.w AM_FN,x
    stz.w AM_GC,x
    stz.w AM_RUN,x
    stz.w AM_PASS,x
    stz.w AM_RMASK,x
    stz.w AM_HOME,x
    jsl ArcShadowFar
    lda.w AM_PREV,x
    pha
    lda FP+F_STATE,x
    and #$00FF.w
    sta.w AM_PREV,x
    pla
    sec
    sbc #5.w
    cmp #18.w                             ; standing or crouching normal
    bcs +
    lda.w AM_CT,x
    beq +
    lda #1.w
    sta.w AM_FN,x
+   lda FP+F_STATE,x
    and #$00FF.w
    cmp #48.w
    bcs +
    stz.w AM_GMUL,x
    cmp #47.w                             ; a taunt drains the rival's meter
    bne ASE_out                           ;   ($2A00 of $A000)
    txa
    eor #FP2OFS.w
    tax
    lda FP+F_POWER,x
    sec
    sbc #262.w
    bcs ++
    lda #0.w
++  sta FP+F_POWER,x
    bra ASE_out
+   sta.w AM_T
    txy
    jsl ArcRowFar                         ; row offset of this fighter...
    lsr a                                 ; ...52 bytes a row -> 2 bytes
    lsr a
    sta.w AP_T1
    lda #0.w
-   pha
    lda.w AP_T1
    sec
    sbc #13.w
    sta.w AP_T1
    pla
    bcc +
    inc a
    inc a
    bra -
+   tax
    lda.l ArcScriptDir,x
    beq ASE_out
    tax
-   jsr AmRd0                            ; .db sid .dw script .db meter, 0 ends
    and #$00FF.w
    beq ASE_out
    cmp.w AM_T
    beq +
    inx
    inx
    inx
    inx
    bra -
+   jsr AmRd3
    and #$00FF.w
    sta.w AM_GAIN,y
    jsr AmRd1
    tax
    lda FP+F_Y,y
    bne +
    sta FP+F_VX,y                         ; the walk (or the charge) stops here
+   jsr AmFetch
ASE_out:
    ply
    plx
    pla
    plp
    jml CloseNormalEnterFar

; A = word n of the event at X, in the bank its address tells.  Keeps X/Y; Z and
; N are those of A.  Any accumulator size.
.DEFINE AM_SPLIT    $2180
.MACRO AMRD ARGS _n
    cpx #AM_SPLIT.w
    bcc +
    lda.l $C00000+_n,x
    rts
+   lda.l $750000+_n,x
    rts
.ENDM
AmRd0:
    AMRD 0
AmRd1:
    AMRD 1
AmRd2:
    AMRD 2
AmRd3:
    AMRD 3
AmRd4:
    AMRD 4
AmRd5:
    AMRD 5
AmRd7:
    AMRD 7
AmRd9:
    AMRD 9
AmRdB:
    AMRD 11

; X = script, Y = fighter: run every event due now, then store the wait.
AmFetch:
    .ACCU 16
    .INDEX 16
    jsr AmRd0
    and #$00FF.w
    beq AMF_run
    cmp #$0080.w
    bcs AMF_short
AMF_wait:
    sta.w AM_WAIT,y
    txa
    sta.w AM_PTR,y
    rts
AMF_short:                                ; wait and op in one byte
    cmp #$00FF.w
    beq AMF_end
    phx
    asl a
    tax
    lda.l ArcShort-256,x
    plx
    and #$00FF.w
    beq AMF_run
    bra AMF_wait
AMF_end:
    lda #0.w
    sta.w AM_PTR,y
    rts
AMF_run:
    jsr AmRd0
    and #$00FF.w
    cmp #$0080.w
    bcs +
    jsr AmRd1
    and #$00FF.w
    asl a
    phx                                   ; every op pulls it back
    tax
    jmp (AmOps,x)
+   dex                                   ; its arguments sit one byte closer
    phx
    asl a
    tax
    lda.l ArcShort-255,x
    and #$00FF.w
    tax
    jmp (AmOps,x)

AmOps:
    .dw AmoNone, AmoVx, AmoVy, AmoLand, AmoHit, AmoContact, AmoLandTo, AmoEnd
    .dw AmoListen, AmoShot, AmoCatch, AmoHold, AmoFree, AmoAim, AmoMul, AmoFromN
    .dw AmoTurn, AmoPass, AmoTech, AmoRev, AmoDaze, AmoPut, AmoGone, AmoFlash
    .dw AmoVx0, AmoVxB, AmoMax, AmoShadow, AmoPower, AmoGoto
    .dw AmoHome, AmoFace, AmoSteer

AmoGoto:                                  ; the rest is shared with another part
    plx
    jsr AmRd2
    tax
    jmp AmFetch
AmoTech:                                  ; as long as the C throw allows
    lda #12.w
    sta.w AM_PASS,y
    bra AmoNone
AmoPass:                                  ; the bodies stop pushing each other
    lda #1.w
    sta.w AM_PASS,y
    bra AmoNone
AmoTurn:                                  ; runs back through the rival
    lda FP+F_FACING,y
    eor #$FFFF.w
    inc a
    sta FP+F_FACING,y
AmoNone:                                  ; long wait: nothing happens
    plx
    inx
    inx
    jmp AmFetch

AmoVx:
    plx
    jsr AmRd2
    beq ++
AVX_go:
    pha
    lda.w AM_GC,y                         ; a roll out of a guard is 2 px a
    beq +                                 ;   tick faster
    pla
    clc
    adc #512.w
    bpl ++
    sbc #1023.w                           ; (carry clear) backwards
    bra ++
+   pla
++  jsr AmScale
    pha
    lda FP+F_FACING,y
    bpl +
    pla
    eor #$FFFF.w
    inc a
    pha
+   pla
    sta FP+F_VX,y
    inx
    inx
    inx
    inx
    jmp AmFetch

AmoVy:
    plx
    jsr AmRd2
    jsr AmScale
    sta FP+F_VY,y
    jsr AmRd4
    jsr AmScale
    sta.w AP_GRAV,y
    cmp #1.w                              ; no gravity: straight line
    lda #1.w
    bcc +
    lda #0.w
+   sep #$20
    .ACCU 8
    sta FP+F_NOGRAV,y
    rep #$20
    .ACCU 16
    lda #1.w                              ; no double step at the apex
    sta.w AP_FL,y
    txa
    clc
    adc #6.w
    tax
    jmp AmFetch

AmoLand:
    plx
    jsr AmFloor
    inx
    inx
    jmp AmFetch

AmFloor:
    lda #0.w
    sta FP+F_Y,y
    sta FP+F_VY,y
    sta.w AP_GRAV,y
    sep #$20
    .ACCU 8
    sta FP+F_NOGRAV,y
    rep #$20
    .ACCU 16
    rts

AmoHit:
    plx
    jsr AmRd2
    and #$00FF.w
    sta.w AM_LINE,y
    lda FP+F_HITDONE,y
    and #$00FF.w
    beq +
    sta.w AM_RUN,y
+   sep #$20
    .ACCU 8
    lda #0.b
    sta FP+F_HITDONE,y
    sta movehits,y                        ; its own contact, not the fifth
    sta lastsid,y                         ;   of a flurry
    rep #$20
    .ACCU 16
    inx
    inx
    inx
    jmp AmFetch

AmoContact:
    plx
    jsr AmRd2
    sta.w AM_CPTR,y
    jsr AmRd4
    and #$00FF.w
    sta.w AM_CFR,y
    bra AmSkip5
AmoCatch:
    plx
    jsr AmRd2
    sta.w AM_CPTR,y
    jsr AmRd4
    ora #$8000.w
    and #$80FF.w
    sta.w AM_CFR,y
    bra AmSkip5
AmoLandTo:
    plx
    jsr AmRd2
    sta.w AM_LPTR,y
    jsr AmRd4
    and #$00FF.w
    sta.w AM_LFR,y
AmSkip5:
    inx
    inx
    inx
    inx
    inx
    jmp AmFetch

AmoListen:
    plx
    jsr AmRd2
    sta.w AM_KPTR,y
    lda #0.w
    sta.w AM_KT,y
    sta.w AM_KL,y
    inx
    inx
    inx
    inx
    jmp AmFetch

AmoHold:
    plx
    jsr AmRd2
    sta.w AM_HPOS,y
    lda #1.w
    sta.w AM_HON,y
    jsr AmRd4
    and #$00FF.w
    sta.w AM_HPOSE,y
    inx
    inx
    inx
    inx
    inx
    jmp AmFetch

AmoShadow:
    lda.w AM_SHN,y
    bra ++
AmoFromN:
    lda.w AM_FN,y
++  bne +
    plx
    bra AmSkip5
+   plx                                   ; the version that a hit normal gives
    jsr AmRd4
    and #$00FF.w
    pha
    jsr AmRd2
    tax
    pla
    jsr AmGoFrame
    jmp AmFetch

AmoMul:
    plx
    jsr AmRd2
    and #$00FF.w
    sta.w AM_GMUL,y
    inx
    inx
    inx
    jmp AmFetch

; TargetLifeAdd: scr6+1 = damage (s8), scaled for the version of the move that
; got here.  X = the thrower.
ArcGrabMulFar:
    .ACCU 16
    .INDEX 16
    lda.w AM_GMUL,x
    beq AGM_out
    phy
    tay
    lda scr6+1
    and #$00FF.w
    eor #$00FF.w
    inc a                                 ; -damage
    sep #$20
    .ACCU 8
    sta.l $004202
    tya
    sta.l $004203
    nop
    nop
    nop
    rep #$20
    .ACCU 16
    lda.l $004216
    clc
    adc #16.w
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bne +
    inc a
+   cmp #128.w
    bcc +
    lda #127.w
+   sep #$20
    .ACCU 8
    eor #$FF.b
    inc a
    sta scr6+1
    rep #$20
    .ACCU 16
    ply
AGM_out:
    rtl

AmoAim:
    plx
    phx
    tya
    eor #FP2OFS.w
    tax
    lda FP+F_X,x
    sec
    sbc FP+F_X,y
    bcs +
    eor #$FFFF.w
    inc a
+   lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ldx FP+F_FACING,y
    bpl +
    eor #$FFFF.w
    inc a
+   sta FP+F_VX,y
    plx
    inx
    inx
    jmp AmFetch

AmoFree:
    plx
    lda #2.w
    sta.w AM_HON,y
    inx
    inx
    jmp AmFetch

AmoShot:
    phy
    jsl ArcShotFar
    rep #$30
    ply
    plx
    inx
    inx
    jmp AmFetch

AmoEnd:
    plx
    lda #0.w
    sta.w AM_KPTR,y
    sta.w AM_PTR,y
    sta.w AM_CPTR,y
    sta.w AM_LPTR,y
    lda FP+F_NFR,y
    and #$00FF.w
; A = first frame of the new part + ... : the next AnimTick shows it.
AmGoFrame:
    dec a
    sep #$20
    .ACCU 8
    sta FP+F_FRAME,y
    lda #1.b
    sta FP+F_FTICK,y
    rep #$20
    .ACCU 16
    rts

; TickFighter, before the state handler.  Keeps A/X/Y/P.
ArcScriptTickFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    pha
    phx
    phy
    ldy fofs
    lda.w AM_PTR,y
    ora.w AM_CPTR,y
    ora.w AM_LPTR,y
    ora.w AM_KPTR,y
    ora.w AM_RMASK,y
    bne +
    jmp AST_out
+
    lda FP+F_TFLAGS,y                     ; the animation clock has not
    and #$0002.w                          ;   started yet
    beq +
    jmp AST_out
+   lda.w AM_RMASK,y                      ; caught a blow: on to the answer
    bpl +
    lda #0.w
    sta.w AM_RMASK,y
    sta.w AM_RUN,y
    lda.w AM_RPTR,y
    tax
    lda.w AM_RFR,y
    bra AST_jump
+   lda.w AM_KPTR,y
    beq +
    jsr AmListen
    bcc +
    tax                                   ; A = script, AM_T = its frame
    lda.w AM_T
    bra AST_jump
+   lda.w AM_CPTR,y
    beq +
    lda FP+F_HITDONE,y
    and #$00FF.w
    beq +
    lda.w AM_CFR,y
    bpl ++
    tya                                   ; a catch wants the rival in our
    eor #FP2OFS.w                         ;   hands, not behind a guard
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq ++
    lda #0.w
    sta.w AM_CPTR,y
    bra +
++  lda.w AM_CPTR,y
    tax
    lda.w AM_CFR,y
    and #$00FF.w
    bra AST_jump
+   lda.w AM_LPTR,y
    beq +
    lda FP+F_Y,y
    bne +
    jsr AmFloor
    lda.w AM_KPTR,y                       ; a follow-up asked for in the air
    beq ++                                ;   comes out as the feet touch
    lda.w AM_KL,y
    beq ++
    tax
    jsr ALN_go
    tax
    lda.w AM_T
    bra AST_jump
++  lda.w AM_LPTR,y
    tax
    lda.w AM_LFR,y
AST_jump:
    jsr AmGoFrame
    lda #0.w
    sta.w AM_CPTR,y
    sta.w AM_LPTR,y
    sta.w AM_KPTR,y
    jsr AmFetch
    jmp AST_out
+   lda.w AM_PTR,y
    beq AST_out
    tax
    lda.w AM_WAIT,y
    dec a
    sta.w AM_WAIT,y
    bne AST_out
    jsr AMF_run
AST_out:
    jsr AmBind
    jsr AmSteer
    lda.w AM_HON,y
    beq +
    jsr AmHeld
+    ply
    plx
    pla
    plp
    jml CloseNormalTickFar

; The rival in our hands goes where the arcade had it.  Y = fighter, kept.
AmHeld:
    .ACCU 16
    .INDEX 16
    cmp #2.w
    bne +
    lda #0.w
    sta.w AM_HON,y
+   tya
    eor #FP2OFS.w
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq +
    cmp #S_DOWN.w                         ; picked off the floor by the next
    bne AHD_lost                          ;   part of a move that connected
    lda.w AM_RUN,y
    beq AHD_lost
    lda FP+F_HP,x
    beq AHD_lost
    phy
    phx
    stx fofs
    lda #S_HIT.w
    jsl MkCombat_EnterState
    rep #$30
    plx
    ply
    sty fofs
    bra +
AHD_lost:
    lda #0.w                              ; got away, or down for good
    sta.w AM_HON,y
    rts
+   lda.w AM_PASS,y
    cmp #2.w
    bcc +
    dec a
    sta.w AM_PASS,y
    lda FP+F_JOY,x                        ; 4/6 and a fresh attack button
    and #(JOY_LF|JOY_RT).w
    beq +
    lda FP+F_JOYPR,x
    and #(JOY_Y|JOY_B|JOY_X|JOY_A|JOY_L|JOY_R).w
    beq +
    jmp AmBreak
+   phx
    lda.w AM_HPOS,y
    phy
    jsl FscBindXFar
    ply
    plx
    sta.w AP_T1
    lda FP+F_FACING,y
    bpl +
    lda #0.w
    sec
    sbc.w AP_T1
    sta.w AP_T1
+   lda.w AP_T1
    bmi +
    clc
    adc FP+F_X,y
    bcs ++
    cmp #$F000.w
    bcc +++
++  lda #$F000.w
    bra +++
+   clc
    adc FP+F_X,y
    bcs +++
    lda #$0100.w
+++ sta FP+F_X,x
    lda.w AM_HPOS,y                       ; a rush that pins its rival this far
    and #$00FF.w                          ;   backs off from the wall instead
    cmp #HOLD_WALL.w                      ;   of closing in (arcade: 64 px of
    bcc AHD_y                             ;   its 67)
    cmp #$0080.w
    bcs AHD_y
    lda.w AP_T1
    bmi AHD_left
    lda #STAGE_R<<8.w
    cmp FP+F_X,x
    bcs AHD_y
    sta FP+F_X,x
    sbc.w AP_T1                           ; (off by 1/256 px: carry is clear)
    cmp FP+F_X,y
    bcs AHD_y
    bra AHD_back
AHD_left:
    lda FP+F_X,x
    cmp #STAGE_L<<8.w
    bcs AHD_y
    lda #STAGE_L<<8.w
    sta FP+F_X,x
    sec
    sbc.w AP_T1
    cmp FP+F_X,y
    bcc AHD_y
AHD_back:
    sta FP+F_X,y
AHD_y:
    lda.w AM_HPOS+1,y
    and #$00FF.w
    phx
    phy
    jsl FscPxYFar
    ply
    plx
    xba
    and #$FF00.w
    sta FP+F_Y,x
    lda #0.w
    sta FP+F_VX,x
    sta FP+F_VY,x
    sta FP+F_SLIDE,x
    lda #10.w
    sta FP+F_HTIMER,x
AmHPose:                                  ; X = rival, Y = us, both kept
    lda.w AM_HPOSE,y
    beq AHD_ok
    phy
    phx
    stx fofs
    pha
    ldy #CH_ANIMTAB
    ldx #lptr
    jsl MkCombat_CharPtr                  ; lptr -> AnimTab of the rival
    rep #$30
    lda $01,s
    asl a
    tay
    lda [lptr],y
    ldx fofs
    cmp FP+F_ANIM,x
    beq +
    lda $01,s
    jsl MkCombat_SetAnimSlot
    rep #$30
+   pla
    plx
    ply
    sty fofs
AHD_ok:
    rts

; Hit-stop freezes the scripts too: a rival held in the air or on the floor
; would stand up in the hit pose until it ends.
AmHPoseFar:
    php
    rep #$30
    .ACCU 16
    .INDEX 16
    ldy #0.w
    jsr AHF_one
    ldy #FP2OFS.w
    jsr AHF_one
    plp
    rtl
AHF_one:
    lda.w AM_HON,y
    cmp #1.w
    bne AHD_ok
    lda.w AM_HPOSE,y
    cmp #40.w
    bcc AHD_ok
    tya
    eor #FP2OFS.w
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    bne AHD_ok
    bra AmHPose

; A stun this long (Iori's Ya Sakazuki) binds: the life drips away until it
; ends or another blow lands; pressing buttons shortens it.  Y = fighter, kept.
AmBind:
    .ACCU 16
    .INDEX 16
    lda FP+F_STATE,y
    and #$00FF.w
    cmp #S_HIT.w
    bne ABD_off
    lda FP+F_Y,y                          ; a launched rival also gets a long
    ora FP+F_VY,y                         ;   timer, but is not bound
    bne ABD_off
    lda.w AM_BIND,y
    bne +
    lda FP+F_HTIMER,y
    cmp #240.w
    bcc ABD_off
    sta.w AM_BIND,y
    lda #25.w
    sta.w AM_BT,y
ABD_pose:
    phy                                   ; doubled up, twitching
    lda #34.w
    jsl MkCombat_SetAnimSlot
    rep #$30
    ply
    rts
+   sec
    sbc FP+F_HTIMER,y
    beq ABD_out                           ; frozen
    cmp #1.w
    bne ABD_off                           ; hit again
    lda FP+F_JOYPR,y
    beq +
    lda FP+F_HTIMER,y
    cmp #8.w
    bcc +
    sbc #3.w
    sta FP+F_HTIMER,y
+   lda FP+F_HTIMER,y
    sta.w AM_BIND,y
    lda FP+F_FRAME,y
    and #$00FF.w
    cmp #2.w
    bcc +
    jsr ABD_pose
+   lda.w AM_BT,y
    dec a
    sta.w AM_BT,y
    bne ABD_out
    lda #25.w
    sta.w AM_BT,y
    lda FP+F_HP,y
    cmp #6.w
    bcc ABD_out
    sbc #4.w
    sta FP+F_HP,y
ABD_out:
    rts
ABD_off:
    lda #0.w
    sta.w AM_BIND,y
    rts

; Throw broken: no damage, the thrower stands, the rival is pushed back.
; X = victim, Y = fofs = thrower.
AmBreak:
    .ACCU 16
    .INDEX 16
    lda FP+F_HP,x
    cmp #200.w
    bcs +
    inc a                                 ; what the grab itself took
    sta FP+F_HP,x
+   stz FP+F_GRAB,x
    lda #0.w
    sta FP+F_GRAB,y
    phy
    phx
    lda #S_STAND.w
    jsl MkCombat_EnterState
    rep #$30
    plx
    stx fofs
    lda #S_HIT.w
    jsl MkCombat_EnterState
    rep #$30
    ldx fofs
    lda FP+F_FACING,x
    bmi +
    lda #-ESPUSH.w
    bra ++
+   lda #ESPUSH.w
++  sta FP+F_VX,x
    stz FP+F_VY,x
    stz FP+F_Y,x
    lda #ESSTUN.w
    sta FP+F_SLIDE,x
    sta FP+F_HTIMER,x
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0
    lda #(GROUND_Y-28).w
    sta scr1
    lda #1.w                              ; guard spark
    jsl MkCombat_SparkSpawnAt
    sep #$20
    .ACCU 8
    lda #SFX_GUARD.b
    jsl MkCombat_SfxPlay
    rep #$30
    .ACCU 16
    ply
    sty fofs
    rts

; BodySep: carry = the bodies pass through each other.  In the arcade a low
; hop still pushes: jump boxes start 32 px up, standing ones are 80 px tall.
BodyAirFar:
    .ACCU 16
    .INDEX 16
    lda.w AM_HON
    ora.w AM_HON+FP2OFS
    ora.w AM_PASS
    ora.w AM_PASS+FP2OFS
    bne BAF_yes
    ldy #0.w
    lda FP+F_Y,y
    bne +
    ldy #FP2OFS.w
    lda FP+F_Y,y
    bne +
    clc
    rtl
+   tya
    eor #FP2OFS.w
    tax
    lda FP+F_Y,x
    bne BAF_yes
    lda.w AM_PTR,y
    beq BAF_yes
    lda FP+F_Y,y
    cmp #(48<<8).w                        ; carry = above its head
    rtl
BAF_yes:
    sec
    rtl

; One tick of listening.  Y = fighter, kept.  Carry = a follow-up starts now:
; A = its script, AM_T = its first frame.
AmListen:
    .ACCU 16
    .INDEX 16
    lda.w AM_KT,y
    inc a
    cmp #$0080.w
    bcs +
    sta.w AM_KT,y
+   lda.w AM_KL,y
    beq ALN_new
    jmp ALN_asked
ALN_new:
    ; the CPU has no pad: it takes the first one once the move connects
    phy
    tyx
    beq +
    lda cpu2
    bra ++
+   lda cpu1
++  ply
    and #$00FF.w
    beq ALN_pad
    lda.w AM_KPTR,y                       ; ...but holds no button
    tax
    jsr AmRd0
    beq ALN_none
    lda FP+F_HITDONE,y
    and #$00FF.w
    bne +
    lda FP+F_CHAR,y                       ; Bison punches on the way down
    cmp #CharVega.w
    bne ALN_none
    lda FP+F_VY,y
    bmi ALN_none
+   lda.w AM_KPTR,y
    inc a
    inc a
    sta.w AM_KL,y
    bra ALN_asked
ALN_none:
    clc
    rts
ALN_pad:
    lda.w AM_KPTR,y
    tax
    jsr AmRd0                            ; lo, hi
    beq ALN_rows
    sep #$20
    .ACCU 8
    sta.l CHAIN_LO
    xba
    sta.l CHAIN_HI
    stz.w ct_super
    rep #$20
    .ACCU 16
    phy
    jsl ArcChainFar                       ; carry, A = command
    rep #$30
    ply
    bcs +
    lda #0.w
+   and #$00FF.w
    sta.w AM_T
ALN_rows:
    lda.w AM_KPTR,y
    tax
-   inx
    inx
    jsr AmRd0
    and #$00FF.w
    beq ALN_no
    cmp #7.w
    bcc ALN_hold
    cmp.w AM_T
    beq ALN_got
ALN_next:
    inx
    inx
    inx
    inx
    bra -
ALN_got:
    txa
    sta.w AM_KL,y
ALN_asked:                                ; A = row
    tax
    jsr AmDue
    bcc ALN_no
ALN_go:
    jsr AmRd5                            ; a super follow-up spends a stock
    and #$00FF.w
    beq +
    lda FP+F_POWER,y
    sec
    sbc #1000.w
    sta FP+F_POWER,y
+   jsr AmRd4
    and #$00FF.w
    sta.w AM_T
    jsr AmRd2
    sec
    rts
ALN_hold:
    cmp #6.w
    bne +
    lda FP+F_JOY,y
    and #JOY_UP.w
    beq ALN_next
    bra ALN_due
+   cmp #5.w
    bne +
    lda FP+F_JOYPR,y
    and #(JOY_X|JOY_Y|JOY_A|JOY_B).w
    beq ALN_next
    bra ALN_due
+   phx
    asl a
    tax
    lda.l ALN_masks-2,x
    plx
    and FP+F_JOY,y
    beq +
    jsr AmRd0                            ; held: 1 and 3
    bra ++
+   jsr AmRd0                            ; let go: 2 and 4
    inc a
++  lsr a
    bcc ALN_next
ALN_due:
    jsr AmDue
    bcs ALN_go
    bra ALN_next
ALN_no:
    clc
    rts
ALN_masks:
    .dw JOY_X|JOY_Y, JOY_X|JOY_Y, JOY_B|JOY_A, JOY_B|JOY_A

; Row X may start: enough ticks, and a contact if it asks for one.
AmDue:
    jsr AmRd1
    and #$00FF.w
    sta.w AP_T1
    bit #$0080.w
    beq +
    lda FP+F_HITDONE,y
    and #$00FF.w
    beq ALN_no
+   jsr AmRd5
    and #$00FF.w
    beq +
    lda FP+F_POWER,y
    cmp #1000.w
    bcc ALN_no
+   lda.w AP_T1
    and #$007F.w
    sta.w AP_T1
    lda.w AM_KT,y
    cmp.w AP_T1
    rts

; HitOne: A16 = 2 x the HitDef line of this contact.  X = attacker, kept.
ArcLineFar:
    .ACCU 16
    .INDEX 16
    lda.w AM_LINE,x
    bne +
    lda FP+F_STATE,x
    and #$00FF.w
+   asl a
    rtl

; Damage of the contact: scr4 = its line x2, boxp = DamageTab.  The measured
; hits already carry the combo decay, so whichever one connects first deals at
; least what the first one does.  Returns A; clobbers X/Y.
ArcDmgFar:
    .ACCU 16
    .INDEX 16
    ldy scr4
    lda [boxp],y
    ldx aofs
    ldy.w AM_LINE,x
    beq ++
    ldy.w AM_RUN,x
    bne ++
    pha
    lda FP+F_STATE,x
    and #$00FF.w
    asl a
    tay
    pla
    cmp [boxp],y
    bcs ++
    lda [boxp],y
++  rtl

.ENDS

.BASE $C0
.INCLUDE "gen_fight/arc_script_tabs.inc"
.BASE $00

; ---------------------------------------------------------------------------
; Ending stills whose CHR streams from the MSU-1 file (EndMsuTab: one offset
; per screen, 0 = still in ROM).  E_SCR = screen, display off.  Uploads the
; CHR to VRAM $2000; carry set when it did.  Returns A/X/Y 16-bit.
.BASE $00
.BANK 117 SLOT 0
.ORGA $D800
.SECTION "EndMsuCode" FORCE
EndMsuChr:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w E_SCR
    and #$00FF.w
    asl a
    asl a
    tax
    lda.l EndMsuTab+2,x
    bne +
    clc
    rtl
+   lda #$2000.w
    sta.l VMADDL
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l VMAIN
    lda.l EndMsuTab,x
    sta.l MSU_STAT
    lda.l EndMsuTab+1,x
    sta.l MSU_DATA
    lda.l EndMsuTab+2,x
    sta.l $002002
    lda.l EndMsuTab+3,x
    sta.l $002003
    ldx #$FFFF.w
-   lda.l MSU_STAT                        ; seeking
    bpl +
    dex
    bne -
+   lda.l MSU_DATA                        ; words to copy
    xba
    lda.l MSU_DATA
    xba
    tax
-   lda.l MSU_DATA
    xba
    lda.l MSU_DATA
    xba
    rep #$20
    .ACCU 16
    sta.l $002118
    sep #$20
    .ACCU 8
    dex
    bne -
    rep #$20
    .ACCU 16
    sec
    rtl
.ENDS

; Lucky's Death Bound, called by ProjVyFixFar: X = shot slot.
.BANK 117 SLOT 0
.ORGA $DC00
.SECTION "LuckyWave" FORCE
LuckyWaveFar:
    .ACCU 16
    .INDEX 16
    ldy fofs
    lda FP+F_CHAR,y
    cmp #CharLucky.w
    bne LWF_out
    lda FP+F_STATE,y                     ; Lucky's Death Bound runs along the
    and #$00FF.w                         ;   floor, 48 px ahead (MAME)
    cmp #54.w
    beq +
    cmp #55.w
    bne LWF_out
+   lda #(GROUND_Y-8).w
    sta.w SPARKS+2,x
    lda FP+F_FACING,y
    bmi +
    lda FP+F_X,y
    xba
    and #$00FF.w
    clc
    adc #48.w
    bra ++
+   lda FP+F_X,y
    xba
    and #$00FF.w
    sec
    sbc #48.w
++
    sta.w SPARKS,x
    sep #$20
    .ACCU 8
    stz.w SPARKS+SPK_GRD+1,x             ; no gravity
    rep #$20
    .ACCU 16
LWF_out:
    rtl
.ENDS

; ---------------------------------------------------------------------------
; Counter stances and objects led by the script.
.SECTION "ArcScriptShort" BANK 117 SLOT 0 FREE
.INCLUDE "gen_fight/arc_short.inc"
.ENDS

.SECTION "ArcScriptMore" BANK 117 SLOT 0 FREE
    .ACCU 16
    .INDEX 16
; One tick of an effect's speed, 8.8.  The position has no fraction: a dither
; on the ticks left spreads it (2.5 px a tick = 2, 3, 2, 3), so a shot keeps
; the speed the arcade gives it, the same both ways.  X = slot.
SparkMoveFar:
    .ACCU 16
    .INDEX 16
    lda.w SPARKS+SPK_ATTR-1,x             ; `bola` mode 16: goes with the body
    bpl +                                 ;   as long as the move lasts
    lda.w SPARKS+SPK_GRD,x
    and #$FF00.w
    cmp #$F000.w
    beq SPMV_led
+
    phx
    lda.w SPARKS+SPK_TTL,x
    and #$000F.w
    tax
    lda.l SparkDither,x
    and #$00FF.w
    plx
    pha
    clc
    adc.w SPARKS+SPK_VX,x
    jsr SparkWhole
    adc.w SPARKS,x
    sta.w SPARKS,x
    pla
    clc
    adc.w SPARKS+SPK_VY,x
    jsr SparkWhole
    adc.w SPARKS+2,x
    sta.w SPARKS+2,x
    ; Moves only the port has throw a shot and also strike with the body: once
    ; the body has connected the shot fades instead of crossing the rival.
    lda.w SPARKS+SPK_ATTR,x
    bit #$0080.w
    beq SPMV_out
    phy
    ldy #0.w
    bit #$0040.w
    beq +
    ldy #FP2OFS.w
+   lda FP+F_HITDONE,y
    and #$00FF.w
    beq SPMV_done
    lda.w SPARKS+SPK_VX,x
    beq SPMV_done
    phx
    ldx #0.w
SPMV_find:
    lda.l SparkShed,x
    beq SPMV_no
    cmp FP+F_CHAR,y
    bne +
    lda FP+F_STATE,y
    and #$00FF.w
    cmp.l SparkShed+2,x
    beq SPMV_hit
+   inx
    inx
    inx
    inx
    bra SPMV_find
SPMV_no:
    plx
SPMV_done:
    ply
SPMV_out:
    rtl
SPMV_led:
    phy
    ldy #0.w
    lda.w SPARKS+SPK_ATTR,x
    and #$0040.w
    beq +
    ldy #FP2OFS.w
+   lda FP+F_X,y
    xba
    and #$00FF.w
    sta.w SPARKS,x
    lda FP+F_STATE,y
    ply
    and #$00FF.w
    cmp #48.w
    bcs +
    sep #$20
    .ACCU 8
    lda #1.b                              ; he was hit: gone next tick
    sta.w SPARKS+SPK_TTL,x
    rep #$20
    .ACCU 16
+   rtl
SPMV_hit:
    plx
    ply
    sep #$20
    .ACCU 8
    stz.w SPARKS+SPK_AY,x                 ; no damage left: only the drawing
    lda.w SPARKS+SPK_TTL,x
    cmp #5.b
    bcc +
    lda #4.b
    sta.w SPARKS+SPK_TTL,x
+   rep #$20
    .ACCU 16
    rtl

SparkWhole:                               ; signed high byte, carry clear
    xba
    and #$00FF.w
    eor #$0080.w
    sec
    sbc #$0080.w
    clc
    rts

SparkDither:
    .db 0,128,64,192,32,160,96,224,16,144,80,208,48,176,112,240
SparkShed:
    .dw CharDaimon,58, CharLucky,52, CharRobert,68, CharRyo,63
    .dw CharTerry,64, CharTerry,65, 0

; Chris wakes the Orochi power: +25% damage for 1000 ticks, as MAX mode.
AmoMax:
    sep #$20
    .ACCU 8
    lda #250.b
    sta FP+F_MAX,y
    rep #$20
    .ACCU 16
    plx
    inx
    inx
    jmp AmFetch

; TransTab kinds 4 (distance) and 5 (button released), A = kind, X = fighter.
; Kind 5 with the low nibble of its mask set (no pad bit lives there) is the
; follow-up of a grab instead: from the frame in the high byte on, listen for
; the command 128 of chain_rules().  Out: C=1 fires the row.
ArcTransGateFar:
    .ACCU 16
    .INDEX 16
    cmp #5.w
    bne ATG_dist
    ldy #3.w
    lda [sptr],y
    bit #$000F.w
    bne ATG_follow
    and FP+F_JOY,x
    bne +
    sec
    rtl
+   clc
    rtl
ATG_dist:
    ldy #3.w
    lda [sptr],y                          ; (first frame << 8) | reach
    sta scr2
    xba
    and #$00FF.w
    sta scr3
    lda FP+F_FRAME,x
    cmp scr3
    bcs +
    rtl                                   ; still in the run startup
+   lda fofs                              ; |opponent.x - self.x| in px
    eor #FP2OFS.w
    tax
    lda FP+F_X,x
    ldx fofs
    sec
    sbc FP+F_X,x
    bpl +
    eor #$FFFF.w
    inc a
+   xba
    and #$00FF.w
    sta scr3
    jsl FscTransDistFar
    rtl
ATG_follow:
    xba
    and #$00FF.w
    sta scr3
    lda FP+F_FRAME,x
    cmp scr3
    bcs +
    rtl
+   lda sptr                              ; the command scan borrows it
    sta.l CHAIN_SPTR
    lda sptr+1
    sta.l CHAIN_SPTR+1
    sep #$20
    .ACCU 8
    lda #128.b
    sta.l CHAIN_LO
    sta.l CHAIN_HI
    stz.w ct_super
    rep #$20
    .ACCU 16
    jsl ArcChainFar
    rep #$30
    lda.l CHAIN_SPTR
    sta sptr
    lda.l CHAIN_SPTR+1
    sta sptr+1
    ldx fofs
    rtl

; A8.  Carry set: this side (fofs) still has a shot that can hit on the screen.
; The arcade refuses a second one until it is gone (input_motion.asm asks for
; the rows marked with posture bit7, the CPU for its projectile moves).
AiProjBusyFar:
    .ACCU 8
    lda scr6
    and #AI_F_PROJ.b
    bne ProjBusyFar
    clc
    rtl
ProjBusyFar:
    .ACCU 8
    phx
    phy
    rep #$30
    .ACCU 16
    ldy fofs
    jsr AmSlot
    bcc PBF_out
    lda.w SPARKS+SPK_AY,x                 ; no damage = only a drawing
    and #$00FF.w
    beq PBF_free
    sec
    bra PBF_out
PBF_free:
    clc
PBF_out:
    ply
    plx
    sep #$20
    .ACCU 8
    rtl
    .ACCU 16

; EnterState, X = fighter: does Heavy D!'s Shadow power this move?  A blow
; ends it (the port's D. Shadow keeps the ones it has left), a pose clears it.
ArcShadowFar:
    stz.w AM_SHN,x
    lda.w AM_SHD,x
    beq ARSH_out
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #9.w
    bcc ARSH_out
    cmp #12.w                             ; 9-11: struck, falling, dizzy
    bcc ARSH_hit
    cmp #48.w
    bcc ARSH_out                           ; normals leave it alone
    cmp #60.w
    bcc ARSH_use
    cmp #76.w
    bcc ARSH_out
    cmp #78.w
    bcc ARSH_hit
    cmp #90.w
    bcc ARSH_use                           ; a super wastes it
    cmp #93.w
    bcs ARSH_out
    stz.w AM_SHD,x
ARSH_out:
    rtl
ARSH_hit:
    lda.w AM_SHD,x
    cmp #2.w
    bcs ARSH_out
    stz.w AM_SHD,x
    rtl
ARSH_use:
    dec.w AM_SHD,x
    lda #1.w
    sta.w AM_SHN,x
    rtl

AmoPower:
    plx
    jsr AmRd2
    and #$00FF.w
    sta.w AM_SHD,y
    inx
    inx
    inx
    jmp AmFetch

; The two short forms of VX: stop, and a signed byte in 1/8 px.
AmoVx0:
    plx
    inx
    inx
    lda #0.w
    sta FP+F_VX,y
    jmp AmFetch
AmoVxB:
    plx
    jsr AmRd2
    dex                                   ; AmoVx skips four bytes, not three
    and #$00FF.w
    xba
    cmp #$8000.w
    ror a
    cmp #$8000.w
    ror a
    cmp #$8000.w
    ror a
    jmp AVX_go

AmoFlash:
    plx
    jsr AmRd2
    and #$00FF.w
    pha
    phx
    tya
    eor #FP2OFS.w
    tax
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w                          ; only the one who is taking it
    bne +
    lda $03,s
    sep #$20
    .ACCU 8
    sta FP+F_PFX,x
    rep #$20
    .ACCU 16
+
    plx
    pla
    inx
    inx
    inx
    jmp AmFetch

AmoRev:
    plx
    jsr AmRd2
    and #$00FF.w
    sta.w AM_RMASK,y
    jsr AmRd3
    sta.w AM_RPTR,y
    jsr AmRd5
    and #$00FF.w
    sta.w AM_RFR,y
    inx
    jmp AmSkip5

; The rival whose blow was caught stays open for so many ticks.
AmoDaze:
    plx
    jsr AmRd2
    and #$00FF.w
    pha
    phx
    tya
    eor #FP2OFS.w
    tax
    phy
    phx
    stx fofs
    lda #S_HIT.w
    jsl MkCombat_EnterState
    rep #$30
    plx
    ply
    sty fofs
    stz FP+F_VX,x
    stz FP+F_SLIDE,x
    lda $03,s
    sta FP+F_HTIMER,x
    plx
    pla
    inx
    inx
    inx
    jmp AmFetch

; X = slot of this side's projectile.  Carry clear = none in flight.
AmSlot:
    ldx #0.w
    jsr ASL_test
    bcs ASL_out
    ldx #SPK_SIZE.w
ASL_test:
    lda.w SPARKS+SPK_ANIM,x
    beq ASL_no
    lda.w SPARKS+SPK_ATTR,x
    and #$00C0.w
    cpy #FP2OFS.w
    bne +
    eor #$0040.w
+   cmp #$0080.w
    bne ASL_no
    sec
ASL_out:
    rts
ASL_no:
    clc
    rts

AmoGone:
    jsr AmSlot
    bcc +
    sep #$20
    .ACCU 8
    lda #1.b                              ; TickSpark frees it, atlas and all
    sta.w SPARKS+SPK_TTL,x
    rep #$20
    .ACCU 16
+   plx
    inx
    inx
    jmp AmFetch

; Where the arcade had the object, how fast it flies and what it does.  An
; object already out is moved, not doubled.
AmoPut:
    jsr AmSlot
    bcs APU_have
    plx
    phx
    jsr AmRd3                            ; flags bit7: only if it still flies
    bpl APU_new
    plx
    jmp APU_next
APU_new:
    jsr AmRd4                            ; mode bit2: the move's second clip
    and #$0004.w
    beq +
    lda #$0080.w
+   sta.w AM_CLIP
    phy
    jsl ArcShotFar
    rep #$30
    ply
    stz.w AM_CLIP
    jsr AmSlot
    bcs +
    plx                                   ; no room for it
    jmp APU_next
+
APU_have:
    stx.w AP_T1
    plx
    phx
    jsr AmRd4                            ; mode bit3: it flies on as it is, only
    and #$0008.w                          ;   its damage and its end change
    beq +
    sep #$20
    .ACCU 8
    jsr AmRd3
    xba
    jsr AmRd2
    ldx.w AP_T1
    sta.w SPARKS+SPK_AY,x
    xba
    sta.w SPARKS+SPK_TTL,x
    rep #$20
    .ACCU 16
    plx
    jmp APU_next
+
    jsr AmRd5                            ; x, forward +
    jsr AmPx
    jsr AmFace
    sta.w AP_T2
    lda FP+F_X,y
    xba
    and #$00FF.w
    clc
    adc.w AP_T2
    ldx.w AP_T1
    sta.w SPARKS,x
    plx
    phx
    jsr AmRd7                            ; height over the feet
    jsr AmScale
    asl a
    asl a
    xba
    and #$00FF.w
    sta.w AP_T2
    lda FP+F_Y,y
    xba
    and #$00FF.w
    clc
    adc.w AP_T2
    eor #$FFFF.w
    sec
    adc #GROUND_Y.w
    ldx.w AP_T1
    sta.w SPARKS+2,x
    plx
    phx
    jsr AmRd9
    jsr AmScale
    jsr AmFace
    ldx.w AP_T1
    sta.w SPARKS+SPK_VX,x
    plx
    phx
    jsr AmRdB
    jsr AmScale
    ldx.w AP_T1
    sta.w SPARKS+SPK_VY,x
    plx
    phx
    sep #$20
    .ACCU 8
    jsr AmRd2
    ldx.w AP_T1
    sta.w SPARKS+SPK_AY,x
    plx
    phx
    jsr AmRd3
    pha
    jsr AmRd4                            ; bit0 = falls, bit1 = five contacts
    ldx.w AP_T1
    lsr a
    pha
    lda #0.b
    rol a
    sta.w SPARKS+SPK_GRD+1,x
    pla
    and #$01.b
    beq +
    lda #5.b
+   cpx #SPK_SIZE.w
    bcc +
    sta.w RT_PROJHITS+1
    bra ++
+   sta.w RT_PROJHITS
++  cmp #0.b
    beq +
    lda #1.b
+   sta.w AP_T2
    lda.w SPARKS+SPK_ATTR,x
    and #$FE.b
    ora.w AP_T2
    sta.w SPARKS+SPK_ATTR,x
    pla
    sta.w SPARKS+SPK_TTL,x
    rep #$20
    .ACCU 16
    plx
    jsr AmRd4                            ; bit4: only drawn, on the body
    and #$0010.w
    beq APU_next
    phx
    ldx.w AP_T1
    sep #$20
    .ACCU 8
    lda #$F0.b
    sta.w SPARKS+SPK_GRD+1,x
    lda.w SPARKS+SPK_ATTR,x               ; as a spent ball: no hit, clash or
    ora #$02.b                            ;   reflection
    sta.w SPARKS+SPK_ATTR,x
    rep #$20
    .ACCU 16
    plx
APU_next:
    txa
    clc
    adc #13.w
    tax
    jmp AmFetch

; A = px*64 in arcade units -> px in the scale in use.  Keeps X/Y.
AmPx:
    jsr AmScale
.REPEAT 6
    cmp #$8000.w                          ; arithmetic >> 6: past 127 px too
    ror a
.ENDR
    rts
AmFace:                                   ; mirrored when Y faces left
    pha
    lda FP+F_FACING,y
    bpl +
    pla
    eor #$FFFF.w
    inc a
    rts
+   pla
    rts

; Bison's flames start behind him, at the edge of the screen, and he comes
; back where he was.  The camera may have moved in between.
AmoHome:
    plx
    jsr AmRd2
    and #$00FF.w
    bne AHM_back
    lda FP+F_X,y
    xba
    and #$00FF.w
    clc
    adc camx
    sta.w AM_HOME,y
    lda FP+F_FACING,y
    bmi AHM_right
AHM_left:
    lda #STAGE_L<<8.w
    bra AHM_set
AHM_back:
    lda.w AM_HOME,y
    sec
    sbc camx
    bmi AHM_left
    cmp #STAGE_L.w
    bcc AHM_left
    cmp #STAGE_R.w
    bcs AHM_right
    xba
    and #$FF00.w
    bra AHM_set
AHM_right:
    lda #STAGE_R<<8.w
AHM_set:
    sta FP+F_X,y
    inx
    inx
    inx
    jmp AmFetch

AmoFace:
    tya
    eor #FP2OFS.w
    tax
    lda FP+F_X,x
    cmp FP+F_X,y
    lda FP+F_FACING,y
    bcs AFC_right
    bmi AFC_ok
    bra AFC_turn
AFC_right:
    bpl AFC_ok
AFC_turn:
    eor #$FFFF.w
    inc a
    sta FP+F_FACING,y
    lda FP+F_VX,y                         ; flies the other way too
    eor #$FFFF.w
    inc a
    sta FP+F_VX,y
AFC_ok:
    plx
    inx
    inx
    jmp AmFetch

AmoSteer:
    plx
    lda #$FFFF.w
    sta.w AM_HOME,y
    inx
    inx
    jmp AmFetch

; Every tick of a steered leap: .325 px faster forward or .09 back, up to 4.
; The CPU goes after the rival.  Y = fighter, kept.
AmSteer:
    .ACCU 16
    .INDEX 16
    lda.w AM_HOME,y
    bpl ASR_out
    lda FP+F_Y,y
    beq ASR_out
    tya
    bne +
    lda cpu1
    bra ++
+   lda cpu2
++  and #$00FF.w
    beq ASR_pad
    tya
    eor #FP2OFS.w
    tax
    lda FP+F_X,x
    sec
    sbc FP+F_X,y
    ror a                                 ; bit 15 = the rival is to the right
    eor FP+F_FACING,y
    bmi ASR_fwd
    bra ASR_back
ASR_pad:
    lda FP+F_FACING,y
    bmi +
    lda FP+F_JOY,y
    bit #JOY_RT.w
    bne ASR_fwd
    bit #JOY_LF.w
    bne ASR_back
ASR_out:
    rts
+   lda FP+F_JOY,y
    bit #JOY_LF.w
    bne ASR_fwd
    bit #JOY_RT.w
    beq ASR_out
ASR_back:
    lda #1024.w
    jsr AmScale
    sta.w AP_T1
    lda FP+F_VX,y
    jsr AmFace
    clc
    adc.w AP_T1
    bmi ASR_out
    lda #-23.w
    bra ASR_add
ASR_fwd:
    lda #1024.w
    jsr AmScale
    sta.w AP_T1
    lda FP+F_VX,y
    jsr AmFace
    sec
    sbc.w AP_T1
    bpl ASR_out
    lda #83.w
ASR_add:
    jsr AmScale
    jsr AmFace
    clc
    adc FP+F_VX,y
    sta FP+F_VX,y
    rts

; HitOne, before the guard check: vofs is in a counter stance and the posture
; of aofs is one it catches.  Carry = caught, nobody is hurt.
ArcRevFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    ldy vofs
    lda.w AM_RMASK,y
    beq ARV_no
    bmi ARV_no
    ldx aofs
    lda FP+F_Y,x
    beq +
    lda #4.w                              ; in the air
    bra ARV_have
+   lda FP+F_STATE,x
    and #$00FF.w
    cmp #48.w
    bcc +
    cmp #67.w
    beq ARV_stand
    lda #16.w                             ; a special
    bra ARV_have
+   cmp #(S_CPUNCH+3).w
    bne +
    lda #8.w                              ; the sweep
    bra ARV_have
+   cmp #S_CPUNCH.w
    bcc ARV_stand
    cmp #(S_CPUNCH+3).w
    bcs ARV_stand
    lda #2.w                              ; crouching
    bra ARV_have
ARV_stand:
    lda #1.w
ARV_have:
    and.w AM_RMASK,y
    bne +
ARV_no:
    clc
    rtl
+   lda #$8000.w                          ; its next tick takes the new script
    sta.w AM_RMASK,y
    lda FP+F_Y,x                          ; caught in the air: no landing before
    beq +                                 ;   the answer connects
    lda #0.w
    sta FP+F_VY,x
    lda FP+F_Y,x
    cmp #$0C00.w
    bcs +
    lda #$0C00.w
    sta FP+F_Y,x
+
    sep #$20
    .ACCU 8
    lda #1.b
    sta FP+F_HITDONE,x
    lda #12.b                             ; both freeze
    sta pausecnt
    lda #0.b
    sta FP+F_HITDONE,y
    sta movehits,y
    sta lastsid,y
    lda #SFX_GUARD.b
    jsl MkCombat_SfxPlay
    rep #$30
    .ACCU 16
    ldx vofs
    lda FP+F_X,x
    xba
    and #$00FF.w
    sta scr0
    lda #(GROUND_Y-28).w
    sta scr1
    lda #1.w
    jsl MkCombat_SparkSpawnAt
    rep #$30
    sec
    rtl
.ENDS

; Guard cancel asked for?  X = fighter.  A = 94/95 roll, 67 blow, 0 = none.
; Only while the guarded blow still stuns: a guard held for nothing rolls for
; free.  One button may be held already when the other goes down.
.SECTION "GCancelAsk" BANK 117 SLOT 0 FREE
GCancelAskFar:
    .ACCU 16
    .INDEX 16
    lda FP+F_HTIMER,x
    beq GCA_no
    lda FP+F_JOYPR,x
    bit #JOY_L.w
    bne GCA_roll
    bit #JOY_R.w
    bne GCA_blow
    and #(JOY_Y|JOY_B).w
    beq +
    lda FP+F_JOY,x
    and #(JOY_Y|JOY_B).w
    cmp #(JOY_Y|JOY_B).w
    beq GCA_roll
+   lda FP+F_JOYPR,x
    and #(JOY_X|JOY_A).w
    beq GCA_no
    lda FP+F_JOY,x
    and #(JOY_X|JOY_A).w
    cmp #(JOY_X|JOY_A).w
    beq GCA_blow
GCA_no:
    lda #0.w
    rtl
GCA_blow:
    lda #67.w
    rtl
GCA_roll:
    lda FP+F_FACING,x
    bmi +
    lda FP+F_JOY,x
    and #JOY_LF.w
    bra ++
+   lda FP+F_JOY,x
    and #JOY_RT.w
++  bne +
    lda #95.w
    rtl
+   lda #94.w
    rtl
.ENDS
