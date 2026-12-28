#!/usr/bin/env python3
"""Vídeo do elenco clássico executando todos os golpes, um personagem por vez.

Cada golpe entra pelo comando real no controle, na ROM, dentro do Snes9x
libretro.  Antes de gravar, o golpe é ensaiado em várias situações (distância,
rival no ar, rival atacando) e só a que acerta melhor vai para o vídeo.

    python3 tools/capture_moves_video.py [char ...] [--jobs 6] [--out F.mp4]

A trilha MSU fica de fora da captura (a cada golpe o estado salvo recomeça e
a música saltaria); ficam os sons do jogo.  --musica F mistura uma por baixo.
"""
import argparse
import json
import os
import re
import subprocess
import sys
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/kof98_re")]

import audit_specials_headless as A                                 # noqa: E402
import arcade_moves                                                 # noqa: E402
import compare_port as P                                            # noqa: E402
from capture_bout_video import av_info, frame_rgb                   # noqa: E402
from compare_chains import Follow, names, paths                                   # noqa: E402

P1, P2 = A.P1, A.P2
SCALE, STRIP = 3, 104
W, H = 256 * SCALE, 224 * SCALE + STRIP
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf"
ARROW = {1: "↑", 2: "↓", 4: "→", 8: "←", 5: "↗", 9: "↖", 6: "↘", 10: "↙"}
NUM = {"1": "↙", "2": "↓", "3": "↘", "4": "←", "6": "→", "7": "↖", "8": "↑", "9": "↗"}
BTN = ((1, "A"), (4, "B"), (2, "C"), (8, "D"), (16, "L"), (32, "R"), (64, "SELECT"))
PAD = {"A": 1, "B": 0, "C": 9, "D": 8}
NAMES = {"heavyd": "Heavy D!", "mary": "Blue Mary", "lucky": "Lucky Glauber",
         "brian": "Brian Battler", "chang": "Chang Koehan", "choi": "Choi Bounge",
         "daimon": "Goro Daimon", "kim": "Kim Kaphwan", "saisyu": "Saisyu Kusanagi",
         "orochichris": "Orochi Chris", "orochishermie": "Orochi Shermie",
         "orochiyashiro": "Orochi Yashiro", "omegarugal": "Omega Rugal"}
SYSTEM = {95: ("Rolamento para frente", "→ + A+B"), 94: ("Rolamento para trás", "← + A+B"),
          69: ("Esquiva (Extra) + golpe da esquiva", "L"), 96: ("Modo MAX", "A+B+C")}


# Situação que mostra o golpe quando a procura automática não basta.
SHOW = {("billy", 48): {"distance": 30, "opponent_attack": True, "opponent_at": 0,
                        "opponent_button": (8,), "opponent_air": True, "opponent_height": 100},
        ("mary", 50): {"distance": 30, "opponent_attack": True, "opponent_at": 0,
                       "opponent_button": (8,), "opponent_air": True, "opponent_height": 100},
        ("ralf", 53): {"distance": 40}, ("ralf", 55): {"distance": 40},
        ("ryo", 51): {"distance": 130}, ("kim", 56): {"distance": 60},
        ("kim", 57): {"distance": 60}, ("clark", 58): {"distance": 40, "opponent_air": True,
                                                       "opponent_height": 80},
        ("shermie", 113): {"distance": 90}, ("shermie", 85): {"distance": 90},
        ("orochishermie", 52): {"distance": 56}, ("orochishermie", 53): {"distance": 98},
        ("orochishermie", 54): {"distance": 140}, ("orochishermie", 55): {"cena": (("cmd", 55), ("fim",)), "distance": 182},
        ("mai", 107): {"cena": (("cmd", 107), ({"last"}, 70), ("fim",)), "distance": 90,
                         "corner": True},
        ("mai", 49): {"cena": (("cmd", 49), ({"last"}, 70), ("fim",)), "distance": 90,
                        "corner": True}}
# Encenações a mais, depois do golpe: (nome, comando, distância, roteiro)
SCENES = {
    ("iori", 106): [("Golpe livre durante a paralisia", "Ya Sakazuki   ›   C de perto", 60,
                     (("cmd", 106), ("livre",), ({7}, 26), ({9}, 4), (set(), 50)))],
    ("heavyd", 58): [("Shadow fortalece o próximo especial", "↓↓ + A   ›   Soul Flower", 50,
                      (("cmd", 58), ("livre",), ("cmd", 52), ("fim",)))],
    ("heavyd", 107): [("D. Shadow fortalece os próximos especiais", "D. Shadow   ›   Rolling Soul Diver",
                       50, (("cmd", 107), ("livre",), (set(), 70), ("cmd", 48), ("fim",)))]}
