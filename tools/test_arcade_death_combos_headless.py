#!/usr/bin/env python3
"""Death-combo catalogue and runner (phase 1 of the arcade plan).

The catalogue lives in ``tools/kof98_death_combos.json``: the 50 combos from
``melhorias_jogabilidade/kof98-death-combos.mp4`` with the mechanics each one
requires.  ``inputs`` is written by ``tools/run_death_combos.py``:

    finder   the setup before the first hit (distance, meter, MAX through the
             pad, red life, the victim's attack for a counter hit)
    frames   run-length P1 pad frames from that point on
    relaxed  0 = the video's opening and setup; 1 = red life/MAX added;
             2 = a different opening.  The release gate wants every combo
             scripted; the report says which ones are relaxed.

The replay writes no memory after the setup.  Every HP drop must raise the
combo counter, and the victim must end at 0 HP.

The scripts were recorded when the arena was one screen wide, with a wall
always in reach.  The stages are 768 px now and the camera carries the walls
away, so the replay runs on a copy of the ROM whose camera stands still: it
checks the combo mechanics, not the distance to the corner.

    python3 tools/test_arcade_death_combos_headless.py
    python3 tools/test_arcade_death_combos_headless.py --require-scripted
"""
import argparse
import json
import os
import re
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

CATALOGUE = ROOT / "tools" / "kof98_death_combos.json"
KNOWN_MECHANICS = {"CT", "XU", "PJ", "EX", "GC", "CF", "AG", "JG", "LP",
                   "CO", "2S", "RF"}


def load_catalogue():
    data = json.loads(CATALOGUE.read_text())
    combos = data["combos"]
    assert len(combos) == 50, f"expected 50 combos, found {len(combos)}"
    assert len({c["id"] for c in combos}) == 50, "duplicate combo ids"
    for c in combos:
        assert c["match"].count("×") == 1, f"{c['id']}: bad match {c['match']}"
        unknown = set(c["mechanics"].split()) - KNOWN_MECHANICS
        assert not unknown, f"{c['id']}: unknown mechanics {unknown}"
        inputs = c.get("inputs")
        if inputs is not None:
            assert inputs.get("frames") and inputs.get("finder"), \
                f"{c['id']}: inputs need finder setup and frames"
    return data


def still_camera_rom(folder):
    """Copy of the ROM with a camera step of zero (CAMT_step: adc -> lda)."""
    rom = ROOT / "kof98-snes.sfc"
    sym = re.search(r"^([0-9a-f]+) CAMT_step$",
                    rom.with_suffix(".symfull").read_text(), re.M | re.I)
    assert sym, "CAMT_step missing from kof98-snes.symfull"
    at = int(sym[1], 16) - 0xC00000
    data = bytearray(rom.read_bytes())
    assert data[at:at + 3] == b"\x18\x65\x89", "CAMT_step: clc; adc camx"
    data[at + 1] = 0xA5
    out = Path(folder) / rom.name
    out.write_bytes(data)
    out.with_suffix(".msu").symlink_to(rom.with_suffix(".msu"))
    return out


def run_combo(rig, combo):
    """Replay one scripted combo -> combo_solver verify() result."""
    import death_combo_finder as dcf
    spec = combo["inputs"]; s = dict(spec["finder"])
    a, v = (p.strip().lower().replace(" ", "").replace("!", "")
            .replace("(orochi)", "") for p in combo["match"].split("×"))
    a, v = spec.get("attacker", a), spec.get("victim", v)
    f = dcf.Finder(rig, a, v, gap=s["gap"], power=s["power"], max_on=s["max"],
                   hp1=s["hp1"], counter=s["counter"], lead=s["lead"],
                   x1=s["x1"])
    frames = [set(b) for b, n in spec["frames"] for _ in range(n)]
    return f.verify([("script", frames, None)], minimum_hits=2, ko=True)


def main(require_scripted):
    os.environ.setdefault("KOF_TREE", str(ROOT))
    import combo_solver as cs
    data = load_catalogue()
    scripted = [c for c in data["combos"] if c.get("inputs")]
    missing = [c["id"] for c in data["combos"] if not c.get("inputs")]
    failures = []
    with TemporaryDirectory(prefix="death-combos-") as td:
        rig = cs.Rig(still_camera_rom(td)) if scripted else None
    for combo in scripted:
        r = run_combo(rig, combo)
        if not r["pass"]:
            failures.append(f"{combo['id']}: {r['hits']} contacts, "
                            f"{r['damage']} damage, ko={r['ko']}, "
                            f"continuous={r['continuous']}")
        tag = "PASS" if r["pass"] else "FAIL"
        relaxed = combo["inputs"].get("relaxed", 0)
        print(f"{tag} {combo['id']} {combo['match']}: {r['hits']} hits, "
              f"{r['damage']} damage, ko={r['ko']}"
              + (f" (relaxed {relaxed})" if relaxed else ""))
    print(f"{len(scripted)} scripted, {len(missing)} not scripted")
    if missing:
        print("not scripted: " + " ".join(missing))
    if failures:
        print("FAILURES:")
        for f in failures:
            print(" ", f)
        return 1
    if require_scripted and missing:
        print("release gate: every combo must be scripted")
        return 1
    return 0


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--require-scripted", action="store_true")
    args = ap.parse_args()
    raise SystemExit(main(args.require_scripted))
