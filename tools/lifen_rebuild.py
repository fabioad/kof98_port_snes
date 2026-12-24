"""Rebuild Li-Fen's outfit on a source cel from three marked body points."""
import numpy as np
from scipy import ndimage as ndi

from linfei_redesign import (classify_brown, BLU, BLUES, H1, H2, NAV, OUT1,
                             OUT2, RED, S4, S8, SK1, SK2, W1, W2, W3, Y1, Y3,
                             YP)

WHITE = (W1, W2, W3)
DARK = (OUT1, OUT2, H1, H2)


def _drop_small(mask, size, struct=S8):
    lab, _ = ndi.label(mask, struct)
    n = np.bincount(lab.ravel())
    n[0] = 0
    return (n >= size)[lab]


def _touching(seed, mask):
    lab, _ = ndi.label(mask, S8)
    ids = np.unique(lab[seed & mask])
    return np.isin(lab, ids[ids > 0])


def _geodesic(seed, mask, limit=60):
    dist = np.full(mask.shape, 999)
    front = seed.copy()
    dist[seed] = 0
    for step in range(1, limit):
        nxt = ndi.binary_dilation(front, S8) & mask & (dist == 999)
        if not nxt.any():
            break
        dist[nxt] = step
        front = nxt
    return dist


def _bridge(a, out, ramp, jacket, legs, skin, boots):
    """Rejoin limbs that only the removed cloth was holding to the body."""
    body = a > 0
    brown = np.isin(a, (OUT1, H1, H2, SK2, SK1, YP))
    tried = np.zeros(a.shape, bool)
    for _ in range(8):
        # Opening first: a one-pixel thread does not count as joined.
        thick = ndi.binary_opening(out > 0, np.ones((3, 3), bool))
        lab, n = ndi.label(thick, S8)
        if n < 2:
            break
        count = np.bincount(lab.ravel())
        count[0] = 0
        main = lab == int(count.argmax())
        todo = [i for i in range(1, n + 1)
                if count[i] >= 25 and not (lab == i)[main].any()
                and not (tried & (lab == i)).any()]
        if not todo:
            break
        part = lab == max(todo, key=lambda i: count[i])
        tried |= part
        total = _geodesic(part, body) + _geodesic(main, body)
        if total.min() > 60:
            continue
        leg = (boots & part).sum() > 12 or legs[part].sum() > 40 \
            or np.isin(a[part], (SK1, YP)).sum() < 6
        path = total <= total.min()
        tube = ndi.binary_dilation(path, S4, iterations=5 if leg else 3) \
            & body & (out == 0)
        fill = np.where(brown, ramp, H1) if leg else np.where(brown, a, jacket)
        fill = np.where(a == OUT2, OUT1, fill)
        out[tube] = fill[tube]
        out[tube & ndi.binary_dilation(out == 0, S4)] = OUT1
    return out


def _limb(out, spec, room):
    """Shaded tapered leg segment, drawn only where nothing is there yet."""
    x0, y0, r0, x1, y1, r1 = map(float, spec[:6])
    yy, xx = np.mgrid[0:out.shape[0], 0:out.shape[1]].astype(float)
    dx, dy = x1 - x0, y1 - y0
    t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / (dx * dx + dy * dy), 0, 1)
    ox, oy = xx - x0 - t * dx, yy - y0 - t * dy
    radius = r0 + (r1 - r0) * t
    s = np.where(ox * dy - oy * dx < 0, -1, 1) * np.hypot(ox, oy) / radius
    new = (np.abs(s) <= 1) & room & (out == 0)
    edge, dark, light = {"boot": (OUT2, W3, W2), "sleeve": (OUT2, Y3, Y1)}.get(
        spec[6] if len(spec) > 6 else "", (OUT1, H1, SK2))
    tone = np.select([s < -0.82, s < -0.4, s < 0.35, s < 0.8],
                     [edge, dark, light, dark], edge).astype(out.dtype)
    out[new] = tone[new]
    if edge == OUT1:        # sleeve colour the old recolour left on a leg
        stray = (np.abs(s) <= 1) & np.isin(out, (Y1, Y3)) & (t > 0.25)
        out[stray] = tone[stray]


