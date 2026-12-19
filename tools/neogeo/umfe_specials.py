#!/usr/bin/env python3
"""Blockstun of the special moves and supers, measured in the arcade.

    UMFE_TMP=/tmp/x UMFE_JOBS=8 python3 tools/neogeo/umfe_specials.py run [chars]
    python3 tools/neogeo/umfe_specials.py summary

The motions come from each fighter's MUGEN CMD (the same file the port's
command matcher reads), so every measured row is tied to the port sids that
enter that state.  Each ground special is performed 60 px from the victim
(tools/neogeo/umfe_probe.lua, sequential input) three times: hitting, guarded
crouching and guarded standing.

For the guarded runs the victim's hitstop counter (+0x148, loaded with
hitstop + 2 on every contact) marks the last contact; the victim holds up
from the first contact on, so

    total = first airborne tick - jump latency - last contact

is the time the victim stays stuck after the last hit (hitstop + blockstun),
the one that decides the frame advantage.  The split between hitstop and
blockstun is not used: the victim counter does not always hold the hitstop,
while the total repeats exactly.  build_fight.py turns it into the port's
guard time, total - PauseTab[sid] (the port freezes both fighters for the
pause and counts the blockstun after it).  A guarded run counts only when
its life loss (chip) is under half of the hitting run's; when both the
crouching and the standing guard landed they must agree within a tick.

Output: work/neogeo/umfe/<char>_sp.log and tools/umfe_special_guard.json
    {char: {sid: {"state", "keys", "total", "hits", ...}}}
    (sids with "rule": true take the system rule, RULE_TOTAL)
"""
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

OUT = ROOT / "work/neogeo/umfe"
RESULT = ROOT / "tools/umfe_special_guard.json"
TMP = Path(os.environ.get("UMFE_TMP", "/tmp/umfe_mame"))
DIST = 60
DIRS = {"F": "6", "B": "4", "D": "2", "U": "8", "DF": "3", "DB": "1",
        "UF": "9", "UB": "7"}
BTNS = {"x": "A", "y": "C", "a": "B", "b": "D"}
NOT_SPECIAL = set(range(0, 23)) | {67}


def parse_cmd(path):
    """{command name: numpad keys} and [(state, command, air?)]."""
    raw = open(path, "rb").read().decode("cp932", "replace")
    lines = [l.split(";")[0].strip() for l in raw.splitlines()]
    blocks, cur = [], None
    for l in lines:
        m = re.match(r"^\[(.*)\]$", l)
        if m:
            cur = {"head": m.group(1).strip(), "kv": []}
            blocks.append(cur)
        elif cur is not None and "=" in l:
            k, v = l.split("=", 1)
            cur["kv"].append((k.strip().lower(), v.strip()))
    commands, entries = {}, []
    for b in blocks:
        kv = b["kv"]
        if b["head"].lower() == "command":
            name = next((v.strip('"') for k, v in kv if k == "name"), None)
            cmd = next((v for k, v in kv if k == "command"), None)
            if name and cmd and name not in commands:
                keys = motion(cmd)
                if keys:
                    commands[name] = keys
        elif b["head"].lower().startswith("state -1"):
            typ = next((v.lower() for k, v in kv if k == "type"), "")
            val = next((v for k, v in kv if k == "value"), "")
            if typ != "changestate" or not val.strip().isdigit():
                continue
            trig = " ".join(v for k, v in kv if k.startswith("trigger"))
            names = re.findall(r'command\s*=\s*"([^"]+)"', trig, re.I)
            air = bool(re.search(r"statetype\s*=\s*A\b", trig, re.I))
            # follow-ups (only from another state) cannot start from idle
            if re.search(r"\b(prev)?stateno\s*(=|!=\s*\[)|movecontact|"
                         r"movehit|moveguarded|numhelper", trig, re.I) and \
                    not re.search(r"\bctrl\b", trig, re.I):
                continue
            for n in names:
                entries.append((int(val), n, air))
    return commands, entries


