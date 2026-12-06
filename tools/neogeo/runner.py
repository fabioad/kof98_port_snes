#!/usr/bin/env python3
"""runner.py — batch capture KOF98 arcade supers per capture_targets.json.

Usage: python3 tools/neogeo/runner.py [--only fid,fid] [--max N] [--par N] [--retry]
Writes per-target json/mp4 into work/neogeo/captures/, updates captures/index.json,
work/neogeo/failed.json, work/neogeo/skipped.json.
"""
import json, os, re, subprocess, sys, time, argparse, threading
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[2]
CAP = ROOT/'work/neogeo/captures'
CAP.mkdir(parents=True, exist_ok=True)
INDEX = CAP/'index.json'
FAILED = ROOT/'work/neogeo/failed.json'
SKIPPED = ROOT/'work/neogeo/skipped.json'
LOCK = threading.Lock()

MAME = ['mame','kof98','-rompath',str(ROOT),'-bios','us','-plugin','dummy',
        '-autoboot_script',str(ROOT/'tools/neogeo/cap4.lua'),
        '-video','none','-nothrottle','-cfg_directory','/tmp/opencode/kof98arc/cfg']

def load_json(p, default):
    try: return json.load(open(p))
    except Exception: return default

def save_json(p, obj):
    tmp = str(p)+'.tmp'
    json.dump(obj, open(tmp,'w'), ensure_ascii=False, indent=1)
    os.replace(tmp, p)

def disk_free_gb():
    st = os.statvfs(str(ROOT))
    return st.f_bavail * st.f_frsize / 1e9

def capture_once(t, att):
    """run one capture attempt into <id>_a<att>. returns dict result."""
    tag = f"{t['id']}_a{att}"
    outbase = str(CAP/tag)
    navstr = ','.join(t['nav'])
    # per-attempt tuning variations
    xwait = ['0', '40', '80', '0'][att % 4]
    step = ['3', '3', '4', '2'][att % 4]
    close = t['cond'].get('close') or att == 3
    hold = '120' if t['cond'].get('hold') else '5'
    if att == 2 and hold == '5':
        hold = '60'  # try holding the final button longer on attempt 3
    env = dict(os.environ,
        SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy',
        KOF_NAV=navstr, KOF_CMD=t['input'],
        KOF_SDM='1' if t['mode']=='SDM' else '0',
        KOF_OUT=outbase,
        KOF_CLOSE='1' if close else '0',
        KOF_HOLD=hold,
        KOF_MASH='1' if t['cond'].get('mash') else '0',
        KOF_AIR='1' if t['cond'].get('air') else '0',
        KOF_XWAIT=xwait, KOF_STEP=step,
    )
    nv = f'/tmp/opencode/kof98arc/nv_{tag}'
    cmd = MAME + ['-nvram_directory', nv]
    t0 = time.time()
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=180, cwd=str(ROOT), env=env)
    except subprocess.TimeoutExpired:
        return {'error':'subprocess timeout', 'damage':0, 'ok':False, 'tag':tag}
    dmg = 0
    lines = set(p.stdout.splitlines())
    for line in lines:
        if line.startswith('RESULT'):
            mm = dict(re.findall(r'(\w+)=(\S+)', line))
            dmg = int(mm.get('damage', 0))
    avi = Path(outbase+'.avi')
    wav = Path(outbase+'.wav')
    mp4 = outbase+'.mp4'
    ok = dmg > 0 and avi.exists()
    res = {'damage': dmg, 'ok': ok, 'secs': round(time.time()-t0,1), 'tag': tag, 'mp4': mp4 if ok else None}
    if ok:
        if wav.exists():
            cc = ['ffmpeg','-y','-loglevel','error','-i',outbase+'.avi','-i',outbase+'.wav',
                  '-c:v','libx264','-crf','20','-pix_fmt','yuv420p','-c:a','aac','-b:a','96k','-shortest',mp4]
        else:
            cc = ['ffmpeg','-y','-loglevel','error','-i',outbase+'.avi',
                  '-c:v','libx264','-crf','20','-pix_fmt','yuv420p',mp4]
        subprocess.run(cc, capture_output=True)
        avi.unlink(missing_ok=True)
        wav.unlink(missing_ok=True)
        if not Path(mp4).exists():
            res['ok'] = False; res['error'] = 'ffmpeg failed'
    else:
        avi.unlink(missing_ok=True)
        wav.unlink(missing_ok=True)
    return res

