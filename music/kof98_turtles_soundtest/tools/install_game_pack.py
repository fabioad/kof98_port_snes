#!/usr/bin/env python3
"""Install the sound test's modules as the game's music: assets/audio/turtles.

Copies soundtest/it/*.it unchanged and writes the manifest that
tools/approved_music.py checks (module, MIDI and pattern hashes, ARAM size).
Run tools/build_soundtest.py first.
"""
import hashlib
import json
import struct

import build_soundtest as B
from validate_snesmod import MAX_FOOTPRINT_BYTES, MAX_MODULE_BYTES

OUT = B.ROOT / "assets/audio/turtles"
OLD = B.ROOT / "assets/audio/guitarra/manifest.json"     # same songs, same order


def digest(data):
    return hashlib.sha256(data).hexdigest()


def pattern_hash(data):
    """as in tools/tests/test_approved_music.py"""
    pointers = B.layout(data)[3]
    orders = struct.unpack_from("<H", data, 32)[0]
    payload = data[192:192 + orders]
    for p in pointers:
        payload += data[p:p + 8 + struct.unpack_from("<H", data, p)[0]] if p else b"EMPTY"
    return digest(payload)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for i, ((label, midi, name), old) in enumerate(
            zip(B.DX.SONGS, json.loads(OLD.read_text())["modules"], strict=True)):
        source = (B.ROOT / old["midi"]).read_bytes()
        if digest(source) != digest((B.DX.MIDI / midi).read_bytes()):
            raise SystemExit(f"{label}: {old['midi']} is not the MIDI that was arranged")
        module = B.IT / f"k{i:02d}_{name}.it"
        data = module.read_bytes()
        size, aram = B.build_hq.smconv_size(module), B.build_hq.aram_size(module)
        if size > MAX_MODULE_BYTES or aram > MAX_FOOTPRINT_BYTES:
            raise SystemExit(f"{label}: {size}/{aram} bytes, over the ARAM budget")
        (OUT / old["file"]).write_bytes(data)
        rows.append(dict(file=old["file"], target=old["target"], midi=old["midi"],
                         midiSha256=digest(source), sha256=digest(data),
                         patternSha256=pattern_hash(data), smconvBytes=size, aramBytes=aram))
        print(f"{old['file']:22s} {label:22s} {size:6d} B  ARAM {aram:6d} B")
    (OUT / "manifest.json").write_text(json.dumps(dict(
        profile="Turtles in Time (SNES) instruments", modules=rows), indent=2) + "\n")
    print(f"{len(rows)} modules -> {OUT}")


if __name__ == "__main__":
    main()
