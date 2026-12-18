import sys,contextlib,io,struct,pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from glue_oracle import *
from explore2 import build
def sim(front,flags,steps=40,lat=0):
 data=(REQ/f'requests-{front}.bin').read_bytes();q0=data[:128760]
 e=build(front,q0);us,ag,dg=10000,256,256;rows=[];pend=[(us,ag,dg)]*(lat+1)
 for k in range(steps):
  base=130 if k<6 or k>=22 else 520
  cu,ca,cd=pend[0]   # exposure actually used for this frame (latency lat frames)
  lvl=min(1000.,base*(cu/10000.)*(ca/256.)*(cd/256.))
  q=set_exposure(synth(q0,lvl),cu,ca,cd)
  r=e.run3a_glue(q,flags);f=ae_fields(r['ae']);rows.append((k,round(lvl),cu,ca,cd,f['us'],f['ag'],f['dg'],f['conv'],r['d8'][0],r['d8'][0x2c]))
  us,ag,dg=f['us'],f['ag'],f['dg'];pend=pend[1:]+[(us,ag,dg)]
 return rows
if __name__=='__main__':
 front=int(sys.argv[1]);lat=int(sys.argv[2])
 res={}
 for name,flags in [('cur',()),('win',FLAGS)]:
  res[name]=sim(front,flags,lat=lat)
 for a,b_ in zip(res['cur'],res['win']):print('cur',a,'| win',b_[5:])
