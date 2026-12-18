"""Offline loader for this local ARMv7 Analyzer only. No device or network ABI.
Run its real PE loader, D3D11 COM bridge, shaders, readback and output serializer.
One host thread, cooperative guest threads, VCOMP team size one.
"""
from pathlib import Path
import collections, ctypes as C, io, mmap, os, re, struct, subprocess, sys, time
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE, UC_HOOK_INTR
from unicorn.arm_const import *
from mesa import Mesa

stage = Path(__file__).resolve().parents[1]
work = stage.parents[3]
camera = work/'android-19/device/msft/talkman/camera/windows_arc'
vendor = work/'android-19/out/target/product/talkman/vendor/etc/camera'
scene = work/'camera-re16-20261211/phone/scene-1217'
gamma = work/'camera-parity-20261113/gamma'
R0, SP, LR, PC = UC_ARM_REG_R0, UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC
base, stub, done = 0x2000000, 0x3000000, 0x3010000
stack_size = 0x200000

class Worker:
    def __init__(self, path, out, files, env):
        self.out = out
        self.files = files
        self.env = env
        self.fp, self.keys, self.init, self.syms = {}, {}, set(), {}
        self.threads, self.waiting, self.stacks = {}, {}, {}
        self.tid, self.key, self.heap = 1, 0, 0x48000000
        self.ready = collections.deque()
        self.locks = {}
        self.resume = {}
        self.u = u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        u.reg_write(UC_ARM_REG_C1_C0_2,0xf00000)
        u.reg_write(UC_ARM_REG_FPEXC,0x40000000)
        self.r, self.w = u.reg_read, u.reg_write
        self.memory = mmap.mmap(-1, 0x90000000, flags=mmap.MAP_PRIVATE | mmap.MAP_ANONYMOUS)
        self.host = C.addressof(C.c_char.from_buffer(self.memory))
        self.map(base,0x100000)
        self.map(stub,0x11000)
        self.map(self.heap,0x30000000)
        self.map(0x80000000,0x8000000)
        self.calls = {}
        self.load(path)
        self.gl = Mesa(self, gamma)
        u.hook_add(UC_HOOK_CODE, self.hook, begin=stub, end=done-1)
        u.hook_add(UC_HOOK_INTR, self.interrupt)
    def map(self, addr, size):
        self.u.mem_map_ptr(addr,size,7,self.host+addr)
    def interrupt(self, u, n, data):
        # Android __clear_cache after mapping fresh PE code.
        assert n==2 and self.r(UC_ARM_REG_R7)==0xf0002, (n, hex(self.r(UC_ARM_REG_R7)))
        self.w(R0,0)
    def read(self,ptr):
        return struct.unpack_from('<I',self.memory,ptr)[0]
    def put(self,ptr,n):
        struct.pack_into('<I',self.memory,ptr,n&0xffffffff)
    def alloc(self,n):
        p=self.heap
        self.heap += (n+31)&~15
        assert self.heap < 0x78000000
        return p
    def string(self,p):
        assert 0 < p < len(self.memory)
        end=self.memory.find(b'\0',p,p+1000000)
        assert end>=p
        return self.memory[p:end]
    def store(self,s):
        p=self.alloc(len(s)+1)
        self.memory[p:p+len(s)]=s
        return p
    def symbol(self,name):
        if name not in self.syms:
            addr=stub+4*len(self.syms)
            self.syms[name]=addr|1
            self.calls[addr]=name
            self.memory[addr:addr+2]=b'\x70\x47'
        return self.syms[name]
    def load(self,path):
        elf=path.read_bytes()
        assert elf[:5]==b'\x7fELF\1'
        for i in range(struct.unpack_from('<H',elf,44)[0]):
            kind,off,v,_,length=struct.unpack_from('<5I',elf,52+i*32)
            if kind==1:
                self.memory[base+v:base+v+length]=elf[off:off+length]
        for ln in subprocess.check_output(['readelf','-Wr',path],text=True).splitlines():
            if 'R_ARM_' not in ln: continue
            fields=ln.split()
            p=base+int(fields[0],16)
            if fields[2]=='R_ARM_RELATIVE':
                self.put(p,base+self.read(p))
            else:
                assert fields[2] in ('R_ARM_ABS32','R_ARM_GLOB_DAT','R_ARM_JUMP_SLOT')
                self.put(p,self.symbol(fields[4].split('@')[0]))
        self.locals={s[2]:base+int(s[0],16) for line in
                     subprocess.check_output(['nm',path],text=True).splitlines()
                     if len(s:=line.split())==3}
    def start_thread(self, addr, a, b=0):
        tid=len(self.stacks)+1
        self.stacks[tid]=0x80000000+tid*stack_size
        assert tid<=64
        self.threads[tid]=(addr,a,b)
        self.ready.append(tid)
        return tid
    def run(self):
        args=[b'analyzer',b'icaros',b'crt',b'dcc',b'nvm',b'out',b'factory',b'packet']
        argv=self.alloc(9*4)
        for i,s in enumerate(args): self.put(argv+i*4,self.store(s))
        self.start_thread(self.locals['main'],8,argv)
        while self.ready:
            self.tid=t=self.ready.popleft()
            ctx=self.threads[t]
            if isinstance(ctx,tuple):
                addr,a,b=ctx
                self.w(R0,a)
                self.w(R0+1,b)
                self.w(SP,self.stacks[t]-256)
                self.w(LR,done|1)
            else:
                self.u.context_restore(ctx)
                addr=self.r(PC)|(1 if self.r(UC_ARM_REG_CPSR)&32 else 0)
                if t in self.resume:
                    self.call("pthread_mutex_lock",self.resume.pop(t),0,0,0)
                    addr=self.r(LR)
            try:
                self.u.emu_start(addr,done)
            except Exception:
                print('guest',t,'pc/lr',hex(self.r(PC)),hex(self.r(LR)),self.last)
                raise
            if self.r(PC)==done:
                if t==1:
                    print('worker rc',self.r(R0))
                    return self.r(R0)
                del self.threads[t]
            else:
                self.threads[t]=self.u.context_save()
        raise RuntimeError(('guest deadlock',self.waiting,self.locks))
    def hook(self,u,pc,size,user):
        name=self.calls[pc]
        self.last=name
        a,b,c,d=(self.r(R0+i) for i in range(4))
        v=self.call(name,a,b,c,d)
        if v is not None: self.w(R0,v&0xffffffff)
    def args(self,n):
        return [self.r(R0+i) for i in range(min(n,4))]+list(struct.unpack_from('<%dI'%max(0,n-4),self.memory,self.r(SP)))
    def printf(self,fmt,i):
        parts=re.split(b'(%[-+ #0-9.*]*[lhz]*[sdiufgpxXc%])',fmt)
        seq=self.args(36)
        for j in range(1,len(parts),2):
            token=parts[j]
            if token==b'%%': parts[j]=b'%';continue
            if b'*' in token: token=token.replace(b'*',str(seq[i]).encode());i+=1
            if b'll' in token or token[-1:] in (b'f',b'g'):
                i+=i%2
                val=struct.unpack('<Q' if b'll' in token else '<d',struct.pack('<II',*seq[i:i+2]))[0]
                i+=2
            else:
                val=seq[i];i+=1
                if token.endswith(b's'): val=self.string(val) if val else b'(null)'
                if token.endswith(b'd'): val=C.c_int(val).value
            parts[j]=re.sub(b'[lhz]',b'',token.replace(b'p',b'#x'))%val
        return b''.join(parts)
    def call(self,n,a,b,c,d):
        s=self.string
        if n.startswith(('gl','egl')): return self.gl.call(n)
        if n.startswith('__aeabi_mem'): n=n[8:].rstrip('48')
        if n in ('memcpy','memmove','memset','memclr'):
            if n=='memclr': c,b=b,0
            elif n=='memset' and self.last.startswith('__aeabi'): c,b=b,c
            assert a+c<=len(self.memory) and c<0x10000000
            if n in ('memcpy','memmove'):
                assert b+c<=len(self.memory)
                C.memmove(self.host+a,self.host+b,c)
            else: C.memset(self.host+a,b,c)
            return a
        if n=='memcmp':
            x,y=self.memory[a:a+c],self.memory[b:b+c]
            return (x>y)-(x<y)
        if n in ('malloc','calloc'): return self.alloc(a*b if n=='calloc' else a)
        if n=='mmap':
            assert a in (0x10000000,0x40000000)
            self.map(a,b)
            return a
        if n in ('strlen','strnlen'): return min(len(s(a)),b) if n=='strnlen' else len(s(a))
        if n in ('strcmp','strncmp','strcasecmp'):
            x,y=s(a),s(b)
            if n=='strncmp': x,y=x[:c],y[:c]
            if n=='strcasecmp':x,y=x.lower(),y.lower()
            return (x>y)-(x<y)
        if n in ('strcpy','strncpy'):
            z=s(b)+b'\0'
            if n=='strncpy': z=z[:c].ljust(c,b'\0')
            self.memory[a:a+len(z)]=z
            return a
        if n in ('strchr','strrchr','strstr'):
            z=s(b) if n=='strstr' else bytes([b&255])
            off=s(a).rfind(z) if n=='strrchr' else s(a).find(z)
            return a+off if off>=0 else 0
        if n in ('atoi','atol','strtol'):
            z=re.match(rb'[+-]?\d+',s(a))[0]
            if n=='strtol' and b:self.put(b,a+len(z))
            return int(z)
        if n=='getenv':
            v=self.env.get(s(a))
            return self.store(v) if v else 0
        if n=='pread':
            assert a==11 and c==3536
            self.memory[b:b+c]=self.files[b'lsc']
            return c
        if n=='fopen':
            key=s(a)
            if s(b)==b'rb': f=io.BytesIO(self.files[key])
            else:
                assert key in (b'out/frame0-output0.bin',b'out/frame0-output0-metadata.kurre')
                f=open(self.out/key.decode().split('/')[1],'wb')
            k=self.alloc(4);self.fp[k]=f;return k
        if n=='fseek': self.fp[a].seek(b,c);return 0
        if n=='ftell': return self.fp[a].tell()
        if n=='fgetc': return next(iter(self.fp[a].read(1)),-1)
        if n=='fread':
            z=self.fp[d].read(b*c)
            self.memory[a:a+len(z)]=z
            return len(z)//b
        if n=='fwrite':return self.fp[d].write(self.memory[a:a+b*c])//b
        if n=='fclose':self.fp.pop(a).close();return 0
        if n=='snprintf':
            z=self.printf(s(c),3);end=z[:b-1]+b'\0'
            self.memory[a:a+len(end)]=end
            return len(z)
        if n in ('fprintf','printf','puts','__android_log_print'):
            i=dict(fprintf=2,printf=1,puts=1,__android_log_print=3)[n]
            z=self.printf(s([a,b,c][i-1]),i)
            print(z.decode(errors='replace').rstrip())
            return len(z)
        if n=='sscanf':
            assert s(b)==b'%u:%u'
            x,y=re.match(rb'(\d+):(\d+)',s(a)).groups()
            self.put(c,int(x));self.put(d,int(y));return 2
        if n=='dlopen':
            assert s(a) in (b'libGLESv3.so',b'libEGL.so')
            return 1
        if n=='dlsym':return self.symbol(s(b).decode())
        if n=='pthread_create':
            self.put(a,self.start_thread(c,d))
            return 0
        if n=='pthread_once':
            if a not in self.init:
                self.init.add(a);self.w(PC,b)
            return 0
        if n in ('pthread_self','syscall'):return self.tid
        if n=='pthread_equal':return int(a==b)
        if n=='pthread_attr_getstack':
            self.put(b,self.stacks[self.tid]-stack_size);self.put(c,stack_size);return 0
        if n=='pthread_key_create':
            self.key+=1;self.put(a,self.key);return 0
        if n=='pthread_getspecific':return self.keys.get((self.tid,a),0)
        if n=='pthread_setspecific':self.keys[self.tid,a]=b;return 0
        if n=='pthread_mutex_lock':
            owner,depth=self.locks.get(a,(self.tid,0))
            assert owner==self.tid
            self.locks[a]=owner,depth+1
            return 0
        if n=='pthread_mutex_unlock':
            owner,depth=self.locks.pop(a)
            assert owner==self.tid
            if depth>1:self.locks[a]=owner,depth-1
            return 0
        if n.startswith('pthread_cond_') and n.endswith('wait'):
            assert self.locks.pop(b)==(self.tid,1)
            self.waiting[self.tid]=(a,b)
            self.w(PC,self.r(LR))
            self.u.emu_stop()
            return 0
        if n=='pthread_cond_broadcast':
            for t,(cond,mutex) in list(self.waiting.items()):
                if a==cond:
                    del self.waiting[t]
                    self.ready.append(t)
                    self.resume[t]=mutex
            return 0
        if n in ('gmtime_r','localtime_r'):
            dt=time.gmtime(self.read(a))
            struct.pack_into('<11i',self.memory,b,dt.tm_sec,dt.tm_min,dt.tm_hour,dt.tm_mday,dt.tm_mon-1,dt.tm_year-1900,(dt.tm_wday+1)%7,dt.tm_yday-1,0,0,0)
            return b
        if n=='clock_gettime':
            sec,ns=divmod(time.monotonic_ns(),10**9)
            self.put(b,sec);self.put(b+4,ns);return 0
        if n in ('alarm','setrlimit','setvbuf','free','mprotect','setpriority',
                 'pthread_getattr_np','pthread_mutex_init','pthread_mutex_destroy','pthread_cond_init') or n.startswith(('pthread_attr_','pthread_mutexattr_','pthread_condattr_')):return 0
        raise RuntimeError((n,hex(a),hex(b),hex(c),hex(d)))

