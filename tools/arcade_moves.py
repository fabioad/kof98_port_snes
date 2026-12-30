"""Golpes medidos na ROM do KOF'98 aplicados aos personagens do port.

A tabela tools/arcade_moves.json (tools/kof98_re/port_moves.py) descreve cada
golpe em ticks.  build_fight.build_char a usa nestes pontos:

  wire      golpes que o port não tinha: sid novo no estado de um parecido
  inject    antes da escolha de sprites: o golpe ganha a sua própria animação
  rebuild   depois do orçamento de upload: quadros definitivos, tick a tick
  hit_rows  antes de emitir DamageTab & cia.: uma linha de HitDef por acerto
  commands, chain_rules, costs   comandos, continuações e barra do arcade

e emit() grava os roteiros lidos por src/engine/arc_script.asm.
"""
import json
import os

import arcade_sounds
import input_motions

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TABLE = os.path.join(ROOT, "tools", "arcade_moves.json")
MUGEN = os.path.join(ROOT, "tools", "mugen_moves.json")     # tools/mugen_moves.py
SND_MAPS = ({}, {})             # sons do pacote -> SFX: por personagem e comum
ACTION = 30000                      # ação do AIR = 30000 + sid
KEEP_OPS = {7, 8, 9, 10, 14, 20, 24, 29, 30}    # som, brilho, explods...
GUARD_ANY, GUARD_HIGH, GUARD_LOW = 0b1010, 0b1001, 0b0100
_cache = None
# O mesmo lutador com outra roupa: usa as medidas do outro sem mudar nada
# (os sprites têm os mesmos números).  KIN, mais abaixo, é outra coisa: um
# parente com golpes próprios e tabela própria em arcade_moves.json.
SAME = {"kyonests": "kyo", "kyoash": "kyo"}


def measured(rows, name):
    """Linha de name numa tabela medida; as roupas de SAME usam a do original."""
    return rows.get(SAME.get(name, name))


# Dano medido no port / dano do arcade nos agarrões cujos estados não rendem o
# que a soma das linhas promete (compare_port.py --calibra).
SCALE = os.path.join(ROOT, "tools", "arcade_grab_scale.json")


# Corridas que prendem o rival (30/12/2026, MAME): do contato até o último
# acerto da série ele fica no chão a CAPTURE_DX px, venha do chão ou do ar.  O
# medidor só viu os acertos.  {sid: acertos com o rival preso}
CAPTURE_DX = 67
CAPTURE = {"robert": {85: 12, 86: 12}, "king": {85: 9, 86: 9, 108: 15},
           "kim": {107: 7, 108: 12}, "choi": {114: 11}}
CAPTURE["mrkarate"] = CAPTURE["robert"]


def held(name, sid, e):
    """Linhas "preso": [tick, dx, altura, pose] prende, [tick] solta."""
    n = CAPTURE.get(name, {}).get(sid)
    if not n or e.get("preso"):
        return e.get("preso", ())
    return [[e["parts"][1][0], CAPTURE_DX, 0, 0], [e["hit"][n - 1][0]]]


def table(name):
    global _cache
    if _cache is None:
        _cache = json.load(open(TABLE)) if os.path.exists(TABLE) else {}
        if os.path.exists(MUGEN):           # quem não está no KOF'98
            for who, moves in json.load(open(MUGEN)).items():
                _cache.setdefault(who, {}).update(moves)
    if os.environ.get("KOF_ARCADE_MOVES", "1") == "0":
        return {}
    only = os.environ.get("KOF_ARCADE_MOVES_ONLY")
    if only and SAME.get(name, name) not in only.split(","):
        return {}
    return {int(s): e for s, e in (measured(_cache, name) or {}).items()}


# Golpes que só o port tem e cuja entrada, no arcade, é de outro golpe:
# {sid: (movimento, botões, nome)}.  Ryuuko Ranbu (Takuma 85/86) e Shooting
# Dancer Step (Chris 109) ficam de fora: a versão do arcade já está no jogo.
PORT_COMMANDS = {
    "chris": {111: ("214", "B", "TAIYOU O IRU HONOO"),
              112: ("214", "D", "TSUKI O TSUMU HONOO")},
    "saisyu": {56: ("236", "B", "720 SHIKI ENJU"),
               57: ("236", "D", "720 SHIKI ENJU")},
    "shermie": {112: ("623", "A/C", "MUGETSU NO RAIUN")},
    "yashiro": {54: ("236", "A/C", "MUSEBU DAICHI"),
                55: ("214", "A/C", "NIRAGU DAICHI"),
                108: ("623", "B/D", "KUJIKU DAICHI")},
    "yuki": {49: ("236", "B/D", "OTOME NO SAKEBI"),
             51: ("624", "B/D", "KABAN BARRIER"),
             54: ("624", "A/C", "SABAORI 2000")},
    "billy": {62: None},        # carga de energia: já é um sistema de todos
}


def title(name, sid):
    """Nome do golpe no arcade para a lista de comandos."""
    e = table(name).get(str(sid)) or table(name).get(sid)
    if not e:
        return (PORT_COMMANDS.get(name, {}).get(sid) or ("",) * 3)[2]
    s = e["src"].split("/")[0].replace("_no_ar", "")
    return s.replace("_", " ").upper()


def kind(name, sid):
    """Grupo do golpe na lista: "max", "super", "throw", "command", "special"."""
    e = table(name).get(str(sid)) or table(name).get(sid)
    if not e:
        return "special" if PORT_COMMANDS.get(name, {}).get(sid) else ""
    if e["src"].endswith("SDM"):
        return "max"
    if e["src"].endswith("/DM"):            # o Hakki Kyaku não gasta barra
        return "special" if e["src"].startswith("hakki_kyaku") else "super"
    liga = e.get("liga", {})
    if "arremesso" in liga:
        return "throw"
    if "/" not in e["src"] and ("segura" in liga or len(liga.get("cmd", ("..",))[0]) == 1):
        return "command"
    return "special"


def _expand(rows, n, default=None):
    out, k = [], -1
    for t in range(n):
        while k + 1 < len(rows) and rows[k + 1][0] <= t:
            k += 1
        out.append(rows[k][1:] if k >= 0 else default)
    return out


def _ticks(frames):
    return [i for i, f in enumerate(frames) for _ in range(max(1, min(int(f[4]), 60)))]


def _first_active(frames):
    t = 0
    for f in frames:
        if f[6]:
            return t
        t += max(1, min(int(f[4]), 60))
    return None


def _warp(t, old, new):
    """Tempo t da linha antiga (total, 1º ativo) na nova."""
    (t0, a0), (t1, a1) = old, new
    if a0 and a1 and 0 < a0 < t0 and 0 < a1 < t1:
        return round(t * a1 / a0) if t <= a0 else \
            round(a1 + (t - a0) * (t1 - a1) / (t0 - a0))
    return round(t * t1 / max(1, t0))


def _atk_start(e):
    return next((t for t, a, _h in e["box"] if a), None)


def package_sounds(rows):
    """Sons de um pacote MUGEN, [[tick, grupo, item]]: o número do SFX ou o par,
    que vira voz.  Há um só canal de voz: a fala (grupo 10) não é cortada por
    um efeito."""
    talk = [t for t, g, _i in rows if g == 10]
    out = []
    for t, g, i in rows:
        k = SND_MAPS[0].get((g, i), SND_MAPS[1].get((g, i), (g, i)))
        if isinstance(k, tuple) and g != 10 and any(-8 < t - u < 30 for u in talk):
            continue
        out.append((t, k))
    return out


