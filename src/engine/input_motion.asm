; ---------------------------------------------------------------------------
; Command input: motions, press buffer and rule choice.
;
; Every motion of the character is followed on its own, one step at each
; change of direction, as in the KOF '98 Kyo/Iori port this was modelled on.
; A press is kept for a few ticks and looks for a motion that has just been
; completed.  Nothing is reconstructed from the input ring, so an old
; direction cannot finish a move by accident and a full ring cannot lose one.
;
;   * A step must follow the previous one within STEP ticks (stored per
;     motion).  The first direction counts until it is let go.
;   * Directions compare exactly.  The generator already leaves out the
;     diagonals a player may skip.  Charge moves also take a diagonal.
;   * The button counts up to MOTION_LIFE ticks after the last direction, and
;     a press waits PRESS_LIFE ticks (PRESS_CANCEL while cancelling a hit).
;   * Pressing on a direction that breaks the motion (QCF, back + C) gives
;     the normal.  Long motions survive it, for the super that follows.
;   * The motion completed last wins; of those ending together, a super that
;     can be paid.
;   * All of it runs on CB_CLK, which stops during hitstop.
;
; Records (tools/build_fight.py): the word before MotTab points at the motion
; list -- count, then 10 bytes each: length, step, flags, 7 directions.  A
; MotTab entry points at one of
;   $80|motion (+$20 = shortcut), buttons, last direction
;   $C0|direction, buttons                      (no motion)
;   count,window,(direction,buttons)...         (ring matcher, cmd_match.asm:
;                                                run, backdash and mashing)
; ---------------------------------------------------------------------------
.DEFINE IM_SLOTS     16
.DEFINE IM_IDX       $5A20              ; per motion: steps done; bit7 = a
                                        ;   press came between two steps
.DEFINE IM_TIM       $5A30              ; tick of the last step
.DEFINE IM_DONE      $5A40              ; tick of the last completion
; (P2 at +$40, like every per-side byte below)
.DEFINE IB_BTN       $5AA0              ; buttons waiting for a move
.DEFINE IB_T         $5AA1              ; input clock at the press
.DEFINE IB_DIR       $5AA2              ; direction held at the press
.DEFINE IB_LOCK      $5AA3              ; pressed with another button stuck
.DEFINE IB_AGE       $5AA4              ; frames since the press (hitstop too)
.DEFINE IB_NT        $5AA5              ; input clock when the pad went neutral
.DEFINE IB_CHD       $5AA6              ; ticks down has been held
.DEFINE IB_CHB       $5AA7              ; ticks back has been held
.DEFINE IB_CLK       $5AA8              ; input clock of the previous call
.DEFINE IB_RR        $5AA9              ; motion whose old stamps are next
.DEFINE IB_CUR       $5AAA              ; current direction
.DEFINE IB_DEAD      $5AAB              ; the press fits no rule: 1 anywhere,
                                        ;   2 in a cancel (no use in retrying)
.DEFINE IB_HELD      $5AAC              ; word: pad bits of a normal held back
                                        ;   while the second button may come

.DEFINE IS_PREV      $5AB0              ; direction just left
.DEFINE IS_CHG       $5AB1              ; charged directions just released
.DEFINE IS_N         $5AB2
.DEFINE IS_LEN       $5AB3
.DEFINE IS_STEP      $5AB4
.DEFINE IS_FLG       $5AB5
.DEFINE IS_I         $5AB6
.DEFINE IS_BTN       $5AB7              ; buttons this scan may use
.DEFINE IS_PD        $5AB8              ; ... their direction
.DEFINE IS_PT        $5AB9              ; ... and tick
.DEFINE IS_KIND      $5ABA              ; first byte of the rule's record
.DEFINE IS_AGE       $5ABB
.DEFINE IS_SID       $5ABC
.DEFINE IS_PART      $5ABD              ; only one button of a two-button rule
.DEFINE IS_WAIT      $5ABE              ; such a rule is worth a short wait
.DEFINE IS_PAY       $5ABF              ; 0 free, 1 meter, 2 quick MAX (3000),
                                        ;   3 cancel roll (1000)
.DEFINE IS_BEST      $5AF0              ; 0 none, else 1
.DEFINE IS_BAGE      $5AF1
.DEFINE IS_BSID      $5AF2
.DEFINE IS_BKIND     $5AF3
.DEFINE IS_BPAY      $5AF4
.DEFINE IS_BSCAN     $5AF5
.DEFINE IS_BREL      $5AF6
.DEFINE IS_BTS       $5AF7
.DEFINE IS_RING      $5AF8              ; set by CmdTryGo: the ring moved
.DEFINE IS_NDIR      $5AF9
.DEFINE IS_LAST      $5AFA
.DEFINE IS_LIVE      $5AFB              ; some rule fits the press

.DEFINE MF_CHARGE    $80                ; first direction is held 40 ticks
.DEFINE MF_NOKEEP    $40                ; first direction must be a tap
.DEFINE MF_KEEPN     $20                ; ... or may be let go into neutral
.DEFINE MF_LONG      $10                ; a press may come between two steps

