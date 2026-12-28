"""Monta, para cada personagem, a árvore de golpes a partir da ROM.

Uso: python3 moves.py prog.bin saida_dir [personagem...]
Para cada entrada do despachante roda symex em cada variação (botão, e DM/SDM
nos supers) e guarda fases, segmentos de ataque (ID de acerto $EF), entradas
das continuações, agarres, objetos criados e o conjunto de endereços do código.
"""
import json
import os
import sys
from multiprocessing import Pool

from commands import lists, step
from dis68k import Prog
from dispatch import CHARS, Sym, entries
from symex import BTN, ENDS, NAMES, Sim, helper, sx

DEBUG = os.environ.get("DBG")
BIT = {n: b for b, n in BTN.items()}
FIELD = {0x7C: "quadro.fim", 0x7D: "quadro.evento", 0x20: "altura", 0xBC: "distância",
         0x138: "vida", 0x80: "elemento", 0xE8: "barra", 0x1A4: "botão_usado",
         0x18: "x", 0x50: "vel_x", 0x58: "vel_y", 0x31: "lado", 0xEF: "id_acerto",
         0x72: "ação", 0xB6: "oponente", 0x1D6: "modo_EX", 0xE4: "e4", 0x170: "cpu"}


# rotinas chamadas pelo motor: a do atacante quando o golpe conecta (0x1B40A),
# a que a vítima passa a rodar (0x1D6B6) e a do fim de uma queda (0x165FA)
HOOK = {0x19C: "conectou", 0x1A0: "vítima", 0x134: "fim da queda"}


def inp(sim, L, conds):
    """Entradas exigidas por um caminho, em notação de golpe."""
    out, cmd, bt = [], None, None
    for f, br in conds:
        if not f:
            continue
        if f[0] == "bit" and isinstance(f[1], tuple) and f[1][0] == "in" and f[1][1] >= 4:
            if br == "bne":
                i = (f[1][1] - 4) * 4 + (f[2] >> 1)
                cmd = i
                out.append(("cmd", i, None))
        elif f[0] == "tst" and isinstance(f[1], tuple) and f[1][0] == "btn":
            if br == "bne":
                b = "".join(n for k, n in BTN.items() if f[1][2] & k)
                if out and out[-1][0] == "cmd" and out[-1][1] == f[1][1]:
                    out[-1] = ("cmd", f[1][1], b)
                else:
                    out.append(("cmd", f[1][1], b))
            elif out and out[-1][0] == "cmd" and out[-1][1] == f[1][1]:
                out.pop()
        elif f[0] == "tst" and isinstance(f[1], tuple) and f[1][0] == "and" and \
                isinstance(f[1][1], tuple) and f[1][1][0] == "in" and br == "bne":
            if f[1][1][1] == 1:
                out.append(("btn", "".join(n for k, n in BTN.items() if f[1][2] & k)))
            elif f[1][1][1] == 0:
                out.append(("dir", f[1][2]))
        elif f[0] == "bit" and isinstance(f[1], tuple) and f[1][0] == "in" and br == "bne":
            if f[1][1] == 1 and f[2] >= 4:
                out.append(("btn", BTN[1 << f[2]]))
            elif f[1][1] == 0:
                out.append(("dir", 1 << f[2]))
        elif f[0] == "helper" and br == "bne":
            out.append(("help", f[1]))
        elif f[0] == "tst" and isinstance(f[1], tuple) and f[1] == ("call", 0x24EBA):
            pass
    return out


def inp_text(p, L, items):
    t = []
    for i in items:
        if i[0] == "cmd":
            r = L[i[1]] if i[1] < len(L) else None
            m = motion(r) if r else f"comando[{i[1]}]"
            t.append(m + ("+" if m else "") + "/".join(i[2] or "ABCD"))
        elif i[0] == "btn":
            t.append("/".join(i[1]))
        elif i[0] == "dir":
            t.append("segurar " + step(0x04, i[1]).replace("*", ""))
        else:
            d, b = helper(p, i[1])
            t.append(f"{d}+{b}" if d else b)
    return " e ".join(t)


