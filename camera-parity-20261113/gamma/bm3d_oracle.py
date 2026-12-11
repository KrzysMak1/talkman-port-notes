"""Original BM3D full configuration math; explicit private fixtures only.

No pixel processing, live binding or owner NVM claim. Output is the full original
0x234-byte structure, including all real noise/PSD/level tables, without masking.
"""
from pathlib import Path
import json,hashlib
from detail_oracle import GAINS,EXPOSURES,R
from icaros_decoder import Icaros
P=Path(__file__).resolve().parent
def main():
 rows=[]
 for profile in ['rear','front']:
  d=Icaros();d.bind_math_runtime();raw=(R/f'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{profile}.dcc').read_bytes();p=d.alloc(len(raw));d.u.mem_write(p,raw);obj=d.alloc(0x70);d.call(0x100ce0b4,obj);assert d.call(0x100ce52c,obj,p,len(raw),0)==0
  out=d.alloc(0x400);parts=[];cases=[]
  for flag in [0,1]:
   for temperature in [-10,20,50]:
    for complexity in [0,1]:
     for g,(ag,dg)in enumerate(GAINS):
      d.u.mem_write(out,b'\xa5'*0x400);d.call(0x10181db8,out);isp=384 if g%2 else 256;exposure=EXPOSURES[g%4]
      status=d.call(0x100cf448,obj,exposure,ag,dg,isp,flag,temperature&0xffffffff,complexity,out);assert status==0
      result=bytes(d.u.mem_read(out,0x400));assert result[0x234:]==b'\xa5'*(0x400-0x234);parts.append(result[:0x234])
      cases.append(dict(analog_q8=ag,sensor_digital_q8=dg,isp_digital_q8=isp,exposure_us=exposure,original_boolean=flag,sensor_temperature=temperature,processing_complexity=complexity,original_bytes_sha256=hashlib.sha256(parts[-1]).hexdigest()))
  d.call(0x100ce120,obj);data=b''.join(parts);(P/f'{profile}-icaros-bm3d-expected.bin').write_bytes(data)
  rows.append(dict(profile=profile,cases=cases,bytes=len(data),sha256=hashlib.sha256(data).hexdigest(),imports=dict(d.stats)))
 result=dict(status='PASS_ORIGINAL_ICAROS_BM3D_CONFIG_MATH',cases=192,bytes=108288,sensors=rows,owner_NVM_supplied=False,pixels_processed=False,live_camera_changed=False,full_R02_parity=False)
 (P/'icaros-bm3d-original-oracle.json').write_text(json.dumps(result,indent=2)+'\n');print('PASS_ORIGINAL_ICAROS_BM3D_192cases108288bytes; no pixel/live/NVM parity claim')
if __name__=='__main__':main()
