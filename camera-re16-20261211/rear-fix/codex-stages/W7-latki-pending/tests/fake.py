#!/usr/bin/python3
from pathlib import Path
import sys,os,shlex,hashlib,shutil
t=Path(os.environ['MODEL'])
p=t/'phone'
failure=os.environ['FAIL']
assert sys.argv[1:3]==['-s','fake']
op,*args=sys.argv[3:]
with (t/'trace').open('a') as log:print(op,*args,file=log)
def path(n):
    assert n.startswith('/') and '..' not in n
    if n=='/data/app/test/base.apk':return p/'base.apk'
    return p/n.lstrip('/')
def sha(data):return hashlib.sha256(data).hexdigest()
if op=='shell':
    assert args[0]=='-n'
    cmd=' '.join(args[1:])
    a=shlex.split(cmd)
    if cmd=='id -u':print(0)
    elif cmd=='getprop ro.serialno':print('model')
    elif cmd=='getprop':print('[test]: [1]')
    elif cmd.startswith('readlink -f '): print('/dev/block/mmcblk0p'+('99' if failure=='partition' else '37'))
    elif cmd.startswith('pm path '):print('package:/data/app/test/base.apk')
    elif cmd.startswith('sha256sum '):
        f=a[1]
        known={x.split()[1]:x.split()[0] for x in (p/'prereq').read_text().splitlines()}
        h=known.get(f[1:]) or sha(path(f).read_bytes())
        if (failure=='order' and f[1:] in known) or (failure=='apk' and f.endswith('base.apk')) or (failure=='tmp' and f.endswith('.w7tmp')) or (failure=='bootstage' and f.endswith('w7-boot.img')):h='0'*64
        print(h,f)
    elif cmd.startswith('mv -f '):
        path(a[2]).replace(path(a[3]))
        if failure=='after_mv':path(a[3]).write_bytes(b'bad')
    elif cmd.startswith('dd if='):
        assert a[2]=='of=/dev/block/mmcblk0p37'
        data=path(a[1][3:]).read_bytes()
        with (p/'boot').open('r+b') as out:
            if failure=='bootwrite':
                out.write(data[:4096*600])
                sys.exit(1)
            elif failure=='bootcorrupt':
                out.write(data[:4096*601]+b'bad')
            else:
                out.write(data)
    elif cmd.startswith('stop '):sys.exit(int(failure=='stop'))
    elif cmd.startswith('rm -f '):path(a[2]).unlink(missing_ok=True)
    elif cmd.startswith(('mount ','chown ','restorecon ','sync','am force-stop ')):pass
    else:raise AssertionError(cmd)
elif op=='exec-out':
    assert args[0].startswith('dd if=/dev/block/mmcblk0p37 ')
    data=(p/'boot').read_bytes()
    sys.stdout.buffer.write(data[:900] if failure=='short' else (b'bad'+data[3:] if failure=='wrongboot' else data))
elif op=='pull':
    shutil.copyfile(path(args[0]),args[1])
    if failure=='badpull':Path(args[1]).write_bytes(b'bad')
elif op=='push':
    f=path(args[1]);f.parent.mkdir(exist_ok=True,parents=True);shutil.copyfile(args[0],f)
elif op=='install':
    if failure=='install':sys.exit(1)
    shutil.copyfile(args[-1],p/'base.apk')
elif op=='get-state':print('device')
elif op not in ('wait-for-device','reboot'):raise AssertionError(op)
