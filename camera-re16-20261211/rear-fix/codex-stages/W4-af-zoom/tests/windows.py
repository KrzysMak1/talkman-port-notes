"""Lokalny pomiar okna NIPS dla syntetycznych statystyk BF."""
import contextlib, io, struct, sys, tempfile
from pathlib import Path
R = Path(__file__).resolve().parents[4]
sys.path[:0] = [str(R/'.pylib'),str(R.parent/'camera-parity-20261113/full-plan/caf-research-20261115')]
from caf_host_probe import Probe, af_oracle

def run(view, zoom, mode, tap):
    with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
        af_oracle.P=Path(tmp)
        p=Probe().prepare_af().prepare_frame()
    p.monitor()
    p.u.mem_write(p.settings+0x338,struct.pack('<5f',*view,zoom))
    p.u.mem_write(p.settings+0xbc+0x30,bytes([tap]))
    p.u.mem_write(p.settings+0xbc+0x18,struct.pack('<4f',.2,.3,.2,.3))
    windows=[]
    for i in range(3):
        data=p.frame(i,mode=mode,active=int(i!=0),controls=1-mode)
        windows.append([round(x,6) for x in data['window']])
    print(zoom,mode,tap,windows)
    center = [.5, .5] if not tap else [.5-.2/zoom, .5-.05/zoom]
    size = [.55,.55] if zoom==1 else [.37,.37]
    if tap:
        size = {1:[.2,.35], 2.1:[.234921,.280159], 4:[.25,.25]}[zoom]
    for win in windows:
        assert win[4:]==[14,14]
    for win in windows[1:]:
        assert all(abs(a-b)<2e-6 for a,b in zip(win[:4], center+size))
    assert windows[0][:2]==([.5,.5] if not mode else windows[1][:2])
    return windows

if __name__=="__main__":
    for z in [1,2.1,4]:
        for mode in [0,1]:
            for tap in [0,1]:
                run([.5-.5/z,.5-.5/z,1/z,1/z],z,mode,tap)
