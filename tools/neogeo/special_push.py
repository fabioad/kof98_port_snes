#!/usr/bin/env python3
"""Specials that push a guarding victim like a light (29 px) in the arcade.

Reads the per-frame logs of tools/neogeo/umfe_specials.py
(work/neogeo/umfe/<char>_sp.log) and writes tools/umfe_special_push.json,
{fighter: [sids]}.  A single guarded contact pushes 29 px for these moves and
63 px for the others (build_fight.py, limit_special_pushback).

    python3 tools/neogeo/special_push.py
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/neogeo")]

import build_fight as bf                                # noqa: E402
import pushback_arcade as pa                            # noqa: E402

LOGS = ROOT / "work/neogeo/umfe"
RESULT = ROOT / "tools/umfe_special_push.json"
MAX_CHIP = 8                                    # more damage = not guarded


def guard_push(exp):
    """(px, contacts, damage) of one experiment, None without a contact."""
    rows = exp["rows"]
    pairs = list(zip(rows, rows[1:]))
    first = next((i for i, (a, b) in enumerate(pairs)
                  if b["stop"] > a["stop"] or b["life"] < a["life"]), None)
    if first is None:
        return None
    end = exp["act2"] - 1 if exp["act2"] else rows[-1]["t"]
    window = [r for r in rows[first + 1:] if r["t"] <= end]
    if not window:
        return None
    return (max(r["x2"] for r in window) - rows[first]["x2"],
            sum(b["stop"] > a["stop"] for a, b in pairs),
            rows[first]["life"] - min(r["life"] for r in rows))


def main():
    out = {}
    for log in sorted(LOGS.glob("*_sp.log")):
        name = log.name[:-7]
        pushes = {}
        for exp in pa.parse_log(str(log)):
            if exp["mode"] not in ("block", "blockhigh") or \
                    not exp["name"].startswith("s") or not exp["rows"]:
                continue
            got = guard_push(exp)
            if got and got[2] <= MAX_CHIP:
                state = int(exp["name"][1:].split("_")[0])
                pushes.setdefault(state, []).append(got[:2])
        light = {state for state, got in pushes.items()
                 if all(28 <= px <= 29 and hits <= 1 for px, hits in got)}
        sids = sorted(sid for sid, state in bf.CHARS[name]["moves"].items()
                      if state in light and sid >= 48 and sid != bf.CD_SID)
        if sids:
            out[name] = sids
    RESULT.write_text("{\n" + ",\n".join(
        f' "{k}": {json.dumps(v)}' for k, v in out.items()) + "\n}\n")
    print(f"{RESULT.name}: {sum(map(len, out.values()))} moves, "
          f"{len(out)} fighters")


if __name__ == "__main__":
    main()
