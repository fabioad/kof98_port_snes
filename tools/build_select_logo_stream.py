#!/usr/bin/env python3
"""Turn the arcade's THE KING OF FIGHTERS into the stream shown before the select.

Source: assets/arcade_hud/the_king_of_fighters, clip `completa` (extracted by
tools/kof98_re/hud_extract.py): every frame from the first light on the blue to
the faces in the white flash.  Output: the packet format of the opening
(tools/build_opening_stream.py), played at 60 fps by src/engine/msu_opening.asm.

The arcade's 320 columns become 256, which is the same picture on a 4:3 screen;
the 224 lines stay as they are.  Mode 1, BG3 on top:

    BG2        the blue background: a still map, all its light is in the palette
    BG1        the letters while they slide and rest; the faces of the last frame
    BG3        the letters while they shrink, then the grid growing (2bpp, three
               colours per tile out of eight palettes)
    backdrop   black, and white for the flash

The letters slide 20 arcade pixels per frame, 16 here: exactly two tiles, so
their tiles are sent once.  What changes shape gets its own tiles and map, sent
ahead of time in the room each vblank has left.

VRAM (words): $0000 BG1 tiles, $21F0 BG2 tiles, $2400-$3FFF maps, $4000 BG3.
"""
import hashlib
import json
import struct
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/kof98_re")]
import build_opening_stream as opn  # noqa: E402
from hud_extract import Pacote, rgb  # noqa: E402

SRC, CLIP = ROOT / "assets/arcade_hud", "completa"
OUT = ROOT / "assets/video/select_title/select_title.opn"
MANIFEST = OUT.with_name("manifest.json")

BACK, LETTERS, GRID, BEHIND = 0x80, 0x50, 0x54, 0xFF   # arcade palette lines
BG1_TILES, BG2_TILES, BG3_TILES = 0x0000, 0x2000, 0x4000
BG2_MAP, BG1_MAPS = 0x2400, (0x2800, 0x2C00)
BG3_MAPS = (0x3000, 0x3400, 0x3800, 0x3C00)
BG2_FIRST = 31                           # BG1 may use the tiles before it
BG2_PAL, BG1_PAL = 2, 3                  # 0 and 1 hold the BG3 palettes
REST = 39                                # frame in which the letters start to shrink
FIRST = 5                                # the clip opens with five black frames:
#                                          without them the announcer comes in on
#                                          the same picture as in the arcade
UPLOAD = 2560                            # bytes sent ahead of time per vblank


def squeeze(img, on):
    """320 -> 256 columns, each the average of the 1.25 it covers.

    -> colours, and whether at least half of the pixel is drawn."""
    acc, cover = np.zeros((224, 256, 3)), np.zeros((224, 256))
    for x in range(256):
        a, b = x * 1.25, x * 1.25 + 1.25
        for c in range(int(a), int(np.ceil(b))):
            w = min(b, c + 1) - max(a, c)
            acc[:, x] += w * img[:, c] * on[:, c, None]
            cover[:, x] += w * on[:, c]
    return acc / np.maximum(cover, 1e-9)[..., None], cover >= 0.625


def redither(index):
    """The arcade's 15-step dithered ramp, dithered again for 256 columns."""
    ramp = np.convolve(np.pad((index[0] + index[1]) / 2.0, 2, "edge"),
                       (0.125, 0.25, 0.25, 0.25, 0.125), "valid")
    at = np.interp((np.arange(256) + 0.5) * 1.25 - 0.5, np.arange(320), ramp)
    bayer = np.array([[0.125, 0.625], [0.875, 0.375]])
    level = np.tile(bayer, (112, 128))
    return np.clip(np.floor(at + level), 1, 15).astype(np.uint8)


def word(c):
    r, g, b = np.round(np.asarray(c, float) * 31 / 255).astype(int)
    return int(r | g << 5 | b << 10)


