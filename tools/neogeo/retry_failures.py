#!/usr/bin/env python3
"""Retry failed captures with CLOSE walk and extra timing tweaks."""
import json, os, re, subprocess, sys, time
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/neogeo'))
from batch_capture import capture, ORDER, GRID

def main():
    moves_cat = json.load(open(ROOT/'tools/kof98_arcade_moves.json'))['characters']
    report=[]
    for cid, cname in ORDER:
        if cname not in moves_cat: continue
        cdata = moves_cat[cname]
        for mi, mv in enumerate(cdata['moves']):
            cond = mv.get('condition') or ''
            if 'after' in cond: continue
            tag = f"{cid}_m{mi}"
            jf = ROOT/'work/neogeo/captures'/(tag+'.json')
            if not jf.exists(): continue
            r = json.load(open(jf))
            if r.get('damage',0) > 0: continue
            # retry with close walk
            print(f"retry {cid}/{mv['name'][:40]}", flush=True)
            r2 = capture(cid, cname, mi, mv, extra={'KOF_CLOSE':'1'})
            print(('OK ' if r2.get('ok') else 'FAIL ')+f"  dmg={r2.get('damage')}", flush=True)
            report.append(r2)
    print('retry pass done')

if __name__=='__main__':
    main()
