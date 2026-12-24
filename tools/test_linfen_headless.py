#!/usr/bin/env python3
"""Li-Fen (Lin Fen): hidden Chun-Li alternate regression.

Checks the whole feature end-to-end on the real ROM:
  * plain Chun-Li selects id 46;
  * L+R on the Chun-Li cell selects the hidden id 59;
  * the fight loads CharLinfen, and the HUD portrait is Li-Fen's, not
    Chun-Li's (her group-9000 art is different);
  * the Vega story quote renders in all five languages;
  * every Japanese glyph of the quote reaches VRAM, for Li-Fen and Kyo.

Run: python3 tools/test_linfen_headless.py
"""
import ctypes as C
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                 # noqa: E402
import build_fight as bf                              # noqa: E402
from kana_charset import KANA                         # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"

GS = 0x1020
SEL1 = 0x1085
LOCK1 = 0x108E
LOCK2 = 0x108F
CPU2 = 0x1091
MENUITEM = 0xF070
SCUR1 = 0xF052
SCUR2 = 0xF053
A, L, R, START = 8, 10, 11, 3
FP1 = 0x4000
FP2 = 0x4050
FP1_HP = 0x4010
F_CHAR = 44
NEXTFLAG = 0x1084
WINS1, WINS2 = 0x1080, 0x1081
Q_LANG = 0xF07F
HUDMAP = 0x4700
BG3CHR = 0x2000                           # VRAM word address
CHUNLI_ID, LINFEN_ID = 46, 59


def tap(core, button, port=0, hold=(), down=4, settle=8):
    core.buttons[port] = set(hold) | {button}
    core.step(down)
    core.buttons[port] = set(hold)
    core.step(settle)
    core.buttons[port] = set()


def wait(core, pred, label, limit=8000):
    for _ in range(limit):
        if pred():
            return
        core.step()
    raise AssertionError(f"{label}: gs={core.ram[GS]} frame={core.ram[0x1024]}")


def symbol(name):
    for line in (ROOT / "kof98-snes.symfull").read_text().splitlines():
        fields = line.split()
        if len(fields) == 2 and fields[1] == name:
            return int(fields[0], 16)
    raise ValueError(f"missing linked symbol {name}")


def portrait_tables():
    inc = (ROOT / "build/gen_fight/portraits.inc").read_text()

    def table(label):
        seg = inc.split(label + ":\n", 1)[1].split("\n\n", 1)[0]
        return [int(x) for x in re.findall(r"\d+", seg.split(":", 1)[-1])]

    return (table("PortraitOfs"),
            (ROOT / "build/gen_fight/portraits.chr").read_bytes())


def ja_glyphs(name):
    path = ROOT / "build/gen_fight/quote_tables.inc"
    m = re.search(rf"^{name}QjaGlyphs: \.db ([0-9,]+)$",
                  path.read_text(), re.M)
    return [int(x) for x in m.group(1).split(",")][1:]


def decode_row(core, row, glyphs=None):
    raw = bytes(core.ram[HUDMAP + row * 64:HUDMAP + row * 64 + 64])
    ids = [raw[i] | ((raw[i + 1] & 3) << 8) for i in range(0, 64, 2)]
    while ids and ids[0] == 0:
        ids.pop(0)
    while ids and ids[-1] == 0:
        ids.pop()
    if glyphs is not None:
        def ch(i):
            if 1004 <= i < 1024:
                return KANA[glyphs[i - 1004]]
            if 41 <= i <= 53:
                return KANA[glyphs[20 + (i - 41)]]
            return bf.code_char(i) if i < len(bf.ASCII_CHARSET) else "?"
    else:
        def ch(i):
            return bf.code_char(i) if i < len(bf.ASCII_CHARSET) else "?"
    return "".join(ch(i) for i in ids)


def check_ja_vram(core, name, glyphs):
    """The tilemap can be right while the glyph upload was cut short."""
    size = core.lib.retro_get_memory_size(3)
    vram = bytes((C.c_ubyte * size).from_address(
        core.lib.retro_get_memory_data(3)))
    font = (ROOT / "assets/fonts/kana8.chr").read_bytes()
    bad = []
    for slot, kana in enumerate(glyphs):
        tile = (bf.KANA_SLOT_FREE_BASE + slot if slot < bf.KANA_SLOT_FREE
                else bf.KANA_SLOT_LOW_BASE + slot - bf.KANA_SLOT_FREE)
        at = (BG3CHR + tile * 8) * 2
        if vram[at:at + 16] != font[kana * 16:kana * 16 + 16]:
            bad.append(KANA[kana])
    assert not bad, f"{name}: broken Japanese glyphs {''.join(bad)}"


