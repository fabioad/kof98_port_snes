"""Decodifica as animações do KOF'98 (elementos de 6 bytes lidos por 0x5BA6).

Elemento comum: [duração-1][$7E][word sprite][$7C][$7D]
  $7C  bits 0-3 ligam as caixas $90/$95/$9A/$9F; bit 4 janela de contra-golpe;
       bit 5 janela de continuação; bit 7 fim da animação (posto pelo FE)
  $7D  bit 7 evento lido pelo código do golpe; bits 2-3 cancelamento;
       bits 0-1 nível contra rival em queda ou caído (ver reach)
  $7E  bits 2-3 altura de defesa exigida (ver height)
Comandos: FF repete, FE fim, FD caixa, FC som, FB desloca em X, FA cria objeto.
"""
import json
import sys

from dis68k import Prog
from dispatch import CHARS

MAP = 0xB9536
CANCEL = {0: None, 4: "especial", 8: "golpe de comando", 12: "especial e golpe de comando"}


def kind(i):
    """Função da caixa pelo ID, segundo as máscaras de colisão em 0x3EE4–0x3F0B
    e as rotinas 0x3D54, 0x3DB4, 0x3DDE, 0x3E1A, 0x1B95A e 0x1B84C."""
    if 1 <= i <= 8:
        return "corpo"           # 7: imune a nível 1 (em queda); 8: só nível 2 (caído)
    if i == 9:
        return "armadura"
    if i == 10:
        return "guarda"
    if i == 11:
        return "autodefesa"
    if 12 <= i <= 54:
        return "ataque"          # 12–23 golpe normal, 24–54 especial
    if i == 55:
        return "captura"         # agarrão de comando ou investida: liga em $19C
    if i in (56, 57):
        return "contra"          # 56 pega especiais e golpes aéreos; 57 pega normais do chão
    if 58 <= i <= 62:
        return "projétil"
    if i == 63:
        return "refletor"
    return "?"


def height(s7e):
    """Como o golpe deve ser defendido ($7E bits 2–3, rotina 0x3E9C)."""
    return ("", "baixo", "alto", "indefensável")[(s7e >> 2) & 3]


def reach(s7d):
    """Quem o golpe atinge além do rival de pé ($7D bits 0–1, rotina 0x3D74)."""
    return ("", "não acerta rival em queda", "acerta rival caído", "")[s7d & 3]


def sb(v):
    return v - 256 if v & 128 else v


class Anims:
    def __init__(self, p):
        self.p, self.cache = p, {}

    def addr(self, char, act):
        p = self.p
        t = p.l(MAP + 4 * char)
        if not 0 < t < 0x100000:
            return None
        i = p.w(t + 2 * act)
        b = p.l(0x200002 + 4 * char, 2)
        if not 0x200000 <= b < 0x300000 or b + 4 * i + 4 > 0x300000:
            return None
        a = p.l(b + 4 * i, 2)
        return a if 0x200000 <= a < 0x300000 else None

    def get(self, char, act):
        """dict(addr, frames, end) ou None."""
        k = char, act
        if k in self.cache:
            return self.cache[k]
        self.cache[k] = r = self.decode(char, act)
        return r

    def decode(self, char, act):
        p = self.p
        a0 = a = self.addr(char, act)
        if a is None or a & 1:
            return None
        slots = [None] * 4
        fr, pend, raw = [], dict(sounds=[], objs=[], dx=0), []
        end = None
        for _ in range(400):
            if a + 6 > 0x300000:
                return None
            e = [p.b(a + i, 2) for i in range(6)]
            raw.append(bytes(e).hex())
            op = e[0]
            if op == 0xFF:
                end = "repete"
                break
            if op == 0xFE:
                end = "fim"
                break
            if op == 0xFD:
                slots[e[1] & 3] = (e[1] >> 2, sb(e[2]), sb(e[3]), e[4], e[5])
            elif op == 0xFC:
                pend["sounds"].append(e[2] << 8 | e[3])
            elif op == 0xFB:
                v = e[2] << 8 | e[3]
                pend["dx"] += v - 0x10000 if v & 0x8000 else v
            elif op == 0xFA:
                v = [e[2] << 8 | e[3], e[4] << 8 | e[5]]
                pend["objs"].append([e[1]] + [x - 0x10000 if x & 0x8000 else x for x in v])
            elif op >= 0x80:
                return None
            else:
                bx = [dict(slot=i, id=s[0], kind=kind(s[0]), box=list(s[1:]))
                      for i, s in enumerate(slots) if s and e[4] >> i & 1]
                fr.append(dict(dur=op + 1, sprite=e[2] << 8 | e[3], s7c=e[4], s7d=e[5],
                               s7e=e[1], boxes=bx, **pend))
                pend = dict(sounds=[], objs=[], dx=0)
            a += 6
        return dict(addr=a0, char=char, action=act, frames=fr, end=end, raw=raw,
                    tail=pend if any(pend.values()) else None,
                    total=sum(f["dur"] for f in fr))


def attack(f):
    return any(b["kind"] in ("ataque", "captura", "projétil") for b in f["boxes"])


def phases(a):
    """(startup, [(ativo, intervalo)...], recuperação) em quadros de 1/60 s."""
    t, runs = 0, []
    for f in a["frames"]:
        if attack(f):
            if runs and runs[-1][1] == t:
                runs[-1][1] = t + f["dur"]
            else:
                runs.append([t, t + f["dur"]])
        t += f["dur"]
    if not runs:
        return None
    return runs[0][0], runs, t - runs[-1][1]


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    A = Anims(p)
    for x in sys.argv[3:]:
        r = A.get(CHARS.index(sys.argv[2]), int(x, 16))
        print(x, r and (hex(r["addr"]), r["end"], r["total"], phases(r)))
        for f in r["frames"] if r else ():
            print("   ", f["dur"], f"{f['sprite']:04X} {f['s7e']:02X} {f['s7c']:02X} {f['s7d']:02X}",
                  [(b["id"], b["kind"], b["box"]) for b in f["boxes"]], f["sounds"], f["objs"], f["dx"])