def main():
    out=Path(sys.argv[1])
    out.mkdir(exist_ok=True,parents=True)
    env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',b'TALKMAN_D3D11_TRACE':b'1'}
    if '--win' in sys.argv:env[b'TALKMAN_ARC_WIN_3A']=b'1'
    files={b'icaros':(vendor/'windows-icaros-mapped.bin').read_bytes(),
           b'crt':(vendor/'windows-crt-mapped.bin').read_bytes(),
           b'dcc':(vendor/'windows-front.dcc').read_bytes(),
           b'nvm':(work/'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes(),
           b'factory':(vendor/'windows-factory-front.bin').read_bytes(),
           b'packet':(scene/'FA-przod-wszystko/arc-dump-front.packet').read_bytes()}
    from fixtures import other, gain_map, dng_pixels
    if '--rear' in sys.argv or '--fb' in sys.argv:
        other(scene,files,env,work,vendor,'A' if '--rear' in sys.argv else 'FB')
    if '--grid' in sys.argv:
        dng=scene/('FB-przod-bez-nowych/IMG_20261217_185822.dng' if '--fb' in sys.argv
                   else 'FA-przod-wszystko/IMG_20261217_185646.dng')
        assert dng_pixels(dng)==files[b'packet'][56:]
        files[b'lsc']=gain_map(dng).tobytes()
        env[b'TALKMAN_ARC_LSC_FD']=b'11'
    path=Path(os.environ.get('ANALYZER',camera/'rom/talkman-icaros-direct-analyzer'))
    return Worker(path,out,files,env).run()
if __name__=='__main__': sys.exit(main())
