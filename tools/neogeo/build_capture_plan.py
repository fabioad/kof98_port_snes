#!/usr/bin/env python3
"""Gera o plano de captura arcade a partir de:
   - work/videos/kof98_all_supers_max.summary.json  (ordem e golpes do PORT)
   - tools/kof98_arcade_moves_v2.json                 (comandos ARCADE pesquisados)

Saídas:
   work/neogeo/capture_plan.json   plano por personagem, na ordem do port
   (stdout) resumo dos alvos

Regras:
   - Só entram personagens que existem no arcade (os port-only são descartados).
   - A ordem dos golpes de cada personagem segue a ordem do vídeo do port.
   - Cada alvo carrega o comando ARCADE (o que we'll actually press) e, quando
     existir, o comando do port (para conferência no card).
   - Golpes sem contraparte arcade são registrados com arcade_input nulo.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# Personagens que existem apenas no port SNES (não no arcade MVS original).
PORT_ONLY = {
    "geese", "krauser", "mrbig", "eiji", "vega", "ryu", "ken", "chunli",
    "sakura", "kasumi", "duckking", "yuki", "kyonests", "kyoash", "mrkarate",
    "jason", "john", "lucia", "cj", "yamazaki", "mary", "billy",
}

# Botões do arcade: A=punho leve B=chute leve C=punho forte D=chute forte
BUTTON_TOKENS = re.compile(r"\bABCD\b|[ABCD]\b", re.IGNORECASE)


def norm_key(text: str) -> str:
    """Normaliza um nome de personagem para comparação."""
    t = re.sub(r"[^a-z0-9]", "", str(text).lower())
    return t


def split_variants(input_text: str) -> list[str]:
    """'236236+A/C' -> ['236236+A', '236236+C']; '236236+A/B' idem.
    '236236+ABCD' -> as 4 combinações."""
    if not input_text:
        return []
    text = input_text.strip()
    m = re.match(r"^(.*?)\+([ABCD/]+)(.*)$", text)
    if not m:
        return [text]
    prefix, buttons, suffix = m.groups()
    if "/" in buttons:
        opts = [b for b in buttons.split("/") if b]
    elif buttons.upper() == "ABCD":
        opts = list("ABCD")
    else:
        opts = [buttons]
    out = []
    for b in opts:
        out.append(f"{prefix}+{b.upper()}{suffix}")
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port-summary", default=str(ROOT / "work/videos/kof98_all_supers_max.summary.json"))
    ap.add_argument("--arcade-catalog", default=str(ROOT / "tools/kof98_arcade_moves_v2.json"))
    ap.add_argument("--out", default=str(ROOT / "work/neogeo/capture_plan.json"))
    ap.add_argument("--only", default="", help="filtra por id de personagem (vírgula)")
    args = ap.parse_args()

    port = json.loads(Path(args.port_summary).read_text(encoding="utf-8"))
    arc = json.loads(Path(args.arcade_catalog).read_text(encoding="utf-8"))

    arc_chars = arc.get("characters", {})
    arc_by_norm = {norm_key(k): (k, v) for k, v in arc_chars.items()}

    only = {s.strip() for s in args.only.split(",") if s.strip()}

    plan = {
        "metadata": {
            "port_summary": args.port_summary,
            "arcade_catalog": args.arcade_catalog,
            "note": "ordem dos golpes = ordem do vídeo do port; command = arcade",
        },
        "fighters": [],
    }

    skipped_port_only = []
    unmatched = []
    no_arcade_input = []
    total_targets = 0

    for fid, fdata in port.get("fighters", {}).items():
        if fid in PORT_ONLY:
            skipped_port_only.append(fid)
            continue
        if only and fid not in only:
            continue
        key = norm_key(fid)
        hit = arc_by_norm.get(key)
        if hit is None:
            unmatched.append(fid)
            continue
        arc_id, arc_data = hit

        # índice das Arquivetes arcade por sid do port, quando a pesquisa mapeou
        by_sid = {}
        for m in arc_data.get("moves", []):
            sid = m.get("port_sid")
            if sid is not None:
                by_sid[int(sid)] = m

        arc_moves = arc_data.get("moves", [])
        # fallback por similaridade de nome (quando o catálogo não traz port_sid)
        used_arc = set()

        def best_match(title: str):
            t = norm_key(title)
            best, best_score = None, 0.0
            for i, m in enumerate(arc_moves):
                if i in used_arc:
                    continue
                a = norm_key(m.get("arcade_name", ""))
                if not a or not t:
                    continue
                # similaridade por tokens em comum (Dice)
                ta, tb = set(t), set(a)
                inter = len(ta & tb)
                if not inter:
                    continue
                score = 2 * inter / (len(ta) + len(tb))
                if score > best_score:
                    best, best_score = (i, m), score
            return best if best_score >= 0.34 else None

        moves = []
        for pm in fdata.get("included", []):
            sid = pm.get("sid")
            am = by_sid.get(int(sid)) if sid is not None else None
            if am is None and arc_moves:
                hit = best_match(pm.get("title", ""))
                if hit:
                    idx, am = hit
                    used_arc.add(idx)
            arc_input = None
            notes = ""
            confidence = None
            if am is not None:
                arc_input = am.get("arcade_input")
                notes = am.get("notes", "")
                confidence = am.get("confidence")
            if not arc_input:
                no_arcade_input.append(f"{fid}/{sid}")
            variants = split_variants(arc_input) if arc_input else []
            moves.append({
                "port_sid": sid,
                "port_title": pm.get("title"),
                "port_command": pm.get("command"),
                "port_damage": pm.get("damage"),
                "arcade_name": (am or {}).get("arcade_name"),
                "arcade_input": arc_input,
                "arcade_variants": variants,
                "is_dm": (am or {}).get("is_dm"),
                "is_sdm": (am or {}).get("is_sdm"),
                "mode": (am or {}).get("mode"),
                "condition": (am or {}).get("condition", ""),
                "confidence": confidence,
                "notes": notes,
            })

        capturable = [m for m in moves if m["arcade_input"]]
        if not capturable:
            continue
        total_targets += len(capturable)
        plan["fighters"].append({
            "id": fid,
            "name": fdata.get("name") or fid,
            "arcade_catalog_id": arc_id,
            "moves": moves,
            "n_targets": len(capturable),
        })

    plan["metadata"]["skipped_port_only"] = skipped_port_only
    plan["metadata"]["unmatched_in_catalog"] = unmatched
    plan["metadata"]["moves_without_arcade_input"] = no_arcade_input
    plan["metadata"]["total_targets"] = total_targets

    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(plan, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"personagens no plano: {len(plan['fighters'])}")
    print(f"alvos capturáveis: {total_targets}")
    print(f"port-only descartados: {len(skipped_port_only)}")
    print(f"sem entrada no catálogo arcade: {len(unmatched)} {unmatched}")
    print(f"golpes sem comando arcade: {len(no_arcade_input)}")
    for f in plan["fighters"][:8]:
        print(f"  {f['id']:12s} {f['n_targets']} alvos")
    return 0


if __name__ == "__main__":
    sys.exit(main())
