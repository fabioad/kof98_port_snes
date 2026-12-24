#!/usr/bin/env python3
"""Repair the existing Li-Fen body cels (indexed, same 15-colour bank).

  * plaid painted on the torso becomes the jacket again, shaded from the
    matching source cel, and the skirt goes back to the hips;
  * the legs, shading included, are taken from the matching Chun-Li cel
    (same size and axis) in Li-Fen's skin ramp, so nothing is see-through;
  * black leftovers of the removed flaps are cleared around those legs;
  * the skirt is shorter, with dark shorts showing under the hem;
  * the jacket silhouette gains two pixels of volume;
  * poses listed in lifen_manual_poses.py are rebuilt from the source cel.

Size, axis and palette are kept.  Output: work/sprites_editados/li-fen/.

Usage:
    python3 tools/edit_lifen_fixes.py --groups 0,20,200,240,1000
    python3 tools/edit_lifen_fixes.py --all
"""
import argparse
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from linfei_redesign import (  # noqa: E402
    classify_brown, BLU, BLUES, H1, H2, NAV, OUT1, OUT2, RED, S4, S8, SK1, SK2,
    W1, W2, W3, Y1, Y3, YP)
from lifen_manual_poses import (  # noqa: E402
    BACK, BUN_BOX, CUT_BOX, GRAFT, LIMBS, POSES, WIPE)
from lifen_rebuild import rebuild  # noqa: E402
from sff import Sff  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "work", "sprites_extraidos", "li-fen")
OUT = os.path.join(ROOT, "work", "sprites_editados", "li-fen")
CHUN = os.path.join(ROOT, "assets", "characters", "Chunli", "xi_chunli.sff")


SKIRT_KEEP = 0.62       # share of the old skirt height that stays
SHORTS = 4              # rows of shorts under the hem


def leg_mask(a, b):
    """Leg pixels of the source cel, with their dark shading."""
    _, brown = classify_brown(a)
    changed = (((a == SK2) & (b == SK1)) | ((a == H1) & (b == SK2))
               | ((a == H2) & (b == H1)))
    lab, n = ndi.label(brown, S8)
    legs = np.zeros(a.shape, bool)
    for i in range(1, n + 1):
        m = lab == i
        # Blobs the recolour left alone are hair or arm shading.
        if m.sum() >= 40 and (changed[m].mean() > 0.3
                              or np.isin(b[m], (RED, NAV, W2)).mean() > 0.3):
            legs |= m
    if legs.sum() < 40:
        return legs
    shading = np.isin(a, (OUT1, H1, H2, SK2))
    # Follow the dark calf down to the boot; the opening drops the one-pixel
    # brown outline of the flaps so the growth does not leak along it.
    solid = ndi.binary_opening(legs | shading, np.ones((2, 2), bool))
    ys = np.nonzero(legs)[0]
    yy = np.mgrid[0:a.shape[0], 0:a.shape[1]][0]
    solid &= yy >= np.percentile(ys, 2)
    return ndi.binary_dilation(legs, S4, iterations=18, mask=legs | solid)


