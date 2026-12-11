"""Original AWB global lux block vs native subpath; isolated SOFTWARE inputs.
Real recorded histograms combined with explicit exposure fixtures, never HAL.
"""
import contextlib,hashlib,json,pathlib,struct,subprocess,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-resume-20261104/nvm'),str(R/'work/camera-lsc-20261105')]
from owner_color_oracle import Owner
from front_lsc_oracle import FrontLSC
from unicorn.arm_const import *
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-scene-lux-20261107'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
def f32(v):return struct.unpack('<f',struct.pack('<f',v))[0]
run('shell','mkdir -p '+remote)
run('push',str(P/'test_scene_lux'),remote+'/test-scene-lux');run('shell','chmod 0755 '+remote+'/test-scene-lux')
rows=[]
for front in [0,1]:
 name='front'if front else'rear';d=FrontLSC()if front else Owner()
 with(P/'private'/('oracle-'+name+'.log')).open('w')as log,contextlib.redirect_stdout(log):d.load()
 nvm=(R/'work/camera-lsc-20261105/private/front-owner-parsed-nvm.bin'if front else R/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes()
 n=d.alloc(len(nvm));d.u.mem_write(n,nvm)
 t=d.call(0x482848,d.get(6),d.get(0x21),n,0,0,budget=30000000);assert t
 cfg=d.alloc(64);d.u.mem_write(cfg+12,struct.pack('<HH',1,1))
 awb=d.call(0x497048,t+0x9c,t+0x2f4,t+0x30c,t+0x4f8,t+0x500,cfg);assert awb
 assert d.u.mem_read(awb+0x368,1)[0]==1
 aperture=struct.unpack('<H',d.u.mem_read(d.r32(awb+0x364),2))[0];assert aperture==(240 if front else 190)
 hs=d.call(0x490ab4);desc=d.alloc(0xc0);channels=[d.alloc(1024)for _ in range(4)]
 for off,val in [(0x94,1),(0x98,256),(0xb0,1)]:d.w32(desc+off,val)
 for off,ch in [(0x9c,0),(0xa4,2),(0xa8,3),(0xac,1)]:d.w32(desc+off,channels[ch])
 awbdesc=d.alloc(0x50);working=d.alloc(0x200);debug=d.alloc(0x1780)
 data=b'';expected=b'';results=[]
 sources=[(f.name,f.read_bytes())for f in sorted((R/'work/camera-autofocus-20261106/private'/('histogram-'+name)).glob('hist-???.bin'))]
 for label,pos in [('dark',0),('saturated',255),('single-bin',61)]:
  bins=[0]*256;bins[pos]=400000;sources.append(('software:'+label,struct.pack('<256I',*bins)*4))
 for label,raw in sources:
  for exposure in [100,10000,500000,4000000]:
   data+=struct.pack('<II',256,256)+raw+struct.pack('<I',exposure)
   for ch in range(4):d.u.mem_write(channels[ch],raw[ch*1024:(ch+1)*1024])
   assert d.call(0x493a2c,hs,desc)==1
   cdfs=[bytes(d.u.mem_read(d.r32(hs+0xd0+i*4),1024))for i in range(3)]
   for i in range(3):d.w32(awbdesc+0x14+i*4,d.r32(hs+0xd0+i*4))
   d.w32(awbdesc+0x38,exposure)
   sp=d.stack+0xff000;d.u.reg_write(UC_ARM_REG_SP,sp)
   for off,val in [(4,0),(8,awbdesc),(0x14,debug),(0x30,working)]:d.w32(sp+off,val)
   d.u.reg_write(UC_ARM_REG_R5,awbdesc)
   d.u.reg_write(UC_ARM_REG_S16,struct.unpack('<I',struct.pack('<f',f32(aperture)*f32(.01)))[0])
   # Execute original channel means, float averaging and original lux call.
   d.u.emu_start(0x4ba9ad,0x4baa92,count=100000)
   assert d.u.reg_read(UC_ARM_REG_PC)==0x4baa92
   means=[d.r32(working+i)for i in [0x58,0x84,0xb0]];lux=bytes(d.u.mem_read(working+0x30,4));value=struct.unpack('<f',lux)[0]
   mean=f32(f32(f32(means[0])+f32(means[1]))+f32(means[2]));mean=f32(mean/f32(3))
   ap=f32(f32(aperture)*f32(.01));rounded=int(f32(value+f32(.5)))
   scalar=f32(f32(f32(ap*ap)*mean)/f32(f32(f32(exposure)/f32(1000000))*f32(8)))
   assert struct.pack('<f',scalar)==lux
   expected+=struct.pack('<I3I3fII',0,*means,mean,ap,value,rounded,exposure)+b''.join(cdfs)
   results.append(dict(source=label,exposure_gain_us=exposure,means=means,mean=mean,lux=value,rounded_lux=rounded))
 inp=P/'private'/('lux-'+name+'-input.bin');out=P/'private'/('lux-'+name+'-native.bin');inp.write_bytes(data)
 run('push',str(inp),remote+'/'+inp.name)
 log=run('shell',remote+'/test-scene-lux '+str(front)+' '+remote+'/'+inp.name+' '+remote+'/'+out.name);(P/('native-lux-'+name+'.log')).write_text(log)
 run('pull',remote+'/'+out.name,str(out));got=out.read_bytes()
 assert got==expected,(name,len(got),len(expected),next((i for i,(a,b)in enumerate(zip(got,expected))if a!=b),None))
 rows.append(dict(sensor=name,status='PASS',aperture_hundredths=aperture,cases=len(results),compared_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),samples=results))
 print('PASS',name,len(results),'original global AWB lux cases;',len(expected),'bit-identical bytes.',flush=True)
(P/'original-scene-lux-validation.json').write_text(json.dumps(dict(status='PASS',sensors=rows,photographs_saved=False,production_installed=False,scope='Original global AWB mean/lux subpath only; histogram recordings and explicit exposure software fixtures. Not full AEC/AWB or applied-frame optical equivalence.'),indent=2)+'\n')
