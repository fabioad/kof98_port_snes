"""Compile missing special phases into bounded native timelines.

Keep command identities and source cels; flatten internal source state changes
so variants do not consume a different runtime slot for every intermediate pose.
Grab damage remains conditional on a real capture and uses held-victim slots.
"""
import re
import json
import os
from pathlib import Path

# root: (source phases, native damage). Helpers are handled by copying their
# HitDef onto the actor's animation, as elsewhere in the native port.
STRIKES = {
 'iori': {3200: ((3200,3210),32)},
 'shingo': {3050: ((3050,3051),48),3150: ((3150,),42)},
 # Rugal's Double Tomahawk (1100/1110) and Vanishing Rush (1600/1610) keep
 # the attack in a follow-up state; the port mapped only the wind-up, whose
 # clip has no Clsn1, so both specials were hitless.  Flatten the source
 # chains (their actions were restored from Rugal.air.orig).
 'rugal': {1100:((1100,1101,1102),20),1110:((1110,1111,1102),24),
           # Vanishing Rush: 1601/1611 are invisible hit elements (sprite -1)
           # that carry the source's `velset x = 15` dash and the real Clsn1.
           # The phases used to jump 1600 -> 1602, so the rush neither moved
           # nor used the authored box (a synthetic one landed on the
           # recovery pose).  KEEP_INVISIBLE below keeps the dash element and
           # the LUNGE entry gives it the source speed.
           1600:((1600,1601,1602),24),1610:((1610,1611,1602),28)},
 'omegarugal': {1025:((1025,1026),20),2800:((2800,2801,2803),42),
               # Dark Genocide (DP + kick): the source rush chains
               # 1000 -> 1001 -> 1002 -> 1003 (strong 1005 -> 1006 -> 1007 ->
               # 1008).  Only the wind-up state had a sid, so the follow-up
               # contacts were dropped and the move ended on its first pose.
               1000:((1000,1001,1002,1003),50),
               1005:((1005,1006,1007,1008),56),
               # Vanishing Rush weak: the contact lives in 1021 (the strong
               # 1025 was already flattened with that same state).  1030 is
               # the guard helper the source spawns on a blocked hit, not a
               # body phase: its clip (AIR 1027) is fully invisible, so it
               # used to add nothing while stealing the HitDef row from the
               # real rush state (hitflag M instead of the rush's MAF).
               1020:((1020,1021),18),
               3000:((3000,),40),6000:((6000,),48)},
 'saisyu': {1200:((1200,1201),18),1210:((1210,1211),22),3150:((3150,3160,3165),48)},
 'heidern': {3010:((3010,3011),38),3050:((3050,3051),48),
             1200:((1200,1201),22),1210:((1210,1211),26)},
 'leona': {1200:((1200,),18),1201:((1201,),22),1400:((1400,),18),1401:((1401,),22),
           3150:((3150,3151,3152),42)},
 'mature': {1100:((1100,1110,1120),22),1320:((1320,1310),24),1420:((1310,),22)},
 'vice': {3100:((3100,3110,3020),34),3200:((3200,3210,3220),44)},
 'daimon': {},
 'king': {1300:((1300,1310),22),1350:((1350,1360),26)},
 # Kim's air supers: only the dive is flattened; on contact it captures the
 # victim into the 3105/3125 flurry (complete_video_feedback).
 'kim': {3100:((3100,),4),3110:((3110,),8),3120:((3120,),4)},
 'chang': {1000:((1000,),18),1010:((1010,),22),1350:((1300,1310),24),3500:((3500,3510),48)},
 'choi': {3050:((3050,3051),40),3060:((3060,3061),44)},
 'yashiro': {2000:((2000,),20),2100:((2100,),24),3000:((3000,3001,3002),38),
             3010:((3010,3001,3002),44),3500:((3500,3501,3502),48)},
 'shermie': {7000:((7000,7010),20),7050:((7050,7060),24),8050:((8050,8060),48)},
 'chris': {1200:((1200,1210),22),1250:((1250,1260),26),1400:((1400,1410,1420),24),
           1450:((1450,1460,1470),30),2150:((2150,2155),34),2250:((2250,2260,2270),44),
           7100:((7100,7110),24),7150:((7150,7160),28),8150:((8150,8160),48),8155:((8155,8160),48)},
 'mrbig': {1300:((1300,1301),20),1310:((1310,1311,1312),28),
           3200:((3200,3201,3202),38),3210:((3210,3201,3202),44)},
 # Ryu Zanshou: the source leaves the ground in 1501/1511 (`velset -2.5,-8`
 # and -2.5,-10) and recovers in 1502/1512.  The port only compiled the
 # startup and, worse, the dash HitDef had been inferred as a travelling
 # shot, so the move was a planted projectile.  Flatten the leap, end it on
 # S_LAND (land flag in LUNGES) and drop the shot in PROJECTILE_EXCLUDE.
 'robert': {1500:((1500,1501),14),1510:((1510,1511),14)},
 'mrkarate': {1500:((1500,1501),14),1510:((1510,1511),14)},
}
# Flattened strikes that must end in a held-victim follow-up instead of a
# knockdown.  The HitDef keeps its normal (non-throw) path so it still hits
# airborne victims, but the TargetTab row sends the victim to S_VHELD (76) and
# redirects the attacker to the follow-up sid on contact.
# (name, root) -> (follow-up sid, contact damage)
STRIKE_GRABS = {
    ('heidern', 3010): (3020, 12),
    ('heidern', 3050): (3020, 20),
}
# Source chains whose active window sits on an invisible (sprite -1) element.
# MUGEN draws the previous sprite during that element, so the flattening keeps
# it (same sprite, its own duration and Clsn1) instead of dropping it.  Without
# that the authored box is lost and the helper-only fallback paints one wide
# rectangle on the recovery pose: Omega Rugal's Vanishing Rush hit from 80 px
# away without moving a single pixel.
KEEP_INVISIBLE = {('omegarugal', 1020), ('omegarugal', 1025),
                  ('rugal', 1600), ('rugal', 1610)}
