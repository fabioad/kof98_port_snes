; ExHiROM boot trampolines.  CPU interrupt/reset vectors are fetched from
; $00:FFxx, which under ExHiROM maps to file bank 64 (the upper 4 MiB
; half).  All real code lives in the first half at $C0+, so these stubs
; sit in bank 64 (CPU $00:8000+ window) and JML to the actual handlers.

.MEMORYMAP
  SLOTSIZE $10000
  DEFAULTSLOT 0
  SLOT 0 $0000
  SLOT 1 $0 $2000
  SLOT 2 $2000 $E000
  SLOT 3 $0 $10000
  SLOT 4 $6000
.ENDME

.ROMBANKSIZE $10000
.ROMBANKS 128
.EXHIROM
.FASTROM
.BASE $C0

.BANK 64 SLOT 0
.ORGA $8000
.SECTION "Boot64" FORCE

StubReset:  jml tcc__start                    ; RESET
StubNMI:    jml FightNmi                      ; NMI (engine/fast_paths.asm)
StubEmpty:  rti                               ; COP/BRK/IRQ/ABORT

.ENDS

; .SNESHEADER also writes the vectors to file bank 0 ($C0:FFE0-FFFF), after
; the linker has placed the sections and without reserving the bytes: with a
; full bank 0 `main` landed there and the ROM died at boot (30/12/2026).
.BANK 0 SLOT 0
.ORGA $FFE0
.SECTION "Bank0Vectors" FORCE KEEP
    .DSB 32, 0
.ENDS
