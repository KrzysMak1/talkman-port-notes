"""Independent host execution to find the first original ARC buffer underrun.
No phone access. Original math/CRT; real bounded emulator stack and explicit
RAW fixture. Stops at the offending write, never treats feed-success as pixels.
"""
from pathlib import Path
import struct,time,datetime
from icaros_decoder import Icaros,R
from unicorn import UC_HOOK_CODE,UC_HOOK_MEM_WRITE
from unicorn.arm_const import *
P=Path(__file__).resolve().parent
class Arc(Icaros):
 def __init__(self):
  super().__init__();self.bind_math_runtime();self.semaphores={};self.guards={};self.watch=[]
  self.u.mem_write(0x10036154,b'\x70\x47')
  self.u.hook_add(UC_HOOK_CODE,self.stack_probe,begin=0x10036154,end=0x10036154)
 def stack_probe(self,u,address,size,arg):
  words=u.reg_read(UC_ARM_REG_R4);sp=u.reg_read(UC_ARM_REG_SP)
  if words>0xffffffff//4 or sp-words*4<self.stack:raise RuntimeError('actual emulated stack overflow')
  u.reg_write(UC_ARM_REG_R4,words*4);u.reg_write(UC_ARM_REG_R12,sp-words*4)
 def guard_alloc(self,size,alignment=4):
  base=self.alloc(size+alignment+32);p=(base+16+alignment-1)&~(alignment-1)
  self.u.mem_write(p-16,b'\xa6'*16);self.u.mem_write(p+size,b'\xd9'*16)
  caller=self.u.reg_read(UC_ARM_REG_LR);self.guards[p]=(size,caller)
  if caller==0x101afbcb:
   print('WATCH_ORIGINAL_BUFFER',hex(p),'size',size,flush=True)
   def bad(u,a,n,value,arg):
    raise RuntimeError(f'ORIGINAL_UNDERRUN writer={u.reg_read(UC_ARM_REG_PC):#x} lr={u.reg_read(UC_ARM_REG_LR):#x} offset={a-p} size={n} value={value:#x} buffer_bytes={size}')
   self.watch.append(self.u.hook_add(UC_HOOK_MEM_WRITE,bad,begin=p-16,end=p-1))
  return p
 def _import(self,u,address,size,arg):
  module,name=self.imports[address];regs=[UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3];r=[u.reg_read(x)for x in regs]
  if name in ['malloc','_malloc_crt','??2@YAPAXI@Z']:value=self.guard_alloc(r[0])
  elif name=='_calloc_crt':value=self.guard_alloc(r[0]*r[1]);u.mem_write(value,bytes(r[0]*r[1]))
  elif name=='_aligned_malloc':
   if not r[1]or r[1]&(r[1]-1):raise RuntimeError('bad alignment')
   value=self.guard_alloc(r[0],max(4,r[1]))
  elif name in ['free','??3@YAXPAX@Z','_aligned_free']:
   if r[0]:
    n,origin=self.guards[r[0]]
    if bytes(u.mem_read(r[0]-16,16))!=b'\xa6'*16 or bytes(u.mem_read(r[0]+n,16))!=b'\xd9'*16:raise RuntimeError(f'HOST_GUARD_CORRUPTED origin={origin:#x} caller={u.reg_read(UC_ARM_REG_LR):#x}')
   value=0
  elif name=='CreateSemaphoreExW':
   sp=u.reg_read(UC_ARM_REG_SP)
   if r[0]or r[3]or self.r32(sp)or self.r32(sp+4)!=0x100002 or r[1]>r[2]or not r[2]:raise RuntimeError('unsupported semaphore')
   value=self.next_handle;self.next_handle+=4;self.semaphores[value]=[r[1],r[2]]
  elif name=='ReleaseSemaphore':
   sem=self.semaphores[r[0]]
   if not r[1]or r[1]>sem[1]-sem[0]:raise RuntimeError('semaphore count error')
   if r[2]:self.w32(r[2],sem[0])
   sem[0]+=r[1];value=1
  elif name in ['WaitForSingleObject','WaitForSingleObjectEx']and r[0]in self.semaphores:
   sem=self.semaphores[r[0]]
   if not sem[0]:raise RuntimeError('host async semaphore dependency unresolved')
   sem[0]-=1;value=0
  elif name=='CloseHandle'and r[0]in self.semaphores:del self.semaphores[r[0]];value=1
  elif name=='GetSystemTime':
   now=datetime.datetime.now(datetime.timezone.utc)
   u.mem_write(r[0],struct.pack('<8H',now.year,now.month,(now.weekday()+1)%7,now.day,now.hour,now.minute,now.second,now.microsecond//1000));value=0
  elif name=='vsprintf_s':
   fmt=self.string(r[2]).decode('ascii');parts=[];i=0;ap=r[3]
   while i<len(fmt):
    if fmt[i]!='%':parts.append(fmt[i]);i+=1;continue
    i+=1;kind=fmt[i];i+=1
    if kind=='%':parts.append('%');continue
    v=self.r32(ap);ap+=4
    if kind=='s':parts.append(self.string(v).decode('ascii'))
    elif kind=='d':parts.append(str(v if v<0x80000000 else v-0x100000000))
    else:raise RuntimeError('unsupported ARC format '+fmt)
   data=''.join(parts).encode('ascii')
   if len(data)>=r[1]:raise RuntimeError('ARC key overflow')
   u.mem_write(r[0],data+b'\0');value=len(data)
  else:return super()._import(u,address,size,arg)
  self.stats[name]+=1;u.reg_write(UC_ARM_REG_R0,value&0xffffffff)
def main():
 d=Arc()
 def string(v):p=d.alloc(len(v)+1);d.u.mem_write(p,v.encode()+b'\0');return p
 def binary(path):v=Path(path).read_bytes();p=d.alloc(len(v));d.u.mem_write(p,v);return p,len(v)
 out=d.alloc(4);assert d.call(0x100b7964,out)==0;engine=d.r32(out);print('NEW',flush=True)
 assert d.call(0x100b7c98,engine,0,budget=100000000)==0;print('INITIALIZED',flush=True)
 tuning=d.call(0x100bfca0);assert tuning
 for key,path,tag in [('CDCC',R/'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-rear.dcc',0x10000),('NVM',R/'outputs/camera-original-gamma-live-20261114/live/owner-calibration/windows-owner-parsed-nvm.bin',0x20000)]:
  p,n=binary(path);assert d.call(0x100c03ac,tuning,string(key),p,n,tag)==0
 assert d.call(0x100c034c,tuning,string('CameraId'),string('private-original'))==0
 assert d.call(0x100b7e0c,engine,tuning,0)==0;print('CALIBRATION_LOADED',flush=True)
 metadata=d.call(0x100bb7e0);assert metadata;assert d.call(0x100bba90,metadata,string('Image'),out)==0;image=d.r32(out)
 for key,value in [('Width',128),('Height',128),('Stride',256),('BitDepth',10),('BayerOrder',1)]:assert d.call(0x100bfe80,image,string(key),value)==0
 assert d.call(0x100c034c,image,string('CameraId'),string('private-original'))==0
 task=d.alloc(0xa70);d.u.mem_write(task,b'\xa5'*0xa70);assert d.call(0x100b8084,engine,task,0)==0;print('TASK_STARTED',flush=True)
 raw=struct.pack('<16384H',*(128+x*4+((x*31+y*17)%29)for y in range(128)for x in range(128)));buf=d.alloc(len(raw));d.u.mem_write(buf,raw)
 result=d.call(0x100b899c,engine,task,buf,len(raw),6,metadata,1,budget=200000000);print('FEED',hex(result),flush=True)
 print('END',hex(d.call(0x100b972c,engine,task)),flush=True)
 d.call(0x100a55dc,out)
if __name__=='__main__':main()
