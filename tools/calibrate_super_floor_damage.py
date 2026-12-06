#!/usr/bin/env python3
"""Damage floor for supers and MAX moves.

Every accepted super must take at least a quarter of the 200-point bar and
every MAX at least a third:

    SUPER (catalog cat 3) >= 50 HP      MAX (cat 4) >= 67 HP

The tool reads a capture directory (tools/capture_all_supers.py output),
and for each take under its floor writes per-state factors >= 1 that
build_fight.py applies on top of the super-lock budget
(calibration/super_lock_damage.json): DamageTab, ProjTab and the
TargetLifeAdd ActTab rows of the scaled sids, rounded up so the floor is
reached rather than missed by a rounding step.

Damage is split by the attacker state that dealt it.  Super-chain states
scale; damage landed while the attacker was already back in state 0 is the
super's own shot (ProjTab row of the root sid), so it counts for the root.
Any other state (a plain special the super passes through) stays fixed.  A
state shared by several takes keeps the largest factor: the floor is a
minimum, overshooting the other move is harmless.

Captures are taken on a ROM that already carries --previous, so factors
chain: run, rebuild, recapture, run again with --previous until no take is
left under its floor.

Usage: python3 calibrate_super_floor_damage.py CAPTURE_DIR
           [--previous calibration/super_floor_damage.json]
           [--out calibration/super_floor_damage.json]
"""
import argparse
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
BAR = 200
FLOOR = {3: (BAR + 3) // 4, 4: (BAR + 2) // 3}      # 50 / 67
MAX_FACTOR = 8.0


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
    ap.add_argument("capture")
    ap.add_argument("--out", type=Path,
                    default=HERE / "calibration" / "super_floor_damage.json")
    ap.add_argument("--previous", type=Path,
                    help="factors already built into CAPTURE_DIR's ROM")
    ap.add_argument("--tables", type=Path,
                    default=HERE.parent / "build" / "gen_fight")
    ap.add_argument("--margin", type=float, default=1.0,
                    help="extra HP aimed above the floor (rounding slack)")
    args = ap.parse_args()
    takes = load(args.capture)
    previous = (json.loads(args.previous.read_text())
                if args.previous and args.previous.exists() else {})
    factors = {name: dict(states) for name, states in previous.items()}
    report, stuck = [], []
    for (name, sid), row in sorted(takes.items()):
        floor = FLOOR.get(int(row["cat"]))
        total = row.get("verified_damage", row.get("damage", 0)) or 0
        if floor is None or total >= floor:
            continue
        chain_path = args.tables / "super_lock" / f"{name}.json"
        chain = ({int(s) for s in json.loads(chain_path.read_text())}
                 if chain_path.exists() else set())
        dealt = {}
        for hit in row.get("impacts", ()):
            if hit.get("after_entry") and hit["hp_before"] > hit["hp_after"]:
                state = hit["state"]
                if state not in chain and state == 0 and sid in chain:
                    state = sid             # the super's shot, fired by sid
                dealt[state] = (dealt.get(state, 0)
                                + hit["hp_before"] - hit["hp_after"])
        states = {s for s in dealt if s in chain}
        scalable = sum(dealt[s] for s in states)
        fixed = sum(dealt.values()) - scalable
        if not scalable:
            stuck.append((name, sid, row["cat"], total, floor, dealt))
            continue
        factor = min(MAX_FACTOR,
                     max(1.0, (floor + args.margin - fixed) / scalable))
        report.append((name, sid, row["cat"], total, floor, round(factor, 3),
                       sorted(states)))
        for state in states:
            prior = previous.get(name, {}).get(str(state), 1.0)
            cur = factors.setdefault(name, {}).get(str(state), prior)
            factors[name][str(state)] = round(max(cur, prior * factor), 4)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(factors, indent=1, sort_keys=True) + "\n")
    for name, sid, cat, total, floor, factor, states in report:
        tag = "MAX" if cat == 4 else "SUP"
        print(f"{name:>10} {sid:>3} {tag} {total:>3} < {floor} "
              f"x{factor} states={states}")
    for name, sid, cat, total, floor, dealt in stuck:
        print(f"{name:>10} {sid:>3} cat{cat} {total:>3} < {floor} "
              f"NOT SCALABLE dealt={dealt}")
    print(f"{len(report)} takes raised, {len(stuck)} not scalable -> {args.out}")


if __name__ == "__main__":
    main()
