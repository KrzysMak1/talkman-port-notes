"""Measure calls, not elapsed time, in the N5 ARM + llvmpipe harness."""
from pathlib import Path
import collections, sys, struct
stage = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(stage.parents[1]/'neon-tuning/N5-worker-zsl/tests'))
import test_persistent_worker_emu as n5
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR

class Trace(n5.PersistentEmuWorker):
    def __init__(self,*args):
        super().__init__(*args)
        self.job=0
        self.draws=collections.defaultdict(list)
        self.counts=collections.Counter()
        print('RAW',struct.unpack_from('<7I',self.files[b'packet']))
        for name in ('private_vcomp_fork','private_omp_set_num_threads','win_create_thread','win_set_priority','private_omp_set_dynamic'):
            pc=self.locals[name]&~1
            self.u.hook_add(UC_HOOK_CODE,self.record,name,begin=pc,end=pc)
        for pc, name in [(0x100b8084,'BeginTask'),(0x100b899c,'Feed'),(0x100b9098,'ReserveOutput'),
                         (0x100b9390,'FreeOutput'),(0x100b972c,'EndTask')]:
            self.u.hook_add(UC_HOOK_CODE,self.record,name,begin=pc,end=pc)
    def record(self,u,pc,size,name):
        if name=='BeginTask':self.job+=1
        a,b,c,d=self.args(4)
        self.counts[self.job,name]+=1
        if name=='private_vcomp_fork' and self.job>1:return
        print('ARC',self.job,self.tid,name,hex(self.r(UC_ARM_REG_LR)),hex(a),hex(b),hex(c))
    def call(self,n,a,b,c,d):
        if n in ('glDrawElementsBaseVertex','glDrawArrays','glDispatchCompute'):
            gs=self.locals['gs']
            stage=gs+(456 if n=='glDispatchCompute' else 228)
            sha=self.string(self.read(self.read(self.read(stage)+112))).decode()[:16]
            vp=struct.unpack_from('<4i',self.memory,gs+720)
            self.draws[self.job].append((sha,vp))
            if self.job==1: print('DRAW',len(self.draws[1]),self.tid,sha,*vp)
        if n=='glReadPixels' and self.job==1: print('READ',a,b,c,d)
        if n in ('glFinish','glReadPixels','glMapBufferRange','glClientWaitSync','glLinkProgram'):
            self.counts[self.job,n]+=1
        return super().call(n,a,b,c,d)
    def run(self):
        rc=super().run()
        print('COUNTS',sorted(self.counts.items()))
        print('DRAWS',[(i,len(seq)) for i,seq in self.draws.items()])
        assert self.draws[1] and self.draws[1]==self.draws[2]
        assert self.job==2
        return rc

n5.PersistentEmuWorker=Trace
n5.run_case('A',rear=True,num_shots=2)