# O que foi pedido para corrigir: --corrigidos grava só estes.  "perto" = chutes
# e socos de perto; "arremesso" = os arremessos.
FIXED = {
    "andy": {57, 98, 117, 58, 63}, "athena": {"perto", 53, 54, 62, 85, 87, 88, 105, 106, 107, 108},
    "benimaru": {48, 49, 50, 51, 88, 89, 105},
    "billy": {48, 49, 64, 66, 106, 107}, "brian": {53, 54, 68, 85, 86, 87, 88, 108, 109, 110, 113, 114},
    "chang": {"perto"}, "chin": {51, 52, 85, 86, 111}, "chizuru": {85, 104, 106},
    "choi": {"perto", "arremesso", 114}, "chris": {51, 54, 113, 60, 61, 85, 86, 111, 112, 114},
    "clark": {52, 55, 56, 57, 53, 54, 85, 87, 116, 86, 88, 117}, "daimon": {58},
    "heavyd": {56, 57, 58, 59, 107}, "iori": {106, 107, 108}, "joe": {62, 65, 105, 106, 107},
    "kim": {56, 57}, "king": {69, 56, 57, 104, 52, 53, 58, 87, 107, 113}, "kyo": {88},
    "leona": {48, 49, 52, 53, 54, 55, 58, 59, 68, 85, 86, 108, 109, 110}, "lucky": {52, 108, 109, 111},
    "mai": {49, 107, 108}, "mary": {50, 51, 87}, "ralf": {52, 53, 55, 63, 87, 88},
    "robert": {64, 65, 88, 89, 109, 110, 111, 68},
    "rugal": {48, 49, 54, 55, 56, 60, 64, 65, 82, 85, 86, 87, 88, 89},
    "ryo": {48, 49, 50, 51, 53, 60, 61, 64, 62, 63, 88, 89, 107, 109, 110, 111},
    "shermie": {50, 85, 113}, "takuma": {114, 48, 49}, "terry": {105, 111, 58, 59, 64, 65},
    "yamazaki": {88, 89, 110}, "yashiro": {107, 111, 112}, "yuri": {48, 49, 56},
    **{c: None for c in ("orochichris", "orochishermie", "orochiyashiro", "omegarugal")}}


class Rec(Follow):
    """Follow que também manda cada quadro e o som para o ffmpeg."""
    pipe = strip = None
    frames = 0

    def step(self, n=1):
        for _ in range(n):
            super().step()
            if self.pipe:
                data, w, h = frame_rgb(self.last_frame)
                im = Image.frombytes("RGB", (w, h), data)
                im = im.resize((W, H - STRIP), Image.NEAREST)
                self.pipe.write(im.tobytes() + self.strip)
                self.frames += 1


def strip(char, name, cmd, kind):
    im = Image.new("RGB", (W, STRIP), (14, 14, 22))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 3), fill=(214, 60, 40))
    d.text((18, 14), char, font=ImageFont.truetype(FONT % "-Bold", 20), fill=(240, 196, 80))
    d.text((W - 18, 14), kind, anchor="ra",
           font=ImageFont.truetype(FONT % "", 17), fill=(150, 156, 178))
    size = 25
    while size > 13 and d.textlength(
            name, font=ImageFont.truetype(FONT % "-Bold", size)) > W - 36:
        size -= 1
    d.text((18, 41), name, font=ImageFont.truetype(FONT % "-Bold", size), fill=(255, 255, 255))
    size = 20
    while size > 11 and d.textlength(
            cmd, font=ImageFont.truetype(FONT % "", size)) > W - 36:
        size -= 1
    d.text((18, 73), cmd, font=ImageFont.truetype(FONT % "", size), fill=(140, 210, 255))
    return im.tobytes()


def notation(rule):
    out, btn = [], ""
    prev = None
    for d, b in rule["elements"]:
        a = ARROW.get(d & 15, "")
        if d & 32:
            a += "(segura)"
        if a and (a != prev or not b):
            out.append(a)
        prev = a
        if b:
            t = "+".join(n for k, n in BTN if b & k)
            if out and out[-1][-1:] in "ABCD" and a == "":
                out.append(" " + t)
            else:
                out.append((" + " if out or rule["row"][1] else "") + t)
    held = rule["row"][1] & 15
    lead = ARROW.get(held, "") if held and not any(
        d & 15 for d, _b in rule["elements"]) else ""
    air = "no ar: " if not rule["row"][3] & 3 else ""
    return air + lead + "".join(out)


def spoken(text):
    """'623+A/C' da tabela, com setas."""
    m = re.match(r"^(\d+)(.*)$", text)
    return "".join(NUM.get(c, c) for c in m[1]) + m[2] if m else text


def pretty(src):
    p = src.split("/")
    s = " ".join(w.capitalize() if len(w) > 2 or w.isdigit() else w
                 for w in p[0].split("_"))
    s = s[:1].upper() + s[1:]
    s = re.sub(r"\b(Dm|Sdm)\b", lambda m: m[0].upper(), s)
    rest = [q for q in p[1:] if q not in ("DM", "SDM")]
    return s + (f" ({', '.join(rest)})" if rest else "")