# Moves whose source travels through VelSet/PosAdd in the first phase; the
# flattened timeline would otherwise stand still.  (name, root) ->
# (start frame, vx px/tick, vy quarter-px/tick, stop frame, advance rows
#  [, land]).
# Kamukakari hops forward at AnimElem 3 (5.5,-4.5 / 7,-6 with yaccel .65) and
# lands when the next phase starts; the port gravity is 0.44, so vy is set to
# keep the source flight time.  Tsumugari MAX (3150) dashes +8 px on each of
# the first 7 elements after the first.
#
# The optional `land` flag turns the flattened clip into a real jump: the last
# element is held (255) instead of ending the move mid-air, and the state exits
# through S_LAND (sid 17) when Physics brings it down.  Heidern's Neck Rolling
# and Final Bringer leap at the first element of their 1201 phase (the second
# source state); without the flag the body stayed glued to the floor and the
# whole recovery ran on the ground.
LUNGES = {
 ('saisyu',1200): (2, 6, -12, 4, ()),
 ('saisyu',1210): (2, 7, -17, 5, ()),
 ('saisyu',3150): (None, 0, 0, None, tuple((i,8) for i in range(1,8))),
 ('heidern',1200): (2, 2, -16, None, (), True),
 ('heidern',1210): (2, 3, -16, None, (), True),
 ('heidern',3010): (3, 2, -16, None, (), True),
 ('heidern',3050): (3, 3, -16, None, (), True),
 # Kim's Hou'oh Tenbu Kyaku dives at AnimElem 4 (VelSet 3.5,7.5 weak,
 # 6.5,6.5 strong/MAX) under physics=N: straight down-forward until it lands.
 ('kim',3100): (3, 4, 30, None, (), True),
 ('kim',3110): (3, 6, 26, None, (), True),
 ('kim',3120): (3, 6, 26, None, (), True),
 # Omega Rugal's Vanishing Rush (1021 weak / 1026 strong) is a dash: the
 # source holds `velset x = 32` (weak) / `30` (strong) while the invisible
 # hit element runs, then zeroes it at animelem 2.  Element 12/15 is that
 # kept element (KEEP_INVISIBLE), so the rush lasts exactly its authored
 # window.  BodySep stops the body at the opponent even at this speed, so the
 # dash closes the gap instead of sliding through.
 ('omegarugal',1020): (12, 32, 0, 13, ()),
 ('omegarugal',1025): (15, 30, 0, 16, ()),
 # Dark Genocide (DP+P, states 1000/1005): the source rises in 1002 and 1006/
 # 1007 - `velset x=.3/2, y=-4.2` (weak) and `x=.1..3, y=-5/-5.5` (strong) -
 # with `VelAdd y` standing in for gravity.  The flattened clip carried
 # neither, so the DP was a planted two-hit punch.  vy is retuned to the
 # port's 0.44 gravity so the source apex is kept (4.2^2/(2*0.3) ~ 29 px,
 # 5.5^2/(2*0.4) ~ 38 px); the human branch creeps 0.3/0.5 px/tick forward,
 # so vx=0 keeps it a clean anti-air.  The stop sits on the landing state
 # (element 12); Physics brings the body down and the recovery plays on the
 # floor.
 ('omegarugal',1000): (6, 0, -20, 12, ()),
 ('omegarugal',1005): (5, 0, -23, 12, ()),
 # Base Rugal's Vanishing Rush is the same move at half the dash speed: the
 # invisible 1601/1611 element holds `velset x = 15` for its 17/21-tick
 # duration (~255/315 px).  Element 3/6 is that kept element.
 ('rugal',1600): (3, 15, 0, 4, ()),
 ('rugal',1610): (6, 15, 0, 7, ()),
 # Mr. Big Spinning Lancer: 1301/1311 keep the source `velset 2,0` / `3,0`
 # to the end of the phase.  Before this the whole spin stayed put and the
 # stick hit from point-blank only.
 ('mrbig',1300): (6, 2, 0, 8, ()),
 ('mrbig',1310): (6, 3, 0, 9, ()),
 # Mr. Big airborne spinning (3200/3210): `velset x = 2` from element 4 of
 # 3200 up to element 10 of 3202, plus the source's three 8 px PosAdds on
 # elements 6..8 of 3202.  3202 starts at element 42 of the flattened clip.
 ('mrbig',3200): (3, 2, 0, 51, ((47, 8), (48, 8), (49, 8))),
 ('mrbig',3210): (3, 2, 0, 51, ((47, 8), (48, 8), (49, 8))),
 # Shermie's Shajitsu no odori hops forward at the first element of the
 # 7010/7060 air phase (`velset 3,-8` / `4,-8`); land so the clip does not
 # end mid-air.
 ('shermie',7000): (6, 3, -32, None, (), True),
 ('shermie',7050): (6, 4, -32, None, (), True),
 # SDM Shukumei: the 8060 phase dashes at `velset 8` for the whole clip (the
 # source only zeroes it in 8080, which is not part of the flattened phase).
 # 8060 starts at element 7 and the row that stops it sits on its last one.
 ('shermie',8050): (7, 8, 0, 10, ()),
 # Chris Glider stamp: 1210/1260 leave the ground with `velset 4,-8` /
 # `8,-10`; the whole move used to be a grounded stamp.  Land at the end.
 ('chris',1200): (2, 4, -32, None, (), True),
 ('chris',1250): (2, 8, -40, None, (), True),
 # Chris Twister drive (DM): 2155 carries `velset 1.9,-2` in the air until
 # its own `VelSet x=0 y=0` at AnimElem 13 (element 16 of the clip); keep
 # the hop and let it land.
 ('chris',2150): (4, 2, -8, 16, (), True),
 # Chris Shooting dancer thrust: 1410 slides at `velset 7` for Time 0..10,
 # then 1420 adds `velset 9` for Time 0..5.  One velocity segment plus the
 # 1420 PosAdd rows reproduces the ~130 px slide.
 ('chris',1400): (2, 7, 0, 6, ((7, 9), (8, 9), (9, 9), (10, 9), (11, 9))),
 ('chris',1450): (2, 7, 0, 10, ((11, 8), (12, 8), (13, 8), (14, 8))),
 # Chris SDM Ankoku orochi nagi: 8160 dashes at `velset 12` for Time 12..14,
 # i.e. element 9 of the flattened clip (its 3 ticks).
 ('chris',8150): (9, 12, 0, 10, ()),
 ('chris',8155): (9, 12, 0, 10, ()),
 # Chris SDM Chain slide touch: the slide lives in 2260's PosAdds, fired on
 # state times 1/3/5 (elements 3/5/7 once 2250's six ticks are counted).
 ('chris',2250): (None, 0, 0, None,
                  ((3, 7), (5, 6), (7, 5))),
 # Yashiro Niragu daichi: source PosAdds +8/+2/+8 forward on elements 2..4
 # and -12 at element 9 (net +6 px).  Extracted rows are lost by flattening.
 ('yashiro',2100): (None, 0, 0, None,
                    ((1, 8), (2, 2), (3, 8), (8, -12))),
 # Ryu Zanshou: 1501/1511 are the whole leap (`velset -2.5,-8` / -2.5,-10),
 # starting at element 3.  The source ends the air state on AnimTime and
 # snaps to the floor in 1502/1512, which is not imported: hold the last
 # element and land through S_LAND.  vx is facing-relative, so the negative
 # value is the backward hop of the flip kick.
 ('robert',1500): (3, -2, -32, None, (), True),
 ('robert',1510): (3, -2, -40, None, (), True),
 ('mrkarate',1500): (3, -2, -32, None, (), True),
 ('mrkarate',1510): (3, -2, -40, None, (), True),
}
# Root command -> (capture HitDef source, held source sequence, damage).
GRABS = {
 'rugal': {1400:(1400,(1402,),24),1410:(1410,(1402,),28),
           3000:(3000,(3002,),38),3010:(3010,(3002,),42),
           3200:(3200,(3202,3203),38),3210:(3210,(3202,3203),42),
           3250:(3250,(3251,3203),48),3150:(3150,(3152,3153,3154,3105),48)},
 'omegarugal': {1070:(1071,(1074,1075,1076),38),1085:(1086,(1074,1075,1076),42),
                1090:(1091,(1094,1095,1096),48),2400:(2401,(2402,2403),38),
                # Rugal Execution (RE): 2301 is the grab (p2stateno 2304),
                # 2302 binds the victim and drains life while the rush clip
                # plays and 2303 is the arms-crossed finish.
                2300:(2301,(2302,2303),38),
                2600:(2600,(2601,),24),2700:(2700,(2701,),30)},
 'heidern': {1300:(1300,(1310,1311,1312),24)},
 'daimon': {1200:(1200,(1210,),26),1300:(1300,(1310,),26),
            1500:(1505,(1520,),26),1510:(1505,(1520,),30),
            1700:(1700,(1710,),28),3000:(3000,(3010,),42)},
 # Shermie Carnival (2100 -> 2110) is a command grab; without the held
 # phase the port only struck once and knocked the victim down.
 'shermie': {1400:(1405,(1420,1425),26),1450:(1455,(1470,1475),30),
             2100:(2100,(2110,),30)},
}
# Held sequences the source walks through with the victim.  (name, root) ->
# (vx px/tick, ticks), emitted as time rows on the synthetic hold so the
# attacker carries the bound victim instead of standing still.  Omega Rugal's
# Gigantic Press keeps `velset x = 7` on 1074/1094/1096 after the 9.2 px/tick
# grab run; retuned like the approach step-in (0.65x) and bounded to the hold
# clip.  ThrowBind re-seats the victim from the attacker every tick, so the
# velocity moves both bodies.
HOLD_RUN = {
    ('omegarugal', 1070): (5, 20),
    ('omegarugal', 1085): (5, 20),
    ('omegarugal', 1090): (5, 20),
}
# Explicit actions for source header expressions/helper-only attack states.
ACTIONS = {('shingo',3150):3151,('chang',1350):1300,
           ('choi',3051):3051,('choi',3061):3051,
           ('shermie',1475):1425,('shermie',1420):1420,
           ('mature',1420):1310,('yashiro',3502):3502}
