#!/usr/bin/env python3
"""Headless regression: the streamed opening plays exactly as encoded.

Runs the release ROM and its .msu in Snes9x through the whole opening, rebuilds
every picture from the packets and compares it with the screen.  Also checks
that no packet waits or runs past vblank, and that the title looks the same
after the full opening and after START.
"""
import argparse
import struct
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core  # noqa: E402

GS, OPENING, TITLE = 0x1020, 14, 0
OP_BEHIND, OP_HELD, OP_VMAX, OP_TICK = 0x865E, 0x8660, 0x8662, 0x8664
START = 3
RING = 16384


def packets(blob):
    pos = base = struct.unpack_from("<I", blob, 16)[0]

    def word(at):
        return struct.unpack_from("<H", blob, at)[0]

    while word(pos):
        if word(pos) == 0xFFFF:
            pos += RING - (pos - base) % RING
            continue
        at, runs = pos + 4, ([], [])
        for part in runs:
            while word(at):
                n = word(at)
                part.append((word(at + 2), blob[at + 4:at + 4 + n]))
                at += 4 + n
            at += 2
        regs = [tuple(blob[at + 2 + 2 * i:at + 4 + 2 * i]) for i in range(word(at))]
        yield runs[0], runs[1], regs
        pos += word(pos)


class Ppu:
    """The little of the PPU the opening uses: Modes 0 and 1, 32x32 maps."""

    def __init__(self):
        self.vram = np.zeros(65536, np.uint8)
        self.cgram = np.zeros(256, "<u2")
        self.reg, self.scroll = {}, {}

    def play(self, vram, cgram, regs):
        for dst, data in vram:
            self.vram[dst * 2:dst * 2 + len(data)] = np.frombuffer(data, np.uint8)
        for dst, data in cgram:
            self.cgram[dst:dst + len(data) // 2] = np.frombuffer(data, "<u2")
        for reg, value in regs:
            if 0x0D <= reg <= 0x14:
                self.scroll[reg] = (value << 8 | self.scroll.get(reg, 0) >> 8) & 0xFFFF
            else:
                self.reg[reg] = value

    def picture(self):
        """224 x 256 BGR555 words."""
        mode0 = self.reg.get(0x05, 1) & 7 == 0
        nba = self.reg.get(0x0B, 0) | self.reg.get(0x0C, 0) << 8
        out = np.full((224, 256), self.cgram[0], np.uint16)
        for bg in reversed(range(4)):
            if not self.reg.get(0x2C, 0) >> bg & 1:
                continue
            planes = 2 if mode0 or bg > 1 else 4
            x = np.arange(256) + self.scroll.get(0x0D + 2 * bg, 0) & 255
            y = (np.arange(1, 225) + self.scroll.get(0x0E + 2 * bg, 0) & 255)[:, None]
            at = (self.reg.get(0x07 + bg, 0) & 0xFC) << 9
            cell = self.vram[at:at + 2048].view("<u2").reshape(32, 32)[y >> 3, x >> 3]
            fx = np.where(cell & 0x4000, x & 7, 7 - (x & 7))
            fy = np.where(cell & 0x8000, 7 - (y & 7), y & 7)
            tile = ((nba >> 4 * bg & 15) * 0x2000
                    + (cell & 1023).astype(int) * 8 * planes + fy * 2)
            px = 0
            for p in range(planes):
                byte = self.vram[tile + (p >> 1) * 16 + (p & 1) & 0xFFFF]
                px = px | (byte >> fx & 1) << p
            index = (cell >> 10 & 7) * (1 << planes) + (bg * 32 if mode0 else 0) + px
            out = np.where(px > 0, self.cgram[index], out)
        return out


def screen(core):
    """The last frame as BGR555 words, 224 x 256."""
    w, h, pitch, data, fmt = core.last_frame
    assert fmt == 2, "expected RGB565"
    a = np.frombuffer(data, "<u2").reshape(h, pitch // 2)[:224, :w:w // 256]
    return (a >> 11 | (a >> 6 & 31) << 5 | (a & 31) << 10).astype(np.uint16)


def boot(args):
    core = Core(args.core, args.rom)
    core.capture_video = True
    until(core, OPENING, 6000)
    return core


def until(core, state, limit):
    for _ in range(limit):
        if core.ram[GS] == state:
            return
        core.step()
    raise AssertionError(f"state {state} never came: {core.ram[GS]}")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--core",
                    default="/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    args.rom = args.rom.resolve()

    msu = args.rom.with_suffix(".msu").read_bytes()
    off, size = struct.unpack_from("<II", msu, 10)
    blob = msu[off:off + size]
    assert blob[:8] == b"KOFOPN1\0", "no opening in the .msu"
    ppu, want = Ppu(), []
    for p in packets(blob):
        ppu.play(*p)
        want.append(ppu.picture())
    print(f"{len(want)} packets decoded", flush=True)

    core = boot(args)
    try:
        wrong, behind, last, total = [], 0, 0, 0
        while core.ram[GS] == OPENING and total < len(want) + 60:
            core.step()
            total += 1
            tick = core.word(OP_TICK)
            behind = max(behind, core.word(OP_BEHIND))
            if tick != last and tick < len(want):
                bad = int((screen(core) != want[tick - 1]).sum())
                if bad:
                    wrong.append((tick - 1, bad))
            last = tick
        held, vmax = core.word(OP_HELD), core.word(OP_VMAX)
        print(f"{total} frames, held {held}, last line {vmax}, "
              f"{len(wrong)} wrong pictures {wrong[:5]}")
        assert last == len(want), f"played {last} of {len(want)} packets"
        assert not wrong and not held and vmax <= 261
        until(core, TITLE, 60)
        core.step(60)
        full = screen(core)
    finally:
        core.close()

    core = boot(args)
    try:
        core.step(600)
        core.buttons[0] = {START}
        core.step(4)
        core.buttons[0] = set()
        until(core, TITLE, 60)
        core.step(60)
        assert (screen(core) == full).all(), "START leaves a different title"
    finally:
        core.close()
    print("opening: PASS")


if __name__ == "__main__":
    main()
