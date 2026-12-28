"""Gera decomp/kof98: uma pasta por personagem e por golpe.

Uso: python3 report.py prog.bin moves_dir kw.html funcs.json c.json probe_dir saida [char...]
"""
import difflib
import json
import os
import re
import shutil
import sys
from multiprocessing import Pool

from anim import CANCEL, Anims, height, kind, reach
from commands import lists
from dis68k import Prog
from dispatch import CHARS
from funcs import slug, split, target
from match import match, patch, titles
from measure import CORPO, atk, measure, timeline
from names import key_dirs, site
from symex import NAMES
from trace import load

NOME = dict(kyo="Kyo Kusanagi", benimaru="Benimaru Nikaido", daimon="Goro Daimon",
            terry="Terry Bogard", andy="Andy Bogard", joe="Joe Higashi", ryo="Ryo Sakazaki",
            robert="Robert Garcia", yuri="Yuri Sakazaki", leona="Leona Heidern", ralf="Ralf Jones",
            clark="Clark Still", athena="Athena Asamiya", kensou="Sie Kensou", chin="Chin Gentsai",
            chizuru="Chizuru Kagura", mai="Mai Shiranui", king="King", kim="Kim Kaphwan",
            chang="Chang Koehan", choi="Choi Bounge", yashiro="Yashiro Nanakase", shermie="Shermie",
            chris="Chris", yamazaki="Ryuji Yamazaki", mary="Blue Mary", billy="Billy Kane",
            iori="Iori Yagami", mature="Mature", vice="Vice", heidern="Heidern",
            takuma="Takuma Sakazaki", saisyu="Saisyu Kusanagi", heavyd="Heavy D!",
            lucky="Lucky Glauber", brian="Brian Battler", rugal="Rugal Bernstein",
            shingo="Shingo Yabuki")
EXNOME = dict(yashiro="Orochi Yashiro", shermie="Orochi Shermie", chris="Orochi Chris",
              rugal="Omega Rugal")
TAB = (0xAD658, 0xADFD8, 0xAE958, 0xAF2D8)
CATS = (("normais", "Golpes normais e CD"), ("comando", "Golpes de comando"),
        ("especiais", "Especiais"), ("dm", "DM / SDM"), ("arremessos", "Arremessos"),
        ("sistema", "Sistema"))
OBJF = None
# Regras que só se veem lendo a rotina: (personagem, handler) -> texto
NOTAS = {
    ("brian", 0x7D756): "O comando da continuação só vale na ação seguinte. Se entra cedo (ação A8 no "
                        "41236, B2 no 222), a rotina liga `$D1` e segue pelo ramo sem continuação.",
    ("leona", 0x4D7E2): "Na continuação 6+D, a direção precisa já estar segurada quando o botão é apertado.",
    ("yashiro", 0x63A94): "A corrida só tenta agarrar no último quadro da animação (rival a cerca de 56 px). "
                          "O agarrão não tira vida: passa o rival para o outro lado e deixa livre para golpear.",
}


def fields():
    """Nomes dos campos do objeto, lidos do script do Ghidra (fonte única)."""
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                            "../ghidra/kof98_moves.java")).read()
    b = src[src.index("OBJ = {"):src.index("};", src.index("OBJ = {"))]
    return {int(o, 16): n for o, n in re.findall(r'"([0-9a-f]+) \w+ (\w+)"', b)}


class Ctx:
    def __init__(self, a):
        self.p, self.mv, self.st = Prog(a[0]), a[1], site(a[2])
        d = json.load(open(a[3]))
        self.f = {int(k, 16): v for k, v in d["funcs"].items()}
        self.c = {int(k, 16): v for k, v in json.load(open(a[4])).items()}
        self.pr, self.out = a[5], a[6]
        self.an = Anims(self.p)
        self.fld = fields()
        self.patched = {int(x, 16) for x in d["patch"]}

    def name(self, a):
        return self.f[a]["name"] if a in self.f else None

    def asm(self, a):
        """Listagem comentada de uma função."""
        f = self.f[a]
        lab = {target(self.p.ins(x)[1]) for x in f["pcs"]
               if self.p.ins(x)[0][0] in "bd" and target(self.p.ins(x)[1] or "") is not None}
        out, last = [f"; {'-' * 70}", f"{f['name']}:   ; ${a:06X}"], None
        for x in sorted(f["pcs"], key=lambda x: (x < a, x)):
            mn, op, sz = self.p.ins(x)
            if last is not None and x != last:
                out.append("        ; ...")
            if x in lab and x != a:
                out.append(f"loc_{x:06X}:")
            last = x + sz
            com = []
            t = target(op) if op else None
            if t in self.f and (mn[0] in "bj" or mn.startswith(("lea", "pea"))):
                com.append(self.name(t))
                if NAMES.get(t) and mn == "lea.l":
                    com.pop()
            m = re.match(r"^#\$([0-9a-f]+), (\(a4\)|\$1\w\w\(a4\))$", op)
            if m and int(m[1], 16) in self.f and mn == "move.l":
                com.append("-> " + self.name(int(m[1], 16)))
            for o in re.findall(r"\$([0-9a-f]+)\(a4\)", op):
                if int(o, 16) in self.fld:
                    com.append("o." + self.fld[int(o, 16)])
            s = f"  {x:06X}  {mn:<9}{op}"
            out.append(s + " " * max(1, 46 - len(s)) + "; " + ", ".join(com) if com else s)
        return "\n".join(out) + "\n"

    def csrc(self, a):
        s = self.c.get(a)
        if s is None:
            return f"/* {self.name(a)} (${a:06X}): o Ghidra não decompilou; ver o .asm */\n"
        s = s.replace("/* WARNING: Unknown calling convention */", "").strip("\n") + "\n"
        s = re.sub(r"( *)entra__(\w+)\(", r"\1o->rotina = \2;\n\1\2(", s)
        s = s.replace("undefined1", "u8").replace("undefined2", "u16").replace("undefined4", "u32")
        return f"/* ${a:06X} */\n{s}\n"


def phases(m):
    """Endereços de todo o código do golpe, na ordem em que aparece."""
    out = []

    def go(v):
        if "trans" not in v:
            return
        for a in [v["entry"]] + [t[k] for t in v["trans"] for k in ("pc", "to") if t[k]]:
            if 0x3B000 <= a < 0x100000 and a not in out:
                out.append(a)
        for k in list(v.get("kids", ())) + list(v.get("hooks", ())):
            go(k)
    for v in m["variants"]:
        go(v)
    return out


def sets(m, off):
    """Valores constantes gravados em um campo do objeto durante o golpe."""
    out = []

    def go(v):
        for t in v.get("trans", ()):
            for e in t["ev"]:
                if e[0] == "set" and e[1] == off and isinstance(e[2], (int, float)) and e[2] not in out:
                    out.append(e[2])
        for k in list(v.get("kids", ())) + list(v.get("hooks", ())):
            go(k)
    for v in m["variants"]:
        go(v)
    return out


def anims_of(m, cid):
    out = {}

    def go(v, ch):
        for t in v.get("trans", ()):
            for e in t["ev"]:
                if e[0] == "set" and e[1] == 0x72 and isinstance(e[2], int):
                    out.setdefault((ch, e[2]), None)
        for k in v.get("kids", ()):
            c, a = k.get("char"), k.get("action")
            c = c if isinstance(c, int) else ch
            if isinstance(a, int):
                out.setdefault((c, a), None)
            go(k, c)
        for k in v.get("hooks", ()):
            go(k, ch)
    for v in m["variants"]:
        go(v, cid)
    return list(out)


