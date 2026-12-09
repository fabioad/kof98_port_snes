#!/usr/bin/env python3
"""Capture glued Sakura combos, one file per opponent.

Same combo as capture_sakura_flower_video.py, but Sakura starts shoulder to
shoulder with the opponent (the engine clamps the pushboxes at ~24 px) and
walks back in after the knockback so the second repetition is glued too.
Each opponent is written to its own mp4 so the builder can interleave the
skirt-zoom gag and the colonel overlay.

    python3 tools/capture_sakura_glue_parts.py
    # -> work/videos/flower_parts/seg_<opponent>.mp4
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                        # noqa: E402
from capture_bout_video import CORE, av_info                 # noqa: E402
from capture_sakura_flower_video import Recorder             # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

FP1, FP2 = 0x4000, 0x4040
F_HP2 = FP2 + 0x10
F_STATE2 = FP2 + 8
RIGHT, A, B = 7, 8, 0
OPPONENTS = ("ryu", "kyo", "iori", "linfen", "ken")
# Li-Fen is 85% of Chun-Li's height: the high Flower Kick passes over her at
# touching distance, so she starts one lunge farther out (still close).
GAP = {"linfen": 46}
DEFAULT_GAP = 24


def gap(core):
    return abs(core.word(FP2) - core.word(FP1)) / 256.0


def combo(rec, core):
    hp0 = core.word(F_HP2)
    core.buttons[0] = {A}
    rec.pump(core, 2)
    core.buttons[0] = set()
    for _ in range(50):
        if core.word(F_HP2) != hp0:
            break
        rec.pump(core, 1)
    rec.pump(core, 10)
    core.buttons[0] = {RIGHT}
    rec.pump(core, 1)
    core.buttons[0] = {RIGHT, B}
    rec.pump(core, 2)
    core.buttons[0] = set()
    rec.pump(core, 44)


def reglue(rec, core, target):
    """Walk forward until the pushboxes touch and the victim is idle again."""
    for _ in range(110):
        if gap(core) > target + 2:
            core.buttons[0] = {RIGHT}
            rec.pump(core, 1)
            continue
        core.buttons[0] = set()
        if core.ram[F_STATE2] == 0:
            break
        rec.pump(core, 1)
    core.buttons[0] = set()
    rec.pump(core, 6)


def capture(core, sel, opp, output, fps, sample_rate, reps):
    target = GAP.get(opp, DEFAULT_GAP)
    enter_fight(core, sel, "sakura", opp)
    core.put(FP1, 100 << 8)
    core.put(FP2, (100 + target) << 8)
    core.step(10)
    rec = Recorder(output, fps, sample_rate)
    rec.attach(core)
    rec.recording = True
    rec.pump(core, 20)
    for i in range(reps):
        if i:
            reglue(rec, core, target)
        combo(rec, core)
        rec.pump(core, 8)
    rec.pump(core, 28)
    rec.recording = False
    rec.finish(output)
    print(f"  {opp}: {output.name} {rec.frames} frames", flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--core", type=Path, default=CORE)
    ap.add_argument("--reps", type=int, default=2)
    ap.add_argument("--opponents", default=",".join(OPPONENTS))
    ap.add_argument("--outdir", type=Path,
                    default=ROOT / "work" / "videos" / "flower_parts")
    args = ap.parse_args()
    args.outdir.mkdir(parents=True, exist_ok=True)

    core = Core(args.core, args.rom)
    try:
        sel = boot_select(core)
        info = av_info(core)
        fps = 60.0                      # fixed so every part concatenates
        sample_rate = int(round(info.timing.sample_rate or 32040))
        for opp in [o.strip() for o in args.opponents.split(",") if o.strip()]:
            capture(core, sel, opp, args.outdir / f"seg_{opp}.mp4",
                    fps, sample_rate, args.reps)
    finally:
        core.close()


if __name__ == "__main__":
    main()
