#!/usr/bin/env python3
"""Prepara os cenarios de 768 px (stages_n64/frames) para o SNES.

Entrada: os 8 quadros RGB555 de cada cenario (tools/import_n64_stages.py).
Saida, versionada e lida direto pelo build (tools/build_stages.py), em
stages_n64/wide:

  <nome>.chr       tiles 4bpp fixos, na ordem em que as colunas os pedem
  <nome>.anim.chr  tiles 4bpp das animacoes, uma pose atras da outra
  <nome>.pal       4 paletas BGR555 (BG 2, 3, 4 e 7)
  <nome>.json      mapa, cargas por coluna e clipes (ver build())
  <nome>.png       pose 0 ja quantizada, so para conferencia e ordem
  <nome>.npc.*     o cenario sem NPCs da plateia (ver build_npc()): mapas e
                   cargas por variante, e os tiles a mais de todas elas

A VRAM do BG1 tem 672 tiles e o cenario usa ate 2112 (96 x 22), entao ela e um
anel: ficam carregadas WIN colunas em volta da camera, e a coluna que entra
traz os tiles que faltam.  Tudo e resolvido aqui: um tile vive do ponto em que
a sua primeira coluna entra na janela ate a saida da ultima, e recebe um lugar
fixo na VRAM durante esse intervalo.  O motor so copia as listas prontas.
Quando uma janela pede tiles demais, os mais parecidos dela sao fundidos.

As animacoes trocam o CHR no lugar (o mapa nao muda), em blocos contiguos de
ate CLIP tiles.  O teto de tiles animados por janela segue o que o vblank
consegue enviar em um periodo do original.

Geometria: a imagem ocupa as linhas 32 a 207 da tela (barra preta de 32 em
cima e de 16 embaixo).  O chao do port N64 e a linha 200 da arte e o daqui e a
184 da tela (GROUND_Y): a arte sobe 16 px.  A China sobe so 2 (UP): no arcade
a borda da frente do barco cobre os pes, mas aqui o BG1 fica atras dos
lutadores e, com a borda na altura dos pes, eles pareciam flutuar fora do
barco.  Assim os pes caem no meio do conves e a borda fica abaixo deles.

Uso: python3 tools/stage_n64_quant.py [--jobs N] [--gif DIR] [NOME ...]
     python3 tools/stage_n64_quant.py --npc      so as variantes sem NPC
"""
import json
import os
import sys
import time

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stage_requant as rq                                   # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BASE = os.path.join(ROOT, "assets/stages/stages_n64")
OUT = os.path.join(BASE, "wide")
SRC_W, SRC_H, NF = 768, 224, 8
TOP, ROWS, COLS = 32, 22, 96    # linhas da tela, linhas e colunas de tiles
UP = {"KOF98-ChinaStage": 2}    # linha da arte = linha da tela + UP
UP_DEFAULT = 16
WIN = 35                        # colunas carregadas (33 visiveis + 2)
SLOTS = list(range(0, 512)) + list(range(704, 864))
BG_PALS = (2, 3, 4, 7)
NCOL = 15
CLIP = 16                       # tiles por bloco de animacao (512 B)
CLIP_SPAN = 8                   # colunas que um bloco pode cobrir
CHROMA = 2.2                    # peso da croma ao escolher as paletas
VIVID = 4.0                     # peso extra de um tile de cor viva (o carro
                                # amarelo da rua some na media do asfalto)
NOISE = 0.012                   # RMS OKLab abaixo disto nao e movimento
CHUNK = 512                     # tiles por secao da ROM (16 KiB)
# Mesma arte com outra iluminacao: os tiles sao os mesmos, so mudam as cores.
# As duas sao quantizadas juntas.
TWIN = {"KOF98-USAWharfStage": "KOF98-USAWharfStage-B"}
# NPCs que somem quando o proprio personagem luta.  Os quadros <nome>.npc.png
# nao tem nenhum deles; cada um ocupa uma faixa de colunas de pixels.
NPC = {"KOF98-USAWharfStage": {"big": (200, 288), "duck": (456, 504)}}
VARIANTS = ("big", "duck", "both")      # bit 0 = Mr. Big, bit 1 = Duck King


def anim_room(period):
    """Tiles animados que cabem numa janela: ~10 por quadro do periodo."""
    return min(96, 10 * period)


# -------------------------------------------------------------- entrada --
def load_frames(name):
    a = np.asarray(Image.open(os.path.join(BASE, "frames", name + ".png"))
                   .convert("RGB")).reshape(NF, SRC_H, SRC_W, 3)
    y = TOP + UP.get(name, UP_DEFAULT)
    return a[:, y:y + ROWS * 8]


