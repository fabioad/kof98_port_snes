"""Extrai, por personagem, o que o despachante de golpes do KOF'98 aceita.

Percorre simbolicamente as três rotinas de cada personagem (arremessos
0x1EEBE, arremesso aéreo 0x1EF0A, especiais/golpes de comando 0x1EF56) e
devolve uma lista de entradas:

  kind   'throw' | 'airthrow' | 'special' | 'command'
  ex/air None (qualquer), 0 ou 1
  cmd    índice na lista de comandos (None para golpes lidos direto)
  helper rotina de leitura direta (golpes de comando)
  btn    botões aceitos ('A', 'B', 'C', 'D')
  extra  outras condições, em texto
  handler endereço da rotina do golpe

e também decodifica as listas de comandos (registros em 0xB2xxx).
"""
import re
import struct
import sys

from dis68k import Prog, target

CHARS = ("kyo benimaru daimon terry andy joe ryo robert yuri leona ralf clark "
         "athena kensou chin chizuru mai king kim chang choi yashiro shermie "
         "chris yamazaki mary billy iori mature vice heidern takuma saisyu "
         "heavyd lucky brian rugal shingo").split()
TBL = {"throw": 0x1EEBE, "airthrow": 0x1EF0A, "special": 0x1EF56}
THROWS = 0x1E834         # handler do arremesso por ID ($F8)
BTN = {0x10: "A", 0x20: "B", 0x40: "C", 0x80: "D"}
OPS = {0x00: "igual", 0x04: "máscara", 0x08: "botões iguais",
       0x0C: "carga exata", 0x10: "carga", 0x14: "direção exata",
       0x18: "direção (sem botão)", 0x1C: "botão (sem direção)",
       0x20: "direção+botão", 0x24: "direção exata+botão",
       0x28: "direção exata (sem botão)", 0x2C: "sem essa direção+botão"}


def btns(mask):
    return "".join(n for b, n in BTN.items() if mask & b)


