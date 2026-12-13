#!/usr/bin/env python3
"""Build sountrack_konami.sfc: the KOF '98 port's music, Dracula X timbres.

The songs are the ones the KOF '98 SNES port already uses -- the ten stage
themes plus the menu/ending tracks, taken from music/ and
assets/survival_ending/.  The instruments are NOT the Capcom/FFG bank: they
are the BRR timbres of Castlevania: Dracula X (USA), decoded from that ROM's
SPC dumps by tools/extract_samples.py and packed into dx_bank/ by
tools/build_bank.py.

Pipeline (the "MIDI -> IT -> SFC" method used by the FFG sound test):

  midi/*.mid  --(mid2it_ffg, Dracula X BRR bank)-->  soundtest/it/*.it
              --(smconv)-->  res/soundbank  --(pvsneslib)-->  sountrack_konami.sfc

The shared mid2it_ffg converter is used unchanged.  Nothing in music/ffg_hq,
assets/audio or the game build is touched: this tree keeps its own MIDI
copies, modules and ROM, and only the final ROM is copied to the repository
root as sountrack_konami.sfc.
"""
from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
MIDI = HERE / "midi"
IT = HERE / "soundtest" / "it"
ST = HERE / "soundtest"

sys.path.insert(0, str(ROOT / "music/ffg_hq/tools"))
import mid2it_ffg  # noqa: E402

# (display label, MIDI file in midi/, module name) -- the port's music set:
# ten stage themes (tools/build_stages.py:STAGE_SONGS) then the menu tracks
# from assets/audio/ffg/manifest.json.
SONGS = [
    ("01 ESAKA", "EsakaVer3.mid", "ESAKA"),
    ("02 SENRITSU NO DORA", "kof98_dora.mid", "DORA"),
    ("03 ARASHI NO SAX 2", "KOF98Arashi2.mid", "ARASHI"),
    ("04 SOUL TOWN", "kof98_stown.mid", "SOULTOWN"),
    ("05 RUMBLING ON CITY", "Rumbling.mid", "RUMBLING"),
    ("06 THE R.D.", "rugalomega98.mid", "THERD"),
    ("07 FAIRY", "Fairy98.mid", "FAIRY"),
    ("08 SLUM NO. 5", "KOF98Slum.mid", "SLUM5"),
    ("09 ART OF FIGHT", "Ryu-ko_Final.mid", "ARTOFFIGHT"),
    ("10 KURIKINTON", "Kurikinton_Gomame_Guitar_Ver_.mid", "KURIKINTON"),
    ("11 CIPHER INTRO", "Cipher.mid", "CIPHER"),
    ("12 CIPHERB TITLE", "Cipher_Beta.mid", "CIPHERB"),
    ("13 CRYSTAL SURVIVOR", "kof00_crystal.mid", "CRYSTAL"),
    ("14 KOF SELECT", "The_King_of_Fighters.mid", "KOF"),
    ("15 LASTDANCE END1", "kof02_lastdancerugal.mid", "LASTDANCE"),
    ("16 SUNSET END2", "KOF94Sunset.mid", "SUNSET"),
    ("17 WINNER FINAL", "W.mid", "WINNER"),
    # endings: the two Chun-Li (SF2) scenes and the Jason & Lucia song
    ("18 CHUN-LI CEMITERY", "sf2_chunli_ending_cemiterio_loop.mid", "CHUNLI1"),
    ("19 CHUN-LI ROUPA", "sf2_chunli_ending_roupa_loop.mid", "CHUNLI2"),
    ("20 JASON & LUCIA", "gta6op.mid", "JASONLUCIA"),
]

MIX = 88  # IT global volume: loud enough without clipping the 8 voices

# The modules the port installs (assets/audio/dx + the three endings).  With
# --pack port the jukebox plays exactly what the game plays, mixes included.
PORTPACK = {
    "ESAKA": "assets/audio/dx/stg0.it",
    "DORA": "assets/audio/dx/stg1.it",
    "ARASHI": "assets/audio/dx/stg2.it",
    "SOULTOWN": "assets/audio/dx/stg3.it",
    "RUMBLING": "assets/audio/dx/stg4.it",
    "THERD": "assets/audio/dx/stg5.it",
    "FAIRY": "assets/audio/dx/stg6.it",
    "SLUM5": "assets/audio/dx/stg7.it",
    "ARTOFFIGHT": "assets/audio/dx/stg8.it",
    "KURIKINTON": "assets/audio/dx/stg9.it",
    "CIPHER": "assets/audio/dx/menu_cipher.it",
    "CIPHERB": "assets/audio/dx/menu_cipher_beta.it",
    "CRYSTAL": "assets/audio/dx/menu_crystal.it",
    "KOF": "assets/audio/dx/menu_kof.it",
    "LASTDANCE": "assets/audio/dx/menu_lastdance.it",
    "SUNSET": "assets/audio/dx/menu_sunset.it",
    "WINNER": "assets/audio/dx/menu_winner.it",
    "CHUNLI1": "assets/audio/cj/cemiterio.it",
    "CHUNLI2": "assets/audio/cj/roupa.it",
    "JASONLUCIA": "assets/audio/jl/gta6op.it",
}

SDK_CANDIDATES = [
    Path("/run/media/fabio/Dados_BKP/Fabio/pvsneslib-sdk-4.6"),
    Path("/run/media/fabio/Dados/Fabio/pvsneslib-sdk-4.6"),
    Path.home() / "pvsneslib-sdk-4.6",
]


