#!/usr/bin/env python3
"""Monte uma compilação de golpes arcade do KOF ’98 (Neo Geo / MAME) com cartelas mudas.

Cada lutador vira um capítulo; antes de cada clipe entra uma cartela título muda,
e o clipe de gameplay mantém o pixel original com a trilha estéreo do jogo.
"""

import argparse
from dataclasses import dataclass
from fractions import Fraction
from functools import lru_cache
import hashlib
import json
import math
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FPS = Fraction("59.1856")  # relógio de vídeo do Neo Geo no MAME
AUDIO_RATE = 48000
SAMPLE_BYTES = 4  # stereo s16le
FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")

FG = "#F7F2E8"
MUTED = "#A7B6CE"
TEAL = "#60E4DA"
GOLD = "#FFCC70"
RED = "#FF7A6E"
DIVIDER = "#344462"
MODE_COLORS = {"DM": TEAL, "SDM": GOLD, "DM/SDM": TEAL, "MAX": GOLD}

INPUT_NOTES = {
    "hold A/C": "segure A/C",
    "close": "de perto",
    "after": "golpe encadeado",
}
DIGIT_ARROWS = {
    "1": "↙", "2": "↓", "3": "↘", "4": "←", "5": "·",
    "6": "→", "7": "↖", "8": "↑", "9": "↗",
}


@dataclass
class Move:
    fighter: dict
    raw: dict
    index: int
    name: str
    command: str
    mode: str
    file: Path
    damage: object


@dataclass
class Clip:
    move: Move
    video: Path
    pcm: Path
    frames: int


@dataclass
class InvalidMove:
    move: Move
    reasons: list


def clean(text):
    return " ".join(text.split()) if isinstance(text, str) else ""


def display_name(fighter):
    return clean(fighter.get("name")) or clean(fighter.get("id")).replace("_", " ") or "LUTADOR"


def input_to_arrows(value):
    """Converta notação numérica de arcade (236236+A/C) para setas + botões."""
    text = clean(value)
    if not text:
        return ""
    def expand(match):
        return " ".join(DIGIT_ARROWS[d] for d in match[0])
    # sequências de direção numérica viram setas espaçadas; botões/condições ficam
    text = re.sub(r"(?<![\w])([1-9]+)(?![\w])", lambda m: expand(m) + " ", text)
    text = re.sub(r"\s*[\[\(]([^\[\]\(\)]*)[\]\)]\s*", lambda m: " " + m[1].strip().lower() + " ", text)
    text = text.replace("+", " + ").replace(",", " , ")
    return " ".join(text.split())


def validate_manifest(data):
    if not isinstance(data, dict) or not isinstance(data.get("fighters"), list):
        raise ValueError("o manifesto deve ser um objeto com a lista 'fighters'")
    fighters = []
    for position, fighter in enumerate(data["fighters"]):
        if not isinstance(fighter, dict) or not isinstance(fighter.get("moves"), list):
            raise ValueError(f"lutador na posição {position+1} não tem a lista 'moves'")
        fighters.append(fighter)
    return fighters


def collect_moves(fighters, base):
    """Retorne (válidos, inválidos) preservando a ordem do manifesto."""
    valid, invalid = [], []
    for fighter in fighters:
        name = display_name(fighter)
        seen = set()
        for position, raw in enumerate(fighter["moves"]):
            if not isinstance(raw, dict):
                raise ValueError(f"{name}: golpe na posição {position+1} não é um objeto")
            move = Move(
                fighter=fighter,
                raw=raw,
                index=len(valid) + len(invalid) + 1,
                name=clean(raw.get("name")) or "Golpe sem nome",
                command=clean(raw.get("command")) or clean(raw.get("input")),
                mode=clean(raw.get("mode")).upper() or clean(raw.get("type")).upper() or "DM/SDM",
                file=(base / clean(raw.get("file"))).resolve() if clean(raw.get("file")) else None,
                damage=raw.get("damage"),
            )
            key = (clean(fighter.get("id")) or name, move.name, move.mode)
            if key in seen:
                invalid.append(InvalidMove(move, ["entrada duplicada no manifesto"]))
                continue
            seen.add(key)
            reasons = []
            if move.file is None:
                reasons.append("campo 'file' ausente ou vazio")
            elif not move.file.is_file():
                reasons.append("arquivo de vídeo ausente")
            try:
                damage = float(move.damage)
            except (TypeError, ValueError):
                damage = None
            if damage is None or not math.isfinite(damage) or damage <= 0:
                reasons.append(f"dano inválido ou não positivo: {move.damage!r}")
            if reasons:
                invalid.append(InvalidMove(move, reasons))
            else:
                valid.append(move)
    return valid, invalid


