#!/usr/bin/env python3
"""Capture real KOF ’98 SNES supers, replaying only validated emulator inputs.

A take needs the exact command SID, followed by a measured P2 HP drop from
that state, its follow-ups, or its projectile. Failed trials are headless;
only a deterministic replay of a successful trial writes video/audio.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
import ctypes as C
import json
from pathlib import Path
import subprocess
import tempfile
import wave

from audit_specials_headless import (
    BY_DESIGN, CASE_SETUPS, P1, P2, ROOT, attempt, character, settle,
)
from calibration.headless import Core
from capture_bout_video import av_info, frame_rgb
from test_counter_grab_headless import CORE, boot_select, enter_fight
from PIL import Image

SCHEMA = 2
PHYSICAL = {1: "Y", 2: "X", 4: "B", 8: "A", 16: "L", 32: "R", 64: "SELECT"}
DIRECTION = {0: "", 1: "↑", 2: "↓", 4: "→", 5: "↗", 6: "↘", 8: "←", 9: "↖", 10: "↙"}
BASE = dict(hold=2, keep_direction=False)


def notation(rule):
    pieces = []
    for direction, mask in rule["elements"]:
        if direction & 15:
            piece = DIRECTION.get(direction & 15, "?")
            if direction & 32:
                piece = f"[{piece}]"
            pieces.append(piece)
        if mask:
            finish = "+".join(v for k, v in PHYSICAL.items() if mask & k)
            if pieces and direction & 15:
                pieces[-1] += "+" + finish
            else:
                pieces.append("+" + finish if pieces else finish)
    required = rule["row"][1] & 15
    if rule["row"][3] == 2:
        required |= 2
    if required:
        pieces.append(f" (segure {DIRECTION.get(required, '?')})")
    if not rule["row"][3] & 3:
        pieces.append(" (no ar)")
    return " ".join(pieces).replace(" +", " + ")


class ClipBuffer:
    def __init__(self, core):
        self.core = core
        self.info = av_info(core)
        self.fps = self.info.timing.fps
        self.rate = round(self.info.timing.sample_rate)
        self.frames = []
        self.audio = bytearray()
        self.raw_step = core.step

        @C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)
        def audio(data, count):
            if data and count:
                self.audio.extend(C.string_at(data, count * 4))
            return count

        self.audio_callback = audio

    def step(self, count=1):
        for _ in range(count):
            self.raw_step()
            if self.core.last_frame is not None:
                raw, w, h = frame_rgb(self.core.last_frame)
                if (w, h) != (256, 224):
                    raw = Image.frombytes("RGB", (w, h), raw).resize(
                        (256, 224), Image.Resampling.NEAREST).tobytes()
                self.frames.append(raw)

    def run(self, *args, **kw):
        c = self.core
        self.frames.clear()
        self.audio.clear()
        c.last_frame = None
        c.capture_video = True
        c.lib.retro_set_audio_sample_batch(self.audio_callback)
        c.step = self.step
        try:
            return attempt(c, *args, **kw)
        finally:
            c.step = self.raw_step
            c.capture_video = False
            setter = c.lib.retro_set_audio_sample_batch
            setter(c.callbacks[3])

    def write(self, out):
        if not self.frames or not any(self.audio):
            raise RuntimeError(f"Missing gameplay frames or audio: {out}")
        pending = out.with_suffix(".partial.mp4")
        with tempfile.TemporaryFile() as pcm:
            with wave.open(pcm, "wb") as wav:
                wav.setparams((2, 2, self.rate, 0, "NONE", "not compressed"))
                wav.writeframes(self.audio)
            pcm.seek(0)
            cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
                   "-s", "256x224", "-r", f"{self.fps:.8f}", "-i", "pipe:0", "-f", "wav",
                   "-i", f"pipe:{pcm.fileno()}", "-af", "apad", "-shortest", "-c:v", "libx264",
                   "-threads", "2", "-preset", "ultrafast", "-crf", "15", "-pix_fmt", "yuv420p",
                   "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", str(pending)]
            with subprocess.Popen(cmd, stdin=subprocess.PIPE, pass_fds=(pcm.fileno(),)) as enc:
                for raw in self.frames:
                    enc.stdin.write(raw)
                enc.stdin.close()
                if enc.wait():
                    raise subprocess.CalledProcessError(enc.returncode, cmd)
        pending.replace(out)


def scoped_impact(info, rule, result):
    if not result["entered"] or result["healing"]:
        return 0
    root = rule["sid"]
    reachable = {root}
    # Target-chain sids (grab victim slots) belong to this super's chain by
    # construction — the engine enters them directly without ever passing
    # through the root sid byte (they land within one fight tick).
    if info["target"][root][2] != 255:
        reachable.add(info["target"][root][2])
    # Some moves share a command motion with a continuation sid (e.g. Takuma's
    # Ryuuko Ranbu sid 88 uses the same QCFx2 input as sid 111, and the engine
    # dispatches to 111 first).  When the metadata damage of the root is
    # non-zero but the command motion collides with a higher-priority sid in
    # CmdTab, accept damage through that colliding sid as part of the same
    # move.
    if len(reachable) == 1 and info["metadata"][root]["damage"] > 0:
        for other in info["rules"]:
            if other["sid"] != root and other["elements"] == rule["elements"]:
                reachable.add(other["sid"])
                break
    edges = [(a, b) for a, b, _kind, _arg in info["trans"]]
    edges.extend((a, t[2]) for a, t in enumerate(info["target"]) if t[2] != 255)
    # Only actual transitions in this take; do not accept arbitrary later hits.
    for a, b in zip(result["path"], result["path"][1:]):
        if a in reachable and (a, b) in edges:
            reachable.add(b)
    projectile = any(info["projectiles"][sid][-1] for sid in reachable)
    # Grabs chain into victim-holding states that are not in the attacker's
    # TransTab edges (the victim is dragged through target slots). Accept hits
    # in any state the path visited after the root SID when the victim was
    # actually held (their path passes through 76/100/102).
    victim_held = any(s in (76, 100, 102) for s in result["victim_path"])
    impacts = result["impacts"]
    if any(not hit["after_entry"] for hit in impacts):
        return 0
    chain = set(result["path"]) if victim_held else reachable
    return sum(hit["hp_before"] - hit["hp_after"] for hit in impacts
               if hit["state"] in chain or hit["state"] in reachable
               or (projectile and hit["state"] == 0))


def setups(name, ent, rule, meta, deep=False):
    counter = bool(meta["reversal"])
    use_max = ent.get("max_gate", ent.get("cat") == 4)
    cost = max(1000, ent.get("cost", 1000))
    # Power is topped up to legal three-stock amounts, not simulated hits.
    stock = max(cost, min(3000, 3000 - 1000 * bool(use_max)))
    defaults = dict(BASE, opponent_attack=counter, use_max=bool(use_max),
                    power=stock, complement=True, limit=650)
    seen = set()

    def add(**kw):
        kw = dict(defaults, **kw)
        key = json.dumps(kw, sort_keys=True)
        if key not in seen:
            seen.add(key)
            return kw

    for setup in CASE_SETUPS.get((name, meta.get("state")), ()):
        if kw := add(**setup):
            yield kw
    air = not (rule["row"][3] & 3)
    grabbing = meta["target"][0] != 255
    distances = dict.fromkeys(([16, 24, 32, 40, 56, 72, 100, 128] if grabbing
                               else [40, 24, 64, 16, 88, 116, 140, 32]))
    for hold, keep, combined, ticks, expand in (
            (2, False, False, False, False), (3, False, False, False, False),
            (2, True, False, False, False), (2, False, True, False, False),
            (3, False, True, False, False), (1, False, False, True, False),
            (2, False, False, False, True), (2, True, True, False, True),
            (3, True, False, False, False), (1, True, True, True, True)):
        for i, distance in enumerate(distances):
            if not deep and i >= (4 if hold == 2 else 2):
                continue
            if kw := add(distance=distance, hold=hold, keep_direction=keep,
                         combine_finish=combined, input_game_ticks=ticks,
                         expand_half_circle=expand, natural_jump=air,
                         air_height=10 if air else 72):
                yield kw
    for dist in (16, 24, 40, 64, 100, 132):
        for h in ((12, 32, 60) if air else (8, 24, 48, 64)):
            for delay in ((0, 8, 20, 48) if counter and deep else (3,)):
                for hold in ((1, 2, 3) if deep else (2,)):
                    if kw := add(distance=dist, hold=hold, opponent_air=True,
                                 opponent_height=h, opponent_at=delay,
                                 opponent_button=9 if counter and deep else 1,
                                 air_height=h, natural_jump=air):
                        yield kw
    if not deep and use_max:
        # SDM rows whose PowTab cost is -3000 (Heavy D's MAX D. Crazy, ...)
        # only fire at full meter; the default 2000-power stock can never
        # launch them, so give every MAX a full-meter trial up front.
        for power, um in ((3000, True), (3000, False)):
            for distance in (24, 40, 16):
                if kw := add(distance=distance, power=power, use_max=um):
                    yield kw
    if deep:
        for power in (1000, 2000, 3000):
            for use_max in ((True, False) if use_max else (False,)):
                for distance in (12, 20, 28, 36, 48, 72, 96, 124, 150):
                    for hold in (1, 2, 3, 4):
                        if kw := add(distance=distance, hold=hold, power=power,
                                     use_max=use_max, combine_finish=hold % 2 == 0,
                                     input_game_ticks=hold == 1, expand_half_circle=hold in (1, 2)):
                            yield kw


def capture_one(core, base, info, name, ent, out, deep):
    sid = ent["sid"]
    compiled = [r for r in info["rules"] if r["sid"] == sid]
    if not compiled:
        return dict(ent, accepted=False, reason="no compiled launch command", tries=0)
    compiled.sort(key=lambda r: r["row"] != ent.get("row"))
    meta = info["metadata"][sid]
    result_base = dict(ent, state=meta["state"], validation_version=SCHEMA)
    nonattack = ent.get("non_attack") or BY_DESIGN.get((name, meta["state"]))
    if nonattack:
        # Kept out of the damage-take count on purpose: the source state has
        # no attack controller.  It is a verified effect (Kensou heals; the
        # awakenings grant NotHitBy), not a failed capture.
        return dict(result_base, accepted=False, reason="by_design",
                    by_design=True, note=nonattack, tries=0)
    trials = [iter(setups(name, ent, r, meta, deep)) for r in compiled]
    tries, best = 0, None
    while trials:
        active = False
        for rule, options in zip(compiled, trials):
            setup = next(options, None)
            if setup is None:
                continue
            active = True
            tries += 1
            # Use identical padding during trial and replay; file evidence then
            # matches the report exactly, including the first post-entry hit.
            setup = dict(setup, tail_padding=20)
            result = attempt(core, base, info, rule, **setup)
            damage = scoped_impact(info, rule, result)
            if result["entered"] and (best is None or result["damage"] > best["damage"]):
                best = result
            if damage and (result["recovery"] is not None or result["hp_min"] == 0):
                recorder = ClipBuffer(core)
                replay = recorder.run(base, info, rule, **setup)
                if replay != result:
                    raise RuntimeError(f"Nondeterministic replay: {name}/{sid}")
                clip = f"{name}_sid{sid}.mp4"
                recorder.write(out / clip)
                return dict(result_base, **result, accepted=True, verified_damage=damage,
                            file=clip, command=notation(rule), rule=rule, tries=tries,
                            frames=len(recorder.frames), capture_setup=setup,
                            fps=recorder.fps, sample_rate=recorder.rate)
        if not active:
            break
    return dict(result_base, **(best or {}), accepted=False, tries=tries,
                reason="no verified hit" if best else "command did not enter")


def save_report(path, data):
    temp = path.with_suffix(".json.tmp")
    temp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    temp.replace(path)


def capture_character(task):
    name, catalog, args = task
    out = args.outdir
    checkpoint = out / f"{name}.json"
    previous = json.loads(checkpoint.read_text()).get("results", []) if args.resume and checkpoint.exists() else []
    old = {r["sid"]: r for r in previous if r.get("validation_version") == SCHEMA
           and r.get("accepted") and (out / r["file"]).is_file()}
    results = []
    core = Core(args.core, args.rom.resolve())
    try:
        select = boot_select(core)
        enter_fight(core, select, name, "terry" if name == "kyo" else "kyo")
        core.ram[0x1090] = core.ram[0x1091] = 0
        settle(core)
        base = core.save()
        info = character(name, args.tables)
        for ent in catalog["entries"]:
            if args.sids and ent["sid"] not in args.sids:
                if ent["sid"] in old:
                    results.append(old[ent["sid"]])
                continue
            row = old.get(ent["sid"]) or capture_one(core, base, info, name, ent, out, args.deep)
            results.append(row)
            save_report(checkpoint, {"results": results})
            print(name, ent["sid"], f"HIT {row['verified_damage']}" if row["accepted"] else row["reason"],
                  row["tries"], flush=True)
    finally:
        core.close()
    return name, {"done": True, "results": results, "validation_version": SCHEMA}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--catalog", type=Path, default=ROOT / "work/supers_catalog.json")
    ap.add_argument("--outdir", type=Path, default=ROOT / "work/super_takes")
    ap.add_argument("--tables", type=Path, default=ROOT / "build/gen_fight")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--core", default=CORE)
    ap.add_argument("--chars", default="", help="comma-separated ROM fighter IDs")
    ap.add_argument("--sids", nargs="+", type=int)
    ap.add_argument("--limit-chars", type=int)
    ap.add_argument("--resume", action="store_true")
    ap.add_argument("--deep", action="store_true", help="extra retries for remaining misses")
    ap.add_argument("--jobs", type=int, default=1)
    args = ap.parse_args()
    catalog = json.loads(args.catalog.read_text())
    names = [n for n in catalog if not args.chars or n in args.chars.split(",")]
    names = names[:args.limit_chars]
    args.outdir.mkdir(parents=True, exist_ok=True)
    report_path = args.outdir / "capture_report.json"
    report = json.loads(report_path.read_text()) if args.resume and report_path.exists() else {}
    tasks = ((name, catalog[name], args) for name in names)
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        for name, data in pool.map(capture_character, tasks):
            report[name] = data
            save_report(report_path, report)


if __name__ == "__main__":
    main()
