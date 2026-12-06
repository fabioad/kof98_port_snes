#!/usr/bin/env python3
"""Roupa da Sakura no estilo SFV (uniforme com colete), mantendo corpo/rosto.

Referências: assets/sakura_sf5/Img_sfv_sakura.webp e sakura_sfv.jpg.

Os quadros do corpo (grupos < 6000 com a paleta compartilhada) usam só 15
cores, então a roupa é refeita por regiões, quadro a quadro, sobre os índices
existentes:

  * saia azul -> preta-arroxeada (troca de paleta dos índices 13-15);
  * blusa: tronco perto da cintura vira colete preto com debrum rosa; mangas,
    ombros e gola continuam brancos (competição geodésica cintura x braço);
  * barriga exposta e ponta do lenço perto da cintura entram no colete;
  * lenço amarelo -> rosa (índice 9 passa a ser rosa e serve também para o
    debrum do colete e a listra da meia);
  * tênis vermelho + meia branca -> bota marrom (rampa 4/5 da pele);
  * meia preta até meia-canela com listra rosa, crescendo da bota pela perna;
  * faixa da cabeça e fitas (traços finos de 2-3 px) -> vermelho.

Pele, cabelo, rosto, pulseiras/luvas, contornos e transparência ficam
intactos: nenhum pixel opaco vira transparente e vice-versa.

Uso:
  python3 tools/sfv_outfit.py preview   # só prévias em output/ e PNGs
  python3 tools/sfv_outfit.py apply     # grava Sakura.sff, Sakura_classic.sff
                                        # e act/act01.act

`apply` sempre parte de backups/Sakura.pre-sfv-outfit.sff (criado na
primeira execução), então pode ser repetido depois de ajustar parâmetros.
"""
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from sff_reader import Sff, _pcx_decode  # noqa: E402

SFF = ROOT / 'Sakura.sff'
CLASSIC = ROOT / 'Sakura_classic.sff'   # roupa KOF98 (L+R na seleção)
ACT = ROOT / 'act/act01.act'          # Pal.Defaults = 4 -> act01
BACKUP = ROOT / 'backups/Sakura.pre-sfv-outfit.sff'
ACT_BACKUP = ROOT / 'backups/act01.pre-sfv-outfit.act'
OUT = ROOT / 'output'
PNG_OUT = ROOT.parents[1] / 'sakura_sf5/sakura_sfv'

K4 = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)
K8 = np.ones((3, 3), bool)

# índices da paleta compartilhada (KOF98)
SKIN = [1, 2, 3, 4, 5]        # pele; 4/5 também cabelo e sombra do lenço
RED = [6, 7, 8]               # pulseiras, tênis, faixa vermelha da gola
WH = [10, 11, 12]             # blusa, meias, sola, faixa da cabeça
BL = [13, 14]                 # saia (e sombra da blusa/tênis); 15 = contorno

NEWPAL = {
    9: (240, 112, 160),       # rosa: lenço, debrum do colete, listra da meia
    13: (72, 64, 84),         # rampa preta-arroxeada: colete, saia, meias
    14: (38, 32, 50),
    15: (12, 10, 20),
}

SOCK_D = 7                    # altura da meia acima da bota (px geodésicos)
BELLY_MAX = 90                # maior mancha de pele tratada como barriga
VEST_REACH = 6                # sementes do colete: blusa até 6 px da saia
VEST_BIAS = 0
VEST_R = 10                   # colete só até 10 px da cintura
SCARF_TUCK = 7                # lenço a até 7 px da cintura entra no colete
YEL_PEN = 1
FOOT_WHITE_MAX = 120
BAND_MIN = 6
BAND_GROW = 5
BAND_YEL = 3
BAND_WAIST = 10
SOCKFOOT_ANYWHERE = {183}     # provocação em que o tênis voa (pé erguido)


def isin(a, v):
    return np.isin(a, v)


def nb(m, k=K4):
    return ndi.binary_dilation(m, k) & ~m


def comp_iter(mask, k=K4):
    lab, n = ndi.label(mask, k)
    for i in range(1, n + 1):
        yield lab == i


