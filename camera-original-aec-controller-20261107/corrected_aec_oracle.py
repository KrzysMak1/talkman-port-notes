"""Exact original constructor argument order recovered from451db4/48be38.
Hardware capability structure remains an explicit isolated fixture until all
actual driver geometry fields and dynamic preview caps are independently bound.
No production actuation or fake measurements.
"""
import pathlib,sys,struct
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'));from aec_oracle import AEC as Previous
from awb_solver_oracle import AWB
class AEC(Previous):
 def __init__(self,front=0,minimum=None,maximum=66667,ag=None,dg=256,isp_gain_cap=1.0):
  AWB.__init__(self,front);d=self.d
  self.aec=d.call(0x488524,self.t+4,0);assert self.aec
  self.caps=d.alloc(32);d.u.mem_write(self.caps,struct.pack('<III4HIII',0,minimum or(28 if front else 17),maximum,256,ag or(4096 if front else 2048),256,dg,0,0,0))
  self.geometry=d.alloc(0x600);d.u.mem_write(self.geometry+0x14,struct.pack('<f',isp_gain_cap))
  # Exact production call order: fifth converted+4f4, sixth hardware info,
  # seventh converted+4. The old isolated fixture swapped sixth/seventh.
  scalar=d.r32(self.t+0x4f4)
  rc=d.call(0x48bf84,self.settings,self.caps,self.caps,self.caps,scalar,self.geometry,self.t+4);assert rc==0,hex(rc)
  d.call(0x48cc5c,self.settings,0)
  self.config=d.call(0x495e10,int(d.u.mem_read(self.t+0x1f8,1)[0]));assert self.config
  self.results=d.alloc(0x1a80);d.call(0x48ea2c,self.results)
  self.commands=d.alloc(0xf8);d.call(0x499be0,self.commands,0,self.settings,self.aec+0x120,self.aec+0x194,self.aec+0x258,0)
