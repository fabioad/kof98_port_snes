"""Refaz o que a primeira passada não alcançou (listas em resumo.json).

"chaves": continuações que não saíram; "varrer": golpes que não acertaram em nenhuma
distância do plano, repetidos em muitas distâncias, com o rival no chão e no ar.

Uso: python3 plan_fix.py prog.bin moves_dir <char> saida.txt   (env RESUMO)
"""
import json
import os
import sys

from dis68k import Prog
from match import patch
from plan import plan

if __name__ == "__main__":
    ch = sys.argv[3]
    J = patch(ch, json.load(open(f"{sys.argv[2]}/{ch}.json")))
    S = next((s for s in json.load(open(os.environ["RESUMO"])) if s["char"] == ch), {})
    sweep = set(S.get("varrer", ()))
    want = set(S.get("chaves", ())) | sweep
    L = [l.split(";") for l in plan(Prog(sys.argv[1]), J)]
    L = [l for l in L if l[0] in want]
    for l in L:
        l[2] = "2" if l[2] == "1" else l[2]
    done = {tuple(l[:6]) for l in L}
    for l in [q for q in L if q[0] in sweep and q[5] == "hit"]:
        for md, ds in (("hit", range(20, 201, 12)), ("air", range(20, 141, 20))):
            for d in ds:
                n = l[:4] + [str(d), md] + l[6:]
                if tuple(n[:6]) not in done:
                    done.add(tuple(n[:6]))
                    L.append(n)
    open(sys.argv[4], "w").write("\n".join(";".join(l) for l in L) + "\n")
    print(ch, len(L))