def bridge_thigh(out, legs, skirt, arm):
    """Join a leg cut off by the old flap to the hips, same width/shading."""
    body, _ = ndi.label(out > 0, S8)
    hips = np.bincount(body[skirt])
    hips[0] = 0
    main_id = int(hips.argmax())
    lab, n = ndi.label(legs, S8)
    sy, sx = np.nonzero(skirt)
    yy, xx = np.mgrid[0:out.shape[0], 0:out.shape[1]]
    done = False
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 60 or (body[m] == main_id).any():
            continue
        my, mx = np.nonzero(m)
        side = 1 if mx.mean() > sx.mean() else -1
        hip = np.array([sy.max() - 1.0, sx.mean() + side * 4.0])
        d = np.hypot(my - hip[0], mx - hip[1])
        near = d <= d.min() + 5
        knee = np.array([my[near].mean(), mx[near].mean()])
        v = knee - hip
        ln = float(np.hypot(*v))
        if ln < 4 or ln > 45:
            continue
        v /= ln
        across = (my[near] - knee[0]) * v[1] - (mx[near] - knee[1]) * v[0]
        r1 = float(np.clip(np.ptp(across) / 2, 4, 8))
        along = (yy - hip[0]) * v[0] + (xx - hip[1]) * v[1]
        lat = ((yy - hip[0]) * v[1] - (xx - hip[1]) * v[0]) * side
        half = r1 + 1.5 * (1 - np.clip(along / ln, 0, 1))
        zone = (along >= 0) & (along <= ln + 3) & (np.abs(lat) <= half) \
            & ~skirt & ~arm & ~m
        rel = lat / half                      # -1 upper side, +1 lower side
        tone = np.select([np.abs(rel) > 0.88, rel < -0.45, rel < -0.1,
                          rel < 0.45], [OUT1, SK2, SK1, SK2], H1)
        out[zone] = tone[zone]
        legs = legs | zone
        done = True
    return out, legs, done


def leg_colors(a):
    out = a.copy()
    out[a == SK2] = SK1
    out[a == H1] = SK2
    out[a == H2] = H1
    return out


def plaid_mask(b):
    lab, _ = ndi.label(np.isin(b, (RED, NAV, W2)), S8)
    ids = np.unique(lab[b == RED])
    return np.isin(lab, ids[ids > 0])


def fix_torso(a, b, legs):
    plaid = plaid_mask(b)
    if plaid.sum() < 40 or legs.sum() < 40:
        return b, False
    # 5th percentile: a stray plaid pixel near a leg is not a skirt.
    gap = np.percentile(ndi.distance_transform_edt(~plaid)[legs], 5)
    if gap < 6:
        return b, False
    out = b.copy()
    ys = np.nonzero(plaid)[0]
    chest = np.percentile(ys, 60)
    yy, xx = np.mgrid[0:b.shape[0], 0:b.shape[1]]
    shade = np.select([a == RED, a == BLU], [0, 1], 2)
    yellow = np.array([Y1, Y1, Y3], np.uint8)[shade]
    white = np.array([W1, W2, W3], np.uint8)[shade]
    cloth = plaid & np.isin(a, BLUES)
    out[plaid] = a[plaid]
    out[cloth] = np.where(yy < chest, yellow, white)[cloth]

    return out, True


def upright(a, legs):
    """Head and arms clearly above the legs (not flipped or lying down)."""
    skin = np.isin(a, (SK1, YP)) & ~legs
    if skin.sum() < 20 or legs.sum() < 40:
        return False
    sy, sx = (v.mean() for v in np.nonzero(skin))
    ly, lx = (v.mean() for v in np.nonzero(legs))
    return ly - sy > 10 and abs(lx - sx) < 1.3 * (ly - sy)


def dark_leg(a, legs):
    """The far leg is all shadow brown; flaps are black inside."""
    solid = ndi.binary_opening(np.isin(a, (OUT1, H1, H2, SK2)),
                               np.ones((3, 3), bool))
    yy = np.mgrid[0:a.shape[0], 0:a.shape[1]][0]
    solid &= yy > np.percentile(np.nonzero(legs)[0], 10)
    lab, n = ndi.label(solid, S8)
    out = np.zeros(a.shape, bool)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() >= 12:
            out |= m
    return ndi.binary_dilation(out, S4) & (a > 0) \
        & np.isin(a, (OUT1, H1, H2, SK2))


def big_parts(mask):
    lab, _ = ndi.label(mask, S8)
    return int((np.bincount(lab.ravel())[1:] > 60).sum())


def reconnect(b, out):
    """Give back removed pixels whose absence splits the body."""
    parts = big_parts(out > 0)
    if parts <= max(big_parts(b > 0), 1):
        return out
    lab, n = ndi.label((b > 0) & (out == 0), S8)
    order = sorted(range(1, n + 1), key=lambda i: (lab == i).sum())
    for i in order:
        m = lab == i
        trial = out.copy()
        trial[m] = b[m]
        cloth = m & np.isin(b, (RED, NAV, W2))
        trial[cloth] = OUT1
        now = big_parts(trial > 0)
        if now < parts:
            out, parts = trial, now
        if parts <= 1:
            break
    return out


