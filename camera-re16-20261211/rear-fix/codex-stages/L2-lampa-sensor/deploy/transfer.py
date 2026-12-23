#!/usr/bin/env python3
"""L2 • Codex (L2), Sonnet (L2). Independent boot and vendor transactions, no automatic reboot."""
from pathlib import Path
import fcntl, hashlib, os, re, subprocess, sys, tempfile, time

ROOT = Path(__file__).resolve().parent
PART = '/dev/block/mmcblk0p37'
SIZE = 35651584
WAIT = 60  # seconds to wait for adb
FILES = {'vendor/lib/hw/camera.msm8992.so':'0644', 'vendor/bin/talkman-hill-setup.sh':'0755'}
ATTRS = {'vendor/lib/hw/camera.msm8992.so':{'0:0:644'},
         'vendor/bin/talkman-hill-setup.sh':{'0:2000:755','0:0:755'}}
PREREQ = {'vendor/ueventd.rc','vendor/bin/talkman-icarosd',
          'vendor/bin/talkman-icaros-worker','vendor/etc/selinux/vendor_file_contexts',
          'vendor/etc/selinux/vendor_sepolicy.cil','vendor/etc/selinux/precompiled_sepolicy',
          'vendor/etc/init/talkman-hill-flash.rc'}
def require(ok, msg):
    if not ok:
        raise ValueError(msg)
def sha(data):
    return hashlib.sha256(data).hexdigest()
def manifest(path, expected):
    lines = [line.split() for line in path.read_text().splitlines()]
    require(len(lines)==len(expected) and all(len(row)==2 and re.fullmatch('[a-f0-9]{64}',row[0]) for row in lines),str(path))
    hashes = {f:h for h,f in lines}
    require(set(hashes)==set(expected), 'Niepełny manifest '+str(path))
    return hashes

class Phone:
    tmp = 'data/local/tmp/l2-boot.img'

    def __init__(self,kind,action):
        self.cmd = ['adb','-s',os.environ.get('LUMIA','<SERIAL>')]
        recovery = self.wait()=='recovery'
        if recovery:
            # /vendor i /data nie muszą być zamontowane: tylko przywrócenie boot
            require((kind,action)==('boot','rollback'),'W recovery dozwolone tylko: boot rollback')
            self.tmp = 'tmp/l2-boot.img'
        elif self.shell('id -u')!='0':
            self.run('root')
            time.sleep(2)
            self.wait()
        require(self.shell('id -u')=='0','Brak roota')
    def wait(self):
        # "adb wait-for-device" nigdy nie wraca, gdy telefon jest w recovery
        end = time.monotonic()+WAIT
        while True:
            try:
                state = subprocess.check_output([*self.cmd,'get-state'],
                    stderr=subprocess.DEVNULL,timeout=10).decode().strip()
            except (subprocess.CalledProcessError,subprocess.TimeoutExpired):
                state = ''
            if state in ('device','recovery'):
                return state
            require(time.monotonic()<end,f'Brak telefonu w stanie device/recovery po {WAIT} s (stan: {state or "brak"})')
            time.sleep(1)
    def run(self,*args):
        return subprocess.check_output([*self.cmd,*args])
    def shell(self,cmd):
        return self.run('shell','-n',cmd).decode().strip()
    def serial(self):
        return self.shell('getprop ro.serialno')
    def digest(self,name):
        return self.shell('sha256sum /'+name).split()[0]
    def guard(self):
        require(self.shell('readlink -f /dev/block/bootdevice/by-name/boot')==PART,'Obca partycja boot')
    def boot(self):
        self.guard()
        return self.run('exec-out',f'dd if={PART} bs=1M 2>/dev/null')
    def read(self,f):
        return self.run('exec-out','cat /'+f)
    def stage(self,src,dst):
        self.run('push',str(src),'/'+dst)
        require(self.digest(dst)==sha(src.read_bytes()),'SHA kopii roboczej '+dst)
    def write_boot(self,src,current):
        tmp=self.tmp
        self.stage(src,tmp)
        require(self.boot()==current, 'Boot zmienił się przed zapisem')
        self.guard()
        self.shell(f'dd if=/{tmp} of={PART} bs=4096 conv=fsync && sync')
        self.shell(f'blockdev --flushbufs {PART} || echo 3 > /proc/sys/vm/drop_caches')
        self.shell('rm -f /'+tmp)
    def writable(self):
        self.shell('mount -o rw,remount /vendor')
    def replace(self,f,src,prior,attr):
        dst=f+'.l2tmp'
        self.stage(src,dst)
        require(attr in ATTRS[f],'Nieznane prawa '+f)
        owner=attr.rsplit(':',1)[0]
        self.shell(f'chown {owner} /{dst} && chmod {FILES[f]} /{dst}')
        require(self.digest(f)==prior,'Zmieniony plik /'+f)
        self.shell(f'mv -f /{dst} /{f} && restorecon /{f} && sync')
    def metadata(self,f):
        return self.shell("stat -c '%u:%g:%a' /"+f)

