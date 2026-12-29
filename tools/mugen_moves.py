"""Golpes de Geese, Krauser, Mr. Big, Kasumi, M. Bison, Yuki, John, Duck King
e Eiji refeitos em ticks a partir dos arquivos MUGEN deles (nenhum está no
arcade do KOF'98).

Grava tools/mugen_moves.json no formato de tools/arcade_moves.json;
arcade_moves.table() junta os dois.  `Mv.state` toca um estado do CNS e tira
dele as velocidades, os sons, os acertos e a posição do rival preso.  Aqui só
fica escrito à mão o que o CNS não diz: o encadeamento dos estados, os
objetos (`bola`) e as poses do rival.

    python3 tools/mugen_moves.py
"""
import json
import math
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools", "kof98_re"))
from port_only import Reel, air, line                           # noqa: E402

OUT = os.environ.get("MUGEN_OUT") or os.path.join(ROOT, "tools", "mugen_moves.json")
FILES = {"krauser": ("Krauser-KOF98", "Krauser", "Krauser_SNES"),
         "geese": ("Geese-KOF98", "Geese", "Geese_SNES"),
         "mrbig": ("MrBig-KOF98", "Big", "Mrbig_SNES"),
         "kasumi": ("Kasumi-KOF98", "Kasumi", "Kasumi_SNES"),
         "vega": ("Vega-KOF98", "Vega", "Vega_SNES"),
         "yuki": ("Yuki-CvSE", "yuki_kushinada", "Yuki_SNES"),
         "john": ("John-KOF98", "John", "John_SNES"),
         "duckking": ("DUCK", "Duck_XI", "Duckking_SNES"),
         "eiji": ("Eiji-KOF98", "Eiji", "Eiji_SNES")}
LIFE = 200 / 104        # vida do port por ponto de dano da origem
# A Yuki tem 1000 de vida, e os HitDef dela não têm a escala fvar(7): é o
# fator com que build_fight normaliza os outros golpes dela.  O Duck King tem
# 1500: o fator é o que os especiais dele já usavam (107 -> 23).
SCALE = {"yuki": .36, "duckking": .215}
BIG = [-80, -140, 80, 8]        # caixa que sempre alcança o rival preso
DM, SDM = -1000, -3000


def load_cns(path):
    """{estado: (parâmetros do Statedef, [(tipo, parâmetros, {n: [gatilhos]})])}"""
    out, cur = {}, None
    for ln in open(os.path.join(ROOT, path), errors="ignore"):
        ln = ln.split(";")[0].strip()
        m = re.match(r"\[\s*(\w+)\s*(-?\d+)?", ln)
        if m:
            kind = m.group(1).lower()
            if kind == "statedef":
                cur = {}
                here = out.setdefault(int(m.group(2)), (cur, []))
            elif kind == "state" and out:
                cur = {"trig": {}}
                here[1].append(cur)
            else:
                cur = None
            continue
        if cur is None or "=" not in ln:
            continue
        k, v = (s.strip() for s in ln.split("=", 1))
        k = k.lower()
        if k.startswith("trigger"):
            cur["trig"].setdefault(k[7:], []).append(v)
        else:
            cur.setdefault(k, v)
    return out


def _split(v):
    """Separa na vírgula de fora dos parênteses."""
    out, depth = [""], 0
    for ch in v:
        depth += (ch == "(") - (ch == ")")
        if ch == "," and not depth:
            out.append("")
        else:
            out[-1] += ch
    return out


