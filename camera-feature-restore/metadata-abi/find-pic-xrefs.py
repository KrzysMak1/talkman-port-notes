import re,struct
from pathlib import Path
name='work/android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_stats_modules.so'
b=Path(name).read_bytes()
raw=Path('work/camera-feature-restore/metadata-abi/stats-thumb.txt').read_text().splitlines()
lines=[]
for line in raw:
 m=re.match(r'\s*([0-9a-f]+):\s+(\S+)\s+(.+)',line)
 if m:lines.append((int(m[1],16),m[2],m[3]))
for i,(pc,op,args) in enumerate(lines):
 if not op.startswith('ldr') or '[pc,' not in args:continue
 reg=args.split(',')[0]
 m=re.search('@ (0x[0-9a-f]+)',args)
 if not m:continue
 lit=int(m[1],16)
 if lit+4>len(b):continue
 val=struct.unpack_from('<i',b,lit)[0]
 for pc2,op2,args2 in lines[i+1:i+18]:
  if op2 in ['add','add.w'] and (args2.split('@')[0].strip() in [reg+', pc',reg+', '+reg+', pc']):
   addr=pc2+4+val
   if 0<=addr<len(b):
    st=b[addr:addr+180].split(b'\0')[0]
    if any(n in st for n in [b'aec_port_send_aec_info_to_metadata',b'aec_port_pack_exif_info']):
     print(hex(pc),hex(pc2),hex(addr),st.decode(errors='replace'))
   break
