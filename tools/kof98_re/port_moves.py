"""Condensa as medições do arcade numa tabela por sid do port.

  port_moves.py <dump dir> <tl.json> <map.json> <prog.bin> [char ...]
      -> tools/arcade_moves.json

Cada entrada descreve um golpe inteiro em ticks (1/60 s), nas unidades do
arcade (px, dano 0-103), já virado para a direita:

  n      ticks do ramo principal; "tot" inclui o ramo de contato/pouso
  spr    [[tick, grupo, número, dx, dy, espelhado]...]   (vazio = desenhos
         do port esticados sobre os tempos do arcade)
  box    [[tick, [caixas de ataque], [caixas do corpo]]...]
  vx/vy  [[tick, vx]...] / [[tick, vy, gravidade]...] em 1/256 px; vy + = desce
  land   ticks em que o corpo volta ao chão
  hit    [[tick, linha]...]  linha = dano, atordoamento, empurrão, voo...
  parts  [[início, fim]...]: a principal e os ramos de pouso e de contato
  arms   [[parte, tick, "c" contato | "l" pouso, parte de destino]...]
  escuta [[início, fim, [[comando, espera, só com contato, parte]...]]...]
  tiros  ticks em que as continuações soltam o objeto
  liga   cmd = [movimento, botão, no ar] do arcade; model = sid copiado (golpe
         novo); custo em barra
  cai    {parte: vy} partes que terminam no ar; g = gravidade da queda
  objeto tick do 1º objeto; parado = as caixas dele já estão em box
  proj   soltura, velocidade e dano do objeto quando o corpo não ataca
"""
import glob
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE]
from anim import Anims, kind                                        # noqa: E402
from dis68k import Prog                                             # noqa: E402
from dispatch import CHARS                                          # noqa: E402
import move_map                                                     # noqa: E402
import port_only                                                    # noqa: E402
import move_pairs                                                   # noqa: E402
from sprite_map import KIN                                          # noqa: E402

TOP = 235                     # altura máxima no port (fora da tela)
FALL = 132                    # gravidade de quem termina o golpe no ar
GRAV = 0.5                    # gravidade do corpo lançado (APC_CDG)


def gains(c, g):
    """Barra ao soltar o golpe e por acerto ($8000 = 1 estoque = 1000)."""
    d = os.path.join(ROOT, "decomp", "kof98", c)
    for k in ("especiais", "dm", "comando"):
        p = os.path.join(d, k, g["golpe"], "golpe.c")
        if os.path.exists(p):
            s = open(p).read()
            v = [re.findall(rf"o->ganho_{x} = (\w+);", s) for x in ("erro", "acerto")]
            return [round(int(x[-1], 0) * 1000 / 0x8000) if x else 0 for x in v]
    return None


def own(gs):
    """Lista de golpes da versão Orochi/Omega: o que a ROM medeu com a tecla
    dela (ex) toma o lugar do golpe comum."""
    out = []
    for g in gs:
        if g["ex"]:
            g = dict(g, ex=0, versoes=[dict(v, ex=0) for v in g.get("versoes") or ()
                                       if v["ex"]] or g.get("versoes"))
        elif g["cat"] in ("especiais", "dm", "comando") or any(
                x["ex"] and (x["golpe"], x["btn"], x["cont"]) ==
                (g["golpe"], g["btn"], g["cont"]) for x in gs):
            continue
        out.append(g)
    return out


def fill_sounds(gs):
    """Execução em que a sonda não gravou som: usa a outra do mesmo golpe
    (até o contato) ou a do outro botão, ajustada ao 1º acerto."""
    tr = lambda g, t: g.get(t) if isinstance(g.get(t), dict) and "hits" in g[t] else None
    same = lambda g: (g["golpe"], g["nivel"], g["cont"], g["ex"])
    first = lambda r: r["hits"][0][0] if r["hits"] else None
    for g in gs:
        for t, o in (("whiff", "hit"), ("hit", "whiff")):
            r, q = tr(g, t), tr(g, o)
            if not r or r.get("snd"):
                continue
            if q and q.get("snd"):
                at = first(q)
                r["snd"] = [s for s in q["snd"] if at is None or s[0] < at]
    for g in gs:
        for t in ("whiff", "hit"):
            r = tr(g, t)
            if not r or r.get("snd"):
                continue
            q = next((tr(v, t) for v in gs if v is not g and same(v) == same(g)
                      and tr(v, t) and tr(v, t).get("snd")), None)
            if q:
                a, b = (first(q), first(r)) if first(q) and first(r) else (q["n"], r["n"])
                r["snd"] = [[round(u * b / a) if u <= a else
                             round(b + (u - a) * (r["n"] - b) / max(1, q["n"] - a)), k]
                            for u, k in q["snd"]]


def runs(a):
    out = []
    for t, v in enumerate(a):
        if not out or out[-1][1] != v:
            out.append([t, v])
    return out


def expand(rows, n):
    """[[tick, *v]...] -> lista por tick."""
    out, k = [], 0
    for t in range(n):
        while k + 1 < len(rows) and rows[k + 1][0] <= t:
            k += 1
        out.append(rows[k][1:] if rows and rows[k][0] <= t else None)
    return out


def rect(b):
    _i, x, y, w, h = b
    return [-x - w, y - h, -x + w, y + h]


class Trail:
    """Execução por tick; `hit` repõe o tick que cada contato consome."""

    def __init__(self, t, an, cid, contact):
        n = t["n"]
        self.pego = t.get("pego")               # onde a sonda pegou o rival longe
        self.act = expand(t["acts"], n)
        self.x, self.y = list(t["x"]), list(t["y"])
        st = expand(t["st"], n)
        self.st = st
        atk = expand(t["atk"], n)
        hurt = expand(t["hurt"], n)
        self.atk = [[rect(b) for b in (a[0] if a else ())
                     if kind(b[0]) in ("ataque", "captura")] for a in atk]
        self.rev = [[b for b in (a[0] if a else ()) if kind(b[0]) == "contra"]
                    for a in atk]           # postura que captura o golpe alheio
        self.grab = any(b[0] == 55 for a in atk for b in (a[0] if a else ()))
        self.hurt = [[rect(b) for b in (a[0] if a else ()) if kind(b[0]) == "corpo"]
                     for a in hurt]
        self.objs = [[] for _ in range(n)]
        self.still = None                       # tick do 1º pilar ou onda parada
        for o in split(t["objs"]):
            hot = [r for r in o["rows"] if r[0] < n and r[5]]
            if not hot:
                continue
            v = (hot[-1][3] - hot[0][3]) / max(1, hot[-1][0] - hot[0][0])
            if abs(v) < 1:
                self.still = min(hot[0][0], n if self.still is None else self.still)
                for r in hot:
                    dx, dy = round(r[3] - self.x[r[0]]), round(r[4] - self.y[r[0]])
                    self.atk[r[0]] += [[a + dx, b - dy, c + dx, d - dy]
                                       for a, b, c, d in map(rect, r[5])]
                continue
            for r in o["rows"]:
                if r[0] < n and r[5]:
                    self.objs[r[0]].append((o["char"], r[3] - self.x[r[0]],
                                            r[4] - self.y[r[0]], r[5]))
        self.stop = [list(s) for s in t["stop"]]
        self.hits = [list(h) for h in t["hits"]]
        self.q = expand(t["q"], n)
        if contact:
            # caixas do contato: o jogo já as apagou no tick lido
            for k, h in enumerate(self.hits):
                c = min(h[0], n - 1)
                a = an.get(cid, self.act[c][0])
                e = self.act[c][1] - 1
                bx = [rect([b["id"]] + b["box"]) for b in a["frames"][e]["boxes"]
                      if b["kind"] in ("ataque", "captura")] \
                    if a and 0 <= e < len(a["frames"]) else []
                h.append(bx)
            for k in range(len(self.hits) - 1, -1, -1):
                h = self.hits[k]
                c = min(h[0], len(self.x) - 1)
                p = max(0, c - 1)
                for a in (self.act, self.st, self.hurt, self.q, self.objs):
                    a.insert(c, a[c])
                self.atk.insert(c, h[4] or self.atk[c])
                self.x.insert(c, (self.x[p] + self.x[c]) / 2)
                self.y.insert(c, (self.y[p] + self.y[c]) / 2 if self.y[p] and self.y[c]
                              else self.y[c])
            for k, h in enumerate(self.hits):
                h[0] += k
        self.n = len(self.x)
        # sons do arcade: [tick, código], com os mesmos ticks repostos
        snd = [[r[0] + (sum(h[0] - k < r[0] for k, h in enumerate(self.hits))
                        if contact else 0), r[1]] for r in t.get("snd", ())]
        hot = [h[0] for h in self.hits]
        self.snd = []
        for u, k in snd:
            near = any(-1 <= u - v <= 3 for v in hot)
            if k in SND_OFF or near and k in SND_HIT:
                continue
            k = 0 if k in SND_SWING else 15 if k == 0x1A35 else k
            if k in SND_HIT or [u, k] in self.snd:
                continue
            self.snd.append([u, k])


