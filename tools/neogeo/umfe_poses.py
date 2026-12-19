#!/usr/bin/env python3
"""Arcade hurtboxes outside the attacks: stand, walk, crouch, jumps, run,
backdash, guard and the hit reactions.

    UMFE_TMP=/tmp/x UMFE_JOBS=8 python3 tools/neogeo/umfe_poses.py run [chars]
    python3 tools/neogeo/umfe_poses.py summary [chars]

tools/neogeo/umfe_probe.lua runs, per fighter (P1, from its 2P savestate):

  * 'pose' experiments: P1 alone performs the input (idle, 6, 4, 2, 8/9/7,
    66, 44) with P2 far away;
  * 'victim' experiments: P2 (whoever the savestate holds) attacks P1, who
    stands, crouches, guards or crouch-guards, to log P1's guard and hit
    reactions.

The arcade action number of P1 (+0x72) splits each run into phases (jump
squat, rising, falling, landing; crouching, crouched, standing up; guard
pose, guard-hit; hit reaction), and each phase is the arcade side of one
port animation.  The port keeps its own element lengths: every element
takes the most common arcade hurtbox set of the ticks it covers, mapped by
time over one arcade cycle (looping clips) or over the whole phase.

Output tools/umfe_pose_hurt.json, applied by build_fight.py when the clip's
sprites still match:

    {char: {anim: {"sid": port sid or slot, "sprites": [[g, n], ...],
                   "hurt": [[[x1, y1, x2, y2], ...] per element]}}}
"""
import collections
import json
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))

import umfe_measure as um  # noqa: E402
import umfe_anims as ua  # noqa: E402

OUT = ROOT / "work/neogeo/umfe"
RESULT = ROOT / "tools/umfe_pose_hurt.json"
TMP = Path(os.environ.get("UMFE_TMP", "/tmp/umfe_mame"))
VDISTS = (45, 65)


def script():
    lines = ["idle 230 pose 5 1 150",
             "walkf 230 pose 6 50 55",
             "walkb 200 pose 4 50 55",
             "crouch 230 pose 2 40 75",
             "jumpu 230 pose 8 6 75",
             "jumpf 230 pose 9 6 75",
             "jumpb 230 pose 7 6 75",
             "run 230 pose 6,5,6*40 2 60",
             "backdash 230 pose 4,5,4*4 2 60"]
    for d in VDISTS:
        for name, mode, keys in (("vA", "victim", "5A"), ("vC", "victim", "5C"),
                                 ("vB2", "victim", "2B"),
                                 ("vB2cr", "victimcr", "2B"),
                                 ("vC2cr", "victimcr", "2C"),
                                 ("vCg", "victimg", "5C"),
                                 ("vB2gc", "victimgc", "2B")):
            lines.append(f"{name}_{d} {d} {mode} {keys} 2 90")
    return "\n".join(lines) + "\n"


def run_char(char):
    state = um.STATES / "kof98" / f"2p_{char}.sta"
    if not state.is_file():
        return char, "no state"
    work = TMP / f"{char}_pose"
    (work / "nv").mkdir(parents=True, exist_ok=True)
    (work / "cfg").mkdir(parents=True, exist_ok=True)
    (work / "script.txt").write_text(script())
    log = OUT / f"{char}_pose.log"
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy",
               UMFE_SCRIPT=str(work / "script.txt"), UMFE_OUT=str(log),
               UMFE_ACTION="1")
    cmd = ["mame", "kof98", "-rompath", str(ROOT), "-bios", "us",
           "-plugin", "dummy", "-autoboot_script", str(um.PROBE),
           "-video", "none", "-sound", "none", "-nothrottle",
           "-nvram_directory", str(work / "nv"),
           "-cfg_directory", str(work / "cfg"),
           "-state", f"2p_{char}", "-state_directory", str(um.STATES)]
    try:
        subprocess.run(cmd, env=env, cwd=ROOT, stdout=subprocess.DEVNULL,
                       stderr=subprocess.DEVNULL, timeout=900)
    except subprocess.TimeoutExpired:
        return char, "timeout"
    return char, "ok" if log.is_file() else "no log"


