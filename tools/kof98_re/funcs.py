"""Lista todas as funções dos golpes e do motor, com nome e registradores usados.

Uso: python3 funcs.py prog.bin moves_dir kw.html saida.json
Parte das fases achadas por moves.py e segue jsr, tabelas de estado
(move.l #rotina, (a4)) e filhos (lea rotina, a0 + spawn). Para cada função
calcula os registradores de entrada e se o resultado volta em D0/A0/flag Z,
o que o script do Ghidra usa para montar a assinatura.
"""
import json
import re
import sys
import unicodedata

from dis68k import COND, Prog
from dispatch import CHARS
from match import match, titles
from names import site
from symex import NAMES

REG = re.compile(r"\b([ad][0-7])\b")
FREE = {"d0", "d1", "d2", "d3", "d4", "d5", "d6", "d7", "a0", "a1", "a2"}
NOFLAG = ("movea", "lea", "movem", "exg", "pea", "suba", "adda", "bra", "jmp", "nop", "db",
          "link", "unlk", "s")
PURE = ("move.", "movea", "moveq", "lea", "clr", "movem")


def regs(s):
    out = set()
    for part in re.split(r"[/,\s()]+", s):
        m = re.match(r"^([ad])(\d)-[ad]?(\d)$", part)
        if m:
            out |= {f"{m[1]}{i}" for i in range(int(m[2]), int(m[3]) + 1)}
    return out | set(REG.findall(s))


def split(op):
    d, cur, out = 0, "", []
    for c in op:
        d += (c == "(") - (c == ")")
        if c == "," and not d:
            out.append(cur.strip())
            cur = ""
        else:
            cur += c
    return out + [cur.strip()] if cur.strip() else out


def target(op):
    m = re.match(r"^\$([0-9a-f]+)(\.[lw]|\(pc\))?$", split(op)[-1] if op else "")
    return int(m[1], 16) if m else None


def usedef(mn, op):
    """(lê, escreve) entre D0-D7/A0-A6 e a flag 'z'."""
    o = split(op)
    if mn.startswith("movem"):
        if "(a7)" in op:
            return set(), set()      # salva/restaura
        return (regs(o[0]) | regs(o[1]), set()) if "(" in o[1] else (regs(o[0]), regs(o[1]))
    if mn[:5] in ("move.", "movea") and ("-(a7)" in op or "(a7)+" in op):
        return set(), set()          # idem, um registrador
    rd, wr = set(), set()
    if o:
        last = o[-1]
        for x in o[:-1]:
            rd |= regs(x)
        if re.fullmatch(r"[ad][0-7]", last):
            if mn[:3] in ("cmp", "tst", "bts"):
                rd.add(last)
            else:
                wr.add(last)
                if not mn.startswith(PURE):
                    rd.add(last)
        else:
            rd |= regs(last)
    if mn in ("beq", "bne", "seq", "sne") or mn[:3] in ("beq", "bne"):
        rd.add("z")
    elif not mn.startswith(NOFLAG) and mn[:3] not in [c[:3] for c in COND]:
        wr.add("z")
    return rd, wr


