import pathlib,sys,json,struct,contextlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'));from aec_oracle import AEC
from unicorn import UC_HOOK_MEM_WRITE
from unicorn.arm_const import UC_ARM_REG_PC
with(P/'trace-original-AE-construction.log').open('w')as log,contextlib.redirect_stdout(log):a=AEC(0)
d=a.d;start=a.aec+0x120;rows=[]
def write(u,access,address,size,value,user):
 rows.append(dict(pc=hex(u.reg_read(UC_ARM_REG_PC)),offset=hex(address-start),size=size,value=hex(value)))
d.u.hook_add(UC_HOOK_MEM_WRITE,write,begin=start,end=start+0x73)
f=next((R/'work/camera-original-aec-live-20261107/private/physical-capture').glob('aec-physical-camera0-*.bin'));q=f.read_bytes()[:128596];h=struct.unpack_from('<12I',q);before=bytes(d.u.mem_read(start,116));r=a.process(q[48:124500]+bytes(248872-124452),q[124500:],cap=h[8],control=h[7],exposure_us=h[4],analog=h[5],digital=h[6])
(P/'original-AE-output-write-trace.json').write_text(json.dumps(dict(before=before.hex(),after=r['AE_output'],writes=rows),indent=2)+'\n');print('BEFORE',list(struct.unpack('<29I',before)));print('AFTER',r['AE_words']);print('WRITES',[x for x in rows if int(x['offset'],16)<0x24])
