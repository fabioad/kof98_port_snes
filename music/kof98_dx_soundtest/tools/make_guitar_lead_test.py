#!/usr/bin/env python3
"""Sound test ROM: the most varied line of every port song on a guitar.

Each of the port's 20 songs is in the ROM twice:

  ATUAL     the module the game ships, byte for byte;
  GUITARRA  the same conversion (notes, rows, drums, pan, cut), except that
            the most varied melodic line plays a sampled distortion guitar.

Which line: after the converter dropped doubled channels, every pitched
channel of the MIDI is scored by how varied it is -- the entropy of its
pitches plus the entropy of its intervals (top note of each chord).  Bass and
low accompaniment only count when a song has no varied line above C4.  Songs
that pass the melody from channel to channel (Soul Town) also get the next
varied channels that hardly ever sound together with the ones already chosen.

The guitar is one note of FluidR3_GM's Distortion Guitar (Frank Wen, MIT
licence): the real pick attack plus a 32-cycle loop, 2,160 bytes of BRR.  The
bank's own 'guitar' is a single 64-sample cycle, which has no attack.

Nothing in the game is touched: assets/audio/* is only read.

    python3 music/kof98_dx_soundtest/tools/make_guitar_lead_test.py

Output: kof98-guitarra-soundtest.sfc in the repository root, MP3 A/B pairs in
build/guitarra_previews/ and guitar_lead_report.json next to this tree.
"""
from __future__ import annotations

import argparse
import collections
import json
import math
import os
import shutil
import struct
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
from scipy.interpolate import CubicSpline
from scipy.signal import butter, filtfilt, firwin, sosfiltfilt

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
ST = HERE / "soundtest_guitarra"
BANK = ST / "bank"
IT = ST / "it"
SPC = ST / "spc"
PREVIEWS = ROOT / "build/guitarra_previews"
OUT = ROOT / "kof98-guitarra-soundtest.sfc"
REPORT = HERE / "guitar_lead_report.json"
SF2 = Path(os.environ.get("GUITAR_SF2", "/usr/share/sounds/sf2/FluidR3_GM.sf2"))

sys.path.insert(0, str(HERE / "tools"))
import build_jukebox as J                                        # noqa: E402

SDK = J.find_sdk()
os.environ["PVSNESLIB_HOME"] = str(SDK)       # build_hq reads it on import
for p in ("tools", "music/ffg_energy", "music/ffg_hq/tools"):
    sys.path.insert(0, str(ROOT / p))
import build_cj_music as CJ                                      # noqa: E402
import build_hq                                                  # noqa: E402
import build_jl_music as JL                                      # noqa: E402
import mid2it_ffg as M                                           # noqa: E402
from it_pattern_limit import decode_pattern, fit_snesmod, layout  # noqa: E402

# ---- the guitar sample -----------------------------------------------------
SF2_SAMPLE = "Distortion E25"      # A4, the middle of the leads' range
GUITAR_ID = 40                     # free id in dx_bank
CYCLE = 40                         # samples per cycle: 20 harmonics
LOOP_CYCLES = 32
ATTACK = 2560                      # samples before the loop (~0.15 s at A4)
CABINET_HZ = 2600                  # at A4, two passes of one pole
PEAK = 28000
DRIVE = 2.2                        # soft clip: a denser, louder wave
# sustains at 61/64 and releases in 9 ticks; see mid2it_ffg.ENVELOPES
ENVELOPE = ([(0, 64), (3, 61), (12, 0)], 1)


