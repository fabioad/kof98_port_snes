"""Som da cena do ending: corta o WAV do MAME e lista os comandos de som.

  ending_sound.py <wav do mame -wavwrite> <captura/out> <quadro inicial> <quadros> <saida>

O WAV tem de vir da mesma partida (mesmo -state) de ending_probe.lua. O MAME
grava a 48000 Hz mesmo com -samplerate 44100 no cabeçalho.
"""
import sys
import wave

import numpy as np

FPS, SR = 6000000 / 384 / 264, 48000


def main(wav, cap, ini, n, out):
    ini, n = int(ini), int(n)
    w = wave.open(wav)
    a = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, 2)
    pos = lambda q: round(q / FPS * SR)
    o = wave.open(out + "/cena.wav", "wb")
    o.setnchannels(2)
    o.setsampwidth(2)
    o.setframerate(SR)
    o.writeframes(a[pos(ini):pos(ini + n)].tobytes())
    o.close()
    ev = [l.split() for l in open(cap + "/sons.txt")]
    ev = [(int(l[0]) - 1 - ini, l[1]) for l in ev if len(l) == 2]
    lin, i = [], 0
    ev = [(q, c) for q, c in ev if 0 <= q < n]
    e = lambda q: float(np.abs(a[pos(ini + q):pos(ini + q + 3)].astype(int)).mean())
    while i < len(ev):
        q, c = ev[i]
        if c in ("16", "1D", "20") and i + 1 < len(ev) and ev[i + 1][0] <= q + 1:
            c, i = c + " " + ev[i + 1][1], i + 1
        lin.append((q, c))
        i += 1
    with open(out + "/comandos.csv", "w") as f:
        f.write("quadro,segundos,bytes_ao_z80\n")
        for q, c in lin:
            f.write("%d,%.3f,%s\n" % (q, q / FPS, c))
            print(q, c, "antes %.0f depois %.0f" % (e(max(0, q - 4)), e(q + 6)))


if __name__ == "__main__":
    main(*sys.argv[1:6])
