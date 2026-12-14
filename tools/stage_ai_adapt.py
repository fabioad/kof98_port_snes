#!/usr/bin/env python3
"""Adapta uma prancha de IA ao pacote v2 de um cenario (PNG + clips).

Diferente de `build_stage_ai.py` (que inventa paletas novas), este script:

  1. quantiza a prancha nas **45 cores que o cenario ja usa** (lidas do PNG
     do stages_v2), entao os clips existentes continuam com as cores certas;
  2. reserva tiles para a **pose 0 de cada clip** e recompoe essa pose sobre a
     arte nova, para nao haver salto na primeira troca (o `verify_v2` exige
     igualdade pixel a pixel);
  3. grava o pacote e roda o `verify_v2.py` de verdade.

Uso:
    python3 tools/stage_ai_adapt.py STAGE AI_PNG [--sigma 0.10] [--shift 0]
"""
import argparse
import json
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2"))
sys.path.insert(0, os.path.join(HERE, "stage_v2"))
import stage_requant as sr          # noqa: E402
import style_metrics as sm         # noqa: E402
from source import bilateral_lab   # noqa: E402

W, H, NPAL, NCOL = 512, 224, 3, 15
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
AI = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai")
FULL = {"jpn": "KOF98-JpnStreetStage", "korea": "KOF98-KoreaStage",
        "bazar": "KOF98-Mid.EastStage", "yard": "KOF98-USAYardStage"}


