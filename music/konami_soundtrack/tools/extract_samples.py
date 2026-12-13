#!/usr/bin/env python3
"""Extract the sample bank (BRR instruments) of Castlevania: Dracula X.

The soundtrack ROM must use the game's own timbres, not the Final Fight Guy
bank used by the FFG projects.  Every SPC dump shares the same DSP sample
directory (DIR = $0400):

  slot 0..21   shared bank, $5800-$A371, identical in all 20 dumps
  slot 22..63  per-song bank, $A372-$FFFF, reloaded for each track

The driver writes the DIR once, so a slot always points at the same ARAM
address; what changes per track is the data loaded there.  This script
decodes every unique sample across all dumps and writes:

  brr/sNN.brr          raw BRR blocks
  wav/sNN.wav          decoded PCM at 32 kHz
  catalog.json         slot, address, loop info, measured pitch, brightness

Sample ids in catalog.json are stable and are what dx_bank/samples.json
refers to.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SPC_DIR = ROOT / "music/konami_soundtrack/spc"
OUT = ROOT / "music/konami_soundtrack/samples"

DIR = 0x0400
SHARED_SLOTS = 22          # slots 0..21 live in the shared bank


def brr_decode(ram: bytes, start: int) -> tuple[list[int], bytes, bool]:
    """Decode one BRR chain -> (pcm, raw brr, loops)."""
    out: list[int] = []
    p1 = p2 = 0
    pos = start
    raw = bytearray()
    for _ in range(4096):
        if pos + 9 > len(ram):
            break
        hdr = ram[pos]
        shift = hdr >> 4
        filt = (hdr >> 2) & 3
        raw += ram[pos:pos + 9]
        for i in range(16):
            b = ram[pos + 1 + i // 2]
            n = (b >> 4) if i % 2 == 0 else (b & 15)
            if n >= 8:
                n -= 16
            s = (n << shift) >> 1 if shift <= 12 else (-2048 if n < 0 else 0)
            if filt == 1:
                s += p1 + ((-p1) >> 4)
            elif filt == 2:
                s += (p1 << 1) + ((-p1 * 3) >> 5) - p2 + (p2 >> 4)
            elif filt == 3:
                s += (p1 << 1) + ((-p1 * 13) >> 6) - p2 + ((p2 * 3) >> 4)
            s = max(-32768, min(32767, s))
            s = ((s << 1) & 0xFFFF)
            s = s - 0x10000 if s & 0x8000 else s
            s >>= 1
            p2, p1 = p1, s
            out.append(s << 1)
        pos += 9
        if hdr & 1:
            return out, bytes(raw), bool(hdr & 2)
    return out, bytes(raw), False


def f0_period(pcm: list[int], lo: int, hi: int, rate: int = 32000) -> float | None:
    """Fundamental period in samples, by normalised autocorrelation on the
    looped region.  Returns None when the region is too short or aperiodic."""
    seg = pcm[lo:hi]
    if len(seg) < 64:
        return None
    mean = sum(seg) / len(seg)
    seg = [x - mean for x in seg]
    best, best_lag = 0.0, None
    # a musical note at 32 kHz is 30..4000 Hz -> period 8..1066 samples
    for lag in range(8, min(len(seg) // 2, 1200)):
        num = sum(seg[i] * seg[i + lag] for i in range(len(seg) - lag))
        den = (sum(x * x for x in seg[:-lag]) *
               sum(x * x for x in seg[lag:])) ** 0.5
        if den <= 0:
            continue
        r = num / den
        if r > best:
            best, best_lag = r, lag
    if best < 0.5 or best_lag is None:
        return None
    # refine with the first strong peak (avoid locking on a harmonic)
    for lag in range(8, best_lag):
        num = sum(seg[i] * seg[i + lag] for i in range(len(seg) - lag))
        den = (sum(x * x for x in seg[:-lag]) *
               sum(x * x for x in seg[lag:])) ** 0.5
        if den > 0 and num / den > best * 0.92:
            return float(lag)
    return float(best_lag)


def brightness(pcm: list[int], lo: int, hi: int, rate: int = 32000) -> float:
    """Spectral centroid in Hz over the looped region (crude DFT on a
    decimated window; enough to tell dark bass from bright leads)."""
    seg = pcm[lo:min(hi, lo + 2048)]
    n = len(seg)
    if n < 64:
        return 0.0
    step = max(1, n // 512)
    seg = seg[::step]
    n = len(seg)
    mean = sum(seg) / n
    seg = [x - mean for x in seg]
    num = den = 0.0
    # evaluate 48 log-spaced bins 60 Hz .. 8 kHz
    for k in range(48):
        f = 60.0 * (8000.0 / 60.0) ** (k / 47)
        w = 2 * 3.141592653589793 * f / (rate / step)
        re = im = 0.0
        for i, x in enumerate(seg):
            ang = w * i
            re += x * __import__("math").cos(ang)
            im -= x * __import__("math").sin(ang)
        mag = (re * re + im * im) ** 0.5
        num += f * mag
        den += mag
    return num / den if den else 0.0


def load_spc(path: Path) -> tuple[bytes, bytes, str, int]:
    d = path.read_bytes()
    ram = d[0x100:0x10100]
    dsp = d[0x10100:0x10180]
    title = d[0x2E:0x2E + 32].split(b"\0")[0].decode("latin1")
    pc = d[0x24] | (d[0x25] << 8)
    return ram, dsp, title, pc


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--spc-dir", type=Path, default=SPC_DIR)
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()

    out = args.out
    (out / "brr").mkdir(parents=True, exist_ok=True)
    (out / "wav").mkdir(parents=True, exist_ok=True)

    spcs = sorted(args.spc_dir.glob("dx-*.spc"))
    if not spcs:
        raise SystemExit(f"no SPC dumps in {args.spc_dir}")

    seen: dict[str, dict] = {}
    catalog = {"samples": [], "tracks": []}

    for path in spcs:
        ram, dsp, title, pc = load_spc(path)
        if dsp[0x5D] << 8 != DIR:
            raise SystemExit(f"{path.name}: unexpected DIR {dsp[0x5D] << 8:04X}")
        catalog["tracks"].append({"spc": path.name, "title": title,
                                  "pc": f"{pc:04X}", "dir": f"{DIR:04X}"})
        for slot in range(64):
            off = DIR + 4 * slot
            start = ram[off] | (ram[off + 1] << 8)
            loop = ram[off + 2] | (ram[off + 3] << 8)
            if start < 0x0500 or start >= 0x10000:
                continue
            pcm, raw, loops = brr_decode(ram, start)
            if len(pcm) < 32:
                continue
            key = hashlib.sha1(raw).hexdigest()
            if key in seen:
                seen[key]["slots"].add(slot)
                continue
            length = len(pcm)
            loop_sample = None
            if loops and loop >= start:
                loop_sample = (loop - start) // 9 * 16
            lo = loop_sample if loop_sample is not None else min(length // 4, 2048)
            period = f0_period(pcm, lo, length)
            entry = {
                "sha1": key,
                "slot": slot,
                "slots": {slot},
                "start": f"{start:04X}",
                "loop": f"{loop:04X}",
                "loops": loops,
                "length": length,
                "loopSample": loop_sample,
                "period": round(period, 2) if period else None,
                "f0": round(32000 / period, 2) if period else None,
                "brightness": round(brightness(pcm, lo, length), 1),
                "peak": max((abs(x) for x in pcm), default=0),
                "tracks": [path.name],
            }
            seen[key] = entry
            catalog["samples"].append(entry)

    # stable ids: shared slots 0..21 first (by slot), then the rest by pitch
    def sort_key(e: dict):
        slot = e["slot"]
        return (0, slot, 0) if slot < SHARED_SLOTS else (1, 0, -(e["period"] or 0))

    catalog["samples"].sort(key=sort_key)
    for i, e in enumerate(catalog["samples"]):
        e["id"] = i
        e["slots"] = sorted(e["slots"])

    # second pass: write the files.  Per-song samples only exist in the dump
    # that holds them, so collect raw blocks from every dump.
    raw_of: dict[str, bytes] = {}
    pcm_of: dict[str, list[int]] = {}
    for path in spcs:
        ram = load_spc(path)[0]
        for slot in range(64):
            off = DIR + 4 * slot
            start = ram[off] | (ram[off + 1] << 8)
            if start < 0x0500 or start >= 0x10000:
                continue
            pcm, raw, loops = brr_decode(ram, start)
            if len(pcm) < 32:
                continue
            key = hashlib.sha1(raw).hexdigest()
            raw_of.setdefault(key, raw)
            pcm_of.setdefault(key, pcm)

    for e in catalog["samples"]:
        name = f"s{e['id']:02d}"
        (out / "brr" / f"{name}.brr").write_bytes(raw_of[e["sha1"]])
        pcm = pcm_of[e["sha1"]]
        with wave.open(str(out / "wav" / f"{name}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(32000)
            w.writeframes(b"".join(struct.pack("<h", max(-32768, min(32767, s)))
                                   for s in pcm))

    (out / "catalog.json").write_text(json.dumps(catalog, indent=1) + "\n")
    shared = [e for e in catalog["samples"] if e["slot"] < SHARED_SLOTS]
    print(f"{len(catalog['samples'])} unique samples from {len(spcs)} dumps "
          f"({len(shared)} in the shared bank)")
    for e in catalog["samples"][:40]:
        print(f"  s{e['id']:02d} slot {e['slot']:2d} slots {str(e['slots']):12s} "
              f"len {e['length']:5d} loop {str(e['loopSample']):5s} "
              f"f0 {str(e['f0']):8s} bright {e['brightness']:6.0f} "
              f"peak {e['peak']:5d}")
    print("->", out)


if __name__ == "__main__":
    main()
