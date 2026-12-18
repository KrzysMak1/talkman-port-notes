"""Exploration: compare current rehost glue (A) with Windows-faithful Run3A glue (B) on recorded frames."""
import pathlib,sys,struct,contextlib,io
R=pathlib.Path('$PROJECT')
sys.path[:0]=[str(R/'work/camera-re16-20261211/.pylib'),str(R/'work/camera-original-aec-actuation-20261108')]
import original_aec_oracle as O
D=pathlib.Path(sys.argv[1])
class B(O.AEC):
 pass
def hexd(a,n):return ' '.join('%02x'%x for x in a[:n])
def run(variant):
 for front in [0,1]:
  data=(D/f'requests-{front}.bin').read_bytes()
  a=None;key=None
  for n,off in enumerate(range(0,len(data),128760)):
   q=data[off:off+128760];current=(q[24:32],q[48:96])
   if key!=current:
    with contextlib.redirect_stdout(io.StringIO()):a=O.AEC(front,struct.unpack_from('<12I',q,48))
    key=current
   out=a.frame_aec(q)
   d=a.d;c=a.config
   print(variant,front,n,'AE',out[:0x40].hex()[:80],'d+8:',hexd(d.u.mem_read(c+8,0xb0),0xb0))
run('A')
