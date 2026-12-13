#!/usr/bin/env python3
"""Jason & Lucia ending song: music/gta6op.mid -> SNESMOD .it with the
Dracula X BRR instruments (MUSIC_BANK=music/ffg_hq/capcom for the old pack).

gta6op.mid comes from tools/audio_to_midi.py: its tempo map is one tempo
event per tracked beat, with the recording's timing.  Like the CJ songs
(tools/build_cj_music.py) the notes are re-gridded before the conversion:

  * the beat period is the median of the tracked beats and the grid phase
    is fitted on the note onsets (transcription latency);
  * one constant tempo, with the IT tempo byte corrected for SNESMOD's timer;
  * the song plays once: after the last note a silent bar loops on itself
    (Bxx), so the module never restarts under the ending's last fade.

The beat (3.0.1): the transcription's kick/snare/hat notes are replaced by
music/gta6op_beat.json, the drums read again from the recording's drum stem
on the 16th grid (tools/gta6op_beat.py).  Everything now plays the Dracula X
bank: pad = strings (11), lead = organ (9), guitar (0), bass (3) and the
bank's kick/snare/hat/crash, with the same soft swell envelopes and gains
the song was mixed with.  The guitars and synths stay turned down
(instrument global volume) so the beat keeps its place, the bass plays at its
written octave, and the whole module is 20% louder than the loudness match
with the other songs (BOOST).

The real song length on SNESMOD goes to assets/audio/jl/report.json; the
ending (tools/build_jl_ending.py) times its scenes from it.

    python3 tools/build_jl_music.py
"""
import dataclasses
import json
import struct
import sys
import tempfile
from pathlib import Path

import mido
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
sys.path.insert(0, str(ROOT / 'music/ffg_hq/tools'))
import build_hq                                                   # noqa: E402
import mid2it_ffg                                                 # noqa: E402
from build_cj_music import notes_seconds, snesmod_tempo, REFERENCE, SAMPLES, PPQ  # noqa: E402
from it_pattern_limit import fit_snesmod, layout, MAX_PATTERNS    # noqa: E402

SRC = ROOT / 'music/gta6op.mid'
BEAT = ROOT / 'music/gta6op_beat.json'
OUT = ROOT / 'assets/audio/jl'
NAME = 'gta6op'
LOUDNESS_SECONDS = 90
# The port asked for this song 20% louder than the loudness match with the
# other modules: it has always been the quietest track (soft intro, synths
# tucked behind the beat).  Applied as +20% on the IT global volume.
BOOST = 1.2
GHOST_VELOCITY = 55
BEAT_NOTE = {'kick': 36, 'snare': 38, 'hat': 42}
REPLACED_DRUMS = {35, 36, 37, 38, 39, 40, 42, 44, 46}     # crashes stay


# Envelopes ([(tick, level 0..64)], sustain node); a tick is 1/24 beat,
# 19.6 ms.  The recording's notes swell in (median 10-90% rise, Demucs
# stems): guitar 108 ms, synths (pad + lead) 140 ms; the standard ones
# start at full level (15-35 ms, the sample's own attack).  After the note
# off each one releases from its sustain node.
SOFT_PAD = ([(0, 0), (7, 64), (9, 64), (19, 0)], 2)                  # 137 ms in
SOFT_LEAD = ([(0, 12), (4, 64), (6, 64), (15, 0)], 2)                # 80 ms in
SOFT_GUITAR = ([(0, 12), (5, 64), (9, 56), (24, 44), (33, 0)], 3)    # 98 ms in
# Voices: pad and lead used to play a cycle synthesised from the recording's
# own harmonics (kit/synth.wav).  The port now wants the Dracula X timbres
# everywhere, so they use the bank's strings (11) and organ (9) with the same
# swell envelopes and gains; the beat keeps the transcribed groove but plays
# the bank's own kick/snare instead of the recording's (no kit override).
SOFT = {
    'pad': (11, 0, SOFT_PAD, 40),
    'lead': (9, 0, SOFT_LEAD, 54),
    'guitar': (0, 0, SOFT_GUITAR, 56),
}


