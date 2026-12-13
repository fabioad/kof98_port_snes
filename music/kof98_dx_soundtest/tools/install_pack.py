#!/usr/bin/env python3
"""Install the generated modules as an approved pack (assets/audio/dx).

tools/approved_music.py installs music from a pack directory and refuses any
payload or MIDI whose hash does not match the manifest, so the pack is the
reviewed source of truth for the game build.  This script takes the modules
produced by tools/build_game_pack.py and writes:

  assets/audio/dx/<name>.it       the 17 modules
  assets/audio/dx/manifest.json   target, MIDI, payload/pattern hashes, ARAM
  assets/audio/dx/README.md       what the pack is and how to rebuild it

The manifest layout is identical to assets/audio/ffg's, so switching the
port between the two packs is a one-line change in tools/approved_music.py.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import struct
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
IT = HERE / "game_it"
REPORT = HERE / "game_report.json"
SONGS = HERE / "tools" / "build_game_pack.py"

# module -> (MIDI source, install target); mirrors build_hq.SONGS + the
# Makefile's STG_ITS / MENU_ITS destinations.
TARGETS = {
    "stg0": ("music/EsakaVer3.mid", "build/gen_audio/it/stg0.it"),
    "stg1": ("music/kof98_dora.mid", "build/gen_audio/it/stg1.it"),
    "stg2": ("music/KOF98Arashi2.mid", "build/gen_audio/it/stg2.it"),
    "stg3": ("music/kof98_stown.mid", "build/gen_audio/it/stg3.it"),
    "stg4": ("music/Rumbling.mid", "build/gen_audio/it/stg4.it"),
    "stg5": ("music/rugalomega98.mid", "build/gen_audio/it/stg5.it"),
    "stg6": ("music/Fairy98.mid", "build/gen_audio/it/stg6.it"),
    "stg7": ("music/KOF98Slum.mid", "build/gen_audio/it/stg7.it"),
    "stg8": ("music/Ryu-ko_Final.mid", "build/gen_audio/it/stg8.it"),
    "stg9": ("music/Kurikinton_Gomame_Guitar_Ver_.mid",
             "build/gen_audio/it/stg9.it"),
    "menu_cipher": ("music/Cipher.mid", "assets/audio/menu/cipher.it"),
    "menu_cipher_beta": ("music/Cipher_Beta.mid",
                         "assets/audio/menu/cipher_beta.it"),
    "menu_kof": ("music/The_King_of_Fighters.mid",
                 "assets/audio/menu/kof.it"),
    "menu_lastdance": ("music/kof02_lastdancerugal.mid",
                       "assets/audio/menu/lastdance.it"),
    "menu_sunset": ("music/KOF94Sunset.mid", "assets/audio/menu/sunset.it"),
    "menu_winner": ("music/W.mid", "assets/audio/menu/winner.it"),
    "menu_crystal": ("assets/survival_ending/kof00_crystal.mid",
                     "assets/audio/menu/crystal.it"),
}
ORDER = list(TARGETS)


def digest(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def pattern_hash(data: bytes) -> str:
    orders, instruments, samples, patterns = struct.unpack_from("<4H", data, 32)
    table = 192 + orders + 4 * (instruments + samples)
    pointers = struct.unpack_from(f"<{patterns}I", data, table)
    payload = data[192:192 + orders]
    for ptr in pointers:
        payload += (data[ptr:ptr + 8 + struct.unpack_from("<H", data, ptr)[0]]
                    if ptr else b"EMPTY")
    return digest(payload)


README = """# Áudio aprovado: timbres do Dracula X

Fonte dos módulos de música do port, convertidos de novo a partir dos MIDIs
por `music/ffg_hq/tools/mid2it_ffg.py`, mas com o banco de instrumentos do
**Castlevania: Dracula X (USA)** em vez do banco Capcom (Final Fight Guy).

- banco: `music/kof98_dx_soundtest/dx_bank/` (ondas de 46-72 amostras
  extraídas dos SPC do jogo, percussão do próprio Dracula X);
- brilho: os ciclos melódicos passam por um shelf de 2 polos em 2,2 kHz,
  calibrado contra `music/esaka.mp3` (o agudo de 4-16 kHz cai de 16% para
  3,8%); a percussão e o loop de ruído não são filtrados;
- arranjo: idêntico ao pack FFG (8 canais, prioridade por família, estéreo
  por canal MIDI, envelopes com release curto);
- volume global de cada módulo normalizado para a mesma sonoridade do pack
  anterior (`music/ffg_energy/candidates/*.spc`), com pico limitado;
- teto do soundbank: o banco de música ocupa os bancos 51-55 e a metade baixa
  do 56 (abaixo de `RalfData`), 360.448 bytes no total. Com os três endings
  também no banco DX (gerados por `tools/build_cj_music.py` e
  `tools/build_jl_music.py`, fora deste pack), o soundbank fecha em
  356.158 bytes, 4.290 de folga, e nenhuma música precisa ser cortada
  (`stg8` segue em 280 s, como no pack FFG).

Gerado por:

```sh
python3 music/kof98_dx_soundtest/tools/build_game_pack.py
python3 music/kof98_dx_soundtest/tools/install_pack.py
```

`manifest.json` liga cada módulo ao destino, ao MIDI de origem e aos hashes
aprovados; `tools/approved_music.py` recusa payload ou MIDI alterado.
O pack anterior continua intacto em `assets/audio/ffg/`.
"""


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=ROOT / "assets/audio/dx")
    args = ap.parse_args()
    out = args.out
    out.mkdir(parents=True, exist_ok=True)

    report = json.loads(REPORT.read_text()) if REPORT.exists() else {}
    rows = []
    for name in ORDER:
        src = IT / f"{name}.it"
        if not src.exists():
            raise SystemExit(f"missing {src}; run tools/build_game_pack.py")
        dst = out / f"{name}.it"
        shutil.copyfile(src, dst)
        data = dst.read_bytes()
        midi, target = TARGETS[name]
        rows.append({
            "file": dst.name,
            "target": target,
            "midi": midi,
            "midiSha256": digest((ROOT / midi).read_bytes()),
            "sha256": digest(data),
            "patternSha256": pattern_hash(data),
            "aramBytes": report.get(name, {}).get("aramBytes"),
        })
        print(f"{name:18s} {len(data):6d} B  aram {rows[-1]['aramBytes']}  "
              f"-> {target}")

    manifest = {
        "profile": "Dracula X (Konami) timbres, full 8-voice arrangement",
        "modules": rows,
    }
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    (out / "README.md").write_text(README)
    print(f"{len(rows)} modules -> {out}")


if __name__ == "__main__":
    main()
