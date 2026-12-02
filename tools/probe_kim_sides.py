#!/usr/bin/env python3
"""Probe whether Kim's Houou supers hit from both sides and the missing-hit gap."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core
from test_counter_grab_headless import boot_select, enter_fight

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
P1, P2 = 0x4000, 0x4040
STATE, FACING, F_HP, POWER = 8, 14, 16, 0x4030
DOWN, LEFT, RIGHT, A, B = 5, 6, 7, 8, 0

# Houou Kyaku = QCB x2 + Kick (quarter-circle BACK)
# Mirrored based on which side P1 is on
QCB2_LEFT = [(DOWN,), (DOWN, LEFT), (LEFT,)] * 2    # P1 on left facing right
QCB2_RIGHT = [(DOWN,), (DOWN, RIGHT), (RIGHT,)] * 2  # P1 on right facing left

OAM = 0x1800


def oamcells(c, off):
    oam = bytes(c.ram[OAM + off * 4:OAM + (off + 32) * 4])
    return [i + off for i in range(32)
            if oam[i * 4 + 1] < 0xF0 and (oam[i * 4 + 3] & 0x0E) in (0, 2)]


def seq_press(core, buttons, seq):
    for d in seq:
        core.buttons[0] = set(d)
        core.step(2)
    core.buttons[0] = set(seq[-1]) | set(buttons)
    core.step(2)
    core.buttons[0] = set()


def run(core, select, p1, p2, buttons, target_sid, power=3000):
    enter_fight(core, select, "kim", "kyo")
    core.put(P1, p1 << 8)
    core.put(P2, p2 << 8)
    core.put(F_HP + P1, 300)
    core.put(F_HP + P2, 300)
    core.put(POWER, power)
    core.step(10)
    # Use correct mirrored QCB input based on side
    seq = QCB2_LEFT if p1 < p2 else QCB2_RIGHT
    seq_press(core, buttons, seq)
    log = []
    entered = False
    firsthp = core.word(F_HP + P2)
    for i in range(300):
        core.step()
        hp = core.word(F_HP + P2)
        st = core.ram[STATE + P1]
        dmg = firsthp - hp
        log.append(dict(tick=i, state=st, frame=core.ram[P1 + 10], hp2=hp,
                        dmg=dmg, facing=core.word(P1 + FACING),
                        x=core.word(P1) // 256, x2=core.word(P2) // 256,
                        p1cells=len(oamcells(core, 0)),
                        p2cells=len(oamcells(core, 32))))
        if st == target_sid:
            entered = True
        if entered and st not in (target_sid, 114, 115) and i > 30:
            break
    return log


def main():
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        select = boot_select(core)
        for label, buttons, sid in (("normal", [A], 107), ("max", [A, B], 108)):
            for pos in ((100, 150), (150, 100), (100, 250), (250, 100)):
                log = run(core, select, *pos, buttons, sid)
                hits = []
                for a, b in zip(log, log[1:]):
                    if b["hp2"] < a["hp2"]:
                        hits.append((b["tick"], b["state"], b["frame"],
                                     b["x"], b["x2"], a["hp2"] - b["hp2"]))
                gaps = [hits[i + 1][0] - hits[i][0] for i in range(len(hits) - 1)]
                visible = min(r["p1cells"] for r in log), min(r["p2cells"] for r in log)
                facing = sorted({r["facing"] for r in log if r["state"] == sid})
                print(label, pos, "hits", hits, "gaps", gaps,
                      "dmg", 300 - (log[-1]["hp2"]), "mincells", visible,
                      "facing", facing)
    finally:
        core.close()


if __name__ == "__main__":
    main()