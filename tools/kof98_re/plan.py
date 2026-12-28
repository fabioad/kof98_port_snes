"""Gera a lista de experiências da sonda (moves_probe.lua) para um personagem.

Uso: python3 plan.py prog.bin moves_dir <char> saida.txt
Nome de cada experiência: <handler hex>.<ex>.<botão>.<nível>.<cadeia>
(golpes básicos: n.<nome>), seguido do modo e da distância nos outros campos.
"""
import json
import sys

from dis68k import Prog
from symex import helper

BIT = dict(A=0x10, B=0x20, C=0x40, D=0x80)
HOLD = {1: "8", 2: "2", 4: "4", 8: "6", 12: "6"}
# nome, ar (0 chão, 1 neutro, 2 diagonal, 3 pulo curto, +4 na descida), entrada
BASIC = [("perto " + b, 0, "p5" + b, 26) for b in "ABCD"] + \
        [("longe " + b, 0, "p5" + b, d) for d in (100, 64) for b in "ABCD"] + \
        [("agachado " + b, 0, "q2" + b, 40) for b in "ABCD"] + \
        [("CD", 0, "pCD", 50)] + \
        [(f"{n} {b}", a, "p" + b, d)
         for n, a, d in (("pulo neutro subindo", 1, 40), ("pulo neutro descendo", 5, 40),
                         ("pulo diagonal subindo", 2, 80), ("pulo diagonal descendo", 6, 150),
                         ("pulo curto subindo", 3, 60), ("pulo curto descendo", 7, 90))
         for b in ("A", "B", "C", "D", "CD")] + \
        [("rolamento frente", 0, "pAB", 150), ("rolamento trás", 0, "q4AB", 60),
         ("modo MAX", 0, "pABC", 150)]

# Brian Hammer: comando dado cedo (ações A8 e B2) desvia para o ramo sem continuação; só vale na seguinte
LATE = {(0x7D756, ("41236+A/C",)): [0xA9], (0x7D756, ("41236+A/C", "222+B/D")): [0xB3]}


def token(p, items):
    """Entrada de uma continuação -> etapa da sonda."""
    cmd = [i for i in items if i[0] == "cmd"]
    if cmd:
        b = cmd[-1][2] or "ABCD"
        return f"c{cmd[-1][1]}:{BIT[b[0]]:02X}"
    keys, how = "", "k"
    for i in items:
        if i[0] == "btn":
            keys += i[1][0]
        elif i[0] == "dir":
            how = "h"
            keys += "".join(n for n, b in BIT.items() if i[1] & b) or HOLD.get(i[1], "6")
        elif i[0] == "help":
            d, b = helper(p, i[1])
            keys += d + (b[0] if b[0] in BIT else "A")
    return how + keys


def plan(p, J):
    out = []

    def add(name, ex, sdm, air, dist, mode, st):
        out.append(f"{name};{ex};{sdm};{air};{dist};{mode};{'>'.join(st)}")

    exs = sorted({m["ex"] for m in J["moves"] if m["ex"] is not None}) or [0]
    for n, air, t, d in BASIC:
        for ex in exs:
            for mode in ("whiff", "hit", "gs", "gc")[:2 if ex else 4]:
                add("n." + n, ex, 0, air, d, mode, [t])
            if air:             # mais distâncias e rival no ar
                add("n." + n, ex, 0, air, 40, "air", [t])
                if not ex:
                    for d2 in (d - 25, d + 30):
                        for mode in ("hit", "gs", "gc"):
                            add("n." + n, ex, 0, air, d2, mode, [t])
    for m in J["moves"]:
        if m.get("unused"):
            continue
        for ex in [m["ex"]] if m["ex"] is not None else exs:
            for v in m["variants"]:
                b = v["btn"]
                if b == "agarrou" or b is None and m["cmd"] is None:
                    if m["cmd"] is not None:
                        continue
                sdm = int(v["level"] == "SDM")
                key = f"{m['handler']:X}.{ex}.{b or '-'}.{v['level'] or '-'}"
                air = 2 if m["air"] else 0
                if m["kind"] == "throw":
                    st = ["p6" + m["btn"]]
                elif m["kind"] == "airthrow":
                    st = ["k6C"]
                elif m["cmd"] is None:
                    st = ["p" + m["motion"] + m["btn"]]
                else:
                    st = [f"c{m['cmd']}:{BIT[(b or m['btn'] or 'A')[0]]:02X}"]
                if m["kind"] == "throw" or m["close"]:
                    add(key + ".0", ex, sdm, 0, 26, "hit", st)
                    base = [("hit", 26)]
                elif m["kind"] == "airthrow":
                    base = [("air", 20), ("air", 34)]
                else:
                    base = [("hit", d) for d in ((60, 100, 150) if air else (26, 60, 110))]
                    for a, (md, d) in ((air, x) for x in
                                       [("whiff", 180), ("gs", 45), ("gs", 100), ("gc", 45),
                                        ("gc", 100), ("air", 45)] + base):
                        add(key + ".0", ex, sdm, a, d, md, st)
                    if m["air"]:
                        add(key + ".0", ex, sdm, 6, 100, "hit", st)
                if m["kind"] == "airthrow":
                    for md, d in base:
                        add(key + ".0", ex, sdm, 1, d, md, st)
                known = {}
                cs = [(h, k) for h in [v] + v["hooks"] for k in h["conts"]]
                for i, (h, k) in enumerate(cs):
                    known.setdefault(tuple(k["chain"]), k["acts"])
                seen = set()
                for i, (h, k) in enumerate(cs):
                    ch = tuple(k["chain"])
                    if ch in seen:
                        continue
                    seen.add(ch)
                    s2 = list(st)
                    for j, items in enumerate(k["inp"]):
                        acts = known.get(ch[:j + 1], [])
                        acts = LATE.get((m["handler"], ch[:j + 1])) if len(ch) > j + 1 and \
                            (m["handler"], ch[:j + 1]) in LATE else acts
                        s2.append(token(p, items) + "@" + ",".join(f"{a:X}" for a in acts))
                    for md, d in [("whiff", 180), ("air", 45)] * (not m["close"]) + base:
                        add(f"{key}.{'+'.join(c.replace(' ', '_') for c in ch)}", ex, sdm,
                            air, d, md, s2)
    return out


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    J = json.load(open(f"{sys.argv[2]}/{sys.argv[3]}.json"))
    L = plan(p, J)
    open(sys.argv[4], "w").write("\n".join(L) + "\n")
    print(sys.argv[3], len(L))
