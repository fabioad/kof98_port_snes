#!/usr/bin/env python3
"""Barras pretas, HUD e retratos parados durante a luta (snes9x sem tela).

Luta com botoes aleatorios nos modos ARCADE e SNES e verifica, em cada quadro
exibido:

  * linhas 0..31 e 208..223 pretas, da entrada da luta em diante;
  * os retratos da barra de vida no lugar (no modo SNES eles piscavam: um
    LDA de 16 bits com A em 8 bits estragava o scroll de BG2);
  * a moldura das barras de vida comeca na linha 34 e a das barras de power
    termina na 205, a 2 px das barras pretas.

Uso: python3 tools/test_letterbox_hud_headless.py [--rom ROM] [--frames N]
     [--stage N] [--mode snes|arcade] [--shots DIR]
"""
import argparse
import random
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import numpy as np                                           # noqa: E402

from capture_pair_headless import save_frame                 # noqa: E402
from test_stages_n64_headless import CORE, Core, enter, pixels  # noqa: E402
from test_static_stages import pinned_rom, wait              # noqa: E402

GS, BUTTONS = 0x1020, [0, 1, 8, 9, 6, 7, 5, 4]
# retratos de 24x24, sem a borda, por onde o cenario aparece nos cantos
FACES = (slice(40, 62), slice(1, 23)), (slice(40, 62), slice(233, 255))


def run(rom, snes, frames, shots):
    kind = "snes" if snes else "arcade"
    c = Core(CORE, rom)
    try:
        enter(c, snes)
        wait(c, lambda: c.word(0x4008) == c.word(0x4048) == 0, "idle",
             limit=1800)
        c.step(30)
        rng, faces, bars, edges = random.Random(1), [], [], []
        c.capture_video = True
        for t in range(frames):
            if t % 12 == 0:
                c.buttons = [set(rng.sample(BUTTONS, 2)) for _ in range(2)]
            c.step()
            if c.word(GS) != 1:                              # K.O.
                break
            px = pixels(c.last_frame)
            if px[:32].any() or px[208:224].any():
                bars.append(t)
            faces.append(np.concatenate([px[f] for f in FACES], 1))
            # azul/vermelho da moldura da vida; branco da moldura do power
            edges.append((px[34, 2], px[34, 253], px[205, 40], px[205, 216]))
            if shots and t in (0, frames // 2):
                shots.mkdir(parents=True, exist_ok=True)
                save_frame(c.last_frame, shots / f"hud-{kind}-{t}.png")
        faces, edges = np.array(faces), np.array(edges)
        ref = np.median(faces, 0)
        moved = (faces != ref).any(-1).mean((1, 2))
        bad = np.flatnonzero(moved > .1)
        loose = np.flatnonzero((edges != np.median(edges, 0)).any((1, 2)))
        ok = not bars and not len(bad) and not len(loose) \
            and np.median(edges, 0).any(-1).all() and len(faces) > 300
        print(f"{kind}: {'PASS' if ok else 'FALHA'} | {len(faces)} quadros | "
              f"barras acesas {bars[:5]} | retratos fora do lugar "
              f"{len(bad)} {bad[:5].tolist()} (max {moved.max():.1%} dos "
              f"pixels) | molduras {len(loose)} {loose[:5].tolist()}",
              flush=True)
        return ok
    finally:
        c.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=ROOT / "kof98-snes.sfc")
    ap.add_argument("--frames", type=int, default=1500)
    ap.add_argument("--stage", type=int, default=1)
    ap.add_argument("--mode", choices=("snes", "arcade"))
    ap.add_argument("--shots", type=Path)
    a = ap.parse_args()
    ok = True
    with TemporaryDirectory(prefix="letterbox-") as td:
        rom = pinned_rom(a.rom, a.rom.with_suffix(".sym"),
                         a.rom.with_suffix(".msu"), Path(td), a.stage, "hud")
        for mode in ([a.mode] if a.mode else ("arcade", "snes")):
            ok &= run(rom, mode == "snes", a.frames, a.shots)
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()
