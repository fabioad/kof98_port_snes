#!/usr/bin/env python3
"""Build the Lin Fen (Li-Fen) character files next to Chun-Li.

Lin Fen shares Chun-Li's moves (same .air/.cns/.cmd), so only the art,
palette and voice change:

  xi_linfen.sff    xi_chunli.sff with every redesigned body sprite replaced
                   by the art in assets/lin-fei-prototype/linfei/ (made by
                   tools/linfei_redesign.py). Sprite order, group/number,
                   axes, links and palette flags are kept byte-for-byte; only
                   the PCX image data of changed sprites is re-encoded.
                   Group 9000 portraits come from
                   assets/lin-fei-prototype/linfei_portrait.png.
  xi_linfen01.act  Lin Fen palette (same ACT layout as xi_chunli01.act).
  xi_linfen.snd    xi_chunli.snd with every sample pitched up 25%
                   (x1.25, duration kept, via ffmpeg rubberband).
  LinFen.def       MUGEN def pointing at Chun-Li's cmd/cns/air + the above.

Usage:
    python3 tools/make_linfen.py [--only sff,act,snd,def] [--pitch 1.25]
"""
import argparse
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sff import Sff  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHAR_DIR = os.path.join(ROOT, "assets", "characters", "Chunli")
ART_DIR = os.path.join(ROOT, "assets", "lin-fei-prototype")


# --------------------------------------------------------------------- SFF

def pcx_split(pcx):
    """Return (prefix, header, image_len, tail) of an SFF v1 PCX blob."""
    prefix = b""
    if pcx[:12] == b"ElecbytePcx\x00":
        prefix, pcx = pcx[:12], pcx[12:]
    hdr = pcx[:128]
    if hdr[3] != 8 or hdr[65] != 1:
        raise ValueError("only 8bpp single-plane PCX supported")
    h = struct.unpack_from("<H", hdr, 10)[0] - struct.unpack_from("<H", hdr, 6)[0] + 1
    bpl = struct.unpack_from("<H", hdr, 66)[0]
    need = bpl * h
    i, got = 128, 0
    while got < need and i < len(pcx):
        b = pcx[i]
        i += 1
        if b & 0xC0 == 0xC0:
            got += b & 0x3F
            i += 1
        else:
            got += 1
    return prefix, hdr, i - 128, pcx[i:]


def pcx_rle(pix, w, h, bpl):
    out = bytearray()
    for y in range(h):
        line = bytes(pix[y * w:(y + 1) * w]) + bytes(bpl - w)
        x = 0
        while x < bpl:
            v = line[x]
            run = 1
            while x + run < bpl and run < 63 and line[x + run] == v:
                run += 1
            if run > 1 or v >= 0xC0:
                out += bytes((0xC0 | run, v))
            else:
                out.append(v)
            x += run
    return bytes(out)


PORTRAIT_SRC = os.path.join(ART_DIR, "linfei_portrait.png")
PORTRAIT_DIR = os.path.join(ART_DIR, "linfei_portraits")


