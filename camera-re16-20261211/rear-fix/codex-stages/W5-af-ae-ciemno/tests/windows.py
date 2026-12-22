"""Lokalny replay ARM. Rzeczywiste pola AE/lux/DAC, syntetyczny BF, bez RDI."""
import contextlib, io, re, struct, sys, tempfile
from pathlib import Path
R = Path(__file__).resolve().parents[4]
sys.path[:0] = [str(R/'.pylib'), str(R/'p0-aec/tests'),
                str(R.parent/'camera-parity-20261113/full-plan/caf-research-20261115')]
from caf_host_probe import Probe, af_oracle
from glue_oracle import Eng, FLAGS, REQ, set_exposure, synth, ae_fields
log = (R/'phone/AEDARK-20261219.logcat.txt').read_text()
lux = dict((int(n),int(v)) for n,v in re.findall(r'ORIGINAL_AF_LUX frame=(\d+) lux=(\d+)',log))
def caf(distance,conv):
    with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
        af_oracle.P=Path(tmp)
        p=Probe().prepare_af().prepare_frame()
    p.monitor()
    scene=p.r32(p.controller+8)
    limits=struct.unpack('<4f',p.u.mem_read(scene+0x60,16))
    sm=p.r32(p.controller+4)
    state=[]
    p.frame(7,active=0)
    for n,v in lux.items():
        p.u.mem_write(p.ae,struct.pack('<IIHBBhHI',v,33252,690,conv,0,distance,0,0))
        p.fixture_position=901
        p.frame(n)
        state.append(p.r32(sm+0x30))
    print('CAF',distance,conv,limits,state)
    assert [round(x,2) for x in limits]==[.30,.50,.10,.50]
    assert state==([10,10,11,19]*2 if conv or abs(distance)<19 else [10]*8)
    return state
if __name__=='__main__':
    assert list(lux.values())==[161,163,156,152,123,92,79,58]
    print(lux)
    for d,c in [(0,0),(18,0),(19,0),(-19,0),(19,1)]:caf(d,c)
    q=(REQ/'requests-0.bin').read_bytes()[:128760]
    with contextlib.redirect_stdout(io.StringIO()):
        eng=Eng(0,struct.unpack_from('<12I',q,48))
    last=[(10000,256,256)]*3
    for i in range(40):
        us,ag,dg=last.pop(0)
        level=min(1000,(130 if i<6 or i>=26 else 12)*us*ag*dg/655360000)
        a=eng.run3a_glue(set_exposure(synth(q,level),us,ag,dg),FLAGS)['ae']
        f=ae_fields(a)
        last.append((f['us'],f['ag'],f['dg']))
        dist=struct.unpack_from('b',a,64)[0]
        assert dist==struct.unpack('<h',eng.d.u.mem_read(eng.results+0x48,2))[0]
        if i in (6,7,8,23,24):
            assert not f['conv'] and dist=={23:-19,24:-17}.get(i,-90)
        print('AE',i,round(level,1),*last[-1],f['conv'],struct.unpack_from('b',a,64)[0])
