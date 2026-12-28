"""Continuações dos golpes migrados: entra no golpe, faz o comando de cada
escuta assim que ela abre e mostra as partes por onde passou e os acertos.

  compare_chains.py <rom> <tabelas> <char ...> [--sid N] [-v]
"""
import argparse
import json
import os
from pathlib import Path

import compare_port as P
from compare_port import A, P1, ROOT

KPTR = 0x538E


def paths(e):
    """Caminhos completos pelas continuações: a linha escolhida em cada escuta."""
    part = lambda t: next(k for k, (a, b) in enumerate(e["parts"]) if a <= t < b)
    out = []

    def walk(k, done, at):
        near = [r for r in e["escuta"] if part(r[0]) == k and r[0] >= at]
        while not near and k + 1 < len(e["parts"]) and not done and k == 0:
            k += 1                          # sem comando, segue para a parte seguinte
            near = [r for r in e["escuta"] if part(r[0]) == k]
        if not near:
            out.append(tuple(done))
            return
        for j, row in enumerate(near[0][2]):
            walk(row[3], done + [j], 0)
    walk(0, [], 0)
    return out


def names(e, pick):
    """Comandos feitos em um caminho."""
    k, out = 0, []
    part = lambda t: next(k for k, (a, b) in enumerate(e["parts"]) if a <= t < b)
    for j in pick:
        r = next(r for r in e["escuta"] if part(r[0]) >= k)
        out.append(str(r[2][j][0]))
        k = r[2][j][3]
    return out


class Follow(P.Tap):
    """pick: linha a tomar em cada escuta (vazio = não continua)."""
    pick, seen, queue, live, last = (0,), (), (), 0, 0
    bank0 = b""
    rows = {}

    def step(self, n=1):
        for _ in range(n):
            if self.live:
                k = self.word(KPTR)
                if k and k != self.last:
                    self.last = k
                    self.queue = self.plan(k)
                elif not k:
                    self.last = 0
                if self.queue:
                    self.buttons[0] = self.queue.pop(0)
            super().step()

    def plan(self, k):
        rows, a = [], k + 2
        while self.bank0[a]:
            rows.append(self.bank0[a:a + 6])
            a += 6
        if not self.pick:
            return []
        r = rows[min(self.pick[min(len(self.seen), len(self.pick) - 1)], len(rows) - 1)]
        self.seen.append((r[0], r[2] | r[3] << 8))
        if r[0] == 5:                       # qualquer botão
            return [set()] * 2 + [{1}] * 3 + [set()] * 40
        if r[0] < 5:                        # segurar / soltar
            b = {1} if r[0] < 3 else {0}
            return [set(b)] * 40 if r[0] in (1, 3) else [set()] * 40
        el = self.rows[r[0]]
        out, face = [], 1
        last, prev = 0, None
        if self.buttons[0] & {v for q, v in A.BUTTONS.items() if el[0][1] & q}:
            out += [set()] * 3                  # ainda aperta: solta antes
        for d, btn in el:
            if (d, btn) == prev:                # ↓↓: solta entre os toques
                out += [set()] * 4
            prev = d, btn
            last = d & 15 or last
            bt = {v for q, v in A.BUTTONS.items() if btn & q}
            out += [A.dirs(last, face) | bt] * 4
        return out + [set()] * 200


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rom"); ap.add_argument("tables"); ap.add_argument("chars", nargs="+")
    ap.add_argument("--sid", type=int); ap.add_argument("-v", action="store_true")
    a = ap.parse_args()
    table = json.load(open(os.path.join(ROOT, "tools/arcade_moves.json")))
    core = Follow(P.LIB, Path(a.rom))
    Follow.bank0 = Path(a.rom).read_bytes()[:0x10000]
    sel = A.boot_select(core)
    for ch in a.chars:
        text = (Path(a.tables) / f"{ch}_spr.inc").read_text()
        info = A.character(ch, Path(a.tables))
        mot = A.read_motions(text, ch)
        core.rows = {}
        for r in A.numbers(A.section(text, ch + "CmdTab")):
            if len(r) == 7 and 128 <= r[-1] < 255:
                core.rows.setdefault(r[-1], mot[r[0]])
        core.live = 0
        A.enter_fight(core, sel, ch, "kyo")
        A.settle(core)
        base = core.save()
        for sid, e in sorted(table[ch].items(), key=lambda q: int(q[0])):
            sid = int(sid)
            if "escuta" not in e or a.sid and sid != a.sid:
                continue
            rule = {"sid": sid} if sid in P.SYSTEM else \
                next((r for r in info["rules"] if r["sid"] == sid), None)
            if not rule:
                print(ch, sid, e["src"], "sem comando"); continue
            for pick in paths(e):
                core.pick, core.seen, core.queue, core.last = pick, [], [], 0
                core.live = 1
                _r, log = P.run(core, base, info, rule, e.get("dist", 26))
                core.live = 0
                w = P.own(log, sid)
                hits, hp = [], log[0]["hp"] if log else 0
                for q in log[1:]:
                    if q["hp"] < hp:
                        hits.append((q["fr"], hp - q["hp"]))
                    hp = q["hp"]
                print(f"{ch} {sid} {e['src']} {' > '.join(names(e, pick))}: {len(w)} ticks, escutas "
                      f"{[c for c, _p in core.seen]}, quadros "
                      f"{[q['fr'] for i, q in enumerate(w) if i and q['fr'] not in (w[i-1]['fr'], w[i-1]['fr'] + 1)]}, "
                      f"acertos {hits}")
                print(f"      arcade partes {e['parts']} acertos "
                      f"{[(t, h['dano']) for t, h in e['hit']]}")
                if a.v:
                    for q in log:
                        print("   ", q)
    core.close()


if __name__ == "__main__":
    main()
