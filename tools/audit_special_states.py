#!/usr/bin/env python3
"""Audit the port's special-move wiring against the SOURCE package.

The native matcher cannot evaluate MUGEN's command triggers, so the port
carries a synthetic ``<char>_SNES.cmd``.  Every hand-copied target state is a
chance for the table to drift from the source, and the drift is invisible:
a command that jumps into the middle of a chain still "works", it just plays
a different move (Robert's Hien Shippuu Kyaku started on the flurry instead
of the 3100/3110 entrance).

This tool compares, per character:

  * the target states the SOURCE ``<char>.cmd`` dispatches (``[State -1]``)
  * the states the port actually wires (cfg["moves"] + POST_CAL_REACTIVATED)

and reports every source state the port does not map, with the evidence
needed to judge it: does the state exist in the source CNS, does it carry a
HitDef/Projectile/Helper, does it lead to a state the port DOES map (that is
the "entrance missing" case), and does the port's .air hold the clip.

Usage:
  audit_special_states.py [--chars kyo,robert] [--verbose]
"""
import argparse
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))


def source_cmd(cfg):
    cmd = cfg.get("cmd") or ""
    if not cmd:
        return None
    src = re.sub(r"_SNES\.cmd$", ".cmd", cmd)
    return src if os.path.exists(os.path.join(ROOT, src)) else None


def source_cns_text(base):
    """Every source CNS of a package: <base>.cns, <base>-*.cns, helpers."""
    base = re.sub(r"_SNES\.cns$", ".cns", base)
    d = os.path.dirname(base)
    stem = os.path.basename(base)[:-4]
    txt = []
    for pat in (stem + ".cns", stem + "-*.cns", "Helper.cns", "common_kof.cns",
                "Config.cns", "Member.cns", "Constants.cns"):
        for f in sorted(glob.glob(os.path.join(ROOT, d, pat))):
            if "_SNES" in f or "-Mr-Karate" in f:
                continue
            txt.append(open(f, encoding="utf-8", errors="replace").read())
    return "".join(txt)


def dispatch_states(cmd_path):
    """States the .cmd dispatches from its [State -1] blocks."""
    txt = open(os.path.join(ROOT, cmd_path), encoding="utf-8",
               errors="replace").read()
    out = {}
    for m in re.finditer(r"\[State -1([^\]]*)\](.*?)(?=\n\[|\Z)", txt,
                         flags=re.S):
        v = re.search(r"^\s*value\s*=\s*(\d+)\s*$", m.group(2), flags=re.M)
        if not v:
            continue
        st = int(v.group(1))
        if not (1000 <= st < 30000):
            continue
        c = re.search(r'command\s*=\s*"([^"]+)"', m.group(2))
        out.setdefault(st, set()).add(c.group(1) if c else m.group(1).strip())
    return out


def parse_cns_states(txt):
    out = {}
    for m in re.finditer(r"^\[Statedef (\d+)\](.*?)(?=^\[Statedef |\Z)", txt,
                         flags=re.M | re.S):
        st = int(m.group(1))
        body = m.group(2)
        head = body.split("[State", 1)[0]
        a = re.search(r"^anim\s*=\s*(\d+)", head, flags=re.M)
        ctl = {c.group(1).lower() for c in
               re.finditer(r"^\s*type\s*=\s*(\w+)", body, flags=re.M | re.I)}
        nxt = set()
        for v in re.findall(r"^value\s*=\s*(\d+)\s*$", body, flags=re.M):
            if int(v) >= 1000:
                nxt.add(int(v))
        for v in re.findall(r"stateno\s*=\s*(\d+)", body):
            nxt.add(int(v))
        out[st] = {"anim": int(a.group(1)) if a else None,
                   "ctrl": ctl, "next": nxt}
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--chars")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()
    import build_fight as B

    only = {c.strip() for c in args.chars.split(",")} if args.chars else None
    total = 0
    for name in sorted(B.CHARS):
        if only and name not in only:
            continue
        cfg = B.CHARS[name]
        scmd = source_cmd(cfg)
        if not scmd:
            continue
        cns_text = source_cns_text(cfg["cns"])
        if not cns_text:
            continue
        states = parse_cns_states(cns_text)
        src = dispatch_states(scmd)
        port = set(cfg.get("moves", {}).values())
        port |= {st for _sid, st, _a in B.POST_CAL_REACTIVATED.get(name, ())}
        missing = sorted(s for s in src if s not in port)
        # an "entrance" is missing when it chains into a state the port maps
        entrances = [s for s in missing
                      if (states.get(s) or {}).get("next", set()) & port]
        air = B.parse_air(cfg["air"])
        rows = []
        for s in missing:
            info = states.get(s, {})
            kind = ("entrada" if s in entrances else "golpe")
            atk = sorted((info.get("ctrl") or set()) & {"hitdef", "projectile",
                                                    "helper"})
            anim = info.get("anim")
            rows.append((s, kind, anim, anim in air if anim is not None else None,
                         ",".join(atk)))
        if not rows:
            continue
        total += len(rows)
        print(f"\n{name}  ({scmd})")
        for s, kind, anim, ok, atk in rows:
            flag = "" if ok in (True, None) else "  SEM CLIPE"
            print(f"  {s:5d} {kind:8s} anim {str(anim):5s} "
                  f"{'ok' if ok else 'faltando':8s} {atk:22s}{flag}")
    print(f"\n{total} estados da origem sem slot no port"
          + ("" if total else "  (nada a fazer)"))


if __name__ == "__main__":
    main()
