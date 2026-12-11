from pathlib import Path
import sys,struct,json,contextlib
P=Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/"work/camera-awb-solver-20261107"));from awb_solver_oracle import AWB
rows=[]
for front in (0,1):
 name="front"if front else"rear"
 with(P/("kelvin-color-"+name+"-construction.log")).open("w")as log,contextlib.redirect_stdout(log):a=AWB(front)
 d=a.d;core=d.call(0x48f844,a.t+4,0,0);res=d.alloc(0x1a80);d.call(0x48ea2c,res);ae=d.alloc(32);mode=d.alloc(32);src=d.alloc(128)
 rawall=(P/(name+"-kelvin-expected.bin")).read_bytes()
 for k in (6,14,20,28):
  raw=rawall[132*k+16:132*k+128];d.u.mem_write(src,raw+b"\0"*16);d.call(0x48efa4,res,src);cct=struct.unpack_from("<I",raw,24)[0];d.w32(res+0x1974,cct)
  for ag,dg in ((256,256),(2048,1024 if not front else 512)):
   d.w32(ae+4,dg);d.w32(ae+8,ag)
   for still in (0,1):
    d.w32(mode+4,2 if still else 0);status=d.call(0x48fef8,core,ae,0,res+0x1974,mode);out=d.call(0x490204,core);matrix=list(struct.unpack("<9i",d.u.mem_read(out+44,36)))
    rows.append(dict(sensor=name,CCT=cct,analog_q8=ag,digital_q8=dg,still=still,status=status,raw_hex=raw.hex(),original_WB92=bytes(d.u.mem_read(res+0x1974,92)).hex(),indices=list(raw[92:96]),weights=list(struct.unpack_from("<4f",raw,96)),matrix=matrix,row_sums=[sum(matrix[i:i+3])for i in (0,3,6)],desaturation=d.r32(core+0x2b8)))
 print("PROBED_ORIGINAL_KELVIN_COLOR",name,flush=True)
(P/"original-Kelvin-color-probe.json").write_text(json.dumps(rows,indent=2)+"\n")
