#!/usr/bin/env python3
"""Golpes de Krauser, Geese, Mr. Big, Kasumi, M. Bison, Yuki, John, Duck King e
Eiji na ROM (tools/mugen_moves.py).

Cada comando é feito no controle, a 30 px (e a 110 px quando o golpe viaja).
Confere acertos, dano e se há ou não projétil.

    python3 tools/test_mugen_moves_headless.py [--snes] [personagem...]

--snes roda com FIGHTER SCALE = SNES.
"""
import contextlib
import io
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
with contextlib.redirect_stdout(io.StringIO()):
    import audit_specials_headless as audit
from calibration.headless import Core                            # noqa: E402
from test_counter_grab_headless import boot_select as boot      # noqa: E402
from test_counter_grab_headless import enter_fight              # noqa: E402
from test_fighter_scale_headless import FSC_ON, FSC_OPT         # noqa: E402

SNES = "--snes" in sys.argv
CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
SPARKS = 0x4200
WAYS = ({}, {"hold": 3}, {"hold": 3, "combine_finish": True},
        {"keep_direction": False, "hold": 3}, {"expand_half_circle": True})
# personagem: {sid: (distâncias, acertos mínimos, dano mín., dano máx., tiro)}
# tiro None = não importa (quem está colado pode tomá-lo no mesmo tick)
NEAR, BOTH = (30,), (30, 110)
CASES = {
    "krauser": {49: (BOTH, 1, 38, 46, False), 51: (BOTH, 2, 40, 48, False),
                85: (BOTH, 5, 125, 135, True), 86: (BOTH, 5, 145, 155, True),
                87: (NEAR, 14, 95, 125, False), 88: (BOTH, 5, 165, 175, True),
                109: (BOTH, 5, 50, 62, False), 110: (BOTH, 9, 75, 100, False),
                111: (BOTH, 9, 70, 95, False), 112: (BOTH, 9, 70, 95, False),
                113: (BOTH, 8, 95, 125, False), 116: (NEAR, 1, 45, 60, False),
                117: (NEAR, 9, 75, 100, False)},
    "geese": {85: (NEAR, 5, 55, 65, True), 87: (NEAR, 4, 100, 125, False),
              88: (NEAR, 5, 110, 125, True), 107: (NEAR, 2, 12, 22, False),
              108: (NEAR, 1, 38, 48, False), 109: (NEAR, 1, 75, 90, False),
              110: (BOTH, 7, 70, 95, False), 111: (BOTH, 7, 70, 95, False),
              112: (BOTH, 15, 95, 125, False)},
    "mrbig": {85: (BOTH, 8, 48, 65, False), 87: (BOTH, 3, 27, 75, None),
              88: (BOTH, 3, 33, 95, None), 89: (BOTH, 15, 75, 105, False),
              109: (NEAR, 10, 35, 46, False), 110: (BOTH, 3, 33, 115, None)},
    "kasumi": {50: (NEAR, 4, 24, 32, False), 52: (BOTH, 1, 14, 14, None),
               53: (BOTH, 1, 18, 18, None), 56: (BOTH, 1, 14, 14, None),
               60: (NEAR, 2, 10, 48, False), 61: (NEAR, 1, 14, 14, None),
               85: (BOTH, 5, 65, 80, True), 87: (BOTH, 5, 115, 130, True)},
    # Carregar para trás afasta: quem entra colado chega aos supers a 180 px.
    "vega": {48: (BOTH, 1, 34, 34, True), 49: (BOTH, 1, 42, 42, True),
             54: (BOTH, 1, 28, 28, False), 85: (BOTH, 5, 60, 70, True),
             86: (BOTH, 6, 50, 75, False), 87: (BOTH, 6, 95, 100, True),
             88: (BOTH, 7, 90, 120, False)},
    # O arremesso do 48 e do 55 nasce à frente de quem está colado, como na
    # origem.  53 e 56 contam o normal que abre a sequência de botões.
    "yuki": {48: ((90,), 1, 14, 14, None), 52: (BOTH, 1, 8, 20, False),
             53: (NEAR, 13, 40, 48, False), 56: (NEAR, 13, 50, 60, False),
             57: (NEAR, 3, 20, 32, False), 58: (NEAR, 1, 13, 13, False),
             59: (NEAR, 1, 13, 13, False), 64: (NEAR, 2, 30, 35, False),
             60: (NEAR, 2, 30, 35, False), 85: (NEAR, 2, 80, 92, True),
             86: (NEAR, 10, 60, 90, False), 87: (NEAR, 2, 115, 124, True),
             88: (NEAR, 14, 74, 115, False), 89: (BOTH, 5, 115, 124, True),
             109: (BOTH, 5, 80, 90, True)},
    "john": {48: (BOTH, 1, 14, 14, None), 49: (BOTH, 1, 16, 16, None),
             54: (NEAR, 6, 40, 52, False), 55: (NEAR, 6, 40, 52, False),
             60: (NEAR, 1, 19, 19, False), 62: (NEAR, 2, 33, 38, False),
             85: (BOTH, 5, 70, 70, True), 86: (BOTH, 5, 70, 70, True),
             87: (BOTH, 5, 95, 95, True), 88: (BOTH, 5, 75, 75, None),
             89: (BOTH, 7, 115, 124, None)},
    # O 86 só investe; os golpes seguintes pedem botões (beat_rush).
    "duckking": {48: (NEAR, 1, 23, 23, False), 49: (NEAR, 4, 29, 29, False),
                 50: (NEAR, 4, 24, 24, False), 51: (NEAR, 5, 30, 30, False),
                 52: (NEAR, 1, 23, 23, False), 53: (NEAR, 2, 33, 33, False),
                 54: (NEAR, 2, 35, 35, False), 55: (NEAR, 4, 44, 44, False),
                 59: (NEAR, 1, 23, 23, False), 60: (NEAR, 1, 23, 23, False),
                 64: (NEAR, 2, 22, 23, False), 87: (NEAR, 9, 95, 110, False),
                 89: (BOTH, 11, 110, 120, False), 104: (NEAR, 1, 4, 12, False)},
    # A kunai nasce além de quem está colado, como na origem.
    "eiji": {50: (NEAR, 1, 30, 30, False), 51: (NEAR, 1, 36, 36, False),
             61: (NEAR, 1, 48, 48, None), 107: (NEAR, 1, 38, 38, None),
             62: (NEAR, 2, 39, 39, False), 85: (BOTH, 5, 75, 75, True),
             86: (BOTH, 5, 90, 90, True), 87: (BOTH, 10, 120, 120, True),
             108: ((60, 90), 1, 21, 21, None), 109: (NEAR, 10, 75, 84, False),
             110: (NEAR, 12, 110, 120, False), 111: (NEAR, 6, 115, 122, False)},
}