.DEFINE CHARGE_TICKS 40
.DEFINE PRESS_STEP   12                 ; extra ticks for a step after a press
.DEFINE MOTION_LIFE  14
.DEFINE NEUTRAL_GRACE 8                 ; exclusive
.DEFINE EARLY_PRESS  2                  ; button up to 2 ticks before the end
.DEFINE PRESS_LIFE   8
.DEFINE PRESS_CANCEL 16
.DEFINE PAIR_TICKS   2                  ; two buttons this close are one press
.DEFINE STALE        100

; Bank 117 is never given to the character tables (_fixed_rom in
; tools/build_fight.py); ArcadePhysics starts at $9000.
.BASE $00
.BANK 117 SLOT 0
.ORGA $E000
.SECTION "InputMotion" FORCE

; Per-frame input of one fighter, from PushHist.  X = fofs, ct_dir = the
; facing-relative direction, ct_tmp = button tokens pressed this frame.
; Returns A8, X = fofs; keeps ct_dir and ct_tmp.
InputTickFar:
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    ldx fofs
    bne ITK_side2
    lda cpu1
    bra ITK_side
ITK_side2:
    lda cpu2
ITK_side:
    beq +
    rtl                                 ; the CPU picks its moves directly
+   lda.w IB_AGE,x
    inc a
    beq +
    sta.w IB_AGE,x
+   stz.w IS_CHG
    lda.w CB_CLK
    cmp.w IB_CLK,x
    beq ITK_charge                       ; hitstop: nothing gets older
    sta.w IB_CLK,x
    jsr IM_Age
    lda ct_dir
    bit #2.b
    beq +
    lda.w IB_CHD,x
    inc a
    beq +
    sta.w IB_CHD,x
+   lda ct_dir
    bit #8.b
    beq ITK_charge
    lda.w IB_CHB,x
    inc a
    beq ITK_charge
    sta.w IB_CHB,x
ITK_charge:
    lda ct_dir
    bit #2.b
    bne +
    lda.w IB_CHD,x
    stz.w IB_CHD,x
    cmp #CHARGE_TICKS.b
    bcc +
    lda #2.b
    tsb.w IS_CHG
+   lda ct_dir
    bit #8.b
    bne +
    lda.w IB_CHB,x
    stz.w IB_CHB,x
    cmp #CHARGE_TICKS.b
    bcc +
    lda #8.b
    tsb.w IS_CHG
+   lda.w IB_CUR,x
    cmp ct_dir
    beq ITK_press
    sta.w IS_PREV
    lda ct_dir
    sta.w IB_CUR,x
    bne +
    lda.w CB_CLK
    sta.w IB_NT,x
+   jsr IM_Feed
ITK_press:
    ldx fofs
    lda ct_tmp
    and #$DF.b                          ; $20 only says that R is down
    beq ITK_out
    lda.w IB_BTN,x
    beq ITK_new
    lda.w IB_AGE,x
    cmp #(PAIR_TICKS+1).b
    bcs ITK_new
    lda.w IB_BTN,x                      ; the other half of a two-button press
    ora ct_tmp
    sta.w IB_BTN,x
    lda ct_dir
    sta.w IB_DIR,x
    stz.w IB_DEAD,x
    bra ITK_out
ITK_new:
    lda ct_tmp
    sta.w IB_BTN,x
    lda ct_dir
    sta.w IB_DIR,x
    lda.w CB_CLK
    sta.w IB_T,x
    stz.w IB_AGE,x
    stz.w IB_DEAD,x
    stz.w IB_LOCK,x
    lda.w CB_HOLD,x
    cmp #HOLD_LOCK.b
    bcc +
    inc.w IB_LOCK,x
+   jsr IM_Extend
ITK_out:
    ldx fofs
    rtl

; Once per tick: drop a press nobody used and pull stamps that are long past
; back to STALE ticks, so the 8-bit clock never makes them look new.
IM_Age:
    .ACCU 8
    .INDEX 16
    lda.w IB_BTN,x
    beq +
    lda.w CB_CLK
    sec
    sbc.w IB_T,x
    cmp #PRESS_CANCEL.b
    bcc +
    stz.w IB_BTN,x
+   lda.w CB_CLK
    sec
    sbc.w IB_NT,x
    cmp #STALE.b
    bcc +
    lda.w CB_CLK
    sbc #STALE.b                        ; (carry is set)
    sta.w IB_NT,x
+   lda.w IB_RR,x
    inc a
    and #(IM_SLOTS-1).b
    sta.w IB_RR,x
    jsr IM_SlotX
    lda.w CB_CLK
    sec
    sbc.w IM_DONE,x
    cmp #STALE.b
    bcc +
    lda.w CB_CLK
    sbc #STALE.b
    sta.w IM_DONE,x
