"""Original secondary Windows NVM parser, real owner's checksum-valid bytes."""
from pathlib import Path
import sys,json,hashlib,struct
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-resume-20261104/nvm'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from primary_runtime import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R1,UC_ARM_REG_PC,UC_ARM_REG_LR
class Front(Decoder):
 def __init__(self):
  super().__init__(R/'work/local-resources/extracted/windows-camera-dsp/qccamfrontsensor_secondarySMIApp8992.sys');self.logs=[]
  self.u.hook_add(UC_HOOK_CODE,self.log,begin=0x41f5c4,end=0x41f5c4)
 def log(self,u,a,n,x):
  self.logs.append(self.string(u.reg_read(UC_ARM_REG_R1)).decode('ascii',errors='replace'))
  u.reg_write(UC_ARM_REG_PC,u.reg_read(UC_ARM_REG_LR))
if __name__=='__main__':
 d=Front();raw=(P/'private/front-owner-nvm.bin').read_bytes();assert hashlib.sha256(raw).hexdigest()=='<SHA256>'
 # Resolve the actual config-pointer literal used at419346, not the rear
 # module's different global address. Only unknown bookkeeping version fields
 # are zero; they do not replace sensor-derived calibration.
 literal=((0x419346+4)&~3)+0x340;global_pointer=d.r32(literal);cfg=d.alloc(0x100);d.w32(global_pointer,cfg)
 source=d.alloc(len(raw));d.u.mem_write(source,raw)
 size=d.call(0x418b70,source,len(raw),budget=30000000);assert 188<=size<=8192,size
 out=d.alloc(size);guard=d.alloc(64);d.u.mem_write(guard,b'\xa7'*64)
 status=d.call(0x4192f4,out,source,len(raw),budget=30000000);assert status==0,status
 assert bytes(d.u.mem_read(guard,64))==b'\xa7'*64
 parsed=bytes(d.u.mem_read(out,size));assert struct.unpack_from('<I',parsed,0x98)[0]==0,'original decoder status'
 (P/'private/front-owner-parsed-nvm.bin').write_bytes(parsed)
 result=dict(status='PASS_ORIGINAL_SECONDARY_NVM_PARSER',raw_bytes=len(raw),raw_sha256=hashlib.sha256(raw).hexdigest(),parsed_bytes=size,parsed_sha256=hashlib.sha256(parsed).hexdigest(),original_parser='0x4192f4',size_calculator='0x418b70',unknown_version_fields=['0x8','0xa'],config_pointer=hex(global_pointer),guard_unchanged=True,logs=d.logs)
 (P/'front-owner-parser.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps({k:v for k,v in result.items() if k!='logs'},indent=2))
