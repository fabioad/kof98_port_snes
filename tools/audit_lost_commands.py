#!/usr/bin/env python3
"""Report source CMD commands that produce no native matcher rule.

The fight engine does not evaluate MUGEN [State -1] triggers at runtime; it
builds a CmdTab from the source CMD.  A command can silently disappear when
its trigger block uses something the matcher cannot parse (a bogus
``command = "None"``, an OR over two commands, an unsupported condition), and
the move just stops responding.

This tool mirrors the rule half of ``build_fight.build_char`` (command
definitions, calibration windows, extra commands, half-circle shortcuts,
arcade commands, disabled commands and the FF/BB dash fallback), then compares
the resulting rules with every command-bearing [State -1] target that maps to
a wired slot.

Usage:
  python3 tools/audit_lost_commands.py             # all chars, 8 workers
  python3 tools/audit_lost_commands.py --jobs 4
  python3 tools/audit_lost_commands.py --chars kyo,vega,benimaru

Exit status is 1 when a loss is found, so it can gate a release check.
"""
import argparse
import contextlib
import io
import os
import re
import sys
from concurrent.futures import ProcessPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))


def build_rules(name):
    """Replicate build_char's command-rule pipeline for one character."""
    with contextlib.redirect_stdout(io.StringIO()):
        import build_fight as B
    cfg = B.CHARS[name]
    calibration = B.resolve_input_calibration(name, cfg)
    cmd_path = B.asset_path(cfg["cmd"])
    cmddefs = B.parse_command_defs(cmd_path)
    text = open(cmd_path, encoding="utf-8-sig", errors="replace").read()
    # Literal button combos used as command names in [State -1].
    for cname in re.findall(r'command\s*=\s*"([^"]+)"', text):
        if cname in cmddefs or "+" not in cname:
            continue
        bits = 0
        for part in cname.split("+"):
            bt = B.btn_token(part)
            if not bt:
                bits = 0
                break
            bits |= bt
        if bits:
            cmddefs[cname] = (0, [(0, bits)], 15)
    B.apply_input_calibration(cmddefs, calibration)
    for cname, (held, elems, window) in list(cmddefs.items()):
        for prefix, frames in (cfg.get("cmd_frames") or {}).items():
            if cname.upper().startswith(prefix.upper()):
                cmddefs[cname] = (held, elems, frames)
                break
    for spec in (cfg.get("cmd_extra") or ()):
        cmddefs[spec["name"]] = (
            int(spec.get("held", 0)),
            [(int(d), int(b)) for d, b in spec["elems"]],
            int(spec.get("time", 18)),
        )
    wired = {}
    for sid, mu in cfg["moves"].items():
        wired.setdefault(mu, sid)
    display_defs = dict(cmddefs)
    B.apply_half_circle_shortcuts(cmddefs, cfg.get("cmd_no_shortcut") or ())
    rules = B.cmd_rules(cmd_path, cmddefs, wired)
    rules = B.add_shortcut_rules(rules, cmddefs)
    disabled = set(cfg.get("cmd_disable") or ())
    if disabled:
        rules = [r for r in rules
                 if r["motion"].split("#", 1)[0] not in disabled]
    with contextlib.redirect_stdout(io.StringIO()):
        B.apply_arcade_commands(name, rules, cmddefs, display_defs,
                                cfg["moves"])
    # Same unconditional dash fallback as build_char.
    for sid, motion in ((45, "FF"), (46, "BB")):
        if sid not in cfg["moves"] or motion not in cmddefs:
            continue
        if any(r["state"] == sid for r in rules):
            continue
        rules.append({"motion": motion, "held": 0, "nheld": 0,
                      "posture": 1, "dist": 0, "nstate": 0, "state": sid})
    covered = set()
    for r in rules:
        covered.add(r["state"])
        if r.get("mstate") is not None:
            covered.add(wired.get(r["mstate"]))
    return name, wired, covered


def audit(name):
    try:
        name, wired, covered = build_rules(name)
    except Exception as exc:
        return name, {"error": repr(exc)}
    import build_fight as B
    cmd_path = B.asset_path(B.CHARS[name]["cmd"])
    lost = {}
    for e in B.parse_neg1(cmd_path):
        if e.get("type", "").lower() != "changestate":
            continue
        trig = [v for _k, v in e.get("triggers", [])]
        if not any(re.search(r'command\s*=', t, re.I) for t in trig):
            continue
        try:
            mstate = int(float(str(e.get("value", "-1")).split(",", 1)[0]))
        except ValueError:
            continue
        sid = wired.get(mstate)
        if sid is None or sid in covered:
            continue
        cmds = sorted(set(re.findall(r'command\s*=\s*"([^"]+)"',
                                     " ".join(trig))))
        lost.setdefault(sid, {"state": mstate, "name": e.get("name", ""),
                              "cmds": cmds})
    return name, {"lost": lost}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--chars", default="",
                    help="comma-separated character keys (default: all)")
    args = ap.parse_args()
    with contextlib.redirect_stdout(io.StringIO()):
        import build_fight as B
    names = (sorted(n for n in args.chars.split(",") if n)
             if args.chars else sorted(B.CHARS))
    unknown = [n for n in names if n not in B.CHARS]
    if unknown:
        raise SystemExit(f"unknown characters: {', '.join(unknown)}")
    with ProcessPoolExecutor(max_workers=max(1, args.jobs)) as ex:
        rows = list(ex.map(audit, names, chunksize=2))
    total = 0
    for name, info in rows:
        if "error" in info:
            print(f"{name}: ERROR {info['error']}")
            total += 1
            continue
        lost = info.get("lost") or {}
        if not lost:
            continue
        total += len(lost)
        print(f"\n{name}: {len(lost)} comando(s) sem regra")
        for sid, d in sorted(lost.items()):
            print(f"  sid {sid:2d} state {d['state']:5d}  "
                  f"{d['name'][:30]:30s} cmds={d['cmds']}")
    print(f"\nTOTAL lost command targets: {total}")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
