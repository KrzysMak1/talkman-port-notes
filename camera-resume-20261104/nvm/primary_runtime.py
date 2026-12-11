#!/usr/bin/env python3
"""Run only the original stock DCC decoder in an ARM emulator on the host.
No device I/O, Windows kernel, firmware execution or Android installation.
Kernel heap/string functions are bounded local emulation stubs; other imports abort.
"""
from pathlib import Path
import sys,struct,json,hashlib,collections,time,re,os
ROOT=Path(os.environ.get('LUMIA_WORKSPACE',str(Path(__file__).resolve().parents[3])));HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'pythonlib'))
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
import pefile,unicorn
from unicorn import Uc,UC_ARCH_ARM,UC_MODE_THUMB,UC_HOOK_CODE,UC_HOOK_MEM_INVALID,UC_HOOK_BLOCK,UcError
from unicorn.arm_const import *
class Decoder:
 def __init__(self,image=None):
  self.pe=pefile.PE(str(image or ROOT/'work/local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys'));self.base=self.pe.OPTIONAL_HEADER.ImageBase
  self.u=Uc(UC_ARCH_ARM,UC_MODE_THUMB);self.u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
  n=(self.pe.OPTIONAL_HEADER.SizeOfImage+4095)&~4095;self.u.mem_map(self.base,n);self.u.mem_write(self.base,self.pe.get_memory_mapped_image())
  self.heap=0x10000000;self.limit=0x14000000;self.u.mem_map(self.heap,self.limit-self.heap)
  self.stack=0x20000000;self.u.mem_map(self.stack,0x100000);self.stop=0x30000000;self.u.mem_map(self.stop,4096)
  self.stub=0x38000000;self.u.mem_map(self.stub,0x10000);self.imports={};self.stats=collections.Counter();self.allocs=[];self.blocks=collections.deque(maxlen=30)
  for module in self.pe.DIRECTORY_ENTRY_IMPORT:
   for item in module.imports:
    addr=self.stub+len(self.imports)*16;name=item.name.decode() if item.name else str(item.ordinal)
    self.imports[addr]=name;self.u.mem_write(addr,b'\x70\x47');self.w32(item.address,addr|1)
  self.u.hook_add(UC_HOOK_CODE,self._import,begin=self.stub,end=self.stub+0xffff)
  self.u.hook_add(UC_HOOK_MEM_INVALID,self._invalid)
  self.u.hook_add(UC_HOOK_BLOCK,lambda u,a,n,x:self.blocks.append(a))
  self.u.reg_write(UC_ARM_REG_C1_C0_2,0xf00000);self.u.reg_write(UC_ARM_REG_FPEXC,0x40000000)
 def alloc(self,n):
  if not 0<n<0x2000000:raise RuntimeError('Unreasonable emulated allocation '+str(n))
  p=self.heap;self.heap=(p+n+15)&~15
  if self.heap>=self.limit:raise RuntimeError('Emulated heap budget exceeded')
  self.allocs.append((p,n));return p
 def w32(self,p,v):self.u.mem_write(p,struct.pack('<I',v&0xffffffff))
 def r32(self,p):return struct.unpack('<I',self.u.mem_read(p,4))[0]
 def _invalid(self,u,access,address,size,value,_):
  raise RuntimeError(f'Unmapped access={access} address={address:x} size={size} pc={u.reg_read(UC_ARM_REG_PC):x} lr={u.reg_read(UC_ARM_REG_LR):x} blocks={[hex(x) for x in self.blocks]}')
 def string(self,p,maxlen=65536):
  if not p:return b''
  out=bytearray()
  for i in range(maxlen):
   b=self.u.mem_read(p+i,1)[0]
   if b==0:return bytes(out)
   out.append(b)
  raise RuntimeError('Unterminated emulated string')
 def _import(self,u,address,size,_):
  name=self.imports[address];self.stats[name]+=1;r=[u.reg_read(x) for x in [UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3]]
  if name=='ExAllocatePoolWithTag':value=self.alloc(r[1])
  elif name in ['ExFreePool','ExFreePoolWithTag','DbgPrintEx','vDbgPrintEx','vDbgPrintExWithPrefix','EtwWrite','EtwRegister']:value=0
  elif name=='memcpy_s':
   if r[3]>r[1] or r[3]>0x2000000:raise RuntimeError('Invalid memcpy_s request')
   if r[3]:u.mem_write(r[0],bytes(u.mem_read(r[2],r[3])))
   value=0
  elif name in ['strlen','strnlen']:value=len(self.string(r[0],r[1] if name=='strnlen' else 65536))
  elif name in ['strcmp','strncmp']:
   a=self.string(r[0]);b=self.string(r[1]);n=r[2] if name=='strncmp' else max(len(a),len(b))+1;a=a[:n];b=b[:n];value=(a>b)-(a<b)
  elif name in ['vsprintf_s','_vsnprintf']:
   fmt=self.string(r[2]).decode('ascii');arg=r[3];pieces=[];last=0
   for m in re.finditer(r'%(%|(?:0?[0-9]*)(?:[diuxXs]))',fmt):
    pieces.append(fmt[last:m.start()]);spec=m[1]
    if spec=='%':pieces.append('%')
    else:
     v=self.r32(arg);arg+=4;c=spec[-1];width=int(spec[:-1] or 0)
     if c=='s':text=self.string(v).decode('ascii')
     elif c in 'di':text=str(v if v<0x80000000 else v-0x100000000)
     elif c=='u':text=str(v)
     else:text=format(v,'x' if c=='x' else 'X')
     pieces.append(text.rjust(width,'0' if spec.startswith('0') else ' '))
    last=m.end()
   pieces.append(fmt[last:]);rendered=''.join(pieces)
   if '%' in rendered:raise RuntimeError('Unimplemented printf format '+fmt)
   data=rendered.encode('ascii')
   if len(data)>=r[1]:raise RuntimeError('Printf capacity')
   u.mem_write(r[0],data+b'\0');value=len(data)
  elif name=='isxdigit':value=int(chr(r[0]&255) in '0123456789abcdefABCDEF')
  elif name in ['strcpy_s','strncpy_s','strncpy']:
   dst=r[0];src=r[2] if name.endswith('_s') else r[1];data=self.string(src);capacity=r[1] if name.endswith('_s') else r[2]
   if name=='strncpy_s':data=data[:r[3]]
   if name=='strncpy':data=data[:capacity].ljust(capacity,b'\0')
   else:
    if len(data)>=capacity:raise RuntimeError('String capacity overflow')
    data+=b'\0'
   u.mem_write(dst,data);value=0 if name.endswith('_s') else dst
  else:raise RuntimeError(f'Unsupported original decoder import {name} args={[hex(x) for x in r]} lr={u.reg_read(UC_ARM_REG_LR):x}')
  u.reg_write(UC_ARM_REG_R0,value&0xffffffff)
 def call(self,address,*args,budget=10000000):
  u=self.u;u.reg_write(UC_ARM_REG_SP,self.stack+0xff000);u.reg_write(UC_ARM_REG_LR,self.stop|1)
  for reg,value in zip([UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3],args[:4]):u.reg_write(reg,value)
  for i,v in enumerate(args[4:]):self.w32(self.stack+0xff000+i*4,v)
  started=time.monotonic();u.emu_start(address|1,self.stop,count=budget)
  if u.reg_read(UC_ARM_REG_PC)!=self.stop:raise RuntimeError('Original decoder instruction budget exhausted')
  return u.reg_read(UC_ARM_REG_R0)
 def parse(self,profile):
  raw=(ROOT/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/dcc-blocks/0AEACA05'/profile).read_bytes();buffer=self.alloc(len(raw));self.u.mem_write(buffer,raw)
  obj=self.alloc(0x75c);result=self.call(0x465eb4,obj,6);assert result==obj
  status=self.call(0x4d0814,obj,buffer,len(raw),obj)
  return obj,status,raw