FULL = {"DAN DA DAN S": "DAN DA DAN (D)",
        "FLAMING STICK SP": "FLAMING STICK SPIN", "CHOU HONGRENSALG": "CHOU HONG REN SALGEKI",
        "AMERICAN SUPERNO": "AMERICAN SUPERNOVA", "AMERICAN FINAL T": "AMERICAN FINAL TACKLE",
        "TEKKYUU DAI SEKA": "TEKKYUU DAI SEKAI", "SENPUU HIEN SHIT": "SENPUU HIEN SHITOTSU KYAKU",
        "ZAN EN GETSU RIN": "ZAN EN GETSU RIN ZAN", "SHISHI O KAMU HO": "SHISHI O KAMU HONOO",
        "DAICHI O HARAU G": "DAICHI O HARAU GOUKA", "YA OTOME FINISHE": "YA OTOME (FINAL)",
        "211-SHIKI FINISH": "211 SHIKI (FINAL)", "HOUOU HITEN KYAK": "HOUOU HITEN KYAKU",
        "108-SHIKI: YAMI": "108 SHIKI YAMI BARAI", "KOTO TSUKI YOU S": "KOTO TSUKI YOU MAX",
        "CHOU HISSATSU WA": "CHOU HISSATSU WAZA", "HDCSH98": "HDCSH 98",
        "TAKE EXPLOTION": "SAKE EXPLOSION", "DOBLE ZAKE FIREB": "DOUBLE SAKE FIREBALL",
        "HIEN SHIPPUU 95": "HIEN SHIPPUU KYAKU 95", "BEADS DESTRUCT": "BEADS DESTRUCTION",
        "MAX RUGAL EXCURS": "RUGAL EXCURSION MAX", "SHAJITSU NO ODOR": "SHAJITSU NO ODORIKO",
        "KYOKUGEN KOHO MA": "KYOKUGEN KOHO MAX", 
        "HIGH ANGLE GEYSE": "HIGH ANGLE GEYSER", "POWER CHARGE MOW": "POWER CHARGE EX",
        "POWER DUNK MOW": "POWER DUNK EX"}
PORT = {(c, s): own[2] for c, t in arcade_moves.PORT_COMMANDS.items()
        for s, own in t.items() if own}
PORT.update({
    ("andy", 58): "HISHOU KEN (URA)", ("billy", 57): "SPARROW KILLER",
    ("choi", 54): "SENPUU HIEN SHITOTSU W", ("choi", 55): "SENPUU HIEN SHITOTSU S",
    ("mai", 111): "SUPER MAX2", ("billy", 110): "SUPER MAX2",
    ("choi", 48): "HIEN ZAN W", ("choi", 49): "HIEN ZAN S",
    ("chris", 60): "KAGAMI O HOFURU HONOO W", ("chris", 61): "KAGAMI O HOFURU HONOO S",
    ("chris", 54): "OROCHI NO CHIKARA O MEZAMERU",
    ("chris", 85): "ANKOKU OROCHI NAGI W", ("chris", 86): "ANKOKU OROCHI NAGI S",
    ("daimon", 58): "TAMA TSUBUSHI", ("kensou", 62): "SENKYUUTAI W",
    ("kensou", 63): "SENKYUUTAI S", ("kensou", 52): "CHOURYUU RENKEN MAX",
    ("king", 52): "SURPRISE ROSE W", ("king", 53): "SURPRISE ROSE S",
    ("king", 87): "SURPRISE ROSE MAX",
    ("robert", 88): "MUEI SENPUU JUUDAN KYAKU W", ("robert", 89): "MUEI SENPUU JUUDAN KYAKU S",
    ("shermie", 52): "SHERMIE CARNIVAL MAX", ("shermie", 50): "OROCHI NO CHIKARA O MEZAMERU",
    ("shermie", 85): "SHUKUMEI GEN'EI SHINSHI MAX", ("yashiro", 87): "HOERU DAICHI"})


def label(ch, sid, info, table):
    e = table[ch].get(str(sid))
    if e:
        return pretty(e["src"])
    t = info["names"].get(sid, "")
    t = PORT.get((ch, sid)) or FULL.get(t, t)
    if t in ("", "SPECIAL", "SUPER", "MAX", "MAX2"):
        return "Golpe próprio do port"
    t = re.sub(r"[A-Z][A-Z']+", lambda m: m[0] if m[0] in ("EX", "MAX", "SDM", "DP")
               else m[0].capitalize(), t)
    t = re.sub(r" (W|Weak)$", " (fraco)", t)
    return re.sub(r" (S|Strong)$", " (forte)", t)


def port_kind(sid, rule, name):
    """Golpe só do port: 1 especial, 2 super, 3 super MAX."""
    el = rule["elements"]
    double = sum(1 for d, _b in el if d & 15) >= 5
    if "MAX" in name or double and bin(el[-1][1]).count("1") > 1:
        return 3
    return 2 if double or 85 <= sid <= 89 else 1


def list_names(tables, ch):
    """Nomes da lista de comandos do jogo (sid -> nome)."""
    sys.path.insert(0, str(ROOT / "tools/tests"))
    import test_command_list as L
    return {r[0]: r[2] for r in L._parse_table(ch) or []}