def geodesic(region, seeds, maxd=10 ** 6, k=K8):
    """Distância BFS dentro de region a partir de seeds (-1 = inalcançável)."""
    dist = np.full(region.shape, -1, np.int32)
    cur = seeds & region
    dist[cur] = 0
    d = 0
    while cur.any() and d < maxd:
        d += 1
        nxt = ndi.binary_dilation(cur, k) & region & (dist < 0)
        dist[nxt] = d
        cur = nxt
    return dist


def classify(a, group=None):
    skin = isin(a, SKIN)
    red = isin(a, RED)
    wh = isin(a, WH)
    bl = isin(a, BL)
    yel = a == 9

    # saia: componentes azuis que não são sombra de blusa/tênis
    skirt = np.zeros_like(skin)
    for m in comp_iter(bl):
        r = nb(m)
        if m.sum() >= 6 and (wh & r).sum() + (red & r).sum() <= 0.2 * r.sum():
            skirt |= m

    # candidatas a meia/sola: peças claras pequenas longe do lenço e da saia
    light = wh | (bl & ~skirt)
    fw = np.zeros_like(skin)
    for m in comp_iter(light):
        if m.sum() <= FOOT_WHITE_MAX and not (nb(m) & (yel | skirt)).any():
            fw |= m

    # tênis: vermelho cercado de meia/sola, não de pele.  Pulseira encostada
    # no tênis (agachada) é separada por competição geodésica.
    shoe = np.zeros_like(skin)
    for m in comp_iter(red):
        r = nb(m)
        if (r & yel).any() or m.sum() < 4:
            continue
        ns = (skin & r).sum()
        if (fw & r).sum() == 0:
            continue
        if (light & r).sum() >= 3 * ns:
            shoe |= m
            continue
        df = geodesic(m, m & ndi.binary_dilation(fw, K4))
        dsk = geodesic(m, m & ndi.binary_dilation(skin, K4))
        df = np.where(df < 0, 10 ** 6, df)
        dsk = np.where(dsk < 0, 10 ** 6, dsk)
        part = m & (df < dsk)
        low = part.any() and np.nonzero(part)[0].mean() > 0.6 * a.shape[0]
        if low and part.sum() >= 0.25 * m.sum() and part.sum() >= 8:
            shoe |= part
    # pé = tênis + peças claras encostadas (meia, sola, cadarço, sombra)
    foot = shoe.copy()
    for _ in range(3):
        grow = np.zeros_like(foot)
        for m in comp_iter(light & ~foot):
            if (nb(m) & foot).any() and m.sum() <= FOOT_WHITE_MAX \
                    and not (nb(m) & (yel | skirt)).any():
                grow |= m
        if not grow.any():
            break
        foot |= grow

    # pé só de meia (tênis voou): meia branca na base do quadro, sem tênis
    sockfoot = np.zeros_like(skin)
    H = a.shape[0]
    pieces = list(comp_iter(light & ~foot))
    main_light = max(pieces, key=lambda q: q.sum()) if pieces \
        else np.zeros_like(skin)
    for m in pieces:
        r = nb(m)
        low = np.nonzero(m)[0].mean() > 0.8 * H
        if group in SOCKFOOT_ANYWHERE and not low:
            low = not (ndi.binary_dilation(m, K8, iterations=4)
                       & main_light).any()
        if 12 <= m.sum() <= 200 and low and (r & skin).any() \
                and not (r & (red | yel | skirt)).any():
            sockfoot |= m

    shirt = light & ~foot & ~sockfoot

    # faixa da cabeça + fitas: traços finos longe do lenço e da cintura (os
    # detalhes finos da blusa ficam junto do lenço ou da saia)
    band = np.zeros_like(skin)
    thin = shirt & ~ndi.binary_opening(shirt, np.ones((3, 3), bool))
    near = ndi.binary_dilation(yel, K8, iterations=BAND_YEL) \
        | ndi.binary_dilation(skirt, K8, iterations=BAND_WAIST)
    pieces = list(comp_iter(shirt, K8))
    top = np.nonzero(max(pieces, key=lambda q: q.sum()))[0].min() \
        if pieces else None
    for m in comp_iter(thin, K8):
        if (m & near).any():
            continue
        above = top is not None and np.nonzero(m)[0].max() < top
        if m.sum() >= BAND_MIN or (above and m.sum() >= 3):
            band |= m
    # cresce pelos traços finos conectados (pontas perto da saia, fitas de
    # 3-4 px), nunca sobre o lenço
    if band.any():
        thick = shirt & ~ndi.binary_opening(
            shirt, np.ones((BAND_GROW, BAND_GROW), bool))
        cand = (thin | thick) & ~ndi.binary_dilation(yel, K8)
        band |= ndi.binary_propagation(band, K8, cand)
    for m in comp_iter(shirt & ~band, K8):   # nó e brilhos minúsculos
        if m.sum() <= 3 and (nb(m, K8) & band).any():
            band |= m
    shirt &= ~band
    return dict(skin=skin, red=red, yel=yel, skirt=skirt, shoe=shoe,
                foot=foot, shirt=shirt, band=band, sockfoot=sockfoot)


