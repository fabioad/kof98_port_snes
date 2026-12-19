"""Standing proximity HitDefs, sharing the existing animation/CHR pages.

Mappings are source Statedefs, in LP/HP/LK/HK order. None means the source
has no separate close normal for that button; do not invent an extra hit.

Profile word 15 is the close animation body ({name}AnimCN{sid}, or 0 = the
far clip): the far sprites on the arcade close timing and boxes.
"""
import arcade_combat
import copy
import json
import re
from pathlib import Path

STANDARD = (205, 215, 235, 245)
SOURCE = {
    'omegarugal': (201, 211, 231, 241),
    'ralf': (None, 202, 204, 206),
    'leona': (205, 225, 215, 235),
    'mature': (None, 210, None, 230),
    'vice': (None, None, None, None),
    'yuri': (200, 202, 204, 206),
    'kensou': (None, 250, 230, 270),
    # King_SNES.cns: 200 close LP, 210 close HP, 220 close LK, 230 close HK
    'king': (200, 210, 220, 230),
    # Mai.cmd: 200/210/220/230 at point blank (205.. are the far normals)
    'mai': (200, 210, 220, 230),
    'chizuru': (None, None, None, None),
    'shermie': (None, 245, None, None),
    'chris': (None, 245, 225, 265),
    'mary': (201, 215, 236, 246),
    'billy': (201, 221, 211, 231),
    'yamazaki': (205, 215, 235, 245),
    'lucky': (210, 250, 230, 270),
    'brian': (205, 225, 215, 235),
}
ROWS = {}


def profiles(name, cfg, moves, hitdefs, final_rows, limit_pushback,
             headers=None, statedefs=None, anims=None):
    """anims: {sid: label} of the close-normal animation bodies (arcade
    close timing on the far sprites).  Profile word 15 points at it; a
    profile with a body but no close HitDef of its own keeps the far row."""
    result = []
    close_anims = anims or {}
    for sid, source in zip(range(5, 9), SOURCE.get(name, STANDARD)):
        far = final_rows[sid]
        candidates = list(hitdefs.get(source, []))
        if statedefs is not None:
            controls = [c for c in statedefs.get(source, [])
                        if c.get('type', '').lower() == 'hitdef']
            base_anim = str((headers or {}).get(source, {}).get('anim', source))
            selected = []
            for ctrl, candidate in zip(controls, candidates):
                anims = {v for t in ctrl.get('triggers', [])
                         for v in re.findall(r'\banim\s*=\s*(\d+)', t, re.I)}
                if candidate.get('damage', 0) > 0 and (not anims or base_anim in anims):
                    selected.append(candidate)
            candidates = selected
        row = copy.deepcopy(candidates[0] if candidates else moves.get(source, far))
        enabled = source is not None and source in moves and row.get('damage', 0) > 0
        anim = close_anims.get(sid)
        hits = sorted({r['active'] for r in candidates
                       if r.get('damage', 0) > 0 and r.get('active', 0) > 0})
        # Positive HitDefs on distinct elements represent contacts. Zero-damage
        # var(12) alternatives and duplicate imported controllers are discarded.
        count = max(1, min(3, len(hits))) if enabled else 1
        if not enabled:
            row = copy.deepcopy(far)
        # Arcade hit count and damage (MAME), where they were measured.
        arcade = arcade_combat.close_hits(name, sid) if enabled else None
        if arcade:
            count = max(1, min(2, len(arcade)))
        base = moves.get(cfg['moves'].get(sid), far).get('damage', 0)
        factor = far['damage'] / base if base and enabled else 1
        for key in ('damage', 'gdamage'):
            row[key] = max(1, round(row.get(key, 0) * factor)) if row.get(key) else 0
        if arcade:
            row['damage'] = max(1, round(sum(arcade) / count))
        if count > 1:
            # Reused far art holds its active pose briefly for the extra hit.
            # The runtime suppresses intermediate pushback; the final contact
            # uses the source velocities, capped to the SNES playfield.
            row.update(fall=0, trip=0)
            row['hittime'] = max(12, row['hittime'])
        tmp = [{} for _ in range(9)]
        tmp[sid] = row
        limit_pushback(tmp)
        row = tmp[sid]
        flags = (row.get('fall', 0) | row.get('low', 0) << 1 |
                 row.get('guard', 0) << 4 | row.get('animtype', 0) << 8 |
                 row.get('trip', 0) << 11 | 0x6000)
        on = enabled or anim is not None
        words = [40 if on else 0, count - 1, row['damage'],
                 row['hittime'] | (row.get('guardtime', 0) or 0) << 8,
                 row['slidetime'], row.get('gdamage', 0),
                 row['gvx'], row['gvy'], row['avx'], row['avy'],
                 row['grvx'], row['agvx'], row['agvy'], flags,
                 row.get('p1gpause', 0) or row.get('p1pause', 0), anim or 0]
        result.append({'sid': sid, 'source': source, 'enabled': on,
                       'contacts': count, 'words': words})
    ROWS[name] = result


def emit(out, chars):
    # A character skipped by a broken table pass never reaches profiles(),
    # but its proximity rows rarely change.  Reload them from the cache of
    # the last good build instead of failing the whole emit.
    cache = Path(out, 'close_normals.json')
    if cache.is_file():
        try:
            cached = json.loads(cache.read_text())
        except (ValueError, OSError):
            cached = {}
        for name, rows in cached.items():
            ROWS.setdefault(name, rows)
    lines = ['; generated proximity HitDefs: 4 x 32 bytes per fighter\n',
             'CloseNormalDirectory:\n']
    for name in chars:
        if name == 'drdoom':
            # Dr. Doom's source has no separate close-normal set; its far
            # normals are used.  Skipping the 132-byte profile keeps the
            # table inside bank 64 so MrKarateCombat stays at $7908.
            continue
        if name not in ROWS:
            raise ValueError(f'missing close-normal data: {name}')
        label = 'OmegaRugal' if name == 'omegarugal' else name.capitalize()
        lines.append(f'    .dw Char{label}, CN_{name}\n')
    lines.append('    .dw 0,0\nCloseNormalData:\n')
    for name in chars:
        if name == 'drdoom':
            continue
        lines.append(f'CN_{name}:\n')
        for row in ROWS[name]:
            lines.append('    .dw ' + ','.join(
                v if isinstance(v, str) else f'${v & 0xffff:04X}'
                for v in row['words']) + '\n')
    Path(out, 'close_normals.inc').write_text(''.join(lines))
    Path(out, 'close_normals.json').write_text(json.dumps(ROWS, indent=2) + '\n')