def motion(cmd):
    """MUGEN command string -> probe keys ('2,3,6A'), or None."""
    steps = []
    for tok in [t.strip() for t in cmd.split(",") if t.strip()]:
        hold = None
        m = re.match(r"^~(\d+)\s*(.*)$", tok)
        if m:
            hold, tok = int(m.group(1)), m.group(2)
        tok = tok.lstrip("~/>$").strip()
        parts = [p.strip().lstrip("$/~") for p in tok.split("+")]
        d, b = "", ""
        for p in parts:
            if p in DIRS:
                d = DIRS[p]
            elif p in BTNS:
                b += BTNS[p]
            else:
                return None
        if hold:
            steps.append(f"{d or '5'}*{max(hold, 30) + 4}")
        elif b and steps and not d:
            prev = steps[-1].split("*")[0]
            steps[-1] = prev + b if prev.isdigit() else prev + b
        else:
            steps.append((d or "5") + b)
    if not steps or not re.search(r"[ABCD]", steps[-1]):
        return None
    if len(steps) == 1:
        return None                      # one-button: a normal
    return ",".join(steps)


def specials(name, cfg, bf):
    commands, entries = parse_cmd(bf.asset_path(cfg["cmd"]))
    moves = dict(cfg["moves"])
    by_state = {}
    for sid, st in moves.items():
        if sid not in NOT_SPECIAL:
            by_state.setdefault(st, []).append(sid)
    out, seen = [], set()
    for state, cname, air in entries:
        if air or state not in by_state or state in seen:
            continue
        keys = commands.get(cname)
        if not keys:
            continue
        seen.add(state)
        out.append((state, keys, sorted(by_state[state])))
    # supers: the arcade input (tools/kof98_arcade_moves_v2.json) wins over
    # the CMD, whose author often simplified the motion
    rows = {r[0]: r for r in out}
    for sid, (keys, dist) in arcade_supers(name).items():
        state = moves.get(sid)
        if state is None or state not in by_state:
            continue
        rows[state] = (state, keys, sorted(by_state[state]), dist)
    return [r if len(r) == 4 else (*r, DIST) for r in rows.values()]


PORT_BTN = {"Y": "A", "B": "B", "X": "C", "A": "D"}


def arcade_supers(name):
    """{port sid: (probe keys, distance)} from the arcade move list."""
    path = ROOT / "tools/kof98_arcade_moves_v2.json"
    moves = json.loads(path.read_text())["characters"].get(name, {})
    out = {}
    for m in moves.get("moves", ()):
        inp, sid = m.get("arcade_input"), m.get("port_sid")
        if not inp or sid is None or "air" in inp or "during" in inp:
            continue
        mt = re.match(r"^(\d+)\+([ABCDPK/]+)", inp.replace(" ", ""))
        if not mt:
            continue
        motion, btn = mt.groups()
        if len(btn) != 1 or btn in "PK":
            port = (m.get("port_command") or "").split(" + ")[-1]
            port = re.findall(r"\b([YXAB])\b", port)
            btn = "".join(sorted({PORT_BTN[b] for b in port})) or btn[0]
            if btn in "PK":
                btn = "A" if btn == "P" else "B"
        keys = ",".join(motion[:-1]) + "," + motion[-1] + btn
        if m.get("is_sdm") or "MAX" in inp:
            keys = "5ABC*3,5*50," + keys    # MAX activation first
        out[sid] = (keys, 25 if "close" in inp else DIST)
    return out


STEP = 4                # frames per direction: at 2 the arcade drops the
                        # doubled motions of the supers (Kyo 236236A)


def paced(keys):
    steps = keys.split(",")
    out = [st if "*" in st or i == len(steps) - 1 else f"{st}*{STEP}"
           for i, st in enumerate(steps)]
    # the last direction alone for 2 frames, then with the button: pressed
    # on the same frame the arcade drops the doubled super motions
    last = out[-1]
    if len(steps) > 1 and last[0].isdigit() and len(last) > 1:
        out.insert(len(out) - 1, f"{last[0]}*2")
    return ",".join(out)


