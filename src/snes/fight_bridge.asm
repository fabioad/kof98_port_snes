.INCLUDE "hdr.asm"

.DEFINE PVSNESLIB 1

; Keep the engine's direct-page scratch away from 816-tcc's imaginary
; registers and PVSnesLib's own low-RAM allocations.
.RAMSECTION ".fight_dp" BANK 0 SLOT 1 ORGA $1000 FORCE
FightDirectPage dsb $E9
.ENDS

; The original engine used the bank-$00 WRAM mirror.  In the hybrid build the
; fighter state, OAM shadow and HUD tilemap live in an explicitly reserved
; area of bank $7E.
.RAMSECTION ".fight_ram" BANK $7E SLOT 2 ORGA $4000 FORCE
FightRam dsb $0F00
.ENDS

; intro/title/menu/select state + scratch (see engine/menucore.asm).
.RAMSECTION ".menu_vars" BANK $7E SLOT 2 ORGA $F000 FORCE
MenuVarsRam dsb $180
.ENDS

; Private state for TEAM PLAY order selection; no campaign/input aliasing.
.RAMSECTION ".team_order_vars" BANK $7E SLOT 2 ORGA $F180 FORCE
TeamOrderVars dsb $140
.ENDS

; SURVIVOR opponent order + carried HP live in the menu-vars window above.
; PRACTICE command-list state follows them in the same free page.
.RAMSECTION ".fight_cmdlist" BANK $7E SLOT 2 ORGA $4F40 FORCE
FightCommandListRam dsb $80
.ENDS

; P1/P2 combo counters; must not alias campaign/team vars at $10C0+.
.RAMSECTION ".fight_combo" BANK $7E SLOT 2 ORGA $4FC0 FORCE
FightComboRam dsb $82
.ENDS

; Bounded MSU voice queue/cache metadata and runtime telemetry.
.RAMSECTION ".fight_streaming" BANK $7E SLOT 2 ORGA $5100 FORCE
FightStreamingRam dsb $0700
.ENDS
.IFDEF KOF_TINY
; Runtime roster table for the TINY profile: CharSelTabRom/BankSelTabRom are
; copied here at boot and the ten dual-scale entries are swapped to their
; 0.90 MSU descriptors when msuok=1.  Sits in the free gap after the streaming
; block (ends at $57FF) and before VOICE_BUF at $6000.
.RAMSECTION ".tiny_sel" BANK $7E SLOT 2 ORGA $5800 FORCE
TinySelRam dsb $00C8
.ENDS
.ENDIF
; FIGHTER SCALE state (engine/fighter_scale.asm).
.RAMSECTION ".fighter_scale" BANK $7E SLOT 2 ORGA $58C8 FORCE
FighterScaleRam dsb $38
.ENDS
; Expanded SNES-scale metasprites: 2 sides x 2 tile pages.
.RAMSECTION ".fighter_metas" BANK $7F SLOT 3 ORGA $4A00 FORCE
FighterMetaRam dsb $0500
.ENDS
; CJ ending (gs 18): scene clock, subtitle buffer and the run latches.
; Sits in the free page after the streaming queue ($5800-$5FFF).
.RAMSECTION ".cj_ending" BANK $7E SLOT 2 ORGA $5900 FORCE
CJ_FRAME   dsb 2
CJ_SCENE   dsb 1
CJ_DIRTY   dsb 1
CJ_CUE     dsb 1
CJ_LATCHED dsb 1
CJ_ISCJ    dsb 1
CJ_TMP     dsb 1
CJ_BUF     dsb 256
.ENDS
; Per-side AI jump-in state.  Sits in the free gap between the combo
; counters and the streaming queue, away from the C stack/stream buffer.
.RAMSECTION ".fight_ai" BANK $7E SLOT 2 ORGA $5042 FORCE
FightAiRam dsb $10
.ENDS
; FUSION juggle/dizzy/MAX/carry state.  The engine addresses it at $5052;
; keep the reservation adjacent so the free 0xAE-byte gap is not reused.
; Command matcher and combo-rule state (cmd_match.asm).
.RAMSECTION ".fight_combat" BANK $7E SLOT 2 ORGA $5A10 FORCE
FightCombatRam dsb $F0
.ENDS
.RAMSECTION ".fight_fusion" BANK $7E SLOT 2 ORGA $5052 FORCE
FightFusionRam dsb $80
.ENDS
.RAMSECTION ".oam_cache" BANK $7E SLOT 2 ORGA $3800 FORCE
OamCacheRam dsb $0800
.ENDS
.RAMSECTION ".fight_stream_cache" BANK $7F SLOT 3 ORGA $0000 FORCE
FightStreamingCache dsb $3000
.ENDS
; Opening-video staging buffer: one 512-byte sector prefix + one 4864-byte chunk.
; The seek is always aligned to a 512-byte file sector; the prefix is read
; into this buffer and skipped by the VRAM DMA source address.
.RAMSECTION ".msu_stage" BANK $7F SLOT 3 ORGA $5000 FORCE
MsuStageBuf dsb $0800
.ENDS
; Second staging buffer: both fighters can have their next CHR chunk
; prefetched during the logic phase, so the vblank only copies WRAM -> VRAM.
.RAMSECTION ".msu_stage2" BANK $7F SLOT 3 ORGA $5800 FORCE
MsuStageBuf2 dsb $0800
.ENDS
.BASE $00
.RAMSECTION ".fillbar_memo" BANK $7F SLOT 3 ORGA $6000 FORCE
FBM_CACHE dsb $0080
.ENDS
.IFDEF KOF_PERF_VERIFY
.RAMSECTION ".perf_verify" BANK $7F SLOT 3 ORGA $6100 FORCE
PV_SIGNATURE dsb 4
PV_DRAW_CALLS dsb 4
PV_DRAW_MISMATCHES dsb 4
PV_HP_CALLS dsb 4
PV_HP_MISMATCHES dsb 4
PV_POW_CALLS dsb 4
PV_POW_MISMATCHES dsb 4
PV_FB_CALLS dsb 4
PV_FB_MISMATCHES dsb 4
PV_FIRST_VALID dsb 1
PV_FIRST_TYPE dsb 1
PV_FIRST_OFFSET dsb 2
PV_FIRST_EXPECTED dsb 2
PV_FIRST_ACTUAL dsb 2
PV_FIRST_CONTEXT dsb 32
PV_TMP_OFFSET dsb 2
PV_TMP_EXPECTED dsb 2
PV_TMP_ACTUAL dsb 2
PV_DRAW_IN_A dsb 2
PV_DRAW_IN_X dsb 2
PV_DRAW_IN_Y dsb 2
PV_DRAW_SCR0 dsb 2
PV_DRAW_SCR1 dsb 2
PV_DRAW_SCR2 dsb 2
PV_DRAW_SCR3 dsb 2
PV_DRAW_SCR4 dsb 2
PV_DRAW_SCR5 dsb 2
PV_DRAW_SCR6 dsb 2
PV_DRAW_PBASE dsb 2
PV_DRAW_AOFS dsb 1
PV_DRAW_LPTR dsb 3
PV_DRAW_PRE_TOP dsb 2
PV_DRAW_PRE_DROP dsb 2
PV_DRAW_OLD_TOP dsb 2
PV_DRAW_OLD_DROP dsb 2
PV_DRAW_OLD_SCR0 dsb 2
PV_DRAW_OLD_SCR1 dsb 2
PV_DRAW_OLD_SCR2 dsb 2
PV_HP_INPUT dsb 2
PV_HP_FAST_A dsb 2
PV_HP_FAST_X dsb 2
PV_HP_OLD_A dsb 2
PV_HP_OLD_X dsb 2
PV_POW_INPUT dsb 2
PV_POW_FAST_A dsb 2
PV_POW_FAST_X dsb 2
PV_POW_OLD_A dsb 2
PV_POW_OLD_X dsb 2
PV_DRAW_PRE_OAM dsb 544
PV_DRAW_OLD_OAM dsb 544
PV_FIRST_OLD_OAM dsb 544
PV_FIRST_NEW_OAM dsb 544
PV_DBG dsb 16
PV_NMISAVE dsb 128
.ENDS
.ENDIF
.BASE $C0