def rng(r):
    return ", ".join(f"{a}" if a == b else f"{a}–{b}" for a, b in r) or "—"


def bx(boxes):
    return " ".join(f"{kind(b[0])}#{b[0]}[{b[1]:+d},{b[2]:+d} ±{b[3]}×{b[4]}]" for b in boxes) or "—"


def pick(ms, *modes):
    """Melhor experiência entre os modos: a de mais acertos, depois a mais perto."""
    c = [x for x in ms if x[1] and x[1]["modo"] in modes]
    if not c:
        return None
    return max(c, key=lambda x: (len(x[1]["hits"]), -x[1]["dist"]))


def guard(ms, mode):
    c = [x[1] for x in ms if x[1] and x[1]["modo"] == mode and x[1]["hits"]]
    if not c:
        return None
    # pelas costas a direção da defesa se inverte e a sonda não a troca: só vale o contato pela frente
    c = [m for m in c if not m["hits"][0]["costas"]] or c
    # o primeiro contato decide; basta uma distância em que a defesa falhou
    if any(not m["hits"][0]["defendido"] for m in c):
        return False
    return True


def section(cx, cid, title, ms, basic, acts, js):
    """Markdown das medidas de uma variação."""
    wh, ht = pick(ms, "whiff"), pick(ms, "hit") or pick(ms, "air")
    ar = pick(ms, "air")
    if ht and not ht[1]["hits"] and ar and ar[1]["hits"]:
        ht = ar
    base = wh or ht
    if not base:
        js["medido"] = False
        return [f"### {title}", "", "A sonda não conseguiu executar esta variação.", ""]
    m = base[1]
    if not wh and ht:
        m = ht[1]
    o = [f"### {title}", ""]
    j = js
    j["quadros"] = {k: m[k] for k in ("startup", "ativo", "total", "ar", "sem_corpo", "autodefesa",
                                      "nao_agarravel", "anula_projetil", "armadura", "captura", "contra",
                                      "refletor", "altura", "alcance", "desloc", "altura_max", "barra")}
    j["quadros"]["recuperacao"] = m.get("recuperacao")
    pjs = sorted((q for q in m["objetos"] or (ht[1]["objetos"] if ht else []) if q["ataque"]),
                 key=lambda q: q["ataque"][0][0])
    rows = [("Startup (quadros antes do 1º ativo)", m["startup"] if m["startup"] is not None else "—"),
            ("Quadros ativos (corpo)", rng(m["ativo"])),
            ("Recuperação", m.get("recuperacao", "—")),
            ("Total até ficar livre", f"{m['total']}" + ("" if m["terminou"] else "+ (não terminou na medição)"))]
    if m["startup"] is None and pjs:
        rows[0] = ("Startup do projétil / objeto", pjs[0]["ataque"][0][0] - 1)
        rows[1] = ("Quadros ativos", "projétil, ver abaixo")
        rows[2] = ("Recuperação após soltar", max(0, m["total"] - pjs[0]["ataque"][0][0]))
        j["quadros"]["startup"], j["quadros"]["recuperacao"] = rows[0][1], rows[2][1]
    if m["ar"]:
        rows.append(("No ar", rng(m["ar"]) + f" (altura máx. {m['altura_max']} px)"))
    if m["sem_corpo"]:
        rows.append(("Invulnerável (sem caixa de corpo)", rng(m["sem_corpo"])))
    if m["autodefesa"]:
        rows.append(("Defesa automática (caixa 11)", rng(m["autodefesa"])))
    for k, t in (("armadura", "Armadura (caixa 9)"), ("captura", "Captura / investida (caixa 55)"),
                 ("contra", "Janela de contra-ataque (caixas 56–57)"),
                 ("refletor", "Reflete projéteis (caixa 63)")):
        if m[k]:
            rows.append((t, rng(m[k])))
    alt = m["altura"] or (ht[1]["altura"] if ht else [])
    if alt and alt != ["qualquer"]:
        rows.append(("Altura na ROM", ", ".join(alt)))
    alc = m["alcance"] or (ht[1]["alcance"] if ht else [])
    if alc:
        rows.append(("Contra rival em queda / caído", ", ".join(alc)))
    if m["anula_projetil"]:
        rows.append(("Caixa tipo projétil no corpo (anula projéteis)", rng(m["anula_projetil"])))
    if m["nao_agarravel"]:
        rows.append(("Não agarrável", rng(m["nao_agarravel"])))
    can = (ht or base)[1]["cancela"] or m["cancela"]
    if can:
        rows.append(("Janela de cancelamento", "; ".join(f"{rng(r)} ({CANCEL[c]})" for c, r in can)))
    if m["desloc"]:
        rows.append(("Deslocamento", f"{m['desloc']:+d} px"))
    if m["barra"]:
        rows.append(("Barra ganha ao executar", m["barra"]))
    if ht and ht[1]["cura"]:
        rows.append(("Vida recuperada", ht[1]["cura"]))
        j["cura"] = ht[1]["cura"]
    if base[1]["autodano"]:
        rows.append(("Dano em si mesmo", base[1]["autodano"]))
        j["autodano"] = base[1]["autodano"]
    if ht and ht[1]["hits"]:
        h = ht[1]
        hs = h["hits"]
        j["acertos"] = dict(modo=h["modo"], dist=h["dist"], hits=hs, vantagem=h.get("vantagem"),
                            derruba=h.get("derruba"), ko=h.get("ko"))
        onde = " no rival no ar" if h["modo"] == "air" else ""
        rows.append((f"Acertos{onde}", f"{len(hs)} (dano {' + '.join(str(x['dano']) for x in hs)} = "
                     f"{sum(x['dano'] for x in hs)} de 103)"))
        rows.append(("Atordoamento", " + ".join(str(x["atord"]) for x in hs)))
        if h.get("ko"):
            rows.append(("Resultado", "zerou a vida do rival na medição"))
        elif h.get("derruba") or h["modo"] == "air":
            rows.append(("Resultado", "derruba / lança o rival"))
        elif h.get("vantagem") is not None:
            rows.append(("Vantagem no acerto", f"{h['vantagem']:+d}"))
    elif not basic or ht:
        rows.append(("Acertos", "nenhum nas distâncias testadas"))
    if ar and ar[1]["hits"] and not (ht and ht[1]["modo"] == "air") and not basic:
        rows.append(("Contra rival no ar", f"{len(ar[1]['hits'])} acerto(s), dano "
                     f"{sum(x['dano'] for x in ar[1]['hits'])}"))
    cr = sorted({x[0].dist for x in ms if x[1] and x[1]["hits"] and x[1]["hits"][0]["costas"]
                 and x[0].mode in ("hit", "gs", "gc")})
    if cr:
        rows.append(("Acerta pelas costas (cruza o rival)", "saindo a " + ", ".join(map(str, cr)) + " px"))
        j["cruza"] = cr
    gs, gc = guard(ms, "gs"), guard(ms, "gc")
    if gs is not None or gc is not None:
        t = {(True, True): "em pé ou agachado", (True, False): "só em pé (golpe alto)",
             (False, True): "só agachado (baixo)", (False, False): "não defensável",
             (True, None): "em pé (não acertou o rival agachado)", (None, True): "agachado (não tocou em pé)",
             (False, None): "não defendido em pé", (None, False): "não defendido agachado"}[gs, gc]
        rows.append(("Defesa", t))
        j["defesa"] = dict(em_pe=gs, agachado=gc)
        g = [x[1] for x in ms if x[1] and x[1]["modo"] in ("gs", "gc") and x[1]["hits"] and
             all(y["defendido"] for y in x[1]["hits"])]
        if g:
            g = max(g, key=lambda x: len(x["hits"]))
            chip = sum(x["dano"] for x in g["hits"])
            rows.append(("Na defesa", f"{len(g['hits'])} contato(s), dano residual {chip}, quebra de guarda "
                         f"{' + '.join(str(x['guarda']) for x in g['hits'])}"
                         + (f", vantagem {g['vantagem']:+d}" if g.get("vantagem") is not None else "")))
            j["na_defesa"] = dict(hits=g["hits"], vantagem=g.get("vantagem"))
    o += ["| Medida | Valor |", "|---|---|"] + [f"| {a} | {b} |" for a, b in rows] + [""]
    ob = [x for x in (m["objetos"] or []) + (ht[1]["objetos"] if ht and ht is not base else [])]
    pj = [x for x in m["objetos"] if x["ataque"]] or \
        [x for x in ob if x["ataque"]]
    j["projeteis"] = pj
    if pj:
        o += ["**Projéteis / objetos de ataque**", "",
              "| Aparece no quadro | Some | Ativo | Sai a (px, altura) | Percorre (px) | Média px/quadro | Ações |",
              "|---|---|---|---|---|---|---|"]
        for x in pj:
            n = max(1, x["ate"] - x["de"])
            ac = ", ".join(f"{x['char']:X}:{a:X}" for a in x["acoes"])
            o.append(f"| {x['de']} | {x['ate']} | {rng(x['ataque'])} | {x['dx']:+d}, {x['y0']} | "
                     f"{x['percorre']:+d} | {x['percorre'] / n:.1f} | {ac} |")
        o.append("")
    e = (wh or ht)[0]
    tl = timeline(e, basic, acts)
    j["linha_do_tempo"] = tl
    o += [f"<details><summary>Quadro a quadro ({'no vazio' if e.mode == 'whiff' else 'acertando'}, "
          f"{len(tl)} trechos)</summary>", "",
          "| Quadro | Dura | Ação.elem | Sprite | ΔX | Alt. | Caixas | Cancela | Objetos |",
          "|---|---|---|---|---|---|---|---|---|"]
    for x in tl:
        a = cx.an.get(cid, x["acao"])
        k = x["el"] - 1
        sp = a["frames"][k]["sprite"] if a and 0 <= k < len(a["frames"]) else None
        x["sprite"] = sp
        obs = "; ".join(f"{q['char']:X}:{q['act']:X}.{q['el']} em {q['dx']:+d},{q['y']}"
                        + (f" {bx(atk(q['caixas']))}" if atk(q["caixas"]) else "") for q in x["objs"])
        o.append(f"| {x['t']}{' (hitstop)' if x['hitstop'] else ''} | {x['dur']} | {x['acao']:X}.{x['el']} | "
                 f"{f'{sp:04X}' if sp is not None else '—'} | {x['dx']:+d} | {x['y']} | {bx(x['caixas'])} | "
                 f"{CANCEL.get(x['d'] & 12) or ''} | {obs} |")
    o += ["", "</details>", ""]
    return o


