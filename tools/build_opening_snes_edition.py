#!/usr/bin/env python3
"""Opening: turn the words SPECIAL EDITION into SNES EDITION.

Works on the packets of opening.opn (build_opening_stream.py), so the source
project is not needed.  The phrase shares its tiles with the burning ring, one
picture per map flip on BG2.  This rebuilds those pictures from the opening's
own pixels and streams them again:

- the ring without letters comes from the same animation steps before the
  phrase starts;
- S, N, E and EDITION are the phrase's own letters, moved so that the new
  phrase keeps the old centre;
- palettes, timing and every other packet stay as they were.

    python3 tools/build_opening_snes_edition.py [original.opn]

Without an argument the original is read from git (ORIGINAL below).
"""
import hashlib
import json
import struct
import subprocess
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import build_opening_stream as stream  # noqa: E402
from test_opening_headless import Ppu, packets  # noqa: E402

ORIGINAL = "e3437b3a:assets/video/opening_n64/opening.opn"
SHA = "91996ded4399626f0d287230d105905a802002d9b52a10716eedf0eab904862b"

FIRST, LAST = 795, 854                   # packets that show the phrase
TOP, BOTTOM = 88, 134                    # its scanlines
MAPS = {0x78: 0x7800, 0x7C: 0x7C00}      # the two BG2 maps, by $2108
CHR = 0x3000                             # BG2 characters, word address
# Characters that the scenes after the phrase still show: they stay in place.
PINNED = {(at - CHR) // 16 for at in (
    0x3810, 0x3820, 0x3930, 0x3BF0, 0x3C00, 0x3CF0,
    0x3E00, 0x3E30, 0x3F30, 0x3F80, 0x3FF0)}
SETTLED = 823                            # the letters' colours no longer move

# Glyph: (packet, the same ring step without it, first column, width)
GLYPHS = {"S": (795, 793, 12, 14), "N": (801, 743, 221, 20),
          "E": (807, 750, 129, 16), "D": (799, 793, 145, 19),
          "I": (797, 793, 190, 7), "O": (805, 743, 198, 23)}
# New phrase: glyph, column, packet that brings it in.
PHRASE = [("S", 36, 795), ("N", 50, 803), ("E", 70, 813), ("S", 86, 809),
          ("E", 105, 807), ("D", 121, 799), ("I", 140, 821), ("T", 147, 815),
          ("I", 166, 797), ("O", 174, 805), ("N", 197, 801)]
# Ring step (a packet without letters) behind each stretch of the phrase.
RING = [(795, 793), (800, 772), (807, 779), (814, 792), (821, 793),
        (830, 772), (837, 779), (844, 792), (851, 793)]


def rgb5(a):
    a = np.asarray(a).astype(int)
    return np.stack([a & 31, a >> 5 & 31, a >> 10 & 31], -1)


def glyphs(pics):
    """{letter: (opaque mask, first source column)} over the text rows."""
    out = {}
    for name, (at, ring, x, w) in GLYPHS.items():
        a, b = (rgb5(pics[i])[TOP:BOTTOM, x:x + w] for i in (at, ring))
        out[name] = (a != b).any(-1) & (a.max(-1) > 0), x
    # The T is always over the ring: a bar and a stem as thick as the I's.
    t = np.zeros((BOTTOM - TOP, 19), bool)
    t[89 - TOP:99 - TOP] = True
    t[89 - TOP:133 - TOP, 6:13] = True
    out["T"] = t, None
    return out


def targets(pics):
    """{packet: (BGR5 picture, mask of the new letters)}."""
    shapes, out = glyphs(pics), {}
    ix = GLYPHS["I"][2]
    for i in range(FIRST, LAST + 1):
        ring = next(c for s, c in reversed(RING) if s <= i)
        pic, mask = rgb5(pics[ring]), np.zeros((224, 256), bool)
        for name, x, since in PHRASE:
            if i < since:
                continue
            m, src = shapes[name]
            h, w = m.shape
            if name == "T":              # the I's gradient, edges included
                like = rgb5(pics[SETTLED])[TOP:BOTTOM]
                cols = np.array([ix + 2 + (x + k - ix) % 2 for k in range(w)])
                color = like[:, cols].copy()
                for y in range(h):
                    k = np.flatnonzero(m[y])
                    if len(k):
                        color[y, k[0]] = like[y, ix]
                        color[y, k[-1]] = like[y, ix + 6]
            else:
                seen = i if i < 805 and pics_has(name, i) else SETTLED
                color = rgb5(pics[seen])[TOP:BOTTOM, src:src + w]
            box = pic[TOP:BOTTOM, x:x + w]
            box[m] = color[m]
            mask[TOP:BOTTOM, x:x + w] |= m
        # The flash adds the same amount to every colour, but not to the black
        # columns at both sides: line 5 has nothing else on it.
        pic = np.minimum(pic + rgb5(pics[i])[5][None], 31)
        out[i] = pic, mask
    return out


