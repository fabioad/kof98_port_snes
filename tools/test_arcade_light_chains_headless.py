#!/usr/bin/env python3
"""MAME-measured Kyo light chains: A→A and 2B→2B/2A/A.

Press gaps are measured from the first press (19 ticks standing A, 17 ticks
crouching B); contact, state changes and both damage events are required.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from calibration.headless import Core  # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
F_X, F_HP, F_STATE, F_STIME = 0x4000, 0x4010, 0x4008, 0x403C
Y, B, DOWN = 1, 0, 5


def run(core, baseline, name, first, second, crouch_first, crouch_second,
        gap, target, expect_chain=True):
    core.load(baseline)
    core.buttons = [set(), set()]
    core.ram[0x1090] = core.ram[0x1091] = 0  # neither side CPU-driven
    core.put(F_X, 90 << 8)
    core.put(F_X + 0x40, 120 << 8)
    core.step(25)
    life = core.word(F_HP + 0x40)
    hits = []
    transitions = []
    previous_state = core.ram[F_STATE]
    previous_time = core.word(F_STIME)
    for t in range(88):
        if t < 2:
            buttons = {first} | ({DOWN} if crouch_first else set())
        elif gap <= t < gap + 2:
            buttons = {second} | ({DOWN} if crouch_second else set())
        else:
            buttons = {DOWN} if crouch_second and t < gap + 35 else set()
        core.buttons[0] = buttons
        core.step()
        state, time = core.ram[F_STATE], core.word(F_STIME)
        if state != previous_state or (time < previous_time and state == target):
            transitions.append((t, state))
        previous_state, previous_time = state, time
        new_life = core.word(F_HP + 0x40)
        if new_life < life:
            hits.append((t, life - new_life))
        life = new_life
    if expect_chain:
        assert len(hits) == 2, (name, hits, transitions)
        assert any(state == target and t >= gap for t, state in transitions), (
            name, hits, transitions)
        assert hits[1][0] > hits[0][0], (name, hits)
    else:
        assert len(hits) == 1, (name, hits, transitions)
    print(f"PASS {name}: hits={hits} transitions={transitions[:5]}", flush=True)


CAMX = 0x1089


def main():
    core = Core(CORE, str(ROOT / "kof98-snes.sfc"))
    try:
        select = boot_select(core)
        enter_fight(core, select, "kyo", "kyo")
        baseline = core.save()
        cases = (
            ("A→A", Y, Y, False, False, 19, 5),
            ("2B→2B", B, B, True, True, 17, 21),
            ("2B→2A", B, Y, True, True, 17, 19),
            ("2B→A", B, Y, True, False, 17, 5),
        )
        for case in cases:
            run(core, baseline, *case)
        run(core, baseline, "2B early press rejected", B, B, True, True,
            9, 21, expect_chain=False)
        for name, button, expected, target, tolerance in (
                ("stand A", Y, 29, 5, 2),
                ("close C", 9, 62, 6, 2)):
            core.load(baseline)
            core.buttons = [set(), set()]
            core.ram[0x1090] = core.ram[0x1091] = 0
            core.put(F_X, 70 << 8)
            core.put(F_X + 0x40, 100 << 8)
            core.step(20)
            life = core.word(F_HP + 0x40)
            start_x = core.word(F_X + 0x40) + (core.word(CAMX) << 8)
            core.buttons[0] = {button}
            core.step(2)
            core.buttons[0] = set()
            hits = 0
            for _ in range(100):
                core.step()
                new_life = core.word(F_HP + 0x40)
                if new_life < life:
                    hits += 1
                life = new_life
            # posicao no cenario: a camera acompanha os lutadores
            push = (core.word(F_X + 0x40) + (core.word(CAMX) << 8)
                    - start_x) / 256
            assert hits == 1 and abs(push - expected) <= tolerance, (
                name, hits, push, target)
            print(f"PASS {name}: one hit, {push:.1f}px pushback", flush=True)
    finally:
        core.close()


if __name__ == "__main__":
    main()
