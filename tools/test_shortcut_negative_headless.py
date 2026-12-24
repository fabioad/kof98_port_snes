#!/usr/bin/env python3
"""Negative shortcuts: inputs the arcade does NOT accept must not work here.

N5 in docs/MELHORIAS_JOGABILIDADE_ARCADE_2026-12-10.md section 4.  A viewer
claimed that after the quarter-circle special the half-circle could be replaced
by a single back tap (``C, 236+B, back+A``).  kof98-comandos-atalhos_4.mp4
tests it at 1:40: it does not work in KOF '98 -- it is a KOF '97 shortcut.

The guard is the state, not the hit: with the same preceding inputs and the
same timing, the full ``63214+A`` must enter a super (negative power cost) and
the reduced ``4+A`` must not.  The reduced input may leave the fighter in the
normal it was already doing; what matters is that no super comes out.

Run after a build (loads kof98-snes.sfc):

    python3 tools/test_shortcut_negative_headless.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import combo_solver as cs                                        # noqa: E402
from arcade_shortcuts import SHORTCUTS                          # noqa: E402

# Shortcuts whose last step is the half-circle; V01 named these fighters.
CLAIMED = ("A08", "A10", "A61")
GAP = 26                    # the distance the shortcuts were measured at
TIMINGS = ((2, 2), (2, 3), (3, 2), (3, 3))


WAIT = 40                   # a press is kept until the normal may be cancelled


def play(f, steps, dt, gap):
    """Load the setup, play the steps, return the state after each press; the
    last one gives the super if any comes out in the next WAIT frames."""
    f.c.load(f.root)
    right = cs.facing(f.c)
    states = []
    for text in steps:
        f.run(cs.Step(text).frames(right, dt, gap, set()))
        states.append(f.st())
    for _ in range(WAIT):
        if is_super(f, states[-1]):
            break
        f.run([set()])
        if is_super(f, f.st()):
            states[-1] = f.st()
    return states


def is_super(f, sid):
    return sid < len(f.cost) and f.cost[sid] < 0 and sid != 96


def main():
    rig = cs.Rig()
    failures = []
    try:
        for cid in CLAIMED:
            char, seq, *opt = SHORTCUTS[cid]
            steps = seq.split()
            if not steps[-1].startswith("63214"):
                sys.exit(f"{cid}: expected a half-circle super, got {seq}")
            reduced = steps[:-1] + ["4" + steps[-1][5] + ":n"]
            f = cs.Search(rig, char, "kyo", gap=GAP, power=3000)

            hits_full = hits_red = 0
            for dt, gap in TIMINGS:
                full = play(f, steps, dt, gap)
                red = play(f, reduced, dt, gap)
                fs, rs = is_super(f, full[-1]), is_super(f, red[-1])
                if fs:
                    hits_full += 1
                if rs:
                    hits_red += 1
                    failures.append(
                        f"{cid} {char} dt={dt} gap={gap}: the back tap entered "
                        f"super {red[-1]} -- N5 must not connect")
                print(f"{cid} {char} dt={dt} gap={gap}: full -> {full[-1]}"
                      f"{' (super)' if fs else ''}, reduced -> {red[-1]}"
                      f"{' (SUPER!)' if rs else ''}", flush=True)

            if not hits_full:
                failures.append(f"{cid} {char}: the full half-circle never "
                                f"entered a super, so nothing was compared")
            print(f"{cid} {char}: full super in {hits_full} timing(s), "
                  f"reduced super in {hits_red}", flush=True)
    finally:
        rig.core.close()

    for msg in failures:
        print("FAIL " + msg, file=sys.stderr)
    if failures:
        sys.exit(1)
    print("PASS negative shortcuts: the back tap does not replace the "
          "half-circle")


if __name__ == "__main__":
    main()