def make_portraits(src_png, out_dir, slots):
    """Fit the portrait into each slot -> indexed PNG, index 0 transparent.

    slots: {name: (w, h, fixed_palette_or_None)}.  With a fixed palette the
    art is mapped onto it (dithered) -- used for 9000,1, whose palette is
    inherited by the samepal sprites after it.  Otherwise a fresh 255-colour
    palette is built.  Square slots sit on the bottom edge, tall slots keep
    the head at the top.
    """
    from PIL import Image

    os.makedirs(out_dir, exist_ok=True)
    art = Image.open(src_png).convert("RGBA")
    bbox = art.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    art = art.crop(bbox)
    made = {}
    for name, (w, h, fixed) in slots.items():
        scale = min(w / art.width, h / art.height)
        nw = max(1, round(art.width * scale))
        nh = max(1, round(art.height * scale))
        im = art.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        top = 0 if h > w else h - nh
        canvas.alpha_composite(im, ((w - nw) // 2, top))
        alpha = canvas.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
        rgb = Image.new("RGB", (w, h), (0, 0, 0))
        rgb.paste(canvas.convert("RGB"), mask=alpha)
        if fixed:
            ref = Image.new("P", (1, 1))
            flat = [c for col in fixed[1:256] for c in col]
            ref.putpalette(flat + flat[-3:] * (256 - len(fixed[1:256])))
            q = rgb.quantize(palette=ref, dither=Image.Dither.FLOYDSTEINBERG)
            full = [c for col in fixed[:256] for c in col]
        else:
            q = rgb.quantize(colors=255, method=Image.Quantize.MEDIANCUT,
                             dither=Image.Dither.NONE)
            full = [0, 0, 0] + q.getpalette()[:255 * 3]
        idx = bytes(0 if a == 0 else min(p, 254) + 1
                    for p, a in zip(q.tobytes(), alpha.tobytes()))
        out = Image.frombytes("P", (w, h), idx)
        out.putpalette(full + [0] * (768 - len(full)))
        out.save(os.path.join(out_dir, name + ".png"), transparency=0)
        made[name] = (out, fixed is not None)
    return made


def pcx_new(template_blob, img):
    """Full PCX blob (own palette) for `img`, reusing the template header."""
    prefix = b""
    pcx = template_blob
    if pcx[:12] == b"ElecbytePcx\x00":
        prefix, pcx = pcx[:12], pcx[12:]
    hdr = bytearray(pcx[:128])
    w, h = img.size
    bpl = w + (w & 1)
    struct.pack_into("<HHHH", hdr, 4, 0, 0, w - 1, h - 1)
    hdr[3], hdr[65] = 8, 1
    struct.pack_into("<H", hdr, 66, bpl)
    pal = bytes(img.getpalette()[:768])
    pal += bytes(768 - len(pal))
    return prefix + bytes(hdr) + pcx_rle(img.tobytes(), w, h, bpl) \
        + b"\x0c" + pal


def build_sff(src, dst, art_dir, portraits=None):
    from PIL import Image
    portraits = portraits or {}

    data = open(src, "rb").read()
    if data[:12] != b"ElecbyteSpr\x00" or data[15] != 1:
        raise ValueError("expected an SFF v1 file")
    meta = json.load(open(os.path.join(art_dir, "meta.json")))
    count, first = struct.unpack_from("<II", data, 0x14)
    if count != len(meta):
        raise ValueError(f"meta has {len(meta)} entries, SFF has {count}")

    ref = Sff(src)
    out = bytearray(data[:first])
    ofs = first
    replaced = 0
    for i in range(count):
        nxt, size = struct.unpack_from("<II", data, ofs)
        sub = bytearray(data[ofs:ofs + 32])
        blob = data[ofs + 32:ofs + 32 + size]
        e = meta[i]
        pname = e["file"][:-4]
        if size and pname in portraits:
            pimg, keep_pal = portraits[pname]
            if keep_pal:
                prefix, hdr, _n, tail = pcx_split(blob)
                hdr = bytearray(hdr)
                w, h = pimg.size
                bpl = w + (w & 1)
                struct.pack_into("<HHHH", hdr, 4, 0, 0, w - 1, h - 1)
                struct.pack_into("<H", hdr, 66, bpl)
                blob = prefix + bytes(hdr) + pcx_rle(pimg.tobytes(), w, h, bpl) + tail
            else:
                blob = pcx_new(blob, pimg)
            replaced += 1
        elif size and not e["empty"]:
            img = Image.open(os.path.join(art_dir, e["file"]))
            new = img.tobytes()
            sp = ref.sprites[i]
            if (img.width, img.height) != (sp.w, sp.h):
                raise ValueError(f"size mismatch on {e['file']}")
            if new != sp.pix:
                prefix, hdr, _n, tail = pcx_split(blob)
                bpl = struct.unpack_from("<H", hdr, 66)[0]
                blob = prefix + hdr + pcx_rle(new, sp.w, sp.h, bpl) + tail
                replaced += 1
        here = len(out)
        nxt_new = here + 32 + len(blob)  # last one = EOF, like the source
        struct.pack_into("<II", sub, 0, nxt_new, len(blob))
        out += sub + blob
        ofs = nxt
    with open(dst, "wb") as f:
        f.write(out)

    # verify: every sprite decodes to the art we meant to ship
    chk = Sff(dst)
    for i, e in enumerate(meta):
        a, b = chk.sprites[i], ref.sprites[i]
        if (a.group, a.number, a.ax, a.ay) != (b.group, b.number, b.ax, b.ay):
            raise AssertionError(f"header mismatch at {i}")
        if e["empty"]:
            continue
        pname = e["file"][:-4]
        if pname in portraits:
            if a.pix != portraits[pname][0].tobytes():
                raise AssertionError(f"portrait mismatch at {i}")
            continue
        want = Image.open(os.path.join(art_dir, e["file"])).tobytes()
        if a.pix != want:
            raise AssertionError(f"pixel mismatch at {i} ({e['file']})")
    return replaced, count


# --------------------------------------------------------------------- SND

def pitch_wav(wav, pitch, tmp):
    """Pitch one RIFF WAV blob by `pitch`, keeping rate/channels/depth."""
    fmt = wav.find(b"fmt ")
    _af, ch, sr, _br, _ba, bps = struct.unpack_from("<HHIIHH", wav, fmt + 8)
    codec = {8: "pcm_u8", 16: "pcm_s16le"}[bps]
    src = os.path.join(tmp, "in.wav")
    dst = os.path.join(tmp, "out.wav")
    with open(src, "wb") as f:
        f.write(wav)
    # rubberband drops the tail of some clips: pad with silence, then cut
    # the result back to the exact original sample count.
    k = wav.find(b"data")
    nbytes = min(struct.unpack_from("<I", wav, k + 4)[0], len(wav) - k - 8)
    nframes = nbytes // (ch * bps // 8)
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", src,
         "-af", f"apad=pad_dur=1,rubberband=pitch={pitch}:pitchq=quality,"
                f"atrim=end_sample={nframes}",
         "-ar", str(sr), "-ac", str(ch), "-c:a", codec,
         "-map_metadata", "-1", "-fflags", "+bitexact",
         "-flags:a", "+bitexact", dst],
        check=True)
    return open(dst, "rb").read()


