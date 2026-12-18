import sys,struct,time; sys.path.insert(0,'scripts')
from hill_emu import *
e=HillEmu(); e.init_state()
e.w32(D['b_ptr'],0)       # B jeszcze nie istnieje
e.call(F['nvm_default'])
buf=e.alloc(0x700)
r=e.call(F['nvm_expand'],(buf,))
print('expand ret',r, 'flag',e.r8(0x444796))
e.w32(D['nvm_exp_ptr'],buf)
req=e.alloc(0x40)
for k in range(0,0x40,4): e.w32(req+k,0)
e.w32(req,6)
t=time.time()
r=e.call(0x409dc0,(req,),max_insn=400_000_000)
print('info6 ret',r,'time',time.time()-t)
bp=e.r32(D['b_ptr']); print('B ptr',hex(bp))
if bp:
    print('currents +0x98,+0x9c,+0xa0 =',[e.r32(bp+o) for o in (0x98,0x9c,0xa0)])
    for o in (0xa4,0xa8,0x4c):
        print(hex(o), struct.unpack('<f',struct.pack('<I',e.r32(bp+o)))[0])
print(e.logs[-10:])
