# /// script
# requires-python = ">=3.10"
# dependencies = ["torch", "numpy", "pillow", "opencv-python-headless"]
# [tool.uv.sources]
# torch = { index = "cpu" }
# [[tool.uv.index]]
# name = "cpu"
# url = "https://download.pytorch.org/whl/cpu"
# explicit = true
# ///
"""Converte um desenho de outro traço em retrato de ORDER SELECT do KOF'98.

  uv run --script order_style.py treina <retratos/> <modelo.pt> [--passos N] [--fora a,b,c]
  uv run --script order_style.py avalia <retratos/> <modelo.pt> --fora a,b,c
  uv run --script order_style.py gera   <modelo.pt> <desenho.png> <saida.png> [opções]

TREINO: cada retrato vira uma versão "pintada" (sombras achatadas, borrão, ruído
de JPEG, cor deslocada) e a rede aprende o caminho de volta até o sprite: volume
em poucos tons, linha escura e pixel duro.
GERA: separa a figura do fundo, enquadra o busto, reduz à escala dos retratos,
passa pela rede e pinta cada material com tons medidos nos retratos (5 bits por canal).
"""
import argparse
import glob
import os

import cv2
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F
from PIL import Image

LADO = 64


def retratos(pasta, so=None, fora=()):
    r = {}
    for f in sorted(glob.glob(os.path.join(pasta, "*.png"))):
        n = os.path.basename(f)[:-4]
        if n not in fora and (so is None or n in so):
            r[n] = np.asarray(Image.open(f).convert("RGBA"))
    return r


def preenche(rgb, m, voltas=24):
    """Estende as cores da figura para o fundo: a borda não puxa cor de fora."""
    x, w = rgb.astype(np.float32) * m[..., None], m.astype(np.float32)
    x0, w0 = x.copy(), w.copy()
    for _ in range(voltas):
        bx, bw = cv2.blur(x, (3, 3)), cv2.blur(w, (3, 3))
        novo = (w == 0) & (bw > 0)
        x[novo] = bx[novo] / bw[novo][:, None]
        w[novo] = 1
    x[w == 0] = x0[w0 > 0].mean(0)
    return x


def pinta(rgb, m, g, forte=None):
    """Sprite -> 'desenho pintado', com intensidade sorteada."""
    x = preenche(rgb, m)
    base = x.astype(np.uint8)
    for _ in range(int(g.integers(1, 4))):
        base = cv2.bilateralFilter(base, 7, float(g.uniform(40, 90)), 3)
    k = g.uniform(.25, 1) if forte is None else forte
    x = base + k * (x - base)
    s = float(g.uniform(.35, .95))
    x = cv2.GaussianBlur(x, (0, 0), s)
    if g.random() < .7:                                     # passa por outra escala
        h, w = m.shape
        e = g.uniform(.7, 1.6)
        x = cv2.resize(cv2.resize(x, (int(w * e), int(h * e)), interpolation=cv2.INTER_AREA if e < 1 else cv2.INTER_CUBIC),
                       (w, h), interpolation=cv2.INTER_AREA if e > 1 else cv2.INTER_CUBIC)
    med = x[m].mean(0)
    x = (x - med) * g.uniform(.75, 1.1) + med + g.uniform(-12, 22)  # contraste lavado, mais claro
    if g.random() < .6:
        _, b = cv2.imencode(".jpg", np.clip(x, 0, 255).astype(np.uint8), [1, int(g.integers(55, 95))])
        x = cv2.imdecode(b, 1).astype(np.float32)
    return np.clip(x + g.normal(0, g.uniform(0, 4), x.shape), 0, 255)


def tensor(x, m):
    t = np.dstack([x / 127.5 - 1, m.astype(np.float32) * 2 - 1])
    return torch.from_numpy(t.transpose(2, 0, 1).astype(np.float32))


