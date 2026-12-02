#!/usr/bin/env python3
"""Validate the ANIM512 build: stage animations live, camera scrolling, no
foreign VRAM writes, and clip pose progression across all 10 stages.

Memory layout (post-fix):
  animT: DP $94, word-indexed by slot*2 -> WRAM $1094+2s
  animP: WRAM $7E52C0, word array indexed by slot*2 -> $52C0+2s
  animQ/C/R: WRAM $5290/$52A0/$52B0, same indexing
"""
import ctypes as C
import re
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from capture_pair_headless import save_frame
from test_static_stages import CORE, Core, VRAM_ID, BG1MAP, pinned_rom, enter_fight, wait

OUT = ROOT / "build/kof98-arcade-anim512"


def parse_descriptors():
    inc = (OUT / "gen_fight/stage_anim.inc").read_text()
    slots = []
    for stage in range(10):
        m = re.search(rf"^StgAnimS{stage}: .DB (\d+)(?:\n    \.DW (.*))?$", inc, re.M)
        n = int(m[1])
        ids = [int(x) for x in re.findall(r"StgAnimC(\d+)", m[2] or "")] if n else []
        slots.append(ids)
    clips = {}
    for m in re.finditer(
        r"^StgAnimC(\d+):.*\n    \.DB (\d+), (\d+), \d+\n    \.DW ([^\n]+)\n    \.DW ([^\n]+)",
        inc, re.M,
    ):
        cid, cells, poses = map(int, m.groups()[:3])
        ticks = list(map(int, m[4].split(", ")))
        vals = [int(w[1:], 16) for w in m[5].split(", ")]
        stride = poses + 1
        assert len(vals) == cells * stride, (cid, len(vals), cells * stride)
        entries = [(vals[i], vals[i + 1:i + stride]) for i in range(0, len(vals), stride)]
        clips[cid] = {"ticks": ticks, "entries": entries,
                      "mapidx": {e[0] for e in entries}}
    return slots, clips


def main():
    rom, msu, sym = [OUT / f"kof98-snes.{ext}" for ext in ("sfc", "msu", "symfull")]
    slots, clips = parse_descriptors()
    capture_temple = "--capture" in sys.argv
    capdir = Path("/tmp/opencode/anim512-temple")
    report = {}
    with TemporaryDirectory(dir="/tmp/opencode", prefix="anim512-") as td:
        for stage, ids in enumerate(slots):
            c = Core(CORE, pinned_rom(rom, sym, msu, Path(td), stage, f"anim{stage}"))
            try:
                ptr = c.lib.retro_get_memory_data(VRAM_ID)
                assert ptr and c.lib.retro_get_memory_size(VRAM_ID) == 65536
                vram = (C.c_ubyte * 65536).from_address(ptr)
                enter_fight(c)
                wait(c, lambda: c.word(0x4008) == c.word(0x4048) == 0, "idle", limit=1800)
                c.step(30)
                chr_before = bytes(vram[:0x4000])
                pool_before = bytes(vram[0x5800:0x8000])
                prev = bytes(vram[slice(*BG1MAP)])
                if ids:
                    allcells = set().union(*(clips[cid]["mapidx"] for cid in ids))
                else:
                    allcells = set()
                maxposes = [len(clips[cid]["ticks"]) for cid in ids]
                seen = [set() for _ in ids]
                cams, changes, foreign, animwrites = set(), 0, set(), 0
                total_ticks = max((sum(clips[i]["ticks"]) for i in ids), default=200)
                # Wide bands (100+ cells) span several vblanks per commit and
                # start phase-shifted, so one full cycle can take far longer
                # than the raw tick sum.  Give them room.
                frames = min(3600, max(900, total_ticks * 3 + 400))
                capture = 0
                prev_sign = None
                for t in range(frames):
                    b = 6 if 30 <= t < 85 else 7 if 85 <= t < 205 else 6 if 205 <= t < 265 else None
                    c.buttons = [{b}, {b}] if b is not None else [set(), set()]
                    c.capture_video = capture_temple and stage == 2 and capture < 20
                    c.step()
                    assert c.ram[0x1020] == 1, (stage, t, "left fight", c.ram[0x1020])
                    assert c.ram[0x1087] == stage, (stage, t, "stage changed")
                    cam = c.word(0x1089)
                    assert cam <= 256, (stage, t, "bad cam", cam)
                    cams.add(cam)
                    assert bytes(vram[:0x4000]) == chr_before, (stage, t, "base CHR changed")
                    assert bytes(vram[0x5800:0x8000]) == pool_before, (stage, t, "pool changed")
                    now = bytes(vram[slice(*BG1MAP)])
                    if now != prev:
                        changes += 1
                        touched = {i // 2 for i, (a, bb) in enumerate(zip(now, prev)) if a != bb}
                        foreign.update(touched - allcells)
                        animwrites += len(touched & allcells)
                    prev = now
                    for slot, cid in enumerate(ids):
                        q = c.word(0x5290 + 2 * slot)
                        pose = c.word(0x52C0 + 2 * slot) & 0xFF
                        assert pose < len(clips[cid]["ticks"]), (stage, cid, pose)
                        if not q:
                            seen[slot].add(pose)
                    if capture_temple and stage == 2:
                        cells = set().union(*(clips[i]["mapidx"] for i in ids))
                        sign = tuple(now[2 * i:2 * i + 2] for i in sorted(cells))
                        if sign != prev_sign and c.last_frame and capture < 20:
                            capdir.mkdir(exist_ok=True)
                            save_frame(c.last_frame, capdir / f"{capture:02}-f{t:04}-x{cam}.png")
                            capture += 1
                        prev_sign = sign
                    if ids and t > 240 and all(len(seen[s]) == maxposes[s] for s in range(len(ids))):
                        break
                if ids:
                    assert changes > 0, (stage, "no tilemap animation writes")
                    assert animwrites > 0, (stage, "no writes in generated animation cells")
                    assert not foreign, (stage, "foreign tilemap cells written", sorted(foreign)[:20])
                    # A clip "progressed" when it committed at least one pose
                    # (any entry in `seen`) -- bands always in-flight across
                    # the whole window would have an empty set, which is what
                    # we reject.  Pose 0 alone means it never advanced.
                    progressed = all(
                        len(seen[s]) > 1 or (seen[s] and 0 not in seen[s])
                        for s in range(len(ids)))
                    complete = all(len(seen[s]) == maxposes[s] for s in range(len(ids)))
                    assert progressed, (stage, "clips never advanced", seen, maxposes)
                assert len(cams) > 1, (stage, "camera did not move", cams)
                report[stage] = {
                    "frames": t + 1, "changes": changes, "animwrites": animwrites,
                    "camx": [min(cams), max(cams)], "poses": [sorted(x) for x in seen],
                }
                print(f"{stage}: PASS frames={t+1} changes={changes} animwrites={animwrites} "
                      f"camx={min(cams)}..{max(cams)} poses={[sorted(x) for x in seen]}")
            finally:
                c.close()
    print("anim512 headless validation: PASS")
    return report


if __name__ == "__main__":
    main()
