#!/usr/bin/env python3
"""OPTIONS battery save and FIGHTER SCALE = SNES.

* A cartridge that was never saved starts in SNES; LEVEL, LANGUAGE and FIGHTER
  SCALE survive a power cycle (the battery RAM is
  carried to a second, freshly booted core), and damaged battery RAM falls
  back to the defaults.
* Under SNES both fighters draw from the reduced set, stand at 87.8% of
  the arcade size with their feet on the same line, and their collision,
  push boxes and projectiles shrink with them.  ARCADE stays untouched.

Run after a PVSnesLib build:

    python3 tools/test_fighter_scale_headless.py [--shots DIR]
"""
import argparse
import ctypes as C
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import fighter_scale                                            # noqa: E402
from calibration.headless import ARCADE_SAVE, Core              # noqa: E402
from test_counter_grab_headless import (boot_select, enter_fight,  # noqa: E402
                                        tap, wait)

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
ROM = ROOT / "kof98-snes.sfc"
B, SELECT, START, UP, DOWN, LEFT, RIGHT, A, X, Y = 0, 2, 3, 4, 5, 6, 7, 8, 9, 1
GS = 0x1020
DIFFICULTY, Q_LANG, FSC_OPT, FSC_ON = 0x10ED, 0xF07F, 0x58C8, 0x58C9
OPT_ITEM = 0xF079
FP1, FP2 = 0x4000, 0x4040
F_STATE, F_HP = 8, 0x10
SPARKS, SPK_SIZE = 0x4200, 20


def sram(core):
    size = core.lib.retro_get_memory_size(0)
    data = core.lib.retro_get_memory_data(0)
    assert size and data, "the core sees no battery RAM"
    return (C.c_ubyte * size).from_address(data)


def open_core(saved=ARCADE_SAVE):
    return Core(CORE, ROM, saved)


def to_title(core):
    wait(core, lambda: core.word(GS) in (7, 14), "opening")
    if core.word(GS) == 14:
        tap(core, START)
    wait(core, lambda: core.word(GS) == 0, "title")
    core.step(60)


def to_options(core):
    to_title(core)
    tap(core, START)
    for _ in range(10):                 # ARCADE/SNESFEST chooser
        if core.word(GS) == 6:
            break
        core.step(20)
        if core.ram[0xF1CD] == 1:
            tap(core, START)
    wait(core, lambda: core.word(GS) == 6, "mode menu")
    core.ram[0xF070] = 6
    tap(core, START)
    wait(core, lambda: core.word(GS) == 11, "options")
    core.step(20)


def to_row(core, row):
    for _ in range(10):
        if core.ram[OPT_ITEM] == row:
            return
        tap(core, DOWN)
        core.step(20)
    raise AssertionError(f"options row {row} unreachable")


def set_scale_snes(core):
    to_options(core)
    to_row(core, 2)
    if not core.ram[FSC_ON]:
        tap(core, RIGHT)
    assert core.ram[FSC_ON] == 1, "FIGHTER SCALE did not switch to SNES"
    # back to the title-side flow: B leaves OPTIONS for the mode menu
    tap(core, B)
    wait(core, lambda: core.word(GS) == 6, "mode menu")


def select_from_menu(core, item=1):
    core.step(30)
    core.ram[0xF070] = item
    tap(core, START)
    wait(core, lambda: core.word(GS) == 5, "select")
    if item == 1:
        core.ram[0x1091] = 0
    core.step(10)
    return core.save()


def shot(core, path):
    from PIL import Image
    core.capture_video = True
    core.step(1)
    core.capture_video = False
    w, h, pitch, data, fmt = core.last_frame
    mode = ("BGRX", "RGB") if fmt == 1 else ("BGR;16", "RGB")
    raw = "BGRX" if fmt == 1 else "BGR;16"
    img = Image.frombytes("RGB", (w, h), data, "raw", raw, pitch)
    img.resize((w * 3, h * 3), Image.NEAREST).save(path)
    del mode


