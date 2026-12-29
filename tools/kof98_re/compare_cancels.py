"""Cancelamento dos normais na ROM do port contra as janelas do arcade.

  compare_cancels.py <rom> <tabelas> <char ...> [-v]

Para cada normal, aperta um especial em vários instantes e anota em que tick
do normal ele saiu (F_STIME), no acerto e no vazio.
"""
import argparse
import json
import os
from pathlib import Path

import compare_port as P
from compare_port import A, P1, P2, ROOT

TOK = {5: 1, 6: 2, 7: 4, 8: 8, 19: 1, 20: 2, 21: 4, 22: 8}


def simple(info):
    """Especial de chão com meia lua curta: (sid, direções, botão)."""
    for r in sorted(info["rules"], key=lambda r: len(r["elements"])):
        el = r["elements"]
        d = [q[0] for q in el if q[0]]
        if r["row"][3] & 3 and not any(q & 32 for q in d) and 2 <= len(d) <= 4 \
                and all(x != y for x, y in zip(d, d[1:])) \
                and el[-1][1] in A.BUTTONS and 48 <= r["sid"] < 85 and not r["row"][1]:
            yield r["sid"], d, el[-1][1]


def play(core, base, sid, dist, seq, gap, early=False):
    core.load(base)
    core.buttons = [set(), set()]
    core.ram[0x1090] = core.ram[0x1091] = 0
    x = 80 if dist < 150 else 40            # F_X é 8.8 sem sinal
    core.put(P1, x << 8)
    core.put(P2, (x + dist) << 8)
    for q in (P1, P2):
        core.put(q + 16, 200)
    down = {5} if sid >= 19 else set()
    core.buttons[0] = down
    core.step(16)
    n = down | {A.BUTTONS[TOK[sid]]}
    plan = [n] * 2 + [down] * 60
    m = [A.dirs(d) for d in seq[1]]
    pre = [b for b in m for _ in range(2)]
    fin = m[-1] | {A.BUTTONS[seq[2]]}
    if early:                               # direções antes, botão no vazio
        for b in pre + [down] * 2:
            core.buttons[0] = b
            core.step()
        pre, fin = [], down | {A.BUTTONS[seq[2]]}
    at = gap - len(pre)
    for i, b in enumerate(pre):
        if at + i >= 0:
            plan[at + i] = b | (n if at + i < 2 else set())
    plan[gap:gap + 2] = [fin] * 2
    core.log = []
    for b in plan:
        core.buttons[0] = b
        core.step()
    log, core.log = core.log, None
    last = None
    for e in log:
        if e["st"] == sid:
            last = e
        elif last:
            return e["st"], last["t"], last["hd"]
    return None, None, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rom"); ap.add_argument("tables"); ap.add_argument("chars", nargs="+")
    ap.add_argument("-v", action="store_true")
    a = ap.parse_args()
    arc = json.load(open(os.path.join(ROOT, "tools/arcade_cancels.json")))
    core = P.Tap(P.LIB, Path(a.rom))
    sel = A.boot_select(core)
    for ch in a.chars:
        info = A.character(ch, Path(a.tables))
        seqs = list(simple(info))
        if not seqs:
            print(ch, "sem especial simples"); continue
        A.enter_fight(core, sel, ch, "kyo")
        A.settle(core)
        base = core.save()
        seq = seqs[0]
        for sid in TOK:
            for tag, dist in (("c", 26), ("", 72), ("v", 190)):
                if sid >= 19 and tag == "":
                    continue
                got = []
                for gap in range(4, 44, 2):
                    q = seq
                    if tag == "v":          # botão da outra família
                        fam = lambda s: (s & 3 != 0)
                        own = {tuple(s[1]) for s in seqs if fam(s[2]) == fam(TOK[sid])}
                        q = next((s for s in seqs if fam(s[2]) != fam(TOK[sid])
                                  and tuple(s[1]) not in own), None)
                        if not q:
                            break
                    st, t, hd = play(core, base, sid, dist, q,
                                     gap // 2 if tag == "v" else gap, tag == "v")
                    if st == q[0]:
                        got.append((t, bool(hd)))
                key = str(sid) + ("c" if tag == "c" and sid < 9 else "")
                w = P.measured(arc, ch)["normais"][key]
                ts = sorted({t for t, _h in got})
                bad = bool(w[0]) != bool(ts) and tag != "v" or any(
                    not w[0] <= t + 1 <= w[1] + 3 for t in ts)
                print(f"{ch} {key}{'v' if tag == 'v' else ''} d{dist}: sai nos ticks {ts} "
                      f"{'acertou' if any(h for _t, h in got) else 'vazio'}; "
                      f"arcade {w[:3]}{' <<<' if bad else ''}")
    core.close()


if __name__ == "__main__":
    main()