def tables(cx, cid, efs, off=0):
    o = ["| ID | Dano | Dano em contra-golpe | Atordoamento | Quebra de guarda |", "|---|---|---|---|---|"]
    js = {}
    for i in efs:
        v = [cx.p.b(t + cid * 64 + i) for t in TAB] if 0 <= i < 64 else [None] * 4
        js[i] = v
        o.append(f"| {i} | " + " | ".join("—" if x is None else str(x) for x in v) + " |")
    return o + [""], js


def anim_text(cx, acts):
    """Dump legível das animações usadas (uma linha por elemento)."""
    o, js = [], {}
    for ch, a in acts:
        d = cx.an.get(ch, a)
        o.append(f"[Ação {ch:X}:{a:X}]" + ("" if d else "  ; sem dados (tabela vazia)"))
        if not d:
            o.append("")
            continue
        o.append(f"; ${d['addr']:06X} banco 2, {d['total']} quadros, {d['end']}")
        t = 0
        for i, f in enumerate(d["frames"], 1):
            ex = []
            if f["dx"]:
                ex.append(f"desloca {f['dx']:+d}")
            ex += [f"som {s:04X}" for s in f["sounds"]]
            ex += [f"objeto {x}" for x in f["objs"]]
            if CANCEL.get(f["s7d"] & 12):
                ex.append("cancela: " + CANCEL[f["s7d"] & 12])
            if f["s7d"] & 0x80:
                ex.append("evento")
            if any(q["kind"] in ("ataque", "captura", "projétil") for q in f["boxes"]):
                ex += [q for q in (height(f["s7e"]), reach(f["s7d"])) if q]
            if f["s7c"] & 0x20:
                ex.append("janela de continuação")
            if f["s7c"] & 0x10:
                ex.append("contra-golpe")
            b = bx([(q["id"], *q["box"]) for q in f["boxes"]])
            o.append(f"{i:3}  t={t + 1:<4} dura {f['dur']:<3} sprite {f['sprite']:04X}  "
                     f"7E={f['s7e']:02X} 7C={f['s7c']:02X} 7D={f['s7d']:02X}  {b}"
                     + ("  ; " + ", ".join(ex) if ex else ""))
            t += f["dur"]
        o.append("")
        js[f"{ch:X}:{a:X}"] = {k: d[k] for k in ("addr", "end", "total", "frames", "raw")}
    return "\n".join(o), js


HEAD_C = '''/* {t}
 * Gerado pelo Ghidra 12.1 a partir do programa decifrado do KOF'98 (tools/ghidra/kof98_moves.java).
 * o = objeto do personagem (A4), p = parâmetros do jogador (A3), in = entrada (A6).
 * Funções bool devolvem a flag Z do 68000: verdadeiro quer dizer "resultado zero"
 * (physics_y: pousou; as rotinas *_sub_* de comando: não digitado).
 */
#include "{inc}_motor/kof98.h"

'''


def write(path, name, text):
    os.makedirs(path, exist_ok=True)
    with open(os.path.join(path, name), "w") as f:
        f.write(text)


TAG = dict(yashiro="Orochi", shermie="Orochi", chris="Orochi", rugal="Omega")


def merge(ch, group, ti):
    """Nomes do golpe sem repetir a mesma grafia da lista normal e da EX."""
    out = []
    for n, exs in ti.items():
        k = slug(n).replace("_", "")
        if not any(difflib.SequenceMatcher(None, k, slug(o).replace("_", "")).ratio() > 0.85
                   and not exs & e2 for o, e2 in out):
            out.append((n, exs))
    t = " / ".join(n for n, _ in out)
    if t and all(ex for ex, _, _ in group):
        t += f" ({TAG.get(ch, 'EX')})"
    if t and all(g["air"] for _, g, _ in group) and "Kuuchuu" not in t and group[0][1]["kind"] != "airthrow":
        t += " (no ar)"
    return t


def label(ch, ex):
    return EXNOME.get(ch, "EX") if ex else "normal"


