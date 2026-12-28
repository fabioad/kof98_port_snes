"""Ryu, Ken, Sakura, Chun-Li and Li-Fen throw the SVC Chaos projectiles.

They read the sources only, so they do not need a built ROM.
"""
import sys
import unittest
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import arcade_fx                                                # noqa: E402
import build_fight                                              # noqa: E402
from calibration import projectiles                             # noqa: E402

CELL = arcade_fx.CELL
HANDS = {"ryu": 68, "sakura": 48, "chunli": 63, "linfen": 57}
SUPERS = {"ryu": {85, 86, 88}, "sakura": {85, 86, 87},
          "sakuraclassic": {85, 86, 87}, "chunli": {85}, "linfen": {85}}


def pixels(cells):
    """(xs, ys) of the drawn pixels, from the shot's origin."""
    pts = [(x + np.nonzero(a)[1], y + np.nonzero(a)[0]) for x, y, a in (
        (x, y, np.frombuffer(b, np.uint8).reshape(CELL, CELL))
        for x, y, b in cells)]
    return (np.concatenate([p[0] for p in pts]),
            np.concatenate([p[1] for p in pts]))


class SvcProjectiles(unittest.TestCase):
    def test_head_leads(self):
        # The engine mirrors the art of a shot fired to the left.
        # The Kikoushou is a sphere: it has no tail to check.
        for fighter in HANDS:
            for clip in (1, 2) if fighter in ("ryu", "sakura") else (1,):
                frames, _pal, _scale = arcade_fx.compile_clip(fighter, clip)
                for _ticks, cells in frames:
                    xs, _ys = pixels(cells)
                    with self.subTest(fighter=fighter, clip=clip):
                        self.assertGreater(
                            (xs.mean() - xs.min()) / (xs.max() - xs.min()),
                            0.5)

    def test_shot_leaves_at_hand_height(self):
        for fighter, height in HANDS.items():
            for clip in (1, 2):
                frames, _pal, _scale = arcade_fx.compile_clip(fighter, clip)
                with self.subTest(fighter=fighter, clip=clip):
                    mid = np.mean([(ys.min() + ys.max()) / 2 for ys in
                                   (pixels(c)[1] for _t, c in frames)])
                    self.assertAlmostEqual(arcade_fx.TORSO - mid, height,
                                           delta=5)

    def test_copies_share_the_pages(self):
        for owner, copy in (("ryu", "sakura"), ("chunli", "linfen")):
            for clip in (1, 2):
                a, b = (arcade_fx.share_pages(
                    arcade_fx.compile_clip(k, clip)[0])[1]
                    for k in (owner, copy))
                self.assertEqual(a, b)
        self.assertEqual(build_fight.CHARS["ken"]["projfx_alias"], "ryu")
        self.assertEqual(build_fight.CHARS["sakuraclassic"]["projfx_alias"],
                         "sakura")
        self.assertNotIn("sakuraclassic", arcade_fx.ARCADE_FX)

    def test_supers_use_the_big_clip_and_repeat_it(self):
        for fighter, sids in SUPERS.items():
            self.assertEqual(build_fight.PROJECTILE_ALT_SIDS[fighter], sids)
            self.assertIn(2, build_fight.ARCADE_LOOP_CLIPS[fighter])

    def test_kikouken_hits_like_the_hadouken(self):
        weak, strong = (projectiles.PROJECTILE_CALIBRATION["ryu"][sid]
                        for sid in (48, 49))
        for fighter in ("chunli", "linfen"):
            self.assertEqual(
                projectiles.PROJECTILE_CALIBRATION[fighter][48], weak)
            self.assertEqual(
                build_fight.POST_CAL_PROJS[fighter][107][:2], strong)

    def test_translucent(self):
        for fighter in (*HANDS, "ken", "sakuraclassic"):
            self.assertNotIn(fighter, build_fight.PROJECTILE_SOLID_CLIPS)

    def test_spawn_reaches_a_point_blank_opponent(self):
        for fighter in (*HANDS, "ken"):
            for sid, px in projectiles.PROJECTILE_X_OFFSET[fighter].items():
                with self.subTest(fighter=fighter, sid=sid):
                    self.assertLess(px, 24 + 24)    # BODY_SEP + FSC_R24
                    self.assertLess(px // 8, 8)     # normal lifetime


if __name__ == "__main__":
    unittest.main()
