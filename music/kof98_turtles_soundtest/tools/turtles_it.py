#!/usr/bin/env python3
"""MIDI -> IT (SNESMOD) arranged the way Turtles in Time's driver plays.

What the game's own driver does, measured on its 31 songs, and is copied here:

  * no DSP echo at all: the sound is dry.  Space comes from a second voice
    that repeats the melody ~200 ms later at 57% of the volume;
  * notes keep a constant volume and are cut hard (8 ms), so they are tight.
    Only the short synth waves decay, at the ADSR rates below;
  * the balance between instruments (DSP volumes in MIX);
  * power chords are one sample, one voice.

Unlike the General MIDI map of mid2it_ffg, every MIDI channel gets its part by
hand (songs.py): the files mark bass lines as nylon guitar, for instance.
"""
import collections
import json
import math
import struct
import sys
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "music/ffg_hq/tools"))
sys.path.insert(0, str(ROOT / "tools"))
from it_pattern_limit import MAX_PATTERNS, encode_pattern                       # noqa: E402
import mid2it_ffg as M                                            # noqa: E402

NCH = 8
BANK = HERE / "bank"
NOTE_CUT = 254
GHOST_MS, GHOST_LEVEL = 200, 0.57

# instrument: (sample, DSP volume in the game, decay time constant in s,
#              priority, lowest note, highest note, pan 0..64)
# Notes outside the range are moved by octaves into it: the game keeps each
# sample near the pitch it was made for.
MIX = {
    "slap":    ("slap",    23, None, 90, 24, 52, 32),
    "power":   ("power",   16, None, 85, 38, 62, 28),
    "power2":  ("power",   13, None, 78, 38, 62, 40),
    "lead":    ("lead",    22, None, 96, 46, 84, 32),
    "brass":   ("lead",    18, None, 88, 46, 84, 36),
    "strings": ("strings", 15, None, 70, 41, 86, 40),
    "clav":    ("clav",    14, 0.32, 76, 36, 72, 24),
    "fm":      ("fm",      11, 2.0,  80, 48, 92, 38),
    "glass":   ("glass",    9, 1.5,  80, 48, 84, 24),
    "bell":    ("bell",    12, 1.0,  74, 60, 98, 44),
    "saw":     ("saw",     12, None, 72, 48, 86, 26),
    "flute":   ("flute",   12, None, 72, 48, 90, 40),
    "orch":    ("orch",    24, None, 92, 40, 51, 32),
}
SOFT = 0.55                        # level of an octave double under a lead

# piece: (sample, IT note at 32 kHz = 60, DSP volume, seconds, priority, pan)
# The pitches are the ones the game uses (pitch register / 0x1000).
semis = lambda reg: 60 + 12 * math.log2(reg / 4096)
KIT = {
    "kick":  ("kick",   1604, 26, 0.13, 95, 32),
    "snare": ("snare",  4044, 25, 0.30, 94, 32),
    "hat":   ("hat",    3816, 17, 0.08, 40, 38),
    "ohat":  ("cymbal", 4808, 13, 0.16, 45, 38),
    "crash": ("cymbal", 2700, 18, 1.00, 60, 26),
    "ride":  ("cymbal", 5700,  8, 0.12, 42, 42),
    "tom1":  ("tom",    2700, 26, 0.30, 75, 40),
    "tom2":  ("tom",    2140, 26, 0.35, 75, 32),
    "tom3":  ("tom",    1800, 26, 0.40, 75, 24),
}
DRUM = {35: "kick", 36: "kick", 38: "snare", 40: "snare", 39: "snare", 37: "snare",
        41: "tom3", 43: "tom3", 45: "tom2", 47: "tom2", 48: "tom1", 50: "tom1",
        60: "tom1", 61: "tom2", 62: "tom1", 63: "tom1", 64: "tom2",
        42: "hat", 44: "hat", 46: "ohat", 54: "hat", 69: "hat", 70: "hat",
        49: "crash", 57: "crash", 55: "crash", 52: "crash",
        51: "ride", 53: "ride", 59: "ride"}
DRUM_LEVEL = {37: 0.5, 54: 0.7}
CYMBAL_LOOP = 1024                 # the noise loops, so a crash can ring out
LOUD = 64 / 26                     # the kick, the loudest part, at full scale