def subname(subs, used, chain):
    """Nome público de uma continuação pela entrada (direção + botão)."""
    k = chain[-1]
    m = re.match(r"^(?:(.*)\+)?([ABCD/]+)$", k)
    if not m:
        return None
    d, b = key_dirs(re.sub(r"\D", "", m[1] or "")), set(m[2].replace("/", ""))
    for again in (False, True):
        for i, s in enumerate(subs):
            if (i in used) != again:
                continue
            if key_dirs(re.sub(r"\D", "", s["dirs"])) == d and set(s["btn"]) & b:
                used.add(i)
                return s["name"]
    return None


BNAME = {"perto": "em pé perto", "longe": "em pé longe", "agachado": "agachado"}


def do_basic(cx, ch, cid, exps, out, idx):
    groups = {}
    for e in exps:
        if e.name.startswith("n."):
            groups.setdefault(e.name[2:], []).append(e)
    fold = {}
    for n in groups:
        w = n.split()
        if n.startswith("pulo"):
            b = w[-1]
            k = f"{w[0]} {w[1]} {b}" if b != "CD" else f"CD aéreo {w[1]}"
        else:
            k = "CD em pé" if n == "CD" else n
        fold.setdefault(k, []).append(n)
    for k, ns in fold.items():
        sysm = k.startswith(("rolamento", "modo"))
        cat = "sistema" if sysm else "normais"
        acts = set(range(0x50, 0x7D))
        t = f"{BNAME.get(k.split()[0], k.split()[0])} {' '.join(k.split()[1:])}".strip()
        jm = dict(personagem=ch, golpe=t, categoria=cat, variacoes=[])
        md = [f"# {NOME[ch]}: {t}", "", "[Índice do personagem](../../README.md)", ""]
        used, efs = [], []
        for n in ns:
            for ex in sorted({e.ex for e in groups[n]}):
                es = [e for e in groups[n] if e.ex == ex]
                if sysm:
                    jv = dict(nome=n, ex=ex)
                    e = es[0]
                    lo, hi = (0x15100, 0x15800) if "rol" in n else (0x15800, 0x15960)
                    rr = [r for r in e.rows if lo <= r["pc"] < hi]
                    jv["total"] = len(rr)
                    jv["sem_corpo"] = [i + 1 for i, r in enumerate(rr)
                                       if not any(kind(b[0]) in CORPO for b in r["boxes"])]
                    jm["variacoes"].append(jv)
                    if ex:
                        continue
                    ac = []
                    for r in rr:
                        if (cid, r["act"]) not in ac:
                            ac.append((cid, r["act"]))
                    used += [a for a in ac if a not in used]
                    dx = rr[-1]["x"] - rr[0]["x"] if rr else 0
                    s = jv["sem_corpo"]
                    md += ["| Medida | Valor |", "|---|---|", f"| Duração | {len(rr)} quadros |",
                           f"| Deslocamento | {dx:+d} px |",
                           f"| Quadros sem caixa de corpo | {f'{s[0]}–{s[-1]} ({len(s)})' if s else 'nenhum'} |", ""]
                    continue
                ms = [(e, measure(e, True, acts)) for e in es]
                jv = dict(nome=n, ex=ex)
                sub = n.split()[2] if n.startswith("pulo") else ""
                s = section(cx, cid, f"{sub.capitalize() or t}" + (f" ({label(ch, ex)})" if ex else ""),
                            ms, True, acts, jv)
                if ex:
                    ref = next((v for v in jm["variacoes"] if v["nome"] == n and not v["ex"]), None)
                    same = ref and all(ref.get(q) == jv.get(q) for q in ("quadros",)) and \
                        [h["dano"] for h in (ref.get("acertos") or {}).get("hits", [])] == \
                        [h["dano"] for h in (jv.get("acertos") or {}).get("hits", [])]
                    if same:
                        md += [f"Na versão {label(ch, ex)}: igual.", ""]
                        jm["variacoes"].append(dict(nome=n, ex=ex, igual=True))
                        continue
                md += s
                jm["variacoes"].append(jv)
                for e, m in ms:
                    if m:
                        for a in m["acoes"]:
                            if (cid, a) not in used and a in acts:
                                used.append((cid, a))
                        efs += [x for x in m["efs"] if x not in efs and x]
        if efs:
            x, jm["tabelas"] = tables(cx, cid, efs)
            md += ["## Dados da ROM por ID de acerto", ""] + x
        if not sysm:
            md += ["O código dos golpes normais é comum a todo o elenco: `golpe_em_pe`, `golpe_agachado`, "
                   "`golpe_aereo` e `escolhe_normal_*` em [`_motor`](../../../_motor/README.md). O que muda por "
                   "personagem são a animação (`animacao.txt`), as distâncias e as tabelas acima.", ""]
        tx, jm["animacoes"] = anim_text(cx, used)
        path = os.path.join(out, cat, slug(k))
        write(path, "README.md", "\n".join(md))
        write(path, "animacao.txt", tx)
        write(path, "dados.json", json.dumps(jm, ensure_ascii=False, separators=(",", ":")))
        idx.append((cat, k, t, slug(k), jm, None))


def do_wall(cx, ch, cid, out, idx):
    """Salto na parede: rotina do motor liberada pela máscara em 0x18064."""
    e = next((e for e in cx.px if e.name == "n.sankakutobi"), None)
    if not e:
        return
    s = next(i for i, r in enumerate(e.rows) if r["act"] == 0x4A)
    n = next(i for i, r in enumerate(e.rows[s:]) if r["y"] == 0)
    R = e.rows[s:s + n]
    g = sum(1 for r in R if r["act"] == 0x4A)
    t = "Sankakutobi (salto na parede)"
    ac = list(dict.fromkeys((cid, r["act"]) for r in R))
    jm = dict(personagem=ch, golpe=t, categoria="comando", versoes=[dict(ex=None, comando="na parede, no ar: 9")],
              variacoes=[dict(total=n, parado_na_parede=g, altura_inicial=R[0]["y"],
                              altura_max=max(r["y"] for r in R), desloc=R[-1]["x"] - R[0]["x"])])
    md = [f"# {NOME[ch]}: {t}", "", "[Índice do personagem](../../README.md)", "",
          "| | |", "|---|---|",
          "| Comando | No pulo diagonal, encostado na borda da tela: direção para cima e para longe dela |",
          "| Rotina | `salto_parede` em `$013E9C`, liberada por `tem_salto_parede` (`$018052`) |", "",
          "Só Athena, Mai e Choi têm o bit ligado na máscara `$018064` (`0x00111000`).", "",
          "## Medidas no jogo", "", "| Medida | Valor |", "|---|---|",
          f"| Quadros apoiado na parede (ação 4A) | {g} |",
          f"| Caixas durante o apoio | {bx(R[0]['boxes']) if R[0]['boxes'] else 'nenhuma: invulnerável'} |",
          f"| Altura no salto do teste | {R[0]['y']} px, máxima {max(r['y'] for r in R)} px |",
          f"| Do apoio até pousar | {n} quadros, {R[-1]['x'] - R[0]['x']:+d} px |", ""]
    fs = [a for a in (0x13E64, 0x18052, 0x1806C, 0x13E9C, 0x13EE2) if a in cx.f]
    path = os.path.join(out, "comando", "sankakutobi")
    tx, jm["animacoes"] = anim_text(cx, ac)
    write(path, "README.md", "\n".join(md))
    write(path, "golpe.asm", f"; {NOME[ch]}: {t}\n\n" + "\n".join(cx.asm(a) for a in fs))
    write(path, "golpe.c", HEAD_C.format(t=f"{NOME[ch]}: {t}", inc="../../../") + "\n".join(cx.csrc(a) for a in fs))
    write(path, "animacao.txt", tx)
    write(path, "dados.json", json.dumps(jm, ensure_ascii=False, separators=(",", ":")))
    idx.append(("comando", t, t, "sankakutobi", jm, None))


