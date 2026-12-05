#!/usr/bin/env python3
"""Redesign the extracted Chun-Li sprites as Lin Fei (Li-Fen look).

Input:  assets/lin-fei-prototype/chunli/  (indexed PNGs from
        tools/extract_chunli_sprites.py, colours in the 241..255 bank)
Output: assets/lin-fei-prototype/linfei/       indexed PNGs (same names)
        assets/lin-fei-prototype/linfei_rgba/  RGBA PNGs
        assets/lin-fei-prototype/linfei_sheet.png
        assets/lin-fei-prototype/linfei01.act  palette for the SNES build

The redesign keeps the 15-colour bank (SNES sprite palette) and works per
frame with a region classifier on the indexed art:

  * tights (brown, shared with the hair ramp)  -> bare legs (skin ramp)
  * hair                                        -> near-black
  * upper qipao + puff sleeves                  -> yellow track jacket with
                                                   white front panel
  * forearms between sleeve and wrist           -> yellow sleeves
  * lower qipao flaps                           -> short red/navy plaid skirt
                                                   (long flaps are cut away)
  * white boots                                 -> white leg warmers, foot
                                                   becomes a yellow/blue sneaker
  * bun covers                                  -> blue headphones
  * bun ribbons                                 -> removed

Usage:
    python3 tools/linfei_redesign.py [--src DIR] [--out DIR] [--only a,b,..]
"""
import argparse
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_DIR = os.path.join(ROOT, "assets", "lin-fei-prototype")

S4 = ndi.generate_binary_structure(2, 1)
S8 = ndi.generate_binary_structure(2, 2)

OUT1, OUT2 = 241, 242          # dark outline, black
W3, W2, W1 = 243, 244, 245     # white ramp (dark -> light)
Y1, YP, Y3 = 246, 247, 248     # yellow, pale highlight (also skin hi), dark
SK1, SK2 = 249, 250            # skin light, skin mid
H1, H2 = 251, 252              # hair light (also deep skin), hair dark
RED, BLU, NAV = 253, 254, 255  # skirt red, royal blue, navy

WHITES = (W3, W2, W1)
GOLDS = (Y1, YP, Y3)
BLUES = (RED, BLU, NAV)        # original qipao ramp lives here

# New palette for indices 241..255.
PALETTE = {
    OUT1: (48, 16, 24),
    OUT2: (8, 8, 16),
    W3: (112, 116, 136),
    W2: (188, 192, 204),
    W1: (248, 248, 244),
    Y1: (240, 192, 40),
    YP: (252, 232, 168),
    Y3: (176, 120, 16),
    SK1: (248, 204, 168),
    SK2: (212, 140, 104),
    H1: (100, 58, 54),
    H2: (44, 30, 36),
    RED: (200, 40, 56),
    BLU: (40, 72, 216),
    NAV: (32, 36, 96),
}

# Groups that are effects / portraits / UI: palette swap only.
FX_GROUPS = {1010, 1050, 3005, 3315}
FX_FROM = 7000

# Region codes
BG, HAIR, LEG, JACKET, SKIRT, CUT, BOOT, ARM, HEADW, KEEP = range(10)


def ring(mask, st=S4):
    return ndi.binary_dilation(mask, st) & ~mask


