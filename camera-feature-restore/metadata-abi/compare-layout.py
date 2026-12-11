from pathlib import Path
import re,struct,json
b=Path('work/android/vendor/msft/talkman/proprietary/vendor/lib/liboemcamera.so').read_bytes()
lines=Path('work/camera-feature-restore/reference/parity-oem-get-pointer-thumb.txt').read_text().splitlines()
ins={}
for line in lines:
 m=re.match(r'\s*([0-9a-f]+):\s+(\S+)\s*(.*?)\s*(?:@.*)?$',line)
 if m: ins[int(m[1],16)]=(m[2],m[3].split('@')[0].strip())
addresses=sorted(ins);nextpc={a:addresses[i+1]for i,a in enumerate(addresses[:-1])}
def run(start):
 regs={'r0':0,'r1':0x10000000,'r2':0};pc=start;trace=[]
 for i in range(30):
  op,args=ins[pc];trace.append((hex(pc),op,args))
  if op=='bx':return regs['r0']-0x10000000,trace
  if op=='b':pc=int(args.split()[0],16);continue
  elif op in ('cmp','it','itt'):pass
  elif op in ('movw','movs','mov','movt'):
   dst,src=map(str.strip,args.split(','));v=int(src[1:],0) if src.startswith('#') else regs[src]
   regs[dst]=((v<<16)|(regs[dst]&65535)) if op=='movt' else v
  elif op in ('add.w','addne.w','addne','adds'):
   a=list(map(str.strip,args.split(',')))
   if len(a)==2:dst,src=a;regs[dst]+=regs[src]
   else:
    dst,src,val=a;regs[dst]=regs[src]+(int(val[1:],0) if val.startswith('#') else regs[val])
  else:raise RuntimeError((hex(pc),op,args))
  pc=nextpc[pc]
 raise RuntimeError(trace)
sizebase=0xd882+struct.unpack_from('<I',b,0xd888)[0]
fields=[]
for line in Path('work/camera-feature-restore/metadata-abi/layout.ll').read_text().splitlines():
 m=re.match('@field_(\w+) = .+?\[i32 (\d+), i32 (\d+), i32 (\d+)\]',line)
 if not m:continue
 name=m[1];idx,off,size=map(int,m.groups()[1:])
 target=0xce76+2*struct.unpack_from('<H',b,0xce76+idx*2)[0]
 try:donor,trace=run(target)
 except Exception as e:donor=None;trace=str(e)
 donorsize=struct.unpack_from('<I',b,sizebase+idx*4)[0]
 fields.append(dict(name=name,id=idx,hal_offset=off,donor_offset=donor,hal_size=size,donor_size=donorsize,match=off==donor and size==donorsize,donor_target=hex(target),trace=trace))
Path('work/camera-feature-restore/metadata-abi/field-comparison.json').write_text(json.dumps(fields,indent=2)+'\n')
for f in fields:
 if not f['match'] or 'AEC_INFO' in f['name'] or 'SENSOR_INFO' in f['name']:
  print(f['name'],'id',f['id'],'offset',hex(f['hal_offset']),hex(f['donor_offset']) if f['donor_offset'] is not None else f['trace'],'size',f['hal_size'],f['donor_size'])
print('fields',len(fields),'match',sum(f['match']for f in fields),'size_table',hex(sizebase))
