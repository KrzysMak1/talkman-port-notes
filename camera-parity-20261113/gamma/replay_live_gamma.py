"""Independent original PE replay of real normalized gamma inputs and public DMI.

Read-only evidence; never sends data to a camera. Rejects missing sequence start,
gaps, malformed replies or unknown public curves instead of inventing samples.
"""
from pathlib import Path
import sys,struct,json,hashlib,collections
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/camera-lsc-20261105'))
from gamma_oracle import Gamma
def fnv(raw):
 value=2166136261
 for b in raw:value=((value^b)*16777619)&0xffffffff
 return value
class Replay:
 def __init__(self,profile):
  g=Gamma(bool(profile));self.g=g;d=self.d=g.d
  self.adapter=d.call(0x48bab8,g.tuning);assert self.adapter
  self.input=d.alloc(12);self.settings=d.alloc(0x3ac);d.call(0x48c71c,self.settings)
  self.out=d.alloc(0x30);self.raw=d.alloc(256);d.u.mem_write(self.out+0x10,struct.pack('<4I',0,256,8,self.raw))
  self.control=d.alloc(4);self.result=d.alloc(0xc10);self.ctx=d.alloc(0xb8);d.w32(self.ctx+0x48,self.result+0x60)
  self.block=d.alloc(0xc00);self.desc=d.alloc(0x100);d.u.mem_write(self.desc,struct.pack('<5I',1,0,0x1040001a,0x1050000e,0xc00));d.w32(self.desc+0x80,self.block)
  self.tables=d.alloc(1536);self.wrapper=d.alloc(8);self.state=d.alloc(0x5000);d.w32(self.wrapper+4,self.state)
 def frame(self,reply):
  d=self.d;words=struct.unpack_from('<9I',reply);ag,dg,flag,control=words[5:9];ev=struct.unpack_from('<f',reply,36)[0]
  assert words[0]==0x314d4757 and words[1]==1 and not words[4] and flag<=1 and control==0 and ev==0
  d.u.mem_write(self.input,struct.pack('<3I',flag,ag,dg));d.w32(self.control,control);d.u.mem_write(self.settings+0x150,struct.pack('<f',ev))
  d.call(0x48bba8,self.adapter,self.input,self.settings+0x140,self.out,self.control)
  byte=bytes(d.u.mem_read(self.raw,256));d.call(0x48f41c,0,self.out+0x10,self.result)
  assert d.call(0x4810f0,0,self.desc,0,self.ctx)==0
  block=bytes(d.u.mem_read(self.block,0xc00));vfe=b''.join(block[x:x+512]for x in [0,0x400,0x800])
  assert reply[40:296]==byte and reply[296:]==vfe,('original temporal curve mismatch',words[3])
  d.u.mem_write(self.tables,vfe);d.call(0x52c77c,self.wrapper,self.tables)
  packed=b''.join(bytes(d.u.mem_read(self.state+x,1024))for x in [0x1e18,0x1618,0x1a18])
  return packed
def public_records(path):
 raw=path.read_bytes();offset=0;records=[]
 while offset<len(raw):
  magic,stage,frame,ts,iso,et=struct.unpack_from('>IIqqIq',raw,offset);offset+=36;assert magic==0x47414d31
  channels=[]
  for c in range(3):
   n=struct.unpack_from('>I',raw,offset)[0];offset+=4;assert n==256
   pairs=struct.unpack_from('>'+str(n*2)+'f',raw,offset);offset+=n*8;values=[]
   for i in range(n):
    x,y=pairs[2*i:2*i+2];assert abs(x-i/255)<1e-7 and 0<=y<=1
    v=round(y*4095);assert abs(y-v/4095)<1e-7;values.append(v)
   channels.append(values)
  packed=b''.join(struct.pack('<I',v+(((values[i+1]if i<255 else 4096)-v)<<12))for values in channels for i,v in enumerate(values))
  records.append(dict(stage=stage,frame=frame,iso=iso,exposure_ns=et,packed=packed,fnv=f'{fnv(packed):08x}'))
 assert offset==len(raw)
 return records
def main():
 folder=Path(sys.argv[1]);files=list(folder.glob('gamma-solver-*.bin'));assert files
 groups=collections.defaultdict(list)
 for path in files:
  raw=path.read_bytes();assert len(raw)==1872
  h=struct.unpack_from('<10I',raw);assert h[:2]==(0x31434757,1) and h[2]in[0,1]and h[3]==1832 and h[9]==0
  groups[(h[2],h[4],h[5],h[6],h[7])].append((h[8],path,raw[40:]))
 expected={0:set(),1:set()};rows=[]
 for key,frames in sorted(groups.items()):
  frames.sort();assert [f[0]for f in frames]==list(range(1,len(frames)+1)),('missing fresh temporal sequence',key)
  engine=Replay(key[0]);digest=hashlib.sha256()
  for index,path,reply in frames:
   packed=engine.frame(reply);expected[key[0]].add(packed);digest.update(reply)
  rows.append(dict(connection=key,frames=len(frames),normalized_input_and_full_curve_original_PE_exact=True,reply_sha256=digest.hexdigest()))
 publics=[]
 for profile in [0,1]:
  records=public_records(folder/f'gamma-{profile}-original-replay-20261114.bin');assert len(records)>=90
  native=public_records(folder/f'gamma-{profile}-native-fixed-20261114.bin');native_payloads={r['packed']for r in native}
  matched=[r for r in records if r['packed']in expected[profile]]
  fallback=[r for r in records if r['packed']not in expected[profile]and r['packed']in native_payloads]
  unknown=[r for r in records if r['packed']not in expected[profile]and r['packed']not in native_payloads]
  assert not unknown,('unexplained public payloads',profile,[r['fnv']for r in unknown])
  publics.append(dict(profile=profile,total_public_frames=len(records),exact_original_DMI_matches=len(matched),verified_native_fallback_frames=[r['frame']for r in fallback],post_warmup_native_fallback_frames=[r['frame']for r in fallback if r in records[18:]],distinct_original_DMI_payloads=len(expected[profile]),physical_applied_frame_proven=False))
 all_original=all(not r['verified_native_fallback_frames']for r in publics)
 result=dict(status='PASS_REAL_INPUT_ORIGINAL_PE_AND_PUBLIC_DMI'if all_original else'PARTIAL_ORIGINAL_MATH_EXACT_WITH_NATIVE_FALLBACK',full_public_original_parity=all_original,connections=rows,public=publics,frames=sum(r['frames']for r in rows),compared_curve_bytes=sum(r['frames']for r in rows)*1792,one_to_one_scope='Original ordinary temporal gamma math with default control0/adjustment0 is exact for every captured real input; live guarded fallback and physical frame alignment remain OPEN. This does not close R01.')
 (folder/'original-PE-live-verification.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
 if '--require-all-original'in sys.argv and not all_original:raise SystemExit('FAIL_FULL_PUBLIC_GAMMA_PARITY: native fallback still observed')
if __name__=='__main__':main()
