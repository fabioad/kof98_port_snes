"""Roda na ROM do port cada golpe migrado e compara com a medição do arcade.

  compare_port.py <rom> <tabelas (gen_fight)> <tl.json> <char ...> [-v] [--sid N]

Uma linha por golpe: total de ticks, maior erro de x e de y no golpe solto,
e os acertos (tick/dano) no golpe que pega.
"""
import argparse
import fcntl
import json
import os
import sys
from pathlib import Path

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(ROOT, "tools")]
import audit_specials_headless as A                                 # noqa: E402
from arcade_moves import measured                                   # noqa: E402

LIB = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
P1, P2 = A.P1, A.P2


class Tap(A.Core):
    log = None
    aim = None      # [sid, distância, alvo no ar, salto]: rival no lugar da medição
    falls = 0       # o golpe segue o salto: queda da medição
    given = 0       # vida devolvida ao rival (os agarrões por calibrar matam)

    def place(self):
        sid, dist, up, de = self.aim
        on = self.ram[P1 + 8] == sid
        if self.ram[P2 + 8] not in (0, 3, 4) or self.word(P2 + 16) < 200:
            return
        if up:
            if on and de:
                self.put(P1 + 2, de[1] << 8)
                self.aim[3] = None
            if on:
                self.put(P2, (self.word(P1) + (up[0] << 8)) & 0xFFFF)
            self.put(P2 + 2, up[1] << 8)
            self.put(P2 + 6, 0)
        elif on:                            # andou para trás ao carregar
            self.aim = None
            if de:
                self.put(P1 + 2, de[1] << 8)
                if self.falls:
                    self.put(P1 + 6, de[4] & 0xFFFF)
                dist = de[2]
            d = ((self.word(P2) - self.word(P1)) & 0xFFFF) >> 8
            if abs(d - dist) > 8:
                self.put(P2, (self.word(P1) + (dist << 8)) & 0xFFFF)

    def step(self, n=1):
        for _ in range(n):
            super().step()
            if self.aim:
                self.place()
            if self.log is not None:
                c = self.word(0x1024)
                if not self.log or self.log[-1]["c"] != c:
                    s = lambda a: (self.word(a) ^ 0x8000) - 0x8000
                    self.log.append({
                        "c": c, "st": self.ram[P1 + 8], "fr": self.ram[P1 + 10],
                        "x": s(P1) / 256, "y": self.word(P1 + 2) / 256,
                        "hp": self.word(P2 + 16) - self.given, "st2": self.ram[P2 + 8],
                        "x2": s(P2) / 256, "y2": s(P2 + 2) / 256,
                        "hd": self.ram[P1 + 26], "t": self.word(P1 + 60)})
                    if len(self.log) > 1:               # x dá a volta na tela
                        for k in ("x", "x2"):
                            d = self.log[-1][k] - self.log[-2][k]
                            self.log[-1][k] -= 256 * round(d / 256)
                    v = self.word(P2 + 16)
                    if 0 < v < 100:
                        self.given += 200 - v
                        self.put(P2 + 16, 200)


# Sistemas: botões do controle (6 trás, 7 frente, 10 = L; Y+B+X = MAX)
SYSTEM = {69: {10}, 94: {10, 6}, 95: {10, 7}, 96: {0, 1, 9}}


def press(core, base, sid, dist):
    core.load(base)
    core.buttons = [set(), set()]
    x = 150 if sid == 94 and dist < 110 else 80
    core.put(P1, x << 8)
    core.put(P2, (x + dist) << 8)
    core.put(P1 + 16, 200)
    core.put(P2 + 16, 200)
    core.put(P1 + 48, 2000)
    core.step(16)
    core.buttons[0] = set(SYSTEM[sid])
    core.step(3)
    core.buttons[0] = set()
    core.step(100)


def run(core, base, info, rule, dist, alvo=None, de=None, solto=False, **kw):
    core.log, core.given = [], 0
    core.aim = None if solto else [rule["sid"], dist, alvo, de]
    if alvo and alvo[1]:
        kw["opponent_air"] = True
    el = rule.get("elements", ())
    if len(el) > 2 and all(r == el[0] for r in el):     # martelar o botão
        rule = dict(rule, elements=list(el) * 4)
    if rule["sid"] in SYSTEM:
        r = press(core, base, rule["sid"], dist)
    else:
        r = A.attempt(core, base, info, rule, distance=dist, limit=kw.pop("limit", 260), **kw)
    log, core.log, core.aim = core.log, None, None
    i = next((i for i, e in enumerate(log) if e["st"] == rule["sid"]), None)
    if i is None:                           # agarrou no tick em que saiu
        i = next((i for i, e in enumerate(log) if e["st2"] in (76, 100, 102)), None)
    return r, ([] if i is None else log[max(0, i - 1):])


