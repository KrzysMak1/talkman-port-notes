from pathlib import Path
import struct,re,json
P=Path(__file__).resolve().parent;D=P/'private-shadow-21589';rows=[]
for profile,label in [(0,'rear'),(1,'front')]:
 log=(P/f'sessions/original-live-{label}.log').read_text()
 applied=[tuple(map(float,m))for m in re.findall(r'ORIGINAL_AEC_APPLIED profile='+str(profile)+r' sourceFrame=(\d+) nativeFrame=(\d+) targetUs=(\d+) lines=(\d+) gain=([0-9.]+) nativeISO=(\d+)',log)]
 assert applied
 data=(D/f'requests-{profile}.bin').read_bytes();matches=[]
 for n,off in enumerate(range(0,len(data),128760)):
  q=data[off:off+128760];limits=struct.unpack_from('<12I',q,48);p=struct.unpack_from('<4I6IQ',q,112)
  version,coarse,shift,fll,gv,requested,ag,dg,lines,reserved,stamp=p
  assert version==2 and gv==1 and not reserved and coarse==lines and shift==0 and fll>=lines+(9 if profile else 20)
  assert (coarse*limits[2]*1000000+limits[3]//2)//limits[3]==struct.unpack_from('<I',q,176)[0]
  targets=[]
  for source,native,us,target_lines,gain,iso in applied:
   assert int(target_lines)==int(us*limits[3]/(limits[2]*1000000)+.5)
   if target_lines!=lines:continue
   if not profile:
    if requested==int(gain*256+.5) and abs(ag*dg/65536.-gain)<.02*gain:targets.append((int(source),int(native)))
   else:
    code=int(256.-256./min(gain,16.))&~15;actual=65536//(256-code)
    if ag==actual and dg==256:targets.append((int(source),int(native)))
  if targets:matches.append(dict(statistics_frame=struct.unpack_from('<I',q,172)[0],actual_program_lines=lines,actual_register_AG_q8=ag,actual_register_DG_q8=dg,matching_original_publications=targets))
 assert len(matches)>=12,(profile,len(matches))
 public=[(float(e),int(i))for e,i in re.findall(r'MEASURED exposure_ms=([0-9.]+) iso=(\d+)',log)];assert public
 assert any(abs(ms-int(a[3])*limits[2]/limits[3]*1000)<.02 and iso==int(a[5])for ms,iso in public for a in applied)
 rows.append(dict(camera=profile,matching_real_register_programs=len(matches),public_camera1_exposure_and_ISO_follow_original=True,programs=matches))
 print('PASS_REAL_ORIGINAL_AEC_PROGRAM camera',profile,'matching programs',len(matches),flush=True)
(P/'real-sensor-program-verification.json').write_text(json.dumps(dict(status='PASS',cameras=rows,scope='Actual register PROGRAM construction and public readback. Not an I2C acknowledgement or exact exposure-applied-frame attribution.',photos_saved=False),indent=2)+'\n')