def amostra(R, g):
    a = R[g.integers(len(R))]
    rgb, m = a[..., :3], a[..., 3] > 0
    if g.random() < .5:
        rgb, m = rgb[:, ::-1], m[:, ::-1]
    if g.random() < .5:                                     # roupas de outras cores
        hsv = cv2.cvtColor(rgb.copy(), cv2.COLOR_RGB2HSV).astype(int)
        pele = (hsv[..., 0] < 20) & (hsv[..., 1] > 50) & (hsv[..., 1] < 190) & (hsv[..., 2] > 100)
        hsv[..., 0] = np.where(pele, hsv[..., 0], (hsv[..., 0] + int(g.integers(0, 180))) % 180)
        rgb = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2RGB)
    x, y = pinta(rgb, m, g), preenche(rgb, m)
    h, w = m.shape
    H, W = max(h, LADO), max(w, LADO)
    p = ((H - h, 0), ((W - w) // 2, W - w - (W - w) // 2))
    x, y = (np.pad(v, (*p, (0, 0)), mode="edge") for v in (x, y))
    m = np.pad(m, p)
    i, j = int(g.integers(H - LADO + 1)), int(g.integers(W - LADO + 1))
    s = np.s_[i:i + LADO, j:j + LADO]
    return tensor(x[s], m[s]), tensor(y[s], m[s])


def bloco(a, b):
    return nn.Sequential(nn.Conv2d(a, b, 3, padding=1), nn.GroupNorm(8, b), nn.SiLU(),
                         nn.Conv2d(b, b, 3, padding=1), nn.GroupNorm(8, b), nn.SiLU())


class Rede(nn.Module):
    def __init__(s, c=16):
        super().__init__()
        s.a, s.b, s.c = bloco(4, c), bloco(c, 2 * c), bloco(2 * c, 4 * c)
        s.d = bloco(4 * c, 4 * c)
        s.e, s.f, s.g = bloco(8 * c, 2 * c), bloco(4 * c, c), bloco(2 * c, c)
        s.o = nn.Conv2d(c, 3, 1)

    def forward(s, x):
        a = s.a(x)
        b = s.b(F.max_pool2d(a, 2))
        c = s.c(F.max_pool2d(b, 2))
        d = s.d(F.max_pool2d(c, 2))
        sobe = lambda v: F.interpolate(v, scale_factor=2, mode="nearest")
        y = s.g(torch.cat([sobe(s.f(torch.cat([sobe(s.e(torch.cat([sobe(d), c], 1))), b], 1))), a], 1))
        return x[:, :3] + s.o(y)


def critico(c=16):
    n = nn.utils.parametrizations.spectral_norm
    return nn.Sequential(n(nn.Conv2d(4, c, 3, padding=1)), nn.LeakyReLU(.2),
                         n(nn.Conv2d(c, 2 * c, 4, 2, 1)), nn.LeakyReLU(.2),
                         n(nn.Conv2d(2 * c, 4 * c, 4, 2, 1)), nn.LeakyReLU(.2),
                         n(nn.Conv2d(4 * c, 1, 3, padding=1)))


def treina(a):
    R = list(retratos(a.retratos, fora=a.fora).values())
    print(len(R), "retratos no treino; fora:", a.fora, flush=True)
    luz, r2 = mede_luz(R)
    print("luz medida", luz.round(2), f"explica {100 * r2:.0f}% do claro/escuro", flush=True)
    rampas = mede_rampas(R)
    print(len(rampas), "rampas de tons", flush=True)
    torch.manual_seed(1)
    torch.set_num_threads(min(4, os.cpu_count() or 1))
    g = np.random.default_rng(1)
    G, D = Rede(), critico()
    og = torch.optim.AdamW(G.parameters(), 1e-3, betas=(.5, .99))
    od = torch.optim.AdamW(D.parameters(), 3e-4, betas=(.5, .99))
    ema = {k: v.clone() for k, v in G.state_dict().items()}
    grad = lambda v: (v[..., 1:] - v[..., :-1], v[..., 1:, :] - v[..., :-1, :])
    for i in range(a.passos):
        for o, l in ((og, 1e-3), (od, 3e-4)):
            o.param_groups[0]["lr"] = l * min(1, (a.passos - i) / (a.passos * .4) + .02)
        x, y = map(torch.stack, zip(*(amostra(R, g) for _ in range(8))))
        m = (y[:, 3:] + 1) / 2
        f = G(x)
        fd, yd = (torch.cat([v * m, y[:, 3:]], 1) for v in (f, y[:, :3]))
        adv = i > a.passos * .25
        if adv:
            ld = F.relu(1 - D(yd)).mean() + F.relu(1 + D(fd.detach())).mean()
            od.zero_grad(); ld.backward(); od.step()
        l1 = ((f - y[:, :3]).abs() * m).sum() / m.sum() / 3
        lg = sum((p - q).abs().mean() for p, q in zip(grad(fd[:, :3]), grad(yd[:, :3])))
        lt = l1 + lg + (.03 * -D(fd).mean() if adv else 0)
        og.zero_grad(); lt.backward(); og.step()
        d = min(.998, i / (i + 50))
        for k, v in G.state_dict().items():
            ema[k].lerp_(v, 1 - d)
        if i % 100 == 0 or i == a.passos - 1:
            print(f"{i} l1 {l1.item():.4f} grad {lg.item():.4f}", flush=True)
            torch.save({"rede": ema, "luz": torch.tensor(luz), "rampas": [torch.tensor(r) for r in rampas]}, a.modelo)


def carrega(f):
    d = torch.load(f, weights_only=True)
    G = Rede()
    G.load_state_dict(d.get("rede", d))
    G.luz = d["luz"].numpy() if "luz" in d else np.array([1.45, 6.72, 1.44, -.31, 10.73, .57])
    G.rampas = [r.numpy() for r in d.get("rampas", [])]
    return G.eval()


def passa(G, x, m):
    h, w = m.shape
    H, W = -(-h // 8) * 8 + 8, -(-w // 8) * 8 + 8
    p = ((H - h, 0), (0, W - w))
    with torch.no_grad():
        y = G(tensor(np.pad(x, (*p, (0, 0)), mode="edge"), np.pad(m, p))[None])[0]
    return np.clip((y.numpy().transpose(1, 2, 0)[H - h:, :w] + 1) * 127.5, 0, 255)


def lab(c):
    return cv2.cvtColor(np.asarray(c, np.float32).reshape(1, -1, 3) / 255, cv2.COLOR_RGB2LAB)[0]


def oklab(L):
    """Lab -> OKLab x 130: o Lab comum aproxima azul-marinho de roxo."""
    c = cv2.cvtColor(np.asarray(L, np.float32).reshape(1, -1, 3), cv2.COLOR_LAB2RGB)[0].clip(0, 1)
    c = np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
    a = np.cbrt(c @ np.array([[.4122, .2119, .0883], [.5363, .6807, .2817], [.0515, .1074, .6300]]))
    return 130 * a @ np.array([[.2105, 1.978, .0259], [.7936, -2.4286, .7828], [-.0041, .4506, -.8087]])


def quantiza(rgb, m, n=15):
    """n cores de 5 bits por canal, escolhidas em Lab; cor rara porém distinta pesa mais."""
    px = rgb[m]
    L = lab(px)
    cel, inv, k = np.unique((L // 6).astype(int), axis=0, return_inverse=True, return_counts=True)
    inv = inv.ravel()
    C = np.stack([np.bincount(inv, L[:, i]) / k for i in range(3)], 1)
    w = k ** .6
    g = np.random.default_rng(0)
    melhor = None
    for _ in range(12):
        P = C[[g.choice(len(C), p=w / w.sum())]]
        while len(P) < min(n, len(C)):
            d = ((C[:, None] - P) ** 2).sum(2).min(1) * w
            P = np.vstack([P, C[g.choice(len(C), p=d / d.sum())]])
        for _ in range(40):
            q = ((C[:, None] - P) ** 2).sum(2).argmin(1)
            P = np.array([np.average(C[q == j], axis=0, weights=w[q == j]) if (q == j).any() else P[j] for j in range(len(P))])
        e = (((C[:, None] - P) ** 2).sum(2).min(1) * w).sum()
        if melhor is None or e < melhor[0]:
            melhor = e, P
    P = cv2.cvtColor(melhor[1][None].astype(np.float32), cv2.COLOR_LAB2RGB)[0] * 255
    P = np.clip(np.round(P / 8), 0, 31) * 8
    q = ((L[:, None] - lab(P)) ** 2).sum(2).argmin(1)
    out = np.zeros((*m.shape, 4), np.uint8)
    out[m] = np.hstack([P[q], np.full((len(q), 1), 255)])
    return out


def materiais(x, m, dl=.45, sep=18):
    """Separa materiais (pele, cabelo, cada pano) por cor; -1 = fora da figura."""
    s = cv2.pyrMeanShiftFiltering(np.clip(x, 0, 255).astype(np.uint8), 4, 28)
    L = lab(s[m]) * (dl, 1, 1)
    g = np.random.default_rng(0)
    P = L[[g.integers(len(L))]]
    while len(P) < 9:
        d = ((L[:, None] - P) ** 2).sum(2).min(1)
        if d.max() < sep ** 2:
            break
        P = np.vstack([P, L[d.argmax()]])
    for _ in range(15):
        q = ((L[:, None] - P) ** 2).sum(2).argmin(1)
        P = np.array([L[q == j].mean(0) if (q == j).any() else P[j] for j in range(len(P))])
    t = np.full(m.shape, -1)
    t[m] = q
    return t


def regioes(x, m):
    """Materiais divididos em pedaços ligados, numerados a partir de 1."""
    t = materiais(x, m)
    r, n = np.zeros(m.shape, int), 0
    for j in range(t.max() + 1):
        k, c = cv2.connectedComponents((t == j).astype(np.uint8), connectivity=4)
        r[c > 0] = c[c > 0] + n
        n += k - 1
    return r


def volume(x, m):
    """Infla a silhueta e cada material como almofada; devolve altura e normais."""
    r = regioes(x, m)
    dt = lambda b: cv2.distanceTransform(np.pad(b.astype(np.uint8), ((1, 0), (1, 1))), cv2.DIST_L2, 5)[1:, 1:-1]
    peca = np.zeros(m.shape, np.float32)
    for j in np.unique(r[m]):
        if (r == j).sum() >= 25:
            peca += np.sqrt(np.minimum(dt(r == j), 14)) * (r == j)
    f = []
    for h, s in ((peca, 1.5), (np.sqrt(np.minimum(dt(m), 30)), 2.5)):
        h = cv2.GaussianBlur(h, (0, 0), s)
        f += [cv2.Sobel(h, cv2.CV_32F, 1, 0, ksize=3) / 8, cv2.Sobel(h, cv2.CV_32F, 0, 1, ksize=3) / 8, h]
    return r, np.stack(f, -1)


def mede_luz(R):
    """Regressão: quanto o claro/escuro dentro de cada material segue o volume."""
    A, B = [], []
    for a in R:
        rgb, m = a[..., :3], a[..., 3] > 0
        x = preenche(rgb, m)
        r, f = volume(x, m)
        L = np.zeros(m.shape)
        L[m] = lab(rgb[m])[:, 0]
        for j in np.unique(r[m]):
            s = r == j
            if s.sum() >= 80:
                A.append(f[s] - f[s].mean(0)); B.append(L[s] - L[s].mean())
    A, B = np.concatenate(A), np.concatenate(B)
    c = np.linalg.solve(A.T @ A + 1e-3 * len(A) * np.eye(A.shape[1]), A.T @ B)
    return c, 1 - ((B - A @ c) ** 2).sum() / (B ** 2).sum()


def mede_rampas(R):
    """Tons (Lab, do escuro ao claro) e proporção de cada material dos retratos."""
    saida = []
    for a in R:
        rgb, m = a[..., :3], a[..., 3] > 0
        t = materiais(preenche(rgb, m), m, .2)
        for j in range(t.max() + 1):
            c, k = np.unique(rgb[t == j], axis=0, return_counts=True)
            c, k = c[k >= .04 * k.sum()], k[k >= .04 * k.sum()]
            if k.sum() < 150 or len(c) < 3:
                continue
            L = lab(c)
            o = L[:, 0].argsort()
            saida.append(np.hstack([L[o], (k[o] / k.sum())[:, None]]).astype(np.float32))
    return saida


def junta(t, L, m, grande=.05, perto=26):
    """Ilha pequena cercada por um material de cor próxima passa a ser dele (brilho, sombra)."""
    t = t.copy()
    med = {j: np.median(L[t == j], 0) for j in np.unique(t[m])}
    for j in list(med):
        k, c, st, _ = cv2.connectedComponentsWithStats((t == j).astype(np.uint8), connectivity=4)
        for q in range(1, k):
            if st[q, 4] > grande * m.sum():
                continue
            anel = (cv2.dilate((c == q).astype(np.uint8), np.ones((3, 3))) > 0) & (c != q) & m
            v, n = np.unique(t[anel], return_counts=True)
            if len(v) and n.max() > .55 * n.sum():
                viz = v[n.argmax()]
                if np.linalg.norm((np.median(L[c == q], 0) - med[viz])) < perto:
                    t[c == q] = viz
    # sombra do mesmo matiz (cabelo claro + cabelo escuro) é um material só
    ks = np.ones((3, 3), np.uint8)
    for j in sorted(np.unique(t[m]), key=lambda j: (t == j).sum()):
        s = t == j
        if s.sum() < 60:
            continue
        anel = (cv2.dilate(s.astype(np.uint8), ks) > 0) & ~s & m
        for i in np.unique(t[anel]):
            a, b = med[j], med[i]
            cos = a[1:] @ b[1:] / (np.linalg.norm(a[1:]) * np.linalg.norm(b[1:]) + 1e-6)
            if (t[anel] == i).mean() > .25 and cos > .95 and abs(a[0] - b[0]) < 28 and max(a[0], b[0]) < 50 \
                    and min(np.linalg.norm(a[1:]), np.linalg.norm(b[1:])) > 5 \
                    and abs(np.linalg.norm(a[1:]) - np.linalg.norm(b[1:])) < 23:
                t[s] = i
                break
    return t


def limpa(out, m, guarda):
    """Pixel sem nenhum vizinho igual vira a cor mais comum em volta, exceto nos traços."""
    H, W = m.shape
    for _ in range(2):
        cod = (out[..., :3].astype(int) @ (65536, 256, 1)) * m - (~m)
        c = np.pad(cod, 1, constant_values=-1)
        for y, x in zip(*np.where(m & ~guarda)):
            v = np.delete(c[y:y + 3, x:x + 3].ravel(), 4)
            if (v == cod[y, x]).sum() <= 1:
                u, k = np.unique(v[v >= 0], return_counts=True)
                if len(u) and k.max() >= 3:
                    z = int(u[k.argmax()])
                    out[y, x, :3] = z >> 16, z >> 8 & 255, z & 255


def veste(x, m, rampas, n=28, forca=.6, ref=None, traco=1.):
    """Pinta cada material com a rampa mais parecida dos retratos.

    `ref` = desenho antes da luz e da rede, onde os materiais se separam melhor;
    `forca` mistura a proporção de sombra do KOF (1) com a do desenho (0);
    `traco` reforça linhas finas (boca, nariz, mechas, listras) antes de escolher o tom.
    """
    L, Lr = np.zeros((*m.shape, 3), np.float32), np.zeros((*m.shape, 3), np.float32)
    ref = x if ref is None else ref
    L[m], Lr[m] = lab(x[m]), lab(ref[m])
    t = junta(materiais(ref, m), Lr, m)
    cheio = preenche(L, m)[..., 0]
    fino = np.zeros(m.shape, np.float32)                    # linha estreita = foge da mediana em volta
    fino[m] = (cheio - cv2.medianBlur(cheio.astype(np.float32), 5))[m]
    liso = cv2.bilateralFilter(cheio.astype(np.float32), 5, 9, 2)
    fino = np.sign(fino) * np.maximum(np.abs(fino) - np.where(cheio > 55, 2.5, .6), 0)  # ruído de JPEG não é traço
    L[..., 0] = (liso + traco * fino) * m
    js = [j for j in range(t.max() + 1) if (t == j).sum() >= 12]
    area = {j: int((t == j).sum()) for j in js}
    tons = {}
    for j in js:
        q = np.percentile(Lr[t == j][:, 0], (8, 50, 92))
        o = Lr[t == j][:, 0].argsort()
        c = oklab([np.median(Lr[t == j][o[max(0, z - 9):z + 10]], 0) for z in (len(o) * np.array([.08, .5, .92])).astype(int)])

        def dist(r):
            med = oklab(np.average(r[:, :3], axis=0, weights=r[:, 3]))[0]
            e = np.linalg.norm((med - c[1]) * (.7, 2, 2))
            if area[j] > 200:                               # material grande pede vários tons e sombra funda
                pontas = oklab([[l, *(np.interp(l, r[:, 0], r[:, k]) for k in (1, 2))] for l in q[[0, 2]]])
                e += .8 * np.linalg.norm((pontas - c[[0, 2]])[:, 1:], axis=1).sum()
                e += 3 * max(0, 5 - len(r)) + .3 * max(0, 45 - np.ptp(r[:, 0]))
            return e
        tons[j] = min(rampas, key=dist).copy()

    def passo(j):
        return np.linalg.norm(np.diff(tons[j][:, :3], axis=0), axis=1)

    def tira(j):
        r, k = tons[j], passo(j).argmin()
        w = r[k:k + 2, 3]
        r[k] = [*np.average(r[k:k + 2, :3], axis=0, weights=w), w.sum()]
        tons[j] = np.delete(r, k + 1, 0)
    for j in js:
        while len(tons[j]) > 1 and passo(j).min() < 3.5 or len(tons[j]) > (2 if area[j] < 40 else 4 if area[j] < 250 else 7):
            tira(j)
    while sum(map(len, tons.values())) > n:
        tira(min((j for j in js if len(tons[j]) > 1), key=lambda j: passo(j).min() * area[j] ** .5))
    P = np.concatenate([tons[j][:, :3] for j in js])
    dono = np.concatenate([[j] * len(tons[j]) for j in js])
    P5 = np.clip(np.round(cv2.cvtColor(P[None], cv2.COLOR_LAB2RGB)[0] * 255 / 8), 0, 31) * 8
    P = lab(P5)
    out = np.zeros((*m.shape, 4), np.uint8)
    out[m, 3] = 255
    for j in js:
        s, r = t == j, tons[j]
        v = L[s]
        posto = (v[:, 0].argsort().argsort() + .5) / len(v)
        corte = np.r_[0, np.cumsum(r[:, 3])]
        hist = np.interp(posto, corte / corte[-1], np.r_[r[0, 0], (r[1:, 0] + r[:-1, 0]) / 2, r[-1, 0]])
        med = np.average(r[:, 0], weights=r[:, 3])
        alvo = np.empty_like(v)
        alvo[:, 0] = forca * hist + (1 - forca) * (v[:, 0] - np.median(v[:, 0]) + med)
        for k in (1, 2):                                    # matiz da rampa + desvio próprio do pixel
            alvo[:, k] = np.interp(alvo[:, 0], r[:, 0], r[:, k]) + .7 * (v[:, k] - np.median(v[:, k]))
        f = np.abs(fino[s]) > 5                             # traço forte guarda a própria claridade
        alvo[f, 0] = v[f, 0]
        d = np.linalg.norm((alvo[:, None] - P) * (1, .6, .6), axis=2) + np.where(f, 3, 9)[:, None] * (dono != j)
        out[s, :3] = P5[d.argmin(1)]
    limpa(out, m, np.abs(fino) > 4)
    resto = m & ~np.isin(t, js)                             # migalhas: cor mais próxima
    if resto.any():
        out[resto, :3] = P5[np.linalg.norm(L[resto][:, None] - P, axis=2).argmin(1)]
    return out


def ilumina(x, m, c, forca):
    r, f = volume(x, m)
    d = f @ c
    for j in np.unique(r[m]):
        s = r == j
        d[s] -= d[s].mean() if s.sum() >= 25 else d[s]
    y = cv2.cvtColor(np.clip(x / 255, 0, 1).astype(np.float32), cv2.COLOR_RGB2LAB)
    y[..., 0] = np.clip(y[..., 0] + forca * d, 0, 100)
    return np.clip(cv2.cvtColor(y, cv2.COLOR_LAB2RGB) * 255, 0, 255)


def avalia(a):
    G, g = carrega(a.modelo), np.random.default_rng(7)
    linhas = []
    for n, r in retratos(a.retratos, so=a.fora).items():
        rgb, m = r[..., :3], r[..., 3] > 0
        x = pinta(rgb, m, g, .45)
        y = passa(G, x, m)
        e = lambda v: np.abs(v[m] - rgb[m]).mean()
        nit = lambda v: np.abs(np.diff(v.astype(float), axis=1))[m[:, 1:] & m[:, :-1]].mean()
        print(f"{n:10} erro entrada {e(x):5.1f} -> rede {e(y):5.1f} | nitidez entrada {nit(x):4.1f} rede {nit(y):4.1f} original {nit(rgb):4.1f}")
        f = lambda v: np.where(m[..., None], v, (255, 0, 255)).astype(np.uint8)
        q = quantiza(y, m)
        linhas.append(np.hstack([np.pad(f(v), ((120 - m.shape[0], 0), (0, 145 - m.shape[1]), (0, 0)), constant_values=90) for v in (x, y, q[..., :3], rgb)]))
    if a.folha:
        s = np.vstack(linhas)
        Image.fromarray(s).resize((s.shape[1] * 3, s.shape[0] * 3), 0).save(a.folha)


def recorta(rgb, tol, cor=None):
    """Figura = o que não é fundo liso ligado à borda; com `cor`, tira essa cor em todo lugar."""
    if cor:
        fundo = [int(cor.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4)]
        m = np.linalg.norm((lab(rgb).reshape(rgb.shape) - lab(fundo)) * (.5, 1, 1), axis=2) > 2 * tol
        _, r, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
        return m & (st[r, 4] > .002 * m.size)
    b = np.concatenate([rgb[0], rgb[:, 0], rgb[:, -1]])
    fundo = np.median(b, 0)
    perto = (np.abs(lab(rgb).reshape(rgb.shape) - lab(fundo)).max(2) < tol).astype(np.uint8)
    _, r = cv2.connectedComponents(perto, connectivity=4)
    ids = np.unique(np.concatenate([r[0], r[:, 0], r[:, -1]]))
    m = ~(np.isin(r, ids) & (perto > 0))
    k, r, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
    return r == 1 + st[1:, 4].argmax()


def gera(a):
    im = Image.open(a.desenho).convert("RGBA")
    v = np.asarray(im)
    m = v[..., 3] > 127 if (v[..., 3] < 128).any() else recorta(v[..., :3], a.tolerancia, a.fundo)
    ys, xs = np.where(m)
    topo = ys.min() if a.topo is None else a.topo
    base = ys.max() + 1 if a.base is None else a.base
    esc = a.altura / (base - topo)
    if a.franja:                                            # tira o fundo misturado na borda
        dentro = cv2.erode(m.astype(np.uint8), np.ones((3, 3)), iterations=a.franja, borderValue=1) > 0
        m = cv2.dilate(dentro.astype(np.uint8), np.ones((3, 3)), iterations=max(0, a.franja - 1)) > 0
        cor = preenche(v[..., :3], dentro, a.franja + 6)
    else:
        cor = preenche(v[..., :3], m, 6)
    x, m = cor[topo:base], m[topo:base]
    cs = np.where(m.any(0))[0]
    x, m = x[:, cs[0]:cs[-1] + 1], m[:, cs[0]:cs[-1] + 1]
    tam = max(1, round(m.shape[1] * esc)), a.altura
    modo = cv2.INTER_AREA if esc < 1 else cv2.INTER_CUBIC
    x = np.clip(cv2.resize(x, tam, interpolation=modo), 0, 255)
    m = cv2.resize(m.astype(np.float32), tam, interpolation=cv2.INTER_AREA if esc < 1 else cv2.INTER_LINEAR) > .5
    ent = x.copy()
    G = carrega(a.modelo)
    if a.luz:
        x = ilumina(x, m, G.luz, a.luz)
    for _ in range(a.vezes):
        x = x + a.rede * (passa(G, x, m) - x)
    out = veste(x, m, G.rampas, a.cores, a.sombra, ent, a.traco) if a.paleta == "kof" else quantiza(x, m, a.cores)
    if a.espelha:
        out = out[:, ::-1]
    final = Image.fromarray(out)
    final.crop(final.getchannel("A").getbbox()).save(a.saida, optimize=True)
    print("saida", a.saida, "x".join(map(str, Image.open(a.saida).size)), "cores", len(np.unique(out[m if not a.espelha else m[:, ::-1]], axis=0)))
    if a.folha:
        f = lambda v: np.where(m[..., None], v, (255, 0, 255)).astype(np.uint8)
        s = np.hstack([f(ent), f(x), f(out[:, ::-1, :3] if a.espelha else out[..., :3])])
        Image.fromarray(s).resize((s.shape[1] * 5, s.shape[0] * 5), 0).save(a.folha)


def main():
    lista = lambda s: [v for v in s.split(",") if v]
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="cmd", required=True)
    t = s.add_parser("treina"); t.add_argument("retratos"); t.add_argument("modelo")
    t.add_argument("--passos", type=int, default=4000); t.add_argument("--fora", type=lista, default=[])
    t = s.add_parser("avalia"); t.add_argument("retratos"); t.add_argument("modelo")
    t.add_argument("--fora", type=lista, required=True); t.add_argument("--folha")
    t = s.add_parser("gera"); t.add_argument("modelo"); t.add_argument("desenho"); t.add_argument("saida")
    t.add_argument("--topo", type=int, help="1ª linha do busto no desenho (padrão: topo da figura)")
    t.add_argument("--base", type=int, help="linha do corte, abaixo do peito (padrão: fim da figura)")
    t.add_argument("--altura", type=int, default=95, help="altura do retrato em pixels")
    t.add_argument("--cores", type=int, default=28, help="máximo de cores opacas (os retratos têm de 13 a 29)"); t.add_argument("--vezes", type=int, default=1)
    t.add_argument("--fundo", help="cor do fundo, ex. 2d83c7: remove também os vãos fechados")
    t.add_argument("--tolerancia", type=float, default=12, help="folga ao separar o fundo liso")
    t.add_argument("--franja", type=int, default=1, help="pixels de borda do desenho contaminados pelo fundo")
    t.add_argument("--luz", type=float, default=1.5, help="força da luz medida nos retratos (0 desliga)")
    t.add_argument("--paleta", choices=("kof", "desenho"), default="kof", help="tons dos retratos ou cores do próprio desenho")
    t.add_argument("--sombra", type=float, default=.6, help="0 = sombras do desenho, 1 = proporção de sombra do KOF")
    t.add_argument("--traco", type=float, default=1, help="reforço das linhas finas")
    t.add_argument("--rede", type=float, default=1, help="intensidade da rede; abaixo de 1 suaviza rostos muito duros")
    t.add_argument("--espelha", action="store_true"); t.add_argument("--folha", help="grava entrada | rede | final ampliados")
    a = p.parse_args()
    globals()[a.cmd](a)


if __name__ == "__main__":
    main()
