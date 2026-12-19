#!/usr/bin/env python3
"""Grava o showcase HITBOX ON: 64 lutadores em 32 lutas (1 round cada).

Usa o núcleo Snes9x libretro sem janela.  Cada luta é CPU vs CPU (nível 9),
começa já no round 1 (a apresentação é pulada), e a gravação para quando o
round acaba (K.O. ou TIME OVER + banner).  A opção OPTIONS > HITBOX fica ON
durante todas as lutas.

Como o overlay de hitboxes custa tempo de CPU e o jogo pode repetir quadros
em frames pesados, o script grava apenas os quadros efetivamente
apresentados (framecnt mudou) e os reproduz a 60 fps, mantendo a lógica em
velocidade normal.  O áudio capturado do emulador é re-acelerado pelo mesmo
fator para casar com a duração do vídeo.

    python3 tools/capture_hitbox_showcase.py \
        --output work/videos/hitbox_showcase_2026-12-19.mp4
"""
import argparse
import ctypes as C
import json
import math
import shutil
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from calibration.headless import Core                       # noqa: E402
from capture_bout_video import av_info, frame_rgb           # noqa: E402
from test_counter_grab_headless import boot_select, wait, tap, START  # noqa: E402
from test_roster import parse_tables                        # noqa: E402

CORE = "/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so"
ROM = ROOT / "kof98-snes.sfc"

# Botões SNES no mapeamento do libretro.
BTN = {"L": 10, "R": 11}
# Formas escondidas: célula do cursor (vem de parse_tables) + botões segurados.
HIDDEN_HELD = {
    "omegarugal": ("L", "R"),
    "kyonests": ("L",),
    "kyoash": ("R",),
    "mrkarate": ("L", "R"),
    "drdoom": ("L", "R"),
    "cj": ("L", "R"),
    "linfen": ("L", "R"),
    "sakuraclassic": ("L", "R"),
    "orochichris": ("L",),
    "orochishermie": ("L",),
    "orochiyashiro": ("L",),
}

DISPLAY = {
    "kyo": "Kyo", "iori": "Iori", "shingo": "Shingo", "rugal": "Rugal",
    "saisyu": "Saisyu", "heidern": "Heidern", "takuma": "Takuma",
    "clark": "Clark", "ralf": "Ralf", "leona": "Leona", "mature": "Mature",
    "vice": "Vice", "benimaru": "Benimaru", "daimon": "Daimon",
    "omegarugal": "Omega Rugal", "terry": "Terry", "andy": "Andy",
    "joe": "Joe", "ryo": "Ryo", "robert": "Robert", "yuri": "Yuri",
    "athena": "Athena", "kensou": "Kensou", "chin": "Chin", "king": "King",
    "mai": "Mai", "chizuru": "Chizuru", "kim": "Kim", "chang": "Chang",
    "choi": "Choi", "yashiro": "Yashiro", "shermie": "Shermie",
    "chris": "Chris", "yamazaki": "Yamazaki", "mary": "Blue Mary",
    "billy": "Billy", "lucky": "Lucky", "heavyd": "Heavy D!",
    "brian": "Brian", "geese": "Geese", "krauser": "Krauser",
    "mrbig": "Mr. Big", "eiji": "Eiji", "vega": "Vega (M. Bison)",
    "ryu": "Ryu", "ken": "Ken", "chunli": "Chun-Li", "sakura": "Sakura",
    "kasumi": "Kasumi", "duckking": "Duck King", "yuki": "Yuki",
    "kyonests": "Kyo Nests", "kyoash": "Kyo Ash", "mrkarate": "Mr. Karate",
    "orochichris": "Orochi Chris", "orochishermie": "Orochi Shermie",
    "orochiyashiro": "Orochi Yashiro", "orochi": "Orochi",
    "drdoom": "Dr. Doom", "jason": "Jason", "john": "John",
    "lucia": "Lucia", "cj": "CJ", "linfen": "Li-Fen",
    "sakuraclassic": "Sakura Classic",
}

HEADER_H = 56
SCALE = 2
GW, GH = 256, 224
VW, VH = GW * SCALE, GH * SCALE + HEADER_H


def lock_side(core, side, cid, roster):
    ch = roster[cid]
    cell = ch["cell"]
    held = {BTN[b] for b in HIDDEN_HELD.get(ch["name"], ())}
    scur = 0xF052 + side
    lock = 0x108E + side
    sel = 0x1085 + side
    for _ in range(10):
        core.ram[scur] = cell
        core.buttons[side] = set(held)
        core.step(4)
        core.buttons[side] = set(held) | {8}
        core.step(4)
        core.buttons[side] = set(held)
        core.step(4)
        core.buttons[side] = set()
        core.step(10)
        if core.ram[lock] == 1 and core.ram[sel] == cid:
            return
    raise AssertionError(
        f"não selecionou {ch['name']}: lock={core.ram[lock]} sel={core.ram[sel]}")


