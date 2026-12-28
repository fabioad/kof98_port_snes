#!/usr/bin/env python3
"""Turn the arcade's Omega Rugal intro into the MSU-1 stream that plays before
the campaign's Rugal fight.

Source: assets/rugal_intro, the scene pulled out of the arcade ROMs (tiles,
pieces, and what changes in every frame; see its README).  Output: the packets
of tools/build_ending1_stream.py, read by src/engine/msu_opening.asm.

The window keeps the arcade's own size, 160x112, one pixel per pixel.  Layers
(Mode 1, BG3 on top):

    BG3        the frame around the window: white, then black
    BG1, BG2   liquid, TV noise, circuits, hand and cables, curtains, body
    OBJ        bubbles, red light, skulls, blood, debris, silhouette, eyes
    backdrop   whatever is behind everything, full-window flashes included

Nothing is loaded by the piece: each map cell, tile and sprite block has the
frames in which the window shows it, and is sent in the room vblank has left
between the last use of what it replaces and its own first use.

The circuits that light up are drawn by the arcade over the ones that pulse.
Here both share BG1, each cell with one palette or the other; the few cells
that need the two, or whose light falls on the skulls, get the light from a
sprite.
"""
import hashlib
import json
import struct
from pathlib import Path

import numpy as np

import build_ending1_stream as end1
import build_opening_stream as opn
from build_ending1_stream import canonical, colour, encode, flip, merge, packet

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets/rugal_intro"
OUT = ROOT / "assets/video/rugal_intro/rugal_intro.opn"
MANIFEST = OUT.with_name("manifest.json")
SCENE = "padrao"

W, H = 160, 112
AX, AY = 80, 48                          # the window on the arcade's screen
SX, SY = 48, 56                          # and on this one
DX, DY = SX - AX, SY - AY

BG_SLOTS, BG2_BASE = end1.BG_SLOTS, end1.BG2_BASE
OBJ_BASE, OBJ_BLOCKS = end1.OBJ_BASE, end1.OBJ_BLOCKS
SETUP = 10                               # dark packets before the first frame
LEAD = 240                               # how early an upload may go
UPLOAD = 2048                            # bytes of it per vblank
FADE = 32                                # the last picture walks to black
TILE_GAP, BLOCK_GAP = 60, 400            # frames unseen before the room is freed

FRAME, FLASH, CURTAIN = 2, 27, 73
SKULLS, SKULLS_Y = 8, 128                # where they stay while the lights run
SKIP = 72                                # a flash that stays outside the window
CIRCUIT, LIGHTS = 40, range(41, 58)
LIT, LIT_LINES = "8A", "80"

# Pieces on BG1/BG2: layer, map, first row in it, palette.
BG = {
    0: (2, "liquid_a", 0, 1), 1: (1, "liquid_b", 0, 2),
    39: (2, "gradient", 0, 2), 62: (2, "hand", 0, 4), 63: (1, "cables", 0, 5),
    75: (1, "body", 0, 7),
}
for i in range(4):                       # two pictures per map, a blank row above
    where = 1 + i // 2, i % 2 * 16 + 1
    for piece, name, pal in ((12, "noise", 1), (16, "throne", 2),
                             (28, "red_noise", 3), (32, "red_throne", 3)):
        BG[piece + i] = where[0], f"{name}{where[0]}", where[1], pal
LINE_PAL, LIT_PAL, CURTAIN_PAL = 1, 3, 6
OBJ_PAL = {"74": 0, "77": 1, "89": 2, "7B": 3, "73": 4, "8A": 5, "7A": 6,
           "7C": 0, "87": 7}