@dataclasses.dataclass
class Mix:
    """How the song is arranged on the SNES (3.0.0:
    Mix(beat=False, layers={}, gv={}, bass_down=False, pad_poly=None, voices=None))."""
    beat: bool = True                  # stem drums + the song's kick/snare
    # kick and snare on two voices each (+6 dB, mid2it_ffg layers)
    layers: dict = dataclasses.field(default_factory=lambda: {'kick': 2, 'snare': 2})
    # instrument family -> global volume (128 = as converted).  Every voice
    # is already at full volume and the doubled kick sets the peak, so the
    # beat only gets louder by turning the rest down.  With the SOFT voices
    # at 128 (A-weighted share, 20-100 s) pad 57%, lead 32%, guitar 8%,
    # drums 1%, bass 1%; these volumes put the beat where the recording's
    # is (beat contrast 8.9 vs 8.8, kick band 65% vs 64%) and the synths
    # in the same octaves (C4 34% / C5 24% vs 33% / 25%).  Loudness: 3.0.0
    # -18.8 LUFS, this -25.6.
    gv: dict = dataclasses.field(
        default_factory=lambda: {'pad': 20, 'guitar': 27, 'lead': 23, 'bass': 75})
    bass_down: bool = True             # bass at its written octave
    # Most pad notes a chord keeps (None = all).  The transcribed pad stacks
    # 4-6 notes (up to 9); turned down, the top ones are a wash that costs
    # voices (8 in all) and pattern bytes: the song's own kick and snare
    # are not shared with other modules, and the soundbank ends right under
    # RalfData ($F8:8000).
    pad_poly: int = 3
    # family -> (Capcom sample, transpose, envelope, gain) over mid2it_ffg's
    # MELODIC for this song; None = the standard voices
    voices: dict = dataclasses.field(default_factory=lambda: dict(SOFT))


def limit_polyphony(notes, chans, most):
    """drop a note of chans that starts while `most` of them already sound"""
    out, active = [], []
    for n in sorted(notes):
        if n[4] not in chans:
            out.append(n)
            continue
        active = [e for e in active if e > n[0] + 1e-6]
        if len(active) < most:
            active.append(n[1])
            out.append(n)
    return out


DEFAULT = Mix()


def render_long(spc, seconds):
    """build_hq.render without libgme's default end-of-track fade: past
    ~150 s that fade crashes gme_play with SIGFPE (libgme 0.6)."""
    import ctypes as C
    from extract_reference import GME
    g = GME(spc)
    try:
        g.lib.gme_set_fade.argtypes = [C.c_void_p, C.c_int]
        g.lib.gme_set_fade(g.ptr, -1)
        raw = g.render(seconds)
    finally:
        g.close()
    return np.frombuffer(raw, dtype='<i2').astype(np.int32)


def beat_times(path):
    """Seconds of every beat of the transcription's tempo map."""
    mf = mido.MidiFile(str(path))
    tempo_at, tick = {}, 0
    for m in mf.tracks[0]:                       # conductor track
        tick += m.time
        if m.type == 'set_tempo':
            tempo_at[tick] = m.tempo
    total = max(sum(m.time for m in tr) for tr in mf.tracks)
    out, t, cur = [], 0.0, tempo_at.get(0, 500000)
    for tick in range(0, total + 1, mf.ticks_per_beat):
        cur = tempo_at.get(tick, cur)            # one tempo event per beat
        out.append(t)
        t += cur / 1e6
    return np.array(out)


def beat_notes():
    """music/gta6op_beat.json -> drum notes; level 1 = full volume column
    (mid2it_ffg maps velocity v to volume 64 * (v / max) ** 0.7)."""
    hits = json.loads(BEAT.read_text())['hits']
    return [(t, t + 0.1, BEAT_NOTE[p], max(1, round(127 * lv ** (1 / 0.7))), 9)
            for t, p, lv in hits]