def process_target(t, max_attempts=4):
    """capture target t with retries keeping the best-damage attempt; canonicalize."""
    canon_mp4 = CAP/(t['id']+'.mp4')
    canon_json = CAP/(t['id']+'.json')
    if canon_json.exists() and canon_mp4.exists():
        try:
            r = json.load(open(canon_json))
            if r.get('damage', 0) > 0:
                return {**r, 'cached': True}
        except Exception: pass
    if disk_free_gb() < 8:
        return {'error':'disk low', 'ok':False, 'damage':0, 'id':t['id']}
    best = None
    attempts_run = 0
    for att in range(max_attempts):
        r = capture_once(t, att)
        attempts_run += 1
        if best is None or r['damage'] > best.get('damage', 0):
            best = r
        # early stop if clearly good
        if r['damage'] >= 4:
            break
    # clean up non-best attempt mp4s, canonicalize best
    best_mp4 = Path(best['mp4']) if best and best.get('mp4') else None
    for att in range(max_attempts):
        mp = CAP/(f"{t['id']}_a{att}.mp4")
        if best_mp4 and mp == best_mp4:
            continue
        mp.unlink(missing_ok=True)
    rec = {
        'id': t['id'], 'fighter': t['fighter'], 'sid': t['sid'],
        'title': t['title'], 'arcade_name': t['arcade_name'], 'input': t['input'],
        'mode': t['mode'], 'damage': best.get('damage', 0), 'ok': best.get('ok', False),
        'attempts': attempts_run, 'secs': best.get('secs'),
    }
    if rec['ok'] and best_mp4 and best_mp4.exists():
        if str(canon_mp4) != str(best_mp4):
            os.replace(best_mp4, canon_mp4)
        json.dump(rec, open(canon_json, 'w'))
    return rec

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', default='')
    ap.add_argument('--max', type=int, default=0)
    ap.add_argument('--par', type=int, default=1)
    ap.add_argument('--retry-failed', action='store_true')
    ap.add_argument('--include-bonus', action='store_true')
    ap.add_argument('--start-at', default='')
    args = ap.parse_args()

    data = json.load(open(ROOT/'work/neogeo/capture_targets.json'))
    targets = data['targets'] + (data['bonus'] if args.include_bonus else [])
    # write skipped once
    save_json(SKIPPED, data['skipped'])

    only = {s for s in args.only.split(',') if s}
    if only:
        targets = [t for t in targets if t['fighter'] in only]
    if args.start_at:
        ids = [t['id'] for t in targets]
        if args.start_at in ids:
            targets = targets[ids.index(args.start_at):]
    if args.max:
        targets = targets[:args.max]

    index = load_json(INDEX, {})
    failed = load_json(FAILED, {})
    done = 0
    total = len(targets)
    print(f'{total} targets', flush=True)
    tstart = time.time()
    for t in targets:
        rec = process_target(t)
        rec['input'] = t['input']; rec['mode'] = t['mode']
        rec['port_command'] = t.get('port_command'); rec['title'] = t['title']
        rec['arcade_name'] = t['arcade_name']; rec['sid'] = t['sid']; rec['fighter'] = t['fighter']
        rec['bonus'] = bool(t.get('bonus'))
        with LOCK:
            if rec['ok']:
                index[t['id']] = rec
                failed.pop(t['id'], None)
            else:
                failed[t['id']] = rec
            save_json(INDEX, index)
            save_json(FAILED, failed)
        done += 1
        el = time.time()-tstart
        eta = el/done*(total-done)/60 if done else 0
        st = 'OK ' if rec['ok'] else 'FAIL'
        print(f"[{done}/{total}] {st} {t['id']} dmg={rec['damage']} ({rec.get('secs')}s) eta={eta:.0f}min", flush=True)
    print('done. ok:', len(index), 'failed:', len(failed))

if __name__ == '__main__':
    main()
