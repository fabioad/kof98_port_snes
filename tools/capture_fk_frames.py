#!/usr/bin/env python3
"""Dump the raw 256x224 frames of one Flower Kick for the ending gag.

Sakura stands a lunge away from Ryu and performs forward + light kick
(state 64).  Frames are written as PNGs so the video builder can apply its
own slow-motion zoom to the skirt.

    python3 tools/capture_fk_frames.py
    # -> work/videos/flower_parts/fk/fk_XX.png
"""
import shutil
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                        # noqa: E402
from capture_bout_video import CORE, frame_rgb               # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight  # noqa: E402

FP1, FP2 = 0x4000, 0x4040
F_STATE1 = FP1 + 8
RIGHT, B = 7, 0


def snap(core):
    raw, w, h = frame_rgb(core.last_frame)
    return Image.frombytes("RGB", (w, h), raw)


def main():
    out = ROOT / "work" / "videos" / "flower_parts" / "fk"
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)

    core = Core(CORE, ROOT / "kof98-snes.sfc")
    core.capture_video = True
    try:
        sel = boot_select(core)
        enter_fight(core, sel, "sakura", "ryu")
        core.put(FP1, 100 << 8)
        core.put(FP2, 160 << 8)
        core.step(10)
        pre = []
        for _ in range(3):
            core.step()
            pre.append((core.ram[F_STATE1], snap(core)))
        core.buttons[0] = {RIGHT}
        core.step(1)
        core.buttons[0] = {RIGHT, B}
        core.step(2)
        core.buttons[0] = set()
        seq = list(pre)
        for _ in range(60):
            core.step()
            seq.append((core.ram[F_STATE1], snap(core)))
        for i, (state, img) in enumerate(seq):
            img.save(out / f"fk_{i:02d}.png")
            print(f"{i:02d} state={state}")
    finally:
        core.close()
    print(f"wrote {len(seq)} frames to {out}")


if __name__ == "__main__":
    main()
