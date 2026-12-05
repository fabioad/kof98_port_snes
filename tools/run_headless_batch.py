#!/usr/bin/env python3
"""Run every test_*_headless.py in this directory against a ROM and report
pass/fail.  A test passes when it exits 0; output goes to per-test logs so
parallel runs stay readable.

Usage: python3 run_headless_batch.py [--rom PATH] [--jobs N] [--tests a b c]
"""
import argparse
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
SKIP = {"run_headless_batch.py"}
# diag/pilot helpers are not pass/fail engine tests
SKIP |= {"test_msu_diag_headless.py", "test_stage_pilot_headless.py"}


def one(script, rom, logdir):
    log = logdir / (script[:-3] + ".log")
    with open(log, "w") as fh:
        t0 = time.time()
        try:
            proc = subprocess.run(
                [sys.executable, str(HERE / script), "--rom", str(rom)],
                stdout=fh, stderr=subprocess.STDOUT, cwd=HERE, timeout=900)
            rc = proc.returncode
        except subprocess.TimeoutExpired:
            rc = 124
    return script, rc, time.time() - t0, log


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", type=Path, default=HERE.parent / "kof98-snes.sfc")
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--tests", nargs="*", default=None)
    ap.add_argument("--logdir", type=Path, default=None)
    args = ap.parse_args()
    scripts = sorted(p.name for p in HERE.glob("test_*headless*.py")
                     if p.name not in SKIP)
    if args.tests:
        wanted = {t if t.endswith(".py") else t + ".py" for t in args.tests}
        scripts = [s for s in scripts if s in wanted]
    logdir = args.logdir or HERE.parent / "work" / "headless_logs"
    logdir.mkdir(parents=True, exist_ok=True)
    print(f"{len(scripts)} tests, rom={args.rom}")
    t0 = time.time()
    failed = []
    with ProcessPoolExecutor(args.jobs) as pool:
        futs = [pool.submit(one, s, args.rom, logdir) for s in scripts]
        done = 0
        for fut in futs:
            try:
                script, rc, dt, log = fut.result()
            except Exception as exc:
                script, rc, dt, log = "?", 125, 0, None
                print(f"ERROR {exc}")
            done += 1
            if rc == 0:
                print(f"ok   {script} ({dt:.0f}s) [{done}/{len(scripts)}]")
            else:
                failed.append(script)
                print(f"FAIL {script} rc={rc} ({dt:.0f}s) -> {log}")
    print(f"\n{len(scripts) - len(failed)}/{len(scripts)} passed "
          f"in {time.time() - t0:.0f}s")
    if failed:
        print("failed:")
        for s in failed:
            print("  ", s)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
