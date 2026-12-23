#!/usr/bin/env python3
"""FIGHTER SCALE = SNES: poses reach the screen in time, with the right tiles.

Two CPU fighters play while every published pose is compared, byte for byte,
with the .msu stream it came from.  A pose must also not wait long: before
engine/bar_stage.asm each one took two to six frames and the short poses of
an attack were dropped (the animation looked frozen).

Run after a PVSnesLib build:

    python3 tools/test_snes_pose_rate_headless.py [name:name ...]
"""
import argparse
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                           # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
FSC_ON, GS, FRAMECNT = 0x58C9, 0x1020, 0x1024
F_HP, F_META, F_DMAREQ, F_TILEPG, F_CHAR = 16, 22, 24, 27, 44
SIDES = ((0x4000, 0x6000), (0x4040, 0x7000))    # WRAM, VRAM word base
DROPS = 0x51D2                                  # TEL_DROP_P1/P2
MAX_WAIT = 2.6                                  # mean frames per pose
PAIRS = ["kyo:iori", "ryu:ken", "clark:daimon", "robert:brian", "mary:yuri",
         "chang:billy"]


def slices(rom):
    """descriptor word -> .msu offset of the fighter's reduced set."""
    table = None
    for line in rom.with_suffix(".sym").read_text().splitlines():
        m = re.match(r"([0-9a-f]{8}) SnesCharTab$", line.strip())
        if m:
            table = int(m[1], 16) & 0xFFFFFF
    assert table, "SnesCharTab missing from the .sym file"
    data = rom.read_bytes()[table - 0xC00000:]
    rows = int(re.search(r"FSC_NROWS\s+(\d+)",
                         (ROOT / "build/gen_fight/snes_defs.inc").read_text())[1])
    word = lambda o: data[o] | data[o + 1] << 8         # noqa: E731
    return {word(i * 8): word(i * 8 + 6) * 32768 for i in range(rows)
            if word(i * 8 + 2) != 0xFFFF}


def play(core, msu, where, frames):
    import ctypes as C
    core.lib.retro_get_memory_data.restype = C.c_void_p
    vram = (C.c_ubyte * 65536).from_address(core.lib.retro_get_memory_data(3))
    waits, run, seen = [Counter(), Counter()], [0, 0], [None, None]
    drops = [core.word(DROPS + 2 * i) for i in (0, 1)]
    checked, lost, wrong = 0, 0, []
    last = core.ram[FRAMECNT]
    for frame in range(frames):
        for fp, _base in SIDES:
            core.ram[fp + F_HP] = max(core.ram[fp + F_HP], 100)
            core.put(fp + 48, 3000)
        core.step(1)
        if core.word(GS) & 255 != 1:
            break
        lost += core.ram[FRAMECNT] == last
        last = core.ram[FRAMECNT]
        for i, (fp, base) in enumerate(SIDES):
            if core.ram[fp + F_DMAREQ]:
                run[i] += 1
            elif run[i]:
                waits[i][run[i]] += 1
                run[i] = 0
            meta, page = core.word(fp + F_META), core.ram[fp + F_TILEPG]
            rec = 0x10000 + meta
            first, size = core.word(rec + 1), core.word(rec + 3)
            if (meta, page, first) == seen[i] or not meta:
                continue
            seen[i] = meta, page, first
            offset = where.get(core.word(fp + F_CHAR))
            if offset is None:
                continue
            want = msu[offset + first * 32:offset + first * 32 + size]
            at = base * 2 + page * 32
            got = bytes(vram[at:at + size])
            checked += 1
            if got != want:
                wrong.append((i + 1, frame, first,
                              sum(a != b for a, b in zip(got, want))))
    drops = [(core.word(DROPS + 2 * i) - drops[i]) & 0xFFFF for i in (0, 1)]
    return waits, drops, checked, lost, frame + 1, wrong


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pairs", nargs="*")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--frames", type=int, default=900)
    ap.add_argument("--max-wait", type=float, default=MAX_WAIT)
    args = ap.parse_args()
    msu = args.rom.with_suffix(".msu").read_bytes()
    where = slices(args.rom)
    core = Core(CORE, args.rom, None)
    core.fast = True
    select, bad = boot_select(core), 0
    try:
        for pair in args.pairs or PAIRS:
            names = pair.split(":")
            enter_fight(core, select, *names)
            assert core.ram[FSC_ON] == 1, "the ROM did not start in SNES"
            core.ram[0x1090] = core.ram[0x1091] = 1
            waits, drops, checked, lost, frames, wrong = play(
                core, msu, where, args.frames)
            assert checked > 20, f"{pair}: only {checked} poses published"
            if wrong:
                bad += len(wrong)
                print(f"FAIL {pair}: {len(wrong)} of {checked} poses with "
                      f"wrong tiles (side, frame, tile, bytes): {wrong[:4]}")
            for name, w, drop in zip(names, waits, drops):
                n = sum(w.values()) or 1
                mean = sum(k * v for k, v in w.items()) / n
                late = mean > args.max_wait
                bad += late
                print(f"{'FAIL' if late else 'ok  '} {name:14s} poses {n:4d} "
                      f"wait {mean:.2f} max {max(w, default=0):2d} "
                      f"dropped {drop:3d} lost frames {lost}/{frames}",
                      flush=True)
    finally:
        core.close()
    if bad:
        raise SystemExit(f"{bad} failures")
    print("PASS")


if __name__ == "__main__":
    main()
