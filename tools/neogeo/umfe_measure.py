#!/usr/bin/env python3
"""Measure KOF '98 normals in MAME with umfe_probe.lua.

    python3 tools/neogeo/umfe_measure.py run [chars...]   # MAME -> logs
    python3 tools/neogeo/umfe_measure.py summary          # logs -> JSON

The probe reads the same collision structures the kof-combo-hitboxes overlay
reads in KOF '98 UM/UMFE (player+0x90..0xA4).  Per normal it records the
startup (first frame an attack box is out, counted from the press, so it
includes the arcade's input delay), the active frames and their boxes, the
contact frame, the hitstop, the victim's hit/guard stun and the frame
advantage, all at 60 Hz.

Stun: both fighters hold up once they may; the first airborne frame minus a
constant jump latency marks the first actionable frame.  The latency is
calibrated so Kyo's cr.B gives the UMFE value of 11 (Dream Cancel, System:
"weak attacks: 11 frames"); every other measured value is then independent
of the wiki.

Output: work/neogeo/umfe/<char>.log and work/neogeo/umfe/arcade_frames.json.
"""
import json
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "work/neogeo/umfe"
STATES = ROOT / "work/neogeo/states3"
PROBE = ROOT / "tools/neogeo/umfe_probe.lua"
TMP = Path(os.environ.get("UMFE_TMP", "/tmp/umfe_mame"))

# key, input, close distance (arcade px between axes)
NORMALS = (
    ("clA", "5A", 30), ("clB", "5B", 30), ("clC", "5C", 30), ("clD", "5D", 30),
    ("farA", "5A", 0), ("farB", "5B", 0), ("farC", "5C", 0), ("farD", "5D", 0),
    ("crA", "2A", 0), ("crB", "2B", 0), ("crC", "2C", 0), ("crD", "2D", 0),
    ("CD", "5CD", 0),
)
FAR_DISTS = (56, 70, 90)          # far normals must leave the close range
LOW_DISTS = (44, 56, 70, 90)
WHIFF = 230
JUMP_LATENCY = 4                  # calibrated: Kyo cr.B hit -> 11 (see doc)


def script_for():
    lines = ["jumpbase 120 jump 5 1 60"]
    for key, keys, close in NORMALS:
        if close:
            lines.append(f"{key}_whiff {close} closewhiff {keys} 2 120")
        else:
            lines.append(f"{key}_whiff {WHIFF} whiff {keys} 2 120")
        dists = (close,) if close else (FAR_DISTS if key.startswith("far")
                                        else LOW_DISTS)
        for d in dists:
            for mode in ("hit", "block", "blockhigh"):
                lines.append(f"{key}_{mode}_{d} {d} {mode} {keys} 2 140")
    return "\n".join(lines) + "\n"


def run_char(char):
    state = STATES / "kof98" / f"2p_{char}.sta"
    if not state.is_file():
        return char, "no state"
    work = TMP / char
    (work / "nv").mkdir(parents=True, exist_ok=True)
    (work / "cfg").mkdir(parents=True, exist_ok=True)
    script = work / "script.txt"
    script.write_text(script_for())
    log = OUT / f"{char}.log"
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy",
               UMFE_SCRIPT=str(script), UMFE_OUT=str(log))
    cmd = ["mame", "kof98", "-rompath", str(ROOT), "-bios", "us",
           "-plugin", "dummy", "-autoboot_script", str(PROBE),
           "-video", "none", "-sound", "none", "-nothrottle",
           "-nvram_directory", str(work / "nv"),
           "-cfg_directory", str(work / "cfg"),
           "-state", f"2p_{char}", "-state_directory", str(STATES)]
    subprocess.run(cmd, env=env, cwd=ROOT, stdout=subprocess.DEVNULL,
                   stderr=subprocess.DEVNULL, timeout=1800)
    return char, "ok" if log.is_file() else "no log"


BOX = re.compile(r"(\d+|P):(-?\d+),(-?\d+),(\d+),(\d+)")


def parse_boxes(text):
    out = []
    for m in BOX.finditer(text):
        kind = m.group(1)
        x, y, rx, ry = map(int, m.groups()[1:])
        out.append(("P" if kind == "P" else int(kind), x, y, rx, ry))
    return out


def load(path):
    exps, cur = {}, None
    for line in open(path):
        if line.startswith("EXP"):
            cur = {"rows": []}
            exps[line.split()[1]] = cur
            continue
        if cur is None:
            continue
        head = line.split()[0]
        if head in ("START", "CONTACT", "ACT1", "ACT2"):
            cur[head] = int(line.split()[1])
        elif re.match(r"^\d", line):
            left, p1b, p2b = line.split("|")
            v = left.split()
            cur["rows"].append({
                "t": int(v[0]), "p1x": int(v[1]), "p1h": int(v[2]),
                "p2x": int(v[4]), "p2h": int(v[5]), "life": int(v[7]),
                "p1tmr": v[8], "p1b": parse_boxes(p1b),
                "p2b": parse_boxes(p2b)})
    return exps