def make_header(font, subfont, scene_no, total, left, right):
    img = Image.new("RGB", (VW, HEADER_H), (12, 12, 20))
    draw = ImageDraw.Draw(img)
    title = f"{scene_no:02d}/{total:02d}   {left} vs {right}"
    draw.text((12, 6), title, font=font, fill=(240, 240, 248))
    draw.text((12, 33), "HITBOX ON  •  1 ROUND  •  CPU vs CPU",
              font=subfont, fill=(255, 214, 72))
    return img


class Recorder:
    def __init__(self, output, fps, sample_rate):
        self.fps = fps
        self.sample_rate = sample_rate
        self.output = output
        self.chunks = []
        self.rec_audio = False
        self.frames = 0
        self.emulated = 0
        self.proc = subprocess.Popen(
            ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo",
             "-pix_fmt", "rgb24", "-s", f"{VW}x{VH}", "-r", f"{fps:.4f}",
             "-i", "pipe:0", "-c:v", "libx264", "-preset", "veryfast",
             "-crf", "18", "-pix_fmt", "yuv420p", "-movflags",
             "+faststart", str(output)], stdin=subprocess.PIPE)
        self.font = self._font()
        self.subfont = self._subfont()

    @staticmethod
    def _font():
        for path in (
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        ):
            if Path(path).exists():
                return ImageFont.truetype(path, 20)
        return ImageFont.load_default()

    @staticmethod
    def _subfont():
        for path in (
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        ):
            if Path(path).exists():
                return ImageFont.truetype(path, 14)
        return ImageFont.load_default()

    def attach(self, core):
        @C.CFUNCTYPE(C.c_size_t, C.c_void_p, C.c_size_t)
        def audio_batch(data, count):
            if self.rec_audio and data and count:
                self.chunks.append(C.string_at(data, count * 4))
            return count
        self._audio_cb = audio_batch
        core.lib.retro_set_audio_sample_batch(audio_batch)
        core.capture_video = True

    def emit(self, core, header):
        if core.last_frame is None:
            return
        raw, w, h = frame_rgb(core.last_frame)
        game = Image.frombytes("RGB", (w, h), raw).resize(
            (w * SCALE, h * SCALE), Image.NEAREST)
        canvas = Image.new("RGB", (VW, VH), (12, 12, 20))
        canvas.paste(header, (0, 0))
        canvas.paste(game, (0, HEADER_H))
        self.proc.stdin.write(canvas.tobytes())
        self.frames += 1

    def finish(self):
        self.proc.stdin.close()
        if self.proc.wait() != 0:
            raise SystemExit("ffmpeg falhou ao gerar o vídeo")
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            wav = tmp / "audio.wav"
            if self.chunks:
                with wave.open(str(wav), "wb") as w:
                    w.setnchannels(2)
                    w.setsampwidth(2)
                    w.setframerate(self.sample_rate)
                    w.writeframes(b"".join(self.chunks))
            final = tmp / "final.mp4"
            if wav.exists():
                video_dur = self.frames / self.fps
                audio_dur = sum(len(c) for c in self.chunks) / (4 * self.sample_rate)
                ratio = audio_dur / video_dur if video_dur > 0 else 1.0
                filters = []
                r = ratio
                while r > 2.0:
                    filters.append("atempo=2.0")
                    r /= 2.0
                while r < 0.5:
                    filters.append("atempo=0.5")
                    r /= 0.5
                if abs(r - 1.0) > 0.02:
                    filters.append(f"atempo={r:.5f}")
                cmd = ["ffmpeg", "-y", "-loglevel", "error",
                       "-i", str(self.output), "-i", str(wav)]
                if filters:
                    cmd += ["-filter:a", ",".join(filters)]
                cmd += ["-map", "0:v", "-map", "1:a", "-c:v", "copy",
                        "-c:a", "aac", "-b:a", "192k", "-shortest",
                        "-movflags", "+faststart", str(final)]
                subprocess.run(cmd, check=True)
                shutil.move(str(final), str(self.output))
                return ratio, video_dur
            else:
                return 1.0, self.frames / self.fps


