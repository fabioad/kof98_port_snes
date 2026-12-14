#!/usr/bin/env python3
"""Restore the AIR actions a wired state needs but the SNES .air lost.

trim_air.py deletes actions that no ``anim =``/``value =`` in the character's
.cns/.cmd mentions.  That works while the port maps every state the source
chains into, but a multi-state special whose follow-up state is not wired yet
loses its attack clip, and once the state is wired the clip is gone.  Rugal's
Double Tomahawk (1101/1102) and Vanishing Rush (1601/1602) were exactly that.

This tool walks only what the port actually uses:

  * the states of every wired sid (cfg["moves"], POST_CAL_REACTIVATED,
    remaining_specials.STRIKES/GRABS, including its phase states)
  * every ChangeState/Helper stateno reachable from them, plus the anims a
    reachable state asks for with ChangeAnim
  * the action each of those states displays (``anim =`` in the header)

Any of those actions missing from the current .air is copied verbatim from
``<air>.orig`` (the copy trim_air kept).  Actions the port never displays are
left alone: they would only bloat the file, and the importer ignores them.

An action already present is never rewritten, so hand-edited and synthesized
clips (Sakura's entrance, the Eye Beam 1702, the air-dive boxes) stay as they
are; the report lists the ones that have a real source action available.

Usage:
  restore_air_actions.py [--apply] [--chars kyo,rugal] [--verbose]

Without --apply nothing is written; the report shows, per character, how many
actions would come back and how many cells/elements they add.
"""
import argparse
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

ACTION_RE = re.compile(r"^\[Begin Action (\d+)\][^\n]*$", re.M)


def split_air(text):
    """-> (preamble, [(number, block_text)], trailing_newline_style)"""
    marks = list(ACTION_RE.finditer(text))
    if not marks:
        return text, []
    head = text[:marks[0].start()]
    blocks = []
    for i, m in enumerate(marks):
        end = marks[i + 1].start() if i + 1 < len(marks) else len(text)
        blocks.append((int(m.group(1)), text[m.start():end]))
    return head, blocks


def cel_keys(body):
    """(group, index) pairs a block displays; -1 marks an invisible hit frame."""
    out = set()
    for line in body.splitlines():
        m = re.match(r"^\s*(-?\d+)\s*,\s*(-?\d+)\s*,", line)
        if m:
            g, n = int(m.group(1)), int(m.group(2))
            if g >= 0:
                out.add((g, n))
    return out


def count_elements(body):
    return len(re.findall(r"^\s*-?\d+\s*,\s*-?\d+\s*,", body, flags=re.M))


def parse_states(text):
    """Statedef -> header anim, ChangeState targets, helper states, anims."""
    out = {}
    for m in re.finditer(r"^\[Statedef (\d+)\](.*?)(?=^\[Statedef |\Z)",
                         text, flags=re.M | re.S):
        sid = int(m.group(1))
        body = m.group(2)
        head = body.split("[State", 1)[0]
        a = re.search(r"^anim\s*=\s*(\d+)", head, flags=re.M)
        next_states, helper_states, anims = [], [], []
        for c in re.finditer(r"^\s*\[State[^\]]*\]\s*(.*?)(?=^\s*\[State|^\[Statedef|\Z)",
                             body, flags=re.M | re.S):
            ctrl = c.group(1)
            t = re.search(r"^\s*type\s*=\s*(\w+)", ctrl, flags=re.M | re.I)
            if not t:
                continue
            kind = t.group(1).lower()
            if kind == "changestate":
                for v in re.findall(r"^\s*value\s*=\s*(\d+)", ctrl, flags=re.M):
                    next_states.append(int(v))
            elif kind == "helper":
                for v in re.findall(r"^\s*stateno\s*=\s*(\d+)", ctrl, flags=re.M):
                    helper_states.append(int(v))
            elif kind == "changeanim":
                for v in re.findall(r"^\s*value\s*=\s*(\d+)", ctrl, flags=re.M):
                    anims.append(int(v))
        out[sid] = {"anim": int(a.group(1)) if a else None,
                    "next": next_states, "helpers": helper_states,
                    "anims": anims}
    return out


