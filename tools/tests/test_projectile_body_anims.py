import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from build_fight import (ARCADE_SUPER_DAMAGE, CHARS, POST_CAL_REACTIVATED,
                         POST_CAL_TWEAKS, PROJECTILE_RELEASE,
                         SUPER_FLOOR_DAMAGE, SUPER_LOCK_DAMAGE,
                         arcade_super_scale, parse_air, super_floor_scale)

ASSET_ROOT = os.path.join(os.path.dirname(__file__), "..", "..")


def load_air(char):
    return parse_air(os.path.join(ASSET_ROOT, CHARS[char]["air"]))


def sprite_ids(frames):
    return [(g, n) for g, n, *_ in frames]


class ProjectileBodyAnimTests(unittest.TestCase):
    def test_kyo_yamibarai_uses_body_launch_anims(self):
        anims = CHARS["kyo"]["anims"]
        self.assertEqual(anims[48], 1000)
        self.assertEqual(anims[49], 1010)

    def test_iori_yamibarai_uses_body_launch_anims(self):
        anims = CHARS["iori"]["anims"]
        self.assertEqual(anims[48], 1000)
        self.assertEqual(anims[49], 1010)

    def test_launch_anims_have_multiple_distinct_body_sprites(self):
        for char in ("kyo", "iori"):
            air = load_air(char)
            for action in (1000, 1010):
                self.assertIn(action, air, f"{char} AIR action {action}")
                frames, _ = air[action]
                self.assertGreaterEqual(len(set(sprite_ids(frames))), 3,
                                        f"{char} action {action} sprites")

    def test_sakura_supers_play_the_charge_and_the_throw(self):
        # The source throws in state 3002/3052 (action 3005), which the port
        # does not run: action 3060 carries both halves.
        for char in ("sakura", "sakuraclassic"):
            air = load_air(char)
            charge = sprite_ids(air[3000][0])
            throw = sprite_ids(air[3005][0])
            rows = {sid: (state, anim) for sid, state, anim in
                    POST_CAL_REACTIVATED[char]}
            for sid, state in ((85, 3000), (86, 3010), (87, 3050)):
                with self.subTest(char=char, sid=sid):
                    self.assertEqual(rows[sid], (state, 3060))
                    body = sprite_ids(air[rows[sid][1]][0])
                    self.assertEqual(body, charge + throw)
                    # The shot leaves with the arms out, on screen too.
                    release = PROJECTILE_RELEASE[char][sid]
                    self.assertEqual(release, 9)
                    self.assertIn(body[release], ((1001, 1), (1001, 2),
                                                  (1001, 3)))

    def test_sakura_hadouken_queues_the_arms_before_the_shot(self):
        # The cel needs 5-8 ticks to reach the screen, and any other cel
        # queued in between delays it further.
        for char in ("sakura", "sakuraclassic"):
            air = load_air(char)
            for sid, action in ((52, 1000), (53, 1010)):
                with self.subTest(char=char, sid=sid):
                    frames = air[action][0]
                    release = PROJECTILE_RELEASE[char][sid]
                    self.assertEqual(release, 4)
                    body = sprite_ids(frames)
                    first = body.index((1001, 1))
                    self.assertEqual(set(body[first:release + 1]), {(1001, 1)})
                    self.assertGreaterEqual(
                        sum(f[4] for f in frames[first:release]), 5)

    def test_classic_sakura_supers_take_the_same_damage(self):
        for table in (SUPER_LOCK_DAMAGE, SUPER_FLOOR_DAMAGE,
                      ARCADE_SUPER_DAMAGE):
            self.assertEqual(table["sakuraclassic"], table["sakura"])

    def test_sakura_shinkuu_takes_what_ryus_does(self):
        def contact(char, sid, damage):
            damage = super_floor_scale(char, sid, damage, 127)
            return arcade_super_scale(char, sid, damage, 127)
        for sid, ryu_sid in ((85, 85), (86, 86), (87, 88)):
            ryu = 5 * contact("ryu", ryu_sid,
                              CHARS["ryu"]["projs"][ryu_sid][1])
            for char in ("sakura", "sakuraclassic"):
                hit = contact(char, sid,
                              POST_CAL_TWEAKS[char]["projs"][sid][1])
                # 8 contacts (PTS_sak_many): within half a point each.
                self.assertLessEqual(abs(8 * hit - ryu), 4, (char, sid))

    def test_projectile_effect_clips_are_separate_actions(self):
        iori_fx, _ = load_air("iori")[1001]
        self.assertEqual({g for g, _ in sprite_ids(iori_fx)}, {1001})
        kyo_fx, _ = load_air("kyo")[1005]
        self.assertEqual({g for g, _ in sprite_ids(kyo_fx)}, {1005})
        # neither body launch anim may point at the effect-only clip
        self.assertNotEqual(CHARS["iori"]["anims"][48], 1001)
        self.assertNotEqual(CHARS["iori"]["anims"][49], 1001)
        self.assertNotEqual(CHARS["kyo"]["anims"][48], 1005)
        self.assertNotEqual(CHARS["kyo"]["anims"][49], 1005)

    def test_yuri_kouken_frames_come_from_original_explod_actions(self):
        from calibration import projectiles
        air = load_air("yuri")
        actions = projectiles.PROJECTILE_ACTION_SEQUENCES["yuri"]
        self.assertEqual(actions, (2010, 2011, 2012, 2013, 2014, 2015))
        for action in actions:
            frames, _ = air[action]
            self.assertEqual(len(frames), 1)
            self.assertEqual(sprite_ids(frames), [(2010, action - 2010)])
        # The old mapping drove a red slash sequence, not the fireball.
        self.assertNotIn(10000, actions)
        self.assertNotEqual(CHARS["yuri"]["anims"][48], 10000)


if __name__ == "__main__":
    unittest.main()