def test_save(shots):
    core = open_core(None)
    try:
        to_options(core)
        assert core.ram[DIFFICULTY] == 4 and core.ram[Q_LANG] == 0 \
            and core.ram[FSC_OPT] == core.ram[FSC_ON] == 1, \
            "power-on defaults changed"
        for _ in range(3):
            tap(core, RIGHT)
        to_row(core, 1)
        tap(core, RIGHT)
        to_row(core, 2)
        if shots:
            shot(core, shots / "options_snes.png")
        tap(core, RIGHT)
        if shots:
            shot(core, shots / "options_arcade.png")
        want = (7, 1, 0)
        got = (core.ram[DIFFICULTY], core.ram[Q_LANG], core.ram[FSC_OPT])
        assert got == want, f"options {got}, want {want}"
        # every row is reachable and EXIT leaves
        to_row(core, 5)
        tap(core, A)
        wait(core, lambda: core.word(GS) == 6, "mode menu after EXIT")
        battery = bytes(sram(core))
    finally:
        core.close()

    core = open_core(battery)
    try:
        to_title(core)
        got = (core.ram[DIFFICULTY], core.ram[Q_LANG], core.ram[FSC_OPT])
        assert got == want, f"after power cycle {got}, want {want}"
        assert core.ram[FSC_ON] == 0, "saved ARCADE scale not in effect"
    finally:
        core.close()
    print(f"PASS save: LEVEL/LANGUAGE/SCALE {want} survive a power cycle")

    # One damaged copy: the other one still holds the settings.
    hurt = bytearray(battery)
    hurt[5] ^= 0xFF
    core = open_core(bytes(hurt))
    try:
        to_title(core)
        assert core.ram[DIFFICULTY] == 7, "second copy not used"
    finally:
        core.close()
    # Both damaged (or a cartridge never saved): defaults.
    hurt[0x25] ^= 0xFF
    for blob in (bytes(hurt), b"\xff" * len(battery), bytes(len(battery))):
        core = open_core(blob)
        try:
            to_title(core)
            got = (core.ram[DIFFICULTY], core.ram[Q_LANG], core.ram[FSC_OPT])
            assert got == (4, 0, 1), f"damaged battery RAM gave {got}"
        finally:
            core.close()
    print("PASS save: damaged battery RAM falls back safely")


def extents(core, side):
    """(width, height, bottom) of one fighter from its live metasprite."""
    base = FP1 + side * 0x40
    meta = core.word(base + F_META)
    snes = core.ram[FSC_ON]
    assert meta, f"side {side}: no metasprite"
    if not snes:
        return None
    buf = 0x10000 + meta
    n = core.ram[buf]
    assert 0x4A00 <= meta < 0x4F00, f"side {side}: meta ${meta:04X}"
    s8 = lambda v: v - 256 if v > 127 else v          # noqa: E731
    xs, ys = [], []
    for i in range(n):
        p = buf + 9 + 4 * i
        size = 8 if core.ram[p + 3] & 0x80 else 16
        dx, dy = s8(core.ram[p]), s8(core.ram[p + 1])
        xs += [dx, dx + size]
        ys += [dy, dy + size]
    return max(xs) - min(xs), max(ys) - min(ys), max(ys)


def field(name):
    src = (ROOT / "src/engine/fight.asm").read_text()
    m = re.search(rf"^\.DEFINE {name}\s+(\d+)\b", src, re.M)
    assert m, name
    return int(m.group(1))


F_META = field("F_META")


def test_fight(shots):
    core = open_core()
    try:
        select = boot_select(core)
        enter_fight(core, select, "kyo", "iori")
        assert core.ram[FSC_ON] == 0
        if shots:
            shot(core, shots / "fight_arcade.png")
        assert core.word(0x58D8) == 0x1800, "ARCADE push box changed"
    finally:
        core.close()

    core = open_core()
    try:
        set_scale_snes(core)
        select = select_from_menu(core)
        for p1, p2 in (("kyo", "iori"), ("terry", "chang"), ("mai", "billy")):
            enter_fight(core, select, p1, p2)
            core.ram[0x1090] = core.ram[0x1091] = 0
            core.step(40)
            for side in (0, 1):
                w, h, bottom = extents(core, side)
                assert 40 <= h <= 120 and w <= 112, (p1, p2, side, w, h)
                assert -2 <= bottom <= 16, (p1, p2, side, "feet", bottom)
            if shots:
                shot(core, shots / f"fight_snes_{p1}_{p2}.png")
            print(f"PASS fight SNES: {p1} {extents(core, 0)} "
                  f"vs {p2} {extents(core, 1)}")

        # push boxes: holding forward stops 21 px from the opponent
        enter_fight(core, select, "kyo", "iori")
        core.ram[0x1090] = core.ram[0x1091] = 0
        core.put(FP1, 100 << 8)
        core.put(FP2, 150 << 8)
        core.buttons[0] = {RIGHT}
        core.step(60)
        core.buttons[0] = set()
        gap = (core.word(FP2) - core.word(FP1)) / 256
        assert 20 <= gap <= 23, f"SNES push gap {gap:.1f}"
        print(f"PASS push box: {gap:.1f} px between axes")

        # reach: a standing strong punch must whiff where only the arcade
        # box would connect, and connect up close
        for dist, hit in ((24, True), (90, False)):
            core.load(select)
            enter_fight(core, select, "kyo", "iori")
            core.ram[0x1090] = core.ram[0x1091] = 0
            core.put(FP1, 90 << 8)
            core.put(FP2, (90 + dist) << 8)
            core.put(FP2 + F_HP, 200)
            core.step(4)
            core.buttons[0] = {X}
            core.step(3)
            core.buttons[0] = set()
            core.step(50)
            landed = core.word(FP2 + F_HP) < 200
            assert landed == hit, f"strong punch at {dist}px: hit={landed}"
        print("PASS hitbox: strong punch lands at 24 px, whiffs at 90 px")
    finally:
        core.close()


