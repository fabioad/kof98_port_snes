#!/usr/bin/env python3
"""Print what makes contacts in a fighter's CNS states.

    python3 tools/dump_super_states.py mai 50 [sid ...]

For each port sid: the MUGEN state it plays and, for that state and every
state it reaches (ChangeState / Helper / p1stateno), the controllers that
make or count contacts: HitDef (trigger + damage), TargetLifeAdd, HitAdd,
MoveHitReset, Helper, ChangeState, Projectile.
"""
import re, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fight as bf                                    # noqa: E402

KEEP = ("hitdef", "targetlifeadd", "hitadd", "movehitreset", "helper",
        "changestate", "projectile", "targetstate")


def statedefs(char):
    folder, *_ = bf.CHAR_DIRS[char] if hasattr(bf, "CHAR_DIRS") else (None,)
    return folder


def blocks(paths):
    out = {}
    cur = None
    for p in paths:
        text = Path(p).read_text(encoding="latin-1")
        for line in text.splitlines():
            s = line.split(";", 1)[0].strip()
            m = re.match(r"\[statedef\s+(-?\d+)", s, re.I)
            if m:
                cur = int(m.group(1)); out.setdefault(cur, []); continue
            if cur is not None and s:
                out[cur].append(s)
    return out


def controllers(lines):
    ctl, cur = [], None
    for s in lines:
        if s.startswith("["):
            cur = {"fields": []}; ctl.append(cur); continue
        if cur is not None and "=" in s:
            k, v = (x.strip() for x in s.split("=", 1))
            cur["fields"].append((k.lower(), v))
    return ctl


def main():
    char, sids = sys.argv[1], [int(x) for x in sys.argv[2:]]
    folder = HERE.parent / "assets" / "characters" / bf.CHARS[char]["dir"] \
        if "dir" in bf.CHARS[char] else None
    defs = sorted((HERE.parent / "assets" / "characters").glob("*/*.def"))
    paths = []
    want = sys.argv[0] and __import__("os").environ.get("CHAR_DIR")
    for d in defs:
        if (d.parent.name.lower() == (want or "").lower() or
                (not want and d.parent.name.lower().split("-")[0] == char)):
            txt = d.read_text(encoding="latin-1")
            for m in re.finditer(r"^\s*(?:st\d*|cns)\s*=\s*(\S+)", txt, re.M | re.I):
                p = d.parent / m.group(1)
                if p.exists() and p not in paths:
                    paths.append(p)
    sd = blocks(paths)
    moves = bf.CHARS[char].get("moves", {})
    re_map = {s: m for s, m, _a in bf.POST_CAL_REACTIVATED.get(char, [])}
    for sid in sids:
        st = re_map.get(sid, moves.get(sid))
        print(f"== sid {sid} -> state {st}  (files: {[p.name for p in paths]})")
        todo, seen = [st], set()
        while todo:
            s = todo.pop(0)
            if s in seen or s not in sd:
                continue
            seen.add(s)
            print(f"  [Statedef {s}]")
            for c in controllers(sd[s]):
                f = dict(c["fields"])
                t = f.get("type", "").lower()
                if t not in KEEP:
                    continue
                trig = " & ".join(v for k, v in c["fields"] if k.startswith("trigger"))
                extra = {k: f[k] for k in ("damage", "value", "stateno", "p1stateno",
                                            "p2stateno", "anim", "time") if k in f}
                print(f"    {t:14} {trig[:70]:70} {extra}")
                for k in ("value", "stateno", "p1stateno"):
                    if k in f and t in ("changestate", "helper", "hitdef") and \
                            re.fullmatch(r"\d+", f[k]):
                        todo.append(int(f[k]))


if __name__ == "__main__":
    main()
