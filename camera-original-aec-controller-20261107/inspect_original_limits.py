import pathlib,sys,json,struct,contextlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'));from aec_oracle import AEC
rows=[]
for camera in [0,1]:
 with(P/f'inspect-limits-{camera}.log').open('w')as l,contextlib.redirect_stdout(l):a=AEC(camera)
 b=bytes(a.d.u.mem_read(a.settings,0x3ac));row=dict(camera=camera,parameters=list(struct.unpack_from('<32I',b)),physical_cache=list(struct.unpack_from('<8I',b,0x208)),derived_cache=list(struct.unpack_from('<8I',b,0x268)),tuning=list(struct.unpack_from('<48I',b,0x2a0)));rows.append(row);print(row)
(P/'original-limit-fields.json').write_text(json.dumps(rows,indent=2)+'\n')
