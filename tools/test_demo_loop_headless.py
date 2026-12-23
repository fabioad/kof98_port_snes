#!/usr/bin/env python3
"""Deixa a ROM parada e acompanha o ciclo abertura -> demo CPU x CPU.

Em cada modo (ARCADE e FIGHTER SCALE = SNES) as lutas de demonstracao tem de
voltar sempre para a abertura, sem o jogo parar, e o cenario na VRAM tem de ser
o do modelo (tools/stage_n64_quant.py) enquanto a camera segue os lutadores.

A travada corrigida em 037c465 dependia do tempo exato do NMI e nunca apareceu
no snes9x: este teste cobre o caminho, nao aquela corrida.

Uso: python3 tools/test_demo_loop_headless.py [--rom ROM] [--fights 4]
"""
import argparse
import ctypes as C
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from test_stages_n64_headless import (CAMX, CORE, FRAMECNT, FSC_ON, GS,  # noqa
                                      NAMES, STAGEIDX, SW_L, SW_POSES,
                                      VRAM_ID, Core, check_vram, pixels, q)
from test_roster import parse_tables                                  # noqa

FIGHT, INTRO, OPENING = 1, 4, 14
ON_STAGE = (0, FIGHT, 2, INTRO)
SEL1, SEL2 = 0x1085, 0x1086
NPC_BIT = {i: {"mrbig": 1, "duckking": 2}.get(v["name"], 0)
           for i, v in parse_tables().items()}


def variant(c, stage):
    """Wharf: quem luta sai da plateia (SwNpcRow em stage_stream.asm)."""
    if not NAMES[stage].startswith("KOF98-USAWharfStage"):
        return None
    bits = NPC_BIT[c.ram[SEL1]] | NPC_BIT[c.ram[SEL2]]
    return (None, *q.VARIANTS)[bits]


def follow(c, ref, first):
    """Anda o modelo junto com o motor (no maximo uma coluna por quadro)."""
    if ref.first != first:
        ref.step(1 if first > ref.first else -1)
    for n, k in enumerate(ref.meta["clips"]):
        if k["cols"][0] < first + q.WIN and k["cols"][1] >= first:
            ref.clip(k, c.word(SW_POSES + 2 * n))


def run(rom, snes, fights):
    c = Core(CORE, rom)
    try:
        vram = (C.c_ubyte * 65536).from_address(
            c.lib.retro_get_memory_data(VRAM_ID))
        ref = stage = last = None
        seen = back = checks = still = lag = t = 0
        cams, frame = set(), None
        while back < fights:
            t += 1
            assert t < 9000 * (fights + 1), (t, "a demo nao voltou", back)
            if snes and t % 300 == 0:
                c.ram[FSC_ON] = 1
            c.capture_video = t % 5 == 0
            c.step()
            gs, now = c.ram[GS], c.ram[FRAMECNT]
            still = still + 1 if now == frame else 0
            lag += gs == FIGHT and now == frame
            frame = now
            # a abertura (e o boot) nao usam framecnt
            assert still < (900 if gs in ON_STAGE else 12000), (t, gs, "parou")
            if gs != last:
                seen += gs == FIGHT and last == INTRO
                back += gs == OPENING and seen > back
                last = gs
            if gs not in ON_STAGE or c.ram[STAGEIDX] >= len(NAMES):
                ref = None
                continue
            first = c.word(SW_L)
            if (ref is None or c.ram[STAGEIDX] != stage
                    or abs(ref.first - first) > 1):
                stage = c.ram[STAGEIDX]
                ref = q.Vram(NAMES[stage], start=first,
                             npc=variant(c, stage))
            follow(c, ref, first)
            if gs == FIGHT:
                cams.add(c.word(CAMX))
                # tela preta: a cena seguinte ja carrega os graficos dela
                if c.capture_video and pixels(c.last_frame).any():
                    check_vram(c, ref, bytes(vram), t)
                    checks += 1
        print(f"{'snes' if snes else 'arcade'}: PASS | {back} demos de volta "
              f"na abertura | {checks} quadros iguais ao modelo | camx "
              f"{min(cams)}..{max(cams)} | {lag} quadros perdidos", flush=True)
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--fights", type=int, default=4)
    a = ap.parse_args()
    for snes in (False, True):
        run(a.rom, snes, a.fights)


if __name__ == "__main__":
    main()
