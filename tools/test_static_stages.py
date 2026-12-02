#!/usr/bin/env python3
"""Exercise every stage of a static test ROM and assert BG1 does not animate.

This is intentionally outside the repo's regression suite while the arcade
static build is a throw-away experiment.  It boots a ROM copy whose free-VS
stage pick is pinned, enters SINGLE VS with Kyo x Iori, waits through the
intro and then samples BG1 CHR/tilemap for ten fighter-motion windows plus
two 240-frame idles.

With every v2 clip disabled, BG1 CHR must stay byte-identical and the BG1
tilemap may only be written during forced blank by StagePick itself; after
the fight is visible both must remain frozen for all ten stages.
"""
from pathlib import Path
import ctypes as C
import re
import shutil
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core
from capture_pair_headless import tap, wait

CORE = Path("/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so")
SYM_BIAS = 0xC00000
VRAM_ID = 3
# BG1CHR: tiles at VRAM word $0000-$1FFF = bytes $0000-$3FFF (16 KiB)
# BG1MAP: map at VRAM word $4800-$4FFF = bytes $9000-$9FFF (4 KiB for 64x32)
BG1CHR = (0x0000, 0x4000)              # bytes
BG1MAP = (0x9000, 0xA000)              # bytes (word $4800 << 1)


def pinned_rom(src_rom, symfile, src_msu, tmpdir, stage, msu_name):
    """Copy src_rom and force CampStage's random immediate to `stage`."""
    symbols = Path(symfile).read_text()
    match = re.search(r"^([0-9a-fA-F]+) MkCampStageFar$", symbols, re.M)
    if not match:
        match = re.search(r"^([0-9a-fA-F]+) CampStage$", symbols, re.M)
    if not match:
        raise AssertionError("CampStage missing from symbol file")
    address = int(match.group(1), 16)
    start = address - SYM_BIAS if address >= SYM_BIAS else address
    data = bytearray(Path(src_rom).read_bytes())
    pos = data.find(bytes((0xA9, 0xFF)), start, start + 80)
    if pos < 0:
        raise AssertionError("StagePick random immediate not found")
    assert 0 <= stage < 10
    data[pos + 1] = stage
    rom = tmpdir / f"{msu_name}.sfc"
    rom.write_bytes(data)
    if Path(src_msu).exists():
        msu = tmpdir / f"{msu_name}.msu"
        try:
            msu.symlink_to(Path(src_msu).resolve())
        except OSError:
            shutil.copyfile(src_msu, msu)
    return rom


def enter_fight(core):
    """SINGLE VS, Kyo vs Iori, human-controlled; leave at fight start."""
    for _ in range(80):
        if core.ram[0x1020] == 6:
            break
        tap(core, 3)
    wait(core, lambda: core.ram[0x1020] == 6, "mode menu")
    core.ram[0xF070] = 1                 # SINGLE VS
    for _ in range(30):
        tap(core, 3)
        for _ in range(20):
            if core.ram[0x1020] == 5:
                break
            core.step()
        if core.ram[0x1020] == 5:
            break
    wait(core, lambda: core.ram[0x1020] == 5, "select")
    core.ram[0x1085] = 0                 # Kyo
    core.ram[0x1086] = 1                 # Iori
    core.ram[0x108E] = 1
    core.ram[0x108F] = 1
    core.ram[0x1090] = 0
    core.ram[0x1091] = 0
    core.step()
    wait(core, lambda: core.ram[0x1020] == 1, "fight")


def sample_stage(core, stage, vram):
    assert core.ram[0x1087] == stage, (core.ram[0x1087], stage)
    wait(core, lambda: core.word(0x4008) == 0 and core.word(0x4048) == 0,
         "idle", limit=1800)
    core.step(60)
    base_chr = bytes(vram[BG1CHR[0]:BG1CHR[1]])
    base_map = bytes(vram[BG1MAP[0]:BG1MAP[1]])
    checks = 0
    moved = set()
    for round_no in range(10):
        # Alternate hard lateral motion with a pure idle span.  This makes
        # camx sweep the 512px stage without depending on hits/AI.
        if round_no % 2 == 0:
            for frame in range(90):
                core.buttons = [{7}, {6}] if frame < 60 else [set(), set()]
                core.step()
                if bytes(vram[BG1CHR[0]:BG1CHR[1]]) != base_chr:
                    raise AssertionError(f"stage {stage}: BG1 CHR animated")
                if bytes(vram[BG1MAP[0]:BG1MAP[1]]) != base_map:
                    raise AssertionError(f"stage {stage}: BG1 map animated")
                checks += 1
        else:
            for _ in range(240):
                core.step()
                if bytes(vram[BG1CHR[0]:BG1CHR[1]]) != base_chr:
                    raise AssertionError(f"stage {stage}: BG1 CHR animated")
                if bytes(vram[BG1MAP[0]:BG1MAP[1]]) != base_map:
                    raise AssertionError(f"stage {stage}: BG1 map animated")
                checks += 1
        moved.add(core.word(0x1089))
    core.buttons = [set(), set()]
    return {"checks": checks, "camx_values": sorted(moved)}


def main():
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--rom", default=str(ROOT / "build/kof98-arcade-static/kof98-snes.sfc"))
    parser.add_argument("--msu", default=None)
    parser.add_argument("--sym", default=str(ROOT / "build/kof98-arcade-static/kof98-snes.symfull"))
    parser.add_argument("--stages", default="0-9")
    parser.add_argument("--output", default=None)
    args = parser.parse_args()
    msu = args.msu or str(Path(args.rom).with_suffix(".msu"))
    if not CORE.exists():
        raise SystemExit(f"missing libretro core: {CORE}")
    wanted = set()
    for part in args.stages.split(","):
        if "-" in part:
            lo, hi = map(int, part.split("-", 1))
            wanted.update(range(lo, hi + 1))
        else:
            wanted.add(int(part))

    report = {"rom": args.rom, "msu": msu, "stages": {}}
    with tempfile.TemporaryDirectory(prefix="static-stages-", dir="/tmp/opencode") as td:
        tmpdir = Path(td)
        for stage in sorted(wanted):
            rom = pinned_rom(args.rom, args.sym, msu, tmpdir,
                             stage, f"stage{stage}-static")
            core = Core(CORE, rom)
            try:
                vram_size = core.lib.retro_get_memory_size(VRAM_ID)
                vram_ptr = core.lib.retro_get_memory_data(VRAM_ID)
                if vram_size != 65536 or not vram_ptr:
                    raise AssertionError("libretro VRAM unavailable")
                vram = (C.c_ubyte * vram_size).from_address(vram_ptr)
                enter_fight(core)
                report["stages"][str(stage)] = sample_stage(core, stage, vram)
                print(f"stage {stage}: static PASS "
                      f"({report['stages'][str(stage)]['checks']} VRAM samples, "
                      f"camx={report['stages'][str(stage)]['camx_values']})")
            finally:
                core.close()
    if args.output:
        import json
        Path(args.output).write_text(json.dumps(report, indent=2) + "\n")
    print("static stages: PASS")


if __name__ == "__main__":
    main()