def situations(info, sid, e, shot=False):
    d0 = e.get("dist", 26) if e else 26
    kws = [{"hold": 1}, {"hold": 2}, {"hold": 2, "keep_direction": False},
           {"hold": 2, "input_game_ticks": True}]
    meta = info["metadata"][sid]
    compl = any(r[0] == sid and r[2] == 2 for r in info["trans"])
    base = {"use_max": True} if e and "/SDM" in e["src"] else {}
    if compl:
        base["complement"] = True
    if e and e.get("contra"):               # cada contra apara um tipo de golpe
        for bt, air in (((9,), 0), ((8,), 0), ((8,), 1), ((5, 8), 0), ((1,), 0)):
            for d in (45, 60):
                for at in range(0, 16, 3):
                    kw = dict(base, hold=2, distance=d, opponent_attack=True, opponent_at=at,
                              opponent_button=bt)
                    if air:
                        kw.update(opponent_air=True, opponent_height=72, distance=d - 15)
                    yield kw
    if meta["reversal"]:
        for d in (d0, 40):
            for at in (3, 8):
                yield dict(base, hold=2, distance=d, opponent_attack=True, opponent_at=at)
    for d in (110, 90) * shot + (d0, 26, 50, 90, 130):  # a bola aparece voando
        for k in kws:
            yield dict(base, distance=d, **k)
    for h in (48, 80):
        for d in (30, 60):
            yield dict(base, hold=2, distance=d, opponent_air=True, opponent_height=h)
    yield dict(base, hold=2, distance=40, natural_jump=True)


def staged(core, base, rule, mash=0, fall=0, wall=0, up=0, distance=60, limit=360, pad=0):
    """O que A.attempt não encena: bater o botão, golpear já caindo, carregar
    com o rival acompanhando e pegar o rival que está no ar."""
    core.load(base)
    core.buttons = [set(), set()]
    x = 150 if wall else 80
    charge = wall and any(d & 32 for d, _b in rule["elements"])
    core.put(P1, x << 8); core.put(P2, (x + distance) << 8)
    core.put(P1 + 16, 200); core.put(P2 + 16, 200)
    core.put(P1 + 48, 5000)
    core.step(12)
    sid, path, hits, hp = rule["sid"], [], [], 200
    hit = lambda b: {v for k, v in A.BUTTONS.items() if b & k}
    keys = []
    if mash:
        b = hit(rule["elements"][-1][1])
        keys = [b if i % 4 < 2 else set() for i in range(mash)]
    elif wall:
        last = 0
        for d, b in rule["elements"]:
            last = d & 15 or last
            keys += [A.dirs(last, 1) | hit(b)] * (70 if d & 32 else 2)
    else:
        core.buttons[0] = {4}
        core.step(6)
        core.buttons[0] = set()
        for _ in range(60):
            vy = core.word(P1 + 6)
            if 0 < vy < 0x8000 and core.word(P1 + 2) >> 8 <= fall:
                break
            core.step()
        need, last = rule["row"][1] & 15, 0
        for d, b in rule["elements"]:
            last = d & 15 or last
            keys += [A.dirs(last | need, 1) | hit(b)] * 2
    done = None
    for i in range(limit):
        core.buttons[0] = keys[i] if i < len(keys) else set()
        if up:                              # o rival pula durante o comando
            t = i - max(0, len(keys) - 14)
            core.buttons[1] = {4} if 0 <= t < 6 else set()
            if t == 6:
                core.put(P2 + 2, up << 8); core.put(P2 + 6, 0)
        if charge and i < len(keys) and sid not in path:
            core.put(P2, core.word(P1) + (distance << 8))
        core.step()
        st = core.ram[P1 + 8]
        if not path or path[-1] != st:
            path.append(st)
        if sid in path and not up:
            keys = keys[:i + 1]
        now = core.word(P2 + 16)
        if now < hp:
            hits.append((i, hp - now))
            hp = now
        if (sid in path or hits and i >= len(keys)) and st == 0 and core.ram[P2 + 8] == 0:
            done = i
            break
    core.step(pad)
    # agarrão que já pega de perto entra direto no estado da captura
    held = wall and hits and any(p >= 48 and p not in (67, 69, 74, 75) for p in path)
    return dict(entered=bool(sid in path or held), path=path, recovery=done, damage=200 - hp, impacts=hits)


