#!/usr/bin/env python3
"""Side-by-side work-in-progress video: arcade footage (left), port (right).

Port side: the pad script found for each case is replayed from its setup
(positions/meter/MAX/red life before the first hit only) on the real ROM and
recorded frame by frame with its audio.  Arcade side: the matching cut of the
lesson videos in melhorias_jogabilidade/, or a MAME recording made with
tools/neogeo/lab when the lessons have no timestamp for the case.

    KOF_TREE=<tree> python3 tools/make_combo_video.py \
        --out work/videos/combos_arcade_vs_port.mp4 [--only A01 D01 ...]
"""
import argparse, json, os, subprocess, sys, tempfile, wave
from multiprocessing import get_context
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
import combo_solver as cs                                       # noqa: E402
import death_combo_finder as dcf                                # noqa: E402
from arcade_shortcuts import SHORTCUTS                          # noqa: E402
from capture_bout_video import av_info, frame_rgb               # noqa: E402

VID = ROOT / "melhorias_jogabilidade"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
W, H = 640, 480
# section 4 of the plan: kof98-input-shortcuts.mp4 timestamps
A_TIMES = {f"A{i:02d}": t for i, t in enumerate(
    "0:18 0:29 0:40 0:48 0:59 1:11 1:23 1:36 1:47 1:59 2:12 2:23 2:33 2:43 "
    "2:51 3:01 3:16 3:29 3:40 3:51 3:59 4:08 4:19 4:30 4:41 4:50 5:02 5:16 "
    "5:30 5:40 5:51 6:02 6:16 6:30 6:43 6:53 7:06 7:20 7:31 7:46 7:59 8:10 "
    "8:20 8:29".split(), 1)}


def secs(t):
    m, s = t.split(":")
    return int(m) * 60 + float(s)


TAKES = ROOT / "work" / "videos" / "arcade_takes"


def take_cut(cid):
    """Arcade footage recorded by tools/neogeo/arcade_replay.py --record."""
    path = TAKES / f"{cid}.avi"
    if not path.exists():
        return None
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nw=1:nk=1", str(path)], text=True).strip()
    return (path, 0.0, float(out))


def arcade_cut(cid, extra):
    """(file, start, duration) of the arcade footage for one case.

    The lesson videos come first (that is the reference the plan measured);
    cases the lessons do not cover fall back to the MAME take recorded from
    the port's own inputs, which is what fills A45-A57.
    """
    if cid in extra:
        return extra[cid]
    if cid in A_TIMES:
        keys = sorted(A_TIMES)
        i = keys.index(cid)
        end = secs(A_TIMES[keys[i + 1]]) if i + 1 < len(keys) else 515.0
        return (VID / "kof98-input-shortcuts.mp4", secs(A_TIMES[cid]),
                end - secs(A_TIMES[cid]))
    if cid.startswith("D"):
        cat = json.loads((HERE / "kof98_death_combos.json").read_text())["combos"]
        ts = [secs(c["time"]) for c in cat]
        i = int(cid[1:]) - 1
        end = ts[i + 1] if i + 1 < len(ts) else 536.0
        return (VID / "kof98-death-combos.mp4", ts[i], end - ts[i])
    return take_cut(cid)


