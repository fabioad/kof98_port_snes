#!/usr/bin/env python3
"""Contacts and damage of chosen (fighter, sid) moves on the current ROM.

    KOF_TREE=<tree> python3 tools/probe_specials.py out.json ryo:48 ryo:49 ...

For each pair, every command rule that targets the sid is tried at a few
distances with tools/audit_specials_headless.attempt; the best take (most
damage) is kept: contacts after the move started and total damage.
"""
import json, os, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import audit_specials_headless as au                       # noqa: E402
from calibration.headless import Core                      # noqa: E402
from test_counter_grab_headless import CORE, boot_select, enter_fight  # noqa: E402

ROOT = Path(os.environ.get("KOF_TREE", HERE.parent))


def main():
    out, pairs = sys.argv[1], sys.argv[2:]
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    core.fast = True
    select = boot_select(core)
    res, bases = {}, {}
    for pair in pairs:
        ch, sid = pair.split(":"); sid = int(sid)
        if ch not in bases:
            try:
                enter_fight(core, select, ch, "kyo" if ch != "kyo" else "iori")
                core.ram[0x1090] = core.ram[0x1091] = 0
                au.settle(core)
                bases[ch] = (core.save(), au.character(ch, ROOT / "build/gen_fight"))
            except Exception as e:
                print(pair, "boot failed", repr(e), flush=True)
                res[pair] = None
                continue
        base, info = bases[ch]
        best = None
        for rule in [r for r in info["rules"] if r["sid"] == sid]:
            for dist in (24, 40, 64):
                try:
                    r = au.attempt(core, base, info, rule, distance=dist)
                except Exception as e:
                    continue
                hits = [h for h in r.get("impacts", ()) if h.get("after_entry")]
                dmg = sum(h["hp_before"] - h["hp_after"] for h in hits)
                if best is None or dmg > best[1]:
                    best = (len(hits), dmg, dist)
        res[pair] = best
        print(pair, best, flush=True)
    Path(out).write_text(json.dumps(res, indent=1) + "\n")
    core.close()


if __name__ == "__main__":
    main()
