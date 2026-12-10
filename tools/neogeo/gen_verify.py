#!/usr/bin/env python3
"""Generate + verify savestates for every fighter, closed-loop.

Uses the proven 9-column x 4-row select grid, cursor write-injection, adjacent
fillers, and serial MAME execution (parallel instances corrupt deterministic boot
timing). A state is accepted only when the active P1 character id read from
0x108282 matches the canonical value. Output:
  work/neogeo/states2/kof98/<fid>.sta
  work/neogeo/state_audit2.json
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUTDIR = ROOT / 'work/neogeo/states2'
IDS = {k: v for k, v in json.load(open(ROOT / 'work/neogeo/charids.json')).items() if not k.startswith('_')}
SCRIPT = str(ROOT / 'tools/neogeo/mkstate5.lua')

ROWS = [
    ['kyo', 'benimaru', 'daimon', 'terry', 'andy', 'joe', 'ryo', 'robert', 'yuri'],
    ['leona', 'ralf', 'clark', 'athena', 'kensou', 'chin', 'chizuru', 'mai', 'king'],
    ['kim', 'chang', 'choi', 'yashiro', 'shermie', 'chris', 'yamazaki', 'mary', 'billy'],
    ['iori', 'mature', 'vice', 'heidern', 'takuma', 'saisyu', 'heavyd', 'lucky', 'brian'],
]
GRID = {fid: (col, row, '') for row, arr in enumerate(ROWS) for col, fid in enumerate(arr)}
GRID.update({'rugal': (0, -1, 'rugal'), 'shingo': (0, -1, 'shingo')})


def ensure_clean(path):
    shutil.rmtree(path, ignore_errors=True)
    (path / 'kof98').mkdir(parents=True, exist_ok=True)


def run_mame(env_extra, tmpdir, timeout=160):
    env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
    env.update({k: str(v) for k, v in env_extra.items()})
    cmd = ['timeout', str(timeout), 'mame', 'kof98', '-rompath', str(ROOT), '-bios', 'us',
           '-plugin', 'dummy', '-autoboot_script', SCRIPT,
           '-video', 'none', '-sound', 'none', '-nothrottle',
           '-nvram_directory', str(tmpdir / 'nv'), '-cfg_directory', str(tmpdir / 'cfg'),
           '-state_directory', str(tmpdir)]
    try:
        proc = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=timeout + 10, cwd=ROOT)
        return (proc.stdout or '') + (proc.stderr or '')
    except subprocess.TimeoutExpired:
        return 'TIMEOUT subprocess'


def gen_one(fid):
    col, row, bottom = GRID[fid]
    expected = IDS.get(fid)
    if expected is None:
        return {'fid': fid, 'status': 'FAILED', 'reason': 'missing canonical cid', 'attempts': 0}
    tmpdir = Path(f'/tmp/opencode/kof98arc/gv_{fid}')
    last = ''
    for attempt in range(1, 4):
        ensure_clean(tmpdir)
        env = {
            'KOF_FID': fid,
            'KOF_CID': expected,
            'KOF_WC': col,
            'KOF_WR': row,
            'KOF_BOTTOM': bottom,
            'KOF_STADIR': str(tmpdir),
        }
        out = run_mame(env, tmpdir)
        last = out[-1000:]
        sta = tmpdir / 'kof98' / f'{fid}.sta'
        if sta.exists() and sta.stat().st_size > 50000 and 'STATE SAVED' in out and 'CIDOK' in out:
            final = OUTDIR / 'kof98' / f'{fid}.sta'
            final.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(sta, final)
            png = tmpdir / f'{fid}.png'
            if png.exists():
                shutil.copy2(png, OUTDIR / f'{fid}.png')
            return {'fid': fid, 'status': 'OK', 'p1cid': expected, 'expected': expected,
                    'attempts': attempt, 'size': sta.stat().st_size}
        time.sleep(0.3)
    return {'fid': fid, 'status': 'FAILED', 'p1cid': None, 'expected': expected,
            'attempts': 3, 'tail': last[-500:]}


def main():
    only = set(sys.argv[1:])
    fids = [fid for fid in GRID if fid in IDS]
    if only:
        fids = [fid for fid in fids if fid in only]
    audit_path = ROOT / 'work/neogeo/state_audit2.json'
    audit = json.load(open(audit_path)) if audit_path.exists() else {}
    results = {}
    t0 = time.time()
    for i, fid in enumerate(fids, 1):
        r = gen_one(fid)
        results[fid] = r
        audit[fid] = r
        tmp = audit_path.with_suffix('.tmp')
        tmp.write_text(json.dumps(audit, indent=1) + '\n')
        tmp.replace(audit_path)
        print(f"[{i}/{len(fids)}] [{r['status']}] {fid} cid={r.get('p1cid')} exp={r.get('expected')} att={r.get('attempts')}", flush=True)
    ok = sum(1 for r in results.values() if r['status'] == 'OK')
    print(f'verified {ok}/{len(results)} in {time.time()-t0:.1f}s')
    return 0 if ok == len(results) else 1


if __name__ == '__main__':
    raise SystemExit(main())
