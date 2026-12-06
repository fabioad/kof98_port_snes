#!/usr/bin/env python3
"""Measure active P1 IDs in all saved rounds; never infer identity from filenames."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parents[1]
WORK = ROOT / 'work/neogeo'


def sha256(path):
    with path.open('rb') as fh:
        return hashlib.file_digest(fh, 'sha256').hexdigest()


def mame(script, *, state=None, state_dir=None, extra_env=None, timeout=45, options=()):
    with tempfile.TemporaryDirectory(dir='/tmp/opencode', prefix='kof98-') as tmp:
        env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
        env.update({k: str(v) for k, v in (extra_env or {}).items()})
        cmd = ['mame', 'kof98', '-rompath', str(ROOT), '-bios', 'us', '-plugin', 'dummy',
               '-autoboot_script', str(TOOLS / script), '-video', 'none', '-sound', 'none',
               '-nothrottle', '-nvram_directory', tmp + '/nv', '-cfg_directory', tmp + '/cfg']
        if state_dir is not None:
            cmd += ['-state_directory', str(state_dir)]
        if state is not None:
            cmd += ['-state', state]
        return subprocess.run(cmd + list(options), env=env, cwd=ROOT, timeout=timeout,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=True).stdout


def probe(path):
    try:
        out = mame('state_probe.lua', state=path.stem, state_dir=path.parent.parent)
        hits = set(re.findall(r'AUDIT p1cid=(\d+) x=(\d+)', out))
        if len(hits) != 1:
            raise ValueError('probe sem leitura inequívoca')
        cid, x = map(int, hits.pop())
        return {'p1cid': cid, 'x': x, 'sha256': sha256(path)}
    except (subprocess.SubprocessError, ValueError) as err:
        return {'p1cid': None, 'x': None, 'status': 'FAILED', 'reason': str(err)}


def save_json(path, payload):
    tmp = path.with_suffix(path.suffix + '.tmp')
    tmp.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + '\n')
    tmp.replace(path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--state-dir', type=Path, default=WORK / 'states')
    ap.add_argument('--out', type=Path, default=WORK / 'state_audit.json')
    ap.add_argument('--workers', type=int, default=6)
    args = ap.parse_args()
    states = sorted((args.state_dir / 'kof98').glob('*.sta'))
    if not states:
        ap.error('nenhum savestate')
    with ThreadPoolExecutor(args.workers) as pool:
        result = dict(zip((path.stem for path in states), pool.map(probe, states)))
    save_json(args.out, result)
    for fid, entry in result.items():
        print(fid, entry.get('p1cid'), entry.get('x'), entry.get('status', 'READ'), flush=True)


if __name__ == '__main__':
    main()
