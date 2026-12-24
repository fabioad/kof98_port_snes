#!/usr/bin/env python3
"""Build sfx.it: a minimal Impulse Tracker module carrying the fight SFX
samples, for the SNESMOD soundbank.

Only the samples matter -- the module has no instruments/patterns and is
never played; smconv exports each sample as a soundbank "source" that the
SNESMOD driver plays through spcEffect().  SNESMOD caps loaded effects at
16, so near-duplicate runtime ids share one source.

Also emits spc_sfxmap.inc mapping each runtime SFX_* id (same numbering as
build_audio.py) to the slot, pitch and volume bytes spcEffect expects.
"""

from pathlib import Path
import json
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_spc_neogeo import (  # noqa: E402
    load_mugen_snd,
    load_wav_mono_bytes,
)
import snes_audio  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "audio" / "esaka" / "sfx.it"
INC = ROOT / "build" / "gen_audio" / "spc_sfxmap.inc"
MUSIC = ROOT / "assets" / "audio" / "guitarra" / "manifest.json"
SAMPLE_RATE = 4000                  # driver pitch 1; pitch 2 = 8 kHz
HQ_RATE = 8000
ARAM_BYTES = 0xED00 - 0x1A00        # MODULE .. spcAllocateSoundRegion(18)
# Menu clips take a loudness boost (UI_GAIN).  name -> (rate Hz, max seconds)
# Fight modules keep the small 4 kHz copies (ARAM is tight there); the frontend
# modules have free ARAM and use the 8 kHz ones at sources 16-18 (UiSrc in
# fight.asm, pitch set by FxDrainFar).
UI_RATE = {
    "ui_select": (4000, 0.368),
    "menu_move": (4000, 0.18),
    "menu_back": (4000, 0.24),
    "hq_select": (HQ_RATE, 0.60),
    "hq_move":   (HQ_RATE, None),
    "hq_back":   (HQ_RATE, 0.32),
}
UI_GAIN = 2.2        # soft-limiter drive: louder body, peak stays < full scale

KYO = "assets/characters/Kyo-KOF98/Kyo.snd"
IORI = "assets/characters/Iori-KOF98/Iori.snd"

UI = "assets/ui"
WINNER_VOICE = "assets/audio/announcer/common_00052.wav"
SELECT_VOICE = "assets/audio/announcer/common_00062.wav"
MOVE_SOUND = "assets/audio/announcer/common_00112.wav"
BACK_SOUND = "assets/audio/announcer/common_00114.wav"
SELECT_SOUND = "assets/audio/announcer/common_00113.wav"
FIGHT_VOICES = (
    "assets/audio/announcer/common_00063.wav",   # READY
    "assets/audio/announcer/common_00073.wav",   # GO
)

# 16 soundbank sources (source index = position). SNESMOD has a fixed
# 16-entry EffectDirectory, so near-duplicate combat effects share sources;
# unused later-round slots carry menu navigation and back sounds.
SNDX = "assets/kof98data/Lifebar/snd_extract"
# (name, file(s), SND key, rate Hz, max seconds)
# Swings and impacts carry up to 45% of their energy above 2 kHz, so they run
# at 8 kHz.  The announcers are long and stay at 4 kHz: ARAM (fight set) and
# the soundbank's last ROM bank ("round n" set) have no room for more.
SOURCES = [
    # Iori's short claw cut (sample 4,0) is the sharp "cortante" used by his
    # normals, specials and supers; Leona reuses the same source.
    ("slash",     IORI,   (4, 0), HQ_RATE, 0.110),   # 0: attack cut, not a voice
    ("hit_light", KYO,    (1, 0), HQ_RATE, 0.192),   # 1: light HitDef impact
    ("hit_heavy", KYO,    (1, 3), HQ_RATE, 0.360),   # 2: strong HitDef impact
    ("winner_voice", WINNER_VOICE, None, SAMPLE_RATE, None),  # 3: winner screen
    ("ui_select", SELECT_SOUND, None, None, None),   # 4: menu confirm (UI_RATE)
    ("fight",     FIGHT_VOICES, None, SAMPLE_RATE, 1.800),    # 5: paired GO call
    ("ko",        f"{SNDX}/2_1.wav", None, SAMPLE_RATE, 0.750),  # 6
] + [
    # 7-11: round voices 1-5, long enough for the whole number to be heard
    (f"round{i}", f"{SNDX}/1_{i}.wav", None, SAMPLE_RATE, seconds)
    for i, seconds in enumerate((0.82, 0.84, 0.95, 0.99, 1.02), 1)
] + [
    ("menu_back", BACK_SOUND, None, None, None),     # 12 (UI_RATE)
    ("menu_move", MOVE_SOUND, None, None, None),     # 13 (UI_RATE)
    ("select_start_voice", SELECT_VOICE, None, SAMPLE_RATE, None),  # 14
    ("round9", f"{SNDX}/1_9.wav", None, SAMPLE_RATE, 0.65),   # 15: FINAL ROUND
    ("hq_select", SELECT_SOUND, None, None, None),   # 16: frontend confirm
    ("hq_move",   MOVE_SOUND,   None, None, None),   # 17: frontend cursor
    ("hq_back",   BACK_SOUND,   None, None, None),   # 18: frontend back
]

