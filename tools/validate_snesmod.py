#!/usr/bin/env python3
"""Fail the build if an IT module exceeds SNESMOD's pattern or ARAM limits."""
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from it_pattern_limit import layout, MAX_PATTERNS

MAX_MODULE_BYTES = 42850  # ARAM budget with the combat effects + stream buffer
# SNESMOD data starts at $1A00; spcAllocateSoundRegion(18) reserves the top
# 4608 bytes for streamed character voices, leaving 54016 bytes for module +
# effects.  Fight modules reload five effects (8685 B), so the runtime module
# ceiling is ~45331 B; smconv's reported total runs ~800 B below the SPC
# footprint (the old 44500 B budget).  Stage 8's original 46553 B module crossed
# this line and froze the APU handshake while reloading its combat effects.
# 2026-11-12: the FFG HQ stg8 at 44331 B (45090 B real footprint) still froze
# the TEAM PLAY winner-theme load; stg2 at 42835 B (43622 B real) passes the
# whole stage-8 regression, so that proven size is the budget now.
MAX_FOOTPRINT_BYTES = 43622  # the same limit in real ARAM bytes (module + BRR)


def main(tool, paths):
    if not paths:
        raise SystemExit("validate_snesmod: no modules supplied")
    failures = []
    for path in paths:
        pattern_count = len(layout(Path(path).read_bytes())[3])
        if pattern_count > MAX_PATTERNS:
            failures.append(f"{path}: {pattern_count} patterns exceeds the {MAX_PATTERNS}-pattern driver table")
            continue
        # smconv also exports an SPC by default, even in verbose validation.
        # Keep that scratch export away from source/approved preview files.
        with tempfile.TemporaryDirectory(prefix='validate-snesmod-') as directory:
            result = subprocess.run([tool, "-V", "-o",
                                     str(Path(directory) / 'check.spc'), path],
                                    capture_output=True, text=True)
        report = result.stdout + result.stderr
        match = re.search(r"Total:\s*\[\s*(\d+) bytes\]", report)
        if result.returncode or "module is too big" in report.lower() or not match:
            failures.append(f"{path}: {report.strip()}")
            continue
        size = int(match.group(1))
        if size > MAX_MODULE_BYTES:
            failures.append(
                f"{path}: {size} bytes exceeds {MAX_MODULE_BYTES}-byte runtime budget"
            )
    if failures:
        raise SystemExit("SNESMOD module validation failed:\n" + "\n".join(failures))
    print(f"SNESMOD validation passed: {len(paths)} modules fit ARAM")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        raise SystemExit("usage: validate_snesmod.py SMCONV MODULE.it [...]")
    main(sys.argv[1], sys.argv[2:])
