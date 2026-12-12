import json,re,subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor
R='/run/media/fabio/Dados/Fabio/kof98_port_snes/'; L=os.path.expanduser('~/.cache/kof98_lab/sdm/')
M={ # char: [(label, motion, button, air)]
'andy':[('PG','21416','B',0),('HR','236236','A',0)],'athena':[('SCB','6321463214','A',0),('PFA','236236','B',1)],
'benimaru':[('RK','236236','A',0),('ET','6321463214','A',0)],'billy':[('CKS','2363214','A',0),('DS','236236','A',0)],
'brian':[('AS','236236','A',0),('BBT','236236','B',0)],'chang':[('TDB','2363214','A',0),('TDA','236236','A',0)],
'chin':[('GE','236236','A',0),('GS','2363214','A',0)],'chizuru':[('RI','2141236','A',0),('SF','236236','B',0)],
'choi':[('TSZ','6321463214','A',0),('HK','2363214','B',0)],'chris':[('CST','236236','A',0),('TD','214214','B',0)],
'clark':[('UAB','6321463214','A',0),('RT','4123641236','B',0)],'daimon':[('JGO','6321463214','A',0),('ANY','4123641236','B',0)],
'heavyd':[('DC','2141236','A',0),('DM','236236','A',0)],'heidern':[('FB','236236','A',0),('HE','2141236','B',0)],
'iori':[('YO','2363214','A',0),('YS','2141236','A',0)],'joe':[('SU','236236','A',0),('BHT','2363214','A',0)],
'kensou':[('SSR','2363214','B',0),('STK','2363214','D',0),('SH','236236','A',0)],'kim':[('HK','21416','B',0),('HTK','236236','B',1)],
'king':[('ID','2363214','B',0),('SFL','214214','B',0)],'kyo':[('ON','2141236','A',0),('MS','236236','A',0)],
'leona':[('VS','2363214','A',1),('GS','236236','A',0),('RS','2141236','B',0)],'lucky':[('HB','236236','A',0),('LD','236236','B',0)],
'mai':[('SB','2141236','B',0),('MM','236236','A',0),('HM','214214','A',0)],'mary':[('MT','6321463214','A',0),('SR','2363214','A',0),('DSW','236236','B',0)],
'mature':[('HG','2141236','B',0),('NL','236236','A',0)],'ralf':[('BVP','2363214','A',0),('UVP','2141236','B',0),('GP','236236','A',0)],
'robert':[('RR','2363214','A',0),('MSJ','236236','B',0),('HSK','641236','A',0)],'ryo':[('RR','2363214','A',0),('THK','236236','A',0),('HSK','641236','A',0)],
'saisyu':[('ON','2141236','A',0),('TG','236236','A',0)],'shermie':[('SF','6321463214','A',0),('SC','4123641236','A',0)],
'takuma':[('RR','2363214','A',0),('SKG','236236','A',0)],'terry':[('PG','21416','A',0),('HAG','236236','B',0)],
'vice':[('NG','6321463214','A',0),('WS','236236','A',0)],'yamazaki':[('GUI','236236','A',0),('DR','6321463214','A',0)],
'yashiro':[('MBS','2141236','A',0),('FI','236236','A',0)],'yuri':[('HHK','2363214','B',0),('HR','236236','B',0),('HSK','641236','A',0),('SCU','236236','A',0)]}
def steps(mot,b,t,air):
    o=[]
    if air: o.append(f'{t}:9:5'); t+=12
    k=2
    for c in mot: o.append(f'{t}:{c}:{k}'); t+=k
    o.append(f'{t}:{mot[-1]}{b}:3')
    return o
def one(ch):
    p=L+ch+'.s'
    with open(p,'w') as f:
        for lab,mot,b,air in M[ch]:
            for d in (32,55,40): f.write(f"{lab}.DM.{d} {d} {','.join(steps(mot,b,2,air))} len=400\n")
        for lab,mot,b,air in M[ch]:
            for d in (32,55,33,50): f.write(f"{lab}.SDM.{d} {d} 2:ABC:4,{','.join(steps(mot,b,78,air))} len=500\n")
    log=L+ch+'.log'
    subprocess.run(['bash',os.path.expanduser('~/.cache/kof98_lab/lab2.sh'),ch,p,log,'s'],env=dict(os.environ,LAB_POW='1081E8=A0 1081EA=40 10821F=8'))
if __name__=='__main__':
    chars=sys.argv[1:] or list(M)
    with ThreadPoolExecutor(11) as ex: list(ex.map(one,chars))
    for c in chars: print(open(L+c+'.log').read().count('EXP') if os.path.exists(L+c+'.log') else 'nolog',c)
