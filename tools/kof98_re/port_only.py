"""Golpes que só o port tem, refeitos em ticks a partir do personagem de origem
(MUGEN), no formato de tools/arcade_moves.json (ver port_moves.py).

Brian, comandos do port:
  107 American Supernova MAX: o agarrão do arcade (87) com o dano da origem
  108 Galaxy Cyclone         estados 3400, 3410 e 3420
  109 Big Bang Tackle MAX    o do arcade (113)
  110 American Final Tackle  postura 3600 que captura o golpe e a sequência
                             3610-3690, que termina no Galaxy Cyclone
"""
import copy
import glob
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def air(path):
    """{ação: [(grupo, número, x, y, ticks, espelhado, Clsn1, Clsn2)...]}"""
    out, cur, cl, dflt = {}, None, {}, {}
    for ln in open(os.path.join(ROOT, path), errors="replace"):
        ln = ln.split(";")[0].strip()
        m = re.match(r"\[Begin Action (\d+)\]", ln, re.I)
        if m:
            cur, cl, dflt = out.setdefault(int(m.group(1)), []), {}, {}
            continue
        m = re.match(r"Clsn([12])(Default)?\s*:", ln, re.I)
        if m:
            k = m.group(1)
            (dflt if m.group(2) else cl)[k] = []
            into = (dflt if m.group(2) else cl)[k]
            continue
        m = re.match(r"Clsn[12]\[\d+\]\s*=\s*(.*)", ln, re.I)
        if m:
            a, b, c, d = (int(float(v)) for v in m.group(1).split(",")[:4])
            into.append([min(a, c), min(b, d), max(a, c), max(b, d)])
            continue
        p = [v.strip() for v in ln.split(",")]
        if cur is not None and len(p) >= 5 and re.fullmatch(r"-?\d+", p[0]):
            box = [list(map(list, cl.get(k, dflt.get(k, [])))) for k in "12"]
            p[:5] = [int((re.match(r"-?\d+", v) or [0])[0]) for v in p[:5]]
            cur.append((*p[:5],
                        int(len(p) > 5 and "H" in p[5].upper()), *box))
            cl = {}
    return out


class Reel:
    """Desenhos e caixas ação após ação."""

    def __init__(self, acts):
        self.acts, self.t, self.spr, self.box = acts, 0, [], []

    def play(self, a, n=None, atk=True):
        """Ação a por n ticks (repete o que faltar); devolve onde começou."""
        t0, i, fr = self.t, 0, self.acts[a]
        n = n or sum(f[4] for f in fr)
        while self.t < t0 + n:
            g, k, x, y, d, h, c1, c2 = fr[i % len(fr)]
            d = t0 + n - self.t if d < 0 else min(d, t0 + n - self.t)
            self.spr.append([self.t, g, k, x, y, h])
            self.box.append([self.t, c1 if atk else [], c2])
            self.t += d
            i += 1
        return t0

    def copy(self, e, a, b):
        """Trecho [a, b) de outra entrada."""
        t0 = self.t
        for src, dst in ((e["spr"], self.spr), (e["box"], self.box)):
            k = max(i for i, r in enumerate(src) if r[0] <= a)
            dst += [[t0 + max(0, r[0] - a), *copy.deepcopy(r[1:])]
                    for r in src[k:] if r[0] < b]
        self.t += b - a
        return t0

    def entry(self, src, cost, **kw):
        e = dict(src=src, n=self.t, tot=self.t, cover=1.0, spr=self.spr, box=self.box,
                 vx=[], vy=[], land=[], hit=[], ar=0, alto=0, baixo=0,
                 parts=[[0, self.t]], ganho=[cost, 47])
        e.update(kw)
        e["vx"].sort(key=lambda r: r[0])
        return e


def line(dano, st, vx=0, vy=0, fall=0, stop=0):
    return dict(dano=dano, stop=stop, vx=vx, vy=vy, slide=0, st=st, fall=fall)


VUP = 2400                                  # na origem 3072: sairia da tela
SPIN = 50                                   # 3410: 12 px por tick


def cyclone(r, dano):
    """3400 + 3410 + 3420: a arrancada giratória.  (vx, vy, pousos, acerto)"""
    a = r.play(3400)
    b = r.play(3410, SPIN)
    for row in r.box:                       # o HitDef é rearmado até o fim
        if row[0] >= b:
            row[1] = [[0, -84, 56, -44]]
    c = r.play(3420)
    vx = [[a, 0], [a + 43, 2048], [a + 44, 0], [a + 46, 4096], [a + 47, 0],
          [b, 3072], [c, 0]]
    vy = [[b, -14 * 256, 0], [b + 1, 0, 0]]
    return vx, vy, [c], [b, line(dano, 60, 512, -3840, 1, 7)]


def brian(out, _an, _spr, _tl):
    A = air("assets/characters/BRIAN/Brian.air")
    e = copy.deepcopy(out["87"])            # 498 de 1000 na origem
    for _t, h in e["hit"]:
        h["dano"] = round(h["dano"] * .8)
    e.pop("liga", None)
    e.update(src="american_supernova_antiaereo/SDM", ganho=[-2000, 47])
    out["107"] = e
    e = copy.deepcopy(out["113"])
    e.pop("liga", None)
    e.update(src="big_bang_tackle_max/SDM", ganho=[-2000, 47])
    out["109"] = e

    r = Reel(A)
    vx, vy, land, hit = cyclone(r, 72)
    out["108"] = r.entry("galaxy_cyclone/DM", -2000, vx=vx, vy=vy, land=land, hit=[hit])

    r = Reel(A)
    r.play(3600, 70, False)
    r.play(3605)
    p = r.play(3610)                        # capturou: vai para cima do rival
    j = r.play(3620, 28)
    for row in r.box:
        if row[0] >= j:
            row[1] = [[1, -131, 59, -8]] if row[0] < j + 14 else []
    vx, vy, land = [[p, 0], [j, 1536]], [[j, -VUP, 133]], []
    hits, hold = [[j, line(13, 60, 512, -3072, 1, 10)]], []
    y0 = round(VUP / 256 * 28 - .52 * 28 * 27 / 2)
    fall = next(t for t in range(1, 60) if y0 <= .5 * t * (t + 1) / 2)
    g = r.play(3660, 14 + fall)             # pega no ar e desce com ele
    y = lambda t: y0 if t < 14 else max(0, round(y0 - .5 * (t - 13) * (t - 14) / 2))
    for t0, t1, dx, dy in ((0, 2, 20, 122), (2, 11, -10, 145), (11, 14, -5, 142),
                           (14, 14 + fall, 3, 135)):
        hold += [[g + t, dx, min(235, dy + y(t))] for t in range(t0, t1, 2)]
    vx.append([g, 0])
    vy += [[g, 0, 0], [g + 14, 0, 128]]
    old = out["85"]                         # os mesmos golpes do Supernova
    k = r.copy(old, 96, 180)
    land.append(k)
    hold += [[k + q[0] - 96, *q[1:]] for q in old["preso"] if 97 <= q[0] < 180]
    hits += [[k + t - 96, dict(h, dano=20)] for t, h in old["hit"] if 96 <= t < 180]
    m = r.play(3680)                        # joga por cima do ombro
    hold += [[m, 8, 100], [m + 18, 15, 105], [m + 23, -5, 115], [m + 29, -12, 108],
             [m + 31, -42, 35], [m + 33]]
    hits.append([m + 33, line(18, 80, -256, -1100, 1)])
    turn = [m + 71]
    q = r.play(3690)                        # levanta pela cabeça e chuta
    hold += [[q, 12, 24], [q + 4, 8, 24], [q + 9, 46, 0], [q + 22]]
    hits.append([q + 23, line(18, 120)])
    vx2, vy2, land2, hit = cyclone(r, 29)
    for t, h in hits:                       # onde o rival está preso
        if t > g:
            d = next(b for b in reversed(r.box) if b[0] <= t)
            r.box.append([t, [[-80, -140, 80, 8]], d[2]])
            r.box.append([t + 1, [], d[2]])
    r.box.sort(key=lambda b: b[0])
    r.box = [b for b, n in zip(r.box, r.box[1:] + [[-1]]) if b[0] != n[0]]
    n = p
    out["110"] = r.entry("american_final_tackle/SDM", -3000, vx=vx + vx2, vy=vy + vy2,
                         land=land + land2, hit=hits + [hit], preso=hold, vira=turn,
                         n=n, parts=[[0, n], [n, r.t]], contra=[[1, 69, 31, 1]])



# ---------------------------------------------------------------------------
# Objetos guiados pelo roteiro.  "bola": [tick, x, altura, vx, vy, dano, ttl,
# modo]; x e altura em px do arcade a partir do corpo, vx e vy (+ = desce) em
# 1/256 px.  dano 0 = só o desenho, +128 = derruba; ttl 0 = some; modo: 1 cai,
# 2 vale cinco contatos, 128 só mexe num objeto que ainda voa.
MOVE = 128


