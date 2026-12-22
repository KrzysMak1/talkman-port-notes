import sys,struct,subprocess
from pathlib import Path
cam=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(cam/'v2/tests'))
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_ISP, BIN_REAR, WORK
core=ArmPeEmulator(BIN_CORE)
isp=ArmPeEmulator(BIN_ISP)
cfg=core.alloc(64)
hw=core.alloc(64)
core.write_u32(cfg+4,hw)
vfe=isp.alloc(0x800)
reg=isp.alloc(0x1000)
isp.write_u32(vfe+0x44,reg)
params=isp.alloc(32)
p=BIN_REAR.read_bytes()[0x502f8+0x3c98:][:56]
assert struct.unpack_from('<IffII',p)[:2]==(1,4.0)
assert p[20:24]==bytes([32,96,32,64]) and p[24:40]==p[40:]
h=2166136261
for x in p:h=((h^x)*16777619)&0xffffffff
assert h==0xe6b4f93a
payloads=[]
for hi in range(p[23],p[21]+1):
    core.call(0x52b4dc,(cfg,core.alloc(16,p[24:40]),core.alloc(4,bytes([hi])),core.alloc(4,p[20:21])))
    isp.write(params,b'\1\0'+core.read(hw+6,20))
    isp.call(0x419c70,(vfe,params))
    assert isp.read(vfe+0x698,1)==b'\1'
    payloads.append(isp.read(reg+0x444,16))
log=(cam/'phone/scene-1213/R04-bpc44.logcat.txt').read_text()
for i in [0,22,32]:
    assert 'words='+'/'.join('%08x'%w for w in struct.unpack('<4I',payloads[i])) in log
lib=WORK/'android-19/vendor/msft/talkman/proprietary/vendor/lib'
b=(lib/'libmmcamera_isp_bpc44.so').read_bytes()
assert b[0x12f4:0x12f8]==bytes.fromhex('03200090') # module id 3
assert struct.unpack_from('<4I',b,0x1f10)==(0x444,0,16,0)
print('PASS Unicorn WinCore 52b4dc -> WinISP 419c70 + R04, Clark ID and descriptor',flush=True)
subprocess.run([sys.argv[1]],input=b''.join(payloads),check=True)
# Execute the actual pipeline44 mask builder. Substitute memset, canary
# and ioctl boundary only. No driver access.
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,
                               UC_ARM_REG_SP,UC_ARM_REG_PC,UC_ARM_REG_LR)
b=(lib/'libmmcamera2_isp_modules.so').read_bytes()
u=Uc(UC_ARCH_ARM,UC_MODE_THUMB)
base=0x100000
u.mem_map(base,0x100000)
u.mem_write(base,b)
got=base+0x16fee+struct.unpack_from('<I',b,0x172b4)[0]
u.mem_write(got,struct.pack('<I',base+0x71000))
def clear(u,pc,size,user):
    u.mem_write(u.reg_read(UC_ARM_REG_R0),bytes(u.reg_read(UC_ARM_REG_R2)))
    u.reg_write(UC_ARM_REG_PC,u.reg_read(UC_ARM_REG_LR))
u.hook_add(UC_HOOK_CODE,clear,begin=base+0x503c,end=base+0x503c)
for enabled in (0,1):
    obj=base+0x72000
    u.mem_write(obj+4+3,b'\1')
    u.mem_write(obj+0x36+3,bytes([enabled]))
    for r,val in [(UC_ARM_REG_R0,54),(UC_ARM_REG_R1,obj),(UC_ARM_REG_R2,obj),(UC_ARM_REG_SP,base+0x90000)]:
        u.reg_write(r,val)
    u.emu_start(base+0x16fdd,base+0x17276,count=3000)
    assert u.reg_read(UC_ARM_REG_PC)==base+0x17276
    cmd=struct.unpack('<HHII',u.mem_read(u.reg_read(UC_ARM_REG_R2),12))
    assert cmd[0]==1 and struct.unpack('<4I',u.mem_read(cmd[3],16))==(0x440,1,enabled,3)
print('PASS Unicorn Clark pipeline44 ID=3 -> 0x440 mask=1 value=0/1')
