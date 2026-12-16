#!/usr/bin/env python3
"""Hidden pad picks (Orochi forms + Dr. Doom) in every human select path.

Covers the regression where MkSelectFar saved the base fighter in SAFE1
before the Orochi form was resolved (Single Play/Survivor snapped back to
Chris/Shermie/Yashiro at fight load) and where Team Play/Team VS never
called the hidden-pick helper at all.

Uses real menu navigation and joypad presses; only the cursor cell is
seeded, like the other headless select tests.

Run after a PVSnesLib build:
    python3 tools/test_hidden_select_headless.py
"""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
GS, FRAME = 0x1020, 0x1024
M_ITEM, G_MODE = 0xF070, 0x10C0
MSUOK = 0x107A
SEL1, SEL2 = 0x1085, 0x1086
SCUR1, SCUR2 = 0xF052, 0xF053
LOCK1, LOCK2 = 0x108E, 0x108F
CPU1, CPU2 = 0x1090, 0x1091
SAFE1 = 0x7F12
T_STEP = 0x10C7
T_TEAM1, T_TEAM2 = 0x10CB, 0x10CE
T_PICK_SIDE = 0x10D2
ORDER = 15

A, START, L, R = 8, 3, 10, 11

# (label, roster id, cursor cell, held buttons).  Orochi Chris/Shermie/
# Yashiro use L on their base cells; Orochi is L+R on Chris's cell.
OROCHI = [
    ("Orochi Chris", 61, 29, (L,)),
    ("Orochi Shermie", 62, 28, (L,)),
    ("Orochi Yashiro", 63, 27, (L,)),
    ("Orochi", 64, 29, (L, R)),
]
DRDOOM = ("Dr. Doom", 51, 42, (L, R))
NORMAL_CELLS = (3, 6, 36)          # Kyo, Iori, Shingo


def press(core, port=0, held=(), face=A, pre=6, tap=4, post=10):
    core.buttons[port] = set(held)
    core.step(pre)
    core.buttons[port] = set(held) | {face}
    core.step(tap)
    core.buttons[port] = set()
    core.step(post)


def boot_to_select(core, item):
    for _ in range(80):
        if core.ram[GS] == 6:
            break
        press(core, 0, (), START, 4, 4, 10)
    for _ in range(600):
        if core.ram[GS] == 6:
            break
        core.step()
    assert core.ram[GS] == 6, f"mode menu not reached: gs={core.ram[GS]}"
    core.ram[M_ITEM] = item
    press(core, 0, (), START, 4, 4, 10)
    for _ in range(800):
        if core.ram[GS] == 5:
            break
        core.step()
    assert core.ram[GS] == 5, f"select item {item} not reached: gs={core.ram[GS]}"
    core.step(30)


def pick(core, side, cell, held=()):
    core.ram[SCUR1 if side == 0 else SCUR2] = cell
    core.step(4)
    press(core, side, held, A)


def wait_fight(core, label, limit=9000):
    for i in range(limit):
        gs = core.ram[GS]
        if gs == 1:
            core.step(20)
            return
        if gs == ORDER and i % 40 == 20:
            # Complete a human order with the default sequence (START).
            press(core, 0, (), START, 3, 3, 6)
            if core.ram[0xF18B]:          # OR_HUMAN+1: P2 also human
                press(core, 1, (), START, 3, 3, 6)
        elif gs == 4 and i % 30 == 15:
            press(core, 0, (), START, 3, 3, 6)   # skip the fight intro
        core.step()
    raise AssertionError(
        f"{label}: fight not reached (gs={core.ram[GS]}, frame={core.ram[FRAME]})")


def single_form(core, item, form, full_fight):
    label, cid, cell, held = form
    pick(core, 0, cell, held)
    assert core.ram[LOCK1] == 1 and core.ram[SEL1] == cid, (
        f"item {item} {label}: lock={core.ram[LOCK1]} sel1={core.ram[SEL1]} != {cid}")
    assert core.ram[SAFE1] == cid, (
        f"item {item} {label}: SAFE1={core.ram[SAFE1]} != {cid}")
    if not full_fight:
        return
    wait_fight(core, f"item {item} {label}")
    assert core.ram[SEL1] == cid, (
        f"item {item} {label}: fight loaded base id {core.ram[SEL1]} instead of {cid}")
    assert core.ram[SAFE1] == cid, (
        f"item {item} {label}: SAFE1 changed to {core.ram[SAFE1]}")


