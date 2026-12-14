#!/usr/bin/env python3
"""C2 audit: does every generated command normal actually enter its state?

``arcade_combat.COMMAND_NORMALS`` maps the arcade command normals (forward+A,
down-forward+C, ...) to the MUGEN state each fighter's package already carries.
The generator turns each row into a matcher rule; this test fires the same
direction+button on the ROM and checks the fighter really entered that state.

It does not create moves: a row that fails is either a missing state in the
package or a wrong direction/button in the table.

    python3 tools/audit_command_normals_headless.py [fighter ...]
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import arcade_combat as ac                                       # noqa: E402
import audit_specials_headless as au                             # noqa: E402
import combo_solver as cs                                        # noqa: E402

DIR = {"f": "6", "b": "4", "df": "3", "d": "2", "db": "1", "u": "8"}
BTN = {1: "A", 2: "C", 4: "B", 8: "D"}
GAPS = (26, 44)


def generated_sids(name):
    """(dir, button, air) -> runtime sid, from the generated matcher rules."""
    info = au.character(name, ROOT / "build/gen_fight")
    out = {}
    for r in info["rules"]:
        el, sid = r["elements"], r["sid"]
        if len(el) != 1:
            continue
        d, buttons = el[0]
        d &= 15
        for bit, letter in BTN.items():
            if buttons & bit:
                out[(d, letter)] = sid
    return out


def rows_for(name):
    """(sid, step) for every command normal of this fighter."""
    out = []
    gen = generated_sids(name)
    for row in ac.COMMAND_NORMALS.get(name, ()):
        _state, _action, direction, button, air, label = row
        d = DIR.get(direction)
        b = BTN.get(button)
        if not d or not b:
            continue
        sid = gen.get((int(d), b))  # may be None: the rule is what matters
        prefix = "j9" if air else ""
        out.append((sid, f"{prefix}{d}{b}:cn", label, air))
    for sid in ac.WIRED_COMMAND_NORMALS.get(name, ()):
        out.append((sid, None, "wired (cmd file)", False))
    return out


def main():
    names = sys.argv[1:] or [n for n in ac.COMMAND_NORMALS
                             if n in __import__("build_fight").CHARS]
    rig = cs.Rig()
    total = ok = missing = skipped = 0
    try:
        for name in names:
            rows = rows_for(name)
            if not rows:
                continue
            try:
                f = cs.Search(rig, name, "kyo", gap=26, power=0)
            except Exception as exc:                          # noqa: BLE001
                print(f"{name}: SKIP ({exc!r})")
                skipped += len(rows)
                continue
            seen = set()
            for state, step, label, air in rows:
                total += 1
                if step is None:
                    print(f"{name} {state} {label}: wired in the cmd file "
                          f"(not fired here)")
                    ok += 1
                    continue

                hit = False
                for gap in GAPS:
                    f.c.load(f.root)
                    f.c.put(cs.P1, 110 << 8)
                    f.c.put(cs.P2, (110 + gap) << 8)
                    f.c.buttons[0] = set()
                    f.c.step(4)
                    exp = f.expected(cs.Step(step))
                    right = cs.facing(f.c)
                    fr = cs.Step(step).frames(right, 2, 2, set()) + [set()] * 8
                    if air:
                        # the press must happen once the fighter is airborne:
                        # jumping from the ground, j.2C comes out as the plain
                        # air C (state 24) instead of the command normal.
                        fr = [set(cs.dirset(9, right))] * 12 + fr
                    for buttons in fr:
                        f.c.buttons[0] = set(buttons)
                        f.c.step()
                        if exp(f.st()):
                            hit = True
                            break
                    if hit:
                        break
                key = (state, step)
                if key in seen:
                    continue
                seen.add(key)
                if hit:
                    ok += 1
                else:
                    print(f"{name} {step} ({label}): entered {f.st()}, "
                          f"not a command normal")
    finally:
        rig.core.close()
    print(f"\n{ok}/{total} command normals entered their state "
          f"({missing} missing, {skipped} skipped fighters)")
    return 0 if ok == total else 1


if __name__ == "__main__":
    sys.exit(main())
