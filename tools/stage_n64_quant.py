#!/usr/bin/env python3
"""Quantiza os cenarios de assets/stages/stages_n64/frames para o SNES.

Entrada: os 8 quadros RGB555 de cada cenario (tools/import_n64_stages.py).
Saida, versionada e lida direto pelo build (tools/build_stages.py e
tools/build_stage_anim_snes.py), em stages_n64/arcade e stages_n64/snes:

  <nome>.chr       tiles 4bpp de BG1 $0000 (arcade <=512, SNES 321)
  <nome>.map       64x32 palavras, dois planos de 32x32
  <nome>.pal       3 paletas BGR555 (BG 2-4)
  <nome>.pool.chr  tiles 704+ (arcade <=160, SNES <=128)
  <nome>.json      clipes: ticks + celulas [indice do mapa, palavra por pose]
  <nome>.png       pose 0 ja quantizada, so para conferencia/ordem

As poses animadas reservam ate KINDS[...].poses tiles e o fundo fica com todo o
resto de chr + pool: as celulas so guardam palavras de tilemap, que podem
apontar para qualquer tile residente, e um tile fixo pode morar no pool.  (Num
orcamento unico o redutor fundia primeiro as poses quase iguais, e brilhos de
agua e luzes paravam de piscar.)  A reducao e o k-medoids em OKLab de tools/stage_requant.py (uma 4a paleta foi medida e nao reduz o
erro: o gargalo sao os tiles).

Geometria.  O chao do port N64 e a linha 200 e o daqui (GROUND_Y) e 190: a
arte sobe 8 px (uma linha inteira de tiles, para nao desalinhar a pixel art)
e a ultima linha de tiles e repetida embaixo (a China desce; ver RAISES).  A arte tem 320 px e a camera
anda 64 (ShakeScrollFar), entao as colunas 40-63 do mapa so aparecem no
tremor de tela; sao preenchidas espelhando as bordas, sem gastar tiles.
O conjunto SNES e a mesma arte a 0,878 (281x197).

Uso: python3 tools/stage_n64_quant.py [--jobs N] [--gif DIR] [NOME ...]
"""
import json
import os
import struct
import sys
import time

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stage_requant as rq                                   # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BASE = os.path.join(ROOT, "assets/stages/stages_n64")
SRC_W, SRC_H, NF = 320, 224, 8
RAISE = 8                       # linhas que a arte sobe (chao 200 -> 192)
# China: a borda da frente do barco cobre os pes no arcade, mas aqui BG1 fica
# sempre atras dos lutadores.  Descendo a arte, a borda cai 8 px abaixo dos
# pes e eles ficam no conves, nao do lado de fora do casco.
RAISES = {"KOF98-ChinaStage": -8}
SNES_W, SNES_H = 281, 197       # 320x224 * 0,878
DYN_BASE = 704
BG_PAL = 2
SLOTS = 8                       # relogios de clipe do motor
CHROMA = 2.2                    # peso da croma ao escolher as paletas
NOISE = 0.012                   # RMS OKLab abaixo disto nao e movimento
STICKY = 1.15                   # reusar a palavra de outra pose da celula

KINDS = {
    #          chr  pool celulas poses tile vazio
    "arcade": (512, 160, 160, 160, False),
    "snes":   (320, 128, 144, 112, True),
}


# -------------------------------------------------------------- entrada --
def load_frames(name, kind):
    """-> (8, H, W, 3) uint8 com H e W multiplos de 8."""
    a = np.asarray(Image.open(os.path.join(BASE, "frames", name + ".png"))
                   .convert("RGB")).reshape(NF, SRC_H, SRC_W, 3)
    up = RAISES.get(name, RAISE)
    a = np.concatenate([a[:, up:], a[:, -up:]] if up > 0
                       else [a[:, :-up], a[:, :up]], 1)
    if kind == "arcade":
        return a
    out = np.stack([np.asarray(Image.fromarray(f).resize(
        (SNES_W, SNES_H), Image.BOX)) for f in a])
    ph, pw = -SNES_H % 8, -SNES_W % 8
    return np.pad(out, ((0, 0), (0, ph), (0, pw), (0, 0)), mode="edge")


