#!/usr/bin/env python3
"""Extract Chun-Li sprites (SFF -> PNG) for the Lin Fei prototype.

The xi_chunli.sff pack has no usable colour palette: its body cels store the
real colours in the extended 241..255 bank, in reverse order, and the actual
RGB values live in xi_chunli01.act.  That is the same mapping the SNES build
uses (see gen_char_cfg.py: palette_index_map 241:14 ... 255:0), so applying
it here keeps the extracted art identical to what ships in the ROM.

Output layout (mirrors assets/jason_lucia_sprites):

    <out>/
        chunli/         indexed PNGs + meta.json
        chunli_rgba/    RGBA PNGs (index 0 transparent)
        chunli_sheet.png

Usage:
    python3 tools/extract_chunli_sprites.py [--out DIR] [--sff FILE]
                                            [--act FILE] [--sheet-width N]
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sff import Sff  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_SFF = "assets/characters/Chunli/xi_chunli.sff"
DEFAULT_ACT = "assets/characters/Chunli/xi_chunli01.act"
DEFAULT_OUT = "assets/lin-fei-prototype"


def load_act(path):
    raw = open(path, "rb").read()
    if len(raw) < 768:
        raise ValueError(f"invalid ACT palette: {path}")
    return [tuple(raw[i:i + 3]) for i in range(0, 768, 3)]


def build_palettes(sff, act, act_first=241, act_last=255):
    """Return one 256-entry RGB palette per SFF palette bank.

    Indices act_first..act_last are the character's real colour bank; the
    pack stores them reversed relative to the ACT slots (index 255 -> ACT 0).
    Any other pixel index falls back to the nearest ACT colour, exactly like
    the ROM build's mapped_color()/act_target() fallback.
    """
    cache = {}
    palettes = []
    for palidx, embedded in enumerate(sff.palettes):
        if embedded is None:
            palettes.append([(0, 0, 0)] * 256)
            continue
        if palidx in cache:
            palettes.append(cache[palidx])
            continue
        nearest = {}
        out = []
        for index in range(256):
            if act_first <= index <= act_last:
                out.append(act[act_last - index])
            elif index == 0:
                out.append((0, 0, 0))
            else:
                color = embedded[index]
                if color not in nearest:
                    nearest[color] = min(
                        act,
                        key=lambda c: sum((c[i] - color[i]) ** 2
                                          for i in range(3)))
                out.append(nearest[color])
        cache[palidx] = out
        palettes.append(out)
    return palettes


def sheet_layout(items, width, pad=2):
    """Shelf-pack (name, image) pairs at 1:1, returning (w, h, placements)."""
    x = y = row_h = 0
    placements = []
    for name, img in items:
        if x and x + img.width + pad > width:
            x = 0
            y += row_h + pad
            row_h = 0
        placements.append((name, img, x, y))
        x += img.width + pad
        row_h = max(row_h, img.height)
    return width, y + row_h, placements


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--sff", default=DEFAULT_SFF)
    ap.add_argument("--act", default=DEFAULT_ACT)
    ap.add_argument("--sheet-width", type=int, default=2048)
    ap.add_argument("--no-sheet", action="store_true")
    args = ap.parse_args()

    from PIL import Image

    sff_path = args.sff if os.path.isabs(args.sff) else os.path.join(ROOT, args.sff)
    act_path = args.act if os.path.isabs(args.act) else os.path.join(ROOT, args.act)
    out = args.out if os.path.isabs(args.out) else os.path.join(ROOT, args.out)
    dir_rgb = os.path.join(out, "chunli")
    dir_rgba = os.path.join(out, "chunli_rgba")
    os.makedirs(dir_rgb, exist_ok=True)
    os.makedirs(dir_rgba, exist_ok=True)

    act = load_act(act_path)
    sff = Sff(sff_path)
    palettes = build_palettes(sff, act)

    meta = []
    used = {}
    sheet_items = []
    for i, sp in enumerate(sff.sprites):
        base = f"{sp.group}_{sp.number}"
        if base in used:
            used[base] += 1
            name = f"{base}_dup{used[base]}"
        else:
            used[base] = 0
            name = base
        entry = {"group": sp.group, "number": sp.number, "w": sp.w,
                 "h": sp.h, "ax": sp.ax, "ay": sp.ay, "pal": sp.palidx,
                 "empty": sp.pix is None, "file": name + ".png"}
        meta.append(entry)
        if not sp.pix:
            continue

        pal = palettes[sp.palidx] if sp.palidx is not None else palettes[0]
        flat = [c for rgb in pal for c in rgb]
        indexed = Image.frombytes("P", (sp.w, sp.h), sp.pix)
        indexed.putpalette(flat)
        indexed.save(os.path.join(dir_rgb, entry["file"]))

        alpha = Image.frombytes(
            "L", (sp.w, sp.h), bytes(0 if v == 0 else 255 for v in sp.pix))
        rgba = indexed.convert("RGBA")
        rgba.putalpha(alpha)
        rgba.save(os.path.join(dir_rgba, entry["file"]))
        sheet_items.append((name, rgba))

    with open(os.path.join(dir_rgb, "meta.json"), "w") as f:
        json.dump(meta, f, indent=0)

    if not args.no_sheet and sheet_items:
        width, height, placements = sheet_layout(
            sheet_items, args.sheet_width)
        sheet = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        for _name, img, x, y in placements:
            sheet.alpha_composite(img, (x, y))
        sheet.save(os.path.join(out, "chunli_sheet.png"))

    print(f"{len(meta)} sprites ({sum(1 for e in meta if not e['empty'])} "
          f"with pixels) -> {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
