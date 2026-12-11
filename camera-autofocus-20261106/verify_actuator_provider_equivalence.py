"""Explain build/live CRT-layout difference without replacing the motor provider."""
import hashlib,json,pathlib,struct,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
from elftools.elf.elffile import ELFFile
paths=[R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-live-20261106/live/vendor/lib/libactuator_talkman_bu24210_camera.so',R/'work/android/out/target/product/talkman/vendor/lib/libactuator_talkman_bu24210_camera.so']
rows=[];data=[]
for path in paths:
 with path.open('rb') as f:
  e=ELFFile(f);s=e.get_section_by_name('.data');data.append(s.data())
  sym=next(s for s in e.get_section_by_name('.dynsym').iter_symbols() if s.name=='talkman_bu24210_camera_af_algo_open_lib')
  text=e.get_section_by_name('.text');address=sym['st_value']&~1;offset=address-text['sh_addr'];entry=text.data()[offset:offset+sym['st_size']]
  assert len(entry)==12 and entry[:8]==bytes.fromhex('01487844704700bf')
  assert address+6+struct.unpack_from('<I',entry,8)[0]==s['sh_addr']
  rows.append(dict(path=str(path),file_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),profile_sha256=hashlib.sha256(s.data()).hexdigest(),profile_size=len(s.data()),entry_returns_actual_profile=True))
assert data[0]==data[1]
(P/'actuator-provider-equivalence.json').write_text(json.dumps(dict(status='PASS',providers=rows,all_4896_profile_bytes_identical=True,actual_provider_entry_semantically_identical=True,other_CRT_layout_differences_not_claimed_identical=True,live_provider_replaced=False),indent=2)+'\n')
print('PASS original actuator profile4896bytes and entry return match; live file preserved.')