def kmeans(px, k):
    """k colours for the pixels px (n x 3), without any randomness."""
    px, n = np.unique(np.round(px), axis=0, return_counts=True)
    if len(px) <= k:
        return np.concatenate([px, np.repeat(px[-1:], k - len(px), 0)])
    order = np.argsort(px @ (0.3, 0.59, 0.11), kind="stable")
    cut = np.searchsorted(np.cumsum(n[order]), (np.arange(k) + 0.5) / k * n.sum())
    centre = px[order][cut].astype(float)
    for _ in range(40):
        near = ((px[:, None] - centre) ** 2).sum(-1).argmin(1)
        new = np.array([np.average(px[near == i], axis=0, weights=n[near == i])
                        if (near == i).any() else centre[i] for i in range(k)])
        if np.allclose(new, centre):
            break
        centre = new
    return centre


def share(tiles, pals, colours):
    """Split the tiles (rgb, drawn) among `pals` palettes of `colours` colours.

    -> palettes, and for each tile (palette, 8 x 8 indices)."""
    sets = [t[on] for t, on in tiles]
    mean = np.array([s.mean(0) for s in sets])
    spread = np.array([s.std(0).sum() for s in sets])
    order = np.lexsort((mean @ (0.3, 0.59, 0.11), np.round(spread / 12)))
    group = np.empty(len(sets), int)
    group[order] = np.arange(len(sets)) * pals // len(sets)
    palette = np.zeros((pals, colours, 3))

    def errors():
        return np.array([[((s[:, None] - p) ** 2).sum(-1).min(1).sum() for p in palette]
                         for s in sets])
    for _ in range(25):
        for g in range(pals):
            if (group == g).any():
                palette[g] = np.round(kmeans(np.concatenate(
                    [sets[i] for i in np.nonzero(group == g)[0]]), colours)
                    * 31 / 255) * 255 / 31
        new = errors().argmin(1)
        if (new == group).all():
            break
        group = new
    out = []
    for (t, on), g in zip(tiles, group):
        px = ((t[:, :, None] - palette[g]) ** 2).sum(-1).argmin(-1) + 1
        out.append((int(g), (px * on).astype(np.uint8)))
    return palette, out


def flips(px):
    """The stored orientation of a tile and the flip bits that give it back."""
    return min((a.tobytes(), f) for f, a in enumerate(
        (px, px[:, ::-1], px[::-1], px[::-1, ::-1])))


def encode(raw, planes):
    px, out = np.frombuffer(raw, np.uint8).reshape(8, 8), bytearray()
    for lo in range(0, planes, 2):
        for row in px:
            out += bytes(int(np.packbits(row >> p & 1)[0]) for p in (lo, lo + 1))
    return bytes(out)


class Shape:
    """One foreground picture: BG1 or BG3, and the frames that show it."""

    def __init__(self, layer, key, colours, on):
        self.layer, self.key, self.colours, self.on = layer, key, colours, on
        self.first = self.last = 0
        self.cells = {}                  # (row, col) -> (raw tile, flip, palette)

    def cut(self):
        for r in range(28):
            for c in range(32):
                at = np.s_[r * 8:r * 8 + 8, c * 8:c * 8 + 8]
                if self.on[at].any():
                    yield (r, c), (self.colours[at], self.on[at])


def load():
    """-> background indices, background colours per frame, shapes, frames."""
    clip = Pacote(str(SRC), "the_king_of_fighters").clipe(CLIP)
    back = next(im for t, _, im, _ in Pacote(
        str(SRC), "the_king_of_fighters").clipe("fundo") if im.any())
    shapes, frames, known = [], [], {}
    for t, n, im, pal in clip:
        t -= FIRST
        if t + n <= 0:
            continue
        assert t >= 0
        line, seen = im >> 4, rgb(pal)
        on = (line != BACK) & (line != BEHIND) & (im > 0)
        shape = None
        if on.any():
            lines = set(np.unique(line[on]).tolist())
            key = np.where(on, im, 0).tobytes()
            if key not in known:
                sliding = lines == {LETTERS} and t < REST
                faces = not lines <= {LETTERS, GRID}
                known[key] = Shape(1 if sliding or faces else 3,
                                   "faces" if faces else "grid" if lines == {GRID}
                                   else "letters", *squeeze(rgb(pal[im]), on))
                known[key].first = t
                shapes.append(known[key])
            shape = known[key]
            shape.last = t + n
        solid = None                     # the grid turns black, then white
        if shape and shape.key == "grid":
            used = {int(v) for v in np.unique(pal[im[on]])}
            solid = word(seen[im[on][0]]) if len(used) == 1 else None
        blue = [word(c) for c in seen[BACK * 16 + 1:BACK * 16 + 16]]
        for _ in range(n):
            frames.append(dict(shape=shape, solid=solid, blue=blue,
                               back=(line == BACK).any(), sky=word(seen[4095])))
    return redither(back[:2] & 15), shapes, frames