# O motor já toca impacto, defesa, quedas e pousos; os balanços comuns viram o
# SFX 0 do port (15 = corpo no chão).  Os outros códigos são clipes próprios.
SND_OFF = {0x14, 0x1A07, 0x1A18, 0x1A19, 0x1A34, 0x1BEF, 0x1CC5, 0x1CC6}
SND_HIT = {0x1A11, 0x1A12, 0x1A13, 0x1A14, 0x1A15, 0x1A2A, 0x1A2B, 0x1A2E, 0x1A31,
           0x1A35, 0x1A37, 0x1A3B, 0x1A3D, 0x1A42, 0x1A47}
SND_SWING = {0x1A1A, 0x1A1B, 0x1A1E, 0x1A1F, 0x1A20, 0x1A21}


def sounds(parts, base, grab):
    """[[parte, tick na parte, código]...]; tick negativo = começou antes na
    mesma execução e ainda pode estar soando quando a parte entra."""
    out = []
    for i, (tr, a, b) in enumerate(parts):
        out += [[i, u - a, k] for u, k in tr.snd
                if a - (120 if k > 15 and i else 0) <= u < b]
    return out


def split(objs):
    """Um objeto reaproveitado noutro lugar (os pilares do Terry) são dois."""
    out = []
    for o in objs:
        rows = []
        for r in o["rows"]:
            if rows and abs(r[3] - rows[-1][3]) > 24 * max(1, r[0] - rows[-1][0]):
                out.append(dict(o, rows=rows))
                rows = []
            rows.append(r)
        out.append(dict(o, rows=rows))
    return out


def reach(out, h):
    """Acertos medidos num tick em que nada ataca (golpe sem objeto solto):
    ganham a caixa que os deu, ou uma mínima, que só alcança o rival quando o
    golpe já acertou antes (RUN_REACH em hit_box_far.asm)."""
    if out["src"].startswith("100_katso_tenjin"):   # a sombra bate de novo
        t = out["hit"][-1][0]
        k = max(i for i, b in enumerate(out["box"]) if b[0] <= t)
        hurt = out["box"][k][2]
        out["box"] = sorted([b for b in out["box"] if not t <= b[0] < t + 3] +
                            [[t, [[0, -110, 60, -20]], hurt], [t + 3, [], hurt]])
        return
    if out.get("grab") or out.get("proj") or "jirai_shin" in out["src"]:
        return
    at = lambda t: next((b[1] for b in reversed(out["box"]) if b[0] <= t), [])
    first = min((t for t, r in out["hit"] if r["dano"]), default=0)
    for t, r in out["hit"]:
        if not r["dano"] or any(at(u) for u in (t - 1, t, t + 1)):
            continue
        a = []
        if h and t < out["n"] and out["parts"][0][0] == 0:
            near = [u for u in range(max(0, t - 2), min(h.n, t + 4)) if h.atk[u]]
            if near:
                a = h.atk[min(near, key=lambda u: abs(u - t))]
        if h and not a and "obj" in r:      # o alcance é o do objeto
            k = next(i for i, x in enumerate(out["hit"]) if x[1] is r)
            th = h.hits[k][0] if len(h.hits) == len(out["hit"]) else t
            near = [u for u in range(max(0, th - 8), min(h.n, th + 4)) if h.objs[u]]
            if near:
                u = min(near, key=lambda u: abs(u - th))
                lim = lambda v: max(-127, min(127, round(v)))
                a = [[lim(p + dx), lim(q - dy), lim(x + dx), lim(y - dy)]
                     for _c, dx, dy, bx in h.objs[u] for p, q, x, y in map(rect, bx)][:2]
                a = [b for b in a if b[0] < b[2] and b[1] < b[3]]
        if not a:
            a = [[16, -80, 24, -24]] if t > first else [[0, -96, 48, 0]]
        end = min([u for u, q in out["hit"] if u > t] + [t + 3, out["tot"]])
        rows = []
        for u in sorted({b[0] for b in out["box"]} | {t, end}):
            hurt = next((b[2] for b in reversed(out["box"]) if b[0] <= u), [])
            rows.append([u, a if t <= u < end else at(u), hurt])
        out["box"] = rows
        if "obj" in r:                      # só vale se o port não solta o objeto
            r["obj"] = [t, end]


def seg_x(xs, tol=1.0):
    """[[tick, vx]...]: velocidade constante por trechos, sem deriva."""
    out, n = [], len(xs)
    p, t = xs[0], 1                             # posição simulada antes de t
    cur = 0
    while t < n:
        best = None
        lo, hi = -1e9, 1e9
        e = t
        while e < n:
            k = e - t + 1
            lo2, hi2 = max(lo, (xs[e] - tol - p) / k), min(hi, (xs[e] + tol - p) / k)
            if lo2 > hi2:
                break
            lo, hi, best = lo2, hi2, e
            e += 1
        k = best - t + 1
        v = (xs[best] - p) / k
        v = min(hi, max(lo, v))
        if lo <= 0 <= hi:
            v = 0
        q = int(round(v * 256))
        if q != cur:
            out.append([t, q])
            cur = q
        p += q / 256 * k
        t = best + 1
    if cur:
        out.append([n, 0])
    return out


def seg_y(ys, tol=1.0):
    """[[tick, vy, g]...] (vy + = desce) e os ticks de pouso."""
    out, land, n = [], [], len(ys)
    p, t = ys[0], 1
    while t < n:
        if ys[t] <= 0 and p <= 0:
            p = 0
            t += 1
            continue
        if ys[t] <= 0:
            land.append(t)
            p = 0
            t += 1
            continue
        e = t
        while e < n and ys[e] > 0:
            e += 1
        end = e                                 # trecho no ar [t, end)
        while t < end:
            best = None
            for e in range(t, end):
                f = fit(ys[t:e + 1], p, tol)
                if f is None:
                    # um tick ruim não encerra a busca: olha mais dois
                    if best is not None and e - best[0] > 2:
                        break
                    if best is None and e - t > 1:
                        break
                    continue
                best = (e, *f)
            e, v, g = best
            out.append([t, v, g])
            vv = v
            for _ in range(t, e + 1):
                p -= vv / 256
                vv += g
            t = e + 1
    return out, land


def fit(seg, p, tol):
    """vy, g em 1/256 px para sair de p e passar por seg; None se não dá."""
    k = len(seg)
    if k == 1:
        return int(round((p - seg[0]) * 256)), 0
    # y_i = p - v*i - g*i(i-1)/2, i = 1..k
    a11 = a12 = a22 = b1 = b2 = 0.0
    for i, y in enumerate(seg, 1):
        c, d = i, i * (i - 1) / 2
        r = p - y
        a11 += c * c
        a12 += c * d
        a22 += d * d
        b1 += c * r
        b2 += d * r
    det = a11 * a22 - a12 * a12
    if abs(det) < 1e-9:
        return None
    v = (b1 * a22 - b2 * a12) / det
    g = (a11 * b2 - a12 * b1) / det
    v, g = int(round(v * 256)), int(round(g * 256))
    if not -4000 < g < 4000:
        return None
    y, vv = p, v
    for s in seg:
        y -= vv / 256
        vv += g
        if abs(y - s) > tol or y <= 0:
            return None
    return v, g


