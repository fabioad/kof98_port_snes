#!/usr/bin/env python3
"""Mede a gramática visual dos cenários e monta a prancha SSF2 x port.

Uso:
    python3 assets/stages/stages_png_snes/redesign_ssf2/style_metrics.py

Referências do SSF2: PNGs em /tmp/ssf2 (baixados de vgmaps.de).
Saídas: metricas.csv e ssf2_vs_port.png nesta pasta.
"""
import csv
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
STAGES = os.path.dirname(HERE)          # stages_png_snes
REF = "/tmp/ssf2"
PAIRS = [
    ("japan-ryu.png", "KOF98-JpnStreetStage.png", "Japao (Ryu)", "Rua japonesa"),
    ("spain-vega.png", "KOF98-SpainStage.png", "Espanha (Vega)", "Espanha"),
    ("china-chun-li.png", "KOF98-ChinaStage.png", "China (Chun-Li)", "China"),
]
FLOOR = 36


def luma(a):
    return 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]


def high_freq(a):
    blurred = Image.fromarray(a.astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
    return float(np.mean(np.abs(luma(a) - luma(np.array(blurred).astype(np.float64)))))


def metrics(path):
    a = np.array(Image.open(path).convert("RGB"))
    h, w, _ = a.shape
    colors = len(np.unique(a.reshape(-1, 3), axis=0))
    th, tw = h // 8, w // 8
    tiles = (a[: th * 8, : tw * 8]
             .reshape(th, 8, tw, 8, 3)
             .transpose(0, 2, 1, 3, 4)
             .reshape(-1, 64, 3))
    unique = len({t.tobytes() for t in tiles})
    colors_per_tile = float(np.mean([len(np.unique(t.reshape(-1, 3), axis=0)) for t in tiles]))
    floor = a[h - FLOOR:].astype(np.int32)
    edges = float((np.any(floor[:, 1:] != floor[:, :-1], axis=2).mean()
                   + np.any(floor[1:, :] != floor[:-1, :], axis=2).mean()) / 2)
    return dict(
        w=w, h=h, colors=colors, tiles=unique,
        tiles_per_1000px=round(1000 * unique / (w * h), 2),
        colors_per_tile=round(colors_per_tile, 2),
        hf=round(high_freq(a), 2),
        hf_floor=round(high_freq(a[h - FLOOR:]), 2),
        floor_edges_pct=round(edges * 100, 1),
        floor_colors=len(np.unique(floor.reshape(-1, 3), axis=0)),
    )


def write_csv():
    rows = []
    for f in sorted(os.listdir(REF)):
        if f.endswith(".png"):
            rows.append(("SSF2", f, metrics(os.path.join(REF, f))))
    for f in sorted(os.listdir(STAGES)):
        if f.startswith("KOF98-") and f.endswith(".png"):
            rows.append(("PORT_atual", f, metrics(os.path.join(STAGES, f))))
    ready = os.path.join(STAGES, "redesign", "ready")
    if os.path.isdir(ready):
        for f in sorted(os.listdir(ready)):
            if f.endswith(".png"):
                rows.append(("PORT_ready15c", f, metrics(os.path.join(ready, f))))
    out = os.path.join(HERE, "metricas.csv")
    with open(out, "w", newline="") as fh:
        wr = csv.writer(fh)
        wr.writerow(["grupo", "arquivo", "largura", "altura", "cores", "tiles_unicos",
                     "tiles_por_1000px", "cores_por_tile", "hf", "hf_chao",
                     "bordas_chao_pct", "cores_chao"])
        for group, name, m in rows:
            wr.writerow([group, name, m["w"], m["h"], m["colors"], m["tiles"],
                         m["tiles_per_1000px"], m["colors_per_tile"], m["hf"],
                         m["hf_floor"], m["floor_edges_pct"], m["floor_colors"]])
    return out


def write_sheet():
    z = 2
    cw, ch = 512 * z, 224 * z
    pad, label, gap = 12, 26, 14
    width = pad + cw + gap + cw + pad
    height = pad + len(PAIRS) * (label + ch + gap)
    sheet = Image.new("RGB", (width, height), (18, 18, 22))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 18)
    except OSError:
        font = ImageFont.load_default()
    y = pad
    for ref, port, ref_name, port_name in PAIRS:
        a = Image.open(os.path.join(REF, ref)).convert("RGB")
        b = Image.open(os.path.join(STAGES, port)).convert("RGB")
        a = a.resize((a.width * z, a.height * z), Image.NEAREST)
        b = b.resize((cw, ch), Image.NEAREST)
        draw.text((pad, y), f"SSF2 SNES - {ref_name}", font=font, fill=(240, 230, 210))
        draw.text((pad + cw + gap, y), f"Port KOF98 - {port_name} (atual)", font=font, fill=(240, 230, 210))
        y += label
        sheet.paste(a, (pad + (cw - a.width) // 2, y))
        sheet.paste(b, (pad + cw + gap, y))
        y += ch + gap
    out = os.path.join(HERE, "ssf2_vs_port.png")
    sheet.save(out)
    return out


if __name__ == "__main__":
    print(write_csv())
    print(write_sheet())
