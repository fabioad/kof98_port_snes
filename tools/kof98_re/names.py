"""Cruza os golpes achados na ROM com uma lista pública de comandos.

Entrada: página https://kwcomm.tw/AI/kof98 salva em disco (só leitura de
texto; nada dela é executado) e o programa decifrado.
Rodar com `python3 -I`? Não: importa dis68k/dispatch desta pasta.
"""
import html
import re
import sys

from commands import DIRS, lists
from dis68k import Prog
from dispatch import CHARS, Sym, btns, entries

ARROW = {"↑": "8", "↓": "2", "←": "4", "→": "6", "↖": "7", "↗": "9", "↙": "1", "↘": "3"}
SECT = dict(zip(
    "kyo-kusanagi benimaru-nikaido goro-daimon terry-bogard andy-bogard joe-higashi".split(),
    "kyo benimaru daimon terry andy joe".split()))


def clean(s):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s))).strip()


def site(path):
    s = open(path, encoding="utf8").read()
    out = []
    for m in re.finditer(r'<section class="char" id="([^"]+)".*?</section>', s, re.S):
        sec, cat, mv = m.group(0), None, []
        for r in re.finditer(r"<tr(.*?)</tr>", sec, re.S):
            r = r.group(1)
            if "grp" in r[:20]:
                cat = {"tt": "throw", "tc": "command", "ts": "special"}.get(
                    re.search(r"grp (\w+)", r).group(1), "super")
                continue
            n = re.search(r'<td class="n">(.*?)</td>', r, re.S).group(1)
            c = re.search(r'<td class="c">(.*?)</td>', r, re.S).group(1)
            en = re.search(r'<span class="o">(.*?)</span>', n)
            zh = clean(re.sub(r'<span class="(o|br)">.*?</span>', "", n))
            notes = [clean(x) for x in re.findall(r'<span class="note">(.*?)</span>', c)]
            body = re.sub(r'<span class="note">.*?</span>', "", c)
            txt = clean(body)
            dirs = "".join(ARROW[ch] if ch in ARROW else ("[" if ch == "蓄" else "")
                           for ch in txt if ch in ARROW or ch == "蓄")
            mv.append(dict(cat=cat, name=clean(en.group(1)) if en else zh,
                           zh=zh if en else None, dirs=dirs, text=txt,
                           btn="".join(sorted(set(re.findall(r"<kbd[^>]*>([A-D]+)</kbd>", body)))),
                           notes=notes, sub=bool(re.match(r'\s*class="d', r))))
        h = clean(re.search(r"<h2>(.*?)</h2>", sec, re.S).group(1))
        out.append(dict(id=m.group(1), title=h, moves=mv))
    return out


def key_dirs(d):
    """Só as direções cardeais, sem repetir; [ marca carga."""
    d = re.sub(r"[1379]", "", d)
    return re.sub(r"(\d)\1+", r"\1", d) if len(d) > 1 else d


def key_cmd(r):
    ch, k = "", ""
    for o, v in r["steps"]:
        d = v & 15
        if o in (0x0C, 0x10):
            ch = "[" + DIRS.get(d, "?")
            continue
        if o == 0x2C or d not in DIRS or not d:
            continue
        x = DIRS[d]
        if o in (0x04, 0x18) and len(k) >= 2:   # 6,2,6* -> 623
            continue
        k += x
    return ch + k if ch else key_dirs(k)


if __name__ == "__main__":
    p = Prog(sys.argv[1])
    st = site(sys.argv[2])
    if len(sys.argv) == 3:
        for i, s in enumerate(st):
            print(i, s["id"], s["title"], len(s["moves"]))
        ks = {}
        for cid in range(38):
            for ex in (0, 1):
                for r in lists(p, cid, ex, 1)[5:]:
                    if r:
                        ks[r["addr"]] = (r["text"], key_cmd(r), r["window"], r["charge"])
        for a, k in sorted(ks.items()):
            print(hex(a), *k)
