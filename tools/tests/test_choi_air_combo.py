import os
import re
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import build_fight as bf  # noqa: E402

ASM = open(os.path.join(ROOT, "src/engine/choi_air.asm"),
           encoding="utf-8").read()
SID = {k: int(v) for k, v in
       re.findall(r"^\.DEFINE (CA_[A-Z]+)\s+(\d+)\b", ASM, re.M)}
DARTS = {SID[k] for k in ("CA_FWD", "CA_UFWD", "CA_UP", "CA_DFWD",
                          "CA_DOWN")}
WIRED = {sid: (state, anim)
         for sid, state, anim in bf.POST_CAL_REACTIVATED["choi"]}


def tweak(key):
    out = {}
    for src in (bf.CHARS["choi"], bf.POST_CAL_TWEAKS["choi"]):
        out.update(src.get(key) or {})
    return out


def signed(word):
    value = int(word, 16)
    return (value - 0x10000 if value & 0x8000 else value) / 256


class ChoiAirComboTests(unittest.TestCase):
    def test_engine_sids_match_the_generator(self):
        want = {"CA_WEAK": (1100, 1100), "CA_STRONG": (1100, 1100),
                "CA_TURN": (1105, 1105), "CA_DROP": (1191, 811),
                "CA_FWD": (1101, 1160), "CA_UFWD": (1110, 1190),
                "CA_UP": (1110, 1180), "CA_DFWD": (1110, 1130),
                "CA_DOWN": (1110, 1120)}
        for name, clip in want.items():
            self.assertEqual(WIRED[SID[name]], clip, name)

    def test_no_sid_is_wired_twice(self):
        sids = [row[0] for row in bf.POST_CAL_REACTIVATED["choi"]]
        self.assertEqual(len(sids), len(set(sids)))
        self.assertFalse((DARTS | {54, 55, 56, 57, 58})
                         & set(bf.CHARS["choi"]["moves"]))

    def test_each_kick_has_its_wind_up(self):
        cmds = {c["name"]: c for c in tweak_list("cmd_extra")}
        self.assertEqual(cmds["SENPUU"]["elems"][-1], (4, 4))
        self.assertNotIn("sid", cmds["SENPUU"])        # first sid of 1100
        self.assertEqual(min(s for s, w in WIRED.items() if w[0] == 1100),
                         SID["CA_WEAK"])
        self.assertEqual(cmds["SENPUU_S"]["elems"][-1], (4, 8))
        self.assertEqual(cmds["SENPUU_S"]["sid"], SID["CA_STRONG"])

    def test_darts_never_floor_a_standing_victim(self):
        rows = tweak("hitdef_override")
        for sid in DARTS:
            self.assertEqual((rows[sid]["fall"], rows[sid]["damage"]),
                             (0, 19 if sid == SID["CA_FWD"] else 17))

    def test_only_the_floor_ends_a_dart(self):
        drop = set(tweak_list("trans_drop"))
        for sid in DARTS | {SID["CA_DROP"]}:
            self.assertIn((sid, 0), drop)
        self.assertIn((SID["CA_DROP"], 58, 1, 0), tweak_list("extra_trans"))

    def test_darts_are_no_projectile(self):
        self.assertLessEqual(DARTS | {54, 55, 56, 57, 58},
                             set(bf.PROJECTILE_EXCLUDE["choi"]))

    def test_speeds_are_the_arcade_ones(self):
        rows = {name: [signed(w) for w in words.split(", $")]
                for name, words in re.findall(
                    r"^CDT_(\w+):\s+\.dw CA_\w+,\s+\$(\w+, \$\w+, \$\w+)",
                    ASM, re.M)}
        want = {"weak": (7, -1.75, .25), "strong": (9, -3.75, .25),
                "fwd": (9, 0, .25), "ufwd": (6.36, -6.36, .25),
                "uback": (6.36, -6.36, .25), "up": (0, -9, 0),
                "dfwd": (6.36, 6.36, 0), "down": (0, 9, 0)}
        self.assertEqual(set(rows), set(want))
        for name, speeds in want.items():
            for got, exp in zip(rows[name], speeds):
                self.assertAlmostEqual(got, exp, delta=.01, msg=name)

    def test_row_offsets(self):
        order = re.findall(r"^CDT_(\w+):", ASM, re.M)
        offs = dict(re.findall(r"^\.DEFINE CDO_(\w+)\s+(\d+)", ASM, re.M))
        for i, name in enumerate(order):
            self.assertEqual(int(offs[name.upper()]), i * 10)


def tweak_list(key):
    return [*(bf.CHARS["choi"].get(key) or ()),
            *(bf.POST_CAL_TWEAKS["choi"].get(key) or ())]


if __name__ == "__main__":
    unittest.main()