def script_for(rows):
    # The first experiment of a run loses motion inputs (Kyo's 236236A came
    # out as a far A there and as the super in the second experiment): an
    # empty warm-up experiment goes first.
    lines = ["warmup 230 pose 5 1 20"]
    for state, keys, _sids, dist in rows:
        keys = paced(keys)
        for mode in ("hit", "block", "blockhigh"):
            lines.append(f"s{state}_{mode} {dist} {mode} {keys} 2 300")
    return "\n".join(lines) + "\n"


# P1 actions 0x50-0x74 are the normals for every fighter (close, far,
# crouching, CD); command normals come from the whiffed run.
NORMAL_ACTIONS = (0x50, 0x74)
# KOF '98 system rule for guarded specials and supers: 124 of the 139 moves
# that came out (projectiles included) leave the victim stuck 28 ticks after
# the last contact, the heavy class (11 hitstop + 17 blockstun).  The ground
# specials whose motion the arcade did not take (the CMD input differs) and
# the guest cast get the rule; the measured exceptions keep their own value.
RULE_TOTAL = 28
NORMAL_KEYS = [k for _, k, _ in um.NORMALS] + \
    [d + b for d in "63" for b in "ABCD"]


def normals_script():
    """Whiffed normals and command normals: their P1 action numbers."""
    lines = []
    for keys in dict.fromkeys(NORMAL_KEYS):
        lines.append(f"n{keys} 230 whiff {keys} 2 120")
        lines.append(f"c{keys} 40 closewhiff {keys} 2 120")
    return "\n".join(lines) + "\n"


# P1 power stocks (+0x1E3), set before every experiment: the clean
# savestates start without one, and the supers came out as normals.
STOCKS = "1E3=3"


def run_one(char, row):
    """One special per MAME run, from the clean savestate: a super or a
    knockdown leaves the fighters in states the probe's reset cannot clear
    (P1 kept sliding back into the next experiment)."""
    state = row[0] if row else "normals"
    work = TMP / f"{char}_sp_{state}"
    (work / "nv").mkdir(parents=True, exist_ok=True)
    (work / "cfg").mkdir(parents=True, exist_ok=True)
    script = work / "script.txt"
    script.write_text(script_for([row]) if row else normals_script())
    log = work / "out.log"
    log.unlink(missing_ok=True)
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy",
               UMFE_SCRIPT=str(script), UMFE_OUT=str(log), UMFE_ACTION="1",
               UMFE_POKE=STOCKS)
    cmd = ["mame", "kof98", "-rompath", str(ROOT), "-bios", "us",
           "-plugin", "dummy", "-autoboot_script", str(um.PROBE),
           "-video", "none", "-sound", "none", "-nothrottle",
           "-nvram_directory", str(work / "nv"),
           "-cfg_directory", str(work / "cfg"),
           "-state", f"2p_{char}", "-state_directory", str(um.STATES)]
    try:
        subprocess.run(cmd, env=env, cwd=ROOT, stdout=subprocess.DEVNULL,
                       stderr=subprocess.DEVNULL, timeout=600)
    except subprocess.TimeoutExpired:
        return ""
    return log.read_text() if log.is_file() else ""


def run_char(args):
    char, rows, jobs = args
    state = um.STATES / "kof98" / f"2p_{char}.sta"
    if not state.is_file() or not rows:
        return char, "no state" if rows else "no specials"
    with ThreadPoolExecutor(jobs) as ex:
        parts = list(ex.map(lambda r: run_one(char, r), [None] + rows))
    (OUT / f"{char}_sp.log").write_text("".join(parts))
    return char, f"{sum(1 for p in parts[1:] if p)}/{len(rows)} runs"