; Arguments for the sector-aligned MSU reader used by the voice streamer.
; Kept in the free top of WRAM next to the select scratch bytes ($7F10/$7F20
; are already used by the select screen and the voice fallback).
.RAMSECTION ".msu_read" BANK $7E SLOT 2 ORGA $7F30 FORCE
MsuReadVars dsb $10
RoundVoiceVars dsb $10                  ; RV_* (fast_paths.asm)
.ENDS

.RAMSECTION ".msu_video_state" BANK $7E SLOT 2 ORGA $8600 FORCE
MsuVideoState dsb $0100
.ENDS
.RAMSECTION ".msu_video_pal" BANK $7E SLOT 2 ORGA $8700 FORCE
MsuVideoPal dsb $0080
.ENDS
; $7E8000-$7ECFFF is free in the hybrid RAM map.  The opening uses this whole
; 16 KiB block as its packet ring (OP_RING); the logo player splits it into a
; staging buffer and the frame table, loaded once so each frame costs a single
; seek.
.RAMSECTION ".msu_video_stage" BANK $7E SLOT 2 ORGA $8800 FORCE
MsuVideoStage dsb $2800
MsuVideoTable dsb $1800
.ENDS
; HITBOX overlay: composed BG3 tilemap, per-frame state and transparent layer.
.RAMSECTION ".hitbox_composed" BANK $7E SLOT 2 ORGA $C800 FORCE
HitboxComposed dsb $0800
.ENDS
.RAMSECTION ".hitbox_state" BANK $7E SLOT 2 ORGA $D300 FORCE
HitboxState dsb $0100
.ENDS
.RAMSECTION ".hitbox_log" BANK $7E SLOT 2 ORGA $D400 FORCE
HitboxLog dsb $1C00
.ENDS
.DEFINE MRD_SRC $7E7F30                 ; 32-bit .msu file offset
.DEFINE MRD_DST $7E7F34                 ; 24-bit destination
.DEFINE MRD_LEN $7E7F37                 ; bytes still to read
.DEFINE MRD_POS $7E7F39                 ; bytes already copied

.INCLUDE "engine/fight.asm"
.INCLUDE "engine/cmd_match.asm"          ; arcade command-motion matcher (bank 44)
.INCLUDE "engine/cmd_simple.asm"         ; long-motion matcher (FREE section)
.IF MSU_VIDEO_FRAMES > 0
.INCLUDE "engine/msu_intro.asm"         ; bank-126 video state + logo player
.INCLUDE "engine/msu_opening.asm"       ; bank-64 opening packet player
.ENDIF
.INCLUDE "engine/select_far.asm"        ; bank-126 P2 takeover helpers
.INCLUDE "engine/voice_queue.asm"       ; incremental MSU voice loader
.INCLUDE "engine/menus.asm"
.INCLUDE "engine/options.asm"
.INCLUDE "engine/team_order.asm"
.INCLUDE "engine/frame_present.asm"
.INCLUDE "engine/fast_paths.asm"
.INCLUDE "engine/fighter_scale.asm"     ; OPTIONS: FIGHTER SCALE + battery save
.IFNDEF KOF_TINY
.INCLUDE "engine/sel_nomsu.asm"        ; select screen without the .msu
.ENDIF
.INCLUDE "engine/msu_seek.asm"
.INCLUDE "engine/close_normals.asm"
.INCLUDE "engine/hitbox_overlay.asm"  ; OPTIONS HITBOX overlay and stun counters
.INCLUDE "engine/hit_box_far.asm"       ; bank-119 hit-box helpers (JSL)
.IFDEF MSU_DIAG
.IFDEF MSU_DIAG2
.RAMSECTION ".msu_diag_buffers" BANK $7F SLOT 3 ORGA $3000 FORCE
.IFDEF MSU_DIAG3
MsuDiagBuffers dsb $1900
.ELSE
MsuDiagBuffers dsb $1800
.ENDIF
.ENDS
.ENDIF
.INCLUDE "engine/msu_diag.asm"
.ENDIF

; Boot MSU-check strings.  Moving these 31 bytes out of the Fight section
; leaves room for the gamestate-14 branch; MtStr walks them through a 24-bit
; pointer, so the bank byte is all that changes.  $DE00 was needed for the
; widened VoiceQueueCode block ($DA60-$DEFF), so they sit in the $EEA0 gap
; before ProjPinFar.
.BASE $C0
.BANK 126 SLOT 0
.ORGA $EEA0
.SECTION "MsuCheckStrings" FORCE
MsuCheckText: .db 24,3,8,5,3,11,9,14,7,0,13,19,21,42,28,0,19,21,16,16,15,18,20,38,0
MsuAvailable: .db 3,25,5,19
MsuUnavailable: .db 2,14,15
.ENDS

; MSU CHR staging, kept out of the full 32 KiB Fight bank.  The caller has
; already written VMADDL with the hidden-page destination and staged the
; 512-byte-aligned seek.  A16/X16 on entry and exit.
.BASE $C0
.BANK 126 SLOT 0
.ORGA $CF00
.SECTION "MsuStageCode" FORCE
; MsuStageDmaFar: vblank half.  Copies the positioned MSU sector into the
; side's WRAM staging buffer.  Must run under forced blank (FightPresent
; sets INIDISP=$8F before SprDmaFar).  Preserves Y.
MsuStageDmaFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    phy
    lda scr1
    sta.l $2181
    lda #$8008.w
    sta.l $4350
    lda #$2001.w
    sta.l $4352
    lda.w MSU_PREFIX
    clc
    adc scr3
    sta.l $4355
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.l $2183
    lda #$00.b
    sta.l $4354
    lda #$20.b
    sta.l MDMAEN
    rep #$30
    .ACCU 16
    .INDEX 16
    ply
    jsl MsuSeekConsumedFar
    rtl

