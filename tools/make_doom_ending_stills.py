#!/usr/bin/env python3
"""Dr. Doom's ending: the three stills in assets/dr_doom_ending.

  01.png  white screen, the cast's knocked-down poses (action 5110, the
          port's own cels) heaped in a pile of bodies
  02.png  the same pile with Doom on his floating throne on top (cel 3400,4
          of his Doom Time super)
  03.png  assets/dr_doom_ending/doom.avif

Every still is 256x224 in the ending format (build_endings.build_frame):
four 56-row bands of at most 15 colours each, every colour already on the
SNES 15-bit grid, so the PNG shows exactly what the console will.

  python3 tools/make_doom_ending_stills.py [--preview DIR]
"""
import argparse
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "dr_doom_ending")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

W, H = 256, 224
BAND = 56
COLORS = 15
BG = (255, 255, 255)            # white, (31,31,31) on the SNES
SCALE = 0.72                     # a bit under the port's char_scale (0.81)
# Doom: the port's ARCADE fighter scale, per axis (build_fight
# char_scale_x_for / char_scale_y_for: 0.81 x 0.617 and 0.81 x 0.852).
DISPLAY_ASPECT = 4 / 3

# The pile, bottom row first (drawn first, the upper rows rest on it).
# (char, centre x, bottom y, mirrored)
PILE = [
    # ground row
    ("ryu", 48, 192, False), ("rugal", 128, 193, True),
    ("terry", 208, 192, True),
    # second row
    ("ken", 70, 177, True), ("takuma", 132, 179, False),
    ("benimaru", 192, 177, False),
    # third row
    ("mai", 88, 163, False), ("iori", 140, 164, True),
    ("athena", 184, 162, True),
    # fourth row
    ("leona", 108, 149, False), ("ryo", 160, 148, True),
    # top
    ("kyo", 130, 135, True),
]
DOOM = (128, 108, False)        # centre x, bottom y (floating), mirrored


def _snes(c):
    v = c * 31 // 255
    return (v << 3) | (v >> 2)


def _cast():
    import build_fight
    from newroster import NEW_CHARS
    allc = dict(build_fight.CHARS)
    allc.update(NEW_CHARS)
    return build_fight, allc


def cel(sff, group, number, bank=None, fx=1.0, fy=1.0):
    """The cel cropped to its art.  fx/fy: scaled like
    build_fight.scale_sprite_xy (whole cel, nearest) before the crop."""
    s = sff.get(group, number)
    pal = sff.palettes[bank if bank is not None else (s.palidx or 0)]
    im = Image.new("RGBA", (s.w, s.h))
    im.putdata([(0, 0, 0, 0) if v == 0 else tuple(pal[v]) + (255,)
                for v in s.pix[:s.w * s.h]])
    if (fx, fy) != (1.0, 1.0):
        im = im.resize((max(1, int(round(s.w * fx))),
                        max(1, int(round(s.h * fy)))), Image.NEAREST)
    return im.crop(im.getbbox())


def lying(build_fight, allc, name):
    from sff import Sff
    cfg = allc[name]
    sff = Sff(os.path.join(ROOT, cfg["sff"]))
    air = build_fight.parse_air(os.path.join(ROOT, cfg["air"]))
    g, n = air[5110][0][0][:2]
    return cel(sff, g, n, cfg.get("palette_bank"))


def scaled(im, k):
    w, h = im.size
    return im.resize((max(1, round(w * k)), max(1, round(h * k))), Image.NEAREST)


def place(canvas, im, cx, bottom, flip):
    if flip:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    canvas.alpha_composite(im, (round(cx - im.width / 2), bottom - im.height))