def read_log(path):
    exps, cur = {}, None
    for line in open(path):
        if line.startswith("EXP"):
            cur = {"rows": [], "actions": []}
            exps[line.split()[1]] = cur
            continue
        if cur is None:
            continue
        head = line.split()[0]
        if head == "ACTION":
            t, a = line.split()[1:3]
            cur["actions"].append((int(t), int(a, 16)))
        elif head == "ACTION2":
            t, a = line.split()[1:3]
            cur.setdefault("actions2", []).append((int(t), int(a, 16)))
        elif head in ("START", "CONTACT", "ACT1", "ACT2"):
            cur[head] = int(line.split()[1])
        elif re.match(r"^\d", line):
            v = line.split("|")[0].split()
            cur["rows"].append({"t": int(v[0]), "p2h": int(v[5]),
                                "life": int(v[7]), "stop": int(v[10]),
                                "p1tmr": v[8], "p2x": int(v[4])})
    return exps


def contacts(exp):
    rows = exp["rows"]
    return [(b["t"], b["stop"]) for a, b in zip(rows, rows[1:])
            if b["stop"] > a["stop"]]


def normal_actions(exps):
    """P1 action numbers of the whiffed normals (idle/crouch excluded)."""
    out = set()
    for name, e in exps.items():
        if name[0] in "nc" and e["actions"]:
            out.update(a for t, a in e["actions"] if t > 0)
    return out


def action_at(exp, t):
    acts = [a for at, a in exp["actions"] if at <= t]
    return acts[-1] if acts else None


def first_contact(exp):
    rows = exp["rows"]
    for r in rows:
        if r["life"] < 103 or r["stop"] > 0:
            return r["t"]
    return None


PREJUMP = 0x03          # system action of the jump squat (every fighter)


def hitstop(exp, t):
    """Attacker freeze after the contact at tick t: P1's animation timer
    (+0x7A) stops while the hit holds both fighters (11 on every normal)."""
    tmr = {r["t"]: r["p1tmr"] for r in exp["rows"]}
    if t not in tmr:
        return None
    k = 1
    while t + k in tmr and tmr[t + k] == tmr[t]:
        k += 1
    return k if t + k in tmr else None


def guard_row(exp):
    """Ticks from the last contact until the victim can act, or None."""
    hits = contacts(exp)
    if not hits or "ACT2" not in exp:
        return None
    last = hits[-1][0]
    total = exp["ACT2"] - um.JUMP_LATENCY - last
    if exp["ACT2"] <= last or total <= 0:
        return None                     # jumped out between two hits
    return {"total": total, "hits": len(hits), "hitstop": hitstop(exp, last),
            "chip": 103 - min(r["life"] for r in exp["rows"])}


def life_hits(exp):
    """Contacts on hit: the victim's hitstop counter (+0x148) does not run
    on every hit, its life does drop."""
    rows = exp["rows"]
    return [(b["t"], 0) for a, b in zip(rows, rows[1:])
            if b["life"] < a["life"]]


def hitstops(exp):
    """Hitstop of every contact on hit (life drops): ticks with P1's
    animation timer and the victim's position both unchanged.  A timer
    parked at 0 (an element held until an event) or still frozen when the
    log ends says nothing."""
    # both fighters frozen: P1's animation timer and the victim's place
    tmr = {r["t"]: (r["p1tmr"], r["p2x"], r["p2h"]) for r in exp["rows"]}
    out = []
    for t, _ in life_hits(exp):
        if tmr.get(t) is None or tmr[t][0] == "0000":
            continue
        k = 1
        while t + k in tmr and tmr[t + k] == tmr[t]:
            k += 1
        if t + k in tmr:
            out.append(k)
    return out


