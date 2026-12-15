#!/usr/bin/env python3
"""Per-hit damage profile of every super, measured in MAME.

For each character with a savestate, plays each super from its vocabulary once
(one batch per character) and records the HP drop per contact.

    JOBS=8 python3 tools/neogeo/arcade_profiles.py
Writes tools/neogeo/super_profiles.json: {char: {token: {hits, total, per_hit}}}
"""
import json, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))
import arcade_replay as ar                                     # noqa: E402
import death_combo_finder as dcf                               # noqa: E402
from arcade_searcher import tok_steps                          # noqa: E402

OUT = ROOT / "tools/neogeo/super_profiles.json"
LAB = ar.LAB


def one(char):
    su, sp, cn = dcf.vocabulary(char)
    toks = list(cn)
    if not toks:
        return char, {}
    LAB.mkdir(parents=True, exist_ok=True)
    lines = []
    for n, tok in enumerate(toks):
        steps = tok_steps(tok)
        if not steps:
            continue
        end = max(o + h for o, _k, h in steps)
        body = ",".join(f"{2 + o}:{k}:{h}" for o, k, h in steps)
        lines.append(f"s{n} 40 {body} len={2 + end + 160}\n")
    if not lines:
        return char, {}
    script = LAB / f"{char}.prof.s"
    script.write_text("".join(lines))
    log = LAB / f"{char}.prof.log"
    env = dict(os.environ, LAB_POW="1081E8=A0 1081EA=40 10821F=8")
    subprocess.run(["bash", str(ROOT / "tools/neogeo/lab_combo.sh"), char,
                    str(script), str(log), char], env=env, cwd=str(ROOT))
    exps = {}
    cur = None
    for line in open(log):
        if line.startswith("EXP "):
            cur = line.split()[1]
            exps[cur] = []
        elif cur and line[:1].isdigit():
            v = line.split()
            if len(v) == 9:
                exps[cur].append(int(v[7]))
    out = {}
    for n, tok in enumerate(toks):
        hp = exps.get(f"s{n}")
        if not hp:
            continue
        drops = [a - b for a, b in zip(hp, hp[1:]) if b < a]
        if not drops:
            continue
        out[tok] = {"hits": len(drops), "total": sum(drops), "per_hit": drops}
    return char, out


def main():
    chars = sorted(ar.STATES)
    jobs = int(os.environ.get("JOBS", "8"))
    res = {}
    with ProcessPoolExecutor(jobs) as ex:
        for char, out in ex.map(one, chars):
            res[char] = out
            print(char, {k: v["per_hit"] for k, v in out.items()}, flush=True)
    OUT.write_text(json.dumps(res, indent=1, sort_keys=True) + "\n")
    print("escrito", OUT)


if __name__ == "__main__":
    main()
