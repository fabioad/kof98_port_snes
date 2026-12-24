#!/usr/bin/env python3
"""Copy the arcade projectile/spark cels the port uses into assets/projectiles.

Source: the KOF'98 extraction tree (``assets/extracted`` of the N64/SNES
reverse-engineering project), read-only:

    projeteis/<char>/dados.json + <classe>/anim_XXX/NN.png
    sparks_genericos/dados.json + anim_XXX/NN.png

Output, tracked in this repository so the build never needs that tree:

    assets/projectiles/arcade/<char>_<anim>.png   one strip per clip
    assets/projectiles/arcade/clips.json          cel boxes, offsets, ticks

Every cel is cropped to its opaque box.  ``x``/``y`` are the box's top-left
corner relative to the object's origin (the floor point the arcade moves).
The strips are indexed PNGs whose entries keep the order of the Neo Geo
palette: the same tiles drawn with another palette (the four Ko'ou Kens, the
three Yami Barais) end up with identical pixels, so the build stores them
once.

Usage: import_arcade_projectiles.py EXTRACTED_DIR
"""
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "projectiles" / "arcade"

# (source folder, animation): the clips named by ARCADE_FX / ARCADE_SPARKS in
# tools/calibration/arcade_fx.py.
CLASSES = ("projeteis", "efeitos_com_caixa", "sparks")


def wanted():
    sys.path.insert(0, str(ROOT / "tools"))
    from calibration import arcade_fx
    keys = {(s["char"], s["anim"]) for clips in arcade_fx.ARCADE_FX.values()
            for s in clips.values()}
    keys |= {("sparks", s["anim"]) for s in arcade_fx.ARCADE_SPARKS.values()}
    return sorted(keys)


def load(folder, anim):
    data = json.loads((folder / "dados.json").read_text())
    for entry in data["animacoes"]:
        if entry["animacao"] == anim and entry["classe"] in CLASSES:
            return data, entry
    raise SystemExit(f"{folder.name}: animation {anim} not found")


def neo_order(data, entry):
    """{RGB: rank}: palette order of appearance, then entry number."""
    rank = {}
    for cel in entry["quadros"]:
        table = data["paletas"].get(cel["paleta_tabela"])
        for text in (table["rgb"][1:] if table else ()):
            rgb = tuple(bytes.fromhex(text))
            rank.setdefault(rgb, len(rank))
    return rank


def merge_colours(images, rank):
    """Index the cels with at most 15 colours: (index of each RGB, palette)."""
    count = {}
    for image in images:
        for n, (r, g, b, a) in image.getcolors(1 << 16):
            if a:
                count[(r, g, b)] = count.get((r, g, b), 0) + n
    order = sorted(count, key=lambda c: (rank.get(c, 999), c))
    alias = {c: c for c in order}
    while len(order) > 15:
        # Fold the pair whose merge changes the picture least.
        _cost, gone, keep = min(
            (min(count[a], count[b]) * sum((x - y) ** 2
                                           for x, y in zip(a, b)),
             *((a, b) if count[a] <= count[b] else (b, a)))
            for i, a in enumerate(order) for b in order[i + 1:])
        count[keep] += count.pop(gone)
        order.remove(gone)
        alias = {c: keep if v == gone else v for c, v in alias.items()}
    return {c: order.index(v) + 1 for c, v in alias.items()}, order


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    src = Path(sys.argv[1])
    OUT.mkdir(parents=True, exist_ok=True)
    clips = {}
    for char, anim in wanted():
        folder = (src / "sparks_genericos" if char == "sparks"
                  else src / "projeteis" / char)
        data, entry = load(folder, anim)
        ox, oy = entry["ponto_do_objeto"]
        cels, images = [], []
        cursor = 0
        for cel in entry["quadros"]:
            image = Image.open(folder / entry["pasta"] / cel["arquivo"])
            image = image.convert("RGBA")
            box = image.getbbox()
            if box is None:
                cels.append(None)
                continue
            crop = image.crop(box)
            cels.append({"left": cursor, "w": crop.width, "h": crop.height,
                         "x": box[0] - ox, "y": box[1] - oy})
            images.append((cursor, crop))
            cursor += crop.width
        index, palette = merge_colours([i for _x, i in images],
                                       neo_order(data, entry))
        strip = Image.new("P", (cursor, max(i.height for _x, i in images)))
        strip.putpalette([v for c in [(0, 0, 0), *palette] for v in c])
        for left, crop in images:
            cel = Image.new("P", crop.size)
            cel.putdata([index[p[:3]] if p[3] else 0
                         for p in crop.getdata()])
            strip.paste(cel, (left, 0))
        name = f"{char}_{anim}"
        strip.save(OUT / f"{name}.png", optimize=True, transparency=0)
        clips[name] = {
            "loop": bool(entry["laco"]),
            "cels": cels,
            # The arcade holds a cel for ``duracao`` + 1 ticks.
            "sequence": [[s["quadro"], s["duracao"] + 1]
                         for s in entry["sequencia"]]}
        print(f"{name}: {len(cels)} cels, strip {strip.width}x{strip.height}, "
              f"{len(palette)} colours")
    (OUT / "clips.json").write_text(
        json.dumps(clips, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
