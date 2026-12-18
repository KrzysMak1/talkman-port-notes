import sys; sys.path.insert(0,'scripts')
from hill_emu import *
e=HillEmu(); e.init_state()
uc=e.uc
cap=[]
SL=STOP+0x100
slots={'torch':0x444970,'setflash':0x444974,'s68':0x444968,'info':0x444978,'s64':0x444964,'s6c':0x44496c,'s7c':0x44497c,'s80':0x444980}
for i,(n,a) in enumerate(slots.items()):
    addr=SL+0x10*i
    uc.mem_write(addr,b'\x70\x47')
    e.w32(a,addr|1)
    def mk(n):
        def h(u):
            r=[u.reg_read(x) for x in (UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3)]
            sp=u.reg_read(UC_ARM_REG_SP)
            st=[e.r32(sp+4*k) for k in range(8)]
            cap.append((n,r,st)); return 1
        return h
    e.stubs[addr]=mk(n)
req=e.alloc(0x40); ctx=e.alloc(0x40)
def run(state,power,time_us,high,assist,pre,vals=(0,0,0)):
    cap.clear()
    for k in range(0,0x40,4): e.w32(req+k,0)
    e.w32(req,state); e.w8(req+4,power); e.w32(req+8,time_us); e.w8(req+0xc,high); e.w8(req+0xd,assist); e.w8(req+0xe,pre)
    e.w32(req+0x28,vals[0]); e.w32(req+0x2c,vals[1]); e.w32(req+0x30,vals[2])
    return e.call(F['dispatch'],(ctx,req))
e.w32(0x44474c,0x16)
e.w32(0x444758,3)
for st,(p,t,h,a,pre) in [(2,(10,80000,0,0,1)),(2,(100,80000,0,0,0)),(2,(100,40000,1,0,0)),(3,(100,0,0,1,0)),(1,(100,0,0,1,0)),(0,(0,0,0,0,0))]:
    e.w32(0x444924, 0)
    try:
        r=run(st,p,t,h,a,pre,(0xA0,0xB0,0xC0))
    except Exception as ex:
        print('ERR',ex); continue
    print('state',st,'power',p,'time',t,'high',h,'assist',a,'pre',pre,'-> ret',r)
    for c in cap: print('   ',c[0],[hex(x) for x in c[1]],[hex(x) for x in c[2]])
    e.logs.clear()