def transfer(phone,kind,action,root=ROOT):
    require(kind in ('boot','vendor') and action in ('deploy','rollback'),'Nieznana operacja')
    d=root/kind
    back=d/'phone-backup'
    rollback=action=='rollback'
    serial=phone.serial()
    require(re.fullmatch(r'[A-Za-z0-9_.-]+',serial),'Nieprawidłowy numer seryjny')
    if rollback:
        require((back/'serial').read_text()==serial,'Kopia z innego telefonu')
    else:
        require(not back.exists(),'Zachowaj istniejący phone-backup i sprawdź stan')
        for f,h in manifest(root/'prereq.sha256',PREREQ).items():
            require(phone.digest(f)==h,'Baza po W12 i L1 niezgodna /'+f)
    if kind=='boot':
        img=d/'new/boot.img'
        payload=img.read_bytes()
        require(sha(payload)==manifest(d/'new.sha256',{'boot.img'})['boot.img'] and 0 < len(payload) < SIZE and len(payload)%4096==0,'Obraz L2')
        old=(d/'l1-partition.sha256').read_text().strip()
        new=(d/'l2-partition.sha256').read_text().strip()
        current=phone.boot()
        require(len(current)==SIZE,'Niepełna partycja')
        original=(back/'boot.img').read_bytes() if rollback else current
        require(sha(original)==old and len(original)==SIZE,'Niezgodny boot L1')
        target=payload+original[len(payload):]
        require(sha(target)==new,'Niepoprawna docelowa partycja')
        pending=back/'writing-boot'
        if rollback:
            if current not in (original,target):
                require(pending.exists() and current[len(payload):]==original[len(payload):],'Obcy boot')
                blocks=range(0,len(payload),4096)
                bad=sum(current[i:i+4096] not in (original[i:i+4096],payload[i:i+4096]) for i in blocks)
                require(bad<=1,'Uszkodzenie poza zakresem przerwanego zapisu')
            img=back/'boot.img'
            target=original
        else:
            back.mkdir()
            (back/'serial').write_text(serial)
            (back/'boot.img').write_bytes(original)
            require(sha((back/'boot.img').read_bytes())==old,'Błąd kopii L1')
        if current!=target:
            pending.touch()
            phone.write_boot(img,current)
        require(phone.boot()==target,'Odczyt boot różny od wzorca. Bez restartu!')
        pending.unlink(missing_ok=True)
    else:
        old=manifest(d/'base.sha256',FILES)
        new=manifest(d/'new.sha256',FILES)
        require((d/'files.txt').read_text().splitlines()==list(FILES),'Lista plików')
        live={f:phone.digest(f) for f in FILES}
        if rollback:
            attrs=dict(line.split() for line in (back/'attrs.txt').read_text().splitlines())
            require(set(attrs)==set(FILES),'Niekompletne metadane kopii')
        else:
            attrs={f:phone.metadata(f) for f in FILES}
        for f in FILES:
            require(attrs[f] in ATTRS[f],'Nieznane prawa '+f)
            require(live[f] in (old[f],new[f]),'Obca wersja /'+f)
            if not rollback:
                require(sha((d/'new'/f).read_bytes())==new[f],'Błąd paczki '+f)
                require(live[f]==old[f],'Wersja L2 bez kopii')
        if not rollback:
            back.mkdir()
            (back/'serial').write_text(serial)
            for f in FILES:
                dst=back/f
                dst.parent.mkdir(parents=True,exist_ok=True)
                dst.write_bytes(phone.read(f))
            (back/'attrs.txt').write_text(''.join(f'{f} {attrs[f]}\n' for f in FILES))
            (back/'backup.sha256').write_text(''.join(f'{live[f]}  {f}\n' for f in FILES))
        saved=manifest(back/'backup.sha256',FILES)
        for f in FILES:
            require(sha((back/f).read_bytes())==saved[f] and
                    saved[f]==old[f],'Błąd kopii '+f)
        target=saved if rollback else new
        src=back if rollback else d/'new'
        pending=back/'pending'
        pending.touch()
        phone.writable()
        for f in FILES:
            if live[f]!=target[f] or rollback:
                phone.replace(f,src/f,live[f],attrs[f])
            require(phone.digest(f)==target[f] and phone.metadata(f)==attrs[f],'Weryfikacja '+f)
        pending.unlink()
    print('L2',kind,action,'OK. Bez automatycznego restartu.')

if __name__=='__main__':
    os.umask(0o077)
    if len(sys.argv)!=3 or sys.argv[1] not in ('boot','vendor') or sys.argv[2] not in ('deploy','rollback'):
        sys.exit('Użyj deploy.sh lub rollback.sh z katalogu boot albo vendor.')
    try:
        with (ROOT/'.transfer.lock').open('a') as lock:
            fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
            transfer(Phone(*sys.argv[1:]),*sys.argv[1:])
    except (OSError,ValueError,subprocess.CalledProcessError,IndexError) as err:
        sys.exit(f'L2 przerwano. Bez restartu. Zachowaj kopię i sprawdź stan. {err}')
