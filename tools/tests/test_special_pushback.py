import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
import build_fight as bf  # noqa: E402


def rows(**kw):
    out = [{} for _ in range(90)]
    row = dict(damage=20, hittime=19, guardtime=17, slidetime=17,
               grvx=2688, gvx=1152, gvy=-1664, avx=1152, avy=-1664)
    row.update(kw)
    for sid in range(48, 90):
        out[sid] = dict(row)
    return out


def slide(row):
    window = min(row["guardtime"] or row["hittime"], row["slidetime"])
    return row["grvx"] * (window - 1) / 256


class SpecialPushbackTests(unittest.TestCase):
    def test_guard_push_is_the_arcade_one(self):
        got = rows()
        bf.limit_special_pushback(got, "ryo")
        self.assertAlmostEqual(slide(got[48]), 29, delta=.1)   # light
        self.assertAlmostEqual(slide(got[85]), 63, delta=.1)   # heavy
        self.assertEqual(got[bf.CD_SID]["grvx"], 2688)         # CD: own rule

    def test_slow_pushes_of_multi_hit_moves_stay(self):
        got = rows(grvx=384)
        bf.limit_special_pushback(got, "ryo")
        self.assertEqual(got[85]["grvx"], 384)

    def test_rows_without_damage_or_window(self):
        got = rows(damage=0, slidetime=0)
        bf.limit_special_pushback(got, "ryo")
        self.assertAlmostEqual(got[85]["grvx"] * 16 / 256, 63, delta=.1)

    def test_guests_follow_the_same_limit(self):
        got = rows()
        bf.limit_special_pushback(got, "ryu")
        self.assertAlmostEqual(slide(got[48]), 63, delta=.1)
        self.assertEqual(got[48]["gvx"], 1152)

    def test_stage_long_launches_are_shortened(self):
        got = rows(gvx=1792, gvy=-2304, avx=1536, avy=-1792)
        bf.limit_special_pushback(got, "brian")
        for vx, vy in (("gvx", "gvy"), ("avx", "avy")):
            flight = got[60][vx] * (-2 * got[60][vy] / bf.FALL_GRAVITY) / 256
            self.assertAlmostEqual(flight, bf.SPECIAL_LAUNCH_PUSH, delta=1)
        self.assertEqual(got[61]["gvx"], 1792)

    def test_light_list_matches_the_roster(self):
        for name, sids in bf.UMFE_SPECIAL_LIGHT_PUSH.items():
            self.assertIn(name, bf.CHARS)
            self.assertLessEqual(set(sids), set(bf.CHARS[name]["moves"]))


if __name__ == "__main__":
    unittest.main()
