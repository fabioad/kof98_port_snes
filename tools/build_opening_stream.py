#!/usr/bin/env python3
"""Convert the N64 port's animated opening into the MSU-1 stream of this port.

The source player (kof98_snes_port, tools/build_intro.py + game/src/intro.asm)
runs one record per vblank out of 2.5 MB of LoROM banks: VRAM DMAs, CGRAM DMAs
and PPU registers.  This cartridge has no room for that, so the same records
are rewritten with their data inline and read in order from kof98-snes.msu.

Container (KOFOPN1), every field little endian:
    0  "KOFOPN1\\0"
    8  u32 packets, u32 chunks (2048 bytes each), u32 data offset
    data offset: packets, padded to a whole chunk

Packet, copied through a 16 KiB WRAM ring and never split across its end:
    u16 length      whole packet; 0 = end; $FFFF = skip to the ring start
    u16 latest      last scanline at which it may start
    { u16 bytes, u16 VRAM word, data }*  u16 0
    { u16 bytes, u16 CGRAM index, data }*  u16 0
    u16 count, { u8 $21xx, u8 value }*

The arcade runs at 59.186 Hz and the SNES at 60.099 Hz.  An empty packet goes
in about once a second, so the picture keeps the arcade clock that the voice
track (kof98-snes-1.pcm) was recorded with.
"""
import argparse
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/video/opening_n64/opening.opn"
MANIFEST = OUT.with_name("manifest.json")
MAGIC = b"KOFOPN1\0"
RING, CHUNK, DATA = 16384, 2048, 4096
FILL = 3                                 # chunks the player reads per tick
RATE = 60.0988 / 59.1856
LINE = 1324                              # master cycles left per scanline
BASE, RUN, BYTE, REG = 1200, 520, 8, 260   # counted from OpnVblankFar
START = 231                              # the NMI hook always gets there by then
TM, OBJ = 0x2C, 0x10


def records(src):
    """Yield (vram runs, cgram runs, registers) for each source vblank."""
    info = dict(line.split(" ", 1)
                for line in (src / "info.txt").read_text().splitlines())
    banks = {int(f.stem[4:]): f.read_bytes() for f in src.glob("bank*.bin")}
    bank, pos = int(info["rec_bank"]), 0

    def word():
        return struct.unpack_from("<H", banks[bank], pos)[0]

    while True:
        if word() == 0xFFFE:
            bank, pos = bank + 1, 0
            continue
        if word() == 0xFFFD:
            return
        runs = [], []
        for part in runs:
            while word():
                n, dst, addr, b = struct.unpack_from("<4H", banks[bank], pos)
                pos += 8
                start = addr & 0x7FFF
                data = banks[b & 0x7F][start:start + n]
                assert len(data) == n and not n & 1
                part.append((dst, data))
            pos += 2
        regs = []
        while word() != 0xFFFF:
            for reg, value in struct.iter_unpack("<BB", banks[bank][pos:pos + 4]):
                if reg == 0x37:          # the source's harmless filler write
                    continue
                if reg == TM:            # its PRESS START sprites stay out
                    value &= ~OBJ
                regs.append((reg, value))
            pos += 4
        pos += 2
        yield runs[0], runs[1], regs


def paced(recs):
    """Add the empty records that bring 60.1 Hz down to the arcade's rate."""
    out, added = [], 0
    for i, rec in enumerate(recs):
        due = i * (RATE - 1) + 0.5 - added
        if due >= 1.5 or (due >= 1 and not any(rec)):
            out.append(([], [], []))
            added += 1
        out.append(rec)
    return out, added


def spread_registers(recs):
    """Set up a new screen's registers while no layer is on yet.

    The switch to Mode 0 writes twenty of them in the heaviest vblank of all.
    They show nothing until TM does, so share them with the dark vblanks before.
    """
    tm, dark = 0, []                     # earlier packets with every layer off
    for vram, cgram, regs in recs:
        if len(regs) > 8 and dark:
            units = []                   # the two writes of a scroll stay together
            for reg in regs:
                if units and units[-1][0][0] == reg[0]:
                    units[-1].append(reg)
                elif reg[0] != TM:
                    units.append([reg])
            regs[:] = [r for r in regs if r[0] == TM]
            for i, unit in enumerate(units):
                dark[i % len(dark)].extend(unit)
        tm = next((v for r, v in reversed(regs) if r == TM), tm)
        dark = dark[-7:] + [regs] if tm == 0 else []


def packet(vram, cgram, regs):
    body, cost = b"", BASE + REG * len(regs)
    for part in (vram, cgram):
        for dst, data in part:
            body += struct.pack("<HH", len(data), dst) + data
            cost += RUN + BYTE * len(data)
        body += b"\0\0"
    body += struct.pack("<H", len(regs)) + bytes(v for r in regs for v in r)
    # Past the deadline a packet waits one vblank.  One that never fits ends in
    # forced blank a few lines into the picture instead of stalling for good.
    end = START + -(-cost // LINE)
    latest = max(START, 261 - -(-cost // LINE))
    return struct.pack("<HH", 4 + len(body), latest) + body, end


def simulate(ends, chunks, stall=0, at=0):
    """Vblanks lost to an empty ring, for one MSU stall of `stall` ticks."""
    written, read, lost, tick = min(chunks, RING // CHUNK), 0, 0, 0
    for end in ends:
        while end > written * CHUNK:
            lost += 1
            tick += 1
            if not at <= tick < at + stall:
                written = fill(written, read, chunks)
        read = end
        tick += 1
        if not at <= tick < at + stall:
            written = fill(written, read, chunks)
    return lost


def fill(written, read, chunks):
    for _ in range(FILL):
        if written < chunks and written * CHUNK - read <= RING - CHUNK:
            written += 1
    return written


def build(src):
    recs = list(records(src))
    spread_registers(recs)
    recs, added = paced(recs)
    data, ends, lines = bytearray(), [], []
    for rec in recs:
        raw, line = packet(*rec)
        lines.append(line)
        room = RING - len(data) % RING
        if len(raw) > room:
            data += b"\xff\xff" + bytes(room - 2)
        data += raw
        ends.append(len(data))
    data += b"\0\0"
    data += bytes(-len(data) % CHUNK)
    chunks = len(data) // CHUNK
    assert simulate(ends, chunks) == 0, "the ring runs dry without any stall"
    worst = next(n for n in range(1, 60)
                 if any(simulate(ends, chunks, n, t) for t in range(0, len(ends), 3)))
    head = MAGIC + struct.pack("<III", len(recs), chunks, DATA)
    return head + bytes(DATA - len(head)) + data, dict(
        packets=len(recs), pacing_packets=added, chunks=chunks,
        worst_end_line=max(lines),
        packets_past_line_261=sum(n > 261 for n in lines), stall_ticks_absorbed=worst - 1)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("src", type=Path,
                    help="game/data/intro of the N64 SNES port")
    args = ap.parse_args()
    blob, info = build(args.src)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(blob)
    old = json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {}
    old.update(format="KOFOPN1", file=OUT.relative_to(ROOT).as_posix(),
               bytes=len(blob), sha256=hashlib.sha256(blob).hexdigest(), **info)
    MANIFEST.write_text(json.dumps(old, indent=2, ensure_ascii=False) + "\n")
    print(f"{OUT.relative_to(ROOT)}: {len(blob)} bytes, {info}")


if __name__ == "__main__":
    main()
