"""Exporta, por variação de golpe, a execução tick a tick medida no MAME.

  timeline_export.py <saida.json> [char ...]     (dados em work/kof98_re)

Usa report.do_move para saber que experiência pertence a que golpe e grava,
para cada variação e continuação:

  whiff / hit: {"acts": [[tick, ação, elemento, sprite]...], "x": [...],
                "y": [...], "atk"/"hurt": [[tick, caixas]...],
                "c"/"d": bytes $7C/$7D por mudança, "stop": [[ini, fim]...],
                "objs": objetos com ataque, "q": x/y/vida do rival}
Os ticks de "hit" já vêm sem o hitstop.
"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import report
from trace import load
from anim import kind
from dispatch import CHARS
from measure import atk, idle, measure, window  # noqa: F401

WORK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../work/kof98_re")
RE = os.environ.get("KOF98_RE", f"{WORK}/re")
STOP = (0x1B37A, 0x1B388, 0x1B2C4)


SND = os.environ.get("KOF98_SND")        # pastas pr/pf/px da sonda com KP_SND=1


def with_sounds(load):
    """trace.load que também anexa a cada experiência os sons pedidos."""
    def run(fn):
        exps = load(fn)
        f = os.path.join(SND, os.path.basename(os.path.dirname(fn)), os.path.basename(fn))
        by, cur = {}, None
        for ln in open(f) if os.path.exists(f) else ():
            if ln.startswith("EXP"):
                cur = by.setdefault(ln.strip(), [])
            elif ln.startswith("S ") and cur is not None:
                _s, t, code = ln.split()
                cur.append((int(t), int(code, 16)))
        for e in exps:
            e.snd = by.get(e.head, [])
        return exps
    return run


def runs_of(rows, key):
    out = []
    for i, r in enumerate(rows):
        k = key(r)
        if not out or out[-1][1:] != k:
            out.append([i] + k)
    return out


def track(cx, cid, e, w=None):
    w = w or window(e, False, ())
    if not w:
        return None
    s, end = w
    R = e.rows[s:end]
    stop = [r["pc"] in STOP for r in R]
    live = [r for r, z in zip(R, stop) if not z]
    if not live:
        return None
    # ticks em que o quadro não anda (hitstop) saem; a conta do contato fica
    st, n = [], 0
    for z in stop:
        if z:
            if st and st[-1][0] == n:
                st[-1][1] += 1
            else:
                st.append([n, 1])
        else:
            n += 1
    x0 = R[0]["x"]

    def spr(r):
        a = cx.an.get(cid, r["act"])
        k = r["el"] - 1
        return a["frames"][k]["sprite"] if a and 0 <= k < len(a["frames"]) else None

    box = lambda r, f: [[list(b) for b in r["boxes"] if f(kind(b[0]))]]
    pj = {}
    n = 0
    for r, z in zip(e.rows[s:], stop + [False] * (len(e.rows) - end)):
        for o in r["objs"]:
            if atk(o["boxes"]) or 0x3B000 <= o["pc"] < 0x90000:
                pj.setdefault((o["addr"], o["char"]), []).append(
                    [n, o["act"], o["el"], o["x"] - x0, o["y"],
                     [list(b) for b in atk(o["boxes"])]])
        n += not z
    A = e.rows[max(0, s - 1):end]
    hits, k = [], 0
    for i in range(1, len(A)):
        p, r = A[i - 1], A[i]
        dl = p["q"]["life"] - r["q"]["life"]
        if dl > 0:
            hits.append([k, dl, r["ef"], r["q"]["y"]])
        k += not stop[i - 1] if i - 1 < len(stop) else 0
    qb = R[0]["q"]
    at = {r["t"]: i for i, r in enumerate(e.rows)}
    snd = [[sum(not z for z in stop[:at[t] - s]), v] for t, v in getattr(e, "snd", ())
           if s <= at.get(t, -1) < end]
    return dict(
        **({"snd": snd} if SND else {}),
        n=len(live), done=end < len(e.rows), dist=e.dist, mode=e.mode,
        acts=runs_of(live, lambda r: [r["act"], r["el"], spr(r)]),
        x=[r["x"] - x0 for r in live], y=[r["y"] for r in live],
        atk=runs_of(live, lambda r: box(r, lambda k: k in ("ataque", "captura", "projétil", "contra", "refletor"))),
        hurt=runs_of(live, lambda r: box(r, lambda k: k in ("corpo", "armadura", "guarda", "autodefesa"))),
        st=runs_of(live, lambda r: [r["c"], r["d"], r["e"], r["ef"]]),
        stop=st, hits=hits,
        objs=[dict(char=c, rows=v) for (_, c), v in pj.items()],
        q=runs_of(live, lambda r: [r["q"]["x"] - x0, r["q"]["y"], r["q"]["act"]]))


# Reação ao soco forte em pé: o golpe da esquiva tem o mesmo id de acerto (2).
FORTE = dict(stop=12, vx=794, vy=0, slide=20, st=20, fall=0, gst=17)


def still(cx, cid, acts):
    """Linha do tempo de ações sem movimento, direto da animação."""
    rows = []
    for a in acts:
        for i, f in enumerate(cx.an.get(cid, a)["frames"]):
            rows += [(a, i + 1, f["sprite"], [[b["id"], *b["box"]] for b in f["boxes"]],
                      f["s7c"], f["s7d"])] * f["dur"]
    n = len(rows)
    box = lambda r, ks: [[b for b in r[3] if kind(b[0]) in ks]]
    return dict(n=n, done=True, dist=30, mode="whiff",
                acts=runs_of(rows, lambda r: [r[0], r[1], r[2]]), x=[0] * n, y=[0] * n,
                atk=runs_of(rows, lambda r: box(r, ("ataque",))),
                hurt=runs_of(rows, lambda r: box(r, ("corpo",))),
                st=runs_of(rows, lambda r: [r[4], r[5], 0, 0]), stop=[], hits=[], objs=[],
                q=[[0, 40, 0, 0]])


def systems(cx, cid, exps, out):
    """Rolamentos e modo MAX medidos; esquiva do Extra tirada das animações
    (rotinas 0x1580E a 0x158A6)."""
    def put(sl, nome, **k):
        out.append(dict(golpe=sl, nome=nome, cat="sistema", versoes=[], btn=None, nivel=None,
                        ex=0, cont=None, quadros=None, acertos=None, defesa=None,
                        na_defesa=None, proj=None, **k))

    for sl, nome, lo, hi in (("rolamento_frente", "rolamento frente", 0x15100, 0x15800),
                             ("rolamento_tras", "rolamento trás", 0x15100, 0x15800),
                             ("modo_max", "modo MAX", 0x15800, 0x15960)):
        for e in exps:
            if e.name == "n." + nome and not e.ex:
                i = [k for k, r in enumerate(e.rows) if lo <= r["pc"] < hi]
                if i:
                    put(sl, nome, whiff=track(cx, cid, e, (i[0], i[0] + len(i))), hit=None)
                    break
    d = still(cx, cid, (0x3F, 0x40, 0x41))
    put("esquiva", "esquiva", whiff=d, hit=dict(d, mode="hit"))
    a0 = sum(f["dur"] for f in cx.an.get(cid, 0x3F)["frames"])
    a1 = a0 + sum(f["dur"] for f in cx.an.get(cid, 0x40)["frames"])
    w = still(cx, cid, (0x3F, 0x77))
    h = json.loads(json.dumps(w))
    t = next(r[0] for r in h["atk"] if r[1])
    h["hits"] = [[t, cx.p.b(0xAD658 + cid * 64 + 2), 0, 0]]
    h["stop"], h["mode"] = [[t, FORTE["stop"]]], "hit"
    put("esquiva", "golpe da esquiva", whiff=w, hit=h)
    out[-1].update(cont=["qualquer"], janela=[a0, a1], linha=FORTE,
                   defesa=dict(em_pe=True, agachado=True))


POSE = {"5A": 1, "5C": 1, "5D": 1, "2B": 2, "2D": 8, "9D": 4}


def contra(cx, cid, key, hooks):
    """Contra-ataque: {"pega": posturas aceitas (1 em pé, 2 agachado, 4 no ar,
    8 rasteira), "tc": tick do contato, "tr": a execução que capturou}."""
    hk = {h["entry"] for h in hooks if h["hook"] == "conectou"} | {0x1B402}
    pega, ruim, best = 0, 0, None
    for e in (e for e in cx.px if e.name == key + ".0"):
        ct = next((i for i, r in enumerate(e.rows) if r["pc"] == 0x1B2C4), None)
        if ct is None or not any(kind(b[0]) == "contra" for b in e.rows[ct - 1]["boxes"]):
            continue
        m = e.mode[1:3]
        if any(r["pc"] in hk for r in e.rows[ct:ct + 14]):
            pega |= POSE.get(m, 0)
            w = window(e, False, ())
            t = track(cx, cid, e, w) if w else None
            if t and t["hits"]:
                tc = sum(r["pc"] not in STOP for r in e.rows[w[0]:ct])
                k = (m != "5C", m != "5A", len(t["hits"]) * -1, tc)
                if best is None or k < best[0]:
                    best = (k, dict(tc=tc, modo=m, tr=t))
    return dict(best[1], pega=pega) if best else None


def one(ch):
    if SND:
        report.load = with_sounds(load)
    out, cid = [], CHARS.index(ch)
    byid = {}
    orig = report.section

    def section(cx, cid_, title, ms, basic, acts, js):
        r = orig(cx, cid_, title, ms, basic, acts, js)
        if not basic:
            wh = report.pick(ms, "whiff")
            ht = report.pick(ms, "hit")
            ar = report.pick(ms, "air")
            if not (ht and ht[1]["hits"]) and ar and ar[1]["hits"]:
                ht = ar
            t = dict(whiff=track(cx, cid_, wh[0]) if wh else None,
                     hit=track(cx, cid_, ht[0]) if ht and ht[1]["hits"] else None)
            byid[id(js)] = (js, t)
        return r

    old = report.counter

    def counter(cx, cid_, key, v, jv):
        r = old(cx, cid_, key, v, jv)
        if r:
            byid["c", id(jv)] = contra(cx, cid_, key, v["hooks"])
        return r

    report.counter = counter
    report.section = section
    report.write = lambda *a: None
    mv = report.do_move

    def do_move(cx, ch_, cid_, g, ti, exps, o, idx, shared, taken):
        r = mv(cx, ch_, cid_, g, ti, exps, o, idx, shared, taken)
        cat, _, title, sl, jm, _ = idx[-1]
        for kindv in ("variacoes", "continuacoes"):
            for v in jm[kindv]:
                hit = byid.get(id(v))
                out.append(dict(golpe=sl, nome=title, cat=cat, versoes=jm["versoes"],
                                btn=v.get("botao"), nivel=v.get("nivel"), ex=v.get("ex"),
                                cont=v.get("entrada") if kindv == "continuacoes" else None,
                                quadros=v.get("quadros"), acertos=v.get("acertos"),
                                defesa=v.get("defesa"), na_defesa=v.get("na_defesa"),
                                proj=v.get("projeteis"), **(hit[1] if hit else {})))
                c = byid.get(("c", id(v)))
                if c:
                    out[-1]["contra"] = c
        return r

    report.do_move = do_move
    basic = report.do_basic

    def do_basic(cx, ch_, cid_, exps, o, idx):
        systems(cx, cid_, exps, out)
        return basic(cx, ch_, cid_, exps, o, idx)

    report.do_basic = do_basic
    args = [f"{RE}/prog.bin", f"{RE}/moves", os.environ.get("KW", f"{WORK}/web/kw.html"),
            f"{RE}/funcs.json", f"{RE}/c.json", f"{RE}/pr", f"{WORK}/tl_out"]
    report.one((args, ch))
    return ch, out


def main():
    res = {}
    with ProcessPoolExecutor(8) as ex:
        for ch, o in ex.map(one, sys.argv[2:] or CHARS):
            res[ch] = o
            print(ch, len(o), sum(1 for x in o if x.get("whiff")), sum(1 for x in o if x.get("hit")),
                  flush=True)
    json.dump(res, open(sys.argv[1], "w"), separators=(",", ":"))


if __name__ == "__main__":
    main()
