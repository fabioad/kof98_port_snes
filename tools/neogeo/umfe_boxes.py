#!/usr/bin/env python3
"""Arcade attack boxes for the normals whose MUGEN Clsn1 is off.

    python3 tools/neogeo/umfe_boxes.py [--threshold 8]

Reads work/neogeo/umfe/arcade_frames.json (tools/neogeo/umfe_measure.py,
KOF '98 in MAME) and writes tools/umfe_attack_boxes.json:

    {char: {anim: [x1, y1, x2, y2]}}

in the source AIR coordinates (arcade pixels * coord_scale).  Only the far
standing, crouching and CD normals are listed: the port's close normals play
the far animation and boxes (src/engine/close_normals.asm), so their reach is
the far one.  An animation is listed when any edge of the union of its
Clsn1 boxes is more than --threshold px away from the arcade union.
build_fight.py replaces every non-empty Clsn1 of those animations with the
arcade rectangle.
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/neogeo"))

import umfe_compare as uc  # noqa: E402

ARC = ROOT / "work/neogeo/umfe/arcade_frames.json"
OUT = ROOT / "tools/umfe_attack_boxes.json"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--threshold", type=int, default=8)
    args = ap.parse_args()
    import build_fight as bf
    arc = json.loads(ARC.read_text())
    result = {}
    for name in sorted(arc):
        if name not in bf.CHARS:
            continue
        cfg = bf.CHARS[name]
        air = bf.parse_air(bf.asset_path(cfg["air"]))
        scale = cfg.get("coord_scale", 1)
        anims = dict(cfg["anims"])
        anims.update(bf.UMFE_FAR_NORMALS.get(name, {}))
        rows = {}
        for key, sid in uc.FAR.items():
            data = arc[name]["normals"].get(key, {})
            boxes = [uc.arcade_rect(b) for _t, bx in data.get("boxes", [])
                     for b in bx]
            ab = uc.union(boxes)
            anim = anims.get(sid)
            if not ab or anim not in air:
                continue
            mb = uc.air_profile(air[anim][0])[3]
            if not mb:
                continue
            mb = tuple(v / scale for v in mb)
            diff = max(abs(x - y) for x, y in zip(ab, mb))
            if diff <= args.threshold:
                continue
            rect = [round(v * scale) for v in ab]
            prev = rows.get(str(anim))
            if prev and prev != rect:
                print(f"{name}: anim {anim} shared by two normals, kept "
                      f"the first", file=sys.stderr)
                continue
            rows[str(anim)] = rect
            print(f"{name:9} {key:5} anim {anim}: air "
                  f"{tuple(round(v) for v in mb)} -> arcade {tuple(ab)} "
                  f"(max edge {diff:.0f} px)")
        if rows:
            result[name] = rows
    OUT.write_text(json.dumps(result, indent=1, sort_keys=True) + "\n")
    print(f"wrote {OUT.relative_to(ROOT)}: "
          f"{sum(len(v) for v in result.values())} animations, "
          f"{len(result)} fighters")


if __name__ == "__main__":
    main()
