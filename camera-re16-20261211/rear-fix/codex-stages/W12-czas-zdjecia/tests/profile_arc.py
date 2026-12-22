"""Codex (W9). Real ARM worker (N5 loader), timed Mesa calls and W8 trace checks."""
import collections, hashlib, io, re, struct, sys, tempfile, time
from pathlib import Path
stage = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(stage.parents[1]/'neon-tuning/N5-worker-zsl/tests'))
import test_persistent_worker_emu as n5
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR

mode = sys.argv[1]
cache=stage/'build'/('gl-test-'+sys.argv[3] if len(sys.argv)>3 else 'gl-test')
cache.mkdir(exist_ok=True)
binary=n5.camera/'rom/talkman-icaros-worker'
def dest(name):
    assert name.startswith(b'/data/vendor/camera/arc-gl-')
    return cache/Path(name.decode()).name

warm, opt = mode[0]=='1', mode[1]=='1'
shots = int(sys.argv[2]) if len(sys.argv)>2 else 2
trace = (stage.parent/'W8-zgodnosc-windows/logs/arc.log').read_text().splitlines()
expected = [(a[3],tuple(map(int,a[4:]))) for a in map(str.split,trace) if a and a[0]=='DRAW']
reads = [tuple(map(int,a[1:])) for a in map(str.split,trace) if a and a[0]=='READ']
def rss():
    return int(re.search(r'VmRSS:\s+(\d+)',Path('/proc/self/status').read_text())[1])

class Profile(n5.PersistentEmuWorker):
    def __init__(self,*args):
        super().__init__(*args)
        self.job = 0
        self.gl.sigs.update(glProgramBinary=['i','i','p*','i'],glGetProgramBinary=['i','i','p*','p*','p*'],glProgramParameteri=['i','i','i'])
        self.restored=0
        self.inflight=0
        self.overlap=0
        self.in_feed = False
        self.pairs = {}
        self.links = collections.Counter()
        self.stops = {}
        self.commands=[512,512,128]   # duplicate PREWARM, then SHUTDOWN
        self.closed=[]
        if mode.endswith('rpc'):
            # Hook the common Thumb return before the first translated block runs.
            start=self.locals['g_call']&~1
            code=self.memory[start:start+440]
            assert code.count(b'\xf0\xbd')==1
            ret=start+code.index(b'\xf0\xbd')
            self.u.hook_add(UC_HOOK_CODE,self.returned,None,begin=ret,end=ret)
        self.pending={}
        self.functions={addr&~1:name for name,addr in self.locals.items() if name.startswith('g_')}
        for pc,tag in [(0x100b899c,'feed'),(0x100b9098,'reserve')]+[
                (self.locals[k]&~1,k) for k in ('win_create_thread','win_set_priority','g_call')]:
            self.u.hook_add(UC_HOOK_CODE,self.record,tag,begin=pc,end=pc)
    def record(self,u,pc,size,tag):
        if tag=='feed':
            self.job+=1
            self.times,self.count = collections.Counter(),collections.Counter()
            self.draws,self.reads = [],[]
            self.in_feed = True
            self.start = time.perf_counter_ns()
        elif tag=='reserve':
            self.in_feed=False
            print('Feed->reserve ms', (time.perf_counter_ns()-self.start)/1e6,'RSS KiB',rss())
            for key in sorted(self.count):
                print('PROFILE',self.job,key,self.count[key],round(self.times[key]/1e6,3))
            if mode.endswith('rpc'):
                assert not self.pending and sum(n for k,n in self.count.items() if k.startswith('rpc_'))==self.count['g_call']
            assert self.draws==expected and self.reads==reads
            assert self.count['thread_101af959']==9 and self.count['thread_1019fbb1']==3
            assert self.count['priority_0']==10 and self.count['priority_ffffffff']==2
            assert self.count['glMapBufferRange']==94 and not self.count['glFinish']
            assert (self.count['glFramebufferTexture2D'] < 5000)==opt
            assert (self.count["g_call"] < 4500)==opt
        elif self.in_feed:
            a,b,c=self.args(3)
            key={'win_create_thread':f'thread_{c:x}','win_set_priority':f'priority_{b:x}'}.get(tag,tag)
            self.count[key]+=1
            if tag=='g_call' and mode.endswith('rpc'):
                name=self.functions[a&~1]
                if name in ('g_draw','g_draw_indexed'):
                    name+='_'+self.string(self.read(self.read(self.read(self.locals['gs']+228)+112))).decode()
                assert self.tid not in self.pending
                self.pending[self.tid]=('rpc_'+name,time.perf_counter_ns())
    def returned(self,u,pc,size,unused):
        if self.tid in self.pending:
            key,start=self.pending.pop(self.tid)
            self.times[key]+=time.perf_counter_ns()-start
            self.count[key]+=1
    def store(self,data):
        if mode.endswith('daemon'):
            data={b'--batch':b'--listen-fd',b'out':b'12'}.get(data,data)
        return super().store(data)
    def call(self,n,a,b,c,d):
        if n=='glGetString': return self.store(self.gl.gl.glGetString(a)+(b'new' if 'driver' in mode else b''))
        if n=='glProgramBinary': self.restored+=1
        if n=='open' and self.string(a)==b'/proc/self/exe':
            self.status_fds[103]=io.BytesIO(binary.read_bytes()+(b'new' if 'elf' in mode else b''))
            return 103
        if n=='open' and self.string(a).startswith(b'/data/vendor/camera/'):
            fn=dest(self.string(a))
            if not (b&1) and not fn.exists(): return -1
            self.status_fds[104]=fn.open('wb' if b&1 else 'rb')
            return 104
        if n=='write' and a==104:return self.status_fds[a].write(self.memory[b:b+c])
        if n=='unlink':
            dest(self.string(a)).unlink(missing_ok=True)
            return 0
        if n=='rename':
            dest(self.string(a)).replace(dest(self.string(b)))
            return 0
        if n=='close' and a in (103,104):
            self.status_fds.pop(a).close()
            return 0
        if mode.endswith('daemon'):
            if n=='poll':
                assert self.read(a)==12 and b==1 and self.commands
                self.put(a+4,0x10001)
                return 1
            if n=='accept4': return 13
            if n=='setsockopt': return 0
            if n=='recvmsg':
                assert a==13
                buf=self.read(self.read(b+8))
                packet=struct.pack('<5I',0x4A4B5741,1,0,0,self.commands.pop(0)).ljust(168,b'\0')
                self.memory[buf:buf+168]=packet
                self.put(b+20,0)
                return 168
            if n=='send':
                assert a==13 and not self.commands and self.read(b+12)==0
                return c
            if n=='close' and a in (12,13): self.closed.append(a)
        if n=='open' and self.string(a)==b'/proc/self/status':
            self.status_fds[101]=io.BytesIO(f'VmRSS:\t {rss()} kB\n'.encode())
            return 101
        if n=='signal': self.stops[a]=b
        if n=="glAttachShader": print("ATTACH",self.job,a,b)
        if n=="glLinkProgram" and self.in_feed:
            gs=self.locals["gs"]
            print("MISS",*(self.string(self.read(self.read(self.read(gs+o)+112))) for o in (0,228)))
        if n=='glLinkProgram':
            self.links[self.job]+=1
            if mode=='10stop' and self.links[0]==7:
                self.put(self.locals['g_stop_requested'],1)
        if not self.in_feed:
            return super().call(n,a,b,c,d)
        key=n
        if n in ('glDrawElementsBaseVertex','glDrawArrays','glDispatchCompute'):
            gs=self.locals['gs']
            def shader(offset):
                return self.string(self.read(self.read(self.read(gs+offset)+112))).decode()
            vs,ps=shader(0),shader(228)
            if (vs,ps) not in self.pairs:
                print('PAIR',vs,ps)
                self.pairs[vs,ps]=True
            if self.inflight: self.overlap+=1
            self.draws.append((ps[:16],struct.unpack_from('<4i',self.memory,gs+720)))
            key='draw_'+ps[:16]
        elif n=='glReadPixels':
            self.reads.append((a,b,c,d))
            self.inflight+=1
        elif n=='glMapBufferRange': self.inflight-=1
        start=time.perf_counter_ns()
        result=super().call(n,a,b,c,d)
        self.times[key]+=time.perf_counter_ns()-start
        self.count[key]+=1
        return result

