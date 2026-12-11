"""Use the real parsed per-unit NVM in the original Windows tuning converter."""
from pathlib import Path
import sys,json,struct,hashlib
P=Path(__file__).resolve().parent;ROOT=P.parents[2]
sys.path[:0]=[str(ROOT/'work/windows-rear-camera-20261030/pythonlib'),str(ROOT/'work/windows-rear-camera-20261030/parser-port'),str(ROOT/'work/image-tuning-port-20261031')]
from color_math_oracle import WindowsColorMath
class Owner(WindowsColorMath):
 def convert(self,kind=6):
  self.load();raw=(P/'original-parsed-nvm.bin').read_bytes();assert len(raw)==1932 and hashlib.sha256(raw).hexdigest()=='<SHA256>'
  if hasattr(self,'opaque_version'):
   raw=bytearray(raw);struct.pack_into('<I',raw,8,self.opaque_version);raw=bytes(raw)
  nvm=self.alloc(len(raw));self.u.mem_write(nvm,raw)
  self.converted=self.call(0x482848,self.get(kind),self.get(0x21),nvm,0,0,budget=30000000);assert self.converted
  (P/(getattr(self,'output_label','owner')+'-converter-trace.json')).write_text(json.dumps(self.logs,indent=2));(P/(getattr(self,'output_label','owner')+'-converted.bin')).write_bytes(self.u.mem_read(self.converted,0x604));return self
if __name__=='__main__':
 o=Owner().prepare();rows=[];table=(ROOT/'work/image-tuning-port-20261031/windows-base-color.bin').read_bytes()
 for r,b in [(171,130),(256,256),(100,100),(128,200),(220,80)]:
  row=o.project(r,b);matrix=list(struct.unpack_from('<9i',table,64+((r-32)*481+b-32)*36));row['matches_default_base_table']=row['plain_words']==matrix;rows.append(row)
 (P/'owner-color-fixtures.json').write_text(json.dumps(rows,indent=2));print('PASS real per-unit NVM accepted by original CTuning converter. Base CCM matches default at',sum(r['matches_default_base_table'] for r in rows),'of',len(rows),'tested points')