def drive(core, base, info, script, distance=60, pad=14, corner=False, **_kw):
    """Segue um roteiro: ("cmd", sid) entra o comando, ("livre",) espera poder
    agir, ("fim",) espera os dois em pé, (botões, n) segura n ticks."""
    core.load(base)
    core.buttons = [set(), set()]
    x = min(80, 225 - distance)
    core.put(P1, x << 8); core.put(P2, (x + distance) << 8)
    core.put(P1 + 16, 200); core.put(P2 + 16, 200)
    core.put(P1 + 48, 5000)
    path, hits, state = [], [], {"hp": 200, "last": set()}

    def go(buttons, n, stop=lambda: False):
        core.buttons[0] = set(buttons)
        for i in range(n):
            core.step()
            st = core.ram[P1 + 8]
            if not path or path[-1] != st:
                path.append(st)
            now = core.word(P2 + 16)
            if now < state["hp"]:
                hits.append((len(path), state["hp"] - now))
                state["hp"] = now
            if i > 3 and stop():
                break
    if corner:                              # encosta no canto do cenário
        live, core.live = core.live, 0
        pipe, core.pipe = core.pipe, None   # a caminhada não vai para o vídeo
        sound, core.capture_audio = core.capture_audio, False
        for _ in range(12):                 # a câmera só anda com os dois juntos
            core.put(P2, core.word(P1) + (distance << 8))
            go({6}, 40)
        core.put(P2, core.word(P1) + (distance << 8))
        core.live, core.pipe, core.capture_audio = live, pipe, sound
        path.clear(); hits.clear()
        state["hp"] = core.word(P2 + 16)
    go((), 12)
    for w in script:
        if w[0] == "cmd":
            rule = next(r for r in info["rules"] if r["sid"] == w[1])
            last, before = rule["row"][1] & 15, None
            for d, b in rule["elements"]:
                if (d, b) == before:
                    go((), 2)
                before = (d, b)
                last = d & 15 or last
                state["last"] = {v for k, v in A.BUTTONS.items() if b & k}
                go(A.dirs(last, 1) | state["last"], 64 if d & 32 else 2)
            if w is script[-1] or not (isinstance(script[script.index(w) + 1][0], (set, frozenset))):
                go((), 4)
        elif w[0] == "livre":
            go((), 300, lambda: core.ram[P1 + 8] == 0)
        elif w[0] == "fim":
            go((), 300, lambda: core.ram[P1 + 8] == 0 and core.ram[P2 + 8] == 0)
        else:
            go(state["last"] if "last" in w[0] else w[0], w[1])
    go((), pad)
    return dict(entered=script[0][1] in path, path=path, recovery=1,
                damage=200 - state["hp"], impacts=hits)


def rehearse(core, base, info, rule, e, pick):
    best, seen = None, set()
    show = SHOW.get((core.ch, rule["sid"]))
    if show and (not pick or "cena" in show):
        core.pick, core.seen, core.queue, core.last, core.live = pick, [], [], 0, 0
        if "cena" in show:
            kw = dict(show, script=show["cena"])
            r = drive(core, base, info, **kw)
        else:
            kw = dict({"hold": 2}, **show)
            if e and "/SDM" in e["src"]:
                kw["use_max"] = True
            r = A.attempt(core, base, info, rule, limit=700, lead=12, **kw)
        if r["entered"] and r["damage"]:
            return (True,), kw, r, []
    extra = []
    if len(rule["elements"]) > 2 and not any(d & 15 for d, _b in rule["elements"]):
        extra = [dict(mash=100, distance=d) for d in (90, 50)]
    elif rule["row"][3] & 3 and ((e or {}).get("total") or not e):
        extra = [dict(wall=1, distance=d, up=u) for u in (0, 48, 72, 96, 120)
                 for d in (24, 34, 44, 60, 90, 120)]
    elif not rule["row"][3] & 3 and (e or {}).get("total"):
        extra = [dict(fall=h, distance=d) for h in (43, 60, 30) for d in (28, 44, 60)]
    want = (e or {}).get("total") or 0
    tries = 0
    for kw in situations(info, rule["sid"], e, rule["sid"] in core.shots):
        key = json.dumps(kw, sort_keys=True)
        if key in seen:
            continue
        seen.add(key)
        core.pick, core.seen, core.queue, core.last, core.live = pick, [], [], 0, 1
        r = A.attempt(core, base, info, rule, limit=700, lead=12, **kw)
        core.live = 0
        if not r["entered"]:
            continue
        tries += 1
        s = (rule["sid"] in r["path"], r["recovery"] is not None,
             len(core.seen), min(r["damage"], 150), len(r["impacts"]))
        if best is None or s > best[0]:
            best = (s, kw, r, list(core.seen))
        done = want and r["damage"] >= want * .9 or not want and r["damage"] > 8
        if done and best[0][0] or tries >= 14 and best[2]["damage"]:
            break
    if best and best[2]["damage"]:
        return best
    if (e or {}).get("de") or not rule["row"][3] & 3:   # rival na altura medida no arcade
        for d in (24, 40, 12):
            for a in (43, 72, 20):
                for o in (0, 90, 120, 64):
                    kw = dict(hold=1, distance=d, air_height=a, opponent_air=o > 0,
                              opponent_height=o)
                    r = A.attempt(core, base, info, rule, limit=700, lead=12, **kw)
                    if r["entered"] and r["damage"]:
                        return (True,), kw, r, []
    for kw in extra:
        r = staged(core, base, rule, **kw)
        direct = rule["sid"] in r["path"] or (e or {}).get("grab")
        if r["entered"] and direct and (r["damage"] or not best):
            return (True,), kw, r, []
    return best


def clip(core, base, info, rule, kw, pick):
    if "script" in kw:
        drive(core, base, info, **kw)
        return
    if {"mash", "fall", "wall"} & set(kw):
        staged(core, base, rule, pad=14, **kw)
        return
    core.pick, core.seen, core.queue, core.last, core.live = pick, [], [], 0, 1
    A.attempt(core, base, info, rule, limit=560, lead=12, tail_padding=14, **kw)
    core.live = 0


