#!/usr/bin/env python3
"""Cruza o comando do PORT (setas) com o comando do ARCADE (numpad) e
aponta divergências para revisão manual.

Racional: no port SNES o botão difere (X/Y/B/A), mas a MOTOR de direções
costuma ser a mesma do arcade. Portanto:
  - convertemos o comando do port para numpad;
  - comparamos a sequência de direções com a do arcade;
  - se as direções batem, provavelmente é o mesmo golpe (divergência só de botão);
  - se não batem, é caso para revisão (pode ser golpe diferente, ou re-map
    do port, ou erro de pesquisa).

Saídas:
  work/neogeo/command_conflicts.json  (divergências para auditar)
  stdout                             resumo
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# setas -> numpad (numeral)
ARROW_TO_NUM = {
    "↙": "1", "↓": "2", "↘": "3", "←": "4", "·": "5",
    "→": "6", "↖": "7", "↑": "8", "↗": "9",
}
# Botoes do port (SNES) -> equivalentes arcade
#   arcade: A=punho leve  B=chute leve  C=punho forte  D=chute forte
#   port:   Y=punho leve  B=chute leve  X=punho forte  A=chute forte
# Deduzido do proprio catalogo do port: os pares "fraco"/"forte" usam sempre
# Y (fraco) e X (forte), e B (fraco) / A (forte) para chutes.
PORT_BTN_TO_ARCADE = {
    "Y": "A", "B": "B", "X": "C", "A": "D",
    "y": "A", "b": "B", "x": "C", "a": "D",
}


def port_command_to_numpad(text: str) -> tuple[str, str]:
    """Retorna (direcoes_numpad, botoes_arcade)."""
    if not text:
        return "", ""
    dirs, btns = [], []
    i = 0
    while i < len(text):
        ch = text[i]
        if ch in ARROW_TO_NUM:
            dirs.append(ARROW_TO_NUM[ch])
        elif ch == "+":
            i += 1
            continue
        elif ch.isalnum():
            # consome um botão (possivelmente "A+C" ou "X+Y")
            j = i
            while j < len(text) and (text[j].isalnum() or text[j] == "+"):
                if text[j] == "+":
                    j += 1
                    continue
                if text[j].isalpha():
                    btns.append(PORT_BTN_TO_ARCADE.get(text[j], text[j].upper()))
                j += 1
            i = j
            continue
        i += 1
    return "".join(dirs), "".join(dict.fromkeys(btns))


def arcade_dirs(input_text: str) -> str:
    """Extrai só as direções (numéricas) de um comando arcade."""
    if not input_text:
        return ""
    text = input_text.split("[")[0].split("(")[0]
    m = re.match(r"^([0-9]+)", text.strip())
    return m.group(1) if m else ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port-summary", default=str(ROOT / "work/videos/kof98_all_supers_max.summary.json"))
    ap.add_argument("--arcade-catalog", default=str(ROOT / "tools/kof98_arcade_moves_v2.json"))
    ap.add_argument("--out", default=str(ROOT / "work/neogeo/command_conflicts.json"))
    ap.add_argument("--strict", action="store_true",
                    help="sai com codigo 1 se houver divergencias de direcao")
    args = ap.parse_args()

    port = json.loads(Path(args.port_summary).read_text(encoding="utf-8"))
    arc = json.loads(Path(args.arcade_catalog).read_text(encoding="utf-8"))

    def norm(t):
        return re.sub(r"[^a-z0-9]", "", str(t).lower())

    arc_by_norm = {norm(k): v for k, v in arc.get("characters", {}).items()}

    conflicts, matched, only_port, no_input = [], [], [], []
    for fid, fdata in port.get("fighters", {}).items():
        if fid in {"geese", "krauser", "mrbig", "eiji", "vega", "ryu", "ken",
                   "chunli", "sakura", "kasumi", "duckking", "yuki", "kyonests",
                   "kyoash", "mrkarate", "jason", "john", "lucia", "cj",
                   "yamazaki", "mary", "billy"}:
            continue
        ad = arc_by_norm.get(norm(fid))
        if ad is None:
            continue
        by_sid = {int(m["port_sid"]): m for m in ad.get("moves", [])
                  if m.get("port_sid") is not None}
        for pm in fdata.get("included", []):
            sid = int(pm["sid"])
            am = by_sid.get(sid)
            pdirs, pbtns = port_command_to_numpad(pm.get("command", ""))
            if am is None:
                only_port.append({"fighter": fid, "sid": sid,
                                  "title": pm.get("title"),
                                  "port_command": pm.get("command")})
                continue
            ain = am.get("arcade_input")
            if not ain:
                no_input.append({"fighter": fid, "sid": sid,
                                 "title": pm.get("title"),
                                 "arcade_name": am.get("arcade_name")})
                continue
            adirs = arcade_dirs(ain)
            rec = {
                "fighter": fid, "sid": sid,
                "port_title": pm.get("title"), "port_command": pm.get("command"),
                "port_dirs_numpad": pdirs, "port_buttons_arcade": pbtns,
                "arcade_name": am.get("arcade_name"), "arcade_input": ain,
                "arcade_dirs": adirs,
                "confidence": am.get("confidence"),
            }
            if adirs and pdirs and adirs != pdirs:
                rec["kind"] = "direcoes-divergem"
                conflicts.append(rec)
            else:
                rec["kind"] = "direcoes-iguais"
                matched.append(rec)

    out = {
        "metadata": {
            "port_summary": args.port_summary,
            "arcade_catalog": args.arcade_catalog,
            "note": ("movimentos de direcao iguais confirmam que o golpe do port "
                     "corresponde ao arcade (so o botao muda); divergencias "
                     "exigem revisao"),
        },
        "matched": matched,
        "conflicts": conflicts,
        "port_only": only_port,
        "arcade_no_input": no_input,
    }
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"direcoes iguais:     {len(matched)}")
    print(f"direcoes divergem:   {len(conflicts)}")
    print(f"golpe so no port:    {len(only_port)}")
    print(f"sem comando arcade:  {len(no_input)}")
    if conflicts:
        print("\n-- divergencias (revisar) --")
        for c in conflicts[:25]:
            print(f"  {c['fighter']:10s} sid{c['sid']:<4d} port[{c['port_dirs_numpad']}] "
                  f"arcade[{c['arcade_dirs']}]  {c['port_title']} -> {c['arcade_name']} "
                  f"({c['confidence']})")
    if args.strict and conflicts:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
