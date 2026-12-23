#!/usr/bin/env python3
"""Wharf: Mr. Big e Duck King saem da plateia quando estao na luta.

Nos dois cenarios Wharf, com cada um dos dois de cada lado, um contra o outro
e nenhum deles, percorre o cenario inteiro e compara a VRAM com a variante
esperada (run() de test_stages_n64_headless.py).  Em TEAM VS basta um membro
reserva da equipe: o cenario so carrega uma vez por partida.

Uso: python3 tools/test_wharf_npc_headless.py [--rom ROM] [--shots DIR]
"""
import argparse
import ctypes as C
import re
from pathlib import Path
from tempfile import TemporaryDirectory

from test_stages_n64_headless import (CORE, NAMES, ROOT, STAGEIDX,  # noqa: E402
                                      VRAM_ID, Core, check_vram, pinned_rom,
                                      q, run)
from test_roster import parse_tables
import test_team_order_headless as team

ROSTER = {v["name"]: (i, v["cell"]) for i, v in parse_tables().items()}
ID = {n: i for n, (i, _cell) in ROSTER.items()}
BIG, DUCK, KYO = ID["mrbig"], ID["duckking"], ID["kyo"]
CASES = (((KYO, ID["iori"]), None), ((BIG, KYO), "big"), ((KYO, BIG), "big"),
         ((DUCK, KYO), "duck"), ((KYO, DUCK), "duck"),
         ((BIG, DUCK), "both"), ((DUCK, BIG), "both"), ((BIG, BIG), "big"))


def pin_campaign(rom, stage):
    """Fixa tambem o sorteio de MkCampPickStageFar (usado em TEAM VS):
    cmp #5 / beq / sta C_STAGE -> lda #stage / nop nop / sta C_STAGE."""
    data = bytearray(rom.read_bytes())
    at = [m.start() for m in re.finditer(
        rb"\xC9\x05\xF0.\x8D\xC4\x10", data, re.S)]
    assert len(at) == 1, at
    data[at[0]:at[0] + 4] = bytes((0xA9, stage, 0xEA, 0xEA))
    rom.write_bytes(data)


def team_match(rom, stage, sides, npc):
    """TEAM VS entre dois trios escolhidos na selecao."""
    c = Core(CORE, rom)
    try:
        team.enter_mode(c, 3)
        c.ram[team.CPU1] = c.ram[team.CPU2] = 0
        for side, trio in enumerate(sides):
            team.CELLS = [ROSTER[n][1] for n in trio]
            team.pick_team(c, side)
        team.wait_fight(c)
        assert c.ram[STAGEIDX] == stage, "cenario errado"
        got = list(c.ram[team.TEAM:team.TEAM + 6])
        assert got == [ID[n] for trio in sides for n in trio], got
        vram = (C.c_ubyte * 65536).from_address(
            c.lib.retro_get_memory_data(VRAM_ID))
        ref = q.Vram(NAMES[stage], npc=npc)
        for t in range(300):                    # 1a rodada
            c.step()
            check_vram(c, ref, bytes(vram), t)
        # o reserva entra e o cenario continua o mesmo
        c.put(0x4010, 0)
        c.put(0x4050, 200)
        team.wait(c, lambda: c.ram[team.GS] == 2, "KO")
        team.wait_fight(c)
        assert c.ram[0x1085] == ID[sides[0][1]], "nao trocou de lutador"
        for t in range(300, 600):
            c.step()
            check_vram(c, ref, bytes(vram), t)
        print(f"TEAM VS {stage} {sides}: PASS "
              f"{'sem ' + npc if npc else 'completo'}", flush=True)
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--shots", type=Path)
    ap.add_argument("--team", action="store_true", help="so TEAM VS")
    a = ap.parse_args()
    ok = True
    with TemporaryDirectory(prefix="wharf-npc-") as td:
        for stage in [i for i, n in enumerate(NAMES)
                      if q.stage_art(n) in q.NPC]:
            rom = pinned_rom(a.rom, a.rom.with_suffix(".sym"),
                             a.rom.with_suffix(".msu"), Path(td), stage,
                             f"s{stage}")
            pin_campaign(rom, stage)
            for n, (chars, npc) in enumerate(CASES if not a.team else ()):
                try:
                    ok &= run(rom, stage, n % 2 == 0,
                              a.shots and a.shots / f"{npc}{n}", chars, npc)
                except AssertionError as exc:
                    ok = False
                    print(f"{stage} {chars}: FALHA {exc}", flush=True)
            trio, other = ("kyo", "iori", "terry"), ("mai", "ryo", "athena")
            for sides, npc in (
                    ((trio, other), None),
                    ((("kyo", "iori", "duckking"), other), "duck"),
                    ((trio, ("mai", "mrbig", "ryo")), "big"),
                    ((("kyo", "mrbig", "iori"),
                      ("mai", "ryo", "duckking")), "both")):
                try:
                    team_match(rom, stage, sides, npc)
                except AssertionError as exc:
                    ok = False
                    print(f"TEAM VS {stage} {sides}: FALHA {exc}", flush=True)
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()
