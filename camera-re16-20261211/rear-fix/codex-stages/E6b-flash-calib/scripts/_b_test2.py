import sys,struct,time; sys.path.insert(0,'scripts')
from hill_emu import *
e=HillEmu(); e.init_state(); e.w32(D['b_ptr'],0)
e.call(F['nvm_default']); buf=e.alloc(0x700); e.call(F['nvm_expand'],(buf,)); e.w32(D['nvm_exp_ptr'],buf)
req=e.alloc(0x40); e.w32(req,6)
t=time.time(); e.call(0x409dc0,(req,),max_insn=400_000_000); print('init',time.time()-t)
snap=e.uc.context_save()
for rg,bg in [(0,0),(1.0,1.0),(0.6,0.5),(1000,1000)]:
    e.uc.context_restore(snap)
    t=time.time()
    try:
        r=b_solve(e,rg,bg); print((rg,bg),'->',r,'%.1fs'%(time.time()-t))
    except Exception as ex: print((rg,bg),'ERR',ex)
