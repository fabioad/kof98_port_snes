#!/usr/bin/env python3
"""Headless regression for Dr. Doom's projectiles/specials/supers.

Covers:
  * weak/strong Plasma Bean & Photon Shot with the borrowed clips
    (John / Yuri / Orochi Shermie / Terry's Power Geyser)
  * air weak = diagonal downward, air strong = horizontal
  * Molecular Shield reflection (weak 50 / strong 57)
  * crouch strong kick (sid 22) sweep knockdown
  * Hidden Missiles: three John-clip shots entering off-screen
  * supers: seven directions (four diagonals + up/back/forward); MAX spawns
    three volleys (21 shots) and every shot hits 3 times
  * normal link combo (light punch -> strong punch)

Run after a PVSnesLib build:
    python3 tools/test_doom_moves_headless.py
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                    # noqa: E402
from test_roster import parse_tables                     # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
GS = 0x1020
F_X = 0x4000
F_Y = 0x4002
F_STATE = 0x4008
F_HP = 0x4010
F_POWER = 0x4030
F_MAX = 0x4000 + 59
F_STIME = 0x403C
FP2 = 0x40
SPARKS = 0x4200
SPK_SIZE = 20
SPK_ANIM, SPK_VX, SPK_VY, SPK_TTL, SPK_ATTR = 4, 8, 10, 14, 15
RT_PROJHITS = 0x4FC2
START, B, A, X, Y = 3, 0, 8, 9, 1
UP, DOWN, LEFT, RIGHT = 4, 5, 6, 7


def tap(core, button, port=0, hold=4, after=10):
    core.buttons[port] = {button}
    core.step(hold)
    core.buttons[port] = set()
    core.step(after)


def wait(core, predicate, label, limit=12000):
    for _ in range(limit):
        if predicate():
            return
        core.step()
    raise AssertionError(f"{label}: gs={core.word(GS)}")


def symbols():
    path = ROOT / "kof98-snes.sym"
    if not path.exists():
        path = ROOT / "kof98-snes.symfull"
    result = {}
    for line in path.read_text().splitlines():
        fields = line.split()
        if len(fields) == 2:
            result[fields[1]] = int(fields[0], 16)
    return result


def boot_select(core):
    wait(core, lambda: core.word(GS) in (7, 14), "opening")
    if core.word(GS) == 14:
        tap(core, START)
    wait(core, lambda: core.word(GS) == 0, "title")
    core.step(60)
    tap(core, START)
    # PRESS START opens the ARCADE/SNESFEST chooser (TITLE_CHOICE $F1CD);
    # confirm its default (SNESFEST, full roster) to reach the mode menu.
    for _ in range(10):
        if core.word(GS) == 6:
            break
        core.step(20)
        if core.ram[0xF1CD] == 1:
            tap(core, START)
    wait(core, lambda: core.word(GS) == 6, "mode menu")
    core.ram[0xF070] = 1
    tap(core, START)
    wait(core, lambda: core.word(GS) == 5, "select")
    core.step(10)
    return core.save()


FIGHT_STATE = None


def enter_fight(core, select_state, roster):
    """First call enters the match once (through the intro); later calls
    restore that idle fight state so each scenario stays fast."""
    global FIGHT_STATE
    if FIGHT_STATE is not None:
        core.load(FIGHT_STATE)
        core.buttons = [set(), set()]
        core.step(2)
        core.put(F_POWER, 0)
        core.ram[F_MAX] = 0
        core.put(F_HP, 200)
        core.put(F_HP + FP2, 200)
        core.put(F_X, 100 << 8)
        core.put(F_X + FP2, 200 << 8)
        core.put(F_Y, 0)
        core.put(F_Y + FP2, 0)
        core.step(4)
        return
    core.load(select_state)
    core.buttons = [set(), set()]
    core.step(4)
    core.ram[0x1085] = roster["drdoom"]["id"]
    core.ram[0x1086] = roster["kyo"]["id"]
    core.ram[0x108E] = 1
    core.ram[0x108F] = 1
    core.ram[0x1090] = 0
    core.ram[0x1091] = 0
    core.step(10)
    tap(core, START)
    wait(core, lambda: core.word(GS) == 1, "fight live")
    wait(core, lambda: core.ram[F_STATE] == 0 and
         core.ram[F_STATE + FP2] == 0, "idle")
    core.step(20)
    # keep the opponent out of the way unless a test places him
    core.put(F_X, 100 << 8)
    core.put(F_X + FP2, 200 << 8)
    core.put(F_HP, 200)
    core.put(F_HP + FP2, 200)
    core.step(4)
    FIGHT_STATE = core.save()


def motion(core, directions, button):
    """Enter a command motion; the last direction holds the attack button."""
    for d in directions[:-1]:
        core.buttons[0] = set(d)
        core.step(4)
    core.buttons[0] = set(directions[-1]) | {button}
    core.step(4)
    core.buttons[0] = set()
    core.step(2)


QCF = ({DOWN}, {DOWN, RIGHT}, {RIGHT})
QCB = ({DOWN}, {DOWN, LEFT}, {LEFT})
DP = ({RIGHT}, {DOWN}, {DOWN, RIGHT})
HCB = ({LEFT}, {DOWN}, {DOWN, LEFT})
DDB = ({DOWN}, {DOWN, LEFT})
DDF = ({DOWN}, {DOWN, RIGHT})


def spawn_clip(core, label, state, syms, limit=150):
    """Wait for a new projectile and return (slot, clip, vx, vy) after state."""
    wait(core, lambda: core.ram[F_STATE] == state, f"state {state}", 120)
    for _ in range(limit):
        for slot in (0, SPK_SIZE):
            anim = core.word(SPARKS + slot + SPK_ANIM)
            if anim:
                vx = core.word(SPARKS + slot + SPK_VX)
                vy = core.word(SPARKS + slot + SPK_VY)
                if vx >= 0x8000:
                    vx -= 0x10000
                if vy >= 0x8000:
                    vy -= 0x10000
                return slot, anim, vx, vy
        core.step()
    raise AssertionError(f"{label}: no projectile spawned for state {state}")


def expect_clip(core, sims, label, directions, button, state, clip_label):
    motion(core, directions, button)
    slot, anim, vx, vy = spawn_clip(core, label, state, sims)
    want = sims[clip_label] & 0xFFFF
    if anim != want:
        raise AssertionError(
            f"{label}: clip ${anim:04X}, expected {clip_label} ${want:04X}")
    print(f"PASS {label}: state {state}, clip {clip_label}, vx={vx / 256:.2f}")


def test_projectiles(core, select_state, roster, syms):
    cases = [
        ("Plasma weak", QCF, Y, 48, "johnProjFxAnim"),
        ("Plasma strong", QCF, X, 55, "drdoomProjFx3Anim"),
        ("Photon weak", QCB, Y, 49, "drdoomProjFx4Anim"),
        ("Photon strong", QCB, X, 56, "terryProjFx2Anim"),
    ]
    for label, dirs, btn, state, clip in cases:
        enter_fight(core, select_state, roster)
        expect_clip(core, syms, label, dirs, btn, state, clip)

    # Kick-triggered shots: down-back + kick fires Photon backwards,
    # down-forward + kick fires Plasma forwards (weak and strong variants).
    for label, dirs, btn, state, clip, sign in (
            ("Back Photon weak", DDB, B, 60,
             "drdoomProjFx4Anim", -1),
            ("Back Photon strong", DDB, A, 61,
             "terryProjFx2Anim", -1),
            ("Front Plasma weak", DDF, B, 62,
             "johnProjFxAnim", 1),
            ("Front Plasma strong", DDF, A, 63,
             "drdoomProjFx3Anim", 1)):
        enter_fight(core, select_state, roster)
        motion(core, dirs, btn)
        slot, anim, vx, vy = spawn_clip(core, label, state, syms)
        want = syms[clip] & 0xFFFF
        if anim != want:
            raise AssertionError(
                f"{label}: clip ${anim:04X}, expected {clip} ${want:04X}")
        if (vx > 0) != (sign > 0):
            raise AssertionError(
                f"{label}: vx={vx / 256:.2f}, expected sign {sign}")
        print(f"PASS {label}: state {state}, clip {clip}, "
              f"vx={vx / 256:.2f}")

    # Air weak = diagonal downward, air strong = horizontal.
    for label, dirs, btn, state, clip, want_vy_signed in (
            ("Air Plasma weak", QCF, Y, 51, "johnProjFxAnim", True),
            ("Air Plasma strong", QCF, X, 58, "drdoomProjFx3Anim", False),
            ("Air Photon weak", QCB, Y, 52, "drdoomProjFx4Anim", True),
            ("Air Photon strong", QCB, X, 59, "terryProjFx2Anim", False)):
        enter_fight(core, select_state, roster)
        tap(core, UP, hold=3, after=2)
        wait(core, lambda: core.word(F_Y) > (20 << 8), "jump", 120)
        motion(core, dirs, btn)
        slot, anim, vx, vy = spawn_clip(core, label, state, syms, 200)
        want = syms[clip] & 0xFFFF
        if anim != want:
            raise AssertionError(f"{label}: clip ${anim:04X} != ${want:04X}")
        if want_vy_signed and vy <= 0:
            raise AssertionError(f"{label}: weak air shot VY={vy} not down")
        if not want_vy_signed and vy != 0:
            raise AssertionError(f"{label}: strong air shot VY={vy} not flat")
        print(f"PASS {label}: state {state}, clip {clip}, vy={vy / 256:.2f}")


def test_reflect(core, select_state, roster, syms):
    for state in (50, 57):
        enter_fight(core, select_state, roster)
        core.ram[F_STATE] = state
        core.put(F_STIME, 20)
        ax = core.word(F_X) >> 8
        core.put(SPARKS, ax + 70)
        core.put(SPARKS + 2, 150)
        core.put(SPARKS + 4, syms["ryuProjFxAnim"] & 0xFFFF)
        core.ram[SPARKS + 6] = 0
        core.ram[SPARKS + 7] = 2
        core.put(SPARKS + 8, 0xFC00)
        core.put(SPARKS + 10, 0)
        core.put(SPARKS + 12, 14)
        core.ram[SPARKS + 14] = 85
        core.ram[SPARKS + 15] = 0xF0
        core.ram[SPARKS + 16] = 117
        for _ in range(300):
            core.ram[F_STATE] = state
            core.put(F_STIME, 20)
            attr = core.ram[SPARKS + 15]
            vx = core.word(SPARKS + 8)
            if not (attr & 0x40) and vx > 0 and vx < 0x8000:
                print(f"PASS Mol Shield sid {state} reflected")
                break
            if core.word(SPARKS + 4) == 0:
                raise AssertionError(f"Mol Shield {state}: shot consumed")
            core.step()
        else:
            raise AssertionError(f"Mol Shield {state}: never reflected")
    # The command inputs also reach the cast states.
    for label, btn, state in (("weak", B, 50), ("strong", X, 57)):
        enter_fight(core, select_state, roster)
        motion(core, HCB, btn)
        wait(core, lambda: core.ram[F_STATE] == state,
             f"Mol Shield {label}", 150)
        print(f"PASS Mol Shield {label}: state {state}")


def test_sweep(core, select_state, roster, syms):
    enter_fight(core, select_state, roster)
    core.put(F_X, 120 << 8)
    core.put(F_X + FP2, 148 << 8)
    core.step(6)
    core.buttons[0] = {DOWN}
    core.step(4)
    core.buttons[0] = {DOWN, A}          # crouch strong kick
    core.step(4)
    core.buttons[0] = set()
    wait(core, lambda: core.ram[F_STATE] == 22, "sweep state", 120)
    for _ in range(60):
        if core.word(F_HP + FP2) < 200:
            break
        core.step()
    else:
        raise AssertionError("sweep never connected")
    wait(core, lambda: core.ram[F_STATE + FP2] == 10, "victim knockdown", 120)
    print("PASS sweep (sid 22) knocks down")


def count_spawns(core, ticks, clips, syms):
    """Run for ticks frames, recording each new projectile launch."""
    seen = [0, 0]
    launches = []
    for _ in range(ticks):
        for i, slot in enumerate((0, SPK_SIZE)):
            anim = core.word(SPARKS + slot + SPK_ANIM)
            # A slot can go straight from a projectile to its impact spark
            # (and later to another projectile) without ever reading zero;
            # treat any anim change as a new occupant.
            if anim != seen[i]:
                seen[i] = anim
                if not anim:
                    continue
                vx = core.word(SPARKS + slot + SPK_VX)
                vy = core.word(SPARKS + slot + SPK_VY)
                if vx >= 0x8000:
                    vx -= 0x10000
                if vy >= 0x8000:
                    vy -= 0x10000
                x = core.word(SPARKS + slot)
                if x >= 0x8000:
                    x -= 0x10000
                hits = core.ram[RT_PROJHITS + i]
                launches.append((anim, vx, vy, x, hits))
        core.step()
    return launches


def test_hidden_missiles(core, select_state, roster, syms):
    enter_fight(core, select_state, roster)
    motion(core, DP, B)                  # DP + kick(a) = sid 54
    wait(core, lambda: core.ram[F_STATE] == 54, "Hidden Missiles", 150)
    launches = count_spawns(core, 220, None, syms)
    john = syms["johnProjFxAnim"] & 0xFFFF
    ms = [l for l in launches if l[0] == john]
    if len(ms) < 3:
        raise AssertionError(
            f"Hidden Missiles spawned {len(ms)} shots, expected 3: {launches}")
    speeds = {l[1] for l in ms[:3]}
    levels = {l[3] for l in ms[:3]}
    if len(speeds) < 2:
        raise AssertionError(f"Hidden Missiles speeds not varied: {ms[:3]}")
    if not all(l[3] <= 0 or l[3] >= 240 for l in ms[:3]):
        raise AssertionError(f"Hidden Missiles not off-screen: {ms[:3]}")
    print(f"PASS Hidden Missiles: {len(ms)} John shots, speeds "
          f"{sorted(s / 256 for s in speeds)}")


def test_supers(core, select_state, roster, syms):
    clips = {
        syms["johnProjFxAnim"] & 0xFFFF,
        syms["drdoomProjFx3Anim"] & 0xFFFF,
        syms["drdoomProjFx4Anim"] & 0xFFFF,
        syms["terryProjFx2Anim"] & 0xFFFF,
    }
    for max_mode in (False, True):
        enter_fight(core, select_state, roster)
        core.put(F_POWER, 2000)
        if max_mode:
            core.ram[F_MAX] = 240
        core.step(2)
        # QCF x2 + weak punch = sid 87
        for _ in range(2):
            for d in ((DOWN,), (DOWN, RIGHT), (RIGHT,)):
                core.buttons[0] = set(d)
                core.step(4)
        core.buttons[0] = {RIGHT, Y}
        core.step(4)
        core.buttons[0] = set()
        wait(core, lambda: core.ram[F_STATE] == 87,
             "super state", 200)
        launches = count_spawns(core, 560, None, syms)
        ms = [l for l in launches if l[0] in clips]
        expected = 21 if max_mode else 7
        if len(ms) != expected:
            raise AssertionError(
                f"super spawned {len(ms)} shots, expected {expected}: "
                f"{launches}")
        got_clips = {l[0] for l in ms[:7]}
        if got_clips != clips:
            raise AssertionError(
                f"super clips {sorted(got_clips)} != {sorted(clips)}")
        dirs = [(1 if l[1] > 0 else (-1 if l[1] < 0 else 0),
                 1 if l[2] > 0 else (-1 if l[2] < 0 else 0)) for l in ms]
        want_dirs = {
            (1, -1), (-1, -1), (1, 1), (-1, 1),   # original diagonals
            (0, -1),                               # up
            (-1, 0),                               # back
            (1, 0),                                # forward
        }
        if set(dirs[:7]) != want_dirs:
            raise AssertionError(
                f"normal super directions {dirs[:7]} != {sorted(want_dirs)}")
        if max_mode:
            counts = {d: dirs.count(d) for d in want_dirs}
            if any(n != 3 for n in counts.values()):
                raise AssertionError(
                    f"MAX super directions not tripled: {counts} ({dirs})")
        hits = {l[4] for l in ms}
        if max_mode and hits != {3}:
            raise AssertionError(f"MAX super hits {hits}, expected {{3}}")
        if not max_mode and hits != {0}:
            raise AssertionError(f"normal super hits {hits}, expected {{0}}")
        print(f"PASS super ({'MAX' if max_mode else 'normal'}): "
              f"{expected} shots, 7 directions, 4 clips, "
              f"hits={sorted(hits)}")


def test_combo(core, select_state, roster, syms):
    enter_fight(core, select_state, roster)
    core.put(F_X, 120 << 8)
    core.put(F_X + FP2, 152 << 8)
    core.step(6)
    core.buttons[0] = {Y}                # light punch
    core.step(4)
    core.buttons[0] = set()
    for _ in range(40):
        if core.word(F_HP + FP2) < 200:
            break
        core.step()
    else:
        raise AssertionError("light punch never connected")
    # Wait for Doom to recover, then link the strong punch while the victim
    # is still in hitstun.
    hp = core.ram[F_HP + FP2]
    for _ in range(40):
        if core.ram[F_STATE] == 0:
            break
        core.step()
    else:
        raise AssertionError("normal never recovered")
    if core.ram[F_STATE + FP2] == 0:
        raise AssertionError("victim left hitstun before Doom recovered")
    core.buttons[0] = {X}                # strong punch
    core.step(4)
    core.buttons[0] = set()
    for _ in range(40):
        if core.ram[F_HP + FP2] < hp:
            print("PASS normal link combo (light -> strong)")
            return
        core.step()
    raise AssertionError("linked strong punch did not connect")


def test_special_cancel(core, select_state, roster, syms):
    enter_fight(core, select_state, roster)
    core.put(F_X, 120 << 8)
    core.put(F_X + FP2, 150 << 8)
    core.step(6)
    core.buttons[0] = {Y}
    core.step(4)
    core.buttons[0] = set()
    for _ in range(40):
        if core.word(F_HP + FP2) < 200:
            break
        core.step()
    else:
        raise AssertionError("light punch never connected")
    motion(core, QCF, Y)
    wait(core, lambda: core.ram[F_STATE] == 48, "Plasma Beam cancel", 120)
    print("PASS normal special cancel (light punch -> Plasma weak)")


def intro_skip_case(core, select_state, roster, doom, cpu, pad):
    """Doom on side `doom`, side `cpu` (or None) driven by the CPU: a press
    on `pad` cuts the speech, and only on the last entrance frame."""
    label = f"Doom P{doom + 1}, " + (
        f"CPU P{cpu + 1}" if cpu is not None else "two humans")
    ofs = doom * FP2
    state = lambda: core.ram[F_STATE + ofs]
    last = lambda: core.ram[0x400A + ofs] == core.ram[0x4014 + ofs] - 1
    core.load(select_state)
    core.buttons = [set(), set()]
    core.step(4)
    core.ram[0x1085 + doom] = roster["drdoom"]["id"]
    core.ram[0x1086 - doom] = roster["kyo"]["id"]
    core.ram[0x108E] = 1
    core.ram[0x108F] = 1
    core.ram[0x1090] = int(cpu == 0)
    core.ram[0x1091] = int(cpu == 1)
    core.step(10)
    tap(core, START)
    wait(core, lambda: core.word(GS) == 4, f"{label}: intro gamestate", 900)
    wait(core, lambda: state() == 92, f"{label}: Doom intro state", 300)
    assert [core.ram[0x1090], core.ram[0x1091]] == [
        int(cpu == 0), int(cpu == 1)], f"{label}: CPU sides changed"
    # A press before the last frame must not shorten the intro.
    if not last():
        core.buttons[pad] = {B}
        core.step(3)
        core.buttons[pad] = set()
        core.step(10)
        assert core.word(GS) == 4 and state() == 92, \
            f"{label}: intro skipped before the last frame"
    # Wait for the last entrance frame to be reached and the speech hold to
    # be active (digi stream started).
    wait(core, lambda: state() == 92 and last() and
         core.ram[0x51A9] == 1, f"{label}: last intro frame + speech", 300)
    for _ in range(60):
        core.step()
        assert core.word(GS) == 4 and state() == 92, \
            f"{label}: intro did not hold on the last frame"
    core.buttons[pad] = {B}
    core.step(3)
    core.buttons[pad] = set()
    wait(core, lambda: state() != 92, f"{label}: P{pad + 1} cuts the intro", 30)
    wait(core, lambda: core.word(GS) == 1, f"{label}: round started", 400)
    print(f"PASS intro skip: {label}, button on P{pad + 1}", flush=True)


def test_intro_skip(core, select_state, roster, syms):
    """Doom's last intro frame holds for the speech; any button on either
    pad at that frame shortens the intro and lets the round start."""
    global FIGHT_STATE
    FIGHT_STATE = None                    # force a real intro from select
    failed = []
    for doom, cpu, pad in ((0, None, 0), (0, None, 1), (1, None, 0),
                           (1, None, 1), (1, 1, 0), (0, 0, 1),
                           (0, 1, 0), (1, 0, 1)):
        try:
            intro_skip_case(core, select_state, roster, doom, cpu, pad)
        except AssertionError as error:
            print("FAIL", error, flush=True)
            failed.append(str(error))
    assert not failed, f"{len(failed)} intro skip cases failed"


def main(core_path, rom, only):
    roster = {v["name"]: {**v, "id": i}
              for i, v in parse_tables().items()}
    syms = symbols()
    core = Core(core_path, rom)
    try:
        select_state = boot_select(core)
        tests = {
            "projectiles": lambda: test_projectiles(
                core, select_state, roster, syms),
            "reflect": lambda: test_reflect(core, select_state, roster, syms),
            "sweep": lambda: test_sweep(core, select_state, roster, syms),
            "missiles": lambda: test_hidden_missiles(
                core, select_state, roster, syms),
            "supers": lambda: test_supers(core, select_state, roster, syms),
            "combo": lambda: test_combo(core, select_state, roster, syms),
            "cancel": lambda: test_special_cancel(
                core, select_state, roster, syms),
            "intros": lambda: test_intro_skip(
                core, select_state, roster, syms),
        }
        for name, fn in tests.items():
            if only and name not in only:
                continue
            fn()
    finally:
        core.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--core", default=CORE)
    parser.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    parser.add_argument("--only", action="append",
                        choices=("projectiles", "reflect", "sweep",
                                 "missiles", "supers", "combo", "cancel",
                                 "intros"))
    args = parser.parse_args()
    main(args.core, args.rom, args.only)