def normals(core, base, say, near=False):
    """Normais: de longe, de perto, agachado, no ar, CD e provocação."""
    def play(dist, keys, air, low, wait):
        """Encena um golpe; -> dano."""
        core.load(base)
        core.buttons = [set(), set()]
        core.put(P1, 90 << 8); core.put(P2, (90 + dist) << 8)
        core.put(P1 + 16, 200); core.put(P2 + 16, 200)
        core.step(6)
        if air:
            core.buttons[0] = {4, 7} if air == 1 else {4}
            core.step(5)
            core.buttons[0] = set()
            for _ in range(40):
                core.step()
                if core.word(P1 + 2) >> 8 > 60:
                    break
            core.step(wait)
        if low:
            core.buttons[0] = {5}
            core.step(8)
        core.buttons[0] = set(keys) | ({5} if low else set())
        core.step(3)
        core.buttons[0] = {5} if low else set()
        for _ in range(90):
            core.step()
            if core.ram[P1 + 8] in ((1, 2, 3) if low else (0,)):
                break
        core.buttons[0] = set()
        core.step(6)
        return 200 - core.word(P2 + 16)

    def one(name, cmd, dists, keys, air=False, low=False):
        """Ensaia sem gravar até o golpe acertar; depois grava."""
        held = core.pipe, core.capture_video, core.capture_audio
        core.pipe, core.capture_video, core.capture_audio = None, False, False
        ways = [(d, a, w) for a in ((1, 2) if air else (0,))
                for w in ((0, 8, 14, 20, 26, 32) if air else (0,)) for d in dists]
        best = next((w for w in ways if play(w[0], keys, w[1], low, w[2]) > 0), None)
        core.pipe, core.capture_video, core.capture_audio = held
        if not best:
            print(f"sem acerto: {name}", flush=True)
        d, a, w = best or ways[0]
        core.strip = say(name, cmd, "Golpe normal")
        play(d, keys, a, low, w)
    for b in "ABCD" * (not near):
        one(f"{b} de longe", b, (78, 68, 60, 52), {PAD[b]})
    for b in "ABCD":
        one(f"{b} de perto", b, (26, 22), {PAD[b]})
    if near:
        return
    for b in "ABCD":
        one(f"{b} agachado", "↓ + " + b, (44, 34, 26), {PAD[b]}, low=True)
    for b in "ABCD":
        one(f"{b} no ar", "no ar: " + b, (90, 70, 50, 34, 110, 130), {PAD[b]}, air=True)
    one("Golpe forte", "C+D", (50, 40, 30), {PAD["C"], PAD["D"]})
    core.strip = say("Provocação", "SELECT", "Golpe normal")
    play(100, {2}, 0, False, 0)


def throw_name(ch, button):
    """Nome do arremesso de chão no arcade, pelo botão."""
    for f in sorted((ROOT / "decomp/kof98" / ch / "arremessos").glob("*/dados.json")):
        d = json.loads(f.read_text())
        for v in d["versoes"]:
            c = v["comando"]
            if not v["ex"] and c.startswith("perto") and button in c.rsplit("+", 1)[-1]:
                return d["golpe"]
    return "Arremesso"


def throws(core, base, say, ch, table):
    """Arremessos: C e D no chão e, para quem tem, o aéreo.  -> relatório."""
    own = next(((int(s), pretty(e["src"])) for s, e in table.items()
                if "C" in e.get("liga", {}).get("btn", "")), None)
    rows = [(*(own or (74, throw_name(ch, "C"))), "perto: → + C", "C", 0)]
    for sid, e in sorted(table.items(), key=lambda r: r[1].get("liga", {}).get("arremesso", 0)):
        air = e.get("liga", {}).get("arremesso")
        if air is not None and e["liga"].get("btn") != "C":   # o C já entrou
            rows.append((int(sid), pretty(e["src"]),
                         "no ar, perto: → + D" if air else "perto: → + D", "D", air))
    out = []
    for sid, name, cmd, btn, air in rows:
        core.load(base)
        core.buttons = [set(), set()]
        core.put(P1, 100 << 8); core.put(P2, 122 << 8)
        core.put(P1 + 16, 200); core.put(P2 + 16, 200)
        core.strip = say(name, cmd, "Arremesso aéreo" if air else "Arremesso")
        core.step(10)
        if air:
            core.buttons = [{4}, {4}]
            core.step(14)
            core.buttons[1] = set()
        core.buttons[0] = {7}
        core.step(1)
        core.buttons[0] = {7, PAD[btn]}
        core.step(4)
        core.buttons[0] = set()
        seen = set()
        for i in range(200):
            core.step()
            seen.add(core.ram[P1 + 8])
            if i > 30 and core.ram[P1 + 8] == 0 and core.ram[P2 + 8] == 0:
                break
        core.step(8)
        out.append([ch, sid, name, 200 - core.word(P2 + 16) if seen & {sid, *((75,) if sid == 74 else ())} else "não saiu", 1])
    return out


