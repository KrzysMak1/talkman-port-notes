import pathlib,subprocess,json,struct,hashlib
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-wb-consumers-20261107';source=json.loads((P/'original-full-WB-color-inputs.json').read_text());rows=[]
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=35).stdout
run('shell','mkdir -p '+remote);run('push',str(P/'test_original_color'),remote+'/test_original_color');run('shell','chmod 0755 '+remote+'/test_original_color')
for front in [0,1]:
 label='front'if front else'rear';cases=[r for r in source['rows']if r['sensor']==label];requests=b'';expected=b''
 for seq,row in enumerate(cases,1):
  magic=0x32534343 if row['still']else 0x32564343
  requests+=struct.pack('<4I',magic,seq,256,256)+bytes.fromhex(row['AWB_output'])
  expected+=struct.pack('<3I9iI',magic,seq,0,*row['matrix'],row['desaturation'])+bytes.fromhex(row['original_CResults_WB'])
 q=P/f'private/color-{label}-requests.bin';q.write_bytes(requests);run('push',str(q),remote+'/'+q.name)
 (P/f'native-color-{label}.log').write_text(run('shell',remote+'/test_original_color '+str(front)+' '+remote+'/'+q.name+' '+remote+'/color-'+label+'-output.bin'))
 out=P/f'private/color-{label}-native.bin';run('pull',remote+'/color-'+label+'-output.bin',str(out));got=out.read_bytes();(P/f'private/color-{label}-expected.bin').write_bytes(expected)
 if got!=expected:
  print([(i,got[i],expected[i])for i in range(min(len(got),len(expected)))if got[i]!=expected[i]][:50]);raise AssertionError((label,len(got),len(expected)))
 rows.append(dict(status='PASS',sensor=label,cases=len(cases),bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest()));print('PASS original CResults-WB layout and full-WB color',label,len(cases),'fixtures',len(expected),'exact bytes',flush=True)
(P/'original-WB-color-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',sensors=rows,production=False,hardware_access=False,input_proof='Actual original frame452442/452464 + unmodified CResults48efa4 mappings. Entire92-byte WB block and resulting nine Q14 coefficients/desaturation match original execution, not the old approximate WB layout.'),indent=2)+'\n')