def motion(m):
    if m["kind"] in ("throw", "airthrow"):
        return f"perto, {m['motion']}+{'/'.join(m['btn'])}" + (" no ar" if m["kind"] == "airthrow" else "")
    b = "+".join(m["btn"]) if m["cmd"] is None else "/".join(m["btn"] or "")
    return f"{m['motion']}{'+' if m['motion'] and b else ''}{b}"


RIVAL = {"5A": "A em pé", "5C": "C em pé", "5D": "D em pé", "2B": "B agachado",
         "2D": "D agachado (rasteira)", "9D": "D no pulo"}


def counter(cx, cid, key, v, jv):
    """Experiências com o rival atacando (plan_extra.py): o golpe capturou?"""
    es = [e for e in cx.px if e.name == key + ".0"]
    if not es or not any(kind(b[0]) == "contra" for e in es for r in e.rows for b in r["boxes"]):
        return []
    hk = {h["entry"] for h in v["hooks"] if h["hook"] == "conectou"} | {0x1B402}
    res = {}
    for e in es:
        # só contam as vezes em que o golpe do rival encostou durante a janela
        ct = next((i for i, r in enumerate(e.rows) if r["pc"] == 0x1B2C4), None)
        if ct is None or not any(kind(b[0]) == "contra" for b in e.rows[ct - 1]["boxes"]):
            continue
        nx = [r["pc"] for r in e.rows[ct:ct + 14]]
        ok = any(x in hk for x in nx)
        if not ok and 0x1B5F4 not in nx[:4]:
            continue            # quem encostou foi o golpe do próprio personagem
        q = res.setdefault(e.mode[1:3], [0, 0, 0])
        q[0] += 1
        if ok:
            q[1] += 1
            q[2] = max(q[2], e.rows[0]["q"]["life"] - min(r["q"]["life"] for r in e.rows))
    jv["contra_ataque"] = {RIVAL[k]: dict(contatos=n, capturou=c, dano=d) for k, (n, c, d) in res.items()}
    return ["**Contra-ataque**: a caixa 57 captura golpes normais dados do chão; a 56, especiais e "
            "golpes aéreos. O ataque precisa encostar na caixa, não no corpo.", "",
            "| Golpe do rival (contato dentro da janela) | Capturado | Dano devolvido |", "|---|---|---|"] + \
        [f"| {RIVAL[k]} | {c} de {n} | {d or '—'} |" for k, (n, c, d) in res.items()] + [""]