def to_tiles(frames):
    """(8,H,W,3) -> (ROWS, COLS, 8, 64, 3) em OKLab."""
    lab = rq.srgb_to_oklab(frames)
    t = lab.reshape(NF, ROWS, 8, COLS, 8, 3).transpose(1, 3, 0, 2, 4, 5)
    return t.reshape(ROWS, COLS, NF, 64, 3).astype(np.float32)


# ------------------------------------------------------------- paletas --
def kmeans(pts, k, rng, iters=25):
    pick = [int(rng.integers(len(pts)))]
    d = ((pts - pts[pick[0]]) ** 2).sum(1)
    for _ in range(1, k):
        s = d.sum()
        pick.append(int(rng.choice(len(pts), p=d / s) if s > 0
                        else rng.integers(len(pts))))
        d = np.minimum(d, ((pts - pts[pick[-1]]) ** 2).sum(1))
    c = pts[pick].copy()
    for _ in range(iters):
        a = dist(pts, c).argmin(1)
        n = np.bincount(a, minlength=k)
        new = np.stack([np.bincount(a, pts[:, i], k)
                        for i in range(pts.shape[1])], 1)
        ok = n > 0
        new[ok] /= n[ok, None]
        new[~ok] = c[~ok]
        if np.allclose(new, c, atol=1e-5):
            break
        c = new.astype(np.float32)
    return c


def dist(a, b):
    return np.maximum((a * a).sum(1)[:, None] - 2 * a @ b.T
                      + (b * b).sum(1)[None], 0)


