#!/usr/bin/env python3
"""Check Joe's projectile is the cyclone and reaches the DM/MAX shots."""
import re
from pathlib import Path

from calibration.projectiles import PROJECTILE_ACTIONS

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "build/gen_fight"


def section(text, label):
    match = re.search(rf"^{re.escape(label)}:(.*?)(?=^[A-Za-z_]\w*:|\Z)",
                      text, re.M | re.S)
    assert match, label
    return match.group(1)


def main():
    # The source helpers draw AIR 1002/1051, both from SFF group 1002 (the
    # spinning cyclone).  AIR 1001 is only the thin launch wind slash.
    assert PROJECTILE_ACTIONS["joe"] == 1002
    air = (ROOT / "assets/characters/Joe-KOF98/Joe.air").read_text(
        encoding="latin-1")
    assert "[Begin Action 1002]" in air
    assert "1002,1," in air and "1002,4," in air
    assert "[Begin Action 1051]" in air  # Thunder Fire helper anim

    spr = (GEN / "joe_spr.inc").read_text()
    fx = (GEN / "projectiles_meta.inc").read_text()
    # One shared cyclone clip: no alternate crescent clip, both ProjFxTab
    # pointers name the cyclone.
    assert "joeProjFxTab: .dw joeProjFxAnim, joeProjFxAnim" in fx
    assert "joeProjFx2Anim" not in fx
    assert re.search(r"^joeProjFxAnim: \.db 2$", fx, re.M)
    # Both frames carry drawable cells.
    for fi in (0, 1):
        body = section(fx, f"joeProjFxF{fi}")
        cells = re.findall(r"^\s*\.db (-?\d+),(-?\d+)$", body, re.M)
        assert len(cells) >= 4, (fi, len(cells))
    # The normal shot, the Super (108/3100) and the MAX (87/3150) all use
    # the same primary clip with damage.
    for sid in (48, 87, 108):
        row = section(spr, "joeProjTab").strip().splitlines()[sid]
        assert row.endswith(",1"), (sid, row)
        assert row.split(",")[2] != "0", (sid, row)
    # The rushes paint the same cyclone over the source's launch wind slash
    # (op29, arg 0 = primary clip), never Kyo's FlameRise (op14).
    for sid, frames in ((87, (72, 81, 90, 99)), (108, (39, 48))):
        acts = section(spr, f"joeAct{sid}")
        assert not re.search(r"\.db \d+,14,", acts), (sid, acts)
        rows = re.findall(r"^\s*\.db (\d+),(\d+),(\d+),0$", acts, re.M)
        got = sorted(int(f) for f, op, arg in rows
                     if int(op) == 29 and int(arg) == 0)
        assert got == sorted(frames), (sid, got, frames)
    print("Joe: projectile clip is the AIR 1002 cyclone; DM/MAX share it")


if __name__ == "__main__":
    main()