class Mv(Reel):
    def __init__(self, name):
        d, a, c = FILES[name]
        base = f"assets/characters/{d}/"
        orig = os.path.join(ROOT, base + a + ".air.orig")
        super().__init__(air(base + a + (".air.orig" if os.path.exists(orig) else ".air")))
        self.k = SCALE.get(name, 1)
        self.cns = _cns.setdefault(name, None) or load_cns(base + c + ".cns")
        _cns[name] = self.cns
        self.vx, self.vy, self.land, self.snd, self.hit, self.hold = \
            [], [], [], [], [], []
        self.y, self.x, self.vel = 0.0, 0.0, [0.0, 0.0]
        self.ys, self.xs = {}, {}
        self.fresh = 0          # acertos antes do último VarSet de var(23)

    # -- expressões -------------------------------------------------------
    def _eval(self, src, env):
        s = re.sub(r"\s+", "", src.lower())
        s = re.sub(r"var\(28\):=\d+|var\(16\):=\(var\(16\)\+1\)", "1", s)
        s = re.sub(r"\b(root|parent),|\benemy,(?=backedge)", "", s)
        s = re.sub(r"const\([\w.]+\)", "100", s)
        s = re.sub(r"\bfvar\((\d+)\)", r"FV(\1)", s)
        s = re.sub(r"\bvar\((\d+)\)", r"V(\1)", s)
        s = re.sub(r"helper\(\d+\)", "0", s)
        s = re.sub(r"numtarget\(\d+\)", "0", s)
        s = re.sub(r"(\w+)(!?)=\[(-?\d+),(-?\d+)\]",
                   lambda m: f"({'not ' * bool(m[2])}{m[3]}<={m[1]}<={m[4]})", s)
        s = re.sub(r"\(0,v\(0\)\)", "0", s, flags=re.I)
        s = re.sub(r"animelem=(\d+),([<>=!]*)(-?\d+)",
                   lambda m: f"(AET({m[1]}){m[2] if m[2] not in ('', '=') else '=='}{m[3]})", s)
        s = re.sub(r"animelem=(\d+)", r"(AET(\1)==0)", s)
        s = re.sub(r"animelemtime\(", "AET(", s)
        s = re.sub(r"\btime=\[(\d+),(\d+)\]", r"(\1<=time<=\2)", s)
        s = s.replace("&&", " and ").replace("||", " or ")
        s = re.sub(r"!(?!=)", " not ", s)
        s = re.sub(r"(?<![<>=!])=(?!=)", "==", s)
        return eval(s, {"__builtins__": {}}, env)      # noqa: S307

    def _on(self, c, env, st):
        """O controlador dispara neste tick?"""
        t = c["trig"]
        try:
            if not all(self._eval(v, env) for v in t.get("all", ())):
                return False
        except Exception as ex:
            self._warn(st, c, ex)
            return False
        k = 1
        while str(k) in t:
            try:
                if all(self._eval(v, env) for v in t[str(k)]):
                    return True
            except Exception as ex:
                self._warn(st, c, ex)
            k += 1
        return False

    def _warn(self, st, c, ex):
        if (st, id(c)) not in _seen:
            _seen.add((st, id(c)))
            print(f"  {st} {c.get('type')}: {ex} em {c['trig']}")

    # -- um estado --------------------------------------------------------
    def state(self, n, ticks=None, atk=True, anim=None, hits=True, pose=None,
              var=None, until=None, start=0, push=None):
        """Toca o estado; devolve o tick em que começa.

        ticks   duração (a animação repete); until(self) encerra antes.
        pose    {elemento: pose do rival preso}; liga os TargetBind.
        hits    os HitDef viram acertos.
        start   tick da animação em que o estado entra (sem ChangeAnim).
        push    {tick: (x, y)} somados ao passo (BindToTarget)."""
        head, ctrls = self.cns[n]
        a = anim or int(re.match(r"\d+", head.get("anim", str(n)))[0])
        fr = self.acts[a]
        at, t = [], 0
        for f in fr:
            at.append(t)
            t += max(0, f[4])
        ticks = ticks or t - start
        t0 = self.t
        stay = until is not None and ticks > t      # espera o chão no último quadro
        self.play(a, t if stay else ticks + start, atk)
        if start:
            for rows in (self.spr, self.box):
                new = [r for r in rows if r[0] >= t0]
                k = max(i for i, r in enumerate(new) if r[0] <= t0 + start)
                rows[:] = [r for r in rows if r[0] < t0] + \
                    [[max(t0, r[0] - start), *r[1:]] for r in new[k:]]
        self.t = t0 + ticks
        env_v = dict(var or {})
        vx, vy = (None, None)
        if "velset" in head:
            vx, vy = (float(v or 0) for v in (_split(head["velset"]) + ["0"])[:2])
        now = [self.vel[0] if vx is None else vx, self.vel[1] if vy is None else vy]
        fired, bind, look = set(), None, -1
        path = []
        for k in range(ticks):
            u = k + start
            u = u if u < t or stay or fr[-1][4] < 0 else u % max(1, t)
            env = dict(time=k, vely=now[1], posy=self.y, velx=now[0], vel=0,
                       AET=lambda e, u=u: u - at[e - 1] if e <= len(at) else -999,
                       # var(23): cada contato do golpe divide o dano do seguinte
                       V=lambda i: 1 + len(self.hit) - self.fresh if i == 23 else env_v.get(i, 0),
                       FV=lambda i: {0: 1, 7: LIFE,
                                     20: max(1, env_v.get("f20", 1) / (1 + len(self.hit) - self.fresh))}.get(i, 0),
                       floor=math.floor, ifelse=lambda c, x, y: x if c else y,
                       movecontact=0, movehit=0, hitcount=0, movereversed=0, moveguarded=0,
                       numtarget=1, p2bodydistx=0, p2distx=66, anim=a, animtime=u - t,
                       roundstate=2, ishelper=0, exp=math.exp, prevstateno=0,
                       p2stateno=0, random=0, frontedgebodydist=100,
                       backedgebodydist=130)
            el = max(i for i in range(len(at)) if at[i] <= u)
            step, jump = (push or {}).get(k, (0.0, 0.0))
            ground = False
            for ci, c in enumerate(ctrls):
                kind = c.get("type", "").lower()
                if kind not in ("velset", "veladd", "velmul", "posadd", "posset",
                                "targetbind", "playsnd", "hitdef", "movehitreset"):
                    continue
                if kind == "hitdef" and (not hits or ci in fired and
                                         "elemtime" in str(c["trig"]).lower()):
                    continue
                if not self._on(c, env, n):
                    if kind == "targetbind" and bind and bind[0] == ci and c.get("time") != "-1":
                        bind = (None, *bind[1:])
                    continue
                num = lambda key, d=None: float(self._eval(c[key], env)) if key in c else d
                if kind == "velset":
                    now = [num("x", now[0]), num("y", now[1])]
                elif kind == "veladd":
                    now[1] += num("y", 0)
                    now[0] += num("x", 0)
                elif kind == "velmul":
                    now[0] *= num("x", 1)
                    now[1] *= num("y", 1)
                elif kind == "posadd":
                    step += num("x", 0)
                    jump += num("y", 0)
                elif kind == "posset" and "y" in c:
                    if num("y"):
                        jump = num("y") - self.y
                    else:
                        self.y, ground = 0.0, True
                elif kind == "playsnd":
                    p = _split(c["value"].strip().lstrip("sS"))
                    g, i = (int(re.match(r"\s*(\d+)", v)[1]) for v in p[:2])
                    if not c["value"].strip().lower().startswith("f"):
                        self.snd.append([t0 + k, g, i])
                elif kind == "movehitreset":        # o mesmo HitDef bate de novo
                    fired.clear()
                elif kind == "hitdef":
                    fired.add(ci)
                    self.hit.append([t0 + k, self._hitdef(c, env)])
                elif pose is not None:
                    px, py = (float(self._eval(v, env)) for v in _split(c["pos"])[:2])
                    bind = (ci, px, py)
            if ground:
                now[1] = 0.0
                self.land.append(t0 + k)
            path.append((now[0] + step, now[1] + jump))
            self.y += now[1] + jump
            self.x += now[0] + step
            self.ys[t0 + k] = self.y
            self.xs[t0 + k] = self.x
            if bind:
                p = [v for e, v in sorted(pose.items()) if e <= el + 1]
                row = [max(-127, min(127, round(bind[1]))),
                       max(0, min(235, round(-bind[2] - self.y))), p[-1] if p else 31]
                if not self.hold or len(self.hold[-1]) < 2 or self.hold[-1][1:] != row:
                    self.hold.append([t0 + k, *row])
            self.vel = now
            if until and until(self):
                self.cut(t0 + k + 1)
                break
        self.vel = now
        self._path(t0, path)
        return t0

    def unroll(self, a, first, n):
        """Loopstart no elemento first: a animação a passa a durar n ticks."""
        fr = [f for f in self.acts[a] if f[4] > 0]
        out = list(fr)
        while sum(f[4] for f in out) < n:
            out += fr[first - 1:]
        self.acts[a] = out

    def cut(self, t):
        """O golpe acaba em t."""
        self.t = t
        self.spr = [r for r in self.spr if r[0] < t]
        self.box = [r for r in self.box if r[0] < t]

    def _path(self, t0, path):
        last = None
        for k, (x, _y) in enumerate(path):
            if x != last:
                self.vx.append([t0 + k, round(x * 256)])
                last = x
        vy, g, run = 0.0, 0.0, False
        for k, (_x, y) in enumerate(path):
            if run and abs(vy + g - y) < .01 or not run and not y and not k:
                vy = y
                run = True
                continue
            nxt = path[k + 1][1] if k + 1 < len(path) else y
            g = nxt - y
            if abs(g) > 2:                  # o próximo tick troca de velocidade
                g = 0.0
            vy, run = y, True
            self.vy.append([t0 + k, round(y * 256), round(g * 256)])

    def _hitdef(self, c, env):
        num = lambda v: float(self._eval(v, env))
        first = lambda k, d="0": _split(c.get(k, d))[0] or "0"
        vel = _split(c.get("ground.velocity", "0")) + ["0"]
        fall = int(c.get("fall", "0").strip() == "1")
        h = line(max(1, round(num(first("damage")) * self.k)),
                 60 if fall else round(num(first("ground.hittime", "17"))) + 3,
                 round(-num(vel[0]) * 256), round(num(vel[1] or "0") * 256),
                 fall, min(20, round(num(first("pausetime", "8")))))
        # Sem o tempo de deslize o motor não freia o empurrão (SlideBrakeFar).
        if h["vx"] and not h["vy"] and not fall:
            h["slide"] = round(num(first("ground.slidetime", "17")))
        return h

    # -- acabamento -------------------------------------------------------
    def arm(self, t0, t1=1 << 30):
        """Acertos no rival preso: caixa larga só no tick de cada um."""
        body = lambda t: next((b[2] for b in reversed(self.box) if b[0] <= t), [])
        self.box = [[b[0], [] if t0 <= b[0] < t1 else b[1], b[2]] for b in self.box]
        self.box += [[t0, [], body(t0)]]
        for t, _h in self.hit:
            if t0 <= t < t1:
                self.box += [[t, [BIG], body(t)], [t + 1, [], body(t)]]
        self.box = sorted({b[0]: b for b in self.box}.values(), key=lambda b: b[0])

    def safe(self, t0, t1=1 << 30):
        """Sem corpo para acertar de t0 a t1 (NotHitBy)."""
        body = lambda t: next((b[2] for b in reversed(self.box) if b[0] <= t), [])
        end = [] if t1 > self.t else [[t1, *next(b for b in reversed(self.box)
                                                 if b[0] <= t1)[1:2], body(t1)]]
        self.box = [[b[0], b[1], [] if t0 <= b[0] < t1 else b[2]]
                    for b in self.box if not end or b[0] != t1] + end
        self.box.sort(key=lambda b: b[0])

    def free(self, t):
        self.hold.append([t])

    def done(self, src, cost, **kw):
        # no tick de um pouso só vale o pouso
        kw.setdefault("land", self.land)
        self.hold = [r for i, r in enumerate(self.hold)
                     if i + 1 == len(self.hold) or r[0] != self.hold[i + 1][0]]
        if self.hold:
            kw.setdefault("preso", self.hold)
        kw.setdefault("hit", self.hit)
        self.box = sorted({b[0]: b for b in self.box}.values(), key=lambda b: b[0])
        return self.entry(src, cost, vx=self.vx, vy=self.vy, snd=self.snd, **kw)


_cns, _seen = {}, set()


def U(n):
    return max(1, round(n * LIFE))


def grab(dano=0, agarra=1):
    """Contato que só prende o rival."""
    return dict(line(dano, 60, stop=1), agarra=agarra)


def one(m, src, cost=0, **kw):
    return m.done(src, cost, **kw)


# ---------------------------------------------------------------------------
def rows_of(out, sid, e, model=None, cmd=None, label=None):
    """Guarda o golpe; os que o port não tinha ganham sid, comando e nome."""
    if model is not None:
        e["liga"] = {"model": model, "cmd": cmd, "label": label}
    out[sid] = e


def after(m, whiff=None):
    """Fecha a parte 0 (o golpe que não pega); devolve onde começa a seguinte."""
    if whiff:
        m.state(whiff, hits=False)
    m.y, m.vel = 0.0, [0.0, 0.0]
    return m.t


def seize(m, box, t=1, n=2):
    """Só prende: caixa box por n ticks a partir de t."""
    body = m.box[0][2]
    m.box = [[b[0], [], b[2]] for b in m.box if not t <= b[0] <= t + n] + \
        [[t, [box], body], [t + n, [], body]]
    m.box.sort(key=lambda b: b[0])
    m.hit.insert(0, [t, grab()])


def arc(m, t0, t1, x, y, vx, vy, g, pose):
    """Rival solto no ar, ainda guiado, de t0 a t1 (o corpo parado)."""
    for k in range(0, t1 - t0, 2):
        h = y - vy * k - g * k * (k + 1) / 2
        m.hold.append([t0 + k, round(x + vx * k), max(0, min(235, round(h))), pose])


def stand(m, t0, t1, dx, pose):
    """O rival fica parado onde está, a dx de quem se move, de t0 a t1."""
    m.hold = [r for r in m.hold if not t0 <= r[0] < t1]
    for k in range(t0, t1, 2):
        m.hold.append([k, max(-127, min(127, round(dx - m.xs[k] + m.xs[t0]))), 0, pose])


def thin(m, step=4):
    """Freadas (uma velocidade por tick) em degraus de step ticks, com o mesmo
    percurso; o rival preso, a cada 2 ticks e só quando muda de lugar."""
    rows, out, i = m.vx, [], 0
    while i < len(rows):
        j = i
        while j + 1 < len(rows) and j - i < step - 1 and rows[j + 1][0] == rows[j][0] + 1 \
                and 0 < abs(rows[j + 1][1]) < abs(rows[j][1]):
            j += 1
        run = [r[1] for r in rows[i:j + 1]]
        out.append([rows[i][0], round(sum(run) / len(run))])
        i = j + 1
    m.vx = [r for k, r in enumerate(out) if not k or r[1] != out[k - 1][1]]
    keep = []
    for r in m.hold:
        if keep and len(r) > 1 and len(keep[-1]) > 1 and r[3] == keep[-1][3] and (
                r[1:] == keep[-1][1:] or r[0] - keep[-1][0] < 2):
            continue
        keep.append(r)
    m.hold = keep


def combo(m, src, cost, n, t, kind="g", **kw):
    """Golpe que, se acerta em t, passa à segunda parte ("c": defendido
    também)."""
    return m.done(src, cost, n=n, parts=[[0, n], [n, m.t]], arms=[[0, t, kind, 1]], **kw)