def sf2_sample(path: Path, name: str):
    d = path.read_bytes()
    chunks = {}

    def walk(b, e):
        while b + 8 <= e:
            n = struct.unpack_from("<I", d, b + 4)[0]
            yield d[b:b + 4], b + 8, n
            b += 8 + n + (n & 1)
    for cid, o, n in walk(12, len(d)):
        if cid == b"LIST":
            for sub, p, m in walk(o + 4, o + n):
                chunks[sub] = (p, m)
    p, m = chunks[b"shdr"]
    for i in range(m // 46):
        s = struct.unpack_from("<20sIIIIIBbHH", d, p + 46 * i)
        if s[0].split(b"\0")[0].decode("latin1") == name:
            x = np.frombuffer(d, "<i2", s[2] - s[1], chunks[b"smpl"][0] + 2 * s[1])
            return x.astype(float), s[5]
    raise SystemExit(f"{path}: no sample {name!r}")


def find_period(x, guess, span):
    """period in samples, refined on the lag of `span` cycles"""
    x = x - x.mean()

    def corr(lag):
        a, b = x[:-lag], x[lag:]
        return float(a @ b / math.sqrt((a @ a) * (b @ b)))
    lo = min(range(int(guess * .94), int(guess * 1.06) + 1), key=lambda k: -corr(k))
    period = float(lo)
    for n in (4, 12, span):
        c = range(int(round(period * n)) - 6, int(round(period * n)) + 7)
        period = max(c, key=corr) / n
    return period


def make_guitar():
    """-> 16-bit cycle-exact guitar: ATTACK samples + LOOP_CYCLES cycles"""
    x, sr = sf2_sample(SF2, SF2_SAMPLE)
    x -= x.mean()
    x = x[int(np.argmax(np.abs(x) > 0.08 * np.abs(x).max())):]
    period = find_period(x[int(.10 * sr):int(.45 * sr)], sr / 440, LOOP_CYCLES)
    # band-limit to the new Nyquist, then resample to CYCLE samples per cycle
    x = x[:sr]
    x = filtfilt(firwin(255, 0.92 * CYCLE / period), [1.0], x)
    loop = LOOP_CYCLES * CYCLE
    n = ATTACK + loop
    y = CubicSpline(np.arange(len(x)), x)(np.arange(n) * period / CYCLE)
    # even out the slow level changes, so the loop does not pump
    win = np.hanning(8 * CYCLE + 1)
    level = np.sqrt(np.convolve(np.pad(y ** 2, 4 * CYCLE, mode="reflect"),
                                win / win.sum(), "valid"))
    y *= np.median(level[ATTACK:]) / np.maximum(level, 0.25 * level.max())
    y = np.tanh(DRIVE * y / np.abs(y).max())
    # speaker cabinet: amps roll off early, and one sample serves every pitch
    y = sosfiltfilt(butter(1, CABINET_HZ, fs=440 * CYCLE, output="sos"), y)
    # crossfade the end of the loop into what precedes its start
    fade = loop // 2
    t = np.linspace(0, 1, fade, endpoint=False)
    y[n - fade:] = (y[n - fade:] * np.sqrt(1 - t)
                    + y[ATTACK - fade:ATTACK] * np.sqrt(t))
    y -= y[ATTACK:].mean()
    y *= PEAK / np.abs(y).max()
    return np.rint(y).astype("<i2"), period, sr


def make_bank():
    shutil.copytree(HERE / "dx_bank", BANK)
    pcm, period, sr = make_guitar()
    with wave.open(str(BANK / "base" / f"s{GUITAR_ID}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(int(round(440 * CYCLE)))
        w.writeframes(pcm.tobytes())
    meta = json.loads((BANK / "samples.json").read_text())
    meta["base"]["samples"][str(GUITAR_ID)] = {
        "loops": True, "loop_sample": ATTACK, "length": len(pcm),
        "cycles": LOOP_CYCLES, "peak": int(np.abs(pcm).max())}
    (BANK / "samples.json").write_text(json.dumps(meta, indent=1) + "\n")
    print(f"guitar: {SF2_SAMPLE}, {sr / period:.1f} Hz, {len(pcm)} samples "
          f"({len(pcm) // 16 * 9} B BRR), loop RMS "
          f"{rms(pcm[ATTACK:]) / PEAK:.2f} of the peak")


# ---- the most varied line --------------------------------------------------
SOLO = 200                          # program number outside GM: family 'solo'
MIN_VARIETY = 2.4                   # bits of pitch entropy of a varied line
MIN_MOVEMENT = 1.5                  # bits of interval entropy: not a repeated riff
MIN_COVER = 0.05                    # share of the song's beats
MELODY_FLOOR = 60                   # median note of a lead (C4)
MAX_OVERLAP = 0.20                  # shared beats of alternating leads


def entropy(values):
    c = collections.Counter(values)
    n = sum(c.values())
    return -sum(v / n * math.log2(v / n) for v in c.values()) if n else 0.0


def score_channels(notes, beat):
    total = max(n[1] for n in notes) / beat
    out = []
    for ch in sorted({n[4] for n in notes} - {9}):
        mine = [n for n in notes if n[4] == ch]
        top = {}
        for n in mine:
            top[n[0]] = max(top.get(n[0], 0), n[2])
        line = [top[t] for t in sorted(top)]
        beats = {b for n in mine
                 for b in range(n[0] // beat, max(n[0] // beat + 1, -(-n[1] // beat)))}
        fam = GM_FAMILY(collections.Counter(n[5] for n in mine).most_common(1)[0][0])
        hp = entropy(line)
        hi = entropy([b - a for a, b in zip(line, line[1:])])
        cover = min(1.0, len(beats) / total)
        out.append(dict(ch=ch, family=fam, notes=len(mine), distinct=len(set(line)),
                        pitchBits=round(hp, 2), intervalBits=round(hi, 2),
                        median=sorted(line)[len(line) // 2], cover=round(cover, 2),
                        score=(hp + hi) * cover ** 0.1, beats=beats))
    return out


def choose_solo(notes, beat):
    """-> channels that play the guitar, most varied first"""
    rows = [r for r in score_channels(notes, beat) if r["family"] != "fx" or r["distinct"] > 4]
    lines = [r for r in rows if r["family"] != "bass" and r["cover"] >= MIN_COVER
             and r["pitchBits"] >= MIN_VARIETY and r["intervalBits"] >= MIN_MOVEMENT]
    high = [r for r in lines if r["median"] >= MELODY_FLOOR]
    # no varied melody: the most varied of whatever the song has
    pool = high or lines or rows
    pool = sorted(pool, key=lambda r: -r["score"])
    chosen = pool[:1]
    if high:
        for r in pool[1:]:
            if all(len(r["beats"] & c["beats"]) <= MAX_OVERLAP * min(len(r["beats"]), len(c["beats"]))
                   for c in chosen):
                chosen.append(r)
    return chosen


GM_FAMILY = M.gm_family
DEDUPE = M.dedupe
M.PRIORITY["solo"] = 92             # over the bass: the solo never loses a voice


class SoloPatch:
    """while active, mid2it_ffg gives the most varied line to 'solo'"""

    def __init__(self):
        self.chosen = None

    def dedupe(self, notes, grid, merge_pan=False):
        out, dropped = DEDUPE(notes, grid, merge_pan)
        self.chosen = choose_solo(out, grid * self.rpb)
        chans = {r["ch"] for r in self.chosen}
        return ([n[:5] + (SOLO,) + n[6:] if n[4] in chans else n for n in out], dropped)

    def __enter__(self):
        grid0 = M.choose_grid
        self.grid0 = grid0

        def grid(notes, ppq):
            r = grid0(notes, ppq)
            self.rpb = r[0]
            return r
        M.choose_grid = grid
        M.dedupe = self.dedupe
        M.gm_family = lambda p: "solo" if p == SOLO else GM_FAMILY(p)
        return self

    def __exit__(self, *exc):
        M.choose_grid, M.dedupe, M.gm_family = self.grid0, DEDUPE, GM_FAMILY


# ---- songs -----------------------------------------------------------------
def guitar_voice(family):
    # the port already plays bass lines an octave up; so does the guitar
    return GUITAR_ID, 12 if family == "bass" else 0, ENVELOPE, 64


def pack_song(stem):
    rep = json.loads((HERE / "game_report.json").read_text())[stem]
    midi = ROOT / build_hq.SONGS[stem][0]

    def conv(bank, out, mix, voices):
        M.convert(str(bank), str(midi), str(out), stem, mix, rep["keptSeconds"],
                  stem in build_hq.MERGE_PAN, voices=voices)
        return bytearray(fit_snesmod(out.read_bytes()))
    return conv, rep["mix"], None


def cj_song(track):
    mid, rpb, period, k0, _ = CJ.regrid(track, track)
    mix = json.loads((CJ.OUT / "report.json").read_text())[track]["mix"]

    def conv(bank, out, mix, voices):
        M.convert(str(bank), str(mid), str(out), f"cj_{track}", mix,
                  loop_tick=k0 * CJ.PPQ, rpb=rpb, voices=voices)
        data = bytearray(fit_snesmod(out.read_bytes()))
        data[51] = CJ.snesmod_tempo(period)
        return data
    return conv, mix, rpb


def jl_song():
    style = JL.DEFAULT
    mid, period, beats = JL.regrid(style)
    mix = json.loads((JL.OUT / "report.json").read_text())["mix"]

    def conv(bank, out, mix, voices):
        M.convert(str(bank), str(mid), str(out), f"jl_{JL.NAME}", mix,
                  loop_tick=beats * JL.PPQ, rpb=4, layers=style.layers,
                  voices={**style.voices, **(voices or {})})
        data = bytearray(fit_snesmod(out.read_bytes()))
        data[51] = CJ.snesmod_tempo(period)
        JL.set_family_gv(data, style.gv)
        return data
    return conv, mix, 4


def source(name):
    if name.startswith("CHUNLI"):
        return cj_song({"CHUNLI1": "cemiterio", "CHUNLI2": "roupa"}[name])
    if name == "JASONLUCIA":
        return jl_song()
    return pack_song(Path(J.PORTPACK[name]).stem)


def instrument_names(it):
    ordn, insn = struct.unpack_from("<HH", it, 0x20)
    return [(p, it[p + 0x20:p + 0x3A].split(b"\0")[0].decode("latin1"))
            for p in struct.unpack_from(f"<{insn}I", it, 0xC0 + ordn)]


def rms(x):
    return float(np.sqrt(np.mean(x.astype(float) ** 2)))


def loudness(x):
    """A-weighted RMS of a stereo render: what a line is worth to the ear"""
    m = x.reshape(-1, 2).astype(float)
    f2 = np.fft.rfftfreq(len(m), 1 / 32000) ** 2
    w = (12194 ** 2 * f2 ** 2 / ((f2 + 20.6 ** 2) * (f2 + 12194 ** 2)
                                 * np.sqrt((f2 + 107.7 ** 2) * (f2 + 737.9 ** 2))) * 1.2589)
    return float(np.sqrt(np.mean([np.sum(np.abs(np.fft.rfft(m[:, c]) * w) ** 2) * 2
                                  / len(m) ** 2 for c in (0, 1)])))


def render(data, seconds):
    it, spc = SPC / "tmp.it", SPC / "tmp.spc"
    it.write_bytes(data)
    build_hq.export_spc(it, spc)
    return build_hq.render(spc, seconds)


def solo_only(data):
    """the module with every instrument but the solo silenced"""
    d = bytearray(data)
    for p, name in instrument_names(d):
        if not name.startswith("solo"):
            d[p + 0x18] = 0
    return d


def set_solo_gv(data, gv):
    for p, name in instrument_names(data):
        if name.startswith("solo"):
            data[p + 0x18] = gv


def first_solo_order(data):
    """order whose pattern has the first solo note"""
    solo = {i + 1 for i, (_, n) in enumerate(instrument_names(data)) if n.startswith("solo")}
    for i, ptr in enumerate(layout(data)[3]):
        for events in decode_pattern(bytes(data), ptr):
            if any(v[1] in solo and v[0] is not None for _, v in events):
                return i
    raise SystemExit("no solo note in the module")


def rows_per_pattern(data):
    return [len(decode_pattern(bytes(data), p)) for p in layout(data)[3]]


def build(index, label, name):
    shipped = (ROOT / J.PORTPACK[name]).read_bytes()
    conv, mix, rpb = source(name)
    tmp = SPC / "conv.it"
    # The converter must give back the shipped module, so that the only
    # difference between both versions is the guitar.
    same = bytes(conv(HERE / "dx_bank", tmp, mix, None)) == shipped

    patch = SoloPatch()
    patch.rpb = rpb
    with patch:
        # same line on the instrument it has today, to match its level
        first = conv_family(conv, tmp, mix, patch)
        data = conv(BANK, tmp, mix, {"solo": guitar_voice(patch.chosen[0]["family"])})
    seconds = 12 if name == "WINNER" else 90
    before = loudness(render(solo_only(first), seconds))
    after = loudness(render(solo_only(data), seconds))
    if before == 0 or after == 0:
        raise SystemExit(f"{name}: the solo is silent")
    gv = max(8, min(128, round(128 * before * LEAD_GAIN / after)))
    set_solo_gv(data, gv)
    lead_db = 20 * math.log10(after * gv / 128 / before)

    # same loudness as the shipped module, or the comparison is unfair
    ref = render(shipped, seconds)
    for _ in range(5):
        x = render(data, seconds)
        peak = int(np.abs(x).max())
        want = min(128, round(data[0x30] * min(rms(ref) / rms(x),
                                               PEAK_CEILING / peak)))
        if abs(want - data[0x30]) <= 1:
            break
        data[0x30] = want

    a, b = IT / f"g{index:02d}a_{name}.it", IT / f"g{index:02d}b_{name}.it"
    a.write_bytes(fit_snesmod(shipped))
    b.write_bytes(data)
    size, real = build_hq.smconv_size(b), build_hq.aram_size(b)
    if not size or size > build_hq.BUDGET or not real or real > build_hq.REAL_BUDGET:
        raise SystemExit(f"{name}: {size}/{real} B over the game's ARAM budget")
    if rows_per_pattern(a.read_bytes()) != rows_per_pattern(data):
        raise SystemExit(f"{name}: both versions must share the pattern layout")
    order = first_solo_order(data)

    build_hq.mp3(ref, PREVIEWS / f"{index + 1:02d}_{name}_1_atual.mp3")
    build_hq.mp3(x, PREVIEWS / f"{index + 1:02d}_{name}_2_guitarra.mp3")
    info = dict(label=label, reproducesShipped=same, soloStartOrder=order,
                channels=[{k: v for k, v in r.items() if k not in ("beats", "score")}
                          for r in patch.chosen],
                guitarGV=gv, leadChangeDb=round(lead_db, 1),
                mix=[shipped[0x30], data[0x30]],
                rmsDb=[round(20 * math.log10(rms(v) / 32768), 1) for v in (ref, x)],
                peak=[int(np.abs(ref).max()), int(np.abs(x).max())],
                smconvBytes=size, aramBytes=real)
    print(f"{label:20s} same={same} order {order:2d}  "
          + ", ".join(f"ch{r['ch'] + 1} {r['family']} {r['pitchBits']}+{r['intervalBits']}b"
                      f" {r['cover'] * 100:.0f}%" for r in patch.chosen)
          + f"  gv {gv} lead {lead_db:+.1f} dB  {info['rmsDb']} peak {info['peak'][1]}  {size}/{real} B",
          flush=True)
    return info


# A guitar has more peak for the same loudness than the bank's waves; the
# loudest shipped module (Jason & Lucia) already peaks at 28,758 of 32,767.
PEAK_CEILING = 29000
LEAD_GAIN = 10 ** (1.5 / 20)        # the guitar 1.5 dB over the line it replaces


def conv_family(conv, tmp, mix, patch):
    """the solo line kept apart but on its current instrument"""
    # a first pass finds the channels; the voice is the first one's family
    conv(BANK, tmp, mix, {"solo": guitar_voice(None)})
    fam = patch.chosen[0]["family"]
    voice = M.MELODIC[fam]
    if conv.__qualname__.startswith("jl_song"):
        voice = JL.DEFAULT.voices.get(fam, voice)
    data = conv(BANK, tmp, mix, {"solo": voice})
    if conv.__qualname__.startswith("jl_song"):
        set_solo_gv(data, JL.DEFAULT.gv.get(fam, 128))
    return data


# ---- ROM -------------------------------------------------------------------
def build_rom(orders):
    for f in ("Makefile", "data.asm", "pvsneslibfont.bmp"):
        shutil.copyfile(HERE / "soundtest" / f, ST / f)
    mk = (ST / "Makefile").read_text()
    mk = mk.replace("KOF98KONAMI", "KOF98GUITARRA").replace(":= sountrack", ":= guitarra")
    mk = mk.replace("build_jukebox.py", "make_guitar_lead_test.py")
    (ST / "Makefile").write_text(mk)
    shutil.copyfile(HERE / "tools/guitar_lead_jukebox.c", ST / "jukebox.c")

    J.ST, J.IT = ST, IT
    banks = J.run_smconv(SDK)
    J.write_headers(banks)
    h = (ST / "songs.h").read_text().replace(
        "music/konami_soundtrack/tools/build_jukebox.py",
        "music/kof98_dx_soundtest/tools/make_guitar_lead_test.py")
    h += ("\n/* order where the guitar comes in */\nstatic const u8 soloPos[NSONGS] = {\n    "
          + ", ".join(map(str, orders)) + "\n};\n")
    (ST / "songs.h").write_text(h)

    r = subprocess.run(["make", "-C", str(ST)], env=dict(os.environ),
                       capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(r.stdout[-3000:] + r.stderr[-3000:])
    shutil.copyfile(ST / "guitarra.sfc", OUT)
    print("->", OUT)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--only", help="comma separated song names: convert and "
                                   "report them, without building the ROM")
    args = ap.parse_args()
    if ST.exists():
        shutil.rmtree(ST)
    for d in (IT, SPC, PREVIEWS):
        d.mkdir(parents=True, exist_ok=True)
    make_bank()
    only = set(args.only.split(",")) if args.only else None
    report = {}
    for i, (label, _, name) in enumerate(J.SONGS):
        if not only or name in only:
            report[name] = build(i, label, name)
    if only:
        return
    REPORT.write_text(json.dumps(report, indent=2) + "\n")
    build_rom([r["soloStartOrder"] for r in report.values()])


if __name__ == "__main__":
    main()
