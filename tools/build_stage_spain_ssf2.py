#!/usr/bin/env python3
"""Piloto: redesenho da Espanha no estilo SSF2 (formas chapadas + motivos).

Desenha a cena proceduralmente em 512x224, com paleta curta, e depois usa o
mesmo alocador de 3 paletas / 512 tiles do projeto para gerar o PNG final.

Saídas em assets/stages/stages_png_snes/redesign_ssf2/:
  spain_ssf2_raw.png      desenho chapado (RGB, ~24 cores)
  spain_ssf2.png          PNG indexado no formato p*15+c (pronto p/ build)
  spain_ssf2_preview.png  ampliação 2x
  spain_ssf2_compare.png  antes (atual) x depois
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2")
W, H = 512, 224
FLOOR_Y = 188

# ------------------------------------------------------------------ palette
WALL_D = (28, 17, 13)
WALL_M = (62, 40, 27)
WALL_L = (88, 60, 39)
GOLD_D = (120, 74, 34)
GOLD_M = (176, 120, 58)
GOLD_L = (222, 172, 96)
CREAM_D = (188, 158, 116)
CREAM_M = (226, 202, 158)
CREAM_L = (248, 236, 204)
TEAL_D = (28, 86, 90)
TEAL_M = (58, 140, 138)
TEAL_L = (116, 196, 190)
TEAL_XL = (170, 228, 220)
SKY_D = (40, 112, 124)
SKY_M = (108, 178, 176)
SKY_L = (152, 210, 200)
FLOOR_D = (18, 24, 40)
FLOOR_M = (28, 40, 62)
FLOOR_L = (42, 60, 88)
FLOOR_B = (58, 84, 120)
GREEN_D = (34, 66, 38)
GREEN_M = (58, 104, 54)
GREEN_L = (92, 146, 74)
WARM = (255, 216, 142)
WHITE = (246, 246, 238)

ARCHES = [  # cx, width, top of the horseshoe
    (104, 112, 66),
    (256, 132, 58),
    (408, 112, 66),
]


# ------------------------------------------------------------------ helpers
def arch_poly(cx, w, top, bottom, inset=0.0, n=30):
    """Horseshoe arch: semicircular head + straight jambs, slight inward foot."""
    r = w / 2.0
    spring = top + r
    pts = []
    for i in range(n + 1):
        a = math.pi - math.pi * i / n
        pts.append((cx + (r - inset) * math.cos(a), spring - (r - inset) * math.sin(a)))
    pts.append((cx + r - inset, bottom - 4))
    pts.append((cx + r - inset - 2, bottom))
    pts.append((cx - r + inset + 2, bottom))
    pts.append((cx - r + inset, bottom - 4))
    return pts


def arch_row_span(cx, w, top, bottom, y):
    r = w / 2.0
    spring = top + r
    if y < spring:
        dy = spring - y
        if dy > r:
            return None
        hw = math.sqrt(max(0.0, r * r - dy * dy))
    else:
        hw = r
        if y > bottom - 4:
            hw = r - (y - (bottom - 4)) / 4.0 * 2.0
    return cx - hw, cx + hw


def draw_arch(d, cx, w, top, bottom):
    d.polygon(arch_poly(cx, w + 9, top - 4, bottom), fill=WALL_D)
    d.polygon(arch_poly(cx, w + 6, top - 3, bottom), fill=GOLD_D)
    d.polygon(arch_poly(cx, w + 3, top - 1, bottom), fill=GOLD_M)
    d.polygon(arch_poly(cx, w, top, bottom), fill=GOLD_L)
    # clear the opening back to the interior painter
    d.polygon(arch_poly(cx, w, top, bottom), fill=SKY_L)


def interior(d, cx, w, top, bottom, windows=True):
    r = w / 2.0
    for y in range(top, bottom):
        span = arch_row_span(cx, w, top, bottom, y)
        if not span:
            continue
        if y < top + r * 0.42:
            col = SKY_L
        elif y < top + r * 0.60:
            col = SKY_M
        elif y < 134:
            col = CREAM_M
        else:
            col = CREAM_D
        d.line([(span[0], y), (span[1], y)], fill=col)
    # distant sunlit palace inside the opening
    x0, x1 = cx - r + 6, cx + r - 6
    d.rectangle([x0, 138, x1, bottom], fill=CREAM_M)
    d.rectangle([x0, 138, x1, 141], fill=CREAM_L)
    d.line([(x0, 142), (x1, 142)], fill=CREAM_D)
    if windows:
        step = max(18, int((x1 - x0) / 3))
        for ax in range(int(x0) + step // 2, int(x1) - 6, step):
            d.rectangle([ax - 4, 148, ax + 4, bottom], fill=TEAL_M)
            d.ellipse([ax - 4, 143, ax + 4, 153], fill=TEAL_M)
    else:
        # dark recess so the pale fountain reads as a silhouette
        d.rectangle([x0, 136, x1, bottom], fill=WALL_M)
        d.rectangle([x0, 136, x1, 138], fill=CREAM_D)
        d.polygon(arch_poly(cx, int(2 * r) - 24, 142, bottom, n=20), fill=WALL_D)
        d.polygon(arch_poly(cx, int(2 * r) - 28, 144, bottom, n=20), fill=WALL_L)
        d.polygon(arch_poly(cx, int(2 * r) - 32, 146, bottom, n=20), fill=WALL_D)
        for bx in range(int(cx - r + 14), int(cx + r - 12), 11):
            d.line([(bx, 150), (bx, bottom - 2)], fill=WALL_M)
    d.line([(x0, bottom - 1), (x1, bottom - 1)], fill=GOLD_D)


def column(d, cx, y0, y1, w=12):
    half = w // 2
    d.rectangle([cx - half - 2, y0, cx + half + 2, y1], fill=WALL_D)
    d.rectangle([cx - half, y0, cx + half, y1], fill=GOLD_M)
    d.rectangle([cx - half, y0, cx - half + 3, y1], fill=GOLD_D)
    d.rectangle([cx + half - 3, y0, cx + half, y1], fill=GOLD_L)
    d.line([(cx - half + 4, y0 + 2), (cx - half + 4, y1 - 2)], fill=GOLD_L)
    # capital
    d.rectangle([cx - half - 4, y0 - 8, cx + half + 4, y0], fill=WALL_D)
    d.rectangle([cx - half - 3, y0 - 7, cx + half + 3, y0 - 1], fill=GOLD_M)
    d.rectangle([cx - half - 3, y0 - 7, cx + half + 3, y0 - 5], fill=GOLD_L)
    d.line([(cx - half - 3, y0 - 1), (cx + half + 3, y0 - 1)], fill=GOLD_D)
    # base
    d.rectangle([cx - half - 4, y1 - 7, cx + half + 4, y1], fill=WALL_D)
    d.rectangle([cx - half - 3, y1 - 6, cx + half + 3, y1 - 1], fill=GOLD_M)
    d.line([(cx - half - 3, y1 - 6), (cx + half + 3, y1 - 6)], fill=GOLD_L)


def wall_motif(d):
    """Low-contrast 16x16 carved diamond grid on the sandstone wall."""
    for y in range(20, FLOOR_Y - 20, 16):
        for x in range(8, W - 4, 16):
            cx, cy = x + 8, y + 8
            d.polygon([(cx, cy - 5), (cx + 5, cy), (cx, cy + 5), (cx - 5, cy)], fill=WALL_L)
            d.polygon([(cx, cy - 3), (cx + 3, cy), (cx, cy + 3), (cx - 3, cy)], fill=WALL_M)
            d.point((cx, cy), fill=GOLD_D)


def frieze(d, y=86):
    d.rectangle([0, y, W, y + 10], fill=WALL_M)
    d.line([(0, y), (W, y)], fill=GOLD_D)
    d.line([(0, y + 10), (W, y + 10)], fill=WALL_D)
    for x in range(4, W, 16):
        d.polygon([(x, y + 5), (x + 5, y + 1), (x + 10, y + 5), (x + 5, y + 9)], fill=GOLD_M)
        d.point((x + 5, y + 5), fill=CREAM_D)


def parapet(d):
    d.rectangle([0, 170, W, FLOOR_Y], fill=WALL_M)
    d.rectangle([0, 170, W, 172], fill=CREAM_D)
    d.line([(0, 170), (W, 170)], fill=CREAM_L)
    d.line([(0, 173), (W, 173)], fill=WALL_D)
    for x in range(4, W, 12):
        d.rectangle([x, 179, x + 6, 185], fill=GOLD_D)
        d.line([(x + 1, 180), (x + 5, 180)], fill=GOLD_M)
    d.line([(0, FLOOR_Y - 1), (W, FLOOR_Y - 1)], fill=WALL_D)


def curtain(d, x0, y0, x1, y1, steps=16, col=TEAL_XL, core=WHITE):
    for i in range(steps + 1):
        f = i / steps
        x = int(round(x0 + (x1 - x0) * f))
        y = int(round(y0 + (y1 - y0) * f * f))
        d.rectangle([x - 1, y, x, y + 1], fill=col)
        if i % 4 == 0:
            d.rectangle([x, y, x + 1, y], fill=core)
    d.rectangle([x1 - 3, y1 - 1, x1 + 3, y1 + 1], fill=col)
    d.point((x1, y1 + 1), fill=core)


def bowl(d, cx, y, w, h=8):
    d.rectangle([cx - w, y, cx + w, y + h], fill=CREAM_M)
    d.rectangle([cx - w, y, cx + w, y + 2], fill=CREAM_L)
    d.rectangle([cx - w, y + h - 2, cx + w, y + h], fill=CREAM_D)
    d.line([(cx - w, y + 2), (cx + w, y + 2)], fill=CREAM_D)
    d.line([(cx - w + 2, y), (cx + 2, y)], fill=WHITE)
    d.line([(cx - w, y + h), (cx + w, y + h)], fill=GOLD_D)


def fountain(d, cx, base_y):
    d.ellipse([cx - 56, base_y - 4, cx + 56, base_y + 6], fill=FLOOR_D)
    d.ellipse([cx - 52, base_y - 3, cx + 52, base_y + 4], fill=FLOOR_M)
    # water falling from the bowls, behind the stonework
    curtain(d, cx - 18, base_y - 64, cx - 24, base_y - 44)
    curtain(d, cx + 18, base_y - 64, cx + 24, base_y - 44)
    curtain(d, cx - 32, base_y - 42, cx - 42, base_y - 16)
    curtain(d, cx + 32, base_y - 42, cx + 42, base_y - 16)
    # basin
    d.rectangle([cx - 50, base_y - 16, cx + 50, base_y - 2], fill=CREAM_M)
    d.rectangle([cx - 50, base_y - 16, cx + 50, base_y - 14], fill=CREAM_L)
    d.rectangle([cx - 50, base_y - 4, cx + 50, base_y - 2], fill=CREAM_D)
    d.rectangle([cx - 50, base_y - 2, cx + 50, base_y], fill=GOLD_D)
    d.rectangle([cx - 44, base_y - 11, cx + 44, base_y - 8], fill=TEAL_M)
    d.line([(cx - 44, base_y - 11), (cx + 44, base_y - 11)], fill=TEAL_L)
    d.point((cx - 28, base_y - 10), fill=WHITE)
    d.point((cx + 12, base_y - 10), fill=WHITE)
    # plinth + pedestal
    d.rectangle([cx - 17, base_y - 20, cx + 17, base_y - 16], fill=CREAM_D)
    d.rectangle([cx - 17, base_y - 20, cx + 17, base_y - 19], fill=CREAM_L)
    d.rectangle([cx - 10, base_y - 38, cx + 10, base_y - 20], fill=CREAM_M)
    d.rectangle([cx - 10, base_y - 38, cx - 7, base_y - 20], fill=CREAM_L)
    d.rectangle([cx + 7, base_y - 38, cx + 10, base_y - 20], fill=CREAM_D)
    # mid bowl
    bowl(d, cx, base_y - 48, 32, 9)
    d.rectangle([cx - 7, base_y - 60, cx + 7, base_y - 48], fill=CREAM_M)
    d.rectangle([cx - 7, base_y - 60, cx - 4, base_y - 48], fill=CREAM_L)
    # upper bowl
    bowl(d, cx, base_y - 68, 18, 8)
    # finial
    d.rectangle([cx - 4, base_y - 78, cx + 4, base_y - 68], fill=CREAM_M)
    d.rectangle([cx - 4, base_y - 78, cx - 2, base_y - 68], fill=CREAM_L)
    # central jet with a small crown
    d.rectangle([cx - 1, base_y - 90, cx + 1, base_y - 78], fill=TEAL_XL)
    d.line([(cx, base_y - 89), (cx, base_y - 79)], fill=WHITE)
    d.point((cx - 3, base_y - 91), fill=TEAL_XL)
    d.point((cx + 3, base_y - 91), fill=TEAL_XL)
    d.point((cx, base_y - 92), fill=WHITE)
    # splash
    for x in range(cx - 38, cx + 39, 7):
        d.point((x, base_y - 13), fill=TEAL_XL)
        d.point((x + 2, base_y - 14), fill=WHITE)


def plant(d, cx, base_y):
    d.ellipse([cx - 17, base_y - 21, cx + 17, base_y + 2], fill=GREEN_D)
    d.ellipse([cx - 13, base_y - 25, cx + 11, base_y - 1], fill=GREEN_M)
    d.ellipse([cx - 8, base_y - 27, cx + 4, base_y - 9], fill=GREEN_L)
    d.rectangle([cx - 7, base_y - 2, cx + 7, base_y + 4], fill=GOLD_D)
    d.rectangle([cx - 7, base_y - 2, cx + 7, base_y], fill=GOLD_M)


def floor(d):
    d.rectangle([0, FLOOR_Y, W, H], fill=FLOOR_D)
    # diagonal gold lattice: one Moorish motif, 16 px pitch
    for k in range(-H, W + H, 16):
        for s in (1, -1):
            d.line([(k, FLOOR_Y), (k + s * (H - FLOOR_Y), H)], fill=GOLD_D)
            d.line([(k + 1, FLOOR_Y), (k + s * (H - FLOOR_Y) + 1, H)], fill=GOLD_L)
    for gy in range(FLOOR_Y + 8, H, 16):
        for gx in range(8, W, 16):
            d.point((gx, gy), fill=GOLD_M)
    d.line([(0, FLOOR_Y), (W, FLOOR_Y)], fill=CREAM_D)
    d.line([(0, FLOOR_Y + 1), (W, FLOOR_Y + 1)], fill=GOLD_D)


def frame(d):
    d.rectangle([0, 0, W, 18], fill=WALL_D)
    d.rectangle([0, 18, W, 21], fill=GOLD_D)
    d.line([(0, 18), (W, 18)], fill=GOLD_M)
    for x in range(10, W, 24):
        d.polygon([(x, 9), (x + 6, 5), (x + 12, 9), (x + 6, 13)], fill=WALL_L)
        d.point((x + 6, 9), fill=GOLD_M)
    for x0, x1 in ((0, 30), (482, 512)):
        d.rectangle([x0, 0, x1, H], fill=WALL_D)
        d.rectangle([x0 + 5, 0, x1 - 5, H], fill=WALL_M)
        edge = x1 - 1 if x0 == 0 else x0
        d.line([(edge, 0), (edge, H)], fill=GOLD_D)
        d.rectangle([x0, 58, x1, 72], fill=GOLD_D)
        d.rectangle([x0 + 2, 60, x1 - 2, 70], fill=GOLD_M)
        d.line([(x0 + 2, 60), (x1 - 2, 60)], fill=GOLD_L)
        cxl = (x0 + x1) // 2
        d.line([(cxl, 72), (cxl, 80)], fill=GOLD_D)
        d.rectangle([cxl - 8, 80, cxl + 8, 82], fill=GOLD_D)
        d.rectangle([cxl - 7, 82, cxl + 7, 98], fill=GOLD_D)
        d.rectangle([cxl - 5, 84, cxl + 5, 96], fill=WARM)
        d.rectangle([cxl - 5, 88, cxl + 5, 92], fill=CREAM_L)
        d.line([(cxl - 8, 98), (cxl + 8, 98)], fill=GOLD_M)


def draw():
    img = Image.new("RGB", (W, H), WALL_M)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, FLOOR_Y], fill=WALL_M)
    wall_motif(d)
    frieze(d)
    for i, (cx, w, top) in enumerate(ARCHES):
        draw_arch(d, cx, w, top, 170)
        interior(d, cx, w, top, 170, windows=(i != 1))
    parapet(d)
    # columns: outer jamb, inner pair, repeated
    for cx in (44, 164, 186, 326, 348, 468):
        column(d, cx, 92, FLOOR_Y, 12)
    fountain(d, 256, FLOOR_Y)
    plant(d, 44, FLOOR_Y)
    plant(d, 468, FLOOR_Y)
    floor(d)
    fountain(d, 256, FLOOR_Y)
    plant(d, 44, FLOOR_Y)
    plant(d, 468, FLOOR_Y)
    frame(d)
    return img


def quantize(raw):
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    import stage_requant as rq
    lab = rq.srgb_to_oklab(np.asarray(raw))
    lab_t = rq.tiles_of(lab)
    pal_lab, pal_rgb, _ = rq.design_palettes(lab_t)
    med, arg, total = rq.reduce_tiles(lab_t, pal_lab)
    out = rq.compose(med, arg, pal_rgb)
    n = rq.count_tiles(out)
    rec = rq.srgb_to_oklab(np.asarray(out.convert("RGB")))
    rmse = float(np.sqrt(((rec - lab) ** 2).sum(-1).mean()))
    return out, n, rmse


def main():
    os.makedirs(OUT, exist_ok=True)
    raw = draw()
    raw.save(os.path.join(OUT, "spain_ssf2_raw.png"))
    out, n, rmse = quantize(raw)
    out.save(os.path.join(OUT, "spain_ssf2.png"), optimize=True)
    out.convert("RGB").resize((W * 2, H * 2), Image.NEAREST).save(
        os.path.join(OUT, "spain_ssf2_preview.png"))
    old = Image.open(os.path.join(ROOT, "assets/stages/stages_png_snes/KOF98-SpainStage.png")).convert("RGB")
    sheet = Image.new("RGB", (W * 2, H + 30), (18, 18, 22))
    dd = ImageDraw.Draw(sheet)
    dd.text((6, 8), "ATUAL", fill=(230, 220, 200))
    dd.text((W + 6, 8), "REDESENHO SSF2", fill=(230, 220, 200))
    sheet.paste(old.resize((W, H), Image.NEAREST), (0, 26))
    sheet.paste(out.convert("RGB"), (W, 26))
    sheet.save(os.path.join(OUT, "spain_ssf2_compare.png"))
    print(f"spain_ssf2: {n} tiles, oklab rmse {rmse:.4f}")


if __name__ == "__main__":
    main()
