"""Exporta o código do HUD e dos letreiros de batalha do KOF'98: assembly
comentado e C do Ghidra, separados por assunto.

  hud_code.py <prog.bin> <bios sp-j2> <pasta ghidra-headless> <saida.json> [módulo de nomes]

A saída é um JSON {endereço: {nome, grupo, asm, c}} usado por hud_extract.py.
"""
import importlib
import json
import os
import re
import sys

import ending_code as E
from dis68k import COND, Prog
from funcs import FREE, Funcs, split, target, width
from report import Ctx, fields
from symex import NAMES

# nomes, faixas e grupos das rotinas: hud_names ou o módulo dado no fim da linha de comando
_N = importlib.import_module(sys.argv[5] if len(sys.argv) > 5 else "hud_names")
ALEM, FAIXA, GRUPO, NOMES, SALTOS = _N.ALEM, _N.FAIXA, _N.GRUPO, _N.NOMES, _N.SALTOS

INP = {0x3434: {"a0", "d0"}, 0x7A98: {"d0"}, 0x7A6E: {"d0"}, 0x5BA6: set(), 0x72D8: {"a0"},
       0x7438: {"a0"}, 0x75B8: {"a0"}, 0x73B2: {"a0", "d0"}, 0x73EC: {"a0", "d0"}, 0x33A8: set(),
       0x70C0: {"a0", "d0", "d1"}, 0x71F4: {"d0", "d1", "d2", "d3"}, 0x7540: {"d0"},
       0x71E8: {"d0", "d1"}, 0x7662: {"d1", "d2"}, 0x76AC: {"d1", "d2"}}
RET = {0x3434: "a1", 0x33A8: "d0", 0x71E8: "d0", 0x7540: "d0"}


def raizes(p):
    """Fases de objeto, objetos criados e sub-rotinas chamadas na faixa do HUD."""
    r = set(ALEM)
    for lo, hi in FAIXA:
        a, pend = lo, None
        while a < hi:
            i = p.ins(a)
            if not i:
                a += 2
                continue
            mn, op, sz = i
            m = re.match(r"^#\$([0-9a-f]+), (\(a\d\)|\$500\(a5\))$", op)
            if mn == "move.l" and m:
                r.add(int(m[1], 16))
            if mn == "lea.l" and op.endswith(", a0"):
                pend = target(split(op)[0])
            if mn == "jsr" and target(op) == 0x3434 and pend:
                r.add(pend)
                pend = None
            if mn[:3] in ("jsr", "bsr") and target(op):
                r.add(target(op))
            a += sz
    return {x for x in r if dentro(x) and p.is_code(x)}


def dentro(x):
    return any(lo <= x < hi for lo, hi in FAIXA) or x in ALEM


def analisa(p):
    F = Funcs(p)
    rs = raizes(p)
    F.phase = set(rs)
    F.close(rs)
    ents = set(F.f)
    F.solve(ents)
    F.phase |= {e for e in ents if dentro(e)}
    nome = {e: NOMES.get(e) or E.MOTOR.get(e) or NAMES.get(e) or
            ("%s_%06x" % (GRUPO(e) or "hud", e) if dentro(e) else "motor_%06x" % e) for e in ents}
    patch, ovr, res = [], list(SALTOS), {}
    for e, b in F.body2.items():
        for a, (mn, op, sz, nx) in b.items():
            m = re.match(r"^#\$([0-9a-f]+), \(a4\)$", op)
            if mn == "move.l" and m and int(m[1], 16) == a + sz and a + sz in ents:
                patch.append(a + sz - 6)
            base = mn.split(".")[0]
            if (base in ("bra", "jmp") or base in COND) and target(op) in ents and target(op) != e:
                ovr.append(a)
        inp = INP.get(e, F.inp[e])
        res[f"{e:06X}"] = dict(
            name=nome[e], owner=None, ret=RET.get(e, ""),
            inp=[r + ("w" if r[0] == "d" and width(F, e, r) == "w" else "") for r in sorted(inp & FREE)],
            pcs=sorted(a for a, i in b.items() if i[0] != "->"))
    return dict(funcs=res, patch=[f"{a:06X}" for a in sorted(set(patch))],
                ovr=[f"{a:06X}" for a in sorted(set(ovr))])


def main(prog, bios, gh, out):
    p = Prog(prog)
    j = analisa(p)
    E.LO = E.HI = 0                     # sem o remendo do diretor do ending
    c = E.ghidra(prog, os.path.abspath(bios), os.path.abspath(gh), j)
    cx = Ctx.__new__(Ctx)
    cx.p, cx.fld = p, fields()
    cx.f = {int(k, 16): v for k, v in j["funcs"].items()}
    cx.c = {int(k, 16): v for k, v in c.items()}
    res = {}
    for a in sorted(cx.f):
        g = GRUPO(a)
        res["%06X" % a] = dict(nome=cx.name(a), grupo=g, asm=cx.asm(a), c=cx.csrc(a) if a in cx.c else None)
    json.dump(res, open(out, "w"), indent=0)
    print(len(res), "rotinas,", sum(dentro(a) for a in cx.f), "na faixa do HUD; sem C:",
          [cx.name(a) for a in cx.f if dentro(a) and a not in cx.c])


if __name__ == "__main__":
    main(*sys.argv[1:5])