def thrown(m, src, cost, n, t=1, **kw):
    """Golpe de duas partes: a primeira pega, a segunda castiga.  t > 1 é o
    acerto de uma corrida, que se defende: não pode lançar o rival."""
    if t > 1:
        first = next(h for q, h in m.hit if q == t)
        first.update(vx=0, vy=0, fall=0, stop=1)
    return m.done(src, cost, n=n, parts=[[0, n], [n, m.t]],
                  arms=[[0, t, "g" if t == 1 else "c", 1]], **kw)


def wave(m, st, shot, b, wait, src, cost, bola, hold=None):
    """Carga segurada no botão b: erguer, esperar, soltar."""
    n = m.t
    c = m.state(st, wait) if hold is None else hold(m)
    s = m.state(shot)
    return m.done(
        src, cost, n=n, parts=[[0, n], [c, s], [s, m.t]],
        escuta=[[n - 2, n, [[f"soltar {b}", 1, 0, 2], [f"segurar {b}", 1, 0, 1]]],
                [c + 4, s - 2, [[f"soltar {b}", 1, 0, 2]]],
                [s - 2, s, [[f"soltar {b}", 1, 0, 2], [f"segurar {b}", 1, 0, 2]]]],
        bola=bola(s))


def share(hits, total):
    """Mesma proporção entre os golpes, com esta soma."""
    k = total / sum(h["dano"] for _t, h in hits)
    for _t, h in hits:
        if h["dano"]:
            h["dano"] = max(1, round(h["dano"] * k))
    big = max((h for _t, h in hits), key=lambda h: h["dano"])
    big["dano"] += total - sum(h["dano"] for _t, h in hits)     # arredondamento


def krauser(out):
    new = lambda: Mv("krauser")
    TORSO = 46                              # do chão ao meio do desenho

    # Kaiser Wave: ergue os braços, segura a carga e lança a onda
    for sid, st, b, vx, dano, ttl, src in (
            (85, 3050, "A", 4, 26, 90, "kaiser_wave/A/DM"),
            (86, 3060, "C", 12, 30, 40, "kaiser_wave/C/DM"),
            (88, 3070, "A", 12, 34, 40, "kaiser_wave/SDM")):
        m = new()
        m.state(st)
        out[sid] = wave(m, st + 1, 3072 if sid == 88 else 3052, b, 90, src, DM,
                        lambda s: [[s + 3, 50, TORSO, vx * 256, 0, dano, ttl, 2]])

    # Kaiser Kick forte: acerta também quem está colado
    m = new()
    m.state(1310)
    for r in m.box:
        if r[1]:
            r[1] = [[-10, -79, 88, -30]]
    m.state(1315)
    out[49] = m.done("kaiser_kick/D", 0)

    # Kaiser Duel Solebutt forte (1210 -> 1211): salta e acerta duas vezes
    m = new()
    m.state(1210)
    m.state(1211)
    out[51] = m.done("kaiser_duel_solebutt/D", 0)

    # Kaiser Inferno: os chutes e a subida
    for sid, st, src in ((109, 3100, "kaiser_inferno/DM"),
                         (110, 3150, "kaiser_inferno/SDM")):
        m = new()
        m.state(st)
        m.state(st + 1, 60, until=lambda s: s.y >= 0 and s.vel[1] > 0)
        m.state(3102)
        out[sid] = m.done(src, DM if sid == 109 else SDM)

    # Unlimited Desire: a corrida que pega e a sequência inteira
    for sid, st, rush, src in ((111, 3300, 3302, "unlimited_desire/B/DM"),
                               (112, 3310, 3302, "unlimited_desire/D/DM"),
                               (113, 3320, 3322, "unlimited_desire/SDM")):
        m = new()
        m.state(st)
        hit = m.hit[0][0]
        n = after(m, 3301)
        m.state(rush, anim=3302, pose={1: 31, 13: 34, 20: 31, 31: 34, 44: 31})
        if sid == 113:                      # joga para o alto e o espeta
            impale(m, 3323, 43, 384, -2400)
            m.state(3324)
        else:                               # ombrada subindo: dois acertos
            t = m.state(3303)
            m.free(next(q for q, _h in m.hit if q >= t))
            m.state(1111)
        m.arm(n)
        out[sid] = thrown(m, src, DM if sid < 113 else SDM, n, hit)

    # Lift Up Blow: prende, joga por cima e o apara com a cabeça
    m = new()
    m.state(1500, hits=False)
    seize(m, [0, -80, 55, -1])
    n = after(m)
    impale(m, 1510, 27, 512, -1664)
    m.arm(n)
    rows_of(out, 116, thrown(m, "lift_up_blow", 0, n), 52, ["624", "A", 0], "LIFT UP BLOW")

    # Gigantic Cyclone: gira com o rival nas mãos e o solta
    for sid, st, spin, dano, src in ((117, 3200, 84, 4, "gigantic_cyclone/DM"),
                                     (87, 3220, 116, 5, "gigantic_cyclone/SDM")):
        m = new()
        m.state(st, anim=3200, hits=False)
        seize(m, [0, -80, 66, -1])
        n = after(m)
        m.state(3201, pose={1: 31, 6: 40})
        t = m.state(3202, spin, pose={1: 40})
        for k in range(4, spin, 8):
            m.hit.append([t + k, line(U(dano), 60)])
        t = m.state(3203, 60, until=lambda s: s.y >= 0 and s.vel[1] > 0)
        m.hold = [r for r in m.hold if r[0] < t]
        m.free(t)
        m.hit.append([t, line(U(dano + 1), 80, 768, -1664, 1)])
        m.state(3204)
        m.arm(n)
        e = thrown(m, src, DM, n)
        if sid == 117:
            rows_of(out, sid, e, 87, ["624624", "A", 0], "GIGANTIC CYCLONE")
        else:
            out[sid] = e


def impale(m, st, dano, vx, vy):
    """1510/3323: ergue o rival, joga para o alto e o apara na cabeça."""
    t = m.state(st, 92 if st == 1510 else 54, anim=1510, hits=False,
                pose={1: 31, 3: 40})
    m.hold = [r for r in m.hold if r[0] < t + 23]
    arc(m, t + 22, t + 54, -72, 24, 2, -16, .807, 40)   # BIG só alcança 140 px
    m.free(t + 54)
    m.hit.append([t + 54, line(U(dano), 80, vx, vy, 1, 20)])


def geese(out):
    new = lambda: Mv("geese")

    # Raimei Gouha Nage: apanha o rival caído, ergue-o e o descarrega no chão
    m = new()
    m.state(1500, hits=False)
    seize(m, [-8, -32, 46, 0], 1, 4)
    n = after(m)
    t = m.state(1510, hits=False, pose={1: 41, 2: 40})
    m.hold = [r for r in m.hold if r[0] < t + 72]
    m.free(t + 72)
    m.hit.append([t + 61, line(U(8), 60, stop=6)])
    m.hit.append([t + 72, line(1, 80, 256, -600, 1)])
    m.arm(n)
    out[107] = thrown(m, "raimei_gouha_nage", 0, n)

    # Shinkuu Nage: roda o rival por cima e o larga atrás
    m = new()
    m.state(1600, hits=False)
    seize(m, [0, -96, 48, 0])
    n = after(m)
    t = m.state(1610, hits=False, pose={1: 31, 3: 40})
    m.hold = [r for r in m.hold if r[0] < t + 32] + [[t + 32, -52, 110, 40]]
    m.free(t + 34)
    m.hit.append([t + 34, line(U(22), 80, -512, 256, 1)])
    m.arm(n)
    e = thrown(m, "shinkuu_nage/B", 0, n)
    e["liga"] = {"cmd": ["624624", "B", 0], "label": "SHINKUU NAGE"}
    out[108] = e

    # Rashomon: prende, concentra e arremessa com a palma
    m = new()
    m.state(3200, hits=False)
    seize(m, [0, -80, 60, -1])
    n = after(m)
    rashomon(m, 3210, 34, 113, 156)
    m.arm(n)
    rows_of(out, 109, thrown(m, "rashomon/DM", DM, n), 87, ["624624", "D", 0], "RASHOMON")

    m = new()                               # MAX: três golpes e a palma
    m.state(3250, anim=3200, hits=False)
    seize(m, [0, -80, 60, -1])
    n = after(m)
    m.state(3260, pose={1: 31, 6: 34, 9: 31})
    rashomon(m, 3261, 17, 96, 139)
    m.arm(n)
    out[87] = thrown(m, "rashomon/SDM", DM, n)

    # Deadly Rave: a corrida, a sequência e as duas palmas
    for sid, st, rush, src, b, lab in (
            (110, 3100, 3102, "deadly_rave/A/DM", "A", "DEADLY RAVE"),
            (111, 3110, 3102, "deadly_rave/C/DM", "C", "DEADLY RAVE"),
            (112, 3120, 3122, "deadly_rave/SDM", "AC", "DEADLY RAVE MAX")):
        m = new()
        m.state(st)
        hit = m.hit[0][0]
        n = after(m, 3101)
        m.state(rush, pose={1: 31, 17: 34, 24: 31})
        t = m.state(3103)
        palm = t + 18
        m.free(palm)
        m.vx = [r for r in m.vx if r[0] < t]
        m.vx.append([t, 0])
        if sid < 112:
            m.hit.append([palm, line(U(11), 80, 1152, -1664, 1, 12)])
        else:                               # a explosão MAX bate três vezes
            for k, d in ((0, 13), (4, 6)):
                m.hit.append([palm + k, line(U(d), 60, stop=4)])
            m.hold[-1] = [palm + 8]
            m.hit.append([palm + 8, line(U(5), 80, 1152, -1664, 1, 12)])
        m.arm(n)
        rows_of(out, sid, thrown(m, src, DM if sid < 112 else SDM, n, hit),
                86, ["2363214", b, 0], lab)

    # Gedan Atemi Uchi: apara o golpe baixo e devolve com a palma
    m = new()
    m.state(1402, hits=False)
    n = after(m)
    t = m.state(1420, pose={1: 31})
    m.hold = [r for r in m.hold if r[0] < t + 14]
    m.free(t + 14)
    m.hit = [[t + 14, line(U(3) + 10, 80, 256, -1664, 1, 11)]]
    m.arm(0)
    rows_of(out, 113, m.done("gedan_atemi_uchi/B", 0, n=n, parts=[[0, n], [n, m.t]],
                             contra=[[2, 20, 10, 1]]),
            48, ["426", "B", 0], "GEDAN ATEMI UCHI")

    # Raging Storm MAX: a chuva de pilares do Thunder Break
    m = new()
    m.state(3050, hits=False)
    rows_of(out, 88, m.done("raging_storm/SDM", DM,
                            bola=[[33, 48, 0, 0, 0, 24, 27, 2],   # 48 px = as normais
                                  [60, 48, 0, 0, 0, 0, 24, 0],    # só desenho
                                  [84, 48, 0, 0, 0, 0, 24, 0]]),
            86, ["236236", "AC", 0], "RAGING STORM MAX")