env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',
     b'TALKMAN_D3D11_TRACE':b'0'}
if 'w12' in mode:
    for name in ('arcpbo','shottime','rawfd','arccache'): env[('W12_'+name).encode()]=b'1'
if warm: env[b'TALKMAN_ARC_PREWARM']=b'1'
if opt: env[b'TALKMAN_ARC_FEEDOPT']=b'1'
files={key:(n5.vendor/f'windows-{name}-mapped.bin').read_bytes() for key,name in [(b'icaros','icaros'),(b'crt','crt')]}
n5.other(n5.scene,files,env,n5.work,n5.vendor,'A')
ref=(n5.f1b/'A/frame0-output0.bin').read_bytes()
with tempfile.TemporaryDirectory() as td:
    path=Path(td)
    w=Profile(n5.camera/'rom/talkman-icaros-worker',path,files,env,[b'packet']*shots)
    print('MODE',mode,'host RSS KiB before init',rss())
    assert w.run()==0
    print('LINKS',dict(w.links))
    if mode.endswith('daemon'):
        assert w.links==({0:22} if warm else {}) and w.job==0
        assert not w.commands and w.closed==[13,13,13,12]
        print('PASS daemon protocol',mode)
        sys.exit()
    if mode=='10stop':
        assert w.links=={0:7} and w.job==0 and not list(path.glob('job*'))
        print('PASS stop during prewarm')
        sys.exit()
    assert w.job==shots and len(w.pairs)==22
    for i in range(1,shots+1):
        output=(path/f'job{i}/frame0-output0.bin').read_bytes()
        assert output==ref
        print('NV12',i,len(output),hashlib.sha256(output).hexdigest())
    print('restored',w.restored,'draws between read and map',w.overlap)
    assert w.inflight==0
    if 'w12' in mode:
        assert w.restored==int(sys.argv[4])
        assert sum(w.links.values())==22-w.restored
        assert w.count['glFlush']>=47
        assert any('borrowed=1' in x for x in w.logs)
    else: assert w.links==({0:22} if warm else {1:22}),w.links
    print('PASS',mode)