def reaction(tr, k, last, adv, down):
    """Linha de reação do acerto k medida no corpo do rival."""
    h = tr.hits[k]
    t0 = h[0]
    t1 = tr.hits[k + 1][0] if k + 1 < len(tr.hits) else tr.n
    q = [r for r in tr.q[max(0, t0 - 1):t1 + 1] if r]
    out = {"dano": h[1]}
    out["stop"] = next((s[1] for s in tr.stop if s[0] + k == t0), 0)
    if len(q) < 2:
        return dict(out, vx=0, vy=0, slide=0, st=20)
    if last and down and q[0][1] > 2 and q[1][1] <= 0:  # jogado no chão: quica dali
        up = next((j for j in range(1, len(q)) if q[j][1] > 0), 0)
        q = q[up - 1:] if up > 1 else q
    x = [r[0] for r in q]
    y = [r[1] for r in q]
    top = max(y)
    if top > y[0] + 2:                          # subiu: voo balístico
        i = y.index(top)
        if last or y[-1] <= y[0] + 2:
            v = math.sqrt(2 * GRAV * (top - y[0])) + GRAV / 2
        else:                                   # o próximo acerto o alcança subindo
            j = len(y) - 1
            v = (y[-1] - y[0] + GRAV * j * (j - 1) / 2) / j
        air = max(1, next((j for j in range(i, len(y)) if y[j] <= y[0]), len(y) - 1))
        out.update(vy=-round(v * 256), vx=round((x[air] - x[0]) / air * 256), slide=0)
    elif y[0] > 2:
        out.update(vy=0, vx=round((x[-1] - x[0]) / (len(x) - 1) * 256), slide=0)
    else:
        d = x[-1] - x[0]
        m = max([j for j in range(1, len(x)) if x[j] != x[j - 1]] or [1])
        out.update(vy=0, vx=round(d / m * 256), slide=m)
    out["st"] = t1 - t0 + 10 if not last else max(8, tr.n - t0 + (adv or 0))
    out["fall"] = int(bool(last and down))
    return out


def windows(a, lo, hi):
    """Trechos [início, fim] com caixa de ataque em [lo, hi)."""
    out = []
    for t in range(lo, hi):
        if a[t]:
            if out and out[-1][1] == t - 1:
                out[-1][1] = t
            else:
                out.append([t, t])
    return out


def differ(a, b):
    """1º tick em que as ações das duas execuções não são as mesmas."""
    for t, (p, q) in enumerate(zip(a.act, b.act)):
        if p[0] != q[0]:
            return t
    return min(a.n, b.n)


def boxless(h, k):
    """O acerto k não vem de caixa nem de objeto: é dano de roteiro num rival
    preso (agarrões, corridas que seguram)."""
    t = h.hits[k][0]
    solid = any(o[3] for r in h.objs for o in r)    # o resto é só desenho
    return not h.hits[k][4] and h.still is None and not solid and \
        not any(h.atk[max(0, t - 3):t + 4])


def catch(w, h, aw, ah):
    """(tick de h em que o rival é pego, janela em ticks do ramo principal)."""
    k0 = next((k for k in range(len(h.hits)) if h.hits[k][0] >= ah), None)
    lim = h.hits[k0][0] if k0 is not None else h.n
    t = None
    if w:
        t = next((i for i in range(min(w.n - aw, h.n - ah))
                  if w.act[aw + i][0] != h.act[ah + i][0]), None)
    if t is None or ah + t > lim:
        t = next((s[0] - ah for s in h.stop if ah <= s[0] < lim), None)
    if t is None:
        return None, None
    if w and w.pego and w.pego - aw > t:    # pega durante a corrida inteira
        return ah + t, (max(1, t - 1), w.pego - aw)
    if w and 2 <= t < w.n - aw - 1:         # idem, medida só de perto
        k = t
        while k + 1 < w.n - aw and w.act[aw + k + 1][0] == w.act[aw + t][0]:
            k += 1
        if w.x[aw + k] - w.x[aw + t - 1] > 16:
            return ah + t, (t - 1, k)
    if t < 2 or not w:
        return ah + t, (0, 2) if t < 2 else (t, t)
    a = min(t, w.n - aw - 1)                # a corrida toda pode pegar
    lo = hi = a
    while lo > 1 and w.act[aw + lo - 1][0] == w.act[aw + a][0] and a - lo < 60:
        lo -= 1
    if lo == a:                             # pegou no fim da ação anterior
        a -= 1
        while lo > 1 and w.act[aw + lo - 1][0] == w.act[aw + a][0] and a - lo < 60:
            lo -= 1
    else:
        while hi + 1 < w.n - aw and w.act[aw + hi + 1][0] == w.act[aw + a][0]:
            hi += 1
    return ah + t, (max(lo, t - 24), max(hi, t))


REACH = [0, -90, 36, 0]                     # alcance de quem agarra


def counter(mv, g, w, tr, tc):
    """Contra-ataque: a parte que vem depois da captura (tick tc de tr) e
    [[início, fim, posturas aceitas]...] das caixas que capturam.  A captura
    congela os dois por 12 ticks (arc_script.asm)."""
    a = next(t for t in range(tc + 1, tr.n) if tr.act[t][0] != tr.act[tc][0])
    q = [r for r in tr.q if r][-1]
    down = (g.get("acertos") or {}).get("derruba") or q[1] > 0 or 303 <= q[2] <= 332
    nd = mv.branch(dict(g, acertos=dict(derruba=bool(down)), na_defesa=None),
                   None, tr, 0, a)
    out = []
    for t, b in runs([sorted(b[0] for b in r) for r in w.rev]):
        if out and out[-1][1] is None:
            out[-1][1] = t - 1
        if b:                               # 56: especiais e quem está no ar
            out.append([t, None, g["contra"]["pega"] | 16 * (56 in b)])
    for t, r in enumerate(w.rev):
        mv.hurt[t] = mv.hurt[t] + [rect(b) for b in r]
    if out[-1][1] is None:
        out[-1][1] = w.n - 1
    return out, nd["main"]


# Ações do rival preso (iguais para todos os lutadores) -> animação do port:
# 31 atingido alto, 34 atingido baixo, 40 caindo de costas, 41 deitado.
LOW = {262, 263, 276, 285, 286, 305, 379, 407, 424, 425, 426, 427, 442}
FLAT = {312, 316, 321, 326, 328, 329, 330, 331, 371, 397, 398, 399, 412, 413, 441, 453}
FALLING = {283, 284, 287, 289, 290, 293, 298, 299, 309, 313, 377, 387, 433, 434, 435,
           436, 449, 450, 451, 458}
HEAD_DOWN = {301, 310, 311, 314, 315, 317, 318, 376, 383, 384, 392, 393, 408, 409, 410,
             411, 420, 428, 429, 430, 438, 439, 440, 448, 455}
HIGH = {258, 280, 370, 373, 385, 404, 405, 416, 417, 418, 419, 432}


def pose(act, y):
    """Animação do rival preso, 0 = a do golpe que levou."""
    if act in FLAT or act in FALLING and y < 4:
        return 41
    if act in FALLING or act in HEAD_DOWN:
        return 40
    return 34 if act in LOW else 31 if act in HIGH else 0