def darts(core, base, say):
    """Choi: as investidas encadeadas do Senpuu Hien Shitotsu."""
    way = {"6": ({7}, 109, "→"), "4": ({6}, 109, "←"), "9": ({4, 7}, 66, "↗"),
           "8": ({4}, 68, "↑"), "3": ({5, 7}, 59, "↘"), "2": ({5}, 98, "↓")}
    for turns, gap in (("64", 70), ("983", 130), ("82", 60)):
        core.load(base)
        core.buttons = [set(), set()]
        core.put(P1 + 16, 200); core.put(P2 + 16, 200)
        core.strip = say("Senpuu Hien Shitotsu encadeado", "[←] → + D"
                         + "".join(f"   ›   {way[t][2]} + A" for t in turns), "Especial")
        core.buttons[0] = {6}
        for _ in range(70):
            core.put(P1, 80 << 8); core.put(P2, (80 + gap) << 8)
            core.step()
        core.buttons[0] = {7, PAD["D"]}
        core.step(3)
        left, age, last = list(turns), 0, None
        for t in range(420):
            core.buttons[0] = set()
            st = core.ram[P1 + 8]
            age = age + 1 if st == last else 1
            last = st
            if st in (109, 66, 68, 59, 98) and 3 <= age < 6 and left:
                core.buttons[0] = way[left[0]][0] | {PAD["A"]}
                if age == 5:
                    left.pop(0)
            core.step()
            if t > 30 and st == 0 and age > 10:
                break


def systems(core, base, say):
    for sid, (name, cmd) in SYSTEM.items():
        core.load(base)
        core.buttons = [set(), set()]
        x = 150 if sid == 94 else 80
        core.put(P1, x << 8); core.put(P2, (x + (70 if sid == 94 else 40)) << 8)
        core.put(P1 + 48, 2000)
        core.strip = say(name, cmd, "Sistema")
        core.step(8)
        core.buttons[0] = set(P.SYSTEM[sid])
        core.step(3)
        core.buttons[0] = set()
        core.step(12)
        if sid == 69:
            core.buttons[0] = {1}
            core.step(3)
            core.buttons[0] = set()
        core.step(50)


def order(info, table, ch):
    rules = {}
    for r in info["rules"]:
        rules.setdefault(r["sid"], r)

    def key(sid):
        e = table[ch].get(str(sid))
        sup = 85 <= sid <= 89 or bool(e and "DM" in e["src"].split("/")
                                      and not e["src"].startswith("hakki_kyaku"))
        cmd = bool(e and "cancel" in e and not sup)
        if not e:
            return (port_kind(sid, rules[sid], info["names"].get(sid, "")), f"~{sid}", sid)
        return (3 if e and "SDM" in e["src"].split("/") else 2 if sup else 0 if cmd else 1,
                e["src"] if e else f"~{sid}", sid)
    return [(key(s)[0], s, rules[s]) for s in sorted(rules, key=key)]


