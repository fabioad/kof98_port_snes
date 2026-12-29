#!/usr/bin/env python3
"""Instrument bank of TMNT IV: Turtles in Time, read from the user's own ROM.

The whole soundtrack uses 17 BRR samples with fixed source numbers.  The
offsets were found by matching the samples that sound in the game's SPC RAM
against the ROM; each sample is checked by SHA-1 here, so a different dump
stops the build instead of producing noise.

    python3 extract_bank.py [rom]          (or TURTLES_ROM=...)

Writes bank/<name>.wav (32 kHz, 16-bit, attack included) and bank/bank.json.
"""
import hashlib
import json
import os
import sys
import wave
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
BANK = HERE / "bank"
ROM = Path(os.environ.get(
    "TURTLES_ROM",
    HERE.parents[2] / "Teenage Mutant Ninja Turtles IV - Turtles in Time (USA) (Beta 2).sfc"))

# name: (driver source number, [(ROM offset, bytes)], loop sample, SHA-1, period)
# period: samples of one cycle of the note heard; None = percussion.
SAMPLES = {
    "slap":   (0,  [(0xFA449, 765)], 1056, "e004a91d17", 304.0),    # slap bass
    "orch":   (1,  [(0xFA746, 3384)], None, "e2ef7c72ce", 97.15),   # orchestra hit
    "power":  (2,  [(0xFB47E, 1989)], 608, "594b118bd2", 122.0),    # power chord: root + fifth
    "clav":   (3,  [(0xFBC43, 108)], 112, "14c00950b9", 80.0),
    "strings": (4, [(0xFBCAF, 1008)], 592, "fe14732a1b", 60.0),
    "bell":   (5,  [(0xFC09F, 108)], 176, "60c58b2c04", 16.0),
    "fm":     (6,  [(0xFC10B, 126)], 112, "752b84da15", 56.0),      # bright FM piano
    "glass":  (7,  [(0xFC189, 144)], 144, "097dd5d8be", 112.0),
    "saw":    (9,  [(0xFC758, 54)], 80, "02d62cdf33", 16.0),
    "lead":   (10, [(0xFC78E, 4770)], 848, "10d41f1d09", 122.6),    # the soundtrack's lead
    "flute":  (11, [(0xFDA30, 171)], 256, "3c5221c1b7", 48.0),
    "kick":   (20, [(0xFDAED, 909)], None, "6b1212c28d", None),
    "hat":    (21, [(0xFDE7A, 1413)], None, "a12bd2dcc1", None),
    "tom":    (22, [(0xFE3FF, 78), (0xF0002, 2631)], None, "ffd05bcfde", None),
    "snare":  (25, [(0xF0A49, 5634)], None, "4e42a001bd", None),
    "cymbal": (26, [(0xF204B, 3384)], None, "4c76e2c70c", None),    # open hat / crash
}


def decode(brr):
    """S-DSP BRR decoder -> 16-bit samples"""
    out, p1, p2 = [], 0, 0
    for pos in range(0, len(brr), 9):
        head = brr[pos]
        shift, filt = head >> 4, head >> 2 & 3
        for byte in brr[pos + 1:pos + 9]:
            for n in (byte >> 4, byte & 15):
                n -= (n & 8) << 1
                s = (n << shift) >> 1 if shift <= 12 else (n & ~2047)
                q2 = p2 >> 1
                if filt >= 2:
                    s += p1 - q2
                    s += ((q2 >> 4) + ((-3 * p1) >> 6) if filt == 2
                          else ((-13 * p1) >> 7) + ((3 * q2) >> 4))
                elif filt:
                    s += (p1 >> 1) + ((-p1) >> 5)
                s = max(-32768, min(32767, s))
                s = ((s * 2 + 32768) & 65535) - 32768
                out.append(s)
                p2, p1 = p1, s
        if head & 1:
            break
    return out


def main():
    rom = Path(sys.argv[1]) if len(sys.argv) > 1 else ROM
    if not rom.exists():
        raise SystemExit(f"Turtles in Time ROM not found: {rom} (set TURTLES_ROM)")
    data = rom.read_bytes()
    BANK.mkdir(exist_ok=True)
    meta, total = {}, 0
    for name, (src, parts, loop, sha, period) in SAMPLES.items():
        brr = b"".join(data[o:o + n] for o, n in parts)
        if hashlib.sha1(brr).hexdigest()[:10] != sha:
            raise SystemExit(f"{name}: different bytes at {parts}; not the expected ROM")
        pcm = decode(brr)
        assert len(pcm) == len(brr) // 9 * 16, name
        with wave.open(str(BANK / f"{name}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(32000)
            w.writeframes(b"".join(s.to_bytes(2, "little", signed=True) for s in pcm))
        meta[name] = dict(source=src, length=len(pcm), loop=loop, period=period,
                          brrBytes=len(brr), sha1=sha)
        total += len(brr)
    (BANK / "bank.json").write_text(json.dumps(
        dict(rom=rom.name, romSha1=hashlib.sha1(data).hexdigest(), samples=meta), indent=1) + "\n")
    print(f"{len(meta)} samples, {total} bytes of BRR -> {BANK}")


if __name__ == "__main__":
    main()
