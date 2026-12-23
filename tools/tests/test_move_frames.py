"""Attack clips restored from .air.orig (tools/move_frames.json)."""
import contextlib
import io
import json
import os
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools"))

with contextlib.redirect_stdout(io.StringIO()):
    import build_fight as bf

MOVES = json.load(open(os.path.join(ROOT, "tools", "move_frames.json")))


class MoveFrames(unittest.TestCase):
    def test_clips_match_the_source(self):
        for name, actions in MOVES.items():
            path = bf.asset_path(bf.CHARS[name]["air"])
            air, orig = bf.parse_air(path), bf.parse_air(path + ".orig")
            for action in actions:
                with self.subTest(name=name, action=action):
                    self.assertEqual(air[action], orig[action])

    def test_arcade_timing_still_fits_the_normals(self):
        """A row fitted on other elements is dropped by the build."""
        for name, actions in MOVES.items():
            air = bf.parse_air(bf.asset_path(bf.CHARS[name]["air"]))
            for action in actions:
                row = bf.UMFE_NORMAL_ANIMS.get(name, {}).get(str(action))
                if row:
                    with self.subTest(name=name, action=action):
                        self.assertEqual(
                            [list(f[:2]) for f in air[action][0]],
                            row["sprites"])


if __name__ == "__main__":
    unittest.main()