def test_expand():
    """The WRAM expansion in fighter_scale.asm must match expand()."""
    core = open_core()
    try:
        set_scale_snes(core)
        select = select_from_menu(core)
        enter_fight(core, select, "kyo", "iori")
        core.ram[0x1090] = core.ram[0x1091] = 0
        banks = (ROOT / "build/gen_fight/snes_banks.inc").read_text()
        recs = {}
        for name in ("kyo", "iori"):
            body = banks.split(f"{name}SnesRec:\n")[1].split(".ENDS")[0]
            recs[name] = {
                fighter_scale.expand(bytes(
                    int(v, 16) for v in re.findall(r"\$([0-9A-F]{2})", line)))
                for line in body.splitlines() if ".db" in line}
        seen = set()
        for tick in range(600):
            if tick % 40 == 0:
                core.buttons[0] = {(X, A, Y, B)[(tick // 40) % 4]}
            elif tick % 40 == 4:
                core.buttons[0] = {RIGHT} if tick % 80 < 40 else {DOWN}
            core.step()
            for side, name in ((0, "kyo"), (1, "iori")):
                meta = core.word(FP1 + side * 0x40 + F_META)
                if not meta:
                    continue
                buf = 0x10000 + meta
                n = core.ram[buf]
                got = bytearray(core.ram[buf:buf + 9 + 4 * n])
                got[5:9] = bytes(4)         # run-time key, see FscPrepFar
                got = bytes(got)
                assert got in recs[name], (
                    f"{name}: metasprite ${meta:04X} is not a generated pose")
                seen.add(got)
        assert len(seen) > 12, f"only {len(seen)} poses exercised"
        print(f"PASS expansion: {len(seen)} live poses match the generator")
    finally:
        core.close()


def test_record_encoding():
    """pack_sprite()/expand(): narrow and wide 8x8 record forms.

    Poses up to eight cells wide store each 8x8 offset in one byte
    (``hx | hy << 4``); wider poses keep the two-byte form and flag it in
    bit 7 of ``top``.  The wide path is what the ROM decoder reads for the
    supers, so it must stay lossless and self-terminating.
    """
    import random
    rng = random.Random(7)
    wide_seen = narrow_seen = 0
    for w, h, dense in ((32, 32, False), (64, 48, False), (96, 64, False),
                        (144, 32, False), (160, 64, False), (192, 48, False),
                        (64, 64, True)):
        pix = bytearray(w * h)
        if dense:
            for y in range(h):
                for x in range(w):
                    if rng.random() < 0.04:
                        pix[y * w + x] = rng.randrange(1, 16)
        else:
            # One pixel per 16x16 cell: every cell is a single 8x8 quadrant,
            # so the packer keeps the compact cell list all the way to the
            # right edge and the record has to choose the wide form.
            for cy in range(0, h, 16):
                for cx in range(0, w, 16):
                    pix[(cy + 1) * w + cx + 1] = 5
        data, (head, tail), lost = fighter_scale.pack_sprite(
            pix, w, h, w // 2, h - 8)
        rec = head + (0).to_bytes(2, "little") + tail   # first tile word
        out = fighter_scale.expand(rec)
        nb, ns = rec[0], rec[1]
        assert len(out) == 9 + 4 * (nb + ns), (w, h, len(out), nb, ns)
        assert len(data) <= 96 * 32
        if rec[4] & 0x80:
            wide_seen += 1
        else:
            narrow_seen += 1
    assert narrow_seen and wide_seen, (narrow_seen, wide_seen)
    print(f"PASS record encoding: {narrow_seen} narrow / {wide_seen} wide")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--rom", type=Path, default=ROM)
    ap.add_argument("--shots", type=Path)
    args = ap.parse_args()
    CORE, ROM = args.core, args.rom
    if args.shots:
        args.shots.mkdir(parents=True, exist_ok=True)
    test_record_encoding()
    test_save(args.shots)
    test_fight(args.shots)
    test_expand()
    print("PASS fighter scale")
