"""Casa cada sprite do arcade usado nos golpes com um sprite do SFF do port.

  sprite_map.py <prog.bin> <pasta c-roms> <saida.json> [char ...]

{char: {sprite: [grupo, número, dx, dy, espelhado, iou]}}: dx/dy somados ao
elemento do AIR põem o desenho onde o arcade o põe (o arcade guarda os
lutadores virados para a esquerda; aqui já está virado para a direita).
"""
import glob
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(ROOT, "tools")]
from dispatch import CHARS                                          # noqa: E402
from sprites import Sprites                                         # noqa: E402


# Grupos que são outras pessoas (ajudantes, introduções) ou efeitos: nunca o
# lutador.  FIX: escolhidos a olho onde a silhueta engana.
FOREIGN = {"yuri": lambda g: g >= 30000 or g == 2100,
           "king": lambda g: 7000 <= g < 9000 or g >= 10000}
FIX = {"king": {469: [0, 12, 17, -3, 1, .634]}}         # esquiva: de lado


# Versões do port que usam as medidas de outro personagem do arcade.
KIN = {"orochichris": "chris", "orochishermie": "shermie",
       "orochiyashiro": "yashiro", "omegarugal": "rugal"}


def used(char):
    """Sprites do lutador em todas as animações e linhas do tempo."""
    char = KIN.get(char, char)
    cid, s = CHARS.index(char), set()
    for f in glob.glob(f"{ROOT}/decomp/kof98/{char}/*/*/dados.json"):
        d = json.load(open(f))
        for k, a in (d.get("animacoes") or {}).items():
            if int(k.split(":")[0], 16) == cid:
                s |= {e["sprite"] for e in a["frames"]}
        for v in d["variacoes"] + d.get("continuacoes", []):
            s |= {e["sprite"] for e in v.get("linha_do_tempo") or () if e.get("sprite")}
    prog = sys.argv[1] if len(sys.argv) > 1 else ""
    if os.path.exists(prog):                    # esquiva e o golpe dela
        from anim import Anims
        from dis68k import Prog
        an = Anims(Prog(prog))
        for a in (0x3F, 0x40, 0x41, 0x77):
            s |= {f["sprite"] for f in (an.get(cid, a) or {"frames": ()})["frames"]}
    return sorted(s)


def crop(m):
    ys, xs = np.nonzero(m)
    if not len(ys):
        return None
    return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1], int(xs.min()), int(ys.min())


def iou(a, b, reach=3):
    """Melhor IoU deslizando b sobre a; devolve (iou, dx, dy)."""
    best = (0, 0, 0)
    H, W = max(a.shape[0], b.shape[0]) + 2 * reach, max(a.shape[1], b.shape[1]) + 2 * reach
    A = np.zeros((H, W), bool)
    A[reach:reach + a.shape[0], reach:reach + a.shape[1]] = a
    na, nb = a.sum(), b.sum()
    for dy in range(-reach, reach + 1):
        for dx in range(-reach, reach + 1):
            y, x = reach + dy, reach + dx
            if y + b.shape[0] > H or x + b.shape[1] > W:
                continue
            i = (A[y:y + b.shape[0], x:x + b.shape[1]] & b).sum()
            v = i / (na + nb - i)
            if v > best[0]:
                best = (float(v), dx, dy)
    return best


def one(args):
    prog, crom, char, sffs = args
    from sff import Sff
    rom, cid = Sprites(prog, crom), CHARS.index(KIN.get(char, char))
    lib, exact = [], {}
    for s in Sff(os.path.join(ROOT, sffs)).sprites:
        if s.pix is None or not s.w or s.w > 400:
            continue
        m = np.frombuffer(bytes(s.pix[:s.w * s.h]), np.uint8)
        if len(m) != s.w * s.h:
            continue
        if FOREIGN.get(char, lambda g: False)(s.group):
            continue
        c = crop(m.reshape(s.h, s.w) != 0)
        if c is None:
            continue
        m, x, y = c
        r = (s.group, s.number, x - s.ax, y - s.ay)
        exact.setdefault((m.shape, m.tobytes()), r)
        lib.append((m, r))
    out = {}
    for n in used(char):
        try:
            im = rom.render(cid, n)
        except Exception as e:                       # noqa: BLE001
            out[n] = ["erro", str(e)]
            continue
        if im is None:
            continue
        m, ox, oy = im
        best = None
        for flip in (0, 1):
            a = m[:, ::-1] > 0 if not flip else m > 0
            left = -(ox + m.shape[1])                # canto depois de virar
            r = exact.get((a.shape, a.tobytes()))
            if r:
                x = r[2] if not flip else -(r[2] + a.shape[1])
                best = [r[0], r[1], left - x, oy - r[3], flip, 1.0]
                break
        if best is None:
            for flip in (0, 1):
                a = m[:, ::-1] > 0 if not flip else m > 0
                for b, r in lib:
                    if abs(b.shape[0] - a.shape[0]) > 8 or abs(b.shape[1] - a.shape[1]) > 8:
                        continue
                    if not .85 < b.sum() / a.sum() < 1.18:
                        continue
                    v, dx, dy = iou(a, b)
                    if best is None or v > best[5]:
                        if not flip:
                            x = left + dx - r[2]
                        else:
                            x = left + a.shape[1] - dx - b.shape[1] + r[2] + b.shape[1]
                        best = [r[0], r[1], x, oy + dy - r[3], flip, round(v, 3)]
        out[n] = best
    out.update(FIX.get(char, {}))
    return char, out


def main():
    prog, crom, dst = sys.argv[1:4]
    os.environ.setdefault("KOF_SKIP_MANIFEST", "1")
    import build_fight as bf
    table = dict(getattr(bf, "CHARS", {}))
    table.update(getattr(bf, "NEW_CHARS", {}))
    jobs = []
    for c in sys.argv[4:] or CHARS:
        jobs.append((prog, crom, c, bf.asset_path(table[c]["sff"])))
    res = json.load(open(dst)) if os.path.exists(dst) else {}
    with ProcessPoolExecutor(6) as ex:
        for char, m in ex.map(one, jobs):
            res[char] = m
            v = [x[5] for x in m.values() if x and x[0] != "erro"]
            print(f"{char:9} {len(m):4} sprites, exatos {sum(x == 1 for x in v):4}, "
                  f">=.9 {sum(.9 <= x < 1 for x in v):4}, .7-.9 {sum(.7 <= x < .9 for x in v):4}, "
                  f"resto {len(m) - sum(x >= .7 for x in v):4}", flush=True)
    json.dump(res, open(dst, "w"))


if __name__ == "__main__":
    main()
