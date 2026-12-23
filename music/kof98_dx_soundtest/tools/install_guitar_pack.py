#!/usr/bin/env python3
"""Install the guitar versions of the sound test as the game's music pack.

Copies the GUITARRA modules written by tools/make_guitar_lead_test.py -- the
very bytes that were listened to and approved -- to assets/audio/guitarra/,
with the manifest tools/approved_music.py checks them against.  All 20 songs
are in this pack, the three ending themes included.  assets/audio/dx, cj and
jl keep the previous versions: they are the sound test's ATUAL side.

    python3 music/kof98_dx_soundtest/tools/make_guitar_lead_test.py
    python3 music/kof98_dx_soundtest/tools/install_guitar_pack.py
"""
from __future__ import annotations

import json
import os
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE / "tools"))
import build_jukebox as J                                        # noqa: E402
from install_pack import TARGETS, digest, pattern_hash           # noqa: E402

os.environ["PVSNESLIB_HOME"] = str(J.find_sdk())
for p in ("tools", "music/ffg_energy", "music/ffg_hq/tools"):
    sys.path.insert(0, str(ROOT / p))
import build_hq                                                  # noqa: E402

OUT = ROOT / "assets/audio/guitarra"
SPC = HERE / "guitar_spc"           # reference headers for the runtime test

ENDINGS = {
    "CHUNLI1": ("cj_cemiterio", "assets/cj_ending/sf2_chunli_ending_cemiterio_loop.mid"),
    "CHUNLI2": ("cj_roupa", "assets/cj_ending/sf2_chunli_ending_roupa_loop.mid"),
    "JASONLUCIA": ("jl_gta6op", "music/gta6op.mid"),
}


def main() -> None:
    report = json.loads((HERE / "guitar_lead_report.json").read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    SPC.mkdir(exist_ok=True)
    rows = []
    for i, (_, _, name) in enumerate(J.SONGS):
        if name in ENDINGS:
            stem, midi = ENDINGS[name]
            target = f"build/gen_audio/it/{stem}.it"
        else:
            stem = Path(J.PORTPACK[name]).stem
            midi, target = TARGETS[stem]
        src = HERE / "soundtest_guitarra/it" / f"g{i:02d}b_{name}.it"
        dst = OUT / f"{stem}.it"
        shutil.copyfile(src, dst)
        build_hq.export_spc(dst, SPC / f"{stem}.spc")
        data = dst.read_bytes()
        rows.append({
            "file": dst.name, "target": target, "midi": midi,
            "midiSha256": digest((ROOT / midi).read_bytes()),
            "sha256": digest(data), "patternSha256": pattern_hash(data),
            "smconvBytes": report[name]["smconvBytes"],
            "aramBytes": report[name]["aramBytes"],
        })
    (OUT / "manifest.json").write_text(json.dumps({
        "profile": "Dracula X timbres, most varied line on a distortion guitar",
        "modules": rows}, indent=2) + "\n")
    print(f"{len(rows)} modules -> {OUT}")


if __name__ == "__main__":
    main()