def do_move(cx, ch, cid, group, ti, exps, out, idx, shared, taken):
    """group: [(ex, golpe, linha do site)] com o mesmo handler."""
    ex0, m, x = group[0]
    cat = "arremessos" if m["kind"] in ("throw", "airthrow") else \
        "dm" if m["super"] else "comando" if m["kind"] == "command" else "especiais"
    title = merge(ch, group, ti) or f"sem nome público (${m['handler']:06X})"
    sl = slug(title)[:70] if ti else f"sem_nome_{m['handler']:06x}"
    while (cat, sl) in taken:
        sl += "_2"
    taken.add((cat, sl))
    jm = dict(personagem=ch, golpe=title, categoria=cat, handler=f"{m['handler']:06X}", versoes=[],
              variacoes=[], continuacoes=[])
    md = [f"# {NOME[ch]}: {title}", "", "[Índice do personagem](../../README.md)", "",
          "| | |", "|---|---|"]
    for ex, g, _ in group:
        extra = []
        if g["air"]:
            extra.append("só no ar")
        if g["close"]:
            extra.append("só de perto")
        for q in g["extra"]:
            if "$e1(a4) bit5" in q and "projétil único na tela" not in extra:
                extra.append("projétil único na tela")
            elif "$20(a4)" in q:
                extra.append(f"altura mínima {int(q.split('0x')[1].rstrip(chr(39)), 16)} px")
            elif "$bc(a4)" in q:
                extra.append("distância " + ("≥" if ">=" in q else "<") + " 48 px")
        ver = label(ch, ex) if any(e for e, _, _ in group) else "todas"
        c = motion(g)
        md.append(f"| Comando ({ver}) | **{c}**" + (f" ({', '.join(extra)})" if extra else "") + " |")
        jm["versoes"].append(dict(ex=ex, comando=c, raw=g.get("raw"), janela=g.get("window"),
                                  carga=g.get("charge"), condicoes=extra))
        if g.get("raw"):
            md.append(f"| Leitura na ROM ({ver}) | `{g['raw'].replace('|', '/')}`, janela {g['window']} quadros"
                      + (f", carga {g['charge']}" if g.get("charge") else "") + " |")
    if x and x.get("zh"):
        md.append(f"| Nome original | {x['zh']} |")
        jm["nome_original"] = x["zh"]
    md.append(f"| Rotina | `{cx.name(m['handler']) or ''}` em `${m['handler']:06X}` |")
    code = phases(m)
    calls = {}
    for _, g, _ in group:
        for a, n in g["calls"].items():
            if a != "null":         # destino calculado que o simulador não resolveu
                calls[int(a)] = calls.get(int(a), 0) + n
    tags = [t for a, t in ((0x25122, "recupera vida"), (0x25144, "gasta a própria vida"),
                           (0x24B6C, "consulta o contra-golpe do modo Advanced"),
                           (0x252F2, "projétil colide com projétil"),
                           (0x19AE0, "congela a tela (super flash)"),
                           (0x24EC8, "arremesso com mash")) if a in calls]
    if any(v.get("grab") or any(h["hook"] == "vítima" for h in v["hooks"]) for v in m["variants"]) \
            or m["kind"] in ("throw", "airthrow") or 0x3F8A in calls or 0x25372 in calls or 0x253E6 in calls:
        tags.append("agarra o rival")
    if tags:
        md.append(f"| Características | {', '.join(tags)} |")
    jm["caracteristicas"] = tags
    bar = [f"{b} ao executar" for b in sets(m, 0x1DE)[:4]], [f"{b} ao acertar" for b in sets(m, 0x1E0)[:4]]
    if bar[0] or bar[1]:
        md.append(f"| Ganho de barra (ROM) | {', '.join(bar[0] + bar[1])} |")
    nota = NOTAS.get((ch, m["handler"]))
    if nota:
        md += ["", f"> {nota}"]
        jm["nota"] = nota
    md += ["", "## Medidas no jogo", "",
           "Quadros de 1/60 s, contados a partir de 1, medidos no MAME. Dano contra a vida cheia de 103.", ""]
    efs = sets(m, 0xEF)
    byname = {}
    for e in exps:
        byname.setdefault(e.name, []).append(e)
    pend, seen_ms = {}, []
    for ex, g, _ in group:
        exs = sorted({int(n.split(".")[1]) for n in byname if n.startswith(f"{g['handler']:X}.")
                      and (g["ex"] is None or int(n.split(".")[1]) == ex)})
        for exx in exs:
            subs = next((y["subs"] for e2, _, y in group if e2 == exx and y), x["subs"] if x else [])
            for v in g["variants"]:
                if v["btn"] == "agarrou":
                    continue
                key = f"{g['handler']:X}.{exx}.{v['btn'] or '-'}.{v['level'] or '-'}"
                if key + ".0" not in byname or (key in pend):
                    continue
                pend[key] = 1
                bt = {"A": "fraca (A)", "B": "fraca (B)", "C": "forte (C)", "D": "forte (D)"}.get(v["btn"], "")
                t = " ".join(q for q in (f"Versão {bt}" if bt else "Golpe", v["level"] or "",
                                         f"[{label(ch, exx)}]" if len(exs) > 1 or exx else "") if q)
                ms = [(e, measure(e)) for e in byname[key + ".0"]]
                seen_ms.append(ms)
                jv = dict(botao=v["btn"], nivel=v["level"], ex=exx, chave=key + ".0")
                md += section(cx, cid, t, ms, False, (), jv)
                jm["variacoes"].append(jv)
                md += counter(cx, cid, key, v, jv)
                used = set()
                cs = {}
                for h in [v] + v["hooks"]:
                    for c in h["conts"]:
                        cs.setdefault(tuple(c["chain"]), c)
                keys = sorted(cs, key=lambda c: [list(cs).index(c[:i + 1]) if c[:i + 1] in cs else 99
                                                 for i in range(len(c))])
                for c in keys:
                    k2 = f"{key}.{'+'.join(q.replace(' ', '_') for q in c)}"
                    nm = subname(subs, used, c)
                    jc = dict(entrada=list(c), nome=nm, botao=v["btn"], nivel=v["level"], ex=exx,
                              rotina=f"{cs[c]['start']:06X}", ids=cs[c]["hits"], acoes=cs[c]["acts"])
                    ce = byname.get(k2, [])
                    ms = [(e, measure(e)) for e in ce]
                    reached = [y for y in ms if y[1] and set(cs[c]["acts"]) & set(y[1]["acoes"])]
                    jc["alcancada"] = bool(reached)
                    md += [f"#### Continuação{' **' + nm + '**' if nm else ''}: {' → '.join(c)}", ""]
                    seen_ms.append(reached)
                    if reached:
                        s = section(cx, cid, "X", reached, False, (), jc)
                        md += s[2:]
                    else:
                        win = any(r["c"] & 0x20 for y in ce + byname[key + ".0"] for r in y.rows
                                  if 0x3B000 <= r["pc"] < 0x90000)
                        jc["janela"], jc["chave"] = win, k2
                        md += [f"Existe no código (`{cx.name(cs[c]['start']) or ''}` "
                               f"`${cs[c]['start']:06X}`), mas " + (
                                   "a sonda não chegou nela." if win else "a animação desta versão não abre "
                                   "a janela de continuação (`$7C` bit 5), então ela não sai."), ""]
                    jm["continuacoes"].append(jc)
    if efs:
        tt, jm["tabelas"] = tables(cx, cid, efs)
        md += ["## Dados da ROM por ID de acerto", ""] + tt
    # código: fases próprias + rotinas locais que só este golpe usa
    fs = [a for a in code if a in cx.f]
    loc, work = [], list(fs)
    while work:
        a = work.pop()
        for t in cx.f[a]["calls"]:
            if t in cx.f and cx.f[t]["owner"] == ch and t not in fs and t not in loc:
                if cx.f[t]["phase"] or len(shared.get(t, ())) <= 1:
                    loc.append(t)
                    work.append(t)
    miss = [a for a in code if a not in cx.f]
    allf = sorted(fs) + sorted(loc)
    names = {}
    for a in allf:
        names[f"{a:06X}"] = cx.name(a)
    jm["funcoes"] = names
    md += ["## Código", "",
           "- [`golpe.asm`](golpe.asm): assembly 68000 comentado",
           "- [`golpe.c`](golpe.c): C do Ghidra, com campos e rotinas nomeados",
           "- [`animacao.txt`](animacao.txt): todos os elementos das animações usadas",
           "- [`dados.json`](dados.json): tudo isto em formato de dados", ""]
    if m["variants"] and m["variants"][0].get("trans"):
        md += ["Sequência de fases:", "", "| De | Para | Condição |", "|---|---|---|"]
        seen = set()
        for v in m["variants"]:
            for t in v["trans"]:
                r = (cx.name(t["pc"]) or f"${t['pc']:06X}",
                     cx.name(t["to"]) if t["to"] in cx.f else ("fim" if not t["to"] else f"${t['to']:06X}"))
                cond = " e ".join(q for q in [t["input"]] + t["cond"] if q) or "sempre"
                if (r, cond) in seen or len(seen) > 40:
                    continue
                seen.add((r, cond))
                md.append(f"| `{r[0]}` | `{r[1]}` | {cond.replace('|', '/')} |")
        md.append("")
    al = anims_of(m, cid)
    for ms in seen_ms:
        for _, q in ms:
            for z in ([(cid, x) for x in q["acoes"] if x >= 0x80] +
                      [(o["char"], x) for o in q["objetos"] if o["ataque"] for x in o["acoes"]] if q else ()):
                if z not in al:
                    al.append(z)
    tx, jm["animacoes"] = anim_text(cx, al)
    path = os.path.join(out, cat, sl)
    write(path, "README.md", "\n".join(md))
    write(path, "golpe.asm", f"; {NOME[ch]}: {title}\n; A4 = objeto, A3 = parâmetros, A6 = entrada\n\n"
          + "\n".join(cx.asm(a) for a in allf))
    write(path, "golpe.c", HEAD_C.format(t=f"{NOME[ch]}: {title}", inc="../../../") +
          "\n".join(cx.csrc(a) for a in allf))
    write(path, "animacao.txt", tx)
    write(path, "dados.json", json.dumps(jm, ensure_ascii=False, separators=(",", ":")))
    idx.append((cat, title, title, sl, jm, m))
    return allf, miss


