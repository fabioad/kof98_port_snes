"""Liga cada variação medida no arcade ao sid do port, pelo comando.

  move_map.py <dump dir> <tl.json> [char ...]
"""
import json
import os
import re
import sys

from port_diff import port_motion

NIV = {"DM": "DM", "SDM": "SDM"}


def arc_cmds(g):
    """[(movimento, botões aceitos)] das versões do golpe, sem o que é só EX."""
    out = []
    for v in g["versoes"]:
        c = v["comando"]
        m, _, b = c.partition("+")
        out.append((re.sub(r"\[(\d)\]", r"[\1]", m), b))
    return out


def norm(m):
    return re.sub(r"[\[\]()]", "", m)


QCB2 = {"214214", "246", "2424"}
ALIAS = {                       # atalhos do port para o mesmo movimento
    "632146": {"63214", "624", "634", "6346", "416", "6246"},
    "2363214": {"23624", "23634", "23614", "236214", "236236"} | QCB2,
    "2141236": {"21426", "21416", "214236", "236236"} | QCB2,
    "6321463214": {"624624", "634634", "6246246"} | QCB2,
    "4123641236": {"426426", "416416", "236236"} | QCB2,
    "63214": {"624", "634", "614", "6214"},
    "41236": {"426", "416", "4126", "436", "624"},
    "641236": {"6426", "6416", "6436", "646", "236236"} | QCB2,
    "214214": QCB2, "236236": {"2626", "264"}, "16": {"46", "426"},
    "421": {"42"}, "28": {"22"}, "46": {"26"},
}
SPR = {}


def rules_of(d):
    out = {}
    for r in d["rules"]:
        if "#" in r["motion"] or r["state"] < 5:
            continue
        m, b = port_motion(r)
        out.setdefault(r["state"], []).append((norm(m), b, r))
    return out


def sprites_of(g, char):
    """Conjunto de (grupo, número) da SFF que a variação mostra."""
    mp = SPR.get(char, {})
    out = set()
    for t in ("whiff", "hit"):
        for a in (g.get(t) or {}).get("acts", ()):
            m = mp.get(str(a[3]))
            if m and m[5] >= 0.6:
                out.add((m[0], m[1]))
    return out


SKIP = {69, 74, 94, 95, 96, 97, 67}


def match(d, gs, char):
    """[(golpe, sid|None, nota)], {sid sem par}"""
    R = rules_of(d)
    smax = set(d["max_sids"])
    psp = {s: {(f["g"], f["n"]) for f in d["sids"][str(s)]["frames"]} for s in R}
    res, used = [], {}
    for g in gs:
        if g["cont"] or g["cat"] not in ("comando", "especiais", "dm"):
            res.append((g, None, 0))
            continue
        asp = sprites_of(g, char)
        best = (0, None)
        for s, rr in R.items():
            if s in SKIP or s < 48 and s not in (5, 6, 7, 8):
                continue
            sim = len(asp & psp[s]) / max(1, min(len(asp), len(psp[s])))
            for m, bs in arc_cmds(g):
                m = norm(m)
                want = set(bs.replace("/", ""))
                btn = {g["btn"]} if g["btn"] else want
                for pm, pb, r in rr:
                    pb = set(pb)
                    cm = 2 if pm == m else 1 if pm in ALIAS.get(m, ()) else 0
                    if g["cat"] == "comando" and cm != 2:
                        continue
                    lvl = 0
                    if g["nivel"]:
                        sdm = s in smax or len(pb) == 2
                        lvl = 1 if sdm == (g["nivel"] == "SDM") else -1
                    elif s in smax or s in range(85, 90):
                        lvl = -2
                    bt = 1 if pb == btn else 0.5 if pb & btn else \
                        0.3 if pb == want else -0.5
                    if not cm and sim < 0.35:
                        continue
                    if cm == 1 and sim < 0.15 or cm == 2 and sim < 0.05 and lvl < 0:
                        continue
                    sc = cm + 3 * sim + 0.8 * bt + lvl
                    if sc > best[0]:
                        best = (sc, s, cm, round(sim, 2), bt, lvl)
        ok = best[1] is not None and best[0] >= 2.2
        res.append((g, best[1] if ok else None, best))
        if ok:
            used.setdefault(best[1], []).append(g)
    return res, {s: R[s] for s in R if s not in used and s >= 48 and s not in SKIP}


def main():
    tl = json.load(open(sys.argv[2]))
    SPR.update(json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../work/kof98_re/mig/map.json"))))
    for c in sys.argv[3:] or tl:
        d = json.load(open(f"{sys.argv[1]}/{c}.json"))
        res, left = match(d, tl[c], c)
        print(f"== {c}")
        for g, s, n in res:
            if g["cat"] == "arremessos":
                continue
            if g["cont"]:
                print(f"      cont {g['golpe']} {g['btn']} {g['nivel'] or ''} {g['cont']}")
                continue
            print(f"  {'ex ' if g['ex'] else ''}{g['golpe']} {g['btn']} {g['nivel'] or ''} "
                  f"{[v['comando'] for v in g['versoes']]} -> {s} "
                  f"{d['sids'][str(s)]['state'] if s else ''} {n[2:]}")
        print("  sem par:", "; ".join(
            f"{s}:{d['sids'][str(s)]['state']} {sorted({m + '+' + b + ' ' + str(r.get('label') or '') for m, b, r in v})}" for s, v in sorted(left.items())))


if __name__ == "__main__":
    main()
