"""Static guards for the translucent (additive) projectiles.

They read the sources only, so they do not need a built ROM.
"""
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import build_fight  # noqa: E402

ENGINE = ROOT / "src" / "engine"


def block(text, start, end):
    match = re.search(rf"^{start}:\n(.*?)^{end}:", text, re.S | re.M)
    assert match, f"{start}..{end} not found"
    return match.group(1)


def rgb(raw, index):
    word = raw[index * 2] | (raw[index * 2 + 1] << 8)
    return word & 31, (word >> 5) & 31, (word >> 10) & 31


class ProjectileTranslucencyTests(unittest.TestCase):
    def setUp(self):
        self.fight = (ENGINE / "fight.asm").read_text()

    def test_projectile_cells_use_a_colour_math_palette(self):
        # One palette per spark slot; the PPU skips palettes 0-3.
        for name, palette in (("PROJ_OBJATTR", 4), ("PROJ_OBJATTR2", 6)):
            attr = int(re.search(rf"\.DEFINE {name} \$([0-9A-F]{{2}})",
                                 self.fight).group(1), 16)
            self.assertEqual((attr >> 1) & 7, palette)
            self.assertEqual((attr >> 4) & 3, 3)    # priority unchanged
        self.assertIn("lda #PROJ_OBJATTR.b\nDS_palette_set:", self.fight)

    def test_solid_clips_stay_opaque(self):
        attr = int(re.search(r"\.DEFINE PROJ_SOLIDATTR \$([0-9A-F]{2})",
                             self.fight).group(1), 16)
        self.assertLess((attr >> 1) & 7, 4)     # never colour-mathed
        self.assertEqual((attr >> 4) & 3, 3)
        # one palette choice in DrawSparks, one blend gate per spark slot
        self.assertEqual(self.fight.count("cmp #ProjFxSolidStart.w"), 3)
        solid = build_fight.PROJECTILE_SOLID_CLIPS
        for name in ("lucky", "mai", "choi", "jason", "lucia", "cj"):
            self.assertIn(1, solid[name])
        for name in ("yuki", "rugal", "cj"):
            self.assertIn(2, solid[name])
        for name in ("ryu", "kyo", "iori", "terry", "athena", "king"):
            self.assertNotIn(name, solid)       # energy keeps the blend

    def test_flashing_body_is_never_blended(self):
        # OBJ palette 5 (P1's PalFX) is colour-mathed: the draw and the OAM
        # cache key take the same decision while a shot is alive.
        fast = (ENGINE / "fast_paths.asm").read_text()
        self.assertEqual(self.fight.count("jsl FlashPalFar"), 1)
        self.assertEqual(fast.count("jsl FlashPalFar"), 1)
        self.assertIn("jsr ShotBlendLive",
                      self.fight.split("\nFlashPalFar:\n")[1]
                      .split(".ENDS")[0])

    def test_nothing_overwrites_the_projectile_palettes(self):
        # P1 flash = palette 5 (208), P2 flash = 3 (176): 4 and 6 are only
        # written with the colours of the shot living in their slot.
        chars = block(self.fight, "UpCharPals", "PalUpX")
        self.assertNotIn("CH_PALDIM", chars)
        self.assertIn("lda #(176-16).w", chars)
        self.assertIn("lda #208.w", chars)
        alt = (ENGINE / "alt_pals.asm").read_text()
        self.assertIn("#176.w", alt)
        for cgram in ("#192", "#224"):
            self.assertNotIn(cgram, chars)
            self.assertNotIn(cgram, alt)
        pages = (ENGINE / "fx_pages.asm").read_text()
        upload = pages.split("FXP_upload:")[1].split("FXP_page:")[0]
        self.assertIn("lda #32.b\n+   clc\n    adc #192.b\n"
                      "    sta.l CGADD", upload)

    def test_blend_adds_the_stage_to_sprites_only(self):
        body = block(self.fight, "SFA_proj", "SuperFxPresent")
        writes = dict(re.findall(
            r"lda #\$([0-9A-F]{2})\.b[^\n]*\n\s+sta\.l (\w+)", body))
        writes = {reg: int(value, 16) for value, reg in writes.items()}
        self.assertEqual(writes["CGADSUB"], 0x10)   # add, no half, OBJ only
        self.assertEqual(writes["CGWSEL"], 0x02)    # subscreen, not COLDATA
        self.assertEqual(writes["TS"] & 0x10, 0)    # OBJ never adds to itself
        self.assertEqual(writes["COLDATA"], 0xE0)   # empty subscreen adds 0

    def test_grading_keeps_the_core_and_lowers_the_aura(self):
        white, dark, clear = (31, 31, 31), (14, 5, 1), (0, 0, 0)
        raw = b"".join((r | g << 5 | b << 10).to_bytes(2, "little")
                       for r, g, b in (clear, white, dark))
        out = build_fight.additive_pal(raw)
        self.assertEqual(len(out), len(raw))
        self.assertEqual(rgb(out, 0), clear)
        self.assertEqual(rgb(out, 1), white)
        self.assertLess(rgb(out, 2)[0], dark[0] * 0.7)
        self.assertGreater(rgb(out, 2)[0], 0)


if __name__ == "__main__":
    unittest.main()
