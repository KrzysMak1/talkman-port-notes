"""Filesystem model only. No real transport binary, no shell execution of phone commands."""
from pathlib import Path
import tempfile, os, shutil, subprocess
w=Path(__file__).resolve().parents[1]
w1=w.parent/'W1-paczka-wdrozenia/deploy'
with tempfile.TemporaryDirectory() as tmp:
    t=Path(tmp)
    phone=t/'phone'
    d=t/'deploy'
    log=t/'trace'
    fake=t/'adb'
    shutil.copyfile(w/'tests/fake.py',fake)
    fake.chmod(0o755)
    shutil.copytree(w/'deploy',d,ignore=shutil.ignore_patterns('phone-backup*'))
    files=(d/'files.txt').read_text().splitlines()
    (d/'files.txt').write_text('\n'+'\n\n'.join(files)+'\n\n')
    def reset():
        if phone.exists():shutil.rmtree(phone)
        shutil.rmtree(d/'phone-backup',ignore_errors=True)
        for f in files:
            (phone/f).parent.mkdir(exist_ok=True,parents=True)
            shutil.copyfile(w/'orig/vendor-selinux'/Path(f).name,phone/f)
        (phone/'boot').write_bytes((w1/'new/boot.img').read_bytes()+b'X'*(35651584-10375168))
        shutil.copyfile(next((w1/'apk').glob('*.apk')),phone/'base.apk')
        shutil.copyfile(d/'prereq.sha256',phone/'prereq')
    def run(action='deploy',error='',ok=False):
        log.write_text('')
        env=dict(os.environ,PATH=str(t)+':/usr/bin:/bin',LUMIA='fake',FAIL=error,MODEL=str(t))
        assert shutil.which('adb',path=env['PATH'])==str(fake)
        r=subprocess.run(['bash',action+'.sh'],cwd=d,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        trace=log.read_text()
        assert (r.returncode==0)==ok,(r.returncode,r.stdout,trace[-500:])
        assert 'setprop' not in trace and 'start ' not in trace
        assert ('reboot' in trace)==ok,trace
        assert '/.w7tmp' not in trace
        if not ok:assert 'rollback.sh' in r.stdout or 'mv -f' not in trace
        return trace
    reset()
    old=(phone/'boot').read_bytes()
    # Unrelated changes on a phone left with a pending transaction.
    for failure in ('bootwrite','after_mv'):
        run(error=failure)
        if failure=='bootwrite':
            with (phone/'boot').open('r+b') as out:
                out.write((w.parent/'E7-full-flash/boot-hill-full.img').read_bytes())
        else:
            (phone/files[-1]).write_bytes(b'unrelated policy')
        assert 'push ' not in run('rollback')
        print('PASS refused unrelated data after', failure)
        reset()
    # A pending vendor transaction is not evidence that dd was interrupted.
    run(error='after_mv')
    with (phone/'boot').open('r+b') as out:out.write(b'unrelated')
    trace=run('rollback')
    assert 'push ' not in trace and ' of=/dev/' not in trace
    print('PASS refused unrelated boot during vendor recovery')
    reset()
    for failure in ('partition','short','wrongboot','order','apk','badpull'):
        trace=run(error=failure)
        assert 'push ' not in trace and ' of=/dev/' not in trace
        print('PASS refused',failure)
        reset()
    for failure in ('tmp','bootstage','after_mv','bootwrite','bootcorrupt','install'):
        trace=run(error=failure)
        if failure in ('tmp','bootstage'):assert 'mv -f' not in trace
        if failure=='after_mv':assert 'mv -f' in trace and ' of=/dev/' not in trace
        if failure in ('after_mv','bootwrite','bootcorrupt','install'):
            if failure=='bootwrite':
                with (phone/'boot').open('r+b') as out:
                    out.seek(-1,2)
                    out.write(b'Y')
                assert 'push ' not in run('rollback')
                with (phone/'boot').open('r+b') as out:
                    out.seek(-1,2)
                    out.write(old[-1:])
            run('rollback',ok=True)
            assert not (d/'phone-backup/writing-boot').exists()
            assert not list((d/'phone-backup').rglob('*.moving'))
            assert old==(phone/'boot').read_bytes()
            assert all((phone/f).read_bytes()==(w/'orig/vendor-selinux'/Path(f).name).read_bytes() for f in files)
        print('PASS fault',failure)
        reset()
    trace=run(error='stop',ok=True)
    assert trace.index('exec-out dd')<trace.index('pull /data/')<trace.index('push ')<trace.index('mv -f')<trace.index(' of=/dev/')<trace.index('install -r ')<trace.index('reboot')
    assert all((phone/f).read_bytes()==(d/'new'/f).read_bytes() for f in files)
    assert (phone/'boot').read_bytes()==(d/'new/boot.img').read_bytes()+old[10375168:]
    assert (phone/'base.apk').read_bytes()==next((d/'new').glob('*.apk')).read_bytes()
    assert 'push ' not in run()
    backup=d/'phone-backup/backup.sha256'
    good=backup.read_text()
    backup.write_text(good.split('\n',1)[1])
    assert 'push ' not in run('rollback')
    backup.write_text(good)
    assert 'install -r -d ' in run('rollback',ok=True)
    assert (phone/'boot').read_bytes()==old and (phone/'base.apk').read_bytes()==next((w1/'apk').glob('*.apk')).read_bytes()
    assert all((phone/f).read_bytes()==(w/'orig/vendor-selinux'/Path(f).name).read_bytes() for f in files)
    print('PASS stop failure, blank lines, backup integrity, deployment, full rollback')
