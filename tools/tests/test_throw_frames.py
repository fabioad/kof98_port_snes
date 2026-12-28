"""Throw in-between frames: pure timeline contracts plus the roster's clips."""
from pathlib import Path
import sys
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import build_fight as bf
import throw_frames as tf


def frame(g, n, t, flip=""):
    return (g, n, 0, 0, t, flip, [], [])


def ctrl(kind, *triggers, **keys):
    return {"type": kind, "triggers": list(triggers), **keys}


class ArtTests(unittest.TestCase):
    def test_tail_restores_the_elements_folded_into_the_last(self):
        now = [frame(810, 0, 5), frame(810, 1, 31)]
        orig = [frame(810, 0, 5), frame(810, 1, 21), frame(1600, 17, 7),
                frame(0, 0, 3)]
        out = tf.restored_tail(now, orig)
        self.assertEqual([f[:2] for f in out], [f[:2] for f in orig])
        self.assertEqual(sum(f[4] for f in out), 36)

    def test_edited_clips_are_left_alone(self):
        orig = [frame(810, 0, 5), frame(810, 1, 21), frame(810, 2, 7)]
        self.assertIsNone(tf.restored_tail(
            [frame(810, 0, 9), frame(810, 1, 24)], orig))
        self.assertIsNone(tf.restored_tail(
            [frame(810, 0, 5), frame(810, 1, 99)], orig))
        self.assertIsNone(tf.restored_clip([frame(811, 0, 33)], orig))

    def test_missing_cel_borrows_the_nearest_and_keeps_the_timeline(self):
        frames = [frame(800, 0, t) for t in (3, 4, 5, 6)]
        art = [frame(810, n, 9) for n in range(4)]
        out, shown = tf.apply_art(frames, art, {(810, 0), (810, 3)})
        self.assertEqual([f[1] for f in out], [0, 0, 3, 3])
        self.assertEqual([f[4] for f in out], [3, 4, 5, 6])
        self.assertEqual(shown, 2)
        self.assertEqual(tf.apply_art(frames, art, set()), (frames, 0))
        self.assertEqual(tf.apply_art(frames, art[:2], {(810, 0)}),
                         (frames, 0))


