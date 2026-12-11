"""Inspect original NIPS ROI geometry in original PE, isolated from hardware."""
import json,pathlib,struct
from af_oracle import Autofocus
P=pathlib.Path(__file__).resolve().parent
rows=[]
d=Autofocus().prepare_af().prepare_frame()
for name,roi in [('none',None),('left',[.15,.4,.1,.1]),('right',[.75,.4,.1,.1]),('top',[.45,.1,.1,.1]),('bottom',[.45,.8,.1,.1]),('edge',[0.,0.,.03,.03])]:
 raw=None
 if roi:
  raw=[int(v*size) for v,size in zip(roi,[4992,3744,4992,3744])]
  roi=[struct.unpack('<f',struct.pack('<f',v/size))[0] for v,size in zip(raw,[4992,3744,4992,3744])]
 d.call(0x48b41c,d.af);d.u.mem_write(d.af,b'\0'*0xdc)
 assert d.call(0x48b200,d.af,d.converted+0x1f8,d.lens)==d.af
 assert d.call(0x48b310,d.af,budget=50000000)==0
 d.call(0x48c71c,d.settings);d.u.mem_write(d.statistics+0x2e4,b'\0');d.u.mem_write(d.statistics+0x314,b'\0'*5)
 d.w32(d.statistics+0x2dc,901);d.u.mem_write(d.statistics+0x2e0,b'\0');d.u.mem_write(d.control,b'\0'*8)
 if roi:
  d.u.mem_write(d.settings+0xbc+0x18,struct.pack('<4f',*roi));d.u.mem_write(d.settings+0xbc+0x30,b'\1')
 inp=d.call(0x4943e8,d.statistics);config=d.call(0x48d610,d.settings)
 d.call(0x48b500,d.af,0,inp,0,config,d.ae,d.control,d.aec+0x194,budget=20000000)
 d.call(0x48b9d8,d.af,config,budget=20000000)
 d.controller=d.r32(d.af+4)
 d.u.mem_write(d.statistics+0x2e4,b'\1');d.u.mem_write(d.statistics+0x314,b'\1\0\1\1\1')
 for step in range(4):d.synthetic_frame(step,full=True)
 out=bytes(d.u.mem_read(d.af+0x9c,24))
 row=dict(name=name,requested_roi=roi,camif_roi=raw,original_window=list(struct.unpack('<4f2I',out)))
 rows.append(row);print(row,flush=True)
(P/'original-roi-geometry-probe.json').write_text(json.dumps(rows,indent=2)+'\n')

records=[]
for row in rows:
 cx,cy,w,h,H,V=row['original_window']
 def f32(v):return struct.unpack('<f',struct.pack('<f',v))[0]
 x=int(f32(f32(cx-f32(w*.5))*4992))&~1;y=int(f32(f32(cy-f32(h*.5))*3744))&~1
 width=int(f32(w*4992));height=int(f32(h*3744))
 if x<20:width-=20-x;x=20
 if y<2:height-=2-y;y=2
 record=(row['camif_roi'] or [0,0,0,0])+[x,y,width,height,H,V]
 records.append(struct.pack('<10I',*record))
(P/'private/original-roi-expected.bin').write_bytes(b''.join(records))
