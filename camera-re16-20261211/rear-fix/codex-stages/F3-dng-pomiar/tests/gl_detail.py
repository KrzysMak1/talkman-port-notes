"""Optional per-function host Mesa timing, separate from the 20 baseline runs."""
import ctypes as C
import time
from collections import Counter
import worker
class Profiled(worker.Mesa):
    def __init__(self,*args):
        super().__init__(*args)
        self.count=Counter()
        self.cost=Counter()
        self.at_init=True
        for name in self.sigs:
            call=getattr(self.gl,name)
            def timed(*args,fn=call,key=name):
                start=time.monotonic_ns()
                result=fn(*args)
                self.cost[key]+=time.monotonic_ns()-start
                self.count[key]+=1
                return result
            setattr(self.gl,name,timed)
    def egl_call(self,name):
        result=super().egl_call(name)
        if name=='eglMakeCurrent' and result:
            n=C.c_int()
            self.gl.glGetIntegerv(0x87fe,C.byref(n))
            print('Mesa GL_NUM_PROGRAM_BINARY_FORMATS',n.value)
        return result
    def report(self):
        for key,cost in self.cost.most_common(5):
            print('Mesa top5',key,'calls',self.count[key],'us',cost//1000)
        print('Mesa total compile/link',self.count['glCompileShader'],self.count['glLinkProgram'])