HIT_SOURCES = {('leona',1200):1210,('leona',1201):1211,
               ('leona',1400):1450,('leona',1401):1455,
               ('chang',1000):1005,('chang',1010):1005,
               ('omegarugal',3000):3002,('omegarugal',6000):6004}


# Helper-ball specials (Chang's Tekkyuu Day-Kaiten 1000/1010).  The source
# attack is the orbiting "Bola" helper (state 1005), which the native engine
# cannot run.  The body's own AIR has no Clsn1, so the flattened timeline used
# to get one box on the very last (standing) frame: the move whiffed almost
# always and no ball was drawn.  Instead the spin loop (sprites 1000,0-3) is
# re-cut into 3-tick elements, each carrying (a) a box around the ball's
# position for that phase of the orbit and (b) a fixed zone over the ball's
# forward arc, so the hit is active for the whole spin.  build_fight then
# schedules one short ball Explod per element at BALL_ORBIT[phase].
BALL_SPIN = {('chang',1000),('chang',1010)}
BALL_TICKS = 3
# Source-unit ball centre (x forward, y up negative) every 3 ticks.  The
# helper's BindToParent table has an ~18-tick period around (9,-119).
BALL_ORBIT = [(73,-95),(42,-79),(-21,-102),(-55,-141),(-26,-159),(35,-137)]
BALL_HALF = 36                      # source helper Clsn1 is +-32
BALL_FRONT = (0,-125,105,-47)       # forward arc, covers stand and crouch
BALL_ELEMS = {}                     # (name, root) -> [(element, phase)]


def ball_spin_frames(frames):
    """Re-cut the spin frames (1000,0-3) into BALL_TICKS-tick elements."""
    spin=[i for i,f in enumerate(frames) if f[0]==1000 and f[1] in (0,1,2,3)]
    if not spin:return frames,None,[]
    lo,hi=spin[0],spin[-1]
    block=frames[lo:hi+1]
    total=sum(f[4] for f in block)
    count=max(1,round(total/BALL_TICKS))
    bounds=[];acc=0
    for f in block:
        acc+=f[4];bounds.append(acc)
    cut=[];elems=[]
    for k in range(count):
        pos=k*total/count
        src=next(f for f,b in zip(block,bounds) if pos<b)
        phase=k%len(BALL_ORBIT)
        bx,by=BALL_ORBIT[phase]
        box=(bx-BALL_HALF,by-BALL_HALF,bx+BALL_HALF,by+BALL_HALF)
        g,n,x,y,_t,flip,_atk,hurt=src
        cut.append((g,n,x,y,BALL_TICKS,flip,[box,BALL_FRONT],hurt))
        elems.append((lo+k,phase))
    return frames[:lo]+cut+frames[hi+1:],lo,elems