def classify_brown(a):
    """Find the tights (legs) inside the shared brown ramp.

    The dark browns (H1/H2) double as hair and as deep shading everywhere,
    so only big blobs (the tights) are legs; small blobs stay as they are.
    Returns (hair_like, legs): hair_like is every non-leg dark-brown pixel.
    """
    brown = np.isin(a, (H1, H2))
    lab, n = ndi.label(brown, S4)
    legs = np.zeros(a.shape, bool)
    small = []
    for i in range(1, n + 1):
        m = lab == i
        size = int(m.sum())
        r = ring(m, S8)
        skin_adj = int((r & np.isin(a, (SK1, YP))).sum())
        mid_adj = int((r & (a == SK2)).sum())
        if size >= 40 or (size >= 12 and skin_adj == 0 and mid_adj >= 5):
            legs |= m
        else:
            small.append(m)
    if not legs.any():
        return brown, legs
    # Leg highlights: SK2 blobs touching the tights and not the light skin.
    for _ in range(2):
        mid = (a == SK2) & ~legs
        lab, n = ndi.label(mid, S4)
        for i in range(1, n + 1):
            m = lab == i
            r = ring(m, S8)
            if (r & legs).any() and not (r & np.isin(a, (SK1, YP))).any():
                legs |= m
        # Small brown blobs now enclosed by leg pixels.
        rest = []
        for m in small:
            r = ring(m, S8)
            inside = (r & (legs | np.isin(a, (OUT1, 0)))).sum()
            if (r & legs).any() and inside >= 0.8 * r.sum():
                legs |= m
            else:
                rest.append(m)
        small = rest
    return brown & ~legs, legs


def body_axis(upper, legs, shape):
    ys, xs = np.nonzero(legs)
    if len(ys) < 20:
        return None
    L = np.array([ys.mean(), xs.mean()])
    hy, hx = np.nonzero(upper)
    if len(hy):
        H = np.array([hy.mean(), hx.mean()])
    else:
        H = np.array([0.0, shape[1] / 2.0])
    v = H - L
    norm = float(np.hypot(*v))
    if norm < 8:
        return None
    return L, v / norm, norm


