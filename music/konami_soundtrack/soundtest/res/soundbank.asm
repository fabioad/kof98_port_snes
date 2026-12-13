;************************************************
; snesmod soundbank data                        *
; total size:     251672 bytes                  *
;************************************************

.include "hdr.asm"

.BANK 5
.SECTION "SOUNDBANK0" ; need dedicated bank(s)

SOUNDBANK__0:
.incbin "res/soundbank.bnk" read $8000
.ENDS

.BANK 6
.SECTION "SOUNDBANK1" ; need dedicated bank(s)

SOUNDBANK__1:
.incbin "res/soundbank.bnk" skip $8000 read $8000
.ENDS

.BANK 7
.SECTION "SOUNDBANK2" ; need dedicated bank(s)

SOUNDBANK__2:
.incbin "res/soundbank.bnk" skip $10000 read $8000
.ENDS

.BANK 8
.SECTION "SOUNDBANK3" ; need dedicated bank(s)

SOUNDBANK__3:
.incbin "res/soundbank.bnk" skip $18000 read $8000
.ENDS

.BANK 9
.SECTION "SOUNDBANK4" ; need dedicated bank(s)

SOUNDBANK__4:
.incbin "res/soundbank.bnk" skip $20000 read $8000
.ENDS

.BANK 10
.SECTION "SOUNDBANK5" ; need dedicated bank(s)

SOUNDBANK__5:
.incbin "res/soundbank.bnk" skip $28000 read $8000
.ENDS

.BANK 11
.SECTION "SOUNDBANK6" ; need dedicated bank(s)

SOUNDBANK__6:
.incbin "res/soundbank.bnk" skip $30000 read $8000
.ENDS

.BANK 12
.SECTION "SOUNDBANK7" ; need dedicated bank(s)

SOUNDBANK__7:
.incbin "res/soundbank.bnk" skip $38000
.ENDS

