#!/usr/bin/env python3
"""Check the port's hit/guard stun against KOF '98 UMFE.

tools/neogeo/umfe_measure.py measured the arcade in MAME: 11 ticks of
hitstop, then stun 11 (light) / 19 (heavy) on hit and 9 / 17 on guard, 21
for the CD on guard.  Here the victim's F_HTIMER is read when the global
hitstop (pausecnt) runs out -- the engine counts the stun from that tick.
"contact->idle" is the ticks until the victim leaves the hit/guard state
(hitstop + stun + 1, plus any lag frame), "jump" the old jump-based count.

    python3 tools/probe_hitstun_headless.py [--rom kof98-snes.sfc] [--char kyo]
    python3 tools/probe_hitstun_headless.py --specials --char iori
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
FP1, FP2 = 0x4000, 0x4040
F_X, F_Y, F_STATE, F_HP, F_HTIMER = 0, 2, 8, 16, 40
PAUSECNT = 0x1073                     # DP $73 (ENGINE_DP $1000): hitstop
S_HIT, S_AGUARD, S_GHIT = 9, 29, 30
B, Y, UP, DOWN, LEFT, RIGHT, A, X, R = 0, 1, 4, 5, 6, 7, 8, 9, 11
BTN = {"A": Y, "B": B, "C": X, "D": A, "CD": R}
# key -> (P1 buttons, distance, arcade class)
CASES = {
    "clA": ({Y}, 20, "L"), "clC": ({X}, 20, "H"),
    "farA": ({Y}, 52, "L"), "farB": ({B}, 52, "L"),
    "farC": ({X}, 52, "H"), "farD": ({A}, 52, "H"),
    "crA": ({DOWN, Y}, 36, "L"), "crB": ({DOWN, B}, 36, "L"),
    "crC": ({DOWN, X}, 36, "H"),
    "CD": ({R}, 48, "CD"),
}
# specials (--specials): motion steps (2 frames each, 3 on the last),
# distance and the expected F_HTIMER on guard after the pause -- the arcade
# total (tools/umfe_special_guard.json) minus the port's pause.  A guarded
# shot has no pause: its 28 ticks of blockstun are read one tick after the
# contact (27).  contact->idle is the arcade total, 28, in both cases.
# On hit the arcade totals are 30 for a grounded special (11 hitstop + 19)
# and 42 for a shot (no hitstop: PROJ_HIT_STUN 41, read at the contact).
QCF_A = [{DOWN}, {DOWN, RIGHT}, {RIGHT, Y}]
SPECIALS = {
    "kyo": {"623A": ([{RIGHT}, {DOWN}, {DOWN, RIGHT, Y}], 60, 20, None),
            "236A": (QCF_A, 60, 17, 19)},
    "iori": {"236A shot": (QCF_A, 150, 27, 41)},
    "terry": {"236A shot": (QCF_A, 150, 27, 41)},
}
# --super: the hitstop of every contact (pausecnt when it is set); the
# arcade (umfe_specials.py) stops 1-2 ticks per hit and 50 on the launch.
SUPERS = {"kyo": ("236236A", [{DOWN}, {DOWN, RIGHT}, {RIGHT}, {DOWN},
                              {DOWN, RIGHT}, {RIGHT}, {RIGHT, Y}], 60)}
F_POWER = 48
# KOF '98 UMFE stun after the 11-tick hitstop (arcade, umfe_measure.py)
TARGET = {("L", "hit"): 11, ("L", "guard"): 9, ("H", "hit"): 19,
          ("H", "guard"): 17, ("CD", "guard"): 21}


def place(core, dist):
    core.put(FP1 + F_X, (120 - dist // 2) << 8)
    core.put(FP2 + F_X, (120 + dist // 2) << 8)
    core.put(FP1 + F_HP, 200)
    core.put(FP2 + F_HP, 200)


def jump_latency(core):
    core.buttons = [set(), {UP}]
    for n in range(1, 40):
        core.step()
        if core.word(FP2 + F_Y):
            core.buttons = [set(), set()]
            core.step(60)
            return n
    raise AssertionError("P2 never jumped")


def measure(core, buttons, dist, guard):
    place(core, dist)
    core.buttons = [set(), {DOWN, RIGHT} if guard else set()]
    core.step(20)
    hp0 = core.word(FP2 + F_HP)
    if isinstance(buttons, list):       # motion: 2 frames a step, 3 last
        press = [b for st in buttons for b in (st, st)] + [buttons[-1]]
    else:                               # normal: held 2 frames
        press = [buttons, buttons]
    contact = stun = left = None
    for t in range(1, 160):
        core.buttons[0] = set(press[t - 1]) if t <= len(press) else set()
        core.step()
        st = core.ram[FP2 + F_STATE]
        if contact is None and st in (S_HIT, S_GHIT, S_AGUARD):
            contact = t
            core.buttons[1] = {UP}
            hit = core.word(FP2 + F_HP) < hp0 or st == S_HIT
            continue
        if contact is not None:
            if stun is None and core.ram[PAUSECNT] == 0:
                stun = core.word(FP2 + F_HTIMER)  # counted after the hitstop
            if left is None and st not in (S_HIT, S_GHIT, S_AGUARD):
                left = t - contact
        if contact is not None and core.word(FP2 + F_Y):
            core.buttons = [set(), set()]
            core.step(80)
            measure.extra = (stun, left)
            return t - contact, hit
    core.buttons = [set(), set()]
    core.step(80)
    return None, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--char", default="kyo")
    ap.add_argument("--victim", default="kyo")
    ap.add_argument("--specials", action="store_true",
                    help="guard the --char's SPECIALS instead of the normals")
    ap.add_argument("--close", action="store_true",
                    help="contact timing of the close vs far normals")
    ap.add_argument("--super", action="store_true",
                    help="hitstop of every contact of the --char's super")
    ap.add_argument("--step", type=int, default=2,
                    help="frames per direction of the --super motion")
    args = ap.parse_args()
    core = Core(args.core, args.rom)
    try:
        sel = boot_select(core)
        enter_fight(core, sel, args.char, args.victim)
        core.ram[0x1091] = 0                 # P2 is a human dummy
        lat = jump_latency(core)
        print(f"jump latency {lat}")
        bad = 0
        if args.specials:
            for key, (steps, dist, gwant, hwant) in \
                    SPECIALS[args.char].items():
                for guard, want in ((True, gwant), (False, hwant)):
                    mode = "guard" if guard else "hit"
                    n, hit = measure(core, steps, dist, guard)
                    if n is None:
                        print(f"{key:10} {mode:5} no contact")
                        bad += want is not None
                        continue
                    stun, leave = measure.extra
                    flag = "" if want in (None, stun) else \
                        f"  <- expected {want}"
                    bad += bool(flag)
                    print(f"{key:10} {mode:5} stun={stun} contact->idle="
                          f"{leave}{flag}")
            return 1 if bad else 0
        if args.close:
            # contact tick after the press: the close normal plays the far
            # sprites on the arcade close timing (Kyo C: 2 startup ticks in
            # the arcade, 4 on the clip, 12 on the far C)
            for key in ("clA", "farA", "clC", "farC"):
                buttons, dist, _cls = CASES[key]
                place(core, dist)
                core.buttons = [set(), set()]
                core.step(20)
                for t in range(1, 60):
                    core.buttons[0] = set(buttons) if t <= 2 else set()
                    core.step()
                    if core.ram[FP2 + F_STATE] == S_HIT:
                        print(f"{key:5} contact {t} ticks after the press")
                        break
                else:
                    print(f"{key:5} no contact")
                core.buttons = [set(), set()]
                core.step(90)
            return 0
        if args.super:
            name, steps, dist = SUPERS[args.char]
            place(core, dist)
            core.put(FP1 + F_POWER, 3000)
            core.buttons = [set(), set()]
            core.step(20)
            press = [b for st in steps[:-1] for b in [st] * args.step] + \
                [steps[-1]] * 2
            stops, prev, hp = [], 0, core.word(FP2 + F_HP)
            for t in range(1, 400):
                core.buttons[0] = set(press[t - 1]) if t <= len(press) \
                    else set()
                core.step()
                p = core.ram[PAUSECNT]
                if core.word(FP2 + F_HP) < hp and p:
                    stops.append(p)
                hp, prev = core.word(FP2 + F_HP), p
            print(f"{name}: pause per contact {stops}")
            return 0
        for key, (buttons, dist, cls) in CASES.items():
            for guard in (False, True):
                n, hit = measure(core, buttons, dist, guard)
                mode = "guard" if guard else "hit"
                if n is None:
                    print(f"{key:5} {mode:5} no contact")
                    continue
                stun, leave = measure.extra
                want = TARGET.get((cls, mode))
                flag = "" if want is None or want == stun else f"  <- UMFE {want}"
                bad += bool(flag)
                print(f"{key:5} {mode:5} stun={stun:3} contact->idle={leave:3} "
                      f"jump={n - lat + 1:3} ({'hit' if hit else 'guard'}){flag}")
        return 1 if bad else 0
    finally:
        core.close()


if __name__ == "__main__":
    sys.exit(main())
