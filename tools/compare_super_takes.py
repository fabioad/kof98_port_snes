#!/usr/bin/env python3
"""Compare two super capture directories (baseline vs candidate).

Every take accepted in the baseline must stay accepted; damage and contact
counts are listed side by side so a behaviour change is visible.

Usage: python3 compare_super_takes.py BASE_DIR NEW_DIR [--chars a,b]
"""
import argparse
import json
from pathlib import Path


def load(directory, chars):
    out = {}
    for path in sorted(Path(directory).glob("*.json")):
        if path.name == "capture_report.json":
            continue
        if chars and path.stem not in chars:
            continue
        for row in json.loads(path.read_text())["results"]:
            out[(path.stem, row["sid"])] = row
    return out


def hits(row):
    return sum(1 for i in row.get("impacts", ()) if i.get("after_entry"))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("base")
    ap.add_argument("new")
    ap.add_argument("--chars", default="")
    args = ap.parse_args()
    chars = set(filter(None, args.chars.split(",")))
    base, new = load(args.base, chars), load(args.new, chars)
    regressions, gained, changed = [], [], []
    for key in sorted(set(base) | set(new)):
        b, n = base.get(key), new.get(key)
        b_ok = bool(b and b.get("accepted"))
        n_ok = bool(n and n.get("accepted"))
        if b_ok and not n_ok:
            regressions.append((key, b.get("verified_damage"),
                                (n or {}).get("reason", "missing")))
        elif n_ok and not b_ok and n is not None:
            gained.append((key, n.get("verified_damage")))
        elif b_ok and n_ok:
            bd, nd = b.get("verified_damage"), n.get("verified_damage")
            bh, nh = hits(b), hits(n)
            if bd != nd or bh != nh:
                changed.append((key, bd, nd, bh, nh))
    print(f"baseline accepted: {sum(1 for r in base.values() if r.get('accepted'))}"
          f"  candidate accepted: {sum(1 for r in new.values() if r.get('accepted'))}")
    print(f"REGRESSIONS ({len(regressions)}):")
    for (name, sid), dmg, reason in regressions:
        print(f"  {name:>10} {sid:>3} base={dmg} -> {reason}")
    print(f"newly accepted ({len(gained)}):")
    for (name, sid), dmg in gained:
        print(f"  {name:>10} {sid:>3} dmg={dmg}")
    print(f"changed damage/contacts ({len(changed)}):")
    for (name, sid), bd, nd, bh, nh in changed:
        print(f"  {name:>10} {sid:>3} dmg {bd}->{nd}  hits {bh}->{nh}")
    return 1 if regressions else 0


if __name__ == "__main__":
    raise SystemExit(main())
