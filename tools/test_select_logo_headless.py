#!/usr/bin/env python3
"""Headless regression: THE KING OF FIGHTERS before the select, frame by frame.

1. Decodes the packets in the .msu and compares every picture with the arcade's
   (assets/arcade_hud/the_king_of_fighters, squeezed from 320 to 256 columns).
2. Opens the six modes in Snes9x, with both rosters, and compares the screen
   with those same pictures; no packet may wait or run past vblank.
3. START skips it to the same select screen, it plays again after a match and
   from YOU LOSE, and the game without a .msu still goes straight to the select.
"""
import argparse
import json
import os
import shutil
import struct
import sys
import tempfile
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/kof98_re")]
import build_select_logo_stream as logo  # noqa: E402
from calibration.headless import Core  # noqa: E402
from hud_extract import Pacote, rgb  # noqa: E402
from test_ending1_headless import ObjPpu  # noqa: E402
from test_opening_headless import (  # noqa: E402
    GS, OP_BEHIND, OP_HELD, OP_TICK, OP_VMAX, packets, screen)

MV_DEST, MV_STARTED = 0x8640, 0x8646
M_ITEM, TITLE_SEL, G_MODE, ROSTER = 0xF070, 0xF1CE, 0x10C0, 0xF1CC
SEL1, SEL2, LOCK1, LOCK2 = 0x1085, 0x1086, 0x108E, 0x108F
HP1, HP2, YL_SEL = 0x4010, 0x4050, 0x4FBA
START, DOWN = 3, 5
VIDEO, SELECT, MENU, TITLE, FIGHT, YOU_LOSE = 14, 5, 6, 0, 1, 12
# Row of the mode menu -> G_MODE.
MODES = {"SINGLE PLAY": (0, 1), "SINGLE VS": (1, 0), "TEAM PLAY": (2, 2),
         "TEAM VS": (3, 3), "SURVIVOR": (4, 4), "PRACTICE": (5, 5)}
WORST = 9.0                              # mean error out of 255 in any frame


def expected(blob, pacing):
    """The screen after each packet, checked against the arcade."""
    frames = []
    for _, n, im, pal in Pacote(str(ROOT / "assets/arcade_hud"),
                                "the_king_of_fighters").clipe("completa"):
        frames += [rgb(pal[im])] * n
    del frames[:logo.FIRST]
    todo = list(packets(blob))
    assert len(todo) == 1 + len(pacing) + len(frames)
    ppu, want, errors, k = ObjPpu(), [], [], 0
    for i, p in enumerate(todo):
        ppu.play(*p)
        want.append(ppu.picture() if any(p) or not want else want[-1])
        if not i:
            assert not want[-1].any(), "the set-up packet shows something"
            continue
        if i in pacing:
            continue
        ref, _ = logo.squeeze(frames[k], np.ones((224, 320), bool))
        got = np.stack([want[-1] >> s & 31 for s in (0, 5, 10)], -1) * (255 / 31)
        errors.append(abs(got - ref).mean())
        k += 1
    return want, errors


def wait(core, state, label, limit=4000):
    for _ in range(limit):
        if core.ram[GS] == state:
            return
        core.step()
    raise AssertionError(f"{label}: state {core.ram[GS]}, not {state}")


def tap(core, button, hold=4, rest=8):
    core.buttons[0] = {button}
    core.step(hold)
    core.buttons[0] = set()
    core.step(rest)


def to_menu(core, roster):
    """Title -> ARCADE or SNESFEST -> mode menu, with the pad only."""
    wait(core, VIDEO, "opening", 6000)
    core.step(30)
    tap(core, START)
    wait(core, TITLE, "title")
    core.step(60)
    tap(core, START)
    for _ in range(4):
        if core.ram[TITLE_SEL] == roster:
            break
        tap(core, DOWN)
    core.step(10)
    tap(core, START)
    wait(core, MENU, "mode menu")
    core.step(40)


def choose(core, row):
    for _ in range(12):
        if core.ram[M_ITEM] == row:
            break
        tap(core, DOWN)
    assert core.ram[M_ITEM] == row
    core.buttons[0] = {START}
    core.step(3)
    core.buttons[0] = set()


def watch(core, want, label):
    """From wherever it is to the select screen, comparing the animation."""
    wait(core, VIDEO, label, 6000)
    assert core.word(MV_DEST) == 1
    # Nothing but black from the menu to the first packet.
    dirty = 0
    while not core.word(MV_STARTED):
        core.step()
        dirty += int(screen(core).any())
        assert core.ram[GS] == VIDEO
    wrong, behind, last, total = [], 0, 0, 0
    while core.ram[GS] == VIDEO and total < len(want) + 200:
        tick = core.word(OP_TICK)
        behind = max(behind, core.word(OP_BEHIND))
        if tick != last and tick <= len(want):
            bad = int((screen(core) != want[tick - 1]).sum())
            if bad:
                wrong.append((tick - 1, bad))
        last = tick
        core.step()
        total += 1
    held, vmax = core.word(OP_HELD), core.word(OP_VMAX)
    assert last >= len(want) - 1, f"{label}: played {last} of {len(want)} packets"
    assert not wrong and not held and vmax <= 261 and not dirty, (
        f"{label}: {len(wrong)} wrong {wrong[:6]}, held {held}, line {vmax}, "
        f"{dirty} dirty")
    wait(core, SELECT, label, 200)
    return vmax