class Clip:
    """Golpe pronto para virar animação: um desenho e as caixas por tick."""

    def __init__(self, sid, e, old):
        self.sid, self.e = sid, e
        self.old_ticks = [max(1, min(int(f[4]), 60)) for f in old]
        self.old = (sum(max(1, min(int(f[4]), 60)) for f in old), _first_active(old))
        n = e["tot"]
        self.own = e["cover"] >= 0.7 and bool(e["spr"])
        self.new = (e["n"], _atk_start(e))
        box = _expand([[t, (a, h)] for t, a, h in e["box"]], n, (([], []),))
        self.atk = [tuple(map(tuple, b[0][0])) for b in box]
        self.hurt = [tuple(map(tuple, b[0][1])) for b in box]
        if self.own:
            self.draw = [(d[0], d[1], d[2], d[3], "H" if d[4] else "")
                         for d in _expand(e["spr"], n, e["spr"][0][1:])]
        else:
            # desenhos do port esticados sobre os tempos do arcade
            tk = _ticks(old)
            self.draw = []
            for t in range(n):
                u = _warp(t if t < e["n"] else e["n"] - 1,
                          self.new, self.old)
                f = old[tk[max(0, min(len(tk) - 1, u))]]
                self.draw.append((f[0], f[1], f[2], f[3], f[5]))
            if not any(self.hurt):
                self.hurt = [tuple(tuple(b) for b in old[0][7])] * n
        self.parts = e["parts"]
        self.arms = e.get("arms", [])
        self.cuts = {a for a, _b in self.parts}
        if "pega" in e:
            self.catch(old)
        if "proj" in e:
            self.cuts.add(min(n - 1, e["proj"]["tick"] + 1))
        elif "objeto" in e:
            self.cuts.add(min(n - 1, e["objeto"]))
        self.fall = {int(k): v for k, v in e.get("cai", {}).items()}
        self.som = arcade_sounds.schedule(e) if e.get("som") else \
            package_sounds(e["snd"]) if e.get("snd") else []

    def catch(self, old):
        """Agarrão do port: a caixa dele na hora em que o arcade pega."""
        n = self.e["n"]
        box = next((tuple(map(tuple, f[6])) for f in old if f[6]), ((0, -90, 36, 0),))
        win = self.e["pega"]
        if not win:                         # sem medição: a janela do port
            tk = [t for t, i in enumerate(_ticks(old)) if old[i][6]] or [1, 3]
            win = [min(tk[0], n - 2), min(tk[-1], n - 1)]
        for t in range(win[0], min(win[1], n - 1) + 1):
            self.atk[t] = box
        self.cuts.add(win[0])

    def old_start(self, i):
        return sum(self.old_ticks[:i])

    def free_object(self):
        """O port solta o objeto: os acertos dele saem do corpo."""
        hits = [r for r in self.e["hit"] if "obj" in r[1]]
        self.objdano = sum(r[1]["dano"] for r in hits)
        for _t, r in hits:
            for t in range(r["obj"][0], min(r["obj"][1], len(self.atk))):
                self.atk[t] = ()
        self.e = dict(self.e, hit=[r for r in self.e["hit"] if r not in hits])

    def merge_object(self):
        """Pilar ou onda sem linha em ProjTab: o alcance vai para o corpo."""
        for t, bx in self.e["proj"]["rows"]:
            if t < len(self.atk):
                self.atk[t] += tuple(map(tuple, bx))
        # a caixa já bate no 1º tick: a linha do acerto também
        t0 = next((t for t, a in enumerate(self.atk) if a), None)
        if self.e["hit"] and t0 is not None and t0 < self.e["hit"][0][0]:
            (_t, r), *rest = self.e["hit"]
            self.e = dict(self.e, hit=[[t0, r]] + rest)
        for a, b in self.parts[1:]:
            on = [t for t, _b in self.e["proj"]["rows"] if a <= t < b]
            at = [k for k, h in enumerate(self.e["hit"]) if a <= h[0] < b]
            if on and at and on[0] < self.e["hit"][at[0]][0]:
                hit = list(self.e["hit"])
                hit[at[0]] = [max(a + 1, on[0] - 3), hit[at[0]][1]]
                self.e = dict(self.e, hit=hit)

    def frames(self, draw=None):
        """Quadros do AIR; self.start = tick em que cada um começa."""
        draw = draw or self.draw
        out, self.start, prev = [], [], None
        for t, d in enumerate(draw):
            k = (d, self.atk[t], self.hurt[t])
            if k != prev or t in self.cuts or out[-1][4] >= 250:
                out.append([d[0], d[1], d[2], d[3], 1, d[4],
                            [tuple(b) for b in self.atk[t]],
                            [tuple(b) for b in self.hurt[t]]])
                self.start.append(t)
                prev = k
            else:
                out[-1][4] += 1
        # som de uma continuação: começa com um quadro (o tick do estado, que
        # serve ao golpe de uma parte só, segue contando depois do desvio)
        for t, _k in self.som if len(self.parts) > 1 else ():
            i = self.frame_at(t)
            u = t - self.start[i]
            if 3 < u < out[i][4] and not out[i][6]:
                out.insert(i + 1, [*out[i][:4], out[i][4] - u, *out[i][5:]])
                out[i][4] = u
                self.start.insert(i + 1, t)
        # quem espera o chão fica na última pose até pousar
        for i in set(self.fall) | {r[0] for r in self.arms if r[2] == "l"}:
            out[self.frame_at(self.parts[i][1] - 1)][4] = 255
        return [tuple(f) for f in out]

    def frame_at(self, t):
        i = 0
        while i + 1 < len(self.start) and self.start[i + 1] <= t:
            i += 1
        return i


# Ajustes por sid que um golpe novo herda do modelo.
WIRE_KEYS = ("extra_trans", "trans_drop", "frame_cap", "tick_cap", "tween_skip_sids",
             "hitdef_override", "hitdef_from_state", "hitdef_by_sid", "slice_damage",
             "slice_no_fall", "slices", "cmd_categories")


def _inherit(box, sid, model):
    """box com as entradas de model repetidas para sid."""
    if isinstance(box, dict):
        for a, b in ((model, sid), (str(model), str(sid))):
            if a in box and b not in box:
                box[b] = box[a]
        return box
    if not box:
        return box
    new = [sid if r == model else (sid,) + tuple(r[1:]) for r in box
           if r == model or isinstance(r, (list, tuple)) and r and r[0] == model]
    return type(box)(list(box) + [r for r in new if r not in box])


def wire(name, cfg, anims, shared=()):
    """Golpes novos: um sid livre no estado do golpe mais parecido."""
    moves = cfg["moves"]
    for sid, e in sorted(table(name).items()):
        m = e.get("liga", {}).get("model")
        if m is None:
            continue
        if sid in moves or m not in moves:
            print(f"{name}: arcade {e['src']}: sid {sid} ocupado ou sem modelo {m}")
            continue
        moves[sid] = moves[m]
        cfg["anims"][sid] = anims[sid] = anims[m]
        for k in WIRE_KEYS:
            if k in cfg:
                cfg[k] = _inherit(cfg[k], sid, m)
        for t in shared:
            if name in t:
                t[name] = _inherit(t[name], sid, m)
    for s in range(98, max(moves) + 1):         # AnimTab não tem buracos
        anims.setdefault(s, 5000)
        cfg["anims"].setdefault(s, 5000)


# Golpes só do port em que o corpo batia no próprio quadro do comando: a caixa
# começa quando a bola sai.
EARLY = {"lucky": {108: 5, 109: 5, 111: 9}}


