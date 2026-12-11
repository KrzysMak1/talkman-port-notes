"""Bounded read-only completed AWB event capture. Heap only, no ION/driver.
Pinned AWB MCT callback14509 from actual port initializer1524d; no code patch.
"""
import json,os,pathlib,re,signal,subprocess,sys,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];camera=int(sys.argv[1]);assert camera in(0,1)
D=P/'private'/(('completed-front'if camera else'completed-rear')+('-wbcontrols'if'--wbcontrols'in sys.argv else('-binding'if'--binding'in sys.argv else('-metadata'if'--metadata'in sys.argv else('-late'if'--late'in sys.argv else'')))));D.mkdir(mode=0o700,exist_ok=True)
A=['adb','-s','<SERIAL>'];PORT='50409'
def adb(*args):return subprocess.check_output(A+list(args),text=True,timeout=15)
pid=int(adb('shell','pidof mm-qcamera-daemon'));boot=adb('shell','cat /proc/sys/kernel/random/boot_id').strip()
maps=adb('shell',f'cat /proc/{pid}/maps');base=int(re.search(r'^([0-9a-f]+)-[^\n]+r-xp 00000000[^\n]+libmmcamera2_stats_modules.so$',maps,re.M)[1],16)
code=f'''import gdb,json,pathlib
D=pathlib.Path({str(D)!r});inf=gdb.selected_inferior();rows=[];events=[]
def u32(a):return int.from_bytes(inf.read_memory(a,4).tobytes(),'little')
class ReadFrame(gdb.Breakpoint):
 def stop(self):
  e=int(gdb.parse_and_eval('$r1'))
  if not e or u32(e)not in(1,2):return False
  event_kind=u32(e)
  kind=u32(e+12);direction=u32(e+8)
  if {'True'if any(x in sys.argv for x in ['--metadata','--binding','--wbcontrols'])else'False'} and kind<26 and sum(x['kind']==kind and x['direction']==direction and x.get('event_kind')==event_kind for x in events)<{256 if '--wbcontrols'in sys.argv else 16}:
   p=u32(e+20)
   try:raw=inf.read_memory(p,256 if event_kind==2 and kind==11 else(64 if event_kind==2 and kind==12 else 32)).tobytes().hex()if p else''
   except:raw='unreadable'
   events.append(dict(event_kind=event_kind,kind=kind,direction=direction,identity=u32(e+4),current_frame=u32(e+16),payload=raw))
   (D/'events.json').write_text(json.dumps(events,indent=2)+'\\n')
  if event_kind!=2 or direction!=1 or kind!=26:return False
  ext=u32(e+20);h=u32(ext+8)if ext else 0
  if not h or u32(h+12)&0x480!=0x480 or u32(h+0x9c)!=7 or u32(h+0xa4)!=0x3cc28 or u32(h+0xa8)!=0x3cc28 or u32(h+0xd8)!=10 or u32(h+0xe0)!=0x10008 or u32(h+0xe4)!=0x10008:return False
  frame=u32(h+8)
  if frame<{160 if '--wbcontrols'in sys.argv else(40 if any(x in sys.argv for x in ['--late','--metadata','--binding'])else 1)} or any(x['frame']==frame for x in rows):return False
  bg,bhist=u32(h+0xa0),u32(h+0xdc)
  if not bg or not bhist:return False
  name='frame-%04d'%frame
  (D/(name+'-header.bin')).write_bytes(inf.read_memory(h,0xf0).tobytes())
  (D/(name+'-bg.bin')).write_bytes(inf.read_memory(bg,0x3cc28).tobytes())
  (D/(name+'-hist.bin')).write_bytes(b''.join(inf.read_memory(bhist+c*0x4000,1024).tobytes()for c in range(4)))
  rows.append(dict(camera={camera},frame=frame,identity=u32(e+4),stats_mask=u32(h+12),bg_metadata=[u32(bg+i*4)for i in range(7)]))
  (D/'frames.json').write_text(json.dumps(rows,indent=2)+'\\n')
  return len(rows)>=4
ReadFrame('*{base+0x14508:#x}',internal=True)
'''
(D/'capture.py').write_text(code)
(D/'capture.gdb').write_text(f'''set pagination off
set confirm off
set print thread-events off
set auto-solib-add off
set debuginfod enabled off
set sysroot /nonexistent
set architecture arm
set arm force-mode thumb
target remote 127.0.0.1:{PORT}
source {D/'capture.py'}
echo COMPLETED_STATS_CAPTURE_READY\\n
continue
detach
quit
''')
server=dbg=None;tracer=-1
with(D/'gdb.log').open('w')as gl,(D/'gdbserver.log').open('w')as sl:
 try:
  adb('shell','am force-stop org.lineageos.lumiacameracheck');adb('forward',f'tcp:{PORT}',f'tcp:{PORT}')
  server=subprocess.Popen(A+['shell','exec','gdbserver','--attach',f'127.0.0.1:{PORT}',str(pid)],stdout=sl,stderr=subprocess.STDOUT)
  for _ in range(60):
   if'Listening on port'in(D/'gdbserver.log').read_text():break
   if server.poll()is not None:raise RuntimeError('debug server stopped')
   time.sleep(.1)
  else:raise RuntimeError('no debug listener')
  dbg=subprocess.Popen(['gdb','--batch','-x',str(D/'capture.gdb')],stdout=gl,stderr=subprocess.STDOUT,start_new_session=True)
  for _ in range(60):
   if'COMPLETED_STATS_CAPTURE_READY'in(D/'gdb.log').read_text():break
   if dbg.poll()is not None:raise RuntimeError('debugger stopped')
   time.sleep(.1)
  else:raise RuntimeError('debugger not ready')
  adb('shell','input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
  activity=f'.Camera2WBCheckActivity --es camera {camera}'if'--wbcontrols'in sys.argv else f'.LensCheckActivity --ei camera {camera} --es steps read,read,read,read,read --es preview 640x480 --ez buffers true'
  adb('shell','am start -n org.lineageos.lumiacameracheck/'+activity)
  dbg.wait(timeout=45 if'--wbcontrols'in sys.argv else 15)
  assert len(json.loads((D/'frames.json').read_text()))==4
  (D/'maps-after-open.txt').write_text(adb('shell',f'cat /proc/{pid}/maps'))
 finally:
  if dbg is not None and dbg.poll()is None:os.killpg(dbg.pid,signal.SIGINT);dbg.wait(timeout=5)
  tracer=int(re.search(r'^TracerPid:\s+(\d+)',adb('shell',f'cat /proc/{pid}/status'),re.M)[1]);assert tracer==0
  adb('shell','am force-stop org.lineageos.lumiacameracheck');adb('forward','--remove',f'tcp:{PORT}')
  if server is not None:
   try:server.wait(timeout=3)
   except subprocess.TimeoutExpired:server.terminate();server.wait(timeout=3)
after=adb('shell','cat /proc/sys/kernel/random/boot_id').strip();daemon=adb('shell','pidof mm-qcamera-daemon').strip();assert after==boot and daemon==str(pid)
(D/'capture-state.json').write_text(json.dumps(dict(status='PASS',camera=camera,boot_before=boot,boot_after=after,daemon_before=pid,daemon_after=daemon,tracer_after=tracer,measured_same_frame_BG_BHIST=True,modified_sensor_settings=False,photographs_saved=False),indent=2)+'\n')
print('PASS measured completed same-frame BG/BHIST',camera,'four actual frames; no reboot or camera-service restart.')
