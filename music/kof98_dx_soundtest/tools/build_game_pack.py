#!/usr/bin/env python3
"""Rebuild the port's 17 approved songs with the Dracula X instrument bank.

The game installs its music from an approved pack (assets/audio/<pack>) whose
bytes are hash-checked by tools/approved_music.py.  This script produces the
same 17 modules the FFG pack has -- ten stage themes and seven menu/ending
themes -- but converts them with mid2it_ffg reading dx_bank/ instead of the
Capcom bank.

It reuses music/ffg_hq/tools/build_hq.py's proven rules:

  * fit_snesmod() repack for SNESMOD's 64-pattern order table;
  * the smconv size / real ARAM budgets (BUDGET, REAL_BUDGET): a song that
    does not fit keeps a shorter stretch instead of overrunning ARAM;
  * global volume normalised to the previous approved module's loudness
    (music/ffg_energy/candidates/<name>.spc), capped so the raw S-DSP peak
    never passes TARGET_PEAK.

Outputs, all inside this project (nothing in music/ffg_hq or assets/audio/ffg
is touched):

  game_it/<name>.it      the modules
  game_spc/<name>.spc    smconv SPC per module (runtime checks / previews)
  game_report.json       size, mix, peak, kept seconds per song

usage: build_game_pack.py [name ...]
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "music/ffg_energy"))
sys.path.insert(0, str(ROOT / "music/ffg_hq/tools"))

import build_hq                                                  # noqa: E402
import mid2it_ffg                                                # noqa: E402
from it_pattern_limit import fit_snesmod, layout, MAX_PATTERNS   # noqa: E402

BANK = HERE / "dx_bank"
OUT_IT = HERE / "game_it"
OUT_SPC = HERE / "game_spc"
REPORT = HERE / "game_report.json"

SONGS = build_hq.SONGS
MERGE_PAN = build_hq.MERGE_PAN
# The port's soundbank is hard-capped at 360,448 bytes (banks 51-55 plus the
# low half of bank 56, below RalfData).  Once the CJ/JL endings also use the
# DX bank the pack fits with ~9 KB to spare, so no song is cut here: keep the
# hook for a future pack that needs it ({"stg2": 0.84} cut Arashi to 236 s).
CUT: dict = {}


def build(name: str, midi: str, max_seconds):
    if name in CUT:
        max_seconds = build_hq.mido_length(ROOT / midi) * CUT[name]
    out = OUT_IT / f"{name}.it"
    spc = OUT_SPC / f"{name}.spc"
    seconds = 12 if name == "menu_winner" else 60
    mix = 96
    ref = build_hq.reference_rms(name, seconds)
    info = None
    for attempt in range(8):
        info = mid2it_ffg.convert(str(BANK), str(ROOT / midi), str(out),
                                  name, mix, max_seconds, name in MERGE_PAN)
        data = fit_snesmod(out.read_bytes())
        out.write_bytes(data)
        size = build_hq.smconv_size(out)
        real = build_hq.aram_size(out)
        if (size is None or size > build_hq.BUDGET
                or real is None or real > build_hq.REAL_BUDGET):
            dur = (build_hq.mido_length(ROOT / midi)
                   if max_seconds is None else max_seconds)
            max_seconds = dur * 0.93
            print(f"  {name}: {size}/{real} B > {build_hq.BUDGET}/"
                  f"{build_hq.REAL_BUDGET}, cutting to {max_seconds:.0f} s",
                  flush=True)
            continue
        build_hq.export_spc(out, spc)
        x = build_hq.render(spc, seconds)
        peak = int(abs(x).max())
        if peak == 0:
            raise SystemExit(f"{name}: silent render")
        rms = float(np.sqrt(np.mean(x.astype(float) ** 2)))
        gain = min(ref / rms, build_hq.TARGET_PEAK / peak)
        want = max(16, min(128, int(round(mix * gain))))
        if abs(want - mix) <= 2 or attempt == 7:
            break
        mix = want
    info.update(smconvBytes=size, aramBytes=real,
                patternsAfterFit=len(layout(out.read_bytes())[3]),
                rawPeak=peak,
                clipped=float(np.mean(abs(x) >= 32767)),
                rms=float(np.sqrt(np.mean(x.astype(float) ** 2))),
                keptSeconds=max_seconds)
    assert info["patternsAfterFit"] <= MAX_PATTERNS
    return info


def main(only) -> None:
    for d in (OUT_IT, OUT_SPC):
        d.mkdir(exist_ok=True)
    report = json.loads(REPORT.read_text()) if REPORT.exists() else {}
    for name, (midi, cut) in SONGS.items():
        if only and name not in only:
            continue
        report[name] = build(name, midi, cut)
        r = report[name]
        print(f"  -> {name}: {r['smconvBytes']} B, mix {r['mix']}, "
              f"peak {r['rawPeak']}, kept {r['keptSeconds']}", flush=True)
    REPORT.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main(sys.argv[1:])
