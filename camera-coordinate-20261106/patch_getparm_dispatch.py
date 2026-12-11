"""Compatibility alias for a real GET query colliding with kernel session-ID14."""
import hashlib,json,pathlib,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
from elftools.elf.elffile import ELFFile
source=P/'private/oem-before.so';raw=bytearray(source.read_bytes())
with source.open('rb') as f:
 e=ELFFile(f)
 s=next(s for s in e.iter_segments() if s['p_type']=='PT_LOAD' and s['p_vaddr']<=0x622a<s['p_vaddr']+s['p_filesz'])
 offset=s['p_offset']+0x622a-s['p_vaddr']
assert raw[offset:offset+2]==bytes.fromhex('0e24') # GET branch: movs r4,#14
# Only private GET dispatch changes. SET14, stream GET19, querycap GET7 stay intact.
assert raw[0x60ee:0x60ee+2]==bytes.fromhex('0e21') # native segments offset==VA here
raw[offset:offset+2]=bytes.fromhex('1424') # GET alias20
dest=P/'liboemcamera-getparm.so';dest.write_bytes(raw)
report=dict(before_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),after_sha256=hashlib.sha256(raw).hexdigest(),native_get_compare='0x622a',file_offset=offset,before='0e24',after='1424',kernel_session_query=14,private_GET_alias=20,real_measurements_only=True,installed=False)
(P/'getparm-dispatch-patch.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