def motion(r):
    """Texto curto do comando: 236, 623, [4]6..."""
    from names import key_cmd
    full = {"26": "236", "24": "214", "62": "623", "42": "421", "426": "41236",
            "624": "63214", "2424": "214214", "2626": "236236", "2426": "2141236",
            "2624": "2363214", "6246": "632146", "6426": "641236",
            "426426": "4123641236", "624624": "6321463214", "246": "2141236",
            "[46": "[4]6", "[28": "[2]8", "[16": "[1]6", "2": "2", "28": "28", "": "repetir",
            "6": "16"}
    k = key_cmd(r)
    n = sum(1 for o, v in r["steps"] if v & 15 == 2 and o != 0x2C)
    if k == "2" and n > 1:
        return "2" * n
    if k == "6246" and n:
        return "632146"
    return full.get(k, k)


def cond_text(sim, conds):
    out = []
    from dispatch import text
    for f, br in conds:
        if not f:
            continue
        f1 = f[1] if len(f) > 1 else None
        if f[0] == "grab":
            out.append("agarrou" if br == "bne" else "agarre falhou")
            continue
        if f[0] == "helper":
            continue
        if isinstance(f1, tuple) and f1[0] in ("in", "btn"):
            continue
        if isinstance(f1, tuple) and f1[0] == "and" and isinstance(f1[1], tuple) and f1[1][0] == "in":
            continue
        if f[0] == "tst" and f1 == ("f", 0x7C, 1) and br in ("bmi", "bpl"):
            if br == "bmi":
                out.append("fim da animação")
            continue
        if f[0] == "tst" and f1 == ("f", 0x7D, 1) and br in ("bmi", "bpl"):
            if br == "bmi":
                out.append("evento do quadro")
            continue
        if f[0] == "bit" and f1 == ("f", 0x7C, 1) and f[2] == 5:
            if br == "bne":
                out.append("janela de continuação")
            continue
        if f[0] == "tst" and f1 == ("call", 0x37E0):
            out.append("aterrissou" if br in ("bmi", "beq", "ble") else "no ar")
            continue
        if f[0] == "bit" and isinstance(f1, tuple) and f1[0] == "f":
            n = FIELD.get(f1[1], f"${f1[1]:X}")
            out.append(f"{n}.bit{f[2]}={1 if br == 'bne' else 0}")
            continue
        rel = {"beq": "==", "bne": "!=", "bcs": "<", "bcc": ">=", "bhi": ">", "bls": "<=",
               "blt": "<", "bge": ">=", "bgt": ">", "ble": "<=", "bmi": "< 0", "bpl": ">= 0"}[br]
        a = sim.text(f1)
        if isinstance(f1, tuple) and f1[0] == "f":
            a = FIELD.get(f1[1], a)
        if f[0] == "cmp":
            b = f[2]
            b = b if isinstance(b, int) else sim.text(b)
            out.append(f"{a} {rel} {b}")
        elif "0" in rel[-1:]:
            out.append(f"{a} {rel}")
        else:
            out.append(f"{a} {rel} 0")
    return out


