#!/usr/bin/env python3
"""Folha de contato: v2 (atual) x IA+alocador, os 4 cenarios em 2x.

Uso:
    python3 tools/stage_ai_sheet.py OUT_PNG [--tag lock]
"""
import argparse
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
V2 = os.path.join(ROOT, "assets/stages/stages_v2")
AI = os.path.join(ROOT, "assets/stages/stages_png_snes/redesign_ssf2/ai/ready")
STAGES = [("jpn", "KOF98-JpnStreetStage", "Rua japonesa"),
          ("korea", "KOF98-KoreaStage", "Coreia"),
          ("bazar", "KOF98-Mid.EastStage", "Bazar"),
          ("yard", "KOF98-USAYardStage", "Patio ferroviario")]
W, H, Z = 512, 224, 2


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--tag", default="lock")
    ap.add_argument("--tags", default="",
                    help="ex.: jpn=lock_d,korea=c,bazar=lock")
    a = ap.parse_args()

    per = dict(kv.split("=", 1) for kv in a.tags.split(",") if "=" in kv)
    pad, top, lab = 8, 22, 26
    cw, ch = W * Z, H * Z
    sheet = Image.new("RGB", (cw * 2 + pad * 3, (ch + top + lab) * len(STAGES) + pad),
                      (12, 12, 16))
    d = ImageDraw.Draw(sheet)
    for i, (key, name, label) in enumerate(STAGES):
        y = pad + i * (ch + top + lab)
        d.text((pad, y), f"{label}  -  v2 atual", fill=(200, 190, 170))
        d.text((pad * 2 + cw, y), "IA redesenhada + alocador (45 cores do v2)",
               fill=(200, 240, 200))
        ref = Image.open(os.path.join(V2, name + ".png")).convert("RGB")
        tag = per.get(key, a.tag)
        new = Image.open(os.path.join(AI, f"{key}_{tag}", name + ".png")).convert("RGB")
        sheet.paste(ref.resize((cw, ch), Image.NEAREST), (pad, y + top))
        sheet.paste(new.resize((cw, ch), Image.NEAREST), (pad * 2 + cw, y + top))
    sheet.save(a.out)
    print(a.out, sheet.size)
    return 0


if __name__ == "__main__":
    sys.exit(main())