def regrid(mix=DEFAULT):
    notes, progs = notes_seconds(SRC)
    if mix.beat:
        notes = [n for n in notes if n[4] != 9 or n[2] not in REPLACED_DRUMS] + beat_notes()
    if mix.bass_down:
        # mid2it_ffg plays the bass family an octave up (thin samples);
        # cancel it so the bass sits where the recording's does
        notes = [n[:2] + (n[2] - 12,) + n[3:] if n[4] != 9 and 32 <= progs.get(n[4], 0) < 40
                 else n for n in notes]
    beats = beat_times(SRC)
    period = float(np.median(np.diff(beats[1:])))
    # Ghost notes: pitched notes shorter than a 16th AND quiet are mostly
    # transcription noise (harmonics, bleed between stems).  Dropping them
    # (~13%) frees voices (fewer notes lost to the 8-voice limit) and keeps
    # the soundbank under RalfData in bank 56 with a safe margin.
    count = len(notes)
    notes = [n for n in notes
             if n[4] == 9 or not (n[1] - n[0] < period / 4 and n[3] < GHOST_VELOCITY)]
    print(f'{NAME}: dropped {count - len(notes)} ghost notes')
    if mix.pad_poly:
        pads = {c for c, p in progs.items() if c != 9 and 88 <= p < 96}
        count = len(notes)
        notes = limit_polyphony(notes, pads, mix.pad_poly)
        print(f'{NAME}: pad chords capped at {mix.pad_poly} notes, dropped {count - len(notes)}')
    # Fit the 16th grid's phase on the onsets (latency), then start tick 0
    # on the beat at or before the first note.
    onsets = np.array([n[0] for n in notes])
    step = period / 4
    cands = np.linspace(0, step, 41, endpoint=False)
    errs = [np.mean(np.abs((onsets - d) / step - np.round((onsets - d) / step))) for d in cands]
    phase = float(cands[int(np.argmin(errs))])
    t0 = phase + np.floor((onsets.min() - phase) / period) * period
    last = max(n[1] for n in notes)
    music_beats = int(np.ceil((last - t0) / period))
    music_end = music_beats * PPQ
    end = music_end + 4 * PPQ                     # + one silent bar (loops)

    mid = mido.MidiFile(type=1, ticks_per_beat=PPQ)
    cond = mido.MidiTrack()
    cond.append(mido.MetaMessage('set_tempo', tempo=int(round(period * 1e6)), time=0))
    cond.append(mido.MetaMessage('time_signature', numerator=4, denominator=4, time=0))
    cond.append(mido.MetaMessage('end_of_track', time=end))
    mid.tracks.append(cond)
    for ch in sorted({n[4] for n in notes}):
        ev = []
        for s, e, p, v, c in notes:
            if c != ch:
                continue
            a = max(0, round((s - t0) / period * PPQ))
            b = max(a + 1, min(music_end, round((e - t0) / period * PPQ)))
            ev.append((a, 1, mido.Message('note_on', channel=ch, note=p, velocity=v)))
            ev.append((b, 0, mido.Message('note_off', channel=ch, note=p, velocity=0)))
        tr = mido.MidiTrack()
        if ch != 9:
            tr.append(mido.Message('program_change', channel=ch, program=progs.get(ch, 0), time=0))
        last_tick = 0
        for tick, _, msg in sorted(ev, key=lambda x: (x[0], x[1])):
            msg.time = tick - last_tick
            last_tick = tick
            tr.append(msg)
        tr.append(mido.MetaMessage('end_of_track', time=max(0, end - last_tick)))
        mid.tracks.append(tr)
    tmp = Path(tempfile.mkdtemp(prefix='jl_music_')) / f'{NAME}.mid'
    mid.save(str(tmp))
    print(f'{NAME}: {len(notes)} notes, {60 / period:.2f} BPM, {music_beats} beats '
          f'(tick 0 at {t0:+.3f} s, 16th grid err {min(errs):.3f})')
    return tmp, period, music_beats


def set_family_gv(it, gv):
    """instrument global volume (IMPI +0x18) of every instrument whose name
    starts with a family in gv ('pad 32', 'guitar 28', ...)"""
    ordn, insn = struct.unpack_from('<HH', it, 0x20)
    for p in struct.unpack_from(f'<{insn}I', it, 0xC0 + ordn):
        fam = it[p + 0x20:p + 0x3A].split(b'\0')[0].decode('latin1').split(' ')[0]
        if fam in gv:
            it[p + 0x18] = gv[fam]


