import sys,struct,time,pickle; sys.path.insert(0,'scripts')
from hill_emu import *
e=HillEmu(); e.init_state(); e.w32(D['b_ptr'],0)
e.call(F['nvm_default']); buf=e.alloc(0x700); e.call(F['nvm_expand'],(buf,)); e.w32(D['nvm_exp_ptr'],buf)
req=e.alloc(0x40); e.w32(req,6)
e.call(0x409dc0,(req,),max_insn=400_000_000)
bp=e.r32(D['b_ptr'])
print([ (hex(4*i),hex(e.r32(bp+4*i))) for i in range(0,0x2b)])
# zapisz migawke pamieci
import os
snap={'heap':bytes(e.uc.mem_read(HEAP,0x400000)),'img':bytes(e.uc.mem_read(BASE,0x4b000)),'hp':e.heap_ptr}
pickle.dump(snap,open('/tmp/claude-1000/s/523243732877/scratchpad/bsnap.pkl','wb'))
