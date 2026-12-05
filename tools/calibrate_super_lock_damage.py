#!/usr/bin/env python3
"""Damage budget for supers once the super lock lands every contact.

Before the lock most multi-hit supers dropped contacts, so their per-hit
DamageTab/ProjTab values were tuned against one or two landed hits.  With
every hit connecting some supers now remove a whole bar.  This tool compares
a pre-lock capture with a locked capture and writes per-state damage factors:

    target total = min(locked total, max(pre-lock total, CAP))

so a super never deals more than it did before the lock or half a bar
(CAP = 100 HP of 200), whichever is larger.  Supers under the budget keep
their damage.  The factor applies to every attacker state that dealt damage
in the locked take (DamageTab and ProjTab of that sid); a state shared by two
supers keeps the smaller factor.  build_fight.py reads the JSON.

Usage: python3 calibrate_super_lock_damage.py PRE_DIR LOCK_DIR
           [--cap 100] [--out calibration/super_lock_damage.json]
"""
import argparse
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load(directory):
    out = {}
    for path in sorted(Path(directory).glob("*.json")):
        if path.name == "capture_report.json":
            continue
        for row in json.loads(path.read_text())["results"]:
            if row.get("accepted"):
                out[(path.stem, row["sid"])] = row
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pre")
    ap.add_argument("lock")
    ap.add_argument("--cap", type=int, default=100)
    ap.add_argument("--out", type=Path,
                    default=HERE / "calibration" / "super_lock_damage.json")
    ap.add_argument("--tables", type=Path,
                    default=HERE.parent / "build" / "gen_fight")
    ap.add_argument("--previous", type=Path,
                    help="factors already built into LOCK_DIR's ROM (chained)")
    args = ap.parse_args()
    pre, lock = load(args.pre), load(args.lock)
    previous = json.loads(args.previous.read_text()) if args.previous else {}
    factors = {}
    report = []
    for (name, sid), row in sorted(lock.items()):
        total = row["verified_damage"]
        old = pre.get((name, sid), {}).get("verified_damage", 0)
        budget = max(old, args.cap)
        if total <= budget:
            continue
        # Only super-chain sids are scaled: a special state the super passes
        # through (Chun-Li 60, Ryu 58) keeps its own damage.
        chain_path = args.tables / "super_lock" / f"{name}.json"
        chain = ({int(s) for s in json.loads(chain_path.read_text())}
                 if chain_path.exists() else set())
        dealt = {}
        for hit in row.get("impacts", ()):
            if hit.get("after_entry") and hit["hp_before"] > hit["hp_after"]:
                dealt[hit["state"]] = (dealt.get(hit["state"], 0)
                                       + hit["hp_before"] - hit["hp_after"])
        states = {s for s in dealt if s in chain}
        scalable = sum(dealt[s] for s in states)
        fixed = sum(dealt.values()) - scalable
        if not scalable:
            continue
        factor = max(0.1, (budget - fixed) / scalable)
        report.append((name, sid, old, total, budget, round(factor, 3),
                       sorted(states)))
        for state in states:
            prior = previous.get(name, {}).get(str(state), 1.0)
            cur = factors.setdefault(name, {}).get(str(state), prior)
            factors[name][str(state)] = round(min(cur, prior * factor), 4)
    # keep earlier factors for states this capture did not touch again
    for name, states in previous.items():
        for state, value in states.items():
            factors.setdefault(name, {}).setdefault(state, value)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(factors, indent=1, sort_keys=True) + "\n")
    for name, sid, old, total, budget, factor, states in report:
        print(f"{name:>10} {sid:>3} pre={old:>3} lock={total:>3} "
              f"budget={budget:>3} x{factor} states={states}")
    print(f"{len(report)} supers over budget -> {args.out}")


if __name__ == "__main__":
    main()