def repair(name,cfg,anims,air,moves,headers,states,binds,acts,posadds):
    if name not in STRIKES and name not in GRABS:
        return []
    # 78..84 dispatch as defensive/block states in the native engine. Source
    # MAX attacks imported there must move to an actual attacking slot.
    for sid,root in list(cfg['moves'].items()):
        if not 78 <= sid <= 84 or root not in (set(STRIKES.get(name,{})) | set(GRABS.get(name,{}))):
            continue
        other=next((s for s,st in cfg['moves'].items() if st==root and not 78<=s<=84),None)
        if other is None:
            other=next((s for s in list(range(48,67))+[68]+list(range(114,106,-1)) if s not in cfg['moves']),None)
            if other is None:raise ValueError(f'{name}: no attack slot for {root}')
            cfg['moves'][other]=root;anims[other]=anims[sid]
            cfg.setdefault('anims',{})[other]=anims[sid]
        del cfg['moves'][sid]
    if name=='rugal':
        # MAX Screamer is flattened below; only its private old chain is
        # retired. The normal Screamer's 103..106 chain remains intact.
        for old in (107,108,109):
            cfg['moves'].pop(old,None)
        cfg['extra_trans']=[t for t in cfg.get('extra_trans',[]) if t[0] not in (107,108,109)]
    changed=[]; counter=0
    source_headers={st:dict(h) for st,h in headers.items()}
    source_states=dict(states)
    def finish(root):
        # Retain the source power metadata used to distinguish MAX/SDM in
        # the command list and MAX-mode descriptor; discard old branches.
        return [c for c in source_states.get(root,())
                if c.get('type','').lower()=='poweradd'] + [
            {'type':'ChangeState','value':'0','triggers':['AnimTime = 0'],
             'trigger_groups':['trigger1']}]

    def action(st, fallback):
        explicit=ACTIONS.get((name,st))
        expr=source_headers.get(st,{}).get('anim','')
        try: anum=explicit if explicit is not None else int(expr)
        except ValueError:
            # AIR numbers at the front of expressions refer to the body's
            # own action; never evaluate arbitrary source code.
            m=re.match(r'^\s*(\d+)',expr)
            anum=int(m[1]) if m else fallback
        return anum if anum in air and air[anum][0] else fallback

    def timeline(phases,resident,held=False,keep_invisible=False):
        frames=[]; windows=[]; sound=[]; offensive=None; origin=[]
        for number,st in enumerate(phases):
            anum=action(st,resident)
            source=list(air[anum][0])
            # Indefinite MUGEN holds require a source ChangeState. The
            # flattened sequence has an explicit exit, so bound those holds.
            for local,f in enumerate(source):
                g,n,x,y,t,flip,atk,hurt=f
                if g<0:
                    # Sprite -1: MUGEN keeps the last sprite on screen while
                    # the element runs.  Chains whose only Clsn1 sits on such
                    # an element lose the whole active window when the frame
                    # is dropped; see KEEP_INVISIBLE.  Frames without an
                    # attack box stay dropped (a helper's invisible clip must
                    # not turn into a static tail).
                    if not keep_invisible or not frames or not atk: continue
                    g,n,x,y=frames[-1][:4]
                    t=max(1,min(16,t if t>0 else 8))
                else:
                    t=max(1,min(8,t if t>0 else 4))
                frame=(g,n,x,y,t,flip,atk,hurt)
                if atk and offensive is None:offensive=len(frames)
                frames.append(frame)
                origin.append((number,st,anum,local))
                if held:
                    ws=[(dx,dy) for lo,hi,dx,dy in binds.get(st,()) if lo<=local<=hi]
                    windows.append(ws[-1] if ws else (windows[-1] if windows else (24,0)))
            if len(frames)>120:
                raise ValueError(f'{name} {phases}: special timeline exceeds native element budget')
        if not frames:raise ValueError(f'{name}: empty special {phases}')
        return frames,windows,offensive,origin

    def install(sid,root,phases,damage,held=False,hold_run=None):
        nonlocal counter
        resident=anims[sid]
        frames,windows,hit,origin=timeline(
            phases,resident,held,not held and (name,root) in KEEP_INVISIBLE)
        anum=65100+counter;counter+=1
        if anum in air:raise ValueError('special synthetic action collision')
        BALL_ELEMS.pop((name,root),None)
        if not held and (name,root) in BALL_SPIN:
            frames,first,elems=ball_spin_frames(frames)
            if first is not None:
                hit=first;BALL_ELEMS[(name,root)]=elems
        if not held and hit is None:
            # Helper-only attacks use the actor's own visible strike pose.
            hit=max(0,len(frames)-2)
            f=frames[hit];frames[hit]=(*f[:6],[(-12,-100,70,0)],f[7])
        lunge=LUNGES.get((name,root))
        land=False
        if lunge and not held:
            start,vx,vy,stop,advance,*ext=lunge
            land=bool(ext and ext[0])
            if land and frames:
                # Keep the airborne pose until Physics lands the fighter;
                # the old bounded last element would end the move mid-air and
                # the anim-end row would snap the body back to the floor.
                f=frames[-1]
                frames[-1]=(*f[:4],255,*f[5:])
        air[anum]=(frames,-1);anims[sid]=cfg.setdefault('anims',{})[sid]=anum
        cfg.get('slices',{}).pop(sid,None);cfg.get('frame_cap',{}).pop(sid,None)
        cfg.get('state_vel',{}).pop(sid,None)
        # Flattening owns the source phases now; stale transitions must not
        # jump back into an old/incomplete runtime sequence.
        cfg.setdefault('trans_drop',[]).append((sid,0))
        cfg['extra_trans']=[t for t in cfg.get('extra_trans',[]) if t[0]!=sid]
        cfg['extra_trans'].append((sid,17,1,0) if land else (sid,0,0,0))
        cfg.get('slice_hits',{}).pop(sid,None)
        states[root]=finish(root)
        headers[root]=dict(headers.get(root,{}),anim=str(anum),velset='0,0')
        posadds[root]=[]
        acts[root]=[(0,5,0,0),(0,15,0,0)]
        if lunge and not held:
            if start is not None:
                acts[root]+=[(start,5,vx&0xFF,0),(start,15,vy&0xFF,0)]
                if stop is not None:
                    acts[root]+=[(stop,5,0,0),(stop,15,0,0)]
            posadds[root]=list(advance)
        if held:
            # Source element of every runtime one: throw_frames.py clocks the
            # victim's poses with it.
            cfg.setdefault('_throw_elements',{})[root]=origin
            # Single impact replaces source life expressions on a 1000/1500
            # life bar. It can only execute with a successfully held victim.
            impact=max(0,len(frames)-2)
            acts[root]+=[(impact,3,-damage,0)]
            if hold_run:
                # The source keeps walking with the victim (Gigantic Press
                # 1074/1094/1096: `velset x = 7`).  ThrowBind re-seats the
                # victim from the attacker every tick, so a velocity here
                # carries both bodies instead of leaving them planted.
                vx,ticks=hold_run
                acts[root]+=[(0x80|0,5,int(vx)&0xFF,0),
                             (0x80|max(1,min(0x7F,int(ticks))),5,0,0)]
            binds[root]=[(i,i,dx,dy) for i,(dx,dy) in enumerate(windows)]
            row={'active':0,'damage':0,'gdamage':0,'p2state':255,'throw':0}
        else:
            source=HIT_SOURCES.get((name,root))
            candidates=[source] if source else list(reversed(phases))
            row=next((dict(moves[st]) for st in candidates if st in moves),{})
            row.update(active=hit+1,damage=damage,gdamage=2,fall=1,
                       p1mugen=-1,p2state=255,throw=0,gvx=512,gvy=-1024)
            grab=STRIKE_GRABS.get((name,root))
            if grab is not None:
                follow,damage=grab
                # Normal strike path (still hits airborne victims), but the
                # TargetTab row hands the victim to S_VHELD and sends the
                # attacker to the source grab/drain follow-up.
                row.update(damage=damage,gdamage=0,fall=0,
                           p2state=76,p1mugen=follow,target_flags=1)
        cfg.setdefault('hitdef_override',{})[sid]=row
        cfg.setdefault('slice_damage',{})[sid]=0 if held else damage
        # Do not retain source flurry resets or full-width super projectiles
        # after replacing the timeline; otherwise the first hit duplicates.
        cfg.get('movehit_reset',{}).pop(root,None)
        changed.append((sid,root,phases))

    for root,(phases,damage) in STRIKES.get(name,{}).items():
        for sid,st in list(cfg['moves'].items()):
            if st==root:
                install(sid,root,phases,damage)
    shared={}
    shared_damage={}
    for root,(capture,phases,damage) in GRABS.get(name,{}).items():
        roots=[sid for sid,st in cfg['moves'].items() if st==root and sid not in shared.values()]
        if not roots:continue
        # Allocate from the high end, leaving 103..106 available to reversal
        # wiring. No existing special/counter/throw slot may be replaced.
        key=phases
        if key not in shared:
            slot=next((s for s in list(range(114,102,-1))+[68,66,65,64,63,62,61,60] if s not in cfg['moves']),None)
            if slot is None:raise ValueError(f'{name}: no free held-special slot for {root}')
            synth=22000+counter
            cfg['moves'][slot]=synth;anims[slot]=anims[roots[0]]
            install(slot,synth,phases,damage,True,
                    HOLD_RUN.get((name,root)))
            shared[key]=slot;shared_damage[key]=damage
        slot=shared[key];synth=cfg['moves'][slot]
        for sid in roots:
            # Retain the source capture animation and configure its actual
            # HitDef rather than inflicting damage on a whiff.
            if capture!=root:
                a=action(capture,anims[sid]);anims[sid]=cfg['anims'][sid]=a
            row=dict(moves.get(capture,{}))
            extra=max(0,damage-shared_damage[key])
            capture_damage=extra+1 if extra else 0
            row.update(active=1,damage=capture_damage,gdamage=0,throw=1,p2state=76,p1mugen=synth)
            cfg.setdefault('hitdef_override',{})[sid]=row
            cfg.setdefault('slice_damage',{})[sid]=capture_damage
            a=anims[sid];fs,loop=air[a];fs=list(fs)
            if fs:
                f=fs[0];fs[0]=(*f[:6],[(-8,-105,45,0)],f[7]);air[a]=(fs,loop)
            states[root]=finish(root)
            cfg['extra_trans']=[t for t in cfg.get('extra_trans',[]) if t[0]!=sid]
    # The source also exposed hold phases as standalone commands. Route
    # them through the capture root, preserving the damage precondition.
    if name=='daimon':cfg.setdefault('cmd_remap',{}).update({3010:3000,3160:3100})
    output=os.environ.get('KOF_OUT_DIR')
    if output:
        Path(output,f'{name}_remaining_specials.json').write_text(json.dumps({
            'moves':cfg['moves'],'repairs':changed},indent=2)+'\n')
    return changed


