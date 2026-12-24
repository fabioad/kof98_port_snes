"""Kyo/Iori against the arcade measurements in tools/arcade_moves."""
import json
import os
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from calibration import projectiles

TIMING = json.loads(
    (ROOT / "tools/arcade_moves/kyo_iori_timing.json").read_text())
BAR = 200 / 103
# move -> AIR action whose first attack box must open with the arcade's
CLIPS = {
    "kyo": {"aragami": 1600, "kono": 1605, "dokugami": 1700, "tsumi": 1710,
            "batsu": 1720, "kai_b": 1200, "kai_d": 1210, "nue_a": 1300,
            "nue_c": 1310, "red_b": 1800, "red_d": 1810},
    "iori": {"oniyaki_a": 1100, "oniyaki_c": 1110, "aoi1": 1200,
             "aoi2": 1201, "aoi3": 1202, "yaotome": 3000},
}


def first_attack_tick(path, action):
    """Tick of the first element with a Clsn1 in one AIR action."""
    inside = False
    tick = boxes = default = 0
    for line in path.read_text(encoding="latin1").splitlines():
        line = line.split(";")[0].strip()
        head = re.match(r"\[Begin Action (-?\d+)\]", line, re.I)
        if head:
            if inside:
                return None
            inside = int(head[1]) == action
            continue
        if not inside:
            continue
        clsn = re.match(r"Clsn1(Default)?:\s*(\d+)", line, re.I)
        if clsn:
            if clsn[1]:
                default = int(clsn[2])
            else:
                boxes = int(clsn[2])
            continue
        elem = re.match(r"-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*,"
                        r"\s*(-?\d+)", line)
        if elem:
            if boxes or default:
                return tick
            tick += int(elem[1])
            boxes = 0
    return None


class ArcadeMovesTimingTests(unittest.TestCase):
    def test_yami_barai_speed_and_damage(self):
        for sid, move in ((48, "yami_a"), (49, "yami_c")):
            row = TIMING["iori"][move]
            vx, dmg = projectiles.PROJECTILE_CALIBRATION["iori"][sid]
            self.assertAlmostEqual(
                vx / 256, row["projectile"]["px_per_tick"], delta=0.1)
            self.assertEqual(dmg, round(row["damage"][0][1] * BAR))

    def test_special_startup_matches_the_arcade(self):
        for who, clips in CLIPS.items():
            air = (ROOT / f"assets/characters/{who.title()}-KOF98"
                   / f"{who.title()}.air")
            for move, action in clips.items():
                with self.subTest(who=who, move=move):
                    self.assertEqual(first_attack_tick(air, action),
                                     TIMING[who][move]["windows"][0][0])


if __name__ == "__main__":
    unittest.main()