def benimaru(out, _an, _spr, _tl):
    """Raijin Ken e Raikou Ken: a bola fica no punho, encolhe e some; quem bate
    são as caixas do corpo.  O rival pisca entre um choque e outro."""
    at = {"48": [(12, 78, 76, 25)], "49": [(10, 61, 116, 25)],
          "50": [(6, 54, 52, 25)], "51": [(6, 54, 52, 25)],
          "85": [(39, 78, 76, 47)], "86": [(40, 61, 116, 47)],
          "87": [(37, 78, 76, 9), (46, 96, 88, 9), (55, 78, 72, 9), (64, 110, 104, 8),
                 (72, 78, 76, 10)]}
    for sid, rows in at.items():
        e = out[sid]
        e["bola"] = [[t, x, y, 0, 0, 0, n, 0] for t, x, y, n in rows]
        t = rows[-1][0] + rows[-1][3]
        e["bola"].append([t, 0, 0, 0, 0, 0, 0, 0])
        e["pisca"] = [[h[0] + 1, 5] for h in e["hit"][1:]]


def billy(out, _an, _spr, _tl):
    """Chou Kaen Senpuu Kon: cinco voltas do bastão em chamas e, no tick 147, a
    chama solta que derruba."""
    for sid, vx, dano in (("64", 4, 48), ("66", 7, 47), ("106", 7, 99)):
        e = out[sid]
        p = e.pop("proj", None)
        for k in ("objeto", "parado"):
            e.pop(k, None)
        if p:                               # a chama parada é caixa do corpo
            rows = {t: b for t, b in p["rows"] if t < 148}
            hurt = lambda t: next((b[2] for b in reversed(e["box"]) if b[0] <= t), [])
            e["box"] = sorted([b for b in e["box"] if b[0] < min(rows)] +
                              [[t, b, hurt(t)] for t, b in rows.items()] +
                              [[148, [], hurt(148)]] +
                              [[b[0], [], b[2]] for b in e["box"] if b[0] > 148])
        else:
            e["box"] = [[t, a if t < 148 else [], b] for t, a, b in e["box"]]
        e["hit"] = [r for r in e["hit"] if r[0] < 148]
        t0 = next(b[0] for b in e["box"] if b[1])
        e["hit"][0][0] = t0
        e["bola"] = [[t0, 0, 60, 0, 0, 0, 147 - t0, 0], [148, 0, 60, vx * 256, 0, 128 + dano, 48 if vx == 4 else 38, 0]]
    # Flaming Stick Spin (107, só do port): estado 1860, seis voltas de 12 em
    # 12 ticks e a chama no elemento 76
    r = Reel(air("assets/characters/BILLY/billy.air"))
    r.play(1860, atk=False)
    hits = [[t, line(8, 24)] for t in range(29, 90, 12)]
    for row in r.box:
        if 27 <= row[0] < 92:
            row[1] = [[-56, -112, 48, -8]]
    out["107"] = r.entry("flaming_stick_spin/DM", -1000, hit=hits,
                         bola=[[93, 0, 60, 1408, 0, 128 + 30, 44, 0]])


CRYSTAL = {0xE5: (3100, 0), 0xE6: (1500, 3), 0xE7: (1500, 4), 0xE8: (3100, 4),
           0xE9: (3100, 5), 0xEA: (3100, 6), 0x171: (3110, 0), 0x172: (3110, 1),
           0x173: (3110, 2), 0x16B: (3150, 0), 0x16C: (3150, 1), 0x16D: (3150, 2),
           0x16E: (3150, 6), 0x16F: (3150, 7), 0x170: (3150, 8), 0x1A: (41, 2)}


def athena(out, an, spr, _tl):
    """Crystal Shoot: 214+soco com os cristais girando.  Ela junta tudo na mão
    e atira ao soltar o botão (59 ticks, até 120 de espera)."""
    from dispatch import CHARS
    from anim import kind
    cid = CHARS.index("athena")

    def play(e, acts):
        """Acrescenta uma parte com [(ação, ticks)...]; devolve o índice."""
        t = t0 = e["tot"]
        for a, n in acts:
            fr = an.get(cid, a)["frames"]
            i, end = 0, t + n
            while t < end:
                f = fr[min(i, len(fr) - 1)] if a not in (0xB5,) else fr[i % len(fr)]
                g = CRYSTAL.get(f["sprite"])
                m = spr.get(str(f["sprite"]))
                d = [*g, 0, -1, 0] if g else m[:5] if m and m[0] != "erro" else [1500, 4, 0, -1, 0]
                e["spr"].append([t, *d])
                e["box"].append([t, [], [[x - w, y - h, x + w, y + h] for b in f["boxes"]
                                         if kind(b["id"]) == "corpo"
                                         for x, y, w, h in [b["box"]]]])
                t = min(end, t + f["dur"]) if i + 1 < len(fr) else end
                i += 1
        e["tot"] = t
        e["parts"].append([t0, t])
        return len(e["parts"]) - 1

    for sid, (join, hold, shot), air, dano in (
            ("85", (0xAE, 0xAF, 0xB0), 0, 50), ("106", (0xAE, 0xAF, 0xB1), 0, 50),
            ("105", (0xC5, 0xC6, 0xC7), 1, 47), ("108", (0xC5, 0xC6, 0xC7), 1, 47),
            ("88", (0xC8, 0xC9, 0xCA), 1, 66)):
        e = out[sid]
        main = e["parts"][0]
        j = play(e, [(join, 60)])
        h = play(e, [(hold, 120)])
        s = play(e, [(shot, 11), (0xCB, 23)] if air else [(shot, 51)])
        J, H, S = (e["parts"][k][0] for k in (j, h, s))
        e["escuta"] = [[39, main[1] - 22, [["214+A/C", 1, 0, j]]],
                       [J + 57, J + 59, [["soltar A", 1, 0, s], ["segurar A", 1, 0, h]]],
                       [H, H + 117, [["soltar A", 1, 0, s]]],
                       [H + 117, H + 119, [["soltar A", 1, 0, s], ["segurar A", 1, 0, s]]]]
        up = 144 if air else 136
        e["bola"] = [[30, 0, 65, 0, 0, 0, main[1] - 54, 0], [main[1] - 22] + [0] * 7,
                     [J + 1] + [0] * 7, [J + 14, -12, up, 0, 0, 0, 90, 0],
                     [H, -12, up, 0, 0, 0, 130, 0]]
        F = 128 + dano
        if air:
            e["bola"] += [[S, 33, 75, 1280, 1280, F, 90, 0],
                          [S + 10, 83, 25, 1792, 0, F, 80, MOVE]]
            e["arms"].append([s, S, "l", 1])
            e["vy"] += [[J, 0, 0], [H, 0, 0], [S, 0, 0], [S + 11, 0, 87]]
            e["land"] = [t for t in e["land"] if t < J]
        elif sid == "85":
            e["bola"] += [[S, 2, 97, 3456, 1920, F, 90, 0],
                          [S + 4, 56, 67, 2816, 0, F, 86, MOVE],
                          [S + 8, 100, 66, 1792, 0, F, 82, MOVE]]
        else:
            e["bola"] += [[S, 2, 97, 3456, 1920, F, 90, 0],
                          [S + 4, 56, 67, 4032, -640, F, 86, MOVE],
                          [S + 8, 119, 77, 2048, -1700, F, 82, MOVE]]
        e["vx"] += [[J, 0], [H, 0], [S, 0]]
        e["projde"] = 85


def enpou(e, t0, vy, dano):
    """Gou Ran Enpou: labaredas seguidas; a do A sobe.  A primeira que pega
    derruba, e o objeto do port é um só: uma sai quando a outra acaba."""
    e.pop("proj")
    e["bola"] = [[t, 42, 46, 768 if vy == 0 else 557, vy, 128 + dano, n, 0]
                 for t, n in ((t0, 32), (t0 + 33, 32), (t0 + 66, 12))]
    e["objeto"] = t0


def chin(out, _an, _spr, _tl):
    """Hyper Long Walk Hell (111, só do port): sopra uma chama que voa e
    explode em cinco contatos.  Estados 2200 a 2203 da origem."""
    r = Reel(air("assets/characters/chin-kofa/Chin-KOFM.air"))
    r.play(2200)
    out["111"] = r.entry("hyper_long_walk_hell/SDM", -3000,
                         bola=[[36, 30, 48, 768, 0, 18, 110, 2]])