def paint(o, a, mask, table):
    for s, d in table.items():
        o[mask & (a == s)] = d


def recolor(a, group=None):
    c = classify(a, group)
    o = a.copy()
    skin, shirt, skirt, foot = c['skin'], c['shirt'], c['skirt'], c['foot']
    yel, sf = c['yel'], c['sockfoot']

    # botas
    paint(o, a, foot, {6: 4, 7: 5, 8: 14, 10: 4, 11: 5, 12: 14, 13: 14,
                       14: 15})
    paint(o, a, sf, {10: 13, 11: 14, 12: 14, 13: 15, 14: 15})

    # meias: crescem da bota perna acima, listra rosa perto do topo
    dist = geodesic(skin, nb(foot | sf, K8) & skin, SOCK_D)
    sock = dist >= 0
    paint(o, a, sock, {1: 13, 2: 13, 3: 14, 4: 14, 5: 15})
    o[sock & (dist == SOCK_D - 2)] = 9

    # barriga: manchas pequenas de pele entre blusa/lenço e saia
    belly = np.zeros_like(skin)
    near_sk = ndi.binary_dilation(skirt, K8, iterations=2)
    for m in comp_iter(skin & ~sock):
        ring = ndi.binary_dilation(m, K8, iterations=2) & ~m
        if m.sum() <= BELLY_MAX and (ring & near_sk).any() \
                and (ring & (shirt | yel)).any() \
                and not (ring & (c['red'] | foot)).any():
            belly |= m

    # colete: blusa mais perto da saia do que da pele do braço/lenço
    dsk = ndi.distance_transform_edt(~(skirt | belly))
    big = 10 ** 6

    def gd(seeds, pen=0):
        d = geodesic(shirt, seeds)
        return np.where(d < 0, big, d + pen)

    dv = gd(shirt & (dsk <= VEST_REACH))
    ds = gd(nb(skin & ~sock & ~belly, K4) & shirt
            | nb(c['red'] & ~c['shoe'], K4) & shirt)
    dy = gd(nb(yel, K4) & shirt, YEL_PEN)
    waist = skirt & ndi.binary_dilation(shirt | yel | belly, K8,
                                        iterations=3)
    dw = ndi.distance_transform_edt(~waist) if waist.any() \
        else np.full(a.shape, 1e9)
    vest = shirt & (dv < big) & (dv <= np.minimum(ds, dy) + VEST_BIAS) \
        & (dw <= VEST_R)
    tuck = yel & (dw <= SCARF_TUCK)          # ponta do lenço presa no colete
    belly &= dw <= SCARF_TUCK + 3
    paint(o, a, vest, {10: 13, 11: 13, 12: 14, 13: 14, 14: 15})
    paint(o, a, belly, {1: 13, 2: 13, 3: 13, 4: 14, 5: 15})
    o[tuck] = 13
    o[(vest | belly | tuck) & ndi.binary_dilation(shirt & ~vest, K4)] = 9

    # faixa da cabeça
    paint(o, a, c['band'], {10: 6, 11: 7, 12: 8, 13: 8, 14: 8})
    assert ((o == 0) == (a == 0)).all()
    return o


