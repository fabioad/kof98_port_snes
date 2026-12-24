#!/usr/bin/env python3
"""Extract the Li-Fen and Dr. Doom sprites (SFF -> PNG) from the local packs.

Output, per character, under work/sprites_extraidos/<name>/:

    indexed/<group>_<number>.png   8-bit indexed, original pixel indices
    rgba/<group>_<number>.png      RGBA, index 0 transparent
    sheet_corpo.png                cels on the character's main palette
    sheet_efeitos.png              cels with their own palette
    meta.json                      group, number, size, axis, palette, file

Li-Fen's SFF v1 has no usable body palette: the colours come from the ACT,
stored in reverse (index 255 -> ACT 0).  Her ACT only fills the 15 body
colours, so the effects she shares with Chun-Li use Chun-Li's ACT.  Cels with
their own palette keep it.

Usage:
    python3 tools/extract_lifen_doom_sprites.py [--out DIR] [--only li-fen]
"""
import argparse
import json
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from extract_chunli_sprites import load_act, sheet_layout  # noqa: E402
from sff import Sff  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHARS = {
    "li-fen": ("assets/characters/Chunli/xi_linfen.sff",
               "assets/characters/Chunli/xi_linfen01.act",
               "assets/characters/Chunli/xi_chunli01.act"),
    "dr-doom": ("assets/characters/Drdoom/Dr.Doom.sff", None, None),
}
MAIN_PAL = 1            # palette bank of the body cels in both packs
SHEET_WIDTH = 2048


def extract(name, out):
    sff_path, act_path, fx_path = CHARS[name]
    sff = Sff(os.path.join(ROOT, sff_path))
    act = load_act(os.path.join(ROOT, act_path)) if act_path else None
    fx_act = load_act(os.path.join(ROOT, fx_path)) if fx_path else None
    for sub in ("indexed", "rgba"):
        os.makedirs(os.path.join(out, sub), exist_ok=True)

    meta, used = [], {}
    sheets = {"corpo": [], "efeitos": []}
    for sp in sff.sprites:
        key = f"{sp.group}_{sp.number}"
        dup = used.get(key, 0)
        used[key] = dup + 1
        fname = key + (f"_dup{dup}" if dup else "") + ".png"
        has_pix = bool(sp.pix) and len(sp.pix) == sp.w * sp.h
        body = sp.palidx == MAIN_PAL
        # Cels flagged "same palette" carry none of their own: MUGEN draws
        # them with the ACT.  Portraits (group 9000) keep the embedded one.
        use_act = bool(act and body and has_pix and sp.group != 9000)
        source = "sff"
        if use_act:
            source = ("act" if all(v == 0 or v >= 241 for v in set(sp.pix))
                      else "fx_act")
        meta.append({"group": sp.group, "number": sp.number,
                     "w": sp.w, "h": sp.h, "ax": sp.ax, "ay": sp.ay,
                     "pal": sp.palidx, "colors": source,
                     "file": fname if has_pix else None})
        if not has_pix:
            continue
        pal = {"act": act, "fx_act": fx_act}.get(source)
        pal = pal[::-1] if pal else sff.palettes[sp.palidx]
        img = Image.frombytes("P", (sp.w, sp.h), bytes(sp.pix))
        img.putpalette([c for rgb in pal for c in rgb])
        img.save(os.path.join(out, "indexed", fname), transparency=0)
        rgba = img.convert("RGBA")
        rgba.putalpha(Image.frombytes("P", img.size, bytes(sp.pix)).point(
            [0] + [255] * 255, "L"))
        rgba.save(os.path.join(out, "rgba", fname))
        sheets["corpo" if body and source != "fx_act" else "efeitos"].append((fname, rgba))

    for kind, items in sheets.items():
        if not items:
            continue
        width = max(SHEET_WIDTH, max(i.width for _, i in items) + 2)
        w, h, placed = sheet_layout(items, width)
        sheet = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        for _, img, x, y in placed:
            sheet.paste(img, (x, y))
        sheet.save(os.path.join(out, f"sheet_{kind}.png"))
    with open(os.path.join(out, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1)

    missing = [f"{m['group']},{m['number']}" for m in meta if not m["file"]]
    print(f"{name}: {len(meta)} sprites, {len(meta) - len(missing)} PNG, "
          f"corpo {len(sheets['corpo'])}, efeitos {len(sheets['efeitos'])}")
    print(f"  sem pixels: {missing or 'nenhum'}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(
        ROOT, "work", "sprites_extraidos"))
    ap.add_argument("--only", choices=sorted(CHARS))
    args = ap.parse_args()
    for name in ([args.only] if args.only else CHARS):
        extract(name, os.path.join(args.out, name))


if __name__ == "__main__":
    main()
