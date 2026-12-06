#!/usr/bin/env python3
"""Batch capture KOF98 arcade DMs/SDMs. Runs MAME per move, collects results."""
import json, os, re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUTDIR = ROOT/'work/neogeo/captures'
OUTDIR.mkdir(parents=True, exist_ok=True)
MAME_ENV = dict(os.environ, SDL_VIDEODRIVER='dummy')

# Real KOF98 select grid: 9 columns x 4 rows (verified visually against select screen)
# Cursor starts on Benimaru (col 1, row 0)
GRID = {
 # row 0 (top)
 'KYO':(0,0),'BENIMARU':(1,0),'DAIMON':(2,0),'TERRY':(3,0),'ANDY':(4,0),'JOE':(5,0),
 'RYO':(6,0),'ROBERT':(7,0),'YURI':(8,0),
 # row 1
 'LEONA':(0,1),'RALF':(1,1),'CLARK':(2,1),'ATHENA':(3,1),'KENSOU':(4,1),'CHIN':(5,1),
 'CHIZURU':(6,1),'MAI':(7,1),'KING':(8,1),
 # row 2
 'KIM':(0,2),'CHANG':(1,2),'CHOI':(2,2),'YASHIRO':(3,2),'SHERMIE':(4,2),'CHRIS':(5,2),
 'YAMAZAKI':(6,2),'MARY':(7,2),'BILLY':(8,2),
 # row 3 (bottom)
 'IORI':(0,3),'MATURE':(1,3),'VICE':(2,3),'HEIDERN':(3,3),'TAKUMA':(4,3),'SAISYU':(5,3),
 'HEAVYD':(6,3),'LUCKY':(7,3),'BRIAN':(8,3),
}

# summary order, mapped to arcade catalog keys
# Only chars in row 0-1 for now (row 2 navigation needs more work)
ORDER = [
 ('kyo','KYO'),('saisyu','SAISYU'),('heidern','HEIDERN'),
 ('clark','CLARK'),('ralf','RALF'),('leona','LEONA'),
 ('benimaru','BENIMARU'),('daimon','DAIMON'),('terry','TERRY'),('andy','ANDY'),('joe','JOE'),
 ('ryo','RYO'),('robert','ROBERT'),('yuri','YURI'),('athena','ATHENA'),('kensou','KENSOU'),
 ('chin','CHIN'),('king','KING'),('mai','MAI'),('chizuru','CHIZURU'),('kim','KIM'),
 ('chang','CHANG'),('choi','CHOI'),
 # row 2 chars - navigation uncertain, skip for now:
 # ('iori','IORI'),('mature','MATURE'),('vice','VICE'),('takuma','TAKUMA'),
 # ('yashiro','YASHIRO'),('shermie','SHERMIE'),('chris','CHRIS'),
 # ('lucky','LUCKY'),('heavyd','HEAVY D!'),('brian','BRIAN'),
]

def parse_input(inp):
    """extract digit motion + button from catalog input like '236236+A/C' possibly with junk."""
    import re
    m = re.match(r'^([0-9]+)\+?([ABCD])?(?:/([ABCD]))?', inp)
    if not m: return None
    dirs = m.group(1)
    btn = m.group(2) or 'A'
    return dirs, btn

