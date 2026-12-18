import sys,contextlib,io,struct,pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from glue_oracle import *
def build(front,q):
 with contextlib.redirect_stdout(io.StringIO()):return Eng(front,struct.unpack_from('<12I',q,48))
def loop(front,flags,scene,steps=14):
 data=(REQ/f'requests-{front}.bin').read_bytes();q0=data[:128760]
 h=struct.unpack_from('<12I',q0,160);us0,ag0,dg0=h[4],h[5],h[6];ref=us0*ag0*dg0
 e=build(front,q0);us,ag,dg=us0,ag0,dg0;rows=[]
 for k in range(steps):
  q=set_exposure(scale_stats(q0,scene,us*ag*dg,ref),us,ag,dg)
  r=e.run3a_glue(q,flags);f=ae_fields(r['ae']);rows.append((k,us,ag,dg,f['us'],f['ag'],f['dg'],f['conv'],r['ran']))
  us,ag,dg=f['us'],f['ag'],f['dg']
 return rows
if __name__=='__main__':
 front=int(sys.argv[1]);scene=float(sys.argv[2])
 for name,flags in [('cur',()),('win',FLAGS)]:
  print('==',name,'front',front,'scene x',scene)
  for r in loop(front,flags,scene):print(r)
