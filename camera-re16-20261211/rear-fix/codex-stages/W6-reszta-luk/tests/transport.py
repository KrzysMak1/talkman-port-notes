"""Use only the local W2/W3 phone model. Inject failures after writing a partial file."""
from pathlib import Path
import tempfile, os, subprocess, shutil
w=Path(__file__).resolve().parents[1]
def stage(i): return next(w.parent.glob(f'W{i}-*'))/'deploy'
hal='vendor/lib/hw/camera.msm8992.so'
for i in [2,3,6]:
    fake=(stage(min(i,3)).parent/'tests/dry-run-deploy.sh').read_text().split("<<'FAKEADB'\n")[1].split('\nFAKEADB')[0]
    fake=fake.replace('    if os.environ.get("FAKE_CORRUPT")', '''    if os.environ.get("FAIL_PUSH") and os.environ["FAIL_PUSH"] in dst: sys.exit(9)
    if os.environ.get("FAKE_CORRUPT")''').replace('.w3tmp',f'.w{i}tmp')
    if i==6:
        fake=fake.replace('stop qcamerasvr"', 'stop qcamerasvr; stop talkman-icarosd"').replace('"qcamerasvr"}','"qcamerasvr", "talkman-icarosd"}')
    with tempfile.TemporaryDirectory() as td:
        t=Path(td)
        for name,src in [('adb',fake),('sleep','#!/bin/sh\nexit 0\n')]:
            (t/name).write_text(src)
            (t/name).chmod(0o755)
        d=t/'deploy'
        d.mkdir()
        for f in ('deploy.sh','rollback.sh','files.txt','new.sha256','new'):
            (shutil.copytree if f=='new' else shutil.copy)(stage(i)/f,d/f)
        state=t/'state'
        state.mkdir()
        (state/'uid').write_text('0')
        for f in (d/'files.txt').read_text().splitlines():
            (t/f).parent.mkdir(exist_ok=True,parents=True)
            base=(3 if f==hal else 2 if f.startswith('vendor/bin') else 1) if i==6 else 1
            shutil.copy(stage(base)/'new'/f,t/f)
        def run(action='deploy',rc=0,**kw):
            env=dict(os.environ,PATH=str(t)+':'+os.environ['PATH'],FAKE_PHONE=str(t),FAKE_STATE=str(state),
                     FAKE_ADB_LOG=str(t/'log'),FAKE_SERIAL='<PHONE-IP>:5555',LUMIA='<PHONE-IP>:5555',FORCE='0',MODE='restart',**kw)
            r=subprocess.run(['bash',d/(action+'.sh')],env=env,capture_output=True,text=True)
            assert r.returncode==rc,(i,action,r.stdout,r.stderr)
            assert not list(t.rglob('*.w*tmp')),i
            assert all(p.read_text()=='running' for p in state.glob('svc_*')),i
        original=(t/hal).read_bytes()
        run(rc=9,FAIL_PUSH='camera.msm8992')
        if i==6:
            run(rc=9,FAIL_PUSH='sensor_ack')
            assert (t/hal).read_bytes()==original
        run(rc=3,FAKE_CORRUPT='1')
        assert (t/hal).read_bytes()==original
        run()
        run()
        (t/hal).write_bytes((stage(3)/'new'/hal).read_bytes() if i==2 else b'unknown')
        run(rc=2)
        run('rollback',2)
        shutil.copy(d/'new'/hal,t/hal)
        manifest=d/'phone-backup/backup.sha256'
        valid=manifest.read_text()
        manifest.write_text(''.join(row for row in valid.splitlines(True) if hal not in row))
        run('rollback',4)
        assert (t/hal).read_bytes()==(d/'new'/hal).read_bytes()
        manifest.write_text(valid)
        run('rollback',9,FAIL_PUSH='camera.msm8992')
        run('rollback',3,FAKE_CORRUPT='1')
        run('rollback')
        assert (t/hal).read_bytes()==original
        print('PASS transport W',i,flush=True)