# ---------------------------------------------------- escolha das celulas --
def components(mask):
    """Componentes 8-conexos -> lista de listas de (ty, tx)."""
    left = set(zip(*(v.tolist() for v in np.nonzero(mask))))
    out = []
    while left:
        todo = [left.pop()]
        comp = []
        while todo:
            y, x = todo.pop()
            comp.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    n = (y + dy, x + dx)
                    if n in left:
                        left.remove(n)
                        todo.append(n)
        out.append(sorted(comp))
    return sorted(out)


def pick_cells(motion, limit):
    """Celulas que animam, no maximo `limit`.

    Corta primeiro as de menor movimento; assim um elenco grande perde os
    pixels que quase nao mudam, e nao um personagem inteiro."""
    mask = motion > NOISE
    if mask.sum() > limit:
        cut = np.sort(motion[mask])[::-1][limit - 1]
        mask = motion >= cut
    return mask


def pack_groups(comps, bins):
    """Distribui os componentes em ate `bins` clipes de tamanho parecido.

    Um personagem fica inteiro no mesmo clipe, para a troca de pose dele
    terminar junta; so um componente maior que a media e fatiado."""
    total = sum(len(c) for c in comps)
    size = max(24, -(-total // bins))
    parts = []
    for c in comps:
        c = sorted(c, key=lambda p: (p[1], p[0]))
        n = -(-len(c) // size)
        parts += [c[i * len(c) // n:(i + 1) * len(c) // n] for i in range(n)]
    out = [[] for _ in range(bins)]
    for p in sorted(parts, key=len, reverse=True):
        min(out, key=len).extend(p)
    out = [sorted(b) for b in out if b]
    assert max((len(b) for b in out), default=0) <= 255
    return out


# ---------------------------------------------------------- quantizacao --
def design_palettes(lab_t, npal=3, ncol=15, starts=6, rounds=8):
    """Tiles (N,64,3) em OKLab -> paletas (lab, rgb) de npal x ncol cores.

    Como rq.design_palettes, mas com a croma pesando CHROMA vezes: em OKLab
    puro uma cor viva de area pequena (o Fusca amarelo do Japao) era trocada
    por mais um tom neutro.  Tenta `starts` inicios e fica com o de menor
    erro, porque o agrupamento cai facil em minimos locais."""
    scale = np.array([1, CHROMA, CHROMA], np.float32)
    x = lab_t * scale
    best = None
    for start in range(starts):
        rng = np.random.default_rng(start)
        means = x.mean(1)
        cent = rq.kmeans(means, npal, seed=start)
        grp = ((means[:, None] - cent[None]) ** 2).sum(-1).argmin(1)
        err = np.zeros(len(x))
        for _ in range(rounds):
            lab, rgb = [], []
            for p in range(npal):
                pts = x[grp == p].reshape(-1, 3)
                if not len(pts):                # grupo vazio: piores tiles
                    pts = x[np.argsort(-err)[:64]].reshape(-1, 3)
                if len(pts) > 12000:
                    pts = pts[rng.choice(len(pts), 12000, replace=False)]
                c, cl = rq.snap555(rq.kmeans(pts, ncol, seed=start + p)
                                   / scale)
                rgb.append(c)
                lab.append(cl)
            e = np.stack([rq.quant_err(x, cl * scale) for cl in lab], 1)
            grp, err = e.argmin(1), e.min(1)
            if best is None or err.sum() < best[0]:
                best = (err.sum(), np.stack(lab), np.stack(rgb))
    return best[1], best[2]


def quantize(frames, k, limit, kpose):
    """-> (med, pal_rgb, words[th][tw][8] = (medoid, flip, paleta), mask)."""
    th, tw = frames.shape[1] // 8, frames.shape[2] // 8
    lab = rq.srgb_to_oklab(frames)
    t = lab.reshape(NF, th, 8, tw, 8, 3).transpose(1, 3, 0, 2, 4, 5)
    t = t.reshape(th, tw, NF, 64, 3)
    motion = np.sqrt(((t - t[:, :, :1]) ** 2).sum(-1).mean(-1)).max(2)
    mask = pick_cells(motion, limit)

    # Tiles distintos do fundo (pose 0 das celulas fixas) e das poses.
    items, where, index = [], {}, {}
    for moving in (False, True):
        for ty, tx in zip(*(v.tolist() for v in np.nonzero(mask == moving))):
            for f in range(NF if moving else 1):
                key = (moving, t[ty, tx, f].tobytes())
                if key not in index:
                    index[key] = len(items)
                    items.append(t[ty, tx, f])
                where[ty, tx, f] = index[key]
        if not moving:
            nfix = len(items)
    lab_t = np.stack(items)
    n = len(lab_t)
    weight = np.zeros(n, np.float32)        # em quantas celulas aparece
    for ty in range(th):
        for tx in range(tw):
            for i in {where[ty, tx, f] for f in range(NF if mask[ty, tx]
                                                      else 1)}:
                weight[i] += 1

    # Paletas: todas as fixas e, das animadas, a pose 0 e a mais distante.
    sel = set()
    for ty in range(th):
        for tx in range(tw):
            sel.add(where[ty, tx, 0])
            if mask[ty, tx]:
                d = ((t[ty, tx] - t[ty, tx, 0]) ** 2).sum((1, 2))
                sel.add(where[ty, tx, int(d.argmax())])
    pal_lab, pal_rgb = design_palettes(lab_t[sorted(sel)], rq.NPAL)
    kpose = min(kpose, n - nfix)
    med, arg = [], []
    for lo, hi, room in ((0, nfix, k - kpose), (nfix, n, kpose)):
        if hi > lo:
            rq.NT = hi - lo                 # global de stage_requant
            m, a, _ = rq.reduce_tiles(lab_t[lo:hi], pal_lab, k=room, iters=40,
                                      weights=weight[lo:hi])
            a[:, 0] += sum(map(len, med))
            med.append(m)
            arg.append(a)
    med, arg = np.concatenate(med), np.concatenate(arg)

    # Palavra por celula/pose, com histerese: se uma pose anterior da mesma
    # celula ja serve quase tao bem, fica a palavra dela.  Evita que pixels
    # parados cintilem entre dois medoides e poupa escritas de VRAM.
    def err(src, a):
        m, f, p = a
        return float(((src - pal_lab[p][med[m][rq.PERM[f]]]) ** 2).sum())
    words = {}
    for ty in range(th):
        for tx in range(tw):
            if not mask[ty, tx]:
                words[ty, tx] = [tuple(arg[where[ty, tx, 0]].tolist())] * NF
                continue
            seq = []
            for f in range(NF):
                src = t[ty, tx, f]
                own = tuple(arg[where[ty, tx, f]].tolist())
                e0 = err(src, own)
                old = min(set(seq), key=lambda a: err(src, a), default=own)
                seq.append(old if err(src, old) <= e0 * STICKY + 1e-3
                           else own)
            words[ty, tx] = seq
    return med, pal_rgb, words, mask, t, pal_lab


def tile4bpp(px):
    """64 indices 0..15 -> 32 bytes."""
    px = np.asarray(px, np.uint8).reshape(8, 8)
    pl = [np.packbits((px >> b) & 1, axis=1)[:, 0] for b in range(4)]
    return (np.stack([pl[0], pl[1]], 1).tobytes()
            + np.stack([pl[2], pl[3]], 1).tobytes())


def map_index(ty, tx):
    return (tx // 32) * 1024 + ty * 32 + tx % 32


def build(name, kind, period):
    nchr, npool, limit, kpose, blank = KINDS[kind]
    frames = load_frames(name, kind)
    med, pal_rgb, cells, mask, t, pal_lab = quantize(frames, nchr + npool,
                                                     limit, kpose)
    th, tw = mask.shape

    # Numera os medoides usados; os que passam do chr vao para o pool.  Os
    # das celulas animadas ficam por ultimo, so por organizacao.
    rank = {}
    for (ty, tx), seq in cells.items():
        for m, _f, _p in seq:
            rank[m] = max(rank.get(m, 0), int(mask[ty, tx]))
    order = sorted(rank, key=lambda m: (rank[m], m))
    first = 1 if blank else 0
    number, chr_b, pool_b = {}, bytearray(32 * first), bytearray()
    for i, m in enumerate(order):
        raw = tile4bpp(med[m] + 1)          # cor 0 = transparente
        if i < nchr:
            number[m] = i + first
            chr_b += raw
        else:
            number[m] = DYN_BASE + i - nchr
            pool_b += raw
    if blank:                               # tamanho fixo: ver build_stages
        chr_b += bytes(32 * (nchr + 1) - len(chr_b))
    assert len(chr_b) <= 32 * (nchr + first) and len(pool_b) <= 32 * npool

    def word(a):
        m, f, p = a
        return (number[m] | (BG_PAL + p) << 10
                | (0x4000 if f & 1 else 0) | (0x8000 if f & 2 else 0))

    # Mapa: arte, bordas espelhadas e linhas fora da tela.
    grid = np.zeros((32, 64), np.uint16)
    for (ty, tx), seq in cells.items():
        grid[ty, tx] = word(seq[0])
    half = (64 - tw) // 2
    for i in range(64 - tw):
        src = tw - 1 - i if i < half else 63 - tw - i
        grid[:th, tw + i] = grid[:th, src] ^ 0x4000
    if kind == "arcade":
        grid[28:30] = grid[27]              # so no tremor vertical
    grid[30:32] = grid[0]                   # BG1VOFS negativo (SNES: -15)
    map_b = np.concatenate([grid[:, :32].ravel(), grid[:, 32:].ravel()]) \
        .astype("<u2").tobytes()

    pal_b = b""
    for p in range(rq.NPAL):
        c = pal_rgb[p].astype(int) >> 3
        pal_b += struct.pack("<16H", 0, *(int(r | g << 5 | b << 10)
                                          for r, g, b in c))

    # Clipes.
    live = np.zeros_like(mask)
    for (ty, tx), seq in cells.items():
        live[ty, tx] = len(set(seq)) > 1
    clips = []
    for grp in pack_groups(components(live), SLOTS) if live.any() else []:
        rows = [[map_index(ty, tx)] + [word(a) for a in cells[ty, tx]]
                for ty, tx in grp]
        n = NF
        while n > 2 and all(r[1:1 + n // 2] == r[1 + n // 2:1 + n]
                            for r in rows):
            n //= 2
        clips.append({"ticks": [period] * n, "cells": [r[:1 + n]
                                                       for r in rows]})

    out = os.path.join(BASE, kind)
    os.makedirs(out, exist_ok=True)
    for ext, data in ((".chr", chr_b), (".map", map_b), (".pal", pal_b),
                      (".pool.chr", pool_b)):
        with open(os.path.join(out, name + ext), "wb") as fh:
            fh.write(data)
    with open(os.path.join(out, name + ".json"), "w") as fh:
        json.dump({"clips": clips}, fh, separators=(",", ":"))
        fh.write("\n")

    # Conferencia feita a partir dos binarios, nao das estruturas acima.
    shown = [render(out, name, f) for f in range(NF)]
    img = Image.fromarray(shown[0])
    img.save(os.path.join(out, name + ".png"), optimize=True)
    h, w = frames.shape[1:3]
    got = np.stack(shown)[:, :h, :w]
    e = np.sqrt(((rq.srgb_to_oklab(got) - rq.srgb_to_oklab(frames)) ** 2)
                .sum(-1).mean((1, 2)))
    ncell = sum(len(c["cells"]) for c in clips)
    print(f"{kind:6s} {name}: {len(chr_b) // 32}+{len(pool_b) // 32} tiles, "
          f"{ncell} celulas em {len(clips)} clipes, "
          f"erro OKLab {e[0]:.4f} (max {e.max():.4f})", flush=True)
    return got, frames


def render(folder, name, frame):
    """Decodifica o pacote como a PPU faria, na pose `frame` -> 224x512x3."""
    def rd(ext):
        with open(os.path.join(folder, name + ext), "rb") as fh:
            return fh.read()
    pal = np.frombuffer(rd(".pal"), "<u2").reshape(3, 16)
    rgb = np.stack([pal & 31, pal >> 5 & 31, pal >> 10 & 31], -1)
    rgb = np.round(rgb * 255 / 31).astype(np.uint8)
    rgb[:, 0] = 0
    vram = np.zeros((1024, 32), np.uint8)
    for base, ext in ((0, ".chr"), (DYN_BASE, ".pool.chr")):
        d = np.frombuffer(rd(ext), np.uint8).reshape(-1, 32)
        vram[base:base + len(d)] = d
    bits = np.unpackbits(vram, axis=1).reshape(1024, 32, 8)
    px = (bits[:, 0:16:2] | bits[:, 1:16:2] << 1
          | bits[:, 16:32:2] << 2 | bits[:, 17:32:2] << 3)
    tmap = np.frombuffer(rd(".map"), "<u2").copy()
    for c in json.loads(rd(".json"))["clips"]:
        for row in c["cells"]:
            tmap[row[0]] = row[1 + frame % len(c["ticks"])]
    img = np.zeros((224, 512, 3), np.uint8)
    for ty in range(28):
        for tx in range(64):
            w = int(tmap[map_index(ty, tx)])
            if not w:
                continue
            p = px[w & 1023]
            if w & 0x4000:
                p = p[:, ::-1]
            if w & 0x8000:
                p = p[::-1]
            img[ty * 8:ty * 8 + 8, tx * 8:tx * 8 + 8] = \
                rgb[(w >> 10 & 7) - BG_PAL][p]
    return img


def job(args):
    name, kind, period, gif = args
    got, src = build(name, kind, period)
    if gif:                                 # original em cima, SNES embaixo
        os.makedirs(gif, exist_ok=True)
        both = [Image.fromarray(np.concatenate([a, b]))
                for a, b in zip(src, got)]
        both[0].save(os.path.join(gif, f"{name}.{kind}.png"))
        both[0].save(os.path.join(gif, f"{name}.{kind}.gif"), loop=0,
                     save_all=True, append_images=both[1:],
                     duration=round(period * 1000 / 60))


def main():
    import multiprocessing as mp
    args = sys.argv[1:]
    jobs, gif = max(1, (os.cpu_count() or 2) // 2), None
    if "--jobs" in args:
        i = args.index("--jobs")
        jobs = int(args[i + 1])
        del args[i:i + 2]
    if "--gif" in args:
        i = args.index("--gif")
        gif = args[i + 1]
        del args[i:i + 2]
    with open(os.path.join(BASE, "stages.json")) as fh:
        meta = json.load(fh)
    todo = [(n, k, meta[n]["period"], gif) for n in (args or meta)
            for k in KINDS]
    t0 = time.time()
    with mp.get_context("spawn").Pool(min(jobs, len(todo))) as pool:
        for _ in pool.imap_unordered(job, todo):
            pass
    print(f"{len(todo)} pacotes em {time.time() - t0:.0f} s")


if __name__ == "__main__":
    # Um processo por pacote ja ocupa os nucleos; sem isto o BLAS abriria
    # uma equipe de threads em cada um.
    os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
    main()