def boot_select(core):
    state = boot(core)
    if SNES:
        core.ram[FSC_ON] = core.ram[FSC_OPT] = 1
        state = core.save()
    return state


def check(name):
    info = audit.character(name, ROOT / "build/gen_fight")
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    bad = 0
    try:
        select = boot_select(core)
        enter_fight(core, select, name, "kyo")
        base, plain = core.save(), core.step
        shots = [0]

        def step(n=1):
            for _ in range(n):
                plain(1)
                shots[0] += any(core.ram[SPARKS + k * 20 + 15] & 0x80
                                for k in (0, 1))
        core.step = step
        rules = {}
        for r in info["rules"]:
            rules.setdefault(r["sid"], r)
        for sid, (dists, contacts, low, high, shot) in CASES[name].items():
            for dist in dists:
                if SNES and dist > 30:           # o alcance encolhe junto
                    if (name, sid) == ("vega", 48):
                        continue                 # carregar o põe a 200 px
                    dist = dist * 7 // 8
                for way in WAYS:
                    shots[0] = 0
                    res = audit.attempt(core, base, info, rules[sid],
                                        distance=dist, power=3000, limit=520,
                                        **way)
                    if res["entered"]:
                        break
                hits = [i["hp_before"] - i["hp_after"] for i in res["impacts"]]
                why = []
                if not res["entered"]:
                    why.append(f"não entrou {res['path']}")
                if len(hits) < contacts:
                    why.append(f"{len(hits)} acertos, mínimo {contacts}")
                if not low <= sum(hits) <= high:
                    why.append(f"dano {sum(hits)}, esperado {low}-{high}")
                if shot is not None and bool(shots[0]) != shot:
                    why.append("projétil " + ("ausente" if shot else "indevido"))
                bad += bool(why)
                print(f"{'FALHA' if why else 'OK   '} {name} {sid} a {dist} px: "
                      f"{len(hits)} acertos, {sum(hits)} de dano"
                      + "".join(f"; {w}" for w in why), flush=True)
    finally:
        core.close()
    return bad