class Sym:
    """Execução simbólica rasa: só o que os despachantes usam."""

    def __init__(self, p):
        self.p = p
        self.unknown = {}
        self.helpers = {}

    def run(self, entry, kind):
        out, seen = [], set()
        st = [(entry, dict(ex=None, air=None), (), {}, None, None, None)]
        while st:
            pc, ctx, conds, regs, flag, hnd, grab = st.pop()
            steps = 0
            while True:
                steps += 1
                if steps > 400:
                    break
                mn, op, sz = self.p.ins(pc)
                base = mn.split(".")[0]
                nxt = pc + sz
                start = (mn == "ori.b" and op.endswith("(a6)")) or \
                    (base in ("jsr", "bsr") and (target(mn, op) or 0) >= 0x1EB56
                     and (target(mn, op) or 0) < 0x1EEBE)
                if start:
                    # novo teste: esquece as condições do comando anterior
                    conds = tuple(c for c in conds if c[0] == "st")
                    grab = None
                    key = (pc, ctx["ex"], ctx["air"], conds)
                    if key in seen:
                        break
                    seen.add(key)
                if base == "moveq" and op.endswith("d0"):
                    v = int(re.match(r"#\$?(-?[0-9a-f]+)", op).group(1), 16)
                    if self.p.ins(nxt)[0] == "rts":
                        if v:
                            out.append(dict(ctx, conds=conds, handler=hnd,
                                            ret=v, at=pc, grab=grab))
                        break
                    regs = dict(regs, d0=("imm", v))
                    flag = ("imm", v)
                elif base == "rts":
                    if kind != "special" and hnd is not None:
                        out.append(dict(ctx, conds=conds, handler=hnd, ret=1,
                                        at=pc, grab=grab))
                    break
                elif base == "bra" or base == "jmp":
                    t = target(mn, op)
                    if t is None:
                        self.unknown[pc] = f"{mn} {op}"
                        break
                    pc = t
                    continue
                elif base in ("beq", "bne", "bmi", "bpl", "bcs", "bcc", "bhi",
                              "bls", "bge", "blt", "bgt", "ble"):
                    t = target(mn, op)
                    a = self.cond(flag, base, True)
                    b = self.cond(flag, base, False)
                    n1, n2 = self.apply(ctx, conds, a), self.apply(ctx, conds, b)
                    if n1:
                        st.append((t, n1[0], n1[1], regs, flag, hnd, grab))
                    if not n2:
                        break
                    ctx, conds = n2
                elif base in ("jsr", "bsr"):
                    t = target(mn, op)
                    if t is not None and 0x1EB56 <= t < 0x1EEBE:
                        arg = regs.get("d0")
                        self.helpers[t] = self.helpers.get(t, 0) + 1
                        flag = ("helper", t, arg)
                    elif t == 0x1EB20:      # registro de arremesso em A0
                        grab = regs["a0"][1]
                        if kind != "special":
                            hnd = THROWS + 4 * self.p.b(grab)
                            hnd = self.p.l(hnd)
                    elif t == 0x3F8A:       # testa a caixa de agarre
                        flag = ("grab",)
                    elif t == 0x16AC0:      # distância -> $bc(a4)
                        pass
                    else:
                        flag = ("call", t)
                        self.unknown[pc] = f"{mn} {op}"
                elif mn == "move.l" and op.endswith("$198(a4)"):
                    hnd = int(re.match(r"#\$([0-9a-f]+)", op).group(1), 16)
                elif base == "lea":
                    m = re.match(r"\$([0-9a-f]+)(?:\(pc\)|\.l), (a\d)", op)
                    if m:
                        regs = dict(regs, **{m.group(2): ("imm", int(m.group(1), 16))})
                elif base in ("btst", "tst", "andi", "cmpi", "move", "cmp",
                              "sub", "and", "moveq", "movea", "subi", "neg",
                              "bclr", "clr", "ori", "nop", "bset", "add",
                              "addq", "subq", "addi", "adda", "lsr", "lsl", "suba"):
                    regs, flag = self.ex(mn, op, regs, flag, pc)
                else:
                    self.unknown[pc] = f"{mn} {op}"
                pc = nxt
        return out

    def val(self, s, regs):
        if s in regs:
            return regs[s]
        m = re.match(r"^#\$?(-?[0-9a-f]+)$", s)
        if m:
            return ("imm", int(m.group(1), 16))
        m = re.match(r"^\$([0-9a-f]+)\(a3\)$", s)
        if m:
            o = int(m.group(1), 16)
            if o >= 0x6F and (o - 0x6F) % 2 == 0:
                return ("btn", (o - 0x6F) // 2, 0xFF)
        return ("mem", s)

    def ex(self, mn, op, regs, flag, pc):
        base = mn.split(".")[0]
        parts = [x.strip() for x in re.split(r", (?![^(]*\))", op)]
        if base == "move" or base == "movea" or base == "moveq":
            v = self.val(parts[0], regs)
            if re.match(r"^[da]\d$", parts[1]):
                regs = dict(regs, **{parts[1]: v})
            return regs, v if base != "movea" else flag
        if base == "tst":
            return regs, self.val(parts[0], regs)
        if base == "andi":
            v, m = self.val(parts[1], regs), int(parts[0][2:], 16)
            v = ("btn", v[1], v[2] & m) if v[0] == "btn" else ("and", v, m)
            if parts[1][0] == "d":
                regs = dict(regs, **{parts[1]: v})
            return regs, v
        if base in ("btst", "bclr", "bset"):
            v = self.val(parts[1], regs)
            b = self.val(parts[0], regs)
            if v[0] == "btn" and b[0] == "imm":
                return regs, ("btn", v[1], v[2] & (1 << b[1]))
            return regs, ("bit", v, b)
        if base in ("cmpi", "cmp"):
            return regs, ("cmp", self.val(parts[1], regs), self.val(parts[0], regs))
        if base in ("ori", "clr", "nop"):
            return regs, flag
        self.unknown[pc] = f"{mn} {op}"
        if re.match(r"^[da]\d$", parts[-1]):
            regs = dict(regs, **{parts[-1]: ("expr", f"{mn} {op}")})
        return regs, ("expr", f"{mn} {op}")

    def cond(self, flag, br, taken):
        neg = {"beq": "bne", "bne": "beq", "bmi": "bpl", "bpl": "bmi",
               "bcs": "bcc", "bcc": "bcs", "bhi": "bls", "bls": "bhi",
               "bge": "blt", "blt": "bge", "bgt": "ble", "ble": "bgt"}
        return flag, br if taken else neg[br]

    def apply(self, ctx, conds, c):
        """Acrescenta a condição; None se for contraditória."""
        flag, br = c
        if flag is None:
            return ctx, conds
        if flag[0] == "mem" and flag[1] == "$1d6(a4)":
            v = 1 if br == "bne" else 0
            return None if ctx["ex"] not in (None, v) else (dict(ctx, ex=v), conds)
        if flag[0] == "bit" and flag[1] == ("mem", "$e0(a4)") and flag[2] == ("imm", 1):
            v = 1 if br == "bne" else 0
            return None if ctx["air"] not in (None, v) else (dict(ctx, air=v), conds)
        if flag[0] == "mem" and flag[1] == "$1b2(a4)":
            return ctx, conds
        if flag[0] == "bit" and flag[1][0] == "mem" and flag[1][1].endswith("(a6)"):
            m = re.match(r"^\$([0-9a-f]+)\(a6\)$", flag[1][1])
            o = int(m.group(1), 16) if m else 0
            if o >= 4 and flag[2][0] == "imm":
                i = (o - 4) * 4 + flag[2][1] // 2
                if br == "bne":
                    return ctx, conds + (("cmd", i),)
                return ctx, conds
            return ctx, conds + (("in", flag, br),)
        if flag[0] == "helper":
            return (ctx, conds + (("helper", flag[1], flag[2]),)) if br == "bne" \
                else (ctx, conds)
        if flag[0] == "grab":
            return ctx, conds + (("grab", br == "bne"),)
        if flag[0] == "btn":
            return ctx, conds + (("btn", flag[1], flag[2], br == "bne"),)
        if flag[0] == "imm":
            z = flag[1] == 0
            ok = (br == "beq") == z if br in ("beq", "bne") else True
            return (ctx, conds) if ok else None
        return ctx, conds + (("st", flag, br),)


def text(c):
    rel = {"beq": "==", "bne": "!=", "bcs": "<", "bcc": ">=", "bhi": ">",
           "bls": "<=", "blt": "<", "bge": ">=", "bgt": ">", "ble": "<="}

    def v(x):
        if x[0] == "imm":
            return f"0x{x[1]:X}"
        if x[0] == "mem":
            return x[1]
        if x[0] == "and":
            return f"({v(x[1])} & 0x{x[2]:X})"
        if x[0] == "btn":
            return f"botão[{x[1]}]&0x{x[2]:X}"
        return str(x[1:]) if x[0] != "call" else f"call_{x[1] or 0:06X}()"
    f, br = c[1], c[2]
    if f[0] == "cmp":
        return f"{v(f[1])} {rel.get(br, br)} {v(f[2])}"
    if f[0] == "bit":
        b = f[2][1] if f[2][0] == "imm" else v(f[2])
        return f"{v(f[1])} bit{b} {'=1' if br == 'bne' else '=0'}"
    if br in ("bmi", "bpl"):
        return f"{v(f)} bit7 {'=1' if br == 'bmi' else '=0'}"
    return f"{v(f)} {rel.get(br, br)} 0"


def merge(p, res):
    """Junta caminhos que só diferem na posição da tela/no sucesso do agarre."""
    out = {}
    twin = {(d["kind"], d["ex"], d["air"], d["cmd"], d["helper"], d["btn"])
            for d in res if not d["grabok"]}
    for d in res:
        d["close"] = False
        if d["grabok"]:             # sucesso: o handler real vem do registro
            if (d["kind"], d["ex"], d["air"], d["cmd"], d["helper"], d["btn"]) in twin:
                continue
            d["handler"] = p.l(THROWS + 4 * p.b(d["grab"]))
            d["close"] = True       # só sai com o oponente ao alcance
        k = (d["kind"], d["ex"], d["air"], d["cmd"], d["helper"], d["handler"],
             d["btn"])
        if k in out:
            o = out[k]
            o["extra"] = [e for e in o["extra"] if e in d["extra"]]
            o["grab"] = o["grab"] or d["grab"]
        else:
            out[k] = dict(d)
    for d in out.values():
        d.pop("grabok")
        # "oponente no chão/no ar" só descreve o teste do agarre
        d["extra"] = [e for e in d["extra"]
                      if not (d["grab"] and e.startswith("$e0(a0)"))]
    return list(out.values())


def entries(p, cid, sym=None):
    sym = sym or Sym(p)
    res = []
    for kind, base in TBL.items():
        e = base + p.sw(base + cid * 2)
        for r in sym.run(e, kind):
            d = dict(kind=kind, ex=r["ex"], air=r["air"], cmd=None, helper=None,
                     harg=None, handler=r["handler"], ret=r["ret"], extra=[])
            if kind == "special" and r["ret"] == 2:
                d["kind"] = "command"
            d["grab"], d["at"], d["grabok"] = r["grab"], r["at"], None
            mask = {}
            for c in r["conds"]:
                if c[0] == "cmd":
                    d["cmd"] = c[1]
                elif c[0] == "grab":
                    d["grabok"] = c[1]
                elif c[0] == "helper":
                    d["helper"], d["harg"] = c[1], c[2]
                elif c[0] == "btn":
                    mask.setdefault(c[1], []).append((c[2], c[3]))
                else:
                    d["extra"].append(text(c))
            ok = None
            for i, tests in mask.items():
                ok = "".join(n for b, n in BTN.items()
                             if all(bool(b & m) == want for m, want in tests))
                d["btnidx"] = i
            d["btn"] = ok
            if ok == "":
                continue
            res.append(d)
    return merge(p, res), sym


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    sym = Sym(p)
    for cid, ch in enumerate(CHARS):
        r, _ = entries(p, cid, sym)
        if len(sys.argv) > 2 and ch not in sys.argv[2:]:
            continue
        print("==", ch, len(r))
        for d in r:
            h = f"{d['handler']:06X}" if d["handler"] else "-"
            print(f"  {d['kind']:8} ex={d['ex']} air={d['air']} cmd={d['cmd']} "
                  f"hlp={d['helper'] and hex(d['helper'])}/{d['harg']} "
                  f"btn={d['btn']} -> {h} grab={d['grab'] and hex(d['grab'])} {'PERTO' if d['close'] else ''} {'; '.join(d['extra'])}")
    print("desconhecidas", len(sym.unknown))
    for a, s in sorted(sym.unknown.items()):
        print(f"  {a:06X} {s}")
    print("helpers", {hex(k): v for k, v in sorted(sym.helpers.items())})
