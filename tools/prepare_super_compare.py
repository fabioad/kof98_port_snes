#!/usr/bin/env python3
"""Monte pacotes de comparação arcade × port por lutador (supers/MAX).

Para cada lutador do vídeo do arcade (YouTube, 640×360@30), recorta o trecho
dele, gera folhas de quadros e junta os clipes do port (work/super_takes) com
as métricas do relatório de captura (hits, dano, duração, deslocamento).

Saída: work/super_compare/<id>/
  arcade.mp4             trecho do vídeo do arcade
  arcade_sheet_NN.png    quadros a 6 fps (área de jogo), com timestamp
  port_<sid>_sheet.png   quadros do clipe do port a 10 fps (após a entrada)
  info.json              métricas do port + janela do arcade
"""
import argparse
import json
from pathlib import Path
import subprocess

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ARCADE = ROOT / "work/videos/kof98_arcade_all_supers_max.mp4"
TAKES = ROOT / "work/super_takes"
OUT = ROOT / "work/super_compare"
CATALOG = ROOT / "work/supers_catalog.json"

# Início de cada lutador no vídeo do arcade (s), lido do retrato/nome do P1.
SEGMENTS = [
    ("terry", 0.0), ("andy", 9.0), ("joe", 21.5), ("yashiro", 30.0), ("shermie", 59.0),
    ("chris", 77.0), ("heavyd", 94.0), ("lucky", 105.0), ("brian", 112.0), ("ryo", 124.0),
    ("robert", 138.5), ("yuri", 153.5), ("leona", 169.0), ("ralf", 186.5), ("clark", 204.0),
    ("kyo", 221.0), ("benimaru", 233.0), ("daimon", 238.5), ("athena", 256.5),
    ("kensou", 266.5), ("chin", 282.0), ("heidern", 290.5), ("takuma", 302.0),
    ("saisyu", 315.0), ("yamazaki", 324.5), ("mary", 365.5), ("billy", 386.0),
    ("chizuru", 398.5), ("mai", 408.0), ("king", 422.5), ("kim", 434.0), ("chang", 444.5),
    ("choi", 454.5), ("iori", 465.5), ("mature", 483.5), ("vice", 492.0), ("shingo", 505.0),
    ("rugal", 515.0), ("omegarugal", 526.0),
]
END = 544.07


def run(cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


def sheet(frames, labels, cols, path, scale=1.0):
    w, h = frames[0].size
    w, h = int(w * scale), int(h * scale)
    rows = (len(frames) + cols - 1) // cols
    img = Image.new("RGB", (cols * w, rows * (h + 14)), "black")
    d = ImageDraw.Draw(img)
    for i, (f, lab) in enumerate(zip(frames, labels)):
        x, y = (i % cols) * w, (i // cols) * (h + 14)
        img.paste(f.resize((w, h), Image.NEAREST), (x, y + 14))
        d.text((x + 3, y + 1), lab, fill="yellow")
    img.save(path)


def extract(video, start, dur, fps, crop, tmp):
    tmp.mkdir(parents=True, exist_ok=True)
    for p in tmp.glob("*.png"):
        p.unlink()
    vf = f"fps={fps}" + (f",crop={crop}" if crop else "")
    run(["ffmpeg", "-nostdin", "-y", "-ss", f"{start:.3f}", "-t", f"{dur:.3f}", "-i", str(video),
         "-vf", vf, str(tmp / "%05d.png")])
    return [Image.open(p).convert("RGB") for p in sorted(tmp.glob("*.png"))]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--chars", nargs="*")
    ap.add_argument("--report", type=Path, default=TAKES / "capture_report.json")
    ap.add_argument("--takes", type=Path, default=TAKES)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--no-arcade", action="store_true", help="só refaça o lado do port")
    args = ap.parse_args()
    report = json.loads(args.report.read_text())
    catalog = json.loads(CATALOG.read_text())
    for i, (fid, start) in enumerate(SEGMENTS):
        if args.chars and fid not in args.chars:
            continue
        end = SEGMENTS[i + 1][1] if i + 1 < len(SEGMENTS) else END
        out = args.out / fid
        out.mkdir(parents=True, exist_ok=True)
        tmp = out / ".frames"
        if not args.no_arcade:
            # 1 s de folga em cada lado: o corte foi lido a 2 fps.
            a, b = max(0.0, start - 1.0), min(END, end + 1.0)
            run(["ffmpeg", "-nostdin", "-y", "-ss", f"{a:.3f}", "-t", f"{b - a:.3f}", "-i", str(ARCADE),
                 "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-c:a", "aac", str(out / "arcade.mp4")])
            frames = extract(ARCADE, a, b - a, 6, "480:360:80:0", tmp)
            for k in range(0, len(frames), 48):
                chunk = frames[k:k + 48]
                labels = [f"{a + (k + j) / 6:.2f}s" for j in range(len(chunk))]
                sheet(chunk, labels, 8, out / f"arcade_sheet_{k // 48:02d}.png", scale=0.5)
        rows = {r["sid"]: r for r in report.get(fid, {}).get("results", [])}
        info = {"fighter": fid, "arcade_window_s": [start, end], "port": []}
        for ent in catalog.get(fid, {}).get("entries", []):
            r = rows.get(ent["sid"], {})
            impacts = r.get("impacts") or []
            if isinstance(impacts, str):
                impacts = []
            entry = {
                "sid": ent["sid"], "cat": ent["cat"], "state": ent.get("state"),
                "display": ent.get("display"), "label": ent.get("label"),
                "command": r.get("command") or ent.get("command"),
                "accepted": r.get("accepted", False), "file": r.get("file"),
                "damage_hp200": r.get("damage"), "hits": len(impacts),
                "hit_ticks": [h["tick"] - (r.get("entry_tick") or 0) for h in impacts],
                "hit_states": [h["state"] for h in impacts],
                "entry_tick": r.get("entry_tick"), "recovery_tick": r.get("recovery"),
                "path": r.get("path"), "victim_path": r.get("victim_path"),
                "x_range": r.get("x_range"), "y_peak": r.get("y_peak"),
            }
            info["port"].append(entry)
            clip = args.takes / (r.get("file") or "")
            if r.get("accepted") and clip.is_file():
                t0 = max(0.0, ((r.get("entry_tick") or 0) - 6) / 60.0988)
                frames = extract(clip, t0, 30, 10, None, tmp)
                if frames:
                    labels = [f"+{j / 10:.1f}s" for j in range(len(frames))]
                    sheet(frames[:60], labels[:60], 10, out / f"port_{ent['sid']}_sheet.png")
        for p in tmp.glob("*.png"):
            p.unlink()
        (out / "info.json").write_text(json.dumps(info, indent=2, ensure_ascii=False) + "\n")
        print(fid, len(info["port"]), "golpes do port", flush=True)


if __name__ == "__main__":
    main()
