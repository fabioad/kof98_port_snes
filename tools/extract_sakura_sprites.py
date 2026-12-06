#!/usr/bin/env python3
"""Extract Sakura sprites (SFF -> PNG).

Sakura-KOF98 carries usable palettes inside Sakura.sff (the shared body
palette matches act/act01.act, the .def's Pal.Defaults = 4), so unlike
Chun-Li no ACT remapping is needed: each cel is written with its own
embedded palette and index 0 as transparency.

Output layout (mirrors tools/extract_chunli_sprites.py):

    <out>/
        sakura/         indexed PNGs + meta.json
        sakura_rgba/    RGBA PNGs (index 0 transparent)
        sakura_sheet.png

Usage:
    python3 tools/extract_sakura_sprites.py [--out DIR] [--sff FILE]
                                            [--sheet-width N] [--no-sheet]
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sff import Sff  # noqa: E402
from extract_chunli_sprites import sheet_layout  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_SFF = "assets/characters/Sakura-KOF98/Sakura.sff"
DEFAULT_OUT = "assets/sakura_sf5"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--sff", default=DEFAULT_SFF)
    ap.add_argument("--sheet-width", type=int, default=2048)
    ap.add_argument("--no-sheet", action="store_true")
    args = ap.parse_args()

    from PIL import Image

    sff_path = args.sff if os.path.isabs(args.sff) else os.path.join(ROOT, args.sff)
    out = args.out if os.path.isabs(args.out) else os.path.join(ROOT, args.out)
    dir_idx = os.path.join(out, "sakura")
    dir_rgba = os.path.join(out, "sakura_rgba")
    os.makedirs(dir_idx, exist_ok=True)
    os.makedirs(dir_rgba, exist_ok=True)

    sff = Sff(sff_path)
    black = [(0, 0, 0)] * 256

    meta = []
    used = {}
    sheet_items = []
    for sp in sff.sprites:
        base = f"{sp.group}_{sp.number}"
        if base in used:
            used[base] += 1
            name = f"{base}_dup{used[base]}"
        else:
            used[base] = 0
            name = base
        entry = {"group": sp.group, "number": sp.number, "w": sp.w,
                 "h": sp.h, "ax": sp.ax, "ay": sp.ay, "pal": sp.palidx,
                 "empty": not sp.pix, "file": name + ".png"}
        meta.append(entry)
        if not sp.pix:
            continue

        pal = None
        if sp.palidx is not None and sp.palidx < len(sff.palettes):
            pal = sff.palettes[sp.palidx]
        pal = list(pal or black) + black[len(pal or black):]
        indexed = Image.frombytes("P", (sp.w, sp.h), sp.pix)
        indexed.putpalette([c for rgb in pal[:256] for c in rgb])
        indexed.info["transparency"] = 0
        indexed.save(os.path.join(dir_idx, entry["file"]), transparency=0)

        alpha = Image.frombytes(
            "L", (sp.w, sp.h), bytes(0 if v == 0 else 255 for v in sp.pix))
        rgba = indexed.convert("RGB").convert("RGBA")
        rgba.putalpha(alpha)
        rgba.save(os.path.join(dir_rgba, entry["file"]))
        sheet_items.append((name, rgba))

    with open(os.path.join(dir_idx, "meta.json"), "w") as f:
        json.dump(meta, f, indent=0)

    if not args.no_sheet and sheet_items:
        width, height, placements = sheet_layout(sheet_items, args.sheet_width)
        sheet = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        for _name, img, x, y in placements:
            sheet.alpha_composite(img, (x, y))
        sheet.save(os.path.join(out, "sakura_sheet.png"))

    print(f"{len(meta)} sprites ({sum(1 for e in meta if not e['empty'])} "
          f"with pixels) -> {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
