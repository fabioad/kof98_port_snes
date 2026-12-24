"""The arcade shots must reach the engine flying right, tail behind.

The Neo Geo stores them flying left and DrawSparks mirrors the ones fired to
the left, so arcade_fx.compile_clip mirrors the art once.
"""
import sys
import unittest
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import arcade_fx                                                # noqa: E402

CELL = arcade_fx.CELL
# Shots with a clear head and tail: (fighter, clip).
COMETS = [("king", 1), ("andy", 1), ("rugal", 3), ("rugal", 1),
          *((k, c) for k in ("ryo", "robert", "yuri", "takuma")
            for c in (1, 2))]


def lead(cells):
    """Centre of the drawn pixels, 0 = tail end .. 1 = leading edge."""
    xs = np.concatenate([
        x + np.nonzero(np.frombuffer(b, np.uint8).reshape(CELL, CELL))[1]
        for x, _y, b in cells])
    return (xs.mean() - xs.min()) / (xs.max() - xs.min())


class ArcadeFxFacing(unittest.TestCase):
    def test_head_leads(self):
        for fighter, clip in COMETS:
            with self.subTest(fighter=fighter, clip=clip):
                frames, _pal, _scale = arcade_fx.compile_clip(fighter, clip)
                mean = np.mean([lead(cells) for _t, cells in frames])
                self.assertGreater(mean, 0.5)

    def test_art_is_mirrored_about_the_origin(self):
        record, _strip, _pal = arcade_fx.load("king_084")
        frames, _pal, _scale = arcade_fx.compile_clip("king", 1)
        cel = record["cels"][record["sequence"][0][0]]
        right = max(x + 1 + int(np.nonzero(
            np.frombuffer(b, np.uint8).reshape(CELL, CELL))[1].max())
            for x, _y, b in frames[0][1])
        self.assertEqual(right, -cel["x"])


if __name__ == "__main__":
    unittest.main()
