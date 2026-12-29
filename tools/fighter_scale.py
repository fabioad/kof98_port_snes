"""FIGHTER SCALE = SNES: the second, reduced set of fighter artwork.

The SNES cannot scale OBJ, so the reduced tiles have to exist as data.  Only
two things are duplicated per fighter:

* the CHR stream (appended to the .msu after the arcade set), and
* the metasprites (dx/dy/tile cells), which are small at this size because
  almost every pose fits whole 16x16 cells.  They are stored in a compact
  grid form and expanded to WRAM when a pose starts uploading.

Everything else -- Clsn boxes, throw binds, frame offsets, push boxes,
projectile origins -- is scaled at run time by engine/fighter_scale.asm from
the arcade tables, so gameplay data exists once.

The ratio is the height of Street Fighter II's Ryu: 90 px in the arcade, 79 px
on the Super Nintendo.  Capcom squeezed the width much further (59 -> 36 px);
3.5.5 did the same, but KOF's fighters are slim already, so since 3.5.6 the
width follows the height and they keep their proportions.
"""
import math
import struct

import numpy as np

SCALE_X = 0.878
SCALE_Y = 0.878

# A reduced pixel is opaque from this coverage up.  Below 0.5 so that
# one-pixel lines (headbands, belts, fingers) survive the reduction.
OPAQUE = 0.40

# The widest super poses do not fit one 96-tile page at full size.  Rather
# than dropping pieces of them, draw those few a little smaller still.
FIT = (1, 0.97, 0.94, 0.91, 0.88, 0.85)
FIT_LOSS = 0.004                        # share of a pose's pixels


def _round(v):
    """Half away from zero: mirrored geometry must round symmetrically."""
    return int(math.copysign(math.floor(abs(v) + 0.5), v))


def scale_x(v):
    return _round(v * SCALE_X)


def scale_y(v):
    return _round(v * SCALE_Y)


def _weights(n_src, axis, f):
    """Box-filter matrix (n_dst, n_src) plus the new axis.

    The target grid is anchored at the sprite's axis, not at its left edge:
    poses are trimmed differently, and a per-sprite phase would make a still
    foot or head shimmer by a pixel from frame to frame.
    """
    lo = math.floor(-axis * f)
    hi = math.ceil((n_src - axis) * f)
    n_dst = max(1, hi - lo)
    edges = (np.arange(lo, lo + n_dst + 1) / f) + axis
    src0 = np.arange(n_src)
    w = np.empty((n_dst, n_src), np.float32)
    for j in range(n_dst):
        a, b = edges[j], edges[j + 1]
        w[j] = np.clip(np.minimum(src0 + 1, b) - np.maximum(src0, a), 0, None)
    return w * f, -lo


def scale_indexed(pix, w, h, ax, ay, pal, fx=SCALE_X, fy=SCALE_Y,
                  trim_only=False):
    """Reduce an indexed sprite.  ``pix`` holds indices into ``pal`` (0 is
    transparent).  Returns (bytes, w, h, ax, ay), trimmed to its pixels."""
    idx = np.frombuffer(bytes(pix), np.uint8).reshape(h, w)
    used = [int(i) for i in np.unique(idx) if i]
    if not used:
        return bytes(64), 8, 8, 0, 0
    wx, nax = _weights(w, ax, fx)
    wy, nay = _weights(h, ay, fy)
    cov = np.stack([wy @ (idx == i).astype(np.float32) @ wx.T for i in used])
    total = cov.sum(0)
    rgb = np.array([pal[i] for i in used], np.float32)
    mean = np.tensordot(cov, rgb, axes=(0, 0)) / np.maximum(total, 1e-6)[..., None]
    # Nearest colour to the area's mean, but only among the colours that are
    # really there: never invents a tint (fire orange on a shirt).
    weight = np.array([0.30, 0.59, 0.11], np.float32)
    dist = (((mean[None] - rgb[:, None, None]) ** 2) * weight).sum(-1)
    dist = np.where(cov >= 0.12 * total, dist, np.inf)
    out = np.array(used, np.uint8)[dist.argmin(0)]
    out[total < OPAQUE] = 0
    ys, xs = np.nonzero(out)
    if not len(ys):
        return bytes(64), 8, 8, 0, 0
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    out = out[y0:y1, x0:x1]
    ox, oy = (0, 0) if trim_only else best_grid(out != 0)
    out = np.pad(out, ((oy, 0), (ox, 0)))
    return (out.tobytes(), out.shape[1], out.shape[0],
            int(nax - x0 + ox), int(nay - y0 + oy))


