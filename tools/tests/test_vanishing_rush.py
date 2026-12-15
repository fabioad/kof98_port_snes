"""Omega Rugal's Vanishing Rush — dash and authored hit window.

The source (1020 -> 1021 weak, 1025 -> 1026 strong) rushes forward with
``velset x = 32``/``30`` while an invisible (sprite -1) element holds the only
Clsn1 of the chain, then zeroes the velocity at AnimElem 2.  The flattening
used to drop that invisible element, which cost the move both its dash and its
real hitbox: the fallback painted one 77 px rectangle on the recovery pose, so
Omega Rugal stood still and still hit an opponent 80 px away.

These checks run on the parsed source (no ROM build needed) and pin the
generated tables produced by ``remaining_specials.repair``.
"""
import os
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import build_fight  # noqa: E402
import remaining_specials as rs  # noqa: E402

NAME = "omegarugal"
# sid -> (root state, rush velocity, contact element, contact ticks, phases)
MOVES = {
    50: (1020, 32, 12, 8, (1020, 1021)),
    51: (1025, 30, 15, 15, (1025, 1026)),
}
RUSH_BOX = [(-38, -121, 30, 1)]

_CACHE = {}


def tables():
    """Run repair() once over the parsed source and share the tables."""
    if _CACHE:
        return _CACHE
    cfg = build_fight.CHARS[NAME]
    air = build_fight.parse_air(os.path.join(build_fight.ROOT, cfg["air"]))
    anims = dict(cfg["anims"])
    (moves, posadds, _pow, headers, states, binds, acts,
     _rev, _hit, _snds, _hitsnds, _exp, _poses) = build_fight.parse_cns(
        os.path.join(build_fight.ROOT, cfg["cns"]), cfg.get("coord_scale", 1),
        cfg.get("damage_scale", 1), char=NAME,
        char_scale=cfg.get("char_scale", 1))
    rs.repair(NAME, cfg, anims, air, moves, headers, states,
              binds, acts, posadds)
    _CACHE.update(cfg=cfg, air=air, anims=anims, acts=acts, binds=binds,
                  posadds=posadds, headers=headers, states=states,
                  moves=moves)
    return _CACHE


class VanishingRushDashTests(unittest.TestCase):
    def test_dash_sets_and_clears_the_rush_velocity(self):
        t = tables()
        for sid, (state, vx, elem, _ticks, _phases) in MOVES.items():
            rows = sorted(t["acts"][state])
            self.assertIn((elem, 5, vx, 0), rows,
                          f"sid {sid}: VelSet {vx} px/tick missing at elem {elem}")
            self.assertIn((elem + 1, 5, 0, 0), rows,
                          f"sid {sid}: rush velocity is never cleared")
            # FlagsTab bit12 comes from a non-zero op5 row: without it
            # StSpecial pins F_VX to zero and the dash never moves.
            self.assertTrue(any(op == 5 and arg != 0 for _f, op, arg, _c in rows))

    def test_contact_keeps_the_source_window_and_box(self):
        t = tables()
        for sid, (_state, _vx, elem, ticks, _phases) in MOVES.items():
            frames = t["air"][t["anims"][sid]][0]
            self.assertGreater(elem, 0)
            frame = frames[elem]
            self.assertEqual(frame[4], ticks,
                             f"sid {sid}: active window is not the source's")
            self.assertEqual(frame[6], RUSH_BOX,
                             f"sid {sid}: authored Clsn1 replaced")
            # The element repeats the sprite MUGEN kept on screen (sprite -1).
            self.assertEqual(frame[:2], frames[elem - 1][:2])
            # Nothing else in the timeline may carry an attack box.
            boxes = [i for i, f in enumerate(frames) if f[6]]
            self.assertEqual(boxes, [elem], f"sid {sid}: extra hitbox")
            # The wide helper-only fallback must be gone.
            self.assertNotIn([(-12, -100, 70, 0)], [f[6] for f in frames])

    def test_guard_helper_is_not_a_body_phase(self):
        """State 1030 is the helper spawned on a blocked hit (AIR 1027)."""
        for sid, (_state, _vx, _elem, _ticks, phases) in MOVES.items():
            self.assertNotIn(1030, phases, f"sid {sid}: guard helper flattened")
        self.assertNotIn(1030, rs.STRIKES[NAME][1020])
        self.assertNotIn(1030, rs.STRIKES[NAME][1025])


if __name__ == "__main__":
    unittest.main()
