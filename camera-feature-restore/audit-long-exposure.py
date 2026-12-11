from pathlib import Path
import struct,json,hashlib
b=Path('$PROJECT/archiwum/aparat/camera-bringup/libmmcamera_mot_imx230-talkman.so').read_bytes()
base=0x6008
f=lambda v:v-0x1000
u32=lambda v:struct.unpack_from('<I',b,f(v))[0]
f32=lambda v:struct.unpack_from('<f',b,f(v))[0]
modes=[]
for i in range(7):
 v=base+0xc70+i*56
 w,h,ll,fl,vt,op,binning,pad,minfps,maxfps,mode,x,y,scale,pdaf,aux0,aux1=struct.unpack_from('<4H2I2H2f3If3I',b,f(v))
 modes.append(dict(index=i,va=hex(v),width=w,height=h,line_length_pclk=ll,frame_length_lines=fl,vt_pixel_clk=vt,output_clock=op,min_fps=minfps,max_fps=maxfps,mode=mode,line_time_ns=ll/vt*1e9,max_unshifted_exposure_ms=65515*ll/vt*1000))
examples=[]
for requested in [1,65515,65516,100000,199204,398407]:
 for frame in [requested+20,max(requested+20,4150)]:
  shift=0
  while True:
   factor=1<<shift
   line=(requested+factor-1)//factor
   fll=max((frame+factor-1)//factor,line+20)
   if line<=65515 and fll<=65535:break
   shift+=1
   assert shift<=7
  examples.append(dict(requested_lines=requested,requested_fll=frame,shift=shift,coarse=line,fll=fll,effective_lines=line*(1<<shift),exposure_ms_at600MHz=line*(1<<shift)*6024/600000000*1000))
r=dict(sensor_sha256=hashlib.sha256(b).hexdigest(),sensor_open_lib_struct_va=hex(base),aec_max_gain_va=hex(base+0x640),aec_max_gain=f32(base+0x640),aec_max_analog_gain=f32(base+0x644),aec_max_linecount_va=hex(base+0x648),aec_max_linecount=u32(base+0x648),calculate_pointer=hex(u32(base+0x1630)),fill_pointer=hex(u32(base+0x1634)),modes=modes,experimental_math_only=examples,hardware_verified=False)
Path('work/camera-feature-restore/long-exposure-evidence.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps({k:v for k,v in r.items() if k not in ['modes','experimental_math_only']},indent=2))
