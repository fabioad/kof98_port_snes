#!/usr/bin/env python3
"""Normal-throw tech (投げ外し) as in KOF '98 UMFE.

The UMFE wiki (w.atwiki.jp/kof98umfe, 共通テクニック): "通常投げでつかまれた
瞬間、4 or 6＋任意のボタン" -- at the instant of the grab, the stick back or
forward plus any button.  A button alone never breaks the hold (the port
used to tech on any plain A/B press, so the CPU's normals broke throws).

Kyo throws Kyo (6C); P2, a human pad, answers k ticks after the grab tick
(the grab's 8-tick hitstop included: presses there are latched).  P2 faces
left, so 4 (back) is RIGHT and 6 (forward) is LEFT.

    python3 tools/test_throw_tech_headless.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
FP1, FP2 = 0x4000, 0x4040
F_X, F_STATE, F_HP = 0, 8, 0x10
S_STAND, S_HIT, S_TSEQ, S_VTHROW = 0, 9, 75, 77
B, Y, LEFT, RIGHT, A, X, L, R = 0, 1, 6, 7, 8, 9, 10, 11
BACK, FWD = RIGHT, LEFT                  # P2 faces left

# name, P2 buttons, first tick after the grab, ticks held, teched?
CASES = (
    ("nothing", (), 0, 0, False),
    ("A alone", (Y,), 2, 2, False),
    ("B alone", (B,), 9, 2, False),
    ("C alone", (X,), 5, 2, False),
    ("D alone", (A,), 9, 2, False),
    ("4 alone", (BACK,), 2, 6, False),
    ("4A in the hitstop", (BACK, Y), 2, 2, True),
    ("6C in the hitstop", (FWD, X), 5, 2, True),
    ("4D after the hitstop", (BACK, A), 7, 2, True),
    ("6B on the last tick", (FWD, B), 8, 1, True),
    ("4+CD (R) in the hitstop", (BACK, R), 3, 2, True),
    ("4C one tick late", (BACK, X), 9, 2, False),
)
# stick released one tick before the button: no tech
SPLIT = (("4, then A without the stick", (BACK,), 1, 2, (Y,), 3, 2),)


def trial(core, buttons, start, ticks, later=(), start2=0, ticks2=0):
    core.put(FP1 + F_X, 100 << 8)
    core.put(FP2 + F_X, 122 << 8)
    core.put(FP1 + F_HP, 200)
    core.put(FP2 + F_HP, 200)
    core.buttons = [set(), set()]
    core.step(40)
    core.buttons[0] = {RIGHT, X}
    grab = None
    seen = set()
    for t in range(1, 120):
        if t == 3:
            core.buttons[0] = set()
        if grab is None and core.ram[FP1 + F_STATE] == S_TSEQ:
            grab = t
        if grab is not None:
            k = t - grab
            core.buttons[1] = set(buttons) if start <= k < start + ticks \
                else set(later) if start2 <= k < start2 + ticks2 else set()
        core.step()
        seen.add((core.ram[FP1 + F_STATE], core.ram[FP2 + F_STATE]))
    core.buttons = [set(), set()]
    core.step(60)
    if grab is None:
        return None
    thrown = any(v == S_VTHROW for _a, v in seen)
    teched = (S_STAND, S_HIT) in seen and not thrown
    return teched, 200 - core.word(FP2 + F_HP)


def main():
    core = Core(CORE, str(ROOT / "kof98-snes.sfc"))
    bad = 0
    try:
        sel = boot_select(core)
        enter_fight(core, sel, "kyo", "kyo")
        core.ram[0x1090] = 0                  # both pads human
        core.ram[0x1091] = 0
        core.step(30)
        cases = [(n, b, s, t, w, ()) for n, b, s, t, w in CASES]
        cases += [(n, b, s, t, False, (b2, s2, t2))
                  for n, b, s, t, b2, s2, t2 in SPLIT]
        for name, buttons, start, ticks, want, later in cases:
            got = trial(core, buttons, start, ticks, *later)
            if got is None:
                print(f"FAIL {name}: no grab")
                bad += 1
                continue
            teched, dmg = got
            ok = teched == want and (dmg == 0) == want
            bad += not ok
            print(f"{'PASS' if ok else 'FAIL'} {name}: "
                  f"{'tech' if teched else 'thrown'}, damage {dmg}")
    finally:
        core.close() if hasattr(core, "close") else None
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
