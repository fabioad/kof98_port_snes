#!/usr/bin/env python3
"""CJ ending songs: transcribed SF2 MIDIs -> SNESMOD .it with the Dracula X
BRR instruments (the port's bank; set MUSIC_BANK to the Capcom pack to
rebuild the old versions).

The two MIDIs come from tools/audio_to_midi.py run on the SF2 Chun-Li ending
recordings (intro + one loop).  Their timing is the recording's, so before
the conversion each song is re-gridded on the SF2 loop point:

  * the loop length (sf2_chunli_ending_music.json) is a whole number of
    beats; that fixes the beat period, and the loop start falls on a beat;
  * every note is re-timed on that constant-tempo grid (tick 0 = the beat
    the intro starts on), and the module ends exactly at the loop end;
  * mid2it_ffg splits the patterns at the loop start and the last row jumps
    there (Bxx), so the intro plays once and the loop repeats like the SF2
    driver did.

Each module is kept inside the SNESMOD ARAM budget and its IT global volume
is normalised to the loudness of the survival-ending module (crystal) on the
emulated S-DSP, as music/ffg_hq/tools/build_hq.py does for the other songs.

    python3 tools/build_cj_music.py            # writes assets/audio/cj/*.it
"""
import json
import os
import sys
import tempfile
from pathlib import Path

import mido
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'music/ffg_hq/tools'))
import build_hq                                                   # noqa: E402
import mid2it_ffg                                                 # noqa: E402
from it_pattern_limit import fit_snesmod, layout, MAX_PATTERNS    # noqa: E402

CJ = ROOT / 'assets/cj_ending'
OUT = ROOT / 'assets/audio/cj'
# Instrument bank.  The port uses the Dracula X timbres; the Capcom bank is
# kept for comparison (MUSIC_BANK=music/ffg_hq/capcom rebuilds the old pack).
SAMPLES = Path(os.environ.get('MUSIC_BANK')
               or (ROOT / 'music/kof98_dx_soundtest/dx_bank'))
PREVIEW = ROOT / 'music/ffg_hq/previews'
# survival-ending song, repaired SPC export (assets/audio/menu/crystal.spc is
# the raw smconv export and renders silent under GME)
REFERENCE = ROOT / 'music/ffg_hq/spc/menu_crystal.spc'
PPQ = 480

# module name -> SF2 track name (sf2_chunli_ending_music.json)
SONGS = {'cemiterio': 'cemiterio', 'roupa': 'roupa'}


def notes_seconds(path):
    """-> [(start_s, end_s, note, velocity, channel)], {channel: program}"""
    mf = mido.MidiFile(str(path))
    t, on, notes, progs = 0.0, {}, [], {}
    for m in mf:
        t += m.time
        if m.type == 'program_change':
            progs[m.channel] = m.program
        elif m.type == 'note_on' and m.velocity:
            on.setdefault((m.channel, m.note), []).append((t, m.velocity))
        elif m.type in ('note_on', 'note_off') and on.get((m.channel, m.note)):
            s, v = on[(m.channel, m.note)].pop(0)
            notes.append((s, t, m.note, v, m.channel))
    return notes, progs


def regrid(name, track):
    """Write a constant-tempo MIDI aligned on the loop -> (path, loop tick, bpm)."""
    meta = json.loads((CJ / 'sf2_chunli_ending_music.json').read_text())['tracks'][track]
    src = CJ / f'sf2_chunli_ending_{track}_loop.mid'
    bpm_est = json.loads(src.with_suffix('.json').read_text())['bpm']
    loop_s, loop_len = meta['loop_start_s'], meta['loop_length_s']
    beats = max(1, round(loop_len * bpm_est / 60))
    period = loop_len / beats
    k0 = round(loop_s / period)                     # intro length in beats
    t0 = loop_s - k0 * period                       # time of tick 0
    end = (k0 + beats) * PPQ
    notes, progs = notes_seconds(src)
    # The loop point is on a beat, but the transcribed onsets carry a constant
    # detection latency.  Shift the notes (not the loop) by the offset that
    # best fits them on the row grid; triplets only when clearly better.
    onsets = np.array([n[0] for n in notes]) - t0
    fits = {}
    for rpb in (4, 6):
        step = period / rpb
        cands = np.linspace(-step / 2, step / 2, 41)
        errs = [np.mean(np.abs((onsets - d) / step - np.round((onsets - d) / step)))
                for d in cands]
        i = int(np.argmin(errs))
        fits[rpb] = (errs[i], cands[i])
    rpb = 6 if fits[6][0] < 0.6 * fits[4][0] else 4
    err, delta = fits[rpb]
    t0 += delta
    print(f'  grid: 16ths err {fits[4][0]:.3f}, triplets err {fits[6][0]:.3f} '
          f'-> {rpb} rows/beat, onset offset {delta * 1000:+.0f} ms')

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
            b = min(end, round((e - t0) / period * PPQ))
            if a >= end:
                continue
            b = max(b, a + 1)
            ev.append((a, 1, mido.Message('note_on', channel=ch, note=p, velocity=v)))
            ev.append((b, 0, mido.Message('note_off', channel=ch, note=p, velocity=0)))
        tr = mido.MidiTrack()
        if ch != 9:
            tr.append(mido.Message('program_change', channel=ch, program=progs.get(ch, 0), time=0))
        last = 0
        for tick, _, msg in sorted(ev, key=lambda x: (x[0], x[1])):
            msg.time = tick - last
            last = tick
            tr.append(msg)
        tr.append(mido.MetaMessage('end_of_track', time=max(0, end - last)))
        mid.tracks.append(tr)
    tmp = Path(tempfile.mkdtemp(prefix='cj_music_')) / f'{name}.mid'
    mid.save(str(tmp))
    print(f'{name}: loop {beats} beats, intro {k0} beats, '
          f'{60 / period:.2f} BPM (tick 0 at {t0:+.3f} s)')
    return tmp, rpb, period, k0, beats