# ---------------------------------------------------------------- SFF I/O

def records(data):
    count, first = struct.unpack_from('<II', data, 20)
    recs, o = [], first
    for _ in range(count):
        hdr = bytearray(data[o:o + 32])
        size = struct.unpack_from('<I', hdr, 4)[0]
        recs.append([hdr, data[o + 32:o + 32 + size]])
        o = struct.unpack_from('<I', hdr, 0)[0]
    return first, recs


def pcx_encode(header, tail, a):
    h, w = a.shape
    stride = struct.unpack_from('<H', header, 66)[0]
    assert stride >= w
    body = bytearray()
    for y in range(h):
        row = bytes(a[y]) + b'\0' * (stride - w)
        x = 0
        while x < stride:
            v, n = row[x], 1
            while x + n < stride and n < 63 and row[x + n] == v:
                n += 1
            if n > 1 or v >= 192:
                body += bytes((192 | n, v))
            else:
                body.append(v)
            x += n
    return bytes(header) + bytes(body) + tail


def is_body(group):
    return group < 6000 and group not in (9000, 9001)


def convert(data):
    """-> (novo SFF, {registro: ((g, n), antes, depois)}, paleta antiga,
    paleta nova)."""
    first, recs = records(data)
    # paleta compartilhada do corpo = a do quadro 0,0
    cur = p1 = None
    for hdr, body in recs:
        g, n = struct.unpack_from('<HH', hdr, 12)
        if body and hdr[18] == 0:
            assert body[:12] != b'ElecbytePcx\x00'
            cur = _pcx_decode(body)[3]
        if (g, n) == (0, 0):
            p1 = cur
            break
    npal = list(p1)
    for k, v in NEWPAL.items():
        npal[k] = v
    newtail = b'\x0c' + bytes(c for rgb in npal for c in rgb)

    frames = {}
    cur = None
    for idx, rec in enumerate(recs):
        hdr, body = rec
        if not body:
            continue
        g, n = struct.unpack_from('<HH', hdr, 12)
        w, h, pix, pal = _pcx_decode(body)
        if hdr[18] == 0:
            cur = pal
        if cur[:16] != p1[:16]:
            continue
        has_tail = len(body) > 769 and body[-769] == 0x0C
        tail = newtail if has_tail else b''
        pix_end = len(body) - (769 if has_tail else 0)
        if is_body(g):
            a = np.frombuffer(pix, np.uint8).reshape(h, w)
            o = recolor(a, g)
            frames[idx] = ((g, n), a, o)
            rec[1] = pcx_encode(body[:128], tail, o)
        elif has_tail:
            rec[1] = body[:pix_end] + tail
    parts, pos = [bytearray(data[:first])], first
    for i, (hdr, body) in enumerate(recs):
        pos += 32 + len(body)
        struct.pack_into('<II', hdr, 0, 0 if i == len(recs) - 1 else pos,
                         len(body))
        parts += [hdr, body]
    return b''.join(parts), frames, p1[:16], npal[:16]


# ---------------------------------------------------------------- prévias

def rgb(a, pal, bg=(150, 190, 150)):
    lut = np.array(list(pal[:16]) + [(0, 0, 0)] * 240, np.uint8)
    im = lut[a]
    im[a == 0] = bg
    return Image.fromarray(im)


def strip(items, zoom, gap=4):
    W = sum(i.width + gap for i in items)
    H = max(i.height for i in items)
    out = Image.new('RGB', (W, H), (36, 36, 44))
    x = 0
    for i in items:
        out.paste(i, (x, H - i.height))
        x += i.width + gap
    return out.resize((W * zoom, H * zoom), Image.NEAREST)


