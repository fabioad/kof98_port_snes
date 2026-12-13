#!/usr/bin/env python3
"""Build the M1VID1 logo animation that introduces the character select.

Source: the 28 clean frames extracted from ``intro_select_char.mp4``
(88.133 s -> 89.033 s), stored in ``assets/video/select_title/source``.
They are the HUD-free 480x360 crop (letterbox removed, INSERT COIN /
LEVEL-4 / CREDIT-00 reconstructed) produced from the raw capture.

The container is the same M1VID1 format the opening video uses
(``tools/build_intro_m1vid.py`` / ``tools/build_endings.build_frame``):
256x224, 4 bpp, four 15-colour palette bands.

Timing: the source runs at 30 fps for 1.0 s.  The SNES player streams each
frame during the previous frame's display, one 4864-byte chunk per tick, so a
frame's payload must fit the ticks it is on screen.  Sampling every other
source frame (15 fps) gives 14 frames whose payloads fit inside **60 ticks**
= 1.00 s at 60 Hz, the exact duration of the extracted animation.  The last
frame has no successor, so it only needs a minimum hold.

Container M1VID1:

    u8  magic[8]       "M1VID1\\0\\0"
    u16 width          256
    u16 height         224
    u16 fps            15
    u16 flags          0
    u32 frame_count    14
    u32 duration_ms    1000
    table               14 * (u32 offset, u16 chr_len, u16 ticks)
    data                chr_len bytes CHR, 2048-byte map, 128-byte palette
"""
import argparse
import json
import math
import shutil
import struct
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_endings import build_frame                  # noqa: E402

SRC = ROOT / "assets/video/select_title/source"
OUT = ROOT / "assets/video/select_title/kof98_title.m1vid"
W, H = 256, 224
FPS = 15
STEP = 2                      # 30 fps source -> 15 fps video
TOTAL_TICKS = 46              # streaming minimum at 8 colours/band
CHUNK_BYTES = 4864            # one staged chunk per tick (see msu_intro.asm)
MAP_BYTES = 2048
MIN_TICKS = 2                 # one frame flash guard


def _need(chr_len):
    return math.ceil((chr_len + MAP_BYTES) / CHUNK_BYTES)


def schedule(chr_lens, budget=TOTAL_TICKS):
    """Per-frame display ticks.

    Frame i is on screen while frame i+1 streams, so its ticks must cover the
    *next* payload.  The last frame has no successor and keeps the minimum
    hold.  Leftover ticks go to the shortest frames so the table still totals
    TOTAL_TICKS.
    """
    need = [_need(c) for c in chr_lens]
    ticks = [max(need[i + 1], MIN_TICKS) for i in range(len(need) - 1)]
    ticks.append(MIN_TICKS)
    if sum(ticks) > budget:
        raise SystemExit(f"{len(ticks)} frames need {sum(ticks)} ticks, "
                         f"budget {budget}")
    slack = budget - sum(ticks)
    order = sorted(range(len(ticks)), key=lambda i: (ticks[i], i))
    for k in range(slack):
        ticks[order[k % len(order)]] += 1
    return ticks, need


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--frames", type=Path, default=SRC)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--step", type=int, default=STEP)
    ap.add_argument("--colors", type=int, default=8)
    ap.add_argument("--blur", type=float, default=0.0)
    ap.add_argument("--ticks", type=int, default=TOTAL_TICKS,
                    help="display-tick budget (60 = 1.00 s)")
    args = ap.parse_args()

    src = sorted(args.frames.glob("kof98_title_*_t*.png"))
    if not src:
        raise SystemExit(f"no frames in {args.frames}")
    src = src[::args.step]
    args.out.parent.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp(prefix="m1logo_"))
    table = []
    payload = bytearray()
    try:
        for i, path in enumerate(src):
            base = tmp / f"f{i:03d}"
            build_frame(str(path), str(base), crop=None,
                        colors=args.colors, blur=args.blur)
            chr_data = base.with_suffix(".chr").read_bytes()
            map_data = base.with_suffix(".map").read_bytes()
            pal_data = base.with_suffix(".pal").read_bytes()
            if len(map_data) != MAP_BYTES or len(pal_data) != 128:
                raise SystemExit(f"frame {i}: map/pal {len(map_data)}/"
                                 f"{len(pal_data)}")
            table.append((len(payload), len(chr_data)))
            payload += chr_data + map_data + pal_data
            print(f"  frame {i + 1}/{len(src)}: {len(chr_data)}B chr")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    ticks, need = schedule([c for _, c in table], budget=args.ticks)
    duration_ms = round(sum(ticks) * 1000 / 60)
    header = b"M1VID1\0\0"
    header += struct.pack("<HHHH", W, H, FPS, 0)
    header += struct.pack("<II", len(table), duration_ms)
    for i, (off, chr_len) in enumerate(table):
        header += struct.pack("<IHH", off, chr_len, ticks[i])
    args.out.write_bytes(header + payload)
    print(f"wrote {args.out} ({len(header) + len(payload)} bytes, "
          f"{len(table)} frames, {sum(ticks)} ticks = {duration_ms} ms)")
    print(f"  need/frame {need}")
    print(f"  ticks/frame {ticks}")

    manifest = ROOT / "assets/video/select_title/manifest.json"
    manifest.write_text(json.dumps({
        "source": str(SRC.relative_to(ROOT)),
        "file": str(args.out.relative_to(ROOT)),
        "resolution": [W, H],
        "format": "M1VID1",
        "fps": FPS,
        "source_span_seconds": 1.0,
        "frame_count": len(table),
        "ticks": sum(ticks),
        "duration_ms": duration_ms,
        "tick_schedule": ticks,
        "bytes": len(header) + len(payload),
    }, indent=2) + "\n")


if __name__ == "__main__":
    main()