def read_log(path):
    exps, cur = {}, None
    for line in open(path):
        head = line.split()[0] if line.strip() else ""
        if head == "EXP":
            cur = {"ticks": {}, "act": [], "v": {}}
            exps[line.split()[1]] = cur
        elif cur is None:
            continue
        elif head == "ACTION":
            t, a = line.split()[1:3]
            cur["act"].append((int(t), int(a, 16)))
        elif head == "V":
            t, stop, life = map(int, line.split()[1:4])
            cur["v"][t] = (stop, life)
        elif re.match(r"^\d", line):
            parts = line.split("|")
            v = parts[0].split()
            cur["ticks"][int(v[0])] = {"h": int(v[2]),
                                       "boxes": ua.parse_boxes(parts[1])}
    for e in exps.values():
        e["n"] = max(e["ticks"], default=-1) + 1
        acts, a, k = [], None, 0
        for t in range(e["n"]):
            while k < len(e["act"]) and e["act"][k][0] <= t:
                a = e["act"][k][1]
                k += 1
            acts.append(a)
        e["action"] = acts
    return exps


def hurt_at(e, t, scale):
    """Hurt boxes (ids 1-9) plus the guard boxes (10-11): while guarding the
    arcade swaps the body boxes for guard boxes, the ones attacks collide
    with; the port tests its guard against the hurt boxes."""
    return tuple(sorted(tuple(round(v * scale) for v in ua.uc.arcade_rect(b))
                        for k, b in e["ticks"][t]["boxes"]
                        if k != "P" and 1 <= k <= 11))


def segment(e, pred):
    """First run of ticks satisfying pred(t)."""
    out = []
    for t in range(e["n"]):
        if t in e["ticks"] and pred(t):
            out.append(t)
        elif out:
            break
    return out


def mode_action(e, lo, hi):
    c = collections.Counter(e["action"][t] for t in range(lo, min(hi, e["n"])))
    return c.most_common(1)[0][0] if c else None


def contact(e):
    for t in sorted(e["v"]):
        stop, life = e["v"][t]
        if t > 0 and (stop > 0 or life < 103):
            return t
    return None


