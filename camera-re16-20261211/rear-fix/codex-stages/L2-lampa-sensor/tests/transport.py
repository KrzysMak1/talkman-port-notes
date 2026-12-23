"""Offline-only. No command execution. Call the deployment state machine with a memory-backed device."""
import sys,tempfile,shutil
from pathlib import Path
from unittest.mock import patch
D=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(D/'deploy'))
import transfer as t
L1=(D/'build/l1-partition.img').read_bytes()
L2=(D/'build/l2-partition.img').read_bytes()
vendor={'vendor/lib/hw/camera.msm8992.so':(D/'orig/android-19/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so').read_bytes(),
        'vendor/bin/talkman-hill-setup.sh':(D/'orig/android-19/device/msft/talkman/camera/sensors/hill_flash/talkman-hill-setup.sh').read_bytes()}
class Local:
    def __init__(self):
        self.data=vendor.copy()
        self.attrs={'vendor/lib/hw/camera.msm8992.so':'0:0:644','vendor/bin/talkman-hill-setup.sh':'0:2000:755'}
        self.prereq=t.manifest(D/'deploy/prereq.sha256',t.PREREQ)
        self.id='TEST'
        self.partition=L1
        self.writes=0
        self.interrupt=False
    def serial(self):return self.id
    def boot(self):return self.partition
    def read(self,f):return self.data[f]
    def metadata(self,f):return self.attrs[f]
    def digest(self,f):return t.sha(self.read(f)) if f in self.data else self.prereq[f]
    def writable(self):pass
    def replace(self,f,src,prior,attr):
        assert attr==self.attrs[f]
        assert self.digest(f)==prior
        self.writes+=1
        self.data[f]=src.read_bytes()
        if self.interrupt:raise OSError('simulated disconnect')
    def write_boot(self,src,current):
        assert self.partition==current
        self.writes+=1
        data=src.read_bytes()
        if self.interrupt:
            self.partition=data[:5123456]+current[5123456:]
            raise OSError('simulated disconnect')
        self.partition=data+current[len(data):]
def fail(phone,kind,action,root,exc=ValueError):
    count=phone.writes
    try:t.transfer(phone,kind,action,root)
    except exc:
        if exc==ValueError:assert phone.writes==count
        return
    raise AssertionError('unsafe acceptance')
def copy(root):
    shutil.copytree(D/'deploy',root,ignore=shutil.ignore_patterns('phone-backup','.transfer.lock'))
with patch('subprocess.check_output',side_effect=AssertionError('no external commands')),tempfile.TemporaryDirectory() as tmp:
    for kind in ['vendor','boot']:
        root=Path(tmp)/kind
        copy(root)
        p=Local()
        fail(p,kind,'rollback',root,FileNotFoundError)
        p.prereq['vendor/bin/talkman-icarosd']='bad'
        fail(p,kind,'deploy',root)
        p=Local()
        if kind=='vendor':p.data['vendor/lib/hw/camera.msm8992.so']=b'unknown'
        else:p.partition=L1[:-1]+bytes([L1[-1]^1])
        fail(p,kind,'deploy',root)
        p=Local()
        t.transfer(p,kind,'deploy',root)
        assert p.partition==(L2 if kind=='boot' else L1)
        assert (p.data==vendor)==(kind=='boot')
        fail(p,kind,'deploy',root)
        p.id='other'
        fail(p,kind,'rollback',root)
        p.id='TEST'
        saved=root/kind/'phone-backup'/('boot.img' if kind=='boot' else 'vendor/lib/hw/camera.msm8992.so')
        data=saved.read_bytes()
        saved.write_bytes(b'bad')
        fail(p,kind,'rollback',root)
        saved.write_bytes(data)
        t.transfer(p,kind,'rollback',root)
        assert p.partition==L1 and p.data==vendor
        root=Path(tmp)/(kind+'-interrupted')
        copy(root)
        p=Local();p.interrupt=True
        fail(p,kind,'deploy',root,OSError)
        p.interrupt=False
        if kind=='boot':
            torn=p.partition
            p.partition=b'X'*16384+torn[16384:]
            fail(p,kind,'rollback',root)
            p.partition=torn
        t.transfer(p,kind,'rollback',root)
        assert p.partition==L1 and p.data==vendor
    root=Path(tmp)/'both'
    copy(root)
    p=Local()
    p.attrs['vendor/bin/talkman-hill-setup.sh']='0:0:755'
    for kind,action in [('vendor','deploy'),('boot','deploy'),('boot','rollback'),('vendor','rollback')]:
        t.transfer(p,kind,action,root)
    assert p.partition==L1 and p.data==vendor
    print('PASS isolated and combined transfers, base, tail, serial, damaged backups, interrupted writes')

# Connection states: a fake adb, still no external command.
class Adb:
    def __init__(self,state):
        self.state=state
        self.calls=[]
    def __call__(self,cmd,**kw):
        args=cmd[3:]
        self.calls.append(args)
        if args[0]=='wait-for-device':
            # real adb waits for state "device" for ever
            if self.state!='device':raise AssertionError('adb wait-for-device would hang in state %s'%self.state)
            return b''
        if args[0]=='get-state':
            if self.state is None:raise t.subprocess.CalledProcessError(1,cmd)
            return (self.state+'\n').encode()
        if args[0]=='shell':return b'0\n'
        raise AssertionError(args)
def connect(state,kind,action):
    adb=Adb(state)
    with patch('subprocess.check_output',adb),patch.object(t,'WAIT',0.2,create=True),patch('time.sleep'):
        # the pre-review Phone() took no arguments
        takes=t.Phone.__init__.__code__.co_argcount>1
        return t.Phone(kind,action) if takes else t.Phone(),adb
def refused(state,kind,action):
    try:connect(state,kind,action)
    except ValueError:return
    raise AssertionError('accepted %s %s in state %s'%(kind,action,state))
for kind,action in [('vendor','deploy'),('vendor','rollback'),('boot','deploy'),('boot','rollback')]:
    connect('device',kind,action)
# the finding: a phone sitting in recovery must not hang the script
connect('recovery','boot','rollback')
for kind,action in [('vendor','deploy'),('vendor','rollback'),('boot','deploy'),('boot','rollback')]:
    for state in (None,'offline','unauthorized','sideload'):
        refused(state,kind,action)
phone,adb=connect('recovery','boot','rollback')
assert phone.tmp.startswith('tmp/') and ['root'] not in adb.calls
for kind,action in [('vendor','deploy'),('vendor','rollback'),('boot','deploy')]:
    refused('recovery',kind,action)
print('PASS adb states: bounded wait, recovery only for boot rollback')
