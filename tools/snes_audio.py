#!/usr/bin/env python3
"""Sample preparation shared by the voice stream and the SPC sound effects.

Everything here runs at build time.  The S-DSP decodes the four BRR filters
in hardware, so a better encoder costs the console nothing.

* resample():        windowed-sinc rate conversion (no aliasing).
* gauss_emphasis():  compensates the treble the S-DSP interpolation removes.
* level():           peak target with a soft knee instead of hard clipping.
* encode_brr_many(): BRR with filters 0-3, chosen against the exact S-DSP
                     decoder.  Samples are encoded in parallel (numpy).
"""
import numpy as np

PEAK = 30000                    # headroom for the S-DSP 15-bit wrap
_SHIFTS = np.arange(13, dtype=np.int32)


def resample(pcm, src_rate, dst_rate, lobes=16):
    """Band-limited conversion; returns a float array."""
    x = np.asarray(pcm, dtype=np.float64)
    if src_rate == dst_rate or not len(x):
        return x
    step = src_rate / dst_rate
    cutoff = min(1.0, 0.94 / step)      # of the source Nyquist
    half = int(np.ceil(lobes / cutoff))
    ticks = np.arange(max(1, len(x) * dst_rate // src_rate)) * src_rate
    base, frac = ticks // dst_rate, ticks % dst_rate
    # The rates are integers, so only a few distinct phases ever occur.
    phases, phase = np.unique(frac, return_inverse=True)
    taps = np.arange(-half + 1, half + 1)
    dist = taps[None, :] - phases[:, None] / dst_rate
    kernel = np.sinc(dist * cutoff) * (0.5 + 0.5 * np.cos(np.pi * dist / half))
    kernel /= kernel.sum(axis=1, keepdims=True)
    padded = np.concatenate([np.zeros(half), x, np.zeros(half + 1)])
    windows = np.lib.stride_tricks.sliding_window_view(padded, 2 * half)
    return np.einsum("ij,ij->i", windows[base + 1], kernel[phase])


def gauss_emphasis(x, amount=0.3):
    """Raise the top of the band by the amount the S-DSP will take back.

    At a sample instant the interpolator is [370, 1305, 374] / 2049: -4 dB at
    a quarter of the sample rate and -11 dB at Nyquist.  Undoing all of it
    would also raise the images above Nyquist, so the boost stops short.
    """
    x = np.asarray(x, dtype=np.float64)
    if len(x) < 3:
        return x
    p = np.pad(x, 1)
    return (1 + 2 * amount) * x - amount * (p[:-2] + p[2:])


def trim(x, threshold=600):
    """Drop the near-silence at both ends."""
    x = np.asarray(x, dtype=np.float64)
    loud = np.nonzero(np.abs(x) >= threshold)[0]
    return x[loud[0]:loud[-1] + 1] if len(loud) else x[:0]


def cut(x, limit, fade):
    """Limit the length, fading the last samples when something was cut."""
    if limit is None or len(x) <= limit:
        return x
    x = np.array(x[:limit], dtype=np.float64)
    fade = min(fade, limit)
    x[limit - fade:] *= np.linspace(1, 0, fade)
    return x


def soft_limit(x, ceiling=PEAK, knee=0.8):
    x = np.asarray(x, dtype=np.float64)
    k = knee * ceiling
    span = ceiling - k
    a = np.abs(x)
    over = a > k
    y = x.copy()
    y[over] = np.sign(x[over]) * (k + span * np.tanh((a[over] - k) / span))
    return y


def rms(x):
    return float(np.sqrt(np.mean(np.square(x)))) if len(x) else 0.0


def level(x, target_rms=None, peak=PEAK, max_drive=2.0):
    """Normalise the peak, then reach target_rms through the soft knee."""
    x = np.asarray(x, dtype=np.float64)
    top = float(np.max(np.abs(x))) if len(x) else 0.0
    if not top:
        return x
    x = x * (peak / top)
    if target_rms:
        now = rms(x)
        if now < target_rms:
            x = soft_limit(x * min(max_drive, target_rms / now), peak)
            x *= peak / float(np.max(np.abs(x)))
    return x


def encode_brr_many(clips):
    """Encode one-shot clips; returns a list of BRR byte strings."""
    clips = [np.clip(np.rint(np.asarray(c, dtype=np.float64)), -32767, 32767)
             .astype(np.int32) for c in clips]
    clips = [c if len(c) else np.zeros(16, np.int32) for c in clips]
    blocks = np.array([(len(c) + 15) // 16 for c in clips])
    order = np.argsort(-blocks, kind="stable")
    top = int(blocks[order[0]]) if len(clips) else 0
    pcm = np.zeros((len(clips), top * 16), np.int32)
    for row, i in enumerate(order):
        pcm[row, :len(clips[i])] = clips[i]
    out = np.zeros((len(clips), top, 9), np.uint8)
    prev = np.zeros((len(clips), 2), np.int32)
    counts = blocks[order]
    shifts = _SHIFTS[None, None, :]
    for b in range(top):
        v = int(np.count_nonzero(counts > b))   # clips still running
        p1 = np.broadcast_to(prev[:v, 0, None, None], (v, 4, 13)).copy()
        p2 = np.broadcast_to(prev[:v, 1, None, None], (v, 4, 13)).copy()
        err = np.zeros((v, 4, 13), np.float64)
        if b == 0:
            err[:, 1:] = np.inf             # no history at key-on
        nibs = np.empty((16, v, 4, 13), np.int8)
        for s in range(16):
            want = pcm[:v, b * 16 + s, None, None]
            h = p2 >> 1
            pred = np.empty_like(p1)
            pred[:, 0] = 0
            pred[:, 1] = (p1[:, 1] >> 1) + ((-p1[:, 1]) >> 5)
            pred[:, 2] = (p1[:, 2] - h[:, 2] + (h[:, 2] >> 4)
                          + ((p1[:, 2] * -3) >> 6))
            pred[:, 3] = (p1[:, 3] - h[:, 3] + ((p1[:, 3] * -13) >> 7)
                          + ((h[:, 3] * 3) >> 4))
            nib = np.clip((want - 2 * pred + ((1 << shifts) >> 1)) >> shifts,
                          -8, 7)
            val = pred + ((nib << shifts) >> 1)
            err[(val > 16383) | (val < -16384)] = np.inf    # would wrap
            val = np.clip(val, -16384, 16383) * 2
            err += np.square((val - want).astype(np.float64))
            nibs[s] = nib
            p2, p1 = p1, val
        best = err.reshape(v, -1).argmin(axis=1)
        filt, shift = best // 13, best % 13
        row = np.arange(v)
        prev[:v, 0] = p1[row, filt, shift]
        prev[:v, 1] = p2[row, filt, shift]
        chosen = nibs[:, row, filt, shift].astype(np.int32) & 15
        out[:v, b, 0] = (shift << 4) | (filt << 2) | (counts[:v] == b + 1)
        out[:v, b, 1:] = ((chosen[0::2] << 4) | chosen[1::2]).T
    result = [b""] * len(clips)
    for r, i in enumerate(order):
        result[i] = out[r, :counts[r]].tobytes()
    return result


def encode_brr(pcm):
    return encode_brr_many([pcm])[0]


def decode_brr(data):
    """Exact S-DSP decode, 16-bit output (used by the tests)."""
    p1 = p2 = 0
    out = []
    for i in range(0, len(data), 9):
        shift, filt = data[i] >> 4, (data[i] >> 2) & 3
        for byte in data[i + 1:i + 9]:
            for nib in (byte >> 4, byte & 15):
                nib -= (nib & 8) << 1
                s = (nib << shift) >> 1
                h = p2 >> 1
                if filt == 1:
                    s += (p1 >> 1) + ((-p1) >> 5)
                elif filt == 2:
                    s += p1 - h + (h >> 4) + ((p1 * -3) >> 6)
                elif filt == 3:
                    s += p1 - h + ((p1 * -13) >> 7) + ((h * 3) >> 4)
                s = max(-32768, min(32767, s)) * 2
                s = ((s + 32768) & 65535) - 32768
                p2, p1 = p1, s
                out.append(s)
        if data[i] & 1:
            break
    return np.array(out, dtype=np.int32)