def snesmod_tempo(period):
    """IT tempo byte giving SNESMOD the tick closest to period/24.

    SNESMOD's Module_ChangeTempo sets timer 0 (8 kHz) to floor($5000 / T),
    so a tick lasts floor(20480 / T) / 8000 s instead of IT's 2.5 / T s --
    about 2% slower at these tempos.  The songs have no Txx, so only the
    header's initial tempo needs the correction.
    """
    tick = period / 24                       # rows/beat * speed = 24 ticks
    return min(range(32, 256), key=lambda t: abs((20480 // t) / 8000 - tick))


def build(name, track, reference_rms):
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / f'{name}.it'
    spc = ROOT / f'music/ffg_hq/spc/cj_{name}.spc'
    mid, rpb, period, intro_beats, loop_beats = regrid(name, track)
    loop_tick = intro_beats * PPQ
    tempo = snesmod_tempo(period)
    beat = 24 * (20480 // tempo) / 8000      # real beat length on SNESMOD
    intro_s, loop_s = intro_beats * beat, loop_beats * beat
    print(f'  SNESMOD tempo {tempo}: beat {beat * 1000:.1f} ms '
          f'(original {period * 1000:.1f} ms), intro {intro_s:.2f} s, loop {loop_s:.2f} s')
    seconds = int(intro_s + loop_s) + 1
    mix = 96
    for attempt in range(8):
        info = mid2it_ffg.convert(str(SAMPLES), str(mid), str(out), f'cj_{name}', mix,
                                  loop_tick=loop_tick, rpb=rpb)
        data = bytearray(fit_snesmod(out.read_bytes()))
        data[51] = tempo                      # IT header: initial tempo
        out.write_bytes(bytes(data))
        size, real = build_hq.smconv_size(out), build_hq.aram_size(out)
        if size is None or size > build_hq.BUDGET or real is None or real > build_hq.REAL_BUDGET:
            raise SystemExit(f'{name}: {size}/{real} bytes > '
                             f'{build_hq.BUDGET}/{build_hq.REAL_BUDGET} ARAM budget')
        build_hq.export_spc(out, spc)
        x = build_hq.render(spc, seconds)
        peak = int(abs(x).max())
        if peak == 0:
            raise SystemExit(f'{name}: silent render')
        rms = float(np.sqrt(np.mean(x.astype(float) ** 2)))
        gain = min(reference_rms / rms, build_hq.TARGET_PEAK / peak)
        want = max(16, min(128, int(round(mix * gain))))
        if abs(want - mix) <= 2 or attempt == 7:
            break
        mix = want
    assert len(layout(out.read_bytes())[3]) <= MAX_PATTERNS
    # Preview: intro + two passes of the loop, so the jump can be heard.
    x = build_hq.render(spc, int(intro_s + 2 * loop_s) + 1)
    build_hq.mp3(x, PREVIEW / f'cj_{name}_hq.mp3')
    info.update(bpm=tempo, smconvBytes=size, aramBytes=real, rawPeak=peak, rms=rms,
                loopRow=intro_beats * rpb, introSeconds=round(intro_s, 3),
                loopSeconds=round(loop_s, 3))
    print(f'  -> {out.relative_to(ROOT)}: {size} B (ARAM {real} B), mix {mix}, '
          f'peak {peak}, lost notes {info["lostNotes"]}')
    return info


def main():
    ref = build_hq.render(REFERENCE, 60)
    reference_rms = float(np.sqrt(np.mean(ref.astype(float) ** 2)))
    if reference_rms < 100:
        raise SystemExit(f'{REFERENCE}: reference renders silent')
    report = {name: build(name, track, reference_rms) for name, track in SONGS.items()}
    (OUT / 'report.json').write_text(json.dumps(report, indent=2) + '\n')


if __name__ == '__main__':
    main()