def rashomon(m, st, up, down, hit):
    """Fim do Rashomon: o rival sobe, cai diante de Geese e leva a palma.
    Na origem ele sai da tela (-20,5); aqui vai até onde dá para guiá-lo."""
    t = m.state(st, hits=False, pose={1: 31})
    m.hold = [r for r in m.hold if r[0] < t + up]
    n = down - up
    arc(m, t + up, t + down, 40, 0, .3, -400 / n, 800 / n / (n + 1), 40)
    m.hold.append([t + down, 60, 0, 31])
    m.free(t + hit)
    m.hit.append([t + hit, line(U(43), 80, 1536, -1100, 1, 14)])


def mrbig(out):
    new = lambda: Mv("mrbig")

    # Drum Shot: prende e bate com os dois bastões
    m = new()
    m.state(1500, hits=False)
    seize(m, [0, -80, 48, -1])
    n = after(m)
    m.state(1510, pose={1: 31})
    last = m.hit[-1][0]
    m.hold = [r for r in m.hold if r[0] < last]
    m.free(last)
    m.arm(n)
    out[109] = thrown(m, "drum_shot", 0, n)

    # Blaster Wave: na origem são explosões paradas, uma atrás da outra, na
    # ponta do bastão.  O objeto é um só: muda de lugar no tempo de cada uma.
    # Ficam mais perto do corpo que na origem (89-125 px), para alcançar quem
    # está colado com o raio de 48 px (PROJECTILE_X_OFFSET).
    near = [(0, 58, 65), (1, 80, 65), (3, 90, 49), (7, 82, 81), (10, 78, 73)]
    far = [(0, 58, 60), (1, 80, 60), (5, 88, 40), (7, 78, 80), (11, 90, 70),
           (15, 82, 50), (18, 92, 80), (21, 78, 65)]
    for sid, st, t, dano, spots, src in (
            (87, 3000, 35, 9, near, "blaster_wave/A/DM"),
            (88, 3010, 38, 11, near, "blaster_wave/C/DM"),
            (110, 3050, 35, 11, far, "blaster_wave/SDM")):
        m = new()
        m.state(st, anim=3000 if st == 3050 else st, hits=False)
        out[sid] = m.done(src, DM if sid < 110 else SDM,
                          bola=[[t + k, x, y, 0, 0, dano, 26, 2] for k, x, y in spots])

    # Bou Dotsuki Spinning Chotto Taikuu: estocadas, giro do bastão e o salto
    for sid, rush, end, dano, src in (
            (85, (3200, 3201, 3202), 15, 60, "bou_dotsuki_spinning/A/DM"),
            (86, (3210, 3201, 3202), 15, 60, "bou_dotsuki_spinning/C/DM"),
            (89, (3250, 3251, 3252), 20, 97, "bou_dotsuki_spinning/SDM")):
        m = new()
        m.state(rush[0], var={"f20": 8})
        m.state(rush[1], var={"f20": 8})
        m.state(rush[2], 90, var={"f20": end}, until=lambda s: s.y >= 0 and s.vel[1] > 0)
        m.state(1403)
        share(m.hit, dano)
        out[sid] = m.done(src, DM)


def kasumi(out):
    new = lambda: Mv("kasumi")
    # Tatsumaki Souda: quatro golpes, os dois últimos levantam
    m = new()
    m.state(1400)
    out[50] = m.done("tatsumaki_souda", 0)

    # Kasane Ate: a onda nasce na mão e corre até onde a da origem chega
    for sid, st, t, dano, y, src in ((52, 1000, 13, 14, 40, "kasane_ate/A"),
                                     (53, 1010, 18, 18, 40, "kasane_ate/C"),
                                     (56, 1500, 13, 14, 88, "taikuu_kasane_ate/A"),
                                     (57, 1500, 13, 18, 88, "taikuu_kasane_ate/C")):
        m = new()
        m.state(st, hits=False)
        out[sid] = m.done(src, 0, bola=[[t, 40, y, 1900, 0, dano, 13, 0]])

    m = new()                               # no ar: para, solta e cai
    m.state(1050, 15, hits=False)
    m.vel = [8.0, 0.0]
    m.y = 0.0
    m.vx, m.vy, m.land = [[1, 0], [15, 1536]], [[1, 0, 0], [15, 0, 148]], []
    m.play(1050, 60)
    m.spr = [q for q in m.spr if q[0] < 15] + [[15, 41, 3, 0, 0, 0], [20, 41, 4, 0, 0, 0]]
    n = after(m)
    m.state(1055, hits=False)
    e = m.done("kasane_ate_no_ar/A", 0, n=n, ar=1, g=148, parts=[[0, n], [n, m.t]],
               arms=[[0, 0, "l", 1]], land=[n],
               bola=[[6, 40, 60, 1900, 0, 14, 13, 0]])
    rows_of(out, 61, e, 52, ["236", "A", 1], "KASANE ATE AEREO")

    # Chou Kasane Ate: segura a carga e solta cinco ondas em leque
    for sid, st, b, dano, src in ((85, 3000, "A", 14, "chou_kasane_ate/A/DM"),
                                  (86, 3000, "C", 15, "chou_kasane_ate/C/DM"),
                                  (87, 3050, "A", 25, "chou_kasane_ate/SDM")):
        m = new()
        m.state(st, 30, hits=False)

        def rest(m):                        # o resto da pose de carga
            c = m.t
            m.play(3000, 100)
            cut = [r for r in m.spr if r[0] < c + 30]
            m.spr = [r for r in m.spr if r[0] < c] + \
                [[c, *cut[-1][1:]]] + [[r[0] - 30, *r[1:]] for r in m.spr if r[0] >= c + 30]
            body = m.box[-1][2]
            m.box = [r for r in m.box if r[0] < c] + [[c, [], body]]
            m.t = c + 70
            return c

        out[sid] = wave(m, None, 3055 if sid == 87 else 3005, b, 70, src, DM,
                        lambda s: [[s + 9, 65, 46, 700, 0, dano, 30, 2]], rest)

    # Senkou Nagashi: três golpes em cadeia, cada um com o seu comando
    m = new()
    m.state(1800)
    a = m.t
    m.state(1801)
    b = m.t
    m.state(1802)
    e = m.done("senkou_nagashi", 0, n=a, parts=[[0, a], [a, b], [b, m.t]],
               escuta=[[2, 31, [["214+A/C", 25, 0, 1]]],
                       [a + 1, a + 24, [["214+A/C", 16, 0, 2]]]])
    rows_of(out, 60, e, 54, ["214", "A", 0], "SENKOU NAGASHI")