def snap(lab):
    """Cores (N, 3v) -> (rgb, lab) RGB555 exatas, por versao."""
    rgb, out = [], []
    for v in range(lab.shape[1] // 3):
        c, cl = rq.snap555(lab[:, v * 3:v * 3 + 3])
        rgb.append(c)
        out.append(cl)
    return np.stack(rgb), np.concatenate(out, 1).astype(np.float32)


def design_palettes(tiles, weight, starts=5, rounds=8):
    """Tiles (N,64,3v) -> (npal, 15, 3v) lab e (npal, v, 15, 3) rgb."""
    nd = tiles.shape[2]
    scale = np.tile([1, CHROMA, CHROMA], nd // 3).astype(np.float32)
    x = tiles * scale
    flat = x.reshape(-1, nd)
    vivid = np.hypot(tiles[:, :, 1::3], tiles[:, :, 2::3]).mean((1, 2))
    weight = weight * (1 + VIVID * np.clip((vivid - .08) / .06, 0, 1))
    best = None
    for start in range(starts):
        rng = np.random.default_rng(start)
        # media e desvio: separa tiles pela cor e pelo contraste
        feat = np.concatenate([x.mean(1), x.std(1)], 1)
        grp = dist(feat, kmeans(feat, len(BG_PALS), rng)).argmin(1)
        err = np.zeros(len(x))
        for _ in range(rounds):
            lab, rgb = [], []
            for p in range(len(BG_PALS)):
                own = np.flatnonzero(grp == p)
                if not len(own):
                    own = np.argsort(-err)[:64]
                w = np.repeat(weight[own], 64).astype(float)
                pts = x[own].reshape(-1, nd)
                pts = pts[rng.choice(len(pts), 16000, p=w / w.sum())]
                c, cl = snap(kmeans(pts, NCOL, rng) / scale)
                rgb.append(c)
                lab.append(cl)
            e = np.stack([dist(flat, cl * scale).min(1).reshape(-1, 64)
                          .sum(1) for cl in lab], 1)
            grp, err = e.argmin(1), e.min(1)
            tot = float((err * weight).sum())
            if best is None or tot < best[0]:
                best = (tot, np.stack(lab), np.stack(rgb))
    return best[1], best[2]


# ------------------------------------------------------------ animacao --
def pick_cells(motion, room):
    """Celulas que animam, sem passar de `room` em nenhuma janela.

    Corta primeiro as de menor movimento; assim um elenco grande perde os
    pixels que quase nao mudam, e nao um personagem inteiro."""
    mask = np.zeros_like(motion, bool)
    use = np.zeros(COLS, int)           # animadas por coluna
    for i in np.argsort(-motion, axis=None, kind="stable"):
        ty, tx = divmod(int(i), COLS)
        if motion[ty, tx] <= NOISE:
            break
        use[tx] += 1
        lo = max(0, tx - WIN + 1)
        if max(use[a:a + WIN].sum() for a in range(lo, tx + 1)) > room:
            use[tx] -= 1
        else:
            mask[ty, tx] = True
    return mask


# ---------------------------------------------------------- intervalos --
def spans(cols):
    """Colunas em que um tile aparece -> intervalos [a, b] que o mantem na
    VRAM (um buraco menor que a janela nao o derruba)."""
    out = []
    for c in sorted(cols):
        if out and c - out[-1][1] < WIN:
            out[-1][1] = c
        else:
            out.append([c, c])
    return out


def live(a, b):
    """Primeira e ultima posicao da janela em que [a, b] esta carregado."""
    return max(0, a - WIN + 1), min(COLS - WIN, b)


def usage(objs):
    """objs [(a, b, n)] -> tiles usados em cada posicao da janela."""
    use = np.zeros(COLS - WIN + 1, int)
    for a, b, n in objs:
        lo, hi = live(a, b)
        use[lo:hi + 1] += n
    return use


FLIP = rq.PERM                          # (4, 64): nada, H, V, HV


def canon(px):
    """Indices (64,) -> (chave igual para as 4 viradas, virada)."""
    k = [px[FLIP[f]].tobytes() for f in range(4)]
    f = min(range(4), key=lambda i: k[i])
    return k[f], f                      # px[FLIP[f]] = chave; vale ida e volta


def tile4bpp(px):
    """64 indices 0..15 -> 32 bytes."""
    px = np.asarray(px, np.uint8).reshape(8, 8)
    pl = [np.packbits((px >> b) & 1, axis=1)[:, 0] for b in range(4)]
    return (np.stack([pl[0], pl[1]], 1).tobytes()
            + np.stack([pl[2], pl[3]], 1).tobytes())


def merge(tiles, cells, src, pal_lab, fixed, cap):
    """Funde tiles ate nenhuma janela passar de cap[posicao].

    tiles: chave -> indices; cells: (ty,tx) -> [chave, virada, paleta]."""
    merged = 0
    while True:
        cols = {}
        for (_ty, tx), (k, _f, _p) in cells.items():
            cols.setdefault(k, set()).add(tx)
        objs = [(a, b, 1) for c in cols.values() for a, b in spans(c)]
        over = usage(objs) + fixed - cap
        at = int(over.argmax())
        if over[at] <= 0:
            return merged
        inside = [k for k, c in cols.items()
                  if any(at <= x < at + WIN for x in c)
                  or any(lo <= at <= hi for lo, hi in
                         (live(a, b) for a, b in spans(c)))]
        # candidatos: todo tile da janela, nas 4 viradas e 4 paletas
        px = np.stack([tiles[k] for k in inside])
        cand = np.concatenate([pal_lab[p][px[:, FLIP[f]]].reshape(len(px), -1)
                               for f in range(4)
                               for p in range(len(BG_PALS))])
        owner = {k: i for i, k in enumerate(inside)}
        own, users = [], {}
        for c, (k, f, p) in cells.items():
            if k in owner:
                users.setdefault(k, []).append(c)
        cost = np.zeros((len(inside), len(inside)), np.float32)
        how = {}
        for k, cs in users.items():
            i = owner[k]
            s = np.stack([src[c] for c in cs]).reshape(len(cs), -1)
            d = dist(s, cand).reshape(len(cs), -1, len(inside))
            how[i] = (cs, d.argmin(1))
            m = d.min(1)
            cost[i] = m.sum(0) - m[:, i].sum()
        np.fill_diagonal(cost, np.inf)
        busy, left = set(), int(over[at])
        for i, j in zip(*np.unravel_index(np.argsort(cost, axis=None)[:20000],
                                          cost.shape)):
            if left <= 0:
                break
            if i in busy or j in busy:
                continue
            cs, best = how[i]
            for n, c in enumerate(cs):
                f, p = divmod(int(best[n, j]), len(BG_PALS))
                cells[c] = [inside[j], f, p]
            busy |= {i, j}
            left -= 1
            merged += 1


# ------------------------------------------------------------- alocacao --
def allocate(statics, clips):
    """Um lugar fixo na VRAM por objeto, durante o seu intervalo.

    Os clipes (blocos contiguos) entram primeiro; os fixos completam da
    esquerda para a direita, preferindo trechos seguidos para as cargas
    virarem poucas transferencias.  -> (slots dos clipes, slots dos fixos)
    ou None se nao couber."""
    npos = COLS - WIN + 1
    grid = np.zeros((len(SLOTS), npos), bool)       # ocupado
    pos_c = []
    for a, b, n in clips:
        lo, hi = live(a, b)
        free = ~grid[:, lo:hi + 1].any(1)
        for s in range(len(SLOTS) - n + 1):
            if free[s:s + n].all() and SLOTS[s + n - 1] - SLOTS[s] == n - 1:
                break
        else:
            return None
        grid[s:s + n, lo:hi + 1] = True
        pos_c.append(s)
    pos_s = [None] * len(statics)
    byc = {}
    for i, (a, _b) in enumerate(statics):
        byc.setdefault(a, []).append(i)
    # colunas da primeira janela disputam a mesma posicao 0: a ordem basta
    for a in sorted(byc):
        todo = sorted(byc[a], key=lambda i: (-statics[i][1], i))
        while todo:
            lo, hi = live(*statics[todo[0]])
            free = np.flatnonzero(~grid[:, lo:hi + 1].any(1))
            if not len(free):
                return None
            # trechos seguidos; o menor que comporte todos, senao o maior
            cut = np.flatnonzero((np.diff(free) != 1)
                                 | (free[:-1] == 511)) + 1
            runs = np.split(free, cut)
            fit = [r for r in runs if len(r) >= len(todo)]
            run = min(fit, key=len) if fit else max(runs, key=len)
            for s in run[:len(todo)].tolist():
                i = todo.pop(0)
                lo, hi = live(*statics[i])
                grid[s, lo:hi + 1] = True
                pos_s[i] = s
    return pos_c, pos_s


# ---------------------------------------------------------------- stage --
def build(name, period, gif=None):
    names = [name] + ([TWIN[name]] if name in TWIN else [])
    frames = [load_frames(n) for n in names]
    t = np.concatenate([to_tiles(f) for f in frames], -1)   # (R,C,8,64,3v)
    nv = len(names)
    motion = np.sqrt(((t - t[:, :, :1]) ** 2).sum(-1).mean(-1) / nv).max(2)
    moving = int((motion > NOISE).sum())
    mask = pick_cells(motion, anim_room(period))

    # Paletas: todos os tiles fixos e, dos animados, a pose 0 e a mais longe.
    seen = {}
    for ty in range(ROWS):
        for tx in range(COLS):
            use = {0}
            if mask[ty, tx]:
                d = ((t[ty, tx] - t[ty, tx, 0]) ** 2).sum((1, 2))
                use.add(int(d.argmax()))
            for f in use:
                k = t[ty, tx, f].tobytes()
                seen.setdefault(k, [t[ty, tx, f], 0])[1] += 1
    pal_lab, pal_rgb = design_palettes(
        np.stack([v[0] for v in seen.values()]),
        np.array([v[1] for v in seen.values()], np.float32))

    # Indices: cada tile na sua melhor paleta (a mesma nas 8 poses).
    def index(tiles):
        d = np.stack([dist(tiles.reshape(-1, 3 * nv), pal_lab[p])
                      for p in range(len(BG_PALS))])
        p = int(d.min(2).sum(1).argmin())
        return p, d[p].argmin(1).astype(np.uint8).reshape(len(tiles), 64)
    tiles, cells, src, acells = {}, {}, {}, {}
    for ty in range(ROWS):
        for tx in range(COLS):
            if mask[ty, tx]:
                p, px = index(t[ty, tx])
                if (px != px[0]).any():
                    acells[ty, tx] = (px.tobytes(), p)
                    continue
            p, px = index(t[ty, tx, :1])
            k, f = canon(px[0])
            tiles[k] = np.frombuffer(k, np.uint8)
            cells[ty, tx] = [k, f, p]
            src[ty, tx] = t[ty, tx, 0]

    # Clipes: tiles animados distintos, em blocos de colunas vizinhas.
    where = {}
    for (ty, tx), (k, _p) in acells.items():
        where.setdefault(k, set()).add(tx)
    groups = []
    for k in sorted(where, key=lambda k: (min(where[k]), max(where[k]), k)):
        a, b = min(where[k]), max(where[k])
        for g in groups:
            lo, hi = min(g[0], a), max(g[1], b)
            if len(g[2]) < CLIP and (hi - lo < CLIP_SPAN
                                     or (lo, hi) == (g[0], g[1])):
                g[0], g[1] = lo, hi
                g[2].append(k)
                break
        else:
            groups.append([a, b, [k]])
    clip_objs = [(a, b, len(ks)) for a, b, ks in groups]
    fixed = usage(clip_objs)

    before = len(tiles)
    slack, merged = 0, 0
    while True:
        cap = np.full(COLS - WIN + 1, len(SLOTS) - slack)
        merged += merge(tiles, cells, src, pal_lab, fixed, cap)
        cols = {}
        for (_ty, tx), (k, _f, _p) in cells.items():
            cols.setdefault(k, set()).add(tx)
        objs = [(k, a, b) for k in cols for a, b in spans(cols[k])]
        got = allocate([(a, b) for _k, a, b in objs], clip_objs)
        if got:
            break
        slack += 4
    pos_c, pos_s = got

    # Ordem dos tiles na ROM: a das cargas da esquerda para a direita.
    order = sorted(range(len(objs)), key=lambda i: (objs[i][1], pos_s[i]))
    rom, chr_b, slot_at = {}, bytearray(), {}
    for i in order:
        k, a, b = objs[i]
        if k not in rom:
            rom[k] = len(chr_b) // 32
            chr_b += tile4bpp(np.frombuffer(k, np.uint8) + 1)
        for tx in cols[k]:
            if a <= tx <= b:
                slot_at[k, tx] = SLOTS[pos_s[i]]

    def runs(which):
        """Cargas [tile da VRAM, tile da ROM, quantos] por coluna."""
        out = []
        for c in range(COLS):
            r = []
            for i in sorted((i for i in order if objs[i][which] == c),
                            key=lambda i: pos_s[i]):
                v, m = SLOTS[pos_s[i]], rom[objs[i][0]]
                if (r and r[-1][0] + r[-1][2] == v and r[-1][1] + r[-1][2] == m
                        and m % CHUNK):
                    r[-1][2] += 1
                else:
                    r.append([v, m, 1])
            out.append(r)
        return out

    right, left = runs(1), runs(2)
    anim_b, clips = bytearray(), []
    a_slot = {}
    for (a, b, ks), s in zip(groups, pos_c):
        px = np.stack([np.frombuffer(k, np.uint8).reshape(NF, 64)
                       for k in ks])            # (tile, pose, 64)
        poses, first = [], {}
        for f in range(NF):
            raw = b"".join(tile4bpp(q + 1) for q in px[:, f])
            if raw not in first:
                first[raw] = len(anim_b) // 32
                anim_b += raw
            poses.append(first[raw])
        clips.append({"slot": SLOTS[s], "tiles": len(ks), "cols": [a, b],
                      "poses": poses})
        for i, k in enumerate(ks):
            a_slot[k] = SLOTS[s] + i

    grid = np.zeros((ROWS, COLS), np.uint16)
    for (ty, tx), (k, f, p) in cells.items():
        grid[ty, tx] = (slot_at[k, tx] | BG_PALS[p] << 10
                        | (0x4000 if f & 1 else 0) | (0x8000 if f & 2 else 0))
    for (ty, tx), (k, p) in acells.items():
        grid[ty, tx] = a_slot[k] | BG_PALS[p] << 10

    os.makedirs(OUT, exist_ok=True)
    data = {"period": period, "map": grid.T.tolist(), "right": right,
            "left": left, "clips": clips}
    for v, n in enumerate(names):
        pal = b""
        for p in range(len(BG_PALS)):
            c = pal_rgb[p][v].astype(int) >> 3
            pal += np.array([0] + [int(r | g << 5 | b << 10)
                                   for r, g, b in c], "<u2").tobytes()
        put(n + ".pal", pal)
        meta = {"tiles": name} if v else data
        put(n + ".json", (json.dumps(meta, separators=(",", ":"))
                          + "\n").encode())
    put(name + ".chr", bytes(chr_b))
    put(name + ".anim.chr", bytes(anim_b))

    # Conferencia feita a partir dos arquivos, passando por todas as janelas.
    for v, n in enumerate(names):
        shown = np.stack([render(n, f) for f in range(NF)])
        Image.fromarray(shown[0]).save(os.path.join(OUT, n + ".png"),
                                       optimize=True)
        e = np.sqrt(((rq.srgb_to_oklab(shown) - rq.srgb_to_oklab(frames[v]))
                     ** 2).sum(-1).mean((1, 2)))
        if gif:
            os.makedirs(gif, exist_ok=True)
            both = [Image.fromarray(np.concatenate([a, b]))
                    for a, b in zip(frames[v], shown)]
            both[0].save(os.path.join(gif, n + ".png"))
            both[0].save(os.path.join(gif, n + ".gif"), loop=0,
                         save_all=True, append_images=both[1:],
                         duration=round(period * 1000 / 60))
        kb = [64 + 32 * sum(r[2] for r in c) for c in right + left]
        nr = [len(c) for c in right + left]
        print(f"{n}: {before} tiles, {merged} fundidos -> "
              f"{len(chr_b) // 32}; janela {int((usage([(a, b, 1) for _k, a, b in objs]) + fixed).max())}"
              f"/{len(SLOTS)}; anima {len(acells)} de {moving} celulas em "
              f"{len(clips)} clipes ({len(anim_b) // 1024} KiB, ate "
              f"{int(fixed.max())} por janela); coluna {np.mean(kb):.0f} B "
              f"(max {max(kb)}) em {np.mean(nr):.1f} trechos (max {max(nr)});"
              f" erro OKLab {e[0]:.4f} (max {e.max():.4f})", flush=True)


def objects(meta):
    """Tiles fixos de um pacote: [vram, rom, 1a coluna, ultima coluna]."""
    out = []
    for a, r in enumerate(meta["right"]):
        for v, m, n in r:
            for i in range(n):
                b = next(b for b in range(a, COLS)
                         if any(w <= v + i < w + k and v - w == m - o
                                for w, o, k in meta["left"][b]))
                out.append([v + i, m + i, a, b])
    return out


def build_npc(name):
    """Variantes do pacote pronto sem os NPCs de NPC[name].

    Paletas, mapa, lugares na VRAM e tiles da ROM continuam os do pacote; so
    as celulas em que o NPC aparecia mudam.  Elas ocupam os lugares que os
    tiles e clipes dele deixam vagos."""
    base, chr0, anim0, _pal = load(name)
    names = [name, TWIN[name]]
    lab = []
    for n in names:
        p = np.frombuffer(load(n)[3], "<u2").reshape(len(BG_PALS), 16)[:, 1:]
        rgb = np.round(np.stack([p & 31, p >> 5 & 31, p >> 10 & 31], -1)
                       * 255 / 31).astype(np.uint8)
        lab.append(rq.srgb_to_oklab(rgb))
    pal_lab = np.concatenate(lab, -1).astype(np.float32)
    old = np.concatenate([to_tiles(load_frames(n)) for n in names], -1)
    new = np.concatenate([to_tiles(load_frames(n + ".npc")) for n in names],
                         -1)
    motion = np.sqrt(((new - new[:, :, :1]) ** 2).sum(-1).mean(-1)
                     / len(names)).max(2)
    chr_b, anim_b = bytearray(), bytearray()
    rom = {chr0[i:i + 32]: i // 32 for i in range(0, len(chr0), 32)}
    poses0 = {}                         # 8 poses de um tile animado -> lugar

    def raw(clip, i, f):
        at = (clip["poses"][f] + i) * 32
        return (anim0 + bytes(anim_b))[at:at + 32]
    for k in base["clips"]:
        for i in range(k["tiles"]):
            key = b"".join(raw(k, i, f) for f in range(NF))
            poses0.setdefault(key, []).append((k, i))

    def index(tiles):
        d = np.stack([dist(tiles.reshape(-1, tiles.shape[-1]), q)
                      for q in pal_lab])
        p = int(d.min(2).sum(1).argmin())
        return p, d[p].argmin(1).astype(np.uint8).reshape(len(tiles), 64)

    out = {}
    for variant in VARIANTS:
        gone = list(NPC[name]) if variant == "both" else [variant]
        diff = np.zeros((ROWS, COLS), bool)
        for g in gone:
            a, b = NPC[name][g]
            c = slice(a // 8, -(-b // 8))
            diff[:, c] = (old[:, c] != new[:, c]).any((2, 3, 4))
        grid = np.array(base["map"], np.int64)          # (coluna, linha)
        objs = objects(base)
        taken = ~diff.T                                 # celulas mantidas
        # o que as celulas mantidas ainda usam
        keep = []
        for v, m, a, b in objs:
            hit = np.flatnonzero(((grid[a:b + 1] & 1023 == v)
                                  & taken[a:b + 1]).any(1))
            if len(hit):
                keep.append([v, m, a + int(hit[0]), a + int(hit[-1])])
        clips, spare = [], []           # spare: lugares vagos num clipe
        for k in base["clips"]:
            a, b = k["cols"]
            w = np.where(taken[a:b + 1], grid[a:b + 1] & 1023, -1)
            dead = [i for i in range(k["tiles"])
                    if not (w == k["slot"] + i).any()]
            if len(dead) < k["tiles"]:
                k = dict(k, new={})
                clips.append(k)
                spare += [(k, i) for i in dead]
        # celulas novas: animadas (como as vizinhas) ou fixas
        anims, fixed = {}, {}
        for ty, tx in np.argwhere(diff).tolist():
            if motion[ty, tx] > NOISE:
                p, px = index(new[ty, tx])
                if (px != px[0]).any():
                    key = b"".join(tile4bpp(q + 1) for q in px)
                    anims.setdefault(key, []).append((ty, tx, p))
                    continue
            p, px = index(new[ty, tx, :1])
            k, f = canon(px[0])
            fixed.setdefault(tile4bpp(np.frombuffer(k, np.uint8) + 1),
                             []).append((ty, tx, p, f))
        fresh = []
        for key, cs in anims.items():
            for k, i in poses0.get(key, []):
                if any(c["slot"] == k["slot"] and c["cols"] == k["cols"]
                       and (c, i) not in spare for c in clips) \
                        and all(k["cols"][0] <= tx <= k["cols"][1]
                                for _y, tx, _p in cs):
                    for ty, tx, p in cs:
                        grid[tx, ty] = k["slot"] + i | BG_PALS[p] << 10
                    break
            else:
                fresh.append(key)
        busy = np.zeros((1024, COLS - WIN + 1), bool)
        busy[np.setdiff1d(np.arange(1024), SLOTS)] = True
        for v, _m, a, b in keep:
            lo, hi = live(a, b)
            busy[v, lo:hi + 1] = True
        for k in clips:
            lo, hi = live(*k["cols"])
            busy[k["slot"]:k["slot"] + k["tiles"], lo:hi + 1] = True

        def room(a, b):
            lo, hi = live(a, b)
            free = np.flatnonzero(~busy[:, lo:hi + 1].any(1))
            if len(free):
                busy[free[0], lo:hi + 1] = True
                return int(free[0])

        def inside(key, a, b):
            """Um tile (8 poses) num lugar vago de clipe -> VRAM."""
            k, i = next((k, i) for k, i in spare
                        if k["cols"][0] <= a and b <= k["cols"][1])
            spare.remove((k, i))
            k["new"][i] = key
            return k["slot"] + i
        for key in fresh:
            cols = [tx for _y, tx, _p in anims[key]]
            v = inside(key, min(cols), max(cols))
            for ty, tx, p in anims[key]:
                grid[tx, ty] = v | BG_PALS[p] << 10
        for key, cs in sorted(fixed.items(), key=lambda kv: kv[1][0][1]):
            a, b = min(c[1] for c in cs), max(c[1] for c in cs)
            m = rom.get(key)
            s = next((v for v, o, x, y in keep
                      if o == m and x <= a and b <= y), None)
            if s is None:
                s = room(a, b)
                if s is None:
                    s = inside(key * NF, a, b)
                else:
                    if m is None:
                        m = rom[key] = (len(chr0) + len(chr_b)) // 32
                        chr_b += key
                    keep.append([s, m, a, b])
            for ty, tx, p, f in cs:
                grid[tx, ty] = (s | BG_PALS[p] << 10
                                | (0x4000 if f & 1 else 0)
                                | (0x8000 if f & 2 else 0))
        for k in clips:                 # poses dos clipes que mudaram
            got, poses = k.pop("new"), []
            for f in range(NF if got else 0):
                data = b"".join(got[i][f * 32:f * 32 + 32] if i in got
                                else raw(k, i, f) for i in range(k["tiles"]))
                pool = anim0 + bytes(anim_b)
                hit = next((i for i in range(0, len(pool), 32)
                            if pool.startswith(data, i)), None)
                if hit is None:
                    hit = len(pool)
                    anim_b += data
                poses.append(hit // 32)
            k["poses"] = poses or k["poses"]
        sides = []
        for end in (2, 3):
            lists = [[] for _ in range(COLS)]
            for o in sorted(keep):
                r = lists[o[end]]
                if (r and r[-1][0] + r[-1][2] == o[0]
                        and r[-1][1] + r[-1][2] == o[1] and o[1] % CHUNK):
                    r[-1][2] += 1
                else:
                    r.append([o[0], o[1], 1])
            sides.append(lists)
        out[variant] = {"period": base["period"], "map": grid.tolist(),
                        "right": sides[0], "left": sides[1], "clips": clips}
        load_now = usage([(*k["cols"], k["tiles"]) for k in clips]).max()
        print(f"{name} sem {variant}: {int(diff.sum())} celulas, "
              f"{len(fixed)} tiles fixos, {len(anims)} animados, "
              f"ate {int(load_now)} por janela", flush=True)
    put(name + ".npc.json", (json.dumps(out, separators=(",", ":"))
                             + "\n").encode())
    put(name + ".npc.chr", bytes(chr_b))
    put(name + ".npc.anim.chr", bytes(anim_b))
    print(f"{name}: {len(chr_b) // 32} tiles fixos e {len(anim_b) // 32} "
          "animados a mais")
    for variant in VARIANTS:            # percorre todas as janelas
        for n, v in zip(names, range(2)):
            for f in range(NF):
                got, was = render(n, f, variant), render(n, f)
                cols = np.flatnonzero((got != was).any((0, 2)))
                gone = NPC[name] if variant == "both" else [variant]
                assert all(any(NPC[name][g][0] // 8 * 8 <= x
                               < NPC[name][g][1] + 7 for g in gone)
                           for x in cols), (variant, n, f)


def put(fname, data):
    with open(os.path.join(OUT, fname), "wb") as fh:
        fh.write(data)


def stage_art(name):
    """Nome do pacote que tem os tiles deste cenario."""
    return next((a for a, b in TWIN.items() if b == name), name)


def load(name, npc=None):
    """-> (json, chr, anim, pal) do pacote, resolvendo o par da mesma arte.

    npc: variante de VARIANTS (sem aquele NPC)."""
    def rd(n, ext):
        with open(os.path.join(OUT, n + ext), "rb") as fh:
            return fh.read()
    meta = json.loads(rd(name, ".json"))
    base = meta.get("tiles", name)
    if base != name:
        meta = json.loads(rd(base, ".json"))
    chr_b, anim_b = rd(base, ".chr"), rd(base, ".anim.chr")
    if npc:
        meta = json.loads(rd(base, ".npc.json"))[npc]
        chr_b += rd(base, ".npc.chr")
        anim_b += rd(base, ".npc.anim.chr")
    return meta, chr_b, anim_b, rd(name, ".pal")


class Vram:
    """O anel de colunas, como o motor o mantem: serve de conferencia aqui e
    de gabarito para tools/test_stages_n64_headless.py."""

    def __init__(self, name, start=0, npc=None):
        self.meta, self.chr, self.anim, self.pal = load(name, npc)
        self.v = np.zeros((1024, 32), np.uint8)
        self.first = -WIN
        for _ in range(start + WIN):
            self.step(1)

    def clip(self, c, pose):
        n, src = c["tiles"], c["poses"][pose] * 32
        self.v[c["slot"]:c["slot"] + n] = np.frombuffer(
            self.anim[src:src + n * 32], np.uint8).reshape(n, 32)

    def step(self, d, pose=0):
        """Anda uma coluna; carrega a que entrou (se existir)."""
        self.first += d
        c = self.first + WIN - 1 if d > 0 else self.first
        if not 0 <= c < COLS:
            return
        for v, m, n in self.meta["right" if d > 0 else "left"][c]:
            self.v[v:v + n] = np.frombuffer(
                self.chr[m * 32:(m + n) * 32], np.uint8).reshape(n, 32)
        for k in self.meta["clips"]:
            if k["cols"][0 if d > 0 else 1] == c:
                self.clip(k, pose)

    def column(self, c, pose):
        for k in self.meta["clips"]:
            if k["cols"][0] <= c <= k["cols"][1]:
                self.clip(k, pose)
        w = np.array(self.meta["map"][c])
        bits = np.unpackbits(self.v[w & 1023], axis=1).reshape(ROWS, 32, 8)
        px = (bits[:, 0:16:2] | bits[:, 1:16:2] << 1
              | bits[:, 16:32:2] << 2 | bits[:, 17:32:2] << 3)
        px = np.where((w & 0x4000)[:, None, None] > 0, px[:, :, ::-1], px)
        px = np.where((w & 0x8000)[:, None, None] > 0, px[:, ::-1], px)
        pal = np.array([BG_PALS.index(int(p)) for p in w >> 10 & 7])
        return px, pal


def render(name, pose, npc=None):
    """Decodifica o pacote pelas janelas, indo e voltando -> 176x768x3."""
    s = Vram(name, npc=npc)
    pal = np.frombuffer(s.pal, "<u2").reshape(len(BG_PALS), 16)
    rgb = np.stack([pal & 31, pal >> 5 & 31, pal >> 10 & 31], -1)
    rgb = np.round(rgb * 255 / 31).astype(np.uint8)
    out = []
    for back in (False, True):
        img = np.zeros((ROWS * 8, COLS * 8, 3), np.uint8)
        while True:
            for c in range(s.first, s.first + WIN):
                px, p = s.column(c, pose)
                img[:, c * 8:c * 8 + 8] = \
                    rgb[p[:, None, None], px].reshape(-1, 8, 3)
            if s.first == (0 if back else COLS - WIN):
                break
            s.step(-1 if back else 1, pose)
            # a coluna que entrou nao pode estragar as que ja estavam
            for c in range(s.first, s.first + WIN):
                px, p = s.column(c, pose)
                new = rgb[p[:, None, None], px].reshape(-1, 8, 3)
                old = img[:, c * 8:c * 8 + 8]
                assert not old.any() or (new == old).all(), (name, c)
        out.append(img)
    assert (out[0] == out[1]).all(), name
    return out[0]


def main():
    import multiprocessing as mp
    args = sys.argv[1:]
    if args == ["--npc"]:
        for n in NPC:
            build_npc(n)
        return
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
    todo = [n for n in (args or meta) if n not in TWIN.values()]
    t0 = time.time()
    with mp.get_context("spawn").Pool(min(jobs, len(todo))) as pool:
        for r in [pool.apply_async(build, (n, meta[n]["period"], gif))
                  for n in todo]:
            r.get()
    for n in NPC:
        if n in todo:
            build_npc(n)
    print(f"{len(todo)} pacotes em {time.time() - t0:.0f} s")


if __name__ == "__main__":
    # Um processo por pacote ja ocupa os nucleos; sem isto o BLAS abriria
    # uma equipe de threads em cada um.
    os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
    main()