def colour_shapes(shapes):
    """Reduce every shape to SNES palettes.  -> {key: CGRAM entries}."""
    pals = {}
    for name, layer, count, colours in (("rest", 1, 1, 15), ("letters", 3, 8, 3),
                                        ("grid", 3, 8, 3), ("faces", 1, 8, 15)):
        group = [s for s in shapes if s.layer == layer and s.key == (
            "letters" if name == "rest" else name)]
        cuts = [(s, at, t) for s in group for at, t in s.cut()]
        # A tile seen many times weighs once: they repeat in every frame.
        unique, index = {}, []
        for _, _, (c, on) in cuts:
            k = np.round(c * on[..., None]).astype(np.uint8).tobytes() + on.tobytes()
            index.append(unique.setdefault(k, (len(unique), (c, on)))[0])
        palette, done = share([t for _, t in unique.values()], count, colours)
        for (s, at, _), i in zip(cuts, index):
            g, px = done[i]
            raw, f = flips(px)
            s.cells[at] = raw, f, BG1_PAL if name == "rest" else g
        step = 16 if layer == 1 else 4
        first = BG1_PAL if name == "rest" else 0
        pals[name] = {(first + g) * step + 1 + i: word(c)
                      for g, p in enumerate(palette) for i, c in enumerate(p)}
    return pals


class Slots:
    """Numbered tiles or maps, each busy until some frame."""

    def __init__(self, n, reserved=()):
        self.free = [1 << 30 if i in reserved else 0 for i in range(n)]
        self.known = {}                  # raw tile -> (slot, busy until)

    def place(self, raws, first, last, window):
        """Slots for these tiles inside `window`: {raw: slot}, [(raw, slot, ready)]."""
        old = {r: self.known[r][0] for r in raws if r in self.known
               and self.known[r][1] >= first and self.known[r][0] in window}
        new = [r for r in raws if r not in old]
        busy = set(old.values())
        ok = sorted((i for i in window if self.free[i] <= first and i not in busy),
                    key=lambda i: (self.free[i], i))[:len(new)]
        if len(ok) < len(new):
            return None
        jobs = [(r, i, self.free[i]) for r, i in zip(new, sorted(ok))]
        return {**old, **{r: i for r, i, _ in jobs}}, jobs

    def commit(self, placed, last):
        for raw, i in placed.items():
            self.free[i] = max(self.free[i] if self.free[i] < 1 << 30 else 0, last)
            self.known[raw] = i, last


