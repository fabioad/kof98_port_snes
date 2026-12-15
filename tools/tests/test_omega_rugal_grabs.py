"""Omega Rugal's running grabs — the movement the source wants.

* Gigantic Press `1070/1085/1090` -> `1071/1086/1091` runs at
  `velset x = 9.2` before the grab.  The port gives it a retuned step-in
  (6 px/tick, 20 ticks) so it closes the gap instead of sniffing at range; the
  MAX is the same chain and was the only strength without it, so it whiffed
  from 80 px while the weak/strong connected at 160.
* Rugal Execution `2300/2400` -> `2301/2401` runs at `velset x = 9` for 17/20
  ticks (~153/180 px) before the capture box opens.  Without the dash the box
  (55..129 px ahead of the body, painted for the post-dash position) grabbed
  from ~140 px with Rugal planted.
* The Gigantic Press keeps `velset x = 7` on its hold states (1074, 1094,
  1096), i.e. it keeps walking with the victim.  The synthetic held timeline
  used to stand still; HOLD_RUN emits the velocity (and its stop) as time rows.

Everything here reads the generator tables, so it runs without a ROM build.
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
# sid -> (vx px/tick, ticks) the source needs before the grab connects
APPROACH = {
    59: (6, 20), 60: (6, 20),      # Gigantic Press weak/strong (retuned 9.2)
    61: (6, 20),                   # MAX: same chain, was missing
    64: (9, 17),                   # Rugal Execution (source 9 px/tick)
    65: (9, 20),                   # RE MAX (source 9 px/tick)
}
GIGANTIC_HOLDS = [(1074, 1075, 1076), (1094, 1095, 1096)]
RUN = (0x80 | 0, 5, 5)
STOP = (0x80 | 20, 5, 0)

_CACHE = {}


def tables():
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
    changed = rs.repair(NAME, cfg, anims, air, moves, headers, states,
                        binds, acts, posadds)
    _CACHE.update(cfg=cfg, air=air, anims=anims, acts=acts, binds=binds,
                  changed=changed, moves=moves)
    return _CACHE


class OmegaRugalApproachTests(unittest.TestCase):
    def test_every_grab_strength_steps_in(self):
        vel = build_fight.POST_CAL_VEL.get(NAME, {})
        for sid, expected in APPROACH.items():
            self.assertEqual(vel.get(sid), expected,
                             f"sid {sid}: step-in missing or retuned")

    def test_max_gigantic_press_matches_the_other_strengths(self):
        """61 reuses the 59/60 clip and chain; it must not be slower."""
        vel = build_fight.POST_CAL_VEL[NAME]
        self.assertEqual(vel[61], vel[59])
        self.assertEqual(vel[61], vel[60])

    def test_re_dash_covers_the_source_distance(self):
        vel = build_fight.POST_CAL_VEL[NAME]
        for sid, ticks in ((64, 17), (65, 20)):
            vx, t = vel[sid]
            self.assertEqual(t, ticks)
            self.assertGreaterEqual(vx * t, 150,
                                    f"sid {sid}: dash shorter than the source")
            self.assertLessEqual(vx, 127, "ActTab op5 arg is a signed byte")


class OmegaRugalHoldRunTests(unittest.TestCase):
    def _synth_states(self):
        """Synthetic hold states created from each Gigantic Press sequence."""
        t = tables()
        found = {}
        for sid, root, phases in t["changed"]:
            if root >= 22000 and tuple(phases) in GIGANTIC_HOLDS:
                found[tuple(phases)] = root
        return found

    def test_hold_carries_the_victim(self):
        t = tables()
        states = self._synth_states()
        for phases in GIGANTIC_HOLDS:
            self.assertIn(phases, states,
                          f"{phases}: synthetic hold not installed")
            state = states[phases]
            rows = {(f, op, arg) for f, op, arg, _c in t["acts"][state]}
            self.assertIn(RUN, rows, f"{state}: hold never starts walking")
            self.assertIn(STOP, rows, f"{state}: hold never stops walking")
            # FlagsTab bit12 (StSpecial must not pin F_VX) comes from here.
            self.assertTrue(any(op == 5 and arg for _f, op, arg, _c
                                in t["acts"][state]))

    def test_run_is_opt_in(self):
        """A hold without HOLD_RUN keeps its velocity rows empty."""
        t = tables()
        for sid, root, phases in t["changed"]:
            if root < 22000 or tuple(phases) in GIGANTIC_HOLDS:
                continue
            runs = [r for r in t["acts"].get(root, ())
                    if r[1] == 5 and r[0] & 0x80]
            self.assertEqual(runs, [], f"state {root} ({phases}) runs unasked")


if __name__ == "__main__":
    unittest.main()