# estados do motor vistos na sonda durante os golpes básicos e as reações
ENGINE = {0x3A1A: "testa_colisoes", 0x3E50: "altura_da_defesa", 0x1B84C: "choque_de_projeteis",
          0x13E64: "pode_saltar_parede", 0x13E9C: "salto_parede", 0x13EE2: "salto_parede_impulso",
          0x18052: "tem_salto_parede", 0x1806C: "lado_da_tela", 0x13AC8: "parado", 0x13C16: "pulo_neutro_inicio", 0x13C72: "pulo_neutro_subida",
          0x13CEE: "pulo_neutro_queda", 0x13F2A: "pulo_preparo", 0x13F52: "pulo_diagonal_inicio",
          0x13FAA: "pulo_diagonal_subida", 0x14012: "pulo_diagonal_queda", 0x142EC: "andar_tras",
          0x14394: "agachando", 0x14446: "agachado", 0x14546: "golpe_agachado_volta",
          0x145C4: "golpe_em_pe", 0x14666: "golpe_agachado", 0x14704: "golpe_aereo",
          0x14750: "golpe_aereo_pouso", 0x14966: "guarda_em_pe", 0x14BAC: "guarda_agachado",
          0x151A0: "rolamento_inicio", 0x151C4: "rolamento", 0x151F6: "rolamento_fim",
          0x158FC: "modo_max", 0x1595A: "escolhe_normal_chao", 0x15B54: "escolhe_normal_ar",
          0x183AA: "id_acerto_do_normal", 0x1B2C4: "golpe_conectou", 0x1B37A: "hitstop_inicio",
          0x1B388: "hitstop", 0x1B5F4: "apanhou", 0x1DB1A: "apanhou_hitstop",
          0x1BC1E: "apanhou_recuo", 0x1D154: "defendeu_hitstop", 0x1D1C0: "defendeu_recuo"}
# assinaturas que a análise não vê (registradores guardados na pilha)
FIXSIG = {0x24944: ("a0 d1 d2 d3 d5 d6", "a1"), 0x3434: ("a0 d0", "a1"), 0x33A8: ("", "d0"),
          0x7A98: ("d0", ""), 0x5BA6: ("", "")}


def width(F, e, r, seen=()):
    """'l' se a função usa o registrador de entrada em 32 bits, senão 'w'."""
    if e in seen:
        return "w"
    b, a = F.body2[e], e
    for mn, op, sz, nx in b.values():
        if mn[:3] in ("jsr", "bsr") or mn == "->":
            t = target(op)
            if t in F.inp and r in F.inp[t] and width(F, t, r, (*seen, e)) == "l":
                return "l"
        elif r in usedef(mn, op)[0] and mn.endswith(".l") and "(" not in op.split(r)[0][-6:]:
            return "l"
    return "w"


