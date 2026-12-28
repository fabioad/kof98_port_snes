"""Decodifica as listas de comandos do KOF'98 (tabela 0xB14A2).

Ponteiros: 0xB14A2 + cid*16 + ex*8 + lado*4 -> lista de longwords até
0xFFFFFFFF; cada longword aponta um registro:
  byte passos (negativo = vazio), byte janela, word carga, (op, valor)*
"""
import sys

from dis68k import Prog
from dispatch import CHARS, OPS

LISTS = 0xB14A2
DIRS = {0: "5", 1: "8", 2: "2", 4: "4", 8: "6", 5: "7", 9: "9", 6: "1", 10: "3"}
BT = ((0x10, "A"), (0x20, "B"), (0x40, "C"), (0x80, "D"))


def record(p, a):
    n = p.b(a)
    if n & 0x80:
        return None
    r = dict(addr=a, steps=[], window=p.b(a + 1), charge=p.w(a + 2))
    for i in range(n):
        r["steps"].append((p.b(a + 4 + 2 * i), p.b(a + 5 + 2 * i)))
    r["text"] = notation(r)
    return r


def step(op, v):
    d, b = v & 15, "/".join(n for m, n in BT if v & m)
    if op in (0x04, 0x10, 0x18, 0x20, 0x2C) and d and d not in (1, 2, 4, 8):
        ds = "|".join(x for m, x in ((1, "8"), (2, "2"), (4, "4"), (8, "6")) if d & m)
        ds = f"({ds})"
    else:
        ds = DIRS.get(d, f"?{d:X}") if d else ""
    if op in (0x04, 0x10, 0x18, 0x20) and d in (1, 2, 4, 8):
        ds += "*"               # qualquer direção que contenha essa
    if op == 0x2C:
        ds = f"não{ds}" if d else ""
    if op in (0x0C, 0x10):
        ds = f"[{ds}]"
    if op == 0x00 and not v:
        return "5"
    return ds + (("+" if ds and b else "") + b if b else "")


def notation(r):
    return ",".join(step(o, v) for o, v in r["steps"])


def lists(p, cid, ex=0, side=0):
    a = p.l(LISTS + cid * 16 + ex * 8 + side * 4)
    out = []
    while p.l(a) != 0xFFFFFFFF:
        out.append(record(p, p.l(a)))
        a += 4
        if len(out) > 40:
            raise ValueError(hex(a))
    return out


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    ops = {}
    for cid, ch in enumerate(CHARS):
        for ex in (0, 1):
            for side in (0, 1):
                L = lists(p, cid, ex, side)
                for r in L:
                    for o, v in (r["steps"] if r else ()):
                        ops[o] = ops.get(o, 0) + 1
                if side == 0 and (ch in sys.argv[2:] or not sys.argv[2:]):
                    print(ch, "ex" if ex else "--")
                    for i, r in enumerate(L):
                        print("  ", i, r and (r["text"], r["window"], r["charge"], hex(r["addr"])))
    print({OPS[k]: v for k, v in ops.items()})