def kim_air_velocity(action, start, window=10):
    """Time rows (t, op, arg, 0) that replay Kim's 3105/3125 motion under
    physics=N: VelSet y=-3 then VelMul y .94 per tick while rising (one
    averaged op15 per `window` ticks, quarter px), then the source's hop
    (3105 elem 36: 2,-1; 3125 elem 56: 4,-4) and, from where the source adds
    .5 gravity (3105 elem 36, 3125 elem 67), the port gravity (op26 0), with
    3125's VelMul x .9 (op16 Q8 230)."""
    if action == 3105:
        rise_end, hop, hop_v, fall, xmul = start[30], start[35], (2, -4), start[35], None
        scale = 1.0
    else:
        # The arcade camera follows 3125 up (~50 px rise + a 4 px/tick hop
        # for ~23 ticks); this one does not, and at full height Kim left the
        # top of the screen at the ceiling (150 px).  60% of the rise and a
        # 1 px/tick hop keep the peak near 85 px; the forward hop stays.
        rise_end, hop, hop_v, fall, xmul = start[55], start[55], (4, -4), start[66], 230
        scale = 0.6
    rows = []
    t = 0
    while t < rise_end:
        n = min(window, rise_end - t)
        avg = scale * sum(-3.0 * 0.94 ** (k + 1) for k in range(t, t + n)) / n
        rows.append((t, 15, round(avg * 4), 0))
        t += n
    if rise_end != hop:
        rows.append((rise_end, 15, 0, 0))        # 3105 elem 31: hover
    rows += [(hop, 5, hop_v[0], 0), (hop, 15, hop_v[1], 0)]
    rows.append((fall, 26, 0, 0))
    if xmul:
        rows.append((fall, 16, xmul, 0))
    return rows


