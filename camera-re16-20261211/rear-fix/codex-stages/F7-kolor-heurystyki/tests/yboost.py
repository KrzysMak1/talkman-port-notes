"""Icaros CPU path on all NV12 codes. PNGs supply real preview samples, not sensor RAW."""
from pe_unicorn_v2 import ArmPeEmulator, BIN_ICAROS, WORK, UC_ARM_REG_R0, UC_ARM_REG_PC
from PIL import Image
import struct, subprocess, re, sys
e=ArmPeEmulator(BIN_ICAROS)
e.write_u32(0x102460e0,e.make_thumb_stub(lambda u:u.reg_write(UC_ARM_REG_R0,e.alloc(u.reg_read(UC_ARM_REG_R0)))))
e.write_u32(0x10246010,e.make_thumb_stub(lambda u:None))
for a in [0x10036108,0x10036120]: e.hook_fn(a,lambda u:None) # stack cookies
o=e.alloc(0x200)
e.write_u32(o+32,8)
lut=e.alloc(1024)
e.write_u32(o+0x134,lut)
e.write_u32(o+0x13c,255)
for j,bits in enumerate((0xbe84816f,0xbeaf1aa0,0xbf51b717,0xbf5db22d)): e.write_u32(o+0x140+4*j,bits)
e.write_f32(o+0x130,0.8)
assert e.call(0x1013c0cc,(o,8))==0
curve=struct.unpack('<256I',e.read(lut,1024))
assert curve[68:]==tuple(range(68,256))
print('0x1013c0cc curve[:68]',curve[:68],flush=True)
d=(WORK/'android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-rear.dcc').read_bytes()[0x2ea92:]
xs,vib,skin=[e.alloc(16,d[i:i+16]) for i in (713,729,745)]
val=e.alloc(4)
def strengths(gain):
    for t,off in [(vib,0x128),(skin,0x12c)]:
        assert e.call(0x100ce068,(val,gain,8,xs),(t,))==0
        e.write_f32(o+off,e.read_u32(val)/100.)
def oracle(pairs):
    n=len(pairs)
    u,v,uo,vo=slots
    for dest,part in zip((u,v),zip(*pairs)):
        e.write(dest+n*4,struct.pack('<%dH'%n,*part))
    assert e.call(0x1013bd28,(o,u,v,uo),(vo,n*2),max_insn=n*250+500)==0
    assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000
    return list(zip(*(struct.unpack('<%dH'%n,e.read(dest+n*4,n*2)) for dest in (uo,vo))))
slots=[e.alloc(6*65536) for _ in range(4)]
actual=subprocess.check_output([sys.argv[1]])
assert len(actual)==6*131072
pairs=[(i&255,i>>8) for i in range(65536)]
def compare(gain,inputs,block,scale=128):
    strengths(gain)
    ref=oracle(inputs)
    n=0
    for (u,v),expected in zip(inputs,ref):
        off=block*131072+2*(v*256+u)
        got=tuple(actual[off:off+2])
        expected=tuple(128+int((x-128)*scale/128) for x in expected)
        if expected!=got:
            if n<3: print('mismatch',gain,(u,v),expected,got)
            n+=1
    assert not n,(gain,n)
    print('PASS Icaros gain',gain,'pairs',len(ref),'changed',sum(a!=b for a,b in zip(inputs,ref)))
for j,g in enumerate([295,2049,4097,32768,2048,16384]): compare(g,pairs,j,{3:88,5:108}.get(j,128))
p=WORK/'camera-re16-20261211/phone'
for path,log in [('scene-1213/R05-vibr-srgb.png','scene-1213/R05-vibr-srgb.logcat.txt'),
                 ('scene-1217/A-wszystko/podglad.png','scene-1217/A-wszystko/logcat.txt')]:
    gain=int(re.search(r'RE16_VIBRANCE_STATE .*?totalQ8=(\d+)',(p/log).read_text(errors='replace'))[1])
    assert 256<=gain<=2048
    im=Image.open(p/path).convert('YCbCr')
    pairs=[im.getpixel((x,y))[1:] for y in range(0,im.height,16) for x in range(0,im.width,16)]
    print(path)
    compare(gain,pairs,0)
