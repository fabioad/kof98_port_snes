#!/usr/bin/env python3
"""Extract Chun-Li's ending music from Street Fighter II (USA) for SNES.

The ending has two songs (sound driver ids):
    0x25  cemetery scene   (ending state 0, table $07:8390[5])
    0x24  changing clothes (Chun-Li handler $80:F3F0, sub-state 2, $80:F4A7)

How it works: the title-music call at $80:929B (lda #$11 / jsr $8C03) is
overwritten in a temporary ROM copy with a small program that primes the
APU like the real game does after the M. Bison fight (stage blocks
0x34/0x36, Bison stage song 0x1B -> sample bank 0x4B), then plays the
target song(s) and parks the main thread in 'bra *' so nothing else talks
to the APU. Audio is recorded from the Snes9x libretro core at the native
S-DSP rate (32040 Hz).

Outputs (in --out-dir):
    sf2_chunli_ending_<scene>_full.wav   44.1 kHz, intro + loops + fade
    sf2_chunli_ending_<scene>_loop.wav   32040 Hz, intro + exactly one loop,
                                         with a RIFF 'smpl' loop point
    sf2_chunli_ending_music.json         loop points / metadata

    python3 tools/extract_sf2_chunli_ending.py \
        --rom "assets/cj_ending/Street Fighter II (USA).sfc" \
        --out-dir assets/cj_ending
"""
import argparse
import ctypes as C
import json
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from calibration.headless import Core  # noqa: E402

CORE = '/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so'
RATE = 32040
FPS = 60.0988
TITLE_CALL = 0x929B - 0x8000            # file offset of $80:929B (LoROM)
TITLE_BYTES = bytes.fromhex('a91120038c4c6081')
CUR_SONG = 0x17F7D                      # $7F:7F7D current song id

# Context the game has when the ending starts (after the Bison fight).
PRIME = ['u:34', 'u:36', 'p:1B']

SONGS = [
    # name, sequence, approx loop length (s), loop start (s from request)
    ('cemiterio', PRIME + ['p:25'], 32.2477, 41.51, 0x25),
    ('roupa', PRIME + ['p:25', 'p:24'], 6.9034, 10.55, 0x24),
]


def build(seq):
    code = bytearray(b'\xe2\x30')                       # sep #$30
    for item in seq:
        kind, val = item.split(':')
        v = int(val, 16)
        if kind == 'u':                                 # raw block upload
            code += bytes([0xa9, v, 0xa0, 0xf9, 0x20, 0x2a, 0x8b])
        else:                                           # play song
            code += bytes([0xa9, v, 0x20, 0x03, 0x8c])
    return code + b'\x80\xfe'                           # bra *


def record(rom, seq, seconds, tmp):
    data = bytearray(Path(rom).read_bytes())
    if data[TITLE_CALL:TITLE_CALL + 8] != TITLE_BYTES:
        raise SystemExit('ROM nao bate com Street Fighter II (USA)')
    code = build(seq)
    data[TITLE_CALL:TITLE_CALL + len(code)] = code
    patched = Path(tmp) / 'sf2_patched.sfc'
    patched.write_bytes(data)
    last = int(seq[-1].split(':')[1], 16)

    core = Core(CORE, patched)
    buf = bytearray()
    capture = [False]
    typ = C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)

    def batch(ptr, n):
        if capture[0]:
            buf.extend(C.string_at(ptr, n * 4))
        return n
    cb = typ(batch)
    core.callbacks.append(cb)
    core.lib.retro_set_audio_sample_batch.argtypes = [typ]
    core.lib.retro_set_audio_sample_batch(cb)
    for _ in range(3000):
        core.step()
        if core.ram[CUR_SONG] == last:
            break
    else:
        raise SystemExit(f'musica {last:#x} nunca foi requisitada')
    capture[0] = True
    core.step(int(seconds * FPS))
    core.close()
    return np.frombuffer(bytes(buf), '<i2').reshape(-1, 2).copy()


