#!/usr/bin/env python3
"""Contact timelines, arcade (MAME log) against port (ROM replay).

For each shortcut with a work/arcade_shortcuts/arcade_replay.json result,
print every HP drop: tick, damage, combo counter, and on the port side the
attacker/victim states.  Arcade damage is also shown on the port's 200 bar.

    KOF_TREE=<tree> python3 tools/compare_contacts.py A01 A11 ...
"""
import json, os, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import combo_solver as cs                                   # noqa: E402

SC = HERE.parent / "work" / "arcade_shortcuts"
LAB = Path(os.environ.get("LAB_TMP", Path.home() / ".cache/kof98_lab/mame_tmp"))


def arcade(cid):
    best = json.loads((SC / "arcade_replay.json").read_text())[cid]["variant"]
    out, on, hp, combo = [], False, None, 0
    for line in open(LAB / f"{cid}.log"):
        if line.startswith("EXP "):
            on = line.split()[1] == best; hp = None
        elif on and line.startswith("C "):
            combo = int(line.split()[1])
        elif on and line[:1].isdigit():
            f = line.split()
            if len(f) == 9:
                now = int(f[7])
                if hp is not None and now < hp:
                    out.append((int(f[0]), hp - now, combo))
                hp = now
    return out


def port(rig, cid):
    d = json.loads((SC / f"{cid}.json").read_text())
    from arcade_shortcuts import SHORTCUTS
    opt = SHORTCUTS[cid][2:]
    f = cs.Search(rig, SHORTCUTS[cid][0], d.get("opp", "kyo"), gap=d["gap"],
                  max_on="max" in opt)
    c = rig.core; c.load(f.root)
    frames = [set(b) for _, fr in d["sol"] for b in fr] + [set()] * 300
    hp, out = c.word(cs.P2 + 0x10), []
    for t, b in enumerate(frames):
        c.buttons[0] = b; c.step()
        now = c.word(cs.P2 + 0x10)
        if now < hp:
            out.append((t, hp - now, c.ram[0x4FC0], c.ram[cs.P1 + 8], c.ram[cs.P2 + 8]))
        hp = now
    return out


def main():
    rig = cs.Rig()
    for cid in sys.argv[1:]:
        a, p = arcade(cid), port(rig, cid)
        print(f"== {cid}  arcade {len(a)} drops / {sum(x[1] for x in a)} of 103"
              f"  | port {len(p)} drops / {sum(x[1] for x in p)} of 200")
        print("   arcade:", " ".join(f"{t}:{d}({d*200/103:.0f})" for t, d, _ in a))
        print("   port  :", " ".join(f"{t}:{d}[s{s}]" for t, d, _, s, _ in p))
    rig.core.close()


if __name__ == "__main__":
    main()
