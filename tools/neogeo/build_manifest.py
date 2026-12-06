#!/usr/bin/env python3
"""Build montage manifest from successful captures, in summary.json fighter order."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CAP = ROOT/'work/neogeo/captures'
SUMMARY = ROOT/'work/videos/kof98_all_supers_max.summary.json'

# summary-order ids mapped to arcade catalog keys (only in-scope arcade characters)
ORDER = [
 ('kyo','KYO'),('iori','IORI'),('shingo','SHINGO'),('rugal','RUGAL'),('saisyu','SAISYU'),
 ('heidern','HEIDERN'),('takuma','TAKUMA'),('clark','CLARK'),('ralf','RALF'),('leona','LEONA'),
 ('mature','MATURE'),('vice','VICE'),('benimaru','BENIMARU'),('daimon','DAIMON'),
 ('terry','TERRY'),('andy','ANDY'),('joe','JOE'),('ryo','RYO'),('robert','ROBERT'),('yuri','YURI'),
 ('athena','ATHENA'),('kensou','KENSOU'),('chin','CHIN'),('king','KING'),('mai','MAI'),
 ('chizuru','CHIZURU'),('kim','KIM'),('chang','CHANG'),('choi','CHOI'),('yashiro','YASHIRO'),
 ('shermie','SHERMIE'),('chris','CHRIS'),('yamazaki','YAMAZAKI'),('mary','MARY'),('billy','BILLY KANE'),
 ('lucky','LUCKY'),('heavyd','HEAVY D!'),('brian','BRIAN'),
]

def main():
    cap_index = json.load(open(CAP/'index.json')).get('captures', {})
    targets_doc = json.load(open(ROOT/'work/neogeo/capture_targets.json'))
    all_targets = list(targets_doc.get('targets', [])) + list(targets_doc.get('bonus', []))

    # keep the best captured variant for each logical move (damagekey); variants are
    # weak/strong versions of the same move and should not both enter the video.
    best = {}
    for key, c in cap_index.items():
        if not c.get('mp4'):
            continue
        mp4 = CAP/c['mp4']
        if not mp4.exists():
            continue
        damage = int(c.get('damage') or 0)
        if damage <= 0:
            continue
        logical = c.get('damagekey') or f"{c.get('fighter')}|{c.get('name')}|{c.get('sid')}"
        cur = best.get(logical)
        if cur is None or damage > cur[0]:
            best[logical] = (damage, key, c)

    order_pos = {cid: i for i, (cid, _name) in enumerate(ORDER)}
    entries = []
    seen_targets = set()
    for logical, (damage, key, c) in best.items():
        fighter = c.get('fighter')
        sid = c.get('sid')
        vidx = c.get('variant_idx', 0)
        match = None
        for t in all_targets:
            if t.get('fighter') == fighter and t.get('sid') == sid and t.get('variant_idx', 0) == vidx:
                match = t
                break
        if match is None:
            for t in all_targets:
                if t.get('fighter') == fighter and t.get('sid') == sid:
                    match = t
                    break
        if match is not None:
            seen_targets.add(match.get('key') or match.get('id'))
        entries.append({
            'fighter': fighter,
            'sid': sid,
            'variant_idx': vidx,
            'damage': damage,
            'mp4': c['mp4'],
            'cmd': c.get('cmd') or (match or {}).get('input') or '',
            'mode': c.get('mode') or (match or {}).get('mode') or 'DM',
            'name': c.get('name') or (match or {}).get('arcade_name') or (match or {}).get('title') or '',
            'order': order_pos.get(fighter, 999),
            'target': match,
        })

    entries.sort(key=lambda e: (e['order'], e['fighter'], e['sid'] if e['sid'] is not None else 999, e['variant_idx']))
    fighters = []
    by_f = {}
    for e in entries:
        by_f.setdefault(e['fighter'], []).append(e)
    missing = []
    for cid, cname in ORDER:
        arr = by_f.get(cid, [])
        if not arr:
            missing.append((cid, 'no-validated-captures'))
            continue
        moves = []
        for e in arr:
            moves.append({
                'name': e['name'],
                'command': e['cmd'],
                'mode': e['mode'],
                'file': 'captures/' + e['mp4'],
                'damage': e['damage'],
                'p1cid': c.get('p1cid'),
            })
        fighters.append({'id': cid, 'name': cname.split('!')[0], 'moves': moves})

    mani = {'fighters': fighters}
    out = ROOT/'work/neogeo/manifest.json'
    json.dump(mani, open(out, 'w'), indent=1, ensure_ascii=False)
    total_moves = len({(t.get('fighter'), t.get('sid')) for t in targets_doc.get('targets', []) if t.get('port_sid') is not None}) if targets_doc.get('targets') and 'port_sid' in targets_doc['targets'][0] else len(best)
    print(f"manifest: {len(fighters)} fighters, {len(entries)} validated captures")
    print("missing/skipped:", missing)

if __name__=='__main__':
    main()