.ENDS

; ---------------------------------------------------------------------------
; Sprite CHR upload, far half.  Kept out of the full Fight bank.
; MsuStagePrepareFar positions/polls the shared MSU port during logic.
; The actual MSU -> WRAM -> VRAM transfers stay in forced-blank vblank.
;   In:  scr0 = sector-aligned .msu offset low word
;        scr4 = .msu offset high word
;        MSU_PREFIX = in-sector prefix
;        scr3 = requested payload bytes
;        scr1 = staging buffer word address (bank $7F)
;   Out: C=1 and scr3 = clamped payload bytes when ready; C=0 while waiting.
; Fixed window between YouLoseCode ($CA6D) and SelMoveCode ($CC00); the
; Fight bank is full, so the upload helpers live in the bank-126 hole.
.BANK 126 SLOT 0
.ORGA $CA6D
.SECTION "SprUploadFar" FORCE
MsuStagePrepareFar:
    jml MsuSeekPrepareFar

; SprDmaFar: vblank half.  X = fighter offset, scr5 = base page VRAM word.
; Copies the chunk staged by SprPrepOne into the hidden ping-pong page.
SprDmaFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    stx fofs
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tay                                 ; state offset (0/2)
    sep #$20
    .ACCU 8
    lda FP+F_DMAREQ,x
    bne SDF_req
    lda #0.b
    sta.w SP_KIND,y
    jmp SDF_ret
SDF_req:
    lda.w SP_KIND,y
    bne SDF_go
    jmp SDF_ret                         ; not staged yet: keep the old page
SDF_go:
    cmp #4.b                            ; 1 = ROM, 2 = MSU staged, 3 = commit
    bcc SDF_kind_ok
    lda #0.b                            ; stale/garbage staging state
    sta.w SP_KIND,y
    jmp SDF_ret
SDF_kind_ok:
    cmp #2.b                            ; staged MSU chunk: only the side
    bne +                               ;   that positioned the seek may
    cpy.w SP_MSUOWN                     ;   consume it
    beq +
    jmp SDF_ret
+
    cmp #3.b
    bne +
    jmp SDF_commit
+   rep #$20
    .ACCU 16
    lda.w SP_COUNT,y
    bne +
    jmp SDF_commit                      ; 0 count = 64 KiB: never DMA it
+   ; Vblank budget.  The fighter CHR upload is the first DMA in the present,
    ; but an effect page (up to 2 KiB) may already have run, so check the
    ; live scanline with a single setup line of slack (the HUD/stage uploads
    ; that follow re-check their own budget).  A refused chunk stays staged.
    jsl SprRoomFar
    bcs +
    rep #$20                            ; debug: chunk refused (no vblank room)
    .ACCU 16
    phx
    tyx
    lda.l DBGREG_L+128,x
    inc a
    sta.l DBGREG_L+128,x
    plx
    sep #$20
    .ACCU 8
    rtl
+   rep #$30
    .ACCU 16
    .INDEX 16
+   ; MSU source: stage the positioned sector into WRAM under forced
+    ; blank.  The direct MSU->WRAM DMA is not reliable with the PPU on.
    lda.w SP_KIND,y
    and #$00FF.w
    cmp #2.w
    bne +
    lda #(MsuStageBuf & $FFFF).w
    cpy #0.w
    beq ++
    lda #(MsuStageBuf2 & $FFFF).w
++  sta scr1
    lda.w SP_COUNT,y
    sta scr3
    lda.w SP_PREFIX,y
    sta.w MSU_PREFIX
    jsl MsuStageDmaFar
+   sep #$20
    .ACCU 8
    lda.w SP_KIND,y
    sta scr6                            ; 1 = ROM, 2 = MSU staging buffer
    ; pos = F_DMAPOS*32
    rep #$20
    .ACCU 16
    lda FP+F_DMAPOS,x
    and #$00FF.w
    asl a
    asl a
    asl a
    asl a
    asl a
    sta scr2
    ; VMADDL = hidden page base + pos/2
    lda.w SP_DST,y
    sta scr3
    lda scr2
    lsr a
    clc
    adc scr3
    sta.l VMADDL
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l VMAIN
    lda #$01.b
    sta.l $4360
    lda #$18.b
    sta.l $4361
    rep #$20
    .ACCU 16
    lda scr6
    and #$00FF.w
    cmp #2.w
    beq SDF_msu
    lda.w SP_SRC,y
    sta.l $4362
    sep #$20
    .ACCU 8
    lda.w SP_SRCBANK,y
    sta.l $4364
    bra SDF_count
SDF_msu:
    lda #(MsuStageBuf & $FFFF).w
    cpy #0.w
    beq +
    lda #(MsuStageBuf2 & $FFFF).w
+   clc
    adc.w SP_PREFIX,y
    sta.l $4362
    sep #$20
    .ACCU 8
    lda #$7F.b
    sta.l $4364
SDF_count:
    rep #$20
    .ACCU 16
    lda.w SP_COUNT,y
    sta.l $4365
    sep #$20
    .ACCU 8
    lda #$40.b
    sta.l MDMAEN                        ; channel 6: setup at $4360
    ; advance the cursor; finish (flip/commit) when the whole sprite is sent
    rep #$20
    .ACCU 16
    lda scr2
    clc
    adc.w SP_COUNT,y
    sta scr0
    ldx fofs
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .ACCU 8
    sta FP+F_DMAPOS,x
    rep #$20
    .ACCU 16
    lda scr0
    cmp.w SP_LEN,y
    bcs SDF_commit
    sep #$20
    .ACCU 8
    lda #0.b
    sta.w SP_KIND,y                     ; ask the next logic phase for chunk 2
    bra SDF_ret
SDF_commit:
    sep #$20
    .ACCU 8
    lda.w SP_KIND,y
    cmp #2.b
    bne SDF_flip
    rep #$20
    .ACCU 16
    tya
    eor #2.w
    sta.w MS_SEEK_NEXT                  ; finish a pose before serving the other
    sep #$20
    .ACCU 8
