#!/usr/bin/env python3
"""Showcase video: the animated opening, then CPU x CPU matches on set stages.

Two steps, so that the best take of each match can be picked in between:

    python3 tools/capture_showcase_video.py take DIR opening
    python3 tools/capture_showcase_video.py take DIR kyo:iori:8 --seed 3
    python3 tools/capture_showcase_video.py join OUT.mp4 DIR/a.mkv DIR/b.mkv ...

A match is P1:P2:STAGE (index in build_stages.sorted_stage_paths).  Versus
draws its stage, so the take runs a temporary copy of the ROM with that draw
pinned; nothing else differs.  The save RAM starts empty, i.e. the defaults a
new cartridge has (FIGHTER SCALE = SNES).  --seed only waits some extra frames
in the select screen, which changes how the CPU plays.
"""
import argparse
import json
import subprocess
import sys
import wave
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import luta_cpu as L                                            # noqa: E402
from calibration.headless import Core                           # noqa: E402
from capture_bout_video import av_info, frame_rgb               # noqa: E402
from test_static_stages import pinned_rom                       # noqa: E402

ROM = ROOT / "kof98-snes.sfc"
STAGEIDX, POWER = 0x1087, (0x4030, 0x4070)
FADE = 0.35


class Take:
    """Lossless 256x224 video + PCM; both start and stop on the same frame."""

    def __init__(self, core, path):
        info = av_info(core)
        self.core, self.path, self.frames = core, path, 0
        self.fps = info.timing.fps
        self.rate = int(round(info.timing.sample_rate))
        core.capture_video = core.capture_audio = True
        self.video = path.with_suffix(".v.mkv")
        self.ff = subprocess.Popen(
            ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo",
             "-pix_fmt", "rgb24", "-s", "256x224", "-r", f"{self.fps:.6f}",
             "-i", "-", "-c:v", "ffv1", "-pix_fmt", "bgr0", str(self.video)],
            stdin=subprocess.PIPE)
        core.audio_pcm = []

    def step(self):
        self.core.step(1)
        raw, w, h = frame_rgb(self.core.last_frame)
        assert (w, h) == (256, 224), (w, h)
        self.ff.stdin.write(raw)
        self.frames += 1

    def close(self):
        self.ff.stdin.close()
        assert self.ff.wait() == 0, "ffmpeg"
        wav = self.path.with_suffix(".wav")
        with wave.open(str(wav), "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(self.rate)
            w.writeframes(b"".join(self.core.audio_pcm))
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i",
                        str(self.video), "-i", str(wav), "-c", "copy",
                        str(self.path)], check=True)
        self.video.unlink()
        wav.unlink()


def opening(out):
    core = Core(L.DEFAULT_CORE, ROM, None)
    try:
        take, states, title = Take(core, out), [], 0
        while title < 60 * 5:
            take.step()
            gs = core.ram[L.GS]
            if not states or states[-1][1] != gs:
                states.append((take.frames, gs))
            seen = any(s == 14 for _f, s in states)
            title = title + 1 if seen and gs == 0 else 0
            assert take.frames < 60 * 150, states
        take.close()
        return {"frames": take.frames, "fps": take.fps, "states": states}
    finally:
        core.close()


