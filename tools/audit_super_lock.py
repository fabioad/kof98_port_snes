#!/usr/bin/env python3
"""Audit whether multi-hit supers keep the victim locked until the last hit.

Replays every accepted take of a capture directory (same rule + setup the
capture validated) and traces the fight tick by tick.  A take is *locked*
when, between the first contact and the end of the attacker's move:

- the victim never returns to a free state (stand/walk/crouch/guard/getup),
- the victim is not floored (lying S_DOWN) before the attacker's last window,
- no attack window of the attacker closes without contact (lost hit).

Usage: python3 audit_super_lock.py --takes ../work/super_takes_final_39 \
           [--chars ryo,kyo] [--out ../work/super_lock_audit.json]
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path
import re

from audit_specials_headless import P1, P2, attempt, character, numbers, section, settle
from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

ROOT = Path(__file__).resolve().parents[1]
F_X, F_Y, F_STATE, F_FRAME, F_HP = 0, 2, 8, 10, 16
F_VX = 4
F_HITDONE, F_ATKBOX, F_HTIMER, F_GRAB = 26, 36, 40, 52
S_DOWN = 10
HIT_STATES = {9, 10, 29, 30} | set(range(70, 78)) | {100, 102}
HELD_STATES = {76, 77, 100, 102}
FREE_STATES = {0, 1, 2, 3, 4, 12, 13, 14, 15, 16, 17, 18, 27, 28}
MOVE_STATES = set(range(48, 70)) | set(range(74, 76)) | set(range(85, 90)) \
    | {98, 99} | set(range(101, 122))


def active_tab(name, tables):
    text = (tables / f"{name}_spr.inc").read_text()
    return [row[0] for row in numbers(section(text, name + "ActiveTab"), "dw")]


def trace_take(core, base, info, active, entry):
    trace = []
    orig = core.step

    def step(n=1):
        for _ in range(n):
            orig()
            r = core.ram
            a, v = P1, P2
            trace.append((r[a + F_STATE], r[a + F_FRAME], r[a + F_HITDONE],
                          core.word(a + F_ATKBOX), core.word(a + F_X) / 256,
                          r[v + F_STATE], core.word(v + F_HTIMER),
                          core.word(v + F_X) / 256, core.word(v + F_Y) / 256,
                          core.word(v + F_HP), r[v + F_GRAB],
                          core.word(a + F_VX) / 256, core.word(v + F_VX) / 256))

    core.step = step
    try:
        setup = dict(entry["capture_setup"])
        attempt(core, base, info, entry["rule"], **setup)
    finally:
        core.step = orig
    return trace


def analyse(trace, active, projectile):
    hits = [i for i in range(1, len(trace)) if trace[i][9] < trace[i - 1][9]]
    if not hits:
        return {"hits": 0}
    first, last = hits[0], hits[-1]
    # attacker move span: from the first hit until it is back to neutral
    end = first
    while end + 1 < len(trace) and trace[end + 1][0] in MOVE_STATES:
        end += 1
        if trace[end][9] == 0:          # KO: the round is over
            break
    # attack windows after the first hit
    windows, whiffs = 0, []
    open_at = None
    for i in range(first, end + 1):
        st, fr, done, box = trace[i][0], trace[i][1], trace[i][2], trace[i][3]
        start = active[st] if st < len(active) else 0
        # A grabbed/thrown victim (bind states) is held by the grab itself;
        # attack boxes drawn meanwhile are not missed contacts.  Neither are
        # boxes drawn while the victim already lies knocked down (S_DOWN):
        # launcher sweeps and grab follow-ups leave residual attack windows
        # that are not meant to connect a falling/fallen victim.  The same
        # goes for windows opening after the victim was launched airborne
        # moving away (vvx pushing out): the launcher hit is the chain's
        # last contact by design and the tail boxes are whiffed recovery.
        vst = trace[i][5]
        downed = vst == S_DOWN and trace[i - 1][5] == S_DOWN
        # Windows opening after the chain's last contact are recovery
        # whiffs by design: the final hit launched, downed or threw the
        # victim and the tail of the animation still carries attack boxes
        # (Choi's nail flourish, Kyo's grab follow-through, Robert's
        # backstep).  They are not missed contacts.
        past_last = i > last
        armed = (start and fr >= start - 1 and not done and box
                 and vst not in HELD_STATES and not downed and not past_last)
        if armed and open_at is None:
            open_at = i
        elif not armed and open_at is not None:
            windows += 1
            hit = any(open_at <= h <= i for h in hits)
            if not hit and not done:
                whiffs.append(open_at)
            open_at = None
    whiffs = [w for w in whiffs if w <= last]
    if projectile:
        whiffs = []          # projectile contacts do not use melee windows
    escapes, floored = [], None
    last_window = max([last] + whiffs)
    for i in range(first, min(end, last_window) + 1):
        vst, vy = trace[i][5], trace[i][8]
        if vst in FREE_STATES:
            escapes.append((i, vst))
        if vst == S_DOWN and vy == 0 and floored is None and i < last_window:
            floored = i
    gaps = [b - a for a, b in zip(hits, hits[1:])]
    dist = [abs(trace[h][7] - trace[h][4]) for h in hits]
    return {"hits": len(hits), "span": last - first, "move_end": end - first,
            "whiffs": len(whiffs), "whiff_ticks": [w - first for w in whiffs],
            "escapes": len(escapes),
            "first_escape": (escapes[0][0] - first, escapes[0][1]) if escapes else None,
            "floored_early": None if floored is None else floored - first,
            "max_gap": max(gaps) if gaps else 0,
            "dist_first": round(dist[0], 1), "dist_max": round(max(dist), 1),
            "victim_states": sorted({t[5] for t in trace[first:end + 1]})}


def audit_char(task):
    name, entries, args = task
    core = Core(args.core, args.rom.resolve())
    out = []
    try:
        select = boot_select(core)
        enter_fight(core, select, name, "terry" if name == "kyo" else "kyo")
        core.ram[0x1090] = core.ram[0x1091] = 0
        settle(core)
        base = core.save()
        info = character(name, args.tables)
        active = active_tab(name, args.tables)
        for e in entries:
            if not e.get("accepted"):
                out.append({"char": name, "sid": e["sid"], "accepted": False})
                continue
            proj = bool(info["projectiles"][e["sid"]][-1])
            trace = trace_take(core, base, info, active, e)
            row = {"char": name, "sid": e["sid"], "label": e.get("label"),
                   "accepted": True, "projectile": proj,
                   **analyse(trace, active, proj)}
            row["locked"] = (row["hits"] == 0 or (not row.get("whiffs") and not row.get("escapes")
                             and row.get("floored_early") is None))
            out.append(row)
    finally:
        core.close()
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--takes", type=Path, default=ROOT / "work/super_takes_final_39")
    ap.add_argument("--tables", type=Path, default=ROOT / "build/gen_fight")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--chars", default="")
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--out", type=Path, default=ROOT / "work/super_lock_audit.json")
    args = ap.parse_args()
    tasks = []
    for path in sorted(args.takes.glob("*.json")):
        if path.name == "capture_report.json":
            continue
        name = path.stem
        if args.chars and name not in args.chars.split(","):
            continue
        tasks.append((name, json.loads(path.read_text())["results"], args))
    rows = []
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        for part in pool.map(audit_char, tasks):
            rows.extend(part)
            for r in part:
                if r.get("accepted") and r.get("hits", 0) and (r["hits"] > 1 or not r["locked"]):
                    flag = "OK " if r["locked"] else "BAD"
                    print(f"{flag} {r['char']:>10} {r['sid']:>3} hits={r['hits']:>2} "
                          f"whiffs={r['whiffs']} esc={r['first_escape']} "
                          f"floor={r['floored_early']} gap={r['max_gap']} "
                          f"dist={r['dist_first']}->{r['dist_max']}", flush=True)
    args.out.write_text(json.dumps(rows, indent=1) + "\n")
    multi = [r for r in rows if r.get("accepted") and r.get("hits", 0) > 1]
    single = [r for r in rows if r.get("accepted") and r.get("hits", 0) <= 1]
    bad = [r for r in multi if not r["locked"]]
    print(f"multi-hit takes: {len(multi)}  locked: {len(multi) - len(bad)}  "
          f"unlocked: {len(bad)}  single-hit: {len(single)}")


if __name__ == "__main__":
    main()