def pics_has(name, i):
    return i >= GLYPHS[name][0]


def tile_pixels(raw):
    b = np.unpackbits(np.frombuffer(raw, np.uint8)).reshape(32, 8)
    return (b[0:16:2] | b[1:16:2] << 1 | b[16:32:2] << 2 | b[17:32:2] << 3)


def tile_bytes(px):
    rows = [np.packbits(px >> p & 1, axis=1)[:, 0] for p in range(4)]
    return (np.stack(rows[:2], 1).tobytes() + np.stack(rows[2:], 1).tobytes())


def canonical(raw):
    """One stored tile for its four flips: (bytes, attribute to undo it)."""
    px = tile_pixels(raw)
    return min((tile_bytes(px[::-1 if v else 1, ::-1 if h else 1]),
                v << 15 | h << 14) for v in (0, 1) for h in (0, 1))


def visible_states(recs):
    """[(first packet, map)] from FIRST on: one entry per $2108 change."""
    out, now = [], None
    for i, (_, _, regs) in enumerate(recs):
        for reg, value in regs:
            if reg == 0x08 and (value & 0xFC) != now:
                now = value & 0xFC
                if FIRST <= i <= LAST + 1:
                    out.append((i, MAPS[now]))
    return out


def wanted_maps(recs, pics):
    """For each state, its 32 x 32 cells as (canonical tile, attributes)."""
    goal = targets(pics)
    # The whole old phrase: in the flash it is too pale to find by colour.
    phrase = np.abs(rgb5(pics[SETTLED]) - rgb5(pics[793])).max(-1) > 3
    states = visible_states(recs)
    ppu, snaps = Ppu(), {}
    for i, rec in enumerate(recs):
        ppu.play(*rec)
        if FIRST - 1 <= i <= LAST + 1:
            snaps[i] = ppu.vram.copy(), ppu.cgram.copy(), dict(ppu.scroll)
    sx, sy = 0, 0
    out, worst = [], []
    for n, (s, base) in enumerate(states):
        e = states[n + 1][0] if n + 1 < len(states) else s + 1
        vram, _, scroll = snaps[s]
        sx = scroll.get(0x0F, 0) & 255
        sy = (scroll.get(0x10, 0) + 1) & 255
        cells = vram[base * 2:base * 2 + 2048].view("<u2")
        state = []
        for c in range(1024):
            v = int(cells[c])
            at = CHR * 2 + (v & 1023) * 32
            raw, undo = canonical(vram[at:at + 32].tobytes())
            state.append((raw, v & 0x3C00 | (v & 0xC000) ^ undo))
        if s <= LAST:
            frames = list(range(s, min(e, LAST + 1)))
            old = [np.abs(rgb5(pics[i]) - goal[i][0]).max(-1) > 3 for i in frames]
            touch = np.zeros((224, 256), bool)
            for i in frames:
                touch |= goal[i][1]
            touch |= np.any(old, 0)      # letters that went away
            if s >= 821:
                touch |= phrase
            touch[:TOP], touch[BOTTOM:] = False, False
            for cy in range((TOP + sy) >> 3, ((BOTTOM - 1 + sy) >> 3) + 1):
                for cx in range(32):
                    x0, y0 = (cx * 8 - sx) & 255, cy * 8 - sy
                    if x0 > 248:
                        continue
                    box = np.s_[y0:y0 + 8, x0:x0 + 8]
                    if not touch[box].any():
                        continue
                    err = np.zeros((8, 64, 16))
                    for i in frames:
                        pal = rgb5(snaps[i][1][:128].reshape(8, 16)).copy()
                        pal[:, 0] = rgb5(snaps[i][1][0])
                        want = goal[i][0][box].reshape(1, 64, 1, 3)
                        d = (want - pal[:, None]) ** 2
                        err += d.sum(-1)
                    total = err.min(-1).sum(-1)
                    k = int(total.argmin())
                    raw, undo = canonical(tile_bytes(
                        err[k].argmin(-1).astype(np.uint8).reshape(8, 8)))
                    state[cy * 32 + cx] = raw, k << 10 | undo
                    worst.append((float(total[k]) / len(frames) / 64, s, cx, cy))
        out.append((s, base, state))
    print("worst cells (mean squared error):",
          [(round(a, 1), *b) for a, *b in sorted(worst, reverse=True)[:6]])
    return out


