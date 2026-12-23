#!/usr/bin/env python3
"""Arcade timing, hurtboxes and hitboxes for the standing/crouching/CD normals.

    python3 tools/neogeo/umfe_anims.py [chars]

Reads the per-tick logs of tools/neogeo/umfe_measure.py
(work/neogeo/umfe/<char>.log, KOF '98 in MAME) and writes
tools/umfe_normal_anims.json:

    {char: {anim: {"sprites": [[g, n], ...],
                   "frames": [[ticks, clsn1, clsn2], ...]}}}

Each whiffed normal is recorded from the press to the first tick P1 can act
again (minus the jump latency measured on the same savestate), one box set
per tick.  The AIR elements of the port's animation are kept, in order, and
only their lengths change: a dynamic programme splits the arcade ticks into
as many runs as there are elements so that

  * an element with Clsn1 lands on ticks where the arcade attack box is out
    (and the reverse), which puts startup / active / recovery on the arcade
    values, and
  * each run covers ticks with the same arcade boxes where it can.

Every element then takes the arcade boxes of its run: the hurtboxes always,
the attack box only on the elements that already had a Clsn1 (the HitDef
windows of the port are indexed by element).  build_fight.py applies the
rows when the element count and sprites still match the final clip.

Close normals (clA..clD) go to tools/umfe_close_anims.json, keyed by the
far sid 5-8.  build_fight.py emits them as a second animation body the close
profile points at (src/engine/close_normals.asm).  The rows are fitted on the
close clip of the source ("src": its action); where the source has none, on
the far clip's elements (after its own retime).
"""
import collections
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))

import close_normals  # noqa: E402
import umfe_compare as uc  # noqa: E402

ARC = ROOT / "work/neogeo/umfe/arcade_frames.json"
LOGS = ROOT / "work/neogeo/umfe"
OUT = ROOT / "tools/umfe_normal_anims.json"
CLOSE_OUT = ROOT / "tools/umfe_close_anims.json"
KEYS = ("farA", "farB", "farC", "farD", "crA", "crB", "crC", "crD", "CD")
BOX = re.compile(r"(\d+|P):(-?\d+),(-?\d+),(\d+),(\d+)")
WRONG_PHASE = 20          # cost of an active element on an idle tick


def parse_boxes(text):
    out = []
    for m in BOX.finditer(text):
        k = m.group(1)
        out.append(("P" if k == "P" else int(k),
                    tuple(int(v) for v in m.groups()[1:])))
    return out


def read_exps(path):
    exps, cur = {}, None
    for line in open(path):
        if line.startswith("EXP"):
            cur = {"rows": {}}
            exps[line.split()[1]] = cur
            continue
        if cur is None:
            continue
        head = line.split()[0]
        if head in ("START", "CONTACT", "ACT1", "ACT2"):
            cur[head] = int(line.split()[1])
        elif re.match(r"^\d", line):
            parts = line.split("|")
            cur["rows"][int(parts[0].split()[0])] = parse_boxes(parts[1])
    return exps


def boxes_of(row, scale):
    hurt = sorted(tuple(round(v * scale) for v in uc.arcade_rect(b))
                  for k, b in row if k != "P" and 1 <= k <= 9)
    att = sorted(tuple(round(v * scale) for v in uc.arcade_rect(b))
                 for k, b in row if k != "P" and 12 <= k <= 54)
    return tuple(hurt), tuple(att)


