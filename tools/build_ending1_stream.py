#!/usr/bin/env python3
"""Turn the arcade's Rugal ending into the MSU-1 stream that plays as ending1.

Source: assets/ending_frames/ending_001_arcade, the scene pulled out of the
arcade ROMs (tiles, pieces, and what changes in every frame; see its README).
Output: the packet format of the opening (tools/build_opening_stream.py), read
by src/engine/msu_opening.asm, with one addition: a CGRAM run whose index word
has bit 15 set goes to OAM instead, at the byte offset in the low bits.

The picture keeps the arcade's own size, 160x112, one pixel per pixel, in the
middle of the screen.  Every piece has a single 15-colour palette, so it maps
to an SNES palette with no loss.  Layers (Mode 1, BG3 on top):

    BG3        black frame that hides whatever leaves the window
    BG1, BG2   the large pieces, moved with the scroll registers
    OBJ        debris, detonator, clock digits, far Rugal, helicopter
    backdrop   the full-window flash colour

VRAM (words): $0000 BG tiles (BG1 counts from $0000, BG2 from $1000),
$4800/$4C00/$5400/$5800/$5C00 maps, $5000 BG3, $6000 OBJ.

Tiles and maps are sent ahead of time, in the room each vblank has left.
"""
import hashlib
import json
import struct
from pathlib import Path

import numpy as np

import build_opening_stream as opn

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets/ending_frames/ending_001_arcade"
OUT = ROOT / "assets/video/ending1/ending1.opn"
MANIFEST = OUT.with_name("manifest.json")
SCENE = "americana"

W, H = 160, 112
AX, AY = 80, 32                          # the window on the arcade's screen
SX, SY = 48, 56                          # and on this one
DX, DY = SX - AX, SY - AY

BG_SLOTS = 0x4800 // 16                  # 4bpp tiles below the first map
BG2_BASE = 0x1000 // 16
MAPS = (0x4800, 0x4C00, 0x5400, 0x5800, 0x5C00)
FRAME_MAP, FRAME_TILE = 0x5000, 112      # its two tiles sit in unseen rows
OBJ_BASE, OBJ_BLOCKS = 0x6000, 128       # 16x16 blocks

LEAD = 240                               # how early an upload may go
UPLOAD = 2048                            # bytes of it per vblank
FADE = 32                                # added at the end: the port's cut to
#                                          ending2 goes through black
OAM_BYTE, OAM_COST = 60, 6200            # mvn, then the 544-byte DMA

# Large pieces: map asset, layer, priority bit, BG palette, cell of the map.
BG = {
    0: ("body", 1, 0, 1, (0, 0)), 12: ("close", 1, 0, 2, (0, 0)),
    17: ("rays_a", 1, 0, 3, (0, 0)), 18: ("rays_a", 1, 0, 3, (0, 16)),
    19: ("rays_b", 1, 0, 3, (0, 0)), 20: ("rays_b", 1, 0, 3, (0, 16)),
    38: ("red", 2, 0, 4, (0, 0)), 40: ("deck", 1, 1, 5, (0, 0)),
    44: ("cloud_a", 2, 0, 6, (0, 0)), 45: ("cloud_b", 1, 0, 7, (0, 0)),
    46: ("ship", 2, 0, 2, (0, 0)), 47: ("sea", 1, 0, 1, (0, 0)),
}
OBJ_PAL = {"7A": 0, "7B": 1, "63": 2, "54": 3, "52": 4, "57": 5, "58": 6, "5C": 7}
FRAME, FLASH = 1, 16                     # window frame and full-window colour


class Source:
    def __init__(self):
        codes = json.loads((SRC / "tiles/tiles.json").read_text())
        raw = np.fromfile(SRC / "tiles/tiles.crom", np.uint8).reshape(-1, 2, 32, 2)
        self.tiles = {}
        for code, q in zip(codes, raw):
            planes = np.stack([q[0, :, 0], q[0, :, 1], q[1, :, 0], q[1, :, 1]])
            bits = np.unpackbits(planes[:, :, None], axis=2, bitorder="little")
            half = sum(bits[i].astype(np.uint8) << i for i in range(4))
            self.tiles[code] = np.concatenate([half[16:], half[:16]], axis=1)
        self.pieces = [
            [(cx * 16, cy * 16, *t.split(":")) for cx, col in enumerate(p["colunas"])
             for cy, t in enumerate(col) if t]
            for p in json.loads((SRC / "sprites/montagens.json").read_text())]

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
                yield [p for p in cur if p[0] != FRAME], pal, back


# The arcade's resistor ladder: what each 5-bit level gives, back in 5 bits.
WEIGHT = [1 / r for r in (3900, 2200, 1000, 470, 220)]
LEVEL = [round(31 * sum(w for b, w in enumerate(WEIGHT) if v >> b & 1) / sum(WEIGHT))
         for v in range(32)]


