#!/usr/bin/env python3
"""Probe the SPC700 sound engine of Castlevania: Dracula X (USA).

REFERENCE MATERIAL ONLY -- the soundtrack does not run this engine.
sountrack_konami.sfc is rebuilt with SNESMOD; what it borrows from the
original game is the instrument bank, i.e. the BRR timbres that
tools/extract_samples.py decodes into samples/ and tools/build_bank.py packs
into dx_bank/.  The "Konami driver" in the project notes means those timbres,
not this code.

This script documents the engine side of the dumps, for reference:
the code/tables, the sequence data and the sample directory.

Inputs
  music/konami_soundtrack/spc/dx-*.spc   SPC dumps of every track
  music/Castlevania - Dracula X (USA).sfc  the original cartridge image

The SPC dumps all share the same engine.  Comparing the 18 music dumps byte
by byte gives a stable ARAM map:

  $0200-$33FF  engine (code, tables, workspace; >95% identical everywhere)
  $0400-$04FF  DSP sample directory (DIR), rebuilt by the driver
  $3400-$57FF  per-song sequence/tables (differs between tracks)
  $5800-$A2FF  common BRR sample bank (100% identical in all 18 dumps)
  $A400-$F1FF  per-song BRR samples (loaded on demand)

The extracted files are written to music/konami_soundtrack/aram_probe/.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_SPC = ROOT / "music/konami_soundtrack/spc"
DEFAULT_ROM = ROOT / "music/Castlevania - Dracula X (USA).sfc"
OUT = ROOT / "music/konami_soundtrack/aram_probe"

DRIVER_A, DRIVER_B = 0x0200, 0x3400
SONG_A, SONG_B = 0x3400, 0x5800
SAMPLE_A, SAMPLE_B = 0x5800, 0xA300
DIR_LEN = 0x100

# 20-byte probes that point at the engine's upload area in the ROM.  The
# cartridge image is not a straight copy of ARAM: the loader patches and
# relocates several chunks, so only these anchors are stable.
ROM_PROBES = [(0x0200, 20), (0x0520, 20), (0x0800, 20), (0x0F20, 20)]


def sha1(b: bytes) -> str:
    return hashlib.sha1(b).hexdigest()


def parse_spc(path: Path) -> dict:
    d = path.read_bytes()
    if not d.startswith(b"SNES-SPC700 Sound File Data"):
        raise SystemExit(f"{path}: not an SPC file")
    ram = d[0x100:0x10100]
    dsp = d[0x10100:0x10180]
    pc = d[0x24] | (d[0x25] << 8)
    name = d[0x2E:0x2E + 32].split(b"\0", 1)[0].decode("latin1")
    dir_addr = dsp[0x5D] << 8
    entries = []
    for i in range(64):
        off = dir_addr + 4 * i
        start = ram[off] | (ram[off + 1] << 8)
        loop = ram[off + 2] | (ram[off + 3] << 8)
        if start or loop:
            entries.append({"slot": i, "start": start, "loop": loop})
    return {
        "file": path.name,
        "title": name,
        "pc": pc,
        "cpu": {"A": d[0x26], "X": d[0x27], "Y": d[0x28],
                "PSW": d[0x29], "SP": d[0x2A]},
        "dsp": {"dir": dir_addr, "mvol": dsp[0x1C], "flg": dsp[0x6C]},
        "ram": ram,
        "dir_entries": entries,
    }


def rom_upload_area(rom: bytes, ram: bytes) -> list[dict]:
    """Report where each engine chunk appears verbatim in the cartridge."""
    hits = []
    for ram_off, ln in ROM_PROBES:
        probe = ram[ram_off:ram_off + ln]
        pos = rom.find(probe)
        hits.append({"aram": f"${ram_off:04X}", "romOffset": pos,
                     "bytes": ln})
    return hits


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--spc-dir", type=Path, default=DEFAULT_SPC)
    ap.add_argument("--rom", type=Path, default=DEFAULT_ROM)
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()

    spcs = sorted(args.spc_dir.glob("dx-*.spc"))
    if not spcs:
        raise SystemExit(f"no SPC dump in {args.spc_dir}")
    rom = args.rom.read_bytes()

    tracks = [parse_spc(p) for p in spcs]
    ref = tracks[0]

    # Sanity: the common sample bank must be identical in every dump.
    common = ref["ram"][SAMPLE_A:SAMPLE_B]
    for t in tracks[1:]:
        same = sum(a == b for a, b in zip(t["ram"][SAMPLE_A:SAMPLE_B], common))
        if same != len(common):
            raise SystemExit(f"{t['file']}: sample bank differs at {same}/"
                             f"{len(common)} bytes")

    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    (out / "songs").mkdir(exist_ok=True)

    driver = ref["ram"][DRIVER_A:DRIVER_B]
    (out / f"driver_aram_{DRIVER_A:04x}-{DRIVER_B - 1:04x}.bin").write_bytes(driver)
    (out / f"common_samples_{SAMPLE_A:04x}-{SAMPLE_B - 1:04x}.bin").write_bytes(common)
    dir_addr = ref["dsp"]["dir"]
    (out / f"sample_dir_{dir_addr:04x}-{dir_addr + DIR_LEN - 1:04x}.bin").write_bytes(
        ref["ram"][dir_addr:dir_addr + DIR_LEN])

    manifest = {
        "game": "Castlevania: Dracula X (USA)",
        "rom": {"path": str(args.rom.relative_to(ROOT)),
                "size": len(rom), "sha1": sha1(rom)},
        "aramMap": {
            "driver": f"${DRIVER_A:04X}-${DRIVER_B - 1:04X}",
            "perSongData": f"${SONG_A:04X}-${SONG_B - 1:04X}",
            "commonSamples": f"${SAMPLE_A:04X}-${SAMPLE_B - 1:04X}",
            "sampleDir": f"${dir_addr:04X}-${dir_addr + DIR_LEN - 1:04X}",
        },
        "driver": {
            "size": len(driver),
            "sha1": sha1(driver),
            "romUploadProbes": rom_upload_area(rom, ref["ram"]),
        },
        "commonSamples": {"size": len(common), "sha1": sha1(common)},
        "sampleDir": {"entries": len(ref["dir_entries"]),
                      "first": ref["dir_entries"][:4],
                      "last": ref["dir_entries"][-1]},
        "tracks": [],
    }
    for t in tracks:
        song = t["ram"][SONG_A:SONG_B]
        rel = f"songs/{Path(t['file']).stem}.bin"
        (out / rel).write_bytes(song)
        manifest["tracks"].append({
            "spc": t["file"],
            "title": t["title"],
            "pc": f"${t['pc']:04X}",
            "cpu": t["cpu"],
            "dsp": t["dsp"],
            "songData": {"file": rel, "size": len(song), "sha1": sha1(song)},
            "dirEntries": len(t["dir_entries"]),
        })

    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")

    print(f"driver   ${DRIVER_A:04X}-${DRIVER_B - 1:04X}  {len(driver):5d} bytes"
          f"  sha1 {sha1(driver)[:12]}")
    print(f"samples  ${SAMPLE_A:04X}-${SAMPLE_B - 1:04X}  {len(common):5d} bytes"
          f"  sha1 {sha1(common)[:12]} (identical in {len(tracks)} dumps)")
    print(f"dir      ${dir_addr:04X}  {len(ref['dir_entries'])} entries")
    print("rom probes:", ", ".join(
        f"{h['aram']}->0x{h['romOffset']:06X}" if h["romOffset"] >= 0
        else f"{h['aram']}->(not found)" for h in manifest["driver"]["romUploadProbes"]))
    for t in manifest["tracks"]:
        print(f"  {t['spc']:12s} {t['title'][:24]:24s} PC {t['pc']} "
              f"song {t['songData']['size']} B")
    print("->", out)


if __name__ == "__main__":
    main()