def fight(name, gap):
    core = Core(CORE, ROOT / "kof98-snes.sfc")
    enter_fight(core, boot_select(core), name, "kyo")
    core.ram[0x1090] = core.ram[0x1091] = 0          # dois jogadores
    for base, x in ((audit.P1, 80), (audit.P2, 80 + gap)):
        core.put(base, x << 8)
        core.put(base + 16, 200)
    core.step(20)
    return core


def feed(core, steps, button):
    for keys in (*steps, {*steps[-1], button}):
        core.buttons[0] = set(keys)
        core.step(2)
    core.buttons[0] = set()


def senkou_nagashi():
    """214+A três vezes: os três golpes da cadeia têm de acertar."""
    core = fight("kasumi", 30)
    try:
        for wait in (6, 22, 150):
            feed(core, ({5}, {5, 6}, {6}), 1)
            core.step(wait)
        loss = 200 - core.word(audit.P2 + 16)
    finally:
        core.close()
    bad = loss != 43
    print(f"{'FALHA' if bad else 'OK   '} kasumi 60 em cadeia: {loss} de dano, "
          "esperado 43")
    return bad


def gedan_atemi(low):
    """426+B pega o golpe baixo e deixa passar o alto."""
    core = fight("geese", 35)
    try:
        feed(core, ({6}, {6, 5}, {5}, {5, 7}, {7}), 0)
        core.buttons[1] = {5, 0} if low else {1}
        core.step(6)
        core.buttons[1] = set()
        core.step(140)
        loss = 200 - core.word(audit.P2 + 16)
    finally:
        core.close()
    bad = loss != (16 if low else 0)
    print(f"{'FALHA' if bad else 'OK   '} geese 113 contra golpe "
          f"{'baixo' if low else 'alto'}: {loss} de dano")
    return bad


def bison(sid, wait, forward, expected):
    """40 ticks embaixo, cima + botão; A no ar solta o soco."""
    core = fight("vega", 80)
    try:
        core.buttons[0] = {5}
        core.step(60)
        core.buttons[0] = {4, 1 if sid == 52 else 0}
        core.step(3)
        core.buttons[0] = {7} if forward else set()
        core.step(wait)
        core.buttons[0] |= {1}
        core.step(4)
        core.buttons[0].discard(1)
        core.step(120)
        loss = 200 - core.word(audit.P2 + 16)
    finally:
        core.close()
    bad = loss != expected
    print(f"{'FALHA' if bad else 'OK   '} vega {sid} com A no ar: {loss} de "
          f"dano, esperado {expected}")
    return bad


def beat_rush():
    """O Beat Rush inteiro, com o botão de cada golpe apertado na sua janela."""
    core = fight("duckking", 30)
    try:
        core.put(audit.P1 + 48, 3000)
        feed(core, ({5}, {5, 6}, {6}, {5}, {5, 7}, {7}), 1)
        for _ in range(60):
            if core.ram[audit.P1 + 8] == 86:
                break
            core.step(1)
        tick = 0
        for due, button, motion in ((42, 1, 0), (54, 0, 0), (66, 1, 0),
                                    (78, 9, 0), (92, 9, 0), (106, 8, 0),
                                    (120, 9, 0), (134, 9, 1), (170, 9, 1)):
            for at, keys in (((due - 6, {5}), (due - 4, {5, 7}),
                              (due - 2, {7}), (due, {7, button}))
                             if motion else ((due, {button}),)) + (
                                 (due + 2, set()),):
                core.step(at - tick)
                tick = at
                core.buttons[0] = set(keys)
        core.step(180)
        loss = 200 - core.word(audit.P2 + 16)
    finally:
        core.close()
    bad = not 105 <= loss <= 120
    print(f"{'FALHA' if bad else 'OK   '} duckking 86 com os botões: {loss} de "
          "dano, esperado 105-120")
    return bad


EXTRA = {"duckking": beat_rush,
         "vega": lambda: bison(52, 28, False, 34) + bison(54, 64, True, 51),
         "kasumi": lambda: senkou_nagashi(),
         "geese": lambda: gedan_atemi(True) + gedan_atemi(False)}


if __name__ == "__main__":
    names = [n for n in sys.argv[1:] if n != "--snes"]
    total = sum(check(n) + EXTRA.get(n, int)() for n in names or CASES)
    print(f"{total} falhas")
    sys.exit(bool(total))
