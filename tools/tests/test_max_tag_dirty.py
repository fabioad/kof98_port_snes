"""The MAX tags queue HUD rows 21-24 only when a tag changes.

Queuing them every tick re-sent the band each vblank over the HITBOX rows at
the fighters' feet, so every standing box ended at the shins.
"""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
SRC = open(os.path.join(ROOT, "src", "engine", "select_far.asm")).read()


class MaxTagDirtyTests(unittest.TestCase):
    def setUp(self):
        start = SRC.index("\nDrawMaxTagsFar:")
        self.body = SRC[start:SRC.index(".ENDS", start)]

    def test_unchanged_tag_skips_the_dirty_band(self):
        dirty = self.body.index("DMT_dirty:")
        same = self.body.index("DMT_same:")
        self.assertLess(dirty, same)
        self.assertEqual(self.body.count("huddirty"), 2)
        self.assertIn("HUD_POWCNT", self.body[dirty:same])
        # Both the lit and the cleared tag leave early when already drawn.
        self.assertEqual(
            len(re.findall(r"beq DMT_same", self.body[:dirty])), 2)

    def test_both_sides_use_the_same_routine(self):
        self.assertEqual(self.body.count("jsr DMT_side"), 2)
        self.assertIn("(22*32+4)*2", self.body)
        self.assertIn("(22*32+26)*2", self.body)


if __name__ == "__main__":
    unittest.main()
