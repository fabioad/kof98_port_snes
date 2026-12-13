#!/usr/bin/env python3
"""Render MP3 previews of the 20 port modules.

Each module's SPC (game_spc/<name>.spc) is played by libgme -- the same
emulated S-DSP the game uses -- and written as an MP3, so the mix can be
judged without booting the ROM.

usage: make_previews.py [seconds]
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "music/ffg_hq/tools"))
sys.path.insert(0, str(ROOT / "music/ffg_energy"))

import build_hq                                                  # noqa: E402

SPC = HERE / "game_spc"
OUT = ROOT / "build/kof98_dx_previews"

ORDER = [
    ("01_ESAKA", "stg0"), ("02_DORA", "stg1"), ("03_ARASHI", "stg2"),
    ("04_SOULTOWN", "stg3"), ("05_RUMBLING", "stg4"), ("06_THERD", "stg5"),
    ("07_FAIRY", "stg6"), ("08_SLUM5", "stg7"), ("09_ARTOFFIGHT", "stg8"),
    ("10_KURIKINTON", "stg9"), ("11_CIPHER", "menu_cipher"),
    ("12_CIPHERB", "menu_cipher_beta"), ("13_CRYSTAL", "menu_crystal"),
    ("14_KOF", "menu_kof"), ("15_LASTDANCE", "menu_lastdance"),
    ("16_SUNSET", "menu_sunset"), ("17_WINNER", "menu_winner"),
    ("18_CHUNLI_CEMITERY", "cj_cemiterio"), ("19_CHUNLI_ROUPA", "cj_roupa"),
    ("20_JASON_LUCIA", "jl_gta6op"),
]


def main(seconds: float = 25.0) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for label, name in ORDER:
        spc = SPC / f"{name}.spc"
        if not spc.exists():
            raise SystemExit(f"missing {spc}")
        x = build_hq.render(spc, int(seconds)).astype(float)
        peak = float(np.abs(x).max())
        if peak == 0:
            raise SystemExit(f"{name}: silent render")
        # keep the module's own level: the port's mixes are loudness-matched,
        # so the previews show the real balance (build_hq.mp3 pads 3 dB)
        build_hq.mp3(x, OUT / f"{label}.mp3")
        rms = 20 * np.log10(np.sqrt(np.mean((x / 32768.0) ** 2)) + 1e-9)
        print(f"{label:20s} {seconds:4.0f}s  rms {rms:6.1f} dBFS  "
              f"peak {20*np.log10(peak/32768.0):6.1f} dBFS", flush=True)
    print("->", OUT)


if __name__ == "__main__":
    main(float(sys.argv[1]) if len(sys.argv) > 1 else 25.0)