SDF_flip:
    rep #$20                            ; debug: pose committed (page flipped)
    .ACCU 16
    phx
    tyx
    lda.l DBGREG_L+132,x
    inc a
    sta.l DBGREG_L+132,x
    plx
    lda.w SP_LEN,y
    jsl BigPoseCommitFar                ; A=dmalen; flip or big-page commit
    sep #$20
    .ACCU 8
    stz FP+F_DMAREQ,x
    lda FP+F_QFR,x                      ; ThrowBind follows what the screen
    sta FP+F_SHOWN,x                    ;   shows, not the ticking F_FRAME
    lda FP+F_PXOFF,x
    sta FP+F_XOFF,x
    lda FP+F_PYOFF,x
    sta FP+F_YOFF,x
    lda FP+F_PFLAGS,x
    sta FP+F_FLAGS,x
    lda #0.b
    sta.w SP_KIND,y
    rep #$20
    .ACCU 16
    lda.w SP_META,y
    sta FP+F_META,x
    ; The collision boxes are not touched here.  They follow the logical
    ; frame; this pose may be older than that (a later one was coalesced
    ; while it streamed), and committing its boxes erased a live Clsn1.
SDF_ret:
    sep #$20                            ; callers continue in 8-bit A
    .ACCU 8
    rtl
.ENDS

; Sector-aligned MSU reader for streamed voices.  The CHR path was already
; aligned to 512 bytes because the SD2SNES data cache is refilled per sector;
; the voice streamer still read 512-byte chunks from arbitrary offsets, so a
; chunk could start at a non-zero in-sector pointer (or cross a cache page)
; and stall the console inside the byte-copy loop.  Keep every MSU read on a
; sector boundary and copy only the payload out of the staging buffer.
;
; In:  MRD_SRC = 32-bit .msu offset
;      MRD_DST = 24-bit destination
;      MRD_LEN = number of bytes
; Out: C=1 when everything was copied, C=0 after an MSU timeout (nothing is
;      advanced by the caller, so it can retry on the next frame).
; A16/X16 on exit.
.BANK 126 SLOT 0
.ORGA $CF80
.SECTION "MsuAlignedRead" FORCE
MsuReadAlignedFar:
    rep #$20
    .ACCU 16
    stz.w MS_PORT_VALID                  ; voice reads reposition the shared port
    rep #$30
    .ACCU 16
    .INDEX 16
    sep #$20
    .ACCU 8
    lda #0
    sta.l MRD_POS
    sta.l MRD_POS+1
    rep #$20
    .ACCU 16
MRA_loop:
    lda.l MRD_POS
    cmp.l MRD_LEN
    bcc MRA_more
    jmp MRA_done
MRA_more:
    ; count = min(512, remaining)
    lda.l MRD_LEN
    sec
    sbc.l MRD_POS
    cmp #VOICE_CHUNK.w
    bcc +
    lda #VOICE_CHUNK.w
+   sta scr3
    ; 32-bit source offset for this chunk
    lda.l MRD_SRC
    clc
    adc.l MRD_POS
    sta scr0
    lda.l MRD_SRC+2
    adc #0.w
    sta scr2
    ; align the seek down to a 512-byte sector
    lda scr0
    and #$01FF.w
    sta.w MSU_PREFIX
    lda scr0
    and #$FE00.w
    sta scr0
    ; prefix + payload must stay inside one 8 KiB MSU cache page here too:
    ; a voice chunk that starts in the final sector of a page crossed the
    ; boundary and could leave the CPU spinning on MSU_DATA.  The loop below
    ; advances MRD_POS by the clamped count, so the rest is read next.
    jsl MsuChrPageClamp
    lda scr0                            ; this very seek was left running by an
    cmp.w MV_SEEK                       ;   earlier frame: don't restart it
    bne +
    lda scr2
    cmp.w MV_SEEK+2
    beq MRA_wait
+   sep #$20
    .ACCU 8
    lda.l MSU_STAT                      ; never seek over a running seek
    bmi MRA_busy                        ;   (see msu_seek.asm): retry later
    lda scr0
    sta.l MSU_STAT
    lda scr0+1
    sta.l MSU_DATA
    lda scr2
    sta.l $2002
    lda scr2+1
    sta.l $2003
    rep #$20
    .ACCU 16
    lda scr0
    sta.w MV_SEEK
    lda scr2
    sta.w MV_SEEK+2
MRA_wait:
    sep #$20
    .ACCU 8
    ldx #MSU_POLL_LIMIT.w               ; bounded: caller retries next frame
    lda.w VQ_SLACK
    beq MRA_poll
    lda #VQ_WAIT_LINE.b                 ; idle tail: keep clear of the vblank
    jsl MsuWaitLineFar
    bcs MRA_ready
    bra MRA_busy
MRA_poll:
    lda.l MSU_STAT
    bpl MRA_ready
    dex
    bne MRA_poll
MRA_busy:
    rep #$30
    .ACCU 16
    .INDEX 16
    clc
    rtl
MRA_ready:
    ; Keep the port on the CPU data path: interleaving MSU DMA consumers
    ; leaves the SD2SNES cache serving stale CHR sectors on some cards.
    ; The byte loop itself runs from FastROM (MsuCopyFar, fast_paths.asm).
    rep #$20
    .ACCU 16
    lda #$FFFF.w
    sta.w MV_SEEK+2                     ; consumed
    lda.l MRD_DST
    clc
    adc.l MRD_POS
    sta scr0
    sep #$20
    .ACCU 8
    lda.l MRD_DST+2
    sta scr0+2
    jsl MsuCopyFar                      ; skips MSU_PREFIX, copies scr3 bytes
    rep #$20
    .ACCU 16
    lda.l MRD_POS
    clc
    adc scr3
    sta.l MRD_POS
    jmp MRA_loop
MRA_done:
    rep #$30
    .ACCU 16
    .INDEX 16
    sec
    rtl
.ENDS

; Fighter CHR vblank budget.  A16 = bytes to transfer; C=1 when they fit
; the current vblank with one line of setup slack.  X/Y and DP scratch are
; untouched.  Bank 126 is full, so this one lives in the FastROM bank's free
; section pool with the other late additions.
.BANK 126 SLOT 0
.ORGA $C640
.SECTION "SprRoomFar" FORCE
SprRoomFar:                             ; Y = side (0/2)
    rep #$20
    .ACCU 16
    lda.w SP_COUNT,y
    sta scr0
    lda.w SP_KIND,y
    and #$00FF.w
    cmp #2.w
    bne +
    lda scr0                            ; MSU: prefix + payload read plus the
    asl a                               ;   WRAM->VRAM write
    clc
    adc.w SP_PREFIX,y
    bra ++
+   lda scr0
++  pha
    stz.w RT_SPR_SCAN
    sep #$20
    .ACCU 8
    lda.l $213F
    lda.l $2137
    lda.l $213D
    sta.w RT_SPR_SCAN
    rep #$20
    .ACCU 16
    pla
    stz.w RT_SPR_LINES
