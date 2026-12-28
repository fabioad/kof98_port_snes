"""Mede um golpe a partir das experiências da sonda (trace.py)."""
from anim import height, kind, reach

ATK = ("ataque", "captura", "projétil")
CORPO = ("corpo", "armadura", "guarda", "autodefesa")


def atk(boxes):
    return [b for b in boxes if kind(b[0]) in ATK]


def defended(q):
    """Estados de defesa do rival (0x1D154 hitstop, 0x1D1C0 recuo)."""
    return 0x1D100 <= q["pc"] < 0x1D440


def idle(pc):
    return 0x13A00 <= pc < 0x13C16


def free(q):
    return 0x13A00 <= q["pc"] < 0x15000 and q["y"] == 0


def runs(fl):
    """[bool] -> [(início, fim)] em quadros contados de 1."""
    out = []
    for i, v in enumerate(fl):
        if v:
            if out and out[-1][1] == i:
                out[-1][1] = i + 1
            else:
                out.append([i + 1, i + 1])
    return out


def window(e, basic, acts):
    """Índices [início, fim) do golpe em e.rows, ou None se não saiu."""
    s = None
    for i, r in enumerate(e.rows):
        if r["act"] in acts if basic else 0x3B000 <= r["pc"] < 0x90000:
            s = i
            break
    if s is None:
        return None
    n = len(e.rows)
    for i in range(s + 1, n):
        if idle(e.rows[i]["pc"]):
            return s, i
    return s, n


