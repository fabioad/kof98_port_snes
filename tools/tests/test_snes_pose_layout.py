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

    def test_arcade_metasprites_survive_the_compact_record(self):
        rng = random.Random(98)
        seq = lambda n: fighter_scale.small_tiles(n)    # noqa: E731
        for _ in range(300):
            nb, ns = rng.randint(0, 24), rng.randint(0, 20)
            spots = [(x, y) for x in range(12) for y in range(10)]
            rng.shuffle(spots)
            x0, y0 = rng.randint(-100, -60), rng.randint(-120, -90)
            cells = [(x0 + x * 16, y0 + y * 16, fighter_scale.big_tile(j))
                     for j, (x, y) in enumerate(spots[:nb])]
            cells += [(x0 + x * 16 + 8, y0 + y * 16, t | 0x8000)
                      for (x, y), t in zip(spots[nb:nb + ns], seq(nb))]
            meta = struct.pack("<BHHbbBB", len(cells), rng.randint(0, 65535),
                               96 * 32, 0, 0, 0, 0)
            meta += b"".join(struct.pack("<bbH", (x + 128) % 256 - 128,
                                         (y + 128) % 256 - 128, t)
                             for x, y, t in cells if x < 128)
            meta = bytes([sum(x < 128 for x, _y, _t in cells)]) + meta[1:]
            rec = fighter_scale.pack(meta)
            if rec[0] & 0x80:           # cells left out: whole metasprite
                self.assertEqual(rec[1:], meta)
                continue
            back = fighter_scale.expand(rec)
            pick = lambda m: sorted(m[i:i + 4]          # noqa: E731
                                    for i in range(9, len(m), 4))
            self.assertEqual((back[:5], pick(back)), (meta[:5], pick(meta)))

    def test_shared_tiles_go_whole(self):
        meta = struct.pack("<BHH4x", 2, 7, 64)
        meta += struct.pack("<bbH", 0, 0, 0x8000) * 2
        self.assertEqual(fighter_scale.pack(meta), b"\x80" + meta)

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