def own(log, sid):
    """Quadros do golpe, sem os ticks de hitstop (o relógio do estado para)."""
    out, t = [], None
    for e in log[1:]:
        if e["st"] != sid:
            break
        if e["t"] != t:
            out.append(e)
            t = e["t"]
    return out


def expected(e):
    """Acertos da tabela no relógio do port: as partes que o contato alcança
    vêm coladas à principal; as das continuações ficam de fora."""
    parts, at = e["parts"], {0: 0}
    for i, t, kind, j in e.get("arms", ()):
        if i in at and kind in "cg" and j is not None:
            at[j] = at[i] + t - parts[i][0] + 1
    out = []
    for t, r in e["hit"]:
        i = next(k for k, (a, b) in enumerate(parts) if a <= t < b)
        if i in at:
            v = at[i] + t - parts[i][0]
            out.append((v, r["dano"], v + r.get("real", t) - t))
    return sorted(out)


def soltos(e):
    """Dano causado por objeto solto: compara-se a soma."""
    return e.get("proj") or any("obj" in r for _t, r in e["hit"])


def near(hits, want, e):
    """Mesmos acertos (3 ticks de folga); nos agarrões do port, o total."""
    if e.get("grab"):
        tot = e.get("total")
        return tot is None or abs(sum(d for _t, d in hits) - tot) <= max(6, tot * .1)
    if soltos(e):
        want = [max(1, r[1]) for r in want if r[1]]
        return bool(hits) == bool(want) and \
            abs(sum(d for _t, d in hits) - sum(want)) <= max(3, sum(want) * .15)
    # entre a abertura da janela e a hora em que o arcade bateu
    return len(hits) == len(want) and all(
        min(b[0], b[2]) - 4 <= a[0] <= max(b[0], b[2]) + 4
        and abs(a[1] - max(1, b[1])) <= 3 for a, b in zip(hits, want))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rom"); ap.add_argument("tables"); ap.add_argument("tl")
    ap.add_argument("chars", nargs="+")
    ap.add_argument("-v", action="store_true")
    ap.add_argument("--sid", type=int)
    ap.add_argument("--calibra", help="JSON onde somar a correção dos agarrões")
    a = ap.parse_args()
    table = json.load(open(os.path.join(ROOT, "tools/arcade_moves.json")))
    core = Tap(LIB, Path(a.rom))
    sel = A.boot_select(core)
    for ch in a.chars:
        info = A.character(ch, Path(a.tables))
        A.enter_fight(core, sel, ch, "kyo")
        core.ram[0x1090] = core.ram[0x1091] = 0
        A.settle(core)
        base = core.save()
        bad = {}
        for sid, e in sorted(measured(table, ch).items(), key=lambda p: int(p[0])):
            sid = int(sid)
            if a.sid and sid != a.sid:
                continue
            rules = [{"sid": sid}] if sid in SYSTEM else \
                sorted((r for r in info["rules"] if r["sid"] == sid),
                       key=lambda r: bool(r["row"][3] & 3) == bool(e.get("ar")))
            if not rules:
                print(f"{ch} {sid} {e['src']}: sem comando"); continue
            log = []
            thr = e.get("liga", {}).get("arremesso")
            for rule in rules:
                for kw in ({}, {"hold": 1}, {"keep_direction": False},
                           {"input_game_ticks": True}, {"natural_jump": True}):
                    if thr == 1:
                        kw = dict(kw, opponent_air=True, opponent_height=72)
                    _r, log = run(core, base, info, rule, 90 if sid == 94 else
                                  26 if thr is not None else 150, solto=True, **kw)
                    if log:
                        break
                if log:
                    break
            if not log:
                print(f"{ch} {sid} {e['src']}: NÃO SAIU"); continue
            w = own(log, sid)
            # trajetória prevista pela tabela
            x = y = vx = vy = g = 0.0
            ex = []
            ev = {}
            aim = 150 / 180 if e.get("mira") else 1
            for t, v in e["vx"]:
                if e.get("mira") and t <= e["land"][0]:
                    v = v and 1438 * aim
                ev.setdefault(t, []).append(("x", v))
            for t, v, gg in e["vy"]: ev.setdefault(t, []).append(("y", v, gg))
            for t in e["land"]: ev.setdefault(t, []).append(("l",))
            for t in range(e["n"]):
                for q in ev.get(t, ()):
                    if q[0] == "x": vx = q[1] / 256
                    elif q[0] == "y": vy, g = q[1] / 256, q[2] / 256
                    else: y = vy = g = 0
                x += vx; y += vy; vy += g
                ex.append((x, y))
            # x é relativo à câmera: a referência é o rival parado
            x0 = log[0]["x"] - log[0]["x2"]
            y0 = w[0]["y"] + ex[0][1] if e.get("ar") and w else 0
            port = [(q["x"] - q["x2"] - x0, y0 - q["y"]) for q in w]
            m = min(len(port), len(ex))
            # até os corpos se tocarem
            for i in range(m):
                if port[i][0] > 100 or w[i]["hp"] < 200 or \
                        not 26 < w[i]["x"] < 230 or \
                        e.get("ar") and w[i]["y"] < 1:
                    m = i
                    break
            dx = max((abs(port[i][0] - ex[i][0]) for i in range(m)), default=0)
            dy = max((abs(port[i][1] - ex[i][1]) for i in range(m)), default=0)
            ok = "ok " if thr is not None or e.get("herda") or dx <= 3 and dy <= 3 and (
                abs(len(w) - e["n"]) <= 2 or e.get("ar") or e.get("cai")
                or any(q["st2"] or q["hp"] < 200 for q in log)) else "ERR"
            core.falls = e.get("herda", 0)
            _r, hl = run(core, base, info, rule, e.get('dist', 26), e.get("alvo"), e.get("de"),
                         **(dict(kw, limit=900) if e.get("grab") or e.get("preso") or e["tot"] > 90
                            else kw))
            h, prev, hits = own(hl, sid), 1000, []
            if hl:
                prev = hl[0]["hp"]
                t = -1; lt = None
                for q in hl[1:]:
                    if q["st"] == sid and q["t"] != lt:
                        t += 1; lt = q["t"]
                    if q["hp"] < prev:
                        hits.append((t, prev - q["hp"]))
                    prev = q["hp"]
            want = expected(e)
            fail = "" if near(hits, want, e) else " <<<"
            if e.get("grab") and e.get("total") and hits and fail:
                bad[str(sid)] = e["total"] / sum(d for _t, d in hits)
            elif fail and hits and soltos(e):
                body = 0 if e.get("proj") else sum(
                    r["dano"] for _t, r in e["hit"] if "obj" not in r)
                got = sum(d for _t, d in hits) - body
                if got > 0:
                    bad[str(sid)] = (sum(r[1] for r in want) - body) / got
            if e.get("grab"):
                want = f"total {e.get('total')}"
            else:
                want = [r[:2] for r in want]
            print(f"{ch} {sid} {e['src']}: {ok} n {len(w)}/{e['n']} dx {dx:.1f} dy {dy:.1f}"
                  f" | acertos {hits} arcade {want}{fail}")
            if a.v:
                for i in range(max(len(port), len(ex))):
                    p = port[i] if i < len(port) else (0, 0)
                    q = ex[i] if i < len(ex) else (0, 0)
                    print(f"   {i:3d} port {p[0]:7.2f} {p[1]:7.2f}  arc {q[0]:7.2f} {q[1]:7.2f}",
                          w[i]["fr"] if i < len(w) else "")
                for q in hl:
                    print("   H", q)
        if a.calibra and bad:
            with open(a.calibra, "a+") as fh:
                fcntl.flock(fh, fcntl.LOCK_EX)
                fh.seek(0)
                old = json.loads(fh.read() or "{}")
                me = old.setdefault(ch, {})
                for s, r in bad.items():
                    me[s] = round(me.get(s, 1) * r, 3)
                fh.truncate(0)
                fh.write(json.dumps(old, indent=1, sort_keys=True) + "\n")
    core.close()


if __name__ == "__main__":
    main()
