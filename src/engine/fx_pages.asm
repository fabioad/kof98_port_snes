; ---------------------------------------------------------------------------
; Effect pages and palettes of the two live spark slots.
;
; Each slot owns one 2 KiB OBJ page and, for energy shots, one OBJ palette:
;
;   slot 0   VRAM SPK1CHR   OBJ palette 4 (CGRAM 192, PROJ_OBJATTR)
;   slot 1   VRAM SPK2CHR   OBJ palette 6 (CGRAM 224, PROJ_OBJATTR2)
;
; Projectiles stream the page of their current frame.  The word right before
; a projectile frame record is the address of its 16 colours, in the bank of
; the clip.  Impact sparks and explods have one page per animation, named by
; the word right before the animation record; they draw with fixed palettes.
;
; Called under forced blank/vblank, before the OAM upload.  A page is only
; uploaded when it changes.  In/out: DBR $7E; clobbers A/X/Y; out A8.
; Lives outside the Fight bank, which is full.
; ---------------------------------------------------------------------------

; FX_CACHEBANK of an impact spark/explod page.  Projectile entries hold the
; ROM bank of their tiles ($C0 and up), so the two kinds never match.
.DEFINE FX_STATICBANK 1

.IFDEF PVSNESLIB
.BASE $C0
.BANK 31 SLOT 0
.ORG 0
.SECTION "FxPages" FREE
.ELSE
.BANK 126 SLOT 0
.SECTION "FxPages" FREE
.ENDIF
FxPrepareBoth:
    rep #$30
    .ACCU 16
    .INDEX 16
    stz sidx
    stz.w RT_FXUPLOAD
FXP_slot:
    lda sidx
    beq +
    lda #2.w
+   sta gk
    ldx sidx
    lda.w SPARKS+SPK_ANIM,x
    bne +
    jmp FXP_next
+   sta sptr
    stz scr5                            ; palette address: 0 = keep
    sep #$20
    .ACCU 8
    lda.w SPARKS+SPK_ATTR,x
    bmi FXP_projectile
    lda.w SPARKS+SPK_GRD,x
    cmp #$FF.b
    bne FXP_static
    lda.w SPARKS+SPK_GRD+1,x
    cmp #$12.b                          ; cosmetic stream (smoke, tornado)
    bcs FXP_projectile
FXP_static:
    lda tblbank
    sta sptr+2
    rep #$20
    .ACCU 16
    dec sptr
    dec sptr
    lda [sptr]                          ; page address
    sta scr0
    sta scr6
    ldy gk
    cmp.w FX_CACHE,y
    bne +
    lda.w FX_CACHEBANK,y
    and #$00FF.w
    cmp #FX_STATICBANK.w
    bne +
    jmp FXP_next
+   lda.w RT_FXUPLOAD                   ; one page per vblank: a cosmetic
    beq +                               ;   spark waits for the next one
    jmp FXP_next
+   lda #FX_STATICBANK.w
    sta scr1
    lda #(:SparkChr & $FF).w
    sta scr3
    jmp FXP_upload
FXP_projectile:
    .ACCU 8
    lda.w SPARKS+SPK_BANK,x
    sta sptr+2
    rep #$20
    .ACCU 16
    lda.w SPARKS+SPK_FIDX,x
    and #$00FF.w
    asl a
    inc a
    tay
    lda [sptr],y                        ; current frame record
    sta sptr
    sta scr6
    ldy #1
    lda [sptr],y
    and #$00FF.w
    bne +
    jmp FXP_next                        ; empty/missing projectile frame
+   ldy #2
    lda [sptr],y                        ; per-frame atlas pointer
    sta scr0
    ldy #4
    lda [sptr],y
    and #$00FF.w
    sta scr3                            ; atlas ROM bank
    sta scr1
    ldy gk
    lda scr6
    cmp.w FX_CACHE,y
    bne +
    lda.w FX_CACHEBANK,y
    and #$00FF.w
    cmp scr3
    bne +
    jmp FXP_next
    ; A flying projectile's page is never optional: DrawSparks emitted
    ; cells from this exact frame and the same presentation shows them, so
    ; it may use the second page (including two simultaneous projectiles).
    ; Cosmetic streams keep that right too.
+   lda.w SPARKS+SPK_GRD,x
    cmp #$12FF.w                        ; the smoke has no palette word: it
    bne +                               ;   draws with OBJ palette 7
    lda.w SPARKS+SPK_ATTR,x
    and #$0080.w
    beq FXP_upload
+   dec sptr
    dec sptr
    lda [sptr]
    sta scr5
FXP_upload:
    inc.w RT_FXUPLOAD
    ldy gk
    lda scr6
    sta.w FX_CACHE,y
    lda scr1
    sta.w FX_CACHEBANK,y
    lda scr5
    beq FXP_page
    ; The slot's palette first: CGRAM is the write that must not slip into
    ; the picture, where the HUD gradient HDMA moves CGADD on every line.
    sta.l $4362
    lda #$2200.w                        ; one register, $2122
    sta.l $4360
    lda #32.w
    sta.l $4365
    sep #$20
    .ACCU 8
    lda sptr+2
    sta.l $4364
    lda sidx
    beq +
    lda #32.b
+   clc
    adc #192.b
    sta.l CGADD
    lda #$40.b
    sta.l MDMAEN
    rep #$20
    .ACCU 16
FXP_page:
    lda #SPK1CHR.w
    ldx sidx
    beq +
    lda #SPK2CHR.w
+   sta.l VMADDL
    lda #$1801.w                        ; two registers, $2118/9
    sta.l $4360
    lda scr0
    sta.l $4362
    lda #2048.w
    sta.l $4365
    sep #$20
    .ACCU 8
    lda #$80.b
    sta.l VMAIN
    lda scr3
    sta.l $4364
    lda #$40.b
    sta.l MDMAEN
FXP_next:
    rep #$20
    .ACCU 16
    lda sidx
    clc
    adc #SPK_SIZE.w
    sta sidx
    cmp #SPK_SIZE*2
    bcs +
    jmp FXP_slot
+   sep #$20
    .ACCU 8
    rtl
.ENDS
