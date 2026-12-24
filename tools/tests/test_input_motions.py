"""Motion tables of the command matcher (tools/input_motions.py)."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
import build_fight as bf  # noqa: E402
import input_motions as im  # noqa: E402


def cmd(dirs, button, charge=False):
    elems = [(im.DIRS[c], 0) for c in dirs] + [(0, button)]
    if charge:
        elems[0] = (elems[0][0] | 0x20, 0)
    return elems


class NormalFormTests(unittest.TestCase):
    def check(self, dirs, form):
        self.assertEqual(form, im.normal_form(cmd(dirs, 1)))

    def test_optional_diagonals_are_dropped(self):
        for dirs, form in (("236", "236"), ("623", "623"), ("63214", "624"),
                           ("41236", "426"), ("236236", "23626"),
                           ("214214", "21424"), ("2141236", "21426"),
                           ("2363214", "23624"), ("632146", "6246"),
                           ("6321463214", "624624"),
                           ("4123641236", "426426")):
            self.check(dirs, form)

    def test_double_tap_needs_the_release(self):
        self.check("22", "252")

    def test_release_marks_do_not_matter(self):
        self.assertEqual("236", im.normal_form(
            [(0x42, 0), (6, 0), (4, 0), (0, 1)]))

    def test_charge(self):
        self.assertEqual("c46", im.normal_form(cmd("46", 1, charge=True)))

    def test_longer_motion_outranks_its_tail(self):
        length = {d: im.full_length(cmd(d, 1)) for d in
                  ("63214", "214", "236236", "236", "6321463214", "626")}
        self.assertGreater(length["63214"], length["214"])
        self.assertGreater(length["236236"], length["236"])
        self.assertGreater(length["6321463214"], length["63214"])
        self.assertGreater(length["214"], length["626"])


class FlagTests(unittest.TestCase):
    def test_flags(self):
        self.assertEqual(im.KEEPN, im.flags_of("236"))
        self.assertEqual(0, im.flags_of("624"))
        self.assertEqual(im.KEEPN | im.LONG, im.flags_of("23626"))
        self.assertEqual(im.NOKEEP, im.flags_of("252"))
        self.assertEqual(im.NOKEEP, im.flags_of("626"))
        self.assertEqual(im.CHARGE, im.flags_of("c46"))
        self.assertEqual(im.CHARGE | im.LONG, im.flags_of("c4646"))


class TableTests(unittest.TestCase):
    def setUp(self):
        self.tables = im.MotionTables("abc")

    def text(self):
        return "".join(self.tables.emit())

    def test_motions_are_shared_between_buttons(self):
        self.tables.add(cmd("236", 1), 24)
        self.tables.add(cmd("236", 2), 24)
        self.tables.add(cmd("236236", 1), 48)
        self.assertEqual([("236", im.STEP), ("23626", im.STEP)],
                         self.tables.motions)
        self.assertIn("abcMot1: .db 128,2,4\n", self.text())

    def test_air_commands_get_a_longer_step(self):
        self.tables.add(cmd("236", 1), 24, air=True)
        self.assertEqual([("236", im.STEP_AIR)], self.tables.motions)

    def test_every_motion_record_is_ten_bytes(self):
        for dirs in ("22", "236", "21426214", "4123641236"):
            self.tables.add(cmd(dirs, 1), 24)
        rows = [line for line in self.text().splitlines() if ";" in line]
        self.assertEqual(4, len(rows))
        for row in rows:
            self.assertEqual(10, len(im._numbers(row)))

    def test_round_trip(self):
        commands = [cmd("236", 1), cmd("22", 4), cmd("46", 2, charge=True),
                    [(0, 3)], [(4, 1)],                 # buttons
                    [(4, 0), (4, 0)], [(0, 1), (0, 1), (0, 1)]]     # ring
        for elems in commands:
            self.tables.add(elems, 13)
        read = im.read_motions(self.text(), "abc")
        self.assertEqual(cmd("236", 1), read[0])
        self.assertEqual(cmd("22", 4), read[1])
        self.assertEqual(cmd("46", 2, charge=True), read[2])
        self.assertEqual(commands[3:], [read[i] for i in range(3, 7)])
        self.assertIn("abcMot5: .db 2,13\n", self.text())

    def test_too_many_motions_is_an_error(self):
        pads = [a + b + c for a in "2468" for b in "2468" for c in "2468"
                if a != b != c]
        with self.assertRaises(ValueError):
            for dirs in pads:
                self.tables.add(cmd(dirs, 1), 24)


class RolledSuperTests(unittest.TestCase):
    def test_power_geyser_can_be_rolled_through_down(self):
        cmddefs = {"PG": (0, cmd("246", 1), 30)}
        rules = [{"motion": "PG", "state": 85}]
        out = bf.add_rolled_supers(rules, cmddefs)
        self.assertEqual([85, 85], [r["state"] for r in out])
        self.assertTrue(out[1]["hidden"])
        self.assertEqual("21426", im.normal_form(
            cmddefs[out[1]["motion"]][1]))

    def test_an_existing_command_keeps_the_motion(self):
        cmddefs = {"PG": (0, cmd("246", 1), 30),
                   "QH": (0, cmd("2141236", 1), 30)}
        rules = [{"motion": "PG", "state": 85}, {"motion": "QH", "state": 86}]
        self.assertEqual(rules, bf.add_rolled_supers(rules, cmddefs))


if __name__ == "__main__":
    unittest.main()
