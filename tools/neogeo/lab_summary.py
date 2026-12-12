#!/usr/bin/env python3
"""Summarise lab.lua logs: one line per experiment."""
import sys
def load(p):
    exps=[];cur=None
    for l in open(p):
        if l.startswith('EXP'): cur=(l.split()[1],[]); exps.append(cur)
        elif cur: 
            v=l.split()
            cur[1].append((int(v[0]),int(v[1]),int(v[2]),v[3],int(v[4]),int(v[5]),v[6],int(v[7]),int(v[8])))
    return exps
def runs(rows,i):
    out=[]
    for r in rows:
        s=r[i][-4:]
        if not out or out[-1][0]!=s: out.append([s,r[0]])
    return ' '.join(f'{s}@{t}' for s,t in out[:14])
if __name__=='__main__':
    for p in sys.argv[1:]:
        print(p)
        for n,rows in load(p):
            hits=[(b[0],a[7]-b[7]) for a,b in zip(rows,rows[1:]) if b[7]<a[7]]
            d0=rows[0][4]-rows[0][1]; d1=rows[-1][4]-rows[-1][1]
            print(f"{n:10} d {d0}->{d1} x2 {rows[0][4]}->{rows[-1][4]} hits {hits}\n   p1 {runs(rows,3)}\n   p2 {runs(rows,6)}")
