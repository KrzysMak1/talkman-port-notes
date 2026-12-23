from thumb import *
import struct,re
b,base=load(os.environ.get("BIN",src))
lines=open(sys.argv[1]).read().splitlines()
for a in sys.argv[2:]:
 if a.startswith('0x'): addrs=[int(a,16)]
 else:addrs=[m.start()+base for m in re.finditer(re.escape(a.encode()),b,re.I)]
 for p in addrs:
  print(hex(p),b[p-base:p-base+85].split(b'\0')[0])
  for i,s in enumerate(lines):
   if s.endswith('; '+hex(p)):print(s,lines[i+1],lines[i+2])