def expected_pairs(name, tag):
    out = []
    for quote in bf.load_quote_db()[tag][name]:
        lines = bf.wrap_quote(bf.normalize_quote(quote))
        out.append(tuple(lines + [""] * (2 - len(lines))))
    return out


def main():
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    try:
        for _ in range(80):
            if core.ram[GS] == 6:
                break
            tap(core, START)
        wait(core, lambda: core.ram[GS] == 6, "menu")
        core.ram[MENUITEM] = 1                    # Versus
        tap(core, START)
        wait(core, lambda: core.ram[GS] == 5, "select")
        core.step(30)
        core.ram[CPU2] = 0
        core.ram[SCUR2] = 3                       # Kyo
        tap(core, A, port=1)
        assert core.ram[LOCK2] == 1, "P2 did not lock"
        base = core.save()

        # Plain A on Chun-Li keeps id 46.
        core.ram[SCUR1] = 45                      # Chun-Li cell
        tap(core, A)
        assert core.ram[SEL1] == CHUNLI_ID and core.ram[LOCK1] == 1
        print(f"plain Chun-Li: id {core.ram[SEL1]} OK")

        # L+R on the same cell selects the hidden id 59.
        core.load(base)
        core.ram[SCUR1] = 45
        tap(core, A, hold=(L, R))
        assert core.ram[SEL1] == LINFEN_ID and core.ram[LOCK1] == 1
        print(f"L+R: id {core.ram[SEL1]} OK")

        wait(core, lambda: core.ram[GS] == 1, "fight", 9000)
        core.step(120)
        desc = core.word(FP1 + F_CHAR)
        assert desc == symbol("CharLinfen") & 0xFFFF
        print("fight descriptor: CharLinfen OK")

        ofs, portraits = portrait_tables()
        size = core.lib.retro_get_memory_size(3)
        vram = (C.c_ubyte * size).from_address(
            core.lib.retro_get_memory_data(3))
        face = (0x4000 + 1 * 16) * 2              # BG2 P1 3x3 face
        got = bytes(vram[face:face + 288])
        assert got == portraits[ofs[LINFEN_ID]:ofs[LINFEN_ID] + 288]
        assert got != portraits[ofs[CHUNLI_ID]:ofs[CHUNLI_ID] + 288]
        print("HUD portrait: Li-Fen art (different from Chun-Li) OK")

        # The match-over screen must show the Vega story quote in every
        # language, including the Japanese first (cached) slot.
        fight_base = core.save()
        glyphs = ja_glyphs("linfen")
        for index, (_fname, tag) in enumerate(bf.QUOTE_LANGS):
            core.load(fight_base)
            core.ram[Q_LANG] = index
            core.ram[WINS1] = 1
            core.ram[FP2] = 0
            core.ram[FP2 + 1] = 0
            wait(core, lambda: core.ram[NEXTFLAG] == 2, "match over")
            core.step(30)
            pair = (decode_row(core, 12, glyphs if tag == "ja" else None),
                    decode_row(core, 14, glyphs if tag == "ja" else None))
            assert pair in expected_pairs("linfen", tag), (tag, pair)
            if tag == "ja":
                check_ja_vram(core, "linfen", glyphs)
            print(f"quote {tag}: {pair!r} OK")

        # The upload starts at any scanline, so try several frames.  Kyo's
        # glyph list also sits across a page from his QuoteTab.
        for name, wins, hp in (("linfen", WINS1, FP2), ("kyo", WINS2, FP1_HP)):
            glyphs = ja_glyphs(name)
            for delay in range(6):
                core.load(fight_base)
                core.step(delay)
                core.ram[Q_LANG] = 4
                core.ram[wins] = 1
                core.ram[hp] = core.ram[hp + 1] = 0
                wait(core, lambda: core.ram[NEXTFLAG] == 2, "match over")
                core.step(30)
                pair = (decode_row(core, 12, glyphs),
                        decode_row(core, 14, glyphs))
                assert pair == expected_pairs(name, "ja")[0], (name, pair)
                check_ja_vram(core, name, glyphs)
            print(f"Japanese glyphs in VRAM: {name} OK")
        print("Li-Fen: all checks passed")
    finally:
        core.close()


if __name__ == "__main__":
    main()
