#!/usr/bin/env python3
"""Jason & Lucia ending song: music/gta6op.mid -> SNESMOD .it with the
Capcom (Final Fight Guy) BRR instruments.

gta6op.mid comes from tools/audio_to_midi.py: its tempo map is one tempo
event per tracked beat, with the recording's timing.  Like the CJ songs
(tools/build_cj_music.py) the notes are re-gridded before the conversion:

  * the beat period is the median of the tracked beats and the grid phase
    is fitted on the note onsets (transcription latency);
  * one constant tempo, with the IT tempo byte corrected for SNESMOD's timer;
  * the song plays once: after the last note a silent bar loops on itself
    (Bxx), so the module never restarts under the ending's last fade.

The real song length on SNESMOD goes to assets/audio/jl/report.json; the
ending (tools/build_jl_ending.py) times its scenes from it.

    python3 tools/build_jl_music.py
"""
import json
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
OUT = ROOT / 'assets/audio/jl'
NAME = 'gta6op'
LOUDNESS_SECONDS = 90
GHOST_VELOCITY = 55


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


def regrid():
    notes, progs = notes_seconds(SRC)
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


def main():
    ref = build_hq.render(REFERENCE, 60)
    reference_rms = float(np.sqrt(np.mean(ref.astype(float) ** 2)))
    if reference_rms < 100:
        raise SystemExit(f'{REFERENCE}: reference renders silent')
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / f'{NAME}.it'
    spc = ROOT / f'music/ffg_hq/spc/jl_{NAME}.spc'
    mid, period, music_beats = regrid()
    tempo = snesmod_tempo(period)
    beat = 24 * (20480 // tempo) / 8000
    song_s = music_beats * beat
    print(f'  SNESMOD tempo {tempo}: beat {beat * 1000:.1f} ms '
          f'(original {period * 1000:.1f} ms), song {song_s:.2f} s')
    mix = 96
    for attempt in range(8):
        info = mid2it_ffg.convert(str(SAMPLES), str(mid), str(out), f'jl_{NAME}', mix,
                                  loop_tick=music_beats * PPQ, rpb=4)
        data = bytearray(fit_snesmod(out.read_bytes()))
        data[51] = tempo
        out.write_bytes(bytes(data))
        size, real = build_hq.smconv_size(out), build_hq.aram_size(out)
        if size is None or size > build_hq.BUDGET or real is None or real > build_hq.REAL_BUDGET:
            raise SystemExit(f'{NAME}: {size}/{real} bytes > '
                             f'{build_hq.BUDGET}/{build_hq.REAL_BUDGET} ARAM budget')
        build_hq.export_spc(out, spc)
        x = build_hq.render(spc, LOUDNESS_SECONDS)
        peak = int(abs(x).max())
        if peak == 0:
            raise SystemExit(f'{NAME}: silent render')
        rms = float(np.sqrt(np.mean(x.astype(float) ** 2)))
        gain = min(reference_rms / rms, build_hq.TARGET_PEAK / peak)
        want = max(16, min(128, int(round(mix * gain))))
        if abs(want - mix) <= 2 or attempt == 7:
            break
        mix = want
    assert len(layout(out.read_bytes())[3]) <= MAX_PATTERNS
    x = render_long(spc, int(song_s) + 3)
    tail = x[int(song_s + 1) * 64000:]
    if len(tail) and abs(tail).max() > 64:
        raise SystemExit(f'{NAME}: module does not go silent after {song_s:.1f} s')
    build_hq.mp3(x, ROOT / f'music/ffg_hq/previews/jl_{NAME}_hq.mp3')
    info.update(bpm=tempo, smconvBytes=size, aramBytes=real, rawPeak=peak, rms=rms,
                beatSeconds=beat, musicBeats=music_beats, songSeconds=round(song_s, 3))
    (OUT / 'report.json').write_text(json.dumps(info, indent=2) + '\n')
    print(f'  -> {out.relative_to(ROOT)}: {size} B (ARAM {real} B), mix {mix}, '
          f'peak {peak}, lost notes {info["lostNotes"]}')


if __name__ == '__main__':
    main()
