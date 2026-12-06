#!/usr/bin/env python3
"""Regenerate work/supers_catalog.json from the compiled fight tables.

The catalog is the consumer-facing super list used by capture_all_supers.py
and montage_all_supers.py.  It is derived from build/gen_fight artifacts:

- <name>CmdTab / <name>Mot<N> / <name>PowTab in <name>_spr.inc
- the PRACTICE command list (<name>CmdList in <name>_spr.inc for the
  FIXED_CMD_LIST roster, <name>_cmdlist.inc otherwise) for category,
  display name and row index
- max_masks.inc for the MAX/SDM slot bitmask

A catalog entry is a launchable meter-cost move: a CmdTab row whose target
sid costs at least one stock (PowTab <= -1000) or sits in the super slot
range 85-89.  Structural continuations (PowTab cost but no command row)
are not launchable and stay out.  Extra fields:

- max_gate: the engine arms the MAX/Quick-SDM gate for this sid
  (slots 85-89 with the descriptor mask bit set)
- healing: true for by-design self-heal moves (Kensou's Niku Man)
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools" / "tests"))

from audit_specials_headless import section, numbers, character  # noqa: E402
from test_roster import parse_tables                             # noqa: E402
import build_fight as bf                                         # noqa: E402

TABLES = ROOT / "build/gen_fight"
OUT = ROOT / "work" / "supers_catalog.json"

# Physical pad button for each compiled element bit (PushHist token routing:
# physical Y -> bit1, X -> bit2, B -> bit4, A -> bit8, L -> 16, R -> 32).
PHYSICAL = {1: "Y", 2: "X", 4: "B", 8: "A", 16: "L", 32: "R", 64: "SELECT"}
DIRECTION = {0: "", 1: "↑", 2: "↓", 4: "→", 5: "↗", 6: "↘", 8: "←",
             9: "↖", 10: "↙"}
HEALING = {("kensou", 109)}          # Niku Man: LifeAdd self-heal by design


def command_text(rule):
    """Compact glyph notation matching the catalog's historical format."""
    pieces = []
    for direction, mask in rule["elements"]:
        if direction & 15:
            piece = DIRECTION.get(direction & 15, "?")
            if direction & 32:
                piece = f"[{piece}]"
            pieces.append(piece)
        if mask:
            finish = "+".join(v for k, v in PHYSICAL.items() if mask & k)
            if pieces and direction & 15:
                pieces[-1] += "+" + finish
            else:
                pieces.append("+" + finish if pieces else finish)
    return "".join(pieces)


def parse_cmdlist(name):
    """sid -> (index, cat, display) rows of the compiled PRACTICE list."""
    path = (TABLES / f"{name}_spr.inc") if name in bf.FIXED_CMD_LIST else \
        (TABLES / f"{name}_cmdlist.inc")
    if not path.exists():
        path = TABLES / f"{name}_spr.inc"
    text = path.read_text()
    strings = {}
    import re
    for match in re.finditer(
            r"^([A-Za-z0-9_]+): \.db (\d+)((?:,\d+)*)\s*$", text, re.M):
        ids = [int(v) for v in match.group(3).split(",") if v]
        strings[match.group(1)] = "".join(
            bf.CHARSET[v] if v < len(bf.CHARSET) else "?" for v in ids)
    match = re.search(rf"^{name}CmdList:\s*\n\s*\.db (\d+)", text, re.M)
    if not match:
        return {}
    count = int(match.group(1))
    lines = [line.strip() for line in text[match.end():].splitlines()]
    rows = {}
    i = 0
    while len(rows) < count and i + 1 < len(lines):
        if not lines[i].startswith(".db"):
            i += 1
            continue
        sid, cat = (int(v) for v in lines[i].split(None, 1)[1].split(","))
        refs = re.findall(r"[A-Za-z0-9_]+", lines[i + 1])
        idx = int(refs[1].rsplit("CmdName", 1)[-1] or
                  refs[1].rsplit("CmdKey", 1)[-1])
        rows[sid] = (idx, cat, strings.get(refs[1], ""))
        i += 2
    return rows