def split(ticks, frames, gap=WRONG_PHASE):
    """Element runs [(a, b)] over the arcade ticks, see the module doc.

    gap: cost per tick of an idle element between two active ones while the
    arcade box is out (two contacts drawn over one arcade active phase)."""
    n, d = len(frames), len(ticks)
    if n > d:
        return None
    active = [bool(f[6]) for f in frames]
    act = [i for i, on in enumerate(active) if on] or [n]
    total = sum(max(1, f[4]) for f in frames)
    cum = [0]
    for f in frames:
        cum.append(cum[-1] + max(1, f[4]))
    target = [d * c / total for c in cum]
    att = [bool(t[1]) for t in ticks]
    # prefix counts of active ticks
    pa = [0]
    for a in att:
        pa.append(pa[-1] + a)

    def cost(i, a, b):
        on = pa[b] - pa[a]
        wrong = (b - a - on) if active[i] else on
        same = sum(1 for t in range(a, b) if ticks[t] != ticks[a])
        phase = gap if not active[i] and act[0] < i < act[-1] \
            else WRONG_PHASE
        return phase * wrong + same

    inf = float("inf")
    dp = [[inf] * (d + 1) for _ in range(n + 1)]
    par = [[-1] * (d + 1) for _ in range(n + 1)]
    dp[0][0] = 0.0
    for i in range(1, n + 1):
        for b in range(i, d - (n - i) + 1):
            for a in range(i - 1, b):
                if dp[i - 1][a] == inf:
                    continue
                c = dp[i - 1][a] + cost(i - 1, a, b) + \
                    1e-4 * (b - target[i]) ** 2
                if c < dp[i][b]:
                    dp[i][b], par[i][b] = c, a
    if dp[n][d] == inf:
        return None
    runs, b = [], d
    for i in range(n, 0, -1):
        a = par[i][b]
        runs.append((a, b))
        b = a
    return runs[::-1]


def phases(active_ticks):
    on = [i for i, a in enumerate(active_ticks) if a]
    if not on:
        return None
    return on[0], on[-1] - on[0] + 1, len(active_ticks) - on[-1] - 1


def resample(seq, n):
    return [seq[int(i * len(seq) / n)] for i in range(n)]


def stretch(ticks, frames):
    """Arcade ticks reshaped so every element gets at least one tick of its
    own phase: startup/active get the missing ticks (each element still
    shows at least once), the recovery gives them back, so the total
    length stays the arcade one.  None if the recovery cannot pay."""
    on = [i for i, t in enumerate(ticks) if t[1]]
    s, a = on[0], on[-1] - on[0] + 1
    r = len(ticks) - s - a
    act = [i for i, f in enumerate(frames) if f[6]]
    ns, na = act[0], act[-1] - act[0] + 1
    nr = len(frames) - ns - na
    s2, a2 = max(s, ns), max(a, na)
    r2 = len(ticks) - s2 - a2
    if r2 < max(nr, 1):
        return None
    head = [ticks[0]] * (s2 - s) + ticks[:s]
    mid = resample(ticks[s:s + a], a2)
    tail = resample(ticks[s + a:], r2) if r else []
    return head + mid + tail


def retime(frames, exp, start, scale, delta, relax=False,
           gap=WRONG_PHASE):
    """(row, None) with the arcade lengths and boxes for the AIR elements
    of a whiffed normal, or (None, reason).  relax: when the elements do
    not fit the arcade phases, stretch() the ticks (row["approx"])."""
    dur = exp["ACT1"] - start - 4 - delta
    tick_rows = [exp["rows"].get(t) for t in range(start, start + dur)]
    if dur <= 0 or None in tick_rows:
        return None, None
    ticks = [boxes_of(r, scale) for r in tick_rows]
    if not any(t[1] for t in ticks):
        return None, "no arcade box"
    row, why = fit(frames, ticks, gap)
    if row is None and relax and why.startswith("structure"):
        alt = stretch(ticks, frames)
        if alt:
            row, _ = fit(frames, alt, gap)
            if row is not None:
                row["approx"] = [list(phases([bool(t[1]) for t in ticks])),
                                 list(phases([bool(t[1]) for t in alt]))]
    return row, why if row is None else None


