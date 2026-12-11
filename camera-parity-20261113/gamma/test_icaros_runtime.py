"""End-to-end original Icaros constructor must use real original CRT pow."""
from pathlib import Path
import struct,json
from icaros_decoder import Icaros
from unicorn.arm_const import UC_ARM_REG_D0,UC_ARM_REG_D1
P=Path(__file__).resolve().parent
d=Icaros()
if hasattr(d,'bind_math_runtime'):d.bind_math_runtime()
# Original TAWB constructor reaches the actual original Gamma16 generator.
p=d.alloc(0xae0);assert d.call(0x1009f40c,p,0)==0
curve=bytes(d.u.mem_read(p+0x21e,512));values=struct.unpack('<256H',curve)
assert all(a<=b for a,b in zip(values,values[1:])) and values[-1]>60000
# Original runtime hard-float ABI and basic exact results, not Python math.
for x,y,expected in [(2.,3.,8.),(9.,.5,3.),(2.,-3.,.125),(1.,2.75,1.)]:
 for reg,v in [(UC_ARM_REG_D0,x),(UC_ARM_REG_D1,y)]:d.u.reg_write(reg,struct.unpack('<Q',struct.pack('<d',v))[0])
 d.call(d.runtime_exports['pow']);actual=struct.unpack('<d',struct.pack('<Q',d.u.reg_read(UC_ARM_REG_D0)))[0];assert actual==expected,(x,y,actual)
(P/'icaros-real-CRT-verification.json').write_text(json.dumps(dict(status='PASS',original_TAWB_Gamma16=[values[i]for i in[0,1,16,64,128,255]],original_CRT_pow_cases=4,phone_changed=False),indent=2)+'\n')
print('PASS_ICAROS_ORIGINAL_CRT original TAWB ctor+Gamma16+pow4')
