#!/usr/bin/env python3
"""P0 claim 2: Run3A glue (qccamcore 0x452100) vs rehost glue, original Windows code in unicorn.

For both cameras and several closed-loop scenes, run the unchanged Windows AE/AWB code on identical
synthetic statistics with (cur) the rehost glue and (win) the Run3A-derived glue, flag by flag.
Reports per-frame AE116/WB112 equality and the controller state that differs.
"""
import sys,pathlib,contextlib,io,struct
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from glue_oracle import *

def build(front,q):
 with contextlib.redirect_stdout(io.StringIO()):return Eng(front,struct.unpack_from('<12I',q,48))

SCENES={
 'steady':lambda k:130,
 'bright_step':lambda k:130 if k<6 or k>=22 else 520,
 'dark_step':lambda k:130 if k<6 or k>=22 else 12,
 'ramp':lambda k:int(20+k*14),
}
def sim(front,flags,scene,lat,steps=36):
 q0=(REQ/f'requests-{front}.bin').read_bytes()[:128760]
 e=build(front,q0);pend=[(10000,256,256)]*(lat+1);out=[]
 for k in range(steps):
  cu,ca,cd=pend[0];lvl=min(1000.,SCENES[scene](k)*(cu/10000.)*(ca/256.)*(cd/256.))
  r=e.run3a_glue(set_exposure(synth(q0,lvl),cu,ca,cd),flags);f=ae_fields(r['ae'])
  out.append((r['ae'],r['wb']['raw'],r['d8'],f));pend=pend[1:]+[(f['us'],f['ag'],f['dg'])]
 return out

MATRIX=[(0,'bright_step',1),(0,'dark_step',2),(0,'ramp',0),(1,'bright_step',1),(1,'dark_step',2),(1,'ramp',0)]
def case(args):
 front,scene,lat=args;ref=sim(front,(),scene,lat);rows=[]
 for name,flags in [('all',FLAGS)]+[(f,(f,)) for f in FLAGS]:
  got=sim(front,flags,scene,lat)
  rows.append((front,scene,lat,name,sum(a[0]!=b[0] for a,b in zip(ref,got)),sum(a[1]!=b[1] for a,b in zip(ref,got)),sum(a[2]!=b[2] for a,b in zip(ref,got))))
 return rows
def main():
 from multiprocessing import Pool
 bad=0
 with Pool(min(6,len(MATRIX))) as p:
  for rows in p.imap(case,MATRIX):
   for front,scene,lat,name,ae,wb,st in rows:
    print(f'cam{front} {scene:12s} lat{lat} flags={name:12s} AE116 differs {ae:2d}/36  WB112 differs {wb:2d}/36  controller-state differs {st:2d}/36',flush=True);bad+=ae+wb
 print('TOTAL AE/WB output differences:',bad)
 return bad
if __name__=='__main__':
 sys.exit(0 if main()==0 else 1)
