#!/usr/bin/env python3
"""Headless regression: the intro before the campaign's Rugal fight.

1. Decodes the packets and compares every picture with the frames extracted
   from the arcade (assets/rugal_intro/quadros).  --stream does only this, on
   assets/video/rugal_intro/rugal_intro.opn: no ROM needed.
2. In Snes9x (--rom): wins the sixth confrontation after losing a round, and
   compares the screen with those same pictures; no packet may wait or run past
   vblank, the song is ending1's, and Rugal's first round must follow.  START
   must skip it.  Without a lost round, Mr. Karate's scene takes its place.
"""
import argparse
import csv
import json
import struct
from pathlib import Path

import numpy as np
from PIL import Image

import test_boss_intro_headless as boss
from build_ending1_stream import colour
from calibration.headless import Core
from capture_pair_headless import tap
from test_ending1_headless import RATE, ObjPpu, differs
from test_opening_headless import (
    GS, OP_BEHIND, OP_HELD, OP_TICK, OP_VMAX, packets, screen)

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets/rugal_intro"
STREAM = ROOT / "assets/video/rugal_intro/rugal_intro.opn"
SX, SY, W, H = 48, 56, 160, 112
SETUP = json.loads(STREAM.with_name("manifest.json").read_text())["set_up_packets"]
MV_DEST = 0x8640
START = 3                                # libretro button
MK_LOST, MK_BOSS, MK_SEEN = 0xF1C0, 0xF1C1, 0xF1C2


def arcade():
    """The arcade's RGB frames, 160 x 112, and the colour around the window."""
    edge, edges = 0, []
    for step in json.loads((SRC / "cena/padrao.json").read_text())["trechos"]:
        for key in ("EF", "fundo") if not edges or "EF" in step.get("paletas", {}) else ():
            if key in step["paletas"]:
                edge = colour(int(step["paletas"][key][:4], 16))
                break
        edges += [edge] * step["dura"]
    t = 0
    with open(SRC / "quadros/padrao.csv", newline="") as f:
        for row in csv.DictReader(f):
            a = np.asarray(Image.open(SRC / f"quadros/padrao/{row['imagem']}.png")
                           .convert("RGB")).astype(int)
            for _ in range(int(row["dura"])):
                yield a, edges[t]
                t += 1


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
    around = np.ones((224, 256), bool)
    around[SY:SY + H, SX:SX + W] = False
    for i, p in enumerate(todo):
        ppu.play(*p)
        want.append(ppu.picture() if any(p) else want[-1])
        if i in skip:
            continue
        if i < SETUP + sum(s < SETUP for s in skip):
            assert not want[-1].any(), f"set-up packet {i} shows"
            continue
        ref = next(refs, None)
        if ref is None:                  # the fade
            continue
        frames += 1
        n = differs(want[-1][SY:SY + H, SX:SX + W], ref[0])
        outside = int((want[-1][around] != ref[1]).sum())
        if n or outside:
            bad.append((frames - 1, n, outside))
    assert next(refs, None) is None, "the stream ends before the arcade's scene"
    assert not want[-1].any(), "the last packet is not black"
    return want, bad, frames


def to_boss(core, lost):
    """Win the sixth confrontation of Single Play."""
    boss.start_single(core)
    core.ram[MK_LOST] = lost
    core.ram[boss.C_IDX], core.ram[boss.WINS1] = 5, 1
    core.put(boss.HP2, 0)


def until(core, test, limit, what):
    for _ in range(limit):
        if test():
            return
        core.step()
    raise AssertionError(f"{what}: gs {core.ram[GS]}")


def playing(core):
    return core.ram[GS] == 14 and core.word(MV_DEST) == 3


def fight(core):
    """Rugal's first round, reached from the intro."""
    until(core, lambda: core.ram[GS] == 1, 2400, "Rugal's round never starts")
    assert core.ram[boss.SEL2] == 3 and core.ram[boss.C_IDX] == 6
    assert core.ram[MK_SEEN] == 1 and not core.ram[MK_BOSS]


def in_rom(rom, core_path, want):
    core = Core(core_path, rom)
    core.capture_video = True
    try:
        to_boss(core, 1)
        until(core, lambda: playing(core) and core.word(OP_TICK), 3000, "no intro")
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
        fight(core)
        print("whole intro, then Rugal's round: ok", flush=True)
    finally:
        core.close()

    core = Core(core_path, rom)
    try:
        to_boss(core, 1)
        until(core, lambda: playing(core) and core.word(OP_TICK) > 200, 3000, "no intro")
        tap(core, START)
        until(core, lambda: core.ram[GS] != 14, 30, "START does not skip")
        fight(core)
        print("START skips it: ok", flush=True)
    finally:
        core.close()

    core = Core(core_path, rom)
    try:
        to_boss(core, 0)
        for _ in range(3000):
            assert not playing(core), "Rugal's intro on Mr. Karate's route"
            if core.ram[GS] == 16:
                break
            core.step()
        assert core.ram[GS] == 16 and core.ram[MK_BOSS], "Mr. Karate's scene never came"
        print("unbeaten: Mr. Karate's scene instead: ok", flush=True)
    finally:
        core.close()


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--core", default=boss.CORE)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--stream", action="store_true", help="only check the packets")
    args = ap.parse_args()
    if args.stream:
        blob = STREAM.read_bytes()
    else:
        msu = args.rom.resolve().with_suffix(".msu").read_bytes()
        off, size = struct.unpack_from("<II", msu, 34)
        blob = msu[off:off + size]
    assert blob[:8] == b"KOFOPN1\0", "no Rugal intro in the .msu"
    want, bad, frames = expected(blob)
    print(f"{len(want)} packets, {frames} arcade frames, {len(bad)} differ {bad[:8]}",
          flush=True)
    assert not bad
    if not args.stream:
        in_rom(args.rom.resolve(), args.core, want)
    print("rugal intro: PASS")


if __name__ == "__main__":
    main()