def complete_video_feedback(name, cfg, anims, air, moves, headers, states,
                            binds, acts, posadds):
    """Restore the source phases omitted by the original command import.

    These repairs run after calibration and generic flattening. Capturing a
    victim is the precondition for cinematic life changes; a whiff never plays
    the continuation or deals its damage. No source helper/variable is needed.
    """
    if os.environ.get("KOF_NO_FB") or name not in ("kim", "chunli", "heidern"):
        return []
    changes = []

    def clip(slot, state, action, frames):
        if not frames:
            raise ValueError(f'{name}: empty feedback continuation {state}')
        if len(frames) > 120:
            raise ValueError(f'{name}: feedback continuation exceeds element budget')
        air[action] = (frames, -1)
        cfg['moves'][slot] = state
        cfg.setdefault('anims', {})[slot] = anims[slot] = action
        for key in ('slices', 'frame_cap', 'slice_hits', 'state_vel'):
            cfg.get(key, {}).pop(slot, None)
        cfg.setdefault('loop_off', []).append(slot)
        headers[state] = dict(type='S', movetype='A', physics='N',
                              velset='0,0', anim=str(action), poweradd='0')
        states[state] = [{'type': 'ChangeState', 'value': '0',
                          'triggers': ['AnimTime = 0'],
                          'trigger_groups': ['trigger1']}]
        posadds[state] = []
        cfg.setdefault('trans_drop', []).extend((slot, k) for k in (0, 1, 3))
        cfg['extra_trans'] = [r for r in cfg.get('extra_trans', [])
                              if r[0] != slot]
        cfg['extra_trans'].append((slot, 0, 0, 0))
        return state

    def source_frames(action):
        frames = air.get(action, ([], -1))[0]
        return [(*f[:4], max(1, min(12, f[4] if f[4] > 0 else 4)), *f[5:])
                for f in frames]

    def capture(root_sid, follow, damage=1):
        row = dict(moves.get(cfg['moves'][root_sid], {}))
        row.update(cfg.get('hitdef_override', {}).get(root_sid, {}))
        row.update(damage=damage, gdamage=0, fall=0, trip=0,
                   gvx=0, gvy=0, avx=0, avy=0, p1mugen=follow,
                   p2state=76, target_flags=1, throw=0)
        cfg.setdefault('hitdef_override', {})[root_sid] = row
        cfg.setdefault('slice_damage', {})[root_sid] = damage

    if name == 'kim':
        # Houou Kyaku is 3000 -> 3010 -> 3012 -> 3013. MAX is
        # 3020 -> 3030 -> 3035. The old table only exposed the dash.
        # Native extended slots 114/115 retain the victim through all cels.
        for root_sid, slot, state, action, phases, per_hit, final in (
                (107, 114, 23001, 65201, (3010, 3012, 3013), 3, 8),
                (108, 115, 23002, 65202, (3030, 3035, 3013), 3, 12)):
            frames, contacts = [], []
            for phase in phases:
                fs = source_frames(phase)
                base = len(frames)
                contacts.extend(base + i for i, f in enumerate(fs) if f[6])
                # Contact damage is driven by the captured-target timeline,
                # never by the residual hitboxes on the actor's source cels.
                frames.extend((*f[:6], [], f[7]) for f in fs)
            clip(slot, state, action, frames)
            cfg.setdefault('hitdef_override', {})[slot] = {
                'active': 0, 'damage': 0, 'gdamage': 0, 'p2state': 255}
            cfg.setdefault('slice_damage', {})[slot] = 0
            binds[state] = [(0, len(frames) - 1, 42, 0)]
            acts[state] = [(0, 5, 0, 0), (0, 15, 0, 0), (0, 24, 0, 0)]
            for frame in contacts:
                amount = final if frame == contacts[-1] else per_hit
                acts[state] += [(frame, 19, -amount, 0), (frame, 7, 5, 0)]
            acts[state].append((min(len(frames) - 1, contacts[-1] + 1),
                                4, 77, 0))
            capture(root_sid, state)
            changes.append((root_sid, slot, phases))

        # Hou'oh Tenbu Kyaku (air): the dive (3100/3110/3120, flattened by
        # repair) captures the victim; the source then plays 3105 (weak and
        # strong) or 3125 (MAX) with the victim bound at 32,0, re-issuing
        # its HitDef at every listed AnimElem (11 and 21 contacts) and
        # rising under physics=N.  Each contact is a TargetLifeAdd (op19:
        # damage + combo + spark) with the hit sound.  Every row is a Time
        # row: the element-row scan only reaches a state's first 16 rows.
        for st in (3100, 3110, 3120):
            acts[st] = sorted(set(acts.get(st, [])) | {(0, 26, 1, 0)})
        for action, slot, state, clip_id, elems, per_hit, final, roots in (
                (3105, 116, 23003, 65203,
                 (2, 4, 8, 10, 14, 16, 20, 22, 26, 28, 35), 2, 10, (85, 86)),
                (3125, 119, 23004, 65204,
                 (2, 4, 8, 10, 14, 16, 20, 22, 26, 28, 32, 34, 38, 40, 44, 46,
                  50, 59, 64, 66, 69), 2, 4, (87,))):
            fs = source_frames(action)
            frames = [(*f[:6], [], f[7]) for f in fs]
            f = frames[-1]
            frames[-1] = (*f[:4], 255, *f[5:])      # held until it lands
            start = [sum(f[4] for f in fs[:i]) for i in range(len(fs))]
            times = [start[e - 1] for e in elems]
            if times[-1] + 1 > 126:
                raise ValueError(f'kim {action}: contact past the 126-tick time rows')
            clip(slot, state, clip_id, frames)
            cfg['extra_trans'] = [r for r in cfg['extra_trans'] if r[0] != slot]
            cfg['extra_trans'].append((slot, 17, 1, 0))
            cfg.setdefault('hitdef_override', {})[slot] = {
                'active': 0, 'damage': 0, 'gdamage': 0, 'p2state': 255}
            cfg.setdefault('slice_damage', {})[slot] = 0
            binds[state] = [(0, len(frames) - 1, 32, 0)]
            rows = [(0, 26, 1, 0), (0, 5, 0, 0)]
            rows += kim_air_velocity(action, start)
            for t in times:
                amount = final if t == times[-1] else per_hit
                rows += [(t, 19, -amount, 0), (t, 7, 5, 0)]
            rows.append((times[-1] + 1, 4, 77, 0))
            acts[state] = sorted({(0x80 | t, op, arg & 0xFF, c)
                                  for t, op, arg, c in rows})
            if len(acts[state]) > 64:
                raise ValueError(f'kim {action}: {len(acts[state])} time rows > 64')
            for root_sid, dmg in zip(roots, ((4, 8) if action == 3105 else (4,))):
                capture(root_sid, state, dmg)
                changes.append((root_sid, slot, (action,)))

    elif name == 'chunli':
        # State 1200 is Spinning Bird Kick, not Hyakuretsu. The actual
        # rapid-kick command points at 1100: startup -> 1105 looping kicks
        # (AIR 1110/1115) -> 1110 recovery (AIR1120). Render a full cycle.
        # Chun-Li's metasprite blob already sits 54 bytes under the 64 KiB
        # CH_MBANK window, so the flurry keeps only its key cels: the last
        # startup pose (holding the whole windup), the four attack cels (merging the in-between cels'
        # ticks into them) and a recovery hold on the last kick cel.
        def thin(frames, keep):
            out = []
            for i, f in enumerate(frames):
                if i in keep or not out:
                    out.append(list(f))
                else:
                    out[-1][4] = min(12, out[-1][4] + f[4])
            return [tuple(f) for f in out]

        raw_kicks = source_frames(1110)
        keep = {i for i, f in enumerate(raw_kicks) if f[6]}
        raw_start = source_frames(1100)
        startup = [(*raw_start[-1][:4],
                    min(12, sum(f[4] for f in raw_start)), *raw_start[-1][5:])]
        kicks = thin(raw_kicks, keep)
        recovery = []
        # A special only knocks down on its fifth contact (MoveHitFinisher),
        # so the last kick cel repeats once as a fifth strike.
        kicks[-1] = (*kicks[-1][:4], 5, *kicks[-1][5:])
        kicks.append((*kicks[-1][:4], 12, *kicks[-1][5:]))
        frames = startup + kicks + recovery
        contacts = [len(startup) + i for i, f in enumerate(kicks) if f[6]]
        clip(57, 1100, 65210, frames)
        acts[1100] = [(0, 5, 0, 0), (0, 15, 0, 0)]
        for frame in contacts[1:]:
            acts[1100].append((frame, 18, 1, 0))
        row = dict(moves.get(1105, {}))
        row.update(active=contacts[0] + 1, damage=7, gdamage=2,
                   fall=0, trip=0, gvx=0, gvy=0, avx=0, avy=0,
                   hittime=22, slidetime=22, p2state=255, p1mugen=-1)
        cfg.setdefault('hitdef_override', {})[57] = row
        cfg.setdefault('slice_damage', {})[57] = 9
        cfg['slice_no_fall'] = sorted(set(cfg.get('slice_no_fall', ())) | {57})
        cfg.setdefault('hit_soft_resets', {})[1100] = [i + 1 for i in contacts[1:]]
        # Three fresh presses fit across the opening normal's recovery.
        # Both kick strengths are listed and use the same actual flurry.
        cfg['cmd_disable'] = list(set(cfg.get('cmd_disable', [])) | {'M_b', 'HYAKU_A'})
        cfg.setdefault('cmd_extra', []).extend([
            {'name': 'HYAKU_A_NATIVE', 'label': 'HYAKURETSU KYAKU',
             'state': 1100, 'posture': 3, 'time': 50,
             'elems': [(0, 4), (0, 4), (0, 4)]},
            {'name': 'HYAKU_B_NATIVE', 'label': 'HYAKURETSU KYAKU S',
             'state': 1100, 'posture': 3, 'time': 50,
             'elems': [(0, 8), (0, 8), (0, 8)]}])
        cfg.setdefault('cmd_priority', []).extend(['HYAKU_A_NATIVE', 'HYAKU_B_NATIVE'])
        changes.append((57, 1100, (1100, 1105, 1110)))

    elif name == 'heidern':
        # The leap was flattened as a normal knockdown strike. It must
        # capture instead, enter the head-spin, then detach and recover.
        # Keep the actor axis on the floor and offset the source spinning
        # body to the victim's head; logical hitboxes are not left airborne.
        frames = source_frames(1220)
        mounted = [(*f[:3], f[3] - 66, f[4], f[5], [], f[7]) for f in frames]
        clip(117, 1220, 65211, mounted)
        recovery = source_frames(1221)
        total = max(1, len(recovery) - 1)
        recovery = [(*f[:3], f[3] - round(66 * (1 - i / total)),
                     min(8, f[4]), f[5], [], f[7])
                    for i, f in enumerate(recovery)]
        clip(118, 1221, 65212, recovery)
        cfg['extra_trans'] = [r for r in cfg['extra_trans'] if r[0] == 117 and r[2] == 0 and False
                              or r[0] not in (117, 118)]
        cfg['extra_trans'] += [(117, 118, 0, 0), (118, 0, 0, 0)]
        binds[1220] = [(0, len(mounted) - 1, 8, 0)]
        binds[1221] = []
        # Source1220 damages on these eight elements. Each now counts and
        # sounds as a real contact while the victim remains captured.
        acts[1220] = [(0, 5, 0, 0), (0, 15, 0, 0), (0, 24, 0, 0)]
        for frame in (10, 17, 24, 31, 38, 45, 52, 59):
            acts[1220] += [(frame, 19, -3, 0), (frame, 7, 5, 0)]
        acts[1221] = [(0, 4, 77, 0), (0, 5, 0, 0), (0, 15, 0, 0)]
        for sid in (117, 118):
            cfg.setdefault('hitdef_override', {})[sid] = {
                'active': 0, 'damage': 0, 'gdamage': 0, 'p2state': 255}
            cfg.setdefault('slice_damage', {})[sid] = 0
        for sid in (52, 53):
            capture(sid, 1220, 0)
        changes.append(((52, 53), 117, (1220, 1221)))
    return changes


