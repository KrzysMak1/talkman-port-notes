"""Host-only numeric NVM parser experiment on the owner's checksum-valid OTP.

Only opaque output sensor-version fields unavailable outside driver setup are
zero in this fixture; they are explicitly excluded from calibrated output.
They are read at0x419332/338 before NVM parsing, not used as calibration input.
No driver entrypoint, bus call, firmware routine or Android installation.
"""
from pathlib import Path
import sys,json,hashlib,struct
P=Path(__file__).resolve().parent;ROOT=P.parents[2]
sys.path[:0]=[str(ROOT/'work/windows-rear-camera-20261030/pythonlib'),str(P)]
from primary_runtime import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3,UC_ARM_REG_PC,UC_ARM_REG_LR
class Nvm(Decoder):
 def __init__(self):
  super().__init__();self.logs=[]
  self.u.hook_add(UC_HOOK_CODE,self.log,begin=0x41f458,end=0x41f458)
 def log(self,u,a,n,_):
  try:s=self.string(u.reg_read(UC_ARM_REG_R1)).decode('ascii')
  except Exception:s='<opaque log>'
  self.logs.append(dict(message=s,args=[hex(u.reg_read(r)) for r in [UC_ARM_REG_R2,UC_ARM_REG_R3]]))
  # Skip the logging transport only, preserving argument registers.
  u.reg_write(UC_ARM_REG_PC,u.reg_read(UC_ARM_REG_LR))
if __name__=='__main__':
 d=Nvm();raw=(ROOT/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/proven/eaca-nvm-768bytes.bin').read_bytes();assert hashlib.sha256(raw).hexdigest()=='<SHA256>'
 cfg=d.alloc(0x100);d.w32(0x83b3ac,cfg) # Only two opaque version fields; no device/register objects.
 data=d.alloc(len(raw));d.u.mem_write(data,raw)
 size=d.call(0x418b50,data,len(raw));assert 188<=size<=8192,size
 out=d.alloc(size);guard=d.alloc(64);d.u.mem_write(guard,b'\xa7'*64)
 try:
  status=d.call(0x4192d4,out,data,len(raw),budget=30000000)
  assert bytes(d.u.mem_read(guard,64))==b'\xa7'*64,'parser exceeded original size result'
  blob=bytes(d.u.mem_read(out,size));(P/'original-parsed-nvm.bin').write_bytes(blob)
  result=dict(status=hex(status),source_sha256=hashlib.sha256(raw).hexdigest(),opaque_version_fields_excluded=['0x8','0xa'],original_parser='0x4192d4',output_bytes=len(blob),words=[hex(x) for x in struct.unpack('<47I',blob[:188])],original_size_calculator='0x418b50',output_sha256=hashlib.sha256(blob).hexdigest(),guard_unchanged=True,imports=dict(d.stats),logs=d.logs)
  (P/'original-nvm-parser-result.json').write_text(json.dumps(result,indent=2));print(json.dumps(result,indent=2))
 finally:(P/'original-nvm-parser-trace.json').write_text(json.dumps(d.logs,indent=2))