def colour(w):
    """Neo Geo D R0 G0 B0 RRRR GGGG BBBB -> BGR555.  No D (dark) bit here."""
    return sum(LEVEL[(w >> 8 - 4 * i & 15) << 1 | w >> 14 - i & 1] << 5 * i
               for i in range(3))


def flip(a, f):
    if f & 1:
        a = a[:, ::-1]
    return a[::-1] if f & 2 else a


def canonical(a):
    """The stored orientation of a tile and the flip that gives it back."""
    return min((flip(a, f).tobytes(), f) for f in range(4))


def encode(px):
    out = bytearray()
    for lo in (0, 2):
        for row in px:
            for p in (lo, lo + 1):
                out.append(int(np.packbits(row >> p & 1)[0]))
    return bytes(out)


def visible(x, y, n):
    """An n-pixel square at arcade x, y touches the window."""
    return AX - n < x < AX + W and AY - n < y < AY + H


class Pool:
    """Numbered slots, each busy until some frame."""

    def __init__(self, n, reserved=()):
        self.free = [1 << 30 if i in reserved else 0 for i in range(n)]

    def take(self, n, start, end, allowed):
        """n slots free by `start`, idle ones first: [(slot, free since)]."""
        ok = [i for i in allowed if self.free[i] <= start]
        # BG1 cannot reach tile 1024 and up: BG2 fills those first.
        ok.sort(key=lambda i: (i < 1024, max(self.free[i], start - LEAD)))
        assert len(ok) >= n, f"frame {start}: {len(ok)} slots free, {n} needed"
        got = [(i, self.free[i]) for i in sorted(ok[:n])]
        for i, _ in got:
            self.free[i] = end
        return got


