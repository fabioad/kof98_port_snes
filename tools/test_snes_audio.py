#!/usr/bin/env python3
"""Checks of the sample pipeline that need neither a ROM nor an emulator."""
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import build_fight as bf                                      # noqa: E402
import build_sfx_it as sfx                                    # noqa: E402
import snes_audio                                             # noqa: E402
from build_spc_neogeo import encode_brr as encode_filter0     # noqa: E402


def snr(want, got):
    want = np.asarray(want, dtype=float)
    noise = want - got[:len(want)]
    return 10 * np.log10((want ** 2).sum() / max((noise ** 2).sum(), 1e-9))


def tone(freq, rate, seconds=0.5):
    return 20000 * np.sin(2 * np.pi * freq * np.arange(int(rate * seconds)) / rate)


def test_resample():
    for src in (22050, 24000, 44100):
        out = snes_audio.resample(tone(700, src), src, 6000)
        assert np.abs(out - tone(700, 6000)[:len(out)])[80:-80].max() < 20
        alias = snes_audio.resample(tone(5000, src), src, 6000)
        assert np.abs(alias[80:-80]).max() < 20, "aliasing above Nyquist"


def test_brr():
    rng = np.random.default_rng(7)
    clips = [tone(300, 6000), rng.normal(0, 6000, 1000), np.zeros(5),
             np.array([]), np.where(np.arange(800) % 9 < 4, 30000, -30000)]
    encoded = snes_audio.encode_brr_many(clips)
    for pcm, brr in zip(clips, encoded):
        assert len(brr) == max(1, -(-len(pcm) // 16)) * 9
        heads = brr[::9]
        assert not heads[0] >> 2 & 3, "first block must not use history"
        assert heads[-1] & 3 == 1 and not any(h & 3 for h in heads[:-1])
        assert brr == snes_audio.encode_brr(pcm), "batch changed the result"
    pcm = [int(v) for v in clips[0]]
    old = snr(pcm, snes_audio.decode_brr(encode_filter0(pcm, False)))
    new = snr(pcm, snes_audio.decode_brr(encoded[0]))
    assert new > old + 3, (old, new)


def test_voice_rate():
    """6 kHz is only used when it adds at most the sector alignment frees."""
    for ms in range(5, int(bf.VOICE_MAX_SECONDS * 1000) + 1):
        def sectors(rate):
            return -(-(-(-ms * rate // 16000)) * 9 // bf.VOICE_SECTOR)
        rate = bf.voice_rate(ms / 1000)
        assert sectors(rate) <= sectors(bf.VOICE_BASE_RATE) + 1, (ms, rate)
    assert bf.voice_rate(0.3) == bf.VOICE_HQ_RATE


def test_sfx_module():
    data = sfx.OUT.read_bytes()
    count = int.from_bytes(data[0x24:0x26], "little")
    assert count == len(sfx.SOURCES)
    rates, brr = [], []
    for i in range(count):
        at = int.from_bytes(data[0xC1 + i * 4:0xC5 + i * 4], "little")
        samples = int.from_bytes(data[at + 0x30:at + 0x34], "little")
        rates.append(int.from_bytes(data[at + 0x3C:at + 0x40], "little"))
        brr.append(-(-samples // 16) * 9)
    want = [sfx.UI_RATE[row[0]][0] if row[0] in sfx.UI_RATE else row[3]
            for row in sfx.SOURCES]
    assert rates == want, "sfx.it is stale: run tools/build_sfx_it.py"
    assert sfx.check_fight_aram(brr) >= 0
    # The round callouts are streamed by a record with pitch 2 = 4 kHz.
    assert {rates[i] for i in (7, 8, 9, 10, 11, 15)} == {4000}
    rows = sfx.sfx_map(rates).splitlines()
    assert rows[4].split() == [".db", "$12,", "$E8"], rows[4]

    engine = (ROOT / "src/engine/fight.asm").read_text(encoding="utf-8")
    table = engine.split("\nFightFxSrc: .db ")[1].split(";")[0]
    assert tuple(map(int, table.split(","))) == sfx.FIGHT_FX


if __name__ == "__main__":
    for name, test in list(globals().items()):
        if name.startswith("test_"):
            test()
            print("PASS", name)
