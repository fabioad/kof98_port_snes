#!/usr/bin/env python3
"""Check Joe's normal, DM and MAX tornadoes use his source projectile art."""
import re
from pathlib import Path

from calibration.projectiles import PROJECTILE_ACTIONS

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "build/gen_fight"


def section(text, label):
    match = re.search(rf"^{label}:\s*\n(.*?)(?=^[A-Za-z_]\w*:|\Z)",
                      text, re.M | re.S)
    assert match, label
    return match.group(1)


def main():
    assert PROJECTILE_ACTIONS["joe"] == 1001
    air = (ROOT / "assets/characters/Joe-KOF98/Joe.air").read_text(
        encoding="latin-1")
    assert "[Begin Action 1001]" in air
    assert "[Begin Action 3021]" in air  # MAX uses the same source cels
    spr = (GEN / "joe_spr.inc").read_text()
    fx = (GEN / "projectiles_meta.inc").read_text()
    assert "joeProjFxTab: .dw joeProjFxAnim, joeProjFxAnim" in fx
    for sid in (48, 87, 108):
        row = section(spr, "joeProjTab").splitlines()[sid]
        assert row.endswith(",1"), (sid, row)  # primary clip, present
        assert row.split(",")[2] != "0", (sid, row)  # nonzero damage
    for sid in (87, 108):
        acts = section(spr, f"joeAct{sid}")
        assert not re.search(r"\.db \d+,14,", acts), (sid, acts)
    print("Joe: normal/DM/MAX point to AIR 1001; no Kyo FlameRise overlay")


if __name__ == "__main__":
    main()
