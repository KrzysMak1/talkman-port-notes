from pe_unicorn_v2 import *
import re,sys
e=ArmPeEmulator(BIN_CORE)
b=e.read(e.image_base,e.image_size)
targets={int(i,16) for i in sys.argv[1:]}
for dest in targets:
    print('ptr',hex(dest),[hex(0x400000+m.start()) for m in re.finditer(re.escape(struct.pack('<I',dest|1)),b)][:16])
for i in range(0,len(b)-4,2):
    if b[i+1]&0xf8!=0xf0 or b[i+3]&0xd0!=0xd0:continue
    a,d=struct.unpack_from('<HH',b,i)
    s=a>>10&1
    dest=0x400004+i+((d&2047)<<1)+((a&1023)<<12)+((1^s^(d>>13&1))<<23)+((1^s^(d>>11&1))<<22)-(s<<24)
    if dest in targets:print(hex(i+0x400000),'bl',hex(dest))