def inject(name, cfg, air, anims, slices, projs, snd=({}, {})):
    """Troca a animação dos golpes medidos.  Guarda os Clip em cfg['_arc']."""
    global SND_MAPS
    SND_MAPS = (snd[0].get(name, {}), snd[1])
    arc = cfg["_arc"] = {}
    gone = cfg["_arc_gone"] = set()             # partes que viraram continuação
    for r in cfg.get("rekka", ()):
        if r[0] in table(name):
            gone |= set(r[1:]) - {0xFF}
    if gone:
        cfg["rekka"] = [r for r in cfg["rekka"] if r[0] not in table(name)
                        and r[0] not in gone]
    for sid, e in table(name).items():
        m = e.get("projde") or e.get("liga", {}).get("model")
        if ("proj" in e or "objeto" in e or "bola" in e) and sid not in projs and m in projs:
            projs[sid] = projs[m]
        if sid not in anims or anims[sid] not in air:
            print(f"{name}: arcade {e['src']}: sid {sid} sem animação no port")
            continue
        if "cena" in e and sid in projs and projs[sid][0]:
            # chama parada: o port soltava um tiro que atravessava a tela
            e = {k: v for k, v in e.items() if k != "tiros"}
            e["bola"] = e["cena"]
        old = list(air[anims[sid]][0])
        if sid in slices:
            _a, lo, hi = slices[sid]
            old = old[lo:None if hi is None else hi + 1] or old
        c = Clip(sid, e, old)
        p = e.get("proj")
        if p and (sid not in projs or "bola" in e):
            c.merge_object()
        if sid in projs and not p and "objeto" not in e and "bola" not in e:
            projs.pop(sid)              # no arcade o corpo é que bate
        if sid in projs and not p:
            c.free_object()
        arc[sid] = c
        air[ACTION + sid] = (c.frames(), -1)
        anims[sid] = ACTION + sid
        slices.pop(sid, None)
        cfg.get("slice_hits", {}).pop(sid, None)
    for sid, t in EARLY.get(name, {}).items():      # caixa ativa já na entrada
        if sid in anims and anims[sid] in air and sid not in arc:
            fr, loop = air[anims[sid]]
            out, at = [], 0
            for f in fr:
                out.append((*f[:6], (), *f[7:]) if at < t else f)
                at += max(1, f[4])
            air[ACTION + sid] = (out, loop)
            anims[sid] = ACTION + sid
    if arc:
        cfg["super_lock_off"] = sorted(set(cfg.get("super_lock_off", ())) | set(arc))
        cfg["velset_sids"] = sorted(set(cfg.get("velset_sids", ())) | set(arc))
        print(f"{name}: {len(arc)} arcade timelines "
              f"({sum(not c.own for c in arc.values())} on the port's own art)")
    return arc