def contact(frames, pal, path, cols=12):
    items = list(frames.items())
    cw = max(o.shape[1] for _, (_, o) in items) + 4
    rows = [items[i:i + cols] for i in range(0, len(items), cols)]
    rh = [max(o.shape[0] for _, (_, o) in r) + 10 for r in rows]
    out = Image.new('RGB', (cw * cols, sum(rh)), (36, 36, 44))
    d = ImageDraw.Draw(out)
    y = 0
    for r, h in zip(rows, rh):
        for j, ((g, n), (_, o)) in enumerate(r):
            im = rgb(o, pal)
            out.paste(im, (j * cw, y + h - im.height))
            d.text((j * cw + 1, y), f'{g},{n}', fill=(255, 230, 0))
        y += h
    out.save(path)


SHOWCASE = [(0, 0), (20, 2), (210, 3), (240, 2), (410, 3), (1100, 5),
            (183, 7), (800, 2)]


def previews(frames_by_rec, p1, npal):
    frames = {}
    for key, a, o in frames_by_rec.values():
        frames.setdefault(key, (a, o))
    OUT.mkdir(exist_ok=True)
    pairs = []
    for k in SHOWCASE:
        if k in frames:
            a, o = frames[k]
            pairs += [rgb(a, p1), rgb(o, npal)]
    strip(pairs, 3).save(OUT / 'sfv-outfit-antes-depois.png')
    contact(frames, npal, OUT / 'sfv-outfit-todos.png')
    # PNGs indexados com a paleta nova (para edição manual / conferência)
    PNG_OUT.mkdir(parents=True, exist_ok=True)
    flat = [c for rgb_ in npal for c in rgb_] + [0] * (768 - 3 * len(npal))
    for (g, n), (_, o) in frames.items():
        im = Image.fromarray(o, 'P')
        im.putpalette(flat)
        im.save(PNG_OUT / f'{g}_{n}.png', transparency=0)
    stand = [frames[(0, i)][1] for i in range(16) if (0, i) in frames]
    imgs = [rgb(o, npal) for o in stand]
    gif = [im.resize((im.width * 3, im.height * 3), Image.NEAREST)
           for im in imgs]
    gif[0].save(OUT / 'sfv-outfit-stand.gif', save_all=True,
                append_images=gif[1:], duration=67, loop=0)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'preview'
    src = BACKUP if BACKUP.exists() else SFF
    data = src.read_bytes()
    new, frames, p1, npal = convert(data)
    previews(frames, p1, npal)
    print(f'{len(frames)} quadros do corpo convertidos (fonte: {src.name})')
    if mode != 'apply':
        return
    if not BACKUP.exists():
        BACKUP.write_bytes(data)
    SFF.write_bytes(new)
    CLASSIC.write_bytes(data)
    act = bytearray(ACT.read_bytes())
    if not ACT_BACKUP.exists():
        ACT_BACKUP.write_bytes(act)
    act = bytearray(ACT_BACKUP.read_bytes())
    for i, (r, g, b) in NEWPAL.items():          # ACT guarda invertido
        act[(255 - i) * 3:(255 - i) * 3 + 3] = bytes((r, g, b))
    ACT.write_bytes(act)
    # conferência: reler o SFF gravado
    chk = Sff(SFF)
    old = Sff(src)
    assert len(old.sprites) == len(chk.sprites)
    for i, (a, b) in enumerate(zip(old.sprites, chk.sprites)):
        assert (a.group, a.number, a.w, a.h, a.ax, a.ay, a.link) == \
            (b.group, b.number, b.w, b.h, b.ax, b.ay, b.link)
        if not a.pix:
            continue
        if i in frames:
            assert b.pix == frames[i][2].tobytes(), (a.group, a.number)
        else:
            assert b.pix == a.pix, (a.group, a.number)
        if old.palettes[a.palidx][:16] == p1:
            assert chk.palettes[b.palidx][:16] == npal, (a.group, a.number)
        else:
            assert chk.palettes[b.palidx] == old.palettes[a.palidx]
    print(f'gravado {SFF.name}, {CLASSIC.name} e {ACT.relative_to(ROOT)}; '
          f'backups em {BACKUP.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
