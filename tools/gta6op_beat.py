#!/usr/bin/env python3
"""GTA theme (Jason & Lucia ending): the beat, taken from the recording.

tools/audio_to_midi.py's onset classifier misses a lot of the drums of
music/gta6op.mp3: no hit at all in the 22-bar breakdown (~106-150 s), the
fill before the last chorus, and most of the backbeat after it.  And the
Capcom kick (sample 07, centroid ~260 Hz) has nothing of the song's ~59 Hz
kick, which carries most of the mix's energy.  This tool reads the Demucs
drum stem again, on the song's 16th grid, and writes:

  music/gta6op_beat.json        kick / snare / hat hits (seconds + level 0..1)
                                on the grid; build_jl_music.py replaces the
                                MIDI's kick/snare/hat notes with them
  assets/audio/jl/kit/kick.wav  the song's kick and snare: every clean hit
  assets/audio/jl/kit/snare.wav of the groove aligned and averaged (the
                                other stems' bleed cancels out), at the
                                lowest rate that keeps them (BRR bytes)
  assets/audio/jl/kit/synth.wav one cycle with the harmonics of the synth
                                stem under the lead notes: the wave the
                                lead and pads play (64 samples)

Hit detection, per 16th slot and band (kick 30-120 Hz, snare 150-400 Hz +
1.5-5 kHz, hat 7-16 kHz): an onset is the band level just after the slot
well above the level just before it (a decaying previous hit is not a new
one); the snare must also not be the kick's own low-mid bleed.

Needs the pcm2midi venv (stems are cached next to audio_to_midi's):

    ~/.venvs/pcm2midi/bin/python tools/gta6op_beat.py
"""
import argparse
import json
import sys
from pathlib import Path

import mido
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from audio_to_midi import separate                                # noqa: E402

AUDIO = ROOT / 'music/gta6op.mp3'
MIDI = ROOT / 'music/gta6op.mid'
OUT_JSON = ROOT / 'music/gta6op_beat.json'
KIT = ROOT / 'assets/audio/jl/kit'

BANDS = {'kick': [(30, 120)], 'snare': [(150, 400), (1500, 5000)], 'hat': [(7000, 16000)]}
THRESH = {'kick': 0.30, 'snare': 0.25, 'hat': 0.30}   # of the band's loud level
ONSET_RATIO = 1.6
SNARE_OVER_KICK = 0.65      # snare band / kick band at a kick: ~0.5 (bleed)
# (rate Hz, length s) per sample.  Unlike the Capcom kit (shared with the
# other modules) every BRR byte here is new soundbank space.  The kick has
# 99.8% of its energy below 1 kHz and 0.05% above 4 kHz: 8 kHz keeps its
# click; it is down 30 dB at 150 ms.  The snare's crack runs to ~8 kHz, but
# the S-DSP's gaussian interpolation already rolls a 16 kHz sample off above
# ~5 kHz, so 12 kHz loses little more; it is down ~40 dB at 200 ms.
SAMPLES = {'kick': (8000, 0.16), 'snare': (12000, 0.18)}
# tanh drive: an S-DSP voice tops out at full scale and the recording's
# drums sit well above the rest, so the samples trade peak for body.
# 2.0 = +3.7 dB RMS at the same peak, the spectrum barely moves (kick
# >200 Hz 1.6% -> 1.8%).
DRIVE = 2.0


def beat_period(path):
    """median beat of the transcription's tempo map (one tempo per beat)"""
    mf = mido.MidiFile(str(path))
    tempos = [m.tempo for m in mf.tracks[0] if m.type == 'set_tempo']
    return float(np.median(tempos[1:])) / 1e6


def band(x, sr, ranges):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / sr)
    keep = np.zeros(len(f), bool)
    for lo, hi in ranges:
        keep |= (f >= lo) & (f < hi)
    X[~keep] = 0
    return np.fft.irfft(X, len(x))


def rms(x, sr, t, a, b):
    i, j = int((t + a) * sr), int((t + b) * sr)
    seg = x[max(0, i):max(0, j)]
    return float(np.sqrt(np.mean(seg ** 2))) if len(seg) else 0.0


def grid_phase(path, period):
    """16th-grid phase (s) of the transcription's kick/snare onsets"""
    t, on = 0.0, []
    for m in mido.MidiFile(str(path)):
        t += m.time
        if m.type == 'note_on' and m.velocity and m.channel == 9 and m.note in (36, 38):
            on.append(t)
    on = np.array(on)
    step = period / 4
    cands = np.linspace(0, step, 60, endpoint=False)
    errs = [np.mean(np.abs((on - d) / step - np.round((on - d) / step))) for d in cands]
    return float(cands[int(np.argmin(errs))])


