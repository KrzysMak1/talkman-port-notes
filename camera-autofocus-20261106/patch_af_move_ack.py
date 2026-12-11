"""Fix actual native AF direct-DAC success acknowledgement, without ELF relayout.

Same 24-byte stack frame and unwind semantics. Two dummy register saves replace
the original 8-byte local allocation, making room to preserve callback result
before testing (DAC flag AND callback success). Relative motion is unchanged.
"""
from pathlib import Path
import hashlib,json,sys
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
from elftools.elf.elffile import ELFFile
source=R/'work/android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so'
if hashlib.sha256(source.read_bytes()).hexdigest()=='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f':
 source=P/'private/native-q3a-before-ack.so'
raw=bytearray(source.read_bytes())
assert hashlib.sha256(raw).hexdigest()=='0b6606ae3841022738ed86bed78db2cd2095092d9694f320b7e784c44890cbc7'
with source.open('rb') as f:
 e=ELFFile(f);segments=[s for s in e.iter_segments()if s['p_type']=='PT_LOAD']
def offset(va):
 s=next(s for s in segments if s['p_vaddr']<=va<s['p_vaddr']+s['p_filesz'])
 return s['p_offset']+va-s['p_vaddr']
changes=[(0x8434,bytes.fromhex('70b582b0'),bytes.fromhex('73b50d46')),
         (0x8440,bytes.fromhex('0d46'),bytes.fromhex('0840'))]
for va,old,new in changes:
 off=offset(va);assert raw[off:off+len(old)]==old,(hex(va),raw[off:off+len(old)].hex())
 raw[off:off+len(new)]=new
out=P/'libmmcamera2_q3a_core-ack-fixed.so';out.write_bytes(raw)
(P/'native-af-move-ack-patch.json').write_text(json.dumps({
 'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
 'patched_sha256':hashlib.sha256(raw).hexdigest(),
 'changes':[dict(address=hex(a),old=o.hex(),new=n.hex())for a,o,n in changes],
 'ELF_layout_unchanged':True,'stack_and_unwind_unchanged':True,
 'installed':False,'Windows_AF_replacement':False},indent=2)+'\n')
print(out)