def plan(shapes):
    """Give every shape its tiles and map.  -> upload jobs."""
    jobs = []
    pools = {1: Slots(512 + BG2_FIRST, (0,)), 3: Slots(2048, (0, 512, 1024))}
    maps = {1: [[0, a, b""] for a in BG1_MAPS],
            3: [[0, a, b""] for a in BG3_MAPS]}
    for s in shapes:
        pool, planes = pools[s.layer], 4 if s.layer == 1 else 2
        raws = list(dict.fromkeys(raw for raw, _, _ in s.cells.values()))
        best = None
        for base in (0,) if s.layer == 1 else (0, 512, 1024):
            size = len(pool.free) if s.layer == 1 else 1024
            got = pool.place(raws, s.first, s.last, range(base, base + size))
            if got:
                score = sum(16 + ready for _, _, ready in got[1])
                if best is None or score < best[0]:
                    best = score, base, got
        assert best, f"frame {s.first}: no room for {len(raws)} tiles"
        _, s.base, (where, new) = best
        pool.commit(where, s.last)
        tiles = BG1_TILES if s.layer == 1 else BG3_TILES
        for raw, slot, ready in new:
            jobs.append(dict(due=s.first, ready=ready, addr=tiles + slot * planes * 4,
                             data=encode(raw, planes)))
        cells = np.zeros((32, 32), "<u2")
        for (r, c), (raw, f, pal) in s.cells.items():
            cells[r, c] = where[raw] - s.base | pal << 10 | 1 << 13 | f << 14
        # The map page idle the longest, and only the rows that differ in it.
        page = min(maps[s.layer], key=lambda m: m[0])
        assert page[0] <= s.first, f"frame {s.first}: no map page"
        data = cells.tobytes()
        for r in range(28):
            if data[r * 64:r * 64 + 64] != page[2][r * 64:r * 64 + 64]:
                jobs.append(dict(due=s.first, ready=page[0], addr=page[1] + r * 32,
                                 data=data[r * 64:r * 64 + 64]))
        s.map, page[0], page[2] = page[1], s.last, data
    return jobs


def packet(vram, cgram, regs):
    cost = opn.BASE + opn.REG * len(regs)
    cost += sum(opn.RUN + opn.BYTE * len(d) for _, d in (*vram, *cgram))
    return opn.packet(vram, cgram, regs)[0], cost


def merge(runs):
    out = []
    for addr, data in sorted(runs):
        if out and out[-1][0] + len(out[-1][1]) // 2 == addr:
            out[-1][1] += data
        else:
            out.append([addr, bytearray(data)])
    return [(a, bytes(d)) for a, d in out]


def background(index):
    """BG2: (tiles, map) with a handful of tiles and no repeats sent."""
    seen, cells = {}, np.zeros((32, 32), "<u2")
    for c in range(32):
        raw, f = flips(index[:8, c * 8:c * 8 + 8])
        cells[:, c] = BG2_FIRST + seen.setdefault(raw, len(seen)) | BG2_PAL << 10 | f << 14
    assert BG2_FIRST + len(seen) <= 64
    return b"".join(encode(r, 4) for r in seen), cells.tobytes()


