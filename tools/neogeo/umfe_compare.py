#!/usr/bin/env python3
"""Compare the arcade normals (umfe_measure.py) with the port's MUGEN AIR.

    python3 tools/neogeo/umfe_compare.py [chars...]

Arcade boxes are centre/half-size with x mirrored (the probe logs P1 facing
right, whose raw x grows backwards); they are converted to MUGEN-style
(x1, y1, x2, y2) with x forward.  Timing: the arcade's first active frame is
counted from the press and includes the input delay (~5 ticks), so only
the active length and the total-minus-startup (recovery) are compared
directly.  Close normals are compared with their source state's animation;
note that the port plays the far animation and boxes for them
(src/engine/close_normals.asm).  The AIR boxes shown are the source ones,
before tools/umfe_attack_boxes.json is applied by the build.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import close_normals  # noqa: E402

ARC = ROOT / "work/neogeo/umfe/arcade_frames.json"
FAR = {"farA": 5, "farC": 6, "farB": 7, "farD": 8, "crA": 19, "crC": 20,
       "crB": 21, "crD": 22, "CD": 67}
CLOSE = ("clA", "clC", "clB", "clD")       # close_normals order: LP HP LK HK


def arcade_rect(box):
    x, y, rx, ry = box
    cx = -x
    return (cx - rx, y - ry, cx + rx - 1, y + ry - 1)


def union(rects):
    if not rects:
        return None
    return (min(r[0] for r in rects), min(r[1] for r in rects),
            max(r[2] for r in rects), max(r[3] for r in rects))


def air_profile(frames):
    """first active tick (0-based), active ticks, total ticks, union box."""
    t = 0
    first = None
    active = 0
    boxes = []
    for fr in frames:
        dur = fr[4] if fr[4] != 255 else 1
        if fr[6]:
            if first is None:
                first = t
            active += dur
            boxes.extend(fr[6])
        t += dur
    return first, active, t, union(boxes)


def main():
    import build_fight as bf
    arc = json.loads(ARC.read_text())
    chars = sys.argv[1:] or sorted(arc)
    for name in chars:
        if name not in arc or name not in bf.CHARS:
            continue
        cfg = bf.CHARS[name]
        air = bf.parse_air(bf.asset_path(cfg["air"]))
        scale = cfg.get("coord_scale", 1)
        src = close_normals.SOURCE.get(name, close_normals.STANDARD)
        anims = dict(cfg["anims"])
        anims.update(bf.UMFE_FAR_NORMALS.get(name, {}))
        anim_of = {k: anims.get(sid) for k, sid in FAR.items()}
        for k, st in zip(CLOSE, src):
            anim_of[k] = st
        print(f"== {name} (coord_scale {scale})")
        print(f"{'key':5} {'arc st/act/tot':>15} {'air st/act/tot':>15}"
              f"  arcade box (x1,y1,x2,y2)       air box")
        for key, data in arc[name]["normals"].items():
            a = anim_of.get(key)
            ap = air_profile(air[a][0]) if a in air else None
            boxes = [arcade_rect(b) for _t, bx in data.get("boxes", [])
                     for b in bx]
            ab = union(boxes)
            st = data.get("first_active_t")
            arc_t = (f"{st}/{data.get('active')}/{data.get('total_t')}"
                     if st is not None else "-")
            air_t = f"{ap[0]}/{ap[1]}/{ap[2]}" if ap else f"anim {a}?"
            airbox = ap[3] if ap else None
            if airbox and scale != 1:
                airbox = tuple(round(v / scale) for v in airbox)
            print(f"{key:5} {arc_t:>15} {air_t:>15}  {str(ab):30} {airbox}")


if __name__ == "__main__":
    main()