def chizuru(out, an, spr, tl):
    """Ichimen 85 Katsu: Reigi no Ishizue.  No arcade quem corre é um duplo;
    aqui o corpo faz a corrida, com os tempos e os acertos dele."""
    base = {}
    for g in tl:
        if g["golpe"].startswith("ichimen_85_katsu") and not g["ex"] and not g["cont"]:
            base[g["btn"], g["nivel"]] = g["whiff"]
    out["106"] = copy.deepcopy(out["85"])
    out["106"].update(src=out["85"]["src"].replace("/DM", "/SDM"),
                      liga=dict(out["85"]["liga"], model=85, custo=-3000,
                                cmd=["236236", "BD", 0], label="ICHIMEN 85 KATSU MAX"))
    for sid, key, fall in (("85", ("B", "DM"), 0), ("104", ("D", "DM"), 0),
                           ("106", ("B", "SDM"), 1)):
        w, e = base[key], out[sid]
        rows = w["objs"][0]["rows"]
        t0, last, hot = rows[0][0], None, []
        e["spr"] = [r for r in e["spr"] if r[0] < t0]
        hurt = [[-8, -108, 16, -84], [-16, -88, 24, 0]]
        e["box"] = [r for r in e["box"] if r[0] < t0]
        e["vx"], e["hit"] = [], []
        for t, a, el, x, _y, bx in rows:
            f = an.get(15, a)["frames"][el - 1]
            m = spr.get(str(f["sprite"]))
            d = m[:5] if m and m[0] != "erro" else None
            if d and d != last:
                e["spr"].append([t, *d])
                last = d
            b = [[b[1] - b[3], b[2] - b[4], b[1] + b[3], b[2] + b[4]] for b in bx]
            if b and not (hot and hot[-1][1] == t - 1):
                hot.append([t, t])
                e["hit"].append([t, line(2, 22, 512)])
                e["hit"][-1][1].update(slide=6, stop=2)
            elif b:
                hot[-1][1] = t
            e["box"].append([t, b, hurt])
        for q, r in zip(rows, rows[6:] + rows[-1:] * 6):    # média de 6 ticks
            v = round((r[3] - q[3]) / 6 * 256)
            if (q[0] - t0) % 6 == 0:
                e["vx"].append([q[0], v if abs(v) > 40 else 0])
        n = rows[-1][0] + 1
        e["vx"].append([n - 1, 0])
        if fall:
            e["hit"][-1][1].update(fall=1, vy=-1500, slide=0, st=60)
        k, keep = len(e["hit"]), 16 if not fall else 22
        e["hit"] = [e["hit"][round(i * (k - 1) / (keep - 1))] for i in range(min(k, keep))]
        e.update(n=n, tot=n, parts=[[0, n]])


def chris(out, _an, _spr, _tl):
    """Orochi Chris: Shishi o Kamu Honoo (113) com os seis acertos do arcade e
    o despertar (54), que fortalece os golpes como na origem."""
    A = air("assets/characters/Chris-KOF98/chris.air")
    r = Reel(A)
    r.play(7350)
    hot = [b[0] for b in r.box if b[1]]
    dano = [14, 6, 2, 2, 2, 2]
    hits = [[t, line(d, 26, 0, 0, 0, 12)] for t, d in zip(hot, dano)]
    hits[-1][1].update(fall=1, vx=512, vy=-2560, st=80)
    for b in r.box:                         # na origem o alcance é curto
        b[1] = [[-68, c[1], 0, c[3]] for c in b[1]]
    out["113"] = r.entry("shishi_o_kamu_honoo_orochi/B", 0, hit=hits,
                         vx=[[1, 2048], [2, 0], [3, 1024], [4, 0]])
    # As chamas em volta dele (2010 na origem) acertam: a pedido, o despertar
    # também é ataque.  Na origem ele só fortalece os golpes.
    out["54"] = awaken(A, 9, 111)


def awaken(A, elem, fx):
    """Orochi no chikara o mezameru: no quadro do estouro, as chamas ou os
    raios (os do golpe ``fx``) acertam quem estiver por perto e derrubam."""
    r = Reel(A)
    r.play(2000, atk=False)
    t = sum(f[4] for f in A[2000][:elem - 1])
    for b in r.box:
        b[2] = []                           # intocável o tempo todo
    r.box = sorted([b for b in r.box if b[0] != t]
                   + [[t, [[-100, -120, 124, 0]], []], [t + 8, [], []]],
                   key=lambda b: b[0])
    return r.entry("orochi_no_chikara_o_mezameru", -2000, poder=r.t - 2,
                   hit=[[t, line(30, 80, 512, -2560, 1, 8)]], projde=fx,
                   bola=[[t, 60, 46, 0, 0, 0, 24, 0], [t + 6, -50, 46, 0, 0, 0, 18, 128],
                         [t + 12, 100, 46, 0, 0, 0, 12, 128]])


def shermie(out, _an, _spr, _tl):
    """Orochi Shermie: o Shukumei MAX (85) usa os desenhos da investida do
    normal (os clones do arcade não existem no SFF), e o despertar (50)."""
    dash = [[31, 620, 1], [32, 620, 0], [34, 660, 1], [36, 670, 0]]
    dash += [[t, 8010, (t - 39) % 4] for t in range(40, 76)]
    e = out["85"]
    e["spr"] = ([r for r in e["spr"] if r[0] < 31] + [[*r, 0, -1, 0] for r in dash]
                + [r for r in e["spr"] if r[0] >= 76])
    e["cover"] = 1.0
    out["50"] = awaken(air("assets/characters/Shermie-KOF98/shermie.air.orig"), 31, 114)


def yamazaki(out, _an, _spr, _tl):
    """Guillotine MAX (110): nas pisadas o rival continua no chão, preso até o
    chute final; a captura do arcade termina antes delas."""
    e = out["110"]
    t = e["hit"][-1][0]
    e["preso"] = [p for p in e["preso"] if len(p) > 1] + [[t], [t, 32, 0, 41]]


def yashiro(out, _an, _spr, _tl):
    """Jigoku Gokuraku Otoshi (112): o último golpe pega o rival a 125 px do
    chão, acima do alcance das caixas do port; aqui ele é solto a 96."""
    e = out["112"]
    e["preso"][-1][2] = 96
    for b in e["box"]:
        if b[0] == e["hit"][-1][0]:
            b[1] = [[-4, -127, 78, -84]]


def choi(out, _an, _spr, _tl):
    """Zujou Sashi (124): a faísca sai na cabeça do rival, onde ele finca."""
    for b in out["124"]["box"]:
        if b[0] >= 20:
            b[1] = [[x[0], x[1], x[2], -4] for x in b[1]]


def splice(e, new, t0=0):
    """Acrescenta a e as partes de new; a primeira a partir do tick t0.
    Devolve o índice da primeira e o tick em que ela começa."""
    k0, first = len(e["parts"]), e["tot"]
    for i, (a, b) in enumerate(new["parts"]):
        a += t0 if i == 0 else 0
        at = e["tot"]
        d = at - a
        for key in ("spr", "box"):
            rows = new[key]
            k = max(i for i, r in enumerate(rows) if r[0] <= a)
            e[key] += [[max(at, r[0] + d), *copy.deepcopy(r[1:])]
                       for r in rows[k:] if r[0] < b]
        v = next((r[1] for r in reversed(new["vx"]) if r[0] <= a), 0)
        e["vx"] += [[at, v]] + [[r[0] + d, r[1]] for r in new["vx"] if a < r[0] < b]
        e["vy"] += [[r[0] + d, *r[1:]] for r in new["vy"] if a <= r[0] < b]
        e["land"] += [t + d for t in new["land"] if a <= t < b]
        e["hit"] += [[t + d, dict(h, livre=1)] for t, h in new["hit"] if a <= t < b]
        for r in new.get("arms", ()):
            if r[0] == i and (r[1] >= a or r[2] != "c"):
                e.setdefault("arms", []).append([k0 + i, r[1] + d, r[2], k0 + r[3]])
        if i in new.get("cai", {}):
            e.setdefault("cai", {})[k0 + i] = new["cai"][i]
            e["g"] = new["g"]
        e["tot"] = b + d
        e["parts"].append([at, b + d])
    return k0, first


