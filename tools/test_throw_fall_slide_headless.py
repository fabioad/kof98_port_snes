#!/usr/bin/env python3
"""Thrown victims cannot be hit, and grounded knockdowns stop sliding.

Arcade reference (KOF '98 in MAME, tools/neogeo/umfe_probe.lua, 22/12/2026):

* a normal throw (Kyo and Saisyu, C and D) leaves the victim without a single
  hurt box from the grab until it stands up again;
* Saisyu's strong Oniyaki pushes a grounded victim 62 px and leaves it
  standing; from close range (30 px) the rising part hits again and launches
  it; a jumping victim is launched 118 px.  The port sent all to the wall.

Run after a PVSnesLib build:

    python3 tools/test_throw_fall_slide_headless.py [--rom kof98-snes.sfc]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
P1, P2 = 0x4000, 0x4040
X, Y, VX, VY, STATE, HP, INVUL = 0, 2, 4, 6, 8, 16, 62
S_HIT, S_DOWN, S_VTHROW = 9, 10, 77
CAMX = 0x1089
BTN_Y, BTN_X, UP, DOWN, LEFT, RIGHT = 1, 9, 4, 5, 6, 7

# Fighters whose own CNS never protected them during the throw's flight,
# plus two that always were.
VICTIMS = ("athena", "billy", "ralf", "yuri", "kyo", "terry")


def settle(core):
    core.buttons = [set(), set()]
    for _ in range(600):
        if all(core.ram[f + STATE] == 0 and core.word(f + Y) == 0
               for f in (P1, P2)):
            return
        core.step()
    raise AssertionError("fighters never settled")


def place(core, x1, x2):
    settle(core)
    core.put(P1 + X, x1 << 8)
    core.put(P2 + X, x2 << 8)
    core.put(P1 + HP, 200)
    core.put(P2 + HP, 200)
    core.step(20)


def throw(core):
    place(core, 110, 128)
    core.buttons[0] = {RIGHT, BTN_X}
    core.step(4)
    core.buttons[0] = set()
    for _ in range(300):
        if core.ram[P2 + STATE] == S_VTHROW:
            return
        core.step()
    raise AssertionError("the throw never released the victim")


def fall_frames(core):
    """Frames the victim of a normal throw spends in the air."""
    throw(core)
    for frames in range(300):
        if core.ram[P2 + STATE] != S_VTHROW:
            return frames
        core.step()
    return 300


def hit_in_flight(core):
    """Strong punch at a thrown victim held in reach; True if it lands."""
    throw(core)
    hp = core.word(P2 + HP)
    attacked = False
    for k in range(150):
        if core.ram[P2 + STATE] == S_VTHROW:
            x1 = core.word(P1 + X) >> 8
            core.put(P2 + X, (x1 + (24 if x1 < 130 else -24)) << 8)
            core.put(P2 + Y, 30 << 8)
            core.put(P2 + VX, 0)
            core.put(P2 + VY, 0)
        core.buttons[0] = {BTN_X} if k % 24 < 4 else set()
        core.step()
        attacked |= core.ram[P1 + STATE] in (6, 24)
        if core.word(P2 + HP) < hp:
            return True
    assert attacked, "the thrower never attacked: the check proves nothing"
    return False


def shot_on_wakeup(core):
    """Fireballs at every timing around the get-up.

    Returns (early, guarded): the hits that land before the tick on which the
    victim stands up, and whether holding back guards every one of them.  A
    shot that overlaps the victim as it stands is a legal meaty, but the
    victim must be able to guard it.
    """
    throw(core)
    while core.ram[P2 + STATE] != S_DOWN:
        core.step()
    start = core.save()
    core.buttons = [set(), set()]
    stand = 0                                    # tick on which it stands
    while core.ram[P2 + STATE] != 0:
        core.step()
        stand += 1
    early, guarded, landed = [], True, 0
    for hold_back in (False, True):
        for delay in range(0, 40, 2):
            core.load(start)
            right = core.word(P2 + X) > core.word(P1 + X)
            fwd = RIGHT if right else LEFT       # also P2's guard direction
            core.buttons = [set(), {fwd} if hold_back else set()]
            core.step(delay)
            tick, hp = delay, core.word(P2 + HP)
            for keys, n in (({DOWN}, 3), ({DOWN, fwd}, 3), ({fwd}, 2),
                            ({fwd, BTN_X}, 4), (set(), 60)):
                core.buttons[0] = keys
                for _ in range(n):
                    core.step()
                    tick += 1
                    if core.word(P2 + HP) < hp:
                        landed += not hold_back
                        if tick < stand:
                            early.append((delay, tick, stand))
                        if hold_back and core.ram[P2 + STATE] == S_HIT:
                            guarded = False
                        hp = core.word(P2 + HP)
    core.buttons = [set(), set()]
    assert landed, "no fireball ever landed: the check proves nothing"
    return early, guarded


def oniyaki(core, strong, jump, dist=40):
    """Returns (push in px, contacts, victim states seen)."""
    place(core, 60, 60 + dist)
    if jump:
        core.buttons[1] = {UP}
        core.step(14)
        core.buttons[1] = set()
    for keys in ({RIGHT}, {DOWN}, {DOWN, RIGHT}):
        core.buttons[0] = keys
        core.step(3)
    core.buttons[0] = {DOWN, RIGHT, BTN_X if strong else BTN_Y}
    core.step(4)
    core.buttons[0] = set()

    def at():
        """x da vitima no cenario: a camera acompanha os lutadores."""
        return (core.word(P2 + X) >> 8) + core.word(CAMX)

    x0, far, hits, states = at(), 0, 0, set()
    hp = core.word(P2 + HP)
    for _ in range(150):
        core.step()
        far = max(far, at() - x0)
        states.add(core.ram[P2 + STATE])
        if core.word(P2 + HP) < hp:
            hits += 1
            hp = core.word(P2 + HP)
    assert hits, "the Oniyaki whiffed"
    return far, hits, states


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()
    core = Core(args.core, Path(args.rom))
    fails = []

    def check(ok, label):
        print(("ok   " if ok else "FAIL ") + label, flush=True)
        if not ok:
            fails.append(label)

    try:
        select = boot_select(core)
        for victim in VICTIMS:
            enter_fight(core, select, "ralf", victim)
            core.ram[0x1091] = 0                 # P2 stays a human pad
            check(not hit_in_flight(core), f"{victim}: untouchable in a throw")
        falls = {}
        for victim in ("terry", "vice"):
            enter_fight(core, select, "ralf", victim)
            core.ram[0x1091] = 0
            falls[victim] = fall_frames(core)
        check(abs(falls["vice"] - falls["terry"]) <= 5,
              f"vice falls from a throw like the others {falls}")
        enter_fight(core, select, "terry", "athena")
        core.ram[0x1091] = 0
        early, guarded = shot_on_wakeup(core)
        check(not early, f"fireball never hits a rising victim {early[:3]}")
        check(guarded, "a fireball on the wake-up tick can be guarded")
        enter_fight(core, select, "saisyu", "kyo")
        core.ram[0x1091] = 0
        push, hits, states = oniyaki(core, True, False, dist=60)
        check(40 <= push <= 75, f"strong Oniyaki, grounded: {push} px "
                                "(arcade 62)")
        check(hits == 1 and S_DOWN not in states,
              f"strong Oniyaki at 60 px: {hits} hit, victim stays standing")
        push, hits, states = oniyaki(core, True, False, dist=24)
        check(hits == 2 and S_DOWN in states,
              f"strong Oniyaki up close: {hits} hits, the second launches")
        push, hits, _ = oniyaki(core, True, True)
        weak = oniyaki(core, False, True)[0]
        check(hits == 1 and abs(push - weak) <= 12 and push <= 130,
              f"strong Oniyaki, airborne: {push} px, {hits} hit, weak "
              f"{weak} px (arcade 118 for both)")
    finally:
        core.close()
    print("FAILED" if fails else "PASS")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
