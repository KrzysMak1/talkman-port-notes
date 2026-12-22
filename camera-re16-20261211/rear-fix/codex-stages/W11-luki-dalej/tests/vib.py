"""Full Icaros 0x16 line stage, including the two memmoves and the dispatched CPU loop."""
from pathlib import Path
import subprocess,sys,struct,tempfile
w=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(w/'scripts'))
from arm import *
def move(u):
    r0,r1,r2=[u.reg_read(r) for r in (UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2)]
    e.write(r0,e.read(r1,r2))
e.write_u32(0x102460bc,e.make_thumb_stub(move))
e.write_u32(0x102460e0,e.make_thumb_stub(lambda u:u.reg_write(UC_ARM_REG_R0,e.alloc(u.reg_read(UC_ARM_REG_R0)))))
e.write_u32(0x10246010,e.make_thumb_stub(lambda u:None))
o=e.alloc(0x200)
e.write_u32(o+16,0x16)
e.write_u32(o+32,8)
e.write_u32(o+0x134,e.alloc(1024))
e.write_u32(o+0x13c,255)
for j,bits in enumerate((0xbe84816f,0xbeaf1aa0,0xbf51b717,0xbf5db22d)): e.write_u32(o+0x140+4*j,bits)
e.write_f32(o+0x130,0.8)
assert e.call(0x1013c0cc,(o,8))==0
n=65536
a,b,m,rows,done=[e.alloc(8) for _ in range(5)]
u,v,uo,vo=[e.alloc(n*6) for _ in range(4)]
e.write(a,struct.pack('<II',u,v));e.write(b,struct.pack('<II',uo,vo))
e.write_u32(m+4,n*6)
for dest,shift in [(u,0),(v,8)]:
    e.write(dest,bytes([shift+3])*4*n)
    e.write(dest+n*4,struct.pack('<65536H',*((i>>shift)&255 for i in range(n))))
cfg,table,strength=e.alloc(128),e.alloc(0x600),e.alloc(8)
e.write_u32(cfg+0x54,table)
with tempfile.TemporaryDirectory() as td:
    exe=Path(td)/'test'
    subprocess.run(['g++','-std=c++14','-Wall','-Werror','-O2','-I',CAM/'QCamera2/HAL3',w/'tests/vib.cpp','-o',exe],check=True)
    actual=subprocess.check_output([exe])
pos=0
for cam,(name,offset) in enumerate([('rear',0x2ea92),('front',0xbd06)]):
    data=(WORK/f'android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{name}.dcc').read_bytes()[offset+712:offset+761]
    e.write_u32(table+0x574,data[0])
    for i in range(3):e.write_u32(table+0x578+4*i,e.alloc(16,data[1+16*i:17+16*i]))
    for g in (2048,2049,4096,4097,8193,16384,32768):
        assert e.call(0x100cf1e8,(cfg,256,g,strength),(strength+4,))==0
        for i in range(2):e.write_f32(o+0x128+4*i,e.read(strength+4*i,1)[0]/100)
        assert e.call(0x1013bc84,(o,a,b,m),(rows,done),max_insn=n*250)==0
        assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000 and e.read_u32(rows)==2 and e.read(done,1)==b'\0'
        ref=bytearray(2*n)
        for k,(src,dst) in enumerate([(u,uo),(v,vo)]):
            assert e.read(src,n*4)==e.read(dst,n*4)
            ref[k::2]=bytes(struct.unpack('<65536H',e.read(dst+n*4,n*2)))
        old,new,again=(actual[pos+i*2*n:pos+(i+1)*2*n] for i in range(3))
        pos+=6*n
        assert old==again
        print(name,g,'legacy byte differences',sum(x!=y for x,y in zip(old,ref)),'W11',sum(x!=y for x,y in zip(new,ref)),flush=True)
        assert new==ref
assert pos==len(actual)
