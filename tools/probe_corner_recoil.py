#!/usr/bin/env python3
"""D5: how far the attacker recoils when the victim has nowhere to go.

The arcade pushes the *attacker* back by the same amount the victim would have
travelled (measured 13/12/2026: 63 px heavy, 28 px light, victim pinned at the
stage edge x≈736).  This probe measures the port the same way:

1. walk forward until the position saturates (that is the stage edge);
2. confirm the walk really saturated, otherwise abort instead of guessing;
3. attack, detect the contact by the HP drop, then follow the attacker until
   the reaction ends and report how far he moved back.

    python3 tools/probe_corner_recoil.py [fighter]
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import combo_solver as cs                                        # noqa: E402

CASES = (("5C", "forte C"), ("5D", "forte D"), ("5A", "leve A"))
WALK = 400              # frames; the edge is reached well before this


def walk_to_edge(f):
    """Hold forward until X stops moving; return (attacker, victim) in px."""
    right = cs.facing(f.c)
    ahead = set(cs.dirset(6, right))
    last, still = None, 0
    for _ in range(WALK):
        f.c.buttons[0] = set(ahead)
        f.c.step()
        x = f.c.word(cs.P1)
        still = still + 1 if x == last else 0
        last = x
        if still >= 12:
            break
    f.c.buttons[0] = set()
    f.c.step(4)
    return f.c.word(cs.P1) // 256, f.c.word(cs.P2) // 256, still >= 12


def measure(f, step, right):
    hp0 = f.c.word(cs.P2 + 0x10)
    frames = cs.Step(step).frames(right, 2, 2, set()) + [set()] * 90
    contact = x_before = None
    for i, b in enumerate(frames):
        x_prev = f.c.word(cs.P1)       # attacker position before this tick
        f.c.buttons[0] = b
        f.c.step()
        if contact is None and f.c.word(cs.P2 + 0x10) < hp0:
            # The recoil is applied on the contact tick, like the arcade's
            # instant push, so compare with the tick before it.
            contact, x_before = i, x_prev
    f.c.buttons[0] = set()
    return contact, (x_before // 256 if x_before is not None else None), \
        f.c.word(cs.P1) // 256


def main():
    char = sys.argv[1] if len(sys.argv) > 1 else "ryo"
    rig = cs.Rig()
    try:
        for step, label in CASES:
            f = cs.Search(rig, char, "kyo", gap=40, power=0)
            f.c.load(f.root)
            p1, p2, ok = walk_to_edge(f)
            if not ok:
                print(f"{label}: a caminhada não saturou (p1={p1} p2={p2}) "
                      f"— sem canto, nada a medir")
                continue
            right = cs.facing(f.c)
            contact, x_contact, x_end = measure(f, step, right)
            if contact is None:
                print(f"{label}: não acertou no canto (p1={p1} p2={p2})")
                continue
            print(f"{label}: canto p1={p1} vítima={p2} | contato em "
                  f"{contact}, p1 {x_contact}->{x_end}, "
                  f"recuo={x_contact - x_end} px")
    finally:
        rig.core.close()


if __name__ == "__main__":
    main()