def detect(x, sr, period, t0):
    bands = {k: band(x, sr, r) for k, r in BANDS.items()}
    step = period / 4
    nslots = int((len(x) / sr - t0) / step)
    post = {k: np.array([rms(b, sr, t0 + i * step, -0.005, 0.045) for i in range(nslots)])
            for k, b in bands.items()}
    pre = {k: np.array([rms(b, sr, t0 + i * step, -0.035, -0.015) for i in range(nslots)])
           for k, b in bands.items()}
    ref = {k: float(np.percentile(v, 98)) for k, v in post.items()}
    hits = []
    for i in range(nslots):
        t = t0 + i * step
        lv = {k: post[k][i] / ref[k] for k in post}
        on = {k: post[k][i] > ONSET_RATIO * pre[k][i] and lv[k] > THRESH[k] for k in post}
        kick = on['kick']
        snare = on['snare'] and post['snare'][i] / ref['snare'] > \
            SNARE_OVER_KICK * post['kick'][i] / ref['kick']
        if kick:
            hits.append([round(t, 4), 'kick', lv['kick']])
        if snare:
            hits.append([round(t, 4), 'snare', lv['snare']])
        elif on['hat']:                  # the snare's own air is not a hat
            hits.append([round(t, 4), 'hat', lv['hat']])
    # level 1.0 = a typical groove hit, so the backbeat plays at full volume
    for piece in ('kick', 'snare', 'hat'):
        lv = [h[2] for h in hits if h[1] == piece]
        med = float(np.median(lv)) if lv else 1.0
        for h in hits:
            if h[1] == piece:
                h[2] = round(min(1.0, h[2] / med), 3)
    return hits, t0


def onset_index(x, sr, t):
    a, b = int((t - 0.03) * sr), int((t + 0.03) * sr)
    k = 64
    e = np.convolve(x[a:b] ** 2, np.ones(k) / k, 'same')
    return a + int(np.argmax(np.diff(e))) - k // 2


CROSSOVER = 1000            # Hz: lows from the mean, highs from one hit


