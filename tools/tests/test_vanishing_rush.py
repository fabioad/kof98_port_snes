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
import copy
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
    # deep copy: build_char mutates the cfg in place and the module-level
    # CHARS entry is shared by every test in the process.
    cfg = copy.deepcopy(build_fight.CHARS[NAME])
    air = build_fight.parse_air(os.path.join(build_fight.ROOT, cfg["air"]))
    anims = dict(cfg["anims"])
    (moves, posadds, _pow, headers, states, binds, acts,
     _rev, _hit, _snds, _hitsnds, _exp, _poses) = build_fight.parse_cns(
        os.path.join(build_fight.ROOT, cfg["cns"]), cfg.get("coord_scale", 1),
        cfg.get("damage_scale", 1), char=NAME,
        char_scale=cfg.get("char_scale", 1))
    # build_char applies POST_CAL_REACTIVATED (and the CMD's own slots) before
    # the specials repair, so those sids already own their extended slots when
    # the grabs and rushes are placed.  104 carries the CMD's cancel-double-
    # tomahawk row (state 244) in the generated table.  Seed them first so the
    # simulation allocates exactly like the real pipeline.
    for sid, state, _anim in build_fight.POST_CAL_REACTIVATED.get(NAME, ()):
        cfg["moves"].setdefault(sid, state)
    cfg["moves"].setdefault(104, 244)
    rs.repair(NAME, cfg, anims, air, moves, headers, states,
              binds, acts, posadds)
    rs.arcade_rush_captures(NAME, cfg, anims, air, moves, headers, states,
                            binds, acts, posadds)
    _CACHE.update(cfg=cfg, air=air, anims=anims, acts=acts, binds=binds,
                  posadds=posadds, headers=headers, states=states,
                  moves=moves)
    return _CACHE


def s8(value):
    return value - 256 if value >= 128 else value


def time_rows(rows):
    """ActTab rows written as time rows (bit7 of the frame byte)."""
    return [(frame & 0x7F, op, arg) for frame, op, arg, _c in rows
            if frame & 0x80]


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


CAPTURES = {
    # sid -> (capture damage, synthetic state, drain total).  The runtime sid
    # is resolved from cfg['moves']: the extended range is shared with the
    # character's other restored timelines, so the generator moves the rush
    # to the next free slot when its preferred one is taken.
    50: (3, 23122, 15),
    51: (4, 23123, 16),
}


def slot_of(cfg, state):
    hits = [sid for sid, st in cfg["moves"].items() if st == state]
    assert len(hits) == 1, f"state {state} mapped to {hits}"
    return hits[0]


class VanishingRushCaptureTests(unittest.TestCase):
    """Contact captures instead of knocking down (source p2stateno 1022/1027)."""

    def test_contact_captures_the_victim(self):
        t = tables()
        for sid, (damage, state, _drain) in CAPTURES.items():
            row = t["cfg"]["hitdef_override"][sid]
            self.assertEqual(row.get("p2state"), 76, f"sid {sid}")
            self.assertEqual(row.get("p1mugen"), state, f"sid {sid}")
            self.assertEqual(row.get("damage"), damage, f"sid {sid}")
            self.assertEqual(row.get("fall"), 0, f"sid {sid}")
            self.assertEqual(t["cfg"]["slice_damage"][sid], damage)
            # active must stay on the authored contact element, not move to 1.
            self.assertEqual(row.get("active"), MOVES[sid][2] + 1)
            # the redirect resolves to the extended-grab slot StVictimHeld
            # keeps alive (103..121)
            slot = slot_of(t["cfg"], state)
            self.assertTrue(103 <= slot <= 121)

    def test_no_collision_with_the_other_extended_slots(self):
        """The rush must not sit on a sid the character already owns.

        Omega Rugal uses 103 (air-dash follow-up), 104 (CMD slot), 105/106
        and 113/114 (grab timelines) and 107..112 (reactivated air moves), so
        the two rush states have to land on free slots (115..121 in the real
        pipeline).
        """
        t = tables()
        occupied = {sid for sid, _state, _anim
                    in build_fight.POST_CAL_REACTIVATED.get(NAME, ())}
        used = set()
        for sid, (_dmg, state, _drain) in CAPTURES.items():
            slot = slot_of(t["cfg"], state)
            self.assertNotIn(slot, occupied,
                             f"rush {state} sits on reactivated sid {slot}")
            self.assertGreaterEqual(slot, 103, f"rush {state}: not extended")
            self.assertNotIn(slot, used, f"rush {state}: slot reuse")
            used.add(slot)

    def test_held_clip_binds_and_drains(self):
        t = tables()
        for sid, (_dmg, state, _drain) in CAPTURES.items():
            rows = t["acts"][state]
            # bound in front of the attacker for the whole clip
            self.assertTrue(t["binds"].get(state), f"sid {sid}: no bind rows")
            self.assertEqual(t["binds"][state][0][2], 28)
            drains = [arg for _f, op, arg in time_rows(rows) if op == 19]
            self.assertEqual(len(drains), 5, f"sid {sid}: {len(drains)} drains")
            self.assertEqual(-sum(s8(a) for a in drains), CAPTURES[sid][2])
            # release into the thrown-victim flight at the end
            releases = [arg for _f, op, arg in time_rows(rows) if op == 4]
            self.assertEqual(releases, [77], f"sid {sid}")
            # clip reuses the source recovery cels, no new art
            clip = t["anims"][slot_of(t["cfg"], state)]
            self.assertEqual(clip, 65322 if sid == 50 else 65323)
            self.assertTrue(t["air"][clip][0])

    def test_capture_plus_drain_keeps_the_source_total(self):
        t = tables()
        for sid, (damage, _state, drain) in CAPTURES.items():
            total = damage + drain
            self.assertEqual(total, rs.STRIKES[NAME][MOVES[sid][0]][1],
                             f"sid {sid}: total damage drifted")


if __name__ == "__main__":
    unittest.main()