def one(a):
    args, ch = a
    cx = Ctx(args)
    cid = CHARS.index(ch)
    J = patch(ch, json.load(open(f"{cx.mv}/{ch}.json")))
    r, left = match(cx.p, cx.st, ch, J["moves"])
    exps = load(f"{cx.pr}/{ch}.txt")
    fx = f"{os.path.dirname(cx.pr)}/pf/{ch}.txt"         # experiências refeitas (plan_fix.py)
    if os.path.exists(fx):
        new = load(fx)
        names = {e.name for e in new}
        exps = [e for e in exps if e.name not in names] + new
    px = f"{os.path.dirname(cx.pr)}/px/{ch}.txt"
    cx.px = load(px) if os.path.exists(px) else []
    out = os.path.join(cx.out, ch)
    shutil.rmtree(out, ignore_errors=True)
    # quantos golpes usam cada rotina local
    shared = {}
    for ex, m, _ in r:
        work, seen = [q for q in phases(m) if q in cx.f], set()
        while work:
            q = work.pop()
            if q in seen:
                continue
            seen.add(q)
            shared.setdefault(q, set()).add(m["handler"])
            work += [t for t in cx.f[q]["calls"] if t in cx.f and cx.f[t]["owner"] == ch]
    groups = {}
    for ex, m, x in r:
        if m.get("unused"):
            continue
        groups.setdefault((m["handler"], m["cmd"] is None), []).append((ex, m, x))
    idx, taken, done, miss = [], set(), set(), []
    do_basic(cx, ch, cid, exps, out, idx)
    do_wall(cx, ch, cid, out, idx)
    for g in groups.values():
        if g[0][1]["ex"] is None:
            g = g[:1]
        ti = {}
        for ex, m, x in g:
            for n in titles(ch, m, x):
                ti.setdefault(n, set()).add(ex)
        a, b = do_move(cx, ch, cid, g, ti, exps, out, idx, shared, taken)
        done |= set(a)
        miss += b
    com = sorted(a for a, f in cx.f.items() if f["owner"] == ch and a not in done)
    if com:
        write(os.path.join(out, "_comum"), "comum.asm", f"; Rotinas usadas por mais de um golpe de {NOME[ch]}\n\n"
              + "\n".join(cx.asm(a) for a in com))
        write(os.path.join(out, "_comum"), "comum.c", HEAD_C.format(
            t=f"Rotinas usadas por mais de um golpe de {NOME[ch]}", inc="../../") +
            "\n".join(cx.csrc(a) for a in com))
    md = [f"# {NOME[ch]}" + (f" / {EXNOME[ch]}" if ch in EXNOME else ""), "",
          "[Índice geral](../README.md)", "",
          "S = startup, A = quadros ativos, R = recuperação, T = total; dano na vida cheia de 103. "
          "Onde a linha traz mais de um valor, a ordem é fraca / forte; em DM, fraca DM / fraca MAX / forte DM / "
          "forte MAX; quando há versão EX, ela vem em seguida na mesma ordem. Valores iguais aparecem uma vez só.", ""]
    for cat, tt in CATS:
        L = [i for i in idx if i[0] == cat]
        if not L:
            continue
        md += [f"## {tt}", ""]
        if cat == "sistema":
            md += [f"- [{t}]({cat}/{sl}/README.md)" for _, _, t, sl, _, _ in L] + [""]
            continue
        md += ["| Golpe | Comando | S | A | R | T | Acertos | Dano | Defesa |",
               "|---|---|---|---|---|---|---|---|---|"]
        for _, _, t, sl, jm, m in L:
            vs = [v for v in jm["variacoes"] if v.get("quadros") and not (v.get("ex") and any(
                w.get("quadros") and not w.get("ex") for w in jm["variacoes"]))]

            def col(f):
                q = []
                for v in vs:
                    z = f(v)
                    z = "—" if z is None or z == "" else str(z)
                    q.append(z)
                if t.startswith(("pulo", "CD aéreo")):      # subindo e descendo: o que foi medido
                    return next((z for z in q if z != "—"), "—")
                return q[0] if len(set(q)) == 1 else " / ".join(q) if q else "—"

            def ativo(v):
                return ", ".join(str(b - a + 1) for a, b in v["quadros"]["ativo"]) or \
                    ("proj." if v.get("projeteis") else "—")

            def defesa(v):
                d = v.get("defesa")
                if not d:
                    return None
                return {(True, True): "qualquer", (True, False): "alto", (False, True): "baixo",
                        (False, False): "indefensável", (True, None): "não pega agachado"}.get(
                            (d["em_pe"], d["agachado"]), "parcial")
            cm = "; ".join(dict.fromkeys(v["comando"].replace("|", "/") for v in jm["versoes"])) if "versoes" in jm else "—"
            md.append(f"| [{t}]({cat}/{sl}/README.md) | {cm} | {col(lambda v: v['quadros']['startup'])} | "
                      f"{col(ativo)} | {col(lambda v: v['quadros']['recuperacao'])} | "
                      f"{col(lambda v: v['quadros']['total'])} | "
                      f"{col(lambda v: len(v['acertos']['hits']) if v.get('acertos') else None)} | "
                      f"{col(lambda v: sum(h['dano'] for h in v['acertos']['hits']) if v.get('acertos') else None)} | "
                      f"{col(defesa)} |")
            seen = set()
            for c in jm.get("continuacoes", ()):
                if tuple(c["entrada"]) in seen:
                    continue
                seen.add(tuple(c["entrada"]))
                h = c.get("acertos")
                md.append(f"| ↳ {c['nome'] or 'continuação'} | {' → '.join(c['entrada'])} | | | | | "
                          f"{len(h['hits']) if h else '—'} | {sum(z['dano'] for z in h['hits']) if h else '—'} | |")
        md.append("")
    if com:
        md += ["## Rotinas comuns", "", "Em [`_comum`](_comum): código que mais de um golpe chama.", ""]
    write(out, "README.md", "\n".join(md))
    st = dict(char=ch, golpes=len(idx), conts=0, sem_medida=[], nao_alcancou=[], sem_acerto=[],
              sem_nome=[], chaves=[], varrer=[], sem_janela=[], sem_codigo=[hex(q) for q in miss], site_sobra=[x["name"] for _, x in left])
    for cat, _, t, sl, jm, m in idx:
        if t.startswith("sem nome"):
            st["sem_nome"].append(sl)
        for v in jm["variacoes"]:
            if v.get("medido") is False:
                st["sem_medida"].append(f"{t} {v.get('botao')} {v.get('nivel')} {v.get('nome', '')}")
            elif m and not v.get("acertos"):
                st["varrer"].append(v["chave"])
                st["sem_acerto"].append(f"{t} {v.get('botao') or ''}{v.get('nivel') or ''}")
        for c in jm.get("continuacoes", ()):
            st["conts"] += 1
            if not c["alcancada"]:
                st["chaves"].append(c["chave"])
                st["nao_alcancou" if c["janela"] else "sem_janela"].append(
                    f"{t} > {' > '.join(c['entrada'])} ({c['botao']} {c['nivel'] or ''} ex={c['ex']})")
    return st


def engine(cx):
    """Pasta _motor: rotinas comuns, agrupadas por faixa de endereço."""
    out = os.path.join(cx.out, "_motor")
    shutil.rmtree(out, ignore_errors=True)
    fs = sorted(a for a, f in cx.f.items() if not f["owner"])
    write(out, "motor.asm", "; Rotinas do motor usadas pelos golpes\n\n" + "\n".join(cx.asm(a) for a in fs))
    write(out, "motor.c", HEAD_C.format(t="Rotinas do motor usadas pelos golpes", inc="../") +
          "\n".join(cx.csrc(a) for a in fs))
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../ghidra/kof98_moves.java")).read()

    def struct(name, var, size):
        b = src[src.index(f"{var} = {{"):]
        b = b[:b.index("};")]
        o, at = [f"typedef struct {name} {{"], 0
        ty = dict(F="Rotina *", O="Obj *", P="Param *", p="void *", i="s32 ", s="s16 ", S="u16 ", B="u8 ")
        sz = dict(F=4, O=4, P=4, p=4, i=4, s=2, S=2, B=1)
        for f, t, n in sorted(((int(a, 16), t, n) for a, t, n in re.findall(r'"([0-9a-f]+) (\w+) (\w+)"', b))):
            if f < at:
                continue
            if f > at:
                o.append(f"    u8 field_0x{at:x}[0x{f - at:x}];")
            if t.isdigit():
                o.append(f"    u8 {n}[{t}];".ljust(40) + f"/* +${f:03X} */")
                at = f + int(t)
            else:
                o.append(f"    {ty[t]}{n};".ljust(40) + f"/* +${f:03X} */")
                at = f + sz[t]
        if at < size:
            o.append(f"    u8 field_0x{at:x}[0x{size - at:x}];")
        return "\n".join(o + [f"}} {name};", ""])
    h = ["/* Tipos do KOF'98 (arcade) usados no código decompilado. Só para leitura: os",
         "   arquivos .c são a saída do Ghidra e não formam um programa compilável. */",
         "#ifndef KOF98_H", "#define KOF98_H", "", "typedef unsigned char u8, byte;",
         "typedef unsigned short u16, ushort;", "typedef unsigned int u32, uint;",
         "typedef signed short s16;", "typedef signed int s32;   /* posições e velocidades: 16.16 */",
         "typedef unsigned char bool;", "", "typedef struct Obj Obj;", "typedef struct Param Param;",
         "typedef struct Entrada Entrada;",
         "typedef void Rotina(Obj *o, Param *p, Entrada *in);", "",
         struct("Obj", "OBJ", 0x200), struct("Param", "PAR", 0x200), struct("Entrada", "INP", 0x18),
         "#endif", ""]
    write(out, "kof98.h", "\n".join(h))
    md = ["# Motor", "", "[Índice geral](../README.md)", "",
          "Rotinas que os golpes chamam. `motor_xxxxxx` ainda não tem nome próprio.", "",
          "| Endereço | Rotina | Entradas além de o/p/in | Devolve |", "|---|---|---|---|"]
    rt = dict(z="flag Z", d0="D0", a0="A0", a1="A1 (objeto criado)")
    for a in fs:
        f = cx.f[a]
        md.append(f"| `${a:06X}` | `{f['name']}` | {', '.join(i.upper()[:2] for i in f['inp']) or '—'} | "
                  f"{rt.get(f['ret'], '—')} |")
    write(out, "README.md", "\n".join(md) + "\n")


