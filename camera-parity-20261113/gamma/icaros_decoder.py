"""Bounded host-only execution of original Icaros pure constructors/math.

Only standard memory/string runtime imports are supplied. Every unsupported
Windows API aborts instead of being reported as successful.
"""
from pathlib import Path
import sys,struct,collections,time,threading,os
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/parser-port'))
from emulate_dcc import Decoder
import pefile
from unicorn import Uc,UC_ARCH_ARM,UC_MODE_THUMB,UC_HOOK_CODE,UC_HOOK_MEM_INVALID,UC_HOOK_BLOCK
from unicorn.arm_const import *
class Icaros(Decoder):
 def __init__(self):
  self.pe=pefile.PE(str(P/'windows-user-pipeline/Icaros.dll'));self.base=self.pe.OPTIONAL_HEADER.ImageBase
  self.u=Uc(UC_ARCH_ARM,UC_MODE_THUMB);self.u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
  n=(self.pe.OPTIONAL_HEADER.SizeOfImage+4095)&~4095
  self.u.mem_map(self.base,n);self.u.mem_write(self.base,self.pe.get_memory_mapped_image())
  self.heap=0x18000000;self.limit=0x1c000000;self.u.mem_map(self.heap,self.limit-self.heap)
  self.stack=0x20000000;self.u.mem_map(self.stack,0x100000)
  self.stop=0x30000000;self.u.mem_map(self.stop,4096)
  self.stub=0x38000000;self.u.mem_map(self.stub,0x10000)
  self.imports={};self.stats=collections.Counter();self.allocs=[];self.blocks=collections.deque(maxlen=30)
  self.critical_sections={}
  self.events={};self.next_handle=0x50000000;self.last_error=0
  for module in self.pe.DIRECTORY_ENTRY_IMPORT:
   for item in module.imports:
    address=self.stub+len(self.imports)*16;name=item.name.decode()if item.name else'#'+str(item.ordinal)
    self.imports[address]=(module.dll.decode(),name);self.u.mem_write(address,b'\x70\x47');self.w32(item.address,address|1)
  self.u.hook_add(UC_HOOK_CODE,self._import,begin=self.stub,end=self.stub+0xffff)
  self.u.hook_add(UC_HOOK_MEM_INVALID,self._invalid)
  self.u.hook_add(UC_HOOK_BLOCK,lambda u,a,n,x:self.blocks.append(a))
  self.u.reg_write(UC_ARM_REG_C1_C0_2,0xf00000);self.u.reg_write(UC_ARM_REG_FPEXC,0x40000000)
 def bind_math_runtime(self,base=0x40000000):
  """Bind pure math imports to the recovered ORIGINAL ARM CRT, not host math.
  Unknown OS imports still abort. No DLL entrypoints or TLS init are faked.
  """
  import hashlib
  from pe_rebase import rebase_arm_pe
  source=P/'windows-user-pipeline/msvcr120.dll';raw=source.read_bytes()
  expected=__import__('json').loads((source.parent/'msvcr120-recovery.json').read_text())['sha256']
  if hashlib.sha256(raw).hexdigest()!=expected:raise ValueError('CRT identity changed')
  pe=pefile.PE(data=raw)
  if pe.OPTIONAL_HEADER.CheckSum!=pe.generate_checksum():raise ValueError('CRT checksum failed')
  self.u.mem_map(base,(pe.OPTIONAL_HEADER.SizeOfImage+4095)&~4095)
  self.u.mem_write(base,rebase_arm_pe(pe,base))
  for module in pe.DIRECTORY_ENTRY_IMPORT:
   for item in module.imports:
    address=self.stub+len(self.imports)*16;name=item.name.decode()if item.name else'#'+str(item.ordinal)
    if address>=self.stub+0x10000:raise ValueError('import stub limit')
    self.imports[address]=(module.dll.decode(),name);self.u.mem_write(address,b'\x70\x47')
    self.w32(base+item.address-pe.OPTIONAL_HEADER.ImageBase,address|1)
  self.runtime_exports={s.name.decode():base+s.address for s in pe.DIRECTORY_ENTRY_EXPORT.symbols if s.name}
  math={'pow','powf','exp','expf','log','logf','log10','sin','sinf','cos','cosf','atan2f','ceil','ceilf','floor','floorf','tanh','modff','_isnan','strcpy_s','strncpy_s','strcat_s','strstr','_itoa_s'}
  for module in self.pe.DIRECTORY_ENTRY_IMPORT:
   if module.dll.lower()!=b'msvcr120.dll':continue
   for item in module.imports:
    name=item.name.decode()if item.name else''
    if name in math:
     if name not in self.runtime_exports:raise ValueError('missing original math export '+name)
     self.w32(item.address,self.runtime_exports[name])
 def _import(self,u,address,size,arg):
  module,name=self.imports[address];self.stats[name]+=1
  r=[u.reg_read(x)for x in [UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3]]
  if name in ['malloc','_malloc_crt','??2@YAPAXI@Z']:
   value=self.alloc(r[0])
  elif name=='_calloc_crt':value=self.alloc(r[0]*r[1])
  elif name in ['free','??3@YAXPAX@Z']:value=0
  elif name=='memset':
   if r[2]>0x2000000:raise RuntimeError('Oversize memset')
   u.mem_write(r[0],bytes([r[1]&255])*r[2]);value=r[0]
  elif name in ['memcpy','memmove']:
   if r[2]>0x2000000:raise RuntimeError('Oversize copy')
   u.mem_write(r[0],bytes(u.mem_read(r[1],r[2])));value=r[0]
  elif name=='memcmp':
   a=bytes(u.mem_read(r[0],r[2]));b=bytes(u.mem_read(r[1],r[2]));value=(a>b)-(a<b)
  elif name in ['strlen','strnlen']:value=len(self.string(r[0],r[1] if name=='strnlen' else 65536))
  elif name in ['strcmp','strncmp']:
   a=self.string(r[0]);b=self.string(r[1]);n=r[2]if name=='strncmp'else max(len(a),len(b))+1;a=a[:n];b=b[:n];value=(a>b)-(a<b)
  elif name=='vsprintf_s':
   from dcc_key_format import format_dcc_key
   if not r[0]or not r[2]:raise ValueError('null private DCC format buffer')
   offset=0
   def next_argument():
    nonlocal offset
    v=self.r32(r[3]+offset);offset+=4;return v
   rendered=format_dcc_key(self.string(r[2]),next_argument,r[1]);u.mem_write(r[0],rendered+b'\0');value=len(rendered)
  elif name=='InitializeCriticalSection':
   if r[0]in self.critical_sections:raise RuntimeError('critical section initialized twice')
   self.critical_sections[r[0]]=dict(lock=threading.RLock(),depth=0,owner=None);value=0
  elif name in ['EnterCriticalSection','LeaveCriticalSection','DeleteCriticalSection']:
   c=self.critical_sections.get(r[0])
   if c is None:raise RuntimeError('uninitialized critical section')
   if name=='EnterCriticalSection':
    if not c['lock'].acquire(timeout=1):raise RuntimeError('critical section timeout')
    c['depth']+=1;c['owner']=threading.get_ident()
   elif name=='LeaveCriticalSection':
    if not c['depth']or c['owner']!=threading.get_ident():raise RuntimeError('critical section ownership')
    c['depth']-=1;c['lock'].release()
    if not c['depth']:c['owner']=None
   else:
    if c['depth']:raise RuntimeError('delete locked critical section')
    del self.critical_sections[r[0]]
   value=0
  elif name=='GetCurrentThreadId':value=threading.get_native_id()
  elif name=='GetCurrentProcessId':value=os.getpid()
  elif name=='CreateEventA':
   if r[0]or r[3]:raise RuntimeError('unsupported named/security event contract')
   value=self.next_handle;self.next_handle+=4
   self.events[value]=dict(condition=threading.Condition(),manual=bool(r[1]),signaled=bool(r[2]))
  elif name in ['SetEvent','ResetEvent']:
   event=self.events.get(r[0]);value=0
   if event is None:self.last_error=6
   else:
    with event['condition']:
     event['signaled']=name=='SetEvent'
     if event['signaled']:event['condition'].notify_all()if event['manual']else event['condition'].notify(1)
    value=1
  elif name=='WaitForSingleObject':
   event=self.events.get(r[0])
   if event is None:value=0xffffffff;self.last_error=6
   else:
    with event['condition']:
     if not event['signaled']and r[1]:
      if r[1]>1000:raise RuntimeError('host oracle wait bound; actual async dependency unresolved')
      event['condition'].wait_for(lambda:event['signaled'],timeout=r[1]/1000)
     value=0 if event['signaled']else 258
     if event['signaled']and not event['manual']:event['signaled']=False
  elif name=='CloseHandle':
   value=1 if r[0]in self.events else 0
   if value:del self.events[r[0]]
   else:self.last_error=6
  elif name=='GetLastError':value=self.last_error
  else:raise RuntimeError(f'Unsupported Icaros import {module}:{name} args={[hex(x)for x in r]} lr={u.reg_read(UC_ARM_REG_LR):x}')
  u.reg_write(UC_ARM_REG_R0,value&0xffffffff)
if __name__=='__main__':
 import json
 d=Icaros();out=d.alloc(4);status=d.call(0x101e33fc,out);obj=d.r32(out)
 assert status==0 and obj
 factory=d.alloc(4);d.w32(factory,0x102ebe0c);d.w32(obj+4,factory)
 print('ORIGINAL_AUTOTUNER_PROXY',hex(obj),'vtable',hex(d.r32(obj)))
 rows=[]
 for kind in [0x1100001,0x1100002,0x1100003]:
  item=d.alloc(4);status=d.call(0x101e2714,factory,0x1000001,kind,item)
  row=dict(type=hex(kind),status=hex(status),object=hex(d.r32(item)))
  if status==0 and d.r32(item):
   instance=d.r32(item);vt=d.r32(instance);row.update(vtable=hex(vt),methods=[hex(d.r32(vt+i))for i in range(0,0x20,4)])
  rows.append(row);print(row)
 (P/'icaros-autotuner-factory.json').write_text(json.dumps(dict(construct_status=0,types=rows,imports=dict(d.stats),no_phone_changes=True),indent=2)+'\n')