def to_snes(im):
    """Four bands of <= 15 colours, snapped to BGR555."""
    from PIL import features
    method = (Image.Quantize.LIBIMAGEQUANT if features.check("libimagequant")
              else Image.Quantize.MEDIANCUT)
    im = im.convert("RGB").point(_snes)
    out = Image.new("RGB", (W, H))
    for b in range(H // BAND):
        band = im.crop((0, b * BAND, W, (b + 1) * BAND))
        if len(band.getcolors(1 << 16) or range(COLORS + 1)) > COLORS:
            band = _quantize_keep_bg(band, method)
        out.paste(band.point(_snes), (0, b * BAND))
    return out


def _quantize_keep_bg(band, method):
    """15 colours with the white background pinned: the other 14 come from
    the art alone, so the white is identical in every band."""
    fg = [p for p in band.get_flattened_data() if p != BG]
    if not fg:
        return band
    strip = Image.new("RGB", (len(fg), 1))
    strip.putdata(fg)
    keep_bg = any(p == BG for p in band.get_flattened_data())
    n = COLORS - 1 if keep_bg else COLORS
    q = strip.quantize(n, method=method, dither=Image.Dither.NONE)
    pal = q.getpalette()[:3 * n]
    pal += list(BG) if keep_bg else []
    pal += pal[:3] * (256 - len(pal) // 3)     # padding repeats a real colour
    pimg = Image.new("P", (1, 1))
    pimg.putpalette(pal)
    out = band.quantize(palette=pimg, dither=Image.Dither.NONE).convert("RGB")
    # keep the background exact even if a near-white art colour won the match
    mask = Image.eval(Image.frombytes(
        "L", band.size, bytes(255 if p == BG else 0 for p in band.get_flattened_data())),
        lambda v: v)
    out.paste(Image.new("RGB", band.size, BG), (0, 0), mask)
    return out


_BODIES = {}


def pile_scene(with_doom):
    build_fight, allc = _cast()
    canvas = Image.new("RGBA", (W, H), BG + (255,))
    for name, cx, bottom, flip in PILE:
        if name not in _BODIES:
            _BODIES[name] = scaled(lying(build_fight, allc, name), SCALE)
        place(canvas, _BODIES[name], cx, bottom, flip)
    if with_doom:
        from sff import Sff
        sff = Sff(os.path.join(ROOT, allc["drdoom"]["sff"]))
        cfg = allc["drdoom"]
        doom = cel(sff, 3400, 4,
                   fx=build_fight.char_scale_x_for("drdoom", cfg),
                   fy=build_fight.char_scale_y_for("drdoom", cfg))
        place(canvas, doom, *DOOM)
    return canvas


def open_any(path):
    """PIL, or ImageMagick for what this Pillow cannot decode (AVIF)."""
    try:
        return Image.open(path).convert("RGB")
    except Exception:
        import subprocess
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            png = os.path.join(tmp, "src.png")
            subprocess.run(["magick", path, png], check=True)
            return Image.open(png).convert("RGB")


def photo_scene(path, focus=0.5):
    im = open_any(path)
    w, h = im.size
    if w / h > DISPLAY_ASPECT:
        cw = round(h * DISPLAY_ASPECT)
        x = round((w - cw) * focus)
        im = im.crop((x, 0, x + cw, h))
    else:
        ch = round(w / DISPLAY_ASPECT)
        y = round((h - ch) * focus)
        im = im.crop((0, y, w, y + ch))
    return im.resize((W, H), Image.LANCZOS)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", metavar="DIR",
                    help="also write x3 previews (4:3 display aspect) here")
    args = ap.parse_args()
    scenes = {
        "01.png": pile_scene(False),
        "02.png": pile_scene(True),
        "03.png": photo_scene(os.path.join(OUT, "doom.avif")),
    }
    for fn, im in scenes.items():
        im = to_snes(im)
        path = os.path.join(OUT, fn)
        im.save(path)
        print(path)
        if args.preview:
            os.makedirs(args.preview, exist_ok=True)
            im.resize((round(W * 3 * 8 / 7), H * 3), Image.NEAREST) \
              .save(os.path.join(args.preview, fn))


if __name__ == "__main__":
    main()