class Move:
    """Partes de um golpe e das suas continuações, lado a lado."""

    def __init__(self, air0):
        self.air0 = air0
        self.parts, self.base, self.arms = [], [], []
        self.act, self.atk, self.hurt = [], [], []
        self.vx, self.vy, self.land, self.hits, self.listen = [], [], [], [], []
        self.hold = []                      # [tick, dx, dy] ou [tick] = solta

    def add(self, tr, a, b):
        """Quem está no ar com altura livre tem o pouso numa parte à parte."""
        i = len(self.parts)
        L = next((t for t in range(max(1, a), b) if tr.y[t] <= 0), None) \
            if self.air0 else None
        self.part(tr, a, L or b)
        if L:
            self.arms.append([i, 0, "l", len(self.parts)])
            self.part(tr, L, b)
        return i

    def part(self, tr, a, b):
        air0, o = self.air0, len(self.act)
        self.parts.append((tr, a, b))
        self.base.append(o)
        self.act += tr.act[a:b]
        self.atk += [list(r) for r in tr.atk[a:b]]
        self.hurt += tr.hurt[a:b]
        x = tr.x[max(0, a - 1):b] if a else tr.x[:b]
        y = tr.y[max(0, a - 1):b] if a else tr.y[:b]
        s = o - 1 if a else o
        floor = air0 and tr.y[a] <= 0       # já pousou: alturas exatas
        if floor:
            y[0] = 0
        elif air0:
            # altura de partida livre: só o movimento interessa
            y = [v + 400 if v > 0 or not a else 0 for v in y]
        vx = [[t + s, v] for t, v in seg_x(x)]
        vv, ll = seg_y(y)
        if air0 and not floor and vv and vv[-1][1] > 0 > vv[-1][2]:
            # o chão pode vir depois do medido: sem frear até voltar a subir
            t, v, gr = vv[-1]
            vv[-1] = [t, max(256, round(v + gr * (len(y) - t - 1) / 2)), 0]
        self.vx += vx
        self.vy += [[t + s, v, gr] for t, v, gr in vv]
        if not air0 or floor:
            self.land += [t + s for t in ll]
        if a and not any(t == o for t, _ in vx):
            self.vx.append([o, 0])
        if floor:
            self.land.append(o)
            self.land.sort()

    def held(self, h, t0, t1, b0, a0):
        """Rival preso de t0 a t1 (ticks de h) na posição medida."""
        last = None
        for t in range(max(t0, a0), min(t1, h.n - 1) + 1):
            q = h.q[t]
            if not q:
                continue
            p = [max(-127, min(127, round(q[0] - h.x[t]))), max(0, min(TOP, round(q[1]))),
                 pose(q[2] if len(q) > 2 else 0, q[1])]
            if last is None or t == t1 or (
                    (max(abs(p[0] - last[1]), abs(p[1] - last[2])) > 2 or p[2] != last[3])
                    and t - last[0] >= 2) and p != last[1:]:
                self.hold.append([b0 + t - a0, *p])
                last = [t, *p]
        return last

    def branch(self, g, w, h, aw=0, ah=0):
        """Ramo principal da execução (solta, se houver) a partir de aw/ah, o
        do contato quando ele muda as ações, e os acertos."""
        m, a0 = (w, aw) if w else (h, ah)
        nd = dict(w=w, h=h, aw=aw, ah=ah, g=g, ic=None, hc=None)
        br = None
        if w and h and h.hits:
            sw = [r[1] for r in runs([a[0] for a in w.act[aw:]])]
            rh = runs([a[0] for a in h.act[ah:]])
            sh = [r[1] for r in rh]
            if sw != sh:
                i = 0
                while i < min(len(sw), len(sh)) and sw[i] == sh[i]:
                    i += 1
                t = ah + rh[i][0] if i < len(rh) else h.n
                own = [j for j, x in enumerate(h.hits) if x[0] >= ah]
                br = max([j for j in own if h.hits[j][0] < t] or own[:1] or [-1])
                br = br if br >= 0 else None
            elif len(h.hits) > 1 and h.hits[0][0] >= ah:
                # as mesmas ações por outro caminho: quem acerta para no rival
                far = [abs(w.x[aw + i] - h.x[ah + i]) for i in range(min(w.n - aw, h.n - ah))]
                t = next((i for i, v in enumerate(far) if v > 4), None)
                own = [j for j, x in enumerate(h.hits[:-1]) if t is not None and x[0] < ah + t]
                if own and max(far[:h.hits[-1][0] - ah + 1]) > 20:
                    br = own[-1]
        # rival preso: o dano vem do roteiro, sem caixa
        mine = [k for k, x in enumerate(h.hits) if x[0] >= ah] if h else []
        qd = g.get("quadros") or {}         # só caixa de captura: o dano é do roteiro
        solo = bool(w and any(w.atk[aw:])) and not (
            qd.get("captura") and qd.get("captura") == qd.get("ativo"))
        sc = [k for k in mine if boxless(h, k) and
              not (solo and (br is None or k <= br))]
        if g["golpe"] in ("yondan_drill", "kin_1211_shiki_ya_otome") or g["cat"] == "arremessos":
            # agarrado desde o começo
            sc = mine
        if len(sc) < 2 and len(mine) > 3:
            sc = []                         # só uma caixa que o jogo já apagou
        win0, br0 = None, br
        if sc and sc[0] == mine[0] and (w or not ah):
            tc, win0 = (1, (1, 2)) if g["cat"] == "arremessos" else catch(w, h, aw, ah)
            if win0:
                br = -1
        t0 = tc if win0 else h.hits[br][0] if sc and br is not None else ah
        if sc and (h.hits[sc[-1]][0] - t0 < 15 and g["cat"] != "arremessos" or not (win0 or br is not None or ah)):
            sc, win0 = [], None
            br = br0
        i0 = nd["main"] = self.add(m, a0, m.n)
        end = len(self.act)                 # com a parte do pouso, se houver
        if win0:
            nd["hc"] = max(1, tc)
            nd["ic"] = self.add(h, nd["hc"], h.n)
        elif br is not None and h.hits[br][0] + 1 < h.n:
            nd["hc"] = h.hits[br][0] + 1
            nd["ic"] = self.add(h, nd["hc"], h.n)
        if not (h and h.hits):
            return nd
        nh, b0 = len(h.hits), self.base[i0]
        acc = g.get("acertos") or {}
        down = acc.get("derruba")
        if acc.get("modo") == "air" and g["golpe"] != "raijin_ken_no_ar":
            # medido com o rival no ar: caiu se terminou deitado
            down = any(r and 303 <= r[2] <= 332 for r in h.q[h.hits[-1][0]:])
        lines = [reaction(h, k, k == nh - 1, acc.get("vantagem"), down)
                 for k in range(nh)]
        for k, ln in enumerate(lines):      # quem bateu foi o objeto solto
            t = h.hits[k][0]
            if h.still is None and not h.hits[k][4] and any(h.objs[max(0, t - 4):t + 2]) \
                    and not any(h.atk[max(0, t - 2):t + 3]):
                ln["obj"] = [0, 0]
        if g.get("linha"):
            lines = [dict(g["linha"], dano=ln["dano"]) for ln in lines]
        # danos acumulados: 103 no arcade = 200 no port
        s = p = 0
        for ln in lines:
            s += ln["dano"]
            ln["dano"] = max(1, round(s * 200 / 103) - p)
            p += ln["dano"]
        if sc:
            last = h.hits[sc[-1]][0]
            if nd["ic"] is not None and h.hits[sc[0]][0] >= nd["hc"]:
                o0, a1 = self.base[nd["ic"]], nd["hc"]
            else:
                o0, a1 = b0, a0 if m is h else ah
            t0 = a1 if win0 or br is not None else \
                max([a1] + [h.hits[k][0] + 1 for k in mine if k < sc[0]])
            up = [r for r in h.q[t0:t0 + 12] if r and r[1] > 8]
            if up:                          # sai do chão já nos primeiros ticks
                for ln in lines[:sc[0]]:
                    ln["ar"] = 1
            if self.held(h, t0, last, o0, a1):
                self.hold.append([o0 + last - a1])
            for k in mine:                  # caixa em volta do rival preso
                t = h.hits[k][0]
                q = h.q[t]
                if k in sc and q and 0 <= o0 + t - a1 < len(self.atk):
                    dx, dy = round(q[0] - h.x[t]), round(q[1] - h.y[t])
                    h.hits[k][4] = [[max(-127, dx - 40), max(-127, -dy - 100),
                                     min(127, dx + 40), min(127, -dy + 8)]]
                    self.atk[o0 + t - a1] = h.hits[k][4]
        if win0:
            for t in range(win0[0], min(win0[1], end - b0 - 1) + 1):
                self.atk[b0 + t] = [REACH]
            self.hits.append([b0 + win0[0], dict(dano=0, stop=1, vx=0, vy=0, slide=0,
                                                 st=60, fall=0, agarra=1,
                                                 ar=int(bool(up)))])
            self.arms.append([i0, b0 + win0[0], "g", nd["ic"]])
        win = [[a - b0, b - b0] for a, b in windows(self.atk, b0, end)]
        seen, hits, first = set(), [], True
        for k in range(nh):
            t = h.hits[k][0]
            if t < ah:
                continue                    # acerto da parte de onde veio
            if br is not None and k > br:
                if nd["ic"] is None:
                    continue
                t2 = self.base[nd["ic"]] + t - nd["hc"]
                if 0 <= t2 < len(self.act):
                    self.hits.append([t2, lines[k]])
                    if not self.atk[t2]:
                        self.atk[t2] = h.hits[k][4] if len(h.hits[k]) > 4 else []
                continue
            t -= ah
            wi = next((i for i, (a, b) in enumerate(win) if a <= t <= b), None)
            if wi is None:
                wi = next((i for i, (a, b) in enumerate(win) if a >= t), len(win) - 1)
                t = win[wi][0] if win else t
            if first:                       # o 1º acerto vale desde a 1ª caixa
                raw = h.hits[k][0] - ah
                bx = [[a, b, min(c, a + 24), d] for a, b, c, d in
                      h.hits[k][4] or win and self.atk[b0 + win[0][0]] or ()]
                if g["golpe"] == "rai_oh_ken" and win and br is not None \
                        and raw < win[0][0] - 6 and bx:
                    t = raw
                    # perto do rival o golpe muda antes (Rai Oh Ken da Yuri)
                    for u in (t, t + 1):
                        self.atk[b0 + u] = bx
                    win.insert(0, [t, t + 1])
                    wi = 0
                t = win[0][0] if win else t
            elif win and wi not in seen and win[wi][0] > h.hits[k - 1][0] - ah:
                t = win[wi][0]
            first = False
            seen.add(wi)
            if hits and t <= hits[-1][0]:   # um acerto por tick
                t = max(hits[-1][0] + 1, h.hits[k][0] - ah)
            if t != h.hits[k][0] - ah:      # quando bateu mesmo (compare_port.py)
                lines[k]["real"] = b0 + h.hits[k][0] - ah
            hits.append([t, lines[k]])
        gd = g.get("na_defesa") or {}
        if gd.get("hits") and hits:
            hits[-1][1]["gst"] = max(5, m.n - a0 - hits[0][0] + (gd.get("vantagem") or 0))
        if nd["ic"] is not None and hits:
            t = next((x[0] for x in hits if x[1] is lines[br]), 0)
            self.arms.append([i0, b0 + t, "g" if sc else "c", nd["ic"]])
        self.hits += [[b0 + t, ln] for t, ln in hits if b0 + t < end]
        return nd

    def follow(self, up, g, w, h):
        """Continuação g do nó up: a parte nova e quando ela é ouvida."""
        cmd = g["cont"][-1]
        hold = cmd.startswith("segurar ")
        tw = differ(up["w"], w) if w and up["w"] else None
        uh = up["h"] or up["w"]             # postura que não bate em ninguém
        th = differ(uh, h) if h and uh else None
        if th is not None:                  # o tick do contato é dos dois
            for p, q in zip(uh.hits, h.hits):
                if p[0] == q[0]:
                    th = max(th, p[0] + 1)
        if tw is None and w or tw is not None and (
                tw <= up["aw"] or tw >= up["w"].n - 1 and not hold):
            tw, w = None, None              # depois do fim não é continuação
        if th is None and h or th is not None and th <= up["ah"]:
            th, h = None, None
        if not (w or h) or (w and tw >= w.n) or (h and not w and th >= h.n):
            return None
        nd = self.branch(g, w, h, tw or 0, th or 0)
        dst = nd["main"]
        sites = []
        if tw is not None and w:
            sites.append((up["w"], tw, up["main"], up["aw"], 0))
        if th is not None and h and up["h"]:
            if up["ic"] is not None and th >= up["hc"]:
                sites.append((up["h"], th, up["ic"], up["hc"], 0))
            elif not w or th - up["ah"] + up["aw"] < tw - 1:
                sites.append((up["h"], th, up["main"], up["ah"], 1))
        for tr, t0, i, a, need in sites:
            _t, pa, pb = self.parts[i]
            b0, end = self.base[i], self.base[i] + pb - pa
            if g.get("janela"):
                lo, hi = g["janela"]
                t0 = lo + 1
            elif g["golpe"] == "suikan_kan_ou":     # a postura inteira escuta
                lo, hi, t0 = 0, pb, 1
            elif hold:
                lo, hi = t0 - 1, t0 + 1
            else:
                op = [t for t in range(a, tr.n) if tr.st[t] and tr.st[t][0] & 0x20]
                run = [t for t in op if t <= t0]
                if run:
                    lo = run[-1]
                    while lo - 1 in op:
                        lo -= 1
                    hi = max([t0 + 1] + [t for t in op if t >= lo])
                else:
                    ac = [t for t in range(a, min(t0, tr.n)) if tr.atk[t]]
                    lo, hi = (ac[0] if ac else a), t0 + 8
            lo, hi = max(a, lo), min(hi, pb)
            t0 = max(t0, lo + 1)
            _q, qa, qb = self.parts[dst]
            if qa == qb and i + 1 < len(self.parts):
                # continuação que começa no chão: apertada no ar, sai no pouso
                # (arc_script.asm, AM_KL), ou ainda na 1ª ação depois dele
                self.listen.append([i, b0 + lo - a, end, [cmd, 127, need, dst]])
                f0, f1 = self.base[i + 1], self.base[i + 1]
                while f1 < len(self.act) and self.act[f1][0] == self.act[f0][0]:
                    f1 += 1
                self.listen.append([i + 1, f0, f1, [cmd, 1, need, dst]])
                continue
            self.listen.append([i, b0 + lo - a, min(end, b0 + hi - a),
                                [cmd, t0 - lo, need, dst]])
        if hold:                            # soltou no meio: a versão curta
            a = nd["aw"] if w else nd["ah"]
            tr, utr = (w, up["w"]) if w else (h, up["h"])
            b = next((t for t in range(a, tr.n) if tr.act[t][0] != tr.act[a][0]), tr.n)
            if b - a > 2 and a < utr.n:
                rest = self.branch(up["g"], up["w"], up["h"],
                                   (tw or 0), (th if th is not None else tw) or 0)
                b0 = self.base[dst]
                self.listen.append([dst, b0, b0 + b - a,
                                    ["soltar " + cmd[8:], 1, 0, rest["main"]]])
        return nd

    def lists(self):
        """Escutas da mesma parte e da mesma hora viram uma lista só."""
        out = []
        for i, a, b, row in sorted(self.listen, key=lambda r: (r[0], r[1])):
            last = out[-1] if out else None
            if last and last[0] == i and a < last[2] and \
                    ("segurar" in row[0]) == ("segurar" in last[3][0][0]):
                last[3].append([row[0], row[1] + a - last[1], *row[2:]])
                last[2] = max(last[2], b)
            else:
                out.append([i, a, b, [row]])
        for k, r in enumerate(out[:-1]):    # uma escuta por vez
            if out[k + 1][0] == r[0]:
                r[2] = min(r[2], out[k + 1][1])
        return [r[1:] for r in out]