def fit(img, shift=0):
    im = img.convert("RGB")
    while im.width > W * 2 and im.height > H * 2:
        im = im.resize((im.width // 2, im.height // 2), Image.BOX)
    if im.size != (W, H):
        im = im.resize((W, H), Image.LANCZOS)
    a = np.asarray(im).astype(np.int64)
    if shift:
        a = np.roll(a, shift, axis=0)
        a[:shift] = a[shift]
    return a


def stage_palettes(name):
    """(45,3) RGB e (3,15,3) OKLab do PNG ativo do cenario."""
    img = Image.open(os.path.join(V2, name + ".png"))
    pal = np.array(img.getpalette()[:NPAL * NCOL * 3], np.int64).reshape(NPAL, NCOL, 3)
    return pal, sr.srgb_to_oklab(pal)


def decode_tile(chr_bytes, n):
    t = chr_bytes[n * 32:(n + 1) * 32]
    px = np.zeros((8, 8), np.uint8)
    for r in range(8):
        b0, b1, b2, b3 = t[r * 2], t[r * 2 + 1], t[16 + r * 2], t[16 + r * 2 + 1]
        for x in range(8):
            s = 7 - x
            px[r, x] = ((b0 >> s) & 1) | (((b1 >> s) & 1) << 1) | \
                (((b2 >> s) & 1) << 2) | (((b3 >> s) & 1) << 3)
    return px


def pose0_tiles(name):
    """[(ty,tx,pal,pattern)] da pose 0 de todos os clips do cenario."""
    jpath = os.path.join(V2, "anim", name + ".json")
    ppath = os.path.join(V2, "anim", name + ".pool.chr")
    if not (os.path.exists(jpath) and os.path.exists(ppath)):
        return []
    spec = json.load(open(jpath))
    pool = open(ppath, "rb").read()
    out = []
    for c in spec.get("clips", []):
        for (ty, tx), w in zip(c["cells_ty_tx"], c["state_tilemap_words"][0]):
            px = decode_tile(pool, w & 0x3FF)
            if (w >> 14) & 1:                 # H-flip do word do tilemap
                px = px[:, ::-1]
            if (w >> 15) & 1:                 # V-flip
                px = px[::-1]
            p = ((w >> 10) & 7) - 2
            out.append((int(ty), int(tx), p, px))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stage", choices=sorted(FULL))
    ap.add_argument("ai_png")
    ap.add_argument("--sigma", type=float, default=0.10)
    ap.add_argument("--iters", type=int, default=2)
    ap.add_argument("--shift", type=int, default=0)
    ap.add_argument("--lock", action="store_true",
                    help="trava cada pixel numa das 45 cores antes do alocador")
    ap.add_argument("--clean", type=int, default=2,
                    help="passes do filtro de moda no mapa travado")
    ap.add_argument("--median", type=int, default=0,
                    help="mediana NxN antes do bilateral (mata dithering da IA)")
    ap.add_argument("--tag", default="a")
    a = ap.parse_args()

    name = FULL[a.stage]
    pal_rgb, pal_lab = stage_palettes(name)
    poses = pose0_tiles(name)

    aiim = Image.open(a.ai_png)
    if a.median:
        from PIL import ImageFilter
        aiim = aiim.filter(ImageFilter.MedianFilter(a.median))
    rgb = fit(aiim, a.shift)
    lab = sr.srgb_to_oklab(rgb)
    lab = bilateral_lab(lab, sigma_s=1.6, sigma_r=a.sigma, iters=a.iters)
    if a.lock:
        flat = pal_lab.reshape(-1, 3)
        d = ((lab.reshape(-1, 1, 3) - flat[None]) ** 2).sum(-1)
        q = d.argmin(1).reshape(lab.shape[:2])
        err = float(np.sqrt(d.min(1).mean()))     # 0 = a IA usou a paleta exata
        print(f"   lock: erro medio {err:.4f} OKLab")
        # despeckle: a paleta tem varias cores quase iguais (ex. #3A3131 e
        # #423A3A); sem isto o asfalto chapado vira xadrez de 1 px.
        for _ in range(a.clean):
            one = np.zeros((45,) + q.shape, np.float32)
            one[q, np.arange(q.shape[0])[:, None], np.arange(q.shape[1])] = 1
            acc = np.zeros_like(one)
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    acc += np.roll(np.roll(one, dy, 1), dx, 2)
            q = acc.argmax(0)
        lab = flat[q].reshape(lab.shape)
    lab_t = sr.tiles_of(lab)

    # tiles que a pose 0 exige: reserva-las antes do k-medoids
    need = {(p, min(px[::f1, ::f2].tobytes() for f1 in (1, -1) for f2 in (1, -1)))
            for _, _, p, px in poses}
    k = 512 - len(need)
    med, arg, _ = sr.reduce_tiles(lab_t, pal_lab, k=k)
    img = sr.compose(med, arg, pal_rgb)

    # recompoe a pose 0 por cima (equivale ao "pose 0 exata" do build_v2)
    idx = np.array(img)
    for ty, tx, p, px in poses:
        blk = idx[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8]
        blk[px > 0] = p * NCOL + (px[px > 0] - 1)
    out = Image.fromarray(idx, "P")
    out.putpalette([int(v) for v in pal_rgb.reshape(-1)] + [0] * (768 - NPAL * NCOL * 3))

    outdir = os.path.join(AI, "ready", a.stage + "_" + a.tag)
    os.makedirs(os.path.join(outdir, "anim"), exist_ok=True)
    png = os.path.join(outdir, name + ".png")
    out.save(png, optimize=True)
    for ext in (".json", ".pool.chr"):
        s = os.path.join(V2, "anim", name + ext)
        if os.path.exists(s):
            shutil.copy(s, os.path.join(outdir, "anim", name + ext))

    m = sm.metrics(png)
    ref = sm.metrics(os.path.join(V2, name + ".png"))
    print(f"{a.stage}/{a.tag}: {sr.count_tiles(out)} tiles | {m['colors']} cores | "
          f"{m['colors_per_tile']:.2f} c/tile | HF {m['hf']:.2f} | "
          f"HF chao {m['hf_floor']:.2f} | bordas {m['floor_edges_pct']:.1f}%")
    print(f"   v2: {ref['tiles']} tiles | {ref['colors']} cores | "
          f"{ref['colors_per_tile']:.2f} c/tile | HF {ref['hf']:.2f} | "
          f"HF chao {ref['hf_floor']:.2f} | bordas {ref['floor_edges_pct']:.1f}%")

    # contato v2 x novo
    refimg = Image.open(os.path.join(V2, name + ".png")).convert("RGB")
    sheet = Image.new("RGB", (W * 4 + 12, H * 2 + 34), (14, 14, 18))
    d = ImageDraw.Draw(sheet)
    d.text((6, 6), "v2 (atual)", fill=(230, 220, 200))
    d.text((W * 2 + 18, 6), f"IA + alocador ({sr.count_tiles(out)} tiles)", fill=(230, 220, 200))
    sheet.paste(refimg.resize((W * 2, H * 2), Image.NEAREST), (0, 30))
    sheet.paste(out.convert("RGB").resize((W * 2, H * 2), Image.NEAREST), (W * 2 + 12, 30))
    sheet.save(os.path.join(outdir, "compare.png"))
    out.convert("RGB").resize((W * 2, H * 2), Image.NEAREST).save(
        os.path.join(outdir, "preview.png"))

    r = subprocess.run([sys.executable, "-I",
                        os.path.join(HERE, "stage_v2/verify_v2.py"), outdir],
                       capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip())
    return 0 if r.returncode == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
