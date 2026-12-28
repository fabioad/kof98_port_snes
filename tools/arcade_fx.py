"""Compile the imported arcade cels into 16-cell SNES effect pages.

See tools/calibration/arcade_fx.py for what each fighter uses and
tools/import_arcade_projectiles.py for where the art comes from.
"""
import json
from functools import lru_cache
from pathlib import Path

import numpy as np
from PIL import Image

from calibration.arcade_fx import ARCADE_FX, ARCADE_SPARKS
from calibration.projectiles import GROUND_PROJECTILES

ART = Path(__file__).resolve().parents[1] / "assets/projectiles/arcade"
CELL = 16
PAGE_CELLS = 16             # unique 16x16 cells in a 2 KiB page
TORSO = 40                  # FSC_TORSO: a standing shot's height above the floor
MIRRORED = 64               # slot flag of the cells unfold() adds
UPSIDE = 128                # ...and of the ones fold_down() adds
MIN_TICKS = 2               # shorter holds expire before BuildOam draws them


@lru_cache(maxsize=None)
def _clips(folder=ART):
    return json.loads((folder / "clips.json").read_text())


@lru_cache(maxsize=None)
def load(name):
    """(clip record, index strip, [(r, g, b)] with entry 0 transparent).

    ``name`` is a clip of assets/projectiles/arcade, or svc/<char>/<clip>.
    """
    folder, name = ((ART.parent / name).parent, Path(name).name) \
        if "/" in name else (ART, name)
    image = Image.open(folder / f"{name}.png")
    strip = np.array(image)
    raw = image.getpalette()[:(int(strip.max()) + 1) * 3]
    return (_clips(folder)[name], strip,
            [tuple(raw[i:i + 3]) for i in range(0, len(raw), 3)])


def _spans(src, dst):
    """Coverage of each source pixel in each destination pixel."""
    edges = np.arange(dst + 1) * (src / dst)
    lo = np.maximum(edges[:-1, None], np.arange(src))
    hi = np.minimum(edges[1:, None], np.arange(1, src + 1))
    return np.maximum(hi - lo, 0)


def resize(pix, w, h):
    """Reduce an indexed cel: each pixel keeps its best covered index.

    Working on indices (not on RGB) keeps the result independent of the
    palette, so recoloured copies of a shot still share their pages.
    """
    if pix.shape == (h, w):
        return pix
    sy, sx = _spans(pix.shape[0], h), _spans(pix.shape[1], w)
    cover = np.stack([sy @ (pix == i).astype(float) @ sx.T
                      for i in range(int(pix.max()) + 1)])
    solid = cover[1:].argmax(0) + 1
    return np.where(cover[0] * 2 > cover.sum(0), 0, solid).astype(np.uint8)


