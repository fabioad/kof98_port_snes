; Incremental MSU voice loader. Kept outside the full Fight bank.
; $C300 no longer works: FightData (bank 126, $8000) grew to 17,172 bytes and
; now ends at $C314.  $DA60 no longer works either: the arcade-voice layer
; grew MsuIntroVideo ($D300) past $DA60.  The replacement must stay in
; the $8000-$FFFF half: on ExHiROM the low half of the high banks is a WRAM
; mirror, so code placed at $4000 never executes (the boot died right after
; gamestate 9).  $F500 is the free tail shared by every profile (TINY's
; TinyHelpers end at $F4BE), well clear of the intro player and SuperFx.
.BASE $C0
.BANK 126 SLOT 0
.ORGA $F500
.SECTION "VoiceQueueCode" FORCE

VoiceQueueAddFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w VQ_TAIL
    sta scr6
    clc
    adc #4.w
    and #$003F.w
    cmp.w VQ_HEAD
    beq VQAF_full
    ldy scr6
    lda scr4
    sta.w VQ_DATA,y
    lda scr5
    sta.w VQ_DATA+2,y
    tya
    clc
    adc #4.w
    and #$003F.w
    sta.w VQ_TAIL
    sec
    rtl
VQAF_full:
    clc
    rtl

; Fight frames (gs 1) load voices in the idle tail of the previous frame
; (VoiceQueueSlackFar, MainLoop top) instead of here at the frame start,
; where a 512-byte MSU chunk + spcPlaySoundV landed on top of FightTick and
; pushed heavy frames past vblank.  This frame-start slot only runs when the
; idle tail had no room VQ_MISS_MAX frames in a row.
VoiceQueueTickFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda gamestate
    and #$00FF.w
    cmp #1.w
    bne VQTF_body
    lda.w VQ_SLACK
    beq +
    stz.w VQ_SLACK                      ; already ticked in the idle tail
    jmp VQTF_ret
+   inc.w VQ_MISS
    lda.w VQ_MISS
    cmp #VQ_MISS_MAX.w
    bcs +
    jmp VQTF_ret
+   stz.w VQ_MISS
VQTF_body:
    rep #$30
    .ACCU 16
    .INDEX 16
    lda.w MS_SEEK_STATE
    beq +
    jmp VQTF_ret                        ; a cold CHR seek owns the shared MSU port
+
    lda.l $00015A                       ; snesmod digi_active: a direct/streamed
    and #$00FF.w                        ;   voice is still on the wire.  Starting
    beq +                               ;   a second stream corrupts the SPC.
    jmp VQTF_ret
+   lda.w VQ_BUSY
    cmp #2.w
    bne VQTF_not_ready
    lda.l $7E46F8
    beq VQTF_go_play
    jmp VQTF_ret
VQTF_go_play:
    jmp VQTF_play
VQTF_not_ready:
    cmp #1.w
    bne VQTF_dequeue
    jmp VQTF_chunk
VQTF_dequeue:
    lda.w VQ_HEAD
    cmp.w VQ_TAIL
    bne +
    jmp VQTF_ret
+
    tay
    lda.w VQ_DATA,y
    sta.w VQ_PTRIDX
    lda.w VQ_DATA+2,y
    sta.w VQ_INDEX
    and #$00FF.w
    cmp #$00FF.w                       ; $FF = record cancelled by side
    bne VQTF_take
    tya
    clc
    adc #4.w
    and #$003F.w
    sta.w VQ_HEAD
    bra VQTF_dequeue
VQTF_take:
    lda.w VQ_INDEX
    xba
    and #$00FF.w                       ; high byte = owning side
    sta.w VQ_CUR_SIDE
    lda.w VQ_INDEX
    and #$00FF.w
    sta.w VQ_INDEX
    tya
    clc
    adc #4.w
    and #$003F.w
    sta.w VQ_HEAD
    ldx.w VQ_PTRIDX
    lda.l VoicePtrTab+5,x
    sta lptr
    sep #$20
    .ACCU 8
    lda.l VoicePtrTab+7,x
    sta lptr+2
    rep #$20
    .ACCU 16
    lda.w VQ_INDEX                      ; 5-byte record: .msu sector (24 bits),
    asl a                               ;   BRR blocks with bit 15 = 6 kHz
    asl a
    clc
    adc.w VQ_INDEX
    tay
    lda [lptr],y                        ; sector * 512 = file offset
    and #$007F.w
    xba
    asl a
    sta.w VQ_MSUOFS
    lda [lptr],y
    and #$0080.w
    cmp #$0080.w                        ; carry = bit 7 of the sector
    iny
    lda [lptr],y
    rol a
    sta.w VQ_MSUOFS+2
    iny
    iny
    ldx #$0802.w                        ; pitch 2 (4 kHz), channel record 8,15
    lda [lptr],y
    bpl +
    ldx #$0803.w                        ; pitch 3 (6 kHz)
