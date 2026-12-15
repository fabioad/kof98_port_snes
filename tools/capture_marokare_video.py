#!/usr/bin/env python3
"""Record Orochi's Marokare storm from the real ROM, headless.

Three takes, all through the libretro Snes9x core with scripted pad input:

  1. special (sid 87)  -> 25 contacts, 25% of the victim's life, full-screen
  2. MAX     (sid 88)  -> 50 contacts, 50%
  3. MAX at <=10% HP   -> 50 contacts, 80% (death combo)

Usage: python3 tools/capture_marokare_video.py [--out build/marokare_preview/marokare_real.mp4]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                              # noqa: E402
from test_counter_grab_headless import boot_select, enter_fight    # noqa: E402
from audit_specials_headless import attempt, character, P1, P2     # noqa: E402
import test_counter_grab_headless as T                             # noqa: E402
from capture_v202_video import Recorder, CORE                      # noqa: E402

T.HIDDEN["orochi"] = {10, 11}

TAKES = (
    # sid, caster HP, distance, title, subtitle
    (87, 200, 120, "ESPECIAL", "25 hits / 25% - tela toda"),
    (88, 200, 120, "MAX", "50 hits / 50% - tela toda"),
    (88, 20, 120, "MAX com 10% de vida", "death combo: 50 hits / 80%"),
)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(
        ROOT / "build/marokare_preview/marokare_real.mp4"))
    args = ap.parse_args()
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    core = Core(CORE, ROOT / "kof98-snes.sfc")
    rec = Recorder(core, str(out))

    # attempt() forces its own fighters to 200 HP; keep the caster at the
    # scripted value so the <=10% MAX death combo can be shown too.
    caster_hp = {"v": 200}
    orig_put = core.put

    def put(addr, val):
        if addr == P1 + 16 and val == 200:
            val = caster_hp["v"]
        orig_put(addr, val)

    core.put = put
    try:
        sel = boot_select(core)
        info = character("orochi", ROOT / "build/gen_fight")
        rec.card("KOF '98 SNES 3.6.0", "Marokare do Orochi", seconds=1.8)
        for sid, hp, dist, title, sub in TAKES:
            rule = next(r for r in info["rules"] if r["sid"] == sid)
            caster_hp["v"] = hp
            enter_fight(core, sel, "orochi", "kyo")
            core.ram[0x1090] = core.ram[0x1091] = 0
            core.put(P1, 80 << 8)
            core.put(P2, (80 + dist) << 8)
            core.step(40)
            base = core.save()
            rec.caption = (title, sub)
            rec.on = True
            core.step(30)
            r = attempt(core, base, info, rule, distance=dist, limit=1400)
            core.step(45)
            rec.on = False
            print(f"{title:20s} entered={r['entered']} hits={len(r['impacts']):2d} "
                  f"dmg={r['damage']:3d} hpmin={r['hp_min']:3d}")
            rec.card(title, sub, seconds=0.8)
    finally:
        code = rec.close(str(out))
        core.close()
    print(f"video: {out} ({out.stat().st_size} bytes, ffmpeg rc={code})")


if __name__ == "__main__":
    main()
