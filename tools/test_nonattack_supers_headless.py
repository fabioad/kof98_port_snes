#!/usr/bin/env python3
"""Exercise the four non-attacking supers without inventing target damage.

Kensou's DM/SDM (Niku Man o Kuu) must heal his own HP; Chris and Shermie
enter their awakening transformation and are invulnerable for the clip.
None of them may hit Kyo.
"""
from pathlib import Path

from audit_specials_headless import BUTTONS, P1, P2, character, dirs, settle
from calibration.headless import Core
from test_counter_grab_headless import CORE, boot_select, enter_fight

ROOT = Path(__file__).resolve().parents[1]
CASES = (("chris", 54, 2000), ("shermie", 50, 2000),
         ("kensou", 109, 2000), ("kensou", 48, 2050))


def exercise(core, info, sid, source_state):
    rule = next(r for r in info["rules"] if r["sid"] == sid and r["elements"])
    assert info["metadata"][sid]["state"] == source_state
    core.buttons = [set(), set()]
    core.put(P1, 80 << 8)
    core.put(P2, 120 << 8)
    core.put(P1 + 16, 100)
    core.put(P2 + 16, 200)
    core.put(P1 + 48, 3000)
    core.step(16)
    last_dir = 0
    for direction, mask in rule["elements"]:
        d = direction & 15
        if d:
            last_dir = d
        buttons = {v for k, v in BUTTONS.items() if mask & k}
        core.buttons[0] = dirs(d or (last_dir if buttons else 0)) | buttons
        core.step(2)
    core.buttons[0] = set()
    entered = recovered = False
    max_invul = 0
    hp_path = []
    state = 0
    for _ in range(330):
        core.step()
        state = core.ram[P1 + 8]
        entered |= state == sid
        if entered:
            hp_path.append(core.word(P1 + 16))
            max_invul = max(max_invul, core.ram[P1 + 62])
            if state == 0 and not core.ram[P1 + 52]:
                recovered = True
                break
    assert entered and recovered, (sid, entered, recovered, state)
    assert core.word(P2 + 16) == 200, (sid, "caused opponent damage")
    if source_state == 2050:
        # 16 x 2 HP bites, then the source -140/1000 recoil = -28 HP.
        assert max(hp_path) == 132 and hp_path[-1] == 104, (sid, hp_path)
    elif sid == 109:
        assert hp_path[-1] == 116, (sid, hp_path)
    else:
        assert hp_path[-1] == 100, (sid, hp_path)
        assert max_invul == 0xFF, (sid, max_invul)
    print(f"{info['metadata'][sid]['label']} sid={sid}: HP {hp_path[0]} -> "
          f"{hp_path[-1]}, invul={max_invul}, recovery=OK")


def main():
    for name, sid, state in CASES:
        core = None
        for _ in range(8):  # MSU boot can be flaky
            candidate = Core(CORE, ROOT / "kof98-snes.sfc")
            try:
                select = boot_select(candidate)
                enter_fight(candidate, select, name, "kyo")
                core = candidate
                break
            except Exception:
                candidate.close()
        if core is None:
            raise RuntimeError(f"could not boot {name}")
        try:
            core.ram[0x1090] = core.ram[0x1091] = 0
            settle(core)
            info = character(name, ROOT / "build/gen_fight")
            exercise(core, info, sid, state)
        finally:
            core.close()


if __name__ == "__main__":
    main()
