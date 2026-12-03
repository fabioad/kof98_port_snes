#!/usr/bin/env python3
"""Probe QCFx2+P supers (Lucia/Ryu sids 85/87) from both sides: victim X drift."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core
from test_counter_grab_headless import boot_select, enter_fight

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
P1, P2 = 0x4000, 0x4040
STATE, FACING, F_HP, POWER = 8, 14, 16, 0x4030
DOWN, LEFT, RIGHT, X = 5, 6, 7, 9

QCF2_LEFT = [(DOWN,), (DOWN, RIGHT), (RIGHT,)] * 2
QCF2_RIGHT = [(DOWN,), (DOWN, LEFT), (LEFT,)] * 2


def seq_press(core, buttons, seq):
    for d in seq:
        core.buttons[0] = set(d)
        core.step(2)
    core.buttons[0] = set(seq[-1]) | set(buttons)
    core.step(2)
    core.buttons[0] = set()


def run(core, select, ch, p1, p2, buttons, power=3000):
    enter_fight(core, select, ch, "kyo")
    core.put(P1, p1 << 8)
    core.put(P2, p2 << 8)
    core.put(F_HP + P1, 300)
    core.put(F_HP + P2, 300)
    core.put(POWER, power)
    core.step(10)
    seq = QCF2_LEFT if p1 < p2 else QCF2_RIGHT
    seq_press(core, buttons, seq)
    firsthp = core.word(F_HP + P2)
    x2start = core.word(P2) / 256.0
    log = []
    for i in range(320):
        core.step()
        log.append(dict(tick=i, state=core.ram[STATE + P1],
                        hp2=core.word(F_HP + P2),
                        x1=core.word(P1) / 256.0, x2=core.word(P2) / 256.0,
                        facing=core.ram[P1 + FACING]))
    return log, firsthp, x2start


args_char = sys.argv[1] if len(sys.argv) > 1 else "lucia"
core = Core(CORE, ROOT / "build/kof98-arcade-anim512/kof98-snes.sfc")
try:
    select = boot_select(core)
    for pos in ((100, 160), (160, 100)):
        log, hp0, x2start = run(core, select, args_char, *pos, [X])
        hits = []
        for a, b in zip(log, log[1:]):
            if b["hp2"] < a["hp2"]:
                hits.append((b["tick"], round(b["x1"], 1), round(b["x2"], 1),
                             a["hp2"] - b["hp2"]))
        states = sorted({r["state"] for r in log[5:80]})
        print(args_char, pos, "x2start", x2start, "x2end",
              round(log[-1]["x2"], 1), "hits", hits[:14],
              "dmg", hp0 - log[-1]["hp2"], "states", states[:12])
        # victim x trace during hits
        if hits:
            t0 = hits[0][0]
            trace = [(r["tick"], round(r["x2"], 1)) for r in log[t0:t0 + 60:6]]
            print("  x2 trace after first hit:", trace)
finally:
    core.close()