def metered_cat(sid, max_gate):
    """Catalog category for a launchable meter-cost move.

    4 marks moves with the engine's MAX/Quick-SDM gate (slots 85-89 with
    the descriptor bit, plus the reactivated meter-cost supers the capture
    flow drives with the MAX variant); 3 is an ordinary super.
    """
    if max_gate or sid not in (85, 86, 87, 88, 89):
        return bf.CMD_CAT_MAX
    return bf.CMD_CAT_SUPER


def max_masks():
    masks = {}
    for line in (TABLES / "max_masks.inc").read_text().splitlines():
        line = line.strip()
        if line.endswith("MaxMask") or "MaxMask" not in line:
            continue
        key, _, value = line.partition("=")
        masks[key.strip().replace("MaxMask", "")] = int(value.strip())
    return masks


def placeholder(label):
    return (not label or label.startswith("special_")
            or label.startswith("state ") or label == "SUPER")


def build():
    old = json.loads(OUT.read_text()) if OUT.exists() else {}
    masks = max_masks()
    catalog = {}
    stats = {"entries": 0, "new": [], "dropped": []}
    for info in parse_tables().values():
        name = info["name"]
        text = (TABLES / f"{name}_spr.inc").read_text()
        cost = [v[0] for v in numbers(section(text, name + "PowTab"), "dw")]
        data = character(name, TABLES)
        cmdlist = parse_cmdlist(name)
        entries = []
        seen = set()
        for rule in data["rules"]:
            sid = rule["sid"]
            if sid in seen or sid == 96:
                continue
            super_slot = 85 <= sid <= 89
            metered = sid < len(cost) and cost[sid] <= -1000
            if not (metered or super_slot):
                continue
            if sid not in {r[-1] for r in numbers(section(text, name + "CmdTab"))
                           if len(r) == 7}:
                continue
            seen.add(sid)
            meta = data["metadata"].get(sid, {})
            state = meta.get("state")
            label = meta.get("label") or ""
            mask = masks.get(name, 0)
            max_gate = super_slot and bool(mask & (1 << (sid - 85)))
            idx, display = len(entries), ""
            if sid in cmdlist:
                idx, _hud_cat, display = cmdlist[sid]
            cat = metered_cat(sid, max_gate)
            old_entries = {e["sid"]: e for e in old.get(name, {}).get("entries", [])}
            prev = old_entries.get(sid, {})
            # Keep the richer curated labels; fall back to the compiled one,
            # then to the HUD display text.
            if not placeholder(prev.get("label", "")):
                label = prev["label"]
            elif placeholder(label):
                label = prev.get("label") or display or f"special_{sid}"
            entry = {
                "index": idx,
                "sid": sid,
                "cat": cat,
                "name": name,
                "display": display or prev.get("display", ""),
                "command": command_text(rule),
                "state": state,
                "label": label,
                "elements": rule["elements"],
                "row": rule["row"],
                "max_gate": bool(max_gate),
            }
            if (name, sid) in HEALING:
                entry["healing"] = True
            entries.append(entry)
            if sid not in old_entries:
                stats["new"].append(f"{name}:{sid}")
        for sid in old_entries:
            if sid not in seen:
                stats["dropped"].append(f"{name}:{sid}")
        entries.sort(key=lambda e: (e["cat"], e["sid"]))
        catalog[name] = {"cell": info["cell"], "entries": entries}
        stats["entries"] += len(entries)
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(json.dumps(catalog, indent=1, ensure_ascii=False) + "\n")
    return stats


if __name__ == "__main__":
    stats = build()
    print(f"wrote {OUT}: {stats['entries']} entries")
    print(f"new: {len(stats['new'])}", ", ".join(stats["new"][:40]))
    print(f"dropped: {len(stats['dropped'])}", ", ".join(stats["dropped"][:40]))