def records():
    index, shapes, frames = load()
    pals = colour_shapes(shapes)
    jobs = plan(shapes)
    tiles, cells = background(index)
    empty = [(BG1_TILES, bytes(32))] + [(BG3_TILES + b * 8, bytes(16))
                                        for b in (0, 512, 1024)]
    # One set-up packet with every layer off, then one packet per frame.
    first = [(0x2C, 0), (0x05, 0x09), (0x08, BG2_MAP >> 8),
             (0x0B, BG2_TILES >> 8 | BG1_TILES >> 12)]
    for bg in (1, 2, 3):                 # line 0 is never drawn
        first += [(0x0C + 2 * bg, 0xFF), (0x0C + 2 * bg, 0xFF)]
    recs = [([*empty, (BG2_TILES + BG2_FIRST * 16, tiles), (BG2_MAP, cells)], [(0, b"\0\0")], first)]
    lead = len(recs)
    jobs.sort(key=lambda j: (j["due"], j["addr"]))
    colours_now, reg_now = [None] * 128, {0x2C: 0}
    for t, f in enumerate(frames):
        s, want, regs = f["shape"], {0: f["sky"]}, {}
        layers = 2 * f["back"]
        if f["back"]:
            want.update({BG2_PAL * 16 + 1 + i: c for i, c in enumerate(f["blue"])})
        # Sent with the first frame that needs them; the flash gives the faces'
        # eight palettes a vblank of their own.
        if s and s.key != "faces" and (f["back"] or f["solid"] != f["sky"]):
            layers |= 1 if s.layer == 1 else 4
            entries = pals["rest" if s.layer == 1 else s.key]
            want.update({i: c if f["solid"] is None else f["solid"]
                         for i, c in entries.items()})
        elif s and s.key == "faces":
            layers |= 1
        nxt = frames[t + 1]["shape"] if t + 1 < len(frames) else None
        if not layers and nxt and nxt.key == "faces" or s and s.key == "faces":
            want.update(pals["faces"])
        if layers & 1:
            regs[0x07] = s.map >> 8
        if layers & 4:
            regs[0x09] = s.map >> 8
            regs[0x0C] = BG3_TILES + s.base * 8 >> 12
        regs[0x2C] = layers
        regs = [(r, v) for r, v in regs.items() if reg_now.get(r) != v]
        reg_now.update(regs)
        change, runs = [i for i, c in sorted(want.items()) if colours_now[i] != c], []
        for i in change:
            colours_now[i] = want[i]
            if runs and i - runs[-1][1] <= 16:
                runs[-1][1] = i
            else:
                runs.append([i, i])
        cgram = [(a, struct.pack(f"<{b - a + 1}H", *(c or 0 for c in colours_now[a:b + 1])))
                 for a, b in runs]
        # Uploads, the most urgent first, in the room this vblank has left.
        _, cost = packet([], cgram, regs)
        room = (261 - opn.START) * opn.LINE - cost
        send, end, size = [], None, 0
        for j in jobs:
            if j["ready"] > t:
                continue
            price = opn.BYTE * len(j["data"]) + opn.RUN * (j["addr"] != end)
            if price > room or size + len(j["data"]) > UPLOAD:
                break
            room, size, end = room - price, size + len(j["data"]), j["addr"] + len(j["data"]) // 2
            send.append(j)
        gone = {id(j) for j in send}
        jobs = [j for j in jobs if id(j) not in gone]
        late = [j for j in jobs if j["due"] <= t]
        assert not late, f"frame {t}: {sum(len(j['data']) for j in late)} bytes late"
        recs.append((merge([(j["addr"], j["data"]) for j in send]), cgram, regs))
    assert not jobs
    return recs, lead


def build():
    recs, lead = records()
    frames = len(recs) - lead
    arcade = {id(r) for r in recs}
    recs, added = opn.paced(recs)
    pacing = [i for i, r in enumerate(recs) if id(r) not in arcade]
    assert len(pacing) == added
    data, ends, lines, heavy = bytearray(), [], [], 0
    for rec in recs:
        raw, cost = packet(*rec)
        heavy = max(heavy, len(raw))
        lines.append(opn.START + -(-cost // opn.LINE))
        room = opn.RING - len(data) % opn.RING
        if len(raw) > room:
            data += b"\xff\xff" + bytes(room - 2)
        data += raw
        ends.append(len(data))
    data += b"\0\0"
    data += bytes(-len(data) % opn.CHUNK)
    chunks = len(data) // opn.CHUNK
    assert max(lines) <= 261, max(lines)
    assert opn.simulate(ends, chunks) == 0, "the ring runs dry without any stall"
    worst = next(n for n in range(1, 60) if any(
        opn.simulate(ends, chunks, n, t) for t in range(len(ends))))
    head = opn.MAGIC + struct.pack("<III", len(recs), chunks, opn.DATA)
    return head + bytes(opn.DATA - len(head)) + data, dict(
        packets=len(recs), set_up_packets=lead, arcade_frames=frames,
        pacing_packets=pacing, chunks=chunks, worst_end_line=max(lines),
        largest_packet=heavy, stall_ticks_absorbed=worst - 1)


def main():
    blob, info = build()
    OUT.write_bytes(blob)
    MANIFEST.write_text(json.dumps(dict(
        format="KOFOPN1", file=OUT.relative_to(ROOT).as_posix(),
        source=f"assets/arcade_hud/the_king_of_fighters/animacao/{CLIP}.json",
        bytes=len(blob), sha256=hashlib.sha256(blob).hexdigest(), **info),
        indent=2) + "\n")
    print(f"{OUT.relative_to(ROOT)}: {len(blob)} bytes, {info}")


if __name__ == "__main__":
    main()