def fit(frames, ticks, gap=WRONG_PHASE):
    arc_ph = phases([bool(t[1]) for t in ticks])
    dur = len(ticks)
    # A clip that ends on its active element (Vice's and Rugal's
    # crouching normals) has no element left for the recovery:
    # append one, a copy of the wind-up pose.  Appending keeps the
    # element indices of the HitDef/cancel/ActTab rows valid.
    src = list(frames)
    if frames[-1][6] and arc_ph[2] > 0:
        f0 = frames[0]
        src.append((f0[0], f0[1], f0[2], f0[3], 1, f0[5], [], f0[7]))
    runs = split(ticks, src, gap)
    if runs is None:
        return None, (f"too short: {len(frames)} elements > {dur} "
                      f"arcade ticks")
    union_att = sorted({b for t in ticks for b in t[1]})
    out = []
    for (a, b), f in zip(runs, src):
        hurt, att = collections.Counter(ticks[a:b]).most_common(1)[0][0]
        if f[6]:
            att = att or tuple(sorted(
                {x for t in ticks[a:b] for x in t[1]})) or tuple(union_att)
        else:
            att = ()
        out.append([b - a, [list(r) for r in att], [list(r) for r in hurt]])
    new_ph = phases(sum(([bool(f[6])] * (b - a)
                         for (a, b), f in zip(runs, src)), []))
    old_ph = uc.air_profile(frames)
    old_ph = (old_ph[0], old_ph[1], old_ph[2] - old_ph[0] - old_ph[1])
    if new_ph != arc_ph:
        # Different structure (two hits in the arcade, one in the AIR, or
        # the reverse): keep the source clip.
        return None, (f"structure differs: st/act/rec air "
                      f"{old_ph[0]}/{old_ph[1]}/{old_ph[2]}, arcade "
                      f"{arc_ph[0]}/{arc_ph[1]}/{arc_ph[2]}")
    row = {"sprites": [[f[0], f[1]] for f in frames], "frames": out,
           "_old": old_ph, "_arc": arc_ph}
    if len(src) > len(frames):
        f0 = frames[0]
        row["append"] = [f0[0], f0[1], f0[2], f0[3], f0[5]]
    return row, None