def period(seq):
    """Smallest repeat of the hurtbox sequence (the clip's loop)."""
    n = len(seq)
    if len(set(seq)) <= 1:
        return 1
    for p in range(4, n // 2 + 1):
        same = sum(seq[t] == seq[t + p] for t in range(n - p))
        if same >= 0.95 * (n - p):
            return p
    return n


def collect(exps, scale):
    """{port sid: (ticks of hurt sets, loops?)}."""
    out = {}

    def h(e, ticks):
        return [hurt_at(e, t, scale) for t in ticks if t in e["ticks"]]

    e = exps.get("idle")
    if e:
        out[0] = (h(e, [t for t in range(10, e["n"]) if e["action"][t] == 0]),
                  True)
    for name, sid in (("walkf", 1), ("walkb", 2), ("run", 45)):
        e = exps.get(name)
        if e:
            a = mode_action(e, 15, 45)
            if a:
                out[sid] = (h(e, segment(e, lambda t: e["action"][t] == a)),
                            True)
    e = exps.get("crouch")
    if e:
        hold = mode_action(e, 15, 38)
        first = segment(e, lambda t: e["action"][t] not in (0, None))
        if hold and first:
            down = [t for t in first if t < 40 and e["action"][t] != hold]
            down = [t for t in down if t < min(
                [x for x in first if e["action"][x] == hold] or [99])]
            out[12] = (h(e, down), False)
            out[3] = (h(e, segment(e, lambda t: e["action"][t] == hold)),
                      True)
            out[13] = (h(e, [t for t in first if t >= 40 and
                             e["action"][t] != hold]), False)
    for name, sid in (("jumpu", 4), ("jumpf", 15), ("jumpb", 16)):
        e = exps.get(name)
        if not e:
            continue
        air = segment(e, lambda t: e["ticks"][t]["h"] != 0)
        if not air:
            continue
        pre = [t for t in range(1, air[0]) if e["action"][t] not in (0, None)]
        out.setdefault(14, (h(e, pre), False))
        out[sid] = (h(e, air), False)
        land = [t for t in range(air[-1] + 1, e["n"])
                if e["action"][t] not in (0, None)]
        land = segment({"n": e["n"], "ticks": e["ticks"]},
                       lambda t: t in land)
        out.setdefault(17, (h(e, land), False))
    e = exps.get("backdash")
    if e:
        out[46] = (h(e, segment(e, lambda t: t > 0 and
                                e["action"][t] not in (0, None))), False)
    # guard: pose before the contact, guard-hit after it (same action run)
    for stance, pose_sid, hit_slot in (("vCg", 27, 42), ("vB2gc", 28, 43)):
        for d in VDISTS:
            e = exps.get(f"{stance}_{d}")
            c = contact(e) if e else None
            if not c:
                continue
            ga = e["action"][c - 1]
            pre = [t for t in range(c) if e["action"][t] == ga]
            hit_a = e["action"][min(c + 2, e["n"] - 1)]
            post = segment(e, lambda t: t >= c and e["action"][t] == hit_a)
            if pre and post:
                out[pose_sid] = (h(e, pre), True)
                out[hit_slot] = (h(e, post), False)
                break
    # hit reactions: from the contact while P1 keeps the reaction action
    for keys, slot in (("vC", 31), ("vA", 31), ("vB2", 34), ("vC2cr", 37),
                       ("vB2cr", 37)):
        if slot in out:
            continue
        for d in VDISTS:
            e = exps.get(f"{keys}_{d}")
            c = contact(e) if e else None
            if not c:
                continue
            ra = e["action"][min(c + 2, e["n"] - 1)]
            if ra in (0, None, 0x17):
                continue
            ticks = segment(e, lambda t: t >= c and e["action"][t] == ra)
            out[slot] = (h(e, ticks), False)
            out[f"action{slot}"] = ra
            break
    # a low hit with the high reaction belongs to anim 5000, not 5010
    if out.get("action34") is not None and \
            out.get("action34") == out.get("action31"):
        out.pop(34)
    return {k: v for k, v in out.items() if isinstance(k, int) and v[0]}


def spread(frames, loopstart, ticks, loops):
    """Arcade hurt set for every element of a port clip."""
    if loops:
        ticks = ticks[:period(ticks)]
    n = len(ticks)
    dur = [f[4] for f in frames]
    known = sum(t for t in dur if 0 < t < 255)
    dur = [t if 0 < t < 255 else max(1, n - known) for t in dur]
    total = sum(dur)
    out, acc = [], 0
    for d in dur:
        a = int(acc * n / total)
        b = max(a + 1, int((acc + d) * n / total))
        window = ticks[a:min(b, n)] or [ticks[min(a, n - 1)]]
        out.append(collections.Counter(window).most_common(1)[0][0])
        acc += d
    return out


def summarise(name, bf):
    path = OUT / f"{name}_pose.log"
    if not path.is_file():
        return {}
    cfg = bf.CHARS[name]
    scale = cfg.get("coord_scale", 1)
    air = bf.parse_air(bf.asset_path(cfg["air"]))
    anims = dict(cfg["anims"])
    data = collect(read_log(path), scale)
    res = {}
    for sid in (0, 1, 2, 3, 4, 12, 13, 14, 15, 16, 17, 27, 28, 31, 34, 37,
                42, 43, 45, 46):
        if sid not in data or anims.get(sid) not in air:
            continue
        anum = anims[sid]
        if str(anum) in res:
            continue                     # shared clip: the first sid wins
        frames, loopstart = air[anum]
        if not frames:
            continue
        ticks, loops = data[sid]
        if not all(ticks):
            ticks = [t for t in ticks if t]
            if not ticks:
                continue
        hurt = spread(frames, loopstart, ticks, loops)
        res[str(anum)] = {"sid": sid,
                          "sprites": [[f[0], f[1]] for f in frames],
                          "hurt": [[list(b) for b in s] for s in hurt]}
    return res


def main():
    import build_fight as bf
    cmd = sys.argv[1] if len(sys.argv) > 1 else "summary"
    chars = sys.argv[2:] or sorted(p.stem[3:] for p in
                                   (um.STATES / "kof98").glob("2p_*.sta"))
    chars = [c for c in chars if c in bf.CHARS]
    if cmd == "run":
        jobs = int(os.environ.get("UMFE_JOBS", "6"))
        with ThreadPoolExecutor(jobs) as ex:
            for char, status in ex.map(run_char, chars):
                print(char, status, flush=True)
    result = json.loads(RESULT.read_text()) if RESULT.exists() else {}
    for c in chars:
        res = summarise(c, bf)
        if res:
            result[c] = res
        else:
            result.pop(c, None)
    RESULT.write_text(json.dumps(result, separators=(",", ":"),
                                 sort_keys=True) + "\n")
    print(f"wrote {RESULT.relative_to(ROOT)}: "
          f"{sum(len(v) for v in result.values())} clips, "
          f"{len(result)} fighters")


if __name__ == "__main__":
    main()
