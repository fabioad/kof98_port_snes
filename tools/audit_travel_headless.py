#!/usr/bin/env python3
"""Find specials/supers that should travel but sit still in the port.

Two passes:

* static (default): for every compiled move sid, walk the source CNS from the
  move's root state through its *automatic* ChangeState chain and collect the
  horizontal motion the source declares (Statedef `velset`, VelSet, VelAdd,
  PosAdd).  Then read the generated tables (`build/gen_fight/<char>_spr.inc`)
  and check whether the sid (or a TransTab descendant) carries any horizontal
  motion at all: EVelTab entry velocity, ActTab op5/op1, PosTab.  A move with
  source motion but no compiled motion is a candidate.

* --measure: take a snapshot of the current ROM and enter each candidate in
  the headless core, recording the attacker's x-range while the move is
  active.  dx < 2 px confirms the move is planted.  Use a frozen ROM/MSU pair
  (KOF_FROZEN_ROM) so a concurrent build cannot mix evidence.

The interesting candidates are the ones where the source moves inside a
*follow-up* state (1600 -> 1601) or through VelAdd/PosAdd/Time-range VelSet,
because only the root state's Statedef `velset` and the controllers anchored
on an AnimElem/Time=N reach the port tables directly.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import build_fight as bf  # noqa: E402

NUM = re.compile(r"\s*(-?\d+(?:\.\d+)?)")


def lead(value, default=0.0):
    if value is None:
        return default
    m = NUM.match(str(value))
    return float(m.group(1)) if m else default


def numbers(value):
    return [float(v) for v in re.findall(r"-?\d+(?:\.\d+)?", str(value))]


def read_states(path):
    """state -> [controller dict], state -> Statedef header dict."""
    headers, ctrls = {}, {}
    current_state = None
    current = None
    for raw in bf._read_text_any(path).splitlines():
        line = raw.split(";", 1)[0].strip()
        if not line:
            continue
        m = re.match(r"\[statedef\s+(-?\d+)\]", line, re.I)
        if m:
            current_state = int(m.group(1))
            headers.setdefault(current_state, {})
            current = None
            continue
        if re.match(r"\[state\b[^\]]*\]", line, re.I):
            current = {"triggers": []}
            ctrls.setdefault(current_state, []).append(current)
            continue
        if "=" not in line:
            continue
        key, value = (p.strip() for p in line.split("=", 1))
        key = key.lower()
        if current is not None:
            current[key] = value
            if key.startswith("trigger"):
                current["triggers"].append(value)
        elif current_state is not None:
            headers[current_state][key] = value
    return headers, ctrls


def automatic(triggers):
    """ChangeState fires on its own (Time/AnimTime/AnimElem only)."""
    if not triggers:
        return False
    for t in triggers:
        tl = t.lower()
        if re.search(r"command\s*=|movecontact|movehit|stateno\s*=|prevstateno|"
                     r"var\(|fvar\(|enemynear|p2bodydist|numhelper|"
                     r"random|roundstate|ctrl\s*=", tl):
            return False
    return any(re.search(r"\btime\b|\banimtime\b|\banimelem", t, re.I)
               for t in triggers)


def motion_rows(ctrl_list):
    """(kind, x, extractable, triggers) for horizontal body motion."""
    out = []
    for c in ctrl_list:
        t = (c.get("type") or "").strip().lower()
        if t not in ("velset", "veladd", "posadd"):
            continue
        xraw = c.get("x")
        if xraw is None:
            continue
        x = lead(xraw)
        if not x:
            if any(numbers(xraw)):
                out.append((t, 0.0, False, ",".join(c["triggers"])[:60]))
            continue
        trig = [tt.lower() for tt in c["triggers"]]
        has = lambda pat: any(re.search(pat, tt) for tt in trig)  # noqa: E731
        if t == "veladd":
            extractable = False           # no VelAdd path in the extractor
        elif t == "posadd":
            extractable = (has(r"\banimelem\s*=\s*\d+")
                           or any(re.match(r"\s*time\s*=\s*0\s*$", tt)
                                  for tt in trig)
                           or any("var(" in tt for tt in trig))
        else:  # velset
            extractable = (has(r"\banimelem\s*=\s*\d+")
                           or has(r"\banimelemtime\s*\(\s*\d+")
                           or has(r"\btime\s*=\s*\d+"))
        out.append((t, x, extractable, ",".join(c["triggers"])[:60]))
    return out


def movemap(name):
    cfg = bf.CHARS[name]
    moves = dict(cfg.get("moves", {}))
    for sid, (state, _anim) in bf.POST_CAL_SUPERS.get(name, {}).items():
        moves.setdefault(sid, state)
    for sid, state, _anim in bf.POST_CAL_REACTIVATED.get(name, ()):
        moves[sid] = state
    p = ROOT / "build/gen_fight" / f"{name}_remaining_specials.json"
    if p.exists():
        try:
            moves = {int(s): int(st) for s, st in
                     json.loads(p.read_text())["moves"].items()}
        except Exception:
            pass
    return moves


def label_body(text, label):
    m = re.search(r"^" + re.escape(label) + r":\n(.*?)(?=^\w[^\n]*:|\Z)",
                  text, re.M | re.S)
    return m.group(1) if m else ""


def dbs(body):
    rows = []
    for line in body.splitlines():
        line = line.split(";", 1)[0].strip()
        if not line.startswith(".db"):
            continue
        try:
            rows.append([int(v.strip().replace("$", "0x"), 0)
                         for v in line[3:].split(",")])
        except ValueError:
            pass
    return rows


def parse_tables(name, tables_dir):
    """EVelTab vx, ActTab rows, PosTab rows, BindTab presence, TransTab links."""
    text = (tables_dir / f"{name}_spr.inc").read_text()

    evel = {}
    lines = [ln.strip() for ln in label_body(text, f"{name}EVelTab").splitlines()
             if ln.strip()]
    i = 0
    while i < len(lines):
        ln = lines[i]
        if not ln.startswith(".db"):
            i += 1
            continue
        sid = int(ln[3:].split(",")[0].strip().replace("$", "0x"), 0)
        if sid == 0xFF:
            break
        vx = 0
        if i + 1 < len(lines) and lines[i + 1].startswith(".dw"):
            vx = int(lines[i + 1][3:].split(";")[0].split(",")[0]
                     .strip().replace("$", "0x"), 0)
            i += 1
        evel[sid] = vx - 0x10000 if vx >= 0x8000 else vx
        i += 1

    def ptr_table(label):
        out = []
        for ln in label_body(text, label).splitlines():
            ln = ln.split(";", 1)[0].strip()
            m = re.match(r"\.dw\s+(\S+)", ln)
            if m:
                out.append(m.group(1))
        return out

    acts, pos, binds = {}, {}, {}
    for sid, ptr in enumerate(ptr_table(f"{name}ActTab")):
        if ptr == "0":
            continue
        rows = [tuple(r[:4]) for r in dbs(label_body(text, ptr))
                if len(r) >= 4 and r[0] != 0xFF]
        if rows:
            acts[sid] = rows
    for sid, ptr in enumerate(ptr_table(f"{name}PosTab")):
        if ptr == "0":
            continue
        rows = []
        for r in dbs(label_body(text, ptr)):
            if r and r[0] == 0xFF:
                break
            if len(r) >= 2:
                rows.append((r[0], r[1] - 256 if r[1] >= 128 else r[1]))
        if rows:
            pos[sid] = rows
    for sid, ptr in enumerate(ptr_table(f"{name}BindTab")):
        if ptr != "0":
            binds[sid] = True

    trans = []
    lines = [ln.split(";", 1)[0].strip() for ln in
             label_body(text, f"{name}TransTab").splitlines()
             if ln.split(";", 1)[0].strip()]
    i = 0
    while i < len(lines):
        if lines[i].startswith(".db"):
            vals = [int(v.strip().replace("$", "0x"), 0)
                    for v in lines[i][3:].split(",")]
            if vals and vals[0] == 0xFF:
                break
            if (len(vals) >= 3 and i + 1 < len(lines)
                    and lines[i + 1].startswith(".dw")
                    and vals[0] <= 255 and vals[1] <= 255):
                trans.append((vals[0], vals[1]))
                i += 2
                continue
        i += 1
    return evel, acts, pos, binds, trans


def compiled_motion(sid, evel, acts, pos, trans, depth=2):
    seen, stack = set(), [(sid, 0)]
    while stack:
        s, d = stack.pop()
        if s in seen or d > depth:
            continue
        seen.add(s)
        for row in acts.get(s, ()):
            op, arg = row[1], row[2]
            if op in (5, 1) and (arg - 256 if arg >= 128 else arg) != 0:
                return f"act{s} op{op} arg{arg}"
        if any(dx for _e, dx in pos.get(s, ())):
            return f"pos{s}"
        if evel.get(s):
            return f"evel{s}={evel[s]}"
        for frm, to in trans:
            if frm == s and to:
                stack.append((to, d + 1))
    return None


def static_scan(tables_dir, threshold_sid=48):
    rows = []
    for name in bf.CHARS:
        cfg = bf.CHARS[name]
        if not cfg.get("cns"):
            continue
        path = bf.asset_path(cfg["cns"])
        if not Path(path).exists():
            continue
        try:
            evel, acts, pos, binds, trans = parse_tables(name, tables_dir)
        except FileNotFoundError:
            print(f"missing {name}_spr.inc (build first)", file=sys.stderr)
            continue
        headers, ctrls = read_states(path)
        moves = movemap(name)
        for sid, state in sorted(moves.items()):
            if sid < threshold_sid or binds.get(sid):
                continue                  # normals / system slots / grabs
            seen, stack, chain = set(), [(state, 0)], []
            while stack:
                s, d = stack.pop()
                if s in seen or d > 2 or s <= 0:
                    continue
                seen.add(s)
                chain.append(s)
                for c in ctrls.get(s, ()):
                    if (c.get("type") or "").lower() != "changestate":
                        continue
                    if not automatic(c["triggers"]):
                        continue
                    try:
                        nxt = int(float((c.get("value") or "-1")
                                        .split(",")[0]))
                    except ValueError:
                        continue
                    if nxt > 0:
                        stack.append((nxt, d + 1))
            attack = any(
                (c.get("type") or "").lower()
                in ("hitdef", "reversaldef", "projectile")
                for s in chain for c in ctrls.get(s, ()))
            if not attack:
                continue
            moving = []
            for s in chain:
                moving += [(s, *r) for r in motion_rows(ctrls.get(s, ()))]
                hv = headers.get(s, {}).get("velset")
                if hv and lead(hv):
                    moving.append((s, "header", lead(hv), True, hv.strip()))
            if not moving:
                continue
            if compiled_motion(sid, evel, acts, pos, trans):
                continue
            rows.append({"char": name, "sid": sid, "state": state,
                         "chain": chain, "moving": moving})
    return rows


def measure(rows, rom, out_path):
    sys.path.insert(0, str(ROOT / "tools"))
    import audit_specials_headless as au
    from calibration.headless import Core
    from test_counter_grab_headless import CORE, boot_select, enter_fight

    by_char = {}
    for row in rows:
        by_char.setdefault(row["char"], []).append(row["sid"])
    core = Core(CORE, rom)
    core.fast = True
    select = boot_select(core)
    measured = {}
    for ch, sids in by_char.items():
        try:
            enter_fight(core, select, ch, "kyo" if ch != "kyo" else "iori")
            core.ram[0x1090] = core.ram[0x1091] = 0
            au.settle(core)
            base = core.save()
            info = au.character(ch, ROOT / "build/gen_fight")
        except Exception as exc:
            print(ch, "boot failed", repr(exc), file=sys.stderr)
            continue
        for sid in sids:
            best = {"error": "no_entry"}
            for rule in [r for r in info["rules"] if r["sid"] == sid]:
                for dist in (24, 48, 64):
                    try:
                        r = au.attempt(core, base, info, rule, distance=dist,
                                       hold=2)
                    except Exception:
                        continue
                    if not r.get("entered"):
                        continue
                    xr = r.get("x_range") or [0, 0]
                    dx = abs(xr[1] - xr[0])
                    if best.get("error") or dx > best["dx"]:
                        best = {"dx": round(dx, 1), "distance": dist,
                                "damage": r.get("damage"),
                                "ticks": r.get("ticks")}
            measured[f"{ch}:{sid}"] = best
            print(f"{ch}:{sid} {best}", flush=True)
            Path(out_path).write_text(json.dumps(measured, indent=1))
    core.close()
    return measured


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tables", default=str(ROOT / "build/gen_fight"))
    ap.add_argument("--out", default=str(ROOT / "build/travel_candidates.json"))
    ap.add_argument("--measure", action="store_true")
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()

    rows = static_scan(Path(args.tables))
    Path(args.out).write_text(json.dumps(rows, indent=1))
    for row in rows:
        mv = ", ".join(f"s{s}:{k}{x:+g}{'' if ok else '!'}"
                       for s, k, x, ok, _t in row["moving"])
        print(f"{row['char']:14s} sid {row['sid']:3d} st {row['state']:5d} "
              f"chain={row['chain']} | {mv}")
    print(f"\n{len(rows)} candidates -> {args.out}")
    if args.measure:
        measured = measure(rows, args.rom,
                           Path(args.out).with_name("travel_measured.json"))
        planted = {k: v for k, v in measured.items()
                   if isinstance(v.get("dx"), (int, float)) and v["dx"] < 2}
        print(f"\n{len(planted)} planted (dx < 2 px):")
        for key, val in sorted(planted.items()):
            print(f"  {key:16s} dx={val['dx']} dmg={val.get('damage')}")


if __name__ == "__main__":
    main()