def vega(out):
    new = lambda: Mv("vega")
    LED = 16                                # modo de `bola`: a energia vai com o corpo
    glow = lambda t, n: [t, 0, 40, 0, 0, 0, n, LED]
    landed = lambda s: s.y >= 0 and s.vel[1] > 0

    def flurry(m, t, dano, n, step=2, **stay):
        """Mais n contatos de quem atravessa o rival: a origem rearma o golpe
        a cada um e divide o dano pelo número dele.  O último derruba."""
        h = m.hit[0][1]
        for k in range(n):
            last = k + 1 == n
            m.hit.append([t + step * (k + 1), dict(
                h if last else {**h, **stay}, dano=max(1, int(dano / (k + 2) * LIFE)))])

    # Psycho Crusher: o voo com a energia em volta do corpo
    for sid, st, src in ((48, 1000, "psycho_crusher/A"), (49, 1010, "psycho_crusher/C")):
        m = new()
        m.state(st)
        t = m.state(st + 1)
        n = m.t - t
        m.state(1002)
        out[sid] = m.done(src, 0, bola=[glow(t, n)], passa=[t])

    # Double Knee Press: as duas joelhadas
    for sid, st, src in ((50, 1100, "double_knee_press/B"), (51, 1110, "double_knee_press/D")):
        m = new()
        m.state(st)
        out[sid] = m.done(src, 0)

    # Devil Reverse: salta na direção do rival e, com A/C, desce de punho
    for sid, src in ((52, "devil_reverse/A"), (53, "devil_reverse/C")):
        m = new()
        m.state(1200)
        u = m.state(1201, 45, until=landed)
        a = m.state(1202)
        n = after(m)
        m.y = -400.0
        m.state(1205, 50)
        r = m.state(1202)
        out[sid] = m.done(src, 0, n=n, parts=[[0, n], [n, r], [r, m.t]], mira=1,
                          arms=[[1, 0, "l", 2]], dirige=[n], encara=[n + 16],
                          escuta=[[u + 8, a - 1, [["A/C", 0, 0, 1]]]])

    # Head Press: pisa na cabeça, sobe e, com A/C, solta o Somersault Skull Diver
    for sid, src in ((54, "head_press/B"), (55, "head_press/D")):
        m = new()
        m.state(1200)
        u = m.state(1301, 45, until=landed)
        m.state(1202)
        n = after(m)
        m.y = -400.0
        m.state(1302, 60)
        q = m.t
        keep = [list(m.vx), list(m.vy)]
        m.state(1305, 45)
        m.vx, m.vy = keep                   # segue com a velocidade que tinha
        r = m.state(1202)
        out[sid] = m.done(src, 0, n=n, parts=[[0, n], [n, q], [q, r], [r, m.t]], mira=1,
                          arms=[[0, u + 16, "c", 1], [1, 0, "l", 3], [2, 0, "l", 3]],
                          dirige=[n + 11], escuta=[[n + 22, q - 1, [["A/C", 0, 0, 2]]]])

    # Mega Psycho Crusher: atravessa o rival acertando várias vezes
    m = new()
    m.state(3000)
    m.safe(0, 29)
    a = m.state(3001)
    n = after(m, 3002)
    b = m.state(3001, 18, hits=False)
    flurry(m, b, 15, 5)
    c = m.state(3002)
    out[85] = m.done("mega_psycho_crusher/DM", DM, n=n, parts=[[0, n], [n, m.t]],
                     arms=[[0, a, "c", 1]], passa=[a],
                     bola=[glow(a, 31), glow(b, c - b)])

    # Final Psycho Crusher: some, cruza a tela em chamas e volta ao lugar
    m = new()
    m.state(3050)
    a = m.state(3055, 20, hits=False)
    # Vai para a borda 3 ticks antes: é o tempo de carregar o corpo em chamas;
    # sem isso o último desenho do corpo antigo aparecia no lugar novo.
    m.spr = [s for s in m.spr if not a - 5 <= s[0] < a]
    fire = next(s for s in m.spr if s[0] == a)
    m.spr += [[a - 5, -1, 0, 0, 0, 0], [a - 3, *fire[1:]]]
    m.spr.remove(fire)
    m.spr.sort(key=lambda s: s[0])
    m.hit.append([a, line(int(21 * LIFE), 60, 1152, -1664, 1, 3)])
    m.snd.append([a + 8, 10, 34])
    x = m.state(3052)
    m.safe(0, x + 10)
    n = after(m)
    b = m.state(3055, 13, hits=False)
    flurry(m, b, 21, 5, vx=0, vy=0, fall=0)
    y = m.state(3052)
    m.safe(b, y + 10)
    m.hit[0][1].update(vx=0, vy=0, fall=0)
    out[87] = m.done("final_psycho_crusher/SDM", DM, n=n, parts=[[0, n], [n, m.t]],
                     arms=[[0, a, "c", 1]], passa=[a - 3], casa=[[a - 3, 0], [x, 1], [y, 1]],
                     bola=[glow(a, 20), glow(b, 13)])

    # Knee Press Nightmare: se a última joelhada pega, pisoteia o rival
    m = new()
    m.state(3100)
    m.safe(0, 31)
    last = m.hit[-1][0]
    m.hit[-1][1].update(vx=0, slide=0)
    n = after(m)
    m.fresh = len(m.hit)
    m.state(3101, 110, until=landed)
    for _t, h in m.hit[m.fresh:-1]:
        h.update(vx=0, vy=0, fall=0, st=60)
    m.safe(n, m.t)
    m.state(3102)
    out[86] = m.done("knee_press_nightmare/DM", DM, n=n, parts=[[0, n], [n, m.t]],
                     arms=[[0, last, "g", 1]])

    # MAX: chute que ergue, some, reaparece no alto e desce com o rival.  Na
    # origem o encontro é a 160 px; aqui a 112, para não sair da tela.
    TOP = 112
    m = new()
    m.state(3150)
    m.safe(0, 31)
    last = m.hit[-1][0]
    m.hit[-1][1].update(vx=0, slide=0)
    n = after(m)
    m.fresh = len(m.hit)
    m.state(3151)
    m.hit[-1][1].update(vx=0, vy=0, fall=0, st=60)
    k = m.t                                 # um tick antes: já vai para o alto
    arc(m, n + 14, k, 30, 24, 34 / 32, -6, .2, 40)
    m.vx.append([k - 1, 64 * 256])
    m.vy.append([k - 1, -TOP * 256, 0])
    m.hold.append([k, 0, TOP, 40])
    m.y, m.vel = -float(TOP), [0.0, 0.0]
    m.state(3152, 80, until=landed, pose={1: 40})
    t = m.state(3153, 90, until=landed, pose={1: 41})
    m.hold = [r for r in m.hold if r[0] < t + 27]
    m.free(t + 27)
    m.hit.append([t, line(int(23 / 2 * LIFE), 60, stop=8)])
    m.hit.append([t + 27, line(1, 80, 256, -1400, 1)])
    m.arm(n)
    m.safe(n, m.t)
    m.state(1202)
    out[88] = m.done("knee_press_nightmare/SDM", DM, n=n, parts=[[0, n], [n, m.t]],
                     arms=[[0, last, "g", 1]])


