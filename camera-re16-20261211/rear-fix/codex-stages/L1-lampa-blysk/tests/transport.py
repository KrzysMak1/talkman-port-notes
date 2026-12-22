"""Offline-only. No command execution. Call the deployment state machine with a memory-backed device."""
import sys,tempfile,shutil
from pathlib import Path
from unittest.mock import patch
D=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(D/'deploy'))
import transfer as t
W7=(D/'build/w7-partition.img').read_bytes()
L1=(D/'build/l1-partition.img').read_bytes()
vendor={'vendor/ueventd.rc':(D/'orig/ueventd.rc').read_bytes(),
        'vendor/bin/talkman-hill-setup.sh':(D/'orig/android-19/device/msft/talkman/camera/sensors/hill_flash/talkman-hill-setup.sh').read_bytes()}
class Local:
    def __init__(self):
        self.data=vendor.copy()
        self.attrs={'vendor/ueventd.rc':'0:0:644','vendor/bin/talkman-hill-setup.sh':'0:2000:755'}
        self.prereq=t.manifest(D/'deploy/prereq.sha256',t.PREREQ)
        self.id='TEST'
        self.partition=W7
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
        if kind=='vendor':p.data['vendor/ueventd.rc']=b'unknown'
        else:p.partition=W7[:-1]+bytes([W7[-1]^1])
        fail(p,kind,'deploy',root)
        p=Local()
        t.transfer(p,kind,'deploy',root)
        assert p.partition==(L1 if kind=='boot' else W7)
        assert (p.data==vendor)==(kind=='boot')
        fail(p,kind,'deploy',root)
        p.id='other'
        fail(p,kind,'rollback',root)
        p.id='TEST'
        saved=root/kind/'phone-backup'/('boot.img' if kind=='boot' else 'vendor/ueventd.rc')
        data=saved.read_bytes()
        saved.write_bytes(b'bad')
        fail(p,kind,'rollback',root)
        saved.write_bytes(data)
        t.transfer(p,kind,'rollback',root)
        assert p.partition==W7 and p.data==vendor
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
        assert p.partition==W7 and p.data==vendor
    root=Path(tmp)/'both'
    copy(root)
    p=Local()
    p.attrs['vendor/bin/talkman-hill-setup.sh']='0:0:755'
    for kind,action in [('vendor','deploy'),('boot','deploy'),('boot','rollback'),('vendor','rollback')]:
        t.transfer(p,kind,action,root)
    assert p.partition==W7 and p.data==vendor
    print('PASS isolated and combined transfers, base, tail, serial, damaged backups, interrupted writes')
