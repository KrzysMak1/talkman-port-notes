"""Original ARM vs independently emulated PE, using real measured histograms.

The compared path is global histogram normalization/analysis, not complete
Windows spatial metering, matched-frame AWB or optical camera parity.
"""
import hashlib, json, pathlib, struct, subprocess, sys

P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-resume-20261104/nvm'),str(R/'work/camera-lsc-20261105')]
from owner_color_oracle import Owner
from front_lsc_oracle import FrontLSC
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-calibration-20261106'
def run(args):return subprocess.run(args,check=True,capture_output=True,text=True,timeout=35).stdout
def f32(v):return struct.unpack('<f',struct.pack('<f',v))[0]
def oracle(front):
 d=FrontLSC() if front else Owner();d.load()
 nvm=(R/'work/camera-lsc-20261105/private/front-owner-parsed-nvm.bin' if front else R/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes()
 n=d.alloc(len(nvm));d.u.mem_write(n,nvm)
 t=d.call(0x482848,d.get(6),d.get(0x21),n,0,0,budget=30000000)
 d.hs=d.call(0x490ab4);d.ha=d.call(0x488524,t+4,0,0);d.hc=d.r32(d.ha+8)
 d.descriptor=d.alloc(0xc0);d.channels=[d.alloc(1024) for _ in range(4)]
 for off,val in [(0x94,1),(0x98,256),(0xb0,1)]:d.w32(d.descriptor+off,val)
 for off,ch in [(0x9c,0),(0xa4,2),(0xa8,3),(0xac,1)]:d.w32(d.descriptor+off,d.channels[ch])
 d.gains=d.alloc(6)
 return d
def frame(d,raw,red,blue):
 c=d.hc
 for ch in range(4):d.u.mem_write(d.channels[ch],raw[ch*1024:(ch+1)*1024])
 assert d.call(0x493a2c,d.hs,d.descriptor)==1
 cdfs=[]
 for i in range(3):
  a=d.r32(d.hs+0xd0+i*4);d.w32(c+0xec+i*4,a);cdfs.append(bytes(d.u.mem_read(a,1024)))
 d.u.mem_write(c+0xfc,struct.pack('<H',256))
 d.call(0x4ba768,red,blue,0,d.gains,d.gains+2,d.gains+4)
 d.u.mem_write(c+0x21c,struct.pack('<HH',1,1));d.u.mem_write(c+0x222,bytes(d.u.mem_read(d.gains,6)))
 counts=d.r32(c+0x378);globalcdf=d.r32(c+0x374)
 d.call(0x4ad930,counts,256,c+0x21c,c+0xec)
 values=struct.unpack('<256I',d.u.mem_read(counts,1024));s=0;cdf=[]
 for v in values:s+=v;cdf.append(s)
 combined=struct.pack('<256I',*cdf);d.u.mem_write(counts,combined);d.u.mem_write(globalcdf,combined)
 d.u.mem_write(c+0x4c+0xb8,b'\0');d.u.mem_write(c+0x4c+0xc4,b'\0')
 d.call(0x4ae0dc,c,c+0x2e8,c+0x448,c+0x2dc,c+0x374,c+0x4c,0,0,d.r32(d.r32(c+0x2d8)+8),budget=2000000)
 analysis=bytes(d.u.mem_read(c+0x51c,196));floats=struct.unpack_from('<35f',analysis)
 # Independently check the fields consumed by AF. Exact float32 mean plus
 # percentile interpolation must agree with actual original instructions.
 count=cdf[-1];mean=f32(f32(sum(i*v for i,v in enumerate(values))&0xffffffff)/f32(count))
 assert struct.pack('<f',max(1,mean))==analysis[24:28]
 medians=[]
 for fraction in [0.9932,0.9707,0.9,0.8,0.5,0.05]:
  target=int(f32(f32(count)*f32(fraction)));i=255
  while i and cdf[i]>=target:i-=1
  delta=1.0
  if cdf[i]<=target<=cdf[i+1] and cdf[i+1]>cdf[i]:delta=f32(f32(target-cdf[i])/f32(cdf[i+1]-cdf[i]))
  medians.append(max(1.0,f32(f32(i)+delta)))
 assert struct.pack('<6f',*medians)==analysis[:24]
 return struct.pack('<I',0)+analysis+b''.join(cdfs)+combined,dict(p9707=floats[1],p05=floats[5],mean=floats[6])

run(A+['push',str(P/'test-original-histogram'),remote+'/test-original-histogram'])
rows=[]
for front in [0,1]:
 name='front' if front else 'rear';d=oracle(front);data=b'';expected=b'';results=[]
 files=sorted((P/'private'/('histogram-'+name)).glob('hist-???.bin'))
 assert len(files)==16
 for file in files:
  raw=file.read_bytes();assert len(raw)==4096
  for red,blue in [(256,256),(158,114) if front else (171,130)]:
   data+=struct.pack('<II',red,blue)+raw
   result,metrics=frame(d,raw,red,blue);expected+=result
   results.append(dict(source=file.name,response_q8=[red,blue],**metrics))
 # Explicit software edge cases; these are never sent to the camera HAL.
 for label,positions,counts_per_bin in [('all-dark',[0],[400000]),('all-saturated',[255],[400000]),('large-count-normalization',[31,200],[10000000,9000000])]:
  channels=[]
  for ch in range(4):
   values=[0]*256
   for pos,count in zip(positions,counts_per_bin):values[pos]=count
   channels.append(struct.pack('<256I',*values))
  raw=b''.join(channels);data+=struct.pack('<II',256,256)+raw
  result,metrics=frame(d,raw,256,256);expected+=result
  results.append(dict(source='software-edge:'+label,response_q8=[256,256],**metrics))
 invalid=[]
 for label,red,blue,raw,status in [
  ('red-outside-domain',31,256,files[0].read_bytes(),1),
  ('blue-outside-domain',256,513,files[0].read_bytes(),1),
  ('missing-sensor-measurements',256,256,b'\0'*4096,3),
  ('invalid-bin-width',256,256,struct.pack('<I',0xffffffff)+files[0].read_bytes()[4:],2)]:
  data+=struct.pack('<II',red,blue)+raw;expected+=struct.pack('<I',status)+b'\0'*(4296-4)
  invalid.append(label)
 inp=P/'private'/('histogram-'+name+'-requests.bin');out=P/'private'/('histogram-'+name+'-native.bin')
 inp.write_bytes(data);run(A+['push',str(inp),remote+'/'+inp.name])
 log=run(A+['shell',f'{remote}/test-original-histogram {front} {remote}/{inp.name} {remote}/{out.name}'])
 (P/('original-histogram-'+name+'-native.log')).write_text(log)
 run(A+['pull',remote+'/'+out.name,str(out)])
 got=out.read_bytes();assert got==expected,(name,len(got),len(expected),next((i for i,(a,b) in enumerate(zip(got,expected)) if a!=b),None))
 rows.append(dict(sensor=name,measured_histograms=len(files),explicit_WB_fixtures=2,valid_frames=len(results),invalid_rejected=invalid,compared_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),status='PASS',samples=results))
 print('PASS',name,len(results),'original global histogram frames',len(expected),'bit-identical bytes',flush=True)
report=dict(scope='Exact original global Bayer histogram conversion, WB-dependent histogram projection, six histogram percentiles, mean and analysis/result structure. Not spatial/face metering, full AEC, matched-frame AWB, hardware focus or optical parity.',independent_scalar_checks=['six float32 percentile interpolations','float32 weighted mean'],production_installed=False,photographs_saved=False,sensors=rows)
(P/'original-global-histogram-native-vs-Unicorn.json').write_text(json.dumps(report,indent=2)+'\n')
