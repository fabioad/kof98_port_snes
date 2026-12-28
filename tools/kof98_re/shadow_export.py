"""Heavy D!: linhas do tempo dos golpes com o Shadow ativo (P1+$E6 bit 1) e da
segunda metade do Ducking Combination, que a sonda geral não alcança.

  shadow_export.py <saida.json>    (KP_E6=2: re/pshadow e re/pduckS; re/pduck sem)

Chaves: "<S|N>/<manipulador>.<botão>[.<nível>][>botão da continuação]".
"""
import json
import os
import sys
from types import SimpleNamespace

from anim import Anims
from dis68k import Prog
from dispatch import CHARS
from trace import load
from timeline_export import RE, track, window

cid = CHARS.index("heavyd")
p = Prog(f"{RE}/prog.bin")
cx = SimpleNamespace(p=p, an=Anims(p))
res = {}
for d, tag in (("pshadow", "S"), ("pduckS", "S"), ("pduck", "N")):
    f = f"{RE}/{d}/heavyd.txt"
    if not os.path.exists(f):
        continue
    for e in load(f):
        h, _, b, nv, c = (e.name.split(".") + ["-"] * 5)[:5]
        if h.startswith("n") or e.air:
            continue
        k = f"{tag}/{h}.{b}" + (f".{nv}" if nv != "-" else "") + (f">{c}" if c in "AC" else "")
        want = {"whiff": (180,), "hit": (26,)}.get(e.mode, ())
        if e.dist not in want or not (w := window(e, False, ())):
            continue
        t = track(cx, cid, e, w)
        if t and (e.mode == "whiff" or t["hits"]):
            res.setdefault(k, {})[e.mode] = t
json.dump(res, open(sys.argv[1], "w"), separators=(",", ":"))
for k, v in sorted(res.items()):
    print(k, {m: (t["n"], [(h[0], h[1]) for h in t["hits"]]) for m, t in v.items()})
