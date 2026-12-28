"""Experiências extras: contra-ataques com o rival atacando e salto na parede.

Uso: python3 plan_extra.py prog.bin moves_dir <char> saida.txt
"""
import json
import sys

from anim import Anims
from dis68k import Prog
from dispatch import CHARS
from plan import BIT
from report import anims_of

WALL = ("athena", "mai", "choi")        # máscara em 0x18064


def extra(p, ch, J):
    an, cid, out, done = Anims(p), CHARS.index(ch), [], set()
    exs = sorted({m["ex"] for m in J["moves"] if m["ex"] is not None}) or [0]
    if ch in WALL:
        out.append("n.sankakutobi;0;0;0;200;wall;")
    for m in J["moves"]:
        ks = {b["kind"] for c, a in anims_of(m, cid) for f in (an.get(c, a) or dict(frames=[]))["frames"]
              for b in f["boxes"]}
        if not ks & {"contra", "autodefesa", "armadura"} or m.get("unused") or m["cmd"] is None:
            continue
        cnt = "contra" in ks
        for v in m["variants"]:
            b = v["btn"]
            if b == "agarrou":
                continue
            for ex in [m["ex"]] if m["ex"] is not None else exs[:1]:
                key = f"{m['handler']:X}.{ex}.{b or '-'}.{v['level'] or '-'}.0"
                if key in done:
                    continue
                done.add(key)
                st = f"c{m['cmd']}:{BIT[(b or m['btn'] or 'A')[0]]:02X}"
                if cnt:         # varredura de golpes, tempos e distâncias
                    T = [(r, t, d) for r in ("5A", "5C", "5D", "2B", "2D") for d in (50, 75)
                         for t in range(0, 21, 4)] + [("9D", t, d) for d in (80, 110)
                                                      for t in range(12, 37, 4)]
                else:
                    T = [(r, t, 50) for r in ("5C", "2B", "2D") for t in (2, 8)] + \
                        [("9D", t, 95) for t in (16, 24, 32)]
                for r, t, d in T:
                    out.append(f"{key};{ex};{int(v['level'] == 'SDM')};0;{d};r{r}{t:02d};{st}")
    return out


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    L = extra(p, sys.argv[3], json.load(open(f"{sys.argv[2]}/{sys.argv[3]}.json")))
    open(sys.argv[4], "w").write("\n".join(L) + "\n")
    print(sys.argv[3], len(L))