def column_gaps(a, b, out, legs, boots, reach=16):
    """Emptied pixels with leg above and leg or boot below, same column."""
    empty = (b > 0) & (out == 0)
    top = legs & (out > 0)
    low = (legs | boots) & (out > 0)
    above = np.zeros(b.shape, bool)
    below = np.zeros(b.shape, bool)
    up, down = top.copy(), low.copy()
    for _ in range(reach):
        up = np.roll(up, 1, axis=0)
        up[0] = False
        down = np.roll(down, -1, axis=0)
        down[-1] = False
        above |= up
        below |= down
    gap = empty & above & below & (a != OUT2)   # black: inside of a flap
    return ndi.binary_opening(gap, np.ones((1, 2), bool))


def turns_to_upright(a, legs):
    """Quarter turns (np.rot90) that put the head above the legs."""
    skin = np.isin(a, (SK1, YP)) & ~legs
    if skin.sum() < 20 or legs.sum() < 40:
        return 0
    sy, sx = (v.mean() for v in np.nonzero(skin))
    ly, lx = (v.mean() for v in np.nonzero(legs))
    dy, dx = sy - ly, sx - lx
    if abs(dx) < 1.3 * -dy:
        return 0
    if abs(dy) >= abs(dx):
        return 2 if dy > 0 else 0
    return 1 if dx > 0 else 3


def hidden_leg(a, out, legs, boots, skirt, arm, hem, covered):
    """Complete a standing leg that the front flap covered in the source.

    A straight leg is laid from the hem to each boot, behind what is already
    drawn: width and shading follow the visible leg.
    """
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w]
    hx = np.nonzero(skirt & (yy >= hem - 2))[1]
    if not len(hx):
        return out, legs
    # Skin the old recolour painted over the flap is not a leg.
    flap = np.isin(a, BLUES + (Y1, Y3)) & (yy > hem) & ~arm & ~legs
    out = out.copy()
    out[flap & np.isin(out, (SK1, SK2, H1, H2, OUT1, OUT2))] = 0
    widths = []
    for y in range(hem + 1, min(hem + 9, h)):
        xs = np.nonzero(legs[y])[0]
        if len(xs):
            runs = np.split(xs, np.nonzero(np.diff(xs) > 1)[0] + 1)
            widths.append(max(len(q) for q in runs))
    top_w = float(np.clip(np.median(widths) if widths else 11, 9, 14))
    lab, n = ndi.label(boots, S8)
    if not covered:
        return out, legs
    feet = []
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 30:
            continue
        y0 = int(np.nonzero(m)[0].min())
        xs = np.nonzero(m[y0:y0 + 4])[1]
        feet.append((y0, float(xs.min()), float(xs.max())))
    for y0, x0, x1 in feet:
        drop = y0 - hem
        if drop < 10:
            continue
        foot = (x0 + x1) / 2
        others = [(p + q) / 2 for _, p, q in feet if (p, q) != (x0, x1)]
        lo, hi = float(hx.min()), float(hx.max())
        right = foot > (np.mean(others) if others else (lo + hi) / 2)
        hip = hi - top_w / 2 - 1 if right else lo + top_w / 2 + 1
        if abs(foot - hip) > 0.6 * drop:
            continue
        f = np.clip((yy - hem) / drop, 0, 1)
        mid = hip + (foot - hip) * f
        half = (top_w * (1 - f) + (x1 - x0 + 2) * f) / 2
        rel = (xx - mid) / np.maximum(half, 1)
        zone = (yy > hem) & (yy <= y0 + 1) & (np.abs(rel) <= 1) & (a > 0)
        need = zone & (out == 0) & ~arm
        if zone.sum() == 0 or need.sum() < 0.12 * zone.sum():
            continue
        tone = np.select([np.abs(rel) > 0.86, rel < -0.5, rel < -0.15,
                          rel < 0.12, rel < 0.5],
                         [OUT1, H1, SK2, SK1, SK2], H1)
        out[need] = tone[need]
        legs = legs | need
    return out, legs


