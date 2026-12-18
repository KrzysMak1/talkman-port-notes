from pathlib import Path
import capstone,sys
data=(Path(__file__).resolve().parents[5]/'android-19/out/target/product/talkman/vendor/etc/camera/windows-icaros-mapped.bin').read_bytes()
dis=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
for pair in sys.argv[1:]:
 a,b=(int(v,16) for v in pair.split('-'))
 last={}
 for ins in dis.disasm(data[a-0x10000000:b-0x10000000],a):
  ref=''
  if ins.mnemonic=='movw':last[ins.op_str.split(',')[0]]=int(ins.op_str.split('#')[1],0)
  if ins.mnemonic=='movt' and ins.op_str.split(',')[0] in last:
   t=(int(ins.op_str.split('#')[1],0)<<16)+last[ins.op_str.split(',')[0]]-0x10000000
   if 0x240000<t<len(data):ref=data[t:t+90].split(b'\0')[0].decode('ascii','replace')
  print(f'{ins.address:08x} {ins.mnemonic:8} {ins.op_str:32} {ref}')
