"""Index original ARM user-pipeline references, including MOVW/MOVT addresses."""
from pathlib import Path
import sys,struct,json,re
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
import pefile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
for name in ['Icaros.dll','LumiaDeviceMFT.dll']:
 source=P/'windows-user-pipeline'/name;pe=pefile.PE(str(source));base=pe.OPTIONAL_HEADER.ImageBase;data=pe.get_memory_mapped_image()
 fs=[]
 for s in pe.sections:
  if s.Name.rstrip(b'\0')!=b'.pdata':continue
  raw=s.get_data()
  for off in range(0,len(raw)-7,8):
   start,u=struct.unpack_from('<II',raw,off);start&=~1;flag=u&3
   if not start or not u:continue
   if flag in [1,2]:length=((u>>2)&0x7ff)*2
   elif flag==0:length=(struct.unpack('<I',pe.get_data(u,4))[0]&0x3ffff)*2
   else:continue
   if length and start+length<=len(data):fs.append(dict(start=base+start,end=base+start+length))
 md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);md.skipdata=True;rows=[]
 for f in fs:
  values={};refs=[]
  for i in md.disasm(data[f['start']-base:f['end']-base],f['start']):
   v=0
   if i.mnemonic in ['movw','movt']:
    reg,imm=i.op_str.split(', #');imm=int(imm,0)
    if i.mnemonic=='movw':values[reg]=imm
    elif reg in values:v=(imm<<16)|values.pop(reg)
   elif i.mnemonic.startswith('ldr')and'[pc, #'in i.op_str:
    try:
     imm=int(i.op_str.split('[pc, #')[1].split(']')[0],0);ptr=((i.address+4)&~3)+imm;v=struct.unpack_from('<I',data,ptr-base)[0]
    except(ValueError,IndexError):pass
   if base<=v<base+len(data):
    raw=data[v-base:v-base+600].split(b'\0')[0]
    if len(raw)>=5 and all(32<=x<127 for x in raw):
     text=raw.decode()
     if re.search(r'gamma|autotun|GetBlockConfig|imgalg|CDCC|noise|denois|sharpen|resampl|PureView|RichCapture|DynamicFlash|Living|MultiFrame|Tuning|PipeConfig|ARCEngine|ProcessImage',text,re.I):refs.append(dict(instruction=hex(i.address),target=hex(v),text=text))
  if refs:rows.append(dict(start=hex(f['start']),end=hex(f['end']),references=refs))
 out=P/'windows-user-pipeline'/(name+'.xrefs.json');out.write_text(json.dumps(rows,indent=2)+'\n')
 (P/'windows-user-pipeline'/(name+'.functions.json')).write_text(json.dumps(fs,indent=2)+'\n')
 print(name,len(fs),'original function ranges;',len(rows),'relevant functions')
 for f in rows:
  keep=[r['text']for r in f['references']if re.search(r'Autotun|Gamma::|GenerateGamma|GammaLutTo',r['text'])]
  if keep:print(f['start'],keep[:5])