def tempo_byte(us_per_beat):
    """IT tempo whose SNESMOD tick is the closest to 1/24 beat.

    The driver's timer is floor(20480 / T) / 8 ms, not IT's 2500 / T ms."""
    tick = us_per_beat / 1e6 / 24
    return min(range(32, 256), key=lambda t: abs((20480 // t) / 8000 - tick))


def timing(us_per_beat, speed):
    """(ticks per row, IT tempo) for a beat of 24 ticks at the normal speed.

    A tick cannot be shorter than 10 ms (250 BPM); a faster stretch gets
    fewer ticks per row instead."""
    for sp in range(speed, 0, -1):
        t = tempo_byte(us_per_beat * speed / sp)
        want = us_per_beat / 1e6 / 24 * speed / sp
        if abs((20480 // t) / 8000 / want - 1) < 0.02:
            return sp, t
    raise SystemExit(f"tempo out of range: {us_per_beat} us per beat")


def fold(note, lo, hi):
    while note < lo:
        note += 12
    while note > hi:
        note -= 12
    return note


def load_bank():
    meta = json.loads((BANK / "bank.json").read_text())["samples"]
    for name, m in meta.items():
        w = wave.open(str(BANK / f"{name}.wav"))
        m["pcm"] = list(struct.unpack("<%dh" % w.getnframes(), w.readframes(w.getnframes())))
    return meta


# Constant volume.  An instrument needs an envelope even for this: without one
# SNESMOD fades the note out while the key is still down (its test of the key
# flag in Channel_ProcessEnvelope is reversed) and it is gone in 50 ms.
FLAT = ([(0, 64), (8, 64)], 0)


def decay_envelope(tau, tick_s):
    """exponential decay as IT nodes; no sustain, the note cut ends it"""
    nodes = []
    for t in (0, .08, .2, .4, .7, 1.1, 1.6, 2.4, 3.6):
        node = (int(round(t * tau / tick_s)), int(round(64 * math.exp(-t))))
        if not nodes or 0 < node[0] - nodes[-1][0] and node[1] < nodes[-1][1]:
            nodes.append(node)
    # SNESMOD keeps segment lengths in a byte: split the long ones
    out = nodes[:1]
    for t, v in nodes[1:]:
        t0, v0 = out[-1]
        n = -(-(t - t0) // 200)
        out += [(t0 + (t - t0) * k // n, round(v0 + (v - v0) * k / n)) for k in range(1, n + 1)]
    return out, None


class Part:
    """how a MIDI channel is played

    voice    instrument of MIX; None drops the channel
    shift    semitones
    chord    'all'    every note sounds
             'top'    highest note; octave doubles below it become soft extras
             'power'  one power chord on the root
             'low'    lowest note
    extra    instrument of the notes that 'top'/'low' leave out (None: dropped)
    ghost    the delayed copy
    gain     over the game's volume
    drums    the channel is a drum kit
    """

    def __init__(self, voice, shift=0, chord="all", extra="same", ghost=None,
                 gain=1.0, drums=False):
        self.voice, self.shift, self.chord, self.gain = voice, shift, chord, gain
        self.extra = voice if extra == "same" else extra
        self.ghost = voice in ("lead", "fm", "glass", "brass") if ghost is None else ghost
        self.drums = drums


DRUMS = Part(None, drums=True)


def power_root(notes):
    s = set(notes)
    for n in sorted(s):
        if n + 7 in s:
            return n
    lo = min(s)
    if len(s) == 2 and lo + 5 in s:       # inverted: the fifth is below
        return lo + 5
    return lo


def convert(mid, out, name, parts, mix=128, max_seconds=None, rpb=None, loop_tick=None,
            ghosts=2, gains=None, linear=False, tempo=None):
    """parts: {channel or (channel, program): Part}.
    linear: one pattern per order (approved_music.play_once needs it)
    tempo: fixed IT tempo of a song without tempo changes
    ghosts: 0 none, 1 only for 'lead' and 'brass', 2 all."""
    bank = load_bank()
    notes, tempos, ppq, end = M.read_midi(str(mid))
    total = -(-end // ppq) * ppq
    if max_seconds:                               # same cut as build_hq's packs
        t = 0.0
        for tick in range(0, total, ppq * 4):
            seg = [u for tt, u in tempos if tt <= tick]
            t += 4 * (seg[-1] if seg else tempos[0][1]) / 1e6
            if t > max_seconds:
                total = min(total, tick + ppq * 4)
                break
        notes = [(a, min(b, total)) + tuple(r) for a, b, *r in notes if a < total]
    if rpb:
        speed = 24 // rpb
    else:
        rpb, speed, _ = M.choose_grid(notes, ppq)
    row = lambda t: int(round(t * rpb / ppq))
    span = collections.Counter()                  # the tempo most of the song has
    for (a, u), b in zip(tempos, [t for t, _ in tempos[1:]] + [total]):
        span[u] += b - a
    beat_s = span.most_common(1)[0][0] / 1e6
    tick_s = beat_s / 24
    row_s = beat_s / rpb
    delay = max(1, round(GHOST_MS / 1000 / row_s))
    gains = gains or {}

    def part_of(ch, prog):
        return parts.get((ch, prog), parts.get(ch, DRUMS if ch == 9 else None))

    used = {n[4] for n in notes}
    missing = [c for c in used if part_of(c, None) is None and c not in parts
               and not any(isinstance(k, tuple) and k[0] == c for k in parts)]
    if missing:
        raise SystemExit(f"{name}: channels without a part: {missing}")

    # ---- level of every channel -------------------------------------------
    level = {c: float(np.percentile([n[3] for n in notes if n[4] == c], 90)) for c in used}
    pitched = [v for c, v in level.items() if c != 9]
    loudest = max(pitched) if pitched else 1.0

    samples, smp_of, insts, ins_of = [], {}, [], {}

    def sample(key):
        if key not in smp_of:
            m = bank[key]
            loop = (m["loop"], m["length"]) if m["loop"] is not None else None
            if key == "cymbal":
                loop = (CYMBAL_LOOP, m["length"])
            c5 = int(round(261.626 * m["period"])) if m["period"] else 32000
            samples.append((f"tmnt {key}", m["pcm"], c5, loop, 64))
            smp_of[key] = len(samples) - 1
        return smp_of[key]

    def instrument(kind, pan, scale):
        gv = max(1, min(128, round(128 * scale)))
        key = (kind, pan, gv)
        if key not in ins_of:
            if kind in KIT:
                env = FLAT
                if kind in ("crash", "ohat", "ride"):
                    env = decay_envelope({"crash": .38, "ohat": .09, "ride": .06}[kind], tick_s)
                smp = sample(KIT[kind][0])
            else:
                smp = sample(MIX[kind][0])
                tau = MIX[kind][2]
                env = decay_envelope(tau, tick_s) if tau else FLAT
            insts.append((kind, smp, 0, pan, env, gv))
            ins_of[key] = len(insts)
        return ins_of[key]

    # ---- events: (row, end row, tick cut, note, instrument, vol, prio, line, soft)
    evs = []
    seen = set()

    def add(r0, r1, cut, note, ins, vol, prio, line, soft=False):
        if (r0, ins, note) in seen:
            return
        seen.add((r0, ins, note))
        evs.append((r0, r1, cut, note, ins, max(4, min(64, round(vol))), prio, line, soft))

    drum_p90 = {}
    for n in notes:
        p = part_of(n[4], n[5])
        if p and p.drums and n[2] in DRUM:
            drum_p90.setdefault(DRUM[n[2]], []).append(n[3])
    drum_p90 = {k: float(np.percentile(v, 90)) for k, v in drum_p90.items()}

    groups = collections.defaultdict(list)
    for st, en, nt, v, ch, prog, _ in notes:
        p = part_of(ch, prog)
        if p is None or (p.voice is None and not p.drums):
            continue
        if p.drums:
            if nt not in DRUM:
                continue
            piece = DRUM[nt]
            _, reg, dv, secs, prio, pan = KIT[piece]
            vol = 64 * min(1, v / drum_p90[piece]) ** 0.7 * DRUM_LEVEL.get(nt, 1)
            ins = instrument(piece, pan, dv * LOUD / 64 * gains.get(piece, 1))
            r0 = row(st)
            add(r0, r0 + max(1, round(secs / row_s)), None, round(semis(reg)), ins, vol,
                prio, piece)
        else:
            groups[(row(st), ch, prog)].append((nt + p.shift, st, en, v))

    for (r0, ch, prog), g in groups.items():
        p = part_of(ch, prog)
        top = {}
        for nt, st, en, v in g:                   # doubled notes: keep the longest
            if nt not in top or en > top[nt][1]:
                top[nt] = (st, en, v)
        tones = sorted(top)
        plan = []                                 # (instrument, note, soft)
        if p.chord == "power":
            plan = [(p.voice, power_root(tones), False)]
            span = (min(top[t][0] for t in tones), max(top[t][1] for t in tones),
                    max(top[t][2] for t in tones))
        elif p.chord in ("top", "low"):
            main = tones[-1] if p.chord == "top" else tones[0]
            plan = [(p.voice, main, False)]
            rest = [t for t in tones if t != main]
            if rest and p.extra:
                plan.append((p.extra, rest[-1] if p.chord == "top" else rest[0], True))
        else:
            plan = [(p.voice, t, False) for t in reversed(tones)]
        rel_ch = (level[ch] / loudest) ** 0.35
        for k, (voice, nt, soft) in enumerate(plan):
            _, dv, _, prio, lo, hi, pan = MIX[voice]
            st, en, v = span if p.chord == "power" else top[nt]
            note = fold(nt, lo, hi)
            vol = 64 * min(1, v / level[ch]) ** 0.7 * (SOFT if soft else 1)
            scale = dv * LOUD / 64 * p.gain * rel_ch
            ins = instrument(voice, pan, scale)
            length = (en - st) * rpb / ppq
            r1 = max(row(en), r0 + 1)
            cut = max(1, round(length * speed)) if length < 0.85 else None
            line = (ch, k)
            add(r0, r1, cut, note, ins, vol, prio - 3 * k, line, soft)
            if not soft and p.ghost and ghosts and (ghosts > 1 or voice in ("lead", "brass")):
                gi = instrument(voice, 64 - pan if pan != 32 else 46, scale)
                add(r0 + delay, r1 + delay, cut, note, gi, vol * GHOST_LEVEL, 10,
                    ("ghost", ch, k), True)

    # ---- voices ------------------------------------------------------------
    total_rows = row(total)
    evs = [e for e in evs if e[0] < total_rows]
    firm = sorted((e for e in evs if not e[8]), key=lambda e: (e[0], -e[6], -e[3]))
    soft = sorted((e for e in evs if e[8]), key=lambda e: (e[6] < 20, e[0], -e[5]))
    voice = [[] for _ in range(NCH)]              # per channel: [start, end, event]
    lost, home = 0, {}
    half = lambda e: e[0] + max(1, (e[1] - e[0]) // (4 if e[7] == "crash" else 2))
    for e in firm:
        free = [c for c in range(NCH) if not voice[c] or voice[c][-1][1] <= e[0]]
        if free:
            same = [c for c in free if voice[c] and voice[c][-1][2][7] == e[7]]
            # A line returns to its own channel, so that a section played
            # again gives the same pattern, stored once.
            own = home.setdefault(e[7], len(home) % NCH)
            c = own if own in free else same[0] if same else free[0]
        else:
            def worth(c):
                s, _, o = voice[c][-1]
                tail = isinstance(o[7], str) and e[0] >= half(o)
                return (0 if tail else o[6]) if s < e[0] else 999
            c = min(range(NCH), key=worth)
            if worth(c) >= e[6]:
                lost += 1
                continue
            voice[c][-1][1] = e[0]
        voice[c].append([e[0], min(e[1], total_rows), e])
    # Octave doubles and ghosts only use what is left, and never cut a note.
    placed = 0
    for e in soft:
        best = None
        for c in range(NCH):
            i = next((k for k, x in enumerate(voice[c]) if x[1] > e[0]), len(voice[c]))
            limit = voice[c][i][0] if i < len(voice[c]) else total_rows
            stop = min(e[1], limit)
            if stop - e[0] >= min(e[1] - e[0], max(1, delay)):
                near = i > 0 and voice[c][i - 1][2][7] == e[7]
                score = (stop - e[0], near)
                if best is None or score > best[0]:
                    best = (score, c, i, stop)
        if best:
            _, c, i, stop = best
            voice[c].insert(i, [e[0], stop, e])
            placed += 1

    # ---- rows --------------------------------------------------------------
    weight = [sum(x[2][6] for x in v if not x[2][8]) for v in voice]
    order = sorted(range(NCH), key=lambda c: -weight[c])
    cells = {}
    for new, old in enumerate(order):
        v = voice[old]
        for i, (r0, r1, e) in enumerate(v):
            _, _, cut, note, ins, vol, *_ = e
            cells[(r0, new)] = [note, ins, vol, 19 if cut else 0, 0xC0 | min(15, cut) if cut else 0]
            nxt = v[i + 1][0] if i + 1 < len(v) else total_rows
            if cut or isinstance(e[7], str):
                continue
            if r1 < nxt:
                cells[(r1, new)] = [NOTE_CUT, 0, None, 0, 0]
            elif i + 1 == len(v):
                # Held up to the end of the song: nothing would stop it when
                # the song loops, or when it plays only once.
                if r0 < total_rows - 1:
                    cells[(total_rows - 1, new)] = [NOTE_CUT, 0, None, 0, 0]
                else:
                    cells[(r0, new)][3:] = [19, 0xC0 | max(1, speed - 1)]

    def put_fx(r, cmd, arg):
        for c in reversed(range(NCH)):
            cell = cells.get((r, c))
            if cell is None:
                cells[(r, c)] = [None, 0, None, cmd, arg]
                return
            if cell[3] in (0, 19):
                cell[3], cell[4] = cmd, arg
                return
        raise SystemExit(f"{name}: no free effect slot at row {r}")

    pace = {0: timing(500000, speed)}             # row -> (speed, tempo)
    for t, u in tempos:
        if row(t) < total_rows:
            pace[row(t)] = timing(u, speed)
    if tempo:
        assert len({p for r, p in pace.items()}) == 1, "the song changes tempo"
        pace = {0: (pace[0][0], tempo)}
    changes = sorted(pace)
    seconds = 0.0
    for a, b in zip(changes, changes[1:] + [total_rows]):
        sp, tb = pace[a]
        seconds += (b - a) * sp * (20480 // tb) / 8000
        if sp != speed:                           # shorter rows: move the cuts
            for (r, _), cell in cells.items():
                if a <= r < b and cell[3] == 19:
                    cell[4] = 0xC0 | max(1, (cell[4] & 15) * sp // speed)
    for a, b in zip(changes, changes[1:]):
        if pace[a][0] != pace[b][0]:
            put_fx(b, 1, pace[b][0])
        if pace[a][1] != pace[b][1]:
            put_fx(b, 20, pace[b][1])
    speed0, bpm0 = pace[0]

    loop_row = row(loop_tick) if loop_tick else None
    if loop_row is not None:
        put_fx(total_rows - 1, 2, 0)              # the order number comes below
    # Values equal to the channel's previous one are left out and a repeated
    # pattern is stored once: about half the size, same notes.
    for size in (64, 128):
        starts = (list(range(0, total_rows, size)) if loop_row is None else
                  list(range(0, loop_row, size)) + list(range(loop_row, total_rows, size)))
        if loop_row is not None:
            jump = next(cell for c in range(NCH) if (cell := cells.get((total_rows - 1, c)))
                        and cell[3] == 2)
            jump[4] = starts.index(loop_row)
        patterns, orders = [], []
        for a, b in zip(starts, starts[1:] + [total_rows]):
            rows = []
            for r in range(a, b):
                line = []
                for c in range(NCH):
                    cell = cells.get((r, c))
                    if cell:
                        note, ins, vol, cmd, arg = cell
                        line.append((c, (note, ins or None, vol, (cmd, arg) if cmd else None)))
                rows.append(line)
            pat = (b - a, encode_pattern(rows)[8:])
            if linear or pat not in patterns:
                patterns.append(pat)
                orders.append(len(patterns) - 1)
            else:
                orders.append(patterns.index(pat))
        if len(patterns) <= MAX_PATTERNS:
            break
    it = bytearray(M.build_it(name, [i[:5] for i in insts], samples, patterns,
                              orders + [255], speed0, bpm0, [32] * NCH, mix))
    ordn = struct.unpack_from("<H", it, 0x20)[0]
    for k, ins in enumerate(insts):
        at = struct.unpack_from("<I", it, 0xC0 + ordn + 4 * k)[0]
        it[at + 0x18] = ins[5]
    Path(out).write_bytes(it)
    ghosts_all = sum(e[6] < 20 for e in soft)
    return dict(name=name, midi=Path(mid).name, rowsPerBeat=rpb, tempo=bpm0, rows=total_rows, seconds=round(seconds, 2),
                patterns=len(patterns), instruments=len(insts), samples=len(samples),
                notes=len(firm), lostNotes=lost, softPlaced=placed, softWanted=len(soft),
                ghostWanted=ghosts_all, ghostRows=delay, ghostMs=round(1000 * delay * row_s))
