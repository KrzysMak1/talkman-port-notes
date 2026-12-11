from pathlib import Path
import sys,struct,json,contextlib
P=Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/"work/camera-awb-solver-20261107"))
from awb_solver_oracle import AWB
q=(P/"kelvin-red-request.bin").read_bytes()
with (P/"kelvin-oracle-rear.log").open("w") as log,contextlib.redirect_stdout(log):
 d=AWB(0);d.d.w32(d.settings+0xac,6);d.d.w32(d.settings+0xb0,4500)
 row=d.frame(q[48:48+124452],q[48+124452:],control=1,cap=256,exposure_us=33333,analog=256,digital=256)
print("factory_response_points",d.d.u.mem_read(d.awb+0x12c,1)[0])
expected=bytes.fromhex(row["raw"]);native=(P/"kelvin-candidate-result.bin").read_bytes()[16:128]
(P/"kelvin-oracle-result.bin").write_bytes(expected)
print(json.dumps(dict(CCT=row["CCT"],gains=row["gains_q8"],differences=[dict(offset=hex(i),expected=a,actual=b)for i,(a,b)in enumerate(zip(expected,native))if a!=b]),indent=2))