def run_scene(core, rec, select_state, roster, cid1, cid2, idx, total,
              header):
    p1, p2 = roster[cid1], roster[cid2]
    core.load(select_state)
    core.buttons = [set(), set()]
    core.ram[0x1090] = 0
    core.ram[0x1091] = 0
    core.ram[0x58FE] = 1                 # OPTIONS > HITBOX = ON
    lock_side(core, 1, cid2, roster)
    lock_side(core, 0, cid1, roster)
    wait(core, lambda: core.ram[0x1020] in (1, 4), "carregar luta", 9000)
    if core.ram[0x1020] == 4:
        tap(core, START)
    wait(core, lambda: core.ram[0x1020] == 1, "luta ao vivo", 9000)
    core.ram[0x1090] = 1                 # CPU vs CPU
    core.ram[0x1091] = 1
    core.ram[0x10EB] = 9                 # AI level
    core.buttons = [set(), set()]
    # Deixa o primeiro quadro do round estabilizar.
    core.step(2)

    rec.rec_audio = True
    scenes_audio = len(rec.chunks)
    prev_fc = core.ram[0x1024]
    emu_frames = 0
    video_frames = 0
    ko_seen = False
    ko_frames = 0
    max_emu = 26000
    while emu_frames < max_emu:
        core.step()
        rec.emulated += 1
        emu_frames += 1
        gs = core.ram[0x1020]
        if gs == 2:
            if not ko_seen:
                ko_seen = True
            ko_frames += 1
        fc = core.ram[0x1024]
        if fc != prev_fc:
            prev_fc = fc
            rec.emit(core, header)
            video_frames += 1
            if ko_seen and gs != 2:
                break
        elif ko_seen and gs != 2:
            break
    rec.rec_audio = False
    return {
        "scene": idx + 1,
        "ids": [cid1, cid2],
        "names": [p1["name"], p2["name"]],
        "display": [DISPLAY.get(p1["name"], p1["name"].title()),
                    DISPLAY.get(p2["name"], p2["name"].title())],
        "video_frames": video_frames,
        "emulated_frames": emu_frames,
        "ko": ko_seen,
        "gs_end": core.ram[0x1020],
        "wins": [core.ram[0x1080], core.ram[0x1081]],
    }


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--output", type=Path,
                    default=ROOT / "work" / "videos" /
                    "hitbox_showcase_2026-12-19.mp4")
    ap.add_argument("--scenes", default="",
                    help="lista de índices 0..31 para teste (padrão: todas)")
    ap.add_argument("--no-audio", action="store_true")
    args = ap.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)

    roster = parse_tables()
    ids = list(range(64))                 # 64 lutadores do roster (ids 0..63)
    if len(ids) != 64:
        raise SystemExit("roster inesperado")
    all_pairs = [(ids[i], ids[i + 1]) for i in range(0, 64, 2)]
    wanted = {int(x) for x in args.scenes.split(",") if x.strip()}
    pairs = [(i, p) for i, p in enumerate(all_pairs)
             if not wanted or i in wanted]
    total = len(pairs)

    core = Core(CORE, ROM)
    info = av_info(core)
    fps = info.timing.fps or 60.0988
    sample_rate = int(round(info.timing.sample_rate or 32040))

    rec = Recorder(args.output, fps, sample_rate)
    summary = []
    try:
        select = boot_select(core, item=1)
        if core.ram[0xF1CC] != 1:
            raise SystemExit("o roster SNESFEST não está ativo")
        rec.attach(core)
        for n, (idx, (a, b)) in enumerate(pairs):
            pa = roster[a]["name"]
            pb = roster[b]["name"]
            header = make_header(rec.font, rec.subfont, idx + 1, 32,
                                 DISPLAY.get(pa, pa.title()),
                                 DISPLAY.get(pb, pb.title()))
            print(f"[{n + 1}/{total}] {pa} vs {pb}", flush=True)
            res = run_scene(core, rec, select, roster, a, b, idx, 32, header)
            summary.append(res)
            print(f"  {res['video_frames']} quadros ({res['video_frames']/fps:.1f}s) "
                  f"KO={res['ko']} wins={res['wins']}", flush=True)
    finally:
        core.close()
    ratio, dur = rec.finish()
    sidecar = {
        "output": str(args.output),
        "video_frames": rec.frames,
        "emulated_frames": rec.emulated,
        "fps": round(fps, 4),
        "duration_seconds": round(dur, 2),
        "audio_tempo_ratio": round(ratio, 5),
        "scenes": summary,
    }
    args.output.with_suffix(".json").write_text(
        json.dumps(sidecar, indent=2, ensure_ascii=False) + "\n")
    print(f"OK: {args.output}  {dur/60:.1f} min  ratio={ratio:.3f}", flush=True)


if __name__ == "__main__":
    main()
