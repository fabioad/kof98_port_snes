"""Corner bounce of the thrown victim (S_VTHROW flight).

``ThrowFlightMove`` clamps the thrown body to ``STAGE_L/R - THROWCORNER`` and
then bounces it back at half speed.  The bounce negates the stored vx, so the
right wall negates a *positive* velocity: a logical ``LSR`` shifted the sign
bit out and produced a huge positive ($7DC0 for a 4.5 px/tick throw), which
``AddXClamped`` slammed into ``STAGE_R``.  The victim (Eiji throwing Geese,
but the path is shared by every throw) finished lying on the screen edge with
half the sprite cut off.  The shift has to preserve the sign.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIGHT = ROOT / "src/engine/fight.asm"

THROW_VX = 1152                 # 4.5 px/tick, LaunchVictim's THROWPUSHV


def bounce_block():
    text = FIGHT.read_text()
    match = re.search(r"TFM_bounce:\n(.*?)\nTFM_done:", text, re.S)
    assert match, "ThrowFlightMove bounce block missing"
    return match.group(1)


def negate_halve(vx, shift):
    """Run the emitted 65816 sequence: negate, then shift A right.

    ``lsr`` is logical (zero fills bit 15); ``sec/ror`` is arithmetic for a
    negative value because the carry holds the sign bit.
    """
    vx &= 0xFFFF
    vx = ((~vx) + 1) & 0xFFFF          # eor #$FFFF / inc a
    if shift == "lsr":
        return vx >> 1
    return ((vx >> 1) | 0x8000) if vx & 0x8000 else vx >> 1


def signed(word):
    return word - 0x10000 if word & 0x8000 else word


class ThrowCornerBounceTests(unittest.TestCase):
    def test_bounce_shift_keeps_the_sign(self):
        body = bounce_block()
        self.assertIn("eor #$FFFF.w", body)
        self.assertNotIn("lsr a", body,
                         "a logical LSR drops the sign of the right-wall "
                         "bounce and shoots the victim to STAGE_R")
        self.assertIn("cmp #$8000.w", body,
                      "the carry has to carry the sign into the shift")
        self.assertIn("ror a", body)

    def test_both_walls_bounce_inward(self):
        body = bounce_block()
        shift = "ror" if "ror a" in body else "lsr"
        # Right wall: the body flies right (+vx) and must come back left.
        right = signed(negate_halve(THROW_VX, shift))
        self.assertLess(right, 0, f"right-wall bounce went right ({right})")
        self.assertGreaterEqual(abs(right), THROW_VX // 2 - 1)
        # Left wall: the body flies left (-vx) and must come back right.
        left = signed(negate_halve(-THROW_VX & 0xFFFF, shift))
        self.assertGreater(left, 0, f"left-wall bounce went left ({left})")
        self.assertGreaterEqual(left, THROW_VX // 2 - 1)


if __name__ == "__main__":
    unittest.main()
