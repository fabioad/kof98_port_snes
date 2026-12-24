"""Thrown victim (S_VTHROW) at the corner.

KOF'98 has no wall bounce (docs/FISICA_ARCADE_2026-12-23.md): the body stops
at the edge and falls straight down.  It is kept ``THROWCORNER`` px inside the
stage, so half the sprite does not end up off the screen.
"""
import re
import unittest
from pathlib import Path

FIGHT = Path(__file__).resolve().parents[2] / "src/engine/fight.asm"


class ThrowCornerStopTests(unittest.TestCase):
    def setUp(self):
        text = FIGHT.read_text()
        match = re.search(r"\nThrowFlightMove:\n(.*?)\nTFM_done:", text, re.S)
        self.assertIsNotNone(match, "ThrowFlightMove missing")
        self.body = match.group(1)

    def test_body_stops_inside_the_stage(self):
        self.assertIn("(STAGE_L+THROWCORNER)<<8", self.body)
        self.assertIn("(STAGE_R-THROWCORNER)<<8", self.body)
        self.assertRegex(self.body, r"sta FP\+F_X,x\n\s+stz FP\+F_VX,x")

    def test_no_rebound(self):
        self.assertNotIn("eor #$FFFF", self.body)
        self.assertNotIn("sta FP+F_VX,x", self.body)


if __name__ == "__main__":
    unittest.main()