def find_loop_len(mono, approx, t):
    """Refine the loop length (samples) by waveform matching."""
    w = RATE * 3
    l0 = int(approx * RATE)
    seg = mono[t:t + w]
    return min(range(l0 - 300, l0 + 300),
               key=lambda n: np.abs(mono[t + n:t + n + w] - seg).mean())


def write_wav(path, pcm, rate, loop=None):
    body = pcm.astype('<i2').tobytes()
    fmt = struct.pack('<HHIIHH', 1, 2, rate, rate * 4, 4, 16)
    chunks = b'fmt ' + struct.pack('<I', len(fmt)) + fmt
    chunks += b'data' + struct.pack('<I', len(body)) + body
    if loop:
        start, end = loop
        smpl = struct.pack('<9I', 0, 0, round(1e9 / rate), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack('<6I', 0, 0, start, end - 1, 0, 0)
        chunks += b'smpl' + struct.pack('<I', len(smpl)) + smpl
    Path(path).write_bytes(b'RIFF' + struct.pack('<I', 4 + len(chunks)) + b'WAVE' + chunks)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--rom', default=str(ROOT / 'assets/cj_ending/Street Fighter II (USA).sfc'))
    ap.add_argument('--out-dir', default=str(ROOT / 'assets/cj_ending'))
    ap.add_argument('--loops', type=int, default=2, help='loops in the _full file')
    ap.add_argument('--fade', type=float, default=8.0)
    args = ap.parse_args()
    out = Path(args.out_dir)
    out.mkdir(parents=True, exist_ok=True)
    meta = {'source': 'Street Fighter II (USA).sfc', 'rate_native': RATE, 'tracks': {}}

    with tempfile.TemporaryDirectory() as tmp:
        for name, seq, approx, loop_s, sid in SONGS:
            total = loop_s + approx * (args.loops + 1) + args.fade + 5
            pcm = record(args.rom, seq, total, tmp)
            mono = pcm.astype(np.float64).mean(1)
            start = int(np.argmax(np.abs(mono) > 20))
            # skip any tail of the previous song before the target starts
            if name == 'roupa':
                start = max(start, int(0.02 * RATE))
            loop_at = int(round(loop_s * RATE))
            length = find_loop_len(mono, approx, loop_at + RATE * 2)
            loop_end = loop_at + length

            stem = f'sf2_chunli_ending_{name}'
            seg = pcm[start:loop_end]
            write_wav(out / f'{stem}_loop.wav', seg, RATE,
                      loop=(loop_at - start, loop_end - start))

            full_end = loop_at + length * args.loops + int(args.fade * RATE)
            full = pcm[start:full_end].astype(np.float64)
            nf = int(args.fade * RATE)
            full[-nf:] *= np.linspace(1, 0, nf)[:, None]
            native = Path(tmp) / f'{stem}_native.wav'
            write_wav(native, np.clip(full, -32768, 32767).astype('<i2'), RATE)
            subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(native),
                            '-af', 'aresample=44100:resampler=soxr', '-c:a', 'pcm_s16le',
                            str(out / f'{stem}_full.wav')], check=True)

            meta['tracks'][name] = {
                'song_id': hex(sid),
                'loop_file': f'{stem}_loop.wav',
                'full_file': f'{stem}_full.wav',
                'loop_start_sample': loop_at - start,
                'loop_end_sample': loop_end - start,
                'loop_length_samples': length,
                'loop_start_s': round((loop_at - start) / RATE, 4),
                'loop_length_s': round(length / RATE, 4),
            }
            print(f'{name}: song {sid:#x} loop {(loop_at - start) / RATE:.3f}s + '
                  f'{length / RATE:.4f}s ({length} amostras)')

    (out / 'sf2_chunli_ending_music.json').write_text(json.dumps(meta, indent=2) + '\n')


if __name__ == '__main__':
    main()
