#!/usr/bin/env python3
"""Barra de progresso do build da ROM principal (Makefile.pvsnes).

    python3 tools/build_progress.py            # uma leitura
    python3 tools/build_progress.py --watch    # acompanha até terminar

Só observa: acha o `make` em andamento e vê quais arquivos ele já regravou.
Não depende do log, que fica preso no buffer quando vai para um arquivo.
A porcentagem é estimada; os lutadores são a maior parte do tempo.
"""
import argparse
import os
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "build/gen_fight"
SFC, MSU = ROOT / "kof98-snes.sfc", ROOT / "kof98-snes.msu"
CHARS_FROM, CHARS_TO = 6, 84
STALL = 300         # s sem gravar nada: provavelmente travou
# (arquivo regravado -> % atingida, o que vem em seguida)
BEFORE = [(GEN / "build_profile.json", 2, "cenários"),
          (GEN / "hud.chr", 4, "retratos e efeitos"),
          (GEN / "spark.chr", CHARS_FROM, "lutadores")]
AFTER = [(GEN / "art_loss.json", 86, "montando o .msu"),
         (GEN / "kof98-snes.msu", 89, "tabelas da ROM"),
         (GEN / "newchars_banks.inc", 91, "montando o código"),
         (ROOT / "src/snes/fight_bridge.obj", 96, "linkando a ROM"),
         (SFC, 98, "instalando o .msu"),
         (MSU, 99, "finalizando")]


def mtime(path):
    try:
        return path.stat().st_mtime
    except OSError:
        return 0


def find_make():
    """(pid, início) do make mais antigo rodando o Makefile.pvsnes aqui."""
    ticks = os.sysconf("SC_CLK_TCK")
    boot = time.time() - float(Path("/proc/uptime").read_text().split()[0])
    found = []
    for proc in Path("/proc").glob("[0-9]*"):
        try:
            argv = (proc / "cmdline").read_bytes().split(b"\0")
            if (os.path.basename(argv[0]) not in (b"make", b"gmake")
                    or b"Makefile.pvsnes" not in argv
                    or Path(os.readlink(proc / "cwd")) != ROOT):
                continue
            stat = (proc / "stat").read_text().rsplit(")", 1)[1].split()
            if stat[0] == "Z":
                continue
            found.append((boot + int(stat[19]) / ticks, int(proc.name)))
        except (OSError, IndexError):
            continue
    if not found:
        return None
    start, pid = min(found)
    return pid, start


def progress(start):
    """(%, descrição) pelos arquivos regravados desde `start`."""
    fresh = lambda p: mtime(p) >= start - 2     # exFAT: 2 s de resolução
    pct, what = 0, "preparando áudio e dados"
    for path, p, nxt in BEFORE:
        if fresh(path):
            pct, what = p, nxt
    # *_sprite_ids.json: um por lutador, e o make não apaga ao ser abortado
    names = [p.name[:-len("_sprite_ids.json")]
             for p in GEN.glob("*_sprite_ids.json")]
    done = sum(fresh(GEN / f"{n}.chr") for n in names)
    if done:
        pct = CHARS_FROM + (CHARS_TO - CHARS_FROM) * done // len(names)
        what = f"lutadores {done}/{len(names)}"
    for path, p, nxt in AFTER:
        if not fresh(path):
            break
        pct, what = p, nxt
    return pct, what


def stalled(start):
    """Segundos desde o último arquivo gravado, se já for suspeito."""
    newest = max([start, mtime(SFC)] + [mtime(p) for p in GEN.iterdir()])
    quiet = time.time() - newest
    return quiet if quiet > STALL else 0


def clock(seconds):
    return f"{int(seconds) // 60}:{int(seconds) % 60:02d}"


def line(pct, what, elapsed, quiet=0, width=30):
    full = pct * width // 100
    text = (f"[{'█' * full}{'░' * (width - full)}] {pct:3d}%  {what}"
            f"  | {clock(elapsed)}")
    if quiet:
        text += f"  ⚠ sem progresso há {clock(quiet)}"
    elif 10 <= pct < 99:
        text += f", faltam ~{clock(elapsed * (100 - pct) / pct)}"
    return text


def main():
    ap = argparse.ArgumentParser(description="Barra de progresso do build")
    ap.add_argument("--watch", action="store_true",
                    help="atualiza a barra até o build terminar")
    ap.add_argument("--every", type=float, default=2.0, metavar="S")
    args = ap.parse_args()

    run = find_make()
    if run is None:
        when = time.strftime("%d/%m %H:%M", time.localtime(mtime(SFC)))
        print(f"Nenhum build em andamento. Última ROM: {when}")
        return 0
    pid, start = run
    if not args.watch:
        print(line(*progress(start), time.time() - start, stalled(start)))
        return 0

    while (run := find_make()) is not None and run[0] == pid:
        text = line(*progress(start), time.time() - start, stalled(start))
        print(f"\r\033[K{text}" if sys.stdout.isatty() else text,
              end="" if sys.stdout.isatty() else "\n", flush=True)
        time.sleep(args.every)
    if sys.stdout.isatty():
        print("\r\033[K", end="")
    if mtime(SFC) >= start - 2 and mtime(MSU) >= start - 2:
        print(line(100, "build concluído", time.time() - start))
        return 0
    print(f"Build interrompido ou com erro em {progress(start)[0]}%. "
          "Veja o log.")
    return 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print()