+   lda.w CB_CLK
    sec
    sbc.w IM_TIM,x
    cmp #STALE.b
    bcc +
    lda.w CB_CLK
    sbc #STALE.b
    sta.w IM_TIM,x
+   ldx fofs
    rts

; A(8) = motion number -> X = fofs + number.
IM_SlotX:
    rep #$20
    .ACCU 16
    and #$000F.w
    clc
    adc fofs
    tax
    sep #$20
    .ACCU 8
    rts

; sptr -> first motion of this fighter, IS_N = how many, X = fofs.  Z set
; when there are none (or while the fighter is animated by the opponent).
IM_List:
    ldx fofs
    lda FP+F_GRAB,x
    and #2.b
    beq +
    stz.w IS_N
    lda.w IS_N
    rts
+   ldx #sptr
    ldy #CH_MOTTAB.w
    jsl MkCombat_CharPtr
    rep #$30
    .ACCU 16
    .INDEX 16
    lda sptr
    dec a
    dec a
    sta sptr
    lda [sptr]
    sta sptr
    ldx fofs
    sep #$20
    .ACCU 8
    lda [sptr]
    sta.w IS_N
    rep #$20
    .ACCU 16
    inc sptr
    sep #$20
    .ACCU 8
    lda.w IS_N
    rts

; IS_LEN/IS_STEP/IS_FLG/IS_I of the motion at sptr, X = its slot.
; Carry set = the step in progress has run out.
IM_Load:
    ldy #1.w
    lda [sptr]
    sta.w IS_LEN
    lda [sptr],y
    sta.w IS_STEP
    iny
    lda [sptr],y
    sta.w IS_FLG
    lda.w IM_IDX,x
    bpl +
    lda.w IS_STEP
    clc
    adc #PRESS_STEP.b
    sta.w IS_STEP
    lda.w IM_IDX,x
    and #$7F.b
+   sta.w IS_I
    lda.w CB_CLK
    sec
    sbc.w IM_TIM,x
    cmp.w IS_STEP
    bne +
    clc                                 ; the last tick still counts
+   rts

; Next motion.
IM_Step:
    rep #$20
    .ACCU 16
    lda sptr
    clc
    adc #10.w
    sta sptr
    sep #$20
    .ACCU 8
    inx
    dec.w IS_N
    rts

; The pad moved from IS_PREV to ct_dir: advance every motion.
IM_Feed:
    jsr IM_List
    bne IF_loop
    rts
IF_loop:
    jsr IM_Load
    bcc +
    stz.w IS_I                          ; too slow: start over
    stz.w IM_IDX,x
+   lda.w IS_I
    cmp #2.b
    bcs IF_live
    ; The first direction counts until it is let go, so leaving it now starts
    ; the motion however long it was held.
    lda.w IS_FLG
    bmi IF_charge
    bit #MF_NOKEEP.b
    bne IF_live
    ldy #3.w
    lda [sptr],y
    cmp.w IS_PREV
    bne IF_live
    lda ct_dir
    bne +
    lda.w IS_FLG
    and #MF_KEEPN.b
    beq IF_live
+   lda #1.b
    sta.w IS_I
    lda.w CB_CLK
    sta.w IM_TIM,x
    bra IF_live
IF_charge:
    ldy #3.w
    lda [sptr],y
    and.w IS_CHG
    beq IF_live                         ; not now: maybe on an earlier tick
    lda #1.b
    sta.w IS_I
    lda.w CB_CLK
    sta.w IM_TIM,x
IF_live:
    rep #$20
    .ACCU 16
    lda.w IS_I
    and #$00FF.w
    inc a
    inc a
    inc a
    tay                                 ; -> the direction it waits for
    sep #$20
    .ACCU 8
    lda.w IS_FLG
    bpl IF_exact
    lda [sptr],y                        ; charge moves: a diagonal contains
    and ct_dir                          ;   its two cardinals
    cmp [sptr],y
    bne +
    cmp #4.b                            ; ... but down-forward is a crouching
    bne IF_match                        ;   guard let go, not forward
    lda ct_dir
    and #2.b
    beq IF_match
+    dey
    lda [sptr],y
    and ct_dir
    cmp [sptr],y
    beq IF_again
    jmp IF_store
IF_exact:
    lda [sptr],y
    cmp ct_dir
    beq IF_match
    lda.w IS_I
    beq IF_store
    dey
    lda [sptr],y
    cmp ct_dir
    beq IF_again                        ; back on the last step: go on from it
    ldy #3.w
    lda [sptr],y
    cmp ct_dir
    bne IF_store                        ; in between: ignored
    lda.w IS_I                          ; the first direction again.  In the
    cmp #3.b                            ;   middle of a double motion it may
    bcc +                               ;   be one step back; else start over
    rep #$20
    .ACCU 16
    and #$00FF.w
    inc a
    tay
    sep #$20
    .ACCU 8
    lda [sptr],y
    cmp ct_dir
    bne +
    dec.w IS_I
    bra IF_time