def match(out, p1, p2, stage, seed, level):
    roster = {c.key: c for c in L.load_roster().values()}
    a, b = roster[p1], roster[p2]
    with TemporaryDirectory(prefix="showcase-",
                            dir=Path.home() / ".cache") as td:
        rom = pinned_rom(ROM, ROM.with_suffix(".sym"), ROM.with_suffix(".msu"),
                         Path(td), stage, f"s{stage}")
        for pcm in ROOT.glob("kof98-snes-*.pcm"):
            link = rom.with_name(pcm.name.replace("kof98-snes", rom.stem))
            link.symlink_to(pcm)
        core = Core(L.DEFAULT_CORE, rom, None)
        try:
            L.boot_to_select(core)
            core.step(1 + seed * 7)
            L.start_fight(core, a, b, level, skip_intro=False)
            take, log, last, spent = Take(core, out), [], None, [0, 0]
            power = [0, 0]
            while take.frames < 60 * 260:
                take.step()
                gs = core.ram[L.GS]
                wins = [core.ram[L.WINS1], core.ram[L.WINS2]]
                if (gs, wins) != last:
                    last = gs, wins
                    log.append([take.frames, gs, *wins,
                                core.word(L.HP1), core.word(L.HP2)])
                if gs == 1:
                    assert core.ram[STAGEIDX] == stage, core.ram[STAGEIDX]
                    assert (core.ram[L.SEL1], core.ram[L.SEL2]) == (a.id, b.id)
                    for i in (0, 1):
                        now = core.word(POWER[i])
                        spent[i] += now + 400 < power[i]
                        power[i] = now
                if gs == 5:
                    break
            take.close()
            return {"frames": take.frames, "fps": take.fps, "log": log,
                    "supers": spent}
        finally:
            core.close()


def join(out, takes, cuts):
    """Concatenate with short fades; 256x224 -> 1440x1080 (the 4:3 of a TV)."""
    cmd, graph, pads = ["ffmpeg", "-y", "-loglevel", "error"], [], ""
    for i, path in enumerate(takes):
        start, end = cuts[i]
        span = end - start
        cmd += ["-i", str(path)]
        graph += [
            f"[{i}:v]trim={start:.4f}:{end:.4f},setpts=PTS-STARTPTS,"
            "scale=1280:1120:flags=neighbor,scale=1440:1080:flags=bicubic:"
            "out_color_matrix=bt709:out_range=tv,setsar=1,format=yuv420p,"
            f"fade=in:st=0:d={FADE},fade=out:st={span - FADE:.4f}:d={FADE}"
            f"[v{i}]",
            f"[{i}:a]atrim={start:.4f}:{end:.4f},asetpts=PTS-STARTPTS,"
            f"aresample=48000,apad,atrim=0:{span:.4f},"
            f"afade=in:st=0:d=0.05,afade=out:st={span - FADE:.4f}:d={FADE}"
            f"[a{i}]"]
        pads += f"[v{i}][a{i}]"
    # The console runs at 60.0988 fps; video sites take 60 at most.
    graph.append(f"{pads}concat=n={len(takes)}:v=1:a=1[c][a];[c]fps=60[v]")
    subprocess.run(cmd + [
        "-filter_complex", ";".join(graph), "-map", "[v]", "-map", "[a]",
        "-c:v", "libx264", "-preset", "medium", "-crf", "17",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc",
        "bt709", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart",
        str(out)], check=True)


def duration(path):
    return float(subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of",
         "csv=p=0", str(path)], check=True, capture_output=True,
        text=True).stdout)


def main():
    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="what", required=True)
    t = sub.add_parser("take")
    t.add_argument("dir", type=Path)
    t.add_argument("scene", help="opening or P1:P2:STAGE")
    t.add_argument("--seed", type=int, default=0)
    t.add_argument("--level", type=int, default=8)
    j = sub.add_parser("join")
    j.add_argument("out", type=Path)
    j.add_argument("takes", nargs="+", help="FILE[@start-end] in seconds")
    args = ap.parse_args()
    if args.what == "take":
        args.dir.mkdir(parents=True, exist_ok=True)
        if args.scene == "opening":
            out = args.dir / "opening.mkv"
            info = opening(out)
        else:
            p1, p2, stage = args.scene.split(":")
            out = args.dir / f"{p1}_{p2}_{args.seed}.mkv"
            info = match(out, p1, p2, int(stage), args.seed, args.level)
        out.with_suffix(".json").write_text(json.dumps(info) + "\n")
        print(out.name, json.dumps(info), flush=True)
        return
    files, cuts = [], []
    for item in args.takes:
        name, _, span = item.partition("@")
        start, end = map(float, span.split("-")) if span else (0, duration(name))
        files.append(name)
        cuts.append((start, end))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    join(args.out, files, cuts)


if __name__ == "__main__":
    main()