def record_port(rig, finder, frames, out_mp4, tail=150, require_ko=False):
    """Replay `frames` from the finder's root; write a lossless clip."""
    c = rig.core
    c.load(finder.root)
    info = av_info(c)
    fps, rate = info.timing.fps, info.timing.sample_rate
    c.capture_video = True; c.capture_audio = True; c.audio_pcm = []
    pcm = []
    raw = tempfile.NamedTemporaryFile(suffix=".rgb", delete=False)
    size = None
    idle = 0
    hp0 = c.word(cs.P2 + 0x10)
    hp_min = hp0
    seq = [set(f) for f in frames] + [set()] * 600
    n = 0
    for i, f in enumerate(seq):
        c.buttons[0] = f
        c.step(); n += 1
        hp_min = min(hp_min, c.word(cs.P2 + 0x10))
        rgb, w, h = frame_rgb(c.last_frame)
        size = size or (w, h)
        if (w, h) == size:
            raw.write(rgb)
        if i >= len(frames):
            busy = c.ram[cs.P1 + 8] not in (0, 3) or c.ram[cs.P2 + 8] in cs.HITSTATES
            idle = 0 if busy else idle + 1
            if idle > tail or c.word(cs.P2 + 0x10) == 0 and idle > 40:
                break
    raw.close()
    pcm = b"".join(c.audio_pcm or [])
    c.capture_video = c.capture_audio = False; c.audio_pcm = None
    if require_ko and hp_min != 0:
        os.unlink(raw.name)
        raise AssertionError(f"death combo failed in captured replay: "
                             f"victim HP minimum {hp_min}")
    wav = raw.name + ".wav"
    with wave.open(wav, "wb") as wf:
        wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(int(rate)); wf.writeframes(pcm)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24",
                    "-s", f"{size[0]}x{size[1]}", "-r", f"{fps}", "-i", raw.name,
                    "-i", wav, "-c:v", "libx264", "-qp", "0", "-preset", "ultrafast",
                    "-c:a", "aac", "-shortest", str(out_mp4)], check=True)
    os.unlink(raw.name); os.unlink(wav)
    # A KO resets the round, so the HP at the last frame is full again.
    return n / fps, hp0 - hp_min


def esc(s):
    return s.replace("\\", "\\\\").replace(":", "\\:").replace("'", "’").replace("%", "\\%")


def compose(arcade, port, out, title, left_note, right_note, dur_port, command=""):
    """One segment: arcade left, port right, labels, both audios mixed."""
    ins, fl = [], []
    if arcade:
        src, st, du = arcade
        ins += ["-ss", f"{st:.2f}", "-t", f"{du:.2f}", "-i", str(src)]
    else:
        ins += ["-f", "lavfi", "-t", f"{dur_port:.2f}", "-i", f"color=c=black:s={W}x{H}:r=60",
                "-f", "lavfi", "-t", f"{dur_port:.2f}", "-i", "anullsrc=r=44100:cl=stereo"]
    ins += ["-i", str(port)]
    pi = 1 if arcade else 2
    total = max(dur_port, arcade[2] if arcade else 0)
    text = lambda t, y, size=22: (f"drawtext=fontfile={FONT}:text='{esc(t)}':x=12:y={y}:"
                                  f"fontsize={size}:fontcolor=white:box=1:boxcolor=black@0.6")
    # Labels stay on the left panel.  A title across the join covers the
    # port's life bars when the command is long.
    left_top = text(title, 8, 22) + ("," + text(command, 36, 16) if command else "")
    fl.append(f"[0:v]scale={W}:{H}:force_original_aspect_ratio=decrease,pad={W}:{H}:(ow-iw)/2:(oh-ih)/2,"
              f"setsar=1,fps=60,tpad=stop_mode=clone:stop_duration={total:.2f},trim=duration={total:.2f},"
              + left_top + ","
              + text("ARCADE  " + left_note, H - 34) + "[a]")
    fl.append(f"[{pi}:v]scale={W}:{H}:flags=neighbor,setsar=1,fps=60,"
              f"tpad=stop_mode=clone:stop_duration={total:.2f},trim=duration={total:.2f},"
              + text("PORT SNES  " + right_note, H - 34) + "[b]")
    fl.append("[a][b]hstack=inputs=2[v]")
    aa = "1:a" if not arcade else "0:a"
    fl.append(f"[{aa}]aresample=44100,apad,atrim=duration={total:.2f},volume=0.5[x];"
              f"[{pi}:a]aresample=44100,apad,atrim=duration={total:.2f}[y];[x][y]amix=inputs=2:duration=longest[au]")
    subprocess.run(["ffmpeg", "-v", "error", "-y", *ins, "-filter_complex", ";".join(fl),
                    "-map", "[v]", "-map", "[au]", "-c:v", "libx264", "-crf", "22",
                    "-preset", "veryfast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "128k",
                    "-r", "60", str(out)], check=True)


