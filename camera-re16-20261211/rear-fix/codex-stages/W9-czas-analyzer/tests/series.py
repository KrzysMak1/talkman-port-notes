"""Real W8 and W9 workers, with the Y2 arcwin1to1 option, two calibrations."""
import sys, tempfile, hashlib
from pathlib import Path
w=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(w.parent/'F11-n5-poprawki/tests'))
from worker_replay import Series, emu, other, gain_map

def run(front):
    names=[b'FA',b'FB',b'FA'] if front else [b'A']
    env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',
         b'TALKMAN_ARC_WIN_3A':b'1',b'TALKMAN_ARC_WIN1TO1':b'1',b'TALKMAN_ARC_LSC_FD':b'11'}
    files={k:(emu.vendor/f'windows-{v}-mapped.bin').read_bytes() for k,v in [(b'icaros','icaros'),(b'crt','crt')]}
    if front:
        fa=emu.scene/'FA-przod-wszystko'
        fb=emu.scene/'FB-przod-bez-nowych'
        files[b'dcc']=(emu.vendor/'windows-front.dcc').read_bytes()
        files[b'factory']=(emu.vendor/'windows-factory-front.bin').read_bytes()
        files[b'nvm']=(emu.work/'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes()
        files[b'FA']=(fa/'arc-dump-front.packet').read_bytes()
        other(emu.scene,files,env,emu.work,emu.vendor,'FB')
        files[b'FB']=files.pop(b'packet')
        files[b'grid-FA']=gain_map(fa/'IMG_20261217_185646.dng').tobytes()
        files[b'grid-FB']=gain_map(fb/'IMG_20261217_185822.dng').tobytes()
    else:
        other(emu.scene,files,env,emu.work,emu.vendor,'A')
        files[b'A']=files.pop(b'packet')
        files[b'grid-A']=files.pop(b'lsc')
    base=[]
    for variant,elf in enumerate([w/'orig/talkman-icaros-worker',emu.camera/'rom/talkman-icaros-worker']):
        if variant:
            env.update({b'TALKMAN_ARC_PREWARM':b'1',b'TALKMAN_ARC_FEEDOPT':b'1'})
        with tempfile.TemporaryDirectory() as td:
            out=Path(td)
            worker=Series(elf,out,files,env,names)
            assert worker.run()==0
            jobs=[l for l in worker.logs if l.startswith('BATCH_JOB ')]
            assert len(jobs)==len(names)
            for i,key in enumerate(names):
                nv=(out/f'job{i+1}/frame0-output0.bin').read_bytes()
                assert len(nv)==(2592*1944 if front else 5344*3744)*3//2
                if variant:
                    assert nv==base[i] and ' links=0 ' in jobs[i]
                    print('PASS arcwin1to1',i+1,key,len(nv),hashlib.sha256(nv).hexdigest())
                else:
                    base.append(nv)
            del worker
run(False)
run(True)
