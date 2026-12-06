#!/usr/bin/env python3
"""Monte um guia de supers/MAX do KOF ’98 SNES a partir dos relatórios de captura."""

import argparse
from collections import defaultdict
from dataclasses import dataclass
from fractions import Fraction
from functools import lru_cache
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / "work" / "super_takes"
OUT = ROOT / "work" / "videos" / "kof98_all_supers_max.mp4"
NATIVE_SIZE = (256, 224)
SIZE = tuple(x * 3 for x in NATIVE_SIZE)
FPS = Fraction("60.0988")
AUDIO_RATE = 48000
SAMPLE_BYTES = 4  # stereo s16le
FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")

DISPLAY = {
    "omegarugal": "OMEGA RUGAL", "kyonests": "KYO NESTS", "kyoash": "KYO ASH",
    "mrkarate": "MR. KARATE", "duckking": "DUCK KING", "heavyd": "HEAVY D!",
    "mrbig": "MR. BIG", "chunli": "CHUN-LI", "mary": "BLUE MARY",
}
FG = "#F7F2E8"
MUTED = "#A7B6CE"
TEAL = "#60E4DA"
GOLD = "#FFCC70"
DIVIDER = "#344462"
ARROWS = "←↑→↓↖↗↘↙"


@dataclass
class Take:
    row: dict
    file: Path
    report: Path


@dataclass
class Clip:
    take: Take
    video: Path
    pcm: Path
    frames: int


def clean(text):
    return " ".join(text.split()) if isinstance(text, str) else ""


def fighter_title(name, info):
    return (clean(info.get("display")) or DISPLAY.get(name, name.replace("_", " "))).upper()


def move_title(expected, row):
    for field in ("label", "display"):
        for source in (expected, row):
            title = clean(source.get(field))
            if (title and title.upper() not in {"SUPER", "MAX", "NORMAL"}
                    and not re.search(r"\bspecial_", title, flags=re.I)
                    and not re.fullmatch(r"(?=.*\d)[0-9ABCD+ ]+", title, flags=re.I)):
                return re.sub(r"\b(weak|strong)\b", lambda m: {
                    "weak": "fraco", "strong": "forte",
                }[m[0].lower()], title, flags=re.I)
    return f"Golpe especial — SID {expected['sid']}"


def move_key(item):
    return int(item["cat"]), int(item["sid"])


