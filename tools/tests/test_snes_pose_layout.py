"""FIGHTER SCALE = SNES: .msu layout and engine rules for a pose per frame."""
import os
import random
import re
import struct
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import fighter_scale                                            # noqa: E402


def source(*path):
    with open(os.path.join(ROOT, "src", *path), encoding="utf-8") as f:
        return f.read()


class PoseLayoutTests(unittest.TestCase):
    def test_poses_are_sector_aligned_and_stay_in_a_cache_page(self):
        rng, red, want = random.Random(98), fighter_scale.Reducer(), []
        for i in range(400):
            data = bytes([i & 255]) * (32 * rng.randint(1, 96))
            want.append((red._place(data), data))
        used = set()
        for first, data in want:
            self.assertEqual(first % 512, 0)
            self.assertEqual(first // 8192, (first + len(data) - 1) // 8192)
            self.assertEqual(bytes(red.tiles[first:first + len(data)]), data)
            sectors = set(range(first // 512, (first + len(data) + 511) // 512))
            self.assertFalse(sectors & used)
            used |= sectors
        # The records keep the first tile in 16 bits.
        struct.pack("<H", max(f for f, _ in want) // 32)

    def test_bar_read_ends_before_the_nmi(self):
        src = source("engine", "bar_stage.asm")
        value = lambda n: int(re.search(                # noqa: E731
            rf"\.DEFINE {n}\s+(\d+)", src)[1])
        line, lines = value("BAR_LINE"), value("BAR_FULL")
        table = source("engine", "fight.asm")
        table = table[table.index("LboxHdma:\n"):table.index("Lbox3Hdma:\n")]
        spans = [int(n) for n in re.findall(r"\.db (\d+),\$", table)]
        self.assertGreater(line, sum(spans[:3]), "above the bottom bar")
        # 1324 of a line's 1364 clocks move data, 8 clocks a byte; leave a
        # line for the setup and the way to WaitForVBlank.
        self.assertLess(line + lines * 160 / (1324 / 8) + 1, 225)

    def test_hdma_is_off_during_the_bar_read(self):
        src = source("engine", "bar_stage.asm")
        body = src[src.index("BarStageFar:\n"):src.index("SprTailFar:\n")]
        self.assertLess(body.index("sta.l HDMAEN"),
                        body.index("jsl MsuStageDmaFar"))


if __name__ == "__main__":
    unittest.main()