def hit_row(exp):
    """Hit total (hitstop + hitstun after the last hit) when the victim
    recovered on its feet: grounded from the last hit to its jump squat."""
    hits = life_hits(exp)
    if not hits or "ACT2" not in exp:
        return None
    last = hits[-1][0]
    act2 = exp["ACT2"]
    total = act2 - um.JUMP_LATENCY - last
    stops = sorted(hitstops(exp))
    hs = stops[len(stops) // 2] if stops else None
    acts = exp.get("actions2", [])
    squat = [a for t, a in acts if t <= act2 - 1]
    grounded = all(r["p2h"] == 0 for r in exp["rows"]
                   if last <= r["t"] < act2)
    stood = bool(squat) and squat[-1] == PREJUMP and grounded and \
        0 < total <= 60
    return {"hit_total": total if stood else None, "hit_hitstop": hs,
            "hit_stops": stops,
            "hit_hits": len(hits), "knockdown": not stood}


def summarise(char, rows):
    path = OUT / f"{char}_sp.log"
    if not path.is_file():
        return {}
    exps = read_log(path)
    normals = normal_actions(exps)
    if not normals:
        print(f"{char:9} no normal actions in the log, rerun it")
        return {}
    res = {}
    for state, keys, sids, _dist in rows:
        hit = exps.get(f"s{state}_hit")
        dmg = 103 - min(r["life"] for r in hit["rows"]) if hit and \
            hit["rows"] else 0
        if not dmg:
            continue                     # never came out / no contact
        act = action_at(hit, first_contact(hit))
        if act is None or act in normals or NORMAL_ACTIONS[0] <= act <= \
                NORMAL_ACTIONS[1]:
            print(f"{char:9} {state} {keys}: a normal came out "
                  f"(action {act if act is None else hex(act)}), skipped")
            continue
        best = {"state": state, "keys": keys, "damage": dmg, "action": act}
        best.update(hit_row(hit) or {})
        guards = {}
        for mode in ("block", "blockhigh"):
            e = exps.get(f"s{state}_{mode}")
            g = guard_row(e) if e else None
            if g and action_at(e, first_contact(e)) != act:
                g = None                 # another move came out
            if g and g["chip"] * 2 < dmg:
                guards[mode] = g
        totals = sorted(g["total"] for g in guards.values())
        if totals and totals[-1] - totals[0] > 1:
            print(f"{char:9} {state}: crouch/stand guard disagree "
                  f"{totals}, guard skipped")
            guards = {}
        if guards:
            best.update(guards.get("block") or guards["blockhigh"])
            best["modes"] = sorted(guards)
        if "total" not in best and best.get("hit_total") is None and \
                best.get("hit_hitstop") is None:
            continue
        if len(sids) > 1:
            best["sids"] = sids
        for sid in sids:
            res[str(sid)] = best
    return res


def main():
    import build_fight as bf
    cmd = sys.argv[1] if len(sys.argv) > 1 else "summary"
    chars = sys.argv[2:] or sorted(p.stem[3:] for p in
                                   (um.STATES / "kof98").glob("2p_*.sta"))
    chars = [c for c in chars if c in bf.CHARS]
    rows = {c: specials(c, bf.CHARS[c], bf) for c in chars}
    if cmd == "run":
        jobs = int(os.environ.get("UMFE_JOBS", "6"))
        for char in chars:
            print(*run_char((char, rows[char], jobs)), flush=True)
    result = json.loads(RESULT.read_text()) if RESULT.exists() else {}
    for c in chars:
        res = summarise(c, rows[c])
        if res:
            result[c] = res
        else:
            result.pop(c, None)
    # the rule for every fighter's ground specials not measured above
    for c in bf.CHARS:
        try:
            ruled = specials(c, bf.CHARS[c], bf)
        except Exception as exc:         # a guest without a parsable CMD
            print(f"{c:9} no CMD specials ({exc})")
            continue
        got = result.setdefault(c, {})
        for m in got.values():
            if not m.get("total"):
                m["total"], m["guard_rule"] = RULE_TOTAL, True
        for state, keys, sids, _dist in ruled:
            for sid in sids:
                got.setdefault(str(sid), {"total": RULE_TOTAL, "rule": True,
                                          "state": state, "keys": keys})
        if not got:
            result.pop(c)
    RESULT.write_text(json.dumps(result, indent=1, sort_keys=True) + "\n")
    meas = sum(1 for v in result.values() for m in v.values()
               if not m.get("rule"))
    print(f"wrote {RESULT.relative_to(ROOT)}: {meas} measured sids, "
          f"{sum(len(v) for v in result.values()) - meas} by rule, "
          f"{len(result)} chars")


if __name__ == "__main__":
    main()