def best_grid(solid):
    """Padding (x, y) that lets the fewest tiles cover the sprite: a cell
    with one busy quadrant costs a single 8x8 tile, any other four."""
    h, w = solid.shape
    # Summed-area table: the pixels inside any cell are four lookups.
    area = np.zeros((h + 1, w + 1), np.int32)
    np.cumsum(np.cumsum(solid, axis=0, dtype=np.int32), axis=1,
              out=area[1:, 1:])

    def edges(size, off):
        cells = -(-(size + off) // 8)
        cells += cells % 2                  # whole 16x16 cells
        return np.clip(np.arange(cells + 1) * 8 - off, 0, size)

    rows = [edges(h, oy) for oy in range(16)]
    cols = [edges(w, ox) for ox in range(16)]
    best = None
    for oy in range(16):
        strip = area[rows[oy]]
        strip = strip[1:] - strip[:-1]
        for ox in range(16):
            cell = strip[:, cols[ox]]
            q = (cell[:, 1:] - cell[:, :-1]) > 0
            n = (q[::2, ::2].astype(np.int8) + q[1::2, ::2] + q[::2, 1::2]
                 + q[1::2, 1::2])
            ones = np.count_nonzero(n == 1)
            cost = (ones + 4 * (np.count_nonzero(n) - ones), ox + oy)
            if best is None or cost < best[0]:
                best = (cost, ox, oy)
    return best[1], best[2]


def _tiles(block):
    """Four 4bpp tiles (TL, TR, BL, BR) of a 16x16 index block."""
    out = []
    for ty in (0, 8):
        for tx in (0, 8):
            t = block[ty:ty + 8, tx:tx + 8]
            planes = [np.packbits((t >> p) & 1, axis=1)[:, 0]
                      for p in range(4)]
            lo = np.stack(planes[:2], 1).tobytes()
            hi = np.stack(planes[2:], 1).tobytes()
            out.append(lo + hi)
    return out


def big_tile(j):
    """First tile of the j-th 16x16 cell in the 16-tile-wide OBJ page."""
    return (j % 8) * 2 + (j // 8) * 32


def small_tiles(n_big):
    """Tile numbers the 8x8 cells take, in order: whatever the 16x16 cells
    left free.  engine/fighter_scale.asm walks the same sequence."""
    t = big_tile(n_big)
    r, base = t & 15, t & ~15
    s = t
    while True:
        yield s
        s += 1
        if s == base + 16:
            s += r


def pack_sprite(pix, w, h, ax, ay, old_shift=(0, 0)):
    """Cut one reduced sprite into OBJ cells.

    Returns (tile bytes, record without its first-tile word, lost pixels).
    ``old_shift`` is the 16 px-step shift of the arcade sprite, which the
    shared AnimTab offsets undo (scaled) at run time.
    """
    img = np.frombuffer(bytes(pix), np.uint8).reshape(h, w)
    img = np.pad(img, ((0, -h % 16), (0, -w % 16)))
    x0 = scale_x(old_shift[0]) - ax
    y0 = scale_y(old_shift[1]) - ay
    lost = 0
    cells = []                          # [cx, cy, {quadrant: coverage}]
    for cy in range(img.shape[0] // 16):
        for cx in range(img.shape[1] // 16):
            b = img[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16]
            q = {i: n for i, n in enumerate(
                int(np.count_nonzero(b[(i // 2) * 8:(i // 2) * 8 + 8,
                                       (i % 2) * 8:(i % 2) * 8 + 8]))
                for i in range(4)) if n}
            if not q:
                continue
            if not (-128 <= x0 + cx * 16 <= 112
                    and -128 <= y0 + cy * 16 <= 112):
                lost += sum(q.values())
                continue
            cells.append([cx, cy, q])
    big = [len(c[2]) > 1 for c in cells]

    def tiles_used():
        return sum(4 if b else len(c[2]) for b, c in zip(big, cells))

    def objs_used():
        return sum(1 if b else len(c[2]) for b, c in zip(big, cells))

    # Splitting a sparse 16x16 cell frees tiles at the cost of OBJs.
    while tiles_used() > 96 or sum(big) > 24:
        cand = [i for i, b in enumerate(big) if b and len(cells[i][2]) < 4]
        if not cand:
            break
        big[min(cand, key=lambda i: (len(cells[i][2]), i))] = False
    # Last resort: drop the least visible quadrant (or whole cell).
    while tiles_used() > 96 or sum(big) > 24 or objs_used() > 64:
        parts = [(n, i, q) for i, b in enumerate(big) if not b
                 for q, n in cells[i][2].items()]
        if not parts:
            # Only 16x16 cells are left: give up the emptiest one.
            i = min((k for k, b in enumerate(big) if b),
                    key=lambda k: sum(cells[k][2].values()))
            lost += sum(cells[i][2].values())
            cells[i][2].clear()
            big[i] = False
            continue
        n, i, q = min(parts)
        lost += n
        del cells[i][2][q]
    bigs = [c for b, c in zip(big, cells) if b]
    smalls = [(c[0] * 2 + q % 2, c[1] * 2 + q // 2)
              for b, c in zip(big, cells) if not b for q in sorted(c[2])]
    page = bytearray(96 * 32)
    top = 0

    def put(t, data):
        nonlocal top
        page[t * 32:t * 32 + 32] = data
        top = max(top, t + 1)

    for j, (cx, cy, _q) in enumerate(bigs):
        t4 = _tiles(img[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16])
        for k, off in enumerate((0, 1, 16, 17)):
            put(big_tile(j) + off, t4[k])
    for s, (hx, hy) in zip(small_tiles(len(bigs)), smalls):
        block = np.zeros((16, 16), np.uint8)
        block[:8, :8] = img[hy * 8:hy * 8 + 8, hx * 8:hx * 8 + 8]
        put(s, _tiles(block)[0])
    head = struct.pack("<BB", len(bigs), len(smalls))
    # 8x8 cells: one byte each, dx | dy << 4, while both stay inside a
    # whole 16x16 cell (0..15).  A pose wider than eight cells (some supers)
    # keeps the explicit 2-byte form; ``top`` needs only 7 of its 8 bits, so
    # its bit 7 says which form this record uses.
    wide = any(hx > 15 or hy > 15 for hx, hy in smalls)
    assert top < 0x80
    tail = struct.pack("<Bbb", top | (0x80 if wide else 0),
                       x0 if cells else 0, y0 if cells else 0)
    tail += bytes(cy << 4 | cx for cx, cy, _q in bigs)
    if wide:
        tail += b"".join(bytes(p) for p in smalls)
    else:
        tail += bytes(hx | hy << 4 for hx, hy in smalls)
    return bytes(page[:top * 32]), (head, tail), lost


def expand(rec):
    """Reference decoder (tests): compact record -> engine metasprite."""
    nb, ns, first, top, x0, y0 = struct.unpack_from("<BBHBbb", rec)
    wide, top = top & 0x80, top & 0x7F
    out = bytearray(struct.pack("<BHH4x", nb + ns, first, top * 32))
    p = 7
    for j in range(nb):
        c = rec[p]; p += 1
        out += struct.pack("<BBH", (x0 + (c & 15) * 16) & 255,
                           (y0 + (c & 0xF0)) & 255, big_tile(j))
    seq = small_tiles(nb)
    for _ in range(ns):
        if wide:
            hx, hy = rec[p], rec[p + 1]; p += 2
        else:
            cell = rec[p]; p += 1
            hx, hy = cell & 15, cell >> 4
        out += struct.pack("<BBH", (x0 + hx * 8) & 255,
                           (y0 + hy * 8) & 255,
                           next(seq) | 0x8000)
    assert p == len(rec)
    return bytes(out)


def pack(meta):
    """An engine metasprite as a compact record.  A pose the compact form
    cannot say (cells that share tiles) goes whole, behind a $80."""
    n, first, dma = struct.unpack_from("<BHH", meta)
    cells = [struct.unpack_from("<bbH", meta, 9 + 4 * i) for i in range(n)]
    big = [c for c in cells if not c[2] & 0x8000]
    small = {c[2] & 0x7FFF: c for c in cells if c[2] & 0x8000}
    x0 = min((c[0] for c in cells), default=0)
    y0 = min((c[1] for c in cells), default=0)
    seq = [t for _, t in zip(range(len(small)), small_tiles(len(big)))]
    if (len(big) + len(small) != n or set(small) != set(seq)
            or any(c[2] != big_tile(j) for j, c in enumerate(big))
            or any((c[0] - x0) % 16 or (c[1] - y0) % 16 for c in big)
            or any((c[0] - x0) % 8 or (c[1] - y0) % 8 for c in small.values())
            or dma % 32 or dma >= 0x80 * 32):
        return b"\x80" + meta
    half = [((small[t][0] - x0) // 8, (small[t][1] - y0) // 8) for t in seq]
    wide = any(hx > 15 or hy > 15 for hx, hy in half)
    rec = struct.pack("<BBHBbb", len(big), len(small), first,
                      dma // 32 | (0x80 if wide else 0), x0, y0)
    rec += bytes(c[1] - y0 | c[0] - x0 >> 4 for c in big)
    rec += b"".join(bytes(p) if wide else bytes([p[0] | p[1] << 4])
                    for p in half)
    # The box is not read at run time; the cells must come back the same.
    back = expand(rec)
    assert back[:5] == meta[:5] and sorted(
        back[i:i + 4] for i in range(9, len(back), 4)) == sorted(
        meta[i:i + 4] for i in range(9, len(meta), 4))
    return rec


SECTOR, PAGE = 512, 8192                # .msu read granularity


class Reducer:
    """Collects one fighter's reduced CHR stream and compact records."""

    def __init__(self):
        self.tiles = bytearray()
        self.free = []                  # bytes left at the end of each page
        self.records = []              # unique records only
        self.index = []                # sprite id -> unique record index
        self.by_key = {}               # (tiles, head, tail) -> record index
        self.lost = 0
        self.fitted = 0                 # poses drawn below SCALE_X/SCALE_Y

    def add(self, sprite, remap, pal, old_shift):
        src = bytes(remap[b] for b in sprite.pix)
        best = None
        for f in FIT:
            pix, w, h, ax, ay = scale_indexed(
                src, sprite.w, sprite.h, sprite.ax, sprite.ay, pal,
                SCALE_X * f, SCALE_Y * f)
            try:
                data, rec, lost = pack_sprite(pix, w, h, ax, ay, old_shift)
            except struct.error:
                # The record keeps the anchor offset in signed bytes, so a
                # pose that reaches past -128 px above or left of the anchor
                # cannot be expressed at this factor (Chang's full-size
                # hold pose lands at -129 by one pixel).  Draw it a little
                # smaller still, for the same reason as FIT itself.
                continue
            share = lost / max(1, sum(map(bool, pix)))
            if best is None or share < best[0]:
                best = share, data, rec, lost
            if share <= FIT_LOSS:
                break
        if best is None:
            raise ValueError(f"pose does not fit any FIT factor: "
                             f"{sprite.w}x{sprite.h}")
        _share, data, (head, tail), lost = best
        key = (bytes(data), bytes(head), bytes(tail))
        hit = self.by_key.get(key)
        if hit is not None:
            # Identical geometry and pixels: share one record and its tiles
            # instead of storing a second copy in the ROM table.
            self.index.append(hit)
            return
        self.fitted += f < 1
        first = self._place(data)
        self.by_key[key] = len(self.records)
        self.records.append(head + struct.pack("<H", first // 32) + tail)
        self.index.append(len(self.records) - 1)
        self.lost += lost

    def _place(self, data):
        """Store one pose's tiles; returns their offset in the set.

        Every pose starts on a 512-byte sector and stays inside one 8 KiB
        page of the SD2SNES data cache.  The engine seeks by sector and never
        reads across a page: an unaligned pose wasted up to 511 bytes of the
        frame's budget, and one that crossed a page took an extra seek.
        """
        size = len(data)
        page = min((p for p, free in enumerate(self.free) if free >= size),
                   key=lambda p: self.free[p], default=None)
        if page is None:
            page = len(self.free)
            self.free.append(PAGE)
            self.tiles += bytes(PAGE)
        first = page * PAGE + PAGE - self.free[page]
        self.tiles[first:first + size] = data
        self.free[page] = (self.free[page] - size) // SECTOR * SECTOR
        return first

    def blob_size(self):
        # One 2-byte pointer per sprite id, then the unique records.
        return 2 * len(self.index) + sum(len(r) for r in self.records)


def asm_blob(name, records, index=None):
    """<name>SnesOfs: pointers into the compact records that follow.

    ``index`` maps each sprite id to a unique record; identical poses share
    one record (and one copy of its tiles)."""
    offsets, ofs = [], 0
    for r in records:
        offsets.append(ofs)
        ofs += len(r)
    ids = range(len(records)) if index is None else index
    out = [f"{name}SnesOfs:\n"]
    for i in ids:
        out.append(f"    .dw {name}SnesRec+{offsets[i]}\n")
    out.append(f"{name}SnesRec:\n")
    for r in records:
        out.append("    .db " + ",".join(f"${b:02X}" for b in r) + "\n")
    return "".join(out)


def word_table(f, n=512):
    """round(i * f) for the run-time scaler (magnitudes 0..n-1)."""
    return [_round(i * f) for i in range(n)]

# ---------------------------------------------------------------------------
# Projectiles
# ---------------------------------------------------------------------------

def _page_quad(page, slot_tile):
    """16x16 index block of one effect-page slot (tile 192-based)."""
    off = (slot_tile - 192) * 32
    out = np.zeros((16, 16), np.uint8)
    for i, o in enumerate((off, off + 32, off + 512, off + 544)):
        b = np.frombuffer(bytes(page[o:o + 32]).ljust(32, b"\0"), np.uint8)
        bits = np.unpackbits(b.reshape(32, 1), axis=1)
        t = (bits[0:16:2] | bits[1:16:2] << 1
             | bits[16::2] << 2 | bits[17::2] << 3)
        out[(i // 2) * 8:(i // 2) * 8 + 8, (i % 2) * 8:(i % 2) * 8 + 8] = t
    return out


def _effect_grid(img, max_cells):
    """Cut into 16x16 cells on the grid that needs the fewest of them."""
    h, w = img.shape
    best = None
    for oy in range(16):
        for ox in range(16):
            g = np.pad(img, ((oy, -(h + oy) % 16), (ox, -(w + ox) % 16)))
            cells = [(cx, cy, g[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16])
                     for cy in range(g.shape[0] // 16)
                     for cx in range(g.shape[1] // 16)]
            cells = [c for c in cells if c[2].any()]
            uniq = len({c[2].tobytes() for c in cells})
            key = (max(len(cells) - max_cells, 0), uniq, len(cells), ox + oy)
            if best is None or key < best[0]:
                best = (key, ox, oy, cells)
    _key, ox, oy, cells = best
    cells.sort(key=lambda c: -np.count_nonzero(c[2]))
    lost = sum(int(np.count_nonzero(c[2])) for c in cells[max_cells:])
    return ox, oy, sorted(cells[:max_cells], key=lambda c: (c[1], c[0])), lost


def _fit_effect(sub, ax, ay, pal, f, max_cells, n_slots):
    """One projectile frame at SCALE * f, cut into 16x16 cells.

    The page holds ``n_slots`` distinct cells: beyond that, fold the most
    alike together.  First item returned: pixels that came out wrong.
    """
    pix, w, h, ax, ay = scale_indexed(
        sub.tobytes(), sub.shape[1], sub.shape[0], ax, ay, pal,
        SCALE_X * f, SCALE_Y * f, trim_only=True)
    img = np.frombuffer(pix, np.uint8).reshape(h, w)
    ox, oy, parts, bad = _effect_grid(img, max_cells)
    blocks = []
    for _cx, _cy, b in parts:
        if not any((b == k).all() for k in blocks):
            blocks.append(b)
    alias = {b.tobytes(): b.tobytes() for b in blocks}
    while len(blocks) > n_slots:
        d, i, j = min((int(np.count_nonzero(blocks[i] != blocks[j])), i, j)
                      for i in range(len(blocks))
                      for j in range(i + 1, len(blocks)))
        bad += d
        gone = blocks.pop(j).tobytes()
        keep = blocks[i].tobytes()
        for k, v in alias.items():
            if v == gone:
                alias[k] = keep
    return bad, ax, ay, ox, oy, parts, blocks, alias


def reduce_effect(frames, chr_data, pal, slots):
    """Reduced copy of a compiled projectile clip.

    ``frames`` is [(ticks, [(dx, dy, slot index)])], ``chr_data`` 2 KiB per
    frame.  Returns the same structure with at most as many cells per frame
    (the record layout must not change) and [bytes] of CHR per frame, 1 KiB
    when only the page's first eight slots are used.  Consecutive frames
    whose cells fit one page together share it.
    """
    out_frames, reduced = [], []
    for fi, (ticks, cells) in enumerate(frames):
        page = chr_data[fi * 2048:fi * 2048 + 2048]
        canvas = np.zeros((512, 512), np.uint8)
        for dx, dy, slot in cells:
            r = canvas[dy + 256:dy + 272, dx + 256:dx + 272]
            q = _page_quad(page, slots[slot])
            r[...] = np.where(r == 0, q, r)
        if not canvas.any():
            out_frames.append((ticks, []))
            reduced.append(([], []))
            continue
        ys, xs = np.nonzero(canvas)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        sub = canvas[y0:y1, x0:x1]
        best = None
        for f in FIT:
            fit = _fit_effect(sub, 256 - int(x0), 256 - int(y0), pal, f,
                              len(cells), len(slots))
            if best is None or fit[0] < best[0]:
                best = fit
            if not fit[0]:
                break
        _bad, ax, ay, ox, oy, parts, blocks, alias = best
        rec = []
        for cx, cy, b in parts:
            dx, dy = cx * 16 - ox - ax, cy * 16 - oy - ay
            if -128 <= dx <= 127 and -128 <= dy <= 127:
                rec.append((dx, dy, alias[b.tobytes()]))
        out_frames.append((ticks, rec))
        reduced.append((blocks, rec))

    groups = []                         # [{block bytes: block}, frame count]
    for blocks, _rec in reduced:
        new = {b.tobytes(): b for b in blocks}
        if groups and len(groups[-1][0] | new) <= len(slots):
            groups[-1][0].update(new)
            groups[-1][1] += 1
        else:
            groups.append([new, 1])
    out_chr = []
    for blocks, count in groups:
        page = bytearray(2048)
        for i, b in enumerate(blocks.values()):
            t4 = _tiles(b)
            off = (slots[i] - 192) * 32
            page[off:off + 64] = t4[0] + t4[1]
            page[off + 512:off + 576] = t4[2] + t4[3]
        index = {b: i for i, b in enumerate(blocks)}
        for _ in range(count):
            ticks, rec = out_frames[len(out_chr)]
            out_frames[len(out_chr)] = ticks, [(dx, dy, index[b])
                                               for dx, dy, b in rec]
            out_chr.append(bytes(page[:1024] if len(blocks) <= 8 else page))
    return out_frames, out_chr