def wanted_actions(name, cfg, states):
    """Actions the port displays for this character (wired states only)."""
    import build_fight as B
    from remaining_specials import STRIKES, GRABS

    anims = cfg.get("anims") or {}
    roots = set(cfg.get("moves", {}).values())
    roots |= {st for _sid, st, _a in B.POST_CAL_REACTIVATED.get(name, ())}
    roots |= set(STRIKES.get(name, {}))
    roots |= set(GRABS.get(name, {}))
    # Flattened timelines also play their phase states.
    for phases, _d in (STRIKES.get(name, {}) or {}).values():
        roots |= set(phases)
    for _cap, phases, _d in (GRABS.get(name, {}) or {}).values():
        roots |= set(phases)

    wanted, seen, todo = set(), set(), [s for s in roots if s in states]
    while todo:
        st = todo.pop()
        if st in seen:
            continue
        seen.add(st)
        info = states[st]
        if info["anim"] is not None:
            wanted.add(info["anim"])
        wanted.update(info["anims"])
        for nxt in info["next"] + info["helpers"]:
            if nxt in states and nxt not in seen:
                todo.append(nxt)
    # Explicit sid -> anim overrides (port-side remaps) are displayed too.
    for sid, anum in anims.items():
        if isinstance(anum, int):
            wanted.add(anum)
    return wanted, seen


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--chars")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()

    import build_fight as B

    only = {c.strip() for c in args.chars.split(",")} if args.chars else None
    total_new, total_cels, total_chars = 0, 0, 0
    rows = []
    for name in sorted(B.CHARS):
        cfg = B.CHARS[name]
        air = cfg.get("air")
        if not air:
            continue
        air = air if os.path.isabs(air) else os.path.join(ROOT, air)
        orig = air + ".orig"
        if not os.path.exists(air) or not os.path.exists(orig):
            continue
        if only and name not in only:
            continue
        cns_path = cfg.get("cns")
        if not cns_path or not os.path.exists(os.path.join(ROOT, cns_path)
                                              if not os.path.isabs(cns_path) else cns_path):
            continue
        cns_path = cns_path if os.path.isabs(cns_path) else os.path.join(ROOT, cns_path)

        cur_text = open(air, encoding="utf-8-sig", errors="replace").read()
        head, cur_blocks = split_air(cur_text)
        cur_map = {n: b for n, b in cur_blocks}
        _head_o, orig_blocks = split_air(open(orig, encoding="utf-8-sig",
                                              errors="replace").read())
        orig_map = {n: b for n, b in orig_blocks}

        states = parse_states(open(cns_path, encoding="utf-8",
                                   errors="replace").read())
        wanted, wired = wanted_actions(name, cfg, states)
        missing = sorted(a for a in wanted if a not in cur_map and a in orig_map)

        have_cels = set()
        for b in cur_map.values():
            have_cels |= cel_keys(b)
        new_cels, new_elems = set(), 0
        for a in missing:
            new_cels |= (cel_keys(orig_map[a]) - have_cels)
            new_elems += count_elements(orig_map[a])

        rows.append((name, len(wired), len(wanted), len(missing),
                     len(new_cels), new_elems))
        if not missing:
            continue
        total_new += len(missing)
        total_cels += len(new_cels)
        total_chars += 1

        if args.apply:
            text = cur_text
            for a in missing:                     # insert in numeric order
                block = orig_map[a]
                if not block.endswith("\n"):
                    block += "\n"
                m = ACTION_RE.search(text)
                later = [x.start() for x in ACTION_RE.finditer(text)
                         if int(x.group(1)) > a]
                if later:
                    text = text[:later[0]] + block + "\n" + text[later[0]:]
                else:
                    text = text.rstrip("\n") + "\n\n" + block
            open(air, "w").write(text)
        if args.verbose:
            print(f"{name}: restored {missing}")

    print(f"{'char':13s} {'estados':>7s} {'acoes':>6s} {'faltando':>8s} "
          f"{'cels+':>6s} {'elem+':>6s}")
    for name, nw, na, nm, nc, ne in rows:
        flag = "" if nm else "  ok"
        print(f"{name:13s} {nw:7d} {na:6d} {nm:8d} {nc:6d} {ne:6d}{flag}")
    print(f"\n{total_chars} personagens, {total_new} acoes, "
          f"{total_cels} celulas novas"
          + ("" if args.apply else "  (dry-run: nada escrito)"))


if __name__ == "__main__":
    main()