+   and #$7FFF.w
    sta.w VQ_TABLE+3
    stx.w VQ_TABLE
    lda #$0F08.w
    sta.w VQ_TABLE+1
    lda.w VQ_TABLE+3
    sta scr6
    asl a
    asl a
    asl a
    clc
    adc scr6
    sta.w VQ_TOTAL
    lda.w VQ_TOTAL
    bne +
    jmp VQTF_ret                       ; empty sample: never underflow VQ_COUNT
+   cmp #VQ_CACHE1.w                    ; a corrupt/out-of-range voice record
    bcc +                               ;   must not overrun the 6 KiB cache
    jmp VQTF_ret
+   stz.w VQ_POS
    lda.w VQ_SLOT
    eor #1.w
    and #1.w
    sta.w VQ_SLOT
    lda #1.w
    sta.w VQ_BUSY
VQTF_chunk:
    ; The SD2SNES MSU cache is refilled from 512-byte sectors.  Read each
    ; voice chunk through the sector-aligned staging path used by CHR: an
    ; unaligned 512-byte read can cross the cache page and leave the CPU
    ; spinning on MSU_DATA (fighters and clock stop, music keeps playing).
    lda.w VQ_MSUOFS
    clc
    adc.w VQ_POS
    sta.l MRD_SRC
    lda.w VQ_MSUOFS+2
    adc #0.w
    sta.l MRD_SRC+2
    ; End each chunk on a 512-byte sector boundary (VOICE_CHUNK = 512): the
    ; first chunk is shortened by the in-sector offset, so every later chunk
    ; starts aligned and MsuReadAlignedFar no longer re-reads and discards
    ; up to 511 prefix bytes per frame.
    lda.l MRD_SRC
    and #$01FF.w
    eor #$FFFF.w
    sec
    adc #VOICE_CHUNK.w                  ; VOICE_CHUNK - in-sector offset
    sta scr6
    lda.w VQ_TOTAL
    sec
    sbc.w VQ_POS
    cmp scr6
    bcc +
    lda scr6
+   sta.w VQ_COUNT
    sta.l MRD_LEN
    lda.w VQ_POS
    ldx.w VQ_SLOT
    beq +
    clc
    adc #VQ_CACHE1.w
+   sta.l MRD_DST
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.l MRD_DST+2
    rep #$20
    .ACCU 16
    jsl MsuReadAlignedFar
    bcs +
    inc.w RT_MSUFAIL                    ; keep cursor: retry next frame
    jmp VQTF_ret
+   lda.w VQ_POS
    clc
    adc.w VQ_COUNT
    sta.w VQ_POS
    cmp.w VQ_TOTAL
    bcs +
    jmp VQTF_ret
+   lda #2.w
    sta.w VQ_BUSY
    lda.l $7E46F8
    beq VQTF_play
    jmp VQTF_ret
VQTF_play:
    lda.w VQ_SLOT
    beq +
    lda #VQ_CACHE1.w
    bra ++
+  lda #VQ_CACHE0.w
++ sta.w VQ_TABLE+5
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.w VQ_TABLE+7
    rep #$20
    .ACCU 16
    lda #VQ_TABLE.w
    sta.l $7E0050
    sep #$20
    .ACCU 8
    lda #$7E.b
    sta.l $7E0052
    rep #$20
    .ACCU 16
    phd
    pea 0
    pea 15
    lda #0
    tcd
    jsl spcPlaySoundV
    rep #$20
    .ACCU 16
    pla
    pla
    pld
    stz.w VQ_BUSY
VQTF_ret:
    rep #$20
    .ACCU 16
    rtl

; MainLoop top, before SprPrepBoth: run the fight voice tick now if the
; frame's logic finished early enough that the chunk copy plus the sprite
; prep still end before vblank.  Same MSU port order as the frame-start
; slot: the voice read invalidates the port and SprPrepBoth re-seeks after.
; In: D = ENGINE_DP, DBR = ENGINE_DB.  Preserves P and DBR (snesmod may
; leave DBR elsewhere; SprPrepBoth runs right after with .w refs).
VoiceQueueSlackFar:
    php
    phb
    sep #$20
    .ACCU 8
    lda gamestate
    cmp #1.b
    bne VQS_out
    lda.l $004212
    bmi VQS_out                         ; already in vblank
    lda.l $00213F                       ; reset the OPVCT read flip-flop
    lda.l $002137                       ; latch H/V
    lda.l $00213D                       ; V bits 0-7
    xba
    lda.l $00213D                       ; V bit 8
    and #1.b
    bne VQS_out
    xba
    cmp #VQ_SLACK_LINE.b
    bcs VQS_out
    rep #$20
    .ACCU 16
    lda #1.w
    sta.w VQ_SLACK
    stz.w VQ_MISS
    jsl VQTF_body