def _bag(out, torso, up, side, size, back):
    """Blue cross-body bag on the chest, strap from the back shoulder.

    Same drawing as linfei_redesign.py, placed by the marked pose and painted
    on the cloth only, so arms stay in front.  From behind only the strap
    shows.
    """
    tb, sb = 0.60 * size, -3.0
    dt, ds = tb - up, side - sb
    bag = (np.abs(dt) <= 2.6) & (np.abs(ds) <= 4.6) & torso
    seen = not back and bag.sum() >= 14
    if seen:
        edge = bag & ((np.abs(dt) > 1.6) | (np.abs(ds) > 3.6))
        out[bag] = BLU
        out[edge] = NAV
        gy = np.round(dt + 1).astype(int)
        gx = np.round(-ds + 2).astype(int)
        for row, line in enumerate(("#####", "#.#.#", ".###.")):
            for col, ch in enumerate(line):
                if ch == "#":
                    out[bag & ~edge & (gy == row) & (gx == col)] = W1
    p0 = np.array([size - 1.0, 8.0])
    p1 = np.array([0.1 * size, -8.0]) if back \
        else np.array([tb + 2.6, sb + 3.5])
    v = p1 - p0
    ln = float(np.hypot(*v))
    v /= ln
    along = (up - p0[0]) * v[0] + (side - p0[1]) * v[1]
    perp = np.abs((side - p0[1]) * v[0] - (up - p0[0]) * v[1])
    strap = torso & (perp < 0.75) & (along >= 0) & (along <= ln)
    if seen:
        strap &= ~bag
    out[strap] = BLU