def extract(x, sr, times, length):
    """The hits at times, aligned on their mean by cross-correlation.

    Below CROSSOVER the sample is their mean (the other stems' bleed cancels
    out).  Above it a mean would cancel the hit itself: a 0.1 ms jitter is
    already half a period at 5 kHz, and the snare's crack fell from ~15% of
    its energy to <2%.  So the highs come from the single most typical hit
    (its high-band envelope closest to the median one), scaled so highs /
    lows is the median ratio of the single hits (the mean's lows are a bit
    weaker than a single hit's)."""
    pre = 32
    idx = [onset_index(x, sr, t) for t in times]
    n = int(length * sr) + 2 * pre
    ref = np.mean([x[i - pre:i - pre + n] for i in idx], 0)
    out = []
    w = min(2048, n)
    for i in idx:
        s = max(range(-48, 49), key=lambda d: float(np.dot(x[i - pre + d:i - pre + d + w], ref[:w])))
        out.append(x[i - pre + s:i - pre + s + n])
    out = np.array(out)
    lows = band(np.mean(out, 0), sr, [(0, CROSSOVER)])
    highs = np.array([band(h, sr, [(CROSSOVER, sr / 2)]) for h in out])
    frame = int(0.005 * sr)
    env = np.sqrt((highs[:, :n // frame * frame] ** 2).reshape(len(out), -1, frame).mean(2))
    med = np.median(env, 0)
    best = int(np.argmin(np.abs(env - med).sum(1)))
    hi_e = np.sqrt((highs ** 2).sum(1))
    lo_e = np.sqrt(((out - highs) ** 2).sum(1))
    ratio = float(np.median(hi_e / np.maximum(lo_e, 1e-12)))
    m = lows + highs[best] * ratio * float(np.sqrt((lows ** 2).sum())) / max(hi_e[best], 1e-12)
    # start just before the attack, fade the tail out
    a = max(0, int(np.argmax(np.abs(m) > 0.05 * np.abs(m).max())) - 8)
    m = m[a:a + int(length * sr)]
    fade = len(m) // 4
    m[-fade:] *= np.linspace(1, 0, fade) ** 2
    return m


SYNTH_CYCLE = 64            # samples in the synth wave's one cycle (4 BRR blocks)
SYNTH_HARMONICS = 10


def synth_profile(stems, midi):
    """Median amplitude of harmonics 1..SYNTH_HARMONICS (relative to the
    fundamental) of the 'other' stem under the transcription's lead notes.
    The lead is the top voice of the synth chords, so its overtones are the
    least masked by the other chord notes."""
    y, sr = sf.read(str(stems / 'other.wav'), dtype='float32')
    y = y.mean(1) if y.ndim == 2 else y
    t, on, notes, prog = 0.0, {}, [], {}
    for m in mido.MidiFile(str(midi)):
        t += m.time
        if m.type == 'program_change':
            prog[m.channel] = m.program
        elif m.type == 'note_on' and m.velocity:
            on[(m.channel, m.note)] = t
        elif m.type in ('note_off', 'note_on') and (m.channel, m.note) in on:
            notes.append((on.pop((m.channel, m.note)), t, m.note, m.channel))
    n = 16384
    f = np.fft.rfftfreq(n, 1 / sr)
    rows = []
    for s, e, p, ch in notes:
        if not 80 <= prog.get(ch, -1) < 88 or e - s < 0.25:   # GM lead family
            continue
        a = int((s + 0.05) * sr)
        if a + n > len(y):
            continue
        X = np.abs(np.fft.rfft(y[a:a + n] * np.hanning(n)))
        f0 = 440 * 2 ** ((p - 69) / 12)
        if SYNTH_HARMONICS * f0 > sr / 2 - 200:
            continue
        amps = [X[(f > k * f0 * 0.985) & (f < k * f0 * 1.015)].max()
                for k in range(1, SYNTH_HARMONICS + 1)]
        if amps[0] > 0:
            rows.append(np.array(amps) / amps[0])
    return np.median(rows, 0), len(rows)


def synth_wave(profile):
    """One cycle with those harmonic amplitudes.  Newman phases keep the
    crest factor low (more level per voice before the peak)."""
    k = np.arange(1, len(profile) + 1)
    ph = np.pi * (k - 1) ** 2 / len(profile)
    t = np.arange(SYNTH_CYCLE) / SYNTH_CYCLE
    w = (profile[:, None] * np.cos(2 * np.pi * k[:, None] * t + ph[:, None])).sum(0)
    return w / np.abs(w).max() * 0.9


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--stems-dir', type=Path, default=ROOT / 'build/audio_to_midi')
    args = ap.parse_args()
    stems = separate(AUDIO, args.stems_dir.resolve())
    x, sr = sf.read(str(stems / 'drums.wav'), dtype='float32')
    x = x.mean(1) if x.ndim == 2 else x
    period = beat_period(MIDI)
    hits, t0 = detect(x, sr, period, grid_phase(MIDI, period))

    # clean groove hits for the samples: a kick with the next event >= 3
    # 16ths away (the decay is untouched), snares likewise
    step = period / 4
    times = {'kick': [], 'snare': []}
    for k, (t, piece, lv) in enumerate(hits):
        if piece not in times or lv < 0.8:
            continue
        nxt = [h[0] for h in hits[k + 1:k + 6] if h[0] > t + 1e-3]
        if nxt and nxt[0] - t < 2.5 * step:
            continue
        if piece == 'snare' and any(abs(h[0] - t) < 1e-3 and h[1] == 'kick' for h in hits):
            continue
        times[piece].append(t)
    KIT.mkdir(parents=True, exist_ok=True)
    info = {}
    for piece, (rate, length) in SAMPLES.items():
        m = extract(x, sr, times[piece], length)
        y = resample_poly(m, rate, sr)
        y = np.tanh(DRIVE * y / np.abs(y).max()) / np.tanh(DRIVE) * 0.95
        sf.write(str(KIT / f'{piece}.wav'), (y * 32767).astype(np.int16), rate, subtype='PCM_16')
        info[piece] = dict(rate=rate, samples=len(y), hitsAveraged=len(times[piece]))

    profile, used = synth_profile(stems, MIDI)
    w = synth_wave(profile)
    rate = round(261.626 * SYNTH_CYCLE)          # C5 = one cycle per C5 period
    sf.write(str(KIT / 'synth.wav'), (w * 32767).astype(np.int16), rate, subtype='PCM_16')
    info['synth'] = dict(cycle=SYNTH_CYCLE, notesMeasured=used,
                         harmonicsDb=[round(float(20 * np.log10(max(a, 1e-6))), 1) for a in profile])

    counts = {p: sum(1 for h in hits if h[1] == p) for p in ('kick', 'snare', 'hat')}
    OUT_JSON.write_text(json.dumps(dict(
        source='music/gta6op.mp3 (htdemucs_6s drum + other stems)', period=round(period, 6),
        gridPhase=round(t0, 4), counts=counts, samples=info,
        hits=hits), indent=None, separators=(',', ':')) + '\n')
    print(f'period {period * 1000:.1f} ms, phase {t0 * 1000:.0f} ms, hits {counts}')
    for p, v in info.items():
        print(f'  {p}: {v}')


if __name__ == '__main__':
    main()
