#!/usr/bin/env python3
"""Transcribe a mixed song (mp3/wav) into a multitrack General MIDI file.

Pipeline:
  1. Demucs htdemucs_6s splits the mix into drums/bass/guitar/piano/other/
     vocals stems (cached next to the output in --stems-dir).
  2. Stems that are silent (active < --min-active of the song) are dropped,
     so only the instruments that really play become tracks.
  3. Pitched stems go through Spotify's basic-pitch.  Bass is made
     monophonic (the lowest note wins; harmonics read as notes are removed),
     "other" is split into a chord pad (notes struck together and held) and
     a lead line, guitar/vocals/piano stay as they are.
  4. Drums: onset detection per frequency band -> kick (36), snare (38),
     closed hi-hat (42) and crash (49, high-band hits with a long tail).
  5. A GM program is chosen per stem from its timbre (brightness, envelope
     crest and sustain), and a tempo map from the beat tracker is written so
     the notes sit on the DAW grid while keeping the absolute timing of the
     original recording.

Needs the pcm2midi venv (demucs, basic-pitch, librosa, mido):

    ~/.venvs/pcm2midi/bin/python tools/audio_to_midi.py music/gta6op.mp3
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

import librosa
import mido
import numpy as np
import soundfile as sf

PPQ = 480
DRUM_CH = 9


def separate(audio, stems_dir):
    out = stems_dir / 'htdemucs_6s' / audio.stem
    if not (out / 'drums.wav').exists():
        demucs = Path(sys.executable).with_name('demucs')
        subprocess.run([str(demucs), '-n', 'htdemucs_6s', '-d', 'cpu', '-j', '6',
                        '-o', str(stems_dir), str(audio)], check=True)
    return out


def mono(path):
    x, sr = sf.read(path, dtype='float32')
    return (x.mean(1) if x.ndim == 2 else x), sr


def activity(y, sr):
    rms = librosa.feature.rms(y=y, frame_length=sr, hop_length=sr)[0]
    return float(np.mean(rms > 0.02))


def timbre(y, sr):
    """Brightness, envelope crest and sustain of the active part of a stem."""
    y2 = y[::2]
    spec = np.abs(librosa.stft(y2, n_fft=4096, hop_length=2048))
    freqs = librosa.fft_frequencies(sr=sr / 2, n_fft=4096)
    energy = spec.sum(0)
    act = energy > np.percentile(energy, 60)
    bright = spec[freqs > 2500][:, act].sum() / max(spec[:, act].sum(), 1e-9)
    rms = librosa.feature.rms(y=y, frame_length=2048, hop_length=512)[0]
    loud = rms[rms > np.percentile(rms, 60)]
    crest = np.percentile(loud, 95) / max(np.median(loud), 1e-9)
    onsets = librosa.onset.onset_detect(y=y, sr=sr, hop_length=512)
    k = int(0.3 * sr / 512)
    sustain = np.median([rms[o + k] / max(rms[o:o + 4].max(), 1e-9)
                         for o in onsets if o + k < len(rms)] or [0])
    return float(bright), float(crest), float(sustain)


def transcribe(path, **kw):
    from basic_pitch import ICASSP_2022_MODEL_PATH
    from basic_pitch.inference import predict
    _, pm, _ = predict(str(path), ICASSP_2022_MODEL_PATH,
                       multiple_pitch_bends=False, melodia_trick=True, **kw)
    return sorted((n.start, n.end, n.pitch, n.velocity)
                  for inst in pm.instruments for n in inst.notes)


def clean(notes, min_vel=30, min_len=0.06):
    return [n for n in notes if n[3] >= min_vel and n[1] - n[0] >= min_len]


def monophonic(notes, top=None):
    """Lowest sounding note wins; overlapped notes are cut at the next one."""
    out = []
    for s, e, p, v in sorted(notes, key=lambda n: (n[0], n[2])):
        if top and p > top:
            continue
        if out and s < out[-1][1]:
            ps, pe, pp, pv = out[-1]
            if s - ps < 0.05:                     # struck together: keep low
                if p < pp:
                    out[-1] = (ps, max(pe, e), p, max(pv, v))
                continue
            if p >= pp + 12 and e <= pe:          # harmonic over a held note
                continue
            out[-1] = (ps, s, pp, pv)
        out.append((s, e, p, v))
    return [n for n in out if n[1] - n[0] >= 0.05]


def split_pad_lead(notes):
    """Top voice (skyline) of the synth stem -> lead; the rest -> pad.

    A note joins the lead when nothing higher is sounding at its onset;
    every other note is a chord/accompaniment tone and goes to the pad, so
    no transcribed note is lost.
    """
    notes = sorted(notes)
    lead, pad = [], []
    for n in notes:
        s, e, p, _ = n
        covered = any(o[0] <= s + 0.03 and o[1] > s + 0.03 and o[2] > p
                      for o in notes if o is not n and o[0] < e)
        (pad if covered else lead).append(n)
    mono = []                                   # trim lead overlaps
    for n in sorted(lead):
        if mono and n[0] < mono[-1][1]:
            s, _, p, v = mono[-1]
            if n[0] - s < 0.05:
                if n[2] > p:
                    mono[-1] = n
                else:
                    pad.append(n)
                continue
            mono[-1] = (s, n[0], p, v)
        mono.append(n)
    return sorted(pad), [n for n in mono if n[1] - n[0] >= 0.05]


DRUM_BANDS = {'kick': (30, 110), 'body': (150, 350), 'crack': (1500, 5000),
              'air': (7000, 16000)}


def drums(y, sr):
    """Detect every hit on the whole drum stem, then classify it.

    Detecting per band double-counts (the snare's crack also fills the hi-hat
    band), so each onset gets the energy jump of four bands, normalised by
    the song's 95th percentile, and is labelled from that profile:
      kick  - low band jump;  snare - body + air;  crash - air with a long
      tail;  closed hi-hat - only a mid/high tick (crack, no body).
    One onset can be kick + snare/hat at once.
    """
    hop = 256
    frames = librosa.onset.onset_detect(y=y, sr=sr, hop_length=hop, delta=0.07,
                                        wait=int(0.05 * sr / hop))
    spec = np.abs(librosa.stft(y, n_fft=2048, hop_length=hop)) ** 2
    freqs = librosa.fft_frequencies(sr=sr, n_fft=2048)
    energy = {k: spec[(freqs >= lo) & (freqs < hi)].sum(0)
              for k, (lo, hi) in DRUM_BANDS.items()}
    jump = np.array([[max(e[f:f + 5].max() - (e[max(0, f - 4):f].mean() if f else 0), 0)
                      for e in energy.values()] for f in frames])
    if not len(jump):
        return []
    jump /= np.maximum(np.percentile(jump, 95, axis=0), 1e-12)
    air = energy['air']
    tail = int(0.5 * sr / hop)

    def vel(v):
        return int(np.clip(45 + 80 * min(v, 1.0), 30, 127))

    hits = []
    for f, (kick, body, crack, hi) in zip(frames, jump):
        t = f * hop / sr
        if kick > 0.3:
            hits.append((t, t + 0.1, 36, vel(kick)))
        if hi > 0.6 and f + tail < len(air) and air[f + tail] > 0.4 * air[f:f + 5].max():
            hits.append((t, t + 0.1, 49, vel(hi)))
        elif body > 0.4 and hi > 0.12:
            hits.append((t, t + 0.1, 38, vel(body)))
        elif kick <= 0.3 and crack > 0.05:
            hits.append((t, t + 0.1, 42, vel(crack * 2)))
    return sorted(hits)


def pick_programs(feats):
    """GM program per stem from its measured timbre."""
    progs = {}
    bright, crest, sustain = feats.get('guitar', (0, 0, 0))
    if 'guitar' in feats:
        progs['guitar'] = (29, 'Overdriven Guitar') if bright > 0.3 and crest < 1.6 \
            else (27, 'Electric Guitar (clean)')
    if 'bass' in feats:
        b = feats['bass']
        progs['bass'] = (38, 'Synth Bass 1') if b[2] > 0.9 and b[0] > 0.05 \
            else (33, 'Electric Bass (finger)')
    if 'other' in feats:
        o = feats['other']
        progs['pad'] = (89, 'Pad 2 (warm)') if o[0] < 0.3 else (90, 'Pad 3 (polysynth)')
        progs['lead'] = (81, 'Lead 2 (sawtooth)') if o[0] > 0.25 else (80, 'Lead 1 (square)')
    progs['piano'] = (0, 'Acoustic Grand Piano')
    progs['vocals'] = (54, 'Synth Voice')
    return progs


def tempo_map(drum_y, sr):
    tempo, beats = librosa.beat.beat_track(y=drum_y, sr=sr, units='time',
                                           hop_length=256)
    beats = np.asarray(beats, float)
    if len(beats) < 4:
        bpm = float(np.atleast_1d(tempo)[0]) or 120.0
        return [0.0, 60 / bpm], float(bpm)
    # The tracker's beats are quantised to its hop; a straight-line fit gives
    # the real (steady) period, and the grid continues it over the song.
    k = np.arange(len(beats))
    period, phase = np.polyfit(k, beats, 1)
    beats = phase + period * np.arange(int((len(drum_y) / sr - phase) / period) + 2)
    beats = beats[beats > 0]
    # Tick 0 must stay at 0 s so the MIDI plays in sync with the recording:
    # extrapolate beats back towards 0 and let the first (partial) beat be a
    # pickup; a pickup shorter than half a beat is folded into the next one.
    pre = [beats[0] - k * period for k in range(int(beats[0] / period), 0, -1)]
    head = [b for b in pre if b > 0]
    grid = [0.0] + head + beats.tolist()
    if grid[1] - grid[0] < 0.5 * period:
        grid.pop(1)
    return grid, 60 / period


def sec_to_tick(t, grid):
    g = np.asarray(grid)
    if t >= g[-1]:
        per = g[-1] - g[-2]
        return int(round(((len(g) - 1) + (t - g[-1]) / per) * PPQ))
    i = max(0, np.searchsorted(g, t, side='right') - 1)
    return int(round((i + (t - g[i]) / (g[i + 1] - g[i])) * PPQ))


def write_midi(path, tracks, grid, title):
    mid = mido.MidiFile(type=1, ticks_per_beat=PPQ)
    conductor = mido.MidiTrack()
    conductor.append(mido.MetaMessage('track_name', name=title, time=0))
    conductor.append(mido.MetaMessage('time_signature', numerator=4, denominator=4, time=0))
    events = []
    for i in range(len(grid) - 1):
        us = int(round((grid[i + 1] - grid[i]) * 1e6))
        events.append((i * PPQ, mido.MetaMessage('set_tempo', tempo=us)))
    last = 0
    for tick, msg in events:
        msg.time = tick - last
        last = tick
        conductor.append(msg)
    mid.tracks.append(conductor)
    channel = 0
    for name, program, notes, is_drum in tracks:
        tr = mido.MidiTrack()
        ch = DRUM_CH if is_drum else channel
        if not is_drum:
            channel += 1 + (channel + 1 == DRUM_CH)
        tr.append(mido.MetaMessage('track_name', name=name, time=0))
        if not is_drum:
            tr.append(mido.Message('program_change', channel=ch, program=program, time=0))
        ev = []
        for s, e, p, v in notes:
            a, b = sec_to_tick(s, grid), sec_to_tick(e, grid)
            b = max(b, a + 1)
            ev.append((a, 1, mido.Message('note_on', channel=ch, note=int(p),
                                          velocity=int(np.clip(v, 1, 127)))))
            ev.append((b, 0, mido.Message('note_off', channel=ch, note=int(p), velocity=0)))
        ev.sort(key=lambda x: (x[0], x[1]))
        last = 0
        for tick, _, msg in ev:
            msg.time = tick - last
            last = tick
            tr.append(msg)
        mid.tracks.append(tr)
    mid.save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('audio', type=Path)
    ap.add_argument('--out', type=Path)
    ap.add_argument('--stems-dir', type=Path, default=Path('build/audio_to_midi'))
    ap.add_argument('--min-active', type=float, default=0.05)
    args = ap.parse_args()
    out = args.out or args.audio.with_suffix('.mid')
    stems = separate(args.audio.resolve(), args.stems_dir.resolve())

    report = {'source': str(args.audio), 'stems': {}}
    feats, audio = {}, {}
    for s in ('drums', 'bass', 'guitar', 'piano', 'other', 'vocals'):
        y, sr = mono(stems / f'{s}.wav')
        act = activity(y, sr)
        report['stems'][s] = {'active': round(act, 3)}
        if act < args.min_active:
            print(f'{s}: ausente ({act:.0%} ativo), ignorado')
            continue
        audio[s] = (y, sr)
        if s != 'drums':
            feats[s] = timbre(y, sr)
            report['stems'][s]['timbre'] = dict(zip(('bright', 'crest', 'sustain'),
                                                    map(lambda v: round(v, 3), feats[s])))
    progs = pick_programs(feats)

    tracks = []
    if 'drums' in audio:
        hits = drums(*audio['drums'])
        tracks.append(('Drums', 0, hits, True))
    if 'bass' in audio:
        notes = monophonic(clean(transcribe(
            stems / 'bass.wav', minimum_frequency=28, maximum_frequency=400,
            onset_threshold=0.5, frame_threshold=0.3, minimum_note_length=80)), top=60)
        tracks.append((f"Bass - {progs['bass'][1]}", progs['bass'][0], notes, False))
    if 'guitar' in audio:
        notes = clean(transcribe(stems / 'guitar.wav', minimum_frequency=70,
                                 maximum_frequency=1600, onset_threshold=0.55,
                                 frame_threshold=0.3, minimum_note_length=70))
        tracks.append((f"Guitar - {progs['guitar'][1]}", progs['guitar'][0], notes, False))
    if 'other' in audio:
        notes = clean(transcribe(stems / 'other.wav', minimum_frequency=60,
                                 maximum_frequency=4200, onset_threshold=0.55,
                                 frame_threshold=0.3, minimum_note_length=70))
        pad, lead = split_pad_lead(notes)
        tracks.append((f"Synth Pad - {progs['pad'][1]}", progs['pad'][0], pad, False))
        tracks.append((f"Synth Lead - {progs['lead'][1]}", progs['lead'][0], lead, False))
    for s, label in (('piano', 'Piano'), ('vocals', 'Vocal melody')):
        if s in audio:
            notes = clean(transcribe(stems / f'{s}.wav', minimum_frequency=60,
                                     maximum_frequency=2000))
            if s == 'vocals':
                notes = monophonic(notes)
            tracks.append((f'{label} - {progs[s][1]}', progs[s][0], notes, False))

    # No drum stem (e.g. SNES ballads): beat-track the full mix instead.
    grid, bpm = tempo_map(*audio['drums']) if 'drums' in audio \
        else tempo_map(*mono(args.audio))
    write_midi(out, tracks, grid, args.audio.stem)
    report['bpm'] = round(bpm, 2)
    report['tracks'] = [{'name': n, 'program': p if not d else 'GM drums',
                         'notes': len(ns)} for n, p, ns, d in tracks]
    out.with_suffix('.json').write_text(json.dumps(report, indent=2, ensure_ascii=False) + '\n')
    print(f'{out}: {bpm:.1f} BPM')
    for t in report['tracks']:
        print(f"  {t['name']}: {t['notes']} notas")


if __name__ == '__main__':
    main()