def continuations(trans):
    """Código que só se alcança com entradas extras, agrupado pela sequência.

    Devolve [(entradas, texto, fase inicial, [IDs de acerto], [ações])].
    """
    def cost(c):
        return sum(max(1, len(x[0])) for x in c)
    out = {}
    for t in trans:
        if t["dst"] is not None:
            out.setdefault(t["src"], []).append(t)
    best, order = {0: ()}, [0]
    work = [0]
    while work:                     # menor número de entradas até cada nó
        n = min(work, key=lambda x: (cost(best[x]), order.index(x)))
        work.remove(n)
        for t in out.get(n, ()):
            c = best[n] + ((tuple(map(tuple, t["inp"])), t["input"]),) if t["inp"] else best[n]
            d = t["dst"]
            if d not in best or cost(c) < cost(best[d]):
                if d not in best:
                    order.append(d)
                best[d] = c
                work.append(d)
    pcs = {}
    for t in trans:                 # estado = fase + ID de acerto + ação
        if t["src"] in best and t["dst"] is not None:
            k = t["to"], t["hit"], t["act"]
            c = best[t["dst"]]
            if k not in pcs or cost(c) < cost(pcs[k]):
                pcs[k] = c
    res = {}
    for t in trans:
        if t["src"] not in best:
            continue
        c = best[t["src"]] + (((tuple(map(tuple, t["inp"])), t["input"]),) if t["inp"] else ())
        new = t["to"] is not None and t["dst"] is not None and \
            cost(pcs[t["to"], t["hit"], t["act"]]) == cost(c) \
            and len(c) > 0
        if not new:
            continue
        r = res.setdefault(tuple(x[1] for x in c), dict(inp=[x[0] for x in c], start=t["to"],
                                                       hits=[], acts=[], pcs=[]))
        for e in t["ev"]:
            if e[0] == "set" and isinstance(e[2], int):
                if e[1] == 0xEF and e[2] not in r["hits"]:
                    r["hits"].append(e[2])
                if e[1] == 0x72 and e[2] not in r["acts"]:
                    r["acts"].append(e[2])
        if t["to"] not in r["pcs"]:
            r["pcs"].append(t["to"])
    return [dict(chain=list(k), **v) for k, v in res.items() if v["hits"] or v["acts"]]


def mem_setup(ex, air=0):
    return {(0x31, 1): 1, (0x170, 1): 0, (0x1D6, 1): ex, (0x1D5, 1): 0}


def events(sim, ev):
    out = []
    for e in ev:
        if e[0] == "set":
            v = e[3]
            if e[1] in (0x50, 0x54, 0x58, 0x5C) and isinstance(v, int):
                v = round(sx(v, 4) / 65536, 4) if e[2] == 4 else round(sx(v, 2) / 65536, 5)
            out.append(["set", e[1], v])
        elif e[0] == "phase":
            out.append(["phase", e[1]])
        elif e[0] == "sound":
            out.append(["sound", e[1]])
        elif e[0] == "spawn":
            r = e[2]
            w = {k: v for k, v in e[3].items() if isinstance(v[1], int) or v[1] is None}
            out.append(["spawn", r["a0"] if isinstance(r["a0"], int) else None,
                        *[sx(r[k] & 0xFFFF, 2) if isinstance(r[k], int) else None
                          for k in ("d2", "d3", "d5", "d6")],
                        {str(k): list(v) for k, v in w.items()}])
        elif e[0] == "life":
            out.append(["life", *e[1:-1]])
        elif e[0] == "flag":
            out.append(["flag", *e[1:-1]])
        elif e[0] == "grabtest":
            out.append(["grab", e[1]])
        elif e[0] == "move":
            out.append(["move", *e[1:-1]])
        elif e[0] == "opp":
            out.append(["opp", *e[1:-1]])
        elif e[0] == "call":
            out.append(["call", e[1]])
        elif e[0] == "super":
            out.append(["super", e[1]])
    return out


def simulate(p, L, entry, setup, depth=0, seen=None, hooked=False):
    res = simulate1(p, L, entry, setup, depth, seen, hooked)
    if depth == 0:      # $D1 bit 7 pode ser marca própria, não da vítima
        o = simulate1(p, L, entry, setup, 9, seen, True, True)[0]
        have = {tuple(c["chain"]) for c in res[0]["conts"]}
        res[0]["conts"] += [c for c in o["conts"] if tuple(c["chain"]) not in have]
    return res