VQS_out:
    plb
    plp
    rtl

; Drop the shared ring but leave an in-flight sample alone.  StartFight uses
; this: when the next stage song loads, SpcFlushSafe pumps the current sample
; to completion before spcLoad rewrites SPC RAM, so the bout's last quote
; ends during the setup instead of starting later as a queued voice.
VoiceQueueDropFar:
    phb
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w MS_SEEK_STATE
    stz.w MS_PORT_VALID
    lda #$FFFF.w
    sta.w MV_SEEK+2
    stz.w VQ_HEAD
    stz.w VQ_TAIL
    stz.w VQ_BUSY
    stz.w VQ_POS
    stz.w VQ_COUNT
    stz.w VQ_TOTAL
    sep #$20
    .ACCU 8
    plb
    rtl

; Clear the queue and abort an in-flight stream without touching the module.
; Use before a screen that loads its own song: the following spcLoad (CMD_LOAD)
; key offs every voice, and skipping the abort would make SpcFlushSafe wait
; for the old sample to finish.  Never queue spcPlay here -- its asynchronous
; echo can race that direct load handshake (see StageMusic).
VoiceQueueClearFar:
    phb                                 ; these .w refs are WRAM: do not trust
    sep #$20                            ;   the caller's DBR (campaign paths
    .ACCU 8                             ;   can arrive with DBR=$00)
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w MS_SEEK_STATE
    stz.w MS_PORT_VALID
    lda #$FFFF.w
    sta.w MV_SEEK+2
    stz.w VQ_HEAD
    stz.w VQ_TAIL
    stz.w VQ_BUSY
    stz.w VQ_POS
    stz.w VQ_COUNT
    stz.w VQ_TOTAL
    lda.l $00015A                       ; digi_active
    and #$00FF.w
    beq VQC_out16
    sep #$20
    .ACCU 8
    lda #0
    sta.l $000158                       ; digi_remain
    sta.l $00015A                       ; digi_active
    plb
    rtl
VQC_out16:
    sep #$20
    .ACCU 8
    plb
    rtl

; Full reset for screens that keep the current module (YOU LOSE, mid-fight
; join): like VoiceQueueClearFar plus a module restart.  spcPlay's CMD_PLAY
; begins with Module_Stop (key-off all voices); without it the stream channel
; would keep reading its abandoned buffer.  The ticker runs in every gamestate
; and the ring lives in shared WRAM, so a quote queued during a bout would
; otherwise start on the select/title screen or in the next fight.
VoiceQueueResetFar:
    phb
    sep #$20
    .ACCU 8
    lda #ENGINE_DB.b
    pha
    plb
    rep #$30
    .ACCU 16
    .INDEX 16
    stz.w VQ_HEAD
    stz.w VQ_TAIL
    stz.w VQ_BUSY
    stz.w VQ_POS
    stz.w VQ_COUNT
    stz.w VQ_TOTAL
    lda.l $00015A
    and #$00FF.w
    beq VQR_out16
    sep #$20
    .ACCU 8
    lda #0
    sta.l $000158
    sta.l $00015A
    lda.w MUSON                         ; A is still 8-bit after clearing digi
    beq VQR_out8                        ;   no module to key off/restart
    phd
    rep #$20                            ; TCD always consumes the full C reg:
    .ACCU 16                            ; clear hidden B as well as A
    lda #0.w
    tcd
    pea 0                               ; CMD_PLAY starts with Module_Stop:
    jsl spcPlay                         ;   key off every voice, then restart
    rep #$20                            ;   the loaded module from the top
    .ACCU 16
    pla
    pld
    sep #$20
    .ACCU 8
VQR_out8:
    plb
    rtl
VQR_out16:
    sep #$20
    .ACCU 8
    plb
    rtl

StageMusicFar:
    sep #$20
    .ACCU 8
    lda.w MUSIC_VALID
    beq SMF_changed
    ; A UI module also leaves MUSIC_VALID set.  UI_SFXLOAD is 1 while the
    ; menu/winner effect slots are active, so never treat that as the stage
    ; module just because the stage index happens to match.
    lda.w UI_SFXLOAD
    bne SMF_changed
    lda.w MUSIC_STAGE
    cmp.b stageidx
    bne SMF_changed
    jmp SMF_out
SMF_changed:
    lda audiordy
    bne SMF_apu_idle
    jmp SMF_out
