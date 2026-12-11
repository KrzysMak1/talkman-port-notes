"""Recover original Qualcomm Windows statistics capabilities, no hardware I/O.

The actual phone reports SoC ID251. Execute the original ID->enum mapping and
the CIcarosDmftDriver_QC vtable+0x28 method. Translate only the fields copied by
original LumiaDeviceMFT10023ff4..10024028; preserve the original API ctor vtable.
These are initialization capabilities, NOT captured image statistics.
"""
from pathlib import Path
import sys,struct,json,hashlib
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/parser-port'))
from emulate_dcc import Decoder

def main():
 d=Decoder();d.w32(0x609fe4,1);d.w32(0x6164ec,251)
 assert d.call(0x4fb984)==20
 # Actual derived class vtable, not a guessed direct function.
 assert d.r32(0x5e4834+0x28)==0x42043d
 out=d.alloc(0x30);d.u.mem_write(out,b'\xa5'*0x30)
 assert d.call(d.r32(0x5e4834+0x28),0,out)==0
 raw=bytes(d.u.mem_read(out,0x30));assert raw[40:]==b'\xa5'*8
 raw=raw[:40];version,enabled=struct.unpack_from('<I',raw)[0],raw[4]
 assert version==1 and enabled==1
 words=struct.unpack('<10I',raw)
 stats=struct.pack('<I4B4H',0,words[2],int(raw[12]==1),words[4],words[5],*words[6:10])
 assert len(stats)==16 and struct.unpack('<4B4H',stats[4:])==(9,0,5,2,18,14,72,54)
 (P/'windows-msm8992-statistics-raw.bin').write_bytes(raw)
 (P/'windows-msm8992-statistics-api.bin').write_bytes(stats)
 assert d.r32(0x5e4834+0x24)==0x4203b1
 isp_out=d.alloc(0x30);d.u.mem_write(isp_out,b'\xa5'*0x30)
 assert d.call(d.r32(0x5e4834+0x24),0,isp_out)==0
 isp_raw=bytes(d.u.mem_read(isp_out,0x30));assert isp_raw[44:]==b'\xa5'*4
 isp_raw=isp_raw[:44];assert struct.unpack_from('<I',isp_raw)[0]==1 and isp_raw[4]==1
 isp=bytearray(40);kind=struct.unpack_from('<I',isp_raw,8)[0]
 struct.pack_into('<I',isp,4,kind if kind in [1,255]else 0)
 isp[8]=int(isp_raw[12]==1);isp[9]=int(isp_raw[13]==1)
 isp[12:28]=isp_raw[16:32];isp[28:40]=isp_raw[32:44]
 (P/'windows-msm8992-isp-raw.bin').write_bytes(isp_raw)
 (P/'windows-msm8992-isp-api.bin').write_bytes(isp)
 result=dict(status='PASS_ORIGINAL_WINDOWS_STATISTICS_CAPABILITIES',soc_id=251,soc_enum=20,
   original_producer='qccamcore8992.sys CIcarosDmftDriver_QC vtable5e4834+28 ->42043d',
   raw_metadata_words=list(words),api_fields_4_to_e=list(struct.unpack('<4B4H',stats[4:])),
   original_mft_copy_range='10023ff4..10024028',
   api_vtable_placeholder=0,api_ctor_preserves_actual_vtable=True,
   raw_sha256=hashlib.sha256(raw).hexdigest(),api_sha256=hashlib.sha256(stats).hexdigest(),
   isp_raw_words=list(struct.unpack('<11I',isp_raw)),isp_api_hex=isp.hex(),
   isp_original_producer='vtable5e4834+24 ->4203b1',isp_mft_copy_range='10023f5a..10023fb4',
   isp_raw_sha256=hashlib.sha256(isp_raw).hexdigest(),isp_api_sha256=hashlib.sha256(isp).hexdigest(),
   actual_pixel_statistics=False,live_camera_changed=False,full_parity=False)
 (P/'windows-msm8992-statistics-ABI.json').write_text(json.dumps(result,indent=2)+'\n')
 print(json.dumps(result,indent=2))
if __name__=='__main__':main()
