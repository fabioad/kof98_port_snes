"""Casa cada golpe da ROM com o nome público (seção do personagem ou versão EX)."""
import re

from commands import lists
from dispatch import CHARS
from names import key_cmd, key_dirs, site

EX = dict(yashiro=38, shermie=39, chris=40, ryo=41, robert=42, yuri=43, terry=44, andy=45,
          mai=46, billy=47, kyo=48, joe=49, rugal=50)
# Casos que a chave não resolve, conferidos no código e em outras listas
# (Kao Megura, SuperCombo, IGN). Valor: nome, ou {botão: nome}.
FIX = {
    ("ryo", 0x49120): "Hyouchuu Wari", ("yuri", 0x4B988): "Hyaku Retsu Binta",
    ("clark", 0x5189E): {"A": "Arabian Bulglary Back Breaker", "C": "Rolling Cradler"},
    ("athena", 0x53BA2): {"B": "Psycho Reflector", "D": "Nu Psycho Reflector"},
    ("kensou", 0x5691A): "Shinryuu Tenbu Kyaku", ("kensou", 0x56C6E): "Shinryuu Seiou Kyaku",
    ("kensou", 0x5644C): "Ryuu Ren Ga Ten", ("kensou", 0x562B0): "Ryuu Ren Ga Chi",
    ("chizuru", 0x59370): "212 Katsu: Shinsokuno Noroti (soco)",
    ("chizuru", 0x59AB8): "212 Katsu: Shinsokuno Noroti (chute)",
    ("chang", 0x5F812): "Tekkyuu Funsai Geki (A)", ("chang", 0x5F89A): "Tekkyuu Funsai Geki (C)",
    ("choi", 0x61132): "Hishou Kuuretsu Zan", ("choi", 0x629F8): "Nidanzan",
    ("yashiro", 0x6423C): "Araburu Daichi", ("yashiro", 0x652C2): "Regret Slam",
    ("shermie", 0x65748): "Shermie Whip", ("shermie", 0x67282): "Shukumei, Genei, Shinshi",
    ("chris", 0x67EC4): {"A": "Shooter Dancer Thrust", "C": "Shooter Dancer Thrust",
                         "B": "Shooting Dancer Step", "D": "Shooting Dancer Step"},
    ("yamazaki", 0x6A24E): {"A": "Hebi Tsukai: Gedan", "B": "Hebi Tsukai: Chuudan",
                            "C": "Hebi Tsukai: Uwadan"},
    ("yamazaki", 0x6A99A): {"B": "Yakiire", "D": "Suna Kake"},
    ("billy", 0x6F322): {"A": "Senpuu Kon", "C": "Shuuten Renha Kon"},
    ("billy", 0x6F826): {"B": "Karyuu Tsuigeki Kon", "D": "Suiryuu Tsuigeki Kon"},
    ("mature", 0x73D64): "Crematory", ("mature", 0x72F32): "Decide",
    ("heidern", 0x77494): "Lead Belcher (D)", ("heidern", 0x773CC): "Lead Belcher (C)",
    ("takuma", 0x78B6E): "Tomoe Nage (D)", ("takuma", 0x78AA0): "Tomoe Nage (C)",
    ("takuma", 0x77C3C): "Hien Shippu Kyaku", ("takuma", 0x78158): "Shouran Kyaku",
    ("brian", 0x7D5FC): "Rocket Tackle",
    ("shingo", 0x82446): "Tsuki Hiji (63214)",
    ("shingo", 0x81C76): {"A": "114 Shiki: Ara Kami Mikansei",
                          "C": "115 Shiki: Doku Kami Mikansei"},
}
ALIAS = {"246": "2426", "2624": "2624", "6262": "62", "2141236": "2426"}


def patch(ch, J):
    """Continuações que só existem dentro de outra: completa a cadeia."""
    for m in J["moves"]:
        if ch == "daimon" and m["handler"] == 0x416B2:      # 0x41AA6 vem depois de 0x4193C
            for v in m["variants"]:
                for h in v["hooks"]:
                    for c in h["conts"]:
                        if len(c["chain"]) == 1 and v["conts"]:
                            c["chain"] = v["conts"][0]["chain"] + c["chain"]
                            c["inp"] = v["conts"][0]["inp"] + c["inp"]
    return J


def norm(k):
    return ALIAS.get(k, k)


def romkey(p, cid, ex, m):
    if m.get("unused"):
        return None
    if m["kind"] in ("throw", "airthrow"):
        return m["kind"]
    if m["cmd"] is not None:
        return norm(key_cmd(lists(p, cid, ex, 1)[m["cmd"]]))
    return "+" + m["motion"]


def sitekey(x):
    if x["cat"] == "throw":
        return "airthrow" if any("空中" in n for n in x["notes"]) else "throw"
    raw = re.sub(r"\D", "", x["dirs"])
    if len(raw) == 1 and "[" not in x["dirs"]:
        return "+" + raw
    return norm(key_dirs(x["dirs"]))


def titles(ch, m, x):
    """{nome: botões} do golpe; vazio se não houver nome conhecido."""
    f = FIX.get((ch, m["handler"]))
    if isinstance(f, dict):
        out = {}
        for b, n in f.items():
            out[n] = out.get(n, "") + b
        return out
    n = f or (x and x["name"])
    return {n: m["btn"]} if n else {}


def match(p, st, ch, moves):
    """[(ex, golpe, linha do site ou None, continuações)], sobras do site."""
    cid = CHARS.index(ch)
    res, left = [], []
    for ex in (0, 1):
        if ex and ch not in EX:
            continue
        rows, cur = [], None
        for x in st[EX[ch] if ex else cid]["moves"]:
            if x["sub"] and cur is not None:
                cur["subs"].append(x)
            else:
                cur = dict(x, subs=[], used=False)
                rows.append(cur)
        ms = [m for m in moves if m["ex"] in (None, ex)]
        pend = []
        for m in ms:
            k = romkey(p, cid, ex, m)
            best = None
            for x in rows:
                sk = sitekey(x)
                if sk != k or (x["btn"] and m["btn"] and not set(x["btn"]) & set(m["btn"])):
                    continue
                air = any("空中" in n and "可" not in n for n in x["notes"])
                sc = (x["used"], bool(m["air"]) != air,
                      set(x["btn"]) != set(m["btn"] or ""))
                if best is None or sc < best[0]:
                    best = (sc, x)
            if best and (not best[1]["used"] or best[0][1:] == (True, False) or
                         any("可" in n for n in best[1]["notes"])):
                best[1]["used"] = True
                res.append((ex, m, best[1]))
            else:
                pend.append(m)
        res += [(ex, m, None) for m in pend]
        left += [(ex, x) for x in rows if not x["used"]]
    return res, left


if __name__ == "__main__":
    import json
    import sys
    from dis68k import Prog
    p, st = Prog(sys.argv[1]), site(sys.argv[2])
    n = 0
    for ch in CHARS:
        J = json.load(open(f"{sys.argv[3]}/{ch}.json"))
        r, l = match(p, st, ch, J["moves"])
        n += sum(1 for x in r if x[2])
        for ex, m, x in r:
            if not titles(ch, m, x):
                print(ch, ex, "ROM ", m["kind"], hex(m["handler"]), "ar" if m["air"] else "",
                      m.get("motion"), m["btn"], m.get("raw"), "não usado" if m.get("unused") else "")
        for ex, x in l:
            print(ch, ex, "SITE", x["cat"], x["name"], x["zh"], x["dirs"], x["btn"], x["notes"])
    print("casados", n)