SDR_lines:
    inc.w RT_SPR_LINES
    sec
    sbc #160.w
    bcs SDR_lines
    lda.w RT_SPR_SCAN
    cmp #225.w
    bcc SDR_no
    lda.w RT_SPR_LINES
    inc a                               ; one line for DMA setup
    clc
    adc.w RT_SPR_SCAN
    cmp #260.w
    bcs SDR_no
SDR_ok:
    lda #0.w
    sta.w RT_SPR_REFUSED,y
    sec
    rtl
    ; The same chunk is staged again next frame, and the present reaches this
    ; point on the same scanline: a chunk that is a line too long would be
    ; refused forever, and a staged MSU chunk also holds the voice queue (Dr.
    ; Doom's intro never ended).  From the second refusal on send what fits.
SDR_no:
    lda.w RT_SPR_REFUSED,y
    bne SDR_split
    lda #1.w
    sta.w RT_SPR_REFUSED,y
SDR_refuse:
    clc
    rtl
SDR_split:
    lda.w RT_SPR_SCAN
    cmp #225.w
    bcc SDR_refuse
    lda #257.w                          ; whole lines left, less the setup
    sec
    sbc.w RT_SPR_SCAN
    bcc SDR_refuse
    asl a                               ; * 160
    asl a
    asl a
    asl a
    asl a
    sta scr0
    asl a
    asl a
    clc
    adc scr0
    sta scr0
    lda.w SP_KIND,y
    and #$00FF.w
    cmp #2.w
    bne +
    lda scr0                            ; MSU: prefix + 2 * payload
    sec
    sbc.w SP_PREFIX,y
    bcc SDR_refuse
    lsr a
    and #$FFE0.w
    cmp #256.w
    bcc SDR_refuse
    sta.w MS_SEEK_COUNT                 ; the port stops here (PORT_NEXT)
    sta.w SP_COUNT,y
    bra SDR_ok
+   lda scr0
    and #$FFE0.w
    cmp #256.w
    bcc SDR_refuse
    sta.w SP_COUNT,y
    bra SDR_ok
.ENDS

; Clamp a staged MSU read so prefix + payload stays inside one 8 KiB
; data-cache page.  The seek itself is already aligned down to a 512-byte
; sector, but prefix + payload can still straddle the page end; on the
; SD2SNES that can leave the MSU data port (and the CPU/DMA waiting on it)
; stalled while the audio keeps playing.  The failure is deterministic for
; chunks that sit at the end of a page: Ralf's idle tile chunk was the
; known CHR case, and several streamed voice samples (Ralf 34/36, Daimon
; 0/4/11/18) have the same layout.  Both MsuStageUploadFar and
; MsuReadAlignedFar call this routine; each advances its cursor by the
; clamped scr3, so the next read resumes on the next page.
; In: scr0 = sector-aligned seek address, MSU_PREFIX = in-sector offset,
;     scr3 = requested payload bytes.  Out: scr3 possibly shortened.
; A16 on entry and exit; direct page is the engine's.
.BASE $C0
.BANK 126 SLOT 0
.ORGA $E600                          ; free window after SelectHelpers
.SECTION "MsuChrPageClamp" FORCE
MsuChrPageClamp:
    rep #$20
    .ACCU 16
    lda scr0
    and #$1FFF.w
    eor #$1FFF.w
    inc a                               ; bytes left in this 8 KiB page
    sec
    sbc.w MSU_PREFIX
    bcc +
    cmp scr3
    bcs +
    sta scr3
+   rtl
.ENDS

.INCLUDE "engine/cjending.asm"        ; CJ campaign ending (bank 85/86)
.INCLUDE "engine/jlending.asm"        ; Jason & Lucia ending (bank 85 + art)
.INCLUDE "engine/ddending.asm"        ; Dr. Doom ending (bank 85 + art)
.INCLUDE "engine/mrkarate.asm"

.INCLUDE "engine/mrkarate_combat.asm"
.INCLUDE "engine/super_lock.asm"      ; multi-hit super victim hold (bank 64)

.INCLUDE "engine/thunder.asm"

; ---------------------------------------------------------------------------
;  Orochi campaign/selection helpers (bank 125 tail)
;  The Fight bank and FightMenuTail are both full; bank 125's $6F00 tail is
;  reserved in build_fight.py (_fixed_rom) so the PVS packer never reuses it.
;  BASE $00, not the inherited BASE $C0: with BASE $C0 the linker resolves
;  these labels to CPU $3D:6Fxx, and in this 8 MiB ExHiROM map banks
;  $00-$3D:0000-$7FFF are the WRAM mirror -- the call landed in RAM.  With
;  BASE $00 the labels are CPU $7D:6Fxx, the real ROM window.
; ---------------------------------------------------------------------------
.BASE $00
.BANK 125 SLOT 0
.ORGA $6F00
.SECTION "OrochiCampaignFar" FORCE

CampOrochiRouteFar:
    jsr CampOrochiRoute
    rtl

OrochiPickNearFar:
    jsr OrochiPickNear
    rtl

HiddenPickNearFar:
    jmp HiddenPickNear                    ; tail call: HiddenPickNear ends rtl

; SURVIVOR list injection: antepenultimate = random trio member, penultimate
; = Orochi.  Called far from SurvBuild.
SurvOrochiInjectFar:
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    lda.w ROSTER_MODE
    beq SOI_out                           ; ARCADE: no extra CPU opponents
    lda.b msuok
    beq SOI_out
    lda.w SURV_COUNT
    cmp #4
    bcc SOI_out
    jsr CampOrochiRand
    tax                                   ; X = 0..2
    lda.l CampOrochiTrio,x                ; long: DBR here is a WRAM bank, so
    pha                                   ;   absolute would read $6FE1 = 85
    lda.w SURV_COUNT                      ;   (and long,Y does not exist)
    sec
    sbc.b #3
    tax
    pla
    sta.w SURV_LIST,x
    lda.w SURV_COUNT
    sec
    sbc.b #2
    tax
    lda #OROCHI_ID.b
    sta.w SURV_LIST,x
SOI_out:
    rtl

; Moved out of the Fight section (bank 50 was 165 bytes over after the
; Orochi route landed there).  Same bank, so the near jsr callers in
; fight.asm keep resolving.
; ---------------------------------------------------------------------------
;  Orochi campaign route
;    SINGLE/TEAM PLAY, confrontation 4 (antepenultimate): one of the Orochi
;    trio (single) or the whole trio (team).
;    Confrontation 5 (penultimate): Orochi himself.
;  SURVIVOR injects the same forms into its shuffled list in SurvBuild.
;  Hidden forms stream their CHR from MSU-1, so without the data file the
;  normal route is kept untouched.
; ---------------------------------------------------------------------------
CampOrochiRoute:
    sep #$20
    .ACCU 8
    lda.w ROSTER_MODE
    beq COR_out                           ; ARCADE: no Orochi route
    lda.b msuok
    beq COR_out
    lda.w G_MODE
    cmp #1
    beq COR_mode
    cmp #2
    beq COR_mode
COR_out:
    rts
COR_mode:
    lda.w C_IDX
    cmp #4
    beq COR_trio
    cmp #5
    beq COR_orochi
    rts

COR_trio:
    jsr CampOrochiRand
    tax
    lda.l CampOrochiTrio,x
    sta.b scr0
    bra COR_place
COR_orochi:
    ; Flawless campaign (no round lost): Orochi is guaranteed.  A run that
    ; already dropped a round only meets him by chance (1 in 2), keeping the
    ; normally picked opponent otherwise -- the trio above still shows up in
    ; the antepenultimate fight in both cases.
    lda.w MK_LOST
    beq COR_orochi_go
    inc.b rng
    lda.b rng
    eor.b framecnt
    and #1
    bne COR_out
COR_orochi_go:
    lda #OROCHI_ID.b
    sta.b scr0

COR_place:
    lda.w G_MODE
    cmp #2
    beq COR_team
    ; single: replace the CPU side only
    lda.w C_HUMAN_SIDE
    bne COR_single_cpu1
    lda.b scr0
    sta.b sel2
    rts
COR_single_cpu1:
    lda.b scr0
    sta.b sel1
    rts

COR_team:
    lda.w C_HUMAN_SIDE
    bne COR_team_cpu1
    lda.w C_IDX
    cmp #4
    beq COR_trio2
    ; penultimate team: Orochi alone.  T_N2 = 1 makes the first member
    ; exchange decide the confrontation (TeamOrochiRoundFar), mirroring the
    ; one-round Orochi bout of SINGLE PLAY/SURVIVOR.
    lda.b scr0
    sta.w T_TEAM2
    lda #1
    sta.w T_N2
    rts
COR_trio2:
    jsr CampOrochiRand
    tax
    ldy #0
-   lda.l CampOrochiTrio,x
    sta.w T_TEAM2,y
    inx
    cpx #3
    bcc +
    ldx #0
+   iny
    cpy #3
    bcc -
    rts
COR_team_cpu1:
    lda.w C_IDX
    cmp #4
    beq COR_trio1
    lda.b scr0
    sta.w T_TEAM1
    lda #1
    sta.w T_N2
    rts
COR_trio1:
    jsr CampOrochiRand
    tax
    ldy #0
-   lda.l CampOrochiTrio,x
    sta.w T_TEAM1,y
    inx
    cpx #3
    bcc +
    ldx #0
+   iny
    cpy #3
    bcc -
    rts

; A = random 0..2 (rng ^ frame counter, folded).
CampOrochiRand:
    inc.b rng
    lda.b rng
    eor.b framecnt
COR_mod3:
    cmp #3
    bcc +
    sec
    sbc #3
    bra COR_mod3
+   rts

CampOrochiTrio:
    .db OROCHICH_ID, OROCHISH_ID, OROCHIYA_ID

; ---------------------------------------------------------------------------
;  Penultimate Orochi bout: ONE round decides the confrontation.
;  Unconditional: whenever Orochi is the CPU opponent in SINGLE PLAY or
;  SURVIVOR (TEAM PLAY reaches it through the lone-Orochi CPU team above),
;  a human round win ends the match and CampNext moves straight to the last
;  fight; a CPU round win ends the match as a defeat.  A draw scores nobody
;  and still plays the next round.  Carry set = the round ended the match, so
;  RoundEnd arms the match-over banner instead of scoring round 2.
; ---------------------------------------------------------------------------
Orochi1RoundFar:
    jsr Orochi1Round
    rtl

Orochi1Round:
    sep #$20
    .ACCU 8
    lda.w G_MODE
    cmp #1
    beq O1R_mode
    cmp #4
    bne O1R_no
O1R_mode:
    lda.w C_PVP                           ; opening human-vs-human bout: the
    bne O1R_no                            ;   Orochi rule is campaign-only
    lda.w C_HUMAN_SIDE
    bne O1R_cpu1
    lda.b sel2
    bra O1R_check
O1R_cpu1:
    lda.b sel1
O1R_check:
    cmp #OROCHI_ID.b
    bne O1R_no
    lda.b roundwin
    beq O1R_no
    lda.w C_HUMAN_SIDE
    inc a
    cmp.b roundwin
    beq O1R_human
    lda.w C_HUMAN_SIDE                    ; CPU took the only round
    bne O1R_cpu_p1
    stz.b wins1
    lda #2
    sta.b wins2
    bra O1R_done
O1R_cpu_p1:
    lda #2
    sta.b wins1
    stz.b wins2
    bra O1R_done
O1R_human:                                ; human took the only round
    lda.w C_HUMAN_SIDE
    bne O1R_human_p2
    lda #2
    sta.b wins1
    stz.b wins2
    bra O1R_done
O1R_human_p2:
    stz.b wins1
    lda #2
    sta.b wins2
O1R_done:
    sec
    rts
O1R_no:
    clc
    rts

; TEAM PLAY penultimate: the CPU team is a lone Orochi (T_N2 = 1), so the
; first member exchange decides.  When the human's member falls, bump its
; index past the trio so TeamRoundEnd reads the side as eliminated instead of
; handing over to the next member.  Index/DP untouched: A only.
TeamOrochiRoundFar:
    sep #$20
    .ACCU 8
    lda.w G_MODE
    cmp #2
    bne TOR_no
    lda.w T_N2
    cmp #1
    bne TOR_no
    lda.w C_HUMAN_SIDE
    bne TOR_cpu1
    lda.w T_TEAM2
    bra TOR_check
TOR_cpu1:
    lda.w T_TEAM1
TOR_check:
    cmp #OROCHI_ID.b
    bne TOR_no
    lda.b roundwin                        ; draw: no winner, keep the normal
    beq TOR_no                            ;   elimination flow
    lda.w C_HUMAN_SIDE
    inc a
    cmp.b roundwin
    beq TOR_no                            ; human took the exchange
    lda.w C_HUMAN_SIDE
    bne TOR_human_p2
    lda #3
    sta.w T_I1
    bra TOR_no
TOR_human_p2:
    lda #3
    sta.w T_I2
TOR_no:
    clc
    rtl


; A8 candidate, X16 pad offset -> A = replacement Orochi form, or $FF to keep
; the base fighter.  Called far from MkSelectFar (bank 122 is full); the
; hidden forms only exist with the MSU data file and for human picks.
OrochiPickFar:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    phx
    sta.b scr3
    lda.b msuok
    beq OPF_none
    cpx #0                                ; ARCADE keeps L = Orochi forms
    bne OPF_p2
    lda.b cpu1
    bra OPF_cpu
OPF_p2:
    lda.b cpu2
OPF_cpu:
    bne OPF_none
    lda.b scr3
    cmp #CHRIS_ID.b
    beq OPF_chris
    cmp #SHERMIE_ID.b
    beq OPF_shermie
    cmp #YASHIRO_ID.b
    beq OPF_yashiro
OPF_none:
    lda #$FF.b
OPF_out:
    plx
    plp
    rtl

OPF_chris:
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #(JOY_L|JOY_R).w
    cmp #(JOY_L|JOY_R).w
    sep #$20
    .ACCU 8
    bne OPF_chris_l
    lda.w ROSTER_MODE
    bne OPF_orochi                        ; SNESFEST: L+R = Orochi
OPF_chris_l:                              ; ARCADE L+R: L held -> O.Chris
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #JOY_L.w
    sep #$20
    .ACCU 8
    bne OPF_ochris
    bra OPF_none
OPF_orochi:
    lda #OROCHI_ID.b
    bra OPF_out
OPF_ochris:
    lda #OROCHICH_ID.b
    bra OPF_out

OPF_shermie:
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #JOY_L.w
    sep #$20
    .ACCU 8
    bne OPF_oshermie
    bra OPF_none
OPF_oshermie:
    lda #OROCHISH_ID.b
    bra OPF_out

OPF_yashiro:
    rep #$20
    .ACCU 16
    lda FP+F_JOY,x
    and #JOY_L.w
    sep #$20
    .ACCU 8
    bne OPF_oyashiro
    bra OPF_none
OPF_oyashiro:
    lda #OROCHIYA_ID.b
    bra OPF_out

; A8 candidate, X16 pad offset -> A final candidate.  Resolves every hidden
; pad-held form before MkSelectFar: Dr. Doom (L+R on Vega) and the Orochi
; forms (L on Chris/Shermie/Yashiro, L+R on Chris).  MkSelectFar saves the
; P1 SAFE1 latch and both helpers skip CPU sides and no-MSU runs, so every
; human select path (Single, Team, Team VS, Survivor, Practice, join) gets
; the same result without growing the full Fight or MrKarateCode banks.
HiddenPickNear:
    php
    sep #$20
    .ACCU 8
    rep #$10
    .INDEX 16
    phx
.IFDEF PVSNESLIB
    jsl MkDoomPickFar
.ENDIF
    pha
    jsl OrochiPickFar
    cmp #$FF.b
    beq HPK_keep
    sta.b scr2
    pla
    lda.b scr2
    bra HPK_done
HPK_keep:
    pla
HPK_done:
    plx
    plp
    rtl

; Near wrapper for the selection hook: X = pad offset from the side byte,
; A = replacement or $FF.  Updates scr5 directly so the caller only emits a
; 3-byte jsr (the Fight bank had 27 bytes too many).
OrochiPickNear:
    sep #$20
    .ACCU 8
    lda.b scr6
    beq +
    ldx #FP2OFS.w
    bra ++
+   ldx #0
++  lda.b scr5
    jsl OrochiPickFar
    cmp #$FF.b
    beq +
    sta.b scr5
+   rts

; ---------------------------------------------------------------------------
;  Orochi whiteout: full white stage background, 8-tick fades.
;  WHITEFX is set by MkCombatEnterFar when Orochi enters sids 85/86/59 and by
;  the Marokare projectile spawn (sids 87/88, total = hits*4 + 16).
;  The ramp is arithmetic (intensity = 4*diff, 4..28, then 31) rather than a
;  table: the table read returned garbage in the middle of the ramp here.
; ---------------------------------------------------------------------------
OrochiWhiteApplyFar:
    php
    sep #$20
    .ACCU 8
    .INDEX 8
    lda.l WHITEFX
    beq OWA_done
    dec a
    sta.l WHITEFX
    beq OWA_done
    cmp #8
    bcc OWA_fadeout
    lda.l WHITEFX_TOTAL
    sec
    sbc.l WHITEFX
    cmp #8
    bcs OWA_full
    asl a                               ; intensity = diff * 4 (4..28)
    asl a
    bra OWA_set
OWA_fadeout:
    asl a
    asl a
    bra OWA_set
OWA_full:
    lda #31
OWA_set:
    pha
    ora #$20
    sta.l COLDATA
    pla
    pha
    ora #$40
    sta.l COLDATA
    pla
    ora #$80
    sta.l COLDATA
    lda #$23
    sta.l CGADSUB
    lda #0
    sta.l CGWSEL
OWA_done:
    plp
    rtl

.ENDS

; ---------------------------------------------------------------------------
;  K2b: half-life projectile damage (bank 125 tail, after the Orochi block)
;  Called with jsl from the projectile hit path (Fight bank is full).
;  X = spark slot, scr4 = damage.  Projectiles flagged with bit 6 of SPK_ATTR
;  halve each successive contact (arcade flame: 17,8,4,1,1), floor 1.
; ---------------------------------------------------------------------------
.BASE $00
.BANK 125 SLOT 0
.ORGA $7700
.SECTION "ProjHalfLifeFar" FORCE
ProjHalfLifeFar:
    .ACCU 16
    .INDEX 16
    lda.w SPARKS+SPK_ATTR,x
    and #$0040.w
    beq PHL_out
    lda.w SPARKS+SPK_HCNT,x
    and #$00FF.w
    beq PHL_bump                       ; first contact: full damage
    cmp #6.w
    bcc +
    lda #6.w
+   sep #$20
    .ACCU 8
PHL_half:
    lsr scr4                           ; damage <= $7F, low byte only
    bne +
    inc scr4                           ; floor 1
+   dec a
    bne PHL_half
    rep #$20
    .ACCU 16
PHL_bump:
    sep #$20
    .ACCU 8
    inc.w SPARKS+SPK_HCNT,x
    rep #$20
    .ACCU 16
PHL_out:
    rtl
.ENDS

; ---------------------------------------------------------------------------
;  ComboDraw moved out of the Fight bank (it overflowed by 61 bytes with the
;  K2b hook).  Called with jsl from ComboBump/CB_check, so no caller changed.
; ---------------------------------------------------------------------------
.BASE $00
.BANK 125 SLOT 0
.ORGA $7300
.SECTION "ComboDrawFar" FORCE
ComboDraw:
    php
    rep #$10
    .INDEX 16
    sep #$20
    .ACCU 8
    lda combohit,x
    sta.w HUD_CB
    rep #$20
    .ACCU 16
    txa
    and #$00FF.w
    beq +
    lda #((7*32+16)*2).w                ; P2 erase base: cols 16..31
    bra ++
+   lda #((7*32+0)*2).w                 ; P1 erase base: cols 0..15
++  sta.w HUD_CB4
    ; erase this side's rows 7..9 first, so a shorter count leaves nothing
    tax
    ldy #48                             ; 3 rows x 16 cells
-   stz HUDMAP,x
    inx
    inx
    dey
    beq CBD_erased
    tya
    and #$000F.w
    bne -
    txa
    clc
    adc #32.w                           ; skip the other half of the row
    tax
    bra -
CBD_erased:
    lda.w HUD_CB
    and #$00FF.w
    cmp #2.w
    bcs +
    jmp CBD_dirty
+   cmp #100.w
    bcc +
    lda #99.w
+   ldy #0                              ; Y = tens, A = ones
-   cmp #10.w
    bcc +
    sbc #10.w
    iny
    bra -
+   phy                                 ; 3,s = tens (0 = one digit)
    pha                                 ; 1,s = ones  (WriteBlockW/CD_digit
                                        ;   use scr3..scr6 as scratch)
    ; RUSH start cell (row 8): P1 col 1; P2 col 21 (one digit) / 19 (two)
    lda.w HUD_CB4
    and #$0020.w                        ; P2 erase base has col 16 (=$20)
    beq +
    lda 3,s
    beq +++
    lda #((8*32+19)*2).w
    bra ++
+++ lda #((8*32+21)*2).w
    bra ++
+   lda #((8*32+1)*2).w
++  sta.w HUD_CB2
    sta scr0
    lda #HudRush.w
    sta scr2
    lda #:HudRush.w
    sta scr2+2
    jsl WriteBlockW
    rep #$20
    .ACCU 16
    lda.w HUD_CB2                       ; digits: row 7, 4 cells after RUSH
    sec
    sbc #(64-8).w
    sta scr5
    lda 3,s
    beq +
    ldx scr5
    jsl CD_digit
    rep #$20
    .ACCU 16
    lda scr5
    clc
    adc #4.w                            ; next 16 px digit
    sta scr5
+   lda 1,s
    ldx scr5
    jsl CD_digit
    rep #$20
    .ACCU 16
    lda scr5                            ; HITS: row 8, right after the digits
    clc
    adc #(64+4).w
    sta scr0
    pla                                 ; drop ones/tens
    pla
    lda #HudHits.w
    sta scr2
    lda #:HudHits.w
    sta scr2+2
    jsl WriteBlockW
CBD_dirty:
    sep #$20
    .ACCU 8
    lda huddirty
    ora #HUD_COMBO
    sta huddirty
    rep #$20
    .ACCU 16
    plp
    rtl

; Italic names at row 4.  scr0 = HUDMAP offset, scr2 = string (CHARSET
; indices).  The side comes from the column: left half = P1 (palette 3),
; right half = P2 (gradient palette 2).  CharPtr may clobber the scratch
; registers, so no flag is passed in.
.ENDS

; ---------------------------------------------------------------------------
;  CB_check moved out of the Fight bank (32 KiB overflow with the K2b hook).
;  ComboTick calls it with jsl now; it only touches DP and calls ComboDraw.
; ---------------------------------------------------------------------------
.BASE $00
.BANK 125 SLOT 0
.ORGA $7500
.SECTION "CBcheckFar" FORCE
CB_checkFar:                               ; X = fighter -> clear opponent's count
    lda FP+F_STATE,x
    and #$00FF.w
    cmp #S_HIT.w
    beq +
    cmp #S_DOWN.w                       ; still falling: it may be juggled
    bne CBK_seq
    lda FP+F_Y,x
    bne +
    bra ++
CBK_seq:
    cmp #S_VSHAKE.w
    bcc ++
    cmp #S_BLAND.w+1
    bcc +
++  sep #$20
    .ACCU 8
    txa
    eor #FP2OFS.b
    tax
    lda combohit,x
    beq +++
    lda combotmr,x                      ; victim out of a hit state: keep the
    bne ++++                            ;   count (and the display) through a
    lda #8.b                            ;   short grace, then erase
    sta combotmr,x
    bra +++
++++
    dec a
    sta combotmr,x
    bne +++
    stz combohit,x
    jsl ComboDraw
+++ rep #$20
    .ACCU 16
+   rtl                                 ; jsl/jml from fight.asm: 24-bit return
.ENDS

; ---------------------------------------------------------------------------
; Whole-region ("big") poses: a metasprite whose dmalen exceeds the 96-tile
; ping-pong page streams single-buffered into the fighter's full 256-tile
; OBJ area (Dr. Doom's composed win pose needs ~60 16x16 cells).  These
; helpers live in a SUPERFREE section so neither the Fight bank nor the
; fixed bank-126 upload window grows.
; ---------------------------------------------------------------------------
.BASE $C0
.SECTION "BigPoseCode" SUPERFREE
; A16 = dmalen, fofs = fighter offset.  Hide the previous metasprite at the
; start of a big-pose upload (its visible page is about to be overwritten)
; and mark F_BIGPG until a normal pose commits.  A normal pose after a big
; one also stays hidden while its tiles replace the shared region.
BigPosePrepFar:
    rep #$20
    .ACCU 16
    cmp #((PGOF*2)+1).w
    bcc BPP_normal
    sep #$20
    .ACCU 8
    ldx fofs
    lda #1.b
    sta FP+F_BIGPG,x
    bra BPP_hide
BPP_normal:
    sep #$20
    .ACCU 8
    ldx fofs
    lda FP+F_BIGPG,x
    beq BPP_done
BPP_hide:
    stz FP+F_META,x
    stz FP+F_META+1,x
BPP_done:
    rep #$20
    .ACCU 16
    rtl

; Called from SprDmaFar when a pose upload commits.  A = sprite dmalen.
; A big pose displays from tile base 0 (+256 on P2), frees the spark slots
; and cache that share the last 64 tiles, and keeps F_BIGPG set; a normal
; pose flips the 96-tile ping-pong page and clears F_BIGPG.
BigPoseCommitFar:
    rep #$30
    .ACCU 16
    .INDEX 16
    phy
    ldx fofs
    cmp #((PGOF*2)+1).w
    bcs BPC_big
    sep #$20
    .ACCU 8
    lda FP+F_TILEPG,x
    eor #$60.b
    sta FP+F_TILEPG,x
    stz FP+F_BIGPG,x
    bra BPC_done
BPC_big:
    sep #$20
    .ACCU 8
    stz FP+F_TILEPG,x                   ; big pose: tile base 0
    lda #1.b
    sta FP+F_BIGPG,x
    rep #$20
    .ACCU 16
    stz.w FX_CACHE                      ; big pose overwrote spark pages
    stz.w FX_CACHE+2
    stz.w FX_CACHEBANK
    stz.w FX_CACHEBANK+2
    stz.w SPARKS+SPK_ANIM
    stz.w SPARKS+SPK_ANIM+SPK_SIZE
BPC_done:
    ldx fofs
    ply
    rep #$20
    .ACCU 16
    rtl
.ENDS
.BASE $00