def rebuild(cfg, anim_tables, spr_ids, upload, chunk, scale):
    """Quadros finais: cada desenho novo fica o tempo que o upload pede,
    tirado dos seguintes; o tempo total do golpe não muda."""
    for sid, c in cfg.get("_arc", {}).items():
        n = c.e["tot"]
        need = lambda d: max(1, -(-upload.get((d[0], d[1]), 0) // chunk))
        draw, last = [], None
        for d in c.draw:                    # sem lugar na ROM: segura o vizinho
            if (d[0], d[1]) in spr_ids:
                last = d
            draw.append(last)
        first = next((d for d in draw if d), None)
        if first is None:
            raise SystemExit(f"arcade sid {sid}: nenhum desenho na ROM")
        draw = [d or first for d in draw]
        out, hold = [], 0
        for t in range(n):
            if t in c.cuts:
                hold = 0
            if hold > 0 and out[-1] != draw[t]:
                out.append(out[-1])
            else:
                if not out or out[-1][:2] != draw[t][:2]:
                    hold = need(draw[t])
                out.append(draw[t])
            hold -= 1
        c.missing = len({d[:2] for d in c.draw} - set(spr_ids))
        anim_tables[sid] = (scale(c.frames(out)), -1)


def releases(cfg, projs):
    """{sid: quadro de soltura}"""
    out = {}
    for s, c in cfg.get("_arc", {}).items():
        if s in projs and "bola" in c.e:
            out[s] = 30
            continue
        t = c.e["proj"]["tick"] + 1 if "proj" in c.e else c.e.get("objeto")
        if s in projs and t is not None:
            f = c.frame_at(min(t, c.e["tot"] - 1))
            out[s] = min(30, f)         # 30 = quem solta é o roteiro
            if f >= 30:
                c.shot = t
    return out


WORLD = 224 / 256       # px do port por px do arcade (AmScale em arc_script.asm)


def tune_projs(name, cfg, projs):
    """Velocidade e dano do objeto medidos no arcade.  Dano 0 = só o desenho:
    as caixas de um objeto parado estão no corpo de quem o soltou.  O dano é
    por contato; compare_port.py --calibra corrige os que batem várias vezes."""
    fix = measured(json.load(open(SCALE)), name) or {} if os.path.exists(SCALE) else {}
    for s, c in cfg.get("_arc", {}).items():
        p = c.e.get("proj")
        own = getattr(c, "objdano", 0)
        if s not in projs or not (p or c.e.get("parado") or own or c.e["hit"]):
            continue
        vx, dmg, anim, guard = projs[s][:4]
        if not p:
            dmg = max(1, min(127, round(own * fix.get(str(s), .3)))) if own else 0
        else:
            if vx and abs(p["vx"]) > 128:
                v = min(2047, round(abs(p["vx"]) * WORLD))
                vx = v * (1 if vx > 0 else -1)
            if c.e["hit"]:
                mine = [h for t, h in c.e["hit"] if t < c.e["n"]] or [c.e["hit"][0][1]]
                total = sum(h["dano"] for h in mine)
                # o objeto levanta o rival: 1 = num contato só, 5 = no último
                if mine[-1].get("fall") and not any(c.atk) and name != "chin":
                    c.launch = 5 if len(mine) > 1 else 1
                five = getattr(c, "launch", 5 if 85 <= s <= 89 else 1) == 5
                dmg = total / 5 if five else total
                dmg = max(1, min(127, round(dmg * fix.get(str(s), 1))))
        projs[s] = (vx, dmg, anim, guard)


# Sem medida do arcade própria, mas do mesmo elenco.
CLASSIC_EXTRA = ("orochichris", "orochishermie", "orochiyashiro", "omegarugal")


def one_shot(name, cfg, projs):
    """Sids que só saem com a tela livre do projétil anterior: os que o arcade
    marca ("projétil único na tela") e os tiros que só o port tem."""
    if not table(name) and name not in CLASSIC_EXTRA:
        return set()
    arc = cfg.get("_arc", {})
    return ({s for s, c in arc.items() if c.e.get("unico")}
            | {s for s, r in projs.items() if s >= 48 and s not in arc and abs(r[0]) > 128})


def hit_rows(cfg, move_rows, nsid, scale):
    """Linhas de HitDef por acerto, depois das nsid linhas dos estados."""
    lines = {}
    for sid, c in sorted(cfg.get("_arc", {}).items()):
        e = c.e
        base = dict(move_rows[sid])
        c.lines = []
        nxt = e.get("captura")
        air = e.get("alvo", (0, 0))[1] > 0  # agarrão que pega no ar
        if e.get("grab"):
            if "pega" in e:                 # a caixa já diz quando pega
                move_rows[sid]["active"] = 1
            if nxt and base.get("p2state", 0xFF) == 0xFF and \
                    move_rows[nxt].get("p2state", 0xFF) != 0xFF:
                move_rows[sid] = dict(move_rows[nxt], active=1)
            m = e.get("liga", {}).get("model")
            if m is not None and base.get("p2state", 0xFF) == 0xFF and \
                    move_rows[m].get("p2state", 0xFF) != 0xFF:
                move_rows[sid] = dict(move_rows[m], active=1)
            if air:
                move_rows[sid].update(throw=0, guard=0)
            continue
        if not e["hit"] or not any(c.atk):
            continue
        base.update(active=1, p2state=0xFF, p1mugen=-1, throw=0, trip=0,
                    animtype=base.get("animtype") or 2,
                    guard=GUARD_HIGH if e["alto"] else GUARD_LOW if e["baixo"]
                    else GUARD_ANY, low=int(bool(e["baixo"])))
        base.pop("target_flags", None)
        base["gdamage"] = max(1, base.get("gdamage", 0))
        base["grvx"] = base.get("grvx") or 1008
        for k, (t, h) in enumerate(e["hit"]):
            vx, vy = int(h["vx"] * scale), int(h["vy"] * scale)
            r = dict(base, damage=h["dano"], hittime=min(250, h["st"]),
                     slidetime=h["slide"], gvx=vx, gvy=vy, avx=vx,
                     avy=min(vy, -0x300) if h["slide"] or not vy else vy,
                     fall=h.get("fall", 0), p1pause=h["stop"], p1gpause=h["stop"],
                     p2pause=h["stop"], umfe_pause=min(62, h["stop"]) or None)
            if h.get("livre"):              # cancelado: perde o "alto"
                r.update(guard=GUARD_ANY, low=0)
            if h.get("agarra"):             # pega quem está no chão, sem defesa
                r.update(throw=int(not air), guard=0, gdamage=0)
            if h.get("indef"):              # golpe comum, mas sem defesa
                r.update(guard=0)
            if h.get("defende"):            # corrida que segura, mas é golpe
                r.update(throw=0, guard=GUARD_ANY, gdamage=1)
            if h.get("ar") or e.get("preso") and h["vy"] < 0:
                r["animtype"] = 3           # arremessado: pose de quem voa
            if h.get("gst"):
                r["guardtime"] = min(120, h["gst"])
            if k == 0:
                move_rows[sid] = r
            r = dict(r, active=0)           # sem custo de juggle por acerto
            key = json.dumps(r, sort_keys=True, default=str)
            if key not in lines:
                lines[key] = len(move_rows)
                move_rows.append(r)
            c.lines.append([t, lines[key]])
    if len(move_rows) > 256:
        raise SystemExit(f"{len(move_rows)} linhas de HitDef não cabem num byte")


def trans_rows(cfg, trows):
    """Um golpe medido vai do início ao fim no próprio sid."""
    arc = cfg.get("_arc", {})
    out = []
    for r in trows:
        c = arc.get(r[0])
        if r[0] in cfg.get("_arc_gone", ()) and not c:
            r = (r[0], 0, 0, 0)
            if r in out:
                continue
        if c and (r[2] in (0, 1, 2, 6) or r[2] in (3, 4) and not c.e.get("grab")):
            if not (r[2] == 0 and r[1] == 0):
                continue
        out.append(r)
    # agarrão que erra: sem a saída de fim de animação, a regra "se acertar"
    # segura o último quadro para sempre
    for sid in {r[0] for r in out if r[0] in arc}:
        if not any(r[0] == sid and r[2] == 0 for r in out):
            at = next(i for i, r in enumerate(out) if r[0] == sid)
            out.insert(at, (sid, 0, 0, 0))
    return out


def grab_damage(name, cfg, acts, move_rows, trows, state_to_sid):
    """Agarrões do port com o dano total do arcade: escala a captura, os
    HitDef e os TargetLifeAdd de todos os estados que ela percorre.  Devolve
    os sids com o HitDef alterado."""
    arc, done, own, changed = cfg.get("_arc", {}), {}, {}, set()
    fix = measured(json.load(open(SCALE)), name) or {} if os.path.exists(SCALE) else {}
    edges, twin = {}, {}
    for a, b, kind, arg in trows:
        if b and a != b and not (kind == 5 and arg & 15):
            edges.setdefault(a, []).append(b)
    grabs = [(s, c) for s, c in sorted(arc.items())
             if c.e.get("grab") and c.e.get("total")]
    # a versão mais fraca manda quando duas dividem os mesmos estados
    for sid, c in sorted(grabs, key=lambda r: r[1].e["total"]):
        chain, todo = [], [sid]
        while todo:
            s = todo.pop()
            if s in chain or s != sid and s in arc:
                continue
            chain.append(s)
            p1 = state_to_sid.get(move_rows[s].get("p1mugen", -1))
            todo += edges.get(s, []) + ([p1] if p1 else [])
        rows = [(s, i) for s in chain for i, r in enumerate(acts.get(s, ()))
                if r[1] in (3, 19) and r[2] < 0]
        hits = [s for s in chain if s == sid or
                move_rows[s].get("active", 0) > 0 and move_rows[s]["damage"] > 0]
        total = c.e["total"]
        if os.environ.get("KOF_GRAB_LOG"):
            print(f"GRAB {name} {sid} total {total} estados {chain} vida "
                  f"{[(s, acts[s][i][2]) for s, i in rows]} golpes "
                  f"{[(s, move_rows[s]['damage']) for s in hits]}")
        ks = fix.get(str(sid), 1)
        key = (total, *sorted(set(chain) - {sid}))
        if key in twin and len(key) > 1 and not any(s == sid for s, _i in rows):
            move_rows[sid]["damage"] = move_rows[twin[key]]["damage"]
            changed.add(sid)                # a outra versão, com os mesmos estados
            continue
        twin[key] = sid
        old = [s for s in dict.fromkeys([r[0] for r in rows] + hits) if s in done]
        if old:                             # estados já escalados por outra versão
            part = sum(-acts[s][i][2] for s, i in rows if s in done) + \
                sum(move_rows[s]["damage"] for s in hits if s in done)
            rows = [r for r in rows if r[0] not in done]
            hits = [s for s in hits if s not in done]
            if rows or total - part >= 1 and not any(
                    r[1] in (3, 19) for s in old for r in acts.get(s, ())):
                total = max(1, total - part)
            else:
                c.mul = max(1, min(255, round(32 * total / max(done[s] for s in old) * ks
                                              / max(own[s] for s in old))))
                move_rows[sid]["damage"] = 0
                changed.add(sid)
                continue
        total = round(total * ks)
        first = move_rows[sid]["damage"]
        have = sum(-acts[s][i][2] for s, i in rows) + \
            sum(max(1, move_rows[s]["damage"]) for s in hits)
        if not rows and hits == [sid]:
            move_rows[sid]["damage"] = total
        else:
            f, acc, got = total / have, 0, 0
            for s in hits:
                d = max(1, move_rows[s]["damage"])
                acc += d * f
                new = min(255, max(1, round(acc) - got)) if first or s != sid else 1
                got += new
                move_rows[s]["damage"] = new if first or s != sid else 0
            for s, i in rows:
                r = acts[s][i]
                acc += -r[2] * f
                new = max(1, min(127, round(acc) - got))
                got += new
                acts[s][i] = (r[0], r[1], -new, r[3])
        changed |= set(hits)
        for s in hits + [r[0] for r in rows]:
            done[s] = c.e["total"]
            own[s] = ks
    return changed


def act_rows(cfg, sid, rows, voice):
    """Sons do arcade, ou os do golpe antigo nos tempos do novo; efeitos do
    golpe antigo.  voice(chave) -> número do clipe na tabela do personagem."""
    c = cfg["_arc"][sid]
    out = {}
    for t, k in c.som:
        arg = voice(k) if isinstance(k, tuple) else k
        at = 0x80 | t if t < 127 and len(c.parts) == 1 else c.frame_at(t)
        out.setdefault((at, 7, arg, 0))
    while len(out) > 14:                    # o motor lê 16 linhas: sobra o balanço
        k = next((r for r in list(out)[::-1] if r[2] == 0), list(out)[-1])
        del out[k]
    for t, n in c.e.get("cura", ()):        # recupera n de vida
        out.setdefault((0x80 | t, 25, n, 0))
    for frame, op, arg, cond in rows or ():
        if op not in KEEP_OPS or op == 7 and c.som:
            continue
        t = frame & 0x7F if frame & 0x80 else c.old_start(frame)
        t = min(c.e["n"] - 1, max(0, _warp(t, c.old, c.new)))
        out.setdefault((c.frame_at(t), op, arg, cond))
    # o motor varre 16 linhas na entrada do estado e a cada quadro, e 64 por
    # tick: as da entrada, as de quadro (sons primeiro) e as de tick
    first = [r for r in out if r[0] == 0x80][:15]
    elem = sorted((r for r in out if r[0] < 0x80), key=lambda r: r[1] != 7)
    elem = sorted(elem[:16 - len(first)], key=lambda r: r[0])
    return first + elem + sorted(r for r in out if r[0] > 0x80)[:40]


def throw_rows(name, rows):
    """Arremesso C (estado 75): golpe do port, dano total do arcade."""
    if not table(name) or not rows:
        return rows
    with open(os.path.join(ROOT, "tools", "arcade_throws.json")) as fh:
        want = measured(json.load(fh), name)
    at = [i for i, r in enumerate(rows) if r[1] == 3 and (r[2] & 0x80)]
    if not want or not at:
        return rows
    rows = list(rows)
    if name == "rugal":                     # o rival já foi solto na última
        rows.pop(at.pop())
    have = sum(256 - (rows[i][2] & 0xFF) for i in at)
    acc = got = 0
    for i in at:
        f, op, arg, cond = rows[i]
        acc += (256 - (arg & 0xFF)) * (want - 1) / have     # o agarrão já tira 1
        new = max(1, round(acc) - got)
        got += new
        if name == "yuri":                  # idem: um quadro antes de soltar
            f -= 1
        rows[i] = (f, op, -new, cond)
    return rows


DIRS = {"1": 10, "2": 2, "3": 6, "4": 8, "6": 4, "7": 9, "8": 1, "9": 5}
BTNS = {"A": 1, "C": 2, "B": 4, "D": 8}
TWIN = {"A": "C", "C": "A", "B": "D", "D": "B"}
# Como a lista de comandos escreve os atalhos.
SHOWN = {"246": "21416"}


def elements(motion, bits):
    """[(direção, botão)...]; [4]6 = carga, * = bater o botão."""
    if motion == "*":
        return [(0, bits)] * 4
    out, charge = [], 0
    for ch in motion:
        if ch in "[]":
            charge = 32 * (ch == "[")
        else:
            out.append((DIRS[ch] | charge, 0))
    return out + [(0, bits)]


def _command_key(elems):
    if not input_motions.is_motion(elems):
        return ("*" * (len(elems) > 1), elems[-1][1] if elems else 0)
    form = input_motions.normal_form(elems)
    return ({"626": "623", "424": "421"}.get(form, form), elems[-1][1])


# O despachante do arcade aceita o Psycho Sword no chão e no ar; o Shining
# Crystal Bit MAX também, mas só a versão aérea foi medida.
GROUND_AND_AIR = {("athena", 49), ("athena", 58), ("athena", 88)}


def commands(name, cfg, rules, cmddefs, display_defs, move_ids, shortcuts):
    """Os golpes medidos saem com o comando do arcade; os que o port tem a
    mais ficam com o seu, se nenhum outro o usa."""
    want, group = [], {}
    for sid, c in sorted(cfg.get("_arc", {}).items()):
        cmd = c.e.get("liga", {}).get("cmd")
        if cmd:
            group.setdefault((c.e["src"].split("/")[0], c.e["src"].endswith("SDM"),
                              c.e["src"].endswith("/DM"), cmd[2]), []).append((sid, cmd))
    taken = {tuple(cmd) for rows in group.values() for _s, cmd in rows}
    for rows in group.values():
        for k, (sid, (motion, btn, air)) in enumerate(rows):
            if not btn:                         # medido com um botão qualquer
                btn = "AC"[k:k + 1] if len(rows) > 1 else "A/C"
            elif TWIN.get(btn) and (motion, TWIN[btn], air) not in taken:
                btn += "/" + TWIN[btn]
            for b in btn.split("/"):
                want.append((sid, motion, b, air))
    keys, new = {}, []
    for sid, motion, btn, air in want:
        el = elements(motion, sum(BTNS[b] for b in btn))
        keys.setdefault(_command_key(el), []).append((sid, air))
    mine = {w[0] for w in want}
    label = {}
    for r in rules:
        if r.get("label"):
            label.setdefault(r["state"], r["label"])
    kept, have = [], set()
    port = PORT_COMMANDS.get(name, {}) if table(name) else {}
    rules[:] = [r for r in rules if r["state"] not in port]
    for r in rules:
        rec = cmddefs.get(r["motion"])
        s = r["state"]
        if s in cfg.get("_arc_gone", ()) and s not in cfg["_arc"]:
            continue
        if rec and rec[1] and s >= 48 and s not in (67, 69, 74, 94, 95, 96, 97) \
                and not r.get("cmdnormal"):
            key = _command_key(rec[1])
            hit = keys.get(key, ())
            air = r["posture"] == 4
            if s in mine:
                if not any(x[0] == s for x in hit):
                    continue
                if any(x == (s, int(air)) for x in hit):
                    have.add((s, key, int(air)))
                elif any(x[0] != s and x[1] == air for x in hit):
                    continue
                elif (name, s) not in GROUND_AND_AIR:   # só vale onde o arcade aceita
                    continue
            elif any(x[1] == air for x in hit) and not (r["held"] or rec[0]):
                if not r.get("shortcut"):
                    print(f"{name}: sid {s} perde o comando {key} para "
                          f"{sorted({x[0] for x in hit})}")
                continue
        kept.append(r)
    for sid, motion, btn, air in want:
        bits = sum(BTNS[b] for b in btn)
        el = elements(motion, bits)
        if (sid, _command_key(el), air) in have:
            continue
        key = f"ARC{motion}{btn}{'j' * air}"
        cmddefs[key] = (0, el, 31 if motion == "*" else 30)
        display_defs[key] = (0, elements(SHOWN.get(motion, motion), bits), 30)
        liga = cfg["_arc"][sid].e["liga"]
        lab = label.get(sid) or liga.get("label") or label.get(liga.get("model")) or \
            cfg["_arc"][sid].e["src"].split("/")[0].replace("_", " ").upper()[:20]
        new.append({"motion": key, "held": 0, "nheld": 0, "posture": 4 if air else 3,
                    "dist": 0, "nstate": 0, "state": sid, "mstate": move_ids[sid],
                    "label": lab})
    for sid, own in port.items():
        motion, btns, lab = own or ("", "", "")
        for b in btns.split("/") if own else ():
            key, el = f"ARC{motion}{b}", elements(motion, BTNS[b])
            assert _command_key(el) not in keys, (name, sid, motion, b)
            cmddefs[key] = (0, el, 30)
            display_defs[key] = (0, elements(SHOWN.get(motion, motion), BTNS[b]), 30)
            new.append({"motion": key, "held": 0, "nheld": 0, "posture": 3,
                        "dist": 0, "nstate": 0, "state": sid,
                        "mstate": move_ids[sid], "label": lab})
    rules[:] = kept + shortcuts(new, cmddefs)
    for sid, c in sorted(cfg.get("_arc", {}).items()):
        s = c.e.get("liga", {}).get("segura")   # direção segurada + um botão
        thr = c.e.get("liga", {}).get("arremesso")      # de perto, frente ou trás
        if thr is not None:
            dist = 0x80 | 40
            btn = c.e["liga"].get("btn", "D")
            if not thr:                         # o do port fica só com o C
                old = [r for r in rules if r["state"] == 74]
                dist = max([dist] + [r["dist"] for r in old if r["dist"] & 0x80
                                     and not r["dist"] & 0x40])
                rules[:] = [r for r in rules if r["state"] != 74 or
                            btn == "D" and cmddefs[r["motion"]][1] != [(0, BTNS["D"])]]
            for d in ("642" if thr else "64"):
                for b in ("CD" if thr else btn):
                    held = {"6": 4, "4": 8, "2": 2}[d]
                    key = f"ARCT{d}{b}{'j' * thr}"
                    cmddefs[key] = (0, [(0, BTNS[b])], 8)
                    display_defs[key] = (0, [(held, BTNS[b])], 8)
                    rules.append({"motion": key, "held": held, "nheld": 0 if thr else 3,
                                  "posture": 4 if thr else 1, "dist": dist,
                                  "nstate": 0, "state": sid, "mstate": move_ids[sid],
                                  "label": c.e["liga"].get("label", ""),
                                  "cmdnormal": True, "arremesso": True})
            mine.add(sid)
        if not s:
            continue
        d, b, air = int(s[0]), BTNS[s[1]], s[2]
        held = {6: 4, 4: 8, 3: 6, 2: 2, 1: 10}[d]
        key = f"ARCN{d}{s[1]}{'j' * air}"
        cmddefs[key] = (0, [(0, b)], 8)
        display_defs[key] = (0, [(held, b)], 8)
        rules.append({"motion": key, "held": held, "nheld": 0,
                      "posture": 4 if air else 3, "dist": 0, "nstate": 0,
                      "state": sid, "mstate": move_ids[sid],
                      "label": c.e["liga"].get("label", ""), "cmdnormal": True})
        mine.add(sid)
    lost = sorted({r["state"] for r in rules} ^ ({r["state"] for r in rules} | mine))
    if lost:
        print(f"{name}: sem comando: {lost}")


HOLD = {"segurar": 1, "soltar": 2, "qualquer": 5, "cima": 6}


CANCELS = os.path.join(ROOT, "tools", "arcade_cancels.json")
# versões que usam as medidas de outro personagem (tools/kof98_re/sprite_map.py)
KIN = {"orochichris": "chris", "orochishermie": "shermie",
       "orochiyashiro": "yashiro", "omegarugal": "rugal"}
FAST = (5, 7, 19, 21)                       # normais fracos


def cancel_row(name, cfg, frames, never, cmdn):
    """Linha do CancelTab (super_lock.asm) sem a cauda dos supers.

    frames: {sid: quadros}; never: normais que não cancelam e cmdn: golpes de
    comando, para quem não tem medição."""
    arc = measured(json.load(open(CANCELS)), KIN.get(name, name)) if table(name) else None
    out = []
    for key in [5, 6, 7, 8, *range(19, 27)] + ["5c", "6c", "7c", "8c"]:
        sid = int(str(key).rstrip("c"))
        fr = frames.get(sid) or [(0, 0, 0, 0, 1, "", [], [])]
        tk = [max(1, min(int(f[4]), 60)) for f in fr]
        if arc:
            w = arc["normais"].get(str(key)) or arc["normais"].get(str(sid))
            a, b, cls, r, s, on = w
            # os quadros do port podem começar a bater noutro tick
            hot = next((sum(tk[:i]) + 1 for i, f in enumerate(fr) if f[6]), on)
            d = hot - on if on and str(key) == str(sid) else 0
            if d:
                print(f"{name}: normal {key} bate no tick {hot}, arcade {on}")
            a, b = (max(1, a + d), b + d) if a else (0, 0)
            r, s = (max(1, r + d), s + d) if r else (0, 0)
            out += [min(a, 255), min(b, 62) | (64 if cls == 1 else 0) if a else 0,
                    min(r, 255), min(s, 127) if r else 0]
            continue
        t, third = 0, sum(tk) // 3          # regra antiga: contato + 1/3
        for d in tk:
            if t >= third:
                break
            t += d
        n = key in ("8c",) or sid != 8
        ok = sid not in never and n
        out += [t + 1 if ok else 0, 63 if ok else 0,
                6 if sid in FAST else 0, 255]
    rows = []
    if arc:
        w = arc["normais"].get("67")
        if w and w[0]:
            rows.append((67, w[0], w[1], w[0], w[1]))
        for sid, c in sorted(cfg.get("_arc", {}).items()):
            a, b = c.e.get("cancel"), c.e.get("cvcancel")
            if a and "cv" in c.e:           # só os ticks do golpe normal
                a = [a[0], min(a[1], c.e["n"] - 1)]
            if a or b:
                b = b or ([255, 255] if "cv" in c.e else a)
                a = a or [254, 254]
                rows.append((sid, *(min(m, v + 1) for v, m in
                                    zip((*a, *b), (255, 252, 255, 252)))))
    else:
        rows = [(s, 1, 252, 1, 252) for s in cmdn]
    for r in rows:
        out += r
    return tuple(out) + (0xFF,)


def chain_rules(name, cfg, cmddefs):
    """Comandos das continuações: estados fictícios de 128 em diante, que só a
    escuta de arc_script.asm aceita."""
    codes = cfg["_arc_codes"] = {}
    rules = []
    # grab_follow: the command a grab animation of the port listens for
    # (TransTab kind 5 with the low nibble set); it is always code 128
    lists = [[[0, 0, [[cfg["grab_follow"]]]]]] if cfg.get("grab_follow") else []
    for esc in lists + [c.e.get("escuta", ())
                        for _s, c in sorted(cfg.get("_arc", {}).items())]:
        for row in esc:
            for cmd, *_r in row[2]:
                if cmd.split()[0] in HOLD or cmd in codes:
                    continue
                motion, _, btn = cmd.partition("+")
                if not btn:
                    motion, btn = "", motion
                codes[cmd] = 128 + len(codes)
                for b in btn.split("/"):
                    key = f"FOL{motion}{b}"
                    cmddefs[key] = (0, elements(motion, BTNS[b]), 30)
                    rules.append({"motion": key, "held": 0, "nheld": 0, "posture": 7,
                                  "dist": 0, "nstate": 0, "state": codes[cmd],
                                  "hidden": True})
    rules.sort(key=lambda r: -input_motions.full_length(cmddefs[r["motion"]][1]))
    return rules


def promote(name, rules, cmddefs):
    """Mesmo movimento: quem pede mais botões (A+C, R = C+D) vem antes de quem
    pede um só, senão nunca sai."""
    if not table(name):
        return
    def key(r):
        el = cmddefs[r["motion"]][1]
        if not el or not input_motions.is_motion(el):
            return None, 0
        form, bits = _command_key(el)
        return form, 10 if bits == 32 else bits
    for r in list(rules):
        form, bits = key(r)
        if not form or bin(bits).count("1") < 2:
            continue
        at = next(i for i, q in enumerate(rules) if q is r)
        for i, q in enumerate(rules[:at]):
            f, b = key(q)
            if f == form and b != bits and b & bits == b and b:
                rules.insert(i, rules.pop(at))
                print(f"{name}: sid {r['state']} antes do {q['state']} (mais botões)")
                break


# esquiva, rolamentos e ativação do MAX: comandos e custos são do motor
SYSTEM = (69, 94, 95, 96)


def costs(cfg):
    """{sid: barra}: DM = 1 nível, SDM = 3 (1 em modo MAX)."""
    out = {}
    for sid, c in cfg.get("_arc", {}).items():
        if sid in SYSTEM:                       # a ativação do MAX guarda o seu
            continue
        lv = c.e["src"].rsplit("/", 1)[-1]
        # os supers Orochi do Chris, da Shermie e do Yashiro comuns usam comandos
        # do port, e pagam como os outros
        paid = "cmd" in c.e.get("liga", {}) or \
            lv in ("DM", "SDM") and "_orochi/" in c.e["src"]
        if not paid or c.e["src"].startswith("hakki_kyaku"):
            out[sid] = c.e.get("ganho", (0, 0))[0]
        else:
            out[sid] = -1000 if lv == "DM" else 0 if lv != "SDM" else \
                -1000 if 85 <= sid <= 89 else -3000
    return out


def max_sids(name, sids):
    """Quais dos sids 85-89 são SDM."""
    for sid, e in table(name).items():
        if 85 <= sid <= 89:
            (sids.add if e["src"].endswith("/SDM") else sids.discard)(sid)
    return sids


def _w(v):
    return f"${int(v) & 0xFFFF:04X}"


def smooth(walk, stops, tol=128):
    """Junta velocidades vizinhas: o corpo nunca sai mais de tol/256 px do
    trajeto medido.  Parado continua parado e a última de cada trecho fica."""
    out = []
    stops = sorted({0, *stops, 1 << 30})
    for lo, hi in zip(stops, stops[1:]):
        rows = sorted((t, v) for t, v in walk if lo <= t < hi)
        if len(rows) < 3:
            out += rows
            continue
        t0, tz = rows[0][0], rows[-1][0]
        vs = []
        for (t, v), (u, _v) in zip(rows, rows[1:]):
            vs += [v] * (u - t)
        i = 0
        while i < len(vs):
            best, tot = 1, 0
            if vs[i]:
                pos = [0]
                for j in range(i, min(len(vs), i + 24)):
                    if not vs[j] and vs[j:j + 4] == [0] * len(vs[j:j + 4]):
                        break               # parou mesmo
                    pos.append(pos[-1] + vs[j])
                    n = len(pos) - 1
                    if all(abs(q - pos[-1] * k / n) <= tol for k, q in enumerate(pos)):
                        best = n
                tot = round(pos[best] / best)
            else:
                while i + best < len(vs) and not vs[i + best]:
                    best += 1
            if not out or out[-1][1] != tot or out[-1][0] < t0:
                out.append((t0 + i, tot))
            i += best
        if out[-1][1] != rows[-1][1] or out[-1][0] < t0:
            out.append((tz, rows[-1][1]))
    return out


def script(name, cfg, scale):
    """Texto .asm dos roteiros de um personagem."""
    out, index = [], []
    size = 0
    for sid, c in sorted(cfg.get("_arc", {}).items()):
        e = c.e
        ev = []                             # (tick, ordem, texto, bytes)
        for t in e["land"]:
            ev.append((t, 0, ".db {w},3", 2))
        aim = next((t for t, v in e["vx"] if v), None) if e.get("mira") else None
        if aim is not None:                 # salto que mira o rival
            ev.append((aim, 1, ".db {w},13", 2))
        if e.get("vira") and "splash" in e["src"]:      # atravessa o rival
            ev.append((e["parts"][1][0], 0, ".db {w},17", 2))
        ev += [(t, 0, ".db {w},16", 2) for t in e.get("vira", ())]
        ev += [(t, 0, ".db {w},17", 2) for t in e.get("passa", ())]
        ev += [(t, 0, f".db {{w}},30,{k}", 3) for t, k in e.get("casa", ())]
        ev += [(t, 0, ".db {w},31", 2) for t in e.get("encara", ())]
        ev += [(t, 1.5, ".db {w},32", 2) for t in e.get("dirige", ())]
        walk = []
        for t, v in e["vx"]:
            lo = next(p[0] for p in e["parts"] if p[0] <= t < p[1] or p is e["parts"][-1])
            if sum(lo <= u <= t for u in e.get("vira", ())) % 2:
                v = -v
            if aim is not None and aim <= t <= e["land"][0] and v:
                continue
            walk.append((t, v))
        walk = smooth(walk, [p[0] for p in e["parts"]] + list(e.get("vira", ())))
        ends = sorted([t for t, _v in walk] + [p[1] for p in e["parts"]])
        for t, v in walk:
            w = int(v * scale)
            b = round(w / 32)
            far = abs(b * 32 - w) * (next((u for u in ends if u > t), t + 99) - t)
            if not w:
                ev.append((t, 1, ".db {w},24", 2))
            elif b and abs(b) < 128 and far <= 64:      # um quarto de px
                ev.append((t, 1, f".db {{w}},25,{b & 255}", 3))
            else:
                ev.append((t, 1, f".db {{w}},1\n    .dw {_w(w)}", 4))
        for t, v, g in e["vy"]:
            ev.append((t, 1, f".db {{w}},2\n    .dw {_w(v * scale)},{_w(g * scale)}", 6))
        for t, line in c.lines:
            ev.append((t, 2, f".db {{w}},4,{line}", 3))
        if e.get("liga", {}).get("arremesso") == 0:     # dá para escapar
            ev.append((e["parts"][1][0], 1.4, ".db {w},18", 2))
        for r in held(name, sid, e):        # rival preso, tick a tick
            ev.append((r[0], 1.5, f".db {{w}},11,{r[1] & 255},{r[2]},{r[3] if len(r) > 3 else 0}", 5) if len(r) > 1
                      else (r[0], 1.6, ".db {w},12", 2))
        if "cv" in e:                       # versão que sai de um normal
            ev.append((1, -1, f".db {{w}},15\n    .dw {name}Arc{sid}_{e['cv']}\n"
                       f"    .db {c.frame_at(c.parts[e['cv']][0])}", 5))
        if "sombra" in e:                   # Heavy D! com o Shadow ativo
            ev.append((1, -1, f".db {{w}},27\n    .dw {name}Arc{sid}_{e['sombra']}\n"
                       f"    .db {c.frame_at(c.parts[e['sombra']][0])}", 5))
        if "forca" in e:
            ev.append((e["forca"][0], 2.7, f".db {{w}},28,{e['forca'][1]}", 3))
        if getattr(c, "mul", 32) != 32:
            ev.append((0, 0, f".db {{w}},14,{c.mul}", 3))
        lab = f"{name}Arc{sid}"
        for a, b, mask, k in e.get("contra", ()):       # captura o golpe alheio
            to = f"\n    .dw {lab}_{k}\n    .db {c.frame_at(c.parts[k][0])}"
            ev += [(a, 3, f".db {{w}},19,{mask}{to}", 6), (b + 1, 0, f".db {{w}},19,0{to}", 6)]
            t0 = c.parts[k][0]
            at = min(t for t, *_r in e["hit"] + e.get("preso", []) if t >= t0)
            if not any(r[:2] == (t0, .5) for r in ev):
                ev.append((t0, .5, f".db {{w}},20,{at - t0 + 14}", 3))
        for t, x, y, vx, vy, dmg, ttl, g in e.get("bola", ()):
            ev.append((t, 2.5, f".db {{w}},21,{dmg},{ttl},{g}\n    .dw {_w(x * 64)},{_w(y * 64)},"
                       f"{_w(vx)},{_w(vy)}", 13) if ttl else (t, 2.5, ".db {w},22", 2))
        if "apaga" in e and sid in cfg.get("_arc_projs", ()):
            t, n = e["apaga"]               # curto alcance: some onde o do arcade some
            ev.append((t, 2.5, f".db {{w}},21,0,{n},136\n    .dw 0,0,0,0", 13))
        ev += [(t, 2.6, f".db {{w}},23,{n}", 3) for t, n in e.get("pisca", ())]
        if "poder" in e:                    # desperta: +25% de dano
            ev.append((e["poder"], 2.7, ".db {w},26", 2))
        if sid in cfg.get("_arc_projs", ()):
            ev += [(t + 1, 2, ".db {w},9", 2) for t in e.get("tiros", ())]
            if hasattr(c, "shot"):
                ev.append((c.shot, 2, ".db {w},9", 2))
        labs = [lab + (f"_{i}" if i else "") for i in range(len(c.parts))]
        lists = []
        for i, (a, b, rows) in enumerate(e.get("escuta", ())):
            rows = [r for r in rows if r[0].split()[0] in HOLD
                    or cfg["_arc_codes"].get(r[0])]
            code = list(dict.fromkeys(cfg["_arc_codes"][r[0]] for r in rows
                                      if r[0].split()[0] not in HOLD))
            k = next(k for k, (p, q) in enumerate(c.parts) if p <= a < q)
            if not rows:
                continue
            if len(code) > 2:
                raise SystemExit(f"{name} {sid}: mais de 2 comandos na escuta {rows}")
            ev.append((a, 3, f".db {{w}},8\n    .dw {lab}_k{i}", 4))
            if b < c.parts[k][1]:
                ev.append((b, 3, ".db {w},8\n    .dw 0", 4))
            txt = f"{lab}_k{i}:\n    .db {code[0] if code else 0},{code[-1] if code else 0}\n"
            for cmd, wait, need, dst in rows:
                w = cmd.split()
                op = HOLD[w[0]] if w[0] in ("qualquer", "cima") else \
                    HOLD[w[0]] + 2 * (w[1] in "BD") if w[0] in HOLD else \
                    cfg["_arc_codes"][cmd]
                stock = int(w[0] not in HOLD and len(cmd.partition("+")[0]) >= 7)
                txt += (f"    .db {op},{min(127, wait) | need << 7}\n"
                        f"    .dw {labs[dst]}\n"
                        f"    .db {c.frame_at(c.parts[dst][0])},{stock}\n")
            lists.append(txt + "    .db 0\n")
            size += 3 + 6 * len(rows)
        for k, (a, b) in enumerate(c.parts):
            es = sorted(x for x in ev if a <= x[0] < b)
            lands = 0
            for src, t, kind, dst in c.arms:
                if src == k:
                    lands |= kind == "l"
                    es.append((max(a, t), 3, f".db {{w}},{ {'c': 5, 'l': 6, 'g': 10}[kind]}\n    .dw {labs[dst]}\n"
                               f"    .db {c.frame_at(c.parts[dst][0])}", 5))
            if k in c.fall:                 # termina no ar: cai até o chão
                es += [(a if k == 0 and e["ar"] else b, 3,
                        ".db {w},6\n    .dw ArcScriptLand\n    .db 0", 5),
                       (b, 4, f".db {{w}},2\n    .dw {_w(c.fall[k] * scale)},"
                              f"{_w(e['g'] * scale)}", 6)]
            elif not lands and len(c.parts) > 1:
                es.append((b, 9, ".db {w},7", 2))
            out.append(f"{labs[k]}:\n")
            at = a
            for t, _o, txt, sz in sorted(es):
                w = t - at
                while w > 250:              # espera longa: evento nulo
                    out.append("    .db 250,0\n")
                    size += 2
                    w -= 250
                out.append("    " + txt.format(w=w) + "\n")
                size += sz
                at = t
            out.append("    .db $FF\n")
            size += 1
        out += lists
        index.append((sid, lab, min(255, e.get("ganho", (0, 75))[1])))
    out, spared = share_tails(name, out)
    size -= spared
    head = [f"{name}ArcTab:\n"] + [f"    .db {s}\n    .dw {l}\n    .db {g}\n" for s, l, g in index] + \
        ["    .db 0\n"]
    return "".join(head + out), size + 4 * len(index) + 1


def _bytes(txt):
    return sum(len(ln[4:].split(",")) * (1 + (ln[:3] == ".dw"))
               for ln in map(str.strip, txt.split("\n")) if ln[:3] in (".db", ".dw"))


def share_tails(name, out):
    """Partes com o mesmo final (fraco e forte) guardam o final uma vez só: o
    op 29 salta para ele.  Devolve o texto novo e os bytes poupados."""
    blocks = []                             # [rótulo, [evento, ...]]
    for ln in "".join(out).split("\n"):
        if ln.endswith(":"):
            blocks.append([ln[:-1], []])
        elif ln.strip():
            ev = blocks[-1][1]
            # `.db espera,op...` abre um evento; `.dw` e o quadro solto seguem
            if ln.strip()[:3] == ".db" and ("," in ln or "$FF" in ln):
                ev.append(ln + "\n")
            else:
                ev[-1] += ln + "\n"
    seen, marks, spared = {}, {}, 0
    for b in blocks:
        lab, ev = b
        if "_k" in lab:
            continue
        hit = next((i for i in range(len(ev)) if tuple(ev[i:]) in seen
                    and _bytes("".join(ev[i:])) > 4), None)
        if hit is not None:
            at = seen[tuple(ev[hit:])]
            to = marks.setdefault(at, f"{name}ArcT{len(marks)}")
            spared += _bytes("".join(ev[hit:])) - 4
            b[1] = ev[:hit] + [f"    .db 0,29\n    .dw {to}\n"]
        for i in range(len(ev) if hit is None else hit):
            seen.setdefault(tuple(ev[i:]), (lab, i))
    txt = []
    for lab, ev in blocks:
        txt.append(f"{lab}:\n")
        for i, x in enumerate(ev):
            if (lab, i) in marks:
                txt.append(f"{marks[lab, i]}:\n")
            txt.append(x)
    return txt, spared


# Eventos mais comuns com espera curta: espera e op num byte só ($80-$F7).
SHORT = (25, 24, 4, 11, 2, 1, 3, 8)
SHORT_WAIT = 15


def squeeze(txt):
    """Texto do roteiro com os eventos curtos num byte a menos.  As tabelas
    (ArcTab e as de escuta, "_k") não são eventos."""
    out, script_ = [], False
    for ln in txt.split("\n"):
        t = ln.strip()
        if t.endswith(":"):
            script_ = not t.endswith("ArcTab:") and "_k" not in t
        elif script_ and t[:3] == ".db" and "," in t:
            w, op, *arg = t[4:].split(",")
            if w.strip().isdigit() and op.strip().isdigit():
                w, op = int(w), int(op)
                while w > 127:
                    out.append("    .db 127,0")
                    w -= 127
                if op in SHORT and w < SHORT_WAIT:
                    code = 128 + SHORT.index(op) * SHORT_WAIT + w
                    ln = "    .db " + ",".join([str(code), *arg])
                else:
                    ln = "    .db " + ",".join([str(w), str(op), *arg])
        out.append(ln)
    return "\n".join(out)


def save(name, cfg, out, scale):
    """Roteiros do personagem (build_char pode rodar em outro processo)."""
    os.makedirs(os.path.join(out, "arc_script"), exist_ok=True)
    txt, size = script(name, cfg, scale)
    if cfg.get("_arc"):
        txt = squeeze(txt)
        size = _bytes(txt)
    with open(os.path.join(out, "arc_script", f"{name}.json"), "w") as f:
        json.dump({"size": size, "txt": txt if cfg.get("_arc") else ""}, f)


# Trechos do banco 0 da ROM que nada mais usa.
WINDOWS = ((0x2180, 0x7FC0), (0x8140, 0xFFA0))
# O que não coube lá.  Os endereços ficam abaixo de AM_SPLIT (arc_script.asm):
# é por eles que o motor sabe em que banco ler.
SPILL = (117, 0x1400, 0x2000)
spilled = 0                 # bytes usados de SPILL; o resto é do PVS pool


def emit(out):
    """arc_script_tabs.inc: índice por linha de ArcTab e os roteiros."""
    rows = []
    for ln in open(os.path.join(ROOT, "src/engine/arcade_physics_defs.inc")):
        p = ln.split()
        if len(p) == 3 and p[1].startswith("APO_"):
            rows.append((int(p[2]), p[1][4:].lower()))
    data = {}
    for _o, name in rows:
        p = os.path.join(out, "arc_script", f"{name}.json")
        d = json.load(open(p)) if os.path.exists(p) else {}
        if d.get("txt"):
            data[name] = d
    first, same = {}, {}                    # roteiros iguais entram uma vez só
    for name in list(data):
        body = data[name]["txt"].replace(f"{name}Arc", "Arc")
        same[name] = first.setdefault(body, name)
        if same[name] != name:
            del data[name]
    top = max(o for o, _n in rows) // 52
    tab = ["0"] * (top + 1)
    for o, name in rows:
        if name in same:
            tab[o // 52] = f"{same[name]}ArcTab"
    todo = sorted(data, key=lambda n: -data[n]["size"])
    res = ["; generated by tools/arcade_moves.py -- do not edit\n"]
    room = 0
    for k, (lo, hi) in enumerate(WINDOWS):
        free = hi - lo
        if k and not todo:
            room = max(room, free)
            break
        res += [f".BANK 0 SLOT 0\n.ORGA ${lo:04X}\n",
                f'.SECTION "ArcScripts{k}" FORCE\n']
        if not k:
            res.append("ArcScriptDir:\n" + "".join(f"    .dw {t}\n" for t in tab))
            res.append("ArcScriptLand:\n    .db 0,7\n")
            free -= 2 * len(tab) + 2
        for n in list(todo):
            if data[n]["size"] <= free:
                res.append(data[n]["txt"])
                free -= data[n]["size"]
                todo.remove(n)
        room = max(room, free - 16)
        res.append("    .db 0\n.ENDS\n")
    global spilled
    spilled = sum(data[n]["size"] for n in todo) + 1 if todo else 0
    if spilled > SPILL[2] - SPILL[1]:
        raise SystemExit(f"roteiros do arcade sem lugar: {todo}")
    if todo:
        res += [f".BASE $00\n.BANK {SPILL[0]} SLOT 0\n.ORGA ${SPILL[1]:04X}\n",
                '.SECTION "ArcScriptsSpill" FORCE\n']
        res += [data[n]["txt"] for n in todo] + ["    .db 0\n.ENDS\n.BASE $C0\n"]
    with open(os.path.join(out, "arc_short.inc"), "w") as f:
        f.write("; generated by tools/arcade_moves.py -- do not edit\nArcShort:\n" + "".join(
            f"    .db {w},{2 * op}\n" for op in SHORT for w in range(SHORT_WAIT)))
    with open(os.path.join(out, "arc_script_tabs.inc"), "w") as f:
        f.write("".join(res))
    print("arcade scripts:", sum(d["size"] for d in data.values()), "bytes,",
          len(same), "fighters,", spilled, "in bank", SPILL[0])
    return room                             # maior sobra contígua do banco 0
