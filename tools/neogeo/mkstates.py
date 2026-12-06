#!/usr/bin/env python3
"""Generate savestates for all fighters in parallel."""
import json, os, subprocess, sys, shutil
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor, as_completed

ROOT = Path(__file__).resolve().parents[2]
STADIR = ROOT/'work/neogeo/states'

GRIDPOS = {
 'kyo':(0,0,''),'benimaru':(1,0,''),'daimon':(2,0,''),'terry':(3,0,''),
 'andy':(4,0,''),'joe':(5,0,''),'ryo':(6,0,''),'robert':(7,0,''),'yuri':(8,0,''),
 'leona':(0,1,''),'ralf':(1,1,''),'clark':(2,1,''),'athena':(3,1,''),
 'kensou':(4,1,''),'chin':(5,1,''),'chizuru':(6,1,''),'mai':(7,1,''),'king':(8,1,''),
 'kim':(0,2,''),'chang':(1,2,''),'choi':(2,2,''),'yashiro':(3,2,''),
 'shermie':(4,2,''),'chris':(5,2,''),'yamazaki':(6,2,''),'mary':(7,2,''),'billy':(8,2,''),
 'iori':(0,3,''),'mature':(1,3,''),'vice':(2,3,''),'heidern':(3,3,''),
 'takuma':(4,3,''),'saisyu':(5,3,''),'heavyd':(6,3,''),'lucky':(7,3,''),'brian':(8,3,''),
 'rugal':(0,-1,'rugal'),'shingo':(0,-1,'shingo'),
}

def make_one(fid):
    col, row, bottom = GRIDPOS[fid]
    sta = STADIR/f'{fid}.sta'
    sta2 = STADIR/'kof98'/f'{fid}.sta'
    if sta2.exists() and sta2.stat().st_size > 50000:
        return (fid, 'cached')
    nv = f'/tmp/opencode/kof98arc/nvs_{fid}'
    os.makedirs(nv, exist_ok=True)
    env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy',
               KOF_FID=fid, KOF_COL=str(col), KOF_ROW=str(row), KOF_BOTTOM=bottom,
               KOF_STADIR=str(STADIR))
    cmd = ['mame', 'kof98', '-rompath', str(ROOT), '-bios', 'us',
           '-plugin', 'dummy', '-autoboot_script', '/tmp/opencode/kof98arc/mkstate.lua',
           '-video', 'none', '-sound', 'none', '-nothrottle',
           '-state_directory', str(STADIR),
           '-nvram_directory', nv, '-cfg_directory', '/tmp/opencode/kof98arc/cfg']
    try:
        out = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=180, cwd=ROOT)
        s = (out.stdout or '') + (out.stderr or '')
    except subprocess.TimeoutExpired:
        return (fid, 'timeout')
    if 'STATE SAVED' in s and sta2.exists():
        return (fid, 'ok')
    return (fid, 'fail:' + s[-150:].replace('\n', ' '))

def main():
    fids = sys.argv[1:] or list(GRIDPOS.keys())
    # skip existing
    todo = []
    for fid in fids:
        sta2 = STADIR/'kof98'/f'{fid}.sta'
        if sta2.exists() and sta2.stat().st_size > 50000:
            print(f'{fid}: cached', flush=True)
        else:
            todo.append(fid)
    print(f'making {len(todo)} states', flush=True)
    # 6 parallel — each uses ~1 core at 320% speed
    with ProcessPoolExecutor(max_workers=6) as ex:
        futs = {ex.submit(make_one, fid): fid for fid in todo}
        for fut in as_completed(futs):
            fid, status = fut.result()
            print(f'{fid}: {status}', flush=True)

if __name__ == '__main__':
    main()