def yuki(out):
    new = lambda: Mv("yuki")
    D = SCALE["yuki"]
    landed = lambda s: s.y >= 0 and s.vel[1] > 0
    UP = -2400                              # a origem lança a -18: sairia da tela

    def cap(m):
        for _t, h in m.hit:
            h["vy"] = max(h["vy"], UP)

    def pair(sid, e, weak, motion, v, label):
        """Fraco e forte dizem o seu botão: sem isso o forte leva os dois."""
        rows_of(out, sid, e, weak, [motion, "AC"[v], 0], label)

    # Yuki-chan no Kaban no Nakami: o objeto sai em arco
    for sid, v, src in ((48, 0, "kaban_no_nakami/A"), (55, 1, "kaban_no_nakami/C")):
        m = new()
        m.state(1000, hits=False)
        ball, x, y = [], 70, 59             # vy -3, +0.4 por tick
        for k in range(0, 24, 6):
            vy = -3 + .4 * (k + 3)
            ball.append([12 + k, x + (4 + 2 * v) * k, round(y), (4 + 2 * v) * 256,
                         round(vy * 256), 14, 24 - k,
                         128 * (k > 0)])      # 128: só se ainda voa
            y -= vy * 6
        e = m.done(src, 0, bola=ball)
        pair(sid, e, 48, "236", v, "KABAN NO NAKAMI")

    # Yuki-chan Vaulting Over: salta por cima do rival, sem dano
    m = new()
    m.state(1200, hits=False)
    seize(m, [4, -95, 41, 2], 9)
    n = after(m)
    t = m.state(1210, 60, anim=1205, hits=False, until=lambda s: landed(s) and s.t,
                push={k: (0, 0) for k in ()} | {k: (6, -11) for k in range(7, 11)})
    u = m.state(1215, anim=1210, hits=False)
    stand(m, t, u, 25, 31)
    m.free(u)
    out[50] = m.done("vaulting_over", 0, n=n, parts=[[0, n], [n, m.t]], vira=[u],
                     passa=[t], arms=[[0, 9, "g", 1]])

    # Yuki-chan Furimawasu: dois giros da mochila, quatro no forte
    for sid, v, src in ((52, 0, "furimawasu/A"), (57, 1, "furimawasu/C")):
        m = new()
        m.state(1400, anim=1400 + 5 * v, var={2: v})
        e = m.done(src, 0)
        pair(sid, e, 52, "214", v, "FURIMAWASU")

    # Hyakuretsu Terekakushi: o primeiro tapa que pega puxa o rival (1510)
    for sid, v, src in ((53, 0, "hyakuretsu/A"), (56, 1, "hyakuretsu/C")):
        m = new()
        m.state(1500, 65 if v else 45, var={2: v})
        m.hit = [[t, dict(h, vx=0, slide=0, st=60, stop=1)] for t, h in m.hit]
        n = after(m, 1505)
        k = len(m.hit)
        t = m.state(1510, pose={1: 31})
        m.hold = [[t, 20, 0, 31]]
        m.free(t + 62)
        for _t, h in m.hit[k:-1]:
            h.update(vx=0, slide=0, st=60)
        m.arm(n)
        e = combo(m, src, 0, n, m.hit[0][0])
        pair(sid, e, 53, "*", v, "HYAKURETSU")

    # Yuki-chan no Trap: derruba, e a viga (ou o Chang) cai em cima
    for sid, st, vy, t1, dano, src in (
            (85, 3000, 11, 31, 150, "yuki_trap/DM"),
            (87, 3050, 12, 42, 260, "yuki_trap/SDM")):
        X, TOP = 74, 112                    # onde o rival cai; a tela acaba em 112
        m = new()
        a = m.state(st, anim=3000)
        m.safe(0, a + 48)
        m.hit[0][1].update(vx=0, vy=0, fall=0, slide=0, st=60)
        n = after(m)
        m.state(st + 5, anim=3005, hits=False)
        arc(m, n, n + 14, 45, 4, (X - 45) / 14, -3, .45, 40)
        m.hold.append([n + 14, X, 0, 41])
        m.free(n + t1)
        m.hit.append([n + t1, line(round(dano * D), 80, -64, -900, 1, 12)])
        m.arm(n)
        m.safe(n, n + 64)
        go = n + t1 - round(TOP / vy)
        out[sid] = combo(m, src, DM, n, a + 48, bola=[
            [go, X, TOP, 0, vy * 256, 0, n + t1 - go, 0],
            [n + t1, X, 0, 0, 0, 0, 24, 0]])

    # Naku Ko wa Tsuyoi: a sequência inteira, com o último golpe para o alto
    m = new()
    m.state(3100)
    m.safe(0, 54)
    out[86] = m.done("naku_ko_wa_tsuyoi/DM", DM)

    # ...MAX: só continua se o primeiro golpe pega (3160 segue a animação)
    m = new()
    m.state(3150, 63)
    m.safe(0, 54)
    for _t, h in m.hit:
        h.update(vx=0, slide=0, st=60)
    n = after(m, 3155)
    m.state(3160, anim=3150, start=60)
    m.safe(n, m.t)
    out[88] = combo(m, "naku_ko_wa_tsuyoi/SDM", DM, n, m.hit[0][0])

    # Ai no Kusanagi Dai Koushin: os corredores passam por trás dela
    RUN = round(6.2617 * 1.3 * 256)
    for sid, src in ((109, "ai_no_kusanagi/DM"), (89, "ai_no_kusanagi/SDM")):
        m = new()
        m.state(3300, 56, hits=False)
        m.safe(0, 54)
        t = m.state(3305, anim=3305 if sid == 109 else 3350, hits=False)
        # MAX: Kyo vem na moto 50 ticks depois.  O rival já está no chão, onde
        # o motor não deixa bater: os corredores levam o dano dos dois.
        ball = [[49, -40, 0, RUN, 0, 24 if sid == 89 else 17, 40, 2]]
        if sid == 89:
            ball += [[104, -40, 0, 11 * 256, 0, round(110 * D), 36, 4]]
        e = m.done(src, DM, bola=ball)
        if sid == 109:
            rows_of(out, sid, e, 89, ["2426", "A", 0], "AI NO KUSANAGI")
        else:
            out[sid] = e

    # Yuki's Hamburger: come e recupera vida (14 x 10 de 1000)
    m = new()
    m.state(3200, hits=False)
    m.safe(0, 38)
    at = [58 + 4 * k for k in range(14)]
    rows_of(out, 104, m.done("yukis_hamburger/DM", DM, cura=[[t, 2] for t in at]),
            85, ["22", "BD", 0], "YUKI'S HAMBURGER")

    # Golpes de comando
    m = new()
    m.state(700, 40, until=landed)
    m.state(710, hits=False)
    e = m.done("sliding_kick", 0, alto=1)
    e["liga"] = {"model": 8, "label": "SLIDE KICK", "segura": ["3", "B", 0]}
    out[58] = e
    m = new()
    m.state(720)
    cap(m)
    e = m.done("deadly_rainbow", 0)
    e["liga"] = {"model": 6, "label": "DEADLY RAINBOW", "segura": ["3", "C", 0]}
    out[59] = e
    m = new()
    m.state(730)
    n = m.t
    m.play(47)
    e = m.done("mochila_no_ar", 0, n=n, ar=1, alto=1, parts=[[0, n], [n, m.t]],
               arms=[[0, 0, "l", 1]], land=[n])
    e["vx"], e["vy"] = [[n, 0]], []
    e["liga"] = {"model": 24, "label": "BAG DROP", "segura": ["2", "A", 1]}
    out[61] = e

    # Arremessos: C no lugar, D por cima do rival
    m = new()
    m.play(210, 12, False)
    seize(m, [1, -95, 38, 2])
    n = after(m)
    t = m.state(805, anim=810, pose={1: 31})
    m.hold = [[t, 25, 0, 31]]
    m.free(t + 11)
    m.hit[-1][0] = t + 11
    m.arm(n)
    e = thrown(m, "bag_throw", 0, n)
    e["liga"] = {"model": 6, "label": "BAG THROW", "arremesso": 0, "btn": "C"}
    out[64] = e
    m = new()
    m.play(210, 12, False)
    seize(m, [1, -95, 38, 2])
    n = after(m)
    t = m.state(810, 60, anim=815, until=landed)
    u = m.state(815, anim=820)
    stand(m, t, u, 25, 31)
    m.hold.append([u, 25, 0, 31])
    m.free(u + 14)
    m.arm(n)
    e = thrown(m, "vault_throw", 0, n, vira=[u], passa=[t])
    e["liga"] = {"model": 6, "label": "VAULT THROW", "arremesso": 0}
    out[60] = e

    # Na origem os dois botões servem; a regra lida do .cmd ficava só com o
    # fraco.  49, 51 e 54 não têm roteiro: PORT_COMMANDS (arcade_moves.py).
    for sid, motion, btn, label in ((50, "623", "A/C", "VAULTING OVER"),
                                    (85, "6426", "B/D", "YUKI TRAP"),
                                    (86, "2626", "A/C", "NAKU KO WA TSUYOI")):
        out[sid]["liga"] = {"cmd": [motion, btn, 0], "label": label}


def john(out):
    new = lambda: Mv("john")

    # Mega Smash: o forte é mais rápido
    for sid, st, vx, dano, ttl, src in ((48, 1000, 4, 14, 90, "mega_smash/A"),
                                        (49, 1010, 7, 16, 60, "mega_smash/C")):
        m = new()
        m.state(st, hits=False)
        out[sid] = m.done(src, 0, bola=[[14, 64, 76, vx * 256, 0, dano, ttl, 0]])

    # Overdrive Kick: o contato leva ao 1305; o forte tem os acertos nele mesmo
    m = new()
    m.state(1300)
    first = m.hit[0][0]
    m.hit[0][1].update(vx=0, vy=0, fall=0, slide=0, st=40)
    n = after(m)
    k = len(m.hit)
    m.state(1305)
    out[54] = combo(m, "overdrive_kick/B", 0, n, first, "c")
    m = new()
    m.state(1310)
    m.hit[0][1]["indef"] = 1                # não se defende
    out[55] = m.done("overdrive_kick/D", 0)

    # Mega Smasher: segurando para cima o tiro sobe
    for sid, st, x, y, dano, src in ((85, 3000, 4, -2.5, 14, "mega_smasher/A/DM"),
                                     (86, 3010, 17, -10, 14, "mega_smasher/C/DM")):
        m = new()
        m.state(st, hits=False)
        s = 41 if sid == 85 else 42
        n = m.t
        tail = m.t
        m.state(st, hits=False)
        cut = lambda rows: [q for q in rows if q[0] < tail] + [
            [max(tail, q[0] - s), *q[1:]] for q in rows[
                max(i for i, q in enumerate(rows) if q[0] <= tail + s):]]
        m.spr, m.box = cut(m.spr), cut(m.box)
        m.vx = [q for q in m.vx if q[0] < tail]
        m.vy = [q for q in m.vy if q[0] < tail]
        m.snd = [q for q in m.snd if q[0] < tail]
        m.t -= s
        ttl = 90 if sid == 85 else 40
        out[sid] = m.done(src, DM, n=n, parts=[[0, n], [n, m.t]],
                          bola=[[s, 64, 80, x * 256, 0, dano, ttl, 2],
                                [n + 1, 64, 80, x * 256, round(y * 256), dano, ttl, 2]],
                          escuta=[[s - 2, s - 1, [["cima", 0, 0, 1]]]])

    # Atomic Smash: a rajada de tiros curtos
    m = new()
    m.state(3100, hits=False)
    shots = lambda at: [[t + 1, 64, 68, 7 * 256, 0, U(8), 11, 0] for t in at]
    out[88] = m.done("atomic_smash/DM", DM, bola=shots((33, 47, 61, 75, 89)))
    m = new()
    m.state(3150, hits=False)
    out[89] = m.done("atomic_smash/SDM", DM, bola=shots((33, 47, 61, 75, 89, 105)) + [
        [142, 64, 80, 17 * 256, 0, U(17), 40, 4]])

    # Golpes de comando
    m = new()
    m.state(300)
    e = m.done("low_kick", 0, baixo=1)
    e["liga"] = {"model": 8, "label": "LOW KICK", "segura": ["6", "B", 0]}
    out[60] = e
    m = new()
    m.state(320)
    n = m.t
    m.play(47)
    e = m.done("lily_pick", 0, n=n, ar=1, parts=[[0, n], [n, m.t]],
               arms=[[0, 0, "l", 1]], land=[n])
    e["vx"], e["vy"] = [[n, 0]], []
    e["liga"] = {"model": 26, "label": "LILY PICK", "segura": ["4", "B", 1]}
    out[61] = e

    # Arremesso com D: por cima do ombro, para trás
    m = new()
    m.play(800, 12, False)
    seize(m, [0, -80, 55, -1])
    n = after(m)
    m.x = 0.0
    t = m.state(820, hits=False, pose={1: 31, 2: 40, 6: 41})
    m.free(t + 47)
    m.hit.append([t + 32, line(U(18), 60, stop=8)])
    m.arm(n)
    e = thrown(m, "arremesso_d", 0, n, vira=[t + 61])
    e["liga"] = {"model": 6, "label": "SHOULDER THROW", "arremesso": 0}
    out[62] = e