def simulate1(p, L, entry, setup, depth, seen, hooked, own=False):
    sim = Sim(p)
    sim.own = own
    tr = sim.run(entry, setup)
    if DEBUG and sim.over:
        print(f"  over {entry:06X} prof={depth} nós={len({x['src'] for x in tr})} "
              f"tr={len(tr)}", flush=True)
    res = dict(entry=entry, over=sim.over, unknown=len(sim.unknown), trans=[], kids=[])
    pcs = set(sim.pcs)
    calls = dict(sim.calls)
    done = set()
    kids = {}
    for t in tr:
        ev = events(sim, t["ev"])
        ins = inp(sim, L, t["cond"])
        if t["dst"] == t["src"] and not [e for e in ev if e[0] not in ("call", "move")]:
            continue
        it = inp_text(p, L, ins)
        k = (t["src"], t["dst"], t["to"], it, json.dumps([e for e in ev if e[0] != "call"]))
        ct = cond_text(sim, t["cond"])
        if k in done:
            for o in res["trans"]:
                if o["_k"] == k and len(ct) < len(o["cond"]):
                    o["cond"] = ct
            continue
        done.add(k)
        res["trans"].append(dict(src=t["src"], pc=t["pc"], dst=t["dst"], to=t["to"],
                                 kind=t["kind"], input=it, inp=ins, cond=ct,
                                 hit=t["st"].get(0xEF, 1) if isinstance(
                                     t["st"].get(0xEF, 1), int) else None,
                                 act=t["st"].get(0x72, 2) if isinstance(
                                     t["st"].get(0x72, 2), int) else None, ev=ev, _k=k))
        for e in t["ev"]:
            if e[0] == "spawn" and isinstance(e[2]["a0"], int):
                h, r, w = e[2]["a0"], e[2], e[3]
                kk = (h, str(r["d2"]), str(r["d3"]))
                if kk in kids or len(kids) > 24:
                    continue
                m = mem_setup(setup["mem"].get((0x1D6, 1), 0))
                st = t["st"]
                for off, n in ((0xE0, 4), (0xE4, 4), (0xEE, 1), (0xEF, 1), (0x108, 1),
                               (0x109, 1), (0x1B8, 1), (0x1A4, 1), (0x31, 1)):
                    v = st.get(off, n)
                    if isinstance(v, int):
                        m[(off, n)] = v
                for reg, off in (("d2", 0x70), ("d3", 0x72), ("d5", 0xD2), ("d6", 0xD4)):
                    if isinstance(r[reg], int):
                        m[(off, 2)] = r[reg] & 0xFFFF
                for off, (n, v) in w.items():
                    if isinstance(v, int):
                        m[(off, n)] = v
                kids[kk] = (h, m, r)
    for t in res["trans"]:
        t.pop("_k")
    res["conts"] = continuations(res["trans"])
    res["hooks"] = []
    hk = {}
    for t in tr:
        for e in t["ev"]:
            if e[0] == "set" and e[1] in HOOK and isinstance(e[3], int) and \
                    0x3B000 <= e[3] < 0x90000 and (e[1], e[3]) not in hk:
                hk[e[1], e[3]] = t["st"]
    if not hooked:
        for (off, h), st in hk.items():
            m = {(0x31, 1): 1, (0x170, 1): 0}
            for i, b in st.mem.items():
                if i not in (0x7C, 0x7D, 0x80, 0x81):
                    m[i, 1] = b
            c, cp, cc = simulate(p, L, h, dict(mem=m, btn={}, sdm=setup.get("sdm"),
                                               throw=True), depth, seen, True)
            c["hook"] = HOOK[off]
            res["hooks"].append(c)
            pcs |= cp
            for a, n in cc.items():
                calls[a] = calls.get(a, 0) + n
    if depth < 3:
        seen = set(seen or ())
        for kk, (h, m, r) in kids.items():
            if kk in seen or not 0x3B000 <= h < 0x90000:
                res["kids"].append(dict(entry=h, char=r["d2"], action=r["d3"], common=True))
                continue
            c, cp, cc = simulate(p, L, h, dict(mem=m, btn={}, sdm=setup.get("sdm")),
                                 depth + 1, seen | {kk})
            c["char"], c["action"] = r["d2"], r["d3"]
            res["kids"].append(c)
            pcs |= cp
            for a, n in cc.items():
                calls[a] = calls.get(a, 0) + n
    return res, pcs, calls