def main():
    import build_fight as bf
    arc = json.loads(ARC.read_text())
    only = set(sys.argv[1:])
    result = json.loads(OUT.read_text()) if only and OUT.exists() else {}
    close_result = (json.loads(CLOSE_OUT.read_text())
                    if only and CLOSE_OUT.exists() else {})
    report = collections.Counter()
    for name in sorted(arc):
        if name not in bf.CHARS or (only and name not in only):
            continue
        cfg = bf.CHARS[name]
        scale = cfg.get("coord_scale", 1)
        air = bf.parse_air(bf.asset_path(cfg["air"]))
        anims = dict(cfg["anims"])
        anims.update(bf.UMFE_FAR_NORMALS.get(name, {}))
        normal_sids = set(uc.FAR.values())
        users = collections.defaultdict(set)
        for sid, a in anims.items():
            users[a].add(sid)
        exps = read_exps(LOGS / f"{name}.log")
        delta = arc[name]["jumpbase"].get("act1", 7) - 7
        rows = {}
        for key in KEYS:
            sid = uc.FAR[key]
            anim = anims.get(sid)
            exp = exps.get(f"{key}_whiff")
            if anim not in air or not exp or "ACT1" not in exp:
                continue
            if users[anim] - normal_sids:
                print(f"{name:9} {key:4} anim {anim}: shared with sids "
                      f"{sorted(users[anim] - normal_sids)}, skipped")
                report["shared"] += 1
                continue
            frames, loopstart = air[anim]
            if loopstart or any(f[4] <= 0 or f[4] >= 255 for f in frames):
                report["loop"] += 1
                continue
            start = 1 if key == "CD" else 5
            row, why = retime(frames, exp, start, scale, delta)
            if row is None:
                if why:
                    print(f"{name:9} {key:4} anim {anim}: {why}")
                report[why.split(":")[0] if why else "no data"] += 1
                continue
            prev = rows.get(str(anim))
            if prev and prev["frames"] != row["frames"]:
                print(f"{name:9} {key:4} anim {anim}: shared by two normals, "
                      f"kept the first")
                continue
            rows[str(anim)] = row
            report["moves"] += 1
            if row.pop("_old") != row.pop("_arc"):
                report["retimed"] += 1
        # close normals: the far clip's elements (with its appended recovery
        # element) on the arcade close timing and boxes
        close = {}
        orig_path = bf.asset_path(cfg["air"]) + ".orig"
        orig = bf.parse_air(orig_path) if Path(orig_path).exists() else {}
        headers = bf.parse_cns(
            bf.asset_path(cfg["cns"]), scale, cfg.get("damage_scale", 1),
            char=name, char_scale=bf.char_scale_for(name, cfg))[3]
        for key, sid in zip(uc.CLOSE, range(5, 9)):
            anim = anims.get(sid)
            exp = exps.get(f"{key}_whiff")
            if anim not in air or not exp or "ACT1" not in exp:
                continue
            frames, loopstart = air[anim]
            own = close_normals.art_clip(name, sid, air, orig, headers,
                                         frames)
            if own:
                row, why = retime(own[2], exp, 5, scale, delta, relax=True)
                if row is None:
                    row, why = retime(own[2], exp, 5, scale, delta,
                                      relax=True, gap=1)
                if row is None:
                    # build_fight.py keeps the source's own timing.
                    print(f"{name:9} {key:4} close clip {own[1]}: {why}")
                    report["close source timing"] += 1
                    continue
                row.pop("_old"), row.pop("_arc")
                if row.get("approx"):
                    (s0, a0, r0), (s1, a1, r1) = row["approx"]
                    print(f"{name:9} {key:4} close clip {own[1]}: st/act/rec "
                          f"arcade {s0}/{a0}/{r0}, clip {s1}/{a1}/{r1}")
                    report["close approx"] += 1
                row["src"] = own[1]
                close[str(sid)] = row
                report["close own"] += 1
                continue
            if loopstart or any(f[4] <= 0 or f[4] >= 255 for f in frames):
                continue
            base = list(frames)
            far = rows.get(str(anim))
            if far:
                base = [(*f[:4], t, *f[5:]) for f, (t, _a, _h)
                        in zip(frames, far["frames"])]
            if far and far.get("append"):
                f0 = frames[0]
                base.append((f0[0], f0[1], f0[2], f0[3],
                             far["frames"][len(frames)][0], f0[5], [], f0[7]))
            row, why = retime(base, exp, 5, scale, delta, relax=True)
            if row is None:
                print(f"{name:9} {key:4} close (anim {anim}): {why}")
                report["close skipped"] += 1
                continue
            row.pop("_old"), row.pop("_arc")
            if row.get("approx"):
                (s0, a0, r0), (s1, a1, r1) = row["approx"]
                print(f"{name:9} {key:4} close (anim {anim}): st/act/rec "
                      f"arcade {s0}/{a0}/{r0}, clip {s1}/{a1}/{r1}")
                report["close approx"] += 1
            row["anim"] = anim
            row["base"] = len(base)
            close[str(sid)] = row
            report["close"] += 1
        if close:
            close_result[name] = close
        if rows:
            result[name] = rows
        elif name in result:
            result.pop(name)
    OUT.write_text(json.dumps(result, separators=(",", ":"), sort_keys=True)
                   + "\n")
    CLOSE_OUT.write_text(json.dumps(close_result, separators=(",", ":"),
                                    sort_keys=True) + "\n")
    print(dict(report))
    print(f"wrote {OUT.relative_to(ROOT)}: "
          f"{sum(len(v) for v in result.values())} animations, "
          f"{len(result)} fighters")


if __name__ == "__main__":
    main()