def team_play_form(core, form, p2_hidden=False):
    label, cid, cell, held = form
    if p2_hidden:
        press(core, 1, (), START, 3, 3, 8)          # P2 joins: cpu2 = 0
        assert core.ram[CPU2] == 0, "P2 did not join Team Play select"
        for cell_ in NORMAL_CELLS:                  # P1 picks a normal trio
            pick(core, 0, cell_)
        assert core.ram[T_PICK_SIDE] == 1, (
            f"Team Play {label} P2: pick side={core.ram[T_PICK_SIDE]}")
        pick(core, 1, cell, held)                   # P2 hidden first member
        for cell_ in NORMAL_CELLS[1:]:
            pick(core, 1, cell_)
        wait_fight(core, f"Team Play {label} P2")
        assert core.ram[T_TEAM2] == cid and core.ram[SEL2] == cid, (
            f"Team Play {label} P2: team2={list(core.ram[T_TEAM2:T_TEAM2 + 3])} "
            f"sel2={core.ram[SEL2]}")
        return
    pick(core, 0, cell, held)                       # P1 hidden first member
    for cell_ in NORMAL_CELLS[1:]:
        pick(core, 0, cell_)
    # P1 human trio is complete; CPU is P2, so Order Select opens.
    wait_fight(core, f"Team Play {label}")
    assert core.ram[T_TEAM1] == cid and core.ram[SEL1] == cid, (
        f"Team Play {label}: team1={list(core.ram[T_TEAM1:T_TEAM1 + 3])} "
        f"sel1={core.ram[SEL1]}")


def team_vs_form(core, form, side):
    label, cid, cell, held = form
    for s in (0, 1):
        for k in range(3):
            if s == side and k == 0:
                pick(core, s, cell, held)
            else:
                pick(core, s, NORMAL_CELLS[k])
    wait_fight(core, f"Team VS {label} P{side + 1}")
    if side == 0:
        assert core.ram[T_TEAM1] == cid and core.ram[SEL1] == cid, (
            f"Team VS {label} P1: team1={list(core.ram[T_TEAM1:T_TEAM1 + 3])} "
            f"sel1={core.ram[SEL1]}")
    else:
        assert core.ram[T_TEAM2] == cid and core.ram[SEL2] == cid, (
            f"Team VS {label} P2: team2={list(core.ram[T_TEAM2:T_TEAM2 + 3])} "
            f"sel2={core.ram[SEL2]}")


def run_mode(item, name):
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        boot_to_select(core, item)
        expected_gmode = {0: 1, 1: 0, 2: 2, 3: 3, 4: 4, 5: 5}[item]
        assert core.ram[G_MODE] == expected_gmode, (
            f"{name}: G_MODE={core.ram[G_MODE]} not {expected_gmode}")
        assert core.ram[MSUOK], f"{name}: missing MSU flag in select"
        snap = core.save()
        if item in (0, 4):                       # Single Play / Survivor
            for form in OROCHI + ([DRDOOM] if item == 0 else []):
                core.load(snap)
                core.buttons = [set(), set()]
                core.step(4)
                single_form(core, item, form, full_fight=True)
            print(f"PASS {name}: hidden forms survive into the fight", flush=True)
        elif item in (1, 5):                     # Single VS / Practice
            for form in OROCHI + [DRDOOM]:
                core.load(snap)
                core.buttons = [set(), set()]
                core.step(4)
                single_form(core, item, form, full_fight=False)
            print(f"PASS {name}: hidden forms lock with the right id", flush=True)
        elif item == 2:                          # Team Play
            for form in OROCHI:
                core.load(snap)
                core.buttons = [set(), set()]
                core.step(4)
                team_play_form(core, form)
            core.load(snap)
            core.buttons = [set(), set()]
            core.step(4)
            team_play_form(core, OROCHI[1], p2_hidden=True)
            print("PASS Team Play: P1 and P2 hidden forms reach the fight", flush=True)
        elif item == 3:                          # Team VS
            for side in (0, 1):
                for form in OROCHI:
                    core.load(snap)
                    core.buttons = [set(), set()]
                    core.step(4)
                    team_vs_form(core, form, side)
            print("PASS Team VS: P1 and P2 hidden forms reach the fight", flush=True)
    finally:
        core.close()


def main():
    for item, name in ((0, "Single Play"), (1, "Single VS"),
                       (2, "Team Play"), (3, "Team VS"),
                       (4, "Survivor"), (5, "Practice")):
        run_mode(item, name)
    print("PASS hidden select across every human select path", flush=True)


if __name__ == "__main__":
    main()