def redesign(a):
    """Return a new indexed array for one body frame."""
    a = a.copy()
    h, w = a.shape
    region = np.zeros(a.shape, np.uint8)
    region[a > 0] = KEEP

    hair, legs = classify_brown(a)
    region[hair] = HAIR
    region[legs] = LEG

    yy, xx = np.mgrid[0:h, 0:w]
    axis = body_axis(np.isin(a, (SK1, YP)) | hair, legs, a.shape)
    blue = np.isin(a, BLUES)
    white = np.isin(a, WHITES)

    t = s = None
    t_hip = 0.0
    hip_r = 0.0
    if axis is not None:
        L, u, span = axis
        t = ((yy - L[0]) * u[0] + (xx - L[1]) * u[1])  # px along leg->head
        s = ((yy - L[0]) * -u[1] + (xx - L[1]) * u[0])  # lateral px
        lt = t[legs]
        t_hip = float(np.percentile(lt, 97))
        leg_len = max(t_hip - float(np.percentile(lt, 2)), 20.0)
        hip_r = 0.34 * leg_len
        # Hip point: on the axis at hip height.
        hy = L[0] + u[0] * t_hip
        hx = L[1] + u[1] * t_hip
        hip_dist = np.hypot(yy - hy, xx - hx)
        # Cloth that is far out to the side must sit higher to count as
        # jacket (puff sleeves are high, flying qipao flaps are not).
        above = t > t_hip + 0.6 * np.maximum(np.abs(s) - 12, 0)
        upper_skin = np.isin(a, (SK1, YP)) & ~legs
        near_upper = ndi.distance_transform_edt(~upper_skin) <= 14 \
            if upper_skin.any() else np.zeros(a.shape, bool)
        core = (np.abs(s) <= 12) & (t > t_hip - 2)
        jacket = blue & above & (near_upper | core)
        lab, n = ndi.label(jacket, S4)
        # drop small detached jacket crumbs below the chest
        for i in range(1, n + 1):
            m = lab == i
            if m.sum() < 12 and t[m].mean() < t_hip + 8:
                jacket &= ~m
        skirt_zone = (t <= t_hip + 3) & (t >= t_hip - hip_r) & (hip_dist <= hip_r + 10)
        skirt_old = blue & ~jacket
        keep_skirt = skirt_old & skirt_zone
        # Skirt also covers the top of the thighs.
        thigh = legs & skirt_zone & (hip_dist <= hip_r + 4)
        region[jacket] = JACKET
        region[skirt_old & ~keep_skirt] = CUT
        region[keep_skirt | thigh] = SKIRT
    else:
        jacket = blue.copy()
        region[jacket] = JACKET

    # Gold trim follows the nearest cloth region.
    gold = np.isin(a, (Y1, Y3)) & (region == KEEP)
    cloth = np.isin(region, (JACKET, SKIRT, CUT))
    if gold.any() and cloth.any():
        d, (iy, ix) = ndi.distance_transform_edt(~cloth, return_indices=True)
        near = region[iy, ix]
        g = gold & (d <= 3)
        for code in (JACKET, SKIRT, CUT):
            region[g & (near == code)] = code
    # Outline pixels inside the cut cloth go too.
    if (region == CUT).any():
        oc = np.isin(a, (OUT1, OUT2)) & (region == KEEP)
        cut_d = ndi.distance_transform_edt(region != CUT)
        keep_d = ndi.distance_transform_edt(~np.isin(region, (JACKET, SKIRT, LEG, HAIR, BOOT)) | (region == CUT))
        region[oc & (cut_d <= 1) & (keep_d > 1.5)] = CUT

    # Boots: white components touching the legs.
    wl, wn = ndi.label(white, S4)
    boot = np.zeros(a.shape, bool)
    headw = np.zeros(a.shape, bool)
    hair_d = ndi.distance_transform_edt(~hair) if hair.any() else np.full(a.shape, 99.0)
    for i in range(1, wn + 1):
        m = wl == i
        r = ring(m, S8)
        touch_leg = (r & legs).sum()
        high = t is None or t[m].mean() > t_hip + 14
        if touch_leg >= 2 and not high:
            boot |= m
        elif high and hair_d[m].min() <= 3 and m.sum() < 120:
            headw |= m
    region[boot] = BOOT
    region[headw] = HEADW

    # Forearms: skin blobs next to the sleeve (through the outline) that do
    # not touch the hair (face/neck do).
    skin = np.isin(a, (SK1, SK2, YP)) & (region == KEEP)
    sl, sn = ndi.label(skin, S4)
    near_jacket = ndi.binary_dilation(jacket, S8, iterations=2)
    # Bracelet: black outline pixels next to the white spikes.
    spikes = white & ~boot
    bracelet = (a == OUT2) & ndi.binary_dilation(spikes, S8, iterations=2)
    comps = []
    for i in range(1, sn + 1):
        m = sl == i
        if m.sum() >= 10:
            comps.append(m)
    # Face: the high skin blob closest to the body axis.
    # Face: the skin blob framed by dark hair, the 241 face outline and
    # the bun covers.
    face = None
    if comps:
        dark_hair = hair & (a == H2)
        scores = []
        for k, m in enumerate(comps):
            d2 = ndi.binary_dilation(m, S8, iterations=2)
            d4 = ndi.binary_dilation(d2, S8, iterations=2)
            sc = (d2 & dark_hair).sum() + 2 * (ring(m, S8) & (a == OUT1)).sum() \
                + (d4 & headw).sum()
            scores.append((sc, k))
        face = max(scores)[1]
    arm = np.zeros(a.shape, bool)
    for k, m in enumerate(comps):
        if k == face:
            continue
        r = ring(m, S8)
        if (m & near_jacket).sum() >= 3 \
                and (ndi.binary_dilation(m, S8, iterations=3) & bracelet).sum() >= 2 \
                and m.sum() < 260 and (r & legs).sum() <= 2:
            arm |= m
    region[arm] = ARM

    out = a.copy()

    # Legs: tights -> skin.
    lm = region == LEG
    out[lm & (a == SK2)] = SK1
    out[lm & (a == H1)] = SK2
    out[lm & (a == H2)] = H1

    # Jacket (Li-Fen track jacket).  First erase Chun-Li's qipao details:
    # gold embroidery/trim and the inner contour lines become plain cloth.
    jm = region == JACKET
    src = a.copy()
    if jm.any():
        cloth_px = jm & np.isin(a, BLUES)
        k8 = np.ones((3, 3), int)
        k8[1, 1] = 0
        n_j = ndi.convolve(jm.astype(int), k8, mode="constant")
        bg_near = ndi.binary_dilation(a == 0, S8)
        inner = np.isin(a, (OUT1, OUT2)) & (region == KEEP) & (n_j >= 6) & ~bg_near
        jm = jm | inner
        region[inner] = JACKET
        src[inner] = NAV
        emb = jm & ~cloth_px & ~inner
        if cloth_px.any() and emb.any():
            _, (iy, ix) = ndi.distance_transform_edt(~cloth_px, return_indices=True)
            src[emb] = a[iy[emb], ix[emb]]
    shade = np.select([src == RED, src == BLU, src == NAV], [0, 1, 2], 1)
    yel = np.array([Y1, Y1, Y3], np.uint8)[shade]
    wht = np.array([W1, W2, W3], np.uint8)[shade]
    out[jm] = yel[jm]
    if t is not None and jm.any():
        t_top = float(np.percentile(t[jm], 95))
        tl = max(t_top - t_hip, 8.0)
        t_chest = t_hip + 0.62 * tl
        torso = jm & (np.abs(s) <= 12)
        # white body below the chest line
        body = torso & (t < t_chest)
        out[body] = wht[body]
        # white chest band running across the sleeves (two stripes there)
        band1 = jm & (t >= t_chest) & (t < t_chest + 1.5)
        band2 = jm & ~torso & (t >= t_chest + 3) & (t < t_chest + 4.2)
        out[band1 | band2] = wht[band1 | band2]
        # ribbed white hem
        hem = torso & (t < t_hip + 3.5)
        rib_dark = (np.floor(s) % 2 == 0)
        out[hem & rib_dark] = W2
        out[hem & ~rib_dark] = W1
        out[hem & (shade == 2)] = W3
        # zipper: grey on the white body, white on the yellow collar
        zl = torso & (np.abs(s) < 0.6)
        out[zl & body] = W3
        out[zl & ~body & (t < t_top + 2)] = W1
        # Pochete: blue cross-body bag on the chest, strap from the back
        # shoulder.  Front of the body is the negative-s side.
        tb = t_hip + 0.60 * tl
        sb = -3.0
        dt = tb - t                      # down from bag centre
        ds = s - sb
        bag = (np.abs(dt) <= 2.6) & (np.abs(ds) <= 4.6) & torso
        if bag.sum() >= 12:
            edge = bag & ((np.abs(dt) > 1.6) | (np.abs(ds) > 3.6))
            out[bag] = BLU
            out[edge] = NAV
            # 5x3 pixel ghost in white
            ghost = ["#####", "#.#.#", ".###."]
            gy = np.round(dt + 1).astype(int)          # 0..2 top->bottom
            gx = np.round(-ds + 2).astype(int)         # 0..4
            for r, row in enumerate(ghost):
                for c, ch in enumerate(row):
                    if ch == "#":
                        out[bag & ~edge & (gy == r) & (gx == c)] = W1
            # strap: back shoulder -> top corner of the bag
            p0 = np.array([t_top - 2, 9.0])
            p1 = np.array([tb + 2.6, sb + 3.5])
            v = p1 - p0
            ln = float(np.hypot(*v))
            if ln > 1:
                v = v / ln
                rel_t, rel_s = t - p0[0], s - p0[1]
                along = rel_t * v[0] + rel_s * v[1]
                perp = np.abs(rel_t * -v[1] + rel_s * v[0])
                strap = jm & ~bag & (perp < 0.75) & (along >= 0) & (along <= ln)
                out[strap] = BLU

    # Forearms -> yellow sleeves.
    am = region == ARM
    out[am & (a == SK1)] = Y1
    out[am & (a == YP)] = YP
    out[am & (a == SK2)] = Y3

    # Skirt: red/navy plaid, navy waistband and hem.
    km = region == SKIRT
    if km.any():
        jd = ndi.distance_transform_edt(~jm) if jm.any() else np.full(a.shape, 9.0)
        dark = np.isin(a, (NAV, H1, H2, OUT1, OUT2))
        col = np.full(a.shape, RED, np.uint8)
        col[(xx % 5 == 0)] = NAV
        col[((yy + xx // 5) % 6 == 0) & (xx % 5 != 0)] = W2
        col[dark] = NAV
        col[jd <= 2] = NAV
        # hem: skirt pixel next to a non-skirt leg/background pixel below
        hem = km & ndi.binary_dilation(~km & (lm | (a == 0)), S4) & (t is not None and (t < t_hip - 2))
        col[hem] = OUT2
        out[km] = col[km]

    # Boots -> slouchy ribbed leg warmers + chunky sneakers.
    bm = region == BOOT
    if bm.any():
        bl_, bn = ndi.label(bm, S8)
        for i in range(1, bn + 1):
            m = bl_ == i
            seed = ndi.binary_dilation(legs, S8) & m
            if not seed.any() or m.sum() < 20:
                continue
            sy, sx = np.nonzero(seed)
            my, mx = np.nonzero(m)
            c0 = np.array([sy.mean(), sx.mean()])
            v = np.array([my.mean(), mx.mean()]) - c0
            if np.hypot(*v) < 2:
                v = -np.asarray(u) if t is not None else np.array([1.0, 0.0])
            v = v / np.hypot(*v)
            q = (yy - c0[0]) * v[0] + (xx - c0[1]) * v[1]     # down the leg
            lat = (yy - c0[0]) * -v[1] + (xx - c0[1]) * v[0]  # across it
            qm = q[m]
            qmax, qmin = float(qm.max()), float(qm.min())
            if qmax - qmin < 9:
                continue
            sole = m & (q >= qmax - 2.2)
            shoe = m & (q >= qmax - 7.5) & ~sole
            warm = m & ~shoe & ~sole
            # sneaker: blue chunky sole, white/grey upper, yellow collar+toe
            out[sole] = BLU
            out[sole & (q >= qmax - 0.6)] = NAV
            out[shoe & (a == W1)] = W1
            out[shoe & (a == W2)] = W2
            out[shoe & (a == W3)] = W3
            collar = shoe & (q < qmax - 6.2)
            out[collar] = np.where(a[collar] == W3, Y3, Y1)
            lm_ = lat[shoe] if shoe.any() else np.array([0.0])
            toe = shoe & (lat >= np.percentile(lm_, 80)) & (q >= qmax - 3.6)
            out[toe & (a != W3)] = Y1
            # leg warmer: vertical ribs, scrunch folds, yellow side stripe
            if warm.any():
                lw = lat[warm]
                lo, hi = np.percentile(lw, 3), np.percentile(lw, 97)
                width = max(hi - lo, 1.0)
                rib = warm & (np.floor(lat) % 3 == 0) & (a == W1)
                out[rib] = W2
                fold = warm & (np.abs(((q - qmin) % 6) - 3) < 0.55) & (a != W3)
                out[fold] = W2
                fr = (lat - lo) / width
                stripe = warm & (fr >= 0.70) & (fr <= 0.88)
                out[stripe] = np.where(a[stripe] == W3, Y3, Y1)

    # Bun covers -> blue headphones.
    hw0 = region == HEADW
    hw = hw0 & (hair_d <= 4)
    out[hw & (a == W1)] = BLU
    out[hw & (a == W2)] = BLU
    out[hw & (a == W3)] = NAV

    # Ribbons: white streamers near the head (not bun covers, not boots).
    rib = hw0 & ~hw
    if t is not None:
        cand = white & (region == KEEP)
        cl, cn = ndi.label(cand, S4)
        for i in range(1, cn + 1):
            m = cl == i
            if t[m].mean() > t_hip + 14 and hair_d[m].min() <= 12 \
                    and not (m & near_jacket).sum() > m.sum() // 2:
                rib |= m
    cut = (region == CUT) | rib

    # Spiked bracelets -> knit cuffs: drop the spikes, lighten the band.
    if True:
        wl2, wn2 = ndi.label(white & np.isin(region, (KEEP, HEADW)), S8)
        skin_d = ndi.distance_transform_edt(~(np.isin(a, (SK1, SK2, YP)) & ~legs))
        spike = np.zeros(a.shape, bool)
        for i in range(1, wn2 + 1):
            m = wl2 == i
            r = ring(m, S8)
            if m.sum() <= 10 and skin_d[m].min() <= 4 \
                    and (r & (a == OUT2)).sum() >= 2 and (r & (a == 0)).any():
                spike |= m
        if spike.any():
            near_sp = ndi.binary_dilation(spike, S8, iterations=2)
            band = (a == OUT2) & near_sp & ~cut
            edge = ndi.binary_dilation(a == 0, S8)
            out[band & ~edge] = Y3
            cut |= spike

    # Grow the cut over the dark edges/shading of removed cloth.
    if cut.any():
        k8 = np.ones((3, 3), int)
        k8[1, 1] = 0
        darkish = np.isin(a, (OUT1, OUT2, H1, H2, Y3, NAV)) \
            & np.isin(region, (KEEP, HAIR, LEG))
        for _ in range(8):
            void = cut | (a == 0)
            nv = ndi.convolve(void.astype(int), k8, mode="constant")
            grow = darkish & ~cut & (nv >= 5) & ndi.binary_dilation(cut, S8)
            if not grow.any():
                break
            cut |= grow
    if cut.any():
        out = carve(out, cut)
        # Drop crumbs the carving split off the body.
        ol, on = ndi.label(out > 0, S8)
        al, _ = ndi.label(a > 0, S8)
        sizes = ndi.sum(np.ones(a.shape), ol, range(1, on + 1))
        orig_sizes = np.bincount(al.ravel())
        for i, sz in enumerate(sizes, 1):
            if sz <= 10:
                m = ol == i
                if orig_sizes[al[m][0]] > sz + 10:
                    out[m] = 0
    out = skirt_extend(out)
    return out


SKIRT_PARAMS = dict(depth_k=0.58, dmin=10, dmax=17, flare=0.25, reach=6)


def skirt_extend(out, P=None):
    """Grow the plaid remnant into a full schoolgirl miniskirt.

    The conversion cut Chun-Li's qipao flaps so short that the skirt read as
    a sash: crotch and the outer upper thighs stayed bare.  The skirt is
    anchored on the red plaid (royal blue alone is the bag strap or hair
    ribbon), its hip width is the plaid band widened through the legs on
    each side (median over the hip rows), and it hangs a pleated A-line to
    mid-thigh.  Each row hugs the body with one pixel of drape, so the
    fabric never floats over empty space, and it is never painted over the
    jacket/arm colours in front of the body.
    """
    P = P or SKIRT_PARAMS
    h, w = out.shape
    yy, xx = np.mgrid[0:h, 0:w]
    # the skirt is the red plaid plus the navy touching it; royal blue alone
    # is the bag strap / hair ribbon and must not anchor a skirt
    plaid = np.isin(out, (RED, NAV, W2))
    lab, _ = ndi.label(plaid, ndi.generate_binary_structure(2, 2))
    ids = np.unique(lab[out == RED])
    skirt = np.isin(lab, ids[ids > 0]) & np.isin(out, (RED, NAV))
    if skirt.sum() < 12:
        return out
    rows = np.nonzero(skirt.any(axis=1))[0]
    if not len(rows):
        return out
    widths = {y: int(skirt[y].sum()) for y in range(rows.min(), rows.max() + 1)}
    wide = max(widths.values())
    if wide < 6:
        return out
    # waist: first row whose skirt band is at least half the widest row
    band = [y for y, v in widths.items() if v >= max(6, wide // 2)]
    ywaist = min(band)
    ytop = max(rows.min(), ywaist - 3)
    body = np.isin(out, (SK1, SK2, H1, H2, OUT1, OUT2, RED, BLU, NAV))
    cover = np.isin(out, (0, SK1, SK2, H1, H2, OUT1, OUT2, RED, BLU, NAV))
    # hip extents: skirt span of the first band rows, widened through the
    # contiguous legs/outline on each side (capped) -> whole hip width
    ls, rs = [], []
    for y in range(ywaist, min(ywaist + 6, h)):
        xs = np.nonzero(skirt[y])[0]
        if not len(xs):
            continue
        l, r = int(xs.min()), int(xs.max())
        k = 0
        while l - 1 >= 0 and body[y, l - 1] and k < P['reach']:
            l -= 1; k += 1
        k = 0
        while r + 1 < w and body[y, r + 1] and k < P['reach']:
            r += 1; k += 1
        ls.append(l); rs.append(r)
    # median over the hip rows: a hand or sleeve touching one row of the
    # waistband must not stretch the whole skirt sideways
    hl, hr = (int(np.median(ls)), int(np.median(rs))) if ls else (w, -1)
    if hr < 0:
        return out
    cx = (hl + hr) / 2.0
    half = max((hr - hl) / 2.0, 6.0)
    depth = int(np.clip(round(2 * half * P['depth_k']), P['dmin'], P['dmax']))
    yhem = ywaist + depth

    fill = np.zeros((h, w), bool)
    # side of the waist above the band: only bare skin next to the skirt
    for y in range(ytop, ywaist):
        for x in range(hl, hr + 1):
            if out[y, x] in (SK1, SK2, H1) and skirt[max(y - 1, 0):y + 4, max(x - 3, 0):x + 4].any():
                fill[y, x] = True
    solid = out > 0
    for y in range(ywaist, min(yhem + 1, h)):
        dy = y - ywaist
        fl = P['flare'] * dy
        x0, x1 = max(int(np.floor(hl - fl)), 0), min(int(np.ceil(hr + fl)), w - 1)
        bx = np.nonzero(solid[y, x0:x1 + 1])[0]
        if not len(bx):
            break                     # nothing under the skirt: hem here
        # fabric hugs the body: from the outermost body pixel in the span,
        # plus one pixel of drape past each side
        l, r = max(x0 + int(bx.min()) - 1, x0), min(x0 + int(bx.max()) + 1, x1)
        for x in range(l, r + 1):
            if not cover[y, x]:
                continue
            if y == yhem and (x - int(cx)) % 3 != 0:
                continue
            fill[y, x] = True
    # never leave a 1-px skin sliver inside the skirt, and drop 1-px-thin
    # spurs (a waistband row running along a sleeve or a flap)
    fill = ndi.binary_closing(fill, ndi.generate_binary_structure(2, 1)) & cover | fill
    fill = ndi.binary_opening(fill, np.ones((2, 2), bool))
    if not fill.any():
        return out

    new = out.copy()
    # same plaid as the converted remnant (no seam where they meet)
    cols = np.full((h, w), RED, np.uint8)
    cols[(xx % 5 == 0)] = NAV
    cols[((yy + xx // 5) % 6 == 0) & (xx % 5 != 0)] = W2
    cols[yy < ywaist + 2] = NAV                  # waistband
    new[fill] = cols[fill]
    # hem: navy shadow row + black outline at each column's lowest pixel
    for x in range(w):
        col = np.nonzero(fill[:, x] & (yy[:, x] >= ywaist))[0]
        if len(col):
            ym = col.max()
            new[ym, x] = OUT2
            if ym - 1 >= ywaist + 2 and fill[ym - 1, x]:
                new[ym - 1, x] = NAV
    # side outline against the background
    bgadj = ndi.binary_dilation(new == 0, ndi.generate_binary_structure(2, 1))
    new[fill & bgadj] = OUT2
    return new


def carve(out, cut):
    """Remove `cut` pixels; re-outline the new edge and fill enclosed holes."""
    out = out.copy()
    out[cut] = 0
    solid = out > 0
    # Drop outline pixels left floating (outline of removed cloth).
    zone = ndi.binary_dilation(cut, S8, iterations=2)
    k8 = np.ones((3, 3), int)
    k8[1, 1] = 0
    for _ in range(4):
        outline = np.isin(out, (OUT1, OUT2))
        color = (out > 0) & ~outline
        ncol = ndi.convolve(color.astype(int), k8, mode="constant")
        nsol = ndi.convolve((out > 0).astype(int), k8, mode="constant")
        stray = outline & zone & ((ncol <= 1) | (nsol <= 1))
        if not stray.any():
            break
        out[stray] = 0
    solid = out > 0
    # Enclosed holes: fill from the nearest solid pixel.
    holes = ndi.binary_fill_holes(solid) & ~solid
    if holes.any():
        _, (iy, ix) = ndi.distance_transform_edt(~solid, return_indices=True)
        out[holes] = out[iy[holes], ix[holes]]
        solid = out > 0
    # New 1px outline where colour meets the carved area.
    color = solid & ~np.isin(out, (OUT1, OUT2))
    edge = cut & (out == 0) & ndi.binary_dilation(color, S4)
    out[edge] = OUT2
    return out


def palette_list():
    pal = [(0, 0, 0)] * 256
    for k, v in PALETTE.items():
        pal[k] = v
    return pal


def write_act(path):
    data = bytearray()
    for k in range(256):
        idx = 255 - k
        data += bytes(PALETTE.get(idx, (0, 0, 0)))
    with open(path, "wb") as f:
        f.write(bytes(data))


def sheet_layout(items, width, pad=2):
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
    ap.add_argument("--src", default=os.path.join(DEFAULT_DIR, "chunli"))
    ap.add_argument("--out", default=DEFAULT_DIR)
    ap.add_argument("--only", default="")
    ap.add_argument("--no-sheet", action="store_true")
    args = ap.parse_args()

    meta = json.load(open(os.path.join(args.src, "meta.json")))
    only = {s for s in args.only.split(",") if s}
    d_idx = os.path.join(args.out, "linfei")
    d_rgba = os.path.join(args.out, "linfei_rgba")
    os.makedirs(d_idx, exist_ok=True)
    os.makedirs(d_rgba, exist_ok=True)

    flat = [c for rgb in palette_list() for c in rgb]
    sheet = []
    done = 0
    for e in meta:
        if e["empty"]:
            continue
        name = e["file"][:-4]
        if only and name not in only:
            continue
        src = Image.open(os.path.join(args.src, e["file"]))
        a = np.array(src)
        g = e["group"]
        body = g < FX_FROM and g not in FX_GROUPS
        in_bank = (a == 0) | (a >= OUT1)
        if body and in_bank.all():
            a = redesign(a)
        img = Image.fromarray(a.astype(np.uint8), "P")
        if body and in_bank.all():
            img.putpalette(flat)
        else:
            # effects: keep their own palette outside the bank, swap the bank
            p = src.getpalette()
            for k, v in PALETTE.items():
                p[k * 3:k * 3 + 3] = v
            img.putpalette(p)
        img.save(os.path.join(d_idx, e["file"]))
        rgba = img.convert("RGBA")
        rgba.putalpha(Image.fromarray(np.where(a > 0, 255, 0).astype(np.uint8)))
        rgba.save(os.path.join(d_rgba, e["file"]))
        sheet.append((name, rgba))
        done += 1

    with open(os.path.join(d_idx, "meta.json"), "w") as f:
        json.dump(meta, f, indent=0)
    write_act(os.path.join(args.out, "linfei01.act"))

    if not args.no_sheet and sheet and not only:
        width, height, placements = sheet_layout(sheet, 2048)
        s = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        for _n, img, x, y in placements:
            s.alpha_composite(img, (x, y))
        s.save(os.path.join(args.out, "linfei_sheet.png"))
    print(f"{done} sprites -> {args.out}")


if __name__ == "__main__":
    main()