class VictimTests(unittest.TestCase):
    air = {815: ([frame(5000, 10, 6), frame(5030, 0, 9, "VH")], -1),
           816: ([frame(5011, 10, 5)], -1)}
    states = {
        810: [], 74: [ctrl("HitDef", "1", p1stateno="810", p2stateno="815")],
        815: [ctrl("ChangeAnim2", "Time = 0", value="815"),
              ctrl("ChangeState", "AnimTime = 0", value="816")],
        816: [ctrl("ChangeAnim2", "Time = 0", value="816")]}

    def test_clip_follows_the_hand_over(self):
        self.assertEqual(tf.victim_clip(815, self.states, self.air), [
            (0, (5000, 10, "")), (6, (5030, 0, "HV")), (15, (5011, 10, ""))])
        self.assertEqual(tf.capture_state(810, self.states), 815)

    def test_choreography_keeps_every_pose_of_a_shortened_hold(self):
        air = dict(self.air)
        air[810] = ([frame(810, 0, 4), frame(810, 1, 40)], -1)
        out = tf.choreography([(0, 810, 810, 0), (0, 810, 810, 1)],
                              [4, 16], air, self.states, {})
        self.assertEqual([e[3] for e in out],
                         [(5000, 10, ""), (5030, 0, "HV"), (5011, 10, "")])
        self.assertTrue(all(e[0] < 20 for e in out))

    def test_poses_have_time_to_upload(self):
        cel = lambda n: (5000, n, "")
        out = tf.spaced([(0, 0, 0, cel(0)), (1, 0, 1, cel(10)),
                         (8, 1, 0, cel(20)), (9, 1, 1, cel(20)),
                         (10, 1, 2, cel(0))])
        ticks = [e[0] for e in out]
        self.assertEqual(ticks[0], 0)
        self.assertTrue(all(b - a >= tf.MIN_POSE_TICKS
                            for a, b in zip(ticks, ticks[1:])))

    def test_rows_stay_inside_the_engine_scan_and_the_hold(self):
        starts = list(range(0, 400, 10))
        events = [(t, t // 10, 0, (5000 if t % 20 else 5010, 0, ""))
                  for t in range(0, 400, 10)]
        rows = [(0, 4, 76, 0), (0, 21, 0x81, 0), (3, 3, 216, 0),
                (0x80 | 90, 27, 0, 0)]
        out = tf.pose_rows(rows, events, starts)
        poses = [r for r in out if r[1] == 21]
        self.assertTrue(all(r[2] & 0x80 for r in poses))
        self.assertTrue(all((r[0] & 0x7F) < 90 for r in poses))
        self.assertLess(out.index((0, 4, 76, 0)),
                        min(out.index(r) for r in poses))
        out = tf.pose_rows(rows[:3], events, starts)
        element = [r for r in out if r[0] < 0x80]
        self.assertLessEqual(len(element), tf.ELEMENT_ROWS)
        self.assertLess(len(out), tf.TIME_ROWS)
        self.assertIn((3, 3, 216, 0), element)

    def test_timed_launch_releases_once_and_after_the_damage(self):
        states = dict(self.states)
        states[815] = [ctrl("VelSet", "Time = 30", x="-4", y="-3")]
        final = [10] * 8
        release = lambda rows: tf.velocity_release(rows, 810, states, final,
                                                   27, self.air)
        self.assertEqual(release([(1, 3, 230, 0)])[-1], (0x80 | 30, 27, 0, 0))
        self.assertEqual(release([(5, 3, 230, 0)])[-1], (0x80 | 51, 27, 0, 0))
        self.assertEqual(release([(2, 27, 0, 0)]), [(2, 27, 0, 0)])
        self.assertEqual(tf.velocity_release([], 810, self.states, final, 27,
                                             self.air), [])
        # A package launch state reached at the end of the held clip.
        states[815] = self.states[815][:1] + [ctrl(
            "ChangeState", "anim = 815", "animtime = 0", value="80003")]
        states[80003] = [ctrl("VelSet", "vel Y = 0", "time = 0", x="-3",
                              y="-8")]
        self.assertEqual(release([]), [(0x80 | 15, 27, 0, 0)])

    def test_rush_without_a_victim_clip_reacts_to_every_contact(self):
        rows = [(1, 3, 250, 0), (3, 3, 250, 0)]
        out = tf.reactions(rows, [10] * 6)
        self.assertEqual([(e[0], e[3][:2]) for e in out], [
            (0, (5000, 0)), (10, (5000, 10)), (15, (5000, 0)),
            (30, (5010, 10)), (35, (5010, 0))])
        self.assertEqual(tf.reactions(rows[:1], [10] * 6), [])

    def test_missing_axis_groups_are_lowered(self):
        self.assertEqual(tf.axis_drop(5002, 5002, 100), 0)
        self.assertEqual(tf.axis_drop(5002, 5000, 100), 89)
        self.assertEqual(tf.axis_drop(5020, 5010, 100), 0)


class RosterTests(unittest.TestCase):
    def test_slots_fit_op21_and_miss_clarks(self):
        clark = {pose for _action, pose in bf.VICTIM_POSE_ACTIONS}
        self.assertLess(max(clark), tf.FIRST_SLOT)
        self.assertEqual(len(set(tf.VICTIM_CELS)), len(tf.VICTIM_CELS))
        self.assertLessEqual(tf.FIRST_SLOT + len(tf.VICTIM_CELS) - 1,
                             tf.MAX_SLOT)

    def test_every_roster_cel_has_a_slot(self):
        used = tf.roster_cels()
        self.assertGreater(len(used), 100)
        for cel in used:
            with self.subTest(cel=cel):
                self.assertIsNotNone(tf.slot_of(cel))

    def test_calibration_hash_is_taken_before_the_throw_keys(self):
        for name in bf.CHARS:
            self.assertFalse({"_clip_art", "_fall_frames", "_throw_elements"}
                             & set(bf.CHARS[name]), name)


class ReducedSetPlanTests(unittest.TestCase):
    """The new cels also grow the FIGHTER SCALE = SNES tables."""

    class Reduced:
        def __init__(self, size):
            self.size = size

        def blob_size(self):
            return self.size

    def plan(self, unused):
        sets = {"kyo": self.Reduced(900), "iori": self.Reduced(800)}
        with mock.patch.object(bf, "SNES_SETS", sets), \
                mock.patch.object(bf, "snes_windows",
                                  lambda: [(18, 0, 0x100), (19, 0, 1000)]):
            return bf.snes_plan(16, (), 0, unused)

    def test_overflow_borrows_a_small_free_window(self):
        plan = self.plan([[47, 0, 65536], [50, 0, 4096], [19, 1000, 900],
                          [60, 0x200, 2048]])
        self.assertEqual({p[1]: p[3:] for p in plan if p[0] == "meta"},
                         {"kyo": (19, 0), "iori": (19, 1000)})

    def test_big_windows_and_bank_50_are_never_borrowed(self):
        with self.assertRaises(SystemExit):
            self.plan([[47, 0, 65536], [50, 0, 4096]])


    def test_mature_starts_where_the_engine_puts_her(self):
        asm = (ROOT / "src/engine/fight.asm").read_text(errors="replace")
        self.assertNotIn(f".ORGA ${bf.MATURE_ORG:04X}", asm)   # packed pool now
        pool = ROOT / "build/gen_fight/newchars_banks.inc"
        if pool.exists():
            self.assertEqual(1, pool.read_text().count('.SECTION "MatureData"'))


if __name__ == "__main__":
    unittest.main()
