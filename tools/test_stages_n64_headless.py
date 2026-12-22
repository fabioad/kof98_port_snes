#!/usr/bin/env python3
"""Confere os 10 cenarios de stages_n64 na ROM principal (snes9x sem tela).

Entra em luta em cada cenario, anda de ponta a ponta e verifica, a cada
quadro, contra os pacotes versionados:

  * CHR e pool na VRAM iguais aos do pacote e estaveis;
  * o mapa de BG1 so contem palavras de alguma pose da celula;
  * as 8 poses passam em ordem e no periodo certo, e, com a troca concluida,
    todas as celulas mostram a pose atual;
  * camx anda de 0 a 64 (25 em FIGHTER SCALE = SNES), no maximo 2 px por quadro.

Tambem mede quadros perdidos (framecnt parado).

Uso: python3 tools/test_stages_n64_headless.py [--snes] [--shots DIR]
     [--rom ROM] [--stages 0,3]
"""
import argparse
import ctypes as C
import json
import struct
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import build_stages as bs                                    # noqa: E402
from capture_pair_headless import save_frame, tap            # noqa: E402
from test_fighter_scale_headless import A, FSC_ON, GS, to_row  # noqa: E402
from test_static_stages import (CORE, VRAM_ID, Core, enter_fight,  # noqa: E402
                                pinned_rom, wait)

NAMES = [Path(p).stem for p in bs.sorted_stage_paths()]
MAP, POOL = 0x9000, bs.DYN_BASE * 32
LEFT, RIGHT = 6, 7


def run(rom, stage, snes, shots):
    name, kind = NAMES[stage], "snes" if snes else "arcade"
    chr_b, map_b, _pal, pool, clips = bs.load_pack(name, kind)
    allowed = [{w} for w in struct.unpack("<2048H", map_b)]
    for clip in clips:
        for row in clip["cells"]:
            allowed[row[0]] |= set(row[1:])
    c = Core(CORE, rom)
    try:
        ptr = c.lib.retro_get_memory_data(VRAM_ID)
        assert ptr and c.lib.retro_get_memory_size(VRAM_ID) == 65536
        vram = (C.c_ubyte * 65536).from_address(ptr)
        if snes:
            for _ in range(80):                  # abertura, titulo, menu
                if c.word(GS) == 6:
                    break
                tap(c, 3)
            for _ in range(20):
                c.ram[0xF070] = 6                            # OPTIONS
                tap(c, 3)
                if c.word(GS) != 6:
                    break
            wait(c, lambda: c.word(GS) == 11, "options")
            c.step(20)
            to_row(c, 2)
            if not c.ram[FSC_ON]:
                tap(c, RIGHT)
            assert c.ram[FSC_ON] == 1, "FIGHTER SCALE"
            to_row(c, 5)                                     # EXIT
            tap(c, A)
            wait(c, lambda: c.word(GS) == 6, "mode menu")
        enter_fight(c)
        wait(c, lambda: c.word(0x4008) == c.word(0x4048) == 0, "idle",
             limit=1800)
        c.step(30)
        assert c.ram[0x1087] == stage, "cenario errado"
        cams, bad, switch, late, order = [], set(), [], 0, 0
        pose0 = None
        lag, last = 0, c.ram[0x1000 + FRAMECNT]
        for t in range(900):
            # os dois juntos para a esquerda, para a direita e parados
            b = LEFT if t < 200 else RIGHT if t < 500 else None
            c.buttons = [{b} if b else set(), {b} if b else set()]
            c.capture_video = bool(shots) and t in (190, 490, 700)
            c.step()
            assert c.ram[0x1020] == 1, (t, "saiu da luta")
            now = c.ram[0x1000 + FRAMECNT]
            lag += now == last
            last = now
            cams.append(c.word(0x1089))
            if bytes(vram[:len(chr_b)]) != chr_b:
                raise AssertionError((t, "CHR difere do pacote"))
            if bytes(vram[POOL:POOL + len(pool)]) != pool:
                raise AssertionError((t, "pool difere do pacote"))
            tmap = struct.unpack("<2048H", bytes(vram[MAP:MAP + 4096]))
            bad |= {i for i, w in enumerate(tmap) if w not in allowed[i]}
            pose = c.word(0x52C0)
            if c.word(0x52A0) == c.word(0x52B0):
                bad |= {r[0] for k in clips for r in k["cells"]
                        if tmap[r[0]] != r[1 + pose % len(k["ticks"])]}
            else:
                late += 1
            if pose0 is not None and pose != pose0:
                switch.append(t)
                order += pose != (pose0 + 1) % 8
            pose0 = pose
            if c.capture_video and c.last_frame:
                shots.mkdir(parents=True, exist_ok=True)
                save_frame(c.last_frame, shots / f"{kind}-{stage}-{t}.png")
        top = 25 if snes else 64
        jump = max(abs(a - b) for a, b in zip(cams, cams[1:]))
        tick = clips[0]["ticks"][0]
        period = ((switch[-1] - switch[0]) / (len(switch) - 1)
                  if len(switch) > 1 else 0)
        errors = []
        if bad:
            errors.append(f"{len(bad)} celulas erradas "
                          f"{sorted(bad)[:8]}")
        if order or not tick <= period <= tick * 1.15:
            errors.append(f"{len(switch)} trocas, {order} fora de ordem")
        if min(cams) < 0 or max(cams) > top or jump > 2:
            errors.append("camera")
        print(f"{kind} {stage} {name}: "
              f"{'FALHA ' + '; '.join(errors) if errors else 'PASS'} | camx "
              f"{min(cams)}..{max(cams)} passo {jump} | periodo {period:.2f} de {tick}, "
              f"{late}/900 quadros em troca | {lag}/900 quadros perdidos", flush=True)
        return not errors
    finally:
        c.close()


FRAMECNT = 0


def main():
    global FRAMECNT
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--snes", action="store_true")
    ap.add_argument("--shots", type=Path)
    ap.add_argument("--stages", default=",".join(map(str, range(10))))
    a = ap.parse_args()
    import re
    src = (ROOT / "src/engine/fight.asm").read_text()
    FRAMECNT = int(re.search(r"^\.DEFINE framecnt\s+\$([0-9A-F]+)", src,
                             re.M)[1], 16)
    ok = True
    with TemporaryDirectory(prefix="stages-n64-") as td:
        for stage in map(int, a.stages.split(",")):
            rom = pinned_rom(a.rom, a.rom.with_suffix(".sym"),
                             a.rom.with_suffix(".msu"), Path(td), stage,
                             f"s{stage}")
            try:
                ok &= run(rom, stage, a.snes, a.shots)
            except AssertionError as exc:
                ok = False
                print(f"{stage} {NAMES[stage]}: FALHA {exc}", flush=True)
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()