class Funcs:
    def __init__(self, p):
        self.p, self.f, self.phase = p, {}, set()

    def body(self, e, stop=()):
        """Instruções alcançáveis de e, sem entrar em outras funções de `stop`."""
        p, seen, work = self.p, {}, [e]
        while work:
            a = work.pop()
            while a not in seen:
                if a in stop and a != e:
                    seen[a] = ("->", f"${a:x}", 0, ())
                    break
                i = p.ins(a)
                if i is None:
                    break
                mn, op, sz = i
                base = mn.split(".")[0]
                t = target(op) if base[0] in "bjd" else None
                if base in ("rts", "rte", "rtr"):
                    nx = ()
                elif base in ("bra", "jmp"):
                    nx = (t,) if t is not None and t < 0x100000 else ()
                elif base in COND:
                    nx = (t, a + sz)
                else:
                    nx = (a + sz,)
                seen[a] = (mn, op, sz, nx)
                if not nx:
                    break
                work += nx[1:] if nx[0] == a + sz else nx
                a = nx[0] if nx[0] == a + sz else a
                if a in seen and nx[0] != a:
                    break
        return seen

    def close(self, roots):
        work = list(roots)
        self.jumps = {}
        while work:
            e = work.pop()
            if e in self.f:
                continue
            b = self.f[e] = self.body(e)
            for a, (mn, op, sz, nx) in b.items():
                base = mn.split(".")[0]
                t = target(op) if base in ("jsr", "bsr", "bra", "jmp") or base in COND else None
                if base in ("jsr", "bsr") and t and t < 0x100000:
                    work.append(t)
                elif t is not None and (t < e or t > e + 0x600 or base == "jmp"):
                    self.jumps.setdefault(t, set()).add(e)
                m = re.match(r"^#\$([0-9a-f]+), (\(a4\)|\$134\(a4\)|\$19c\(a4\)|\$1a0\(a4\)|\$1e8\(a4\))$", op)
                if mn == "move.l" and m:
                    x = int(m[1], 16)
                    if 0x1000 < x < 0x100000 and self.p.is_code(x):
                        self.phase.add(x)
                        work.append(x)
                if mn == "lea.l" and op.endswith(", a0"):
                    x = target(split(op)[0])
                    n = [self.p.ins(a + sz)]
                    c = a + sz
                    for _ in range(12):
                        i = self.p.ins(c)
                        if not i:
                            break
                        if i[0] == "jsr":
                            if target(i[1]) in (0x3434, 0x24944) and x and x < 0x100000 \
                                    and self.p.is_code(x):
                                self.phase.add(x)
                                work.append(x)
                            break
                        c += i[2]

    def solve(self, entries):
        """Vida dos registradores entre funções, até estabilizar."""
        self.body2 = {e: self.body(e, entries) for e in entries}
        self.inp = {e: set() for e in entries}
        self.defs = {e: set() for e in entries}
        for e, b in self.body2.items():
            for mn, op, sz, nx in b.values():
                if mn != "->" and mn[:3] not in ("jsr", "bsr"):
                    self.defs[e] |= usedef(mn, op)[1]
        ch = True
        while ch:
            ch = False
            for e, b in self.body2.items():
                for mn, op, sz, nx in b.values():
                    t = target(op) if mn[:3] in ("jsr", "bsr", "->") else None
                    if t in self.defs and not self.defs[t] <= self.defs[e]:
                        self.defs[e] |= self.defs[t]
                        ch = True
        self.after = {}
        ch = True
        while ch:
            ch = False
            self.after = {}
            for e, b in self.body2.items():
                live = {a: set() for a in b}
                order = sorted(b, reverse=True)
                again = True
                while again:
                    again = False
                    for a in order:
                        mn, op, sz, nx = b[a]
                        out = set().union(*[live[n] for n in nx if n in live]) if nx else set()
                        if mn[:3] in ("jsr", "bsr") or mn == "->":
                            t = target(op)
                            if t in self.inp:
                                self.after.setdefault(t, set()).update(out)
                                v = self.inp[t] | (out - self.defs[t])
                            else:
                                v = out
                        else:
                            r, w = usedef(mn, op)
                            v = r | (out - w)
                        if v != live[a]:
                            live[a] = v
                            again = True
                if e in self.phase:     # chamada pelo laço de objetos
                    continue
                if live.get(e, set()) - {"z"} != self.inp[e]:
                    self.inp[e] = live[e] - {"z"}
                    ch = True


def slug(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "_", s).strip("_")