class Source:
    def __init__(self):
        codes = json.loads((SRC / "tiles/tiles.json").read_text())
        raw = np.fromfile(SRC / "tiles/tiles.crom", np.uint8).reshape(-1, 2, 32, 2)
        tiles = {}
        for code, q in zip(codes, raw):
            planes = np.stack([q[0, :, 0], q[0, :, 1], q[1, :, 0], q[1, :, 1]])
            bits = np.unpackbits(planes[:, :, None], axis=2, bitorder="little")
            half = sum(bits[i].astype(np.uint8) << i for i in range(4))
            tiles[code] = np.concatenate([half[16:], half[:16]], axis=1)
        zoom = json.loads((SRC / "tiles/zoom.json").read_text())
        self.zoom_x = [np.array([c == "1" for c in row]) for row in zoom["horizontal"]]
        self.zoom_y = {int(k, 16): bytes.fromhex(v) for k, v in zoom["vertical"].items()}
        self.art, self.line = [], []
        for p in json.loads((SRC / "sprites/montagens.json").read_text()):
            a = np.zeros((16 * max(map(len, p["colunas"])), 16 * len(p["colunas"])), np.uint8)
            lines = set()
            for cx, col in enumerate(p["colunas"]):
                for cy, t in enumerate(col):
                    if t:
                        code, line, f = t.split(":")
                        lines.add(line)
                        a[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16] = flip(tiles[code], int(f))
            assert len(lines) == 1
            self.art.append(a)
            self.line.append(lines.pop())
        self.scaled = {}

    def shrunk(self, p, zx, zy, rows):
        """A piece reduced by the arcade's zoom."""
        key = p, zx, zy, rows
        if key not in self.scaled:
            a = self.art[p][:, np.tile(self.zoom_x[zx], self.art[p].shape[1] // 16)]
            out = np.zeros((rows * 16, a.shape[1]), np.uint8)
            for n, y in enumerate(self.zoom_y[zy][:rows * 16]):
                if y < len(a):
                    out[n] = a[y]
            self.scaled[key] = out
        return self.scaled[key]

    def frames(self):
        """Every arcade frame: (pieces, {palette line: words}, backdrop)."""
        pal, back, cur = {}, 0, []
        for step in json.loads((SRC / f"cena/{SCENE}.json").read_text())["trechos"]:
            cur = step.get("pecas", cur)
            for key, v in step.get("paletas", {}).items():
                words = [int(v[i:i + 4], 16) for i in range(0, len(v), 4)]
                if key == "fundo":
                    back = words[0]
                else:
                    pal = {**pal, key: words}
            for _ in range(step["dura"]):
                yield cur, pal, back


def grid(art, pal):
    """{(row, col): (tile, flip, palette)} for the 8x8 cells with something."""
    out = {}
    for r in range(0, art.shape[0], 8):
        for c in range(0, art.shape[1], 8):
            px = art[r:r + 8, c:c + 8]
            if px.any():
                out[r // 8, c // 8] = *canonical(px), pal
    return out


class Stage:
    """What each arcade frame puts on each SNES layer."""

    def __init__(self, src):
        self.src = src
        self.cells = {p: grid(src.art[p], pal) for p, (_, _, _, pal) in BG.items()}
        self.cells["curtain"] = grid(np.ones((H, W), np.uint8), CURTAIN_PAL)
        self.blocks = {}
        lines = src.art[CIRCUIT]
        self.cells[CIRCUIT, None] = grid(lines, LINE_PAL)
        self.lit = {}
        top = AY + 96                    # row of the circuit where the lights are
        skulls = np.zeros_like(lines)
        y = SKULLS_Y + 96
        skulls[y:, :src.art[SKULLS].shape[1]] = src.art[SKULLS][:len(lines) - y]
        for p in LIGHTS:
            art = src.art[p]
            light = np.zeros_like(lines)
            # Three reds and black; before they glow the first is all black.
            shade = np.minimum(art, 4) if src.line[p] == LIT else (art > 0) * np.uint8(4)
            light[top:top + art.shape[0], :art.shape[1]] = shade
            cells, extra = grid(np.where(light, 0, lines), LINE_PAL), []
            for at, (raw, f, _) in grid(light, LIT_PAL).items():
                y, x = at[0] * 8, at[1] * 8
                over = (light[y:y + 8, x:x + 8] > 0) & (skulls[y:y + 8, x:x + 8] > 0)
                if at in cells or over.any():
                    px = np.zeros((16, 16), np.uint8)
                    px[:8, :8] = np.frombuffer(raw, np.uint8).reshape(8, 8)
                    extra.append((x, y - top, px.tobytes(), f))
                else:
                    cells[at] = raw, f, LIT_PAL
            self.cells[CIRCUIT, p] = cells
            self.lit[p] = extra

    def split(self, key, art):
        """A piece as 16x16 sprites: [(x, y, tile, flip)]."""
        if key not in self.blocks:
            h, w = (-(-n // 16) * 16 for n in art.shape)
            full = np.zeros((h, w), np.uint8)
            full[:art.shape[0], :art.shape[1]] = art
            self.blocks[key] = [(x, y, *canonical(full[y:y + 16, x:x + 16]))
                                for y in range(0, h, 16) for x in range(0, w, 16)
                                if full[y:y + 16, x:x + 16].any()]
        return self.blocks[key]

    def frame(self, pieces, pal, back):
        """-> layers {n: (cells, map, row, x, y)}, sprites back to front,
        palettes {CGRAM index: words}, backdrop, frame colour."""
        src, layers, obj, colours = self.src, {}, [], {}
        light = next((p for p, *_ in pieces if p in LIGHTS), None)
        order = [p for p, *_ in pieces]
        behind = {p for i, p in enumerate(order)
                  if any(q in BG or q in (CIRCUIT, CURTAIN) for q in order[i + 1:])
                  and not any(q in BG or q in (CIRCUIT, CURTAIN) for q in order[:i])}
        for i, (p, x, y, *zoom) in enumerate(pieces):
            line = src.line[p]
            if p == FLASH:
                assert i == 0
                back = pal[line][14]
                continue
            if p in (FRAME, SKIP) or y >= AY + H or y + len(src.art[p]) <= AY:
                continue
            if p == CURTAIN:
                assert pal[line][14] == 0
                n = 1 if y < AY - 40 or y < 54 else 2
                assert n not in layers
                layers[n] = "curtain", f"curtain{n}", 0, AX, y
                colours[CURTAIN_PAL * 16 + 1] = [0]
            elif p == CIRCUIT:
                assert light is None or (x, y) == (AX, -96)
                layers[1] = (CIRCUIT, light), "circuit", 0, x, y
                colours[LINE_PAL * 16 + 1] = pal[line]
                if light is not None:
                    colours[LIT_PAL * 16 + 1] = (pal.get(LIT, [0] * 15)[:3] + [0])
            elif p in LIGHTS:
                assert (x, y) == (AX, AY)
                assert all(b == SKULLS_Y for q, _, b, *_ in pieces if q == SKULLS)
                if LIT in pal:
                    assert not any(pal[LIT][3:])
                for bx, by, raw, f in self.lit[p]:
                    obj.append((x + bx, y + by, raw, f, OBJ_PAL[LIT], 3, 8))
                colours[128 + OBJ_PAL[LIT] * 16 + 1] = pal.get(LIT, [0] * 15)[:3] + [0]
            elif p in BG:
                n, name, row, slot = BG[p]
                assert n not in layers
                layers[n] = p, name, row, x, y
                colours[slot * 16 + 1] = pal[line]
            else:
                art = src.shrunk(p, *zoom) if zoom else src.art[p]
                for bx, by, raw, f in self.split((p, *zoom), art):
                    if AX - 16 < x + bx < AX + W and AY - 16 < y + by < AY + H:
                        obj.append((x + bx, y + by, raw, f, OBJ_PAL[line],
                                    1 if p in behind else 3, 16))
                colours[128 + OBJ_PAL[line] * 16 + 1] = pal[line]
        edge = pal["EF"][0] if FRAME in order else back
        return layers, obj, colours, back, edge


def in_window(cells, row, x, y):
    """[(map cell, value)]: everything the window shows of a BG piece."""
    out = []
    for r in range((AY - y) // 8, -(-(AY + H - y) // 8)):
        for c in range((AX - x) // 8, -(-(AX + W - x) // 8)):
            out.append(((r + row) % 32 * 32 + c % 32, cells.get((r, c), 0)))
    return out


def spans(times, gap):
    """Merge [(first, last)] whose holes are shorter than gap."""
    out = []
    for a, b in sorted(times):
        if out and a - out[-1][1] <= gap:
            out[-1][1] = max(out[-1][1], b)
        else:
            out.append([a, b])
    return out


class TilePool:
    """BG tile numbers, each busy until some frame.  BG1 cannot reach the last
    ones nor BG2 the first: each layer takes first what the other cannot use."""

    def __init__(self):
        self.free = [1 << 30 if i in (0, BG2_BASE) else 0 for i in range(BG_SLOTS)]

    def take(self, n, first, last):
        reach = range(1024) if n == 1 else range(BG2_BASE, min(BG_SLOTS, BG2_BASE + 1024))
        shared = range(BG2_BASE, 1024)
        ok = [i for i in reach if self.free[i] <= first]
        assert ok, f"frame {first}: no room for a BG{n} tile"
        slot = min(ok, key=lambda i: (i in shared, max(self.free[i], first - LEAD)))
        ready, self.free[slot] = self.free[slot], last
        return slot, ready


class Slots:
    """Allocated room: where a thing is at some frame."""

    def __init__(self):
        self.at = {}

    def add(self, key, first, last, slot):
        self.at.setdefault(key, []).append((first, last, slot))

    def find(self, key, t):
        return next(s for a, b, s in self.at[key] if a <= t < b)


def plan(stage, frames):
    """Place everything in VRAM -> upload jobs and the lookup tables."""
    jobs, seen, views = [], {}, {}

    def job(first, ready, addr, data):
        assert ready <= first
        jobs.append(dict(due=first, ready=max(ready, first - LEAD), addr=addr, data=data))

    demand, tiles, blocks = {}, {}, {}
    for t, (layers, obj, *_) in enumerate(frames):
        for n, (cells, name, row, x, y) in layers.items():
            key = cells, name, x, y
            if key not in seen:
                seen[key] = in_window(stage.cells[cells], row, x, y)
            for cell, value in seen[key]:
                runs = demand.setdefault((name, n), {}).setdefault(cell, [])
                if runs and runs[-1][0] == value:
                    runs[-1][2] = t + 1
                else:
                    assert not runs or runs[-1][2] <= t, (name, cell, t)
                    runs.append([value, t, t + 1])
        for _, _, raw, *_ in obj:
            blocks.setdefault(raw, []).append((t, t + 1))

    for (name, n), cells in demand.items():
        for runs in cells.values():
            for value, first, last in runs:
                if value:
                    tiles.setdefault((n, value[0]), []).append((first, last))
    pool, where = TilePool(), Slots()
    todo = [(a, b, key) for key, times in tiles.items() for a, b in spans(times, TILE_GAP)]
    for first, last, (n, raw) in sorted(todo):
        base = BG2_BASE if n == 2 else 0
        slot, ready = pool.take(n, first, last)
        where.add((n, raw), first, last, slot - base)
        job(first, ready, slot * 16, encode(np.frombuffer(raw, np.uint8).reshape(8, 8)))

    maps, cells_at = end1.Pool(len(end1.MAPS)), {}
    life = sorted((min(r[0][1] for r in cells.values()), max(r[-1][2] for r in cells.values()), key)
                  for key, cells in demand.items())
    for first, last, (name, n) in life:
        (m, free), = maps.take(1, first, last, range(len(end1.MAPS)))
        cells_at[name] = end1.MAPS[m]
        rows = {}
        for cell, runs in sorted(demand[name, n].items()):
            ready = free
            for value, a, b in runs:
                word = 0
                if value:
                    raw, f, pal = value
                    word = where.find((n, raw), a) | pal << 10 | f << 14
                rows.setdefault((cell // 32, a), []).append((cell, ready, word))
                ready = b
        for (_, a), row in rows.items():
            run = []
            for cell, ready, word in row + [(-1, 0, 0)]:
                if run and cell != run[-1][0] + 1:
                    job(a, max(r for _, r, _ in run), end1.MAPS[m] + run[0][0],
                        struct.pack(f"<{len(run)}H", *(w for *_, w in run)))
                    run = []
                run.append((cell, ready, word))

    pool, sprites = end1.Pool(OBJ_BLOCKS), Slots()
    todo = [(a, b, raw) for raw, times in blocks.items() for a, b in spans(times, BLOCK_GAP)]
    for first, last, raw in sorted(todo):
        (slot, ready), = pool.take(1, first, last, range(OBJ_BLOCKS))
        tile = slot // 8 * 32 + slot % 8 * 2
        sprites.add(raw, first, last, tile)
        px = np.frombuffer(raw, np.uint8).reshape(16, 16)
        for half in (0, 1):
            row = px[half * 8:half * 8 + 8]
            job(first, ready, OBJ_BASE + (tile + half * 16) * 16,
                encode(row[:, :8]) + encode(row[:, 8:]))
    return jobs, cells_at, sprites


def table(obj, sprites, t):
    """The 544 bytes of OAM.  First in the table is in front."""
    low, high = bytearray(), bytearray(32)
    count, width = np.zeros(256, int), np.zeros(256, int)
    for x, y, raw, f, pal, prio, size in reversed(obj):
        tile, n = sprites.find(raw, t), len(low) // 4
        low += bytes((x + DX & 255, y + DY & 255, tile & 255,
                      f << 6 | prio << 4 | pal << 1 | tile >> 8))
        high[n >> 2] |= ((size == 16) * 2 | (x + DX < 0)) << (n & 3) * 2
        count[y + DY:y + DY + size] += 1
        width[y + DY:y + DY + size] += size // 8
    assert len(low) <= 512, f"frame {t}: {len(low) // 4} sprites"
    assert count.max() <= 32 and width.max() <= 34, \
        f"frame {t}: {count.max()} sprites, {width.max()} tiles on a line"
    return bytes(low.ljust(512, b"\xe0") + high)


def records(src):
    stage = Stage(src)
    memo, frames = {}, []
    for pieces, pal, back in src.frames():
        key = id(pieces), id(pal), back
        if key not in memo:
            memo[key] = stage.frame(pieces, pal, back), pieces, pal
        frames.append(memo[key][0])
    jobs, cells_at, sprites = plan(stage, frames)
    jobs.sort(key=lambda j: (j["due"], j["addr"]))
    picture = end1.frame_layer()
    m = np.frombuffer(picture, "<u2").copy()
    assert (m[SY // 8 * 32 + SX // 8] & 1023) == end1.FRAME_TILE
    boot = [(end1.FRAME_MAP + i // 2, picture[i:i + 1024]) for i in (0, 1024)]
    boot += [(0, bytes(32)), (BG2_BASE * 16, bytes(32))]
    first = [(0x2C, 0), (0x01, 0x03), (0x05, 0x09), (0x09, end1.FRAME_MAP >> 8),
             (0x0B, 0x10), (0x0C, 0x05), (0x11, 0), (0x11, 0),
             (0x12, 0xFF), (0x12, 0xFF)]
    recs = [([boot[0], *boot[2:]], [(1, b"\0\0")], [], first), ([boot[1]], [], [], [])]
    pal_now, reg_now = [0] * 256, {"tm": 0}
    oam_now = bytearray(b"\xe0" * 512 + bytes(32))
    busiest = 0
    for t in range(len(recs) - SETUP, len(frames)):
        regs, cgram, want, new = [], {}, {}, bytes(oam_now)
        if t >= 0:
            layers, obj, colours, back, edge = frames[t]
            on = 0x04 | (0x10 if obj else 0)
            for n, (_, name, row, x, y) in layers.items():
                on |= n
                want[0x06 + n] = cells_at[name] >> 8
                want[0x0B + 2 * n] = -x - DX & 0x3FF
                want[0x0C + 2 * n] = row * 8 - y - DY - 1 & 0x3FF
            want["tm"] = on
            cgram = {0: colour(back), 1: colour(edge)}
            for at, words in colours.items():
                cgram.update((at + i, colour(w)) for i, w in enumerate(words))
            new = table(obj, sprites, t)
        for reg, v in want.items():
            if reg_now.get(reg) == v:
                continue
            reg_now[reg] = v
            if reg == "tm":
                regs.append((0x2C, v))
            elif reg < 0x0D:
                regs.append((reg, v))
            else:
                regs += [(reg, v & 255), (reg, v >> 8)]
        runs = []
        for i in sorted(i for i, v in cgram.items() if pal_now[i] != v):
            pal_now[i] = cgram[i]
            if runs and i - runs[-1][1] <= 32:
                runs[-1][1] = i
            else:
                runs.append([i, i])
        colours = [(a, struct.pack(f"<{b - a + 1}H", *pal_now[a:b + 1])) for a, b in runs]
        sprite = []
        for lo, hi, unit in ((0, 512, 4), (512, 544, 2)):
            diff = [i for i in range(lo, hi) if new[i] != oam_now[i]]
            if diff:
                a, b = diff[0] // unit * unit, (diff[-1] // unit + 1) * unit
                sprite.append((a, new[a:b]))
        oam_now[:] = new
        # What this frame shows for the first time has to go; the rest fills up.
        _, cost = packet([], colours, sprite, regs)
        send, size = [], 0
        for j in jobs:
            must = j["due"] <= t
            if j["due"] > t + LEAD or size >= UPLOAD and not must:
                break
            if j["ready"] > t:
                continue
            room = (261 - opn.START) * opn.LINE - cost - (size + len(j["data"])) * opn.BYTE
            parts = merge([(k["addr"], k["data"]) for k in send + [j]])
            if room < opn.RUN * len(parts):
                assert not must, f"frame {t}: {j['due']} does not fit"
                break
            assert j["due"] >= t, f"frame {t}: upload for {j['due']}"
            send.append(j)
            size += len(j["data"])
        gone = {id(j) for j in send}
        jobs = [j for j in jobs if id(j) not in gone]
        busiest = max(busiest, size)
        recs.append((merge([(j["addr"], j["data"]) for j in send]), colours, sprite, regs))
    assert not jobs, f"{len(jobs)} uploads never went"
    shown = sorted({i // 16 * 16 for i in cgram})
    for k in range(FADE):
        dim = [sum((v >> s & 31) * (FADE - 1 - k) // FADE << s for s in (0, 5, 10))
               for v in pal_now]
        recs.append(([], [(a, struct.pack("<16H", *dim[a:a + 16])) for a in shown], [], []))
    return recs, len(frames), busiest


def build():
    recs, count, busiest = records(Source())
    recs, added = end1.paced(recs)
    data, ends, lines = bytearray(), [], []
    for rec in recs:
        body, cost = packet(*rec)
        need = -(-cost // opn.LINE)
        lines.append(opn.START + need)
        raw = struct.pack("<HH", 4 + len(body), max(opn.START, 261 - need)) + body
        room = opn.RING - len(data) % opn.RING
        if len(raw) > room:
            data += b"\xff\xff" + bytes(room - 2)
        data += raw
        ends.append(len(data))
    data += b"\0\0"
    data += bytes(-len(data) % opn.CHUNK)
    chunks = len(data) // opn.CHUNK
    assert max(lines) <= 261, f"a packet ends on line {max(lines)}"
    assert opn.simulate(ends, chunks) == 0, "the ring runs dry without any stall"
    worst = next(n for n in range(1, 60) if any(
        opn.simulate(ends, chunks, n, t) for t in range(0, len(ends), 3)))
    head = opn.MAGIC + struct.pack("<III", len(recs), chunks, opn.DATA)
    return head + bytes(opn.DATA - len(head)) + data, dict(
        packets=len(recs), set_up_packets=SETUP, arcade_frames=count,
        fade_packets=FADE, pacing_packets=added, chunks=chunks,
        most_upload_bytes=busiest, worst_end_line=max(lines),
        stall_ticks_absorbed=worst - 1)


def main():
    blob, info = build()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(blob)
    MANIFEST.write_text(json.dumps(dict(
        format="KOFOPN1", file=OUT.relative_to(ROOT).as_posix(),
        source=SRC.relative_to(ROOT).as_posix() + f"/cena/{SCENE}.json",
        bytes=len(blob), sha256=hashlib.sha256(blob).hexdigest(), **info),
        indent=2) + "\n")
    print(f"{OUT.relative_to(ROOT)}: {len(blob)} bytes, {info}")


if __name__ == "__main__":
    main()