def measure(e, basic=False, acts=()):
    w = window(e, basic, acts)
    if not w:
        return None
    s, end = w
    R = e.rows[s:end]
    m = dict(modo=e.mode, dist=e.dist, total=end - s, terminou=end < len(e.rows))
    has = lambda *ks: runs([any(kind(b[0]) in ks for b in r["boxes"]) for r in R])
    a = runs([any(kind(b[0]) in ("ataque", "captura") for b in r["boxes"]) for r in R])
    z = runs([any(kind(b[0]) == "projétil" for b in r["boxes"]) for r in R])
    m["anula_projetil"] = z if a else []
    a = a or z
    m["ativo"] = a
    # projéteis e outros objetos com caixa de ataque
    ob = {}
    for i, r in enumerate(e.rows[s:]):
        for o in r["objs"]:
            k = o["addr"]
            c = ob.setdefault(k, [])
            if c and c[-1]["ate"] == i and c[-1]["char"] == o["char"]:
                c = c[-1]
            else:
                c.append(dict(char=o["char"], de=i + 1, ate=i, acoes=[], ataque=[], x0=o["x"],
                              x1=o["x"], y1=o["y"], y0=o["y"], ef=o["ef"], pcs=[], _p1=r["x"]))
                c = c[-1]
            c["ate"] = i + 1
            c["x1"], c["y1"] = o["x"], o["y"]
            if o["act"] not in c["acoes"]:
                c["acoes"].append(o["act"])
            if not c["pcs"] or c["pcs"][-1] != o["pc"]:
                c["pcs"].append(o["pc"])
            if atk(o["boxes"]):
                if c["ataque"] and c["ataque"][-1][1] == i:
                    c["ataque"][-1][1] = i + 1
                else:
                    c["ataque"].append([i + 1, i + 1])
    m["objetos"] = [c for v in ob.values() for c in v]
    for c in m["objetos"]:
        x0 = c.pop("x0")
        c["dx"], c["percorre"] = x0 - c.pop("_p1"), c.pop("x1") - x0
        c["pcs"] = c["pcs"][:6]
    pr = sorted(x for c in m["objetos"] for x in c["ataque"])
    m["startup"] = a[0][0] - 1 if a else None
    if a:
        m["recuperacao"] = len(R) - a[-1][1]
    m["tem_projetil"] = any(c["ataque"] for c in m["objetos"])
    m["ar"] = runs([r["y"] > 0 for r in R])
    m["sem_corpo"] = runs([not any(kind(b[0]) in CORPO for b in r["boxes"]) for r in R])
    m["autodefesa"], m["armadura"] = has("autodefesa", "guarda"), has("armadura")
    m["captura"], m["contra"] = has("captura"), has("contra")
    m["refletor"] = runs([any(kind(b[0]) == "refletor" for q in [r] + r["objs"] for b in q["boxes"])
                          for r in e.rows[s:]])
    # propriedades dos quadros que atacam (corpo e objetos)
    m["altura"], m["alcance"] = [], []
    for r in e.rows[s:]:
        for q in [r] + r["objs"]:
            if atk(q["boxes"]):
                for k, v in (("altura", height(q["e"]) or "qualquer"), ("alcance", reach(q["d"]))):
                    if v and v not in m[k]:
                        m[k].append(v)
    m["nao_agarravel"] = runs([bool(r["fl"][3] & 0x20) for r in R])
    m["cancela"] = [(x, runs([(r["d"] & 0x0C) == x for r in R])) for x in (4, 8, 12)]
    m["cancela"] = [(x, y) for x, y in m["cancela"] if y]
    m["desloc"] = R[-1]["x"] - R[0]["x"]
    m["altura_max"] = max(r["y"] for r in R)
    m["barra"] = R[-1]["bar"] - e.rows[max(0, s - 1)]["bar"]
    m["acoes"] = []
    for r in R:
        if not m["acoes"] or m["acoes"][-1] != r["act"]:
            m["acoes"].append(r["act"])
    m["efs"] = []
    for r in R:
        if r["ef"] not in m["efs"]:
            m["efs"].append(r["ef"])
    # acertos e defesas
    hits, cura = [], 0
    A = e.rows[max(0, s - 1):]
    contact = None
    for i in range(1, len(A)):
        p, r = A[i - 1], A[i]
        cura += max(0, r["life"] - p["life"])
        dl = p["q"]["life"] - r["q"]["life"]
        dg = p["q"]["guard"] - r["q"]["guard"]
        ds = p["q"]["stun"] - r["q"]["stun"]
        if dl > 0 or dg > 0:
            src = r["ef"]
            hits.append(dict(quadro=i, dano=max(0, dl), guarda=max(0, dg), atord=max(0, ds),
                             id=src, costas=p["q"]["x"] < p["x"] and not any(
                                 0x3B000 <= x["q"]["pc"] < 0x90000 for x in A[max(0, i - 25):i]), defendido=dg > 0 or any(
                                 defended(x["q"]) for x in A[i:i + 3])))
            contact = i
    m["hits"], m["cura"] = hits, cura
    m["autodano"] = max(0, A[0]["life"] - min(r["life"] for r in A)) if A else 0
    if contact is not None:
        pf = next((i for i in range(contact, len(A)) if idle(A[i]["pc"])), None)
        qf = next((i for i in range(contact + 1, len(A)) if free(A[i]["q"]) and
                   A[i]["q"]["life"] == A[-1]["q"]["life"]), None)
        m["vantagem"] = qf - pf if pf is not None and qf is not None else None
        m["derruba"] = any(r["q"]["y"] > 0 for r in A[hits[0]["quadro"]:]) and e.mode != "air"
        m["ko"] = A[-1]["q"]["life"] == 0
    m["x_rival"] = A[-1]["q"]["x"] - A[0]["q"]["x"] if A else 0
    return m


def timeline(e, basic=False, acts=()):
    """Trechos de quadros iguais: ação, elemento, caixas, posição, objetos."""
    w = window(e, basic, acts)
    if not w:
        return []
    s, end = w
    x0, out = e.rows[s]["x"], []
    for i, r in enumerate(e.rows[s:end]):
        os = [o for o in r["objs"] if 0x3B000 <= o["pc"] < 0x90000 or atk(o["boxes"])]
        ob = [(o["char"], o["act"], o["el"], tuple(o["boxes"])) for o in os]
        k = (r["act"], r["el"], tuple(r["boxes"]), ob, r["pc"] in (0x1B37A, 0x1B388, 0x1B2C4))
        if out and out[-1]["_k"] == k:
            out[-1]["dur"] += 1
            continue
        out.append(dict(_k=k, t=i + 1, dur=1, acao=r["act"], el=r["el"], dx=r["x"] - x0,
                        y=r["y"], caixas=r["boxes"], c=r["c"], d=r["d"], e=r["e"], ef=r["ef"],
                        hitstop=k[4],
                        objs=[dict(char=o["char"], act=o["act"], el=o["el"], dx=o["x"] - x0,
                                   y=o["y"], caixas=o["boxes"]) for o in os]))
    for x in out:
        del x["_k"]
    return out
