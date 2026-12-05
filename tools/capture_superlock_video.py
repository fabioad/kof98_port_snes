#!/usr/bin/env python3
"""Record the super-lock showcase: multi-hit supers chaining every hit.

Each take replays the exact validated capture setup (from
work/super_takes_kd2) through the audit's `attempt` driver while the
Recorder films it, so the footage is the real validated behaviour of the
current ROM -- every contact of the chain lands and the finisher floors
the victim.

    python3 tools/capture_superlock_video.py [--out work/videos/super_lock.mp4]
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                              # noqa: E402
from capture_v202_video import CORE, Recorder                      # noqa: E402
from audit_specials_headless import P1, P2, attempt, character, settle  # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight    # noqa: E402

HP = 0x10

# char, sid, victim, caption subtitle
CLIPS = [
    ("benimaru", 66,  "kyo",   "3 hits seguidos, final derruba"),
    ("robert",   87,  "kyo",   "rush inteiro preso no lock"),
    ("mary",     87,  "kyo",   "cada hit comba"),
    ("choi",     113, "kyo",   "garras em cadeia"),
    ("kim",      107, "kyo",   "Houou Kyaku"),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "work/videos/super_lock.mp4"))
    ap.add_argument("--rom", default=str(ROOT / "kof98-snes.sfc"))
    args = ap.parse_args()
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)

    report = json.loads((ROOT / "work/super_takes_kd2/capture_report.json").read_text())

    core = Core(CORE, args.rom)
    rec = Recorder(core, args.out)
    try:
        select = boot_select(core)
        rec.card("KOF '98 SNESFEST", "super lock: todo hit comba", 2.2)

        version = (ROOT / "VERSION").read_text().strip() if (ROOT / "VERSION").exists() else ""
        for char, sid, victim, sub in CLIPS:
            entries = report.get(char, {}).get("results", [])
            ent = next((r for r in entries if r["sid"] == sid and r.get("accepted")), None)
            if ent is None:
                print(f"{char} {sid}: no accepted take, skipped", flush=True)
                continue
            display = ent.get("display") or ent.get("label") or f"SID {sid}"
            command = ent.get("command", "")
            rec.card(display, command, 1.8)

            enter_fight(core, select, char, victim)
            core.ram[0x1090] = core.ram[0x1091] = 0
            settle(core)
            base = core.save()
            info = character(char, ROOT / "build/gen_fight")

            # `attempt` reloads the base save and replays the validated
            # setup; the Recorder films every step (already on for the card,
            # so the take starts right at the neutral beat).
            setup = dict(ent["capture_setup"])
            rec.on = True
            result = attempt(core, base, info, ent["rule"], **setup)
            core.step(50)                       # victim lying down afterwards
            rec.on = False
            dmg = result.get("damage", 0)
            print(f"{char} {sid} {display}: states {result['path'][:6]} dmg {dmg}",
                  flush=True)

        rec.card("SUPER LOCK", f"KOF '98 SNESFEST {version}".strip(), 2.0)
    finally:
        code = rec.close(args.out)
    print(f"frames={rec.frames} ffmpeg={code} -> {args.out}")
    return code


if __name__ == "__main__":
    raise SystemExit(main())