def cost(vram, cgram, regs):
    return (stream.BASE + stream.REG * len(regs)
            + sum(stream.RUN + stream.BYTE * len(d) for _, d in vram + cgram))


def runs(items, unit):
    """Join (word address, bytes) pieces that follow each other."""
    out = []
    for at, data in sorted(items):
        if out and out[-1][0] + len(out[-1][1]) // 2 == at:
            out[-1][1] += data
        else:
            out.append([at, bytearray(data)])
    return [(at, bytes(data)) for at, data in out]


def restream(recs, states):
    """Replace the BG2 uploads that serve `states`; the rest stays."""
    # Characters the original phrase uploads: ours to use from FIRST on.
    pool, keep, pinned = set(), {}, {}
    first, last = states[0][0], states[-1][0]
    before = Ppu()
    for rec in recs[:FIRST]:
        before.play(*rec)
    for i in range(FIRST, last + 1):
        vram, cgram, regs = recs[i]
        keep[i] = []
        for at, data in vram:
            if CHR + 0x810 <= at < 0x7000:
                pool.update(range((at - CHR) // 16,
                                  (at - CHR) // 16 + len(data) // 32))
                for k in range(0, len(data), 32):
                    t = (at - CHR) // 16 + k // 32
                    if t in PINNED:
                        keep[i].append((at + k // 2, data[k:k + 32]))
                        pinned[t] = i, data[k:k + 32]
            elif not 0x7800 <= at < 0x8000:
                keep[i].append((at, data))
    for i in range(FIRST - 15, FIRST):   # and the clean ring's, once hidden
        for at, data in recs[i][0]:
            if CHR + 0x810 <= at < 0x7000:
                pool.update(range((at - CHR) // 16,
                                  (at - CHR) // 16 + len(data) // 32))
    pool -= PINNED

    # Picture on screen until the first state, and the bytes in each slot.
    ram = before.vram
    slots = {t: ram[CHR * 2 + t * 32:CHR * 2 + t * 32 + 32].tobytes()
             for t in range(1024)}
    shown = next(MAPS[v & 0xFC] for _, _, regs in reversed(recs[:first])
                 for r, v in reversed(regs) if r == 0x08)
    cells = {b: [int(v) for v in ram[b * 2:b * 2 + 2048].view("<u2")]
             for b in MAPS.values()}
    busy = {t: first for t in {v & 1023 for v in cells[shown]}}
    content = dict(slots)
    room = {i: (261 - stream.START) * stream.LINE - cost(keep[i], *recs[i][1:])
            for i in keep}
    tiles = {i: [] for i in keep}
    maps = {i: [] for i in keep}
    since = dict.fromkeys(range(1024), FIRST)    # content is valid from here
    for t, (i, data) in pinned.items():
        since[t], content[t] = i, data

    for n, (s, base, state) in enumerate(states):
        hidden = states[n - 1][0] if n else FIRST    # this map is free from here
        end = states[n + 1][0] if n + 1 < len(states) else s + 1
        have = {}
        for t in range(1024):
            if since[t] <= s:
                have.setdefault(canonical(content[t])[0], t)
        need = {raw for raw, _ in state}
        where, missing = {}, []
        for raw in sorted(need):
            if raw in have:
                t = have[raw]
                where[raw] = t, canonical(content[t])[1]
                busy[t] = max(busy.get(t, 0), end)
            else:
                missing.append(raw)
        # Map rows first: they only fit between the two flips.
        # New characters go to the slots that have been idle for longest.
        idle = sorted((t for t in pool if t not in {w[0] for w in where.values()}
                       and busy.get(t, 0) <= s), key=lambda t: (busy.get(t, 0), t))
        assert len(idle) >= len(missing), (s, len(idle), len(missing))
        chosen = sorted(idle[:len(missing)])
        for raw, t in zip(missing, chosen):
            where[raw] = t, 0
        row = [where[raw][0] | (attr ^ where[raw][1]) for raw, attr in state]
        diff = [c for c in range(1024) if row[c] != cells[base][c]]
        spans = []
        for c in diff:                   # a short gap is cheaper than a new run
            if spans and c - spans[-1][1] <= 16:
                spans[-1][1] = c
            else:
                spans.append([c, c])
        cells[base] = row
        for a, b in spans:
            data = struct.pack(f"<{b - a + 1}H", *row[a:b + 1])
            price = stream.RUN + stream.BYTE * len(data)
            i = next(i for i in range(s, hidden - 1, -1) if room[i] >= price)
            room[i] -= price
            maps[i].append((base + a, data))
        for raw, t in zip(missing, chosen):
            low = max(FIRST, busy.get(t, 0))
            price = stream.BYTE * 32
            for i in range(s, low - 1, -1):
                near = any(q == CHR + 16 * (t - 1) for q, _ in tiles[i])
                if room[i] >= price + (0 if near else stream.RUN):
                    room[i] -= price + (0 if near else stream.RUN)
                    break
            else:
                raise SystemExit(f"state {s}: no vblank left for a character")
            tiles[i].append((CHR + 16 * t, raw))
            content[t], since[t], busy[t] = raw, i, end
    out = list(recs)
    for i in keep:
        out[i] = (runs(keep[i], 16) + runs(tiles[i], 16) + runs(maps[i], 1),) + recs[i][1:]
    return out


def container(recs):
    """The same file build_opening_stream.build writes, from ready packets."""
    data, ends, lines = bytearray(), [], []
    for rec in recs:
        raw, line = stream.packet(*rec)
        lines.append(line)
        room = stream.RING - len(data) % stream.RING
        if len(raw) > room:
            data += b"\xff\xff" + bytes(room - 2)
        data += raw
        ends.append(len(data))
    data += b"\0\0"
    data += bytes(-len(data) % stream.CHUNK)
    chunks = len(data) // stream.CHUNK
    assert stream.simulate(ends, chunks) == 0, "the ring runs dry"
    worst = next(n for n in range(1, 60)
                 if any(stream.simulate(ends, chunks, n, t)
                        for t in range(0, len(ends), 3)))
    head = stream.MAGIC + struct.pack("<III", len(recs), chunks, stream.DATA)
    return head + bytes(stream.DATA - len(head)) + data, dict(
        packets=len(recs), chunks=chunks, worst_end_line=max(lines),
        packets_past_line_261=sum(n > 261 for n in lines),
        stall_ticks_absorbed=worst - 1)


def pictures(recs):
    ppu = Ppu()
    for rec in recs:
        ppu.play(*rec)
        yield ppu.picture()


def main():
    if len(sys.argv) > 1:
        blob = Path(sys.argv[1]).read_bytes()
    else:
        blob = subprocess.run(["git", "show", ORIGINAL], cwd=ROOT, check=True,
                              stdout=subprocess.PIPE).stdout
    assert hashlib.sha256(blob).hexdigest() == SHA, "not the original opening"
    recs = list(packets(blob))
    assert container(recs)[0] == blob, "the container does not round-trip"
    pics = list(pictures(recs))
    new = restream(recs, wanted_maps(recs, pics))

    # Nothing outside the phrase may change, before, during or after it.
    for i, pic in enumerate(pictures(new)):
        diff = pic != pics[i]
        if FIRST <= i <= LAST:
            diff[TOP - 8:BOTTOM + 8, 8:248] = False
        assert not diff.any(), f"packet {i} changed outside the phrase"

    out, info = container(new)
    stream.OUT.write_bytes(out)
    old = json.loads(stream.MANIFEST.read_text())
    old.update(bytes=len(out), sha256=hashlib.sha256(out).hexdigest(), **info)
    stream.MANIFEST.write_text(json.dumps(old, indent=2, ensure_ascii=False) + "\n")
    print(f"{stream.OUT.relative_to(ROOT)}: {len(out)} bytes, {info}")


if __name__ == "__main__":
    main()