def capture(cid, cname, mi, mv, extra=None):
    """returns dict result"""
    pos = GRID.get(cname.split('!')[0] if '!' not in cname else 'HEAVYD')
    if cname == 'HEAVY D!': pos = GRID['HEAVYD']
    if cname == 'BILLY KANE': pos = GRID['BILLY']
    if pos is None: return {'error':'no grid pos'}
    parsed = parse_input(mv['input'])
    if not parsed: return {'error':'unparseable input'}
    dirs, btn = parsed
    cmd = f"{dirs}+{btn}"
    tag = f"{cid}_m{mi}"
    outbase = str(OUTDIR/tag)
    if Path(outbase+'.json').exists():
        try:
            r = json.load(open(outbase+'.json'))
            if r.get('damage',0) > 0 and Path(outbase+'.mp4').exists():
                return {**r, 'cached':True}
        except Exception: pass
    env = dict(MAME_ENV,
        KOF_COL=str(pos[0]), KOF_ROW=str(pos[1]), KOF_CMD=cmd,
        KOF_OUT=outbase, KOF_MODE='adv',
        KOF_HOLD='90' if 'hold' in (mv.get('condition') or '') else '5',
        KOF_CLOSE='1' if 'close' in (mv.get('condition') or '') else '0',
    )
    if extra: env.update(extra)
    t0=time.time()
    p = subprocess.run(['mame','kof98','-rompath',str(ROOT),'-bios','us','-plugin','dummy',
        '-autoboot_script',str(ROOT/'tools/neogeo/cap3.lua'),
        '-video','none','-sound','none','-nothrottle',
        '-nvram_directory','/tmp/opencode/kof98arc/nvram','-cfg_directory','/tmp/opencode/kof98arc/cfg'],
        capture_output=True, text=True, timeout=240, cwd=str(ROOT), env=env)
    dmg=0; baseline=None; minh=None
    for line in p.stdout.splitlines():
        if line.startswith('RESULT'):
            mm = dict(re.findall(r'(\w+)=(\S+)', line))
            dmg = int(mm.get('damage',0)); baseline=mm.get('baseline'); minh=mm.get('minh')
    ok = dmg>0 and Path(outbase+'.avi').exists()
    result={'char':cname,'move':mv['name'],'input':mv['input'],'cmd':cmd,'damage':dmg,'ok':ok,'secs':round(time.time()-t0,1)}
    if ok:
        # convert avi+ wav to mp4 compact, delete originals
        mp4=outbase+'.mp4'
        has_wav = Path(outbase+'.wav').exists()
        if has_wav:
            cmdc=['ffmpeg','-y','-loglevel','error','-i',outbase+'.avi','-i',outbase+'.wav',
                  '-c:v','libx264','-crf','20','-pix_fmt','yuv420p','-c:a','aac','-b:a','128k','-shortest',mp4]
        else:
            cmdc=['ffmpeg','-y','-loglevel','error','-i',outbase+'.avi',
                  '-c:v','libx264','-crf','20','-pix_fmt','yuv420p',mp4]
        subprocess.run(cmdc,capture_output=True)
        if Path(mp4).exists():
            os.remove(outbase+'.avi')
            if has_wav: os.remove(outbase+'.wav')
        json.dump(result, open(outbase+'.json','w'))
    else:
        json.dump(result, open(outbase+'.json','w'))
        for ext in ('.avi','.wav'):
            if Path(outbase+ext).exists(): os.remove(outbase+ext)
    return result

def main():
    moves_cat = json.load(open(ROOT/'tools/kof98_arcade_moves.json'))['characters']
    only = sys.argv[1:] if len(sys.argv)>1 else None
    report=[]
    for cid, cname in ORDER:
        if only and cid not in only: continue
        if cname not in moves_cat:
            print(f'## {cid} ({cname}) no catalog entry'); continue
        cdata = moves_cat[cname]
        for mi, mv in enumerate(cdata['moves']):
            # skip chained/after moves for now: they need follow-up input sequencing
            cond = mv.get('condition') or ''
            if 'after' in cond:
                print(f'-- skip chained {cid} {mv["name"]}')
                continue
            r = capture(cid, cname, mi, mv)
            print(('OK ' if r.get('ok') else 'FAIL ')+f"{cid}/{mv['name'][:40]} dmg={r.get('damage')} ({r.get('secs')}s)", flush=True)
            report.append(r)
    json.dump(report, open(ROOT/'work/neogeo/batch_report.json','w'), indent=1)
    print('done, report at work/neogeo/batch_report.json')

if __name__=='__main__':
    main()
