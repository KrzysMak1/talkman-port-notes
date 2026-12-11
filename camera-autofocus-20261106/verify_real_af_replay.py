"""Compare the real Windows ARM AF on-device with independent ARM emulation.

Real BF and native completed lens positions are replayed. Other inputs use
explicit constructor defaults; motor commands are NEVER applied to the phone.
"""
import hashlib,json,pathlib,struct,sys
P=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(P))
from af_oracle import Autofocus
d=Autofocus().prepare_af().prepare_frame()
records=(P/'private/real-af-records.bin').read_bytes()
native=(P/'private/real-af-replay.bin').read_bytes()
record_size=16+0x3f10
assert len(records)%record_size==0
count=len(records)//record_size
assert len(native)==count*2048
rows=[]; original=bytearray()
for j in range(count):
 frame,index,physical,pixels=struct.unpack_from('<4I',records,j*record_size)
 bf=records[j*record_size+16:(j+1)*record_size]
 assert struct.unpack_from('<3I',bf)[:3]==(1,18,14)
 d.w32(d.statistics+0x29c,pixels);d.w32(d.statistics+0x2dc,physical)
 d.u.mem_write(d.statistics+0x2e0,b'\0')
 sums=[];fvs=[]
 for qcom in [0,2,3,1]:
  sums.append(bf[0x10+qcom*1008:0x10+(qcom+1)*1008])
  fvs.append(bf[0xfd0+qcom*2016:0xfd0+(qcom+1)*2016])
 for c in range(4):d.u.mem_write(d.sums[c],sums[c]);d.u.mem_write(d.fv[c],fvs[c])
 input=d.call(0x4943e8,d.statistics);s=d.r32(d.af+8)
 d.call(0x4b6318,s,input+4)
 normalized_sum=bytes(d.u.mem_read(d.r32(d.r32(s+4)+0x38),1008))
 normalized_fv=bytes(d.u.mem_read(d.r32(d.r32(s+8)+0x38),1008))
 expected_sum=struct.pack('<252I',*[((x+y)&0xffffffff)>>8 for x,y in zip(struct.unpack('<252I',sums[1]),struct.unpack('<252I',sums[2]))])
 expected_fv=struct.pack('<252I',*[(x+y)>>8&0xffffffff for x,y in zip(struct.unpack('<252Q',fvs[1]),struct.unpack('<252Q',fvs[2]))])
 assert normalized_sum==expected_sum and normalized_fv==expected_fv
 d.u.mem_write(d.control,bytes([int(frame>=31),0,0,0,0,0,0,0]))
 settings=d.call(0x48d610,d.settings)
 d.call(0x48b500,d.af,1,input,0,settings,d.ae,d.control,d.aec+0x194,budget=10000000)
 result=bytes(d.u.mem_read(d.af+0x7c,24));state,action,target,settle,_,_=struct.unpack('<6I',result)
 assert target==0xffffffff or 621<=target<=1481,(frame,target)
 row=struct.pack('<2I',frame,physical)+result+normalized_sum+normalized_fv
 assert len(row)==2048
 reference=native[j*2048:(j+1)*2048]
 assert row==reference,{'frame':frame,'first_difference':next(i for i,(a,b)in enumerate(zip(row,reference))if a!=b)}
 original+=row
 rows.append(dict(frame=frame,completed_physical_dac=physical,state=state,target=target,settle_ms=settle))
 print('MATCH_REAL_AF',frame,state,target,flush=True)
report={'status':'PASS','actual_BF_grid':[18,14], 'real_frames':count,
 'normalized_green_values_compared':count*252*2,
 'total_bytes_bit_identical':len(original), 'sha256':hashlib.sha256(original).hexdigest(),
 'motor_commands_applied':False, 'original_AF_installed_globally':False,
 'constructor_defaults_used':['AE histogram analysis/result block','AE auxiliary input','motion/posture','AFSettings default mode and ROI'],
 'optical_parity_verified':False,'rows':rows}
(P/'original-AF-real-input-native-vs-Unicorn.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items()if k!='rows'},indent=2))
