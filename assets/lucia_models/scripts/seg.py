"""Material segmentation for Lucia sprites (shared by restyle + debug)."""
import numpy as np
from PIL import Image

# idle (group 0) uses a parallel ramp 185..199; fold it onto 1..15 semantics
NORM = {185: 1, 186: 2, 187: 3, 188: 4, 189: 5, 190: 6, 191: 7, 192: 8,
        193: 9, 194: 10, 195: 11, 196: 12, 197: 13, 198: 14, 199: 5,
        213: 232, 227: 4}

T, SKIN, HAIR, TOP, DENIM, SOLE, OUT, WHITE = 0, 1, 2, 3, 4, 5, 6, 7


def load(path):
    im = Image.open(path)
    a = np.array(im, dtype=np.int32)
    for k, v in NORM.items():
        a[a == k] = v
    return a


def box(mask, r):
    """count of True in (2r+1)^2 window"""
    m = np.pad(mask.astype(np.int32), r)
    c = m.cumsum(0).cumsum(1)
    c = np.pad(c, ((1, 0), (1, 0)))
    n = 2 * r + 1
    return c[n:, n:] - c[:-n, n:] - c[n:, :-n] + c[:-n, :-n]


def components(mask):
    from collections import deque
    h, w = mask.shape
    lab = np.zeros((h, w), np.int32)
    k = 0
    sizes = [0]
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not lab[y, x]:
                k += 1
                q = deque([(y, x)])
                lab[y, x] = k
                n = 0
                while q:
                    cy, cx = q.popleft()
                    n += 1
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            ny, nx = cy + dy, cx + dx
                            if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] \
                                    and not lab[ny, nx]:
                                lab[ny, nx] = k
                                q.append((ny, nx))
                sizes.append(n)
    return lab, sizes


def poly_mask(shape, shapes):
    """rasterise [[x0,y0,x1,y1] rect | [[x,y],...] polygon] list"""
    from PIL import Image as _I, ImageDraw as _D
    im = _I.new("1", (shape[1], shape[0]), 0)
    d = _D.Draw(im)
    for s in shapes:
        if len(s) == 4 and not isinstance(s[0], (list, tuple)):
            d.rectangle(list(s), fill=1)
        else:
            d.polygon([tuple(p) for p in s], fill=1, outline=1)
    return np.array(im, bool)


def apply_fix(a, mat, fix):
    """manual per-frame corrections (see fixes.json)"""
    if not fix:
        return mat
    keep_skin = np.zeros(a.shape, bool)
    if "skin" in fix:
        keep_skin = poly_mask(a.shape, fix["skin"])
        mat[keep_skin & (mat == HAIR)] = SKIN
    if "hair" in fix:
        m = poly_mask(a.shape, fix["hair"]) & ~keep_skin
        mat[m & (mat == SKIN) & (a >= 3) & (a <= 6)] = HAIR
        mat[m & (mat == TOP) & ((a == 7) | (a == 8))] = HAIR
    if "hair_all" in fix:
        m = poly_mask(a.shape, fix["hair_all"]) & ~keep_skin
        mat[m & ((mat == SKIN) | (mat == TOP))] = HAIR
    if "sole" in fix:
        m = poly_mask(a.shape, fix["sole"])
        mat[m & (a == 6)] = SOLE
    return mat


def orientation(a):
    """(upright, inverted) for a sprite index array"""
    ys, xs = np.nonzero(a)
    if not len(ys):
        return False, False
    y0, y1 = ys.min(), ys.max()
    upright = (y1 - y0) > (xs.max() - xs.min())
    blue = (a >= 11) & (a <= 14)
    band = np.nonzero(blue.sum(1) >= 6)[0]
    inverted = bool(upright and len(band)
                    and blue[y0:y0 + 10].sum() > blue[max(y1 - 9, 0):y1 + 1].sum()
                    and band.mean() < y0 + 0.5 * (y1 - y0))
    return upright, inverted


def segment(a, fix=None):
    return apply_fix(a, _segment(a), fix)


def _segment(a):
    mat = np.zeros(a.shape, np.int32)
    skin = (a >= 1) & (a <= 5)
    mat[skin | (a == 6)] = SKIN
    mat[(a >= 7) & (a <= 10)] = TOP
    mat[(a >= 11) & (a <= 14)] = DENIM
    mat[a == 15] = WHITE
    mat[a == 232] = OUT
    h, w = a.shape
    ys, xs = np.nonzero(a)
    if not len(ys):
        return mat
    y0, y1 = ys.min(), ys.max()
    upright = (y1 - y0) > (xs.max() - xs.min())
    band = np.nonzero(((a >= 11) & (a <= 14)).sum(1) >= 6)[0]
    blue = (a >= 11) & (a <= 14)
    shoes_top = blue[y0:y0 + 10].sum()
    shoes_bot = blue[max(y1 - 9, 0):y1 + 1].sum()
    inverted = bool(upright and len(band) and shoes_top > shoes_bot
                    and band.mean() < y0 + 0.5 * (y1 - y0))
    # hair: dark warm clusters with almost no light skin around them
    dark = (a == 4) | (a == 5) | (a == 6)
    light = (a == 1) | (a == 2)
    mid = a == 3
    r = 3
    nd, nl, nm = box(dark, r), box(light, r), box(mid, r)
    cand = (skin | (a == 6)) & (nd + 0.3 * nm >= 0.62 * (nd + nl + nm)) \
        & (nl <= 3) & (a != 1) & (a != 2)
    lab, sizes = components(cand)
    keep = np.zeros_like(cand)
    if len(sizes) > 1:
        # main hair mass: the biggest blob that reaches the top of the head
        tops = {}
        for k in range(1, len(sizes)):
            tops[k] = np.nonzero(lab == k)[0].min()
        span = y1 - y0 + 1
        lim = y0 + (0.3 * span if upright else span)
        if inverted:
            bots = {k: np.nonzero(lab == k)[0].max() for k in tops}
            heads = [k for k in tops if bots[k] >= y1 - 0.3 * span
                     and sizes[k] >= 10]
        else:
            heads = [k for k in tops if tops[k] <= lim and sizes[k] >= 10]
        if not heads:
            heads = [int(np.argmax(sizes[1:])) + 1]
        main = max(heads, key=lambda k: sizes[k])
        keep = lab == main
        my1 = np.nonzero(keep)[0].max()
        near = box(keep, 2) > 0
        for k in range(1, len(sizes)):
            if k != main and sizes[k] >= 4 and (near & (lab == k)).any() \
                    and (inverted or tops[k] <= my1):
                keep |= lab == k
    # skin-mid pixels touching lit skin belong to the face/body shading
    lit = box(light, 1) > 0
    keep &= ~((a == 3) & lit)
    if upright and len(band):
        if inverted:
            keep[:band.max() - 3, :] = False
        else:
            keep[band.min() + 4:, :] = False
    mat[keep] = HAIR
    # fill skin-ramp pixels enclosed by hair
    nh = box(mat == HAIR, 1)
    mat[(a >= 3) & (a <= 6) & (mat == SKIN) & (nh >= 6) & ~lit] = HAIR
    # index 6 next to the shoes is the sole; elsewhere it is skin shade
    shoe = box((a >= 11) & (a <= 14), 2) > 0
    if upright and not inverted:
        shoe[:max(y1 - 14, 0), :] = False
    elif inverted:
        shoe[y0 + 14:, :] = False
    mat[(a == 6) & (mat != HAIR) & shoe] = SOLE
    return mat