def heavyd(out, an, spr, tl):
    """Shadow (22+soco) não bate: fortalece o próximo especial, até ele mesmo
    (cinco socos).  O Ducking Combination aceita outro 214+soco no meio.
    Medidos em tl_shadow.json (shadow_export.py)."""
    import port_moves
    with open(os.path.join(ROOT, "work/kof98_re/mig/tl_shadow.json")) as f:
        T = json.load(f)
    from dispatch import CHARS
    cid = CHARS.index("heavyd")

    def comp(key, slug, btn):
        g = next(g for g in tl if g["golpe"] == slug and g["btn"] == btn
                 and not g["ex"] and not g["cont"])
        h = T[key]["hit"]
        g = dict(g, whiff=T[key].get("whiff"), hit=h, contra=None,
                 acertos=dict(derruba=h["q"][-1][3] >= 280))
        e = port_moves.compose(copy.deepcopy(g), [], an, cid, spr, slug)
        for t, bx in (e.get("proj") or {}).get("rows", ()):     # vira caixa do corpo
            hurt = next((b[2] for b in reversed(e["box"]) if b[0] <= t), [])
            e["box"] = [b for b in e["box"] if b[0] != t] + [[t, bx, hurt], [t + 1, [], hurt]]
            e["box"].sort(key=lambda b: b[0])
        return e

    def beat(e, raw):
        """O rival fica preso: cada soco no seu tick, com alcance de corpo."""
        at = [h[0] + k for k, h in enumerate(raw["hits"])]
        hurts = [[t, [], h] for t, _a, h in e["box"]]
        for t in at:
            h = next(b[2] for b in reversed(hurts) if b[0] <= t)
            hurts = [b for b in hurts if b[0] not in (t, t + 1)] + \
                [[t, [[-8, -112, 64 if t == at[0] else 100, -40]], h], [t + 1, [], h]]
            hurts.sort(key=lambda b: b[0])
        e["box"] = hurts
        for t, r in zip(at, e["hit"]):
            r[0] = t
            r[1].update(vx=0, vy=0, slide=0, st=40, fall=0)
        e["hit"][-1][1].update(vx=512, vy=-1900, fall=1, st=60)
        e.update(alto=1, baixo=1)           # indefensável

    for sid, slug, b, h in (("56", "dancing_beat", "A", "7AEDC"),
                            ("57", "dancing_beat", "C", "7AEDC"),
                            ("48", "rolling_soul_diver", "A", "7A31E"),
                            ("49", "rolling_soul_diver", "C", "7A31E"),
                            ("50", "blast_upper", "B", "7A67C"),
                            ("51", "blast_upper", "D", "7A67C"),
                            ("52", "soul_flower", "B", "7A80E"),
                            ("53", "soul_flower", "D", "7A80E"),
                            ("58", "shadow", "A", "7A27E"), ("59", "shadow", "C", "7A27E"),
                            ("54", "ducking_combination", "A", "7A946"),
                            ("55", "ducking_combination", "C", "7A946")):
        e, new = out[sid], comp(f"S/{h}.{b}", slug, b)
        if slug == "dancing_beat":
            raw = next(g["hit"] for g in tl if g["golpe"] == slug and g["btn"] == b
                       and not g["ex"])
            beat(e, raw)
            beat(new, T[f"S/{h}.{b}"]["hit"])
            new["hit"][-1][1].update(vy=-2600)          # o gancho lança mais alto
        if slug == "shadow":
            e["forca"] = [e["n"] - 1, 1]
        k, _d = splice(e, new)
        if slug == "dancing_beat":
            for _t, r in e["hit"]:
                r.pop("livre", None)
        e["sombra"] = k
        if slug == "ducking_combination":
            for tag, main in (("N", 0), ("S", k)):
                rows = []
                for c, act in (("A", (0xC0, 0xC3)), ("C", (0xC9, 0xCC))):
                    raw = T[f"{tag}/{h}.{b}>{c}"]
                    more = comp(f"{tag}/{h}.{b}>{c}", slug, b)
                    t0 = next(r[0] for r in raw["whiff"]["acts"] if r[1] in act)
                    dst, _ = splice(e, more, t0)
                    rows.append([f"214+{c}", 1, 0, dst])
                a, z = e["parts"][main]
                e.setdefault("escuta", []).append([a + t0 - 1, z - 2, rows])
    # D. Shadow (107, só do port): os socos do Shadow fortalecido e cinco
    # especiais fortes em seguida
    r = Reel(air("assets/characters/heavy-d-kofa/HeavyD!.air"))
    r.play(2200, 30, False)
    sh = out["58"]
    a, z = sh["parts"][1]
    d = r.copy(sh, a, z) - a
    hits = [[t + d, dict(h, dano=12)] for t, h in sh["hit"] if a <= t < z]
    for _t, h in hits:
        h.pop("livre", None)
    hits[-1][1].update(dano=21)
    out["107"] = r.entry("d_shadow/DM", -1000, hit=hits, forca=[r.t - 1, 5])


def iori(out, _an, _spr, _tl):
    """Ura 108 Shiki: Ya Sakazuki.  A chama corre pelo chão e vira pilar (DM) ou
    brota pilar atrás de pilar até o canto (MAX): quem prende o rival são as
    caixas do roteiro, o objeto é só o desenho."""
    for sid in ("106", "107"):
        e = out[sid]
        p = e.pop("proj")
        hot = {}
        for t, boxes in p["rows"]:
            hot[t] = boxes
        body = lambda t: next(r[2] for r in reversed(e["box"]) if r[0] <= t)
        last = {t: hot.get(t, []) for t in range(e["tot"])}
        rows, prev = [], None
        for t in range(e["tot"]):
            r = [last[t], body(t)]
            if r != prev:
                rows.append([t, *r])
                prev = r
        e["box"] = rows
        mid = lambda b: round((b[0][0] + b[0][2]) / 2)
        e["bola"] = []
        starts = [p["tick"]] + [t for t in e.get("tiros", ())
                                if any(u in hot for u in range(t, t + 3))][:1]
        for t0 in starts:
            ts = sorted(t for t in hot if t >= t0 and (t0 > p["tick"] or t < e["n"]))
            erupt = next(t for t in ts if hot[t][0][3] - hot[t][0][1] > 100) - 3
            a, z = mid(hot[ts[0]]), mid(hot[ts[-1]])
            n = erupt - ts[0]
            e["bola"] += [[ts[0], a, 0, round((z - a) * 256 / n), 0, 0, n + 1, 0],
                          [erupt, z, 0, 0, 0, 0, 34, 0]]
        e["objeto"], e["parado"] = p["tick"], 1
        e["hit"] += [[t, dict(e["hit"][0][1])] for t in starts[1:]]
    for sid, t0, t1 in (("85", 34, 58), ("109", 40, 64)):   # Ya Otome: defensável
        e = out[sid]
        body = next(r[2] for r in reversed(e["box"]) if r[0] <= t0)
        e["box"] = sorted([r for r in e["box"] if not t0 <= r[0] <= t1] +
                          [[t0, [[12, -56, 52, -16]], body], [t1, [], body]])
        e["hit"][0][1]["defende"] = 1
    e = out["108"]
    e["hit"] += [[t, dict(e["hit"][0][1])] for t in e["tiros"][:1]]
    e["bola"] = [[t, 48, 0, 745, 0, 0, 60, 0] for t in [e["objeto"]] + e["tiros"][:1]]


def joe(out, _an, _spr, tl):
    """Hurricane Upper forte: dois furacões, o segundo derruba.  Screw Upper: o
    furacão fica parado, cresce e anda devagar; quem bate a cada volta são as
    caixas do roteiro, o objeto é só o desenho."""
    pes = 46                                # origem do desenho sobre o chão
    e = out["65"]
    a, b = (h[1]["dano"] for h in e["hit"][:2])
    e.pop("proj")
    e["bola"] = [[19, 48, pes, 1792, 0, a, 11, 0], [41, 48, pes, 1792, 0, 128 + b, 14, 0]]
    e["objeto"] = 19
    for g in tl:
        if g["golpe"] != "screw_upper" or g["ex"]:
            continue
        src = f"screw_upper/{g['btn']}/{g['nivel']}"
        e = next((v for v in out.values() if v["src"] == src), None)
        if e is None:
            continue
        w = g["whiff"]
        rows = [r for o in w["objs"] for r in o["rows"] if r[5]]
        e.pop("proj", None)
        far = {r[0]: r[3] for r in rows}
        if g["nivel"] == "SDM":             # um ramo só; ao acertar ele freia
            fim = e["parts"][0][1]
            for (_t, h), row in zip(e["hit"], enumerate(g["hit"]["hits"])):
                h["t"] = row[1][0] + row[0]
            e["hit"] = [[h.pop("t"), h] for _t, h in e["hit"]]
            for k in ("spr", "box", "vx", "vy"):
                e[k] = [r for r in e[k] if r[0] < fim]
            e.update(n=fim, tot=fim, parts=[[0, fim]])
            for k in ("arms", "land"):
                e[k] = []
            slow = {r[0]: r[3] for o in g["hit"]["objs"] for r in o["rows"] if r[5]}
            for t in sorted(far):
                if 60 < t <= 101:
                    far[t] = slow.get(t, far[t - 1])
                elif t > 101:
                    far[t] = far[t - 1] + 4
        body = lambda t: next((r[2] for r in reversed(e["box"]) if r[0] <= t), [])
        n = len(e["hit"])                   # cada acerto atrasa o relógio 1 tick
        x = {t: v - w["x"][t] for t, v in far.items()}
        end = max(x) + n
        box = [r for r in e["box"] if r[0] < min(x)]
        for t in range(min(x), end + 1):
            r = next(q for q in rows if q[0] == min(t, max(x)))
            up = w["y"][min(t, w["n"] - 1)]     # no MAX o Joe pula e o tornado fica
            hot = [[x[r[0]] - q[1] - q[3], q[2] - q[4] + up, x[r[0]] - q[1] + q[3], q[2] + q[4] + up]
                   for q in r[5] if q[0] != 61]
            box.append([t, hot, body(t)])
        box.append([end + 1, [], body(end + 1)])
        box += [[r[0], [], r[2]] for r in e["box"] if r[0] > end + 1]
        e["box"] = [r for i, r in enumerate(box) if not i or r[1:] != box[i - 1][1:]]
        t0, t1, t2 = min(x), 60, max(x)
        if g["nivel"] == "DM":              # de perto já bate no furacão pequeno
            for h, t in zip(e["hit"], (t0, 62, 71, 81, 91, 101)):
                h[0] = t
        for _t, h in e["hit"]:
            h.pop("obj", None)
        e["hit"][0][0] = t0
        e["hit"][0][1]["st"] = max(34, e["hit"][0][1]["st"])    # até o tornado crescer
        vx = round((far[t2] - far[t1]) * 256 / (t2 - t1))
        e["objeto"], e["parado"] = t0, 1
        e["bola"] = [[t0, x[t0] + 6, pes, 0, 0, 0, t1 - t0 + 2, 0],
                     [t1, x[t1] + 34, pes, vx, 0, 0, end - t1, 128]]


