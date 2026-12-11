from pathlib import Path
import sys, struct, json, contextlib, subprocess, hashlib
P=Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/"work/camera-awb-solver-20261107"))
from awb_solver_oracle import AWB
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R0
A=["adb","-s","<SERIAL>"];remote="/data/local/tmp/parity-awb-20261113"
def run(*args):return subprocess.check_output(A+list(args),text=True,timeout=45)
rows=[]
for front in (0,1):
 name="front" if front else "rear";q0=(R/("work/camera-wb-presets-20261107/private/awb-"+name+"-requests.bin")).read_bytes()[:128596]
 with(P/("kelvin-oracle-"+name+".log")).open("w")as log,contextlib.redirect_stdout(log):d=AWB(front)
 poison=[0];d.d.u.hook_add(UC_HOOK_CODE,lambda u,a,n,ud:u.mem_write(u.reg_read(UC_ARM_REG_R0)+0x5a,struct.pack("<H",poison[0])),begin=0x496768,end=0x496768)
 data=bytearray();expected=bytearray();samples=[];ks=[2000,2300,2500,2856,3000,3500,4000,4500,5000,5500,6500,7500,8000,8500,10000]
 for kelvin in ks:
  pair=[]
  for marker in (0x1234,0xabcd):
   poison[0]=marker;seq=len(samples)+1;raw=bytearray(q0);struct.pack_into("<I",raw,4,3);struct.pack_into("<I",raw,8,seq);struct.pack_into("<III",raw,36,6,kelvin,0)
   d.awb=d.d.call(0x497048,d.t+0x9c,d.t+0x2f4,d.t+0x30c,d.t+0x4f8,d.t+0x500,d.cfg)
   d.d.w32(d.settings+0xac,6);d.d.w32(d.settings+0xb0,kelvin)
   ref=d.awb+0x120;pairptr=d.d.alloc(4);extraptr=d.d.alloc(4);gainptr=d.d.alloc(6)
   assert d.d.call(0x4ba204,ref,d.awb+0x2e0)==0
   count=struct.unpack("<b",bytes(d.d.u.mem_read(ref+12,1)))[0]
   d.d.call(0x4a8504,d.d.r32(ref),d.d.r32(ref+8),count,kelvin,pairptr,extraptr)
   response=struct.unpack("<2h",d.d.u.mem_read(pairptr,4))
   d.d.call(0x4ba768,response[0],response[1],0,gainptr,gainptr+2,gainptr+4)
   direct=struct.unpack("<3h",d.d.u.mem_read(gainptr,6))
   result=d.frame(bytes(raw[48:48+124452]),bytes(raw[48+124452:]),control=1,cap=256,exposure_us=33333,analog=256,digital=256)
   assert list(direct)==result["gains_q8"],(name,kelvin,direct,result["gains_q8"])
   original=bytes.fromhex(result["raw"]);assert struct.unpack_from("<H",original,94)[0]==marker
   normalized=original[:94]+b"\0\0"+original[96:];pair.append(normalized)
   expected+=struct.pack("<4I",0x31425757,seq,struct.unpack_from("<I",raw,12)[0],0)+normalized+struct.pack("<I",result["grid_fnv"]);data+=raw
   samples.append(dict(kelvin=kelvin,source_padding=marker,CCT=result["CCT"],gains_q8=result["gains_q8"],defined_output_sha256=hashlib.sha256(normalized).hexdigest()))
  assert pair[0]==pair[1],("padding affected a defined field",name,kelvin)
 (P/(name+"-kelvin-requests.bin")).write_bytes(data);(P/(name+"-kelvin-expected.bin")).write_bytes(expected)
 run("push",str(P/(name+"-kelvin-requests.bin")),remote+"/"+name+"-kelvin-requests.bin")
 log=run("shell",remote+"/test_kelvin "+str(front)+" "+remote+"/"+name+"-kelvin-requests.bin "+remote+"/"+name+"-kelvin-native.bin");(P/(name+"-kelvin-native.log")).write_text(log)
 run("pull",remote+"/"+name+"-kelvin-native.bin",str(P/(name+"-kelvin-native.bin")));native=(P/(name+"-kelvin-native.bin")).read_bytes()
 assert native==expected,(name,len(native),len(expected),next((i for i,(a,b)in enumerate(zip(native,expected))if a!=b),None))
 rows.append(dict(sensor=name,status="PASS",cases=len(samples),compared_bytes=len(expected),samples=samples));print("PASS_KELVIN_ORIGINAL_PE",name,len(samples),flush=True)
(P/"kelvin-native-vs-original.json").write_text(json.dumps(dict(status="PASS",sensors=rows,hardware_access=False,production_kelvin_enabled=False,padding="Original496768 leaves result5a/5b unspecified. Poison proof: exactly raw94/95 reflect marker. Serializer499524 copies word58 into adapter64. Canonicalize only those2 padding bytes, all110 defined bytes and grid hash match."),indent=2)+"\n")