def compose(g, conts, an, cid, spr, tag, port=False, cv=None, cap=True):
    """Entrada da tabela para a variação g (None se não há medição).  port: o
    agarrão já existe no port e só a tentativa vem do arcade.  cap: o port tem
    um estado que segura o rival; sem ele, quem segura é o roteiro."""
    W, H = g.get("whiff"), g.get("hit")
    if not (W or H):
        return None
    if g["cat"] == "arremessos" and not W:  # a mão que não acha ninguém
        k = 12
        cut = lambda v: v[:k] if len(v) == H["n"] else \
            [r for r in v if not isinstance(r, list) or r[0] < k]
        W = {q: cut(v) if isinstance(v, list) else v for q, v in H.items()}
        W.update(n=k, hits=[], stop=[], q=[], mode="whiff")
        g = dict(g, whiff=W)

    if H and g["golpe"] == "m_splash_rose" and H["hits"][0][0] > 50:
        # o 1º contato (tick 39) prende o rival sem tirar vida: vale 1 ponto
        a, b = H["hits"][0], H["hits"]
        H = g["hit"] = dict(H, hits=[[39, 1, *a[2:]], [a[0], a[1] - 1, *a[2:]], *b[1:]])
    if H and g["golpe"] == "metal_massacre":        # três lâminas no mesmo tick
        a = H["hits"]
        if len({x[0] for x in a}) == 1:
            H = g["hit"] = dict(H, hits=[[a[0][0], sum(x[1] for x in a), *a[0][2:]]])

    def trails(v):
        w = Trail(v["whiff"], an, cid, False) if v.get("whiff") else None
        h = Trail(v["hit"], an, cid, True) if v.get("hit") else None
        for tr in (w, h):
            if tr:                          # o port guarda a altura em 8.8 sem sinal
                tr.y = [min(TOP, y) for y in tr.y]
                if g["golpe"] == "phoenix_fang_arrow_no_ar":    # as setas são dela
                    for t, r in enumerate(tr.objs):
                        tr.atk[t] = tr.atk[t] + [
                            [a + round(x), b - round(y), c + round(x), d - round(y)]
                            for _c, x, y, bs in r for a, b, c, d in map(rect, bs)]
                    tr.objs = [[] for _ in tr.objs]
                    # medidas a 46 px: de mais alto, seguem descendo até a
                    # próxima leva (ou até ela mergulhar)
                    hot = [t for t in range(tr.n) if tr.atk[t] and tr.y[t] > 40
                           and t < 99 + len(tr.hits)]
                    for t0, t1 in zip(hot, hot[1:] + [None]):
                        if t1 is not None and t1 - t0 < 8 or t0 < 38:
                            continue
                        p, q = tr.atk[t0 - 1], tr.atk[t0]
                        if not p:
                            continue
                        dx, dy = q[0][0] - p[0][0], q[0][1] - p[0][1]
                        for k in range(1, min(15, (t1 or t0 + 3) - t0)):
                            tr.atk[t0 + k] = [[q[0][0] + dx * k, q[0][1] + dy * k,
                                               q[0][2] + dx * k, q[0][3] + dy * k]]
                if g["golpe"] == "glider_stomp_no_ar":  # a sola pega na descida
                    for t in range(1, tr.n):
                        if 0 < tr.y[t] < tr.y[t - 1] and not tr.atk[t]:
                            tr.atk[t] = [[-4, -68, 28, 0]]
        return w, h
    w, h = trails(g)
    m = w or h
    if w and w.n > 420:
        return None
    h0 = h
    rev = g.get("contra")
    grab = port and not rev or m.grab and (cap or not (h and h.hits))
    if grab:                                # agarrão: só a tentativa vem do arcade
        h = None if w else h
        if h and port:
            h.hits = []
    air0 = m.y[0] > 24 or "_no_ar" in g["golpe"]
    if not air0:
        m.x[0] = m.y[0] = 0
    mv = Move(air0)
    nodes = {(): mv.branch(g, w, h)}
    for c in sorted(conts if not grab else (), key=lambda r: len(r["cont"])):
        up = nodes.get(tuple(c["cont"][:-1]))
        if up:
            nd = mv.follow(up, c, *trails(c))
            if nd:
                nodes[tuple(c["cont"])] = nd
    if rev:
        rev = counter(mv, g, w, Trail(rev["tr"], an, cid, True), rev["tc"])
    parts, arms, act, atk, hurt, base = \
        mv.parts, mv.arms, mv.act, mv.atk, mv.hurt, mv.base
    vx, vy, land, hits = mv.vx, mv.vy, mv.land, mv.hits
    tot = len(act)
    # ataque vindo de um objeto parado (pilares, ondas): vira caixa do corpo
    obj = None
    if not any(atk):
        rows = []
        for t, r in enumerate(m.objs):
            for o in r:
                rows.append((t, o))
        if rows:
            t0 = rows[0][0]
            same = [(t, o) for t, o in rows if o[0] == rows[0][1][0]]
            t1 = same[-1][0]
            ax = lambda t, o: o[1] + m.x[t]
            v = (ax(*same[-1]) - ax(*same[0])) / max(1, t1 - t0)
            obj = dict(tick=t0, fim=t1, vx=round(v * 256), x=round(rows[0][1][1]),
                       y=round(rows[0][1][2]),
                       box=[rect(b) for b in rows[0][1][3]],
                       rows=[[t, [[c + round(o[1]), d - round(o[2]), e + round(o[1]),
                                   f - round(o[2])] for t2, o in same if t2 == t
                                  for c, d, e, f in map(rect, o[3])]]
                             for t in sorted({t for t, _o in same})])
            for i, (tr, a, b) in enumerate(parts[1:], 1):   # e nas continuações
                for t in range(a, b):
                    bx = [[c + round(o[1]), d - round(o[2]), e + round(o[1]),
                           f - round(o[2])] for o in tr.objs[t]
                          for c, d, e, f in map(rect, o[3])]
                    if bx:
                        obj["rows"].append([base[i] + t - a, bx])
    if not hits and g["golpe"] == "ura_108_shiki_ya_sakazuki":
        # os pilares do Iori paralisam: 10 perdas de 2, uma a cada 33 ticks
        # (no port a vida cai em conta-gotas também, AmBind de arc_script.asm)
        t0 = obj["tick"] if obj else next(t for t, a in enumerate(atk) if a)
        hits = [[t0, dict(dano=3, stop=0, vy=0, vx=0, slide=0, st=250, fall=0)]]
    mp = spr
    draw, miss = [], 0
    for a in act:
        r = mp.get(str(a[2])) if a and a[2] is not None else None
        r = r if r and r[0] != "erro" and r[5] >= .6 else None
        miss += r is None
        draw.append([r[0], r[1], r[2], r[3], r[4]] if r else None)
    cover = 1 - miss / max(1, tot)
    if cover > 0:
        last = next(d for d in draw if d)
        for t in range(tot):
            draw[t] = last = draw[t] or last
    d = g.get("defesa") or {}
    out = dict(src=tag, n=parts[0][2], tot=tot, cover=round(cover, 2),
               spr=[[t, *v] for t, v in runs(draw)] if cover > 0 else [],
               box=[[t, *v] for t, v in runs(list(zip(atk, hurt)))],
               vx=vx, vy=vy, land=land, hit=sorted(hits, key=lambda r: r[0]),
               ar=int(air0), alto=int(not d.get("agachado", True)),
               baixo=int(not d.get("em_pe", True)))
    out["box"] = [[t, a, b] for t, a, b in out["box"]]
    out["parts"] = [[o, o + b - a] for o, (_t, a, b) in zip(base, parts)]
    if arms:
        out["arms"] = arms
    if mv.listen:
        out["escuta"] = mv.lists()
    som = sounds(parts, base, grab)
    if som:
        out["som"] = som
    if grab:
        out["grab"] = 1
    if port and not any(atk):
        win = catch(w, h0, 0, 0)[1] if h0 else None
        out["pega"] = list(win) if win else []
    if h0 and h0.hits:                      # dano do agarrão inteiro
        out["total"] = round(sum(r[1] for r in h0.hits) * 200 / 103)
    if (tag.split("/")[0]) in AIM:
        out["mira"] = 1
    if g["golpe"] == "m_splash_rose":       # vai e volta: vira a cada passada
        f, out["vira"] = 1, []
        for t, v in vx:
            if v * f <= -2048:
                f = -f
                out["vira"].append(t)
        for t, r in out["hit"]:             # o empurrão é medido na tela
            if sum(u <= t for u in out["vira"]) % 2:
                r["vx"] = -r["vx"]
    if g["golpe"] == "big_bang_tackle":     # a volta é desenhada pelo lado novo
        sp = out["spr"]
        out["vira"] = [r[0] for q, r in zip(sp, sp[1:]) if q[-1] and not r[-1]]
        for t, r in out["hit"]:
            if turned(out, t) < 0:
                r["vx"] = -r["vx"]
    if rev:
        out["contra"], k = rev
        out["contra"] = [r + [k] for r in out["contra"]]
    if mv.hold:
        out["preso"] = sorted(mv.hold)
    # partes que terminam no ar: [vy com que cada uma segue caindo]
    fim = {}
    for i, (tr, a, b) in enumerate(parts):
        if tr.y[b - 1] > 2 and not any(r[0] == i and r[2] == "l" for r in arms):
            fim[i] = round((tr.y[max(0, b - 2)] - tr.y[b - 1]) * 256)
    if fim:
        out["cai"] = fim
        out["g"] = FALL
    if H and H.get("dist"):
        out["dist"] = H["dist"]
        if h0.q[0] and h0.q[0][1] > 8:     # medido num rival que pulava
            k = min([r[0] for r in h0.hits + h0.stop if r] or [2])
            k = min(max(0, k - 2), h0.n - 1)
            out["alvo"] = [round(h0.q[k][0] - h0.x[k]), round(h0.q[k][1])]
    if h0 and air0 and h0.q[0]:             # altura e rival do salto medido
        d = [r.y[2] - r.y[1] for r in (m, h0)]
        out["de"] = [round(m.y[0]), round(h0.y[0]), round(h0.q[0][0] - h0.x[0]),
                     round(h0.q[0][1]), round(-256 * d[1])]
        if abs(d[0] - d[1]) > 3 and m is not h0:        # segue o salto em curso
            t = min(out["land"] or [tot])
            out["herda"] = 1
            out["vx"] = [r for r in vx if r[0] >= t]
            out["vy"] = [r for r in vy if r[0] >= t]
        elif not vx or vx[0][0] > 1:        # o golpe para no ar antes de cair
            out["vx"] = [[1, 0]] + vx
    if m.still is not None:
        out["objeto"] = m.still
    elif any(atk) and any(r for r in m.objs):
        out["objeto"] = next(t for t, r in enumerate(m.objs) if r)
    if m.still is not None:
        out["parado"] = 1
    if obj:
        out["proj"] = obj
    # objetos soltos já dentro de uma continuação
    shots = []
    for i, (tr, a, b) in enumerate(parts[1:], 1):
        on = lambda t: bool(tr.objs[t]) or tr.still == t
        shots += [base[i] + t - a for t in range(max(1, a), b)
                  if on(t) and not tr.objs[t - 1]][:4]
    if shots:
        out["tiros"] = shots
    reach(out, h0)
    canc = [t for t, a in enumerate(m.st) if a and a[1] & 0x0C]
    if canc:
        out["cancel"] = [canc[0], canc[-1]]
    if cv:
        cancelled(out, act, cv)
    return out


