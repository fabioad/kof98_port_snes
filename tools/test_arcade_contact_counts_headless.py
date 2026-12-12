#!/usr/bin/env python3
"""Arcade contact regressions on the current ROM, with versioned pad input.

The source replay solutions live in gitignored work/arcade_shortcuts; keep
their actual pad frames for the cases below in arcade_contact_cases.json so
CI can reproduce them. The arcade count is read from the lesson/MAME, not
inferred from the port's own damage or a single-hit super damage factor.
"""
import json
from pathlib import Path

import combo_solver as cs
from arcade_shortcuts import SHORTCUTS

CASES = Path(__file__).with_name("arcade_contact_cases.json")

# Arcade video/MAME's combo counter. A11/A12 and Choi include zero-damage
# contacts in the arcade, so the port's HP-drop count need not equal these.
ARCADE = {"A01": 7, "A11": 22, "A12": 23, "A21": 16,
          "A25": 7, "A26": 4, "A29": 21, "A56": 31, "A57": 21}

# Port minimums after the source contacts were restored. The remaining
# differences are explicit; this is not a claim of perfect parity.
MINIMUM = {"A01": 7, "A11": 16, "A12": 16, "A21": 16,
           "A25": 6, "A26": 4, "A29": 16, "A56": 31, "A57": 15}


def main():
    cases = json.loads(CASES.read_text())
    assert set(cases) == set(ARCADE) == set(MINIMUM)
    rig = cs.Rig()
    try:
        for cid, case in cases.items():
            char, seq, *opt = SHORTCUTS[cid]
            f = cs.Search(rig, char, case["opponent"], gap=case["gap"],
                          max_on="max" in opt)
            log = [(step, [set(buttons) for buttons in frames], None)
                   for step, frames in case["inputs"]]
            assert [step for step, _, _ in log] == seq.split(), cid
            r = f.verify(log, minimum_hits=MINIMUM[cid])
            assert r["pass"], (cid, r)
            print(f"PASS {cid}: {r['hits']} port contacts, "
                  f"{ARCADE[cid]} arcade counter, {r['damage']} port damage",
                  flush=True)
    finally:
        rig.core.close()


if __name__ == "__main__":
    main()