def main(prog, mvdir, html, out):
    p, st = Prog(prog), site(html)
    names, owner, order = {}, {}, []

    def walk(ch, base, v, n):
        """Dá nome às fases na ordem em que aparecem."""
        if "trans" not in v:
            return
        for a in [v["entry"]] + [t[k] for t in v["trans"] for k in ("pc", "to") if t[k]]:
            if a < 0x100000 and a not in names and a not in NAMES and (a >= 0x3B000):
                names[a] = f"{base}_f{n[0]}"
                owner[a] = ch
                n[0] += 1
            order.append(a)
        for i, k in enumerate(v.get("kids", ())):
            walk(ch, base + "_obj", k, n)
        for k in v.get("hooks", ()):
            walk(ch, base, k, n)

    for ch in CHARS:
        J = json.load(open(f"{mvdir}/{ch}.json"))
        r, _ = match(p, st, ch, J["moves"])
        for ex, m, x in r:
            t = list(titles(ch, m, x))
            base = f"{ch}_{slug(t[0]) if t else hex(m['handler'])[2:]}"[:60]
            n = [0]
            while any(k.startswith(base + "_f") for k in names.values()) and \
                    m["handler"] not in names:
                base += "_b"
            for v in m["variants"]:
                walk(ch, base, v, n)
    F = Funcs(p)
    roots = {a for a in order if a < 0x100000} | set(NAMES) | set(ENGINE)
    F.phase = {a for a in roots if a not in NAMES} - {0x1595A, 0x15B54, 0x183AA, 0x3A1A, 0x3E50, 0x1B84C, 0x13E64,
                                                          0x18052, 0x1806C}
    F.close(roots)
    tails = {t for t, s in F.jumps.items() if len(s) >= 4 and p.is_code(t, 2)}
    F.close(tails)
    ents = set(F.f)
    F.solve(ents)
    # entrada que quase nenhum chamador prepara é registrador salvo ou lixo
    callers = {}
    for e, b in F.body2.items():
        for mn, op, sz, nx in b.values():
            t = target(op) if mn[:3] in ("jsr", "bsr", "->") else None
            if t in ents:
                callers.setdefault(t, set()).add(e)
    ch = True
    while ch:
        ch = False
        for e in ents:
            cs = callers.get(e, ())
            for r in list(F.inp[e]):
                ok = sum(1 for c in cs if r in F.inp[c] or any(
                    r in usedef(m, o)[1] for m, o, _, _ in F.body2[c].values() if m != "->"))
                if cs and ok < 0.3 * len(cs):
                    F.inp[e].discard(r)
                    ch = True
    res = {}
    # dono das rotinas locais: o personagem cujas funções a usam; nenhum se
    # mais de um personagem usa
    own = {a: {c} for a, c in owner.items()}
    ch = True
    while ch:
        ch = False
        for e, b in F.body2.items():
            for mn, op, sz, nx in b.values() if own.get(e) else ():
                t = target(op) if mn[:3] in ("jsr", "bsr", "->") else None
                m = re.match(r"^#\$([0-9a-f]+), .*\(a4\)$", op)
                for x in (t, int(m[1], 16) if m else None):
                    if x in ents and x >= 0x3B000 and x not in names and \
                            not own[e] <= own.setdefault(x, set()):
                        own[x] |= own[e]
                        ch = True
    owner = {a: next(iter(c)) for a, c in own.items() if len(c) == 1}
    patch, ovr = [], []
    for e, b in F.body2.items():
        for a, (mn, op, sz, nx) in b.items():
            if mn == "move.l" and sz == 6 and op == f"#${a + 6:x}, (a4)" and a + 6 in ents:
                patch.append(a)
            base = mn.split(".")[0]
            if base in ("bra", "jmp") or base in COND:
                t = target(op)
                if t in ents and t != e:
                    ovr.append(a)
    for e in sorted(ents):
        if e in names:
            nm = names[e]
        elif e in NAMES:
            nm = NAMES[e]
        elif e in ENGINE:
            nm = ENGINE[e]
        else:
            nm = f"{owner[e]}_sub_{e:06x}" if e in owner else f"motor_{e:06x}"
        af = F.after.get(e, set()) & F.defs[e]
        ret = "z" if "z" in af else "d0" if "d0" in af else \
            "a0" if "a0" in af and "a0" not in F.inp[e] and e not in NAMES else ""
        if e in FIXSIG:
            F.inp[e], ret = set(FIXSIG[e][0].split()), FIXSIG[e][1]
        res[f"{e:06X}"] = dict(name=nm, owner=owner.get(e), inp=[r + ("w" if r[0] == "d" and width(F, e, r) == "w" else "")
                                    for r in sorted(F.inp[e] & FREE)], ret=ret,
                               calls=sorted({target(o) for m, o, _, _ in F.body2[e].values()
                                             if m[:3] in ("jsr", "bsr", "->") and target(o) in ents}),
                               size=len(F.body2[e]), phase=e in F.phase,
                               pcs=sorted(a for a, i in F.body2[e].items() if i[0] != "->"))
    json.dump(dict(funcs=res, patch=[f"{a:06X}" for a in sorted(set(patch))],
                   ovr=[f"{a:06X}" for a in sorted(set(ovr))]), open(out, "w"), indent=0)
    print(len(res), "funções;", sum(1 for v in res.values() if v["owner"]), "de personagem;",
          len(set(patch)), "encadeamentos;", len(tails), "finais comuns")


if __name__ == "__main__":
    main(*sys.argv[1:5])
