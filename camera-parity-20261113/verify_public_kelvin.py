"""Actual public884-float mesh vs original PE, real observed CCT/gain inputs.
CCM public first row is also checked against actual full-original-WB delivery;
all nine coefficients have separate independent full-WB math fixtures.
"""
import pathlib,sys,re,json,struct,contextlib,math,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'work/camera-lsc-20261105'));from frame_oracle import FrameLSC;from front_lsc_oracle import FrontLSC
rows=[]
for camera in [0,1]:
 D=P;log=(P/'sessions'/f'kelvin-start-map-{camera}.log').read_text();line=next(x for x in log.splitlines()if'PUBLIC_CALIBRATION'in x);before=log[:log.index(line)];map_fnv=re.search(r'mapFnv=([0-9a-f]+)',line)[1]
 pubs=[re.search(r'PUBLISHED_STOCK_LSC sensor=(\d+) mapFnv=([0-9a-f]+) cct=(\d+) gainQ8=(\d+)',x)for x in before.splitlines()];pubs=[m for m in pubs if m and int(m[1])==camera and m[2]==map_fnv];assert pubs,(camera,'public map source not observed')
 cct,gain=map(int,pubs[-1].group(3,4));assert re.search(r'LSC_CCT_SOURCE sensor='+str(camera)+r' originalAWB=1 sourceCCT='+str(cct)+r' consumedCCT='+str(cct),before)
 with(P/f'kelvin-public-LSC-oracle-{camera}.log').open('w')as stream,contextlib.redirect_stdout(stream):oracle=(FrontLSC()if camera else FrameLSC()).prepare_frame(2592 if camera else 0,1944 if camera else 0)
 expected=oracle.frame(cct,gain);actual=(P/f'kelvin-public-lsc-{camera}.bin').read_bytes();assert len(actual)==884*4
 matched=None
 for green in [('Gr','Gb'),('Gb','Gr')]:
  vals=[]
  for i in range(221):vals.extend(expected['channels'][name]['values'][i]for name in ['R',*green,'B'])
  if struct.pack('<884f',*vals)==actual:matched=green;break
 assert matched,(camera,'public map differs from original full RAW calibration',cct,gain)
 reported=[int(a)/int(b)for a,b in re.findall(r'(-?\d+)/(\d+)',line.split(' gains=')[0])];assert len(reported)==9 and all(math.isfinite(x)and abs(x)<=8 for x in reported)
 assert all(abs(sum(reported[i:i+3])-1)<.03 for i in [0,3,6])
 candidates=[re.search(r'Windows base CCM consumed sensor=(\d+).*row0=([\d.-]+)/([\d.-]+)/([\d.-]+).*originalWB=1 AWBframe=(\d+)',x)for x in before.splitlines()];candidates=[m for m in candidates if m and int(m[1])==camera]
 matched_color=[m for m in candidates if all(abs(float(m[2+i])-reported[i])<=1/256+.000006 for i in range(3))];assert matched_color,(camera,'public CCM first row does not follow original full-WB computation')
 rows.append(dict(camera=camera,status='PASS',original_AWB_CCT=cct,actual_programmed_sensor_gain_q8=gain,public_LSC_float32_values_bit_identical=884,public_LSC_sha256=hashlib.sha256(actual).hexdigest(),public_green_plane_order=matched,public_CCM_first_row_matches_actual_original_full_WB_Q7=True,public_CCM_all9_finite_and_normalized=True,public_CCM=reported));print('PASS actual public Camera2 calibration',camera,'884 floats bit-identical to original Windows; CCM first row matches full-WB source',flush=True)
(P/'public-kelvin-calibration-verification.json').write_text(json.dumps(dict(status='PASS',cameras=rows,photos_saved=False,hardware_data='Actual public Camera2 metadata and actual observed original-CCT/sensor-gain inputs; no software fixture sent to production.',limitations='This proves transported spatial calibration for the observed inputs, not optical equality or exact applied sensor-frame timing. CCM first-row live check is distinct from independent all-nine-coefficient math fixtures.'),indent=2)+'\n')