def king(out, _an, _spr, _tl):
    """214+soco é o Surprise Rose do arcade (na origem só mudava o comando).
    104: chute saltado (700).  113: as quatro cambalhotas do Silent Flash MAX,
    cada uma com o seu chute.  87: Surprise Rose MAX (3500 e 3540): sobe com o
    rival, chuta no ar e termina de calcanhar."""
    A = air("assets/characters/KING/King.air")
    for sid, old, b in (("52", "107", "A"), ("53", "58", "C")):
        e = copy.deepcopy(out[old])
        e.pop("liga", None)
        e["src"] = f"surprise_rose_214/{b}"
        out[sid] = e

    r = Reel(A)
    r.play(700, 29)
    for row in r.box:
        row[1] = [[4, -70, 62, -14]] if 18 <= row[0] < 25 else []
    r.play(705)
    vx = [[2, 1280], [5, 1024], [12, 768], [20, 512], [29, 0]]
    out["104"] = r.entry("chute_saltado", 62, vx=vx, vy=[[4, -499, 38]], land=[29],
                         hit=[[next(b[0] for b in r.box if b[1]),
                               line(15, 22, 900, stop=11)]])
    out["104"]["hit"][0][1]["slide"] = 12

    src = out["110"]
    e = {k: copy.deepcopy(v) for k, v in src.items() if k not in ("liga", "escuta", "total")}
    n = src["n"]
    for k in ("spr", "box", "vx", "vy"):
        e[k] = [x for x in e[k] if x[0] < n]
    e["hit"] = [x for x in e["hit"] if x[0] < n][:4]
    for (_t, h), d in zip(e["hit"], (22, 22, 22, 28)):
        h["dano"] = d
    e["hit"][-1][1].update(vx=1024, vy=-1910, slide=0, st=80, fall=1)
    e.update(src="dragooner/SDM", tot=n, parts=[[0, n]], arms=[], land=[], ganho=[-2000, 47])
    out["113"] = e

    base, r = out["107"], Reel(A)
    r.spr, r.box = [[0, 40, 0, -5, -3, 0], [3, 1200, 0, -4, -3, 0]], [[0, [], [[-16, -104, 12, 0]]]]
    r.t = 20
    a = r.copy(base, 0, base["n"])
    n = r.t
    mv = {k: [[a + x[0], *x[1:]] for x in base[k] if x[0] < base["n"]] for k in ("vx", "vy")}
    land = [a + t for t in base["land"] if t < base["n"]]
    hits = [[a + base["hit"][0][0], line(6, 60, stop=10)]]
    first = hits[0][0]
    kick = lambda i, j, d, atk=0: (r.spr.append([r.t, i, j, -4, -3, 0]),
                                   strike.append((r.t, atk)) if atk else None,
                                   setattr(r, "t", r.t + d))
    strike = []
    for j in (2, 3, 4, 5):                  # sobe com ele
        kick(1200, j, 3)
    for turn in range(3):
        for j, atk in ((1, 4), (2, 0), (0, 0), (3, 4), (4, 0), (0, 0)):
            kick(1210, j, 3, atk)
        for j, atk in ((2, 4), (3, 0), (4, 0), (5, 0)):
            kick(1200, j, 3, atk)
    kick(1200, 1, 6)
    kick(1200, 2, 4, 14)                    # joelhada
    for j in (3, 4, 5):
        kick(1200, j, 4)
    end = r.t
    kick(1210, 0, 2)
    kick(1210, 1, 3, 15)                    # calcanhar
    kick(1210, 2, 12)
    down = r.t
    for g, j, d in ((710, 5, 5), (11, 1, 7), (4000, 0, 3)):
        kick(g, j, d)
    body = [[-24, -88, 24, -24]]
    r.box.append([n, [], body])
    for t, d in strike:
        last = t > end
        r.box += [[t, [[-20, -120, 90, 30]], body], [t + 1, [], body]]
        hits.append([t, line(d, 80 if last else 60, 1229 if last else 0,
                             -1536 if last else 0, int(last), 14 if d > 4 else 5)])
    r.box.append([down, [], [[-24, -80, 16, 0]]])
    poses = [31, 34]
    hold = [[n, 34, 6, 31], [n + 6, 34, 26, 31]]
    hold += [[t, 34, 40, poses[i % 2]] for i, (t, _d) in enumerate(strike[:-1])]
    hold.append([strike[-1][0]])
    out["87"] = r.entry(
        "surprise_rose_max/DM", -1000, n=n, parts=[[0, n], [n, r.t]],
        arms=[[0, first, "c", 1]], vx=mv["vx"] + [[n, 0]], hit=hits, preso=hold,
        vy=mv["vy"] + [[n, -1100, 0], [n + 9, 0, 0], [strike[-1][0], 0, 150]],
        land=land + [down])


def mai(out, _an, _spr, _tl):
    """Musasabi no Mai do chão: salta até a borda da tela e, com o soco ainda
    apertado no tick 32, mergulha como na versão aérea; solto, só cai.
    Toki Tsubute (108, só do port): agarra no ar, senta no rival e desce."""
    for sid, dive, b in (("107", "54", "A"), ("49", "51", "C")):
        e, new = out[sid], copy.deepcopy(out[dive])
        e["vx"] = [[1, -2048], [26, 0]]
        a, end = new["parts"][0]            # mais alto: a queda dura mais
        more = 14
        for k in ("spr", "box", "vx", "vy", "land", "hit"):
            for r in new[k]:
                if k == "land":
                    continue
                if r[0] >= end:
                    r[0] += more
        new["land"] = [t + more for t in new["land"]]
        new["parts"] = [[a, end + more], [end + more, new["parts"][1][1] + more]]
        k0, _t = splice(e, new, 16)
        e["escuta"] = [[32, 33, [[f"segurar {b}", 0, 0, k0]]]]

    A = air("assets/characters/Mai-KOF98/Mai.air")
    r = Reel(A)
    r.play(1043, 60)
    for row in r.box:
        row[1] = [[0, -90, 36, 0]] if 0 < row[0] < 12 else []
    r.box.insert(-1, [12, [], r.box[-1][2]]) if r.box[-1][0] < 12 else None
    r.box.sort(key=lambda x: x[0])
    n = r.t
    r.spr.append([n, 10, 0, -1, -1, 0])     # pousou sem ninguém
    r.box.append([n, [], [[-20, -56, 20, 0]]])
    r.t += 7
    c = r.t
    r.play(1050, 50, atk=False)
    d = r.t
    r.play(1051, 35, atk=False)
    r.spr.append([r.t, 10, 0, -1, -1, 0])
    r.t += 4
    # no tick em que a linha do impacto rearma o golpe; antes disso não conta
    r.box = [b for b in r.box if not d + 1 <= b[0] < d + 4]
    r.box += [[d + 1, [[-40, -60, 40, 8]], []], [d + 4, [], []]]
    r.box.sort(key=lambda x: x[0])
    hold = [[c, 0, 10, 34], [c + 11, 20, 60, 40], [c + 24, 20, 50, 40], [c + 28, 20, 40, 40],
            [c + 32, 20, 30, 40], [d, 20, 14, 40], [d + 1], [d + 1, 20, 0, 41]]
    out["108"] = r.entry(
        "toki_tsubute", 0, n=n, ar=1, g=132,
        parts=[[0, n], [n, c], [c, d], [d, r.t]],
        arms=[[0, 0, "l", 1], [0, 1, "g", 2], [2, 0, "l", 3]],
        vx=[[1, 0], [c, 0]], vy=[[1, 0, 132], [c, 0, 0], [c + 20, 640, 26]],
        land=[n, d], preso=hold,
        hit=[[1, dict(line(0, 60, stop=1), agarra=1)], [d + 1, line(32, 73, 731, -1663, 1)]])


