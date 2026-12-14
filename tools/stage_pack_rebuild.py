#!/usr/bin/env python3
"""Reconstroi o pacote de um cenario (PNG + clips + pool) a partir de uma
prancha de IA, com **paletas desenhadas para essa prancha**.

O `stage_ai_adapt.py` mantem as 45 cores do v2 (para os clips continuarem
valendo), o que lava cores que a arte nova usa (asfalto cinza-azulado vira
oliva, por exemplo). Aqui as paletas sao desenhadas a partir da prancha E dos
pixels das poses do arcade, e os **clips sao requantizados** nas cores novas:
o movimento continua o do arcade, so as cores acompanham a arte.

Orcamento: 512 tiles estaticos, 160 de pool por cenario, 3 x 15 cores.

Uso:
    python3 tools/stage_pack_rebuild.py STAGE PRANCHA --tag pick [--sigma 0.05]
"""
import argparse
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(HERE, "stage_v2"),
                os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2")]
import stage_requant as sr      # noqa: E402
import style_metrics as sm     # noqa: E402
import anim as A               # noqa: E402
import mugen_bg as mb         # noqa: E402
import source as S             # noqa: E402
import quant as Q              # noqa: E402
from source import bilateral_lab  # noqa: E402
from stage_ai_adapt import fit    # noqa: E402

W, H = 512, 224
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
AI = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai")
FULL = {"jpn": "KOF98-JpnStreetStage", "korea": "KOF98-KoreaStage",
        "bazar": "KOF98-Mid.EastStage", "yard": "KOF98-USAYardStage"}
POOL = 160


def encode4bpp(pat):
    px = np.asarray(pat, np.uint8).reshape(8, 8) + 1
    out = bytearray()
    for lo, hi in ((0, 1), (2, 3)):
        for row in px:
            out.append(sum(((int(v) >> lo) & 1) << (7 - i) for i, v in enumerate(row)))
            out.append(sum(((int(v) >> hi) & 1) << (7 - i) for i, v in enumerate(row)))
    return bytes(out)