# ---------------------------------------------------------------------------
# Arcade multi-hit rushes (supers group A, 2026-12-04).  The flattened
# strike (STRIKES) or the root clip keeps the first contact; on that contact
# the victim is captured (S_VHELD, like Kim's Houou Kyaku) and the attacker
# plays the rest of the source loop in a dedicated slot.  Every source
# HitDef element of that loop becomes one Time row: op19 (TargetLifeAdd +
# combo + spark) plus the hit sound; the last contact releases the victim
# into the thrown flight (op4 77), i.e. the knockdown.  Time rows because
# AA_row only scans a state's first 16 element rows.
#
# name -> list of dicts:
#   roots:   {root sid: capture damage}
#   active:  optional root HitDef element (1-based) when the root clip is not
#            a flattened STRIKE
#   slot, state, clip: free runtime sid, synthetic MUGEN state, AIR id
#   phases:  [(action, first elem, last elem, contact elems)] (1-based)
#   per_hit, final: TargetLifeAdd per contact / on the last contact
#   bind:    (dx, dy) victim offset; a list of (tick, dx, dy) ramps it
#   drop_proj: root sids whose old stand-in projectile must go
ARCADE_RUSHES = {
    # Million Bash Stream: 3000 (2 hits) -> 3001 loop (2 hits each, mashed
    # up to 5 extra loops) -> 3002 uppercut.  Four loops: 11 contacts,
    # totals 40 / 41 (was 38 / 44 in one hit).
    'yashiro': [
        {'roots': {85: 4, 86: 5}, 'slot': 113, 'state': 23101,
         'clip': 65301,
         'phases': [(3000, 10, 16, (13,))]
                   + [(3001, 1, 12, (5, 9))] * 4
                   + [(3002, 1, 10, (4,))],
         'per_hit': 3, 'final': 9, 'bind': (38, 0)},
    ],
    'chris': [
        # Chain Slide Touch (SDM): the 2260 slide loops seven times
        # (var(2) < 7) and 2270 closes.  First contact + 5 loops + the
        # 2270 kick = 7 contacts; total stays 44.
        {'roots': {48: 8, 49: 8}, 'slot': 115, 'state': 23111,
         'clip': 65311,
         'phases': [(2260, 9, 9, ())] + [(2260, 1, 9, (8,))] * 5
                   + [(2270, 1, 9, (8,))],
         'per_hit': 5, 'final': 11, 'bind': (40, 0)},
        # Twister Drive (SDM, 2150 -> 2155): contacts at AnimElem 4 (the
        # capture), 6, 8, 10, 12.  Total stays 34.
        {'roots': {55: 10}, 'slot': 116, 'state': 23112, 'clip': 65312,
         'phases': [(2155, 5, 15, (6, 8, 10, 12))],
         'per_hit': 5, 'final': 9, 'bind': (36, -16)},
        # Twister Drive (2100 -> 2110): the port ran it as a travelling
        # stand-in projectile (one hit).  Source contacts: AnimElem 4, the
        # spin re-issues at 7..21 (odd) and the 23 finisher; the arcade
        # counts 15, so the spin plays once more from 13.  Total stays 35.
        {'roots': {110: 3}, 'active': 4, 'slot': 117, 'state': 23113,
         'clip': 65313,
         'phases': [(2110, 5, 22, (7, 9, 11, 13, 15, 17, 19, 21)),
                    (2110, 13, 22, (13, 15, 17, 19, 21)),
                    (2110, 23, 27, (23,))],
         'per_hit': 2, 'final': 6, 'bind': (36, -24),
         'drop_proj': (110,)},
    ],
    'joe': [
        # Screw Upper (3010): the helper tornado (3001, 48 px ahead,
        # AnimElem 6) lifts the victim through several contacts.  The port
        # used the Bakuretsu flurry clip and one body hit; play Joe's own
        # 3010 clip, capture at the tornado and lift the victim with it.
        {'roots': {107: 4}, 'active': 6, 'slot': 115, 'state': 23121,
         'clip': 65321,
         'phases': [(3010, 7, 17, (7, 9, 11, 13, 15))],
         'per_hit': 3, 'final': 4,
         'bind': [(0, 48, 0), (2, 48, -16), (4, 48, -32), (6, 48, -48),
                  (8, 48, -60)]},
    ],
    'omegarugal': [
        # Vanishing Rush (1020 -> 1021 weak / 1025 -> 1026 strong).  The
        # source HitDef hands the victim to 1022/1027, which drains -32 on
        # each of its five elements while Rugal plays the recovery half of
        # the rush clip; without the capture the port left a single
        # long-range knockdown.  Capture on the contact element and replay
        # the recovery (AIR 1021/1026 elems 2..7) as the holding timeline,
        # one drain per element.  Total stays 18/20: capture 3/4 plus five
        # contacts of 3/3 (4 on the strong finisher).
        {'roots': {50: 3}, 'slot': 103, 'state': 23122, 'clip': 65322,
         'phases': [(1021, 2, 7, (2, 3, 4, 5, 6))],
         'per_hit': 3, 'final': 3, 'bind': (28, 0)},
        {'roots': {51: 4}, 'slot': 104, 'state': 23123, 'clip': 65323,
         'phases': [(1026, 2, 7, (2, 3, 4, 5, 6))],
         'per_hit': 3, 'final': 4, 'bind': (28, 0)},
    ],
}


