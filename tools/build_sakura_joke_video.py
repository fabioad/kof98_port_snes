#!/usr/bin/env python3
"""Assemble the Sakura "colada" combo video with the ending gag.

Parts:
  * five glued combo captures (capture_sakura_glue_parts.py);
  * ending: one Flower Kick (capture_fk_frames.py) slowed 4x and repeated
    twice while the camera zooms into the skirt;
  * Jose Genuino's clip blended over the right side of the ending at 55%
    opacity, with his voice on top;
  * Care.mp3 replaces the ending background for 5 s and fades out at 4-5 s.

The ending video is slowed down; the Care music and Jose's voice are mixed
at their normal speed in a separate audio graph.

    python3 tools/build_sakura_joke_video.py
    # -> work/videos/sakura_flower_combo_joke.mp4
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PARTS = ROOT / "work" / "videos" / "flower_parts"
OUT_W, OUT_H = 1024, 768
FPS = 60
FK_START, FK_END = 3, 48          # state 64 frames inside fk_XX.png
PASSES = 2
SLOW = 4
CORONEL = ROOT / "coronel_genuino.mp4"
CARE = ROOT / "Care.mp3"


def smoothstep(t):
    return t * t * (3 - 2 * t)


def render_ending(fk_dir, out):
    """Slow-motion Flower Kick with a repeated zoom into the skirt."""
    crop_w0, crop_w1 = 256, 108
    cx0, cy0 = 128, 112            # screen centre
    cx1, cy1 = 112, 132            # skirt centre
    frames = {i: Image.open(fk_dir / f"fk_{i:02d}.png").convert("RGB")
              for i in range(FK_START, FK_END + 1)}
    count = len(frames) * SLOW
    proc = subprocess.Popen(
        ["ffmpeg", "-y", "-loglevel", "error",
         "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{OUT_W}x{OUT_H}",
         "-r", str(FPS), "-i", "pipe:0",
         "-f", "lavfi", "-i", "anullsrc=r=32000:cl=stereo",
         "-c:v", "libx264", "-preset", "medium", "-crf", "18",
         "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "128k",
         "-shortest", "-movflags", "+faststart", str(out)],
        stdin=subprocess.PIPE)
    written = 0
    try:
        for _pass in range(PASSES):
            for j in range(count):
                t = j / max(1, count - 1)
                e = smoothstep(t)
                cw = crop_w0 + (crop_w1 - crop_w0) * e
                ch = cw * 224 / 256
                cx = cx0 + (cx1 - cx0) * e
                cy = cy0 + (cy1 - cy0) * e
                x0 = min(max(cx - cw / 2, 0), 256 - cw)
                y0 = min(max(cy - ch / 2, 0), 224 - ch)
                fi = FK_START + j // SLOW
                img = frames[fi]
                crop = img.crop((round(x0), round(y0),
                                 round(x0 + cw), round(y0 + ch)))
                proc.stdin.write(crop.resize((OUT_W, OUT_H),
                                             Image.NEAREST).tobytes())
                written += 1
    finally:
        proc.stdin.close()
        if proc.wait() != 0:
            raise SystemExit("ending ffmpeg failed")
    return written / FPS


def duration(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "json", str(path)], check=True, capture_output=True)
    return float(json.loads(out.stdout)["format"]["duration"])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--parts", type=Path, default=PARTS)
    ap.add_argument("--output", type=Path,
                    default=ROOT / "work" / "videos" /
                    "sakura_flower_combo_joke.mp4")
    ap.add_argument("--no-alpha", action="store_true",
                    help="draw Jose fully opaque")
    ap.add_argument("--dub1", type=Path,
                    help="dubbed first phrase (replaces Jose's audio)")
    ap.add_argument("--dub2", type=Path,
                    help="dubbed second phrase")
    ap.add_argument("--dub1-delay", type=float, default=0.39,
                    help="seconds after the ending starts for phrase 1")
    ap.add_argument("--dub2-delay", type=float, default=4.53,
                    help="seconds after the ending starts for phrase 2")
    args = ap.parse_args()

    segs = [args.parts / f"seg_{o}.mp4"
            for o in ("ryu", "kyo", "iori", "linfen", "ken")]
    for s in segs:
        if not s.exists():
            raise SystemExit(f"missing {s}; run capture_sakura_glue_parts.py")
    if not CORONEL.exists() or not CARE.exists():
        raise SystemExit("coronel_genuino.mp4 / Care.mp3 missing")

    ending = args.parts / "ending_slowmo.mp4"
    end_len = render_ending(args.parts / "fk", ending)
    tend = sum(duration(s) for s in segs)
    print(f"gameplay {tend:.2f}s + ending {end_len:.2f}s")

    inputs = []
    for s in segs:
        inputs += ["-i", str(s)]
    inputs += ["-i", str(ending), "-i", str(CORONEL), "-i", str(CARE)]
    dub1_idx = dub2_idx = None
    if args.dub1:
        dub1_idx = len(inputs) // 2
        inputs += ["-i", str(args.dub1)]
    if args.dub2:
        dub2_idx = len(inputs) // 2
        inputs += ["-i", str(args.dub2)]

    alpha = 1.0 if args.no_alpha else 0.70
    fc = []
    fc.append("".join(f"[{i}:v][{i}:a]" for i in range(6)) +
              "concat=n=6:v=1:a=1[basev][basea]")
    fc.append(f"[6:v]crop=240:360:400:0,scale=260:390,format=rgba,"
              f"colorchannelmixer=aa={alpha},trim=0:6,"
              f"setpts=PTS-STARTPTS+{tend:.4f}/TB[colv]")
    fc.append("[basev][colv]overlay=x=W-w-30:y=210:"
              "eof_action=pass:shortest=0[v]")
    fc.append(f"[7:a]atrim=0:5,asetpts=PTS-STARTPTS,aresample=32000,"
              f"afade=t=out:st=4:d=1,volume=0.9,"
              f"adelay={int(tend * 1000)}|{int(tend * 1000)}[care]")
    if dub1_idx is not None:
        # Dubbed Jose: two phrases at the original beat (speech at +0.39 s,
        # second phrase at +4.53 s), mixed over the Care music.  The music
        # and the dub both stay at normal speed while the picture is slowed.
        d1_ms = int((tend + args.dub1_delay) * 1000)
        fc.append(f"[{dub1_idx}:a]aresample=32000,"
                  f"aformat=channel_layouts=stereo,volume=1.0,"
                  f"adelay={d1_ms}|{d1_ms}[dub1]")
        mix = "[basea][care][dub1]"
        names = 3
        if dub2_idx is not None:
            d2_ms = int((tend + args.dub2_delay) * 1000)
            fc.append(f"[{dub2_idx}:a]aresample=32000,"
                      f"aformat=channel_layouts=stereo,volume=1.0,"
                      f"adelay={d2_ms}|{d2_ms}[dub2]")
            mix += "[dub2]"
            names = 4
        fc.append(f"{mix}amix=inputs={names}:duration=first:"
                  "normalize=0,alimiter=limit=0.95[a]")
    else:
        fc.append(f"[6:a]atrim=0:6,asetpts=PTS-STARTPTS,aresample=32000,"
                  f"volume=1.0,adelay={int(tend * 1000)}|"
                  f"{int(tend * 1000)}[colaud]")
        fc.append("[basea][care][colaud]amix=inputs=3:duration=first:"
                  "normalize=0,alimiter=limit=0.95[a]")

    cmd = (["ffmpeg", "-y", "-loglevel", "error"] + inputs +
           ["-filter_complex", ";".join(fc),
            "-map", "[v]", "-map", "[a]",
            "-c:v", "libx264", "-preset", "medium", "-crf", "18",
            "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k",
            "-movflags", "+faststart", str(args.output)])
    subprocess.run(cmd, check=True)
    print(f"wrote {args.output} ({duration(args.output):.2f}s)")


if __name__ == "__main__":
    main()