def cases(only):
    """Every case with a replayable port script and a verified death-combo KO."""
    out = []
    sc_dir = ROOT / "work" / "arcade_shortcuts"
    shortcut_rig = None
    for cid in sorted(SHORTCUTS):
        if only and cid not in only:
            continue
        p = sc_dir / f"{cid}.json"
        if not p.exists():
            continue
        d = json.loads(p.read_text())
        if not d.get("ok"):
            continue
        ch, seq, *opt = SHORTCUTS[cid]
        if shortcut_rig is None:
            shortcut_rig = cs.Rig()
        setup = dict(gap=d["gap"], max_on="max" in opt)
        frames = [(step, [set(b) for b in fr], None)
                  for step, fr in d["sol"]]
        finder = cs.Search(shortcut_rig, ch, d.get("opp", "kyo"), **setup)
        result = finder.verify(frames, minimum_hits=len(seq.split()))
        if not result["pass"]:
            print(f"SKIP {cid}: shortcut replay failed "
                  f"({result['hits']} hits, {result['damage']} damage, "
                  f"continuous={result['continuous']})",
                  file=sys.stderr, flush=True)
            continue
        out.append(dict(id=cid, a=ch, v=d.get("opp", "kyo"), seq=seq,
                        setup=setup,
                        frames=[b for _, fr, _ in frames for b in fr], search=True,
                        note=f"{result['hits']} hits"))
    if shortcut_rig is not None:
        shortcut_rig.core.close()
    cat = json.loads((HERE / "kof98_death_combos.json").read_text())["combos"]
    death_rig = None
    for c in cat:
        i = c.get("inputs")
        if not i:
            continue
        if only and c["id"] not in only:
            continue
        if death_rig is None:
            death_rig = cs.Rig()
        s = i["finder"]
        finder = dcf.Finder(death_rig, i["attacker"], i["victim"],
                            gap=s["gap"], power=s["power"], max_on=s["max"],
                            hp1=s["hp1"], counter=s["counter"], lead=s["lead"],
                            x1=s["x1"])
        frames = [set(b) for b, n in i["frames"] for _ in range(n)]
        result = finder.verify([("script", frames, None)], minimum_hits=2, ko=True)
        if not result["pass"]:
            print(f"SKIP {c['id']}: replay is not a continuous KO "
                  f"({result['hits']} hits, {result['damage']} damage, "
                  f"ko={result['ko']})", file=sys.stderr, flush=True)
            continue
        out.append(dict(id=c["id"], a=i["attacker"], v=i["victim"],
                        seq=" ".join(i["steps"]),
                        kind="death",
                        setup=dict(gap=s["gap"], power=s["power"], max_on=s["max"],
                                   hp1=s["hp1"], counter=s["counter"], lead=s["lead"],
                                   x1=s["x1"]),
                         frames=frames,
                         note=f"{result['hits']} hits KO" + (" (adaptado)" if i.get("relaxed") else "")))
    if death_rig is not None:
        death_rig.core.close()
    extra = HERE / "roster_combos.json"
    if extra.exists():
        roster_rig = None
        for r in json.loads(extra.read_text()):
            r = dict(r, frames=[set(b) for b, n in r["frames"] for _ in range(n)])
            if only and r["id"] not in only:
                continue
            if roster_rig is None:
                roster_rig = cs.Rig()
            finder = dcf.Finder(roster_rig, r["a"], r["v"], **r["setup"])
            result = finder.verify([("script", r["frames"], None)],
                                   minimum_hits=2 if r["kind"] == "death" else 3,
                                   ko=r["kind"] == "death")
            if not result["pass"]:
                print(f"SKIP {r['id']}: roster replay failed "
                      f"({result['hits']} hits, {result['damage']} damage, "
                      f"ko={result['ko']}, continuous={result['continuous']})",
                      file=sys.stderr, flush=True)
                continue
            r["note"] = f"{result['hits']} hits" + (" KO" if r["kind"] == "death" else "")
            if r["kind"] == "combo" and result["ko"]:
                r["note"] += " (terminou em KO)"
            out.append(r)
        if roster_rig is not None:
            roster_rig.core.close()
    if only:
        out = [x for x in out if x["id"] in only]
    return out