def arcade_rush_captures(name, cfg, anims, air, moves, headers, states,
                         binds, acts, posadds):
    if name not in ARCADE_RUSHES or os.environ.get('KOF_NO_FB'):
        return []
    changes = []
    for spec in ARCADE_RUSHES[name]:
        frames, times, frame_of = [], [], []
        t = 0
        for action, lo, hi, contacts in spec['phases']:
            src = air.get(action, ([], -1))[0]
            for e in range(lo, hi + 1):
                if e - 1 >= len(src):
                    break
                f = src[e - 1]
                ticks = max(1, min(12, f[4] if f[4] > 0 else 4))
                if e in contacts:
                    times.append(t)
                frame_of.append(t)
                # Damage comes from the captured-target timeline only.
                frames.append((*f[:4], ticks, f[5], [], f[7]))
                t += ticks
        if not frames or not times:
            raise ValueError(f'{name} rush {spec["state"]}: empty timeline')
        if times[-1] + 1 > 126:
            raise ValueError(f'{name} rush {spec["state"]}: contact past '
                             f'the 126-tick time rows')
        slot, state, clip_id = spec['slot'], spec['state'], spec['clip']
        if slot in cfg['moves'] and cfg['moves'][slot] != state:
            # Move to the next free extended slot: a character can own more
            # restored timelines than the 103..114 window it was written for
            # (Omega Rugal uses 103..114 for the grabs, the reactivated air
            # moves and the CMD slots).  Prefer the far tail so the authored
            # slots stay stable for every other character.
            free = next((s for s in list(range(115, 122))
                         + list(range(103, 115)) if s not in cfg['moves']),
                        None)
            if free is None:
                raise ValueError(f'{name}: no free extended slot for rush '
                                 f'{state} (slot {slot} has '
                                 f'{cfg["moves"][slot]})')
            print(f'{name}: rush {state} moved to slot {free} '
                  f'(had {slot})', flush=True)
            slot = free
        if clip_id in air:
            raise ValueError(f'{name}: rush clip {clip_id} collides')
        air[clip_id] = (frames, -1)
        cfg['moves'][slot] = state
        cfg.setdefault('anims', {})[slot] = anims[slot] = clip_id
        for key in ('slices', 'frame_cap', 'slice_hits', 'state_vel'):
            cfg.get(key, {}).pop(slot, None)
        cfg.setdefault('loop_off', []).append(slot)
        headers[state] = dict(type='S', movetype='A', physics='N',
                              velset='0,0', anim=str(clip_id), poweradd='0')
        states[state] = [{'type': 'ChangeState', 'value': '0',
                          'triggers': ['AnimTime = 0'],
                          'trigger_groups': ['trigger1']}]
        posadds[state] = []
        cfg.setdefault('trans_drop', []).extend((slot, k) for k in (0, 1, 3))
        cfg['extra_trans'] = [r for r in cfg.get('extra_trans', [])
                              if r[0] != slot]
        cfg['extra_trans'].append((slot, 0, 0, 0))
        cfg.setdefault('hitdef_override', {})[slot] = {
            'active': 0, 'damage': 0, 'gdamage': 0, 'p2state': 255}
        cfg.setdefault('slice_damage', {})[slot] = 0
        bind = spec['bind']
        if isinstance(bind, tuple):
            binds[state] = [(0, len(frames) - 1, bind[0], bind[1])]
        else:
            # (tick, dx, dy) ramp -> frame windows
            rows = []
            for i, (bt, dx, dy) in enumerate(bind):
                lo_f = next((k for k, ft in enumerate(frame_of) if ft >= bt),
                            len(frames) - 1)
                if i + 1 < len(bind):
                    nxt = bind[i + 1][0]
                    hi_f = next((k for k, ft in enumerate(frame_of)
                                 if ft >= nxt), len(frames)) - 1
                else:
                    hi_f = len(frames) - 1
                if hi_f >= lo_f:
                    rows.append((lo_f, hi_f, dx, dy))
            binds[state] = rows
        # Root sids of one entry share the slot, so the final contact amount
        # can only differ through the per-root capture damage; a dict final
        # uses its largest value (MAX/strong variants).
        final = spec['final']
        if isinstance(final, dict):
            final = max(final.values())
        rows = [(0, 5, 0, 0), (0, 15, 0, 0)]
        for tt in times:
            amount = final if tt == times[-1] else spec['per_hit']
            rows += [(tt, 19, -amount, 0), (tt, 7, 5, 0)]
        rows.append((times[-1] + 1, 4, 77, 0))
        acts[state] = sorted({(0x80 | tt, op, arg & 0xFF, c)
                              for tt, op, arg, c in rows})
        if len(acts[state]) > 64:
            raise ValueError(f'{name} rush {state}: too many time rows')
        for root_sid, cap_dmg in spec['roots'].items():
            if root_sid not in cfg['moves']:
                continue
            row = dict(moves.get(cfg['moves'][root_sid], {}))
            row.update(cfg.get('hitdef_override', {}).get(root_sid, {}))
            row.update(damage=cap_dmg, gdamage=2, fall=0, trip=0,
                       gvx=0, gvy=0, avx=0, avy=0, p1mugen=state,
                       p2state=76, target_flags=1, throw=0)
            if 'active' in spec:
                row['active'] = spec['active']
            cfg.setdefault('hitdef_override', {})[root_sid] = row
            cfg.setdefault('slice_damage', {})[root_sid] = cap_dmg
            changes.append((root_sid, slot, len(times) + 1))
        for psid in spec.get('drop_proj', ()):
            cfg['projs_drop'] = sorted(set(cfg.get('projs_drop', ()))
                                       | {psid})
    return changes
