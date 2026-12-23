#!/usr/bin/env python3
"""Confere os 10 cenarios de 768 px na ROM principal (snes9x sem tela).

Entra em luta em cada cenario, leva a camera de ponta a ponta e verifica, a
cada quadro, contra os pacotes versionados (assets/stages/stages_n64/wide):

  * as 33 colunas visiveis: mapa de BG1 e tiles na VRAM iguais aos do modelo
    de referencia (stage_n64_quant.Vram), cada clipe na pose que o motor diz;
  * as 8 poses passam em ordem e no periodo certo;
  * camx percorre 0..512, no maximo 6 px por quadro;
  * a tela: barras pretas em 0..31 e 208..223 e o cenario na posicao da camera.

Tambem mede quadros perdidos (framecnt parado).

Uso: python3 tools/test_stages_n64_headless.py [--snes] [--shots DIR]
     [--rom ROM] [--stages 0,3]
"""
import argparse
import ctypes as C
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import numpy as np                                           # noqa: E402

import build_stages as bs                                    # noqa: E402
import stage_n64_quant as q                                  # noqa: E402
from capture_pair_headless import save_frame, tap            # noqa: E402
from test_fighter_scale_headless import A, FSC_ON, GS, to_row  # noqa: E402
from test_static_stages import (CORE, VRAM_ID, Core, enter_fight,  # noqa: E402
                                pinned_rom, wait)

NAMES = [Path(p).stem for p in bs.sorted_stage_paths()]
MAP = 0x9000
LEFT, RIGHT = 6, 7
SW_L, SW_H, SW_P, SW_POSES = 0x5290, 0x52A0, 0x52A6, 0x52A8
CAMX, STAGEIDX, FRAMECNT = 0x1089, 0x1087, 0x1024


def pixels(frame):
    """Quadro do emulador -> altura x largura x 3, em 5 bits por canal."""
    w, h, _pitch, raw, fmt = frame
    a = np.frombuffer(raw, "<u2" if fmt == 2 else "<u4").reshape(h, -1)[:, :w]
    if fmt == 2:                                             # RGB565
        return np.stack([a >> 11, a >> 6 & 31, a & 31], -1)
    return np.stack([a >> 19 & 31, a >> 11 & 31, a >> 3 & 31], -1)


def enter(c, snes, chars=(0, 1)):
    """Do boot ate a luta, ligando FIGHTER SCALE = SNES se pedido."""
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
    enter_fight(c, chars)