def build(out, spc, mix=DEFAULT):
    """-> (info, song seconds, raw render of the whole song)"""
    ref = build_hq.render(REFERENCE, 60)
    reference_rms = float(np.sqrt(np.mean(ref.astype(float) ** 2)))
    if reference_rms < 100:
        raise SystemExit(f'{REFERENCE}: reference renders silent')
    mid, period, music_beats = regrid(mix)
    tempo = snesmod_tempo(period)
    beat = 24 * (20480 // tempo) / 8000
    song_s = music_beats * beat
    print(f'  SNESMOD tempo {tempo}: beat {beat * 1000:.1f} ms '
          f'(original {period * 1000:.1f} ms), song {song_s:.2f} s')
    gain_mix = 96
    for attempt in range(8):
        info = mid2it_ffg.convert(str(SAMPLES), str(mid), str(out), f'jl_{NAME}', gain_mix,
                                  loop_tick=music_beats * PPQ, rpb=4,
                                  layers=mix.layers, voices=mix.voices)
        data = bytearray(fit_snesmod(out.read_bytes()))
        data[51] = tempo
        set_family_gv(data, mix.gv)
        out.write_bytes(bytes(data))
        size, real = build_hq.smconv_size(out), build_hq.aram_size(out)
        if size is None or size > build_hq.BUDGET or real is None or real > build_hq.REAL_BUDGET:
            raise SystemExit(f'{NAME}: {size}/{real} bytes > '
                             f'{build_hq.BUDGET}/{build_hq.REAL_BUDGET} ARAM budget')
        build_hq.export_spc(out, spc)
        # loudness from the first LOUDNESS_SECONDS, the peak from the whole
        # song: the last chorus (~150-200 s) runs ~2 dB hotter than the start
        x = render_long(spc, int(song_s) + 1)
        peak = int(abs(x).max())
        if peak == 0:
            raise SystemExit(f'{NAME}: silent render')
        rms = float(np.sqrt(np.mean(x[:LOUDNESS_SECONDS * 64000].astype(float) ** 2)))
        gain = min(reference_rms / rms, build_hq.TARGET_PEAK / peak)
        want = max(16, min(128, int(round(gain_mix * gain))))
        if (abs(want - gain_mix) <= 2 and peak <= build_hq.TARGET_PEAK) or attempt == 7:
            break
        gain_mix = min(want, gain_mix - 1) if peak > build_hq.TARGET_PEAK else want
    assert len(layout(out.read_bytes())[3]) <= MAX_PATTERNS
    boost = min(128, int(round(gain_mix * BOOST)))
    if boost != gain_mix:
        data[48] = boost
        out.write_bytes(bytes(data))
        build_hq.export_spc(out, spc)
        scaled = peak * boost / gain_mix
        if scaled > 32000:
            raise SystemExit(f'{NAME}: +20% would clip (peak {scaled:.0f})')
        gain_mix = boost
    info['mix'] = gain_mix
    x = render_long(spc, int(song_s) + 3)
    tail = x[int(song_s + 1) * 64000:]
    if len(tail) and abs(tail).max() > 64:
        raise SystemExit(f'{NAME}: module does not go silent after {song_s:.1f} s')
    peak = int(abs(x).max())
    rms = float(np.sqrt(np.mean(x[:LOUDNESS_SECONDS * 64000].astype(float) ** 2)))
    info.update(bpm=tempo, smconvBytes=size, aramBytes=real, rawPeak=peak, rms=rms,
                beatSeconds=beat, musicBeats=music_beats, songSeconds=round(song_s, 3))
    print(f'  -> {out.name}: {size} B (ARAM {real} B), mix {gain_mix}, '
          f'peak {peak}, lost notes {info["lostNotes"]}')
    return info, song_s, x


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    info, _, x = build(OUT / f'{NAME}.it', ROOT / f'music/ffg_hq/spc/jl_{NAME}.spc')
    build_hq.mp3(x, ROOT / f'music/ffg_hq/previews/jl_{NAME}_hq.mp3')
    (OUT / 'report.json').write_text(json.dumps(info, indent=2) + '\n')


if __name__ == '__main__':
    main()