def is_attack(box):
    return box[0] != "P" and 12 <= box[0] <= 54


def is_hurt(box):
    return box[0] != "P" and 1 <= box[0] <= 9


def attack_frames(exp):
    """[(t, [boxes])] for the frames an attack box is out."""
    return [(r["t"], [b[1:] for b in r["p1b"] if is_attack(b)])
            for r in exp["rows"] if any(is_attack(b) for b in r["p1b"])]


def hitstop(exp):
    """Frames P1's animation timer stays frozen from the contact on."""
    c = exp.get("CONTACT")
    if c is None:
        return None
    rows = [r for r in exp["rows"] if r["t"] >= c - 1]
    n = 0
    for a, b in zip(rows, rows[1:]):
        if b["p1tmr"] == a["p1tmr"] and b["p1x"] == a["p1x"]:
            n += 1
        else:
            break
    return n


def summarise(char):
    exps = load(OUT / f"{char}.log")
    res = {}
    for key, _keys, _close in NORMALS:
        # The close normals cannot whiff at range (the far one comes out):
        # closewhiff starts them point-blank and moves the victim away as
        # soon as the animation starts.
        w = exps.get(f"{key}_whiff")
        if w and "CONTACT" in w:
            w = None                      # the victim was not moved in time
        entry = {}
        if w:
            frames = attack_frames(w)
            if frames:
                entry["first_active_t"] = frames[0][0]
                entry["active"] = len(frames)
                entry["boxes"] = [[t, bx] for t, bx in frames]
            if "ACT1" in w:
                entry["total_t"] = w["ACT1"] - JUMP_LATENCY - 1
            entry["hurt_whiff"] = [[r["t"], [b[1:] for b in r["p1b"]
                                             if is_hurt(b)]]
                                   for r in w["rows"][:60]]
        for mode in ("hit", "block"):
            cand = [(n, e) for n, e in exps.items()
                    if n.startswith(f"{key}_{mode}") and "CONTACT" in e
                    and "ACT2" in e
                    and (mode != "hit" or
                         min(r["life"] for r in e["rows"]) < 103)
                    and (mode != "block" or
                         min(r["life"] for r in e["rows"]) >= 102)]
            if not cand:
                continue
            name, e = cand[0]
            hs = hitstop(e)
            stop = e["CONTACT"]
            stun = e["ACT2"] - JUMP_LATENCY - stop - (hs or 0)
            row = {"exp": name, "contact_t": stop, "hitstop": hs,
                   "stun": stun}
            if "ACT1" in e:
                row["advantage"] = e["ACT2"] - e["ACT1"]
            xs = [r["p2x"] - r["p1x"] for r in e["rows"] if r["t"] >= stop]
            if xs:
                row["push_px"] = max(xs) - xs[0]
            row["hits"] = sum(1 for a, b in zip(e["rows"], e["rows"][1:])
                              if b["life"] < a["life"])
            entry[mode] = row
        res[key] = entry
    jb = exps.get("jumpbase", {})
    idle = next((r for r in jb.get("rows", [])), None)
    return {"normals": res,
            "jumpbase": {"act1": jb.get("ACT1"), "act2": jb.get("ACT2")},
            "idle_hurt": [b[1:] for b in idle["p1b"] if is_hurt(b)] if idle else [],
            "idle_push": [b[1:] for b in idle["p1b"] if b[0] == "P"] if idle else []}


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "summary"
    OUT.mkdir(parents=True, exist_ok=True)
    if cmd == "run":
        chars = sys.argv[2:] or sorted(p.stem[3:] for p in
                                       (STATES / "kof98").glob("2p_*.sta"))
        jobs = int(os.environ.get("UMFE_JOBS", "6"))
        with ThreadPoolExecutor(jobs) as ex:
            for char, status in ex.map(run_char, chars):
                print(char, status, flush=True)
    if cmd in ("run", "summary"):
        data = {}
        for log in sorted(OUT.glob("*.log")):
            if log.stem.endswith("_test"):
                continue
            data[log.stem] = summarise(log.stem)
        (OUT / "arcade_frames.json").write_text(json.dumps(data, indent=1) + "\n")
        print("wrote", OUT / "arcade_frames.json", len(data), "chars")


if __name__ == "__main__":
    main()