def cut(pix):
    """Cells of a cel on the grid phase that needs the fewest of them."""
    h, w = pix.shape
    best = None
    for py in range(CELL):
        for px in range(CELL):
            grid = np.pad(pix, ((py, -(h + py) % CELL), (px, -(w + px) % CELL)))
            cells = []
            for cy in range(grid.shape[0] // CELL):
                for cx in range(grid.shape[1] // CELL):
                    block = grid[cy * CELL:(cy + 1) * CELL,
                                 cx * CELL:(cx + 1) * CELL]
                    if block.any():
                        cells.append((cx * CELL - px, cy * CELL - py,
                                      block.tobytes()))
            key = (len({b for _x, _y, b in cells}), len(cells), py + px)
            if best is None or key < best[0]:
                best = key, cells
    return best[1]


def _boxes(name, picks, mirror=False):
    record, strip, _pal = load(name)
    for index in picks:
        cel = record["cels"][index]
        pix = strip[:cel["h"], cel["left"]:cel["left"] + cel["w"]]
        yield index, cel, pix[:, ::-1] if mirror else pix


def _fit(name, spec, picks, limit):
    """{cel: (scale x, scale y, cells)} at the largest common scale."""
    sizes = spec.get("size", {})
    out = {}
    for num in range(32, 7, -1):
        for index, cel, pix in _boxes(name, picks, mirror=True):
            if "mirror" in spec:            # only what is right of the axis
                pix = pix[:, cel["x"] + cel["w"]:]
            if index in sizes:
                if index in out:
                    continue
                w, h = sizes[index]
            else:
                w, h = (max(1, round(v * num / 32))
                        for v in (cel["w"], cel["h"]))
            cells = cut(resize(pix, w, h))
            while (index in sizes and w > CELL
                   and len({b for _x, _y, b in cells}) > limit):
                w -= 1                  # a pillar keeps its height
                cells = cut(resize(pix, w, h))
            if len({b for _x, _y, b in cells}) > limit:
                break
            out[index] = w, h, cells
        else:
            return out, num / 32
    raise ValueError(f"{name}: does not fit {limit} cells")


def compile_clip(fighter, clip):
    """([(ticks, [(dx, dy, block)])], palette, scale) of an ARCADE_FX clip.

    The Neo Geo stores the shots flying left, tail to the right, and mirrors
    them for a fighter who faces right.  The engine does the opposite
    (DrawSparks mirrors the ones fired to the left), so the art is mirrored
    here, about the object's origin.
    """
    # The engine puts the shot on the floor or at torso height.
    origin = 0 if fighter in GROUND_PROJECTILES else TORSO
    spec = ARCADE_FX[fighter][clip]
    name = (f"svc/{spec['char']}/{spec['svc']}" if "svc" in spec
            else f"{spec['char']}_{spec['anim']}")
    record, _strip, palette = load(name)
    picks, hold = [], {}
    for index, ticks in record["sequence"]:
        if index not in picks and record["cels"][index]:
            picks.append(index)
            hold[index] = ticks
    picks = list(spec.get("cels", picks))
    ticks = spec.get("ticks", hold)
    fitted, scale = _fit(name, spec, picks, PAGE_CELLS)
    height = spec.get("height")
    frames = []
    for index in picks:
        cel = record["cels"][index]
        w, h, cells = fitted[index]
        left = (spec["mirror"] if "mirror" in spec
                else -(w // 2) if spec.get("center")
                else round(-(cel["x"] + cel["w"]) * w / cel["w"]))
        if "vfold" in spec:
            # Half an art, glued to the axis; the tip stays where it was.
            left = -cel["x"] - w
            top = spec["vfold"] - h + origin
        elif height is None:
            # Floor art keeps its height above the floor; a reduced cel
            # shrinks towards its own centre, or stays on the floor.
            bottom = cel["y"] + cel["h"]
            top = (bottom - h if bottom > -16
                   else cel["y"] + (cel["h"] - h) // 2)
            top += origin
        else:
            top = round(cel["y"] * h / cel["h"]) + origin - height
        placed = [(left + x, top + y, b) for x, y, b in cells]
        kept = [c for c in placed
                if -128 <= c[0] <= 127 and -128 <= c[1] <= 127]
        if len(kept) != len(placed):
            raise ValueError(f"{fighter} clip {clip}, cel {index}: a cell is "
                             "out of the signed-byte range")
        frames.append((max(MIN_TICKS, ticks[index]), kept))
    return frames, palette, scale


def unfold(frames, axis):
    """Add the left half of a ``mirror`` clip: slot + MIRRORED, flipped."""
    return [(ticks, [*cells, *((2 * axis - x - CELL, y, slot | MIRRORED)
                               for x, y, slot in cells)])
            for ticks, cells in frames]


def fold_down(fighter, clip, frames):
    """Add the lower half of a ``vfold`` clip: slot + UPSIDE, upside down."""
    spec = ARCADE_FX[fighter][clip]
    if "vfold" not in spec:
        return frames
    axis = spec["vfold"] + (0 if fighter in GROUND_PROJECTILES else TORSO)
    return [(ticks, [*cells, *((x, 2 * axis - y - CELL, slot | UPSIDE)
                               for x, y, slot in cells)])
            for ticks, cells in frames]


def share_pages(frames):
    """Slot numbers for the cells: [(ticks, cells)], [ordered page blocks].

    Consecutive cels small enough to live together use the same page, which
    is then stored (and uploaded) once.
    """
    groups = []
    for ticks, cells in frames:
        blocks = list(dict.fromkeys(b for _x, _y, b in cells))
        if groups:
            merged = list(dict.fromkeys(groups[-1][0] + blocks))
            if len(merged) <= PAGE_CELLS:
                groups[-1][0][:] = merged
                groups[-1][1].append((ticks, cells))
                continue
        groups.append((blocks, [(ticks, cells)]))
    out, pages = [], []
    for blocks, members in groups:
        slot = {b: i for i, b in enumerate(blocks)}
        for ticks, cells in members:
            out.append((ticks, [(x, y, slot[b]) for x, y, b in cells]))
            pages.append(blocks)
    return out, pages


def compile_spark(label):
    """([(ticks, [(dx, dy, block)])], palette): cells share one page."""
    spec = ARCADE_SPARKS[label]
    name = f"sparks_{spec['anim']}"
    record, _strip, palette = load(name)
    frames = []
    for (index, cel, pix), (_i, ticks) in zip(
            _boxes(name, [i for i, _t in spec["cels"]]), spec["cels"]):
        frames.append((max(MIN_TICKS, ticks),
                       [(cel["x"] + x, cel["y"] + y, b)
                        for x, y, b in cut(pix)]))
    used = {b for _t, cells in frames for _x, _y, b in cells}
    if len(used) > PAGE_CELLS:
        raise ValueError(f"{label}: {len(used)} cells, the page holds "
                         f"{PAGE_CELLS}")
    return frames, palette


def recolour(block, remap):
    """Apply an index table to a cell."""
    return bytes(np.asarray(remap, np.uint8)[np.frombuffer(block, np.uint8)])


def spark_pixels(label):
    """{(r, g, b): pixels} drawn by a spark, for the shared palette."""
    frames, palette = compile_spark(label)
    return count_colours(frames, palette)


def count_colours(frames, palette):
    out = {}
    for _ticks, cells in frames:
        for _x, _y, block in cells:
            for i, n in enumerate(np.bincount(
                    np.frombuffer(block, np.uint8), minlength=16)):
                if i and n:
                    out[palette[i]] = out.get(palette[i], 0) + int(n)
    return out


def preview(path, only=()):
    """Contact sheet of every compiled clip, for a visual check."""
    rows = []
    jobs = [(f, c) for f in only or ARCADE_FX for c in ARCADE_FX[f]]
    jobs += [] if only else [("spark", s) for s in ARCADE_SPARKS]
    for fighter, clip in jobs:
        if fighter == "spark":
            frames, palette = compile_spark(clip)
            scale = 1
        else:
            frames, palette, scale = compile_clip(fighter, clip)
        ims = []
        base = 136 - (0 if fighter == "spark" or fighter in GROUND_PROJECTILES
                      else TORSO)
        for _ticks, cells in frames:
            im = Image.new("RGB", (152, 152), (70, 84, 110))
            for x in range(0, 152, 8):          # floor line
                im.putpixel((x, 136), (255, 255, 255))
            half = ARCADE_FX.get(fighter, {}).get(clip, {}).get("mirror")
            if half is not None:
                cells = [*cells, *(
                    (2 * half - x - CELL, y, np.frombuffer(b, np.uint8)
                     .reshape(CELL, CELL)[:, ::-1].tobytes())
                    for x, y, b in cells)]
            fold = ARCADE_FX.get(fighter, {}).get(clip, {}).get("vfold")
            if fold is not None:
                fold += 0 if fighter in GROUND_PROJECTILES else TORSO
                cells = [*cells, *(
                    (x, 2 * fold - y - CELL, np.frombuffer(b, np.uint8)
                     .reshape(CELL, CELL)[::-1].tobytes())
                    for x, y, b in cells)]
            for dx, dy, block in cells:
                a = np.frombuffer(block, np.uint8).reshape(CELL, CELL)
                rgb = np.array(palette, np.uint8)[a]
                im.paste(Image.fromarray(rgb), (76 + dx, base + dy),
                         Image.fromarray(((a > 0) * 255).astype(np.uint8)))
            ims.append(im)
        rows.append((f"{fighter} {clip}", scale, ims, frames))
        uniq = [len({b for _x, _y, b in c}) for _t, c in frames]
        print(f"{fighter} {clip}: scale {scale:.2f}, cells "
              f"{[len(c) for _t, c in frames]} unique {uniq} pages "
              f"{len({id(p) for p in share_pages(frames)[1]})}")
    from PIL import ImageDraw
    cols = 8
    sheet = Image.new("RGB", (cols * 154, len(rows) * 154))
    draw = ImageDraw.Draw(sheet)
    for r, (title, scale, ims, _f) in enumerate(rows):
        for c, im in enumerate(ims[:cols]):
            sheet.paste(im, (c * 154, r * 154))
        draw.text((2, r * 154 + 2), f"{title} {scale:.2f}", fill=(255, 255, 0))
    sheet.save(path)


if __name__ == "__main__":
    import sys
    preview(sys.argv[1], sys.argv[2:])