def record(job):
    ch, rom, tables, work, only, dry = job
    table = json.load(open(ROOT / "tools/arcade_moves.json"))
    title = NAMES.get(ch, ch.capitalize())
    core = Rec(P.LIB, Path(rom))
    Follow.bank0 = Path(rom).read_bytes()[:0x10000]
    sel = A.boot_select(core)
    info = A.character(ch, Path(tables))
    info["names"] = list_names(tables, ch)
    text = (Path(tables) / f"{ch}_spr.inc").read_text()
    core.ch, wanted = ch, FIXED[ch] if only else None
    vx = re.findall(r"\.db \$(\w\w),\$(\w\w),", text[text.index(f"{ch}ProjTab:"):][:12000])
    core.shots = {i for i, (lo, hi) in enumerate(vx[:126]) if 1 <= int(hi, 16) < 128}
    mot = A.read_motions(text, ch)
    core.rows = {}
    for r in A.numbers(A.section(text, ch + "CmdTab")):
        if len(r) == 7 and 128 <= r[-1] < 255:
            core.rows.setdefault(r[-1], mot[r[0]])
    core.live = 0
    A.enter_fight(core, sel, ch, "iori" if ch == "kyo" else "kyo")
    core.ram[0x1090] = core.ram[0x1091] = 0
    A.settle(core)
    base = core.save()
    report, plan = [], []
    kinds = ("Golpe de comando", "Especial", "Super (DM)", "Super MAX (SDM)")
    for kind, sid, rule in order(info, table, ch):
        e = table[ch].get(str(sid))
        if sid == 74 or "arremesso" in (e or {}).get("liga", {}):
            continue
        if wanted and sid not in wanted:
            continue
        name = label(ch, sid, info, table) or f"Golpe {sid}"
        esc = (e or {}).get("escuta") or []
        shown = set()
        picks = [()]
        if esc:
            # sozinho e com cada caminho completo de continuações
            solo = any(str(r[0]).split()[0] not in arcade_moves.HOLD
                       for w in esc for r in w[2])
            picks = [()] * solo + paths(e)
        for pick in picks:
            best = rehearse(core, base, info, rule, e, pick)
            if not best:
                if pick == picks[0]:
                    report.append([ch, sid, name, "não saiu"])
                continue
            path = tuple(best[3])
            if path in shown:
                continue
            shown.add(path)
            cmd = notation(rule)
            if path and esc:
                cmd += "".join("   ›   " + spoken(q) for q in names(e, pick))
            plan.append((kind, name, cmd, rule, best[1], pick, sid))
            report.append([ch, sid, name, best[2]["damage"], len(best[2]["impacts"])])
            if dry:
                report[-1].append(str({k: v for k, v in best[1].items() if k != "script"}))
        for name, cmd, dist, script in SCENES.get((ch, sid), ()):
            r = drive(core, base, info, script, dist)
            plan.append((kind, name, cmd, rule, dict(script=script, distance=dist), (), sid))
            report.append([ch, sid, name, r["damage"], len(r["impacts"])])
    if dry:
        core.close()
        return ch, 0, len(plan), report
    fps = av_info(core).timing.fps or 60.0988
    rate = int(round(av_info(core).timing.sample_rate or 32040))
    out = Path(work) / f"{ch}.mp4"
    raw = Path(work) / f"{ch}_v.mp4"
    ff = subprocess.Popen(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
         "-s", f"{W}x{H}", "-r", f"{fps}", "-i", "-", "-c:v", "libx264", "-preset",
         "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", str(raw)],
        stdin=subprocess.PIPE)
    say = lambda name, cmd, kind: strip(title, name, cmd, kind)
    core.load(base)
    core.buttons = [set(), set()]
    core.capture_video = core.capture_audio = True
    core.step(2)
    core.audio_pcm = []
    core.pipe, core.strip = ff.stdin, say(title, "", "Elenco clássico")
    core.step(50)
    if not wanted or "perto" in wanted:
        normals(core, base, say, bool(wanted))
    if not wanted or "arremesso" in wanted:
        report += throws(core, base, say, ch, table[ch])
    if not wanted or 69 in wanted:
        systems(core, base, say)
    for kind, name, cmd, rule, kw, pick, sid in plan:
        core.strip = say(name, cmd, kinds[kind])
        clip(core, base, info, rule, kw, pick)
        if ch == "choi" and sid == 55:
            darts(core, base, say)
    core.pipe = None
    core.capture_video = core.capture_audio = False
    ff.stdin.close()
    if ff.wait():
        raise SystemExit(f"{ch}: ffmpeg falhou")
    wav = Path(work) / f"{ch}.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes(b"".join(core.audio_pcm))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(raw), "-i", str(wav),
                    "-c:v", "copy", "-c:a", "aac", "-ar", "48000", "-b:a", "128k",
                    "-shortest", str(out)], check=True)
    raw.unlink(); wav.unlink()
    n = core.frames
    core.close()
    return ch, n / fps, len(plan), report


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("chars", nargs="*")
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--tables", type=Path, default=ROOT / "build/gen_fight")
    ap.add_argument("--out", type=Path, default=ROOT / "work/videos/kof98_golpes_38.mp4")
    ap.add_argument("--work", type=Path, default=ROOT / "work/videos/golpes")
    ap.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 4) - 2))
    ap.add_argument("--musica", type=Path)
    ap.add_argument("--corrigidos", action="store_true", help="só os golpes de FIXED")
    ap.add_argument("--ensaio", action="store_true", help="só ensaia e lista, sem gravar")
    a = ap.parse_args()
    if a.corrigidos:
        a.out = a.out.with_name("kof98_golpes_corrigidos.mp4")
        a.work = a.work.with_name("golpes_corrigidos")
    chars = a.chars or sorted(FIXED if a.corrigidos else
                              json.load(open(ROOT / "tools/arcade_moves.json")))
    a.work.mkdir(parents=True, exist_ok=True)
    # ROM e dados MSU sem as faixas .pcm: só os sons do jogo
    rom = a.work / "rom" / a.rom.name
    rom.parent.mkdir(exist_ok=True)
    for ext in (".sfc", ".msu"):
        src, dst = a.rom.with_suffix(ext), rom.with_suffix(ext)
        dst.unlink(missing_ok=True)
        if src.exists():
            dst.symlink_to(src.resolve())
    reports, total = [], 0
    with ProcessPoolExecutor(a.jobs, max_tasks_per_child=1) as ex:
        jobs = [(c, str(rom), str(a.tables), str(a.work), a.corrigidos, a.ensaio) for c in chars]
        for ch, secs, n, rep in ex.map(record, jobs):
            total += secs
            miss = [r[1:3] for r in rep if r[3] == "não saiu"]
            zero = [r[1:3] for r in rep if r[3] == 0]
            print(f"{ch}: {secs:.0f} s, {n} golpes; não saiu {miss}; sem dano {zero}", flush=True)
            reports += rep
    if a.ensaio:
        for r in reports:
            print("@", *r, sep="\t")
        return
    lst = a.work / "lista.txt"
    lst.write_text("".join(f"file '{(a.work / (c + '.mp4')).resolve()}'\n" for c in chars))
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst)]
    if a.musica:
        cmd += ["-stream_loop", "-1", "-i", str(a.musica), "-filter_complex",
                "[1:a]volume=0.35[m];[0:a][m]amix=inputs=2:duration=first:normalize=0[a]",
                "-map", "0:v", "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "160k"]
    else:
        cmd += ["-c", "copy"]
    subprocess.run(cmd + ["-movflags", "+faststart", str(a.out)], check=True)
    a.out.with_suffix(".json").write_text(json.dumps(reports, ensure_ascii=False, indent=0))
    print(f"{a.out}: {total / 60:.1f} min")


if __name__ == "__main__":
    main()
