#!/usr/bin/env python3
"""Headless regression: the streamed ending1 is the arcade's, frame by frame.

1. Decodes the packets in the .msu and compares every picture with the frames
   extracted from the arcade (assets/ending_frames/ending_001_arcade/quadros).
2. Clears a campaign in Snes9x (--rom) and compares the screen with those same
   pictures; no packet may wait or run past vblank, and ending2 must follow
   without the helicopter still.
"""
import argparse
import csv
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import test_boss_intro_headless as boss  # noqa: E402
from calibration.headless import Core  # noqa: E402
from test_opening_headless import (  # noqa: E402
    GS, OP_BEHIND, OP_HELD, OP_TICK, OP_VMAX, Ppu, packets, screen)

FRAMES = ROOT / "assets/ending_frames/ending_001_arcade/quadros"
SX, SY, W, H = 48, 56, 160, 112
SETUP = 2                                # packets before the first frame
RATE = 60.0988 / 59.1856


class ObjPpu(Ppu):
    """Mode 1 with BG3 on top, plus 16x16 sprites."""

    def __init__(self):
        super().__init__()
        self.oam = np.zeros(544, np.uint8)
        self.oam[:512] = 0xE0

    def play(self, vram, cgram, regs):
        for dst, data in cgram:
            if dst & 0x8000:
                at = dst & 0x7FFF
                self.oam[at:at + len(data)] = np.frombuffer(data, np.uint8)
        super().play(vram, [r for r in cgram if not r[0] & 0x8000], regs)

    def tile(self, at, planes):
        raw = self.vram[at & 0xFFFF:][:planes * 8]
        px = np.zeros((8, 8), np.uint8)
        for p in range(planes):
            col = raw[(p >> 1) * 16 + (p & 1):][:16:2]
            px |= np.unpackbits(col[:, None], axis=1) << p
        return px

    def layer(self, bg):
        planes = 2 if bg == 2 else 4
        nba = self.reg.get(0x0B, 0) | self.reg.get(0x0C, 0) << 8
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
        return px, (cell >> 10 & 7) * (1 << planes) + px, cell >> 13 & 1

    def sprites(self):
        base = (self.reg.get(0x01, 0) & 7) << 14
        index = np.zeros((224, 256), np.uint16)
        prio = np.full((224, 256), -1, int)
        for n in reversed(range(128)):
            x, y, t, a = map(int, self.oam[n * 4:n * 4 + 4])
            hi = int(self.oam[512 + n // 4]) >> n % 4 * 2
            x -= (hi & 1) * 256
            size = 16 if hi & 2 else 8
            if y >= 224:
                continue
            t |= (a & 1) << 8
            px = np.block([[self.tile(base + (t + r * 16 + c) * 32, 4)
                            for c in range(size // 8)] for r in range(size // 8)])
            px = px[:, ::-1] if a & 0x40 else px
            px = px[::-1] if a & 0x80 else px
            for r in range(size):
                for c in np.nonzero(px[r])[0]:
                    if 0 <= x + c < 256 and y + r < 224:
                        index[y + r, x + c] = 128 + (a >> 1 & 7) * 16 + px[r, c]
                        prio[y + r, x + c] = a >> 4 & 3
        return index, prio

    def picture(self):
        on = self.reg.get(0x2C, 0)
        out = np.full((224, 256), self.cgram[0], np.uint16)
        obj, prio = self.sprites() if on & 16 else (None, None)
        none = np.zeros((224, 256), np.uint16), 0, 0
        bg = [self.layer(i) if on >> i & 1 else none for i in range(3)]

        def put(mask, index):
            nonlocal out
            out = np.where(mask, self.cgram[index], out)

        def sprites(p):
            if obj is not None:
                put(prio == p, obj)

        def tiles(i, p):
            put((bg[i][0] > 0) & (bg[i][2] == p), bg[i][1])

        tiles(2, 0), sprites(0), sprites(1), tiles(1, 0), tiles(0, 0)
        sprites(2), tiles(1, 1), tiles(0, 1), sprites(3), tiles(2, 1)
        return out


def arcade(name="americana"):
    """The arcade's RGB frames, 160 x 112, repeats included."""
    with open(FRAMES / f"{name}.csv", newline="") as f:
        for row in csv.DictReader(f):
            a = np.asarray(Image.open(FRAMES / name / f"{row['imagem']}.png")
                           .convert("RGB")).astype(int)
            for _ in range(int(row["dura"])):
                yield a


def differs(got, ref):
    """Pixels whose BGR555 colour is not the RGB one, rounded to 5 bits."""
    want = (ref * 31 + 127) // 255
    have = np.stack([got & 31, got >> 5 & 31, got >> 10 & 31], -1).astype(int)
    return int((abs(have - want).max(-1) > 0).sum())


def expected(blob):
    """The screen after each packet, checked against the arcade."""
    todo = list(packets(blob))
    skip, n, added = set(), 0, 0         # packets that only keep the tempo
    while n + added < len(todo):
        if n * (RATE - 1) + 0.5 - added >= 1:
            skip.add(n + added)
            added += 1
        n += 1
    ppu, want, bad, refs, frames = ObjPpu(), [], [], arcade(), 0
    for i, p in enumerate(todo):
        ppu.play(*p)
        want.append(ppu.picture() if any(p) else want[-1])
        if i < SETUP or i in skip:
            continue
        ref = next(refs, None)
        if ref is None:                  # the fade
            continue
        frames += 1
        inside = want[-1][SY:SY + H, SX:SX + W]
        n = differs(inside, ref)
        outside = int((want[-1] > 0).sum() - (inside > 0).sum())
        if n or outside:
            bad.append((frames - 1, n, outside))
    assert next(refs, None) is None, "the stream ends before the arcade's scene"
    assert not want[-1].any(), "the last packet is not black"
    return want, bad, frames


def in_rom(rom, core_path, want):
    """Beat Omega in Single Play and compare the whole scene with `want`."""
    done = []

    def scene(core):
        wrong, behind, last, total = [], 0, 0, 0
        while core.ram[GS] == 14 and total < len(want) + 60:
            tick = core.word(OP_TICK)
            behind = max(behind, core.word(OP_BEHIND))
            if tick != last:
                bad = int((screen(core) != want[tick - 1]).sum())
                if bad:
                    wrong.append((tick - 1, bad))
            last = tick
            core.step()
            total += 1
        held, vmax = core.word(OP_HELD), core.word(OP_VMAX)
        print(f"{total} frames, held {held}, last line {vmax}, "
              f"{len(wrong)} wrong pictures {wrong[:5]}", flush=True)
        assert last >= len(want) - 1, f"played {last} of {len(want)} packets"
        assert not wrong and not held and vmax <= 261
        black = 0
        while core.ram[boss.E_SCR] in (4, 5):     # 5: ending2's song loads
            core.step()
            black += int(screen(core).any())
        assert not black, f"{black} dirty frames between ending1 and ending2"
        assert core.ram[GS] == 8 and core.ram[boss.E_SCR] == 6, "helicopter still"
        done.append(True)

    def factory(*_args):
        core = Core(core_path, rom)
        core.capture_video = True
        return core

    original, boss.Core = boss.Core, factory
    try:
        boss.single_boss_intro(scene)
    finally:
        boss.Core = original
    assert done


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--core", default=boss.CORE)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    msu = args.rom.resolve().with_suffix(".msu").read_bytes()
    off, size = struct.unpack_from("<II", msu, 26)
    blob = msu[off:off + size]
    assert blob[:8] == b"KOFOPN1\0", "no ending1 in the .msu"
    want, bad, frames = expected(blob)
    print(f"{len(want)} packets, {frames} arcade frames, {len(bad)} differ {bad[:8]}",
          flush=True)
    assert not bad
    in_rom(args.rom.resolve(), args.core, want)
    print("ending1: PASS")


if __name__ == "__main__":
    main()