def plan(src, frames):
    """Place every asset in VRAM.  -> jobs and lookup tables."""
    span, at = {}, {}
    for t, (pieces, _, _) in enumerate(frames):
        for p, x, y in pieces:
            if p == FLASH:
                continue
            key = BG[p][0] if p in BG else p
            a = span.setdefault(key, [t, t])
            a[1] = t + 1
            at.setdefault(p, set()).add((x, y))
    # The rays come back after the deck scene; they stay loaded meanwhile.
    jobs, cells, blocks = [], {}, {}

    def job(first, ready, addr, data):
        jobs.append(dict(due=first, ready=max(ready, first - LEAD),
                         addr=addr, data=data))

    bg = Pool(BG_SLOTS, (0, BG2_BASE))   # tile 0 of BG1 and of BG2 is empty
    maps = Pool(len(MAPS))
    known = {}                           # tile -> (slot, busy until)
    for name, (first, last) in sorted(((k, v) for k, v in span.items()
                                       if isinstance(k, str)), key=lambda e: e[1]):
        cellmap = np.zeros((32, 32), "<u2")
        want, layer = [], None
        for p, (asset, layer_, prio, pal, (ox, oy)) in BG.items():
            if asset != name:
                continue
            layer = layer_
            for x, y, code, _, f in src.pieces[p]:
                tile = flip(src.tiles[code], int(f))
                for sy in (0, 8):
                    for sx in (0, 8):
                        px = tile[sy:sy + 8, sx:sx + 8]
                        if px.any() and any(visible(a + x + sx, b + y + sy, 8)
                                            for a, b in at[p]):
                            want.append((canonical(px), oy + (y + sy) // 8,
                                         ox + (x + sx) // 8, prio, pal))
        base = BG2_BASE if layer == 2 else 0
        allowed = range(base, min(BG_SLOTS, base + 1024))
        new = []
        for (raw, _), *_ in want:
            slot, until = known.get(raw, (None, 0))
            if until > first and slot in allowed:
                known[raw] = slot, max(until, last)
                bg.free[slot] = max(bg.free[slot], last)
            elif raw not in new:
                new.append(raw)
        for raw, (slot, ready) in zip(new, bg.take(len(new), first, last, allowed)):
            known[raw] = slot, last
            job(first, ready, slot * 16,
                encode(np.frombuffer(raw, np.uint8).reshape(8, 8)))
        for (raw, f), row, col, prio, pal in want:
            cellmap[row, col] = (known[raw][0] - base) | pal << 10 | prio << 13 | f << 14
        (m, ready), = maps.take(1, first, last, range(len(MAPS)))
        cells[name] = MAPS[m]
        data = cellmap.tobytes()
        if name == "cloud_b":
            # It enters from above, 160 lines in a 256-line map: its first 16
            # would come round under the window.  Send them once they cannot,
            # long before they are seen for real.
            ys = [next(y for p, _, y in f[0] if p == 45) for f in frames[first:last]]
            gone = first + next(i for i, y in enumerate(ys) if y + 256 >= AY + H)
            seen_at = first + next(i for i, y in enumerate(ys) if y + 16 > AY)
            job(seen_at, gone, MAPS[m], data[:128])
            data = bytes(128) + data[128:]
        for i in range(0, 2048, 512):
            job(first, ready, MAPS[m] + i // 2, data[i:i + 512])

    obj = Pool(OBJ_BLOCKS)
    seen = {}
    for p, (first, last) in sorted(((k, v) for k, v in span.items()
                                    if not isinstance(k, str)), key=lambda e: e[1]):
        for x, y, code, _, f in src.pieces[p]:
            if not any(visible(a + x, b + y, 16) for a, b in at[p]):
                continue
            raw, turn = canonical(flip(src.tiles[code], int(f)))
            slot, until = seen.get(raw, (None, 0))
            if until > first:
                obj.free[slot] = max(until, last)
            else:
                (slot, ready), = obj.take(1, first, last, range(OBJ_BLOCKS))
                px = np.frombuffer(raw, np.uint8).reshape(16, 16)
                for half in (0, 1):
                    row = px[half * 8:half * 8 + 8]
                    job(first, ready,
                        OBJ_BASE + (slot // 8 * 32 + slot % 8 * 2 + half * 16) * 16,
                        encode(row[:, :8]) + encode(row[:, 8:]))
            seen[raw] = slot, max(until, last)
            blocks[p, x, y] = slot // 8 * 32 + slot % 8 * 2, turn
    return jobs, cells, blocks


def frame_layer():
    """BG3: opaque black everywhere but the window."""
    tiles = bytes(16) + b"\xff\x00" * 8  # empty, solid colour 1
    m = np.full((32, 32), FRAME_TILE + 1 | 1 << 13, "<u2")
    m[SY // 8:(SY + H) // 8, SX // 8:(SX + W) // 8] = FRAME_TILE | 1 << 13
    data = bytearray(m.tobytes())
    data[FRAME_TILE * 16:FRAME_TILE * 16 + 32] = tiles
    return bytes(data)


def sprites(src, blocks, pieces):
    """The 544 bytes of OAM.  First in the table is in front."""
    low, high = bytearray(), bytearray(32)
    order = [p for p, _, _ in pieces]
    big = [i for i, p in enumerate(order) if p in BG]
    for i in reversed(range(len(pieces))):
        p, x0, y0 = pieces[i]
        if p in BG or p == FLASH:
            continue
        if big and i < big[0]:
            prio = 1                     # behind BG1
        elif big and i < big[-1]:
            prio = 2                     # between BG2 and a high BG1
        else:
            prio = 3
        for x, y, code, line, _ in src.pieces[p]:
            if not visible(x0 + x, y0 + y, 16):
                continue
            tile, f = blocks[p, x, y]
            n = len(low) // 4
            low += bytes((x0 + x + DX & 255, y0 + y + DY & 255, tile & 255,
                          f << 6 | prio << 4 | OBJ_PAL[line] << 1 | tile >> 8))
            high[n >> 2] |= (2 | (x0 + x + DX < 0)) << (n & 3) * 2
    assert len(low) <= 512
    return bytes(low.ljust(512, b"\xe0")), bytes(high)


def packet(vram, cgram, oam, regs):
    body, cost = b"", opn.BASE + opn.REG * len(regs)
    for dst, data in vram:
        body += struct.pack("<HH", len(data), dst) + data
        cost += opn.RUN + opn.BYTE * len(data)
    body += b"\0\0"
    for dst, data in cgram:
        body += struct.pack("<HH", len(data), dst) + data
        cost += opn.RUN + opn.BYTE * len(data)
    for dst, data in oam:
        body += struct.pack("<HH", len(data), dst | 0x8000) + data
        cost += OAM_COST + OAM_BYTE * len(data)
    body += b"\0\0" + struct.pack("<H", len(regs)) + bytes(v for r in regs for v in r)
    if len(body) & 1:
        body += b"\0"
    return body, cost


def merge(runs):
    """Join runs that touch."""
    out = []
    for addr, data in sorted(runs):
        if out and out[-1][0] + len(out[-1][1]) // 2 == addr:
            out[-1][1] += data
        else:
            out.append([addr, bytearray(data)])
    return [(a, bytes(d)) for a, d in out]


def records(src, frames):
    jobs, cells, blocks = plan(src, frames)
    jobs.sort(key=lambda j: (j["due"], j["addr"]))
    boot = [(FRAME_MAP + i // 2, frame_layer()[i:i + 1024]) for i in (0, 1024)]
    boot += [(0, bytes(32)), (BG2_BASE * 16, bytes(32))]
    # Two packets of set-up with every layer off, then the scene.  The player
    # starts with OAM empty.
    first = [(0x2C, 0), (0x01, 0x03), (0x05, 0x09), (0x09, FRAME_MAP >> 8),
             (0x0B, 0x10), (0x0C, 0x05), (0x11, 0), (0x11, 0),
             (0x12, 0xFF), (0x12, 0xFF)]
    hidden = bytes(b"\xe0" * 512), bytes(32)
    recs = [([boot[0], *boot[2:]], [(1, b"\0\0")], [], first),
            ([boot[1]], [], [], [])]
    lead = len(recs)
    pal_now = [0] * 256
    oam_now = bytearray(hidden[0] + hidden[1])
    reg_now = {"tm": 0}
    late = 0
    for t, (pieces, pal, back) in enumerate(frames):
        regs, cgram, want = [], {}, {}
        layers = 0x04
        for p, x, y in pieces:
            if p == FLASH:
                line, px = src.pieces[p][0][3], src.tiles[src.pieces[p][0][2]]
                back = pal[line][int(px[0, 0]) - 1]
            elif p in BG:
                asset, bg, _, slot, (ox, oy) = BG[p]
                layers |= bg
                for reg, v in ((0x06 + bg, cells[asset] >> 8),
                               (0x0B + 2 * bg, ox * 8 - x - DX & 0x3FF),
                               (0x0C + 2 * bg, oy * 8 - y - DY - 1 & 0x3FF)):
                    want[reg] = v
                for i, w in enumerate(pal[src.pieces[p][0][3]]):
                    cgram[slot * 16 + 1 + i] = colour(w)
            else:
                line = src.pieces[p][0][3]
                for i, w in enumerate(pal[line]):
                    cgram[128 + OBJ_PAL[line] * 16 + 1 + i] = colour(w)
        cgram[0] = colour(back)
        oam = sprites(src, blocks, pieces)
        if oam[0][:4] != b"\xe0" * 4:
            layers |= 0x10
        want["tm"] = layers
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
        change = [i for i, v in cgram.items() if pal_now[i] != v]
        runs = []
        for i in sorted(change):
            pal_now[i] = cgram[i]
            if runs and i - runs[-1][1] <= 32:
                runs[-1][1] = i
            else:
                runs.append([i, i])
        colours = [(a, struct.pack(f"<{b - a + 1}H", *pal_now[a:b + 1]))
                   for a, b in runs]
        sprite = []
        new = oam[0] + oam[1]
        for lo, hi, unit in ((0, 512, 4), (512, 544, 2)):
            diff = [i for i in range(lo, hi) if new[i] != oam_now[i]]
            if diff:
                a, b = diff[0] // unit * unit, (diff[-1] // unit + 1) * unit
                sprite.append((a, new[a:b]))
        oam_now[:] = new
        # Uploads: what is due next frame is mandatory, the rest fills up.
        _, cost = packet([], colours, sprite, regs)
        send, size = [], 0
        for j in jobs:
            if j["due"] > t + LEAD or size >= UPLOAD:
                break
            if j["ready"] > t:
                continue
            room = (261 - opn.START) * opn.LINE - cost - (size + len(j["data"])) * opn.BYTE
            if room < opn.RUN * (len(merge([(k["addr"], k["data"]) for k in send + [j]])) + 1):
                break
            send.append(j)
            size += len(j["data"])
        for j in send:
            jobs.remove(j)
            late += j["due"] <= t
        recs.append((merge([(j["addr"], j["data"]) for j in send]), colours, sprite, regs))
    assert not jobs
    assert not late, f"{late} uploads after the frame that shows them"
    for k in range(FADE):                # the last picture walks to black
        dim = [sum((v >> s & 31) * (FADE - 1 - k) // FADE << s for s in (0, 5, 10))
               for v in pal_now]
        recs.append(([], [(a, struct.pack("<16H", *dim[a:a + 16]))
                          for a in sorted({i // 16 * 16 for i in cgram})], [], []))
    return recs, lead


def paced(recs):
    out, added = [], 0
    for i, rec in enumerate(recs):
        if i * (opn.RATE - 1) + 0.5 - added >= 1:
            out.append(([], [], [], []))
            added += 1
        out.append(rec)
    return out, added


def build():
    src = Source()
    frames = list(src.frames())
    recs, lead = records(src, frames)
    recs, added = paced(recs)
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
    assert opn.simulate(ends, chunks) == 0, "the ring runs dry without any stall"
    worst = next(n for n in range(1, 60) if any(
        opn.simulate(ends, chunks, n, t) for t in range(0, len(ends), 7)))
    head = opn.MAGIC + struct.pack("<III", len(recs), chunks, opn.DATA)
    return head + bytes(opn.DATA - len(head)) + data, dict(
        packets=len(recs), set_up_packets=lead, arcade_frames=len(frames),
        fade_packets=FADE, pacing_packets=added, chunks=chunks,
        worst_end_line=max(lines), stall_ticks_absorbed=worst - 1)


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
