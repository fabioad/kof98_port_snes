"""Omega Rugal's running grabs — the dash that closes the distance.

* Gigantic Press `1070/1085/1090` -> `1071/1086/1091` runs at
  `velset x = 9.2` before the grab.  The port gives it a retuned step-in
  (6 px/tick, 20 ticks) so it closes the gap instead of sniffing at range; the
  MAX is the same chain and was the only strength without it, so it whiffed
  from 80 px while the weak/strong connected at 160.
* Rugal Execution `2300/2400` -> `2301/2401` runs at `velset x = 9` for 17/20
  ticks (~153/180 px) before the capture box opens.  Without the dash the box
  (55..129 px ahead of the body, painted for the post-dash position) grabbed
  from ~140 px with Rugal planted.

These checks read the generator tables, so they run without a ROM build.
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import build_fight  # noqa: E402

NAME = "omegarugal"
# sid -> (vx px/tick, ticks) the source needs before the grab connects
APPROACH = {
    59: (6, 20), 60: (6, 20),      # Gigantic Press weak/strong (retuned 9.2)
    61: (6, 20),                   # MAX: same chain, was missing
    64: (9, 17),                   # Rugal Execution (source 9 px/tick)
    65: (9, 20),                   # RE MAX (source 9 px/tick)
}


class OmegaRugalApproachTests(unittest.TestCase):
    def test_every_grab_strength_steps_in(self):
        vel = build_fight.POST_CAL_VEL.get(NAME, {})
        for sid, expected in APPROACH.items():
            self.assertEqual(vel.get(sid), expected,
                             f"sid {sid}: step-in missing or retuned")

    def test_max_gigantic_press_matches_the_other_strengths(self):
        """61 reuses the 59/60 clip and chain; it must not be slower."""
        vel = build_fight.POST_CAL_VEL[NAME]
        self.assertEqual(vel[61], vel[59])
        self.assertEqual(vel[61], vel[60])

    def test_re_dash_covers_the_source_distance(self):
        vel = build_fight.POST_CAL_VEL[NAME]
        for sid, ticks in ((64, 17), (65, 20)):
            vx, t = vel[sid]
            self.assertEqual(t, ticks)
            self.assertGreaterEqual(vx * t, 150,
                                    f"sid {sid}: dash shorter than the source")
            self.assertLessEqual(vx, 127, "ActTab op5 arg is a signed byte")


if __name__ == "__main__":
    unittest.main()
