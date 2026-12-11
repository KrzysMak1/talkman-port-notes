"""Original full WB + gain-dependent color at1x/8x/32x rear,1x/8x/16x front.
Recorded BG/HIST with explicit SOFTWARE exposure/gain inputs. No hardware.
"""
import pathlib,sys,contextlib,json,struct,subprocess,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'));from aec_oracle import AEC
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-wb-consumers-20261107';rows=[]
def run(*args):return subprocess.run(A+list(args),check=True,capture_output=True,text=True,timeout=35).stdout
for front in [0,1]:
 label='front'if front else'rear'
 with(P/f'gain-color-{label}-construction.log').open('w')as stream,contextlib.redirect_stdout(stream):a=AEC(front)
 d=a.d;core=d.call(0x48f844,a.t+4,0,0);assert core;ae=d.alloc(32);mode=d.alloc(32);requests=b'';expected=b'';samples=[]
 for file in sorted((R/f'work/camera-awb-solver-20261107/private/completed-{label}-late').glob('*-bg.bin'))[:2]:
  for ag,dg in [(256,256),(2048,256),(4096,256)if front else(2048,1024)]:
   result=a.process(file.read_bytes(),file.with_name(file.name.replace('-bg','-hist')).read_bytes(),cap=256,exposure_us=33333,analog=ag,digital=dg)
   raw=bytes.fromhex(result['AWB']['raw']);cct=struct.unpack_from('<I',raw,24)[0];d.w32(a.results+0x1974,cct);wb=bytes(d.u.mem_read(a.results+0x1974,92));d.w32(ae+4,dg);d.w32(ae+8,ag)
   for still in [0,1]:
    d.w32(mode+4,2 if still else 0);d.call(0x48fef8,core,ae,0,a.results+0x1974,mode);out=d.call(0x490204,core);matrix=bytes(d.u.mem_read(out+44,36));desat=d.r32(core+0x2b8);seq=len(samples)+1;magic=0x32534343 if still else 0x32564343
    requests+=struct.pack('<4I',magic,seq,ag,dg)+raw;expected+=struct.pack('<3I',magic,seq,0)+matrix+struct.pack('<I',desat)+wb
    samples.append(dict(source=file.name,exposure_fixture_us=33333,analog_q8=ag,digital_q8=dg,still=still,CCT=cct,AWB=raw.hex(),original_WB92=wb.hex(),matrix=list(struct.unpack('<9i',matrix)),desaturation=desat))
 q=P/f'private/color-gain-{label}-requests.bin';q.write_bytes(requests);run('push',str(q),remote+'/'+q.name)
 (P/f'color-gain-{label}.log').write_text(run('shell',remote+'/test_original_color '+str(front)+' '+remote+'/'+q.name+' '+remote+'/color-gain-'+label+'-output.bin'))
 out=P/f'private/color-gain-{label}-native.bin';run('pull',remote+'/color-gain-'+label+'-output.bin',str(out));(P/f'private/color-gain-{label}-expected.bin').write_bytes(expected)
 got=out.read_bytes();assert len(got)==len(expected);unused_flags=[]
 for i in range(len(expected)//144):
  actual=got[i*144:(i+1)*144];want=expected[i*144:(i+1)*144]
  # Original48fef8 never reads WB+0x44 (CResults19b8), an AWB-written
  # metadata byte, nor passes it to either original color subroutine.
  # Preserve the true reference and explicitly record this unbound flag.
  # Every output byte and every other reconstructed WB byte must match.
  assert actual[:120]==want[:120]and actual[124:]==want[124:],(label,i)
  af,ef=struct.unpack_from('<I',actual,120)[0],struct.unpack_from('<I',want,120)[0]
  assert af==0 and ef in(0,1)
  if af!=ef:unused_flags.append(dict(case=i,native_default=af,original_AWB_metadata_flag=ef,consumed_by_original_color=False))
 rows.append(dict(sensor=label,status='PASS',cases=len(samples),bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),samples=samples,unbound_unconsumed_metadata_flags=unused_flags));print('PASS original full-WB gain dependent color',label,len(samples),'exact full matrix/desaturation results; consumed WB bytes exact',flush=True)
(P/'original-full-WB-color-gains.json').write_text(json.dumps(dict(status='PASS',sensors=rows,hardware_access=False,production=False,scope='Unmodified original full WB/CResults/CCM, explicit exposure and gain software fixtures on recorded real statistics.'),indent=2)+'\n')
