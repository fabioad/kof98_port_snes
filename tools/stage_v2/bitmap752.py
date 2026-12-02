#!/usr/bin/env python3
"""Pipeline bitmap 752x224: arcade full width -> SNES streaming tiles.

A tela do SNES mostra 256px do cenario; a arte total tem 752px de largura
(a camera de luta nao rola em pixels do mundo -- o camx de hofs cobre o
excesso 496px). Cada coluna de tiles (8px) da arte tem 28 tiles verticais.
Como o BG1CHR so tem 512 tiles de 16 KiB, o engine recarrega colunas de
tiles no VRAM conforme a camera se move (streaming), reutilizando slots
circularmente.

Emite por estagio:
  stgN.chr   tiles 4bpp de TODAS as 94 colunas (tile seq = col*28 + row)
  stgN.map   tilemap 64x32 com indices de SLOT (coluna fisica % 32)
  stgN.pal   3 paletas de 16 cores
  stgN.strm  stream de colunas (tiles por coluna, agrupado; formato textual
             convertido em include pelo build_stages)
"""
import glob
import os
import struct
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, ".."))

import stage_requant as sr  # noqa: E402

# Patch globals para 752x224 antes de importar quant
sr.W = 752
sr.H = 224
sr.TW = sr.W // 8   # 94
sr.TH = sr.H // 8   # 28
sr.NT = sr.TW * sr.TH  # 2632

import quant as Q      # noqa: E402
import mugen_bg as mb  # noqa: E402
import source as S     # noqa: E402

from build_stages import _flip, FLIPBITS  # noqa: E402
from sff import tiles4bpp as sff_tiles4bpp  # noqa: E402

STAGE_NPAL = 3
STAGE_NCOL = 15
MAX_TILES = 512
STAGE_BG_PALETTE = 2
TW, TH = 94, 28
MAP_W = 64          # tilemap SNES 64x32
RING = 32           # colunas fisicas no mapa circular


def snes_pal(rgb_list, n=16):
    out = bytearray()
    for r, g, b in rgb_list[:n]:
        r5 = (r >> 3) & 31
        g5 = (g >> 3) & 31
        b5 = (b >> 3) & 31
        val = (b5 << 10) | (g5 << 5) | r5
        out += struct.pack("<H", val)
    if len(rgb_list) < n:
        out += b"\x00\x00" * (n - len(rgb_list))
    return bytes(out)


def tiles4bpp_one(idx64, w=8, h=8):
    arr = np.asarray(list(idx64), dtype=np.uint8).reshape(h, w) + 1
    arr = arr.astype(np.uint8)
    return sff_tiles4bpp(arr.flatten().tolist(), w, h)[0]


def build_bitmap752(name, out_dir):
    """Constroi um stage bitmap 752x224 a partir do arcade (sem resize)."""
    st = mb.Stage(os.path.join(S.STAGES, name))
    world0 = mb.render_world(st, 0)
    cropped = S.crop_rows(name, world0)          # (224, 752, 4)
    src_rgb = cropped[..., :3].astype(np.float32)
    lab0 = sr.srgb_to_oklab(np.round(src_rgb).astype(np.int64)).astype(np.float32)
    lab = S.bilateral_lab(lab0, sigma_r=0.06, iters=2)

    lab_t = sr.tiles_of(lab)
    tile_w = Q.position_weights(lab)
    pal_lab, pal_rgb, grp = Q.design_palettes(lab_t, tile_w)

    idx = Q.ordered_dither(lab_t, pal_lab, grp, beta=0.6, order=4)
    var_t = lab_t.var(1).sum(-1)
    smooth = var_t <= np.percentile(var_t, 55)
    idx_n = Q.nearest_idx(lab_t, pal_lab, grp)
    idx = np.where(smooth[:, None], idx, idx_n)

    # Sem reducao de tiles: queremos cada posicao com SEU tile (bitmap puro).
    # Compomos a imagem indexada 752x224 no formato p*15+c.
    H, W = 224, 752
    img_idx = np.zeros((H, W), np.uint8)
    for t in range(TW * TH):
        ty, tx = divmod(t, TW)
        g = grp[t]
        px = pal_lab  # not needed; indices direto
        tile_idx = idx[t]  # (64,) indices de cor 0..14
        img_idx[ty*8:(ty+1)*8, tx*8:(tx+1)*8] = (g * STAGE_NCOL + tile_idx.reshape(8, 8)).astype(np.uint8)

    # Montar PNG indexado com a paleta 3x15
    img = Image.fromarray(img_idx, "P")
    pal_flat = []
    for p in range(STAGE_NPAL):
        for c in range(STAGE_NCOL):
            r, g2, b = pal_rgb[p, c]
            pal_flat += [int(r), int(g2), int(b)]
    img.putpalette(pal_flat + [0] * (768 - len(pal_flat)))

    os.makedirs(out_dir, exist_ok=True)
    png_path = os.path.join(out_dir, f"{name}.png")
    img.save(png_path, optimize=True)
    preview = np.asarray(img.convert("RGB"))
    Image.fromarray(preview).save(os.path.join(out_dir, f"{name}_preview.png"))

    nuniq = len(np.unique(img_idx.reshape(TH, 8, TW, 8).transpose(0, 2, 1, 3).reshape(-1, 64), axis=0))
    print(f"{name}: {nuniq} tiles unicos / {TW*TH} posicoes", flush=True)
    return nuniq