# Effect slot -> source loaded by a fight module (FightFxSrc in fight.asm).
FIGHT_FX = (0, 1, 2, 5, 6, 4, 13, 12)

# runtime SFX_* id -> (effect slot, IT volume nibble)
MAP = [
    (0,  11),  # SFX_SWISH_LP
    (0,  11),  # SFX_SWISH_SP
    (0,  11),  # SFX_SWISH_LK
    (0,  11),  # SFX_SWISH_SK
    (1,  14),  # SFX_HIT_LIGHT
    (2,  13),  # SFX_HIT_MED
    (2,  14),  # SFX_HIT_STRONG
    (2,  12),  # SFX_GUARD   -> strong impact
    (2,  11),  # SFX_LAND    -> strong impact
    (7,  15),  # SFX_ROUND1  -> round voice 1
    (3,  15),  # SFX_FIGHT   -> fight-module slot 3 = source 5 (see FightFxSrc)
    (4,  15),  # SFX_KO      -> fight-module slot 4 = source 6
    (0,  11),  # SFX_YELL   -> attack swing; no character voice yet
    (0,  11),  # SFX_VOICE  -> attack swing; no character voice yet
    (0,  12),  # SFX_GRAB   -> swish
    (2,  14),  # SFX_THROW
    (0,  12),  # SFX_DASH   -> swish
    (3,  14),  # SFX_WIN    -> winner-screen announcer
    (2,  14),  # SFX_HIT_HEAVY
    (2,  15),  # SFX_HIT_MAX
    (2,  13),  # SFX_WALL   -> strong impact
    (4,  15),  # SFX_SELECT -> ui beep
    (7,  15),  # SFX_MOVE   -> cursor/navigation sound in effect slot 7
    (8,  15),  # SFX_BACK   -> back/MSU unavailable sound in effect slot 8
]


