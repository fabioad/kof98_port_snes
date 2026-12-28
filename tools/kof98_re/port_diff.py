"""Compare the compiled moves of the port (KOF_MOVE_DUMP) with the arcade.

  port_diff.py <dump dir> [char ...]

Matches by command (motion + button) and prints, per arcade command: the port
sid, startup / active / total, hits, damage and what follows it.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEC = os.path.join(ROOT, "decomp/kof98")
BTN = {1: "A", 2: "C", 4: "B", 8: "D"}
NUM = {1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 9: "7", 6: "3", 10: "1"}
KEY = {"41236": "41236", "2141236": "2141236"}


def port_motion(rule):
    seq, btn = "", ""
    for d, b in rule["elems"] or ():
        base = d & 15
        if base:
            n = NUM.get(base, "?")
            seq += f"[{n}]" if d & 0xF0 and d & 0x40 else n
        for bit, c in BTN.items():
            if b & bit:
                btn += c
    held = rule["held"] | rule.get("held_def", 0)
    if held:
        seq = f"({NUM.get(held & 15, '?')})" + seq
    return seq, "".join(sorted(btn))


def clip(d, sid):
    s = d["sids"].get(str(sid))
    if not s:
        return None
    fr = s["frames"]
    t, act = 0, []
    for f in fr:
        if f["atk"]:
            if act and act[-1][1] == t:
                act[-1][1] = t + f["t"]
            else:
                act.append([t, t + f["t"]])
        t += f["t"]
    return act, t


def arcade(char):
    out = []
    for cat in ("comando", "especiais", "dm"):
        for p in sorted(glob.glob(f"{DEC}/{char}/{cat}/*/dados.json")):
            d = json.load(open(p))
            out.append((cat, os.path.basename(os.path.dirname(p)), d))
    return out


def show(dump, char):
    d = json.load(open(f"{dump}/{char}.json"))
    print(f"\n===== {char} (port: {d['display']})")
    print("-- port")
    seen = set()
    for r in d["rules"]:
        if r["state"] < 48 and r["state"] not in (5, 6, 7, 8):
            continue
        if r["state"] < 48 or r["motion"].find("#SC") >= 0:
            continue
        m, b = port_motion(r)
        k = (m, b, r["state"])
        if k in seen:
            continue
        seen.add(k)
        s = d["sids"][str(r["state"])]
        act, tot = clip(d, r["state"])
        mv = s["move"]
        pj = d["projs"].get(str(r["state"]))
        fol = [f"{t}:{k}" for f, t, k, a in d["trans"] if f == r["state"] and t]
        print(f"  {m:>12}+{b:<3} sid{r['state']:<3} st{str(s['state']):<5} "
              f"{r.get('label') or '':<20} pos{r['posture']} act{act[:4]} tot{tot} "
              f"dmg{mv.get('damage')} ht{mv.get('hittime')} fall{mv.get('fall')}"
              f"{' proj' + str(pj) if pj else ''} -> {' '.join(fol)}")
    print("-- arcade")
    for cat, folder, a in arcade(char):
        for v in a["variacoes"]:
            q = v.get("quadros")
            if not q:                       # the probe never saw it come out
                print(f"  {cat[:3]} {folder:<32} {v.get('botao')} (sem medicao)")
                continue
            hits = [h["dano"] for h in v["acertos"]["hits"]] if v.get("acertos") else []
            print(f"  {cat[:3]} {folder:<32} {'EX ' if v['ex'] else ''}"
                  f"{v['botao'] or '-'}{'/' + str(v['nivel']) if v['nivel'] else ''} "
                  f"st{q['startup']} act{q['ativo'][:4]} tot{q['total']} hits{hits}"
                  f"{' DERR' if v.get('acertos') and v['acertos'].get('derruba') else ''}"
                  f" vant{v['acertos'].get('vantagem') if v.get('acertos') else None}"
                  f"{' proj' + str(len(v['projeteis'])) if v['projeteis'] else ''}")
        for c in a.get("continuacoes", ()):
            print(f"        > {json.dumps(c, ensure_ascii=False)[:230]}")


if __name__ == "__main__":
    for c in sys.argv[2:]:
        show(sys.argv[1], c)
