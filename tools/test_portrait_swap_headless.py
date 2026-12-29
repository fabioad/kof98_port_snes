#!/usr/bin/env python3
"""TEAM PLAY: the HUD portraits must follow member swaps (P1 and P2).

TeamSwap uploads the 5x4 4bpp face into the BG2 overlay (VrDma).  With the
display on, those VMDATA writes were dropped, leaving the first member's
face on screen while only the palette changed.  The upload now runs under
forced blank, like PpuInit/StagePick.
"""
from pathlib import Path
import ctypes as C
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core
from capture_pair_headless import tap, wait

GS = 0x1020
SEL1, SEL2 = 0x1085, 0x1086
TI1, TI2 = 0x10C8, 0x10C9
M_ITEM = 0xF070
HP1, HP2 = 0x4010, 0x4050

# 4bpp faces on the BG2 overlay (see LoadPortraits): the 4x4 card shared with
# ORDER SELECT, then the fifth column.
BG2CHR = 0x4000
P1_TILE = 1
P2_TILE = 21
CARD_BYTES, EDGE_BYTES = 512, 128     # 4x4 + 1x4 4bpp tiles
FACE_BYTES = CARD_BYTES + EDGE_BYTES
P1_BYTE = (BG2CHR + P1_TILE * 16) * 2
P2_BYTE = (BG2CHR + P2_TILE * 16) * 2

CARDS = (ROOT / "build/gen_fight/order_portraits.chr").read_bytes()
EDGES = (ROOT / "build/gen_fight/portraits.chr").read_bytes()


def face(cid):
    """VRAM bytes of a fighter's 40x32 portrait."""
    return CARDS[cid * CARD_BYTES:(cid + 1) * CARD_BYTES] + \
        EDGES[cid * EDGE_BYTES:(cid + 1) * EDGE_BYTES]


def main():
    core = Core("/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so",
                ROOT / "kof98-snes.sfc")
    vram = (C.c_ubyte * core.lib.retro_get_memory_size(3)).from_address(
        core.lib.retro_get_memory_data(3))
    try:
        # Boot path differs with/without the .msu opening video: START through
        # whatever intro runs until the main menu is up.
        for _ in range(60):
            if core.ram[GS] == 6:
                break
            tap(core, 3)
        wait(core, lambda: core.ram[GS] == 6, "menu", 900)
        core.step(30)                        # the menu ignores START while loading
        core.ram[M_ITEM] = 2                     # TEAM PLAY
        tap(core, 3)
        wait(core, lambda: core.ram[GS] == 5, "team select")
        core.step(20)
        for _ in range(10):
            before = core.ram[0x10C7]
            core.buttons[0] = {8}
            core.step(3)
            core.buttons[0] = set()
            if core.ram[0x10C7] > before and core.ram[0x10C7] >= 3:
                break
            core.buttons[0] = {7}
            core.step(3)
            core.buttons[0] = set()
            core.step(8)
        wait(core, lambda: core.ram[GS] == 1, "fight", 6000)
        core.step(120)

        def check(tag):
            p1 = bytes(vram[P1_BYTE:P1_BYTE + FACE_BYTES])
            p2 = bytes(vram[P2_BYTE:P2_BYTE + FACE_BYTES])
            s1, s2 = core.ram[SEL1], core.ram[SEL2]
            assert p1 == face(s1), \
                f"{tag}: P1 portrait is not sel {s1}"
            assert p2 == face(s2), \
                f"{tag}: P2 portrait is not sel {s2}"
            print(f"  {tag}: P1 sel {s1} OK, P2 sel {s2} OK")
            return s1, s2

        p1_0, p2_0 = check("battle 1")
        core.put(HP2, 0)
        wait(core, lambda: core.ram[GS] == 0, "ko p2", 900)
        wait(core, lambda: core.ram[GS] == 1, "battle 2", 900)
        core.step(120)
        p1_1, p2_1 = check("after CPU swap")
        assert p2_1 != p2_0, "CPU portrait did not change"
        assert p1_1 == p1_0, "human portrait changed without a swap"
        core.put(HP1, 0)
        wait(core, lambda: core.ram[GS] == 0, "ko p1", 900)
        wait(core, lambda: core.ram[GS] == 1, "battle 3", 900)
        core.step(120)
        p1_2, p2_2 = check("after human swap")
        assert p1_2 != p1_1, "P1 portrait did not change"
        assert p2_2 == p2_1, "CPU portrait changed without a swap"
        print("PASS portraits follow P1 and P2 member swaps")
    finally:
        core.close()


if __name__ == "__main__":
    main()
