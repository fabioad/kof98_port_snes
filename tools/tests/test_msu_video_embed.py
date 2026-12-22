"""Verify the animated opening is embedded in the game's kof98-snes.msu."""
import hashlib
import json
import re
import struct
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MSU = ROOT / "kof98-snes.msu"
MSU_BUILD = ROOT / "build/gen_fight/kof98-snes.msu"
VIDEO = ROOT / "assets/video/opening_n64/opening.opn"
BASES = ROOT / "build/gen_fight/msu1_bases.inc"
MANIFEST = ROOT / "assets/video/opening_n64/manifest.json"
ALIGN = 32768
MAGIC = b"KOFOPN1\0"


class MsuVideoEmbedTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not MSU.exists() or not VIDEO.exists():
            raise unittest.SkipTest("build the ROM/MSU first")
        cls.msu = MSU.read_bytes()
        cls.video = VIDEO.read_bytes()

    def test_header_keeps_the_rom_layout_crc(self):
        self.assertEqual(self.msu[:8], b"KOF98MSU")
        crc = self.msu[8] | self.msu[9] << 8
        text = BASES.read_text()
        match = re.search(r"MSU_LAYOUT\s*=\s*\$([0-9A-Fa-f]+)", text)
        self.assertIsNotNone(match)
        self.assertEqual(int(match.group(1), 16), crc)

    def test_video_payload_is_the_same_msu_file(self):
        off = int.from_bytes(self.msu[10:14], "little")
        length = int.from_bytes(self.msu[14:18], "little")
        self.assertEqual(off % ALIGN, 0)
        self.assertGreater(off, 0)
        self.assertEqual(self.msu[off:off + 8], MAGIC)
        self.assertEqual(length, len(self.video))
        self.assertEqual(hashlib.sha256(self.msu[off:off + length]).hexdigest(),
                         hashlib.sha256(self.video).hexdigest())
        # The select logo follows it, on the next 32 KiB boundary.
        logo = int.from_bytes(self.msu[18:22], "little")
        self.assertEqual(logo, -(-(off + length) // ALIGN) * ALIGN)
        self.assertFalse(any(self.msu[off + length:logo]))

    def test_engine_constants(self):
        off = int.from_bytes(self.msu[10:14], "little")
        length = int.from_bytes(self.msu[14:18], "little")
        packets, chunks, data = struct.unpack_from("<III", self.msu, off + 8)
        text = BASES.read_text()
        values = dict(re.findall(r"^MSU_VIDEO_(\w+)\s*=\s*(.+)$", text,
                                 re.MULTILINE))
        self.assertEqual(int(values["OFFSET"].replace("$", ""), 16), off)
        self.assertEqual(int(values["SIZE"]), length)
        self.assertEqual(int(values["FRAMES"]), packets)
        self.assertEqual(int(values["CHUNKS"]), chunks)
        base = (int(values["BASE_HI"].replace("$", ""), 16) << 16
                | int(values["BASE_LO"].replace("$", ""), 16))
        self.assertEqual(base, off + data)
        # Seeks land on whole chunks, inside the MSU's 512-byte sectors.
        self.assertEqual(base % 2048, 0)
        self.assertEqual(length, data + chunks * 2048)

    def test_packets(self):
        packets, chunks, data = struct.unpack_from("<III", self.video, 8)
        pos, count, ring = data, 0, 16384
        while True:
            length = struct.unpack_from("<H", self.video, pos)[0]
            if length == 0:
                break
            if length == 0xFFFF:
                pos += ring - (pos - data) % ring
                continue
            self.assertLessEqual((pos - data) % ring + length, ring,
                                 "a packet crosses the end of the ring")
            pos, count = pos + length, count + 1
        self.assertEqual(count, packets)
        self.assertLess(pos, data + chunks * 2048)

    def test_manifest_points_at_the_same_file(self):
        manifest = json.loads(MANIFEST.read_text())
        msu = manifest["msu"]
        self.assertEqual(msu["file"], "kof98-snes.msu")
        self.assertTrue(msu["embedded"])
        self.assertEqual(msu["offset"], int.from_bytes(self.msu[10:14], "little"))
        self.assertEqual(msu["sha256"],
                         hashlib.sha256(self.video).hexdigest())

    def test_build_copy_matches_the_runtime_copy(self):
        if not MSU_BUILD.exists():
            self.skipTest("no build/gen_fight copy")
        self.assertEqual(MSU_BUILD.read_bytes(), self.msu)


if __name__ == "__main__":
    unittest.main()
