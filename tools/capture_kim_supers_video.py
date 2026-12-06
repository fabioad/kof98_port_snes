#!/usr/bin/env python3
"""Record Kim Kaphwan's supers and their MAX versions (vs Kyo, game audio).

Takes, each preceded by a title card with the move name and command:
  MAX MODE activation (Y+X+B), then for every super the normal and the MAX
  version (MAX mode switched on in the take with Y+X+B):
    Houou Kyaku          QCB QCB + B   / + B+A  (MAX)
    Houou Hiten Kyaku    QCF QCF + B   / + B+A  (MAX)
    Hou'oh Tenbu Kyaku   in the air, HCF HCB + B / + B+A (MAX)

Runs headless through the libretro Snes9x core with scripted pad input and
the 3x recorder from capture_v202_video.py.

    python3 tools/capture_kim_supers_video.py [--out work/videos/kim_supers.mp4]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                              # noqa: E402
from capture_v202_video import (CORE, P1, STATE, HP, POWER,      # noqa: E402
                                DOWN, LEFT, RIGHT, Y, X, B, A, Recorder)
from test_counter_grab_headless import boot_select, enter_fight    # noqa: E402

UP = 4
P2 = P1 + 0x40
QCB = [(DOWN,), (DOWN, LEFT), (LEFT,)]
QCF = [(DOWN,), (DOWN, RIGHT), (RIGHT,)]
HCF_HCB = [(DOWN,), (DOWN, RIGHT), (RIGHT,), (DOWN, RIGHT), (DOWN,),
           (DOWN, LEFT), (LEFT,)]


def motion(core, seq, buttons, hold=2):
    for d in seq:
        core.buttons[0] = set(d)
        core.step(hold)
    core.buttons[0] = set(seq[-1]) | set(buttons)
    core.step(2)
    core.buttons[0] = set()


def max_mode(core):
    """Y+X+B: MAX activation flash.  The take then tops the gauge back up so
    the MAX super (about three stocks here) can follow straight away."""
    core.buttons[0] = {Y, X, B}
    core.step(3)
    core.buttons[0] = set()
    core.step(70)
    core.put(POWER, 3000)
    core.step(10)


def take(rec, core, select, x2=108):
    enter_fight(core, select, "kim", "kyo")
    core.put(P1, 80 << 8)
    core.put(P2, x2 << 8)
    core.put(POWER, 3000)
    rec.on = True
    core.step(40)


def finish(rec, core, frames):
    path = []
    for _ in range(frames):
        core.step()
        s = core.word(STATE)
        if not path or path[-1] != s:
            path.append(s)
    rec.on = False
    return path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "work/videos/kim_supers.mp4"))
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)

    core = Core(CORE, args.rom)
    rec = Recorder(core, args.out)
    try:
        select = boot_select(core)
        rec.card("KIM KAPHWAN", "Supers e versões MAX", 2.5)

        # MAX MODE on its own first.
        rec.card("MAX MODE", "Y + X + B", 1.8)
        take(rec, core, select)
        core.buttons[0] = {Y, X, B}
        core.step(3)
        core.buttons[0] = set()
        print("MAX MODE:", finish(rec, core, 150), flush=True)

        clips = [
            ("HOUOU KYAKU", "↓↙← ↓↙← + B", QCB * 2, [B], False, False, 300),
            ("HOUOU KYAKU  MAX", "MAX MODE, depois ↓↙← ↓↙← + B+A",
             QCB * 2, [B, A], True, False, 330),
            ("HOUOU HITEN KYAKU", "↓↘→ ↓↘→ + B", QCF * 2, [B], False, False, 200),
            ("HOUOU HITEN KYAKU  MAX", "MAX MODE, depois ↓↘→ ↓↘→ + B+A",
             QCF * 2, [B, A], True, False, 220),
            ("HOU'OH TENBU KYAKU", "no ar: ↓↘→↘↓↙← + B",
             HCF_HCB, [B], False, True, 200),
            ("HOU'OH TENBU KYAKU  MAX", "MAX MODE, no ar: ↓↘→↘↓↙← + B+A",
             HCF_HCB, [B, A], True, True, 220),
        ]
        for title, sub, seq, buttons, is_max, air, tail in clips:
            rec.card(title, sub, 2.0)
            take(rec, core, select, x2=120 if air else 108)
            if is_max:
                max_mode(core)
            hp0 = core.word(HP + 0x40)
            if air:
                core.buttons[0] = {UP}
                core.step(3)
                core.buttons[0] = set()
                core.step(4)
            motion(core, seq, buttons)
            path = finish(rec, core, tail)
            print(f"{title}: states {path[:6]} dmg {hp0 - core.word(HP + 0x40)}",
                  flush=True)
        version = (ROOT / "VERSION").read_text().strip()
        rec.card("KIM KAPHWAN", f"KOF '98 SNESFEST {version}", 2.0)
    finally:
        code = rec.close(args.out)
    print(f"frames={rec.frames} ffmpeg={code} -> {args.out}")
    return code


if __name__ == "__main__":
    raise SystemExit(main())
