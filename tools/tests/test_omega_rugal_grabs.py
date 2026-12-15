"""Omega Rugal's running grabs — the dash that closes the distance.

The Gigantic Press `1070/1085/1090` -> `1071/1086/1091` runs at
`velset x = 9.2` before the grab.  The port gives it a retuned step-in
(6 px/tick for 20 ticks) so it closes the gap instead of sniffing at range;
the MAX is the same chain and was the only strength without it, so it whiffed
from 80 px while the weak/strong connected at 160.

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


if __name__ == "__main__":
    unittest.main()