@lru_cache(maxsize=None)
def font(size, style="regular"):
    filename = {"regular": "DejaVuSans.ttf", "bold": "DejaVuSans-Bold.ttf",
                "title": "DejaVuSansCondensed-Bold.ttf", "mono": "DejaVuSansMono-Bold.ttf"}[style]
    try:
        return ImageFont.truetype(str(FONT_DIR / filename), size)
    except OSError:
        return ImageFont.truetype(filename, size)


def backdrop(accent, section, size):
    image = Image.new("RGB", size)
    d = ImageDraw.Draw(image)
    w, h = size
    for y in range(h):
        d.line((0, y, w, y), fill=(13 + 8*y//h, 21 + 7*y//h, 38 + 10*y//h))
    margin_x = round(w * 0.064)
    for x in range(round(w*0.7), w + 300, 26):
        d.line((x, round(h*0.12), x - 239, round(h*0.8)), fill="#202C44", width=2)
    d.line((margin_x, round(h*0.105), w - margin_x, round(h*0.105)), fill=DIVIDER, width=2)
    d.line((margin_x, round(h*0.105), margin_x + round(w*0.13), round(h*0.105)), fill=accent, width=4)
    d.line((margin_x, round(h*0.8), w - margin_x, round(h*0.8)), fill=DIVIDER, width=2)
    d.text((margin_x, round(h*0.06)), "KOF ’98  /  ARCADE  /  MAME", font=font(round(h*0.025), "mono"), fill=FG, anchor="lm")
    d.text((w - margin_x, round(h*0.06)), section, font=font(round(h*0.022), "mono"), fill=MUTED, anchor="rm")
    return image, d, margin_x


def wrap_text(d, value, f, width):
    lines, line = [], ""
    for word in value.split():
        combined = f"{line} {word}" if line else word
        if d.textlength(combined, font=f) <= width:
            line = combined
        else:
            if line:
                lines.append(line)
            line = ""
            for char in word:
                if line and d.textlength(line + char, font=f) > width:
                    lines.append(line)
                    line = ""
                line += char
    return lines + ([line] if line else [])


def text_block(d, value, x, y, width, height, max_size, fill=FG, style="title"):
    for pt in range(max_size, 7, -1):
        f = font(pt, style)
        lines = wrap_text(d, value, f, width)
        line_height = round(pt * 1.13)
        if line_height * len(lines) <= height:
            break
    for i, line in enumerate(lines):
        d.text((x, y+i*line_height), line, font=f, fill=fill, anchor="lt")


def draw_command(d, command, accent, size, margin_x):
    w, h = size
    left = margin_x
    right = w - margin_x
    top = round(h * 0.55)
    bottom = round(h * 0.75)
    d.rounded_rectangle((left, top, right, bottom), radius=15, fill="#131D32", outline=DIVIDER, width=2)
    d.text((left+24, top+28), "COMANDO", font=font(round(h*0.022), "mono"), fill=accent, anchor="lm")
    if not command:
        d.text((left+24, round((top+bottom)/2)+12), "Não informado no manifesto",
               font=font(round(h*0.032)), fill=MUTED, anchor="lm")
        return
    tokens = re.findall(r"[←↑→↓↖↗↘↙·]+|[^\s←↑→↓↖↗↘↙·]+", command)
    tokens = [t for t in tokens if t.strip()]
    if not tokens:
        d.text((left+24, round((top+bottom)/2)+12), command, font=font(round(h*0.032)), fill=FG, anchor="lm")
        return
    max_width = right - left - 48
    y_mid = round((top+bottom)/2) + 12
    chip_height = round(h * 0.072)
    for pt in range(round(h*0.042), 17, -1):
        f = font(pt, "bold")
        pad = 8 if pt >= 25 else 5
        gap = 5
        widths = [round(d.textlength(t, font=f)) + (2*pad if t not in {"+", "/", ","} else 0)
                  for t in tokens]
        if sum(widths) + gap*(len(tokens)-1) <= max_width:
            break
    else:
        text_block(d, " ".join(tokens), left+24, top+40, max_width, bottom-top-56, 25, style="bold")
        return
    x = left + 24
    for token, width in zip(tokens, widths):
        if token not in {"+", "/", ","}:
            button = bool(re.fullmatch(r"[A-D](/[A-D])?", token.upper()))
            d.rounded_rectangle((x, y_mid-chip_height//2, x+width, y_mid+chip_height//2), radius=8,
                                fill=accent if button else "#293853")
            ink = "#152339" if button else FG
        else:
            ink = MUTED
        d.text((x+width/2, y_mid), token, font=f, fill=ink, anchor="mm")
        x += width+gap


def move_card(path, fighter_name, move, positions, size):
    accent = MODE_COLORS.get(move.mode, TEAL)
    image, d, margin_x = backdrop(accent, "GOLPES DE ARCADE", size)
    w, h = size
    tag = move.mode or "DM/SDM"
    pill_font = font(round(h*0.024), "mono")
    pill_width = max(round(w*0.13), 25+round(d.textlength(tag, font=pill_font)))
    pill_top = round(h*0.15)
    d.rounded_rectangle((margin_x, pill_top, margin_x+pill_width, pill_top+round(h*0.047)), radius=7, fill=accent)
    d.text((margin_x+pill_width/2, pill_top+round(h*0.0235)), tag, font=pill_font, fill="#142033", anchor="mm")
    text_block(d, fighter_name, margin_x, round(h*0.23), w-2*margin_x, round(h*0.072), 32, fill=MUTED)
    text_block(d, move.name, margin_x, round(h*0.32), w-2*margin_x, round(h*0.2), 57)
    draw_command(d, input_to_arrows(move.command), accent, size, margin_x)
    damage_font = font(round(h*0.03), "bold")
    d.rounded_rectangle((margin_x, round(h*0.82), margin_x+round(w*0.24), round(h*0.9)), radius=8,
                        fill="#131D32", outline=DIVIDER, width=2)
    d.text((margin_x+round(w*0.12), round(h*0.86)), f"DANO {int(round(float(move.damage)))}", font=damage_font, fill=RED, anchor="mm")
    fighter_pos, move_pos = positions
    d.text((margin_x, round(h*0.945)), f"LUTADOR  {fighter_pos[0]:02d}/{fighter_pos[1]:02d}",
           font=font(round(h*0.022), "mono"), fill=MUTED, anchor="lm")
    d.text((w - margin_x, round(h*0.945)), f"GOLPE  {move_pos[0]:03d}/{move_pos[1]:03d}",
           font=font(round(h*0.022), "mono"), fill=MUTED, anchor="rm")
    image.save(path)


def coverage_card(path, included, total, fighters, total_fighters, size, invalid, ending=False):
    partial = included != total
    accent = GOLD if partial else TEAL
    image, d, margin_x = backdrop(accent, "COBERTURA" if ending else "GOLPES DE ARCADE", size)
    w, h = size
    d.text((margin_x, round(h*0.17)), "GOLPES DM/SDM DE ARCADE", font=font(round(h*0.024), "mono"), fill=accent, anchor="lm")
    heading = "Cobertura parcial" if partial else "Todos os golpes do manifesto"
    if not ending:
        heading = "KOF ’98 Arcade"
    text_block(d, heading, margin_x, round(h*0.25), w-2*margin_x, round(h*0.19), 71)
    left, top = margin_x, round(h*0.47)
    right, bottom = w - margin_x, round(h*0.73)
    d.rounded_rectangle((left, top, right, bottom), radius=15, fill="#131D32", outline=DIVIDER, width=2)
    d.text((left+24, top+round(h*0.06)), f"{included} de {total} golpes com vídeo válido", font=font(round(h*0.038), "bold"),
           fill=FG, anchor="lm")
    d.text((left+24, top+round(h*0.115)), f"{fighters} de {total_fighters} lutadores com clipes", font=font(round(h*0.033)),
           fill=MUTED, anchor="lm")
    note = (f"{len(invalid)} golpe(s) listado(s) no sumário por arquivo ou dano inválido" if invalid
            else "Cobertura parcial do manifesto" if partial
            else "Todos os registros válidos do manifesto estão incluídos")
    d.text((left+24, top+round(h*0.175)), note, font=font(round(h*0.029), "bold"), fill=accent, anchor="lm")
    d.text((margin_x, round(h*0.945)), "PIXEL ORIGINAL 320×224  /  ÁUDIO DO JOGO EM ESTÉREO", font=font(round(h*0.02), "mono"),
           fill=MUTED, anchor="lm")
    image.save(path)


def ffmpeg(args):
    result = subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-xerror", *args],
                            stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    if result.returncode:
        raise ValueError(result.stderr.strip() or f"ffmpeg retornou {result.returncode}")


def probe(path):
    result = subprocess.run([
        "ffprobe", "-v", "error", "-show_entries",
        "stream=codec_type,width,height,channels,r_frame_rate,avg_frame_rate,nb_frames,pix_fmt,codec_name:format=duration",
        "-of", "json", str(path),
    ], capture_output=True, text=True, check=False)
    if result.returncode:
        raise ValueError(result.stderr.strip() or f"ffprobe retornou {result.returncode}")
    return json.loads(result.stdout)


def fps_fraction(value):
    try:
        fps = Fraction(value)
    except (TypeError, ValueError, ZeroDivisionError):
        return Fraction(0)
    return fps if fps > 0 else Fraction(0)


def normalized_video_path(cache, key):
    return cache / f"norm{key}.mp4", cache / f"norm{key}.pcm"


def video_options(preset, threads):
    # Cada segmento começa com IDR e sem prerrolagem de B-frame; assim o corte
    # final copia o vídeo em limites exatos de quadro.
    return ["-an", "-c:v", "libx264", "-threads:v", str(threads), "-preset", preset,
            "-crf", "16", "-bf", "0", "-pix_fmt", "yuv420p",
            "-color_range", "tv", "-colorspace", "smpte170m", "-color_primaries", "smpte170m",
            "-color_trc", "smpte170m", "-video_track_timescale", str(FPS.numerator)]


def scale_filter(width, height, size):
    target_w, target_h = size
    # amplie com vizinho mais próximo preservando a razão, centralize com pad
    return (f"fps={FPS}:start_time=0,"
            f"scale={target_w}:{target_h}:force_original_aspect_ratio=decrease:flags=neighbor,"
            f"pad={target_w}:{target_h}:(ow-iw)/2:(oh-ih)/2:color=black,setsar=1")


def normalize(move, key, cache, opts, size):
    if move.file is None or not move.file.is_file():
        raise ValueError("arquivo ausente")
    streams = probe(move.file)["streams"]
    video = next((s for s in streams if s["codec_type"] == "video"), {})
    audio = next((s for s in streams if s["codec_type"] == "audio"), {})
    if not video:
        raise ValueError("sem trilha de vídeo")
    if audio.get("channels") != 2:
        raise ValueError("não contém áudio estéreo de jogo")
    source_fps = max(fps_fraction(video.get("avg_frame_rate")), fps_fraction(video.get("r_frame_rate")))
    if source_fps and abs(float(source_fps - FPS)) > 1.5:
        raise ValueError(f"fps inesperado para MAME: {float(source_fps):.4f}")
    if video.get("pix_fmt") not in {"rgb24", "bgr24", "yuv420p", "yuvj420p", "yuv444p", "rgba", "bgra"}:
        raise ValueError(f"pixel format não suportado: {video.get('pix_fmt')}")
    video_path, pcm_path = normalized_video_path(cache, key)
    target_w, target_h = size
    width, height = int(video.get("width") or 0), int(video.get("height") or 0)
    if width < 1 or height < 1:
        raise ValueError("dimensões de vídeo inválidas")
    if video_path.exists() and pcm_path.exists():
        try:
            cached = probe(video_path)["streams"][0]
            if (int(cached.get("width") or 0), int(cached.get("height") or 0)) == size:
                frames = int(cached["nb_frames"])
                if frames >= 1:
                    return Clip(move, video_path, pcm_path, frames)
        except (ValueError, OSError, KeyError, IndexError):
            pass
    try:
        ffmpeg(["-filter_threads", "1", "-noautorotate", "-i", str(move.file),
                "-map", "0:v:0", "-vf", scale_filter(width, height, size),
                *opts, str(video_path),
                "-map", "0:a:0", "-vn", "-af", f"aresample={AUDIO_RATE}:async=1:first_pts=0",
                "-ac", "2", "-c:a", "pcm_s16le", "-f", "s16le", str(pcm_path)])
        frames = int(probe(video_path)["streams"][0]["nb_frames"])
        if frames < 1 or pcm_path.stat().st_size < SAMPLE_BYTES:
            raise ValueError("vídeo ou áudio vazio")
    except (ValueError, OSError, KeyError, IndexError):
        video_path.unlink(missing_ok=True)
        pcm_path.unlink(missing_ok=True)
        raise
    return Clip(move, video_path, pcm_path, frames)


def frame_ticks(frames, rate):
    return round(frames * rate / FPS)


def card_to_video(path, seconds, opts):
    frames = round(seconds * FPS)
    output = path.with_suffix(".mp4")
    ffmpeg(["-filter_threads", "1", "-loop", "1", "-framerate", str(FPS), "-i", str(path),
            "-map", "0:v:0", "-vf", "scale=iw:ih:out_color_matrix=bt601,setsar=1",
            "-frames:v", str(frames), *opts, str(output)])
    return output, frames


def chapter_escape(title):
    return re.sub(r"([\\=;#])", r"\\\1", title)


def write_chapters(path, chapters, end):
    lines = [";FFMETADATA1", "title=KOF ’98 Arcade — DM/SDM", "language=por"]
    for i, (title, start) in enumerate(chapters):
        stop = chapters[i+1][1] if i+1 < len(chapters) else end
        lines.extend(["[CHAPTER]", f"TIMEBASE=1/{FPS.numerator}",
                      f"START={start*FPS.denominator}", f"END={stop*FPS.denominator}",
                      f"title={chapter_escape(title)}"])
    path.write_text("\n".join(lines)+"\n", encoding="utf-8")


class Timeline:
    def __init__(self, tmp):
        self.frames = 0
        self.segments = []
        self.chapters = []
        self.audio = tmp / "audio.pcm"

    def chapter(self, title):
        self.chapters.append((title, self.frames))

    def append(self, segment, frames, pcm=None):
        start, end = self.frames, self.frames + frames
        duration_us = frame_ticks(end, 1000000) - frame_ticks(start, 1000000)
        self.segments.append(f"file '{segment.resolve()}'\nduration {duration_us}us\n")
        # Quantize contra a linha do tempo global, não contra cada segmento.
        size = SAMPLE_BYTES * (frame_ticks(end, AUDIO_RATE) - frame_ticks(start, AUDIO_RATE))
        with self.audio.open("ab") as dest:
            if pcm is not None:
                # copie sem apagar: o cache de normalização pode ser reutilizado
                with pcm.open("rb") as src:
                    data = src.read(size)
                dest.write(data)
                size -= len(data)
            if size:
                dest.write(bytes(size))
        self.frames = end

    def mux(self, tmp, output):
        concat = tmp / "video.ffconcat"
        concat.write_text("ffconcat version 1.0\n"+"".join(self.segments), encoding="utf-8")
        metadata = tmp / "chapters.ffmetadata"
        write_chapters(metadata, self.chapters, self.frames)
        output.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(prefix=f".{output.stem}-", suffix=".mp4",
                                         dir=output.parent, delete=False) as f:
            staged = Path(f.name)
        try:
            ffmpeg(["-f", "concat", "-safe", "0", "-i", str(concat),
                    "-f", "s16le", "-ar", str(AUDIO_RATE), "-ac", "2", "-i", str(self.audio),
                    "-f", "ffmetadata", "-i", str(metadata), "-map", "0:v:0", "-map", "1:a:0",
                    "-map_metadata", "2", "-map_chapters", "2", "-c:v", "copy", "-c:a", "aac",
                    "-b:a", "192k", "-video_track_timescale", str(FPS.numerator),
                    "-movflags", "+faststart", str(staged)])
            duration = float(probe(staged)["format"]["duration"])
            staged.replace(output)
        finally:
            staged.unlink(missing_ok=True)
        return duration


def target_size(moves, default=(320, 224)):
    """Quadro de saída consistente: 3× o tamanho nativo dominante dos clipes."""
    counts = {}
    for move in moves:
        try:
            video = next(s for s in probe(move.file)["streams"] if s["codec_type"] == "video")
            size = (int(video.get("width") or 0), int(video.get("height") or 0))
            if size[0] > 0 and size[1] > 0:
                counts[size] = counts.get(size, 0) + 1
        except (OSError, ValueError, KeyError):
            continue
    native = max(counts, key=counts.get) if counts else default
    return native[0] * 3, native[1] * 3


def render(args, tmp):
    data = json.loads(args.manifest.read_text(encoding="utf-8"))
    fighters = validate_manifest(data)
    base = args.manifest.parent
    valid, invalid = collect_moves(fighters, base)
    for entry in invalid:
        fighter_name = display_name(entry.move.fighter)
        print(f"Listado como inválido: {fighter_name} / {entry.move.name} — {'; '.join(entry.reasons)}",
              file=sys.stderr, flush=True)
    total = len(valid) + len(invalid)
    if args.require_complete and invalid:
        raise ValueError(f"{len(invalid)} golpe(s) inválido(s) no manifesto; modo completo cancelado")
    if not valid:
        raise ValueError("nenhum golpe válido no manifesto; nenhum vídeo foi gerado")
    opts = video_options(args.preset, args.threads)
    size = target_size(valid)
    print(f"Quadro de saída: {size[0]}×{size[1]} a {float(FPS):.4f} fps", file=sys.stderr, flush=True)

    cache = args.cache.resolve() if args.cache else tmp
    cache.mkdir(parents=True, exist_ok=True)
    clips = {}
    for position, move in enumerate(valid, 1):
        fighter_name = display_name(move.fighter)
        try:
            stat = move.file.stat()
            digest = hashlib.sha1(
                f"{move.file}|{stat.st_size}|{stat.st_mtime_ns}|{size[0]}x{size[1]}".encode()
            ).hexdigest()[:16]
            clip = normalize(move, digest, cache, opts, size)
        except (ValueError, OSError, KeyError, IndexError) as exc:
            invalid.append(InvalidMove(move, [str(exc)]))
            print(f"Listado como inválido: {fighter_name} / {move.name} — {exc}", file=sys.stderr, flush=True)
            continue
        clips[move.index] = clip
        print(f"Incluído: {fighter_name} / {move.name}", file=sys.stderr, flush=True)
    valid = [move for move in valid if move.index in clips]
    if not valid:
        raise ValueError("nenhum clipe utilizável após a validação; nenhum vídeo foi gerado")

    timeline = Timeline(tmp)
    included = len(valid)
    fighter_names = []
    per_fighter = {}
    for fighter in fighters:
        name = display_name(fighter)
        selected = [m for m in valid if m.fighter is fighter]
        per_fighter[name] = selected
        if selected:
            fighter_names.append(name)

    intro = tmp / "intro.png"
    coverage_card(intro, included, total, len(fighter_names), len(fighters), size, invalid)
    timeline.chapter("Abertura")
    timeline.append(*card_to_video(intro, 2.5, opts))
    number = 0
    coverage = {}
    for fighter in fighters:
        name = display_name(fighter)
        selected = per_fighter.get(name, [])
        included_moves = []
        coverage[name] = {"included": included_moves,
                          "invalid": [{"name": e.move.name, "reasons": e.reasons}
                                      for e in invalid if display_name(e.move.fighter) == name]}
        if not selected:
            continue
        timeline.chapter(name)
        for position, move in enumerate(selected, 1):
            if args.limit is not None and number >= args.limit:
                break
            number += 1
            clip = clips[move.index]
            card = tmp / f"card{number:04d}.png"
            move_card(card, name, move, ((position, len(selected)), (number, included)), size)
            card_start = timeline.frames
            timeline.append(*card_to_video(card, 2.0, opts))
            game_start = timeline.frames
            timeline.append(clip.video, clip.frames, clip.pcm)
            included_moves.append({
                "name": move.name, "command": move.command, "mode": move.mode,
                "damage": move.damage, "file": str(move.file.relative_to(base)),
                "card_start_frame": card_start, "game_start_frame": game_start,
                "game_frames": clip.frames,
            })
    outro = tmp / "outro.png"
    coverage_card(outro, included, total, len(fighter_names), len(fighters), size, invalid, ending=True)
    timeline.chapter("Cobertura")
    timeline.append(*card_to_video(outro, 3.0, opts))

    duration = timeline.mux(tmp, args.out)
    summary = {
        "output": str(args.out), "duration": duration, "frames": timeline.frames,
        "fps": f"{FPS.numerator}/{FPS.denominator}",
        "segments": len(timeline.segments), "moves": included, "manifest_moves": total,
        "partial_coverage": included != total,
        "invalid_moves": [{"fighter": display_name(e.move.fighter), "name": e.move.name,
                           "file": str(e.move.file.relative_to(base)) if e.move.file else None,
                           "reasons": e.reasons}
                          for e in invalid],
        "captured_characters": len(fighter_names), "manifest_characters": len(fighters),
        "missing_characters": [name for name, selected in per_fighter.items() if not selected],
        "chapters": [{"title": title, "start_frame": start} for title, start in timeline.chapters],
        "fighters": coverage,
    }
    args.summary.parent.mkdir(parents=True, exist_ok=True)
    args.summary.write_text(json.dumps(summary, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    print(f"{args.out} — {included}/{total} golpes, {len(fighter_names)}/{len(fighters)} lutadores\n"
          f"Validação por golpe: {args.summary}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, required=True,
                        help="JSON com fighters[].moves[]; caminhos relativos ao manifesto")
    parser.add_argument("--out", type=Path, required=True, help="vídeo MP4 de saída")
    parser.add_argument("--summary", type=Path, help="JSON de validação (padrão: <out>.summary.json)")
    parser.add_argument("--tmp", type=Path, default=Path("/tmp/opencode/kof98_arcade_edit"))
    parser.add_argument("--cache", type=Path,
                        help="diretório para reutilizar clipes já normalizados entre execuções")
    parser.add_argument("--keep", action="store_true", help="preserve os arquivos intermediários")
    parser.add_argument("--require-complete", action="store_true",
                        help="falhe se qualquer golpe for inválido ou faltar arquivo/dano")
    parser.add_argument("--preset", default="veryfast", help="preset do libx264 (padrão: veryfast)")
    parser.add_argument("--threads", type=int, default=2, help="threads por codificação de vídeo")
    parser.add_argument("--limit", type=int, help="opção de diagnóstico: monte no máximo N golpes")
    args = parser.parse_args()
    if args.threads < 1:
        parser.error("--threads deve ser positivo")
    args.manifest = args.manifest.resolve()
    args.out = args.out.resolve()
    args.summary = (args.summary or args.out.with_suffix(".summary.json")).resolve()
    if not args.manifest.is_file():
        parser.error(f"manifesto ausente: {args.manifest}")
    if args.out in {args.manifest, args.summary} or args.summary == args.manifest:
        parser.error("as saídas devem ser arquivos distintos do manifesto")
    try:
        args.tmp.mkdir(parents=True, exist_ok=True)
        if args.keep:
            tmp = Path(tempfile.mkdtemp(prefix="edit-", dir=args.tmp))
            print(f"Intermediários: {tmp}", file=sys.stderr, flush=True)
            render(args, tmp)
        else:
            with tempfile.TemporaryDirectory(prefix="edit-", dir=args.tmp) as directory:
                render(args, Path(directory))
    except (KeyError, TypeError, ValueError, OSError) as exc:
        print(f"Erro na montagem: {exc}", file=sys.stderr)
        return 1
    return 0




if __name__ == "__main__":
    raise SystemExit(main())