def check_vram(c, ref, vram, t):
    """Compara o cenario na VRAM com o modelo; devolve (1a coluna, poses)."""
    clips, cam = ref.meta["clips"], c.word(CAMX)
    # o modelo segue a janela do motor, coluna por coluna
    first = c.word(SW_L)
    assert abs(first - ref.first) < q.WIN, (t, "janela", first)
    while ref.first != first:
        ref.step(1 if first > ref.first else -1)
    poses = [c.word(SW_POSES + 2 * i) for i in range(len(clips))]
    for k, p in zip(clips, poses):
        if k["cols"][0] < first + q.WIN and k["cols"][1] >= first:
            ref.clip(k, p)
    v = np.frombuffer(vram, np.uint8)
    tmap = v[MAP:MAP + 4096].view("<u2").reshape(2, 32, 32)
    left = cam // 8
    assert first <= left and left + 32 < first + q.WIN + 1, \
        (t, "camera fora da janela", cam, first)
    for x in range(left, min((cam + 255) // 8 + 1, q.COLS)):
        want = np.array(ref.meta["map"][x])
        got = tmap[x >> 5 & 1, :, x & 31]
        top = np.flatnonzero(got)[0] if got.any() else 0
        rows = got[4:4 + q.ROWS] if len(want) == q.ROWS else got
        assert (rows == want).all(), (t, "mapa", x, top)
        for w in np.unique(want & 1023):
            assert (v[w * 32:w * 32 + 32] == ref.v[w]).all(), \
                (t, "tile", x, int(w))
    return first, poses


def run(rom, stage, snes, shots, chars=(0, 1), npc=None):
    """npc: variante do cenario que esses dois lutadores pedem."""
    name, kind = NAMES[stage], "snes" if snes else "arcade"
    ref = q.Vram(name, npc=npc)
    clips, period = ref.meta["clips"], ref.meta["period"]
    pal = np.frombuffer(ref.pal, "<u2").reshape(-1, 16).astype(int)
    rgb = np.stack([pal & 31, pal >> 5 & 31, pal >> 10 & 31], -1)
    c = Core(CORE, rom)
    try:
        ptr = c.lib.retro_get_memory_data(VRAM_ID)
        assert ptr and c.lib.retro_get_memory_size(VRAM_ID) == 65536
        vram = (C.c_ubyte * 65536).from_address(ptr)
        enter(c, snes, chars)
        wait(c, lambda: c.word(0x4008) == c.word(0x4048) == 0, "idle",
             limit=1800)
        c.step(30)
        assert c.ram[STAGEIDX] == stage, "cenario errado"
        cams, switch, order, late, lag, match = [], [], 0, 0, 0, []
        pose0, last = None, c.ram[FRAMECNT]
        for t in range(1000):
            # os dois juntos para a esquerda, para a direita e parados
            b = LEFT if t < 300 else RIGHT if t < 850 else None
            c.buttons = [{b} if b else set(), {b} if b else set()]
            c.capture_video = t % 10 == 0
            before = c.word(SW_H)
            c.step()
            assert c.ram[0x1020] == 1, (t, "saiu da luta")
            now = c.ram[FRAMECNT]
            lag += now == last
            last = now
            cams.append(c.word(CAMX))
            first, poses = check_vram(c, ref, bytes(vram), t)
            pose = c.word(SW_P)
            late += any(p != pose for k, p in zip(clips, poses)
                        if k["cols"][0] < first + q.WIN
                        and k["cols"][1] >= first)
            if pose0 is not None and pose != pose0:
                switch.append(t)
                order += pose != (pose0 + 1) % 8
            pose0 = pose
            if c.capture_video and c.last_frame:
                px = pixels(c.last_frame)
                assert not px[:32].any() and not px[208:224].any(), \
                    (t, "barras")
                best = 0
                for h in {before, c.word(SW_H)}:
                    img = [ref_col(ref, rgb, x) for x in
                           range(h // 8, min(h // 8 + 33, q.COLS))]
                    img = np.concatenate(img, 1)[:, h % 8:][:, :256]
                    same = (px[32:208, :img.shape[1]] == img).all(-1)
                    best = max(best, same.mean())
                match.append(best)
                if shots and t in (290, 840, 990):
                    shots.mkdir(parents=True, exist_ok=True)
                    save_frame(c.last_frame, shots / f"{kind}-{stage}-{t}.png")
        jump = max(abs(a - b) for a, b in zip(cams, cams[1:]))
        mean = ((switch[-1] - switch[0]) / (len(switch) - 1)
                if len(switch) > 1 else 0)
        errors = []
        # as poses esperam os sprites: lutadores grandes as atrasam um pouco
        slack = 1.15 if chars == (0, 1) else 1.25
        if order or not period <= mean <= period * slack:
            errors.append(f"{len(switch)} trocas, {order} fora de ordem")
        if min(cams) != 0 or max(cams) != 512 or jump > 6:
            errors.append("camera")
        if min(match) < .4:
            errors.append(f"tela so bate {min(match):.0%} com o cenario")
        print(f"{kind} {stage} {name}{f' sem {npc}' if npc else ''}: "
              f"{'FALHA ' + '; '.join(errors) if errors else 'PASS'} | camx "
              f"{min(cams)}..{max(cams)} passo {jump} | periodo {mean:.2f} de "
              f"{period}, {late}/1000 quadros em troca | tela "
              f"{min(match):.0%}..{max(match):.0%} | {lag}/1000 quadros "
              f"perdidos", flush=True)
        return not errors
    finally:
        c.close()


def ref_col(ref, rgb, x):
    """Uma coluna de 8 px do cenario como esta na VRAM do modelo."""
    w = np.array(ref.meta["map"][x])
    bits = np.unpackbits(ref.v[w & 1023], axis=1).reshape(-1, 32, 8)
    px = (bits[:, 0:16:2] | bits[:, 1:16:2] << 1
          | bits[:, 16:32:2] << 2 | bits[:, 17:32:2] << 3)
    px = np.where((w & 0x4000)[:, None, None] > 0, px[:, :, ::-1], px)
    px = np.where((w & 0x8000)[:, None, None] > 0, px[:, ::-1], px)
    p = np.array([q.BG_PALS.index(int(i)) for i in w >> 10 & 7])
    return rgb[p[:, None, None], px].reshape(-1, 8, 3)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--snes", action="store_true")
    ap.add_argument("--shots", type=Path)
    ap.add_argument("--stages", default=",".join(map(str, range(10))))
    a = ap.parse_args()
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
