"""A thrown fighter must fall: no PosFreeze in the victim slots.

Runtime slots 76 (held) and 77 (thrown flight) run the *victim's* own ActTab.
Vice's pointed at her own throw state (810), whose PosFreeze (op13) clears the
velocity every tick: released 81 px up by Ralf she took 164 frames to land
instead of 13-15, in every mode.  Source check only, no ROM build needed.
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import build_fight as bf  # noqa: E402

VICTIM_SLOTS = (76, 77)
OP_POSFREEZE = 13


def source_acts(name):
    cfg = bf.CHARS[name]
    return bf.parse_cns(bf.asset_path(cfg["cns"]), cfg.get("coord_scale", 1),
                        cfg.get("damage_scale", 1), char=name)[6]


def final_moves(name):
    """sid -> source state after the late (post-calibration) merge."""
    late = bf.POST_CAL_TWEAKS.get(name, {}).get("moves", {})
    return {**bf.CHARS[name]["moves"], **late}


class VictimSlotFreezeTests(unittest.TestCase):
    def test_no_victim_slot_freezes_its_velocity(self):
        for name in bf.CHARS:
            acts, moves = source_acts(name), final_moves(name)
            for sid in VICTIM_SLOTS:
                state = moves.get(sid)
                with self.subTest(character=name, sid=sid, state=state):
                    self.assertFalse([row for row in acts.get(state, ())
                                      if row[1] == OP_POSFREEZE])

    def test_vice_victim_slots_have_no_attacker_rows(self):
        acts = source_acts("vice")
        moves = final_moves("vice")
        # The state she used to inherit does freeze: the check is not vacuous.
        self.assertTrue([r for r in acts[810] if r[1] == OP_POSFREEZE])
        for sid in VICTIM_SLOTS:
            self.assertFalse(acts.get(moves[sid]))


if __name__ == "__main__":
    unittest.main()