def settled(core):
    core.step(90)
    return screen(core)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--core",
                    default="/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    args = ap.parse_args()
    rom = args.rom.resolve()
    msu = rom.with_suffix(".msu").read_bytes()
    off, size = struct.unpack_from("<II", msu, 18)
    blob = msu[off:off + size]
    assert blob == logo.OUT.read_bytes(), "the .msu has another animation"
    want, errors = expected(
        blob, json.loads(logo.MANIFEST.read_text())["pacing_packets"])
    print(f"{len(want)} packets, {len(errors)} arcade frames, mean error up to "
          f"{max(errors):.1f}/255", flush=True)
    assert max(errors) < WORST, [round(e, 1) for e in errors]

    def boot(path=rom):
        core = Core(args.core, path)
        core.capture_video = True
        return core

    for roster, name in ((0, "ARCADE"), (1, "SNESFEST")):
        core = boot()
        try:
            to_menu(core, roster)
            assert core.ram[ROSTER] == roster
            menu = core.save()
            for mode, (row, value) in MODES.items():
                core.load(menu)
                core.buttons[0] = set()
                choose(core, row)
                vmax = watch(core, want, mode)
                assert core.ram[G_MODE] == value, core.ram[G_MODE]
                full = settled(core)
                core.load(menu)
                choose(core, row)
                wait(core, VIDEO, mode)
                while core.word(OP_TICK) < 40:
                    core.step()
                core.buttons[0] = {START}
                core.step(3)
                core.buttons[0] = set()
                wait(core, SELECT, f"{mode}: START", 200)
                assert core.word(OP_TICK) < 50, "START did not skip"
                # The backdrop scrolls: the state may change one frame apart.
                core.step(88)
                shots = []
                for _ in range(5):
                    shots.append(screen(core))
                    core.step()
                assert full.any() and any((full == s).all() for s in shots), (
                    f"{mode}: START leads to another select screen")
                print(f"PASS {name} {mode}: {len(want)} pictures, last line "
                      f"{vmax}, START skips to the same select", flush=True)
        finally:
            core.close()


    # It must play every time: after a SINGLE VS match, and when a beaten
    # player picks SELECT FIGHTER, with the CPU's side still locked.
    for row, loser, until, label in (
            (1, HP2, VIDEO, "after a match"), (0, HP1, YOU_LOSE, "YOU LOSE")):
        core = boot()
        try:
            to_menu(core, 0)
            choose(core, row)
            watch(core, want, "first visit")
            core.step(30)
            core.ram[SEL1], core.ram[SEL2] = 0, 1
            core.ram[LOCK1] = core.ram[LOCK2] = 1
            for _ in range(20000):
                if core.ram[GS] == until:
                    break
                if core.ram[GS] == FIGHT and core.word(loser):
                    core.put(loser, 0)
                core.step()
            if until == YOU_LOSE:
                assert core.ram[GS] == YOU_LOSE
                core.step(120)
                tap(core, DOWN, 10, 20)
                assert core.ram[YL_SEL] == 1
                tap(core, START)
            watch(core, want, label)
            if until == YOU_LOSE:
                core.step(30)
                assert (core.ram[LOCK1], core.ram[LOCK2]) == (0, 1), "CPU not locked"
            print(f"PASS plays again: {label}", flush=True)
        finally:
            core.close()

    with tempfile.TemporaryDirectory(dir=os.environ.get("TMPDIR")) as tmp:
        alone = Path(tmp) / "alone.sfc"
        shutil.copy(rom, alone)
        core = boot(alone)
        try:
            for _ in range(4000):
                assert core.ram[GS] != VIDEO, "video state without a .msu"
                if core.ram[GS] == MENU:
                    break
                if core.video_frames % 40 == 0:
                    tap(core, START)
                core.step()
            core.step(40)
            tap(core, START)
            for _ in range(600):
                assert core.ram[GS] != VIDEO, "video state without a .msu"
                if core.ram[GS] == SELECT:
                    break
                core.step()
            assert core.ram[GS] == SELECT and settled(core).any()
            print("PASS no .msu: straight to the select", flush=True)
        finally:
            core.close()
    print("select logo: PASS")


if __name__ == "__main__":
    main()