def root(out, chars):
    """Índice geral, com a legenda e os golpes agrupados por propriedade."""
    D = []
    for ch in chars:
        for cat, _ in CATS:
            d = os.path.join(out, ch, cat)
            for sl in sorted(os.listdir(d)) if os.path.isdir(d) else ():
                fn = os.path.join(d, sl, "dados.json")
                if os.path.exists(fn):
                    D.append((ch, cat, sl, json.load(open(fn))))
    md = ["# KOF'98 (arcade): código e dados dos golpes", "",
          "Extraído do programa 68000 decifrado do Neo Geo e medido no MAME. Uma pasta por personagem, uma por "
          "golpe. Material derivado da ROM: uso local, não redistribuir.", "",
          "## Personagens", "", "| Personagem | Pastas de golpe | Continuações |", "|---|---|---|"]
    for ch in chars:
        L = [d for c, _, _, d in D if c == ch]
        n = NOME[ch] + (f" / {EXNOME[ch]}" if ch in EXNOME else "")
        md.append(f"| [{n}]({ch}/README.md) | {len(L)} | "
                  f"{len({(d['golpe'], tuple(c['entrada'])) for d in L for c in d.get('continuacoes', ())})} |")
    md += ["", "Rotinas comuns do jogo: [`_motor`](_motor/README.md).", "",
           "## Em cada pasta de golpe", "",
           "| Arquivo | Conteúdo |", "|---|---|",
           "| `README.md` | comando, quadros, dano, defesa, projéteis, continuações e quadro a quadro |",
           "| `golpe.asm` | assembly 68000 comentado (os golpes normais usam código comum, em `_motor`) |",
           "| `golpe.c` | C do Ghidra, para leitura (não compila) |",
           "| `animacao.txt` | elementos das animações do golpe e dos objetos que ele cria |",
           "| `dados.json` | os mesmos dados para uso em programa |", "",
           "## Como ler", "",
           "- Quadros são de 1/60 s. **Startup** é o número de quadros antes do primeiro ativo.",
           "- O dano é contra a vida cheia de 103, sem contra-golpe, medido no jogo. A cada acerto o jogo "
           "corta pela metade o dano daquele ID, até a rotina `0x18C1C` recarregá-lo. Antes de aplicar, a rotina "
           "`0x18D2C` ajusta o valor da tabela, por isso ele difere do medido.",
           "- A defesa vem do teste no jogo. Um golpe pode ser **baixo** por dois motivos: o bit de altura em "
           "`$7E` ou a posição, quando a caixa de ataque fica nos pés, abaixo da caixa de guarda em pé.",
           "- Caixas aparecem como `função#ID[x,y ±meia largura×meia altura]`, relativas ao pé do personagem.",
           "", "| ID | Função |", "|---|---|",
           "| 1–8 | corpo (7 ignora golpes de nível 1; 8 só é atingida por golpes de nível 2) |",
           "| 9 | armadura |", "| 10 | guarda |", "| 11 | defesa automática |",
           "| 12–23 | ataque normal |", "| 24–54 | ataque especial |",
           "| 55 | captura: agarrão de comando ou investida |",
           "| 56 / 57 | contra-ataque a especiais e golpes aéreos / a golpes normais do chão |",
           "| 58–62 | projétil, por força |", "| 63 | refletor de projéteis |", "",
           "| Byte | Significado |", "|---|---|",
           "| `$7C` | bits 0–3 ligam as caixas; 4 janela de contra-golpe; 5 janela de continuação; 7 fim |",
           "| `$7D` | bits 0–1 nível contra rival em queda ou caído; 2–3 cancelamento; 7 evento do código |",
           "| `$7E` | bits 2–3 altura: 4 baixo, 8 alto, C indefensável |", "",
           "## Golpes por propriedade", "",
           "Vistos nas medições. Golpes normais ficam de fora.", ""]

    def q(k):
        return lambda v: bool((v.get("quadros") or {}).get(k))

    def grupo(t, f, var=True):
        o = {}
        for ch, cat, sl, d in D:
            if cat in ("normais", "sistema"):
                continue
            if any(f(v) for v in d["variacoes"] + d.get("continuacoes", [])) if var else f(d):
                o.setdefault(ch, []).append(f"[{d['golpe']}]({ch}/{cat}/{sl}/README.md)")
        md.extend([f"### {t}", ""] + ([f"- **{NOME[c]}**: {', '.join(x)}" for c, x in o.items()] or ["Nenhum."]) + [""])
    grupo("Projéteis e objetos de ataque", lambda v: bool(v.get("projeteis")))
    grupo("Agarram o rival", lambda d: "agarra o rival" in d.get("caracteristicas", ()), False)
    grupo("Contra-ataque", q("contra"))
    grupo("Refletem projéteis", q("refletor"))
    grupo("Defesa automática", q("autodefesa"))
    grupo("Armadura", q("armadura"))
    grupo("Invulneráveis em algum trecho", q("sem_corpo"))
    grupo("Só defendidos agachado (baixo)", lambda v: (v.get("defesa") or {}) == dict(em_pe=False, agachado=True))
    grupo("Só defendidos em pé (alto)", lambda v: (v.get("defesa") or {}) == dict(em_pe=True, agachado=False))
    grupo("Recuperam vida", lambda v: bool(v.get("cura")))
    grupo("Podem gastar a própria vida (há um ramo no código)",
          lambda d: "gasta a própria vida" in d.get("caracteristicas", ()), False)
    grupo("Acertam pelas costas (cruzam o rival)", lambda v: bool(v.get("cruza")))
    write(out, "README.md", "\n".join(md))
    write(out, ".gitignore", "# material derivado da ROM: não versionar\n*\n")


if __name__ == "__main__":
    A = sys.argv[1:8]
    chars = sys.argv[8:] or CHARS
    with Pool(8) as po:
        S = po.map(one, [(A, c) for c in chars], chunksize=1)
    engine(Ctx(A))
    json.dump(S, open(os.path.join(A[6], "_motor", "resumo.json"), "w"), ensure_ascii=False, indent=1)
    if len(chars) == len(CHARS):
        root(A[6], chars)
    for s in S:
        print(s["char"], s["golpes"], "golpes", s["conts"], "continuações",
              {k: len(v) for k, v in s.items() if isinstance(v, list) and v})
