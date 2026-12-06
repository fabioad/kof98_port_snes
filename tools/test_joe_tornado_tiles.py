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
    # Primary shot keeps the compact two-frame clip; the full eight-frame
    # growing tornado is the alternate clip used by the super's Explod.
    assert "joeProjFxTab: .dw joeProjFxAnim, joeProjFx2Anim" in fx
    assert re.search(r"^joeProjFxAnim: \.db 2$", fx, re.M)
    assert re.search(r"^joeProjFx2Anim: \.db 8$", fx, re.M)
    for sid in (48, 87, 108):
        row = section(spr, "joeProjTab").splitlines()[sid]
        assert row.endswith(",1"), (sid, row)  # primary clip, present
        assert row.split(",")[2] != "0", (sid, row)  # nonzero damage
    # The DM/MAX paint the tornado around Joe with the cosmetic op29 rows
    # (arg 1 = the full alternate clip), never Kyo's FlameRise (op14).
    for sid, frames in ((87, (72, 81, 90, 99)), (108, (39, 48))):
        acts = section(spr, f"joeAct{sid}")
        assert not re.search(r"\.db \d+,14,", acts), (sid, acts)
        rows = re.findall(r"^\s*\.db (\d+),(\d+),(\d+),0$", acts, re.M)
        got = sorted(int(f) for f, op, arg in rows
                     if int(op) == 29 and int(arg) == 1)
        assert got == sorted(frames), (sid, got, frames)
    print("Joe: normal/DM/MAX use AIR 1001; DM/MAX paint the eight-frame "
          "tornado with op29 (no FlameRise overlay)")


if __name__ == "__main__":
    main()
