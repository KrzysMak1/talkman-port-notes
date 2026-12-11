"""Execute unchanged NokiaElfsPlugIn hardware-info construction offline.
All supported platform branches are enumerated: no hardware access, no fixture
is sent to a production HAL. This establishes invariant original constants.
"""
import pathlib,sys,struct,json,contextlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path[:0]=[str(R/'work/camera-resume-20261104/nvm'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from owner_color_oracle import Owner
from unicorn.arm_const import UC_ARM_REG_R0,UC_ARM_REG_R4,UC_ARM_REG_SP
with(P/'factory-hardware-construction.log').open('w')as l,contextlib.redirect_stdout(l):d=Owner();d.load()
rows=[]
for platform in [12,15,16,20,21,23]:
 block=d.alloc(4096);stack=block+2048;owner=d.alloc(32)
 d.u.reg_write(UC_ARM_REG_SP,stack);d.u.reg_write(UC_ARM_REG_R0,platform);d.u.reg_write(UC_ARM_REG_R4,owner)
 d.u.emu_start(0x53883b,0x5388de,count=1000)
 raw=bytes(d.u.mem_read(stack+0x60,40));wb,pre,dg,post=struct.unpack_from('<4f',raw,12)
 assert raw[9]==0 and abs(dg-3.99)<1e-6
 rows.append(dict(original_platform_enum=platform,hardware_info=raw.hex(),AWB_max_gain=wb,pre_gain=pre,AEC_max_ISP_gain=dg,post_gain=post,rolloff_h=struct.unpack_from('<I',raw,28)[0],rolloff_v=struct.unpack_from('<I',raw,32)[0],actual_device_platform_selected=False))
(P/'original-factory-hardware-invariants.json').write_text(json.dumps(dict(status='PASS',original_code_start='0x53883a',original_code_end='0x5388de',AEC_gain_cap_float32='295c7f40',AEC_gain_cap_Q8=1021,flags_byte9=0,all_supported_platforms=rows,hardware_access=False,actual_device_platform_selected=False),indent=2)+'\n');print('PASS original hardware AEC cap3.99 (Q8=1021), flag9=0 invariant across all6 supported branches; device platform mapping not assumed')
