"""Vozes e efeitos dos golpes nos tempos do arcade.

tools/arcade_moves.json traz em "som" os códigos que o jogo original toca em
cada parte do golpe ([parte, tick, código]); assets/audio/kof98_moves tem o
áudio de cada código.  O port só tem um canal de vozes, então os sons que se
sobrepõem saem misturados num clipe só, e cada clipe leva o resto dos sons que
já estavam soando quando ele começa.
"""
import functools
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CLIPS = os.path.join(ROOT, "assets", "audio", "kof98_moves")
FPS = 60
SPAN = 78                       # ticks de um clipe (1,3 s)
LONG = {0x1EF7: 100}            # fala que não termina em SPAN
STEP = 30                       # sons até aqui do começo entram no mesmo clipe
MIN = 5                         # sobra mais curta que isto não vale um clipe
SFX = 16                        # códigos abaixo disto são SFX do SPC

# Golpes que só o port tem e que estavam mudos: a voz e o clarão de um golpe
# parecido do mesmo personagem.  0xF001 a 0xF003 não são códigos do arcade: são
# "Saa", o estrondo e "Mu ni kaerou" do Marokare, tirados do .snd do Orochi do
# port, em quem o Orochi Chris se transforma no 89.
PORT = {("andy", 107): [[0, 0x1C70], [1, 0x1A3A]],
        ("andy", 108): [[0, 0x1C70], [1, 0x1A3A]],
        ("andy", 109): [[0, 0x1C70], [1, 0x1A3A]],
        ("orochichris", 89): [[0, 0xF001], [6, 0xF002], [32, 0xF003]],
        ("athena", 86): [[0, 0x1685], [1, 0x1A3A], [63, 0x1AAB]],
        ("chin", 48): [[0, 0x1E59], [1, 0x1A3A]],
        ("chang", 87): [[0, 0x1E8B], [1, 0x1A3A], [15, 0x1A7A]],
        ("leona", 89): [[1, 0x1A3A], [38, 0x1D11]],
        ("lucky", 109): [[0, 0x1D31], [1, 0x1A3A]],
        ("takuma", 114): [[0, 0x1D7B], [1, 0x1A3A]]}


@functools.lru_cache(None)
def pcm(code):
    """(áudio, taxa) do código, ou None se não foi gravado."""
    path = os.path.join(CLIPS, f"{code:04X}.wav")
    if not os.path.exists(path):
        return None
    with wave.open(path) as w:
        return (np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(np.float64),
                w.getframerate())


def ticks(code):
    p = pcm(code)
    return 0 if p is None else max(1, round(len(p[0]) * FPS / p[1]))


def lead(n):
    """Quadros que a fila leva copiando um clipe de n ticks (512 B cada)."""
    return 1 + int(n / FPS * 4000 / 16 * 9 / 512)


def part_rows(rows, stops, size, first):
    """rows [[tick, código]] de uma parte -> [(tick, SFX ou chave de clipe)]."""
    real = lambda t: t + sum(s for u, s in stops if u < t)
    out = [(t, k) for t, k in rows if k < SFX and t >= 0]
    own = sorted((t, k) for t, k in rows if k >= SFX and ticks(k))
    i = 0
    news = [t for t, _k in own if t >= 0]
    while i < len(news):
        t0 = news[i]
        while i < len(news) and real(news[i]) - real(t0) <= STEP:
            i += 1
        stop = real(news[i]) + 6 if i < len(news) else 1 << 20
        span = max([SPAN] + [LONG.get(k, 0) for t, k in own if t == t0])
        mix, end = [], real(t0)
        for t, k in own:
            a, b = real(t), real(t) + ticks(k)
            if t < t0 and b - real(t0) < MIN or a >= min(stop, real(t0) + span):
                continue
            if t > t0 and i < len(news) and t >= news[i]:
                continue
            mix.append(((a - real(t0)) // 2 * 2, k))
            end = max(end, b)
        n = min(end, stop, real(t0) + span) - real(t0)
        n = -(-n // 4) * 4
        at = max(0, t0 - lead(n))
        if not first and at < 1:
            at = 0
        out.append((at, ("som", tuple(mix), n)))
    return sorted(out, key=lambda r: r[0])


def schedule(e):
    """[(tick do golpe, SFX ou chave)...] de uma entrada de arcade_moves."""
    out = []
    for i, (a, b) in enumerate(e["parts"]):
        rows = [[t, k] for p, t, k in e.get("som", ()) if p == i and t < b - a]
        stops = [(t - a, r.get("stop", 0)) for t, r in e["hit"] if a <= t < b] if i else ()
        out += [(a + t, k) for t, k in part_rows(rows, stops, b - a, not i)]
    return out


def port_rows(name, sid, voice):
    """Linhas do ActTab de um golpe de PORT."""
    return [(0x80 | t, 7, voice(k) if isinstance(k, tuple) else k, 0)
            for t, k in part_rows(PORT[name, sid], (), 999, True)]


def render(key):
    """Clipe de uma chave: (áudio, taxa, ganho)."""
    _som, mix, n = key
    rate = pcm(mix[0][1])[1]
    out = np.zeros(n * rate // FPS)
    for t, k in mix:
        x = pcm(k)[0]
        at = t * rate // FPS
        if at < 0:
            x, at = x[-at:], 0
        x = x[:max(0, len(out) - at)]
        out[at:at + len(x)] += x
    fade = min(len(out), rate // 40)
    out[-fade:] *= np.linspace(1, 0, fade)
    top = float(np.max(np.abs(out))) if len(out) else 0
    # os volumes relativos do arcade, com menos distância entre eles
    return out, rate, max(.4, min(1.0, (top / 4500) ** .7))
