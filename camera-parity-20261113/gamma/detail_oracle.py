"""Original Icaros parser/parameter math, independent host execution.

DCC-only subset. No owner NVM, pixel processing, hardware or live-frame claim.
Original main-pipe producer101820e8 reads AEC.ExposureTimeUs and passes that
value unchanged from stack+d4 to the sharpening third input. Native default15ms.
"""
from pathlib import Path
import hashlib,json
from icaros_decoder import Icaros
P=Path(__file__).resolve().parent;R=P.parents[2]
GAINS=[(256,256),(512,256),(1024,256),(2048,256),(4096,256),(2048,512),(2048,1024),(2048,2048)]
EXPOSURES=[1000,15000,66666,1000000]
def main():
 rows=[]
 for profile in ['rear','front']:
  d=Icaros();d.bind_math_runtime();source=R/f'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{profile}.dcc';raw=source.read_bytes();buffer=d.alloc(len(raw));d.u.mem_write(buffer,raw)
  obj=d.alloc(0x70);d.call(0x100ce0b4,obj);assert d.call(0x100ce52c,obj,buffer,len(raw),0)==0
  out=d.alloc(256);parts=[];cases=[]
  for exposure in EXPOSURES:
   for ag,dg in GAINS:
    d.u.mem_write(out,b'\xa5'*256);assert d.call(0x100cebc4,obj,ag,dg,exposure,out)==0
    result=bytes(d.u.mem_read(out,256));assert result[7:]==b'\xa5'*249;parts.append(result[:7]);cases.append(dict(analog_q8=ag,digital_q8=dg,exposure_us=exposure,original_parameter_bytes=result[:7].hex()))
  noise=[]
  for ag,dg in GAINS:
   d.u.mem_write(out,b'\xa5'*256);assert d.call(0x100cee5c,obj,ag,dg,out)==0
   result=bytes(d.u.mem_read(out,256));assert result[1:]==b'\xa5'*255;parts.append(result[:1]);noise.append(dict(analog_q8=ag,digital_q8=dg,original_white_noise_parameter=result[0]))
  d.call(0x100ce120,obj);data=b''.join(parts);(P/f'{profile}-icaros-sharpen-expected.bin').write_bytes(data)
  rows.append(dict(profile=profile,cases=cases,white_noise_cases=noise,DCC_sha256=hashlib.sha256(raw).hexdigest(),parameter_sha256=hashlib.sha256(data).hexdigest(),imports=dict(d.stats),owner_NVM_supplied=False))
 result=dict(status='PASS_ORIGINAL_DCC_SHARPEN_NOISE_PARAMETER_MATH',sharpen_cases=64,white_noise_cases=16,bytes=464,sensors=rows,live_integration=False,full_NR_or_sharpening_parity=False)
 (P/'icaros-detail-original-oracle.json').write_text(json.dumps(result,indent=2)+'\n');print('PASS_ORIGINAL_DCC_SHARPEN_NOISE_80cases464bytes; owner NVM/pixel processing not claimed')
if __name__=='__main__':main()