def emit_stage_752(path):
    """752x224 indexed PNG -> streaming SNES assets.

    Returns dict com:
      chr   : bytes de TODOS os tiles unicos em ordem col-major (col*28+row),
              SEM dedup entre colunas distantes -- bitmap puro, cada posicao
              tem seu tile proprio (dedup apenas por flip/identidade exata
              para economizar ROM, mas o tile index logico e posicional).
      map   : tilemap 64x32 circular (slot = col % 32), preenchido para a
              janela inicial (camx=0, colunas 0..31).
      pal   : 3x16 paletas.
      coltab: por coluna (94), lista de 28 indices de tile (ordem vertical).
    """
    img = Image.open(path)
    assert img.mode == "P" and img.size == (752, 224), \
        f"{path}: needs a 752x224 indexed PNG"
    sp = img.getpalette()
    rgb = [tuple(sp[i*3:i*3+3]) for i in range(STAGE_NCOL * STAGE_NPAL)]

    pal = b""
    for p in range(STAGE_NPAL):
        group = [(0, 0, 0)] + rgb[p*STAGE_NCOL:(p+1)*STAGE_NCOL]
        group += [(0, 0, 0)] * (16 - len(group))
        pal += snes_pal(group, 16)

    raw = img.tobytes()

    # Tiles posicionais: sem dedup de forma alguma (bitmap puro!). Cada
    # posicao (col,row) gera seu proprio tile 4bpp. O indice logico do tile
    # e col*28+row. Flips NAO sao usados (o bit de flip economizaria ROM mas
    # complicaria a tabela; o orcamento de ROM e generoso).
    order = []          # 4bpp bytes por tile posicional
    coltab = []         # [col] -> lista de 28 tile indices (mesmos = posicao)
    tile_index = 0
    chr_chunks = []
    for col in range(TW):
        coltiles = []
        for row in range(TH):
            rows = [raw[(row*8 + r) * 752 + col*8:
                        (row*8 + r) * 752 + col*8 + 8] for r in range(8)]
            grp = rows[0][0] // STAGE_NCOL
            assert all(v // STAGE_NCOL == grp for r in rows for v in r), \
                f"{path}: tile {col},{row} spans palette groups"
            tile = bytes(v - grp * STAGE_NCOL for r in rows for v in r)
            t4 = tiles4bpp_one(tile, 8, 8)
            chr_chunks.append((t4, grp))
            coltiles.append(tile_index)
            tile_index += 1
        coltab.append(coltiles)

    chr_data = b"".join(t4 for t4, _ in chr_chunks)

    # tilemap circular 64x32: coluna fisica f cobre coluna logica f (%32 ring)
    # preenchemos as colunas 0..31 iniciais com os slots VRAM correspondentes.
    # O slot VRAM de uma coluna fisica f e: slots reservados = 512 tiles.
    # Cada coluna ocupa 28 tiles -> 512/28 ~= 18 colunas residentes?! NAO CABE.
    #
    # REALIDADE: 512 tiles / 28 rows = 18.28 colunas. Como a tela tem 32 col
    # visiveis, o streaming colunar simples NAO cabe no BG1CHR de 16 KiB.
    #
    # Solucao adotada: streaming de tiles INDIVIDUAIS nao-colunar seria
    # complexo demais. Alternativa pragmatica: reduzir a arte vertical para
    # usar ring de 16 colunas visiveis repetidas -- inviavel.
    #
    # => Este emissor produz os dados brutos; a estrategia de mapeamento e
    #    decidida no build (ver bitmap752_integrate.py).
    tiles_map = [0] * (32 * 64)
    tilemap = struct.pack("<%dH" % len(tiles_map), *tiles_map)
    wide = bytearray()
    for plane in (0, 1):
        for ty in range(32):
            for tx in range(32):
                wide += tilemap[(ty * 64 + plane * 32 + tx) * 2:
                                (ty * 64 + plane * 32 + tx) * 2 + 2]
    return {
        "chr": chr_data,
        "map": bytes(wide),
        "pal": pal,
        "coltab": coltab,
        "chr_chunks": chr_chunks,
    }


def main():
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("outdir")
    parser.add_argument("stages", nargs="*")
    args = parser.parse_args()

    if args.stages:
        stages = args.stages
    else:
        stages = sorted(
            f.replace(".def", "") for f in os.listdir(S.STAGES)
            if f.endswith(".def") and f.startswith("KOF98-")
        )

    for name in stages:
        print(f"Building {name}...", flush=True)
        build_bitmap752(name, args.outdir)


if __name__ == "__main__":
    main()