def reports_from(paths):
    candidates, observations = defaultdict(list), defaultdict(list)
    issues = []
    for path in paths:
        report = (path if path.is_file() or path.suffix.lower() == ".json"
                  else path / "capture_report.json").resolve()
        try:
            data = json.loads(report.read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            issues.append(f"{report}: {exc}")
            continue
        if not isinstance(data, dict):
            issues.append(f"{report}: esperava um objeto por lutador")
            continue
        for fighter, info in data.items():
            if not isinstance(info, dict) or not isinstance(info.get("results", []), list):
                issues.append(f"{report}: dados inválidos para {fighter}")
                continue
            for error in info.get("errors") or []:
                issues.append(f"{report} / {fighter}: {error}")
            for row in info.get("results", []):
                try:
                    key = (fighter, *move_key(row))
                except (KeyError, TypeError, ValueError):
                    issues.append(f"{report} / {fighter}: resultado sem cat/SID válido")
                    continue
                if row.get("accepted") is not True:
                    observations[key].append("captura não aceita pelo relatório")
                elif not clean(row.get("file")):
                    observations[key].append("relatório aceitou a captura, mas não indicou arquivo")
                else:
                    candidates[key].append(Take(row, (report.parent / row["file"]).resolve(), report))
    return candidates, observations, issues


@lru_cache(maxsize=None)
def font(size, style="regular"):
    filename = {"regular": "DejaVuSans.ttf", "bold": "DejaVuSans-Bold.ttf",
                "title": "DejaVuSansCondensed-Bold.ttf", "mono": "DejaVuSansMono-Bold.ttf"}[style]
    try:
        return ImageFont.truetype(str(FONT_DIR / filename), size)
    except OSError:
        return ImageFont.truetype(filename, size)


def backdrop(accent, section):
    image = Image.new("RGB", SIZE)
    d = ImageDraw.Draw(image)
    w, h = SIZE
    for y in range(h):
        d.line((0, y, w, y), fill=(13 + 8*y//h, 21 + 7*y//h, 38 + 10*y//h))
    for x in range(545, 1030, 26):
        d.line((x, 89, x-239, 601), fill="#202C44", width=2)
    d.line((49, 79, 719, 79), fill=DIVIDER, width=2)
    d.line((49, 79, 147, 79), fill=accent, width=4)
    d.line((49, 600, 719, 600), fill=DIVIDER, width=2)
    d.text((49, 47), "KOF ’98  /  SNES", font=font(18, "mono"), fill=FG, anchor="lm")
    d.text((719, 47), section, font=font(16, "mono"), fill=MUTED, anchor="rm")
    return image, d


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


def draw_command(d, command, accent):
    d.rounded_rectangle((49, 407, 719, 551), radius=15, fill="#131D32", outline=DIVIDER, width=2)
    d.text((73, 435), "COMANDO", font=font(16, "mono"), fill=accent, anchor="lm")
    if not command:
        d.text((73, 494), "Não informado no relatório nem no catálogo", font=font(23),
               fill=MUTED, anchor="lm")
        return
    command = re.sub(r"\b(?:CHG|CHARGE)\b", "CARGA", command, flags=re.I)
    tokens = re.findall(rf"[{ARROWS}+,/]|[^{ARROWS}+,/\s]+", command)
    separators = {"+", "/", ","}
    for pt in range(30, 19, -1):
        f = font(pt, "bold")
        pad = 8 if pt >= 25 else 5
        gap = 5
        widths = [round(d.textlength(t, font=f)) + (2*pad if t not in separators else 0)
                  for t in tokens]
        if sum(widths) + gap*(len(tokens)-1) <= 624:
            break
    else:
        text_block(d, " ".join(tokens), 73, 461, 622, 78, 25, style="bold")
        return
    x = 73
    for token, width in zip(tokens, widths):
        if token not in separators:
            button = token.upper() in {"A", "B", "X", "Y", "L", "R"}
            d.rounded_rectangle((x, 467, x+width, 520), radius=8,
                                fill=accent if button else "#293853")
            ink = "#152339" if button else FG
        else:
            ink = MUTED
        d.text((x+width/2, 494), token, font=f, fill=ink, anchor="mm")
        x += width+gap


def make_move_card(path, fighter, title, command, cat, fighter_pos, overall_pos):
    tag = {3: "SUPER", 4: "MAX"}.get(cat, f"CAT. {cat}")
    accent = GOLD if cat == 4 else TEAL
    image, d = backdrop(accent, "GUIA DE GOLPES")
    pill_width = max(102, 25+round(d.textlength(tag, font=font(17, "mono"))))
    d.rounded_rectangle((49, 114, 49+pill_width, 149), radius=7, fill=accent)
    d.text((49+pill_width/2, 132), tag, font=font(17, "mono"), fill="#142033", anchor="mm")
    text_block(d, fighter, 49, 171, 670, 54, 32, fill=MUTED)
    text_block(d, title, 49, 240, 670, 151, 57)
    draw_command(d, command, accent)
    d.text((49, 631), f"LUTADOR  {fighter_pos[0]:02d}/{fighter_pos[1]:02d}",
           font=font(16, "mono"), fill=MUTED, anchor="lm")
    d.text((719, 631), f"GOLPE  {overall_pos[0]:03d}/{overall_pos[1]:03d}",
           font=font(16, "mono"), fill=MUTED, anchor="rm")
    image.save(path)


def make_coverage_card(path, captured, total, fighters, total_fighters, ending=False):
    partial = captured != total
    accent = GOLD if partial else TEAL
    image, d = backdrop(accent, "COBERTURA" if ending else "GUIA DE GOLPES")
    d.text((49, 130), "CAPTURAS DE JOGABILIDADE", font=font(18, "mono"), fill=accent, anchor="lm")
    heading = "Cobertura parcial" if partial else "Cobertura do catálogo"
    if not ending:
        heading = "Supers e MAX"
    text_block(d, heading, 49, 187, 670, 145, 71)
    d.rounded_rectangle((49, 357, 719, 552), radius=15, fill="#131D32", outline=DIVIDER, width=2)
    d.text((73, 403), f"{captured} de {total} golpes com captura", font=font(29, "bold"),
           fill=FG, anchor="lm")
    d.text((73, 453), f"{fighters} de {total_fighters} lutadores com clipes", font=font(25),
           fill=MUTED, anchor="lm")
    note = (f"{total-captured} sem captura utilizável nesta edição" if ending and partial
            else "Cobertura parcial do catálogo" if partial
            else "Todos os registros deste catálogo estão incluídos")
    d.text((73, 507), note, font=font(22, "bold"), fill=accent, anchor="lm")
    d.text((49, 631), "PIXEL ORIGINAL ×3  /  ÁUDIO DO JOGO EM ESTÉREO", font=font(15, "mono"),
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
        "stream=codec_type,width,height,channels,nb_frames:format=duration", "-of", "json", str(path),
    ], capture_output=True, text=True, check=False)
    if result.returncode:
        raise ValueError(result.stderr.strip() or f"ffprobe retornou {result.returncode}")
    return json.loads(result.stdout)


def video_options(preset, threads):
    # Each segment starts with an IDR and has no B-frame decode preroll. Thus
    # the final cut can stream-copy the video at exact frame boundaries.
    return ["-an", "-c:v", "libx264", "-threads:v", str(threads), "-preset", preset,
            "-crf", "16", "-bf", "0", "-pix_fmt", "yuv420p",
            "-color_range", "tv", "-colorspace", "smpte170m", "-color_primaries", "smpte170m",
            "-color_trc", "smpte170m", "-video_track_timescale", str(FPS.numerator)]


def normalize(take, path, opts):
    if not take.file.is_file():
        raise ValueError("arquivo ausente")
    streams = probe(take.file)["streams"]
    video = next((s for s in streams if s["codec_type"] == "video"), {})
    audio = next((s for s in streams if s["codec_type"] == "audio"), {})
    if (video.get("width"), video.get("height")) != NATIVE_SIZE:
        raise ValueError("não é vídeo SNES nativo de 256×224")
    if audio.get("channels") != 2:
        raise ValueError("não contém áudio estéreo de jogo")
    video_path, pcm_path = path.with_suffix(".mp4"), path.with_suffix(".pcm")
    try:
        ffmpeg(["-filter_threads", "1", "-noautorotate", "-i", str(take.file),
                "-map", "0:v:0", "-vf", f"fps={FPS}:start_time=0,scale=iw*3:ih*3:flags=neighbor,setsar=1",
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
    return Clip(take, video_path, pcm_path, frames)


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
    # The timestamp units match the video track time scale, not rounded clip durations.
    lines = [";FFMETADATA1", "title=KOF ’98 SNES — Supers e MAX", "language=por"]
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
        self.segments.append(f"file {segment.name}\nduration {duration_us}us\n")
        # Quantize against the global timeline, not against each segment. Encode
        # AAC only once so the cuts do not accumulate priming/padding gaps.
        size = SAMPLE_BYTES * (frame_ticks(end, AUDIO_RATE) - frame_ticks(start, AUDIO_RATE))
        with self.audio.open("ab") as dest:
            if pcm is not None:
                with pcm.open("rb") as src:
                    data = src.read(size)
                dest.write(data)
                size -= len(data)
                pcm.unlink()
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
            ffmpeg(["-f", "concat", "-safe", "1", "-i", str(concat),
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


def render(args, tmp):
    catalog = json.loads(args.catalog.read_text(encoding="utf-8"))
    if args.fighters:
        unknown = [key for key in args.fighters if key not in catalog]
        if unknown:
            raise ValueError(f"lutadores fora do catálogo: {', '.join(unknown)}")
        if len(set(args.fighters)) != len(args.fighters):
            raise ValueError("--fighters contém lutadores repetidos")
        catalog = {key: catalog[key] for key in args.fighters}
    candidates, observations, issues = reports_from(args.capture)
    opts = video_options(args.preset, args.threads)
    fighters = {}
    total = captured = 0
    for fighter, info in catalog.items():
        name = fighter_title(fighter, info)
        selected, missing = [], []
        fighters[fighter] = (name, selected, missing)
        seen = set()
        for expected in info["entries"]:
            cat, sid = move_key(expected)
            key = (fighter, cat, sid)
            if key in seen:
                raise ValueError(f"entrada repetida no catálogo: {fighter}, cat={cat}, SID={sid}")
            seen.add(key)
            total += 1
            errors = []
            for take in reversed(candidates.get(key, [])):
                if take.file in {args.out, args.summary}:
                    raise ValueError(f"a saída não pode sobrescrever o clipe de origem: {take.file}")
                try:
                    clip = normalize(take, tmp / f"game{total:04d}", opts)
                except (ValueError, OSError, KeyError, IndexError) as exc:
                    errors.append(f"{take.file}: {exc}")
                    continue
                selected.append((expected, clip))
                captured += 1
                print(f"Incluído: {name} / SID {sid} ({cat})", file=sys.stderr, flush=True)
                break
            else:
                missing.append({"cat": cat, "sid": sid, "title": move_title(expected, {}),
                                "reasons": list(dict.fromkeys(errors + observations.get(key, [])))
                                or ["sem registro nos relatórios informados"]})
                print(f"Ausente: {name} / SID {sid} ({cat}) — {missing[-1]['reasons'][0]}",
                      file=sys.stderr, flush=True)
            issues.extend(errors)
    for issue in issues:
        print(f"Aviso: {issue}", file=sys.stderr)
    if not captured:
        raise ValueError("nenhum clipe aceito e utilizável; nenhum vídeo foi gerado")
    if args.require_complete and captured != total:
        raise ValueError(f"somente {captured}/{total} golpes disponíveis; modo completo cancelado")

    with_clips = sum(bool(selected) for _, selected, _ in fighters.values())
    timeline = Timeline(tmp)
    intro = tmp / "intro.png"
    make_coverage_card(intro, captured, total, with_clips, len(fighters))
    timeline.chapter("Abertura")
    timeline.append(*card_to_video(intro, 2.5, opts))
    number = 0
    fighter_coverage = {}
    for fighter, (name, selected, missing) in fighters.items():
        included = []
        fighter_coverage[fighter] = {"name": name, "included": included, "missing": missing}
        if not selected:
            continue
        timeline.chapter(name)
        for position, (expected, clip) in enumerate(selected, 1):
            if args.limit is not None and number >= args.limit:
                break
            number += 1
            cat, sid = move_key(expected)
            row = clip.take.row
            title = move_title(expected, row)
            command = clean(row.get("command")) or clean(expected.get("command"))
            card = tmp / f"card{number:04d}.png"
            make_move_card(card, name, title, command, cat, (position, len(selected)), (number, captured))
            card_start = timeline.frames
            timeline.append(*card_to_video(card, 2.0, opts))
            game_start = timeline.frames
            timeline.append(clip.video, clip.frames, clip.pcm)
            included.append({"cat": cat, "sid": sid, "title": title, "command": command,
                             "damage": row.get("damage"), "file": str(clip.take.file),
                             "report": str(clip.take.report), "card_start_frame": card_start,
                             "game_start_frame": game_start, "game_frames": clip.frames})
    outro = tmp / "outro.png"
    make_coverage_card(outro, captured, total, with_clips, len(fighters), ending=True)
    timeline.chapter("Cobertura")
    timeline.append(*card_to_video(outro, 3.0, opts))

    duration = timeline.mux(tmp, args.out)
    summary = {
        "output": str(args.out), "duration": duration, "frames": timeline.frames, "fps": str(FPS),
        "segments": len(timeline.segments), "moves": captured, "catalog_moves": total,
        "partial_coverage": captured != total,
        "captured_characters": with_clips, "catalog_characters": len(fighters),
        "missing_characters": [key for key, (_, selected, _) in fighters.items() if not selected],
        "chapters": [{"title": title, "start_frame": start} for title, start in timeline.chapters],
        "fighters": fighter_coverage, "report_issues": issues,
    }
    args.summary.parent.mkdir(parents=True, exist_ok=True)
    args.summary.write_text(json.dumps(summary, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    print(f"{args.out} — {captured}/{total} golpes, {with_clips}/{len(fighters)} lutadores\n"
          f"Cobertura por golpe: {args.summary}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture", nargs="+", type=Path, default=[WORK],
                        help="diretórios de captura ou relatórios; a última captura utilizável vence")
    parser.add_argument("--catalog", type=Path, default=ROOT / "work/supers_catalog.json")
    parser.add_argument("--fighters", nargs="+", metavar="ID",
                        help="inclua só estes lutadores do catálogo, nesta ordem (ex.: --fighters "
                             "terry andy joe); padrão: todos, na ordem do catálogo")
    parser.add_argument("--out", type=Path, default=OUT, help="vídeo MP4 de saída")
    parser.add_argument("--summary", type=Path, help="JSON de cobertura (padrão: <out>.summary.json)")
    parser.add_argument("--tmp", type=Path, default=Path("/tmp/opencode/supers_edit"))
    parser.add_argument("--keep", action="store_true", help="preserve os arquivos intermediários")
    parser.add_argument("--require-complete", action="store_true", help="não exporte uma montagem parcial")
    parser.add_argument("--preset", default="veryfast", help="preset do libx264 (padrão: veryfast)")
    parser.add_argument("--threads", type=int, default=2, help="threads por codificação de vídeo")
    parser.add_argument("--limit", type=int, help="opção de diagnóstico: monte no máximo N golpes")
    args = parser.parse_args()
    if args.threads < 1:
        parser.error("--threads deve ser positivo")
    args.out = args.out.resolve()
    args.summary = (args.summary or args.out.with_suffix(".summary.json")).resolve()
    protected = {args.catalog.resolve()}
    for p in args.capture:
        protected.update({p.resolve(), (p / "capture_report.json").resolve()})
    if args.out == args.summary or {args.out, args.summary} & protected:
        parser.error("as saídas devem ser arquivos distintos do catálogo e dos relatórios")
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