def one(args):
    path, out, cid = args
    p = Prog(path)
    ch = CHARS[cid]
    ent, _ = entries(p, cid, Sym(p))
    moves = []
    for e in ent:
        exs = [e["ex"]] if e["ex"] is not None else [0]
        ex = exs[0]
        L = lists(p, cid, ex, 1)
        M = dict(kind=e["kind"], ex=e["ex"], air=e["air"], cmd=e["cmd"], btn=e["btn"],
                 handler=e["handler"], grab=e["grab"], extra=e["extra"], close=e["close"], variants=[])
        dead = e["cmd"] is not None and (e["cmd"] >= len(L) or not L[e["cmd"]])
        if dead:            # comando fora da lista: código que o jogo nunca alcança
            M["motion"], M["raw"], M["unused"] = "?", "(sem comando na lista)", True
        elif e["cmd"] is not None:
            r = L[e["cmd"]]
            M["motion"], M["raw"] = motion(r), r["text"]
            M["window"], M["charge"], M["rec"] = r["window"], r["charge"], r["addr"]
        elif e["helper"]:
            d, b = helper(p, e["helper"])
            if e["kind"] in ("throw", "airthrow"):
                a = e["harg"][1]
                b = {6: "C", 7: "D", 192: "CD"}.get(a, str(a))
                M["btn"], M["motion"] = b, "4/6" if e["kind"] == "throw" else "4/6/2"
            else:
                M["btn"], M["motion"] = b.replace("/", ""), d
        pcs, calls = set(), {}
        sup = None
        bs = [(b, BIT[b]) for b in (e["btn"] or "")] or [(None, 0)]
        for bn, bit in bs:
            for sdm in (2, 3):
                st = dict(mem=mem_setup(ex), btn={e["cmd"]: bit} if bit else {}, sdm=sdm,
                          throw=e["kind"] in ("throw", "airthrow") or e["close"],
                          free=e["handler"] in (0x59370, 0x59AB8))  # filho escreve $D1
                r, pc, cc = simulate(p, L, e["handler"], st)
                sup = any(x[0] == "super" for t in r["trans"] for x in t["ev"])
                r["btn"], r["level"] = bn, ("SDM" if sdm == 3 else "DM") if sup else None
                M["variants"].append(r)
                pcs |= pc
                for a, n in cc.items():
                    calls[a] = calls.get(a, 0) + n
                if not sup:
                    break
        if e["grab"]:
            b = p.d[e["grab"]:e["grab"] + 6]
            M["grabbox"] = dict(id=b[0], air=b[1], box=[sx(b[2], 1), sx(b[3], 1), b[4], b[5]])
            M["throw_handler"] = p.l(0x1E834 + 4 * b[0])
            if e["kind"] in ("special", "command") and not e["close"]:
                r, pc, cc = simulate(p, L, M["throw_handler"], dict(mem=mem_setup(ex), btn={}, sdm=2, throw=True))
                r["btn"], r["level"] = "agarrou", None
                M["variants"].append(r)
                pcs |= pc
        M["super"] = sup
        M["pcs"], M["calls"] = sorted(pcs), calls
        moves.append(M)
    json.dump(dict(char=ch, id=cid, moves=moves),
              open(os.path.join(out, ch + ".json"), "w"), ensure_ascii=False)
    return ch, len(moves), sum(v["over"] for m in moves for v in m["variants"]), \
        sum(v["unknown"] for m in moves for v in m["variants"]), \
        sum(len(v["trans"]) for m in moves for v in m["variants"]), max(len(m["pcs"]) for m in moves)


if __name__ == "__main__":
    path, out = sys.argv[1:3]
    os.makedirs(out, exist_ok=True)
    ids = [CHARS.index(c) for c in sys.argv[3:]] or range(38)
    with Pool(12) as pool:
        for r in pool.imap_unordered(one, [(path, out, i) for i in ids]):
            print(*r, flush=True)
