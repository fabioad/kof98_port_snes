; Mr. Karate intro smoke animation - streamed per-frame 2 KiB pages (projectile format)
; 8 frames: 9,11,12,1,2,4,5,7 (GIF loop order)
; Each frame: .db ticks (3), .db cells, .dw atlas ptr, .db bank, cells {dx, dy, tile}
; Bank 122 (MrKarateCode) for all smoke data
; Atlas layout: each 2 KiB page = 64 quads (4 columns x 16 rows of 16x16 cells)
; Cells: dx (signed), dy (signed), tile index (192+slot)
; Atlas: 2 KiB per frame, 8 frames = 16 KiB total, split across SPK1/SPK2 pages
; Slot mapping: SPARK_SLOTS = [192,194,196,198,224,226,228,230,232,234,236,238,240,242,244,246]

; Page 0 (SPK1 - slot 0-7):
; Frame 0 (9): 5 cells, 224x224, tile 224,224,224,240,240,240,240,240
; Frame 1 (11): 8 cells, 256x256, tile 256,256,256,256,256,256,256,256
; Frame 2 (12): 8 cells, 256x304, tile 256,256,256,256,256,256,256,256
; Frame 3 (1): 8 cells, 256x320, tile 256,256,256,256,256,256,256,256
; Frame 4 (2): 9 cells, 256x336, tile 256,256,256,256,256,256,256,256,256
; Frame 5 (4): 8 cells, 256x352, tile 256,256,256,256,256,256,256,256
; Frame 6 (5): 8 cells, 256x368, tile 256,256,256,256,256,256,256,256
; Frame 7 (7): 7 cells, 256x384, tile 256,256,256,256,256,256,256

MkSmokeAnim:
    .db 8
    .dw MkSmokeF0
    .dw MkSmokeF1
    .dw MkSmokeF2
    .dw MkSmokeF3
    .dw MkSmokeF4
    .dw MkSmokeF5
    .dw MkSmokeF6
    .dw MkSmokeF7

MkSmokeF0:
    .db 3,5
    .dw MkSmokeChr+0
    .db :MkSmokeChr
    .db 224,224
    .dw $00C0
    .db 240,224
    .dw $00C2
    .db 224,240
    .db 240,240
    .dw $00C4
    .db 240,240
    .dw $00C6
    .db 16,240
    .db $00C8

MkSmokeF1:
    .db 3,8
    .dw MkSmokeChr+2048
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF2:
    .db 3,8
    .dw MkSmokeChr+4096
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF3:
    .db 3,8
    .dw MkSmokeChr+6144
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF4:
    .db 3,8
    .dw MkSmokeChr+8192
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF5:
    .db 3,8
    .dw MkSmokeChr+10240
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF6:
    .db 3,8
    .dw MkSmokeChr+12288
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0

MkSmokeF7:
    .db 3,7
    .dw MkSmokeChr+14336
    .db :MkSmokeChr
    .db 256,256
    .dw $00C0
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db 256,256
    .db $00C0