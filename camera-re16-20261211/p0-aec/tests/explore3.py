import sys,contextlib,io,struct,pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from glue_oracle import *
from explore2 import build
front=0;data=(REQ/f'requests-{front}.bin').read_bytes();q0=data[:128760]
for lvl in (20,60,120,250,500,900):
 e=build(front,q0);rows=[]
 for k in range(3):
  q=set_exposure(synth(q0,lvl),10000,256,256);r=e.run3a_glue(q,());f=ae_fields(r['ae']);rows.append((f['us'],f['ag'],f['dg'],f['conv']))
 print(lvl,rows)
