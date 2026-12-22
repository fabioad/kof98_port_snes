#!/usr/bin/env python3
"""Ground-normal pushback of the port, side by side with the arcade.

The arcade numbers come from the MAME logs of tools/neogeo/umfe_probe.lua,
summarised by tools/neogeo/pushback_arcade.py: every contact of a light
normal pushes the victim 28/29 px, every heavy contact 62/63 px, on hit and
on guard (the CD on guard ~85 px).

Here each normal is placed at the arcade distances (mid-screen), the victim
stands (hit), crouch-guards ("block") or stand-guards ("blockhigh") until the
contact, keeps guarding through the blockstun and then lets go.  The script follows both fighters until
the victim is back to idle and both X stop moving, and reports:

  push  victim travel from the tick before the first contact
  self  attacker travel over the same window
  hits  contacts (victim HP drops / hit-guard state re-entries)

    python3 tools/probe_pushback_headless.py [--char kyo ...] [--json out]
"""
import argparse
import json
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools" / "neogeo"))

from calibration.headless import Core                          # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
FP1, FP2 = 0x4000, 0x4040
F_X, F_Y, F_STATE, F_HP = 0, 2, 8, 16
S_IDLE, S_CROUCH = 0, 3
S_HIT, S_AGUARD, S_GHIT = 9, 29, 30
REACT = {S_HIT, S_AGUARD, S_GHIT, 10, 18}
B, Y, UP, DOWN, LEFT, RIGHT, A, X, R = 0, 1, 4, 5, 6, 7, 8, 9, 11
BTN = {"A": Y, "B": B, "C": X, "D": A}
# arcade distances (umfe_measure.py): close 30, far 56/70/90, crouch 44..90
DISTS = {"cl": (30,), "far": (56, 70, 90), "cr": (44, 56, 70)}
NORMALS = ["clA", "clB", "clC", "clD", "farA", "farB", "farC", "farD",
           "crA", "crB", "crC", "crD", "CD"]
# port fighter name -> arcade log name
ARCADE_NAME = {"heavyd": "heavyd"}
X1 = 34                 # attacker start: STAGE_L is 24, STAGE_R 232


def buttons_of(key):
    if key == "CD":
        return {R}
    kind, btn = key[:-1], key[-1]
    b = {BTN[btn]}
    return b | {DOWN} if kind == "cr" else b


def place(core, dist):
    core.put(FP1 + F_X, X1 << 8)
    core.put(FP2 + F_X, (X1 + dist) << 8)
    core.put(FP1 + F_HP, 200)
    core.put(FP2 + F_HP, 200)


def settle(core):
    """Wait until both fighters stand idle on the floor: a knockdown from
    the previous experiment must not leak into the next one."""
    core.buttons = [set(), set()]
    for _ in range(400):
        if all(core.ram[fp + F_STATE] == S_IDLE and not core.word(fp + F_Y)
               for fp in (FP1, FP2)):
            return
        core.step()


def measure(core, key, dist, mode):
    settle(core)
    place(core, dist)
    guard = {"hit": set(), "block": {DOWN, RIGHT},
             "blockhigh": {RIGHT}}[mode]
    core.buttons = [set(), set(guard)]
    core.step(24)
    press = buttons_of(key)
    hp = core.word(FP2 + F_HP)
    contact = before = None
    hits, prev_react = 0, False
    x1s, x2s, quiet = [], [], 0
    for t in range(1, 200):
        core.buttons[0] = set(press) if t <= 2 else set()
        x1p, x2p = core.word(FP1 + F_X), core.word(FP2 + F_X)
        core.step()
        st = core.ram[FP2 + F_STATE]
        react = st in REACT
        hp2 = core.word(FP2 + F_HP)
        if contact is None and (react or hp2 < hp):
            contact, before = t, (x1p, x2p)
        # The arcade keeps a guarding victim blocking for the whole
        # blockstun, whatever the pad says; the port needs back held
        # (GuardCheckFar), so hold it while the reaction lasts and let go
        # afterwards (a held back would walk the victim away).
        if contact is not None:
            core.buttons[1] = set(guard) if react and guard else set()
        if contact is not None and ((react and not prev_react) or hp2 < hp):
            hits += 1
        hp, prev_react = hp2, react
        if contact is None:
            if t > 90:
                break
            continue
        if core.word(FP2 + F_Y):
            break                              # launched / knocked down
        x1s.append(core.word(FP1 + F_X))
        x2s.append(core.word(FP2 + F_X))
        idle = not react and core.ram[FP1 + F_STATE] in (S_IDLE, S_CROUCH)
        moving = len(x2s) > 1 and (x2s[-1] != x2s[-2] or x1s[-1] != x1s[-2])
        quiet = quiet + 1 if idle and not moving else 0
        if quiet >= 8:
            break
    airborne = bool(core.word(FP2 + F_Y))
    core.buttons = [set(), set()]
    core.step(90)
    if contact is None or not x2s or airborne:
        return None
    return {"dist": dist, "mode": mode,
            "push": round((x2s[-1] - before[1]) / 256, 1),
            "self": round((x1s[-1] - before[0]) / 256, 1),
            "hits": hits}


def summarise(samples, mode):
    s = [m for m in samples if m["mode"] == mode]
    if not s:
        return None
    return {"push": statistics.median(m["push"] for m in s),
            "self": statistics.median(m["self"] for m in s),
            "hits": max(m["hits"] for m in s), "n": len(s),
            "min": min(m["push"] for m in s),
            "max": max(m["push"] for m in s)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--char", action="append")
    ap.add_argument("--victim", default="kyo")
    ap.add_argument("--json")
    args = ap.parse_args()
    chars = args.char or ["kyo"]
    core = Core(args.core, args.rom)
    out = {}
    try:
        sel = boot_select(core)
        for ch in chars:
            try:
                enter_fight(core, sel, ch, args.victim)
            except Exception as exc:                 # noqa: BLE001
                print(f"== {ch}: {exc}")
                continue
            core.ram[0x1091] = 0                     # P2 is a human dummy
            per = {}
            for key in NORMALS:
                kind = "cl" if key.startswith("cl") else \
                    "cr" if key.startswith("cr") else "far"
                dists = (48, 60) if key == "CD" else DISTS[kind]
                rows = []
                for mode in ("hit", "block", "blockhigh"):
                    for d in dists:
                        m = measure(core, key, d, mode)
                        if m:
                            rows.append(m)
                per[key] = {mode: summarise(rows, mode)
                            for mode in ("hit", "block", "blockhigh")}
                per[key]["raw"] = rows
            out[ch] = per
            print(f"== {ch}")
            for key in NORMALS:
                parts = []
                for mode in ("hit", "block", "blockhigh"):
                    s = per[key][mode]
                    if s:
                        parts.append(f"{mode} push {s['push']:>5} self "
                                     f"{s['self']:>5} x{s['hits']}")
                print(f"  {key:5} " + " | ".join(parts))
            sys.stdout.flush()
    finally:
        core.close()
    if args.json:
        json.dump(out, open(args.json, "w"), indent=1)


if __name__ == "__main__":
    sys.exit(main())
