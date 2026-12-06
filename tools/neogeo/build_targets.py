#!/usr/bin/env python3
"""Flatten work/neogeo/capture_plan.json into work/neogeo/capture_targets.json.

Each target:
  id, fighter, fname, sid, title, variant_idx, variant_suffix, input, mode, cond,
  is_sdm, confidence, arcade_name, port_command, port_damage, damagecap, damagekey

Damage validation key: (fighter_id, arcade_name) — repeated across button variants
so that strong/weak variants of the same move share the best-damage entry.
"""
import json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PLAN = json.loads((ROOT/'work/neogeo/capture_plan.json').read_text(encoding='utf-8'))

# nav specifications relative to Benimaru start (col1,row0)
# steps like ['D','D','R','R','L'] executed with 45f spacing, hold 8.
NAV = {}
for col in range(9):
    NAV[('row0', col)] = (['R']*(col-1)) if col >= 1 else []
# rows 1-3: D then horizontal (wraps within row of 9)
for row in (1, 2, 3):
    for col in range(9):
        NAV[(f'row{row}', col)] = ['D']*row + (['R']*(col-1) if col >= 1 else [])
# bottom row slots
NAV[('rugal', 0)] = ['D']*4 + ['R']
NAV[('shingo', 0)] = ['D']*4 + ['L', 'L']

# grid position table: fighter_id -> (gridkey, col)
GRIDPOS = {
 'kyo':('row0',0),'benimaru':('row0',1),'daimon':('row0',2),'terry':('row0',3),
 'andy':('row0',4),'joe':('row0',5),'ryo':('row0',6),'robert':('row0',7),'yuri':('row0',8),
 'leona':('row1',0),'ralf':('row1',1),'clark':('row1',2),'athena':('row1',3),
 'kensou':('row1',4),'chin':('row1',5),'chizuru':('row1',6),'mai':('row1',7),'king':('row1',8),
 'kim':('row2',0),'chang':('row2',1),'choi':('row2',2),'yashiro':('row2',3),
 'shermie':('row2',4),'chris':('row2',5),
 'iori':('row3',0),'mature':('row3',1),'vice':('row3',2),'heidern':('row3',3),
 'takuma':('row3',4),'saisyu':('row3',5),'heavyd':('row3',6),'lucky':('row3',7),'brian':('row3',8),
 'rugal':('rugal',0),'omegarugal':('rugal',0),'shingo':('shingo',0),
}

def norm_input(inp):
    """strip condition words, keep digits+button. '214+A/C during...' -> None (follow-up)."""
    if not inp: return None
    s = inp.strip()
    if 'during' in s or 'after' in s: return None
    s = re.sub(r'^(air)\s+', '', s)
    m = re.match(r'^([0-9]+)\s*\+\s*([ABCD](?:/[ABCD])?|P|K)\s*(.*)$', s)
    if not m: return None
    digits, btn, rest = m.group(1), m.group(2), m.group(3)
    if btn == 'P': btn = 'A/C'
    if btn == 'K': btn = 'B/D'
    return digits, btn, rest.strip()

def expand(inp):
    """return list of concrete variant strings like '236236+A'."""
    n = norm_input(inp)
    if not n: return []
    digits, btn, rest = n
    out = []
    for b in btn.split('/'):
        out.append(f'{digits}+{b}')
    return out

def parse_cond(inp, cond):
    c = (cond or '').lower() + ' ' + (inp or '').lower()
    return {
        'close': 'close' in c,
        'air': 'air' in c.split('+')[0] or c.startswith('air') or ' air ' in c or bool(re.match(r'^air', (inp or '').strip())),
        'hold': 'hold' in c,
        'mash': 'mash' in c,
    }

