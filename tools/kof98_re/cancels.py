"""Janelas de cancelamento do KOF'98 para o elenco: tools/arcade_cancels.json.

    python3 tools/kof98_re/cancels.py work/kof98_re/re/prog.bin tools/arcade_cancels.json

normais: {sid ou "sid" + "c" (de perto): [S0, S1, classe, R0, R1, 1º ativo]}
    S0-S1  quadros em que o normal cancela ($7D bits 2-3); classe 1 = só em
           especial, 2 = só em golpe de comando, 3 = nos dois
    R0-R1  quadros em que um golpe fraco emenda em outro ($7C bit 5)
comando: {pasta: versão cancelada (est1 bit 3)}: mapa de quadros para a versão
    normal, janela de cancelamento e dano.
"""
import glob
import json
import os
import re
import sys

import port_moves as P

ROOT = P.ROOT
SRC = os.path.join(ROOT, "decomp", "kof98")
DAMAGE = 0xAD658                            # char * 64 + id do acerto
SIDS = {"longe_a": "5", "longe_b": "7", "longe_c": "6", "longe_d": "8",
        "perto_a": "5c", "perto_b": "7c", "perto_c": "6c", "perto_d": "8c",
        "agachado_a": "19", "agachado_b": "21", "agachado_c": "20",
        "agachado_d": "22", "pulo_diagonal_a": "23", "pulo_diagonal_b": "25",
        "pulo_diagonal_c": "24", "pulo_diagonal_d": "26", "cd_em_pe": "67"}


def window(rows, key, mask):
    """Primeira faixa contínua de quadros com o bit, e os bits."""
    out, bits = None, 0
    for t, d, r in rows:
        if r[key] & mask:
            if out and t > out[1] + 1:
                break
            out = [t if not out else out[0], t + d - 1]
            bits |= r[key] & mask
        elif out:
            break
    return out or [0, 0], bits


FAR = {"longe_a": 81, "longe_b": 90, "longe_c": 99, "longe_d": 108}


def normals(an, c):
    out = {}
    for n, sid in SIDS.items():
        p = os.path.join(SRC, c, "normais", n, "dados.json")
        if not os.path.exists(p):
            continue
        tl = json.load(open(p))["variacoes"][0].get("linha_do_tempo") or []
        rows = [(s["t"], s["dur"], s) for s in tl]
        if n in FAR and tl and tl[0]["acao"] != FAR[n]:
            # na medição saiu o de perto: lê o de longe direto da ROM
            far = [(t + 1, d, q) for t, d, q in frames(an, c, FAR[n])]
            rows = far if any(q["hot"] for _t, _d, q in far) else rows
        s, b = window(rows, "d", 0x0C)
        r, _ = window(rows, "c", 0x20)
        hot = next((t for t, _d, q in rows if q.get("hot") or any(
            P.kind(x[0]) == "ataque" for x in q.get("caixas", ()))), 0)
        out[sid] = [*s, b >> 2, *r, hot]
    return out


def frames(an, c, a):
    r = an.get(P.CHARS.index(c), a)
    out, t = [], 0
    for f in r["frames"]:
        out.append((t, f["dur"], {"c": f["s7c"], "d": f["s7d"], "hot": any(
            b["kind"] == "ataque" for b in f["boxes"])}))
        t += f["dur"]
    return out


def commands(an, prog, c):
    """Golpes de comando que têm outra ação quando saem de um normal."""
    out, k = {}, P.CHARS.index(c)
    for p in sorted(glob.glob(os.path.join(SRC, c, "comando", "*", "golpe.c"))):
        s = open(p).read()
        i = s.find("est1 & 8)")
        if i < 0:
            continue
        pre, blk = s[:i], s[i:s.index("}", i)]
        num = lambda x: int(x, 0)
        acts = [(num(re.findall(rf"o->{v} = (0x[0-9a-f]+|\d+)", pre)[-1]), num(a))
                for v, a in re.findall(r"o->(acao(?:_[abc])?) = (0x[0-9a-f]+|\d+)", blk)]
        ids = [num(re.findall(r"o->id_acerto = (0x[0-9a-f]+|\d+)", t)[-1])
               for t in (pre, blk)]
        dmg = [prog.b(DAMAGE + 64 * k + d) for d in ids]
        out[os.path.basename(os.path.dirname(p))] = dict(
            dano=dmg, acoes=[[a, b, [[t, d] for t, d, _f in frames(an, c, a)],
                              [[t, d, f["d"] >> 2 & 3] for t, d, f in frames(an, c, b)]]
                             for a, b in acts])
    return out


def main():
    prog = P.Prog(sys.argv[1])
    an = P.Anims(prog)
    res = {c: {"normais": normals(an, c), "comando": commands(an, prog, c)}
           for c in P.CHARS if os.path.isdir(os.path.join(SRC, c, "normais"))}
    with open(sys.argv[2], "w") as f:
        f.write("{\n" + ",\n".join(f' "{c}": {json.dumps(v)}' for c, v in res.items())
                + "\n}\n")
    print(len(res), "personagens")


if __name__ == "__main__":
    main()