def find_sdk() -> Path:
    env = os.environ.get("PVSNESLIB_HOME")
    if env and (Path(env) / "devkitsnes/tools/smconv").exists():
        return Path(env)
    for p in SDK_CANDIDATES:
        if (p / "devkitsnes/tools/smconv").exists():
            return p
    raise SystemExit("pvsneslib SDK not found (set PVSNESLIB_HOME)")


def build_instrument_bank() -> None:
    """Regenerate dx_bank/ from the decoded SPC samples.

    The bank is derived data, so it is rebuilt on every run: it keeps the
    modules in step with samples/catalog.json.  samples/ itself comes from
    tools/extract_samples.py, which needs the SPC dumps.
    """
    if not (HERE / "samples" / "catalog.json").exists():
        raise SystemExit(
            "music/konami_soundtrack/samples/catalog.json is missing: run "
            "tools/extract_samples.py first (it reads spc/).")
    subprocess.run([sys.executable, str(HERE / "tools" / "build_bank.py")],
                   check=True, stdout=subprocess.DEVNULL)


def install_port_modules() -> None:
    """Copy the port's own modules into the jukebox (exact game preview)."""
    IT.mkdir(parents=True, exist_ok=True)
    for old in IT.glob("k*.it"):
        old.unlink()
    for i, (_, _, name) in enumerate(SONGS):
        src = ROOT / PORTPACK[name]
        if not src.exists():
            raise SystemExit(f"missing port module: {src}")
        shutil.copyfile(src, IT / f"k{i:02d}_{name}.it")


def convert_modules(sdk: Path, only: set[str] | None) -> None:
    IT.mkdir(parents=True, exist_ok=True)
    for i, (_, mid, name) in enumerate(SONGS):
        if only and name not in only:
            continue
        src = MIDI / mid
        if not src.exists():
            raise SystemExit(f"missing MIDI: {src}")
        out = IT / f"k{i:02d}_{name}.it"
        mid2it_ffg.convert(
            str(HERE / "dx_bank"),
            str(src),
            str(out),
            name,
            mix=MIX,
            merge_pan=True,
        )


def run_smconv(sdk: Path) -> list[int]:
    (ST / "res").mkdir(exist_ok=True)
    rel = [str(p.relative_to(ST)) for p in sorted(IT.glob("*.it"))]
    subprocess.run(
        [str(sdk / "devkitsnes/tools/smconv"), "-s", "-o", "res/soundbank",
         "-V", "-b", "5", *rel],
        cwd=ST, check=True, stdout=subprocess.DEVNULL,
    )
    asm = (ST / "res/soundbank.asm").read_text()
    banks = sorted({int(n) for n in re.findall(r"SOUNDBANK__(\d+)", asm)})
    if banks != list(range(len(banks))):
        raise SystemExit(f"soundbank banks are not contiguous: {banks}")
    return banks


def write_headers(banks: list[int]) -> None:
    h = ["/* generated by music/konami_soundtrack/tools/build_jukebox.py */",
         f"#define NSONGS {len(SONGS)}", ""]
    h += ["extern char %s;" % ", ".join(f"SOUNDBANK__{b}" for b in banks), ""]
    h.append("static const char *names[NSONGS] = {")
    h += [f'    "{label}",' for label, _, _ in SONGS]
    h += ["};", "", "static void registerBanks(void)", "{",
          "    /* banks must be registered last-to-first */"]
    h += [f"    spcSetBank(&SOUNDBANK__{b});" for b in reversed(banks)]
    h += ["}", ""]
    (ST / "songs.h").write_text("\n".join(h))

    rombanks = 5 + len(banks) + 1
    size = 16
    while size < rombanks:
        size *= 2
    romsize = {16: 0x09, 32: 0x0A, 64: 0x0B, 128: 0x0C}[size]
    (ST / "romsize.mk").write_text(
        f"ROMBANKS := {size}\nROMSIZE := {romsize:02X}\n")
    print(f"{len(SONGS)} modules, {len(banks)} sound banks, "
          f"ROM {size * 32} KB")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--sdk", type=Path, default=None)
    ap.add_argument("--only", default=None,
                    help="comma separated module names to reconvert")
    ap.add_argument("--no-build", action="store_true")
    ap.add_argument("--pack", choices=("port", "dx"), default="port",
                    help="port: play the modules the game installs (default); "
                         "dx: convert the MIDIs here with dx_bank")
    args = ap.parse_args()

    sdk = args.sdk or find_sdk()
    only = set(args.only.split(",")) if args.only else None
    if args.pack == "port":
        install_port_modules()
    else:
        build_instrument_bank()
        convert_modules(sdk, only)

    if args.no_build:
        return

    banks = run_smconv(sdk)
    write_headers(banks)

    env = {**os.environ, "PVSNESLIB_HOME": str(sdk)}
    subprocess.run(["make", "-C", str(ST), "clean"], env=env,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    r = subprocess.run(["make", "-C", str(ST)], env=env,
                       capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout[-4000:])
        print(r.stderr[-4000:])
        raise SystemExit("make failed")

    out = ROOT / "sountrack_konami.sfc"
    shutil.copyfile(ST / "sountrack.sfc", out)
    print("->", out)


if __name__ == "__main__":
    main()