targets = []
skipped = []
idx = 0
for f in PLAN['fighters']:
    fid = f['id']
    if fid not in GRIDPOS:
        skipped.append({'fighter': fid, 'reason': 'no grid position'})
        continue
    gk, col = GRIDPOS[fid]
    nav = NAV[(gk, col)]
    order = 0
    for m in f['moves']:
        inp = m.get('arcade_input')
        if not inp:
            skipped.append({'fighter': fid, 'sid': m.get('port_sid'), 'title': m.get('port_title'),
                            'reason': 'arcade_input null (port-only/unconfirmed)'})
            continue
        # expand button slashes (e.g. 236236+A/C -> two variants)
        variants = expand(inp)
        if not variants:
            skipped.append({'fighter': fid, 'sid': m.get('port_sid'), 'title': m.get('port_title'),
                            'reason': f'unparseable/follow-up input: {inp}'})
            continue
        cond = parse_cond(inp, m.get('condition'))
        mode = 'SDM' if m.get('is_sdm') else 'DM'
        multi = len(variants) > 1
        for vi, v in enumerate(variants):
            suffix = ('_' + v.split('+')[1].lower()) if multi else ''
            tid = f"{fid}_sid{m['port_sid']}{suffix}"
            aname = m.get('arcade_name') or m.get('port_title') or 'unknown'
            targets.append({
                'id': tid, 'fighter': fid, 'fname': f.get('name') or fid,
                'sid': m['port_sid'], 'title': m.get('port_title'),
                'arcade_name': aname, 'variant_idx': vi, 'input': v, 'raw_input': inp,
                'mode': mode, 'cond': cond, 'confidence': m.get('confidence'),
                'port_command': m.get('port_command'), 'port_damage': m.get('port_damage'),
                'nav': nav, 'order_in_fighter': order,
                'damagekey': f"{fid}|{aname}|{m['port_sid'] if not multi else m['port_sid']}",
                'key': f"{fid}|{m['port_sid']}|{v}",
            })
            order += 1
            idx += 1

# arcade-only bonus rows (port_sid null) from the v2 catalog
cat = json.loads((ROOT/'tools/kof98_arcade_moves_v2.json').read_text(encoding='utf-8'))
bonus = []
for f in PLAN['fighters']:
    fid = f['id']
    cdat = cat['characters'].get(fid)
    if not cdat: continue
    gk, col = GRIDPOS.get(fid, (None, None))
    if not gk: continue
    nav = NAV[(gk, col)]
    for m in cdat['moves']:
        if m.get('port_sid') is not None: continue
        inp = m.get('arcade_input')
        if not inp: continue
        variants = expand(inp)
        if not variants: continue
        cond = parse_cond(inp, m.get('condition'))
        mode = 'SDM' if m.get('is_sdm') else 'DM'
        aname = m.get('arcade_name') or 'bonus'
        multi = len(variants) > 1
        # dedupe: if same input already a target for this fighter, skip
        existing = {t['input'] for t in targets if t['fighter'] == fid}
        for vi, v in enumerate(variants):
            if v in existing: continue
            suffix = ('_' + v.split('+')[1].lower()) if multi else ''
            tid = f"{fid}_bonus{suffix}_{abs(hash(aname))%9999}"
            bonus.append({
                'id': tid, 'fighter': fid, 'fname': f.get('name') or fid,
                'sid': None, 'title': aname + ' (arcade-only)',
                'arcade_name': aname, 'variant_idx': vi, 'input': v, 'raw_input': inp,
                'mode': mode, 'cond': cond, 'confidence': m.get('confidence'),
                'port_command': None, 'port_damage': None,
                'nav': nav, 'order_in_fighter': 900 + len(bonus),
                'damagekey': f"{fid}|{aname}|bonus",
                'key': f"{fid}|bonus|{aname}|{v}",
                'bonus': True,
            })

out = {'targets': targets, 'bonus': bonus, 'skipped': skipped}
(ROOT/'work/neogeo/capture_targets.json').write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding='utf-8')
print('targets:', len(targets), 'bonus:', len(bonus), 'skipped:', len(skipped))
per = {}
for t in targets: per[t['fighter']] = per.get(t['fighter'], 0) + 1
print(per)
conds = {}
for t in targets:
    for k, v in t['cond'].items():
        if v: conds[k] = conds.get(k, 0) + 1
print('conds:', conds)
sdm = sum(1 for t in targets if t['mode'] == 'SDM')
print('sdm:', sdm, 'dm:', len(targets) - sdm)
