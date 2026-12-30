"""VoicePlayFar tells .msu voices from ROM voices by the bank, not the address.

VoicePtrTab entries are {desc.w, tab.w, tab.b, ofs.w, ofs.b}; ofs is all zero
for a ROM voice.  The linker is free to put a voice table at $xx:0000 (it did
with Chizuru's in 4.0.0 and Jason's in 4.0.1), so a zero address word does not
mean "ROM voice": the engine then played garbage, the SPC died and the fight
froze on GO! or on a black screen after the KO.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VOICE_QUEUE = ROOT / "src/engine/voice_queue.asm"
VOICES = ROOT / "build/gen_fight/voices.inc"


class VoiceTablePointerTests(unittest.TestCase):
    def test_rom_voice_check_reads_the_bank(self):
        code = re.sub(r"[ \t]*;.*", "", VOICE_QUEUE.read_text())
        check = re.search(
            r"VPF_got:\s+stx scr4\s+lda\.l VoicePtrTab\+(\d+),x\s+beq VPF_rom",
            code)
        self.assertIsNotNone(check, "VPF_got no longer has the ROM voice check")
        # 16-bit read: +6 = address high byte and bank.
        self.assertEqual(check.group(1), "6")

    def test_rom_voices_have_a_zero_bank(self):
        if not VOICES.exists():
            self.skipTest("run build_fight.py first")
        table = VOICES.read_text().split("VoicePtrTab:\n", 1)[1]
        entries = re.findall(
            r"\.dw (Char\w+), \w+\n\s+\.db :\w+\n"
            r"\s+\.dw (\w+)\n\s+\.db (:?\w+)\n", table)
        self.assertEqual(len(entries), table.count(".dw Char"))
        for char, address, bank in entries:
            self.assertEqual(address == "0", bank == "0", char)


if __name__ == "__main__":
    unittest.main()
