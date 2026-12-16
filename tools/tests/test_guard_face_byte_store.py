import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FIGHT = os.path.join(ROOT, "src", "engine", "fight.asm")


class GuardFaceByteStoreTests(unittest.TestCase):
    """GuardFaceFar must not clear F_PSPRID_H (offset 175).  F_GDRWFACE sits
    at byte 174, immediately before the sprite-id high byte, so a 16-bit STZ
    or STA there wipes the high byte of every queued sprite id >= 256."""

    def test_guard_face_writes_are_8bit(self):
        src = open(FIGHT).read()
        side = src[src.index("GF_side:"):src.index("VrDmaFar:")]
        for label in ("GF_none:", "GF_flip:"):
            match = re.search(re.escape(label) + r"(.*?)rts", side, re.S)
            self.assertIsNotNone(match, f"{label} block not found")
            body = match.group(1)
            store = body.find("FP+F_GDRWFACE,x")
            self.assertGreater(store, 0, f"{label} missing F_GDRWFACE store")
            sep = body.rfind("sep #$20", 0, store)
            self.assertGreaterEqual(sep, 0,
                                    f"{label} must switch to 8-bit A first")
            rep = body.find("rep #$20", store)
            self.assertGreater(rep, store,
                               f"{label} must restore 16-bit A before rts")


if __name__ == "__main__":
    unittest.main()