def dress(a, b, legs, torso_fixed, plaid, covered=False):
    """Legs from the source cel, short skirt, shorts; flaps removed."""
    if legs.sum() < 40:
        return b
    h, w = b.shape
    yy, xx = np.mgrid[0:h, 0:w]
    out = b.copy()
    py, px = np.nonzero(plaid)
    leg_top = int(np.percentile(np.nonzero(legs)[0], 2))
    skin = np.isin(a, (SK1, SK2, YP)) & ~legs
    lab, n = ndi.label(skin, S8)
    for i in range(1, n + 1):
        if (lab == i).sum() < 10:
            skin &= lab != i
    arm = ndi.binary_dilation(skin, S8)
    if torso_fixed:
        waist = int(py.max()) + 2
        low = px[py >= py.max() - 6]
        mid = float(low.mean())
        half = min(max((low.max() - low.min()) / 2, 8), 12)
        hem = max(waist + 8, leg_top + 6)
        near = ndi.binary_dilation(legs, S8, iterations=3) \
            | (np.abs(xx - mid) <= half)
        skirt = (yy >= waist) & (yy <= hem) & near \
            & (np.abs(xx - mid) <= half + 0.45 * (yy - waist)) & ~arm
        skirt &= ~(np.isin(b, (W1, W2, W3)) & (yy < waist + 3))
    elif len(py):
        # Measure the skirt itself, not plaid specks on the chest: the widest
        # rows of the plaid mark it.
        rows = np.bincount(py, minlength=h)
        wide = np.nonzero(rows >= 0.45 * rows.max())[0]
        runs = np.split(wide, np.nonzero(np.diff(wide) > 2)[0] + 1)
        run = max(runs, key=lambda q: rows[q].sum())
        waist, end = int(run[0]), int(run[-1])
        hem = waist + int(round((end - waist) * SKIRT_KEEP))
        skirt = plaid & (yy <= hem)
        # Flying flaps left the skirt as a flat board: no wider than the hips.
        cols = np.nonzero(legs[hem:hem + 10])[1]
        if len(cols):
            board = plaid & ((xx < cols.min() - 5) | (xx > cols.max() + 5))
            grown = ndi.binary_dilation(board, S8) & np.isin(b, (OUT1, OUT2)) \
                & ((xx < cols.min() - 5) | (xx > cols.max() + 5))
            out[(board | grown) & ~arm] = 0
            skirt &= ~board
    else:
        waist, hem, skirt = leg_top, leg_top, np.zeros(b.shape, bool)

    boots = np.isin(a, (W1, W2, W3)) & (yy > leg_top + 8)
    lab, n = ndi.label(boots, S4)
    for i in range(1, n + 1):
        if (lab == i).sum() < 12:
            boots &= lab != i
    keep = ndi.binary_dilation(legs | boots, S4) | arm
    lower = yy > (hem if torso_fixed or len(py) else leg_top)
    cloth = np.isin(b, (OUT1, OUT2, H1, H2, Y1, Y3, YP, NAV, RED, W2))
    out[lower & cloth & ~keep] = 0
    if len(py) and not torso_fixed:
        out[plaid & (yy > hem) & ~arm] = 0
    # Brown piping of the old flaps beside the skirt and the boots.
    piping = np.isin(b, (OUT1, OUT2, H1, H2, SK2, Y1, Y3)) & ~legs & ~skirt & ~arm
    out[piping & (yy > waist + 1) & (yy <= hem)] = 0
    out[piping & lower & np.isin(a, (H1, SK2))] = 0
    paint = legs & ~skirt & ~arm
    out[paint] = leg_colors(a)[paint]

    if skirt.any():
        col = np.full(b.shape, RED, np.uint8)
        col[xx % 5 == 0] = NAV
        col[((yy + xx // 5) % 6 == 0) & (xx % 5 != 0)] = W2
        col[yy <= waist + 1] = NAV
        if torso_fixed:
            out[skirt] = col[skirt]
        rim = skirt & ~ndi.binary_erosion(skirt, S4, border_value=1)
        side = rim & ndi.binary_dilation((out == 0), S4)
        out[side] = OUT2
        bottom = skirt & ~np.roll(skirt, -1, axis=0) & (yy > waist + 3)
        out[bottom] = OUT2
        out, legs, _ = bridge_thigh(out, legs, skirt, arm)
        out, legs = hidden_leg(a, out, legs, boots, skirt, arm, hem,
                               covered)
        # Shorts: the first rows of leg (and the gap between the legs).
        under = np.zeros(b.shape, bool)
        for _ in range(SHORTS):
            under |= np.roll(skirt | under, 1, axis=0)
        under &= ~skirt & ~arm & (yy > waist + 3)
        left = np.maximum.accumulate(legs, axis=1)
        right = np.maximum.accumulate(legs[:, ::-1], axis=1)[:, ::-1]
        shorts = under & (legs | (left & right & (yy <= hem + 2)))
        out[shorts] = NAV
        dark = shorts & (np.isin(a, (OUT1, H2, OUT2)) | ~legs)
        out[dark] = OUT2
    gap = column_gaps(a, b, out, legs, boots)
    if gap.any():
        edge = gap & ndi.binary_dilation((out == 0) & ~gap, S4)
        out[gap] = H1
        out[edge] = OUT1
    lab, n = ndi.label(out > 0, S8)
    for i in range(1, n + 1):
        m = lab == i
        limit = 14 if boots[m].any() else 70
        if m.sum() <= limit and (yy[m] > waist).all():
            out[m] = 0
    return out


def puff_jacket(b, legs):
    yy = np.mgrid[0:b.shape[0], 0:b.shape[1]][0]
    if legs.sum() < 40:
        return b
    hip = np.percentile(np.nonzero(legs)[0], 3)
    cloth = np.isin(b, (Y1, YP, Y3, W1, W2)) & (yy < hip) & ~legs
    lab, n = ndi.label(cloth, S4)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 40 or not np.isin(b[m], (Y1, Y3)).any():
            cloth &= ~m
    edge = np.isin(b, (OUT1, OUT2)) & ndi.binary_dilation(cloth, S4) \
        & ndi.binary_dilation(b == 0, S4)
    _, (iy, ix) = ndi.distance_transform_edt(~cloth, return_indices=True) \
        if cloth.any() else (None, (None, None))
    if iy is None or not edge.any():
        return b
    out = b.copy()
    out[edge] = b[iy[edge], ix[edge]]
    out[ndi.binary_dilation(edge, S4) & (b == 0)] = OUT2
    return out


def repair(a, b, covered=False):
    """Return (cel, torso rebuilt, quarter turns used, outfit applied)."""
    _, brown = classify_brown(a)
    k = turns_to_upright(a, brown)
    a, b = np.rot90(a, k), np.rot90(b, k)
    legs = leg_mask(a, b)
    ok = upright(a, legs)
    if ok:
        out, fixed = fix_torso(a, b, legs)
        legs = legs | dark_leg(a, legs)
        out = reconnect(out, dress(a, out, legs, fixed, plaid_mask(b),
                                   covered))
    else:
        out, fixed = b.copy(), False
    out = puff_jacket(puff_jacket(out, legs), legs)
    return np.rot90(out, -k), fixed, k, ok


def close_pinholes(a, out, limit=36):
    """Fill small enclosed see-through spots that were solid in the source.

    Larger ones are real gaps (between the legs, inside a bent arm).
    """
    hole = ndi.binary_fill_holes(out > 0) & (out == 0)
    lab, n = ndi.label(hole, S4)
    out = out.copy()
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() <= limit and (a[m] > 0).mean() > 0.6:
            out[m] = OUT1
    return out


def rebuild_named(name, a, b):
    return rebuild(a, b, POSES[name], bun_box=BUN_BOX.get(name),
                   cut_box=CUT_BOX.get(name), wipe=WIPE.get(name, ()),
                   limbs=LIMBS.get(name, ()), back=name in BACK)


def graft(name, out, source):
    """Upper body of a neighbouring cel, behind the skirt of this one."""
    donor, dx, dy, last = GRAFT[name]
    sp = next(s for s in source if f"{s.group}_{s.number}" == donor)
    a = np.frombuffer(bytes(sp.pix), np.uint8).reshape(sp.h, sp.w)
    b = np.array(Image.open(os.path.join(SRC, "indexed", donor + ".png")))
    top = rebuild_named(donor, a, b)
    nx, ny, bx, by = POSES[name][:4]
    yy, xx = np.mgrid[0:out.shape[0], 0:out.shape[1]]
    out = out.copy()
    out[(xx - bx) * (nx - bx) + (yy - by) * (ny - by) > 0] = 0
    for y, x in zip(*np.nonzero(top[:last + 1])):
        if 0 <= y + dy < out.shape[0] and 0 <= x + dx < out.shape[1] \
                and out[y + dy, x + dx] == 0:
            out[y + dy, x + dx] = top[y, x]
    return out


def leg_is_covered(m):
    """Standing cels whose straight leg is behind the dress' front panel.

    Everywhere else the leg is bent and already whole; completing it would
    draw a second leg behind the knee.
    """
    last = {180: 19, 181: 13, 190: 17, 191: 11}
    return m["number"] <= last.get(m["group"], -1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--groups", default="0,20,200,240,1000")
    ap.add_argument("--all", action="store_true")
    args = ap.parse_args()
    groups = {int(g) for g in args.groups.split(",")}
    for sub in ("indexed", "rgba"):
        os.makedirs(os.path.join(OUT, sub), exist_ok=True)
    source = Sff(CHUN).sprites
    meta = json.load(open(os.path.join(SRC, "meta.json")))
    total, manual, torso, skipped, turned = 0, 0, [], [], []
    for m, sp in zip(meta, source):
        if m["colors"] != "act" or not (args.all or m["group"] in groups):
            continue
        img = Image.open(os.path.join(SRC, "indexed", m["file"]))
        b = np.array(img)
        if (sp.group, sp.number, sp.h, sp.w) != (
                m["group"], m["number"], *b.shape):
            raise SystemExit(f"quadro fora de ordem: {m['file']}")
        a = np.frombuffer(bytes(sp.pix), np.uint8).reshape(b.shape)
        name = m["file"][:-4]
        if name in POSES:
            out = rebuild_named(name, a, b)
            if name in GRAFT:
                out = graft(name, out, source)
            fixed, k, ok = False, 0, True
            manual += 1
        else:
            out, fixed, k, ok = repair(a, b, leg_is_covered(m))
        out = close_pinholes(a, out)
        if k:
            turned.append(m["file"][:-4])
        if not ok:
            skipped.append(m["file"][:-4])
        if fixed:
            torso.append(m["file"][:-4])
        res = Image.fromarray(np.ascontiguousarray(out).astype(np.uint8), "P")
        res.putpalette(img.getpalette())
        res.save(os.path.join(OUT, "indexed", m["file"]), transparency=0)
        rgba = np.array(res.convert("RGBA"))
        rgba[..., 3] = np.where(out > 0, 255, 0)
        Image.fromarray(rgba, "RGBA").save(
            os.path.join(OUT, "rgba", m["file"]))
        total += 1
    print(f"{total} quadros -> {OUT}; tronco refeito em {len(torso)}: "
          f"{' '.join(torso)}")
    print(f"reconstruidos pela pose marcada: {manual}")
    print(f"girados para editar: {len(turned)}")
    print(f"saia intacta em {len(skipped)}: "
          f"{' '.join(skipped)}")


if __name__ == "__main__":
    main()