def duckking(out):
    new = lambda: Mv("duckking")
    D = SCALE["duckking"]
    dmg = lambda n: max(1, round(n * D))
    landed = lambda s: s.y >= 0 and s.vel[1] > 0

    def fly(m, st, y=-60.0, **kw):
        """Estado que acaba no chão, começando no ar; devolve onde começa."""
        m.y = y
        return m.state(st, 60, until=landed, **kw)

    # Head Spin Attack.  O fraco volta para trás com o contato; o forte
    # ricocheteia por cima do rival, com três golpes, e C solta o Overhead Kick.
    m = new()
    m.unroll(1000, 7, 23)
    m.state(1000, 23, var={5: 0})
    n = after(m, 1005)
    m.state(1006)
    # O port só chamava as versões fracas: cada força ganha o seu comando
    rows_of(out, 48, combo(m, "head_spin/A", 0, n, m.hit[0][0], "c"),
            48, ["236", "A", 0], "HEAD SPIN")
    m = new()
    m.unroll(1001, 7, 35)
    m.state(1000, 35, anim=1001, var={5: 1})
    n = after(m, 1005)
    a = m.state(1007, 60, until=landed)
    m.land.append(m.t)
    m.play(47)
    q = after(m)
    fly(m, 1010)
    r = m.state(1011)
    rows_of(out, 49, m.done(
        "head_spin/C", 0, n=n, parts=[[0, n], [n, q], [q, r], [r, m.t]],
        arms=[[0, m.hit[0][0], "c", 1], [2, 0, "l", 3]],
        escuta=[[a + 1, a + 24, [["C", 1, 1, 2]]]]),
        48, ["236", "C", 0], "HEAD SPIN")

    # Flying Spin Attack: mergulha girando; cada contato rearma o golpe (até 4,
    # ou 5 no forte).  Se erra, cai de costas (1102).
    for sid, v, src in ((50, 0, "flying_spin/A"), (51, 1, "flying_spin/C")):
        m = new()
        m.unroll(1100, 4, 60)
        fly(m, 1100, -100.0, var={5: v})
        h = m.hit[0][1]
        m.hit[0][0] = 1
        n = after(m)
        m.vel = [6.0, 5.0] if v else [4.0, 6.0]
        fly(m, 1100, -70.0, start=10, hits=False)
        for k in range(3 + v):
            m.hit.append([n + 2 + 3 * k, h])
        a = m.state(1101)
        b = m.state(1102)
        rows_of(out, sid, m.done(
            src, 0, n=n, ar=1, parts=[[0, n], [n, a], [a, b], [b, m.t]],
            arms=[[0, 0, "c", 1], [0, 0, "l", 3], [1, 0, "l", 2]]),
            50, ["214", "AC"[v], 1], "FLYING SPIN")

    # Dancing Dive e Break Storm: o forte começa com um chute baixo
    for sid, st, end, v, src in ((52, 1200, 1205, 0, "dancing_dive/B"),
                                 (53, 1200, 1205, 1, "dancing_dive/D"),
                                 (54, 1300, 1101, 0, "break_storm/B"),
                                 (55, 1300, 1101, 1, "break_storm/D")):
        m = new()
        m.state(st, 90, anim=st + v, var={5: v}, until=landed)
        m.state(end)
        m.box = [[t, b if t >= m.hit[0][0] else [], h] for t, b, h in m.box]
        dive = st == 1200
        rows_of(out, sid, m.done(src, 0), 52 if dive else 54,
                ["214" if dive else "623", "BD"[v], 0],
                "DANCING DIVE" if dive else "BREAK STORM")

    # Beat Rush: a investida, e um botão para cada golpe seguinte
    m = new()
    m.unroll(2200, 3, 60)
    m.state(2200, 60)
    m.safe(0, 41)
    hit = m.hit[0][0]
    m.hit[0][1].update(dano=1, stop=4, st=40)
    n = after(m, 2201)
    parts, hear = [[0, n]], [[hit + 1, 60, [["A", 5, 1, 1]]]]
    NEXT = ((2210, 6, "B"), (2211, 4, "A"), (2212, 7, "C"), (2213, 8, "C"),
            (2214, 7, "D"), (2215, 8, "C"), (2216, 12, "236+C"), (2217, 11, None))
    for k, (an, go, b) in enumerate(NEXT):
        t = m.state(2210, sum(f[4] for f in m.acts[an]), anim=an, hits=False)
        el = 6 if an in (2213, 2215, 2217) else 5 if an in (2214, 2216) else \
            4 if an == 2212 else 3          # onde começa a caixa de cada um
        at = t + sum(f[4] for f in m.acts[an][:el - 1])
        m.hit.append([at, line(dmg(40), 40, stop=8)])
        m.vx.append([t, 0])
        parts.append([t, m.t])
        hear.append([t + 1, m.t - 1, [[b or "236+C", go, 1, k + 2]]] if b else
                    [t + 1, m.t - 1, [["236+C", go, 1, len(NEXT) + 1]]])
    t = after(m)
    m.state(2218, 90, until=landed)
    m.state(1101)
    parts.append([t, m.t])
    # Na origem o rival não é empurrado pelos socos; aqui também não.
    out[86] = m.done("beat_rush/DM", DM, n=n, parts=parts, escuta=hear)

    # Super Pumping Machine: rasteira, salto para cima do rival e a dança
    m = new()
    m.state(2150)
    m.safe(0, 40)
    hit = m.hit[0][0]
    m.hit[0][1].update(vx=0, vy=0, fall=0, slide=0, st=60)
    n = after(m)
    m.unroll(2151, 7, 60)
    m.state(2151, 60, until=lambda s: s.y >= -10 and s.vel[1] > 0)
    m.y, m.vel = -10.0, [0.0, 0.0]
    t = m.state(2152, 260, until=landed)
    m.state(2153)
    X = m.xs[t] + 4                         # o rival cai onde ele vai pisar
    for k in range(0, 28, 2):
        m.hold.append([n + k, round(60 + (X - 60) * k / 28 - m.xs[n + k]),
                       max(0, round(6 * k - .225 * k * k)), 40])
    for k in range(n + 28, t, 2):
        m.hold.append([k, round(X - m.xs[k]), 0, 41])
    m.hold.append([t, 4, 0, 41])
    m.free(t + 184)
    for k in (0, 43, 62, 85, 105, 118, 128, 137, 150):
        m.hit.append([t + k + (not k), line(dmg(40), 60, stop=4)])
    m.hit.append([t + 184, line(dmg(100), 80, 4 * 256, -6 * 256, 1, 10)])
    m.arm(n)
    m.safe(n, m.t)
    out[89] = combo(m, "super_pumping_machine/SDM", DM, n, hit, baixo=1)

    # High Bound Spiral, no chão e no ar: agarra, joga o rival de cabeça e gira
    # com ele nos pés quando ele volta
    def bound(ar):
        m = new()
        m.state(2300, hits=False)
        m.safe(0, 36)
        body = m.box[-1][2]
        m.box = [[b[0], [], b[2]] for b in m.box if b[0] < 33] + \
            [[33, [[1, -120, 43, -25]], body]]
        m.hit = [[33, grab()]]
        if ar:                              # na origem só a queda agarra
            m.vy = [[1, 0, 0], [33, 0, 148]]
        w = m.t
        if not ar:
            m.state(2301)
        n = after(m)
        m.y = -60.0 * ar
        a = m.state(2302, 90, until=landed, pose={1: 40})
        drop = a + 25
        m.hold = [r for r in m.hold if r[0] < drop]
        b = m.state(2303, 40)
        arc(m, drop, b, 34, 26, 0, 0, 2.0, 40)
        m.hold.append([b, 37, 0, 41])
        m.hit.append([b, line(dmg(100), 60, stop=8)])
        m.unroll(2002, 2, 48)
        c = m.state(2002, 48, pose={1: 40})
        spin = m.hold[next(i for i, r in enumerate(m.hold) if r[0] >= c):]
        m.hold = [r for r in m.hold if r[0] < b + 6]
        arc(m, b + 6, c + 8, 37, 0, 0, -10.2, .4, 40)
        m.hold += [[max(r[0], c + 8), *r[1:]] for r in spin if r[0] >= c + 8]
        for k in (12, 16, 20, 24, 28, 32):
            m.hit.append([c + k, line(dmg(10), 60, stop=1)])
        d = m.state(2304, pose={1: 40})
        m.hold = [r for r in m.hold if r[0] < d + 4]
        m.free(d + 4)
        m.hit.append([d + 4, line(dmg(338), 80, 6 * 256, -2300, 1, 14)])
        m.arm(n)
        m.safe(n, m.t)
        if not ar:
            return thrown(m, "high_bound_spiral/SDM", DM, n, 1,
                          alvo=[0, 1]) | {"arms": [[0, 33, "g", 1]]}
        z = after(m)
        m.state(2301)
        return m.done("high_bound_spiral/SDM", DM, n=n, ar=1, land=[a, b, z],
                      parts=[[0, n], [n, b], [b, z], [z, m.t]], alvo=[0, 1],
                      arms=[[0, 33, "g", 1], [0, 34, "l", 3], [1, 26, "l", 2]])
    out[87] = bound(0)
    rows_of(out, 105, bound(1), 87, ["264", "AC", 1], "HIGH BOUND SPIRAL")

    # Duck Dance: três golpes que levantam o rival
    m = new()
    m.state(2100)
    m.safe(0, 37)
    rows_of(out, 104, m.done("duck_dance/DM", DM), 85, ["22", "AC/CD", 0], "DUCK DANCE")

    # Golpes de comando
    m = new()
    m.state(250)
    e = m.done("mad_spin_hammer", 0, alto=1)
    e["liga"] = {"model": 6, "label": "MAD SPIN HAMMER", "segura": ["6", "A", 0]}
    out[59] = e
    m = new()
    m.state(450)
    e = m.done("needle_low", 0, baixo=1)
    e["liga"] = {"model": 8, "label": "NEEDLE LOW", "segura": ["3", "B", 0]}
    out[60] = e

    # Arremesso com D: o mesmo do C.  No ar, com C ou D, desce sentado no rival.
    m = new()
    m.play(800, 12, False)
    seize(m, [0, -92, 35, 0])
    n = after(m)
    t = m.state(801, 90, hits=False, pose={1: 31, 2: 40}, until=landed)
    b = m.state(802)
    m.hold = [r for r in m.hold if r[0] < t + 49]
    m.hold.append([t + 47, 37, 26, 40])
    m.free(t + 49)
    m.hit.append([t + 49, line(dmg(100), 80, 8 * 256, 6 * 256, 1, 6)])
    m.arm(n)
    e = thrown(m, "rolling_neck_throw", 0, n)
    e["liga"] = {"model": 6, "label": "ROLLING NECK THROW", "arremesso": 0}
    out[64] = e
    m = new()
    m.play(900, 12, False)
    seize(m, [1, -105, 34, 0])
    n = after(m)
    m.y = -70.0
    t = m.state(901, 60, hits=False, pose={1: 31, 3: 40}, until=landed)
    b = m.state(902)
    m.hold = [r for r in m.hold if r[0] < b] + [[b, 45, 0, 41]]
    m.free(b + 14)
    m.hit.append([b, line(dmg(100) - 1, 60, stop=8)])
    m.hit.append([b + 14, line(1, 80, 4 * 256, -4 * 256, 1)])
    m.arm(n)
    m.hit[0][1]["ar"] = 1
    e = m.done("reverse_breaker", 0, n=n, ar=1, alvo=[0, 40], g=148, cai={"0": 0},
               parts=[[0, n], [n, b], [b, m.t]], arms=[[1, 0, "l", 2], [0, 1, "g", 1]])
    e["liga"] = {"model": 24, "label": "REVERSE BREAKER", "arremesso": 1}
    out[65] = e


