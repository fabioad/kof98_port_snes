#!/usr/bin/env python3
"""Pipeline bitmap 256x224: render arcade -> quantize -> emit SNES assets.

Gera PNGs 256x224 indexados (3 paletas x 15 cores) com grupos de paleta
consistentes por tile 8x8, usando o pipeline v2 completo adaptado para
W=256. Emite CHR/MAP/PAL compatíveis com o motor.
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

# Import stage_requant FIRST and patch BEFORE importing quant
import stage_requant as sr  # noqa: E402

# Monkey-patch stage_requant para 256x224 ANTES de importar quant
sr.W = 256
sr.H = 224
sr.TW = sr.W // 8   # 32
sr.TH = sr.H // 8   # 28
sr.NT = sr.TW * sr.TH  # 896
# PERM unchanged (4, 64) tile flip permutations

# Agora importar quant DEPOIS do patch (ele lerá sr.NT=896)
import quant as Q      # noqa: E402

import mugen_bg as mb  # noqa: E402
import source as S     # noqa: E402

# Import utilities from build_stages and sff
sys.path.insert(0, os.path.join(HERE, ".."))
from build_stages import _flip, FLIPBITS  # noqa: E402
from sff import tiles4bpp as sff_tiles4bpp  # noqa: E402

# sff.tiles4bpp retorna (bytes, tw, th); precisamos só dos bytes
def tiles4bpp(pix, w, h):
    return sff_tiles4bpp(pix, w, h)[0],

# Constantes do motor
STAGE_NPAL = 3
STAGE_NCOL = 15
MAX_TILES = 512
STAGE_BG_PALETTE = 2  # BG palettes 2,3,4


def snes_pal(rgb_list, n=16):
    """Lista de (r,g,b) 0..255 -> bytes BGR555 little-endian."""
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


def tiles4bpp(idx64, w=8, h=8):
    """64 indices 0..14 (cor c -> valor c+1) -> 32 bytes SNES planar."""
    # usa implementação de sff.tiles4bpp que espera pix como bytes/sequência linear
    # +1 porque cor 0 é transparente no SNES, então índice c vira valor c+1
    # NOTA: bytes/index64 já vem como sequência de 64 valores 0..14
    arr = np.asarray(list(idx64), dtype=np.uint8).reshape(h, w) + 1
    arr = arr.astype(np.uint8)
    return sff_tiles4bpp(arr.flatten().tolist(), w, h)[0],


def build_bitmap256(name, out_dir, gif=False):
    """Constrói um stage bitmap 256x224 a partir do arcade."""
    st = mb.Stage(os.path.join(S.STAGES, name))
    world0 = mb.render_world(st, 0)
    # crop_rows extracts 224 rows with ground at GROUND_ROW=190
    cropped = S.crop_rows(name, world0)
    # Downscale 752x224 -> 256x224 in linear light (Lanczos)
    rgb_lin = S.srgb_to_lin(cropped[..., :3].astype(np.float64))
    rgb_lin = S.downscale(rgb_lin, w=256, h=224)
    src_rgb = S.lin_to_srgb(rgb_lin).astype(np.float32)  # lin_to_srgb already returns 0..255
    lab0 = sr.srgb_to_oklab(np.round(src_rgb).astype(np.int64)).astype(np.float32)
    lab = S.bilateral_lab(lab0, sigma_r=0.06, iters=2)

    # Pipeline v2 completo (usa sr/quant com globals patcheados para 256x224)
    lab_t = sr.tiles_of(lab)
    tile_w = Q.position_weights(lab)
    pal_lab, pal_rgb, grp = Q.design_palettes(lab_t, tile_w)

    # Quantização híbrida (dithering ordenado em tiles suaves, nearest em detalhe)
    idx = Q.ordered_dither(lab_t, pal_lab, grp, beta=0.6, order=4)
    var_t = lab_t.var(1).sum(-1)
    smooth = var_t <= np.percentile(var_t, 55)
    idx_n = Q.nearest_idx(lab_t, pal_lab, grp)
    idx = np.where(smooth[:, None], idx, idx_n)

    tgt_t = pal_lab[grp[:, None], idx].astype(np.float32)
    med, arg, total = sr.reduce_tiles(tgt_t, pal_lab, weights=tile_w)
    arg = Q.refine_mrf(tgt_t, None, med, arg, pal_lab, tile_w, topk=10, mu=0.9)

    # Reconstruir imagem indexada final
    img_idx = sr.compose(med, arg, pal_rgb)
    
    # Verificar tile count
    n_tiles = sr.count_tiles(img_idx)
    print(f"{name}: {n_tiles} unique tiles (budget 512)")

    # Salvar PNG indexado (formato lido por emit_stage_bitmap256)
    os.makedirs(out_dir, exist_ok=True)
    png_path = os.path.join(out_dir, f"{name}.png")
    img_idx.save(png_path, optimize=True)

    # Preview RGB
    preview = np.asarray(img_idx.convert("RGB"))
    Image.fromarray(preview).save(os.path.join(out_dir, f"{name}_preview.png"))

    return n_tiles


def emit_stage_bitmap256(path):
    """256x224 indexed PNG -> (chr, map64x32, pal96B).

    Lê PNG já quantizado (cada tile 8x8 pertence a um grupo de paleta).
    Emite exatamente o formato que o motor espera: 512 tiles CHR, mapa 64x32,
    3 paletas de 16 entradas (cor 0 transparente).
    """
    from PIL import Image
    img = Image.open(path)
    assert img.mode == "P" and img.size == (256, 224), \
        f"{path}: needs a 256x224 indexed PNG"
    cols = img.getcolors(1 << 24)
    assert len(cols) <= STAGE_NCOL * STAGE_NPAL, \
        f"{path}: {len(cols)} colours > {STAGE_NCOL * STAGE_NPAL}"

    sp = img.getpalette()
    rgb = [tuple(sp[i * 3:i * 3 + 3]) for i in range(STAGE_NCOL * STAGE_NPAL)]

    # Build 3 BG palettes (16 entries each, color 0 = transparent)
    pal = b""
    for p in range(STAGE_NPAL):
        group = [(0, 0, 0)] + rgb[p * STAGE_NCOL:(p + 1) * STAGE_NCOL]
        group += [(0, 0, 0)] * (16 - len(group))
        pal += snes_pal(group, 16)

    raw = img.tobytes()  # pixel indices 0..44 (p*15 + c)

    # Extract tiles (32 wide x 28 high = 896 tiles)
    # But we'll deduplicate via flips + identical patterns
    tileset = {}  # 4bpp tile bytes -> tile number
    order = []    # list of (tile_bytes, grp)
    flipset = {}  # raw tile bytes (0..14) -> tile number (stored unflipped)

    tiles = [0] * (28 * 64)  # fill full 64x32 map (right half mirrored)

    for ty in range(28):
        for tx in range(32):  # process left 32 columns (our 256px content)
            rows = [raw[(ty * 8 + r) * 256 + tx * 8:
                        (ty * 8 + r) * 256 + tx * 8 + 8] for r in range(8)]
            grp = rows[0][0] // STAGE_NCOL
            assert all(v // STAGE_NCOL == grp for r in rows for v in r), \
                f"{path}: tile {tx},{ty} spans palette groups"
            tile = bytes(v - grp * STAGE_NCOL for r in rows for v in r)  # 0..14

            # Check flips against stored tiles
            hit = None
            for f in range(4):
                k = _flip(tile, f & 1, f & 2)
                if k in flipset:
                    hit = (flipset[k], f)
                    break

            if hit is None:
                t4, = tiles4bpp(tile, 8, 8)
                if t4 not in tileset:
                    tileset[t4] = len(order)
                    order.append((t4, grp))
                hit = (tileset[t4], 0)
                flipset[tile] = hit[0]

            tile_val = (hit[0] | ((STAGE_BG_PALETTE + grp) << 10) |
                        FLIPBITS[hit[1]])
            tiles[ty * 64 + tx] = tile_val           # left half
            tiles[ty * 64 + tx + 32] = tile_val      # right half (mirror)

    # Vertical placement (same as emit_stage)
    name = os.path.splitext(os.path.basename(path))[0]
    yofs = {
        "KOF98-ChinaStage": 2,
        "KOF98-JpnStreetStage": 1,
        "KOF98-JpnTempleStage": 2,
        "KOF98-KoreaStage": 2,
        "KOF98-Mid.EastStage": 2,
        "KOF98-RugalStage": 0,
        "KOF98-SpainStage": 2,
        "KOF98-USAWharfStage": 2,
        "KOF98-USAWharfStage-B": 2,
        "KOF98-USAYardStage": 2,
    }.get(name, 0)

    if yofs:
        assert 0 <= yofs <= 32 - 28, f"{path}: yofs {yofs} exceeds map"
        shifted = []
        for ty in range(32):
            src = min(27, max(0, ty - yofs))
            shifted.extend(tiles[src * 64:(src + 1) * 64])
        tiles = shifted
    else:
        tiles += [0] * (32 * 64 - len(tiles))

    assert len(order) <= MAX_TILES, \
        f"{path}: {len(order)} tiles > BG1 budget {MAX_TILES}"

    tilemap = struct.pack("<%dH" % len(tiles), *tiles)

    # Interleave planes for 64x32 map (two 32x32 planes)
    wide = bytearray()
    for plane in (0, 1):
        for ty in range(32):
            for tx in range(32):
                wide += tilemap[(ty * 64 + plane * 32 + tx) * 2:
                                (ty * 64 + plane * 32 + tx) * 2 + 2]

    chr_data = b"".join(t4 for t4, _ in order)
    return chr_data, bytes(wide), pal


def main():
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("outdir")
    parser.add_argument("stages", nargs="*")
    parser.add_argument("--emit", action="store_true",
                        help="also emit CHR/MAP/PAL to out_dir/stages/")
    parser.add_argument("--skip-existing", action="store_true",
                        help="skip stages whose PNG already exists")
    args = parser.parse_args()

    if args.stages:
        stages = args.stages
    else:
        # Apenas os 10 estágios KOF98-* que o build usa
        stages = sorted(
            f.replace(".def", "") for f in os.listdir(S.STAGES)
            if f.endswith(".def") and f.startswith("KOF98-")
        )

    for name in stages:
        png_path = os.path.join(args.outdir, f"{name}.png")
        if args.skip_existing and os.path.exists(png_path):
            print(f"{name}: PNG exists, skipping", flush=True)
            continue
        print(f"Building {name}...", flush=True)
        n = build_bitmap256(name, args.outdir)
        print(f"  -> {n} tiles")

    if args.emit:
        stages_out = os.path.join(args.outdir, "stages")
        os.makedirs(stages_out, exist_ok=True)
        for name in stages:
            png_path = os.path.join(args.outdir, f"{name}.png")
            if not os.path.exists(png_path):
                print(f"{name}: PNG not found, skipping")
                continue
            chr_b, map_b, pal_b = emit_stage_bitmap256(png_path)
            idx = stages.index(name)
            open(os.path.join(stages_out, f"stg{idx}.chr"), "wb").write(chr_b)
            open(os.path.join(stages_out, f"stg{idx}.map"), "wb").write(map_b)
            open(os.path.join(stages_out, f"stg{idx}.pal"), "wb").write(pal_b)
            print(f"  stg{idx} {name}: {len(chr_b)//32} tiles")


if __name__ == "__main__":
    main()
