"""Golpes de Geese, Krauser, Mr. Big, Kasumi, M. Bison, Yuki, John, Duck King e Eiji,
dos pacotes MUGEN."""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import arcade_moves                                             # noqa: E402
from calibration.arcade_fx import ARCADE_CLIP_SIDS, ARCADE_FX   # noqa: E402

WHO = ("geese", "krauser", "mrbig", "kasumi", "vega", "yuki", "john",
       "duckking", "eiji")
MOVES = json.loads((ROOT / "tools/mugen_moves.json").read_text())


class MugenMovesTests(unittest.TestCase):
    def moves(self):
        for who, table in MOVES.items():
            for sid, e in table.items():
                yield who, int(sid), e

    def test_json_is_up_to_date(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "m.json"
            subprocess.run([sys.executable, str(ROOT / "tools/mugen_moves.py")],
                           env={**os.environ, "MUGEN_OUT": str(out)},
                           check=True, stdout=subprocess.DEVNULL)
            self.assertEqual(json.loads(out.read_text()), MOVES)

    def test_table_includes_all(self):
        self.assertEqual(tuple(sorted(MOVES)), tuple(sorted(WHO)))
        for who in WHO:
            self.assertLessEqual(set(MOVES[who]),
                                 set(map(str, arcade_moves.table(who))))

    def test_every_move_hurts_somebody(self):
        # Na origem o Vaulting Over (50) só salta o rival e o hambúrguer (104)
        # só devolve vida.
        harmless = {("yuki", 50), ("yuki", 104)}
        for who, sid, e in self.moves():
            if (who, sid) in harmless:
                continue
            with self.subTest(who=who, sid=sid):
                hurt = sum(h["dano"] for _t, h in e.get("hit", ()))
                hurt += sum(b[5] for b in e.get("bola", ()))
                self.assertGreater(hurt, 0)

    def test_supers_are_not_one_hit_kills(self):
        for who, sid, e in self.moves():
            if not e["src"].endswith("DM"):
                continue
            with self.subTest(who=who, sid=sid):
                hurt = sum(h["dano"] for _t, h in e.get("hit", ()))
                self.assertLessEqual(hurt, 124)

    def test_kaiser_wave(self):
        self.assertEqual(ARCADE_FX["krauser"][2]["anim"], "3055")
        self.assertEqual(ARCADE_CLIP_SIDS["krauser"][88], 3)
        for sid, dano in (("85", 26), ("86", 30), ("88", 34)):
            e = MOVES["krauser"][sid]
            shots = [b for b in e["bola"] if b[5]]
            self.assertEqual([b[5] & 127 for b in shots], [dano])
            self.assertTrue(shots[0][7] & 2)        # cinco contatos

    def test_bison_energy_only_follows_him(self):
        for sid, e in MOVES["vega"].items():
            glow = e.get("bola", [])
            self.assertEqual(bool(glow), sid in ("48", "49", "85", "87"), sid)
            for b in glow:
                self.assertEqual((b[5], b[7]), (0, 16))
        self.assertEqual(ARCADE_CLIP_SIDS["vega"][87], 3)

    def test_bison_supers_hit_many_times(self):
        for sid, n in (("85", 6), ("86", 8), ("87", 6), ("88", 9)):
            self.assertEqual(len(MOVES["vega"][sid]["hit"]), n)

    def test_final_psycho_crusher_is_never_vulnerable_in_flight(self):
        e = MOVES["vega"]["87"]
        self.assertTrue(all(not hurt for _t, atk, hurt in e["box"] if atk))

    def test_eiji_keeps_the_commands_of_the_package(self):
        want = {"107": ["236", "A", 0], "61": ["236", "C", 0],
                "108": ["236", "A", 1], "109": ["2363214", "B", 0],
                "110": ["2363214", "BD", 0], "85": ["2363214", "A", 0],
                "86": ["2363214", "C", 0], "87": ["2363214", "AC", 0],
                "111": ["6321463214", "A/C/AC", 0]}
        for sid, cmd in want.items():
            self.assertEqual(MOVES["eiji"][sid]["liga"]["cmd"], cmd, sid)

    def test_duck_king_strong_versions_differ(self):
        for weak, strong in (("48", "49"), ("50", "51"), ("52", "53"), ("54", "55")):
            self.assertNotEqual(MOVES["duckking"][weak]["hit"],
                                MOVES["duckking"][strong]["hit"])

    def test_rashomon_has_no_shot(self):
        for sid in ("87", "109"):
            self.assertFalse(MOVES["geese"][sid].get("bola"))


if __name__ == "__main__":
    unittest.main()