def rebuild(a, b, pose, skirt_len=11, shorts_len=4, bun_box=None,
            cut_box=None, wipe=(), limbs=(), back=False):
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    if cut_box:
        a = a.copy()
        for x0, y0, x1, y1 in ([cut_box] if isinstance(cut_box, tuple)
                               else cut_box):
            a[(xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)
              & np.isin(a, BLUES + (Y1, Y3, OUT2))] = 0
    if wipe:
        a = a.copy()
        for x0, y0, x1, y1 in wipe:
            a[y0:y1 + 1, x0:x1 + 1] = 0
    neck, belt, hip = (np.array(pose[i:i + 2], float) for i in (0, 2, 4))

    def frame(o, d):
        d = d / np.hypot(*d)
        return ((xx - o[0]) * d[0] + (yy - o[1]) * d[1],
                (xx - o[0]) * d[1] - (yy - o[1]) * d[0])

    size = float(np.hypot(*(neck - belt)))
    up, side = frame(belt, neck - belt)
    down, across = frame(belt, hip - belt)
    f = np.clip(up / size, 0, 1)
    off = np.hypot(side, np.where(up < 0, up, np.maximum(up - size, 0)))
    in_torso = off <= 9 + 13 * f
    head = neck + (neck - belt) / size * 8
    head_d = np.hypot(xx - head[0], yy - head[1])

    # --- legs -----------------------------------------------------------
    _, brown = classify_brown(a)
    lab, n = ndi.label(brown, S8)
    legs = np.zeros(a.shape, bool)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() >= 25 and not (head_d[m].mean() < 13):
            legs |= m
    solid = ndi.binary_opening(legs | np.isin(a, (OUT1, H1, H2, SK2)),
                               np.ones((2, 2), bool)) & (head_d > 11)
    legs = ndi.binary_opening(legs, np.ones((2, 2), bool))
    # A leg wholly in shade has no tights highlight to be found by.
    shade = _drop_small(ndi.binary_opening(
        np.isin(a, (OUT1, H1, H2, SK2)), np.ones((3, 3), bool)), 30)
    shade &= head_d > 14
    big_white = _drop_small(np.isin(a, WHITE), 40)
    legs |= shade & ((down > 0) | _touching(
        ndi.binary_dilation(big_white, S8, iterations=2), shade))
    legs = ndi.binary_dilation(legs, S4, iterations=14, mask=legs | solid)
    legs = _drop_small(legs, 25)

    skin = _drop_small(np.isin(a, (SK1, YP, SK2)) & ~legs, 8)
    skin &= ~_touching(skin, skin) | _touching(a == SK1, skin)
    whites = np.isin(a, WHITE)
    lab, n = ndi.label(whites, S8)
    ring = ndi.binary_dilation(legs, S8, iterations=2)
    boots = np.zeros(a.shape, bool)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() >= 40 and ((m & ring).any() or down[m].mean() > 25) \
                and ((m & ring).any() or head_d[m].min() > 5):
            boots |= m
    buns = whites & ~boots & _touching(whites & ~boots & (head_d < 15),
                                       whites & ~boots)
    if bun_box:
        x0, y0, x1, y1 = bun_box
        box = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)
        buns = whites & box
        boots = _drop_small(whites & ~box, 20)
    cloth = np.isin(a, BLUES + (Y1, Y3))

    # --- skirt ----------------------------------------------------------
    half = 10 + 0.4 * np.clip(down, 0, skirt_len)
    body = a > 0
    lap = (np.abs(across) <= half) & body & ~skin & ~boots & ~buns \
        & (head_d > 12)
    skirt = lap & (down >= 0) & (down <= skirt_len) & (up < 3)
    skirt = _touching(skirt & (np.abs(across) < 5), skirt)
    shorts = lap & (down > skirt_len) & (down <= skirt_len + shorts_len) \
        & legs
    torso = cloth & in_torso & ~skirt & (up > -2)

    # --- compose --------------------------------------------------------
    out = np.zeros_like(a)
    keep = ~cloth & ~legs & body
    use_b = keep & (b > 0) & ~np.isin(b, (RED, NAV, BLU))
    base = np.where(use_b, b, a)
    core = torso | skirt | legs | boots | skin | buns
    dark = keep & np.isin(a, DARK)
    near = ndi.binary_dilation(core, S8)
    solid_dark = dark & ((head_d < 14) | (in_torso & (up > 0)))
    keep &= ~dark | near | solid_dark
    out[keep] = base[keep]
    # Chun-Li's gold embroidery becomes plain cloth.
    plain = a.copy()
    blue = np.isin(a, BLUES)
    if blue.any():
        _, (iy, ix) = ndi.distance_transform_edt(~blue, return_indices=True)
        trim = np.isin(a, (Y1, Y3))
        plain[trim] = a[iy[trim], ix[trim]]
    tone = np.select([plain == RED, plain == BLU], [0, 1], 2)
    front = (np.abs(side) < 8) & (f < 0.55)
    paint = np.where(front, np.array([W1, W2, W3], np.uint8)[tone],
                     np.array([Y1, Y1, Y3], np.uint8)[tone])
    out[torso] = paint[torso]
    _bag(out, torso, up, side, size, back)
    ramp = a.copy()
    for s, d in ((SK2, SK1), (H1, SK2), (H2, H1)):
        ramp[a == s] = d
    out[legs] = ramp[legs]
    out[buns] = np.where(a == W3, NAV, BLU)[buns]

    # Thigh that the removed flap was covering.
    r = np.hypot(*np.mgrid[-7:8, -7:8]) <= 7.5
    pad = np.pad(legs | boots | skirt, 8)
    hole = ndi.binary_closing(pad, r)[8:-8, 8:-8] & body & (out == 0) \
        & ((down > 0) | ~in_torso) & ~skin
    hole |= body & cloth & (out == 0) & ndi.binary_fill_holes(out > 0)
    if limbs:
        hole[:] = False
        for spec in limbs:
            _limb(out, spec, np.ones(a.shape, bool))
    if hole.any():
        rim = hole & ndi.binary_dilation((out == 0) & ~hole, S4)
        deep = ndi.distance_transform_edt(~(legs & (out > 0)))
        out[hole] = np.select([deep <= 1.5, deep <= 4], [SK2, H1],
                              OUT1)[hole]
        out[rim] = OUT1

    out[shorts] = np.where(np.isin(a, (OUT1, H2)), OUT2, NAV)[shorts]
    col = np.full(a.shape, RED, np.uint8)
    u, v = np.round(across).astype(int), np.round(down).astype(int)
    col[u % 5 == 0] = NAV
    col[((v + u // 5) % 6 == 0) & (u % 5 != 0)] = W2
    col[v <= 1] = NAV
    out[skirt] = col[skirt]
    rim = skirt & (ndi.binary_dilation(out == 0, S4) | (down > skirt_len - 1))
    out[rim] = OUT2

    yellow = np.array([Y1, Y1, Y3], np.uint8)[tone]
    out = _bridge(a, out, ramp, yellow, legs, skin, boots)

    # Outline where cloth was cut away, then specks.
    open_edge = np.isin(out, (Y1, W1, W2)) & torso \
        & ndi.binary_dilation(out == 0, S4)
    out[open_edge] = OUT2
    lab, n = ndi.label(out > 0, S8)
    count = np.bincount(lab.ravel())
    for i in range(1, n + 1):
        m = lab == i
        if count[i] < 40 and skin[m].sum() < 12:
            out[m] = 0
    return out
