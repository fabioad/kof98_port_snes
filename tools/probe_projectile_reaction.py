#!/usr/bin/env python3
"""D8: how the victim reacts to a projectile, port side.

The arcade measurement (MAME, 13/12/2026, lab_combo.lua) shows that every
shot keeps the victim in the 1DB1A hitstun handler for 11 ticks, and then
adds a push window that depends on the move:

    class      total reaction   push distance   moves
    short      22 ticks         28 px           King, Kensou
    long       42 ticks         62 px           Iori, Mai
    launch     91 ticks         161 px          Ryo, Robert (airborne)

This probe measures the port with the same definition of "can act" used in
the arcade (first frame back to the idle state), so the two sides compare
directly.  It also reports the push distance and whether the victim left the
ground.

    python3 tools/probe_projectile_reaction.py [char[:step] ...]

With no arguments it runs the six cases measured in the arcade.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import combo_solver as cs                                        # noqa: E402

IDLE = (0, 5)
HIT, DOWN, GETUP = 9, 10, 18
CASES = (
    ("ryo", "236A", "Reppuken fraco"),
    ("robert", "236A", "Ryuugeki Ken"),
    ("iori", "236A", "Yami Barai"),
    ("mai", "236A", "Kachousen"),
    ("king", "236B", "Venom Strike"),
    ("kensou", "236B", "Choukyuudan"),
)
# Arcade reference: (hitstun ticks, total reaction, push px, leaves ground).
ARCADE = {
    "ryo": (11, 91, 161, True),
    "robert": (11, 91, 161, True),
    "iori": (11, 42, 62, False),
    "mai": (11, 42, 62, False),
    "king": (11, 42, 62, False),
    "kensou": (11, 22, 28, False),
}
GAPS = (50, 60, 75)


def run_case(rig, char, step):
    """Fire `step` at the first gap that connects; return the measurement."""
    for gap in GAPS:
        f = cs.Search(rig, char, "kyo", gap=gap, power=0, x1=0)
        f.c.load(f.root)
        right = cs.facing(f.c)
        frames = cs.Step(step).frames(right, 2, 2, set()) + [set()] * 220
        hp0 = f.c.word(cs.P2 + 0x10)
        contact = None
        seq = []
        for i, b in enumerate(frames):
            f.c.buttons[0] = b
            f.c.step()
            hp = f.c.word(cs.P2 + 0x10)
            if contact is None and hp < hp0:
                contact = i
                y0 = f.c.word(cs.P2 + 2) >> 8
                x0 = f.c.word(cs.P2) >> 8
            if contact is not None:
                seq.append((i - contact, f.c.ram[cs.P2 + 8],
                            f.c.word(cs.P2 + 2) >> 8,
                            f.c.word(cs.P2) >> 8, hp))
        if contact is None:
            continue
        # First frame the victim is idle and stays idle for 5 ticks.
        end = None
        for k, row in enumerate(seq):
            if row[1] in IDLE and all(r[1] in IDLE for r in seq[k:k + 5]):
                end = row[0]
                break
        states = [r[1] for r in seq]
        ymax = max(r[2] for r in seq)
        xend = seq[end][3] if end is not None else seq[-1][3]
        dmg = hp0 - min(r[4] for r in seq)
        stun = None
        if HIT in states:
            i = states.index(HIT)
            j = i
            while j < len(states) and states[j] == HIT:
                j += 1
            stun = j - i
        return {
            "gap": gap, "contact": contact, "damage": dmg,
            "hitstun": stun,
            "reaction": end, "push": xend - x0,
            "airborne": ymax > y0 + 8, "knockdown": DOWN in states,
            "getup": GETUP in states,
        }
    return None


def main():
    cases = CASES
    if len(sys.argv) > 1:
        cases = []
        for arg in sys.argv[1:]:
            char, _, step = arg.partition(":")
            cases.append((char, step or "236A", arg))
    rig = cs.Rig()
    try:
        print(f"{'caso':22} {'gap':>4} {'contato':>7} {'hitstun':>7} "
              f"{'reacao':>7} {'empurrao':>8} {'ar':>3} {'queda':>5}")
        for char, step, label in cases:
            m = run_case(rig, char, step)
            if not m:
                print(f"{label:22} sem contato em {GAPS}")
                continue
            ref = ARCADE.get(char)
            print(f"{label:22} {m['gap']:4} {m['contact']:7} "
                  f"{m['hitstun']:7} {m['reaction']:7} {m['push']:8} "
                  f"{'sim' if m['airborne'] else 'nao':>3} "
                  f"{'sim' if m['knockdown'] else 'nao':>5}"
                  + (f"   arcade: {ref[1]} / {ref[2]} px"
                     if ref else ""))
    finally:
        rig.core.close()


if __name__ == "__main__":
    main()
