"""Lê a saída da sonda: load(arquivo) -> [Exp]."""
import re


def _obj(s):
    a, h, ch, ac, el, st, xy, bx, ef = s.split(":")
    x, y = xy.split(",")
    return dict(addr=int(a, 16), pc=int(h, 16), char=int(ch, 16), act=int(ac, 16), el=int(el),
                c=int(st[:2], 16), d=int(st[2:4], 16), e=int(st[4:], 16), x=int(x), y=int(y),
                boxes=_bx(bx), ef=int(ef, 16))


def _bx(s):
    out = []
    for b in s.split(",") if s else ():
        v = bytes.fromhex(b)
        out.append((v[0], v[1] - 256 * (v[1] > 127), v[2] - 256 * (v[2] > 127), v[3], v[4]))
    return out


class Exp:
    def __init__(self, l):
        n, ex, sdm, air, dist, mode = l[4:].strip().split(";")
        self.name, self.ex, self.sdm = n, int(ex), int(sdm)
        self.air, self.dist, self.mode = int(air), int(dist), mode
        self.rows, self.ok, self.head = [], False, l.strip()


def _row(l):
    a, b, o = l.rstrip("\n").split("|")
    s = a.split(" ")
    q = b.split(" ")
    st, qs = s[4], q[8]
    return dict(t=int(s[0]), pc=int(s[1], 16), act=int(s[2], 16), el=int(s[3]),
                c=int(st[:2], 16), d=int(st[2:4], 16), e=int(st[4:], 16),
                x=int(s[5]), y=int(s[6]), life=int(s[7]), bar=int(s[8]), ef=int(s[9], 16),
                boxes=_bx(s[10]), push=s[11], fl=bytes.fromhex(s[12]),
                q=dict(pc=int(q[0], 16), act=int(q[1], 16), x=int(q[2]), y=int(q[3]),
                       life=int(q[4]), stun=int(q[5]), guard=int(q[6]), stop=int(q[7]),
                       c=int(qs[:2], 16), d=int(qs[2:4], 16), e=int(qs[4:], 16),
                       fl=bytes.fromhex(q[10])),
                hits=int(q[9]), objs=[_obj(x) for x in o.split(" ") if x])


def load(fn):
    out = []
    for l in open(fn):
        if l.startswith("EXP"):
            out.append(Exp(l))
        elif l.startswith("FIM"):
            out[-1].ok = "ok" in l
        elif l[0].isdigit() and l.count("|") == 2 and l[-1] == "\n":
            out[-1].rows.append(_row(l))
    return out