SMF_apu_idle:
    lda #0
    sta.l NMITIMEN
    lda.l $4210
    rep #$30
    .ACCU 16
    .INDEX 16
    ldx #$2000
-   dex
    bne -
    phd
    lda #0
    tcd
    jsl SpcFlushSafe
    sep #$20
    .ACCU 8
    lda.l $7E0000+ENGINE_DP+stageidx     ; absolute: D=0 here, and stageidx is
    rep #$20                            ;   a DP offset (reading $0087 loaded
    .ACCU 16                            ;   the wrong module, sometimes CRYSTAL)
    and #$00FF.w
    tax
    lda.l StageModTab,x
    and #$00FF.w
    pha
    sep #$20
    .ACCU 8
    lda.l $7EF1C7                       ; MK_MUSIC (D=0 during SPC calls)
    rep #$20
    .ACCU 16
    and #$00FF.w
    beq +
    pla
    lda #17.w                           ; crystal, with fight FX sources
    bra ++
+   pla
++
    pha
    jsl spcLoad
    rep #$20
    .ACCU 16
    pla
    jsl SpcFlushSafe
    lda #8.w                            ; 5 combat effects + 3 menu blips
    sta.l $7E46F8                       ;   (see FightFxSrc in fight.asm)
    sep #$20                            ; byte var: STA is 8-bit here; STZ
    .ACCU 8                             ;   always writes a 16-bit zero
    lda #0
    sta.w UI_SFXLOAD
    pea 0
    jsl spcPlay
    rep #$20
    .ACCU 16
    pla
    pea 240.w
    jsl spcSetModuleVolume
    rep #$20
    .ACCU 16
    pla
    pld
    sep #$20
    .ACCU 8
    lda.b stageidx
    sta.w MUSIC_STAGE
    lda #1
    sta.w MUSIC_VALID
    sta.w MUSON
    lda #$81.b
    sta.l NMITIMEN
SMF_out:
    sep #$20
    .ACCU 8
    lda #$81.b                          ; PpuInit turned NMI off; the
    sta.l NMITIMEN                      ;   early-out must still restore it
    rtl

VoicePlayFar:
    php                                ; preserve the caller's M/X flags
    rep #$10                           ; PHX/PLX must always be 16-bit
    sep #$20
    .ACCU 8
    .INDEX 16
    sta.l $7E7F20                      ; save the local voice index outside
    pha                                ;   the stack: PHX width depends on the
    phx                                ;   caller's index flag, so a fixed
    lda audiordy                       ;   stack offset is unsafe
    bne +
    rep #$10
    plx
    pla
    plp
    rtl
+   ldx fofs
    phd
    rep #$20
    .ACCU 16
    lda FP+F_CHAR,x
    sta scr5
    ldx #0
VPF_scan:
    lda.l VoicePtrTab,x
    bne +
    jmp VPF_out
+   cmp scr5
    beq VPF_got
    txa
    clc
    adc #8.w
    tax
    bra VPF_scan
VPF_got:
    stx scr4
    lda.l VoicePtrTab+6,x               ; address high byte + bank: 0 only for a
    beq VPF_rom                         ;   ROM voice.  +5 (the address) is also 0
                                        ;   for a table linked at $xx:0000 (Jason
                                        ;   in 4.0.1): garbage went to the SPC,
                                        ;   which died and hung the next load
    lda msuok
    and #$00FF.w
    beq VPF_out
    lda.l $7E7F20                      ; saved local voice index
    and #$00FF.w
    sta scr5
    lda fofs                           ; tag the queue record with its side
    beq +
    lda scr5
    ora #$0100.w                       ; high byte 1 = P2
    sta scr5
+   jsl VoiceQueueAddFar
    bra VPF_out
VPF_rom:
    lda.l $00015A                       ; a direct ROM voice must not cut into
    and #$00FF.w                        ;   an active streamed voice
    beq +
    jmp VPF_out
+   lda.w VQ_BUSY
    bne VPF_out
    lda.w VQ_HEAD
    cmp.w VQ_TAIL
    bne VPF_out                        ; queued voice has priority
    lda.l $7E7F20                      ; same saved index (ROM voice path)
    and #$00FF.w
    sta scr5
    ldx scr4
    lda.l VoicePtrTab+2,x
    sta.l $7E0050
    sep #$20
    .ACCU 8
    lda.l VoicePtrTab+4,x
    sta.l $7E0052
    rep #$20
    .ACCU 16
    lda scr5
    pha
    lda #15.w
    pha
    lda #0
    tcd
    jsl spcPlaySoundV
    rep #$20
    .ACCU 16
    pla
    pla
VPF_out:
    pld
    sep #$20
    .ACCU 8
    rep #$10
    plx
    pla
    plp
    rtl

.ENDS

