#!/usr/bin/env python3
"""Only energy shots are translucent.

* objects, bodies and blades (PROJECTILE_SOLID_CLIPS) use OBJ palette 2 and
  leave the colour math off;
* melee moves that only carry an invisible travelling hitbox (Duck King's
  Head Spin) leave it off too, so a flashing body stays opaque;
* energy shots use OBJ palette 4 (6 in the second spark slot) and the
  additive blend, and a fighter that
  flashes meanwhile keeps the normal, unblended palette.

Usage: test_solid_projectile_headless.py [rom]   (the .sym sits beside it)
"""
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core
from test_counter_grab_headless import boot_select, enter_fight

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
F_X, F_STATE, F_PFX, FP2 = 0x4000, 0x4008, 0x403F, 0x40
SPARKS, SPK, OAM = 0x4200, 20, 0x1800
DOWN, RIGHT, LIGHT_P = 5, 7, 9
CGADSUB = 0x2131
SOLID = ("lucky:", "mai:", "choi:", "jason:", "lucia:", "cj:", "cj:2",
         "yuki:2", "rugal:2")
ENERGY = ("terry:", "terry:2", "kyo:", "iori:", "athena:", "ryu:", "king:",
          "chin:", "joe:")


def symbols(rom):
    out = {}
    for line in rom.with_suffix(".sym").read_text(errors="ignore").splitlines():
        part = line.split()
        if len(part) == 2 and part[1].endswith("Anim"):
            out[part[1]] = int(part[0].replace(":", ""), 16) & 0xFFFF
    return out


def ppu(core, reg):
    """Last value written to a PPU register, from the savestate."""
    state = bytes(core.save())
    at = state.index(b"FIL:032768:") + 11
    return state[at + reg]


def palettes(core):
    oam = bytes(core.ram[OAM:OAM + 512])
    return {(oam[i * 4 + 3] >> 1) & 7 for i in range(128)
            if oam[i * 4 + 1] < 0xE0}


def fire(core):
    core.put(F_X, 50 << 8)
    core.put(F_X + FP2, 225 << 8)
    core.step(20)
    for d in ((DOWN,), (DOWN, RIGHT), (RIGHT,)):
        core.buttons[0] = set(d)
        core.step(3)
    core.buttons[0] = {RIGHT, LIGHT_P}
    core.step(3)
    core.buttons[0] = set()
    for _ in range(60):
        if core.word(SPARKS + 4) and core.ram[SPARKS + 15] & 0x80:
            return
        core.step()
    raise AssertionError("no shot was fired")


def main():
    rom = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 \
        else ROOT / "kof98-snes.sfc"
    syms = symbols(rom)
    core = Core(CORE, rom)
    failed = []

    def check(name, ok, info):
        print("PASS" if ok else "FAIL", name, info, flush=True)
        if not ok:
            failed.append(name)

    try:
        select = boot_select(core)
        enter_fight(core, select, "duckking", "kyo")
        fire(core)
        core.ram[F_PFX] = 30
        core.step(3)
        assert core.ram[SPARKS + 15] & 0x80, "the hitbox shot ended too soon"
        math, pals = ppu(core, CGADSUB), palettes(core)
        check("duckking head spin", math == 0 and 5 in pals,
              f"CGADSUB=${math:02X} palettes={sorted(pals)}")

        enter_fight(core, select, "terry", "kyo")
        fire(core)
        base = core.save()
        for kind, clips in (("solid", SOLID), ("energy", ENERGY)):
            for clip in clips:
                name, alt = clip.split(":")
                core.load(base)
                slot = bytearray(core.ram[SPARKS:SPARKS + SPK])
                struct.pack_into("<HHH", slot, 0, 130, 130,
                                 syms[f"{name}ProjFx{alt}Anim"])
                slot[6], slot[7] = 0, 20            # frame, its ticks
                slot[8:12] = bytes(4)               # stands still
                slot[14] = 60
                core.ram[SPARKS:SPARKS + SPK] = slot
                core.ram[F_PFX] = 30
                core.step(4)
                math, pals = ppu(core, CGADSUB), palettes(core)
                if kind == "solid":
                    ok = math == 0 and 2 in pals and 4 not in pals
                else:
                    ok = math == 0x10 and 4 in pals and not pals & {3, 5}
                check(f"{kind} {name}{alt}", ok,
                      f"CGADSUB=${math:02X} palettes={sorted(pals)}")
    finally:
        core.close()
    if failed:
        raise SystemExit(f"{len(failed)} failed: {failed}")


if __name__ == "__main__":
    main()
