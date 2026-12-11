"""Trace original full AWB -> CResults -> original CCM, isolated PE only.
Recorded statistics plus explicit exposure/gain controls, never live actuation.
"""
import pathlib,sys,contextlib,json,struct
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'));from aec_oracle import AEC
rows=[]
for front in [0,1]:
 label='front'if front else'rear'
 with(P/f'color-{label}-construction.log').open('w')as log,contextlib.redirect_stdout(log):a=AEC(front)
 d=a.d;core=d.call(0x48f844,a.t+4,0,0);assert core;ae=d.alloc(32);mode=d.alloc(32);d.w32(ae+4,256);d.w32(ae+8,256)
 for file in sorted((R/f'work/camera-awb-solver-20261107/private/completed-{label}-late').glob('*-bg.bin')):
  result=a.process(file.read_bytes(),file.with_name(file.name.replace('-bg','-hist')).read_bytes(),cap=256,exposure_us=33333,analog=256,digital=256)
  raw=bytes.fromhex(result['AWB']['raw']);cct=struct.unpack_from('<I',raw,24)[0]
  # Exact observed original frame452432..45246a: CResults1974 receives
  # current AWB CCT; pointer to1974 is the actual WB argument to48fef8.
  d.w32(a.results+0x1974,cct)
  wb=bytes(d.u.mem_read(a.results+0x1974,92))
  for still in [0,1]:
   d.w32(mode+4,2 if still else 0);d.call(0x48fef8,core,ae,0,a.results+0x1974,mode);out=d.call(0x490204,core)
   full=bytes(d.u.mem_read(out+44,36));values=struct.unpack('<9i',full);sums=[sum(values[i:i+3])for i in [0,3,6]]
   assert all(16000<=x<=16800 for x in sums),sums
   rows.append(dict(sensor=label,source=file.name,still=still,CCT=cct,AWB_output=raw.hex(),original_CResults_WB=wb.hex(),matrix=list(values),desaturation=d.r32(core+0x2b8),row_sums=sums))
 print('PASS traced original AWB/CResults/CCM input',label,flush=True)
(P/'original-full-WB-color-inputs.json').write_text(json.dumps(dict(status='PASS',rows=rows,production=False,hardware_access=False,source_call='452442 copies CResults6d8(CCT) to1974;452464 passes CResults1974 to48fef8. CResults48efa4 maps original AWB output into remaining fields.'),indent=2)+'\n')