def load_ui_pcm(wav_rel: str, rate: int, max_s: float | None):
    """Menu clip as 16-bit PCM, driven into a soft limiter."""
    import numpy as np
    pcm, src = load_wav_mono_bytes((ROOT / wav_rel).read_bytes())
    x = snes_audio.trim(snes_audio.resample(pcm, src, rate))
    limit = None if max_s is None else int(max_s * rate)
    x = snes_audio.gauss_emphasis(snes_audio.cut(x, limit, rate // 50))
    x = np.tanh(UI_GAIN * x / float(np.max(np.abs(x)))) / np.tanh(UI_GAIN)
    return x * snes_audio.PEAK


def load_pcm(files, key: tuple[int, int] | None, rate: int,
             seconds: float | None, cache: dict):
    """One effect or announcer clip as 16-bit PCM at `rate`."""
    import numpy as np
    if key is not None:
        if files not in cache:
            cache[files] = load_mugen_snd(ROOT / files)
        raw = cache[files].get(key)
        if raw is None:
            raise SystemExit(f"{files}: missing SND sample {key}")
        clips = [raw]
    else:
        # The two announcer phrases are joined into one sample so the
        # fight-start event plays them back-to-back without stalling the game.
        names = files if isinstance(files, tuple) else (files,)
        clips = [(ROOT / name).read_bytes() for name in names]
    parts, top = [], 0
    for raw in clips:
        pcm, src = load_wav_mono_bytes(raw)
        pcm = snes_audio.resample(snes_audio.trim(pcm), src, rate)
        top = max(top, float(np.max(np.abs(pcm))))
        parts.append(pcm)
    limit = None if seconds is None else int(seconds * rate)
    x = snes_audio.cut(np.concatenate(parts), limit, rate // 25)
    # Impacts keep the balance of the source bank; the announcers were
    # recorded well below it and take the whole range.
    peak = min(top, snes_audio.PEAK) if key is not None else snes_audio.PEAK
    loudness = snes_audio.rms(x) * peak / top
    return snes_audio.level(snes_audio.gauss_emphasis(x), loudness, peak)


def check_fight_aram(sizes: list[int]) -> int:
    """The largest stage song and the fight effects must fit below the
    voice stream buffer, or the voices overwrite the last effect."""
    songs = json.loads(MUSIC.read_text())["modules"]
    song = max(row["aramBytes"] for row in songs
               if row["file"].startswith("stg"))
    effects = sum((sizes[i] + 1) // 2 * 2 for i in FIGHT_FX)
    free = ARAM_BYTES - song - effects
    if free < 0:
        raise SystemExit(f"fight effects overflow the SPC RAM by {-free} bytes "
                         f"({song} song + {effects} effects > {ARAM_BYTES})")
    return free


def write_it(samples: list[bytes], rates: list[int] | None = None) -> bytes:
    n = len(samples)
    hdr = bytearray(0xC0)
    hdr[0:4] = b"IMPM"
    hdr[4:30] = b"kof98 sfx".ljust(26, b"\0")
    struct.pack_into("<HHHH", hdr, 0x20, 1, 0, n, 0)  # ord, ins, smp, pat
    struct.pack_into("<HH", hdr, 0x28, 0x0214, 0x0214)
    struct.pack_into("<HH", hdr, 0x2C, 0x09, 0)  # stereo + instruments
    hdr[0x30:0x36] = bytes((128, 48, 6, 125, 128, 0))
    hdr[0x40:0x48] = bytes((32, 8, 56, 8, 56, 8, 56, 8))  # default ch pan
    hdr[0x80:0xC0] = bytes([64] * 64)
    body = bytearray(hdr)
    body += b"\xff"  # order list: end marker
    smpptr = 0xC0 + 1 + n * 4  # orders + sample para table
    # sample data area follows the headers
    hdr_area = smpptr + n * 80
    cursor = hdr_area
    ptrs = []
    for i, pcm in enumerate(samples):
        ptrs.append(smpptr + i * 80)
    for p in ptrs:
        body += struct.pack("<I", p)
    for i, pcm in enumerate(samples):
        sh = bytearray(80)
        sh[0:4] = b"IMPS"
        sh[4:16] = f"sfx{i:02d}".encode().ljust(12, b"\0")
        sh[0x11] = 64            # global volume
        sh[0x12] = 0x01          # sample present
        sh[0x13] = 64            # default volume
        sh[0x14:0x2E] = f"sfx{i:02d}".encode().ljust(26, b"\0")
        sh[0x2E] = 1             # signed 8-bit
        struct.pack_into("<III", sh, 0x30, len(pcm), 0, 0)
        struct.pack_into("<III", sh, 0x3C, (rates[i] if rates else SAMPLE_RATE), 0, 0)
        struct.pack_into("<I", sh, 0x48, cursor)
        cursor += len(pcm)
        body += sh
    for pcm in samples:
        body += pcm
    return bytes(body)


def sfx_map(rates: list[int]) -> str:
    """IkSfxMap: the two bytes SfxPlay hands to spcEffect unchanged."""
    rows = []
    for slot, volume in MAP:
        rate = rates[FIGHT_FX[slot]] if slot < len(FIGHT_FX) else SAMPLE_RATE
        rows.append(f"    .db ${slot << 4 | rate // SAMPLE_RATE:02X}, "
                    f"${volume << 4 | 8:02X}\n")
    return "".join(rows)


def main() -> None:
    import numpy as np
    cache: dict[str, dict] = {}
    pcms, rates = [], []
    for name, files, key, rate, seconds in SOURCES:
        if name in UI_RATE:
            rate, seconds = UI_RATE[name]
            pcm = load_ui_pcm(files, rate, seconds)
        else:
            pcm = load_pcm(files, key, rate, seconds, cache)
        pcms.append(np.clip(np.rint(pcm / 256), -127, 127)
                    .astype(np.int8).tobytes())
        rates.append(rate)
    # smconv packs 16 samples into 9 bytes and adds no lead-in block.
    brr = [(len(p) + 15) // 16 * 9 for p in pcms]
    free = check_fight_aram(brr)
    OUT.write_bytes(write_it(pcms, rates))
    INC.parent.mkdir(parents=True, exist_ok=True)
    INC.write_text(
        "; generated by build_sfx_it.py -- runtime sfx id ->\n"
        "; effect slot*16 + pitch (1 = 4 kHz, 2 = 8 kHz), volume*16 + pan\n"
        "IkSfxMap:\n"
        + sfx_map(rates)
        + f".DEFINE SFX_SELECT {len(MAP) - 3}\n"   # ui_* MAP rows carry the
        + f".DEFINE SFX_MOVE {len(MAP) - 2}\n"     #   menu/select-screen ids
        + f".DEFINE SFX_BACK {len(MAP) - 1}\n"
    )
    print(f"sfx.it: {OUT.stat().st_size} bytes, {len(pcms)} sources, "
          f"{sum(brr)} BRR bytes; {free} ARAM bytes free with the largest "
          f"stage song")
    for i, (row, rate, size) in enumerate(zip(SOURCES, rates, brr)):
        print(f"  src {i:2d} {row[0]:18s} {rate} Hz {size:5d} B")


if __name__ == "__main__":
    main()