+   lda #1.b
    sta.w IS_I
    bra IF_time
IF_again:
    lda.w IS_I
    beq IF_store
IF_time:
    lda.w CB_CLK
    sta.w IM_TIM,x
    lda.w IS_I
    sta.w IM_IDX,x
    bra IF_next
IF_match:
    lda.w IS_FLG
    bpl +
    lda.w IS_I                          ; a charge only starts by letting go
    beq IF_store
+   inc.w IS_I
    lda.w IS_I
    cmp.w IS_LEN
    bcc IF_time
    lda.w CB_CLK
    sta.w IM_DONE,x
    phx                                 ; a waiting press may use it
    ldx fofs
    stz.w IB_DEAD,x
    plx
    stz.w IS_I
    lda.w IS_FLG
    bmi IF_time
    ldy #3.w                            ; the last direction may open the next
    lda [sptr],y
    cmp ct_dir
    bne IF_time
    inc.w IS_I
    bra IF_time
IF_store:
    lda.w IM_IDX,x                      ; keep the mark of a press in between
    and #$80.b
    ora.w IS_I
    sta.w IM_IDX,x
    lda.w IS_I
    bne IF_next
    stz.w IM_IDX,x
IF_next:
    jsr IM_Step
    beq +
    jmp IF_loop
+   rts

; A press between two steps: long motions wait longer for the next one, so a
; normal or a special fits between the halves of a super.
IM_Extend:
    jsr IM_List
    beq IE_out
IE_loop:
    jsr IM_Load
    bcs IE_next
    lda.w IS_FLG
    and #MF_LONG.b
    beq IE_next
    lda.w IS_I
    beq IE_next
    ora #$80.b
    sta.w IM_IDX,x
    lda.w CB_CLK
    sta.w IM_TIM,x
IE_next:
    jsr IM_Step
    bne IE_loop
IE_out:
    rts

; After a special (carry clear) short motions start over and the long ones go
; on: their first half may be the special's own motion.  After a super (carry
; set) everything is forgotten.
IM_Forget:
    php
    jsr IM_List
    beq IG_out
IG_loop:
    lda.w CB_CLK
    sec
    sbc #STALE.b
    sta.w IM_DONE,x
    lda 1,s
    lsr a                               ; carry = the caller's
    bcs IG_clear
    ldy #2.w
    lda [sptr],y
    and #MF_LONG.b
    bne IG_next
IG_clear:
    stz.w IM_IDX,x
IG_next:
    jsr IM_Step
    bne IG_loop
IG_out:
    ldx fofs
    stz.w IB_CHD,x                      ; a charge pays for one move
    stz.w IB_CHB,x
    plp
    rts

; X = fighter offset, any mode: no motion, no press.  Keeps P.
InputResetFar:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    phx
    phy
    lda.w CB_CLK
    sta.w IB_CLK,x
    sec
    sbc #STALE.b
    sta.w IB_NT,x
    stz.w IB_BTN,x
    stz.w IB_CUR,x
    stz.w IB_CHD,x
    stz.w IB_CHB,x
    stz.w IB_RR,x
    stz.w IB_HELD,x
    stz.w IB_HELD+1,x
    ldy #IM_SLOTS.w
-   stz.w IM_IDX,x
    sta.w IM_TIM,x
    sta.w IM_DONE,x
    inx
    dey
    bne -
    ply
    plx
    plp
    rtl

