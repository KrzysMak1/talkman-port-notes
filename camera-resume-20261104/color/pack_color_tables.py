"""Lossless row RLE of stock Windows CCM outputs. Every grid cell is checked."""
from pathlib import Path
import struct,json,hashlib
P=Path(__file__).resolve().parent;ROOT=P.parents[2]
def fnv(b):
 h=2166136261
 for x in b:h=((h^x)*16777619)&0xffffffff
 return h
rows=[]
for sensor,name,path in [(0,'rear',ROOT/'work/image-tuning-port-20261031/windows-base-color.bin'),(1,'front',P.parent/'front-color/windows-front-0-color.bin'),(0,'owner-rear',P.parent/'owner-color/windows-owner-rear-color.bin'),(1,'owner-front',ROOT/'work/camera-lsc-20261105/front-owner-color/windows-front-owner-color.bin')]:
 raw=path.read_bytes();h=list(struct.unpack_from('<16I',raw));assert h[:7]==[0x314d434c,1,32,512,481,9,14];assert fnv(raw[64:])==h[7]
 offsets=[];runs=[]
 for r in range(481):
  offsets.append(len(runs));start=r*481;last=raw[64+start*36:64+(start+1)*36]
  for b in range(1,482):
   matrix=raw[64+(start+b)*36:64+(start+b+1)*36] if b<481 else None
   if matrix!=last:
    runs.append(struct.pack('<HH',b-1,0)+last);last=matrix
 offsets.append(len(runs));payload=struct.pack('<482I',*offsets)+b''.join(runs)
 owner=h[10] if name.startswith('owner-') else 0
 otp=fnv((ROOT/('work/camera-lsc-20261105/private/front-owner-nvm.bin' if name=='owner-front' else '$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/proven/eaca-nvm-768bytes.bin')).read_bytes()) if owner else 0
 header=[0x324d434c,2,32,512,481,9,14,h[7],h[8],h[9],len(runs),fnv(payload),sensor,owner,otp,0x20002 if owner else 0]
 packed=struct.pack('<16I',*header)+payload
 decoded=bytearray()
 for r in range(481):
  previous=0
  for run in runs[offsets[r]:offsets[r+1]]:
   end=struct.unpack_from('<H',run)[0]+1
   assert previous<end<=481
   decoded.extend(run[4:]*(end-previous));previous=end
  assert previous==481
 assert decoded==raw[64:]
 out=P/('windows-'+name+'-color.lcm');out.write_bytes(packed)
 rows.append(dict(name=name,sensor=sensor,source_sha256=hashlib.sha256(raw).hexdigest(),packed_sha256=hashlib.sha256(packed).hexdigest(),source_bytes=len(raw),packed_bytes=len(packed),all_grid_cells_lossless=481*481,header=header))
(P/'packed-tables.json').write_text(json.dumps(rows,indent=2));print(json.dumps(rows,indent=2))

lines=['/* Generated from the independently verified original Windows table outputs. */','struct expected_color_table {const char *path;uint32_t bytes,raw_fnv,dcc_fnv,pe_fnv,runs,payload_fnv,sensor,nvm_fnv,otp_fnv,schema;};','static const struct expected_color_table expected_tables[]={']
for row in rows:
 h=row['header'];where='/data/vendor/camera/windows-'+row['name']+'-color.lcm' if row['name'].startswith('owner-') else '/vendor/etc/camera/windows-'+row['name']+'-color.lcm'
 fields=[row['packed_bytes'],h[7],h[8],h[9],h[10],h[11],h[12],h[13],h[14],h[15]]
 lines.append('{"'+where+'",'+','.join('0x%xu'%x for x in fields)+'},')
lines.append('};');(P/'color_table_identity.h').write_text('\n'.join(lines)+'\n')