def turned(e, t):
    """-1 se, no tick t, o golpe já virou um número ímpar de vezes na parte."""
    a = next(p[0] for p in e["parts"] if p[0] <= t < p[1])
    return -1 if sum(a <= u <= t for u in e.get("vira", ())) % 2 else 1


def cancelled(e, act, cv):
    """Versão que sai de um normal: outra parte, com os tempos e o dano dela."""
    n = e["n"]
    runs_, t = [], 0
    while t < n:                            # elementos do golpe normal
        u = t
        while u + 1 < n and act[u + 1][:2] == act[t][:2]:
            u += 1
        runs_.append((act[t][0], act[t][1], t, u + 1))
        t = u + 1
    src, win = [], []
    for a, b, old, new in cv["acoes"]:
        same = len(old) == len(new)
        for i, r in enumerate(runs_):
            if r[0] != a:
                continue
            k = r[1] - 1
            j = k if same else min(len(new) - 1, round(k * len(new) / len(old)))
            full = k < len(old) and r[3] - r[2] == old[k][1]
            runs_[i] = (*r, new[j][1] if full else r[3] - r[2], new[j][2])
    for r in runs_:
        d = r[4] if len(r) > 4 else r[3] - r[2]
        if len(r) > 4 and r[5]:
            win += [len(src), len(src) + d - 1]
        src += [r[2] + min(r[3] - r[2] - 1, i * (r[3] - r[2]) // max(1, d))
                for i in range(d)]
    src.pop(0)                              # o desvio acontece no 2º tick
    at = e["tot"]
    pos = lambda t: at + next((i for i, s in enumerate(src) if s >= t), len(src))
    span = lambda rows: [[at + i, *rows[k][1:]] for i, k in
                         runs([max((j for j, r in enumerate(rows) if r[0] <= s),
                                   default=0) for s in src])]
    k = len(e["parts"])
    cut = lambda rows: [[pos(r[0]), *r[1:]] for r in rows if r[0] < n]
    e["spr"] += span([r for r in e["spr"] if r[0] < n]) if e["spr"] else []
    e["box"] += span([r for r in e["box"] if r[0] < n])
    mul = cv["dano"][1] / cv["dano"][0]
    e["hit"] += [[pos(t), dict(h, dano=max(1, round(h["dano"] * mul)), livre=1)]
                 for t, h in e["hit"] if t < n]
    for key in ("vx", "vy"):
        e[key] += cut(e[key])
    e["land"] += [pos(t) for t in e["land"] if t < n]
    e["parts"].append([at, at + len(src)])
    e["tot"] = at + len(src)
    for r in list(e.get("arms", ())):
        if r[0] == 0:
            e["arms"].append([k, pos(r[1]), *r[2:]])
    if 0 in e.get("cai", {}):
        e["cai"][k] = e["cai"][0]
    e["cv"] = k
    if win:
        e["cvcancel"] = [min(win), max(win)]


# saltos em que vx = distância até o rival / 32 (a sonda soltou a 180 px)
AIM = ("neck_roller", "final_bringer", "x_calibur")


def clean(gs, an, cid):
    """Execuções soltas em que a sonda acabou agarrando o rival parado longe:
    corta na captura e termina com a recuperação da outra versão ou, sem ela,
    com o resto da ação e a seguinte."""
    for g in gs:
        w = g.get("whiff")
        if not (w and w["hits"] and w["stop"]):
            continue
        tc = w["stop"][0][0]
        if not any(r[0] == tc and r[3] >= 400 for r in w["q"]):
            continue
        cut = lambda k: [r for r in w[k] if r[0] < tc]
        acts, tail = cut("acts"), []
        caught = next(r[1] for r in w["acts"] if r[0] >= tc)
        mate = next((v["whiff"] for v in gs if v is not g and v.get("whiff") and
                     (v["golpe"], v["nivel"], v["cont"], v["ex"]) ==
                     (g["golpe"], g["nivel"], g["cont"], g["ex"])
                     and not v["whiff"]["hits"]), None)
        if mate:
            last = mate["acts"][-1][1]
            t0 = min(r[0] for r in mate["acts"] if r[1] == last)
            tail = [[r[0] - t0, *r[1:]] for r in mate["acts"] if r[0] >= t0]
            size = mate["n"] - t0
        else:
            _t, a, f, _s = acts[-1]
            size, left = 0, sum(1 for t in range(acts[-1][0], tc))
            for b in (a, a + 1):
                r = an.get(cid, b)
                if not r or b == caught:
                    break
                for i, fr in enumerate(r["frames"][f - 1 if b == a else 0:]):
                    d = max(0, fr["dur"] - (left if b == a and not i else 0))
                    if d:
                        tail.append([size, b, (f if b == a else 1) + i, fr["sprite"]])
                        size += d
        size = max(size, 12)
        w["acts"] = acts + [[tc + r[0], *r[1:]] for r in tail]
        for k in ("st", "atk", "hurt", "q"):
            w[k] = cut(k)
        w["atk"].append([tc, []])
        w["x"] = w["x"][:tc] + [w["x"][tc - 1]] * size
        w["y"] = w["y"][:tc]
        while len(w["y"]) < tc + size:      # se estava no ar, cai
            w["y"].append(max(0, w["y"][-1] - 6))
        w["objs"], w["hits"], w["stop"], w["n"] = [], [], [], tc + size
        w["pego"] = tc
        print("   whiff cortado:", g["golpe"], g["btn"], g["nivel"], tc, "+", size,
              "da outra versão" if mate else "da própria ação")


SHOCK = ("electric_trigger", "hou_ou_kyaku", "kin_1211_shiki_ya_otome")  # sequência inteira do arcade


def whole(c, g):
    """Agarrão refeito com a sequência do arcade em vez da do port."""
    return g["golpe"] in SHOCK or g["golpe"] == "v_slasher_no_ar" or \
        c == "ralf" and g["golpe"] in ("super_argentine_back_breaker", "umanori_vulcan_punch") or \
        c == "rugal" and g["golpe"] == "dead_end_screamer" or \
        g["golpe"].endswith("_daichi_orochi") and g["golpe"][:2] in ("od", "mu") or \
        g["golpe"] == "ankoku_jigoku_gokuraku_otoshi_orochi"


def holds(c, d, sid, g, wire, an):
    """O port já tem este agarrão (HitDef de captura ou corrida que agarra)?"""
    if sid < 48 or whole(c, g):
        return False
    s = wire.get("model", sid)
    far = any(r[0] == s and r[2] == 4 for r in d["trans"]) and c in ("clark", "takuma")
    if not far and d["sids"][str(s)]["move"].get("throw") != 1:
        return False
    if (g.get("defesa") or {}).get("em_pe"):
        return False                        # defensável: é golpe
    h = Trail(g["hit"], an, CHARS.index(c), True) if g.get("hit") else None
    return far or not (h and h.hits) or any(boxless(h, k) for k in range(len(h.hits)))


def ura(e):
    """Gekiheki Haisui "ura" do Andy (sid 57), que o KOF '98 não tem: os três
    estados do personagem de origem (1450, 1451 e 1452) numa sequência só, com
    os quatro acertos e a queda no último.  e: a versão do arcade (sid 56)."""
    A, B = [[0, -76, 56, -36], [-36, -40, 36, 0]], [-12, -80, 28, 0]
    rows = [                                # tick, desenho, ataque, corpo
        (0, (10, 0), [], [[-4, -84, 20, -60], [-12, -64, 28, 0]]),
        (5, (1400, 0), [], [[4, -96, 28, -72], B]),
        (8, (1400, 1), [[16, -84, 56, -52]], [[16, -96, 40, -72], B]),
        (11, (1400, 2), [], [[0, -88, 24, -64], [-20, -72, 20, 0]]),
        (15, (1400, 3), [], [[0, -84, 24, -60], B]),
        (18, (1400, 4), [], [[0, -84, 24, -60], [-16, -80, 24, 0]]),
        (21, (1400, 5), [[12, -68, 64, -44]], [[0, -84, 48, -52], [-16, -64, 24, 0]]),
        (24, (1400, 6), [], [[-4, -96, 20, -72], [-16, -80, 24, 0]]),
        (27, (1400, 7), [], [[-4, -96, 20, -72], [-16, -80, 24, 0]]),
        (30, (1400, 8), [[16, -84, 72, -52]], [[8, -88, 60, -64], [-12, -72, 28, 0]]),
        (39, (1400, 9), [], [[8, -88, 32, -64], [-12, -72, 28, 0]]),
        (42, (1400, 10), [], [[8, -88, 32, -64], [-12, -72, 28, 0]]),
        (44, (1400, 11), [], A),
        (46, (1400, 12), [[8, -72, 72, -40]], A),
        (56, (1400, 12), [], A),
        (66, (1400, 13), [], [[-8, -80, 40, -40], [-36, -40, 36, 0]]),
        (69, (1400, 14), [], [[-12, -96, 12, -72], [-20, -80, 20, 0]]),
        (71, (0, 10), [], [[-12, -96, 12, -72], [-20, -80, 20, 0]]),
        (73, (0, 9), [], [[-12, -96, 12, -72], [-20, -80, 20, 0]]),
        (74, (0, 8), [], [[-12, -96, 12, -72], [-20, -80, 20, 0]]),
        (75, (0, 7), [], [[-12, -96, 12, -72], [-20, -80, 20, 0]])]
    vx = []                                 # cada passo sai a 10 ou 12 px e freia
    for t0, t1, v in ((5, 11, 10), (11, 24, 10), (24, 42, 10), (42, 66, 12)):
        for t in range(t0, t1, 2):
            f = .85 ** (t - t0) * (1 + .85) / 2
            vx.append([t, round(256 * v * f) if v * f > .5 else 0])
    fim = dict(e["hit"][-1][1], dano=8, stop=11)
    hit = [[t, dict(dano=d, stop=s, vy=0, vx=v, slide=n, st=st, fall=0)]
           for t, d, s, v, n, st in ((8, 4, 11, 980, 17, 24), (21, 6, 11, 980, 17, 22),
                                     (30, 4, 8, 0, 0, 27))] + [[46, fim]]
    return dict(src="gekiheki_haisui_ura", n=77, tot=77, cover=1.0,
                spr=[[t, *d, 0, -1, 0] for t, d, _a, _h in rows],
                box=[[t, a, h] for t, _d, a, h in rows],
                vx=vx + [[66, 0]], vy=[], land=[], hit=hit, ar=0, alto=0, baixo=0,
                parts=[[0, 77]], total=sum(r[1]["dano"] for r in hit),
                dist=26, ganho=[0, 75])

def main():
    dump, tlf, spf, prog = sys.argv[1:5]
    tl, sp = json.load(open(tlf)), json.load(open(spf))
    move_map.SPR.update(sp)
    an = Anims(Prog(prog))
    canc = json.load(open(os.path.join(ROOT, "tools", "arcade_cancels.json")))
    dst = os.path.join(ROOT, "tools", "arcade_moves.json")
    res = json.load(open(dst)) if os.path.exists(dst) else {}
    for c in sys.argv[5:] or tl:
        d = json.load(open(f"{dump}/{c}.json"))
        out, base = {}, KIN.get(c, c)
        gs, cid = tl[base], CHARS.index(base)
        if base != c:
            gs = own(gs)
        clean(gs, an, cid)
        fill_sounds(gs)
        for sid, g, tag, wire in move_pairs.pairs(c, d, gs, move_map):
            conts = [] if g["cont"] else [
                v for v in gs if v["cont"] and not v["ex"] and
                (v["golpe"], v["btn"], v["nivel"]) == (g["golpe"], g["btn"], g["nivel"])
                and all(x == "qualquer" or move_pairs.command(x) for x in v["cont"])]
            row = lambda s: d["sids"].get(str(s), {}).get("move", {})
            ps = lambda s: row(s).get("p2state", 255)
            s0, nx = wire.get("model", sid), None
            if ps(s0) == 255:               # quem agarra é o estado seguinte
                nx = next((r[1] for r in d["trans"] if r[0] == s0 and
                           r[2] == 0 and r[1] and ps(r[1]) != 255), None)
            cap = ps(s0) != 255 or nx or row(s0).get("p1mugen", -1) >= 0 or \
                any(r[0] == s0 and r[1] and r[2] in (3, 4) for r in d["trans"])
            if whole(base, g):
                cap = nx = None
            e = compose(g, conts, an, cid, sp[c], tag,
                        holds(base, d, sid, g, wire, an),
                        None if g["ex"] else canc[base]["comando"].get(g["golpe"]), cap)
            if e:
                if e.get("grab") and nx:
                    e["captura"] = nx
                if wire:
                    e["liga"] = wire
                gain = gains(base, g)
                if gain:
                    e["ganho"] = gain
                out[str(sid)] = e
        if c == "andy":
            out["57"] = ura(out["56"])
        if c in port_only.EXTRA:
            port_only.EXTRA[c](out, an, sp[c], gs)
        port_only.scenery(base, out, gs)
        port_only.sounds(c, out)
        res[c] = out
        print(c, len(out), "golpes", flush=True)
    throws = {}                             # dano do arremesso C, em 200 de vida
    for f in sorted(glob.glob(os.path.join(ROOT, "decomp/kof98/*/arremessos/*/dados.json"))):
        with open(f) as fh:
            d = json.load(fh)
        if any(not v["ex"] and v["comando"].startswith("perto")
               and v["comando"].endswith("+C") for v in d["versoes"]):
            hits = d["variacoes"][0]["acertos"]["hits"]
            throws.setdefault(d["personagem"], round(sum(h["dano"] for h in hits) * 200 / 103))
    throws.update({c: throws[b] for c, b in KIN.items() if b in throws})
    with open(os.path.join(ROOT, "tools/arcade_throws.json"), "w") as f:
        json.dump(throws, f, indent=1, sort_keys=True)
        f.write("\n")
    with open(dst, "w") as f:
        f.write("{\n" + ",\n".join(
            f' "{c}": {{\n' + ",\n".join(
                f'  "{s}": {json.dumps(e, separators=(",", ":"))}'
                for s, e in sorted(v.items(), key=lambda r: int(r[0]))) + "\n }"
            for c, v in sorted(res.items())) + "\n}\n")


if __name__ == "__main__":
    main()
