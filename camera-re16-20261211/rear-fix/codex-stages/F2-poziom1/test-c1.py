"""Run Windows config, AWB and IIR on recorded BG and on scene aggregates."""
import io, contextlib, struct, sys, re
from pathlib import Path
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, CAM, WORK
sys.path.insert(0,str(WORK/'camera-awb-solver-20261107'))
from awb_solver_oracle import AWB

ae=(CAM/'windows_aec/original_aec_engine.h').read_text()
awb=(CAM/'windows_awb/original_awb_engine.h').read_text()
assert 'persist.vendor.camera.talkman.re16.aecawbctl' in ae
body=ae.split('static int original_aec_frame(')[1]
assert body.index('original_awb_statistics(')<body.index('0x4960f0')<body.index('original_awb_solve(')
assert 'ae_w32(d,0x1c,ae_u32(d,0x3c))' in body and 'd+0x18' in body
assert 'run_controls?run_controls:(uintptr_t)controls' in awb
emu=ArmPeEmulator(BIN_CORE)
pairs=[]
for stage in range(8):
    c=emu.alloc(0xb8)
    r=emu.alloc(0x2000)
    emu.call(0x495e78,args=(c,1))
    emu.call(0x496218,args=(c,))
    emu.call(0x495f8c,args=(c,stage))
    emu.write(c+0xaa,b'\1\1')
    emu.call(0x4960f0,args=(c,r))
    pairs.append((emu.read(c+0x18,1)[0],emu.read_u32(c+0x3c)))
print('config flag/stage',pairs)
assert pairs==[(x,i) for i,x in enumerate((0,0,255,0,255,0,255,255))]
# Both logged sets are rear. F00 switches to the front *after* the
# NATIVE_AF_BG samples. Do not assign those samples to the front DCC.
aggregates=[]
for log in ('1217/C-bez-awbmode5/logcat.txt','1213/F00-orient0.logcat.txt'):
    scene=(WORK/'camera-re16-20261211/phone'/('scene-'+log)).read_text(errors='replace')
    rows=re.findall(r'NATIVE_AF_BG frame=(\d+) grid=64x48 region=(\d+)x(\d+) sum0=(\d+) count0=(\d+)',scene)
    assert len(rows)==8
    for part in scene.split('ORIGINAL_AWB_SESSION')[1:]:
        if 'NATIVE_AF_BG' in part:
            assert 'sensor=0 ' in part.splitlines()[0]
    aggregates.extend(rows)
    print(log,'rear aggregates',len(rows))
for cam in (0,1):
    rows=[] if cam else aggregates
    data=(WORK/f'camera-original-aec-actuation-20261108/private-shadow-24590/requests-{cam}.bin').read_bytes()
    for flag,stage in ((1,0),pairs[0],pairs[1],pairs[5]):
        with contextlib.redirect_stdout(io.StringIO()):
            a=AWB(cam)
        a.d.w32(a.controls+4,stage)
        skips=[]
        for i in range(len(rows)+32):
            offset=(i if i<len(rows) else i-len(rows))*128760
            w=data[offset+160:offset+128756]
            us,ag,dg=struct.unpack_from('<3I',w,16)
            bg=w[48:124500]+bytes(248872-124452)
            hist=w[124500:]
            if i<len(rows):
                # The logs only contain channel 0 totals. Distribute them over
                # cells, model neutral channels and a one-bin histogram.
                frame,rw,rh,total,count=map(int,rows[i])
                n=64*48
                level=round(total/count)
                assert count<=n*rw*rh//4 and 0<level<255
                b=bytearray(bg)
                struct.pack_into('<III',b,16,rw*rh,rh,rw)
                for k,v in enumerate((total,count)):
                    cells=struct.pack('<3072I',*(v//n+(j<v%n) for j in range(n)))
                    for ch in range(4):
                        p=36+(k*4+ch)*15552
                        b[p:p+len(cells)]=cells
                bg=bytes(b)
                hist=(bytes(4*level)+struct.pack('<I',count)+bytes(4*(255-level)))*4
            result=a.frame(bg,hist,control=flag,cap=256,exposure_us=us,analog=ag,digital=dg)
            skips.append(a.d.u.mem_read(a.awb+0x78,1)[0])
            if not flag and not skips[-1]:
                assert a.d.r32(a.awb+0xb8)==a.d.r32(a.awb+0xc8)
        print('camera',cam,len(rows),'aggregate + 32 archived BG/BHIST',flag,stage,'skip',sum(skips),'last CCT',result['CCT'])
        assert (sum(skips)>0 if stage in (0,5) else not any(skips))
