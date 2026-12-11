import pathlib,struct,json
P=pathlib.Path(__file__).resolve().parent;rows=[]
for f in sorted((P/'private/capture').glob('*.bin')):
 b=f.read_bytes();magic,version,camera,frame,ctx,*pkt=struct.unpack_from('<11I',b);assert magic==0x31434541 and version==1 and len(b)==103024
 gain=struct.unpack_from('<6IQ',b,56);c=b[88:88+0x9854];i=b[88+0x9854:88+0x9854+61636];o=b[88+0x9854+61636:88+0x9854+61636+2300]
 def words(data,off,n):return list(struct.unpack_from('<'+str(n)+'I',data,off))
 def mixed(data,off,n):return[dict(offset=hex(off+x*4),integer=struct.unpack_from('<I',data,off+x*4)[0],float=struct.unpack_from('<f',data,off+x*4)[0])for x in range(n)]
 row=dict(file=f.name,camera=camera,frame=frame,gain_snapshot= gain,mode=words(c,0,4),sensor_context=mixed(c,0x4380,16),native_stats=words(c,0x7ee4,15),AEC_controls=mixed(c,0x8d60,24),AIS_input_header=mixed(i,0,48),AIS_output_header=mixed(o,0,24),exposure_metadata=mixed(c,0x12d0,12))
 rows.append(row);print(camera,frame,'nativeSensor',words(c,0x4384,16),'stats',list(map(hex,row['native_stats'])),'outfloats',struct.unpack_from('<8f',o),'gain',gain)
(P/'native-AEC-contexts.json').write_text(json.dumps(rows,indent=2,allow_nan=True)+'\n')