def build_snd(src, dst, pitch):
    data = open(src, "rb").read()
    if data[:12] != b"ElecbyteSnd\x00":
        raise ValueError("not an SND file")
    count, first = struct.unpack_from("<II", data, 16)
    out = bytearray(data[:first])
    ofs = first
    done = 0
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(count):
            nxt, ln, grp, num = struct.unpack_from("<IIII", data, ofs)
            wav = data[ofs + 16:ofs + 16 + ln]
            if wav[:4] == b"RIFF":
                wav = pitch_wav(wav, pitch, tmp)
                done += 1
            here = len(out)
            nxt_new = here + 16 + len(wav)  # last one = EOF, like the source
            out += struct.pack("<IIII", nxt_new, len(wav), grp, num) + wav
            ofs = nxt
    with open(dst, "wb") as f:
        f.write(out)
    return done, count


# --------------------------------------------------------------------- DEF

DEF_TEXT = """[Info]
name ="xi_LinFen"
displayname ="LI-FEN"
versiondate =12,05,2026
mugenversion =04,06,2004
author ="Fervicante , Edited by KamranBernstein (Lin Fen redesign)"
pal.defaults =1

; Lin Fen uses Chun-Li's moves: same cmd/cns/air, own sprites/sound/palette.
[Files]
cmd      =xi_chunli.cmd.cns
cns      =xi_chunli.cns
st       =xi_chunli.cns
stcommon =common1.cns
sprite   =xi_linfen.sff
anim     =xi_chunli.air
sound    =xi_linfen.snd
pal1=xi_linfen01.act
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="sff,act,snd,def")
    ap.add_argument("--pitch", type=float, default=1.25)
    ap.add_argument("--char-dir", default=CHAR_DIR)
    ap.add_argument("--art-dir", default=os.path.join(ART_DIR, "linfei"))
    args = ap.parse_args()
    parts = set(args.only.split(","))
    cd = args.char_dir

    if "sff" in parts:
        src = os.path.join(cd, "xi_chunli.sff")
        portraits = {}
        if os.path.exists(PORTRAIT_SRC):
            ref = Sff(src)
            slots = {}
            for sp in ref.sprites:
                if sp.group == 9000 and sp.pix:
                    # 9000,1's palette is inherited by the samepal sprites
                    # after it: keep it, map the art onto it.
                    fixed = ref.palettes[sp.palidx] if sp.number == 1 else None
                    slots[f"9000_{sp.number}"] = (sp.w, sp.h, fixed)
            portraits = make_portraits(PORTRAIT_SRC, PORTRAIT_DIR, slots)
        rep, n = build_sff(src, os.path.join(cd, "xi_linfen.sff"),
                           args.art_dir, portraits)
        print(f"xi_linfen.sff: {rep}/{n} sprites redrawn, verified")
    if "act" in parts:
        shutil.copyfile(os.path.join(ART_DIR, "linfei01.act"),
                        os.path.join(cd, "xi_linfen01.act"))
        print("xi_linfen01.act written")
    if "snd" in parts:
        done, n = build_snd(os.path.join(cd, "xi_chunli.snd"),
                            os.path.join(cd, "xi_linfen.snd"), args.pitch)
        print(f"xi_linfen.snd: {done}/{n} samples pitched x{args.pitch}")
    if "def" in parts:
        with open(os.path.join(cd, "LinFen.def"), "w") as f:
            f.write(DEF_TEXT)
        print("LinFen.def written")


if __name__ == "__main__":
    main()
