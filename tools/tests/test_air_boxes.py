#!/usr/bin/env python3
"""Generated AIR collision sets must keep every MUGEN rectangle.

MUGEN registers a hit when ANY Clsn1 rectangle overlaps ANY Clsn2 rectangle
(Elecbyte's AIR/HitDef docs).  The port used to union each animation
element's boxes into one rectangle stored in signed bytes, which added
phantom reach between Billy's staff segments and clipped boxes larger than
127 px.  These checks run against the generated data:

    python3 tools/build_fight.py
    python3 -m unittest tools.tests.test_air_boxes
"""
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

FRAME = re.compile(
    r"\.dw\s+(\w+)\s*\n\s*"
    r"\.db\s+(\d+),(-?\d+),(-?\d+),(\d+),(\d+),(\d+)")
BOXLINE = re.compile(
    r"\.dw\s+\$([0-9A-F]{4}),\$([0-9A-F]{4}),"
    r"\$([0-9A-F]{4}),\$([0-9A-F]{4})")


def _generated(character):
    path = ROOT / "build" / "gen_fight" / f"{character}_spr.inc"
    if not path.exists():
        raise unittest.SkipTest("run python3 tools/build_fight.py first")
    return path.read_text()


def _body(text, label):
    match = re.search(rf"^{re.escape(label)}:\s*$", text, re.M)
    if not match:
        raise AssertionError(f"label {label} missing from generated data")
    tail = text[match.end():]
    return re.split(r"^\w[^ \n]*:", tail, maxsplit=1, flags=re.M)[0]


def _anim_row(text, character, sid):
    rows = re.findall(r"\.dw\s+(\w+)", _body(text, f"{character}AnimTab"))
    return rows[sid]


def _frames(text, label):
    return FRAME.findall(_body(text, label))


def _signed(value):
    return value - 0x10000 if value & 0x8000 else value


def _hex(v):
    return int(v.strip().lstrip("$"), 16)


def _boxes(text, character, box_id):
    """Decode the variable-length record: count, then flag + 4 coordinates.

    A compact box stores four signed bytes (flag 0); a wide box sets the flag
    to 1 and stores four signed 16-bit words.  Both keep the authored
    rectangle exactly.
    """
    body = _body(text, f"{character}Box{box_id}")
    lines = [line.strip() for line in body.splitlines() if line.strip()]
    count = int(re.match(r"\.db\s+(\d+)", lines[0]).group(1))
    boxes = []
    i = 1
    while i < len(lines):
        match = re.match(r"\.db\s+(\d+)\s*(?:,(.*))?$", lines[i])
        flag = int(match.group(1))
        if flag == 0:
            vals = [_hex(v) for v in match.group(2).split(",")]
            boxes.append(tuple(_signed(v) for v in vals))
            i += 1
        else:
            vals = [_hex(v) for v in re.match(
                r"\.dw\s+(.*)", lines[i + 1]).group(1).split(",")]
            boxes.append(tuple(_signed(v) for v in vals))
            i += 2
    if len(boxes) != count:
        raise AssertionError(
            f"{character}Box{box_id}: count {count}, {len(boxes)} boxes")
    return boxes


class AirBoxTests(unittest.TestCase):
    def test_billy_staff_keeps_every_box(self):
        """The 1790 staff chain used to collapse into one huge diagonal."""
        text = _generated("billy")
        label = _anim_row(text, "billy", 57)
        frames = _frames(text, label)
        self.assertGreater(len(frames), 8, "billy 1790 lost its frames")
        atk_id = int(frames[8][5])
        self.assertTrue(atk_id, "frame 8 has no attack box")
        boxes = _boxes(text, "billy", atk_id)
        self.assertGreater(len(boxes), 1,
                           "the staff frame was unioned into one box")

    def test_wide_boxes_are_not_clipped_to_a_signed_byte(self):
        """The staff reaches below -128 px; the old record clamp cut it."""
        text = _generated("billy")
        label = _anim_row(text, "billy", 57)
        seen = False
        for frame in _frames(text, label):
            atk_id = int(frame[5])
            hurt_id = int(frame[6])
            for box_id in (atk_id, hurt_id):
                if not box_id:
                    continue
                for box in _boxes(text, "billy", box_id):
                    if min(box[1], box[3]) < -128 or max(box[0], box[2]) > 127:
                        seen = True
        self.assertTrue(seen, "no box beyond the old signed-byte range")

    def test_hit_test_walks_every_pair(self):
        text = (ROOT / "src/engine/fight.asm").read_text()
        far = (ROOT / "src/engine/hit_box_far.asm").read_text()
        for needle in ("jsl HitBoxTest",):
            self.assertIn(needle, text)
        for needle in ("HBT_ai:", "HBT_hi:", "jsl MakeBox", "jsl BoxUnion",
                       "BoxUnion:", "BoxDecode:", "BoxCoord:"):
            self.assertIn(needle, far)
        # The cheap reject must compare both unions in screen space (after
        # facing mirror + pixel X + ground Y); axis-relative unions of two
        # fighters never line up and made every close hit and grab whiff.
        hbt = far[far.index("HitBoxTest:"):]
        self.assertEqual(hbt.count("jsr UnionScreen"), 2)
        self.assertIn("jsr UnionWidenAtk", hbt)
        self.assertLess(hbt.index("jsr UnionScreen"), hbt.index("HBT_uc1:"))


if __name__ == "__main__":
    unittest.main()