def eiji(out):
    new = lambda: Mv("eiji")
    landed = lambda s: s.y >= 0 and s.vel[1] > 0

    # Kikouhou: a explosão na palma, de curto alcance.  A arte vai com o corpo
    # (modo 16); quem acerta é a caixa, para alcançar também quem está colado.
    for sid, dano, src in ((107, 20, "kikouhou/A"), (61, 25, "kikouhou/C")):
        m = new()
        m.state(1000)
        body = next(b[2] for b in reversed(m.box) if b[0] <= 15)
        m.box += [[15, [[8, -99, 104, -44]], body], [21, [], body]]
        m.box.sort(key=lambda b: b[0])
        m.hit = [[15, line(U(dano), 60, 1152, -1664, 1, 8)]]
        rows_of(out, sid, m.done(src, 0, bola=[[15, 0, 71, 0, 0, 0, 25, 16]]),
                107, ["236", src[-1], 0], "KIKOUHOU")

    # Ryuuei Jin: a postura dura o dobro no forte, e o contato a encerra
    for sid, st, w, src in ((50, 1200, 21, "ryuuei_jin/A"), (51, 1210, 41, "ryuuei_jin/C")):
        m = new()
        m.state(st)
        m.unroll(1201, 1, w)
        t = m.state(1201, w, var={6: st - 1200})
        m.hit = m.hit[:1]                   # a caixa fica; a linha é uma só
        n = after(m, 1202)
        m.state(1202)
        out[sid] = combo(m, src, 0, n, t, "c")

    # Mukuro Nui: a kunai em diagonal, no ar
    m = new()
    m.y = -60.0
    m.state(1600, 60, until=landed)
    n = after(m)
    m.state(1601)
    rows_of(out, 108, m.done("mukuro_nui", 0, n=n, ar=1, parts=[[0, n], [n, m.t]],
                             arms=[[0, 0, "l", 1]],
                             bola=[[8, 56, 48, 6 * 256, 6 * 256, U(11), 40, 0]]),
            108, ["236", "A", 1], "MUKURO NUI")

    # Arremesso com D: salta por cima do rival e o joga para a frente
    m = new()
    m.play(800, 12, False)
    seize(m, [1, -80, 55, -1])
    n = after(m)
    m.state(820, 60, hits=False, pose={1: 31, 2: 40}, until=landed)
    m.state(821)
    m.hold = [r for r in m.hold if r[0] < n + 35]
    m.free(n + 35)
    thin(m)
    m.hit.append([n + 35, line(U(20), 80, 6 * 256, 6 * 256, 1, 6)])
    m.arm(n)
    e = thrown(m, "arremesso_d", 0, n, vira=[n])
    e["liga"] = {"model": 6, "label": "KUBI NAGE", "arremesso": 0}
    out[62] = e

    # Zantetsuha: a meia-lua que cruza a tela (cinco contatos).  O MAX solta
    # duas; as duas somam o teto dos supers.
    for sid, st, btn, vx, dano, src in ((85, 3000, "A", 4, 15, "zantetsuha/A/DM"),
                                        (86, 3010, "C", 17, 18, "zantetsuha/C/DM"),
                                        (87, 3020, "AC", 17, 12, "zantetsuha/SDM")):
        m = new()
        m.state(st, hits=False)
        m.safe(0, 29)
        # Nasce a 50 px (64 na origem): o raio de acerto do motor é 40 e o
        # rival colado fica a 18.
        ball = [[32, 50, 68, vx * 256, 0, dano, 90 if vx < 9 else 30, 2]]
        if sid == 87:
            ball.append([64, 50, 64, vx * 256, 0, dano, 30, 6])
        rows_of(out, sid, m.done(src, DM, bola=ball), sid, ["2363214", btn, 0],
                "ZANTETSUHA")

    # Zantetsu Tourouken: a corrida que pega e a sequência inteira
    for sid, st, btn, src in ((109, 3100, "B", "zantetsu_tourouken/DM"),
                              (110, 3120, "BD", "zantetsu_tourouken/SDM")):
        m = new()
        m.unroll(3100, 7, 64)
        m.state(st, 64)
        m.safe(0, 29)
        hit = m.hit[0][0]
        n = after(m, 3101)
        if sid == 109:
            t = m.state(3105, pose={1: 31})
        else:                               # recua e atravessa o rival
            m.state(3125, pose={1: 31})
            t = m.state(3126, pose={1: 31})
            stand(m, t + 163, t + 200, 64, 31)
        m.free(m.hit[-1][0])
        thin(m)
        m.arm(n)
        m.safe(n, m.t)
        rows_of(out, sid, thrown(m, src, DM if sid == 109 else SDM, n, hit), sid,
                ["2363214", btn, 0], "ZANTETSU TOUROUKEN")

    # Yamikari: agarra, some num giro da capa e corta quatro vezes sem ser visto
    m = new()
    m.state(3200, hits=False)
    m.safe(0, 29)
    seize(m, [0, -92, 55, 0], 1, 28)
    n = after(m)
    m.state(3200, 28, start=1, hits=False)
    a = m.state(3210, 191, hits=False)
    m.spr = [q for q in m.spr if q[0] <= a + 21 or q[1] >= 0]
    b = m.state(3211)
    m.vx = [[n, 0], [a + 8, 640], [a + 21, 0]]
    m.vy = [[a + 8, -1152, 0], [a + 21, 13 * 1152, 0], [a + 22, 0, 0]]
    m.xs = {k: 2.5 * max(0, min(13, k - a - 8)) for k in range(n, m.t)}
    X = 30
    for k in range(n, b, 2):
        cut = next((c for c in (36, 66, 93, 130) if 0 <= k - a - 52 - c < 8), None)
        m.hold.append([k, round(X - m.xs[k]), 0,
                       31 if k < a or cut is None else 34])
    m.free(b)
    # Cada corte: o vulto passa e fica o clarão.  Na origem são Explods; aqui
    # são quadros do corpo, que está invisível.
    for c, art in ((36, [(635, 2, -48, 16), (635, 2, -16, 32)]
                    + [(3210, i, 0, 0) for i in range(6)]),
                   (66, [(3202, 0, 0, 0), (3202, 0, 48, 0)]
                    + [(3211, i // 2, 0, 0) for i in range(6)]),
                   (93, [(3202, 1, 0, 0), (3202, 1, 16, -32)]
                    + [(3212, i // 2, 0, 0) for i in range(6)]),
                   (130, [(3202, 2, 0, 0), (3202, 3, 0, 48)]
                    + [(3213, 1, 0, -100)] * 3)):
        m.hit.append([a + 52 + c, line(U(17), 60, stop=2)])
        t = a + 52 + c
        for q in (*art, (-1, 0, 0, 0)):
            if t < b and m.spr[-1][1:5] != list(q):
                m.spr.append([t, *q, 0])
            t += 2
    m.spr.sort(key=lambda q: q[0])
    m.hit.append([b, line(1, 80, 1152, -1792, 1, 4)])
    thin(m)
    m.arm(n)
    m.safe(n, m.t)
    rows_of(out, 111, thrown(m, "yamikari/SDM", SDM, n), 111,
            ["6321463214", "A/C/AC", 0], "YAMIKARI")


MAX_SUPER = 120             # 90% dos SDM do KOF'98 ficam até 124 (de 200)
BUILD = {"krauser": krauser, "geese": geese, "mrbig": mrbig, "kasumi": kasumi,
         "vega": vega, "yuki": yuki, "john": john, "duckking": duckking,
         "eiji": eiji}


def main():
    out = {}
    for name, fn in BUILD.items():
        rows = {}
        fn(rows)
        for e in rows.values():             # nenhum super passa dos do arcade
            if e["src"].endswith("DM") and sum(h["dano"] for _t, h in e["hit"]) > MAX_SUPER:
                share(e["hit"], MAX_SUPER)
        out[name] = {str(s): e for s, e in sorted(rows.items())}
        for s, e in sorted(rows.items()):
            print(f"{name} {s} {e['src']} n {e['n']} tot {e['tot']} acertos "
                  f"{[(t, h['dano']) for t, h in e['hit']]} pousos {e['land']}")
    with open(OUT, "w") as fh:
        json.dump(out, fh, separators=(",", ":"))
    print(f"{OUT}: {os.path.getsize(OUT)} bytes")


if __name__ == "__main__":
    main()
