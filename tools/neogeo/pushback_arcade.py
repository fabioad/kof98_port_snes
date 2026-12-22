#!/usr/bin/env python3
"""Ground-normal pushback measured on the KOF '98 arcade (MAME logs).

Reads the per-frame logs written by umfe_probe.lua (work/neogeo/umfe/<char>.log)
and, for every ground normal (close/far/crouch A-D and CD) that connected in
the hit / block / blockhigh modes, reports:

  push  victim travel from the contact frame until it leaves the ground
        (the probe makes the victim hold up as soon as it can act, so the
        jump marks the end of the reaction and the jump itself is neutral)
  self  attacker travel over the same window (normals that step in, or the
        corner push-back -- the probe starts mid-screen, so normally 0)
  sep   change of the distance between the two fighters (push - self)
  hits  number of contacts (life drops / hitstop re-arms) in the window

Usage:
  pushback_arcade.py [chars...]            table per char
  pushback_arcade.py --json out.json       dump everything
"""
import json
import os
import re
import statistics
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LOGDIR = os.path.join(ROOT, "work", "neogeo", "umfe")
NORMALS = ["clA", "clB", "clC", "clD", "farA", "farB", "farC", "farD",
           "crA", "crB", "crC", "crD", "CD"]
EXP_RE = re.compile(r"^EXP (\S+) dist=(\d+) mode=(\S+) keys=(\S+)")
ROW_RE = re.compile(r"^(\d+) (-?\d+) (-?\d+) ([0-9A-F]{4}) (-?\d+) (-?\d+) "
                    r"([0-9A-F]{4}) (\d+) ([0-9A-F]{4}) ([0-9A-F]{4}) (\d+)")


def parse_log(path):
    exps, cur = [], None
    for line in open(path, errors="replace"):
        m = EXP_RE.match(line)
        if m:
            cur = {"name": m.group(1), "dist": int(m.group(2)),
                   "mode": m.group(3), "keys": m.group(4), "rows": [],
                   "contact": None, "act1": None, "act2": None}
            exps.append(cur)
            continue
        if cur is None:
            continue
        m = ROW_RE.match(line)
        if m:
            cur["rows"].append({
                "t": int(m.group(1)), "x1": int(m.group(2)),
                "h1": int(m.group(3)), "x2": int(m.group(5)),
                "h2": int(m.group(6)), "life": int(m.group(8)),
                "stop": int(m.group(11))})
            continue
        for key, tag in (("contact", "CONTACT "), ("act1", "ACT1 "),
                         ("act2", "ACT2 ")):
            if line.startswith(tag):
                cur[key] = int(line.split()[1])
    return exps


def measure(e):
    """Pushback of one experiment, or None when nothing connected."""
    c = e["contact"]
    if c is None or not e["rows"]:
        return None
    rows = {r["t"]: r for r in e["rows"]}
    before = rows.get(c - 1) or rows.get(c)
    # end of the victim's reaction: last grounded frame before its jump
    end2 = (e["act2"] - 1) if e["act2"] else max(rows)
    end1 = (e["act1"] - 1) if e["act1"] else max(rows)
    end = min(end1, end2)
    if end not in rows or end <= c:
        return None
    last = rows[end]
    # contacts: life drops or the victim's hitstop counter re-armed
    hits, prev_life, prev_stop = 0, before["life"], before["stop"]
    for t in range(c, end + 1):
        r = rows.get(t)
        if not r:
            continue
        if r["life"] < prev_life or (r["stop"] > 0 and prev_stop == 0):
            hits += 1
        prev_life, prev_stop = r["life"], r["stop"]
    # when the victim's travel stopped (last frame it moved)
    settle = c
    for t in range(c, end2 + 1):
        r, p = rows.get(t), rows.get(t - 1)
        if r and p and r["x2"] != p["x2"]:
            settle = t
    return {"dist": e["dist"], "mode": e["mode"],
            "push": last["x2"] - before["x2"],
            "self": last["x1"] - before["x1"],
            "sep": (last["x2"] - last["x1"]) - (before["x2"] - before["x1"]),
            "gap_after": last["x2"] - last["x1"],
            "hits": max(1, hits), "settle": settle - c,
            "airborne": any(rows[t]["h2"] != 0 for t in range(c, end2)
                            if t in rows)}


def collect(chars=None):
    out = {}
    for fn in sorted(os.listdir(LOGDIR)):
        if not fn.endswith(".log") or "_" in fn:
            continue
        ch = fn[:-4]
        if chars and ch not in chars:
            continue
        per = {}
        for e in parse_log(os.path.join(LOGDIR, fn)):
            base = e["name"].split("_")[0]
            if base not in NORMALS or e["mode"] not in ("hit", "block",
                                                         "blockhigh"):
                continue
            m = measure(e)
            if m:
                per.setdefault(base, []).append(m)
        out[ch] = per
    return out


def summary(samples, mode):
    s = [m for m in samples if m["mode"] == mode and not m["airborne"]]
    if not s:
        return None
    return {"push": statistics.median(m["push"] for m in s),
            "self": statistics.median(m["self"] for m in s),
            "sep": statistics.median(m["sep"] for m in s),
            "hits": max(m["hits"] for m in s),
            "n": len(s), "min": min(m["push"] for m in s),
            "max": max(m["push"] for m in s)}


def main():
    args = sys.argv[1:]
    dump = None
    if args[:1] == ["--json"]:
        dump, args = args[1], args[2:]
    data = collect(set(args) or None)
    if dump:
        table = {ch: {n: {mode: summary(v, mode)
                          for mode in ("hit", "block", "blockhigh")}
                      for n, v in per.items()} for ch, per in data.items()}
        json.dump({"summary": table, "raw": data}, open(dump, "w"), indent=1)
        return
    for ch, per in data.items():
        print(f"== {ch}")
        for n in NORMALS:
            if n not in per:
                continue
            parts = []
            for mode in ("hit", "block", "blockhigh"):
                s = summary(per[n], mode)
                if s:
                    parts.append(f"{mode} push {s['push']:>5} self {s['self']:>4}"
                                 f" x{s['hits']}")
            print(f"  {n:5} " + " | ".join(parts))


if __name__ == "__main__":
    main()
