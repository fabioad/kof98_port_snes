#!/usr/bin/env python3
"""Which supers knock the victim down on the current ROM.

K11 in docs/MELHORIAS_JOGABILIDADE_ARCADE_2026-12-10.md section 7 says every
super ends in a knockdown, while the arcade follows the move: the death combos
that need two supers (2S) cannot work if the first one throws the victim to the
floor.  This probe measures the port side of that table: for every super state
the fighter owns, run one command that reaches it, let it connect, and watch
the victim's state.

A knockdown is the victim entering S_DOWN (10) or S_GETUP (18) after the last
HP drop; staying in hitstun (9) or returning to stand means the fighter can be
hit again.

    KOF_TREE=<tree> python3 tools/probe_super_knockdown.py [char ...]
    ... > work/arcade_knockdown.json

No memory is written after the move starts; the setup is the same as
combo_solver's (distance and meter only).
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import audit_specials_headless as au                            # noqa: E402
import combo_solver as cs                                       # noqa: E402

DOWN, GETUP, HIT = 10, 18, 9
DIG = {1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 6: "3", 9: "7", 10: "1"}
BT = {1: "A", 2: "C", 4: "B", 8: "D", 16: "L", 32: "R"}


def supers(char):
    """[(sid, step)] for every super the fighter owns."""
    info = au.character(char, cs.ROOT / "build/gen_fight")
    cost = cs.costs(char)
    out = []
    for r in info["rules"]:
        sid, el, row = r["sid"], r["elements"], r["row"]
        if sid < 48 or sid >= len(cost) or cost[sid] >= 0:
            continue
        if not row[3] & 3 or any(x & 32 for x, _ in el):
            continue
        d = "".join(DIG.get(x & 15, "") for x, _ in el)
        b = "".join(BT.get(k, "") for _, x in el for k in (1, 2, 4, 8) if x & k)
        if not d or not b or "?" in b:
            continue
        out.append((sid, f"{d}{b}:S"))
    return list(dict.fromkeys(out))


def probe(f, char, sid, step, gaps=(26, 40, 60)):
    """Run the super at a few distances; return the take that connects."""
    for gap in gaps:
        f.c.load(f.root)
        f.c.put(cs.P1, 110 << 8)
        f.c.put(cs.P2, (110 + gap) << 8)
        f.c.buttons[0] = set()
        f.c.step(4)
        hp0 = f.c.word(cs.P2 + 0x10)
        f.run(cs.Step(step).frames(cs.facing(f.c), 2, 1, set()))
        f.c.buttons[0] = set()
        drops, down, last = 0, False, hp0
        for _ in range(400):            # never break early: multi-hit supers
            f.c.step()                  # pause between contacts
            hp = f.c.word(cs.P2 + 0x10)
            if hp < last:
                drops += 1
            last = hp
            if f.c.ram[cs.P2 + 8] in (DOWN, GETUP):
                down = True
        if drops:
            return {"sid": sid, "step": step, "gap": gap, "drops": drops,
                    "damage": hp0 - f.c.word(cs.P2 + 0x10),
                    "knocked_down": down}
    return {"sid": sid, "step": step, "hits": 0, "damage": 0,
            "knocked_down": None}


def main():
    import build_fight as bf
    argv, out_path = sys.argv[1:], HERE.parent / "work" / "arcade_knockdown.json"
    if "--out" in argv:
        i = argv.index("--out"); out_path = Path(argv[i + 1]); del argv[i:i + 2]
    rig = cs.Rig()
    out = {}
    try:
        for char in (argv or sorted(bf.CHARS)):
            rows = []
            try:
                f = cs.Search(rig, char, "kyo", gap=40, power=3000)
            except Exception as exc:                      # noqa: BLE001
                print(f"{char}: SKIP {exc!r}", flush=True)
                continue
            for sid, step in supers(char):
                try:
                    rows.append(probe(f, char, sid, step))
                except Exception as exc:                  # noqa: BLE001
                    rows.append({"sid": sid, "step": step, "error": repr(exc)})
            out[char] = rows
            print(f"{char}: " + " ".join(
                f"{r['sid']}={'down' if r.get('knocked_down') else 'stand' if r.get('knocked_down') is False else 'x'}"
                for r in rows), flush=True)
    finally:
        rig.core.close()
    out_path.write_text(json.dumps(out, indent=1, sort_keys=True) + "\n")
    down = sum(1 for rows in out.values() for r in rows if r["knocked_down"])
    stand = sum(1 for rows in out.values() for r in rows if r["knocked_down"] is False)
    print(f"{len(out)} lutadores, {down} supers derrubam, {stand} deixam em pé "
          f"-> {out_path.relative_to(HERE.parent)}")


if __name__ == "__main__":
    main()