def mary(out, _an, _spr, _tl):
    """M. Infinity Rose (3060 -> 3065 -> 3066, só do port): tesoura rasteira,
    quatro arremessos, a investida que alcança o rival na queda, as passagens
    de um lado para o outro e os chutes subindo."""
    # Head Buster: o rival sai solto no tick do contato, a 93 px, acima do que
    # uma caixa alcança
    e = out["51"]
    e["preso"][-1][2] = 60
    for r in e["box"]:
        if r[1]:
            r[1] = [[-120, -127, 10, -20]]
    A = air("assets/characters/bluemary-kofa/mary.air")
    r = Reel(A)
    r.play(3060, 90)
    n = r.t
    vx = [[1, 0], [41, 2560], [57, 1600], [60, 1170], [64, 770], [68, 500], [71, 0]]
    vy = [[41, -880, 112]]
    big = [[-70, -110, 110, 10]]
    hits, hold = [[next(b[0] for b in r.box if b[1]), line(1, 60, stop=6)]], []
    a = r.t
    el = [a]
    for f in A[3061]:
        el.append(el[-1] + f[4])
    r.play(3061, 279 + 9)                   # até a investida acertar
    at = lambda k: el[k - 1]                # começo do quadro k do original
    vx.append([a, 0])
    for k, x, y, pose in ((1, 40, 0, 31), (5, 68, 65, 31), (6, 22, 76, 40), (7, -9, 66, 40),
                          (8, -15, 38, 40), (9, 24, 6, 40), (10, 64, 0, 41),
                          (18, 2, 7, 40), (19, -20, 0, 41), (28, -36, 0, 41),
                          (35, 17, 62, 40), (36, 16, 54, 40), (37, 39, 79, 40)):
        hold.append([at(k), x, y, pose])
    for k, d in ((15, 6), (24, 6), (33, 6), (38, 6)):
        hits.append([at(k), line(d, 60)])   # sem pausa: deitado
    dash = at(49)                           # sobe, cai e a investida o alcança
    top = dash + 7 - at(39)
    for t in range(0, top - 1, 2):
        hold.append([at(39) + t, 39 + t // 3, max(0, round(79 + 3.6 * t - .1 * t * t)), 40])
    hold += [[dash + 5, 39 + top // 3, 0, 31], [dash + 6]]     # em pé e solto
    hits.append([dash + 7, line(3, 60, stop=4)])
    vx.append([dash, 2048])

    b = r.t                                 # 3066: passa por ele três vezes
    r.play(3062, 102, atk=False)
    vx += [[b, 1200], [b + 19, -1280], [b + 43, 1280], [b + 67, -1280], [b + 91, 1280],
           [b + 96, 0]]
    for t in (27, 51, 75):
        hits.append([b + t, line(2, 60, stop=2)])
    c = r.t
    r.spr = [x for x in r.spr if x[0] < c]
    k = next(i for i, f in enumerate(A[3062]) if sum(g[4] for g in A[3062][:i]) == 102)
    t = c
    for f in A[3062][k:]:
        r.spr.append([t, *f[:4], f[5]])
        t += f[4]
    up = b + 141
    land = up + 40
    r.t = land
    hold += [[c, 34, 0, 31], [b + 131, 34, 0, 34]]
    hold += [[up + d, 36, y, 40] for d, y in ((0, 10), (3, 24), (6, 38), (9, 50))]
    hold.append([b + 153])
    for t, d in ((102, 3), (135, 3), (141, 4), (148, 4)):
        hits.append([b + t, line(d, 60, stop=5)])
    hits.append([b + 153, line(5, 80, 700, -1400, 1, 12)])
    vx += [[up, 512], [land, 0]]
    vy += [[up, -2192, 112]]
    for g, i, d in ((1151, 0, 4), (1151, 1, 7), (260, 8, 4)):
        r.spr.append([r.t, g, i, -4, -3, 0])
        r.t += d
    body = [[-18, -74, 19, 0]]
    r.box = [x for x in r.box if x[0] < a] + [[a, [], body]]
    for t, _h in hits[1:]:
        r.box += [[t, big, body], [t + 1, [], body]]
    out["87"] = r.entry(
        "infinity_rose/SDM", -2000, n=n, parts=[[0, n], [n, r.t]],
        arms=[[0, hits[0][0], "g", 1]], vx=vx, vy=vy, land=[57, land],
        hit=hits, preso=hold)


def ralf(out, _an, _spr, _tl):
    """Kyuukouka Bakudan Punch: no arcade o soco da queda tem o seu próprio
    acerto (ids 31 e 33), mais forte que o da subida."""
    for sid, like, dano in (("53", "54", 25), ("55", "64", 33)):
        e = out[sid]
        up = e["hit"][0][0]
        t = next(b[0] for b in e["box"] if b[0] > up + 8 and b[1])
        h = copy.deepcopy(out[like]["hit"][-1][1])
        h["dano"] = dano
        e["hit"].append([t, h])


def robert(out, _an, _spr, _tl):
    """Muei Senpuu Kyaku MAX (3250 -> 3255 -> 3256, só do port): chute de
    entrada, chute subindo, doze voltas no ar e o chute final."""
    A = air("assets/characters/Robert-KOF98/Robert.air")
    r = Reel(A)
    r.play(3250)
    first = next(b[0] for b in r.box if b[1])
    n0 = r.t                                # errou: o salto da origem (3251)
    r.play(3251, 23, atk=False)
    fall = r.t
    r.play(3252)
    n = r.t
    a = r.play(3255)
    b = r.t
    r.play(3256, 29, atk=False)             # 3251,5 / 3251,6 / 3200,0
    c = r.t
    hits = [[first, line(10, 60, stop=8)],
            [a + 8, line(10, 60, stop=8)]]
    kick = [[-24, -88, 87, -5]]
    body = A[3256][3][7]
    for k in range(12):                     # uma volta a cada 6 ticks
        t = c + 6 * k
        for i, f in enumerate(A[3256][3:6]):
            r.spr.append([t + 2 * i, *f[:4], f[5]])
        r.box += [[t, [], body], [t + 2, kick, body], [t + 4, [], body]]
        hits.append([t + 2, line(4, 60, stop=2)])
    r.t = d = c + 72
    for f in A[3256][-4:]:                  # 1200,9 / 1200,10 / 3251,7 / 3251,8
        r.spr.append([r.t, *f[:4], f[5]])
        r.box.append([r.t, [[-8, -100, 95, -30]] if f[6] else [], f[7]])
        if f[6]:
            hits.append([r.t, line(29, 96, 528, -3157, 1, 20)])
        r.t += f[4]
    land = r.t
    r.play(3252)
    out["65"] = r.entry(
        "muei_senpuu_kyaku/SDM", -3000, n=n, parts=[[0, n], [n, r.t]],
        arms=[[0, first, "c", 1]],
        vx=[[1, 0], [33, 2048], [38, 0], [n0, 256], [fall, 0], [a, 256], [b, 0],
            [c, 160], [d, 0], [land, 0]],
        vy=[[n0, -1472, 128], [a, -280, 12], [b, 0, 0], [d + 2, 0, 11]],
        land=[fall, land], hit=hits)


def leona(out, _an, _spr, tl):
    """As lâminas da Leona: no arcade são objetos, desenhados por `bola` sem
    dano; quem bate são as caixas do corpo.  +46 = do chão ao meio do desenho.
    O disco do I-Slasher vai até a frente e volta.  52 e 53: X-Calibur no ar
    (só do port): solta o X para baixo e recua."""
    pes = 46
    def fx(sid, *rows):
        out[sid].update(bola=[list(r) for r in rows], projde=50)
        out[sid].pop("objeto", None)
    for b in out["85"], out["86"]:
        for r in b["box"]:
            if r[1] == [[0, -90, 36, 0]]:
                r[1] = [[20, -92, 60, -60], [0, -90, 36, 0]]
    fx("48", (3, 0, pes, 0, 0, 0, 16, 0))
    fx("49", (5, 0, pes, 0, 0, 0, 16, 0))
    fx("58", (30, 6, pes, 448, 0, 0, 16, 0))
    fx("68", (31, 3, pes, 320, 0, 0, 16, 0), (110, 0, pes, 1080, -2100, 0, 15, 4))
    for sid in ("108", "109"):              # h 45 do arcade = tick 119
        fx(sid, (119, 5, 40, 1459, 1459, 0, 14, 0))
    for sid in ("54", "55"):
        t = out[sid]["objeto"]
        far = lambda dt, *v: (t + dt, *v, 0, 90, 128)
        fx(sid, (t, 4, 122, 1057, 0, 0, 90, 0), far(23, 99, 122, 563, -136),
           far(38, 132, 130, 208, -128), far(54, 145, 138, -192, -128),
           far(70, 133, 146, -608, -96), far(86, 95, 152, -1024, 290),
           (t + 107, 0, 0, 0, 0, 0, 0, 0))
    for sid in ("85", "86"):
        e = out[sid]
        fx(sid, (e["parts"][3][0] + 1, 0, pes, 0, 0, 0, 45, 0))
    for sid in ("87", "88"):                # a mão cravada solta faíscas
        a = out[sid]["parts"][1][0] + 16
        fx(sid, (a, 36, 50, 0, 0, 0, 120, 0), (a + 119, 36, 50, 0, 0, 0, 112, 0))

    A = air("assets/characters/Leona-KOF98/98Leona.air.orig")
    for sid, a, dano in (("52", 1200, 18), ("53", 1201, 22)):
        r = Reel(A)
        r.play(a, 60, atk=False)
        t = sum(f[4] for f in A[a][:4])
        body = lambda k: next(b[2] for b in reversed(r.box) if b[0] <= k)
        rows = []
        for k in range(14):                 # o X desce, ela sobe
            x, y = round(8.5 * k), round(11.5 * k - .225 * k * k)
            rows.append([t + k, [[-10 + x, -80 + y, 48 + x, -10 + y]], body(t + k)])
        rows.append([t + 14, [], body(t + 14)])
        r.box = sorted([b for b in r.box if not t <= b[0] <= t + 14] + rows,
                       key=lambda b: b[0])
        n = r.t
        r.spr.append([n, 11, 1, -6, -5, 0])
        r.box.append([n, [], [[-24, -56, 16, 0]]])
        r.t += 6
        out[sid] = r.entry(
            f"x_calibur_no_ar/{'BD'[sid == '53']}", 0, n=n, ar=1, g=115,
            parts=[[0, n], [n, r.t]], arms=[[0, 0, "l", 1]], land=[n],
            vx=[[1, 0], [t, -1024], [n, 0]], vy=[[1, 0, 0], [t, -1792, 115]],
            hit=[[t, line(dano, 69, 1032, -1910, 1, 3)]])
        fx(sid, (t, 0, pes, 1152, 1152, 0, 14, 0))


def rugal(out, _an, _spr, _tl):
    """Gigatech Pressure MAX: na segunda corrida ele vira para o outro lado.
    Dead End Screamer: desenhos próprios do giro (o casador achou iguais em
    outros golpes).  Gravity Smash (60): a esfera se forma sobre ele, já
    batendo de perto, e só depois sai voando."""
    e = out["87"]
    e["vira"] = [178]
    for r in e["preso"]:
        if r[0] >= 178 and len(r) > 1:
            r[1] = -r[1]
    for r in e["box"]:
        if r[0] >= 178:
            r[1:] = [[[-x1, a, -x0, b] for x0, a, x1, b in p] for p in r[1:]]
    for t, r in e["hit"]:
        if t >= 178:
            r["vx"] = -r["vx"]
    own = {(120, 1): 10, (210, 0): 11, (210, 1): 12, (210, 2): 13, (210, 3): 14,
           (1600, 16): 23, (1600, 15): 16}
    for sid in ("88", "89", "56"):
        e = out[sid]
        for r in e["spr"]:
            if r[0] >= e["parts"][1][0] and tuple(r[1:3]) in own:
                r[1:4] = [3102, own[tuple(r[1:3])], 0]
            elif r[1:3] == [160, 4]:
                r[1:5] = [1000, 11, 0, 0]

    A = air("assets/characters/Rugal-KOF98/Rugal.air.orig")
    r = Reel(A)
    r.play(1500, atk=False)
    r.play(1501, atk=False)
    n, t = r.t, 17
    body = lambda k: next(b[2] for b in reversed(r.box) if b[0] <= k)
    r.box = sorted([b for b in r.box if not t <= b[0] <= 31]
                   + [[t, [], body(t)]],
                   key=lambda b: b[0])
    out["60"] = r.entry("gravity_smash/A", 0,
                        hit=[[t, line(23, 87, 564, -1910, 1, 3)]],
                        bola=[[8, -7, 80, 0, 0, 0, 8, 0],
                              # varre a frente dele uma vez e para no lugar
                              [t, 25, 60, -44 * 256, 0, 23 + 128, 100, 4],
                              [t + 1, -19, 60, 0, 0, 23 + 128, 99, 128 + 4],
                              [32, -8, 60, 1024, 0, 23 + 128, 78, 128 + 4]])

    # Eye Beam (82, 1700 -> 1702): o estado 82 não tem caixa própria
    # no motor; o raio varre a tela num tick e fica parado
    r = Reel(A)
    r.play(1700, 9, atk=False)
    r.play(1702, atk=False)
    n, t = r.t, 16
    r.box = sorted([b for b in r.box if not t <= b[0] <= t + 6]
                   + [[t, [], body(t)]],
                   key=lambda b: b[0])
    out["82"] = r.entry("eye_beam", 0, hit=[[t, line(23, 69, 1032, -1910, 1, 3)]],
                        bola=[[t, 22, 60, 100 * 256, 0, 23 + 128, 12, 2],
                              [t + 1, 122, 60, 0, 0, 0, 11, 128 + 2]])
    # Dark Barrier: a barreira (as caixas já são do corpo)
    for sid in ("54", "55"):
        out[sid].update(bola=[[out[sid]["objeto"] - 6, 72, 46, 0, 0, 0, 44, 0]],
                        projde=60)


# Onde pôr o desenho que o port usa em cada cena: (x, altura) do ponto do objeto,
# None = o x medido.  Altura 46 = a do próprio desenho, tirado com o chão junto.
STAGED = {
    ("mai", "ryu_en_bu"): (0, 46), ("andy", "hishou_ryuusei_ken"): (70, 34),
    ("robert", "ryuu_geki_ken"): (66, 37), ("shermie", "ankoku_raikou_ken_orochi"): (64, 46),
    ("chin", "kisui_shuu"): (64, 78), ("heavyd", "d_magnum"): (132, 72),
    ("leona", "voltaic_launcher"): (48, 90), ("lucky", "hell_bound"): (None, 46),
    ("chris", "taiyou_o_iru_honoo_orochi"): (None, 48),
}


def caught(e, rows):
    """Gravity Smash de perto: a esfera na mão já derrubou o rival, e a solta
    se desfaz ali.  Uma cópia do fim do golpe, sem dano, para esse caso."""
    t0, (a, b) = e["hit"][0][0], e["parts"][0]
    at, d = e["tot"], e["tot"] - t0 - 1
    for key in ("spr", "box"):
        k = max(i for i, r in enumerate(e[key]) if r[0] <= t0 + 1)
        e[key] += [[max(at, r[0] + d), *copy.deepcopy(r[1:])]
                   for r in e[key][k:] if r[0] < b]
    for r in e["box"]:
        if r[0] >= at:
            r[1] = []
    for key in ("vx", "vy"):
        v = [r for r in e[key] if t0 < r[0] < b]
        if e[key] and not (v and v[0][0] == t0 + 1):
            e[key].append([at, 0, 0][:len(e[key][0])])
        e[key] += [[r[0] + d, *r[1:]] for r in v]
    e["land"] += [t + d for t in e["land"] if t0 < t < b]
    # a esfera estoura no rival: o que sobra dela some logo, sem atravessar
    e["bola"] = sorted(rows + [[r[0] + d, *r[1:5], 0, min(r[6], 8), *r[7:]] for r in rows
                               if t0 < r[0] <= t0 + 8])
    k = len(e["parts"])
    e["parts"].append([at, b + d])
    e["tot"] = b + d
    e["som"] = e.get("som", []) + [[k, t - t0 - 1, c] for p, t, c in e.get("som", ())
                                   if p == 0 and t > t0 - 100]
    old = e.get("arms", [])
    e["arms"] = old + [[0, t0, "c", k]] + [[k, r[1] + d, *r[2:]] if r[1] > t0 else
                                           [k, at, *r[2:]] for r in old if r[0] == 0]


# Projéteis curtos cuja caixa fica longe da origem do objeto: soltos na origem,
# nasciam no peito e paravam antes do alcance do arcade.  Altura do desenho.
SHORT = {"power_wave": 0, "hurricane_upper": 46, "ko_ou_ken": 46}


def reach(e):
    """O tiro curto como `bola`: sai do corpo e segue o meio da caixa do arcade
    até o fim do alcance."""
    p, h = e.pop("proj"), SHORT[e["src"].split("/")[0]]
    dano = e["hit"][0][1]["dano"] + 128 * bool(e["hit"][0][1]["fall"])
    t0, t1, vx = p["tick"], p["fim"], p["vx"]
    on = {t: round((b[0][0] + b[0][2]) / 2) for t, b in p["rows"]}
    tm = (t0 + t1) // 2
    x0 = min(40, on[t0])
    v = [round((on[tm] - x0) * 256 / (tm - t0)), round((on[t1] - on[tm]) * 256 / (t1 - tm))]
    e["bola"] = [[t0, x0, h, v[0], 0, dano, t1 - t0 + 1, 0],
                 [tm, on[tm], h, v[1], 0, dano, t1 - tm + 1, 128],
                 [t1 + 1, on[t1] + vx // 256, h, vx, 0, 0, e.pop("apaga")[1], 128]]
    e["objeto"] = t0


def scenery(c, out, tl):
    """Objetos do arcade que o port soltava como tiro.

    cena    chama, pilar ou esfera que fica no lugar (ou preso ao corpo): onde o
            desenho aparece e por quanto tempo; quem bate são as caixas do corpo.
            Linhas de `bola` com dano 0.
    apaga   tiro de curto alcance: o tick em que para de bater e o resto da vida
            do desenho dele.
    unico   não sai enquanto o projétil anterior estiver na tela."""
    one = set()
    for f in glob.glob(os.path.join(ROOT, f"decomp/kof98/{c}/*/*/dados.json")):
        with open(f) as fh:
            d = json.load(fh)
        if any("projétil único na tela" in (v.get("condicoes") or ())
               for v in d.get("versoes") or ()):
            one.add(f.split(os.sep)[-2])
    for e in out.values():
        if e["src"].split("/")[0] in one:
            e["unico"] = 1
    by = {}
    for g in tl:
        by.setdefault((g["golpe"], g["btn"], g["nivel"]), g)
    for e in out.values():
        q = (e["src"].split("/") + [None, None])[:3]
        if q[1] in ("DM", "SDM"):
            q = [q[0], None, q[1]]
        g = by.get(tuple(q))
        h = g and (g.get("whiff") or g.get("hit"))
        if not h or "bola" in e:
            continue
        obj = []
        for o in h["objs"]:
            on = [r for r in o["rows"] if r[5]]
            if on:
                obj.append((o["rows"], on))
        if not obj:
            continue
        X = lambda t: h["x"][min(t, len(h["x"]) - 1)]
        if e.get("parado") and "objeto" in e:
            rows, first = [], min(on[0][0] for _r, on in obj)

            def add(r, on, base):
                mid = on[0 if c in ("andy", "lucky") else len(on) // 2]
                bx = mid[5][-1]
                span = max(1, on[-1][0] - on[0][0])
                v = (on[-1][3] - on[0][3]) / span
                t0, t1 = r[0][0], r[-1][0]
                rows.append([max(1, base + t0), round(r[0][3] - X(t0) - bx[1]),
                             max(8, round(mid[4] - bx[2])), round(v * 256), 0, 0,
                             min(250, t1 - t0 + 1), 0])
            for r, on in obj:
                add(r, on, e["objeto"] - first)
            for t in e.get("tiros", ()):
                add(*obj[0], t - obj[0][1][0][0])
            at = STAGED.get((c, e["src"].split("/")[0]))
            rows.sort()
            if at:
                rows = [[r[0], r[1] if at[0] is None else at[0], at[1], *r[3:]]
                        for r in rows]
                rows = [r for r, n in zip(rows, rows[1:] + [None])
                        if not n or n[0] > r[0]]        # um objeto por lado
            e["cena"] = rows
            if e["src"].startswith("gravity_smash_omega"):
                # a esfera solta também bate; no salto ela desce a 3,9 px por tick
                dano = 128 + e["hit"][0][1]["dano"]
                for r in rows:
                    if abs(r[3]) >= 512:
                        r[2], r[5] = (130, dano) if e["ar"] else (64, dano)
                        r[4] = 993 * e["ar"]
                if len(e["parts"]) > 1:     # a segunda esfera é da continuação
                    a = next(p for p in e["parts"][1:] if p[0] <= e["tiros"][0] < p[1])[0]
                    rows[-1][0] = max(rows[-1][0], a + 1)
                e["bola"] = e.pop("cena")
                caught(e, rows)
        elif q[0] == "gou_ran_enpou" and "proj" in e:
            for _t, h in e["hit"]:
                h["obj"] = [0, 0]
            enpou(e, e["proj"]["tick"], -235 * (q[1] == "A" or e["src"].split("/")[1] == "A"),
                  sum(h["dano"] for _t, h in e["hit"]))
        elif "proj" in e and len(obj) == 1:
            r, on = obj[0]
            t = on[-1][0] + 1
            far = max(k[3] - min(b[1] - b[3] for b in k[5]) for k in on)
            if t < e["parts"][0][1] - 1 and far < 260:
                e["apaga"] = [t, max(1, min(250, r[-1][0] - on[-1][0]))]
                if e["src"].split("/")[0] in SHORT and "bola" not in e:
                    reach(e)


def orochichris(out, _an, _spr, _tl):
    """O SFF não tem os desenhos do arremesso com D: o de C sai nos dois."""
    out.pop("57", None)
    out["60"]["liga"]["btn"] = "CD"
    # aterrissagem: a silhueta casou com uma chama (20027,3) e com a cambalhota
    for e in out.values():
        for f in e["spr"]:
            if f[1:3] in ([20027, 3], [250, 2]):
                f[1:] = [11, 0, -9, -5, 0]


def orochishermie(out, _an, _spr, _tl):
    """Mugetsu no Raiun: uma nuvem por botão, a 64, 112, 160 ou 208 px
    (acao_e no golpe.c; 7/8 disso na tela do port); o raio é do objeto, longe demais para o corpo."""
    for k, (sid, b) in enumerate(((52, "A"), (53, "B"), (54, "C"), (55, "D"))):
        e = out[str(sid)] = copy.deepcopy(out["52"])
        t, h = e["hit"][0]
        e["liga"]["cmd"][1] = b
        e["box"] = [[r[0], [], r[2]] for r in e["box"]]
        x = (64 + 48 * k) * 7 // 8            # a nuvem, o raio e a nuvem de novo
        e["bola"] = [[t - 10, x, 80, 0, 0, 0, 12, 0], [t, x, 46, 0, 0, h["dano"], 8, 0],
                     [t + 8, x, 80, 0, 0, 0, 24, 0]]
        e.pop("cena", None)


def orochiyashiro(out, an, spr, _tl):
    """Kujiku Daichi: pula, agarra o rival na descida, monta nele a 36 px do
    chão e cai do outro lado; ele fica em pé, livre para apanhar.  Não tira
    vida (funções f0 a f6 no golpe.c)."""
    def act(e, t, n, dur=None):
        for f in an.get(21, n)["frames"]:
            m = spr.get(str(f["sprite"]))
            if m and m[5] >= .6:
                e["spr"].append([t, *m[:5]])
            t += dur or max(1, f["dur"])
        return t
    for sid, t0, fim, chao, v in (("51", 19, 35, 0x1F8, 768), ("53", 23, 43, 0x1F9, 1024)):
        e = out[sid]
        cut = lambda k: [r for r in e[k] if r[0] < min(fim, 33)]
        e["spr"], box = cut("spr"), cut("box")
        a = e["n"] = act(e, fim, chao)
        hurt = [[-14, -84, 14, 0]]
        k = max(i for i, r in enumerate(box) if r[0] <= t0)
        e["box"] = [[r[0], [], r[2]] for r in box[:k + (box[k][0] < t0)]] + \
            [[t0, [[-44, -110, 64, 40]], box[k][2]], [fim, [], hurt], [a, [], hurt]]
        solta = act(e, a, 0x1FA, 4)
        t = act(e, solta, 0x1FB, 3)
        e["vx"] = [[3, v], [fim, 0], [a, 0], [solta, 4096], [solta + 1, 0],
                   [solta + 5, 12288], [solta + 6, 0]]
        e["vy"] = [[3, -2048 if sid == "51" else -2560, 128], [a, -9216, 0], [a + 1, 0, 0]]
        e["land"] = [fim, a, solta]
        e["hit"] = [[t0, dict(line(0, 60, stop=1), agarra=1, ar=0)]]
        e["parts"] = [[0, a], [a, t]]
        e["arms"] = [[0, t0, "g", 1]]
        e["preso"] = [[a, 0, 0, 31], [solta, -32, 0, 31], [solta + 1]]
        e["som"] = [r for r in e.get("som", ()) if r[0] or r[1] < 30] + \
            [[1, r[1] - 33 - 3 * (sid == "53"), r[2]] for r in e.get("som", ())
             if not r[0] and r[1] >= 30]
        e["tot"] = t
        for k in ("grab", "pega", "tiros"):
            e.pop(k, None)
    for sid in ("85", "86"):                # solto alto demais, o último erra
        out[sid]["preso"][-3] = [282, 20, 40, 40]
        out[sid]["preso"][-1] = [286, 37, 48, 40]
    for sid in ("48", "49"):                # 16 de 103, no fim do agarrão
        out[sid]["total"] = 31
    # golpes que só o pacote do port tem, com comando próprio
    for sid, src in (("52", "53"), ("56", "87"), ("57", "88"), ("58", "88"), ("59", "87")):
        out[sid] = copy.deepcopy(out[src])
        out[sid]["liga"].pop("cmd", None)


# Sons que a sonda não gravou: [parte, tick, código].  Billy 48 e Heidern 55/56
# são do arcade e só soam quando o contra-ataque pega; o X-Calibur no ar da Leona
# e o Toki Tsubute da Mai são do port, com os sons de golpes parecidos delas.
KILLING = [[1, 15, 0], [1, 25, 0x1D8D], [1, 62, 0x1D1C]]
SOM = {("billy", "48"): [[1, 0, 0x1EF7], [1, 0, 0x1A72]],
       ("heidern", "55"): KILLING, ("heidern", "56"): KILLING,
       ("leona", "52"): [[0, 0, 0x1AC6], [0, 11, 0x1A53]],
       ("leona", "53"): [[0, 0, 0x1AC6], [0, 17, 0x1A53]],
       ("mai", "108"): [[0, 0, 0x1A80], [1, 0, 0x1A25], [2, 0, 0x1B1C], [3, 0, 0x1A92]]}


def sounds(c, out):
    for (who, sid), rows in SOM.items():
        if who == c:
            out[sid]["som"] = copy.deepcopy(rows)


EXTRA = {"orochichris": orochichris, "orochishermie": orochishermie,
         "orochiyashiro": orochiyashiro, "rugal": rugal, "yamazaki": yamazaki, "yashiro": yashiro, "shermie": shermie, "robert": robert, "ralf": ralf, "leona": leona, "mary": mary, "mai": mai, "king": king, "joe": joe, "iori": iori, "heavyd": heavyd, "choi": choi, "chris": chris, "brian": brian, "benimaru": benimaru, "billy": billy, "athena": athena,
         "chin": chin, "chizuru": chizuru}
