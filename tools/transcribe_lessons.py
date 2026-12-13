#!/usr/bin/env python3
"""Transcribe the arcade lesson videos with faster-whisper.

The narration is Portuguese.  The '_4'..'_6' parts are the streamer answering
viewer comments, and the audio is the only place that says whether a tip the
viewer posted actually works in KOF '98 -- the on-screen card only repeats the
claim.  So the transcript is a source, not a convenience.

    python3 tools/transcribe_lessons.py _4 _5 _6 --model medium --threads 4
    python3 tools/transcribe_lessons.py input-shortcuts --model small

Each video becomes ``melhorias_jogabilidade/transcricoes/<name>.txt``
(``[m:ss] text``, one line per segment) and ``<name>.srt``.

Needs faster-whisper in a venv; the repository itself does not depend on it:

    python3.11 -m venv ~/.cache/asr-venv
    ~/.cache/asr-venv/bin/pip install faster-whisper
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VID = ROOT / "melhorias_jogabilidade"
OUT = VID / "transcricoes"

# Whisper biases the decoder with this text; it keeps the fighting-game jargon
# and the Portuguese names of the motions from drifting.
PROMPT = (
    "KOF 98, The King of Fighters 98. Atalho, combo, especial, super, MAX, SDM. "
    "Meia lua pra frente, quarto de meia lua, meia lua pra trás, dois pra frente. "
    "Soco fraco, soco forte, chute fraco, chute forte, agachado, em pé. "
    "Rasteira, voadora, agarrão, cancelar, emendar, pegar."
)


def stamp(seconds, sep=","):
    ms = int(round(seconds * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f"{h:02d}:{m:02d}:{s:02d}{sep}{ms:03d}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("videos", nargs="+",
                    help="file names in melhorias_jogabilidade/ or bare parts "
                         "such as _4 (expanded to kof98-comandos-atalhos_4.mp4)")
    ap.add_argument("--model", default="medium")
    ap.add_argument("--threads", type=int, default=4)
    ap.add_argument("--language", default="pt")
    ap.add_argument("--beam", type=int, default=5)
    a = ap.parse_args()

    from faster_whisper import WhisperModel

    OUT.mkdir(exist_ok=True)
    model = WhisperModel(a.model, device="cpu", compute_type="int8",
                         cpu_threads=a.threads)
    for name in a.videos:
        if name.startswith("_"):
            path = VID / f"kof98-comandos-atalhos{name}.mp4"
        else:
            path = VID / (name if name.endswith(".mp4")
                          else f"kof98-{name}.mp4")
        if not path.exists():
            sys.exit(f"missing {path}")
        segs, info = model.transcribe(
            str(path), language=a.language, beam_size=a.beam,
            vad_filter=True, initial_prompt=PROMPT,
            condition_on_previous_text=False)
        txt, srt = [], []
        for i, s in enumerate(segs, 1):
            text = s.text.strip()
            if not text:
                continue
            start = int(s.start)
            txt.append(f"[{start // 60}:{start % 60:02d}] {text}")
            srt.append(f"{i}\n{stamp(s.start)} --> {stamp(s.end)}\n{text}\n")
            print(f"{path.name} {start // 60}:{start % 60:02d} {text}",
                  flush=True)
        stem = path.stem.removeprefix("kof98-")
        (OUT / f"{stem}.txt").write_text("\n".join(txt) + "\n")
        (OUT / f"{stem}.srt").write_text("\n".join(srt))


if __name__ == "__main__":
    main()