def load_cuts():
    ec = HERE / "arcade_cuts.json"
    if not ec.exists():
        return {}
    return {k: (VID / v[0] if not str(v[0]).startswith("/") else Path(v[0]), v[1], v[2])
            for k, v in json.loads(ec.read_text()).items()}


def one_segment(payload):
    """Record one port clip and compose its side-by-side segment."""
    case, work, cuts = payload
    tmp = Path.home() / ".cache/kof98_lab/tmp"
    os.environ.setdefault("TMPDIR", str(tmp))
    os.environ["KOF_SAVE_DIR"] = str(tmp / f"vid_{os.getpid()}")
    cid = case["id"]
    work = Path(work)
    rig = cs.Rig()
    try:
        seg = work / f"{cid}.mp4"
        port = work / f"{cid}_port.mp4"
        f = (cs.Search if case.get("search") else dcf.Finder)(
            rig, case["a"], case["v"], **case["setup"])
        dur, dmg = record_port(rig, f, case["frames"], port,
                               require_ko=case.get("kind") == "death")
        cut = arcade_cut(cid, cuts)
        left = cid if cut else "sem trecho"
        title = f"{cid}  {case['a'].upper()} x {case['v'].upper()}"
        cmd = case["seq"] if len(case["seq"]) <= 42 else case["seq"][:39] + "..."
        compose(cut, port, seg, title, left, f"{case['note']}, {dmg} de dano", dur,
                command=cmd)
        port.unlink(missing_ok=True)
    finally:
        rig.core.close()
    prog = os.environ.get("VIDEO_PROGRESS")
    if prog:
        with open(prog, "a") as fh:
            fh.write(cid + "\n")
    return cid, dur, dmg, cut[2] if cut else 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "work/videos/combos_arcade_vs_port.mp4"))
    ap.add_argument("--only", nargs="*")
    ap.add_argument("--work", default=str(ROOT / "work/videos/combo_segments"))
    ap.add_argument("--jobs", type=int, default=int(os.environ.get("JOBS", "6")))
    ap.add_argument("--reuse-segments", action="store_true",
                    help="rebuild the index and final video from existing segments")
    a = ap.parse_args()
    work = Path(a.work); work.mkdir(parents=True, exist_ok=True)
    extra_cuts = load_cuts()
    todo = cases(a.only)
    prog = os.environ.get("VIDEO_PROGRESS")
    if prog:
        open(prog, "w").close()
    payloads = [(case, str(work), extra_cuts) for case in todo]
    done = {}
    if a.reuse_segments:
        for case in todo:
            seg = work / f"{case['id']}.mp4"
            if not seg.exists():
                raise FileNotFoundError(f"missing validated segment: {seg}")
            probe = subprocess.check_output(
                ["ffprobe", "-v", "error", "-show_entries", "format=duration",
                 "-of", "default=noprint_wrappers=1:nokey=1", str(seg)], text=True)
            done[case["id"]] = (float(probe.strip()), 0)
    elif a.jobs <= 1:
        for p in payloads:
            cid, dur, dmg, _ = one_segment(p)
            done[cid] = (dur, dmg)
            print(cid, round(dur, 1), dmg, flush=True)
    else:
        with get_context("spawn").Pool(a.jobs) as pool:
            for cid, dur, dmg, _ in pool.imap_unordered(one_segment, payloads):
                done[cid] = (dur, dmg)
                print(cid, round(dur, 1), dmg, flush=True)
    segs, index, t = [], [], 0.0
    for case in todo:
        cid = case["id"]
        dur, dmg = done[cid]
        cut = arcade_cut(cid, extra_cuts)
        seg = work / f"{cid}.mp4"
        index.append((t, cid, case["a"], case["seq"]))
        t += max(dur, cut[2] if cut else 0)
        segs.append(seg)
    lst = work / "list.txt"
    lst.write_text("".join(f"file '{s}'\n" for s in segs))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(lst),
                    "-c", "copy", a.out], check=True)
    Path(a.out).with_suffix(".index.txt").write_text(
        "".join(f"{int(s // 60)}:{s % 60:05.2f}  {c}  {ch}  {q}\n" for s, c, ch, q in index))
    print("wrote", a.out)


if __name__ == "__main__":
    main()