def clip_ticks(c):
    seen, t = {}, 0
    for state, dur in c["sequence_state_ticks"]:
        seen.setdefault(state, t)
        t += dur
    return [seen.get(i, 0) for i in range(len(c["state_tilemap_words"]))]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stage", choices=sorted(FULL))
    ap.add_argument("board")
    ap.add_argument("--tag", default="pick")
    ap.add_argument("--sigma", type=float, default=0.05)
    ap.add_argument("--pool", type=int, default=POOL)
    ap.add_argument("--median", type=int, default=0,
                    help="mediana NxN antes das paletas (mata dither de chao)")
    a = ap.parse_args()

    name = FULL[a.stage]
    st = mb.Stage(os.path.join(ROOT, "assets/stages", name))
    man = json.load(open(os.path.join(V2, "anim", name + ".json")))

    # ---------------------------------------------------- prancha -> OKLab --
    bimg = Image.open(a.board)
    if a.median:
        from PIL import ImageFilter
        bimg = bimg.filter(ImageFilter.MedianFilter(a.median))
    rgb = fit(bimg).astype(np.int64)
    lab = sr.srgb_to_oklab(rgb).astype(np.float32)
    if a.sigma:
        lab = bilateral_lab(lab, sigma_s=1.6, sigma_r=a.sigma, iters=1)

    # ------------------------------------- estados do arcade para os clips --
    clips = [c for c in man["clips"] if c["cells_ty_tx"]]
    arcade = {}
    for ci, c in enumerate(clips):
        ticks = clip_ticks(c)
        states = []
        for t in ticks:
            w = mb.render_world(st, t)
            a_rgb = np.round(S.arcade_rgb(S.crop_rows(name, w))).astype(np.int64)
            states.append(sr.srgb_to_oklab(a_rgb).astype(np.float32))
        arcade[ci] = states
    # estado 0 de cada clip tem de ser a propria arte: usa a prancha nele
    for ci, c in enumerate(clips):
        arcade[ci][0] = lab.copy()

    # ------------------------------------- paletas com os pixels das poses --
    lab_t = sr.tiles_of(lab)
    ex_px = []
    for ci, c in enumerate(clips):
        for s in range(1, len(arcade[ci])):
            for (ty, tx) in c["cells_ty_tx"]:
                ex_px.append(arcade[ci][s][ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
                             .reshape(-1, 3))
    extra = None
    if ex_px:
        ex = np.concatenate(ex_px).astype(np.float32)
        extra = (ex, np.full(len(ex), 0.6))
    pal_lab, pal_rgb, _ = Q.design_palettes(lab_t, Q.hud_weights(), extra=extra)

    # ------------------------------------------------- clips no orcamento --
    results = []
    for ci, c in enumerate(clips):
        budget = max(8, min(c.get("pool_tiles", 40), a.pool))
        res = A.group_tiles(arcade[ci], [tuple(x) for x in c["cells_ty_tx"]],
                            pal_lab, budget)
        results.append(res)
    used = sum(len(r["patterns"]) for r in results)
    # sobra vai para os clips que ainda tem demanda
    if used < a.pool:
        for ci, c in enumerate(clips):
            room = a.pool - used
            if room <= 0:
                break
            want = min(len(c["cells_ty_tx"]) * len(results[ci]["patterns"]),
                       len(results[ci]["patterns"]) + room)
            if want > len(results[ci]["patterns"]):
                r = A.group_tiles(arcade[ci], [tuple(x) for x in c["cells_ty_tx"]],
                                  pal_lab, want)
                if len(r["patterns"]) > len(results[ci]["patterns"]):
                    used += len(r["patterns"]) - len(results[ci]["patterns"])
                    results[ci] = r
    pool_used = sum(len(r["patterns"]) for r in results)

    # ---------------------------------------- estatica com a pose 0 exata --
    forced = {}
    for ci, res in enumerate(results):
        for c in res["keep"]:
            t, f, p = res["entries"][(0, c)]
            pat = res["patterns"][t].astype(np.int64)[sr.PERM[f]].reshape(8, 8)
            forced[c] = p * 15 + pat
    keys = {A.canon_key((t.reshape(-1) % 15)) for t in forced.values()}
    keep = max(64, 512 - len(keys))
    idx = None
    for _ in range(6):
        med, arg, _ = sr.reduce_tiles(lab_t, pal_lab, k=keep,
                                      weights=Q.position_weights(lab))
        cand = np.array(sr.compose(med, arg, pal_rgb))
        for (ty, tx), tile in forced.items():
            cand[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = tile
        n = sr.count_tiles(Image.fromarray(cand.astype(np.uint8), "P"))
        if n <= 512:
            idx = cand
            break
        keep -= n - 512 + 2
    if idx is None:
        print("FAIL: orcamento estatico")
        return 1

    outdir = os.path.join(AI, "ready", f"{a.stage}_{a.tag}")
    os.makedirs(os.path.join(outdir, "anim"), exist_ok=True)
    png = Image.fromarray(idx.astype(np.uint8), "P")
    png.putpalette([int(v) for v in pal_rgb.reshape(-1)] + [0] * (768 - 135))
    png.save(os.path.join(outdir, name + ".png"), optimize=True)

    # ------------------------------------------------- pool + manifesto ----
    pool, base = bytearray(), 0
    out_clips = []
    for ci, (c, res) in enumerate(zip(clips, results)):
        for pat in res["patterns"]:
            pool += encode4bpp(pat)
        cells = sorted(res["keep"])
        states = []
        for s in range(len(c["state_tilemap_words"])):
            ws = []
            for cell in cells:
                t, f, p = res["entries"][(s, cell)]
                ws.append(int(base + t) | ((2 + p) << 10) |
                          [0, 0x4000, 0x8000, 0xC000][f])
            states.append(ws)
        nc = dict(c)
        nc["cells_ty_tx"] = [[int(y), int(x)] for y, x in cells]
        nc["state_tilemap_words"] = states
        nc["pool_tiles"] = len(res["patterns"])
        nc["pool_tile_base"] = base
        out_clips.append(nc)
        base += len(res["patterns"])
    out_man = dict(man)
    out_man["clips"] = out_clips
    out_man["pool_tiles"] = base
    out_man["palette_note"] = ("paletas e clips requantizados para a prancha "
                               f"{os.path.basename(a.board)}")
    with open(os.path.join(outdir, "anim", name + ".json"), "w") as f:
        json.dump(out_man, f, indent=1, ensure_ascii=False)
    with open(os.path.join(outdir, "anim", name + ".pool.chr"), "wb") as f:
        f.write(bytes(pool))

    m = sm.metrics(os.path.join(outdir, name + ".png"))
    t = sr.count_tiles(png)
    print(f"{name}: {t}/512 tiles | pool {base}/{a.pool} | {len(out_clips)} clips"
          f" | {m['colors_per_tile']:.2f} c/tile | HF {m['hf']:.2f}"
          f" | HF chao {m['hf_floor']:.2f}")
    png.convert("RGB").resize((1024, 448), Image.Resampling.NEAREST).save(
        os.path.join(outdir, "preview.png"))
    r = subprocess.run([sys.executable, "-I",
                        os.path.join(HERE, "stage_v2/verify_v2.py"), outdir],
                       capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip())
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