; EnterState, X = fofs, F_STATE = the new state: a normal has used the press
; that started it.  Keeps A, X, Y and P.
InputStateFar:
    php
    rep #$20
    .ACCU 16
    pha
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_PUNCH.w
    bcc +
    cmp #(S_ASKICK+1).w
    bcs +
    cmp #S_CDOWN.w                      ; ducking, rising and the jump squat
    bcc ISF_use                         ;   are no attacks: down + C (or the
    cmp #(S_JSTART+1).w                 ;   end of 2~8 + B) on one frame is
    bcc +                               ;   read there on the next tick
ISF_use:
    sep #$20
    .ACCU 8
    stz.w IB_BTN,x
    rep #$20
    .ACCU 16
+   pla
    plp
    rtl

; ---------------------------------------------------------------------------
; Choose the move of the waiting press.  boxp = CmdTab, lptr = MotTab, histp =
; the input ring, ct_dir/ct_post/ct_cancel/ct_super/CB_CMDN set by CmdTryGo.
; Carry set = A(8) = ct_tmp = target sid, already paid for and consumed.
; ---------------------------------------------------------------------------
CmdScanFar:
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    stz.w IS_BEST
    stz.w IS_WAIT
    stz.w IS_BTN
    stz.w IS_LIVE
    lda ct_dir
    sta.w IS_PD
    ldx fofs
    lda.w IB_BTN,x
    beq CS_nopress
    lda.w IB_DEAD,x
    beq +
    dec a
    beq CS_nopress
    lda ct_cancel
    bne CS_nopress
+   lda.w CB_CLK
    sec
    sbc.w IB_T,x
    cmp #PRESS_LIFE.b
    bcc CS_press
    cmp #PRESS_CANCEL.b
    bcs CS_nopress
    lda ct_cancel
    beq CS_nopress
CS_press:
    lda.w IB_BTN,x
    sta.w IS_BTN
    lda.w IB_T,x
    sta.w IS_PT
    lda.w IB_DIR,x
    sta.w IS_PD
    sta ct_dir                          ; held-direction gates look at the
    bra CS_start                        ;   moment of the press
CS_nopress:
    lda.w IS_RING
    bne CS_start
    clc
    rtl
CS_start:
    lda FP+F_TBANK,x
    sta sptr+2
    rep #$20
    .ACCU 16
    stz ct_row
CS_rule:
    ; Up to 71 rules: throw out those of other buttons as fast as possible.
    .ACCU 16
    ldy ct_row
    lda [boxp],y
    and #$00FF.w
    asl a
    cmp #($FF*2).w
    beq CS_last
    tay
    lda [lptr],y
    sta sptr
    lda [sptr]                          ; kind, buttons
    bit #$0080.w
    beq CS_isring
    and.w IS_BTN-1                      ; (its low byte is IS_I: masked next)
    and #$FF00.w
    bne CS_mine
CS_other:
    lda ct_row
    clc
    adc #7.w
    sta ct_row
    bra CS_rule
CS_last:
    jmp CS_end
CS_isring:
    lda.w IS_RING
    and #$00FF.w
    beq CS_other
    sep #$20
    .ACCU 8
    lda [sptr]
    sta.w IS_KIND
    jmp CS_ring
CS_mine:
    sep #$20
    .ACCU 8
    stz.w IS_PART
    lda [sptr]
    sta.w IS_KIND
    ldy #1.w
    lda [sptr],y
    and.w IS_BTN
    cmp [sptr],y
    beq CS_buttons
    lda.w IS_KIND                       ; half of a two-button move: worth a
    bit #$40.b                          ;   short wait for the other finger
    beq +
    jmp CS_next
+   ldx fofs
    lda.w IB_AGE,x
    cmp #PAIR_TICKS.b
    bcc +
    jmp CS_next
+   inc.w IS_PART
CS_buttons:
    lda.w IS_KIND
    bit #$40.b
    beq CS_motion
    ; No motion: a button, perhaps with a direction.
    and #$0F.b
    sta.w IS_LAST
    and.w IS_PD
    cmp.w IS_LAST
    beq +
    jmp CS_next
+   lda.w IS_BEST                       ; motions go before plain buttons
    beq +
    jmp CS_end
+   jsr CS_Sid
    ; Forward or back + button on the ground wants exactly that direction:
    ; 3+B is a crouching B, not 6+B.  In the air a diagonal will do.
    lda.w IS_PD
    and #3.b
    beq CS_exact
    lda.w IS_SID
    cmp #74.b                           ; the throws have their own masks
    beq CS_exact
    ldy ct_row
    iny
    lda [boxp],y                        ; the direction may be in either place
    ora.w IS_LAST
    beq CS_exact
    and #3.b
    bne CS_exact
    iny
    iny
    lda [boxp],y                        ; posture
    and #3.b
    beq CS_exact
    jmp CS_next
CS_exact:
    lda ct_cancel                       ; a command normal does not cancel
    cmp #1.b                            ;   into another one
    bne +
    lda.w CB_CMDN
    beq +
    lda.w IS_SID
    cmp #69.b
    beq +
    cmp #94.b
    beq +
    cmp #95.b
    beq +
    jmp CS_next
+   jsr CS_Gates
    bcs +
    jmp CS_next
+   stz.w IS_AGE
    jsr CS_SetBest
    jmp CS_end
CS_motion:
    and #$0F.b
    jsr IM_SlotX
    lda.w IS_PT                         ; ticks from the last direction to
    sec                                 ;   the button
    sbc.w IM_DONE,x
    cmp #(MOTION_LIFE+1).b
    bcc +
    cmp #(256-EARLY_PRESS).b
    bcs CS_early
    jmp CS_next
CS_early:
    stz.w IS_AGE                        ; the direction came right after it
    bra CS_dirok
+   sta.w IS_AGE
    ldy #2.w
    lda [sptr],y
    and.w IS_PD
    bne CS_dirok
    lda.w IS_PD
    beq +
    jmp CS_next                         ; moved away on purpose: a normal
+   ldx fofs
    lda.w IS_PT
    sec
    sbc.w IB_NT,x
    cmp #NEUTRAL_GRACE.b
    bcc CS_dirok
    jmp CS_next                         ; let go some time before the button
CS_dirok:
    jsr CS_Sid
    ldx fofs
    lda.w IB_LOCK,x                     ; a button held down blocks specials
    beq +                               ;   and supers, as in the arcade
    lda.w IS_SID
    cmp #S_SPECIAL.b
    bcc +
    jmp CS_next
+   jsr CS_Gates
    bcs +
    jmp CS_next
+   lda.w IS_PART
    beq +
    sta.w IS_WAIT
    jmp CS_next
+   lda.w IS_BEST
    beq CS_better
    lda.w IS_AGE
    cmp.w IS_BAGE
    beq +
    bcc CS_better                       ; completed later than the best so far
    jmp CS_next
+   lda.w IS_BPAY                       ; same tick: the first super that can
    beq +                               ;   be paid ...
    cmp #3.b
    bne CS_next
+   lda.w IS_PAY
    beq +
    cmp #3.b
    bne CS_better
+   lda.w IS_BKIND                      ; ... else a full motion before a
    and #$A0.b                          ;   shortcut, else the table order
    cmp #$A0.b
    bne CS_next
    lda.w IS_KIND
    and #$20.b
    bne CS_next
CS_better:
    jsr CS_SetBest
    bra CS_next
CS_ring:                                ; run, backdash and mashing still read
    jsl CmdMatchFar                     ;   the ring, when it has moved
    bcc CS_next
    jsr CS_Sid
    lda.w IS_LIVE
    pha
    jsr CS_Gates
    pla
    sta.w IS_LIVE
    bcc CS_next
    lda.w IS_BEST
    bne CS_next
    lda #$FF.b
    sta.w IS_AGE
    jsr CS_SetBest
CS_next:
    rep #$20
    .ACCU 16
    lda ct_row
    clc
    adc #7.w
    sta ct_row
    jmp CS_rule

CS_end:
    sep #$20
    .ACCU 8
    lda.w IS_LIVE
    bne +
    ldx fofs                            ; nothing to wait for with this press
    lda ct_cancel
    beq ++
    lda #1.b
++  inc a
    sta.w IB_DEAD,x
+   lda.w IS_WAIT
    beq CS_nowait
    rep #$20                            ; the other button may still come: no
    .ACCU 16                            ;   move and no normal yet
    ldx fofs
    lda FP+F_JOYPR,x
    and #(JOY_B|JOY_Y|JOY_A|JOY_X).w
    beq CS_none
    sta.w IB_HELD,x
    eor FP+F_JOYPR,x
    sta FP+F_JOYPR,x
CS_none:
    sep #$20
    .ACCU 8
    clc
    rtl
CS_nowait:
    ldx fofs
    rep #$20
    .ACCU 16
    lda.w IB_HELD,x
    stz.w IB_HELD,x
    tay
    sep #$20
    .ACCU 8
    lda.w IS_BEST
    bne CS_take
    ; The other button never came and there is no one-button version: the
    ; normal that was held back comes out now.
    cpy #0.w
    beq CS_none
    lda.w IS_BTN
    beq CS_none
    lda.w IB_AGE,x
    cmp #(PAIR_TICKS+1).b
    bcs CS_none
    rep #$20
    .ACCU 16
    tya
    ora FP+F_JOYPR,x
    sta FP+F_JOYPR,x
    bra CS_none
CS_take:
    .ACCU 8
    ; --- pay ------------------------------------------------------------
    ldx fofs
    lda.w IS_BPAY
    cmp #2.b
    bcc CS_paid                         ; EnterState charges the usual cost
    rep #$20
    .ACCU 16
    bne +
    lda FP+F_POWER,x
    sec
    sbc #3000.w
    bra ++
+   lda FP+F_POWER,x
    sec
    sbc #1000.w
++  sta FP+F_POWER,x
    sep #$20
    .ACCU 8
CS_paid:
    ; --- consume --------------------------------------------------------
    lda.w IS_BKIND
    bmi CS_usepress
    lda.w IS_BTS
    sta FP+F_LASTCT,x
    lda.w IS_BSCAN                      ; ring move: flag the entries it used
    jsr CS_Spend
    lda.w IS_BREL
    bpl +
    and #$0F.b
    jsr CS_Spend
+   lda.w IS_BSID
    cmp #45.b                           ; a run does not eat a waiting button
    beq CS_done
    cmp #46.b
    beq CS_done
    ldx fofs
    stz.w IB_BTN,x
    bra CS_done
CS_usepress:
    lda.w IS_PT
    sta FP+F_LASTCT,x
    stz.w IB_BTN,x
    jsr CS_SpendRecent
    lda.w IS_BKIND
    bit #$40.b
    bne CS_done                         ; no motion used: they all go on
    lda.w IS_BPAY
    cmp #1.b                            ; carry = it was a super
    jsr IM_Forget
CS_done:
    lda.w IS_BSID
    sta ct_tmp
    sec
    rtl

; Flag ring slot A(8) as spent.
CS_Spend:
    .ACCU 8
    jsr CS_RingY
    lda [histp],y
    ora #$80.b
    sta [histp],y
    rts

; A(8) = ring slot -> Y = its offset.
CS_RingY:
    sta.w IS_LAST
    asl a
    clc
    adc.w IS_LAST
    rep #$20
    .ACCU 16
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    rts

; Flag every recent ring press as spent, so mashing does not count it again.
CS_SpendRecent:
    ldy #45.w
-   iny
    lda [histp],y
    beq +
    iny
    lda.w CB_CLK
    sec
    sbc [histp],y
    dey
    cmp #MASK_AGE.b
    bcs +
    dey
    lda [histp],y
    ora #$80.b
    sta [histp],y
    iny
+   dey
    dey
    dey
    dey
    bpl -
    rts

CS_Sid:                                 ; IS_SID = the rule's target
    rep #$20
    .ACCU 16
    lda ct_row
    clc
    adc #6.w
    tay
    sep #$20
    .ACCU 8
    lda [boxp],y
    sta.w IS_SID
    rts

CS_SetBest:
    lda #1.b
    sta.w IS_BEST
    lda.w IS_AGE
    sta.w IS_BAGE
    lda.w IS_SID
    sta.w IS_BSID
    lda.w IS_KIND
    sta.w IS_BKIND
    lda.w IS_PAY
    sta.w IS_BPAY
    lda ct_scan
    sta.w IS_BSCAN
    lda ct_rel
    sta.w IS_BREL
    lda ct_ts0
    sta.w IS_BTS
    rts

; Every condition of the rule at ct_row besides the input itself: held and
; forbidden directions, posture, distance and victim, cancel routes, meter.
; Carry set = it may come out; IS_PAY = what it costs.  A8.
CS_Gates:
    stz.w IS_PAY
    lda.w IS_SID                        ; 128 on: a follow-up of a running move
    bpl +                               ;   (arc_script.asm), no state at all
    lda ct_cancel
    cmp #2.b
    beq +
    jmp CG2_no
+
    ldy ct_row
    iny
    lda [boxp],y                        ; required held directions
    and ct_dir
    cmp [boxp],y
    beq +
    jmp CG2_no
+   iny
    lda [boxp],y                        ; forbidden ones
    and ct_dir
    beq +
    jmp CG2_no
+   lda ct_cancel                       ; the press fits.  Meter, posture or
    beq +                               ;   distance may still change, but a
    lda.w IS_SID                        ;   cancel never gives a normal
    cmp #S_SPECIAL.b
    bcc ++
+   inc.w IS_LIVE
++  iny
    lda [boxp],y                        ; posture mask
    and ct_post
    bne +
    jsl CmdRiseOkFar                    ; rising: stand-only specials pass
    bcs +
    jmp CG2_no
+   ldy ct_row                          ; posture bit7: one shot on the screen
    iny
    iny
    iny
    lda [boxp],y
    bpl +
    jsl ProjBusyFar
    bcc +
    jmp CG2_no
+   rep #$20
    .ACCU 16
    lda ct_row
    clc
    adc #4.w
    tay
    sep #$20
    .ACCU 8
    ; Proximity byte: bit7 = throwable victim, bit6 = a command throw that
    ; may catch ordinary hitstun.
    lda [boxp],y
    bne +
    jmp CG2_nstate
+   sta ct_off
    rep #$20
    .ACCU 16
    lda fofs
    eor #FP2OFS.w
    tax
    sep #$20
    .ACCU 8
    lda ct_off
    bpl CG2_dist
    lda FP+F_GRAB,x
    beq +
    jmp CG2_no
+   lda FP+F_STATE,x
    cmp #S_HIT.b
    bne +
    lda ct_off
    and #$40.b                          ; only command throws, never sid 74
    bne +
    jmp CG2_no
+   lda FP+F_STATE,x
    cmp #S_DOWN.b
    beq CG2_far
    cmp #S_GETUP.b
    beq CG2_far
    cmp #S_GHIT.b
    beq CG2_far
    cmp #S_VSHAKE.b
    bcc +
    cmp #(S_VTHROW+1).b
    bcc CG2_far
+   dey
    lda [boxp],y                        ; an air throw wants it off the floor
    cmp #4.b
    beq +
    lda FP+F_Y,x
    ora FP+F_Y+1,x
    beq CG2_dist
    bra CG2_far
+   rep #$20                            ; both up, 32 px at least, and level
    .ACCU 16
    lda FP+F_Y,x
    beq CG2_flo
    phx
    ldx fofs
    sec
    sbc FP+F_Y,x
    bpl +
    eor #$FFFF.w
    inc a
+   cmp #(40<<8).w
    bcs +
    lda #$1FFF.w
    cmp FP+F_Y,x                        ; carry set: too low
+   plx
    bcs CG2_flo
    sep #$20
    .ACCU 8
    bra CG2_dist
CG2_flo:
    sep #$20
    .ACCU 8
CG2_far:
    jmp CG2_no
CG2_dist:
    rep #$20                            ; |victim.x - attacker.x| in pixels
    .ACCU 16
    lda FP+F_X,x
    ldx fofs
    sec
    sbc FP+F_X,x
    bpl +
    eor #$FFFF.w
    inc a
+   xba
    and #$00FF.w
    sta scr0
    lda ct_off                          ; bit6 is a distance bit unless the
    bit #$0080.w                        ;   row wants a throwable victim
    beq +
    and #$003F.w
    bra ++
+   and #$007F.w
++  jsl FscPxXFar
    rep #$20
    .ACCU 16
    cmp scr0
    sep #$20
    .ACCU 8
    bcs CG2_nstate
    jmp CG2_no
CG2_nstate:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda ct_row
    clc
    adc #5.w
    tay
    ldx fofs
    sep #$20
    .ACCU 8
    lda [boxp],y                        ; state it may not start from
    beq CG2_route
    cmp FP+F_STATE,x
    bne CG2_route
    jmp CG2_no
CG2_route:
    lda ct_cancel
    bne +
    jmp CG2_meter
+   cmp #2.b
    bne CG2_cancel
    lda.w IS_SID                        ; chain scan: only its two targets
    cmp.l CHAIN_LO
    beq CG2_meter
    cmp.l CHAIN_HI
    beq CG2_meter
    jmp CG2_no
CG2_cancel:
    ; A connected move cancels into specials (48-66), supers (85-89) and the
    ; ones that did not fit those slots (98 on), or into a paid roll.
    lda.w IS_SID
    cmp #69.b
    beq CG2_roll
    cmp #94.b
    beq CG2_roll
    cmp #95.b
    beq CG2_roll
    cmp #S_SPECIAL.b
    bcc CG2_no
    cmp #67.b
    bcc CG2_meter
    cmp #S_SUPPER.b
    bcc CG2_no
    cmp #90.b
    bcc CG2_meter
    cmp #98.b
    bcs CG2_meter
    bra CG2_no
CG2_roll:
    lda ct_super
    bne CG2_no
    rep #$20
    .ACCU 16
    lda FP+F_POWER,x
    cmp #1000.w
    sep #$20
    .ACCU 8
    bcc CG2_no
    lda #3.b
    sta.w IS_PAY
CG2_yes:
    sec
    rts
CG2_no:
    clc
    rts
CG2_meter:
    ; 85-89: the descriptor's MAX mask says which are MAX supers.
    stz ct_win
    lda.w IS_SID
    bmi CG2_yes                         ; follow-ups pay in arc_script.asm
    cmp #85.b
    bcc CG2_cost
    cmp #90.b
    bcs CG2_cost
    sec
    sbc #85.b
    tay                                 ; (high byte: cleared just below)
    rep #$20
    .ACCU 16
    tya
    and #$00FF.w
    tay
    sep #$20
    .ACCU 8
    lda #1.b
    cpy #0.w
    beq +
-   asl a
    dey
    bne -
+   sta ct_off
    ldx #sptr
    ldy #CH_MAXMASK.w
    jsl MkCombat_CharPtr
    sep #$20
    .ACCU 8
    ldy #CH_MAXMASK.w
    lda [cptr],y                        ; a byte of the descriptor itself
    and ct_off
    beq CG2_cost
    inc ct_win
    ldx fofs
    lda FP+F_MAX,x
    bne CG2_cost                        ; MAX mode: the base cost
    rep #$20
    .ACCU 16
    lda FP+F_POWER,x
    cmp #3000.w                         ; quick MAX super: three stocks
    sep #$20
    .ACCU 8
    bcc CG2_no
    lda #2.b
    sta.w IS_PAY
    bra CG2_yes
CG2_cost:
    ldx #sptr
    ldy #CH_POWTAB.w
    jsl MkCombat_CharPtr
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx fofs
    lda.w IS_SID
    and #$00FF.w
    asl a
    tay
    lda [sptr],y                        ; signed meter change
    bmi CG2_spend
    sep #$20
    .ACCU 8
    lda ct_super                        ; a free move is not a super
    bne CG2_no
    sec
    rts
CG2_spend:
    .ACCU 16
    eor #$FFFF.w
    inc a
    sta scr0
    lda FP+F_POWER,x
    cmp scr0
    bcs CG2_paid
    lda FP+F_MAX,x                      ; MAX mode: an SDM outside 85-89 goes
    and #$00FF.w                        ;   off on a single stock as well
    beq +
    lda FP+F_POWER,x
    cmp #1000.w
    bcs CG2_paid
+   sep #$20                            ; critical health: a plain DM is free
    .ACCU 8                             ;   (an SDM too, in MAX mode)
    lda scr0+1
    cmp #(1000>>8).b
    bcc CG2_poor
    cmp #(3000>>8).b
    bcs +
    lda ct_win
    beq ++
+   lda FP+F_MAX,x
    beq CG2_poor
++  lda FP+F_HP,x
    cmp #HP_CRIT.b
    bcc CG2_paid
CG2_poor:
    clc
    rts
CG2_paid:
    sep #$20
    .ACCU 8
    lda #1.b
    sta.w IS_PAY
    sec
    rts
.ENDS
.BASE $C0
.BANK 44 SLOT 0
