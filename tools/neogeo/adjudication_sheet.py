#!/usr/bin/env python3
"""Gera a folha de adjudicação: para cada golpe do PORT (na ordem do vídeo),
lista TODOS os golpes candidatos do personagem no catálogo arcade, com os
comandos lado a lado, para decisão humana/assistida.

Uso: python3 tools/neogeo/adjudication_sheet.py --arcade-catalog tools/kof98_arcade_moves_v2.json
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/neogeo"))
from crosscheck_commands import port_command_to_numpad, arcade_dirs  # noqa: E402

PORT_ONLY = {
    "geese", "krauser", "mrbig", "eiji", "vega", "ryu", "ken", "chunli",
    "sakura", "kasumi", "duckking", "yuki", "kyonests", "kyoash", "mrkarate",
    "jason", "john", "lucia", "cj", "yamazaki", "mary", "billy",
}


def norm(t):
    return re.sub(r"[^a-z0-9]", "", str(t).lower())


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port-summary", default=str(ROOT / "work/videos/kof98_all_supers_max.summary.json"))
    ap.add_argument("--arcade-catalog", default=str(ROOT / "tools/kof98_arcade_moves_v2.json"))
    ap.add_argument("--out", default=str(ROOT / "work/neogeo/adjudication.json"))
    args = ap.parse_args()

    port = json.loads(Path(args.port_summary).read_text(encoding="utf-8"))
    arc = json.loads(Path(args.arcade_catalog).read_text(encoding="utf-8"))
    arc_by_norm = {norm(k): v for k, v in arc.get("characters", {}).items()}

    sheet = []
    for fid, fdata in port.get("fighters", {}).items():
        if fid in PORT_ONLY:
            continue
        ad = arc_by_norm.get(norm(fid))
        if ad is None:
            continue
        rows = []
        for pm in fdata.get("included", []):
            pdirs, pbtns = port_command_to_numpad(pm.get("command", ""))
            cands = []
            for m in ad.get("moves", []):
                ain = m.get("arcade_input") or ""
                adirs = arcade_dirs(ain)
                cands.append({
                    "arcade_name": m.get("arcade_name"),
                    "arcade_input": ain,
                    "arcade_dirs": adirs,
                    "port_sid": m.get("port_sid"),
                    "confidence": m.get("confidence"),
                    "notes": m.get("notes"),
                    "dirs_match": bool(adirs) and adirs == pdirs,
                })
            exact = [c for c in cands if c["dirs_match"]]
            rows.append({
                "port_sid": pm["sid"],
                "port_title": pm.get("title"),
                "port_command": pm.get("command"),
                "port_dirs": pdirs,
                "port_buttons": pbtns,
                "candidates_exact_dir_match": exact,
                "candidates_all": cands,
                "needs_review": not exact,
            })
        sheet.append({"fighter": fid, "name": fdata.get("name"),
                      "arcade_catalog_id": norm(fid), "rows": rows})

    out = {"metadata": {"port_summary": args.port_summary,
                         "arcade_catalog": args.arcade_catalog},
           "fighters": sheet}
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")

    total = sum(len(f["rows"]) for f in sheet)
    rev = sum(1 for f in sheet for r in f["rows"] if r["needs_review"])
    print(f"golpes do port (personagens arcade): {total}")
    print(f"com candidato de direção exata:        {total - rev}")
    print(f"precisam de adjudicação:              {rev}")
    print(f"-> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
