#!/usr/bin/env python3
"""Reduz o moves.json da captura do arcade a numeros de jogabilidade.

Uso: python3 tools/arcade_moves/extract_timing.py <moves.json> [saida.json]

Ficam: duracao, janelas ativas, caixas, dano, deslocamento, altura e, nos
projeteis, a velocidade medida.  Nao vao para a saida celulas, tiles, paletas,
imagens de efeito nem enderecos de amostras de som.
"""
import json
from pathlib import Path
import sys

OUT = Path(__file__).with_name("kyo_iori_timing.json")
# Projeteis: (primeiro, ultimo tick) com a chama solta da mao e antes de ela
# ser cortada pela borda da tela, onde a posicao medida deixa de valer.
FLIGHT = {("iori", "yami_a"): (12, 40), ("iori", "yami_c"): (12, 32)}


def slope(points):
    n = len(points)
    mt = sum(t for t, _ in points) / n
    mx = sum(x for _, x in points) / n
    return (sum((t - mt) * (x - mx) for t, x in points)
            / sum((t - mt) ** 2 for t, _ in points))


def reduce(moves):
    out = {}
    for who, char in moves["characters"].items():
        out[who] = {}
        for name, a in char["anims"].items():
            row = {
                "total": sum(s[1] for s in a["steps"]),
                "windows": a["windows"],
                "damage": [[d[0], d[1]] for d in a["damage"]],
                "dx": a["steps"][-1][2],
                "height": max(s[3] for s in a["steps"]),
                "victim_height": a["fell"],
            }
            if (who, name) in FLIGHT:
                lo, hi = FLIGHT[who, name]
                pts = [(t, x) for _, t, _, x in a["fx"] if lo <= t <= hi]
                row["projectile"] = {"ticks": [lo, hi],
                                     "px_per_tick": round(slope(pts), 2)}
            out[who][name] = row
    return out


if __name__ == "__main__":
    src = json.loads(Path(sys.argv[1]).read_text())
    dst = Path(sys.argv[2]) if len(sys.argv) > 2 else OUT
    data = reduce(src)
    body = ",\n".join(
        f' "{w}": {{\n' + ",\n".join(
            f'  "{n}": {json.dumps(r)}' for n, r in c.items()) + "\n }"
        for w, c in data.items())
    dst.write_text("{\n" + body + "\n}\n")
